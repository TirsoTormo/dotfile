#!/usr/bin/env bash

if [[ -t 1 ]]; then
    C_RESET=$'\e[0m'
    C_BLUE=$'\e[34m'
    C_GREEN=$'\e[32m'
    C_YELLOW=$'\e[33m'
    C_RED=$'\e[31m'
    C_DIM=$'\e[2m'
    C_BOLD=$'\e[1m'
else
    C_RESET=""
    C_BLUE=""
    C_GREEN=""
    C_YELLOW=""
    C_RED=""
    C_DIM=""
    C_BOLD=""
fi

info() { printf '%s==>%s %s\n' "$C_BLUE" "$C_RESET" "$*"; }
ok() { printf '%s  ok%s %s\n' "$C_GREEN" "$C_RESET" "$*"; }
warn() { printf '%s  !!%s %s\n' "$C_YELLOW" "$C_RESET" "$*" >&2; }
skip() { printf '%s  ..%s %s\n' "$C_DIM" "$C_RESET" "$*"; }
die() { printf '%s  xx%s %s\n' "$C_RED" "$C_RESET" "$*" >&2; exit 1; }

header() {
    printf '\n%s%s%s\n' "$C_BOLD" "$1" "$C_RESET"
    printf '%s────────────────────────────────────────%s\n' "$C_BLUE" "$C_RESET"
}