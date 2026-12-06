#!/usr/bin/env bash
# SPDX-FileCopyrightText: 2026 Yuma Kakei <yumasansansan@gmail.com>
# SPDX-License-Identifier: GPL-3.0-or-later
#
# This file is part of ADLplug-Next. The SPDX lines name its copyright holder
# and its license, in the machine-readable form of the REUSE specification: the
# GNU General Public License, version 3 or any later version
# (LICENSES/GPL-3.0-or-later.txt).
#
#   ci/installer-windows.sh <artifacts> <directory>
#
# Makes the installer of ADLplug-Next and OPNplug-Next for Windows
# (installer/windows/ADLplug-Next.iss) from the packs of ci/package.sh under
# <artifacts>, windows-x86_64-avx2-<chip>.tar and
# windows-x86_64-avx512-<chip>.tar of both chips, as
# <directory>/windows-x86_64-setup.exe, which ci/publish.sh names after the
# version. CI runs it on Windows (.github/workflows/ci.yml), after ci/setup.sh,
# whose Clang and LLD build the installer's cpu-level.exe.
#
# It fetches two things. Inno Setup 7, which compiles the installer, at its
# latest release, checked by its SHA-256, which GitHub lists as the release
# asset's digest: to move to a newer release, change the values below. And the
# Visual C++ Redistributable that the installer carries, at its latest, from the
# link that Microsoft keeps for the latest one, so that the plugins never come
# with an older runtime than Microsoft offers; what that link gives changes, so
# it is checked by its Authenticode signature, which has to be valid and
# Microsoft's, rather than by a SHA-256.
#
# Then it tests the installer on this runner, as Administrator, without a
# window:
#  - cpu-level.exe says what the runner's processor reports (AVX-512 or not);
#  - a silent installation of everything installs the builds that cpu-level.exe
#    chose, each plugin the same as its pack, deletes the copies put in the
#    places of the user's own beforehand and what was left over in a plugin's
#    own place, makes the shortcuts in the folder Yuma Kakei of the Start menu,
#    writes one entry of installed apps, in the registry's 64-bit view, and
#    leaves the runner's Visual C++ Redistributable if it is the version that
#    Setup carries or a newer one, or installs the one it carries if not;
#  - installing again with /BUILD=avx2, where the registry says the runner's
#    Visual C++ Redistributable is a build older than Setup's, installs the
#    builds for AVX2, runs vc_redist.x64.exe, which has to end with what Setup
#    takes for success, and leaves one entry still;
#  - uninstalling removes all of it, the entry and the shortcuts too.
set -euo pipefail

inno_version=7.1.1
inno_installer=innosetup-$inno_version-x64.exe
inno_url=https://github.com/jrsoftware/issrc/releases/download/is-${inno_version//./_}/$inno_installer
inno_sha256=8a5a6711c3766a6e5fb74f280ba0e3551e719ce94538d901fdbd1f8f9920b3f0
vc_redist_url=https://aka.ms/vc14/vc_redist.x64.exe

artifacts=$1
out=$2
repository=$(pwd)
mkdir -p "$out"
out=$(cd "$out" && pwd)
work=$(cygpath --unix "$RUNNER_TEMP")/installer
rm -rf "$work"
mkdir -p "$work"
stage=$work/stage

win() {  # path
  cygpath --windows "$1"
}

# A Windows program with options that start with a slash, which MSYS would
# take for paths and convert.
windows_options() {  # program argument...
  MSYS2_ARG_CONV_EXCL='*' "$@"
}

fetch() {  # url file
  curl --fail --location --silent --show-error --retry 3 --retry-all-errors --output "$2" "$1"
}

