# SPDX-FileCopyrightText: 2026 Yuma Kakei <yumasansansan@gmail.com>
# SPDX-License-Identifier: GPL-3.0-or-later
#
# This file is part of ADLplug-Next. The SPDX lines name its copyright holder
# and its license, in the machine-readable form of the REUSE specification: the
# GNU General Public License, version 3 or any later version
# (LICENSES/GPL-3.0-or-later.txt).
#
# The version of ADLplug-Next. The numbers are read as LV2 reads them: JUCE
# hands it the minor and the patch number as lv2:minorVersion and
# lv2:microVersion, an odd one of either marks a development version, and a
# minor version of 0 an experimental plugin that hosts need not show, which is
# why the first release is 2.2.0 and not 2.0.0. LV2 has no major version, so a
# host takes a 1.99.N bundle for a newer one than any 2.x; the release notes are
# to ask those who put a 1.99.N bundle in place by hand to remove it.
#
# main makes development builds, numbered from the git history: 2.1.N, where N
# counts the commits of main since bc9a041, the last of the builds numbered
# 1.99.N (whose N counted the commits since a488abe, the last commit of
# upstream ADLplug, up to 1.99.99). When a release branch is cut from main, main
# goes on with the next odd minor number, counting from the commit the branch
# was cut at: ADLplug_VERSION_BASE and ADLplug_VERSION_FIRST_MINOR below say
# where main counts from.
#
# JUCE packs the minor and the patch number into eight bits each of the version
# code (JucePlugin_VersionCode: the version of the Audio Units, and what
# sources/plugin_version.h reads the development bits from) without checking
# them, so a patch number of 256 would carry into the minor one: 2.1.256 would
# be 2.2.0. When N reaches 256 the builds go on as 2.3.(N - 256), then as
# 2.5.(N - 512), and so on, still odd and still rising; a release then takes
# the even minor number above the last of them.
#
# A release branch, such as 2.2, holds its version here instead, in
# ADLplug_VERSION_RELEASE, and its commits do not move it on one by one: the
# minor number is even, and so is the patch number of a release (2.2.0, 2.2.2,
# and so on), whose commit the tag v<version> marks; between releases the patch
# number is the odd one above the last release (2.2.1, 2.2.3), as LV2 asks of a
# version changed after a release. A commit sets the version of a release, and
# the first commit after the release sets the odd number above it. CI checks
# that a tag names the version of its commit (ci/publish.sh).
#
# The version to show adds to a development version the time of the commit, in
# UTC, and its hash: 2.1.N+YYYYMMDD.HHMM.git<hash> on main, 2.2.1+... on a
# release branch between releases. A release shows its number alone. A commit
# gives the same version however often it is built. Without git or the history,
# as in an archive of the sources or a shallow clone, main's version is
# 2.<first minor>.0+unknown, and a release branch's is its own, with +unknown in
# place of the time and the hash between releases.
#
# Sets ADLplug_VERSION, for project(), and ADLplug_VERSION_DISPLAY. Included
# before project().

# Where main counts its commits from, and the odd minor number of its first 256.
set(ADLplug_VERSION_BASE "bc9a041")
set(ADLplug_VERSION_FIRST_MINOR 1)
# The version of a release branch, which main has none of.
set(ADLplug_VERSION_RELEASE "")

math(EXPR ADLplug_VERSION_ODD "${ADLplug_VERSION_FIRST_MINOR} % 2")
if(NOT ADLplug_VERSION_ODD)
  message(FATAL_ERROR
    "ADLplug_VERSION_FIRST_MINOR is ${ADLplug_VERSION_FIRST_MINOR}; the minor number "
    "of a development version is odd.")
endif()
set(ADLplug_VERSION "2.${ADLplug_VERSION_FIRST_MINOR}.0")
set(ADLplug_VERSION_DISPLAY "${ADLplug_VERSION}+unknown")

find_program(ADLplug_GIT git DOC "git, which gives the version of ADLplug-Next")

# Runs git in the source tree; the output is empty if git fails.
function(adlplug_git out)
  execute_process(COMMAND "${ADLplug_GIT}" -C "${CMAKE_CURRENT_SOURCE_DIR}" ${ARGN}
    OUTPUT_VARIABLE output RESULT_VARIABLE result
    OUTPUT_STRIP_TRAILING_WHITESPACE ERROR_QUIET)
  if(NOT result EQUAL 0)
    set(output "")
  endif()
  set(${out} "${output}" PARENT_SCOPE)
endfunction()

