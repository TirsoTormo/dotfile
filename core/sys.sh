#!/usr/bin/env bash

BACKUP_DIR="$HOME/.dotfile-backup/$(date +%Y%m%d-%H%M%S)"

have() { command -v "$1" >/dev/null 2>&1; }

require_no_root() {
    [[ $EUID -ne 0 ]] || die "Don't run this as root."
}

require_debian() {
    [[ -f /etc/debian_version ]] || die "This script targets Debian/Ubuntu systems."
}

keep_sudo_alive() {
    have sudo || die "sudo is not installed."
    info "Administrator rights needed."
    sudo -v || die "Could not obtain sudo."
    while true; do
        sudo -n true
        sleep 60
        kill -0 "$$" || exit
    done 2>/dev/null &
}

detect_distro() {
    . /etc/os-release
    DISTRO_ID="${ID:-unknown}"
    DISTRO_LIKE="${ID_LIKE:-}"
    DISTRO_CODENAME="${VERSION_CODENAME:-${UBUNTU_CODENAME:-stable}}"
}

is_ubuntu_family() {
    detect_distro
    [[ "$DISTRO_ID" == "ubuntu" || "$DISTRO_LIKE" == *ubuntu* ]]
}

is_debian_family() {
    detect_distro
    [[ "$DISTRO_ID" == "debian" || "$DISTRO_LIKE" == *debian* ]]
}

link_config() {
    local src="$1"
    local dest="$2"

    [[ -e "$src" ]] || { warn "Missing $src, skipping."; return 0; }
    if [[ -L "$dest" && "$(readlink -f "$dest")" == "$(readlink -f "$src")" ]]; then
        skip "$dest already linked"
        return 0
    fi
    if [[ -e "$dest" || -L "$dest" ]]; then
        mkdir -p "$BACKUP_DIR"
        mv "$dest" "$BACKUP_DIR/$(basename "$dest")"
        warn "Moved to $BACKUP_DIR/$(basename "$dest")"
    fi
    mkdir -p "$(dirname "$dest")"
    ln -s "$src" "$dest"
    ok "Linked $dest -> $src"
}

copy_config() {
    local src="$1"
    local dest="$2"

    [[ -e "$src" ]] || { warn "Missing $src, skipping."; return 0; }
    if [[ -e "$dest" || -L "$dest" ]]; then
        mkdir -p "$BACKUP_DIR"
        cp -a "$dest" "$BACKUP_DIR/$(basename "$dest")" 2>/dev/null || true
    fi
    mkdir -p "$(dirname "$dest")"
    cp -a "$src" "$dest"
    ok "Copied $dest"
}

apply_template() {
    local src="$1"
    local dest="$2"

    [[ -f "$src" ]] || { warn "Missing template $src, skipping."; return 0; }
    if [[ -e "$dest" || -L "$dest" ]]; then
        mkdir -p "$BACKUP_DIR"
        cp -a "$dest" "$BACKUP_DIR/$(basename "$dest")" 2>/dev/null || true
    fi
    mkdir -p "$(dirname "$dest")"
    sed "s|{{USER_HOME}}|$HOME|g" "$src" > "$dest"
    ok "Applied template $dest"
}