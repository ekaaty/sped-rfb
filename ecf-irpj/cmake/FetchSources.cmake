# @file FetchSources.cmake
# @brief Download main package installer source defined in metadata.json.
#
# SPDX-FileCopyrightText: 2026 Christian Tosta
# SPDX-License-Identifier: GPL-2.0-or-later

if(NOT HAS_MINICLI)
    include(cmake/MiniCLI.cmake)
endif()

# 1. Set the cache directory
# =============================================================================
if(DEFINED ENV{XDG_CACHE_HOME} AND NOT "$ENV{XDG_CACHE_HOME}" STREQUAL "")
    set(DEFAULT_CACHE_DIR "$ENV{XDG_CACHE_HOME}/sped/downloads")
else()
    set(DEFAULT_CACHE_DIR "$ENV{HOME}/.cache/sped/downloads")
endif()

set(CACHE_ARTIFACTS_DIR "${DEFAULT_CACHE_DIR}" CACHE
    PATH "Path to store downloaded installer artifacts"
)


# 2. Extract source configuration from metadata.json
# =============================================================================
cli_title("Fetching Source Installer" 2)
set(DOWNLOAD_DEST "${CACHE_ARTIFACTS_DIR}/${SRC_FILE}")

cli_color(CLR_SRC_URL PURPLE "${SRC_URL}")
cli_item("URL: ${CLR_SRC_URL}")

# 3. Download source file if not cached
# =============================================================================
if(EXISTS "${DOWNLOAD_DEST}")
    cli_color(CLR_STATUS GREEN "Cached")
    cli_color(CLR_SRC_FILE BLUE "${SRC_FILE}")
    cli_item("Status: ${CLR_STATUS} (${CLR_SRC_FILE})")
else()
    cli_item("Downloading ${SRC_FILE}...")

    file(
        DOWNLOAD "${SRC_URL}" "${DOWNLOAD_DEST}"
        SHOW_PROGRESS
        STATUS DL_STATUS
        LOG DL_LOG
    )

    list(GET DL_STATUS 0 DL_CODE)
    list(GET DL_STATUS 1 DL_MSG)

    if(NOT DL_CODE EQUAL 0)
        cli_color(CLR_ERR RED "Download failed: ${DL_MSG}")
        message(FATAL_ERROR "${CLR_ERR}")
    endif()

    cli_color(CLR_STATUS GREEN "Completed")
    cli_item("Status: ${CLR_STATUS}")
endif()

# Make the installer executable
file(CHMOD "${DOWNLOAD_DEST}" PERMISSIONS
    OWNER_READ
    OWNER_WRITE
    OWNER_EXECUTE
    GROUP_READ
    GROUP_EXECUTE
)

cli_color(CLR_DEST BLUE "${DOWNLOAD_DEST}")
cli_item("Source installer ready: ${CLR_DEST}")

# vim: set ft=cmake:
# kate: syntax cmake;
