# @file MiniCLI.cmake
# @brief High-performance semantic CLI rendering module for CMake scripts.
#
# SPDX-FileCopyrightText: 2026 Christian Tosta
# SPDX-License-Identifier: GPL-2.0-or-later

set(HAS_MINICLI TRUE)

# Avoid multiple inclusions and infinite recursion setups
if(COMMAND cmake_builtin_message)
    return()
endif()

# -- ANSI Styles & Symbols
# ==============================================================================
string(ASCII 27 ESC)

set(CLI_STYLE_RESET        "${ESC}[0m")
set(CLI_STYLE_BOLD         "${ESC}[1m")
set(CLI_STYLE_UNDERLINE    "${ESC}[4m")
set(CLI_STYLE_CLEAR_SCREEN "${ESC}[2J${ESC}[H")

set(CLI_STYLE_BLUE         "${ESC}[38;5;12m")
set(CLI_STYLE_GREEN        "${ESC}[38;5;2m")
set(CLI_STYLE_ORANGE       "${ESC}[38;5;208m")
set(CLI_STYLE_GOLD         "${ESC}[38;5;220m")
set(CLI_STYLE_PURPLE       "${ESC}[38;5;5m")
set(CLI_STYLE_RED          "${ESC}[38;5;9m")
set(CLI_STYLE_CYAN         "${ESC}[38;5;14m")
set(CLI_STYLE_WHITE        "${ESC}[38;5;15m")
set(CLI_STYLE_GRAY         "${ESC}[38;5;244m")

set(CLI_SYM_DONE "✔")
set(CLI_SYM_LINE "─")

if(DEFINED CMAKE_COMPAT_OUTPUT AND NOT CMAKE_COMPAT_OUTPUT)
    set(CLI_SYM_ITEM "━")
    set(CLI_SYM_SUBITEM "┗╸")
    set(CLI_SYM_NOTICE  "━ ")
    set(CLI_SYM_STATUS  "━ ")
    set(CLI_SYM_WARNING "▲ ")
    set(CLI_SYM_ERROR   "■ ")
else()
    set(CLI_SYM_ITEM "»")
    set(CLI_SYM_SUBITEM "🢂")
    set(CLI_SYM_NOTICE  "<-> ")
    set(CLI_SYM_STATUS  "<i> ")
    set(CLI_SYM_WARNING "<!> ")
    set(CLI_SYM_ERROR   "<x> ")
endif()

# Core Formatting Helpers
# ==============================================================================

# -- Clear screen
function(cli_clear)
    cmake_builtin_message(NOTICE "${CLI_STYLE_CLEAR_SCREEN}")
endfunction()

# -- Bold
function(cli_bold OUT_VAR MESSAGE)
    set(${OUT_VAR} "${CLI_STYLE_BOLD}${MESSAGE}${CLI_STYLE_RESET}" PARENT_SCOPE)
endfunction()

# -- Color
function(cli_color OUT_VAR COLOR MESSAGE)
    string(TOUPPER "${COLOR}" COLOR_UPPER)

    if(DEFINED "CLI_STYLE_${COLOR_UPPER}")
        set(COLOR_CODE "${CLI_STYLE_${COLOR_UPPER}}")
    else()
        set(COLOR_CODE "${CLI_STYLE_WHITE}")
    endif()

    set(${OUT_VAR} "${COLOR_CODE}${MESSAGE}${CLI_STYLE_RESET}" PARENT_SCOPE)
endfunction()

# -- Line
function(cli_line WEIGHT)
    if(WEIGHT MATCHES "^STRONG$")
        set(LINE_STYLE "${CLI_STYLE_BOLD}${CLI_STYLE_WHITE}")
    elseif(WEIGHT MATCHES "^THIN$")
        set(LINE_STYLE "${CLI_STYLE_RESET}${CLI_STYLE_GRAY}")
    else()
        set(CLI_SYM_LINE "")
    endif()
    execute_process(
        COMMAND tput cols
        OUTPUT_VARIABLE COLS
        OUTPUT_STRIP_TRAILING_WHITESPACE
    )
    if(NOT COLS MATCHES "^[0-9]+$" OR COLS LESS 1)
        set(COLS 80)
    endif()
    string(REPEAT "${CLI_SYM_LINE}" ${COLS} LINE_STR)
    cmake_builtin_message(NOTICE
        "${LINE_STYLE}${LINE_STR}${CLI_STYLE_RESET}"
    )
endfunction()


# -- Headers and Titles --------------------------------------------------------

