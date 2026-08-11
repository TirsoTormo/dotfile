#!/usr/bin/env bash

source "$ROOT_DIR/modules/fonts.sh"

install_ghostty() {
    if have ghostty; then skip "ghostty already installed"; return 0; fi
    detect_distro

    if nala_has_candidate ghostty; then
        nala_install ghostty
        return 0
    fi

    if is_ubuntu_family; then
        nala_install software-properties-common
        sudo add-apt-repository -y ppa:mkasberg/ghostty-ubuntu
        NALA_UPDATED=0
        nala_install ghostty
        return 0
    fi

    if is_debian_family; then
        add_apt_repo "https://deb.griffo.io/EA0F721D231FDD3A0A17B9AC7808B4DD62C41256.asc" \
            "/usr/share/keyrings/deb.griffo.io.gpg" \
            "deb [signed-by=/usr/share/keyrings/deb.griffo.io.gpg] https://deb.griffo.io/apt ${DISTRO_CODENAME} main" \
            "deb.griffo.io"
        nala_install ghostty
        return 0
    fi
    die "Cannot install Ghostty on '$DISTRO_ID'."
}

ensure_ghostty_theme() {
    if ghostty +list-themes 2>/dev/null | grep -qiF "$GHOSTTY_THEME"; then
        skip "theme '$GHOSTTY_THEME' already available"
        return 0
    fi
    local dir="$HOME/.config/ghostty/themes"
    mkdir -p "$dir"
    local theme_file="${GHOSTTY_THEME// /%20}"
    local url="https://raw.githubusercontent.com/mbadolato/iTerm2-Color-Schemes/master/ghostty/${theme_file}"

    if curl -fsSL "$url" -o "$dir/$GHOSTTY_THEME"; then
        ok "Theme saved to $dir/$GHOSTTY_THEME"
    else
        warn "Download failed."
        rm -f "$dir/$GHOSTTY_THEME"
    fi
}

set_default_terminal() {
    local bin
    bin="$(command -v ghostty)" || return 0
    sudo update-alternatives --install /usr/bin/x-terminal-emulator x-terminal-emulator "$bin" 60 >/dev/null
    sudo update-alternatives --set x-terminal-emulator "$bin" >/dev/null
    ok "x-terminal-emulator -> $bin"

    if have gsettings && gsettings writable org.gnome.desktop.default-applications.terminal exec >/dev/null 2>&1; then
        gsettings set org.gnome.desktop.default-applications.terminal exec "$bin"
        ok "GNOME: Ctrl+Alt+T -> ghostty"
    fi
}

step_ghostty() {
    header "Ghostty"
    install_ghostty
    install_nerd_font "$FONT_NAME"
    link_config "$CONFIG_DIR/ghostty/config" "$HOME/.config/ghostty/config"
    ensure_ghostty_theme
    set_default_terminal
}