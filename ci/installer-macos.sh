#!/usr/bin/env bash
# SPDX-FileCopyrightText: 2026 Yuma Kakei <yumasansansan@gmail.com>
# SPDX-License-Identifier: GPL-3.0-or-later
#
# This file is part of ADLplug-Next. The SPDX lines name its copyright holder
# and its license, in the machine-readable form of the REUSE specification: the
# GNU General Public License, version 3 or any later version
# (LICENSES/GPL-3.0-or-later.txt).
#
#   ci/installer-macos.sh <artifacts> <directory>
#
# Makes the installer of ADLplug-Next and OPNplug-Next for macOS, a package for
# Installer, from the packs of ci/package.sh under <artifacts>,
# macos-arm64-adl.tar and macos-arm64-opn.tar, as <directory>/macos-arm64.pkg,
# which ci/publish.sh names after the version. CI runs it on macOS
# (.github/workflows/ci.yml), with Apple's pkgbuild and productbuild.
#
# pkgbuild makes a component package of each plugin and format, and one of the
# licenses and the terms of the banks, and productbuild puts them together with
# installer/macos/distribution.xml, which offers them as choices, and the pages
# and strings of installer/macos/resources. Each component installs where it
# goes for every user of the Mac:
#  - VST3, Audio Unit and LV2 into /Library/Audio/Plug-Ins/VST3, Components and
#    LV2, AAX into /Library/Application Support/Avid/Audio/Plug-Ins, and the
#    standalone programs into /Applications;
#  - the licenses and the terms of the banks into
#    /Library/Application Support/yumakakei/ADLplug-Next.
# A bundle stays where it is installed: none is relocatable, which would let
# Installer put it where a copy of the same identifier was found instead, and
# none is version checked, which would keep a newer one in place of a
# development version installed after it. Before each component, its preinstall
# script (installer/macos/preinstall.in) deletes what is in its place and the
# copy of it in the user's home, in ~/Library/Audio/Plug-Ins or ~/Applications;
# after an Audio Unit, its postinstall script (installer/macos/postinstall-au)
# has the system read the Audio Units again.
#
# Then it tests the package on this runner, with sudo: none of its eleven
# components has a bundle that Installer would relocate or check the version
# of; Installer lists the choices of every plugin and format; an installation
# of everything installs each plugin and program the same as its pack, and the
# licenses and the terms, deletes the copies put beforehand into the runner's
# user's home and what was left over in a plugin's own place, and leaves a
# receipt of each component; and installing again does the same.
set -euo pipefail

artifacts=$1
out=$2
repository=$(pwd)
mkdir -p "$out"
out=$(cd "$out" && pwd)
work=$RUNNER_TEMP/installer
rm -rf "$work"
mkdir -p "$work/packages"
stage=$work/stage
mkdir -p "$stage"

# The packs of both chips, in one directory.
for chip in adl opn; do
  packs=("$artifacts"/*/"macos-arm64-$chip.tar")
  if [ ! -f "${packs[0]}" ]; then
    echo "error: $artifacts has no macos-arm64-$chip.tar" >&2
    exit 1
  fi
  tar -xf "${packs[0]}" -C "$stage"
done
{ read -r version; read -r display; } < "$stage/version.txt"
echo "Version $display"

# One component package, io.github.yumakakei.<id>, in the file <id>.pkg.
component() {  # id root item location user_place
  local id=$1 root=$2 item=$3 location=$4 user_place=$5
  local scripts=$work/scripts/$id plist=$work/$id.plist
  mkdir -p "$scripts"
  sed -e "s|@ITEM@|$item|" -e "s|@LOCATION@|$location|" -e "s|@USER_PLACE@|$user_place|" \
    "$repository/installer/macos/preinstall.in" > "$scripts/preinstall"
  chmod 755 "$scripts/preinstall"
  case $item in
    *.component)
      cp "$repository/installer/macos/postinstall-au" "$scripts/postinstall"
      chmod 755 "$scripts/postinstall"
      ;;
  esac
  pkgbuild --analyze --root "$root" "$plist"
  # On macOS 26, pkgbuild has written the entry of a bundle without
  # BundleIsRelocatable, which PlistBuddy's Set fails on: plutil -replace adds a
  # key that is not there.
  local i=0
  while /usr/libexec/PlistBuddy -c "Print :$i" "$plist" > /dev/null 2>&1; do
    plutil -replace "$i.BundleIsRelocatable" -bool NO "$plist"
    plutil -replace "$i.BundleIsVersionChecked" -bool NO "$plist"
    i=$((i + 1))
  done
  pkgbuild --root "$root" --install-location "$location" --component-plist "$plist" \
    --scripts "$scripts" --identifier "io.github.yumakakei.$id" --version "$version" \
    "$work/packages/$id.pkg"
}

# The plugins and programs, each from a root of its own.
place_of() {  # extension -> location user_place
  case $1 in
    vst3) echo "/Library/Audio/Plug-Ins/VST3|Library/Audio/Plug-Ins/VST3" ;;
    component) echo "/Library/Audio/Plug-Ins/Components|Library/Audio/Plug-Ins/Components" ;;
    lv2) echo "/Library/Audio/Plug-Ins/LV2|Library/Audio/Plug-Ins/LV2" ;;
    aaxplugin) echo "/Library/Application Support/Avid/Audio/Plug-Ins|" ;;
    app) echo "/Applications|Applications" ;;
  esac
}
for name in ADLplug-Next OPNplug-Next; do
  for extension in vst3 component lv2 aaxplugin app; do
    item=$name.$extension
    root=$work/roots/$item
    mkdir -p "$root"
    ditto "$stage/$item" "$root/$item"
    IFS='|' read -r location user_place <<< "$(place_of "$extension")"
    component "$item" "$root" "$item" "$location" "$user_place"
  done
done

# The licenses and the terms of the banks.
documents=$work/roots/documents
mkdir -p "$documents/ADLplug-Next"
ditto "$stage/licenses" "$documents/ADLplug-Next/licenses"
cp "$stage/ADLplug-Next-banks.txt" "$stage/OPNplug-Next-banks.txt" "$documents/ADLplug-Next/"
component ADLplug-Next.documents "$documents" ADLplug-Next "/Library/Application Support/yumakakei" ""

# The product.
sed "s/@VERSION@/$version/g" "$repository/installer/macos/distribution.xml" > "$work/distribution.xml"
ditto "$repository/installer/macos/resources" "$work/resources"
for page in "$work"/resources/*.lproj/welcome.html; do
  sed -i '' "s/@DISPLAY@/$display/g" "$page"
done
pkg=$out/macos-arm64.pkg
productbuild --distribution "$work/distribution.xml" --resources "$work/resources" \
  --package-path "$work/packages" "$pkg"
ls -l "$pkg"
shasum -a 256 "$pkg"

# The test. Each component's PackageInfo lists the bundles that Installer would
# relocate under relocate, and those whose version it would check under
# bundle-version: neither may list any.
expanded=$work/expanded
pkgutil --expand "$pkg" "$expanded"
parts=0
for info in "$expanded"/*.pkg/PackageInfo; do
  bundles=$(xmllint --xpath 'count(/pkg-info/bundle)' "$info")
  relocated=$(xmllint --xpath 'count(/pkg-info/relocate/bundle)' "$info")
  checked=$(xmllint --xpath 'count(/pkg-info/bundle-version/bundle)' "$info")
  part=${info%/PackageInfo}
  part=${part##*/}
  echo "$part: $bundles bundles, $relocated relocatable, $checked version checked"
  if [ "$relocated" != 0 ] || [ "$checked" != 0 ]; then
    echo "error: $part has a bundle that is relocatable or version checked" >&2
    exit 1
  fi
  parts=$((parts + 1))
