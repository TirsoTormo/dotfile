# Dotfiles & XFCE Desktop Suite 🐧

One-shot modular dotfiles, modern terminal workflow, and customized XFCE desktop setup for Debian and Ubuntu systems powered by Nala — fast, reproducible, and completely automated.

---

## Tech Stack & Tools 🛠️

- **OS & Package Management:** Debian / Ubuntu, [Nala](https://gitlab.com/volian/nala) (parallel APT frontend with mirror speed benchmarking).
- **Desktop Environment:** XFCE 4 (`xfwm4`, `xfce4-panel`, `xfconf`, `thunar`), Mc-OS-CTLina-XFCE-Dark theme, WhiteSur icon pack, Inter typography.
- **Terminal & Shell:** [Ghostty](https://ghostty.org/) (Apple System Colors theme), [Zsh](https://www.zsh.org/) + [Oh My Zsh](https://ohmyz.sh/) (autosuggestions, syntax-highlighting, fzf-tab).
- **CLI Tools:** [eza](https://github.com/eza-community/eza), [bat](https://github.com/sharkdp/bat), [zoxide](https://github.com/ajeetdsouza/zoxide), [ripgrep](https://github.com/BurntSushi/ripgrep), [fd](https://github.com/sharkdp/fd), [fzf](https://github.com/junegunn/fzf), [fastfetch](https://github.com/fastfetch-cli/fastfetch).
- **Typography:** DepartureMono Nerd Font, Inter Font.
- **Applications:** Visual Studio Code (with themes & extensions), LibreWolf Browser, GitHub CLI (`gh`), Obsidian (via Flathub), Broot.
- **Architecture:** Pure Bash modular engine (`core/`, `modules/`, `config/`), idempotent execution, and automated backup management.

---

## Features ⚡

- **One-shot Full Setup** — Run `./install.sh` to configure the terminal, desktop environment, themes, fonts, and application suite in minutes.
- **Granular Module Execution** — Run only the steps you need (e.g., `./install.sh xfce`, `./install.sh ghostty zsh`, `./install.sh apps`).
- **Live Configuration Exporter (`export.sh`)** — Snapshot your active system configs, themes, icons, and panel setup directly into the repository with a single command.
- **Automatic Portability & Templating** — Absolute paths (`/home/username`) are automatically normalized to `{{USER_HOME}}` placeholders upon export and expanded upon install, ensuring complete portability across any user or machine.
- **Customized XFCE Desktop** — Automated panel setup with custom launchers, Whiskermenu favorites, CPU graph, keyboard shortcuts, window manager tweaks, and wallpaper configuration.
- **Pre-packaged Themes & Icons** — Includes MacOS-inspired Mc-OS Dark theme and WhiteSur icon themes pre-compressed for instant installation and lightweight git storage.
- **Modern Terminal Stack** — Configures Ghostty with blurred background opacity, DepartureMono Nerd Font, Apple System Colors, and Zsh with autosuggestions and fast tab completion.
- **Fastfetch with Custom Logos** — Customized system overview with random ASCII logos and color palette preview.
- **Standalone Application Manager (`apps.sh`)** — Independently install or update VS Code (with extensions), LibreWolf, GitHub CLI, Obsidian, and Broot.
- **Safe & Non-Destructive** — Automatically creates timestamped backups in `~/.dotfile-backup/` before modifying or replacing any existing configuration.
- **Zero Telemetry & Clean Repos** — Only official upstream software repositories and public sources are used; no proprietary trackers or private data.

---

## Building Process & What I Learned 🧠

- **Why I built this:** Existing dotfiles repositories are often tightly coupled to a single machine, filled with hardcoded paths, or written as monolithic spaghetti scripts that are risky to run twice. I wanted a clean, idempotent, and fully modular system for Debian/Ubuntu that handles everything from desktop styling (XFCE) to developer tooling (Ghostty, Zsh, VS Code) while keeping configuration export and installation effortlessly reproducible.
- **Challenges faced:**
  - *Portability without path breakage:* XFCE and desktop shortcuts store absolute `$HOME` paths inside XML and YAML configurations. Solved this with a custom lightweight templating engine in `core/sys.sh` that converts paths to `{{USER_HOME}}` on export and dynamically expands them during installation.
  - *Smooth session reloading:* Applying XFCE settings live without forcing a reboot or crashing active sessions required orchestrating `xfconfd`, restarting `xfce4-panel`, and triggering `xfsettingsd --replace` safely.
  - *Repository performance:* Storing full icon themes uncompressed would introduce tens of thousands of loose SVG files. Solved by creating clean, automated tarball packaging in `export.sh` and extraction in `modules/xfce.sh`.
- **Key learnings:** Designing robust, modular shell scripts adhering to POSIX standards with strict error trapping (`set -euo pipefail`), leveraging Nala's package policy inspection to avoid redundant installations, and structuring code separation between reusable primitives (`core/`) and domain logic (`modules/`).

---

## How to Run / Usage 💻

### 1. Installation & Environment Restore

Clone the repository and run the main installer:

```bash
# Clone the repository
git clone https://github.com/TirsoTormo/dotfile.git
cd dotfile

# Make scripts executable (if needed)
chmod +x *.sh modules/*.sh core/*.sh

# Run full setup (terminal, desktop, CLI tools, and applications)
./install.sh
```

#### Selective Module Installation:

```bash
# Install only the XFCE desktop environment and themes
./install.sh xfce

# Install only terminal, shell, and CLI utilities
./install.sh ghostty zsh cli fastfetch

# Install only applications
./install.sh apps

# List available modules
./install.sh --list

# Skip Nerd Font download
./install.sh --no-font
```

---

### 2. Standalone Application Manager (`apps.sh`)

Install or update specific applications independently:

```bash
# Install all applications
./apps.sh

# Install individual applications
./apps.sh gh         # GitHub CLI (official repository)
./apps.sh vscode     # Visual Studio Code + extensions + settings.json
./apps.sh librewolf  # LibreWolf Privacy Browser
./apps.sh obsidian   # Obsidian Note Taking (via Flathub)
./apps.sh broot      # Broot interactive directory navigator
./apps.sh extra      # Utilities (mousepad, xarchiver, libreoffice, etc.)

# List available applications
./apps.sh --list
```

---

### 3. Export & Snapshot System Configurations (`export.sh`)

Whenever you make changes to your desktop, panel, shortcuts, or terminal settings, export them back into the repository:

```bash
# Export everything (XFCE, Terminal, and Applications)
./export.sh

# Export specific categories
./export.sh xfce       # XFCE configs, panel launchers, themes, icons, and wallpapers
./export.sh terminal   # Ghostty, Fastfetch, and Zsh dotfiles
./export.sh apps       # VS Code settings/extensions and Broot configs

# List export targets
./export.sh --list
```

---

## Project Structure 📁

```text
dotfile/
├── install.sh          # Main installer & module orchestrator
├── export.sh           # Configuration snapshot & templating tool
├── apps.sh             # Standalone application installer
├── setup_nala.sh       # Nala package manager installation & mirror setup
├── core/
│   ├── logger.sh       # Color-coded logging primitives (info, ok, warn, die, header)
│   ├── pkg.sh          # Nala wrapper & repository management helpers
│   └── sys.sh          # System detection, sudo keep-alive, template & backup engine
├── modules/
│   ├── ghostty.sh      # Ghostty installation, theme & default terminal configuration
│   ├── zsh.sh          # Zsh shell, Oh My Zsh, plugins & login shell configuration
│   ├── cli.sh          # Modern CLI toolkit (eza, bat, zoxide, ripgrep, fd, fzf)
│   ├── fastfetch.sh    # Fastfetch setup with custom images and ASCII logo scripts
│   ├── fonts.sh        # DepartureMono Nerd Font installer & fontconfig cache refresh
│   ├── xfce.sh         # XFCE desktop, Mc-OS Dark theme, WhiteSur icons, panel & shortcuts
│   └── apps.sh         # VS Code, LibreWolf, GitHub CLI, Obsidian, and Broot installers
└── config/             # Versioned configuration templates ({{USER_HOME}} portable)
    ├── ghostty/        # Ghostty terminal configuration
    ├── zsh/            # .zshrc configuration
    ├── fastfetch/      # Fastfetch config and logo assets
    ├── xfce4/          # Xfconf channel XMLs, panel launchers, desktop layout
    ├── Thunar/         # Custom actions (uca.xml) and accelerators
    ├── themes/         # Mc-OS-CTLina-XFCE-Dark theme archive
    ├── icons/          # WhiteSur icon themes archive
    ├── wallpapers/     # Desktop background and panel wallpaper images
    ├── Code/           # VS Code settings.json and extensions.txt list
    └── broot/          # Broot configuration, verbs, and skins
```

---

## Security & Privacy 🔒

- **Zero Telemetry:** No analytics, tracking, or data collection of any kind.
- **Official Sources Only:** Repositories, keys, and packages are sourced directly from upstream official providers (Microsoft, LibreWolf, GitHub CLI, Ryanoasis Nerd Fonts, Flathub).
- **Safe Backups:** Existing user configurations are never overwritten silently; backups are preserved in `~/.dotfile-backup/<timestamp>/`.
- **Public-Safe Defaults:** No private credentials, browser cookies, SSH keys, or personal vault contents are stored in the repository templates.

---

## License

This project is open-source and available under the [MIT License](LICENSE).
