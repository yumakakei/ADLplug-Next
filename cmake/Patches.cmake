# SPDX-FileCopyrightText: 2026 Yuma Kakei <yumasansansan@gmail.com>
# SPDX-License-Identifier: GPL-3.0-or-later
#
# This file is part of ADLplug-Next. The SPDX lines name its copyright holder
# and its license, in the machine-readable form of the REUSE specification: the
# GNU General Public License, version 3 or any later version
# (LICENSES/GPL-3.0-or-later.txt).
#
# The patches of patches/, applied to the submodules when CMake configures, so
# that every build has them. They are for the faults that ADLplug-Next finds in
# the libraries and the framework it ships, the sanitizers' among them: the
# fault is fixed rather than left alone, and it is reported upstream. A patch
# goes away once upstream has fixed the fault and the submodule has moved on.
# The one that fixes nothing, which gives ADLplug-Next's own OPL3 core its
# number in libADLMIDI (sources/opl3/core), stays.
#
# Configuring twice is not an error: a patch that is already in place is left
# alone. Editing one makes CMake configure again. The archive of the sources
# that a release carries (ci/source-archive.sh) holds the submodules as their
# commits have them, and they are patched there as they are in a checkout.

if(NOT ADLplug_GIT)
  message(FATAL_ERROR
    "git is needed to patch the submodules, and was not found. "
    "It is needed for the submodules themselves as well.")
endif()

# Applies <patch> to the working tree of <directory>, unless it is already
# there.
function(adlplug_patch directory patch)
  set(tree "${PROJECT_SOURCE_DIR}/${directory}")
  set(file "${PROJECT_SOURCE_DIR}/${patch}")
  if(NOT EXISTS "${file}")
    message(FATAL_ERROR "The patch ${patch} is missing.")
  endif()
  # A submodule that was never checked out is an empty directory. One that was
  # has its .git, and in an archive of the sources (ci/source-archive.sh) it has
  # its files alone, which git apply patches as it would a checkout.
  file(GLOB entries LIST_DIRECTORIES true "${tree}/*")
  if(NOT entries)
    message(FATAL_ERROR
      "${directory} is not a checked-out submodule; the submodules are part of "
      "the sources: git submodule update --init --recursive")
  endif()
  set_property(DIRECTORY "${PROJECT_SOURCE_DIR}"
    APPEND PROPERTY CMAKE_CONFIGURE_DEPENDS "${file}")

  # A submodule of a repository that another user checked out is a working tree
  # that git refuses to touch unless it is told the ownership is expected; that
  # is what the CI's containers, which run as root, hand it. The setting lasts
  # for this one command. git looks for a repository no further up than the
  # submodule itself: in an archive of the sources, unpacked where a repository
  # of some other project holds it, git would otherwise take the patch's paths
  # as paths of that repository and leave the submodule as it was.
  get_filename_component(above "${tree}" DIRECTORY)
  set(git "${CMAKE_COMMAND}" -E env "GIT_CEILING_DIRECTORIES=${above}"
    "${ADLplug_GIT}" -c "safe.directory=*")

  # Applying it in reverse would succeed if it were already applied.
  execute_process(COMMAND ${git} apply --reverse --check "${file}"
    WORKING_DIRECTORY "${tree}" RESULT_VARIABLE in_place
    OUTPUT_QUIET ERROR_QUIET)
  if(in_place EQUAL 0)
    message(STATUS "Patch, already applied: ${patch}")
    return()
  endif()

  execute_process(COMMAND ${git} apply "${file}"
    WORKING_DIRECTORY "${tree}" RESULT_VARIABLE applied
    ERROR_VARIABLE complaint)
  if(NOT applied EQUAL 0)
    message(FATAL_ERROR
      "${patch} does not apply to ${directory}:\n${complaint}\n"
      "The submodule may have changes of its own, or may have moved on and "
      "carry the change already. git -C ${directory} status shows what is "
      "there; git -C ${directory} checkout -- . throws local changes away.")
  endif()
  message(STATUS "Patch: ${patch}")
endfunction()

adlplug_patch("thirdparty/JUCE"
  "patches/JUCE/0001-a-string-of-no-text-reads-none-of-it.patch")
adlplug_patch("thirdparty/JUCE"
  "patches/JUCE/0002-a-parameter-takes-no-value-that-is-no-number.patch")
adlplug_patch("thirdparty/JUCE"
  "patches/JUCE/0003-the-time-of-a-file-is-read-where-it-lies.patch")
adlplug_patch("thirdparty/JUCE"
  "patches/JUCE/0004-a-parameter-tells-its-listeners-without-waiting.patch")
adlplug_patch("thirdparty/JUCE"
  "patches/JUCE/0005-a-hex-character-reference-the-text-ends-in-ends-there.patch")
adlplug_patch("thirdparty/JUCE"
  "patches/JUCE/0006-wasapi-asks-for-more-channels-in-one-sample-format.patch")
adlplug_patch("thirdparty/JUCE"
  "patches/JUCE/0007-direct2d-makes-devices-only-for-the-adapters-it-draws-with.patch")