# The time of the commit and its hash, YYYYMMDD.HHMM.git<hash>, where git and
# the history say them.
set(ADLplug_GIT_STAMP "")
if(ADLplug_GIT)
  adlplug_git(ADLplug_GIT_TIME log -1 --format=%ct HEAD)
  adlplug_git(ADLplug_GIT_HASH rev-parse --short=7 HEAD)

  if(ADLplug_GIT_TIME MATCHES "^[0-9]+$" AND ADLplug_GIT_HASH MATCHES "^[0-9a-f]+$")
    # string(TIMESTAMP) formats the time in SOURCE_DATE_EPOCH, when there is one,
    # instead of the current time.
    if(DEFINED ENV{SOURCE_DATE_EPOCH})
      set(ADLplug_SAVED_EPOCH "$ENV{SOURCE_DATE_EPOCH}")
    endif()
    set(ENV{SOURCE_DATE_EPOCH} "${ADLplug_GIT_TIME}")
    string(TIMESTAMP ADLplug_GIT_WHEN "%Y%m%d.%H%M" UTC)
    if(DEFINED ADLplug_SAVED_EPOCH)
      set(ENV{SOURCE_DATE_EPOCH} "${ADLplug_SAVED_EPOCH}")
    else()
      unset(ENV{SOURCE_DATE_EPOCH})
    endif()
    set(ADLplug_GIT_STAMP "${ADLplug_GIT_WHEN}.git${ADLplug_GIT_HASH}")
  endif()

  # A commit, or checking out another one, configures the build again, so that
  # the version follows. The log of HEAD changes with both.
  foreach(ADLplug_GIT_FILE IN ITEMS HEAD logs/HEAD)
    adlplug_git(ADLplug_GIT_PATH rev-parse --git-path "${ADLplug_GIT_FILE}")
    if(ADLplug_GIT_PATH)
      get_filename_component(ADLplug_GIT_PATH "${ADLplug_GIT_PATH}" ABSOLUTE BASE_DIR "${CMAKE_CURRENT_SOURCE_DIR}")
      if(EXISTS "${ADLplug_GIT_PATH}")
        set_property(DIRECTORY APPEND PROPERTY CMAKE_CONFIGURE_DEPENDS "${ADLplug_GIT_PATH}")
      endif()
    endif()
  endforeach()
endif()

if(ADLplug_VERSION_RELEASE)
  # A release branch: the version written above, as said there.
  if(NOT ADLplug_VERSION_RELEASE MATCHES "^2\\.([0-9]+)\\.([0-9]+)$")
    message(FATAL_ERROR
      "ADLplug_VERSION_RELEASE is ${ADLplug_VERSION_RELEASE}, which is no version "
      "2.<minor>.<patch>.")
  endif()
  set(ADLplug_VERSION_MINOR "${CMAKE_MATCH_1}")
  set(ADLplug_VERSION_PATCH "${CMAKE_MATCH_2}")
  math(EXPR ADLplug_VERSION_ODD "${ADLplug_VERSION_MINOR} % 2")
  if(ADLplug_VERSION_ODD OR ADLplug_VERSION_MINOR EQUAL 0 OR
     ADLplug_VERSION_MINOR GREATER 255 OR ADLplug_VERSION_PATCH GREATER 255)
    message(FATAL_ERROR
      "ADLplug_VERSION_RELEASE is ${ADLplug_VERSION_RELEASE}; the minor number of a "
      "release branch is even and not 0, and it and the patch number fit in eight "
      "bits each.")
  endif()
  set(ADLplug_VERSION "${ADLplug_VERSION_RELEASE}")
  set(ADLplug_VERSION_DISPLAY "${ADLplug_VERSION}")
  math(EXPR ADLplug_VERSION_ODD "${ADLplug_VERSION_PATCH} % 2")
  if(ADLplug_VERSION_ODD)
    if(ADLplug_GIT_STAMP)
      set(ADLplug_VERSION_DISPLAY "${ADLplug_VERSION}+${ADLplug_GIT_STAMP}")
    else()
      set(ADLplug_VERSION_DISPLAY "${ADLplug_VERSION}+unknown")
    endif()
  endif()
elseif(ADLplug_GIT)
  # main: 256 commits to each odd minor number, as said above.
  adlplug_git(ADLplug_GIT_COUNT rev-list --first-parent --count "${ADLplug_VERSION_BASE}..HEAD")
  if(ADLplug_GIT_COUNT MATCHES "^[0-9]+$" AND ADLplug_GIT_STAMP)
    math(EXPR ADLplug_VERSION_MINOR "${ADLplug_VERSION_FIRST_MINOR} + 2 * (${ADLplug_GIT_COUNT} / 256)")
    math(EXPR ADLplug_VERSION_PATCH "${ADLplug_GIT_COUNT} % 256")
    set(ADLplug_VERSION "2.${ADLplug_VERSION_MINOR}.${ADLplug_VERSION_PATCH}")
    set(ADLplug_VERSION_DISPLAY "${ADLplug_VERSION}+${ADLplug_GIT_STAMP}")
  endif()
endif()

message(STATUS "ADLplug-Next ${ADLplug_VERSION_DISPLAY}")
