# @file GenerateChangelog.cmake
# @brief Extract changelog entries from metadata.json and generate CHANGELOG file.
#
# SPDX-FileCopyrightText: 2026 Christian Tosta
# SPDX-License-Identifier: GPL-2.0-or-later

if(NOT HAS_MINICLI)
    include(cmake/MiniCLI.cmake)
endif()

# 1. Ensure metadata was parsed
# =============================================================================
if(NOT DEFINED METADATA_JSON)
    file(READ "${CMAKE_CURRENT_SOURCE_DIR}/metadata.json" METADATA_JSON)
endif()

# 2. Iterate through changelog matrix
# =============================================================================
string(JSON CHANGELOG_LEN LENGTH "${METADATA_JSON}" "changelog")

if(CHANGELOG_LEN GREATER 0)
    set(CHANGELOG_FILE "${CMAKE_BINARY_DIR}/CHANGELOG")
    math(EXPR LAST_LOG_IDX "${CHANGELOG_LEN} - 1")

    cli_title("Generating Changelog" 2)
    cli_color(ENTRIES_MSG CYAN "Latest Changelog Entries:\n")
    cli_item("${ENTRIES_MSG}")

    foreach(IDX RANGE ${LAST_LOG_IDX})
        # Extract YYYYMMDD date, packager key, and version-release
        string(JSON RAW_DATE GET "${METADATA_JSON}" "changelog" ${IDX} 0)
        string(JSON PKG_KEY GET "${METADATA_JSON}" "changelog" ${IDX} 1)
        string(JSON LOG_VER GET "${METADATA_JSON}" "changelog" ${IDX} 2)

        # Convert YYYYMMDD directly to RPM date format ("%a %b %d %Y") using system date
        execute_process(
            COMMAND env LC_ALL=C date -d "${RAW_DATE}" "+%a %b %d %Y"
            COMMAND_ERROR_IS_FATAL ANY
            OUTPUT_VARIABLE RPM_DATE
            OUTPUT_STRIP_TRAILING_WHITESPACE
            ERROR_VARIABLE DATE_ERR
        )
        if(DATE_ERR)
            set(RPM_DATE "${RAW_DATE}")
        endif()

        # Resolve author from packagers object if key exists
        string(JSON PKG_EXISTS ERROR_VARIABLE JSON_ERR GET "${METADATA_JSON}" "packagers" "${PKG_KEY}")
        if(NOT JSON_ERR)
            set(LOG_AUTHOR "${PKG_EXISTS}")
        else()
            set(LOG_AUTHOR "${PKG_KEY}")
        endif()

        if(IDX LESS 3)
            cli_color(CRL_RPM_DATE GREEN "${RPM_DATE}")
            cli_color(CRL_LOG_VER PURPLE "${LOG_VER}")
            cli_item("${CRL_RPM_DATE} - ${LOG_AUTHOR} - ${CRL_LOG_VER}" NESTED)
        endif()

        # Format RPM Spec entry header: * Day Mon DD YYYY Author <email> - Version
        string(CONCAT CHANGELOG_CONTENT "${CHANGELOG_CONTENT}" "* ${RPM_DATE} ${LOG_AUTHOR} - ${LOG_VER}\n- Automatic package build release.\n\n")
    endforeach()

    file(RELATIVE_PATH CHANGELOG_FILE_REL "${CMAKE_CURRENT_SOURCE_DIR}" "${CHANGELOG_FILE}")
    cli_color(CRL_CHANGELOG_FILE GREEN "${CHANGELOG_FILE_REL}")
    file(WRITE "${CHANGELOG_FILE}" "${CHANGELOG_CONTENT}")
    message(NONE)
    message(STATUS "Changelog file was updated and saved to: ${CRL_CHANGELOG_FILE}")

endif()

# vim: set ft=cmake:
# kate: syntax cmake;
