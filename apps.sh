#!/usr/bin/env bash
# =============================================================================
# apps.sh — Standalone application installer & configuration manager
# =============================================================================
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
export ROOT_DIR
CONFIG_DIR="$ROOT_DIR/config"
export CONFIG_DIR

ALL_APPS=(gh vscode librewolf obsidian broot extra)
selected_apps=()

show_help() {
    cat <<EOF
Usage: ./apps.sh [OPTIONS] [APPS...]

Options:
  --list       List available application installers
  --help, -h   Show this help message

Applications:
  gh           Install GitHub CLI (official repository)
  vscode       Install Visual Studio Code, extensions, and user settings
  librewolf    Install LibreWolf Privacy Browser (official repository)
  obsidian     Install Obsidian (via Flathub)
  broot        Install Broot file navigator and custom skins/verbs
  extra        Install common utilities (mousepad, ristretto, xarchiver, libreoffice)
  all          Install all applications (default)
EOF
}

for arg in "$@"; do
    case "$arg" in
        --list) printf '%s\n' "${ALL_APPS[@]}"; exit 0 ;;
        --help|-h) show_help; exit 0 ;;
        gh|vscode|librewolf|obsidian|broot|extra) selected_apps+=("$arg") ;;
        all) selected_apps=("${ALL_APPS[@]}") ;;
        *) echo "Unknown argument: $arg"; show_help; exit 1 ;;
    esac
done

[[ ${#selected_apps[@]} -eq 0 ]] && selected_apps=("${ALL_APPS[@]}")

source "$ROOT_DIR/core/logger.sh"
source "$ROOT_DIR/core/sys.sh"
source "$ROOT_DIR/core/pkg.sh"
source "$ROOT_DIR/modules/apps.sh"

require_no_root
require_debian
keep_sudo_alive

info "Running Nala setup..."
bash "$ROOT_DIR/setup_nala.sh"

header "Applications Installation"

for app in "${selected_apps[@]}"; do
    case "$app" in
        gh) install_gh ;;
        vscode) install_vscode ;;
        librewolf) install_librewolf ;;
        obsidian) install_obsidian ;;
        broot) install_broot ;;
        extra) install_extra_apps ;;
        *) warn "Unknown application: $app" ;;
    esac
done

header "Done"
ok "Applications installation and configuration completed."