# The packs, both chips of each instruction set in one directory.
for build in avx2 avx512; do
  mkdir -p "$stage/$build"
  for chip in adl opn; do
    packs=("$artifacts"/*/"windows-x86_64-$build-$chip.tar")
    if [ ! -f "${packs[0]}" ]; then
      echo "error: $artifacts has no windows-x86_64-$build-$chip.tar" >&2
      exit 1
    fi
    tar -xf "${packs[0]}" -C "$stage/$build"
  done
done
{ read -r version; read -r display; } < "$stage/avx2/version.txt"
if ! cmp -s "$stage/avx2/version.txt" "$stage/avx512/version.txt"; then
  echo "error: the packs for AVX2 and for AVX-512 are of different versions" >&2
  exit 1
fi
echo "Version $display"

# cpu-level.exe, for plain x86-64 and without a C runtime
# (installer/windows/cpu-level.c), with an import library of the three
# functions of kernel32 that it calls.
printf 'LIBRARY kernel32.dll\nEXPORTS\nGetStdHandle\nWriteFile\nExitProcess\n' > "$work/kernel32.def"
llvm-dlltool -m i386:x86-64 -d "$(win "$work/kernel32.def")" -l "$(win "$work/kernel32.lib")"
clang --target=x86_64-pc-windows-msvc -std=c23 -O2 -march=x86-64 -ffreestanding -fno-stack-protector \
  -mno-stack-arg-probe -Wall -Wextra -Wpedantic -Wconversion -Wshadow -Wmissing-prototypes -Werror \
  -c "$(win "$repository/installer/windows/cpu-level.c")" -o "$(win "$work/cpu-level.obj")"
windows_options lld-link /nologo /nodefaultlib /entry:start /subsystem:console \
  "/out:$(win "$stage/cpu-level.exe")" "$(win "$work/cpu-level.obj")" "$(win "$work/kernel32.lib")"

# What it says of this runner, against what the processor reports: the runtime
# of Git for Windows, whose shell this is, lists it in /proc/cpuinfo.
set +e
level_text=$("$stage/cpu-level.exe")
level=$?
set -e
grep -m 1 '^model name' /proc/cpuinfo || true
echo "cpu-level.exe: ${level_text%$'\r'} (exit code $level)"
flags=" $(grep -m 1 '^flags' /proc/cpuinfo | cut -d : -f 2) "
expected=4
for feature in avx512f avx512bw avx512cd avx512dq avx512vl; do
  if [[ $flags != *" $feature "* ]]; then
    expected=3
  fi
done
if [ "$level" -ne "$expected" ]; then
  echo "error: cpu-level.exe exited with $level where the processor's flags make it $expected" >&2
  exit 1
fi
build_here=avx2
if [ "$level" -eq 4 ]; then
  build_here=avx512
fi

# Inno Setup.
fetch "$inno_url" "$work/$inno_installer"
actual=$(sha256sum "$work/$inno_installer")
actual=${actual%% *}
if [ "$actual" != "$inno_sha256" ]; then
  echo "error: $inno_installer has SHA-256 $actual, expected $inno_sha256" >&2
  exit 1
fi
windows_options "$work/$inno_installer" /VERYSILENT /SUPPRESSMSGBOXES /NORESTART /SP- \
  "/DIR=$(win "$work/inno")" "/LOG=$(win "$work/inno-setup.log")"
iscc=$work/inno/ISCC.exe
"$iscc" --version

# The Visual C++ Redistributable, and its version.
fetch "$vc_redist_url" "$stage/vc_redist.x64.exe"
vc_redist_version=$(powershell -NoProfile -NonInteractive -Command "
  \$ErrorActionPreference = 'Stop'
  \$path = '$(win "$stage/vc_redist.x64.exe")'
  \$signature = Get-AuthenticodeSignature -LiteralPath \$path
  \$subject = \$signature.SignerCertificate.Subject
  if (\$signature.Status -ne 'Valid' -or \$subject -notmatch '(^|, )CN=Microsoft Corporation(,|\$)' -or
      \$subject -notmatch '(^|, )O=Microsoft Corporation(,|\$)') {
    [Console]::Error.WriteLine(\"error: vc_redist.x64.exe is not signed by Microsoft: \$(\$signature.Status), \$subject\")
    exit 1
  }
  \$info = (Get-Item -LiteralPath \$path).VersionInfo
  '{0}.{1}.{2}.{3}' -f \$info.FileMajorPart, \$info.FileMinorPart, \$info.FileBuildPart, \$info.FilePrivatePart
" | tr -d '\r')
echo "Visual C++ Redistributable $vc_redist_version, signed by Microsoft"

# The installer.
(cd installer/windows && windows_options "$iscc" /Q "/DStage=$(win "$stage")" \
  "/DVCRedistVersion=$vc_redist_version" "/DVersion=$version" "/DDisplay=$display" \
  "/DOutput=$(win "$out")" /DOutputName=windows-x86_64-setup ADLplug-Next.iss)
setup=$out/windows-x86_64-setup.exe
ls -l "$setup"
sha256sum "$setup"

# The test. The runtime of Git for Windows gives this shell a few Windows
# variables under names in capitals, PROGRAMFILES and COMMONPROGRAMFILES among
# them, and the rest as Windows spells them, ProgramData too: cygpath names the
# Start menu of all users instead.
program_files=$(cygpath --unix "$PROGRAMFILES")
common_files=$(cygpath --unix "$COMMONPROGRAMFILES")
start_menu="$(cygpath --unix --allusers --smprograms)/Yuma Kakei"
user_vst3="$(cygpath --unix "$LOCALAPPDATA")/Programs/Common/VST3"
user_lv2="$(cygpath --unix "$APPDATA")/LV2"
uninstall_key='HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall'
runtime_key='HKLM\SOFTWARE\Microsoft\VisualStudio\14.0\VC\Runtimes\x64'

run_setup() {  # log argument...
  local log=$1
  shift
  windows_options "$setup" /VERYSILENT /SUPPRESSMSGBOXES /NORESTART "/LOG=$(win "$log")" "$@"
  grep -E 'cpu-level.exe exited|Installing the builds|Visual C\+\+ Redistributable|vc_redist|Deleting, as the user|deletion exited' "$log" || true
}

# The keys of installed apps named ADLplug-Next in a view of the registry.
entries() {  # 64|32
  windows_options reg query "$uninstall_key" /s /f ADLplug-Next /d /e "/reg:$1" 2> /dev/null |
    tr -d '\r' | grep -c '^HKEY_' || true
}

check_installed() {  # build
  local build=$1 plugin
  for plugin in ADLplug-Next OPNplug-Next; do
    diff -r "$stage/$build/$plugin.vst3" "$common_files/VST3/$plugin.vst3"
    diff -r "$stage/$build/$plugin.lv2" "$common_files/LV2/$plugin.lv2"
    diff -r "$stage/$build/$plugin.aaxplugin" "$common_files/Avid/Audio/Plug-Ins/$plugin.aaxplugin"
    cmp "$stage/$build/$plugin.exe" "$program_files/ADLplug-Next/$plugin.exe"
    cmp "$stage/avx2/$plugin-banks.txt" "$program_files/ADLplug-Next/$plugin-banks.txt"
    if [ ! -f "$start_menu/$plugin.lnk" ]; then
      echo "error: there is no shortcut to $plugin in the Start menu" >&2
      exit 1
    fi
  done
  # The texts are those of the packs for AVX2, whichever builds are installed.
  diff -r "$stage/avx2/licenses" "$program_files/ADLplug-Next/licenses"
  local count64 count32
  count64=$(entries 64)
  count32=$(entries 32)
  if [ "$count64" -ne 1 ] || [ "$count32" -ne 0 ]; then
    echo "error: installed apps list ADLplug-Next $count64 times in the 64-bit view and $count32 in the 32-bit one, not once" >&2
    exit 1
  fi
  echo "The builds for $build are installed, with one entry of installed apps."
}

# A DWORD value in the registry's 64-bit view, in decimal.
dword() {  # key name
  local line
  line=$(windows_options reg query "$1" /v "$2" /reg:64 | tr -d '\r' | grep -E "^ +$2 +REG_DWORD +0x")
  printf '%d\n' "${line##* }"
}

# The version of the Visual C++ Redistributable that the system has, where
# Microsoft's installers of it write it and Setup reads it, or nothing.
runtime_version() {
  if windows_options reg query "$runtime_key" /v Installed /reg:64 > /dev/null 2>&1 &&
     [ "$(dword "$runtime_key" Installed)" -eq 1 ]; then
    echo "$(dword "$runtime_key" Major).$(dword "$runtime_key" Minor).$(dword "$runtime_key" Bld).$(dword "$runtime_key" Rbld)"
  fi
}

# Writes a version there.
write_runtime_version() {  # major.minor.build.revision
  local name values
  IFS=. read -r -a values <<< "$1"
  for name in Major Minor Bld Rbld; do
    windows_options reg add "$runtime_key" /v "$name" /t REG_DWORD /d "${values[0]}" /f /reg:64 > /dev/null
    values=("${values[@]:1}")
  done
}

# Whether version $1 is $2 or newer.
newer_or_same() {  # a b
  [ "$(printf '%s\n' "$1" "$2" | sort -V | head -n 1)" = "$2" ]
}

# What Setup did with the Visual C++ Redistributable that it carries, by its
# log: left the system's, or ran vc_redist.x64.exe, which has to end with what
# Setup takes for success, 0, 1638 (the system has a newer one) or 3010 (it
# needs a restart).
check_runtime() {  # log left|ran
  local code
  code=$(tr -d '\r' < "$1" | sed -n 's/.*vc_redist\.x64\.exe exited with \(-\{0,1\}[0-9]\{1,\}\).*/\1/p')
  case $2:$code in
    left:)
      echo "Setup left the Visual C++ Redistributable of the runner."
      ;;
    left:*)
      echo "error: Setup ran vc_redist.x64.exe, which exited with $code, though the runner had its version or a newer one" >&2
      exit 1
      ;;
    ran:0 | ran:1638 | ran:3010)
      echo "Setup ran vc_redist.x64.exe, which exited with $code."
      ;;
    ran:)
      echo "error: Setup did not run vc_redist.x64.exe, though the runner's Visual C++ Redistributable was older" >&2
      exit 1
      ;;
    *)
      echo "error: vc_redist.x64.exe exited with $code" >&2
      exit 1
      ;;
  esac
}

