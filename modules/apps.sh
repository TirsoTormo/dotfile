#!/usr/bin/env bash

install_vscode() {
    if have code; then
        skip "VS Code already installed"
    else
        info "Installing VS Code..."
        add_apt_repo \
            "https://packages.microsoft.com/keys/microsoft.asc" \
            "/usr/share/keyrings/microsoft.gpg" \
            "deb [arch=amd64,arm64,armhf signed-by=/usr/share/keyrings/microsoft.gpg] https://packages.microsoft.com/repos/code stable main" \
            "vscode"
        nala_install code
    fi

    # Install extensions if list exists
    local ext_file="$CONFIG_DIR/Code/extensions.txt"
    if [[ -f "$ext_file" ]] && have code; then
        info "Checking VS Code extensions..."
        while IFS= read -r ext || [[ -n "$ext" ]]; do
            [[ -z "$ext" || "$ext" =~ ^# ]] && continue
            if code --list-extensions 2>/dev/null | grep -qiF "$ext"; then
                skip "Extension $ext already installed"
            else
                info "Installing extension $ext..."
                code --install-extension "$ext" --force >/dev/null 2>&1 || warn "Could not install $ext"
                ok "Extension $ext installed"
            fi
        done < "$ext_file"
    fi

    # Apply VS Code user configurations
    local code_user_src="$CONFIG_DIR/Code/User"
    local code_user_dest="$HOME/.config/Code/User"
    if [[ -d "$code_user_src" ]]; then
        mkdir -p "$code_user_dest"
        for conf in "$code_user_src"/*; do
            [[ -f "$conf" ]] || continue
            apply_template "$conf" "$code_user_dest/$(basename "$conf")"
        done
        ok "VS Code user settings applied"
    fi
}

install_librewolf() {
    if have librewolf; then
        skip "LibreWolf already installed"
    else
        info "Installing LibreWolf..."
        add_apt_repo \
            "https://deb.librewolf.net/keyring.gpg" \
            "/usr/share/keyrings/librewolf.gpg" \
            "deb [arch=amd64 signed-by=/usr/share/keyrings/librewolf.gpg] https://repo.librewolf.net librewolf main" \
            "librewolf"
        nala_install librewolf
    fi

    # Apply LibreWolf configs if present
    local lw_src="$CONFIG_DIR/librewolf"
    local lw_dest="$HOME/.config/librewolf"
    if [[ -d "$lw_src" ]] && compgen -G "$lw_src/*" >/dev/null; then
        mkdir -p "$lw_dest"
        for conf in "$lw_src"/*; do
            [[ -f "$conf" ]] || continue
            apply_template "$conf" "$lw_dest/$(basename "$conf")"
        done
        ok "LibreWolf configurations applied"
    fi
}

install_gh() {
    if have gh; then
        skip "GitHub CLI (gh) already installed"
    else
        info "Installing GitHub CLI (gh)..."
        local arch
        arch="$(dpkg --print-architecture)"
        add_apt_repo \
            "https://cli.github.com/packages/githubcli-archive-keyring.gpg" \
            "/etc/apt/keyrings/githubcli-archive-keyring.gpg" \
            "deb [arch=${arch} signed-by=/etc/apt/keyrings/githubcli-archive-keyring.gpg] https://cli.github.com/packages stable main" \
            "github-cli"
        nala_install gh
    fi

    # Apply GitHub CLI configurations if present
    local gh_src="$CONFIG_DIR/gh"
    local gh_dest="$HOME/.config/gh"
    if [[ -d "$gh_src" ]] && compgen -G "$gh_src/*" >/dev/null; then
        mkdir -p "$gh_dest"
        for conf in "$gh_src"/*; do
            [[ -f "$conf" ]] || continue
            apply_template "$conf" "$gh_dest/$(basename "$conf")"
        done
        ok "GitHub CLI configuration applied"
    fi
}

install_obsidian() {
    if have flatpak; then
        skip "Flatpak already installed"
    else
        nala_install flatpak
    fi

    info "Ensuring Flathub remote is configured..."
    flatpak remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo 2>/dev/null || true

    if flatpak list --app 2>/dev/null | grep -qi "md.obsidian.Obsidian"; then
        skip "Obsidian (Flatpak) already installed"
    else
        info "Installing Obsidian via Flatpak..."
        flatpak install -y flathub md.obsidian.Obsidian
        ok "Obsidian installed"
    fi
}

install_broot() {
    if have broot; then
        skip "broot already installed"
    else
        nala_install broot
    fi

    local broot_src="$CONFIG_DIR/broot"
    local broot_dest="$HOME/.config/broot"
    if [[ -d "$broot_src" ]]; then
        mkdir -p "$broot_dest"
        for item in "$broot_src"/*; do
            [[ -e "$item" ]] || continue
            if [[ -d "$item" ]]; then
                mkdir -p "$broot_dest/$(basename "$item")"
                cp -a "$item/"* "$broot_dest/$(basename "$item")/" 2>/dev/null || true
            else
                apply_template "$item" "$broot_dest/$(basename "$item")"
            fi
        done
        ok "broot configuration applied"
    fi
}

install_extra_apps() {
    info "Installing common utilities and productivity applications..."
    nala_install \
        mousepad \
        ristretto \
        xarchiver \
        pavucontrol \
        synaptic \
        libreoffice-writer \
        libreoffice-calc
}

step_apps() {
    header "Applications & Productivity Tools"
    install_extra_apps
    install_gh
    install_broot
    install_vscode
    install_librewolf
    install_obsidian
}
