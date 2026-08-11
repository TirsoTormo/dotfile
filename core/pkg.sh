#!/usr/bin/env bash

NALA_UPDATED=0

nala_update_once() {
    [[ $NALA_UPDATED -eq 1 ]] && return 0
    info "Refreshing package indexes with Nala..."
    sudo nala update -q
    NALA_UPDATED=1
}

nala_install() {
    local pkgs=()
    for p in "$@"; do
        if dpkg -s "$p" >/dev/null 2>&1; then
            skip "$p already installed"
        else
            pkgs+=("$p")
        fi
    done
    [[ ${#pkgs[@]} -eq 0 ]] && return 0
    nala_update_once
    info "Installing: ${pkgs[*]}"
    sudo nala install -y "${pkgs[@]}"
    ok "Installed: ${pkgs[*]}"
}

nala_has_candidate() {
    nala_update_once
    local policy
    policy="$(LC_ALL=C nala policy "$1" 2>/dev/null)" || return 1
    [[ -n "$policy" ]] || return 1
    ! grep -qE 'Candidate:\s+\(none\)' <<<"$policy"
}

add_apt_repo() {
    local key_url="$1"
    local keyring="$2"
    local deb_line="$3"
    local list_name="$4"

    [[ -f "$keyring" ]] && { skip "repo $list_name already added"; return 0; }
    nala_install curl gpg
    info "Adding repo: $list_name"
    sudo mkdir -p "$(dirname "$keyring")"
    curl -fsSL "$key_url" | sudo gpg --yes --dearmor -o "$keyring"
    sudo chmod 644 "$keyring"
    echo "$deb_line" | sudo tee "/etc/apt/sources.list.d/${list_name}.list" >/dev/null
    NALA_UPDATED=0
}