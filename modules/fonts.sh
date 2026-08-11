#!/usr/bin/env bash

install_nerd_font() {
    local name="$1"
    local font_dir="$HOME/.local/share/fonts/${name}NerdFont"

    if [[ "$INSTALL_FONT" != "1" ]]; then
        skip "font install disabled (--no-font)"
        return 0
    fi
    if fc-list 2>/dev/null | grep -qi "${name} Nerd Font"; then
        skip "${name} Nerd Font already installed"
        return 0
    fi

    nala_install curl unzip fontconfig
    info "Installing ${name} Nerd Font..."
    local tmp
    tmp="$(mktemp -d)"
    local url="https://github.com/ryanoasis/nerd-fonts/releases/latest/download/${name}.zip"

    if ! curl -fsSL "$url" -o "$tmp/font.zip"; then
        warn "Could not download ${name}.zip."
        rm -rf "$tmp"
        return 0
    fi

    mkdir -p "$font_dir"
    unzip -qo "$tmp/font.zip" -d "$font_dir" -x '*.txt' '*.md' 'LICENSE*' || true
    fc-cache -f >/dev/null
    rm -rf "$tmp"
    ok "${name} Nerd Font installed"
}