# Copies put in place by hand: in the places of the user's own, and something
# left over in a plugin's own place.
mkdir -p "$user_lv2/ADLplug-Next.lv2" "$user_vst3/OPNplug-Next.vst3" "$common_files/VST3/ADLplug-Next.vst3"
echo old > "$user_lv2/ADLplug-Next.lv2/manifest.ttl"
echo old > "$user_vst3/OPNplug-Next.vst3/desktop.ini"
echo old > "$common_files/VST3/ADLplug-Next.vst3/left-over.txt"

# Setup has to leave the runner's Visual C++ Redistributable if it is the
# version that Setup carries or a newer one, and to install the one it carries
# if not.
runner_runtime=$(runtime_version)
runtime_expected=ran
if [ -n "$runner_runtime" ] && newer_or_same "$runner_runtime" "$vc_redist_version"; then
  runtime_expected=left
fi
echo "Visual C++ Redistributable: ${runner_runtime:-none} on the runner, $vc_redist_version in Setup"

run_setup "$work/install.log"
check_installed "$build_here"
check_runtime "$work/install.log" "$runtime_expected"
for copy in "$user_lv2/ADLplug-Next.lv2" "$user_vst3/OPNplug-Next.vst3"; do
  if [ -e "$copy" ]; then
    echo "error: Setup left $copy, a copy put there by hand" >&2
    exit 1
  fi
