# @file ParseMetadata.cmake
# @brief Parse metadata.json and define top-level PACKAGE_* CMake variables.
#
# SPDX-FileCopyrightText: 2026 Christian Tosta
# SPDX-License-Identifier: GPL-2.0-or-later

if(NOT HAS_MINICLI)
    include(cmake/MiniCLI.cmake)
endif()

# 1. Read metadata.json from project source root
# =============================================================================
if(NOT DEFINED PACKAGE)
    if(NOT DEFINED METADATA_JSON)
        file(READ "${CMAKE_CURRENT_SOURCE_DIR}/metadata.json" METADATA_JSON)
    endif()
    string(JSON PACKAGE GET "${METADATA_JSON}" "package")
endif()

# 2. Extract core package metadata
# =============================================================================
string(JSON PACKAGE GET "${METADATA_JSON}" "package")

string(JSON PACKAGE_NAME    GET "${PACKAGE}" "name")
string(JSON PACKAGE_VERSION GET "${PACKAGE}" "version")
string(JSON PACKAGE_RELEASE GET "${PACKAGE}" "release")
string(JSON PACKAGE_ARCH    GET "${PACKAGE}" "arch")
string(JSON PACKAGE_SUMMARY GET "${PACKAGE}" "summary")
string(JSON PACKAGE_LICENSE GET "${PACKAGE}" "license")
string(JSON PACKAGE_URL     GET "${PACKAGE}" "url")
string(JSON PACKAGE_VENDOR  GET "${PACKAGE}" "vendor")

# Extract and construct long description
string(JSON DESC_LEN LENGTH "${PACKAGE}" "description")
math(EXPR LAST_DESC_IDX "${DESC_LEN} - 1")
set(PACKAGE_DESCRIPTION "")
foreach(IDX RANGE ${LAST_DESC_IDX})
    string(JSON DESC_LINE GET "${PACKAGE}" "description" ${IDX})
    string(CONCAT PACKAGE_DESCRIPTION "${PACKAGE_DESCRIPTION}" "${DESC_LINE} ")
endforeach()
string(STRIP "${PACKAGE_DESCRIPTION}" PACKAGE_DESCRIPTION)

# 3. Extract primary application metadata (apps[0])
# =============================================================================
string(JSON APPLICATION GET "${PACKAGE}" "apps" 0)

if(NOT APP_METADATA_READY)
    string(JSON APP_ID           GET "${APPLICATION}" "id")
    string(JSON APP_NAME         GET "${APPLICATION}" "name")
    string(JSON APP_EXEC         GET "${APPLICATION}" "exec")
    string(JSON APP_ICON         GET "${APPLICATION}" "icon")
    string(JSON APP_COMMENT      GET "${APPLICATION}" "comment" "en")
    string(JSON APP_COMMENT_PTBR GET "${APPLICATION}" "comment" "pt_BR")
    string(JSON APP_CATEGORIES   GET "${APPLICATION}" "categories")
    string(JSON APP_KEYWORDS     GET "${APPLICATION}" "keywords")
    string(JSON APP_WMCLASS      GET "${APPLICATION}" "wmclass")
    string(JSON APP_DIR          GET "${APPLICATION}" "path")

    string(REPLACE "\${this.id}" "${APP_ID}" APP_ICON "${APP_ICON}")
    string(REPLACE "\${package.vendor}" "${PACKAGE_VENDOR}" APP_DIR "${APP_DIR}")

    if(CMAKE_INSTALL_PREFIX MATCHES "^/usr")
        string(REPLACE "${PACKAGE_VENDOR}" "share" APP_DIR "${APP_DIR}")
    endif()

    set(APP_METADATA_READY TRUE)
endif()

# 4. Extract primary source metadata (sources[0])
# =============================================================================
string(JSON SOURCE GET "${PACKAGE}" "sources" 0)

if(NOT SOURCE_METADATA_READY)
    string(JSON SRC_NAME GET "${SOURCE}" "name")
    string(JSON SRC_BASEURL GET "${SOURCE}" "baseurl")
    string(JSON SRC_URLPATH GET "${SOURCE}" "urlpath")
    string(JSON SRC_FILE GET "${SOURCE}" "file")
    string(JSON SRC_TYPE GET "${SOURCE}" "type")
    string(JSON SRC_PROG GET "${SOURCE}" "program")
    string(JSON SRC_EXTRACT_CMD GET "${SOURCE}" "extract_cmd")
    string(JSON SRC_RESPONSE_FILE GET "${SOURCE}" "response_file")
    string(JSON SRC_CONFIG_FILES GET "${SOURCE}" "config_files")
    string(JSON SRC_CLEANUP_FILES GET "${SOURCE}" "cleanup_files")

    string(REPLACE "\${this.name}" "${SRC_NAME}" SRC_FILE "${SRC_FILE}")
    string(REPLACE "\${package.version}" "${PACKAGE_VERSION}" SRC_FILE "${SRC_FILE}")
    string(REPLACE "\${package.arch}" "${PACKAGE_ARCH}" SRC_FILE "${SRC_FILE}")

    set(SRC_URL "${SRC_BASEURL}")
    string(CONCAT SRC_URL "${SRC_URL}" "${SRC_URLPATH}/${SRC_FILE}")
endif()

# vim: set ft=cmake:
# kate: syntax cmake;