adlplug_patch("thirdparty/JUCE"
  "patches/JUCE/0008-the-standalone-processes-in-double-precision-when-the-processor-can.patch")
adlplug_patch("thirdparty/JUCE"
  "patches/JUCE/0009-audio-data-converts-samples-to-and-from-64-bit-floats.patch")
adlplug_patch("thirdparty/JUCE"
  "patches/JUCE/0010-a-device-callback-can-take-its-samples-in-double-precision.patch")
adlplug_patch("thirdparty/JUCE"
  "patches/JUCE/0011-wasapi-hands-doubles-to-a-callback-that-wants-them.patch")
adlplug_patch("thirdparty/JUCE"
  "patches/JUCE/0012-asio-hands-doubles-to-a-callback-that-wants-them.patch")
adlplug_patch("thirdparty/JUCE"
  "patches/JUCE/0013-alsa-hands-doubles-to-a-callback-that-wants-them.patch")
adlplug_patch("thirdparty/JUCE"
  "patches/JUCE/0014-a-negative-float-written-into-24-bits-of-32-goes-through-a-signed-integer.patch")
adlplug_patch("thirdparty/JUCE"
  "patches/JUCE/0015-a-string-of-the-x-settings-is-read-as-utf-8.patch")
adlplug_patch("thirdparty/JUCE"
  "patches/JUCE/0016-the-exponent-of-a-number-is-read-in-64-bits-held-at-a-bound.patch")
adlplug_patch("thirdparty/libADLMIDI"
  "patches/libADLMIDI/0001-models-the-frequency-models-stay-inside-their-tables.patch")
adlplug_patch("thirdparty/libADLMIDI"
  "patches/libADLMIDI/0002-the-resampler-runs-the-chip-at-the-rate-asked-for.patch")
adlplug_patch("thirdparty/libADLMIDI"
  "patches/libADLMIDI/0003-a-panic-takes-every-note-a-channel-holds.patch")
adlplug_patch("thirdparty/libADLMIDI"
  "patches/libADLMIDI/0004-a-number-of-chips-the-library-refuses-is-not-one-it-keeps.patch")
adlplug_patch("thirdparty/libADLMIDI"
  "patches/libADLMIDI/0005-a-note-with-one-chip-channel-has-no-second-one-to-read.patch")
adlplug_patch("thirdparty/libADLMIDI"
  "patches/libADLMIDI/0006-dosbox-a-rhythm-mode-drum-is-panned-by-its-own-channel.patch")
adlplug_patch("thirdparty/libADLMIDI"
  "patches/libADLMIDI/0007-a-generation-writes-doubles-through-pointers-to-doubles.patch")
adlplug_patch("thirdparty/libADLMIDI"
  "patches/libADLMIDI/0008-emulator-14-is-adlplug-next-s-own-opl3-core.patch")
adlplug_patch("thirdparty/libADLMIDI"
  "patches/libADLMIDI/0009-nuked-cqm-the-phase-counts-in-the-unsigned-type-it-is-kept-in.patch")
adlplug_patch("thirdparty/libADLMIDI"
  "patches/libADLMIDI/0010-opal-the-vibrato-is-scaled-by-the-octave-without-shifting-a-negative.patch")
adlplug_patch("thirdparty/libADLMIDI"
  "patches/libADLMIDI/0011-a-note-of-a-blank-instrument-records-what-a-note-that-sounds-records.patch")
adlplug_patch("thirdparty/libOPNMIDI"
  "patches/libOPNMIDI/0001-the-resampler-runs-the-chip-at-the-rate-asked-for.patch")
adlplug_patch("thirdparty/libOPNMIDI"
  "patches/libOPNMIDI/0002-a-panic-takes-every-note-a-channel-holds.patch")
adlplug_patch("thirdparty/libOPNMIDI"
  "patches/libOPNMIDI/0003-a-number-of-chips-the-library-refuses-is-not-one-it-keeps.patch")
adlplug_patch("thirdparty/libOPNMIDI"
  "patches/libOPNMIDI/0004-the-counter-the-interpolation-starts-from-is-set-before-it-is-read.patch")
adlplug_patch("thirdparty/libOPNMIDI"
  "patches/libOPNMIDI/0005-mame-the-tables-every-chip-shares-are-built-once.patch")
adlplug_patch("thirdparty/libOPNMIDI"
  "patches/libOPNMIDI/0006-nuked-opn2-the-chip-type-is-the-chips-own.patch")
adlplug_patch("thirdparty/libOPNMIDI"
  "patches/libOPNMIDI/0007-a-generation-writes-doubles-through-pointers-to-doubles.patch")
adlplug_patch("thirdparty/libOPNMIDI"
  "patches/libOPNMIDI/0008-ymfm-the-licence-file-beside-the-code.patch")
adlplug_patch("thirdparty/libOPNMIDI"
  "patches/libOPNMIDI/0009-a-note-of-a-blank-instrument-records-what-a-note-that-sounds-records.patch")
