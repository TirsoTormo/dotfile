#!/usr/bin/env bash

install_fastfetch() {
    if have fastfetch; then skip "fastfetch already installed"; return 0; fi
    if nala_has_candidate fastfetch; then nala_install fastfetch; return 0; fi

    if is_ubuntu_family; then
        nala_install software-properties-common
        sudo add-apt-repository -y ppa:zhangsongcui3371/fastfetch
        NALA_UPDATED=0
        nala_install fastfetch
        return 0
    fi

    nala_install curl
    local arch tmp url
    arch="$(dpkg --print-architecture)"
    tmp="$(mktemp -d)"
    url="$(curl -fsSL https://api.github.com/repos/fastfetch-cli/fastfetch/releases/latest | grep -oP 'https://[^"]+fastfetch-linux-'${arch}'\.deb' | head -n1)"
    
    [[ -n "$url" ]] || die "No fastfetch .deb found for $arch."
    curl -fsSL "$url" -o "$tmp/fastfetch.deb"
    sudo nala install -y "$tmp/fastfetch.deb"
    rm -rf "$tmp"
    ok "fastfetch installed"
}

step_fastfetch() {
    header "fastfetch"
    install_fastfetch
    link_config "$CONFIG_DIR/fastfetch" "$HOME/.config/fastfetch"
    chmod +x "$CONFIG_DIR/fastfetch/ff-random.sh" 2>/dev/null || true
}