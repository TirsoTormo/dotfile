#!/usr/bin/env bash
#!chmod +x install.sh setup_nala.sh
#!./install.sh
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
export ROOT_DIR
CONFIG_DIR="$ROOT_DIR/config"
export CONFIG_DIR

FONT_NAME="${FONT_NAME:-DepartureMono}"
GHOSTTY_THEME="${GHOSTTY_THEME:-Apple System Colors}"
INSTALL_FONT="${INSTALL_FONT:-1}"
export FONT_NAME GHOSTTY_THEME INSTALL_FONT

ALL_STEPS=(ghostty zsh cli fastfetch xfce apps)
steps=()

show_help() {
    cat <<EOF
Usage: ./install.sh [OPTIONS] [STEPS...]

Options:
  --list       List available installation steps
  --no-font    Skip Nerd Font download/installation
  --help, -h   Show this help message

Steps:
  ghostty      Ghostty terminal emulator and themes
  zsh          Zsh shell, Oh My Zsh, and plugins
  cli          Modern CLI tools (eza, bat, zoxide, ripgrep, fd, fzf)
  fastfetch    Fastfetch system information tool and custom logos
  xfce         XFCE desktop, panel launchers, themes (Mc-OS), icons (WhiteSur), wallpaper
  apps         Applications (VS Code + extensions, LibreWolf, Obsidian, Broot, extra tools)
  (default)    Run all steps
EOF
}

for arg in "$@"; do
    case "$arg" in
        --list) printf '%s\n' "${ALL_STEPS[@]}"; exit 0 ;;
        --no-font) INSTALL_FONT=0 ;;
        --help|-h) show_help; exit 0 ;;
        ghostty|zsh|cli|fastfetch|xfce|apps) steps+=("$arg") ;;
        *) echo "Unknown argument: $arg"; show_help; exit 1 ;;
    esac
done

[[ ${#steps[@]} -eq 0 ]] && steps=("${ALL_STEPS[@]}")

source "$ROOT_DIR/core/logger.sh"
source "$ROOT_DIR/core/sys.sh"
source "$ROOT_DIR/core/pkg.sh"

require_no_root
require_debian
keep_sudo_alive

info "Running Nala setup..."
bash "$ROOT_DIR/setup_nala.sh"

for step in "${steps[@]}"; do
    module_file="$ROOT_DIR/modules/${step}.sh"
    if [ -f "$module_file" ]; then
        source "$module_file"
        "step_${step}"
    else
        die "Module $step missing."
    fi
done

header "Done"
ok "Dotfiles and environment setup completed. Log out and back in."