done

# Installing again, where the runner's Visual C++ Redistributable looks a build
# older than the one Setup carries, has to run vc_redist.x64.exe: the version
# that the registry says is written so, and put back afterwards.
runner_runtime=$(runtime_version)
IFS=. read -r carried_major carried_minor carried_build carried_revision <<< "$vc_redist_version"
write_runtime_version "$carried_major.$carried_minor.$((carried_build - 1)).$carried_revision"
run_setup "$work/install-avx2.log" /BUILD=avx2
check_installed avx2
check_runtime "$work/install-avx2.log" ran
echo "After vc_redist.x64.exe, the registry says $(runtime_version); it is put back to $runner_runtime."
write_runtime_version "$runner_runtime"

windows_options "$program_files/ADLplug-Next/unins000.exe" /VERYSILENT /SUPPRESSMSGBOXES /NORESTART \
  "/LOG=$(win "$work/uninstall.log")"
# The uninstaller runs a copy of itself and may return before that copy ends.
for _ in $(seq 120); do
  if [ ! -e "$program_files/ADLplug-Next" ]; then
    break
  fi
  sleep 1
done
for left in "$program_files/ADLplug-Next" "$start_menu" \
            "$common_files/VST3/ADLplug-Next.vst3" "$common_files/VST3/OPNplug-Next.vst3" \
            "$common_files/LV2/ADLplug-Next.lv2" "$common_files/LV2/OPNplug-Next.lv2" \
            "$common_files/Avid/Audio/Plug-Ins/ADLplug-Next.aaxplugin" \
            "$common_files/Avid/Audio/Plug-Ins/OPNplug-Next.aaxplugin"; do
  if [ -e "$left" ]; then
    echo "error: the uninstallation left $left" >&2
    exit 1
  fi
done
if [ "$(entries 64)" -ne 0 ]; then
  echo "error: the uninstallation left the entry of installed apps" >&2
  exit 1
fi
echo "The uninstallation removed everything."
