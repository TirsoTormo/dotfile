#!/usr/bin/env bash

install_xfce_packages() {
    info "Installing XFCE desktop environment and plugins..."
    nala_install \
        xfce4 \
        xfce4-goodies \
        xfce4-whiskermenu-plugin \
        xfce4-cpugraph-plugin \
        xfce4-power-manager \
        xfce4-power-manager-plugins \
        thunar \
        thunar-archive-plugin \
        fonts-inter \
        tar \
        rsync \
        curl
}

install_xfce_themes() {
    local theme_name="Mc-OS-CTLina-XFCE-Dark"
    local dest_dir="$HOME/.themes"
    mkdir -p "$dest_dir"

    if [[ -d "$dest_dir/$theme_name" ]]; then
        skip "Theme $theme_name already installed in $dest_dir"
        return 0
    fi

    if [[ -f "$CONFIG_DIR/themes/${theme_name}.tar.gz" ]]; then
        info "Installing theme $theme_name from archive..."
        tar -xzf "$CONFIG_DIR/themes/${theme_name}.tar.gz" -C "$dest_dir"
        ok "Theme $theme_name installed"
    elif [[ -d "$CONFIG_DIR/themes/$theme_name" ]]; then
        info "Copying theme $theme_name..."
        cp -a "$CONFIG_DIR/themes/$theme_name" "$dest_dir/"
        ok "Theme $theme_name installed"
    else
        warn "Theme $theme_name not found in $CONFIG_DIR/themes"
    fi
}

install_xfce_icons() {
    local dest_dir="$HOME/.icons"
    mkdir -p "$dest_dir"

    if [[ -d "$dest_dir/WhiteSur-dark" || -d "$dest_dir/WhiteSur" ]]; then
        skip "WhiteSur icons already installed in $dest_dir"
        return 0
    fi

    if [[ -f "$CONFIG_DIR/icons/WhiteSur.tar.gz" ]]; then
        info "Extracting WhiteSur icon themes..."
        tar -xzf "$CONFIG_DIR/icons/WhiteSur.tar.gz" -C "$dest_dir"
        ok "WhiteSur icon themes installed"
    elif [[ -d "$CONFIG_DIR/icons/WhiteSur" || -d "$CONFIG_DIR/icons/WhiteSur-dark" ]]; then
        info "Copying WhiteSur icons..."
        cp -a "$CONFIG_DIR/icons/"WhiteSur* "$dest_dir/" 2>/dev/null || true
        ok "WhiteSur icon themes installed"
    else
        warn "WhiteSur icons not found in $CONFIG_DIR/icons"
    fi
}

install_xfce_wallpapers() {
    local img_dir="$HOME/Pictures"
    [[ -d "$HOME/Imágenes" ]] && img_dir="$HOME/Imágenes"
    local bg_dir="$HOME/.local/share/backgrounds"
    mkdir -p "$img_dir" "$bg_dir"

    if [[ -d "$CONFIG_DIR/wallpapers" ]] && compgen -G "$CONFIG_DIR/wallpapers/*" >/dev/null; then
        info "Installing wallpapers..."
        cp -f "$CONFIG_DIR/wallpapers/"* "$img_dir/" 2>/dev/null || true
        cp -f "$CONFIG_DIR/wallpapers/"* "$bg_dir/" 2>/dev/null || true
        ok "Wallpapers installed to $img_dir and $bg_dir"
    else
        skip "No wallpapers found in $CONFIG_DIR/wallpapers"
    fi
}

apply_xfce_configs() {
    info "Applying XFCE and Thunar configuration templates..."

    # Xfconf channel settings
    local xfconf_src="$CONFIG_DIR/xfce4/xfconf/xfce-perchannel-xml"
    local xfconf_dest="$HOME/.config/xfce4/xfconf/xfce-perchannel-xml"
    if [[ -d "$xfconf_src" ]]; then
        mkdir -p "$xfconf_dest"
        for file in "$xfconf_src"/*.xml; do
            [[ -f "$file" ]] || continue
            apply_template "$file" "$xfconf_dest/$(basename "$file")"
        done
    fi

    # Panel launchers
    local panel_src="$CONFIG_DIR/xfce4/panel"
    local panel_dest="$HOME/.config/xfce4/panel"
    if [[ -d "$panel_src" ]]; then
        mkdir -p "$panel_dest"
        for launcher in "$panel_src"/launcher-*; do
            [[ -d "$launcher" ]] || continue
            local dest_launcher="$panel_dest/$(basename "$launcher")"
            mkdir -p "$dest_launcher"
            cp -a "$launcher/"* "$dest_launcher/" 2>/dev/null || true
        done
        ok "Panel launchers installed"
    fi

    # Desktop settings and icons
    local desktop_src="$CONFIG_DIR/xfce4/desktop"
    local desktop_dest="$HOME/.config/xfce4/desktop"
    if [[ -d "$desktop_src" ]]; then
        mkdir -p "$desktop_dest"
        for file in "$desktop_src"/*; do
            [[ -f "$file" ]] || continue
            apply_template "$file" "$desktop_dest/$(basename "$file")"
        done
    fi

    # Thunar configuration
    local thunar_src="$CONFIG_DIR/Thunar"
    local thunar_dest="$HOME/.config/Thunar"
    if [[ -d "$thunar_src" ]]; then
        mkdir -p "$thunar_dest"
        for file in "$thunar_src"/*; do
            [[ -f "$file" ]] || continue
            apply_template "$file" "$thunar_dest/$(basename "$file")"
        done
    fi

    ok "XFCE and Thunar configurations applied successfully"
}

reload_xfce_session() {
    if pgrep -x xfsettingsd >/dev/null 2>&1 || pgrep -x xfce4-panel >/dev/null 2>&1; then
        info "Reloading active XFCE session components..."
        xfce4-panel -r >/dev/null 2>&1 || true
        xfdesktop --reload >/dev/null 2>&1 || true
        xfsettingsd --replace >/dev/null 2>&1 &
        xfwm4 --replace >/dev/null 2>&1 &
        ok "XFCE session reloaded"
    else
        skip "XFCE session not active (will take effect on next login)"
    fi
}

step_xfce() {
    header "XFCE Desktop Environment"
    install_xfce_packages
    install_xfce_themes
    install_xfce_icons
    install_xfce_wallpapers
    apply_xfce_configs
    reload_xfce_session
}
