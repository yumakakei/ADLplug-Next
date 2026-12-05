// SPDX-FileCopyrightText: 2026 Yuma Kakei <yumasansansan@gmail.com>
// SPDX-License-Identifier: GPL-3.0-or-later
//
// This file is part of ADLplug-Next. The SPDX lines name its copyright holder
// and its license, in the machine-readable form of the REUSE specification: the
// GNU General Public License, version 3 or any later version
// (LICENSES/GPL-3.0-or-later.txt).
//
// Which builds of ADLplug-Next and OPNplug-Next this processor runs, for their
// installer for Windows (ADLplug-Next.iss), which runs this before anything
// else: it exits with 4 where the builds for x86-64-v4 (AVX-512) run, with 3
// where only those for x86-64-v3 (AVX2) do, and with 2 where neither does, and
// writes the level it found. It checks what Clang's -march=x86-64-v3 and
// -march=x86-64-v4 let the compiler use, which is what those builds are
// compiled for (ADLplug_ARCH in CMakeLists.txt): x86-64-v2, then AVX, AVX2,
// BMI1, BMI2, F16C, FMA, LZCNT, MOVBE and XSAVE, then AVX-512 F, BW, CD, DQ and
// VL. And it checks that Windows saves the registers those use (XCR0), without
// which a processor that has them cannot use them.
//
// It runs where the builds cannot, so it is compiled for plain x86-64
// (ci/installer-windows.sh), and before the installer puts the Visual C++
// runtime in place, so it uses no C runtime: its entry point is its own, and
// it calls three functions of kernel32, declared here.

#include <stdint.h>

typedef void *Handle;

__declspec(dllimport) Handle __stdcall GetStdHandle(uint32_t std_handle);
__declspec(dllimport) int __stdcall WriteFile(Handle file, const void *buffer, uint32_t size,
                                              uint32_t *written, void *overlapped);
[[noreturn]] __declspec(dllimport) void __stdcall ExitProcess(uint32_t code);

// STD_OUTPUT_HANDLE, (DWORD)-11.
constexpr uint32_t std_output_handle = UINT32_C(0xfffffff5);

// CPUID leaf 1, ECX.
constexpr uint32_t leaf1_ecx_v2 = (UINT32_C(1) << 0)     // SSE3
                                | (UINT32_C(1) << 9)     // SSSE3
                                | (UINT32_C(1) << 13)    // CMPXCHG16B
                                | (UINT32_C(1) << 19)    // SSE4.1
                                | (UINT32_C(1) << 20)    // SSE4.2, with CRC32
                                | (UINT32_C(1) << 23);   // POPCNT
constexpr uint32_t leaf1_ecx_v3 = (UINT32_C(1) << 12)    // FMA
                                | (UINT32_C(1) << 22)    // MOVBE
                                | (UINT32_C(1) << 26)    // XSAVE
                                | (UINT32_C(1) << 27)    // OSXSAVE: the system has XSAVE on
                                | (UINT32_C(1) << 28)    // AVX
                                | (UINT32_C(1) << 29);   // F16C
// CPUID leaf 0x80000001, ECX.
constexpr uint32_t extended1_ecx_v2 = UINT32_C(1) << 0;  // LAHF and SAHF in 64-bit mode
constexpr uint32_t extended1_ecx_v3 = UINT32_C(1) << 5;  // LZCNT
// CPUID leaf 7, subleaf 0, EBX.
constexpr uint32_t leaf7_ebx_v3 = (UINT32_C(1) << 3)     // BMI1
                                | (UINT32_C(1) << 5)     // AVX2
                                | (UINT32_C(1) << 8);    // BMI2
constexpr uint32_t leaf7_ebx_v4 = (UINT32_C(1) << 16)    // AVX-512 F
                                | (UINT32_C(1) << 17)    // AVX-512 DQ
                                | (UINT32_C(1) << 28)    // AVX-512 CD
                                | (UINT32_C(1) << 30)    // AVX-512 BW
                                | (UINT32_C(1) << 31);   // AVX-512 VL
// XCR0, the state that the system saves.
constexpr uint64_t xcr0_v3 = (UINT64_C(1) << 1)          // SSE
                           | (UINT64_C(1) << 2);         // AVX, the upper halves of YMM
constexpr uint64_t xcr0_v4 = (UINT64_C(1) << 5)          // AVX-512 opmask registers
                           | (UINT64_C(1) << 6)          // the upper halves of ZMM0-15
                           | (UINT64_C(1) << 7);         // ZMM16-31

typedef struct {
    uint32_t eax, ebx, ecx, edx;
} Cpuid;

static Cpuid cpuid(uint32_t leaf, uint32_t subleaf)
{
    Cpuid result;
    __asm__ volatile("cpuid"
                     : "=a"(result.eax), "=b"(result.ebx), "=c"(result.ecx), "=d"(result.edx)
                     : "a"(leaf), "c"(subleaf));
    return result;
}

// Only where CPUID says OSXSAVE: XGETBV faults without it.
static uint64_t read_xcr0(void)
{
    uint32_t low = 0;
    uint32_t high = 0;
    __asm__ volatile("xgetbv" : "=a"(low), "=d"(high) : "c"(0));
    return ((uint64_t)high << 32) | low;
}

static bool has(uint64_t value, uint64_t bits)
{
    return (value & bits) == bits;
}

static uint32_t level(void)
{
    if (cpuid(0, 0).eax < 7 || cpuid(UINT32_C(0x80000000), 0).eax < UINT32_C(0x80000001))
        return 2;
    const uint32_t leaf1_ecx = cpuid(1, 0).ecx;
    const uint32_t leaf7_ebx = cpuid(7, 0).ebx;
    const uint32_t extended1_ecx = cpuid(UINT32_C(0x80000001), 0).ecx;
    if (!has(leaf1_ecx, leaf1_ecx_v2 | leaf1_ecx_v3) || !has(extended1_ecx, extended1_ecx_v2 | extended1_ecx_v3) ||
        !has(leaf7_ebx, leaf7_ebx_v3))
        return 2;
    const uint64_t xcr0 = read_xcr0();
    if (!has(xcr0, xcr0_v3))
        return 2;
    if (!has(leaf7_ebx, leaf7_ebx_v4) || !has(xcr0, xcr0_v4))
        return 3;
    return 4;
}

// The lengths are those of the literals, which leaves no loop that the compiler
// could turn into a call to strlen, which there is no C runtime to provide.
static const char text_v4[] = "x86-64-v4\r\n";
static const char text_v3[] = "x86-64-v3\r\n";
static const char text_below[] = "below x86-64-v3\r\n";

[[noreturn]] void start(void);

void start(void)
{
    const uint32_t found = level();
    const char *const text = found == 4 ? text_v4 : found == 3 ? text_v3 : text_below;
    const uint32_t size = found == 4 ? sizeof text_v4 - 1 : found == 3 ? sizeof text_v3 - 1 : sizeof text_below - 1;
    uint32_t written = 0;
    WriteFile(GetStdHandle(std_output_handle), text, size, &written, nullptr);
    ExitProcess(found);
}
