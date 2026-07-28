# @file InstallTarget.cmake
# @brief Define CMake installation rules for payload, desktop entries, and icons.
#
# SPDX-FileCopyrightText: 2026 Christian Tosta
# SPDX-License-Identifier: GPL-2.0-or-later

if(NOT HAS_MINICLI)
    include(cmake/MiniCLI.cmake)
endif()

cli_title("Configuring Installation Targets" 2)

if(NOT DEFINED DATA_INSTALL_PREFIX)
    if(NOT CMAKE_INSTALL_PREFIX MATCHES "^/(usr(/local)?|opt)$")
        set(DATA_INSTALL_PREFIX ".local")
    elseif(CMAKE_INSTALL_PREFIX MATCHES "^/opt$")
        set(DATA_INSTALL_PREFIX "/usr/local")
    else()
        set(DATA_INSTALL_PREFIX "${CMAKE_INSTALL_PREFIX}")
    endif()
endif()

set(PAYLOAD_DIR "${CMAKE_BINARY_DIR}/artifacts/payload")
set(RESOURCES_DIR "${CMAKE_BINARY_DIR}/resources")

# 1. Install payload directory
# =============================================================================
install(
    DIRECTORY "${PAYLOAD_DIR}/"
    DESTINATION "${APP_DIR}"
)

# 2. Install XDG desktop entry
# =============================================================================
install(
    FILES "${RESOURCES_DIR}/${APP_ID}.desktop"
    DESTINATION "${DATA_INSTALL_PREFIX}/share/applications"
)

# 3. Install XDG icon
# =============================================================================
install(
    FILES "${RESOURCES_DIR}/${APP_ID}.svg"
    DESTINATION "${DATA_INSTALL_PREFIX}/share/icons/hicolor/scalable/apps"
)

cli_color(CLR_STATUS GREEN "Configured")
cli_item("Installation paths: ${CLR_STATUS}")

# vim: set ft=cmake:
# kate: syntax cmake;
