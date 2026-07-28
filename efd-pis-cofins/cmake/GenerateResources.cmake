# @file GenerateResources.cmake
# @brief Generate XDG .desktop entries and stage icons from metadata.json.
#
# SPDX-FileCopyrightText: 2026 Christian Tosta
# SPDX-License-Identifier: GPL-2.0-or-later

if(NOT HAS_MINICLI)
    include(cmake/MiniCLI.cmake)
endif()

cli_title("Generating Desktop & Icon Resources" 2)

# 1. Build .desktop file content
# =============================================================================
set(DESKTOP_CONTENT "[Desktop Entry]\nVersion=1.0\n")
string(CONCAT DESKTOP_CONTENT "${DESKTOP_CONTENT}" "Type=Application\n")
string(CONCAT DESKTOP_CONTENT "${DESKTOP_CONTENT}" "Name=${APP_NAME}\n")
string(CONCAT DESKTOP_CONTENT "${DESKTOP_CONTENT}" "Exec=${APP_EXEC}\n")
string(CONCAT DESKTOP_CONTENT "${DESKTOP_CONTENT}" "Icon=${APP_ICON}\n")
string(CONCAT DESKTOP_CONTENT "${DESKTOP_CONTENT}" "Comment=${APP_COMMENT}\n")
string(CONCAT DESKTOP_CONTENT "${DESKTOP_CONTENT}" "Comment[pt_BR]=${APP_COMMENT_PTBR}\n")
string(CONCAT DESKTOP_CONTENT "${DESKTOP_CONTENT}" "Categories=${APP_CATEGORIES}\n")
string(CONCAT DESKTOP_CONTENT "${DESKTOP_CONTENT}" "Keywords=${APP_KEYWORDS}\n")
string(CONCAT DESKTOP_CONTENT "${DESKTOP_CONTENT}" "StartupWMClass=${APP_WMCLASS}\n")
string(CONCAT DESKTOP_CONTENT "${DESKTOP_CONTENT}" "StartupNotify=true\n")
string(CONCAT DESKTOP_CONTENT "${DESKTOP_CONTENT}" "Terminal=false\n")

# 2. Write .desktop file to build tree
# =============================================================================
set(DESKTOP_FILE "${CMAKE_BINARY_DIR}/resources/${APP_ID}.desktop")
file(RELATIVE_PATH DESKTOP_FILE_REL "${CMAKE_CURRENT_SOURCE_DIR}" "${DESKTOP_FILE}")
file(WRITE "${DESKTOP_FILE}" "${DESKTOP_CONTENT}")

cli_color(CLR_DESKTOP BLUE "${DESKTOP_FILE_REL}")
cli_item("Generated Desktop Entry: ${CLR_DESKTOP}")

# 3. Process & copy application icon if available
# =============================================================================
set(ICON_SRC "${CMAKE_CURRENT_SOURCE_DIR}/resources/${APP_ICON}")
set(ICON_DEST "${CMAKE_BINARY_DIR}/resources")
file(RELATIVE_PATH ICON_DEST_REL "${CMAKE_CURRENT_SOURCE_DIR}" "${ICON_DEST}")

if(EXISTS "${ICON_SRC}")
    file(COPY "${ICON_SRC}" DESTINATION "${ICON_DEST}")
    cli_color(CLR_ICON BLUE "${ICON_DEST_REL}/${APP_ICON}")
    cli_item("Staged App Icon: ${CLR_ICON}")
else()
    cli_color(CLR_WARN ORANGE "Icon file not found at ${ICON_SRC}")
    cli_item("Status: ${CLR_WARN}")
endif()

# vim: set ft=cmake:
# kate: syntax cmake;
