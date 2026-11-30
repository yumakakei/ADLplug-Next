#!/usr/bin/env bash
# SPDX-FileCopyrightText: 2026 Yuma Kakei <yumasansansan@gmail.com>
# SPDX-License-Identifier: GPL-3.0-or-later
#
# This file is part of ADLplug-Next. The SPDX lines name its copyright holder
# and its license, in the machine-readable form of the REUSE specification: the
# GNU General Public License, version 3 or any later version
# (LICENSES/GPL-3.0-or-later.txt).
#
#   ci/source-archive.sh <archive.tar.xz> <top directory>
#
# Writes an archive of the sources of the commit checked out, the submodules
# included, every file under <top directory>. A release carries it (the release
# job of .github/workflows/ci.yml): GitHub's own archives of a tag leave the
# submodules out, and the binaries are built from them as much as from this
# repository, so that the sources of what a release holds come with it, whatever
# becomes of the repositories the submodules are fetched from.
#
# Each file is as the commits have it, whatever the working trees hold: the
# patches of patches/ are not applied, and CMake applies them when it configures
# the unpacked sources, as it does in a checkout (cmake/Patches.cmake). The
# submodules are those the build checks out, the ones .gitmodules names; the
# submodules of a submodule, MediaPerch's and OPN2 Bank Editor's, are not part of
# the build and are left out. Each submodule has to be checked out at the commit
# that the commit names, which this checks.
#
# The archive is a GNU tar, compressed with xz on four threads, which keeps the
# memory xz takes to a few gigabytes.
set -euo pipefail

archive=$1
top=$2
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

git archive --format=tar --prefix="$top/" -o "$work/sources.tar" HEAD

mapfile -t paths < <(git config --file .gitmodules --get-regexp '^submodule\..*\.path$' | cut -d' ' -f2)
if [ ${#paths[@]} -eq 0 ]; then
  echo "error: .gitmodules names no submodule" >&2
  exit 1
fi
for path in "${paths[@]}"; do
  named=$(git rev-parse "HEAD:$path")
  checked_out=$(git -C "$path" rev-parse HEAD)
  if [ "$named" != "$checked_out" ]; then
    echo "error: $path is checked out at $checked_out, and the commit names $named" >&2
    exit 1
  fi
  git -C "$path" archive --format=tar --prefix="$top/$path/" -o "$work/submodule.tar" HEAD
  tar --concatenate --file="$work/sources.tar" "$work/submodule.tar"
  echo "== $path at $named"
done

xz -T4 -9 -c "$work/sources.tar" > "$archive"
echo "== $archive: $(tar -tJf "$archive" | wc -l) entries, $(du -h "$archive" | cut -f1)"
