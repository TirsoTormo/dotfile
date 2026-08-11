#!/usr/bin/env bash

OMZ_DIR="$HOME/.oh-my-zsh"
OMZ_CUSTOM="$OMZ_DIR/custom"

declare -A ZSH_PLUGINS=(
    [zsh-autosuggestions]="https://github.com/zsh-users/zsh-autosuggestions"
    [zsh-syntax-highlighting]="https://github.com/zsh-users/zsh-syntax-highlighting"
    [zsh-completions]="https://github.com/zsh-users/zsh-completions"
    [fzf-tab]="https://github.com/Aloxaf/fzf-tab"
)

install_oh_my_zsh() {
    if [[ -d "$OMZ_DIR" ]]; then skip "Oh My Zsh already installed"; return 0; fi
    RUNZSH=no CHSH=no KEEP_ZSHRC=yes \
    sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended
    ok "Oh My Zsh installed"
}

install_zsh_plugins() {
    for name in "${!ZSH_PLUGINS[@]}"; do
        local repo="${ZSH_PLUGINS[$name]}"
        local dest="$OMZ_CUSTOM/plugins/$name"
        if [[ -d "$dest/.git" ]]; then
            skip "plugin $name present"
            git -C "$dest" pull --quiet --ff-only || warn "could not update $name"
        else
            git clone --depth=1 --quiet "$repo" "$dest"
            ok "$name"
        fi
    done
}

set_default_shell() {
    local zsh_bin
    zsh_bin="$(command -v zsh)"
    if [[ "${SHELL:-}" == "$zsh_bin" ]]; then skip "zsh is already login shell"; return 0; fi
    grep -qxF "$zsh_bin" /etc/shells || echo "$zsh_bin" | sudo tee -a /etc/shells >/dev/null
    if sudo chsh -s "$zsh_bin" "$USER"; then
        ok "Login shell set to zsh"
    else
        warn "Failed. Do it manually: chsh -s $zsh_bin"
    fi
}

step_zsh() {
    header "ZSH + Oh My Zsh"
    nala_install zsh git curl fzf
    install_oh_my_zsh
    install_zsh_plugins
    link_config "$CONFIG_DIR/zsh/.zshrc" "$HOME/.zshrc"
    set_default_shell
}