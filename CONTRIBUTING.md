<!--
SPDX-FileCopyrightText: 2026 Yuma Kakei <yumasansansan@gmail.com>
SPDX-License-Identifier: GPL-3.0-or-later

This file is part of ADLplug-Next. The SPDX lines name its copyright holder and its license, in the machine-readable form of the REUSE specification: the GNU General Public License, version 3 or any later version (LICENSES/GPL-3.0-or-later.txt).
-->

# Contributing to ADLplug-Next

English | [日本語](CONTRIBUTING.ja.md)

Bug reports, ideas and pull requests are welcome. This page says what the project asks of them. MUST, MUST NOT and SHOULD mean what RFC 2119 says they mean.

Everyone who takes part follows the [code of conduct](CODE_OF_CONDUCT.md).

## Languages

Issues, pull requests and discussions are written in English or in Japanese. Other languages are not accepted, since the maintainer cannot read them with confidence.

## Reporting a bug

Look through the existing issues first. A report helps most when it gives:

- the version shown in the About window, such as `2.1.33+20261129.1454.git6307a1d`;
- the operating system, and the DAW or other host with the plugin format (VST3, LV2, AU, AAX or standalone);
- the build: for x86-64 with AVX2 or with AVX-512, or for Apple Silicon, as the name of the downloaded file says;
- what you did, what you expected, and what happened instead;
- the project, bank or instrument file involved, when it can be shared.

A fault that could be exploited, such as a file that makes the plugin crash or read memory it should not, is reported privately rather than in an issue: by email to Yuma Kakei at yumasansansan@gmail.com, encrypted if need be with the OpenPGP key whose fingerprint is `6BA5 7BD3 DF9F A0AC 0975 B1FB A87C 68D2 712A E478`, from [yumakakei.jp](https://yumakakei.jp/.well-known/pgp-key.txt), [keys.openpgp.org](https://keys.openpgp.org/search?q=6BA57BD3DF9FA0AC0975B1FBA87C68D2712AE478) or [keyserver.ubuntu.com](https://keyserver.ubuntu.com/pks/lookup?search=0x6BA57BD3DF9FA0AC0975B1FBA87C68D2712AE478&fingerprint=on&op=index).

## Pull requests

- Build with the presets (see [Build instructions](README.md#build-instructions)): LLVM 22 or 23, with warnings as errors. Run the tests with `ctest`.
- CI builds every pull request on Windows, Linux and macOS, and runs the sanitizers, a minute of fuzzing, clang-tidy and `reuse lint`. A pull request is merged when all of it passes.
- A fault in JUCE or in a library under `thirdparty/` is fixed with a patch in `patches/`, listed in `cmake/Patches.cmake`, never by editing the submodule, and is reported to the project it came from.
- Every new file starts with SPDX lines that name its copyright holders and its license, as the other files do. Code written for ADLplug-Next is licensed under GPL-3.0-or-later; code taken from elsewhere stays in a file of its own, with its own notice.
- Commit messages are written in English, as the rest of the history is.

## Signed commits

Commits SHOULD be signed, with GPG or SSH, so that GitHub shows them as Verified. A pull request whose commits are all signed is merged as it is. One with an unsigned commit is closed, and the maintainer commits its changes again, signed, with you kept as their author.

## AI

You may use AI to write code, commit messages and pull requests. What you submit is yours all the same: you hold its copyright, you license it under GPL-3.0-or-later, and you answer for it as its author. Projects that refuse contributions written with AI mostly do so because the copyright of such code is unclear; here it is the contributor's, and these rules make that plain:

- A contribution MUST NOT say that AI was used for it. No AI model or tool is named as an author or co-author, as in a `Co-authored-by` line, and no commit, pull request or comment says it.
- Commits, pushes and pull requests MUST be made by a person, not by an AI agent. A signed commit is how a person shows that they made it and checked it.

## License

By contributing, you agree that your contribution is licensed under GPL-3.0-or-later, the license of ADLplug-Next's own code (see [License](README.md#license)).