# @brief Renders semantic section headers (H1, H2, H3)
# @param MESSAGE The text to display
# @param LEVEL (Optional) The hierarchy level: 1, 2, or 3 (Defaults to 1)
function(cli_title MESSAGE)
    set(EXTRA_ARGS ${ARGN})
    set(LEVEL 1)
    if(EXTRA_ARGS)
        list(GET EXTRA_ARGS 0 LEVEL)
    endif()

    set(LINE_WEIGHT "THIN")
    if(LEVEL MATCHES "^1$")
        string(TOUPPER "${MESSAGE}" FORMATTED_MSG)
        cli_color(COLOR_MSG GOLD "${FORMATTED_MSG}")
        cli_bold(FINAL_TITLE "\n${COLOR_MSG}")
        set(LINE_WEIGHT "STRONG")
    elseif(LEVEL MATCHES "^2$")
        string(TOUPPER "${MESSAGE}" FORMATTED_MSG)
        cli_color(COLOR_MSG CYAN "${FORMATTED_MSG}")
        cli_bold(FINAL_TITLE "\n${COLOR_MSG}")
    elseif(LEVEL MATCHES "^3$")
        cli_color(COLOR_MSG GRAY "${MESSAGE}")
        cli_bold(FINAL_TITLE "\n${COLOR_MSG}")
    else()
        cli_bold(FINAL_TITLE "\n${MESSAGE}")
    endif()

    cmake_builtin_message(NOTICE "${FINAL_TITLE}")
    cli_line("${LINE_WEIGHT}")
endfunction()


# -- Items and Sub-Itens -------------------------------------------------------

function(cli_item MESSAGE)
    cmake_parse_arguments(ARG "NESTED" "" "" ${ARGN})
    if(ARG_NESTED)
        cli_color(ITEM_SYMBOL PURPLE "${CLI_SYM_ITEM}")
        cmake_builtin_message(NOTICE "    ${ITEM_SYMBOL} ${MESSAGE}")
    else()
        cli_color(ITEM_SYMBOL BLUE  "${CLI_SYM_ITEM}")
        cmake_builtin_message(NOTICE "  ${ITEM_SYMBOL} ${MESSAGE}")
    endif()
endfunction()


# Native Message Interception
# ==============================================================================

# Store original built-in message implementation
if(NOT COMMAND cmake_builtin_message)
    function(cmake_builtin_message)
        _message(${ARGN})
    endfunction()
endif()

# Redefine standard message() command safely
function(message MODE)
    if(NOT MODE MATCHES "^(NONE|STATUS|NOTICE|WARNING|AUTHOR_WARNING|SEND_ERROR|FATAL_ERROR)$")
        cmake_builtin_message(DEBUG ${ARGN})
        return()
    endif()

    string(JOIN " " MSG_TEXT ${ARGN})

    if(MODE STREQUAL "NOTICE")
        cli_color(MSG_SYMBOL CYAN "${CLI_SYM_NOTICE}")
        cmake_builtin_message(NOTICE "  ${MSG_SYMBOL}${MSG_TEXT}")
    elseif(MODE STREQUAL "STATUS")
        cli_color(MSG_SYMBOL BLUE "${CLI_SYM_STATUS}")
        cmake_builtin_message(NOTICE "  ${MSG_SYMBOL}${MSG_TEXT}")
    elseif(MODE STREQUAL "WARNING" OR MODE STREQUAL "AUTHOR_WARNING")
        cli_color(MSG_SYMBOL ORANGE "${CLI_SYM_WARNING}")
        cli_color(MSG_TEXT ORANGE "${MSG_TEXT}")
        cmake_builtin_message(NOTICE "  ${MSG_SYMBOL}${MSG_TEXT}")
    elseif(MODE STREQUAL "SEND_ERROR")
        cli_color(MSG_SYMBOL RED "${CLI_SYM_ERROR}")
        cli_color(MSG_TEXT_ERROR RED "  ${MSG_SYMBOL}${MSG_TEXT}")
        cmake_builtin_message(NOTICE "${MSG_TEXT_ERROR}")
        cmake_builtin_message(SEND_ERROR "")
    elseif(MODE STREQUAL "FATAL_ERROR")
        cli_color(MSG_SYMBOL RED "${CLI_SYM_ERROR}")
        cli_color(MSG_TEXT_ERROR RED "  ${MSG_SYMBOL}${MSG_TEXT}")
        cli_bold(MSG_TEXT_ERROR_BOLD "${MSG_TEXT_ERROR}")
        cmake_builtin_message(NOTICE "${MSG_TEXT_ERROR_BOLD}")
        cmake_builtin_message(FATAL_ERROR "")
    elseif(MODE STREQUAL "NONE")
        cmake_builtin_message(NOTICE)
    endif()
endfunction()

# vim: set ft=cmake:
# kate: syntax cmake;
