#!/usr/bin/env bash
# =============================================================================
# export.sh — Export and modularize live environment into dotfile repository
# =============================================================================
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
export ROOT_DIR
CONFIG_DIR="$ROOT_DIR/config"
export CONFIG_DIR

ALL_EXPORT_STEPS=(xfce terminal apps)
export_steps=()

show_help() {
    cat <<EOF
Usage: ./export.sh [OPTIONS] [STEPS...]

Options:
  --list       List available export modules
  --help, -h   Show this help message

Modules:
  xfce         Export XFCE desktop configs, panel, shortcuts, themes, icons, and wallpapers
  terminal     Export Ghostty, Fastfetch, and Zsh dotfiles
  apps         Export VS Code settings & extensions, and Broot configurations
  all          Export everything (default)
EOF
}

for arg in "$@"; do
    case "$arg" in
        --list) printf '%s\n' "${ALL_EXPORT_STEPS[@]}"; exit 0 ;;
        --help|-h) show_help; exit 0 ;;
        xfce|terminal|apps) export_steps+=("$arg") ;;
        all) export_steps=("${ALL_EXPORT_STEPS[@]}") ;;
        *) echo "Unknown argument: $arg"; show_help; exit 1 ;;
    esac
done

[[ ${#export_steps[@]} -eq 0 ]] && export_steps=("${ALL_EXPORT_STEPS[@]}")

source "$ROOT_DIR/core/logger.sh"
source "$ROOT_DIR/core/sys.sh"

require_no_root

export_xfce() {
    header "Exporting XFCE Environment"

    # 1. Xfconf channel settings
    local xfconf_src="$HOME/.config/xfce4/xfconf/xfce-perchannel-xml"
    local xfconf_dest="$CONFIG_DIR/xfce4/xfconf/xfce-perchannel-xml"
    if [[ -d "$xfconf_src" ]]; then
        mkdir -p "$xfconf_dest"
        for file in "$xfconf_src"/*.xml; do
            [[ -f "$file" ]] || continue
            sed "s|$HOME|{{USER_HOME}}|g" "$file" > "$xfconf_dest/$(basename "$file")"
        done
        ok "Exported Xfconf channel templates to $xfconf_dest"
    else
        warn "Xfconf directory not found at $xfconf_src"
    fi

    # 2. Panel launchers
    local panel_src="$HOME/.config/xfce4/panel"
    local panel_dest="$CONFIG_DIR/xfce4/panel"
    if [[ -d "$panel_src" ]]; then
        mkdir -p "$panel_dest"
        for launcher in "$panel_src"/launcher-*; do
            [[ -d "$launcher" ]] || continue
            local dest_launcher="$panel_dest/$(basename "$launcher")"
            mkdir -p "$dest_launcher"
            cp -a "$launcher/"* "$dest_launcher/" 2>/dev/null || true
        done
        ok "Exported panel launchers to $panel_dest"
    fi

    # 3. Desktop settings
    local desktop_src="$HOME/.config/xfce4/desktop"
    local desktop_dest="$CONFIG_DIR/xfce4/desktop"
    if [[ -d "$desktop_src" ]]; then
        mkdir -p "$desktop_dest"
        for file in "$desktop_src"/*; do
            [[ -f "$file" ]] || continue
            sed "s|$HOME|{{USER_HOME}}|g" "$file" > "$desktop_dest/$(basename "$file")"
        done
        ok "Exported desktop templates to $desktop_dest"
    fi

    # 4. Thunar configuration
    local thunar_src="$HOME/.config/Thunar"
    local thunar_dest="$CONFIG_DIR/Thunar"
    if [[ -d "$thunar_src" ]]; then
        mkdir -p "$thunar_dest"
        for file in "$thunar_src"/*; do
            [[ -f "$file" ]] || continue
            sed "s|$HOME|{{USER_HOME}}|g" "$file" > "$thunar_dest/$(basename "$file")"
        done
        ok "Exported Thunar configurations to $thunar_dest"
    fi

    # 5. Themes
    local themes_dest="$CONFIG_DIR/themes"
    mkdir -p "$themes_dest"
    if [[ -d "$HOME/.themes/Mc-OS-CTLina-XFCE-Dark" ]]; then
        info "Archiving theme Mc-OS-CTLina-XFCE-Dark..."
        tar -czf "$themes_dest/Mc-OS-CTLina-XFCE-Dark.tar.gz" -C "$HOME/.themes" Mc-OS-CTLina-XFCE-Dark
        ok "Exported theme to $themes_dest/Mc-OS-CTLina-XFCE-Dark.tar.gz"
    fi

    # 6. Icons
    local icons_dest="$CONFIG_DIR/icons"
    mkdir -p "$icons_dest"
    if [[ -d "$HOME/.icons/WhiteSur" || -d "$HOME/.icons/WhiteSur-dark" ]]; then
        info "Archiving WhiteSur icon themes..."
        tar -czf "$icons_dest/WhiteSur.tar.gz" -C "$HOME/.icons" WhiteSur WhiteSur-dark 2>/dev/null || \
        tar -czf "$icons_dest/WhiteSur.tar.gz" -C "$HOME/.icons" $(ls "$HOME/.icons" | grep WhiteSur)
        ok "Exported icons to $icons_dest/WhiteSur.tar.gz"
    fi

    # 7. Wallpapers
    local wp_dest="$CONFIG_DIR/wallpapers"
    mkdir -p "$wp_dest"
    if [[ -f "$HOME/Imágenes/fondo-pantalla.jpg" ]]; then
        cp -f "$HOME/Imágenes/fondo-pantalla.jpg" "$wp_dest/"
        ok "Exported fondo-pantalla.jpg to $wp_dest"
    elif [[ -f "$HOME/Pictures/fondo-pantalla.jpg" ]]; then
        cp -f "$HOME/Pictures/fondo-pantalla.jpg" "$wp_dest/"
        ok "Exported fondo-pantalla.jpg to $wp_dest"
    fi
    if [[ -f "$HOME/Descargas/chakkree_chantakad-mountain-4826579.png" ]]; then
        cp -f "$HOME/Descargas/chakkree_chantakad-mountain-4826579.png" "$wp_dest/"
        ok "Exported panel background to $wp_dest"
    fi

    ok "XFCE environment export finished"
}

export_terminal() {
    header "Exporting Terminal Dotfiles"

    # Ghostty
    if [[ -f "$HOME/.config/ghostty/config" ]]; then
        mkdir -p "$CONFIG_DIR/ghostty"
        cp -f "$HOME/.config/ghostty/config" "$CONFIG_DIR/ghostty/config"
        ok "Exported Ghostty config"
    fi

    # Fastfetch
    if [[ -d "$HOME/.config/fastfetch" ]]; then
        mkdir -p "$CONFIG_DIR/fastfetch"
        cp -a "$HOME/.config/fastfetch/"* "$CONFIG_DIR/fastfetch/" 2>/dev/null || true
        # Normalize relative link for current.png if it points to absolute path
        if [[ -L "$CONFIG_DIR/fastfetch/logos/current.png" ]]; then
            local target
            target="$(readlink "$CONFIG_DIR/fastfetch/logos/current.png")"
            local target_base
            target_base="$(basename "$target")"
            (cd "$CONFIG_DIR/fastfetch/logos" && ln -sf "$target_base" current.png)
        fi
        ok "Exported Fastfetch configuration and logos"
    fi

    # Zsh
    if [[ -f "$HOME/.zshrc" ]]; then
        mkdir -p "$CONFIG_DIR/zsh"
        cp -f "$HOME/.zshrc" "$CONFIG_DIR/zsh/.zshrc"
        ok "Exported .zshrc"
    fi

    ok "Terminal dotfiles export finished"
}

export_apps() {
    header "Exporting Applications Configurations"

    # 1. VS Code settings & extensions
    local code_user_src="$HOME/.config/Code/User"
    local code_user_dest="$CONFIG_DIR/Code/User"
    if [[ -d "$code_user_src" ]]; then
        mkdir -p "$code_user_dest"
        for conf in "$code_user_src"/settings.json "$code_user_src"/keybindings.json; do
            [[ -f "$conf" ]] || continue
            sed "s|$HOME|{{USER_HOME}}|g" "$conf" > "$code_user_dest/$(basename "$conf")"
        done
        if [[ -d "$code_user_src/snippets" ]]; then
            mkdir -p "$code_user_dest/snippets"
            cp -a "$code_user_src/snippets/"* "$code_user_dest/snippets/" 2>/dev/null || true
        fi
        ok "Exported VS Code user settings to $code_user_dest"
    fi

    if have code; then
        mkdir -p "$CONFIG_DIR/Code"
        code --list-extensions > "$CONFIG_DIR/Code/extensions.txt" 2>/dev/null || true
        ok "Exported VS Code extensions list to $CONFIG_DIR/Code/extensions.txt"
    fi

    # 2. Broot
    local broot_src="$HOME/.config/broot"
    local broot_dest="$CONFIG_DIR/broot"
    if [[ -d "$broot_src" ]]; then
        mkdir -p "$broot_dest"
        for item in "$broot_src"/*; do
            [[ -e "$item" ]] || continue
            if [[ -d "$item" ]]; then
                mkdir -p "$broot_dest/$(basename "$item")"
                cp -a "$item/"* "$broot_dest/$(basename "$item")/" 2>/dev/null || true
            else
                sed "s|$HOME|{{USER_HOME}}|g" "$item" > "$broot_dest/$(basename "$item")"
            fi
        done
        ok "Exported Broot configurations to $broot_dest"
    fi

    ok "Applications configurations export finished"
}

for step in "${export_steps[@]}"; do
    case "$step" in
        xfce) export_xfce ;;
        terminal) export_terminal ;;
        apps) export_apps ;;
        *) die "Unknown export step: $step" ;;
    esac
done

header "Export Completed"
ok "All selected configurations have been exported to $CONFIG_DIR"
