# @file CMakeLists.txt
# @brief Build definition script for SPED programs
#
# SPDX-FileCopyrightText: 2026 Christian Tosta
# SPDX-License-Identifier: GPL-2.0-or-later

cmake_minimum_required(VERSION 3.19)

if(NOT CMAKE_GENERATOR MATCHES "Ninja")
    message(
        WARNING "This project requires Ninja. Configure it with:
        cmake --preset default"
    )
endif()

# Fancy formatting with MiniCLI
set(CMAKE_COMPAT_OUTPUT ON)
include(cmake/MiniCLI.cmake)

#cli_clear()
cli_title("SPED CMake Configuration Interface")

# Populates all PACKAGE_* variables based on metadata.json
include(cmake/ParseMetadata.cmake)

# Initialize the project
project(${PACKAGE_NAME} VERSION ${PACKAGE_VERSION} LANGUAGES NONE)

# Loads the CMake stages
if(NOT DEFINED RECONFIGURE OR NOT RECONFIGURE)
    include(cmake/FetchSources.cmake)
    include(cmake/GenerateResources.cmake)
    include(cmake/GenerateChangelog.cmake)
    include(cmake/ExtractPayload.cmake)
    include(cmake/InstallTarget.cmake)
endif()

if(EXISTS ../cmake/CPackPackaging.cmake)
    include(../cmake/CPackPackaging.cmake)
endif()

message(NONE)
cli_line(STRONG)

# Build Configuration Summary
if(NOT DEFINED RECONFIGURE OR NOT RECONFIGURE)
    cli_color(CLR_PACKAGE_NAME CYAN "sped-${PACKAGE_NAME}")
    cli_color(CLR_PACKAGE_VERSION PURPLE "${PACKAGE_VERSION}")
    cli_color(CLR_PACKAGE_RELEASE PURPLE "${PACKAGE_RELEASE}")
    cli_color(CLR_PACKAGE_ARCH PURPLE "${PACKAGE_ARCH}")
    cli_color(CLR_APP_ID GRAY "${APP_ID}")
    cli_color(CLR_APP_NAME GRAY "${APP_NAME}")
    cli_color(CLR_APP_DIR BLUE "${CMAKE_INSTALL_PREFIX}/${APP_DIR}/")
    cli_color(CLR_SRC_FILE GREEN "${SRC_FILE}")

    cli_title("SPED Package Build Configuration Summary" 2)
    cli_item("Package Name      : ${CLR_PACKAGE_NAME}")
    cli_item("Package Version   : ${CLR_PACKAGE_VERSION}")
    cli_item("Package Release   : ${CLR_PACKAGE_RELEASE}")
    cli_item("Target Arch       : ${CLR_PACKAGE_ARCH}")
    cli_item("Application ID    : ${CLR_APP_ID}")
    cli_item("Application Name  : ${CLR_APP_NAME}")
    cli_item("Install Directory : ${CLR_APP_DIR}")
    cli_item("Source File       : ${CLR_SRC_FILE}")

    message(NONE)
    cli_line(STRONG)
    message(NONE)
endif()

set(ENV{NINJA_STATUS} "  ━ [%f/%t] ")
set(CMAKE_VERBOSE_MAKEFILE OFF)

# vim: set ft=cmake:
# kate: syntax cmake;