done
if [ "$parts" -ne 11 ]; then
  echo "error: the package has $parts components, not 11" >&2
  exit 1
fi

choices=$(sudo installer -pkg "$pkg" -target / -showChoicesXML)
for choice in adl.vst3 adl.au adl.lv2 adl.aax adl.standalone \
              opn.vst3 opn.au opn.lv2 opn.aax opn.standalone; do
  if [[ $choices != *"<string>$choice</string>"* ]]; then
    echo "error: Installer lists no choice $choice" >&2
    exit 1
  fi
done

check_installed() {
  local name extension location user_place
  for name in ADLplug-Next OPNplug-Next; do
    for extension in vst3 component lv2 aaxplugin app; do
      IFS='|' read -r location user_place <<< "$(place_of "$extension")"
      diff -r "$stage/$name.$extension" "$location/$name.$extension"
    done
  done
  local where="/Library/Application Support/yumakakei/ADLplug-Next"
  diff -r "$stage/licenses" "$where/licenses"
  cmp "$stage/ADLplug-Next-banks.txt" "$where/ADLplug-Next-banks.txt"
  cmp "$stage/OPNplug-Next-banks.txt" "$where/OPNplug-Next-banks.txt"
  local receipts
  receipts=$(pkgutil --pkgs | grep -c '^io\.github\.yumakakei\.' || true)
  if [ "$receipts" -ne 11 ]; then
    echo "error: there are $receipts receipts of io.github.yumakakei, not 11" >&2
    exit 1
  fi
}

# Copies put in place by hand: in the user's home, and something left over in a
# plugin's own place.
mkdir -p "$HOME/Library/Audio/Plug-Ins/VST3/ADLplug-Next.vst3" "$HOME/Library/Audio/Plug-Ins/LV2/OPNplug-Next.lv2" \
  "$HOME/Applications/ADLplug-Next.app"
echo old > "$HOME/Library/Audio/Plug-Ins/VST3/ADLplug-Next.vst3/old.txt"
echo old > "$HOME/Library/Audio/Plug-Ins/LV2/OPNplug-Next.lv2/manifest.ttl"
echo old > "$HOME/Applications/ADLplug-Next.app/old.txt"
sudo mkdir -p /Library/Audio/Plug-Ins/Components/ADLplug-Next.component
echo old | sudo tee /Library/Audio/Plug-Ins/Components/ADLplug-Next.component/left-over.txt > /dev/null

echo "Console user: $(stat -f %Su /dev/console)"
# The languages that choose those of Installer, which names the package in one.
user_languages=$(defaults read -g AppleLanguages 2> /dev/null | tr -d ' \n' || echo none)
root_languages=$(sudo defaults read -g AppleLanguages 2> /dev/null | tr -d ' \n' || echo none)
system_languages=$(defaults read /Library/Preferences/.GlobalPreferences AppleLanguages 2> /dev/null |
  tr -d ' \n' || echo none)
echo "Languages: $user_languages for $(id -un), $root_languages for root, $system_languages for the system"
sudo installer -pkg "$pkg" -target /
check_installed
for copy in "$HOME/Library/Audio/Plug-Ins/VST3/ADLplug-Next.vst3" "$HOME/Library/Audio/Plug-Ins/LV2/OPNplug-Next.lv2" \
            "$HOME/Applications/ADLplug-Next.app"; do
  if [ -e "$copy" ]; then
    echo "error: the installer left $copy, a copy put there by hand" >&2
    exit 1
  fi
done
echo "Everything is installed, and the copies put in place by hand are gone."

sudo installer -pkg "$pkg" -target /
check_installed
echo "Installing again installs the same."
