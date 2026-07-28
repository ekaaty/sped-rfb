# @file Packaging.cmake
# @brief Define CPack package generation metadata and delegate setup to native Presets.
#
# SPDX-FileCopyrightText: 2026 Christian Tosta
# SPDX-License-Identifier: GPL-2.0-or-later

#if(NOT HAS_MINICLI)
#    include(cmake/MiniCLI.cmake)
#endif()

cli_title("Configuring CPack Packaging" 2)

# 1. Global Package Metadata Definitions (Shared across presets)
# =============================================================================
set(CPACK_PACKAGE_NAME "${PACKAGE_NAME}")
set(CPACK_PACKAGE_VERSION "${PACKAGE_VERSION}")
set(CPACK_PACKAGE_RELEASE "${PACKAGE_RELEASE}")
set(CPACK_VERBATIM_VARIABLES YES)

# Force the strict NEVRA naming for RPM files
set(CPACK_RPM_FILE_NAME "RPM-DEFAULT")

# 2. Inject Generated Changelog into CPack
# =============================================================================
if(EXISTS "${CMAKE_BINARY_DIR}/CHANGELOG")
    file(READ "${CMAKE_BINARY_DIR}/CHANGELOG" PACKAGE_CHANGELOG)
    set(CPACK_RPM_CHANGELOG "${PACKAGE_CHANGELOG}")
endif()

# 3. Source Files Exclusion Setup (Ignore Lists for TXZ/TGZ)
# =============================================================================
set(SourceIgnoreFiles
    "\\.cache/"
    "\\.copr/"
    "\\.ci-cd/"
    "\\.git/"
    "\\.github/"
    "\\.gitignore"
    "CMakeCache\\.txt"
    "CMakeFiles/"
    "CMakePresets\\.json"
    "_CPack_Packages/"
    "CPackConfig.*\\.cmake"
    "CPackSourceConfig\\.cmake"
    "Makefile"
    "build/"
    "cmake_install\\.cmake"
    "dist/"
)

set(CPACK_SOURCE_IGNORE_FILES "${SourceIgnoreFiles}")
set(CPACK_IGNORE_FILES "${SourceIgnoreFiles}")

# 4. Destination Control and Spec templating
# =============================================================================
if(CPACK_PACKAGING_INSTALL_PREFIX AND NOT CPACK_PACKAGING_INSTALL_PREFIX STREQUAL "/")
    set(APP_PREFIX "${CPACK_PACKAGING_INSTALL_PREFIX}")
elseif(CMAKE_INSTALL_PREFIX AND NOT CMAKE_INSTALL_PREFIX STREQUAL "/")
    set(APP_PREFIX "${CMAKE_INSTALL_PREFIX}")
else()
    set(APP_PREFIX "/usr/local")
endif()

if(APP_PREFIX MATCHES "^/usr")
    string(REPLACE "${PACKAGE_VENDOR}" "share" APP_DIR "${APP_DIR}")
endif()

set(CPACK_PACKAGING_INSTALL_PREFIX "${APP_PREFIX}")
set(CPACK_SET_DESTDIR ON)
set(CPACK_PACKAGE_RELOCATABLE "OFF")

set(CPACK_SOURCE_PACKAGE_FILE_NAME "${CPACK_PACKAGE_NAME}-${CPACK_PACKAGE_VERSION}")
set(CPACK_RPM_USER_BINARY_SPECFILE "${CMAKE_CURRENT_BINARY_DIR}/${PROJECT_NAME}.spec")

configure_file(
    "${CMAKE_CURRENT_SOURCE_DIR}/pkg.spec.in"
    "${CMAKE_CURRENT_BINARY_DIR}/${PROJECT_NAME}.spec"
    @ONLY
    IMMEDIATE
)

include(CPack)

cli_color(CLR_PKG GREEN "${CPACK_PACKAGE_NAME}-${CPACK_PACKAGE_VERSION}-${CPACK_PACKAGE_RELEASE}")
cli_item("CPack native presets ready for: ${CLR_PKG}")
