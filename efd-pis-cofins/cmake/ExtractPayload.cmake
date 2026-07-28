# @file ExtractPayload.cmake
# @brief Extract installer payload and inject runtime configurations.
#
# SPDX-FileCopyrightText: 2026 Christian Tosta
# SPDX-License-Identifier: GPL-2.0-or-later

if(NOT HAS_MINICLI)
    include(cmake/MiniCLI.cmake)
endif()

cli_title("Extracting Application Payload" 2)

set(ARTIFACTS_DIR "${CMAKE_BINARY_DIR}/artifacts")
set(PAYLOAD_DIR "${ARTIFACTS_DIR}/payload")

# 1. Unpack Payload if directory is empty
# =============================================================================
file(GLOB PAYLOAD_CONTENT "${PAYLOAD_DIR}/*")

if(NOT PAYLOAD_CONTENT)
    # Generate response.varfile
    string(JSON RESP_NAME GET "${SRC_RESPONSE_FILE}" "name")
    string(JSON RESP_LEN LENGTH "${SRC_RESPONSE_FILE}" "content")
    math(EXPR LAST_RESP_IDX "${RESP_LEN} - 1")

    set(RESPONSE_VARFILE "${ARTIFACTS_DIR}/${RESP_NAME}")
    file(RELATIVE_PATH RESPONSE_VARFILE_REL "${CMAKE_CURRENT_SOURCE_DIR}" "${RESPONSE_VARFILE}")

    set(RESP_CONTENT "")
    foreach(IDX RANGE ${LAST_RESP_IDX})
        string(JSON LINE GET "${SRC_RESPONSE_FILE}" "content" ${IDX})
        string(CONCAT RESP_CONTENT "${RESP_CONTENT}" "${LINE}\n")
    endforeach()
    file(WRITE "${RESPONSE_VARFILE}" "${RESP_CONTENT}")

    cli_color(RESPONSE_VARFILE_COLOR GREEN "${RESPONSE_VARFILE_REL}")
    cli_item("Wrote installation response file: ${RESPONSE_VARFILE_COLOR}")


    # Build and execute extraction command
    set(INSTALLER_PATH "${CACHE_ARTIFACTS_DIR}/${SRC_FILE}")
    string(JSON CMD_LEN LENGTH "${SRC_EXTRACT_CMD}")
    math(EXPR LAST_CMD_IDX "${CMD_LEN} - 1")

    set(CMD_STR "")
    foreach(IDX RANGE ${LAST_CMD_IDX})
        string(JSON ARG GET "${SRC_EXTRACT_CMD}" ${IDX})
        string(REPLACE "\${this.file}" "${INSTALLER_PATH}" ARG "${ARG}")
        string(REPLACE "\${this.response_file.name}" "${RESPONSE_VARFILE}" ARG "${ARG}")

        if(IDX GREATER 0)
            string(CONCAT CMD_STR "${CMD_STR}" " \"" "${ARG}" "\"")
        else()
            string(CONCAT CMD_STR "${CMD_STR}" "\"" "${ARG}" "\"")
        endif()
    endforeach()

    string(CONCAT CMD_STR "${CMD_STR}" " -dir \"" "${PAYLOAD_DIR}" "\"")

    cli_item("Unpacking installer payload...")
    execute_process(
        COMMAND sh -c "${CMD_STR}"
        OUTPUT_QUIET
        ERROR_VARIABLE EXTRACT_ERR
        RESULT_VARIABLE EXTRACT_RES
    )

    if(NOT EXTRACT_RES EQUAL 0)
        cli_color(ERR_COLOR RED "Failed to extract installer payload:\n      ${EXTRACT_ERR}")
        message(FATAL_ERROR "${ERR_COLOR}")
    else()
        file(RELATIVE_PATH PAYLOAD_DIR_REL "${CMAKE_CURRENT_SOURCE_DIR}" "${PAYLOAD_DIR}")
        cli_color(CLR_PAYLOAD_DIR_REL BLUE "${PAYLOAD_DIR_REL}")
        cli_item("Payload extracted to: ${CLR_PAYLOAD_DIR_REL}")
    endif()

    # Clean up temporary installer debris
    string(JSON CLEANUP_LEN LENGTH "${SRC_CLEANUP_FILES}")
    if(CLEANUP_LEN GREATER 0)
        math(EXPR LAST_CLEANUP_IDX "${CLEANUP_LEN} - 1")
        foreach(IDX RANGE ${LAST_CLEANUP_IDX})
            string(JSON PATTERN GET "${SRC_CLEANUP_FILES}" ${IDX})
            file(GLOB FILES_TO_RM "${PAYLOAD_DIR}/${PATTERN}")
            if(FILES_TO_RM)
                file(REMOVE_RECURSE ${FILES_TO_RM})
            endif()
        endforeach()
    endif()
else()
    file(RELATIVE_PATH PAYLOAD_DIR_REL "${CMAKE_CURRENT_SOURCE_DIR}" "${PAYLOAD_DIR}")
    cli_color(CLR_PAYLOAD_DIR_REL BLUE "${PAYLOAD_DIR_REL}")
    cli_color(CLR_STATUS GREEN "Cached")
    cli_item("Payload extraction: ${CLR_STATUS} (${CLR_PAYLOAD_DIR_REL})")
endif()

# 2. Inject custom runtime config files
# =============================================================================
string(JSON CFG_LEN LENGTH "${SRC_CONFIG_FILES}")
if(CFG_LEN GREATER 0)
    math(EXPR LAST_CFG_IDX "${CFG_LEN} - 1")
    foreach(IDX RANGE ${LAST_CFG_IDX})
        string(JSON CFG_ITEM GET "${SRC_CONFIG_FILES}" ${IDX})
        string(JSON CFG_NAME GET "${CFG_ITEM}" "name")
        string(JSON CFG_REL_PATH GET "${CFG_ITEM}" "path")
        string(JSON CFG_BODY GET "${CFG_ITEM}" "content")

        string(REPLACE "\${prefix}" "${CMAKE_INSTALL_PREFIX}" CFG_BODY "${CFG_BODY}")
        string(REPLACE "\${apps[0].path}" "${APP_DIR}" CFG_BODY "${CFG_BODY}")

        set(CFG_DEST_DIR "${PAYLOAD_DIR}/${CFG_REL_PATH}")
        file(MAKE_DIRECTORY "${CFG_DEST_DIR}")
        file(WRITE "${CFG_DEST_DIR}/${CFG_NAME}" "${CFG_BODY}\n")
    endforeach()
endif()

cli_color(CLR_DONE GREEN "Ready")
cli_item("Payload staging status: ${CLR_DONE}")

# vim: set ft=cmake:
# kate: syntax cmake;
