#!/usr/bin/env bash
# SPDX-FileCopyrightText: 2026 Yuma Kakei <yumasansansan@gmail.com>
# SPDX-License-Identifier: GPL-3.0-or-later
#
# This file is part of ADLplug-Next. The SPDX lines name its copyright holder
# and its license, in the machine-readable form of the REUSE specification: the
# GNU General Public License, version 3 or any later version
# (LICENSES/GPL-3.0-or-later.txt).
#
#   ci/publish.sh fuzzing
#   ci/publish.sh assemble <artifacts> <assets> <notes>
#   ci/publish.sh release <assets> <notes>
#   ci/publish.sh draft <assets> <notes>
#
# The publish job of CI on a push to main, and its release job on the push of a
# tag v<version> (.github/workflows/ci.yml).
#
# fuzzing stops the release while the daily fuzzing fails: the last run of
# .github/workflows/fuzz.yml on main that passed or failed decides, and a
# release goes out only when it passed or there has been none. A run that was
# cancelled or skipped decides nothing, and neither does one that never fuzzed.
# When gh cannot tell, the release waits as well.
#
# assemble first checks that <artifacts> has every pack and package the release
# is made of, for both chips: the archives of Windows and Linux for AVX2 and for
# AVX-512, that of macOS, and the deb and rpm packages for AVX2 and for AVX-512;
# and the installers, for Windows, which holds both chips for both instruction
# sets (ci/installer-windows.sh), and for macOS (ci/installer-macos.sh).
# A job that makes some fails when it has none to keep, except the jobs of
# AVX-512, which end without any when none of their tries found a runner with
# AVX-512 (.github/workflows/ci.yml); and a release without them would say
# nothing of what it lacks. For a tag, it checks that the tag names the version
# its commit holds (cmake/Version.cmake: v2.2.0 for 2.2.0), that the version is
# a release's, an even minor number other than 0 with an even patch number,
# shown as it is, and that docs/release-notes/<version>.md is there. Then it
# merges the packs of both chips that ci/package.sh made into one archive for
# each system and instruction set, ADLplug-Next-<version>-<system>.zip or
# .tar.xz, where <version> is the version to show with dashes for its + and the
# dot before git. With the installers, named the same way
# (ADLplug-Next-<version>-windows-x86_64-setup.exe and
# ADLplug-Next-<version>-macos-arm64.pkg), the deb and rpm packages of
# ci/package.sh and ci/package-rpm.sh, and an archive of the sources with the
# submodules, ADLplug-Next-<version>-source.tar.xz (ci/source-archive.sh), the
# archives go into <assets>, which SHA256SUMS lists. The notes, written to
# <notes>, give for the Nightly the version, the commit and the commits since
# the tag nightly, and for a release the notes of
# docs/release-notes/<version>.md (but for the comment at their top, which
# names their license), the version and the commit;
# then, for both, the files, how to check them (SHA256SUMS, the attestations
# that the publish and release jobs make, and for a release SHA256SUMS.sig, which
# the maintainer signs and adds by hand before publishing the draft), the
# requirements and the cautions.
#
# release replaces the pre-release "Nightly" with those, with gh and the token of
# the job. The new Nightly is made in full first, as a draft under a tag name of
# its own, nightly-<run>-<attempt>; only then are the old release and the tag
# nightly deleted, and the draft takes the tag nightly and is published, which
# puts the tag on the commit built ($GITHUB_SHA). A draft has no tag until it is
# published, so a run that fails while it makes its draft, as one did on
# 2026-11-30 with an HTTP 403 from GitHub after it had deleted the old Nightly,
# leaves the old Nightly and its tag as they were. Drafts that runs which failed
# later than that left behind are deleted by the next run.
#
# draft makes the release of the tag from those, as a draft, which only the
# maintainer sees until they read it and publish it by hand. A draft of the same
# tag that an earlier run left is replaced; a release that is published already
# is left as it is, and the job fails. The tag stays as it was pushed.
set -euo pipefail

homepage=$GITHUB_SERVER_URL/$GITHUB_REPOSITORY

