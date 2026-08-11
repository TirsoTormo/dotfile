#!/usr/bin/env bash

install_eza() {
    if have eza; then skip "eza already installed"; return 0; fi
    if nala_has_candidate eza; then nala_install eza; return 0; fi
    add_apt_repo "https://raw.githubusercontent.com/eza-community/eza/main/deb.asc" \
        "/etc/apt/keyrings/gierens.gpg" \
        "deb [signed-by=/etc/apt/keyrings/gierens.gpg] http://deb.gierens.de stable main" \
        "gierens"
    nala_install eza
}

fix_debian_binary_names() {
    mkdir -p "$HOME/.local/bin"
    if have batcat && ! have bat; then
        ln -sf "$(command -v batcat)" "$HOME/.local/bin/bat"
        ok "~/.local/bin/bat -> batcat"
    fi
    if have fdfind && ! have fd; then
        ln -sf "$(command -v fdfind)" "$HOME/.local/bin/fd"
        ok "~/.local/bin/fd -> fdfind"
    fi
}

step_cli() {
    header "CLI tools"
    nala_install bat zoxide ripgrep fd-find fzf
    install_eza
    fix_debian_binary_names
}