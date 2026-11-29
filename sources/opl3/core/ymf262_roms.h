// SPDX-FileCopyrightText: 2026 Yuma Kakei <yumasansansan@gmail.com>
// SPDX-License-Identifier: GPL-3.0-or-later
//
// This file is part of ADLplug-Next. The SPDX lines name its copyright holder
// and its license, in the machine-readable form of the REUSE specification: the
// GNU General Public License, version 3 or any later version
// (LICENSES/GPL-3.0-or-later.txt).
//
// The two ROMs of the YMF262 (OPL3), as the functions they tabulate give them:
// the logarithm of a quarter of a sine,
//
//     logsin_rom[i] = round(-log2(sin((i + 1/2) pi / 512)) * 256),
//
// and the power of two that undoes it,
//
//     exp_rom[i] = round((2^((255 - i) / 256) - 1) * 1024).
//
// No value before the rounding comes within 0.0003 of a half, which is far more
// than binary64 can be out in working them out, so no rounding rule decides
// them (the unit test opl3_core_roms works them out again). They are held in 32
// bits, so that a loop over slots can look them up with a vector's gather.
//
// They are defined in core.cc and declared here, so that the core's translation
// unit always holds their definition. As inline variables defined here, every
// translation unit that read them had a copy, and ThinLTO keeps one copy and
// leaves the others available_externally, which it turns into declarations
// before it vectorizes: where it kept the copy of another unit (the unit test
// that reads them), the core's lane loops that look them up could no longer
// tell those gathers apart from the stores into the core, and were left scalar.

#pragma once

#include <array>
#include <cstdint>

namespace adlplug::opl3 {

extern const std::array<std::int32_t, 256> logsin_rom;
extern const std::array<std::int32_t, 256> exp_rom;

}  // namespace adlplug::opl3