# The tag of the release this run is for, if it is for one.
tag=""
case ${GITHUB_REF:-} in
  refs/tags/v*) tag=${GITHUB_REF#refs/tags/} ;;
esac

assemble() {  # artifacts assets notes
  local artifacts=$1 assets=$2 notes=$3
  local work
  work=$(mktemp -d)
  mkdir -p "$assets"
  assets=$(cd "$assets" && pwd)

  local missing=() label chip package pattern
  for label in windows-x86_64-avx2 windows-x86_64-avx512 linux-x86_64-avx2 linux-x86_64-avx512 macos-arm64; do
    for chip in adl opn; do
      if ! compgen -G "$artifacts/*/$label-$chip.tar" > /dev/null; then
        missing+=("$label-$chip.tar")
      fi
    done
  done
  local installer
  for installer in windows-x86_64-setup.exe macos-arm64.pkg; do
    if ! compgen -G "$artifacts/*/$installer" > /dev/null; then
      missing+=("$installer")
    fi
  done
  for package in adlplug-next opnplug-next; do
    for pattern in "${package}_*_amd64v3.deb" "${package}_*_amd64v4.deb" \
                   "$package-*.x86_64_v3.rpm" "$package-*.x86_64_v4.rpm"; do
      if ! compgen -G "$artifacts/*/$pattern" > /dev/null; then
        missing+=("$pattern")
      fi
    done
  done
  if [ ${#missing[@]} -gt 0 ]; then
    echo "error: $artifacts lacks what the release is made of, and no Nightly goes out without it:" >&2
    printf '  %s\n' "${missing[@]}" >&2
    exit 1
  fi

  shopt -s nullglob
  local packs=("$artifacts"/*/*.tar)

  # Each pack is <system>-<machine>-<chip>.tar; both chips go into one directory.
  local pack base label version display
  for pack in "${packs[@]}"; do
    base=$(basename "$pack" .tar)
    label=${base%-*}
    mkdir -p "$work/$label"
    tar -xf "$pack" -C "$work/$label"
    { read -r version; read -r display; } < "$work/$label/version.txt"
    rm "$work/$label/version.txt"
  done

  local release_notes=""
  if [ -n "$tag" ]; then
    local minor patch
    if [ "$tag" != "v$version" ]; then
      echo "error: the tag $tag names another version than its commit holds, $version (cmake/Version.cmake)" >&2
      exit 1
    fi
    IFS=. read -r _ minor patch <<< "$version"
    if [ "$minor" -eq 0 ] || [ $((minor % 2)) -ne 0 ] || [ $((patch % 2)) -ne 0 ] ||
       [ "$display" != "$version" ]; then
      echo "error: $display is no version of a release, which has an even minor number other than 0 and an even patch number, and is shown as it is" >&2
      exit 1
    fi
    release_notes=docs/release-notes/$version.md
    if [ ! -f "$release_notes" ]; then
      echo "error: $release_notes, the notes of the release, is not there" >&2
      exit 1
    fi
  fi

  local file_version=${display/+/-}
  file_version=${file_version/.git/-git}

  local directory top
  for directory in "$work"/*/; do
    label=$(basename "$directory")
    top=ADLplug-Next-$file_version-$label
    mv "$work/$label" "$work/$top"
    case $label in
      linux-*) tar -C "$work" -cJf "$assets/$top.tar.xz" "$top" ;;
      *) (cd "$work" && zip -q -r -y -X "$assets/$top.zip" "$top") ;;
    esac
  done

  for installer in "$artifacts"/*/windows-x86_64-setup.exe "$artifacts"/*/macos-arm64.pkg; do
    cp "$installer" "$assets/ADLplug-Next-$file_version-$(basename "$installer")"
  done
  local package
  for package in "$artifacts"/*/*.deb "$artifacts"/*/*.rpm; do
    cp "$package" "$assets/"
  done
  # The sources of the binaries, the submodules among them.
  bash "$(dirname "$0")/source-archive.sh" \
    "$assets/ADLplug-Next-$file_version-source.tar.xz" "ADLplug-Next-$file_version"
  (cd "$assets" && sha256sum -- * > SHA256SUMS)

  local previous
  {
    if [ -n "$release_notes" ]; then
      # The notes of the release, without the comment at their top and the blank
      # lines after it.
      awk 'NR == 1 && /^<!--/ { comment = 1 } comment { if (/-->/) comment = 0; next } { print }' \
        "$release_notes" | sed '/./,$!d'
      echo
      echo "Version \`$version\`, from commit [${GITHUB_SHA:0:7}]($homepage/commit/$GITHUB_SHA) ([run]($homepage/actions/runs/$GITHUB_RUN_ID))."
    else
      previous=$(git ls-remote origin refs/tags/nightly | cut -f 1)
      echo "Development builds of ADLplug-Next and OPNplug-Next, version \`$display\`,"
      echo "from commit [${GITHUB_SHA:0:7}]($homepage/commit/$GITHUB_SHA) ([run]($homepage/actions/runs/$GITHUB_RUN_ID))."
      echo
      echo "## Changes"
      echo
      if [ -n "$previous" ] && git merge-base --is-ancestor "$previous" "$GITHUB_SHA" 2> /dev/null; then
        if [ "$previous" = "$GITHUB_SHA" ]; then
          echo "None since the last Nightly."
        else
          git log --first-parent --format="- %s ([%h]($homepage/commit/%H))" "$previous..$GITHUB_SHA"
        fi
      else
        git log --first-parent --max-count 20 --format="- %s ([%h]($homepage/commit/%H))" "$GITHUB_SHA"
      fi
    fi
    echo
    cat << 'EOF'
## Files

- `*-windows-x86_64-setup.exe`: the installer for Windows 11 or later, of VST3, LV2, AAX and standalone; it installs the builds for AVX-512 or for AVX2 as the processor has, and the Visual C++ Redistributable.
- `*-windows-x86_64-avx2.zip`: VST3, LV2, AAX and standalone, for Windows 11 or later.
- `*-linux-x86_64-avx2.tar.xz`: VST3, LV2 and standalone, for Linux.
- `*-macos-arm64.pkg`: the installer for macOS 26 or later on Apple Silicon (M1 and later), of VST3, AU, LV2, AAX and standalone, for every user of the Mac.
- `*-macos-arm64.zip`: VST3, AU, LV2, AAX and standalone, for macOS 26 or later on Apple Silicon (M1 and later).
- `adlplug-next_*_amd64v3.deb`, `opnplug-next_*_amd64v3.deb`: packages for Ubuntu 26.04 or later.
- `adlplug-next-*.x86_64_v3.rpm`, `opnplug-next-*.x86_64_v3.rpm`: packages for RHEL and AlmaLinux 10 or later and openSUSE.
- `*-windows-x86_64-avx512.zip`, `*-linux-x86_64-avx512.tar.xz`, `*_amd64v4.deb`, `*.x86_64_v4.rpm`: the same, for processors with AVX-512.
- `*-source.tar.xz`: the sources these were built from, the submodules included, as their commits have them; CMake applies the patches of `patches/` when it configures them.
- `SHA256SUMS`: the SHA-256 of every file.

Each archive and package has the licenses of the binaries, and each plugin the terms of its instrument banks.

## Checking the files

EOF
    echo "- \`sha256sum -c --ignore-missing SHA256SUMS\` checks the files you downloaded against SHA256SUMS."
    echo "- \`gh attestation verify <file> --repo $GITHUB_REPOSITORY\` checks that the file was built by the CI of this repository; the attestation names the commit and the run."
    if [ -n "$release_notes" ]; then
      echo "- \`SHA256SUMS.sig\` is SHA256SUMS signed by Yuma Kakei with the OpenPGP key \`6BA5 7BD3 DF9F A0AC 0975 B1FB A87C 68D2 712A E478\`, from [yumakakei.jp](https://yumakakei.jp/.well-known/pgp-key.txt), [keys.openpgp.org](https://keys.openpgp.org/search?q=6BA57BD3DF9FA0AC0975B1FBA87C68D2712AE478) or [keyserver.ubuntu.com](https://keyserver.ubuntu.com/pks/lookup?search=0x6BA57BD3DF9FA0AC0975B1FBA87C68D2712AE478&fingerprint=on&op=index). With the key imported, \`gpg --verify SHA256SUMS.sig SHA256SUMS\` checks it."
    fi
    echo
    cat << 'EOF'
## Requirements and cautions

- Every x86-64 build needs a processor with AVX2 (x86-64-v3): Intel Haswell, AMD Zen or later. The AVX-512 builds (`x86_64-avx512`, `amd64v4`, `x86_64_v4`) need AVX-512 as well (x86-64-v4: AVX-512 F, BW, CD, DQ and VL), which Intel's Core processors of Ice Lake, Tiger Lake and Rocket Lake have, as do most of Intel's server processors since Skylake-SP and AMD's since Zen 4; Intel's Core processors from Alder Lake to Arrow Lake do not. A host that loads a build on a processor without what it needs crashes, even while it scans for plugins.
- Windows needs the [Microsoft Visual C++ Redistributable](https://learn.microsoft.com/en-us/cpp/windows/latest-supported-vc-redist) (x64). The installer carries the latest at the time it was built, and installs it unless the system has that version or a newer one; with the zip archives, install it yourself.
- The installers delete, before they install a plugin or a program, what is in its place, and the copies of it in the user's own places, which a host would find as well: `%LOCALAPPDATA%\Programs\Common\VST3` and `%APPDATA%\LV2` on Windows, `~/Library/Audio/Plug-Ins` and `~/Applications` on macOS.
- On Linux, the user interface runs on X11: Xwayland in a Wayland session.
- The macOS files are not notarized. macOS refuses to open the installer at first: then choose Open Anyway in System Settings, Privacy & Security, and what it installs needs nothing more. From the zip archive, remove the quarantine before use, for example `xattr -dr com.apple.quarantine ADLplug-Next.vst3`.
- The AAX plugins have no PACE signature, so only Pro Tools Developer loads them.
- The deb packages are for Ubuntu. Debian's dpkg does not know `Architecture-Variant`, so it would install the `amd64v3` and `amd64v4` packages on any processor.
- LV2 has no major version, so an LV2 host takes a bundle of the builds numbered 1.99.N, as those before 2.1.0 were, for a newer version than any 2.x: remove any 1.99.N bundle of ADLplug-Next or OPNplug-Next that you installed by hand.
EOF
    if [ -z "$release_notes" ]; then
      echo "- These builds are replaced by the next Nightly. An odd minor version marks a development version."
    fi
  } > "$notes"
  cat "$notes"
  ls -l "$assets"
}

release() {  # assets notes
  local assets=$1 notes=$2
  local display
  display=$(sed -n 's/^Development builds of ADLplug-Next and OPNplug-Next, version `\(.*\)`,$/\1/p' "$notes")
  local draft_tag=nightly-$GITHUB_RUN_ID-${GITHUB_RUN_ATTEMPT:-1}

  # The drafts of earlier runs that failed after making theirs.
  local stale
  while read -r stale; do
    [ -n "$stale" ] || continue
    gh release delete "$stale" --repo "$GITHUB_REPOSITORY" --yes
  done < <(gh release list --repo "$GITHUB_REPOSITORY" --limit 100 --json tagName,isDraft \
             --jq '.[] | select(.isDraft and (.tagName | startswith("nightly-"))) | .tagName')

  gh release create "$draft_tag" --repo "$GITHUB_REPOSITORY" --draft --prerelease \
    --target "$GITHUB_SHA" --title "Nightly $display" --notes-file "$notes" "$assets"/*

  gh release delete nightly --repo "$GITHUB_REPOSITORY" --yes 2> /dev/null || true
  gh api --method DELETE "repos/$GITHUB_REPOSITORY/git/refs/tags/nightly" 2> /dev/null || true
  gh release edit "$draft_tag" --repo "$GITHUB_REPOSITORY" --tag nightly --target "$GITHUB_SHA" \
    --draft=false
}

draft() {  # assets notes
  local assets=$1 notes=$2
  if [ -z "$tag" ]; then
    echo "error: a draft is made for the push of a tag v<version>, and ${GITHUB_REF:-nothing} is none" >&2
    exit 1
  fi
  local state
  state=$(gh release view "$tag" --repo "$GITHUB_REPOSITORY" --json isDraft --jq .isDraft 2> /dev/null || true)
  case $state in
    true)
      gh release delete "$tag" --repo "$GITHUB_REPOSITORY" --yes
      ;;
    false)
      echo "error: the release $tag is published already, and stays as it is" >&2
      exit 1
      ;;
  esac
  gh release create "$tag" --repo "$GITHUB_REPOSITORY" --draft --verify-tag \
    --title "ADLplug-Next ${tag#v}" --notes-file "$notes" "$assets"/*
}

fuzzing() {
  local last
  # Only a run that fuzzed has a say. The fuzzing workflow is started by its
  # schedule or by hand, and a run of it on a push is what GitHub writes down
  # when it cannot read the workflow file itself: such a run has no jobs, fuzzed
  # nothing, and would otherwise hold back every Nightly until the next fuzzing.
  last=$(gh run list --repo "$GITHUB_REPOSITORY" --workflow fuzz.yml --branch main \
    --status completed --limit 20 --json conclusion,event,url \
    --jq '[.[] | select(.event == "schedule" or .event == "workflow_dispatch")
               | select(.conclusion == "success" or .conclusion == "failure")][0] // empty | "\(.conclusion) \(.url)"')
  case $last in
    "")
      echo "The daily fuzzing has not finished a run yet."
      ;;
    success\ *)
      echo "The daily fuzzing passed its last run: ${last#success }"
      ;;
    *)
      echo "error: the daily fuzzing failed its last run, and no Nightly goes out until a run passes: ${last#* }" >&2
      exit 1
      ;;
  esac
}

case ${1:-} in
  fuzzing) fuzzing ;;
  assemble) assemble "$2" "$3" "$4" ;;
  release) release "$2" "$3" ;;
  draft) draft "$2" "$3" ;;
  *) echo "usage: ci/publish.sh fuzzing | assemble <artifacts> <assets> <notes> | release <assets> <notes> | draft <assets> <notes>" >&2; exit 2 ;;
esac
