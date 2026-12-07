#!/usr/bin/env bash
set -e

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
OS="$(uname -s)"

echo "==> Detected OS: $OS"
echo "==> Dotfiles dir: $DOTFILES_DIR"

# ---------------------------------------------------------------------------
# Install fish
# ---------------------------------------------------------------------------
install_fish() {
    if command -v fish &>/dev/null; then
        echo "==> fish already installed: $(command -v fish)"
        return
    fi
    echo "==> Installing fish..."
    case "$OS" in
        Darwin)
            brew install fish
            ;;
        Linux)
            if command -v dnf &>/dev/null; then
                sudo dnf install -y fish
            elif command -v apt &>/dev/null; then
                sudo apt update && sudo apt install -y fish
            else
                echo "ERROR: Unsupported Linux distro — install fish manually." >&2
                exit 1
            fi
            ;;
        FreeBSD)
            sudo pkg install -y fish
            ;;
        *)
            echo "ERROR: Unsupported OS: $OS" >&2
            exit 1
            ;;
    esac
}

# ---------------------------------------------------------------------------
# Install starship
# ---------------------------------------------------------------------------
install_starship() {
    if command -v starship &>/dev/null; then
        echo "==> starship already installed: $(command -v starship)"
        return
    fi
    echo "==> Installing starship..."
    curl -sS https://starship.rs/install.sh | sh
}

# ---------------------------------------------------------------------------
# Install zoxide
# ---------------------------------------------------------------------------
install_zoxide() {
    if command -v zoxide &>/dev/null; then
        echo "==> zoxide already installed: $(command -v zoxide)"
        return
    fi
    echo "==> Installing zoxide..."
    case "$OS" in
        Darwin)
            brew install zoxide
            ;;
        Linux)
            if command -v dnf &>/dev/null; then
                sudo dnf install -y zoxide
            elif command -v apt &>/dev/null; then
                sudo apt update && sudo apt install -y zoxide
            else
                echo "WARN: Cannot install zoxide — install manually via cargo or https://github.com/ajeetdsouza/zoxide" >&2
            fi
            ;;
        FreeBSD)
            sudo pkg install -y zoxide
            ;;
    esac
}

# ---------------------------------------------------------------------------
# Install eza
# ---------------------------------------------------------------------------
install_eza() {
    if command -v eza &>/dev/null; then
        echo "==> eza already installed: $(command -v eza)"
        return
    fi
    echo "==> Installing eza..."
    case "$OS" in
        Darwin)
            brew install eza
            ;;
        Linux)
            if command -v dnf &>/dev/null; then
                sudo dnf install -y eza
            elif command -v apt &>/dev/null; then
                sudo apt update && sudo apt install -y eza
            else
                echo "WARN: Cannot install eza — install manually via cargo or GitHub releases." >&2
            fi
            ;;
        FreeBSD)
            sudo pkg install -y eza
            ;;
    esac
}

# ---------------------------------------------------------------------------
# Install neovim
# ---------------------------------------------------------------------------
install_nvim() {
    if command -v nvim &>/dev/null; then
        echo "==> nvim already installed: $(command -v nvim)"
        return
    fi
    echo "==> Installing nvim..."
    case "$OS" in
        Darwin)
            brew install neovim
            ;;
        Linux)
            if command -v dnf &>/dev/null; then
                sudo dnf install -y neovim
            elif command -v snap &>/dev/null; then
                sudo snap install nvim --classic
            elif command -v apt &>/dev/null; then
                echo "WARN: apt neovim is outdated. Installing via snap..."
                sudo apt install -y snapd && sudo snap install nvim --classic
            else
                echo "WARN: Cannot install nvim — install manually from https://github.com/neovim/neovim/releases" >&2
            fi
            ;;
        FreeBSD)
            sudo pkg install -y neovim gmake
            ;;
    esac
}

# ---------------------------------------------------------------------------
# Install tmux
# ---------------------------------------------------------------------------
install_tmux() {
    if command -v tmux &>/dev/null; then
        echo "==> tmux already installed: $(command -v tmux)"
        return
    fi
    echo "==> Installing tmux..."
    case "$OS" in
        Darwin)
            brew install tmux
            ;;
        Linux)
            if command -v dnf &>/dev/null; then
                sudo dnf install -y tmux
            elif command -v apt &>/dev/null; then
                sudo apt update && sudo apt install -y tmux
            else
                echo "WARN: Cannot install tmux — install manually." >&2
            fi
            ;;
        FreeBSD)
            sudo pkg install -y tmux
            ;;
    esac
}

# ---------------------------------------------------------------------------
# Symlink tmux config + install TPM
# ---------------------------------------------------------------------------
link_tmux() {
    local target="$DOTFILES_DIR/tmux/tmux.conf"
    local link="$HOME/.tmux.conf"

    if [ -f "$link" ] && [ ! -L "$link" ]; then
        echo "==> Backing up existing .tmux.conf to .tmux.conf.bak"
        mv "$link" "${link}.bak"
    fi

    ln -sf "$target" "$link"
    echo "==> Linked $link -> $target"

    # Install TPM if not present
    if [ ! -d "$HOME/.tmux/plugins/tpm" ]; then
        echo "==> Installing TPM (Tmux Plugin Manager)..."
        git clone https://github.com/tmux-plugins/tpm "$HOME/.tmux/plugins/tpm"
    else
        echo "==> TPM already installed"
    fi
}

# ---------------------------------------------------------------------------
# Symlink fish conf.d/ files individually (preserves machine-local files
# like uv.env.fish, package-installed snippets, etc.). Platform-specific
# files self-guard with uname checks.
# ---------------------------------------------------------------------------
link_config() {
    mkdir -p ~/.config/fish/conf.d
    for src in "$DOTFILES_DIR"/fish/conf.d/*.fish; do
        local name link
        name="$(basename "$src")"
        link="$HOME/.config/fish/conf.d/$name"

        if [ -e "$link" ] && [ ! -L "$link" ]; then
            echo "==> Backing up existing $name to $name.bak"
            mv "$link" "${link}.bak"
        fi

        ln -sf "$src" "$link"
        echo "==> Linked $link -> $src"
    done

    # Remove the old monolithic config.fish symlink if it's still around
    local old="$HOME/.config/fish/config.fish"
    if [ -L "$old" ]; then
        echo "==> Removing stale config.fish symlink (replaced by conf.d/)"
        rm "$old"
    fi
}

# ---------------------------------------------------------------------------
# Set fish as default shell
# ---------------------------------------------------------------------------
set_default_shell() {
    local fish_path
    fish_path="$(command -v fish)"

    if ! grep -qF "$fish_path" /etc/shells; then
        echo "==> Adding $fish_path to /etc/shells"
        echo "$fish_path" | sudo tee -a /etc/shells
    fi

    if [ "$SHELL" = "$fish_path" ]; then
        echo "==> fish is already the default shell"
    else
        chsh -s "$fish_path"
        echo "==> Default shell set to fish (re-login to take effect)"
    fi
}

# ---------------------------------------------------------------------------
# Symlink nvim config
# ---------------------------------------------------------------------------
link_nvim() {
    mkdir -p ~/.config
    local target="$DOTFILES_DIR/nvim"
    local link="$HOME/.config/nvim"

    if [ -d "$link" ] && [ ! -L "$link" ]; then
        echo "==> Backing up existing nvim config to nvim.bak"
        mv "$link" "${link}.bak"
    fi

    ln -sfn "$target" "$link"
    echo "==> Linked $link -> $target"
}

# ---------------------------------------------------------------------------
# Symlink XFCE desktop configs (FreeBSD only)
# ---------------------------------------------------------------------------
link_xfce() {
    if [ "$OS" != "FreeBSD" ]; then
        echo "==> Skipping XFCE config (not FreeBSD)"
        return
    fi

    echo "==> Linking XFCE desktop configs..."

    # Directories to symlink: dotfiles path -> ~/.config path
    local -A dirs=(
        ["xfce4"]="xfce4"
        ["autostart"]="autostart"
        ["picom"]="picom"
        ["rofi"]="rofi"
        ["plank"]="plank"
        ["fontconfig"]="fontconfig"
        ["qt5ct"]="qt5ct"
        ["conky"]="conky"
        ["gtk-3.0"]="gtk-3.0"
        ["Thunar"]="Thunar"
        ["pulse"]="pulse"
        ["lf"]="lf"
    )

    for src in "${!dirs[@]}"; do
        local target="$DOTFILES_DIR/xfce/$src"
        local link="$HOME/.config/${dirs[$src]}"

        if [ -d "$link" ] && [ ! -L "$link" ]; then
            echo "    Backing up $link -> ${link}.bak"
            mv "$link" "${link}.bak"
        fi

        ln -sfn "$target" "$link"
        echo "    Linked $link -> $target"
    done

    # Starship config (single file)
    ln -sf "$DOTFILES_DIR/xfce/starship.toml" "$HOME/.config/starship.toml"
    echo "    Linked ~/.config/starship.toml"

    # Custom scripts
    mkdir -p "$HOME/.local/bin"
    for script in "$DOTFILES_DIR"/xfce/scripts/*; do
        local name
        name="$(basename "$script")"
        ln -sf "$script" "$HOME/.local/bin/$name"
        echo "    Linked ~/.local/bin/$name"
    done
}

# ---------------------------------------------------------------------------
# Symlink Sway/Wayland desktop configs (FreeBSD only)
# ---------------------------------------------------------------------------
link_sway() {
    if [ "$OS" != "FreeBSD" ]; then
        echo "==> Skipping Sway config (not FreeBSD)"
        return
    fi

    echo "==> Linking Sway/Wayland desktop configs..."

    # Directories to symlink: dotfiles path -> ~/.config path
    local -A dirs=(
        ["sway"]="sway"
        ["waybar"]="waybar"
        ["fuzzel"]="fuzzel"
        ["mako"]="mako"
    )

    for src in "${!dirs[@]}"; do
        local target="$DOTFILES_DIR/$src"
        local link="$HOME/.config/${dirs[$src]}"

        if [ -d "$link" ] && [ ! -L "$link" ]; then
            echo "    Backing up $link -> ${link}.bak"
            mv "$link" "${link}.bak"
        fi

        ln -sfn "$target" "$link"
        echo "    Linked $link -> $target"
    done

    # Single fish conf.d file for Sway TTY autostart
    mkdir -p "$HOME/.config/fish/conf.d"
    local autostart_target="$DOTFILES_DIR/fish/conf.d/01-sway-autostart.fish"
    local autostart_link="$HOME/.config/fish/conf.d/01-sway-autostart.fish"
    if [ -f "$autostart_link" ] && [ ! -L "$autostart_link" ]; then
        echo "    Backing up $autostart_link -> ${autostart_link}.bak"
        mv "$autostart_link" "${autostart_link}.bak"
    fi
    ln -sf "$autostart_target" "$autostart_link"
    echo "    Linked $autostart_link"
}

# ---------------------------------------------------------------------------
# Symlink Claude Code settings — applies bypassPermissions on trusted machines
# (run this dotfiles bootstrap only on personal/home boxes, never on a
# work-managed laptop where the security stance differs).
# ---------------------------------------------------------------------------
link_claude() {
    mkdir -p ~/.claude
    local target="$DOTFILES_DIR/claude/settings.json"
    local link="$HOME/.claude/settings.json"

    if [ -f "$link" ] && [ ! -L "$link" ]; then
        echo "==> Backing up existing $link -> ${link}.bak"
        mv "$link" "${link}.bak"
    fi

    ln -sf "$target" "$link"
    echo "==> Linked $link -> $target"
}

# ---------------------------------------------------------------------------
# Symlink Zed editor config (all platforms)
# ---------------------------------------------------------------------------
link_zed() {
    echo "==> Linking Zed config..."
    mkdir -p "$HOME/.config/zed"

    # keymap.json: no secrets, safe to symlink (live-tracked).
    local kmlink="$HOME/.config/zed/keymap.json"
    if [ -f "$kmlink" ] && [ ! -L "$kmlink" ]; then
        echo "    Backing up $kmlink -> ${kmlink}.bak"
        mv "$kmlink" "${kmlink}.bak"
    fi
    ln -sf "$DOTFILES_DIR/zed/keymap.json" "$kmlink"
    echo "    Linked $kmlink"

    # settings.json: COPIED, not symlinked — it holds a host-specific Ollama
    # address you fill in per machine (the repo ships an OLLAMA_HOST placeholder).
    local stlink="$HOME/.config/zed/settings.json"
    if [ ! -e "$stlink" ]; then
        cp "$DOTFILES_DIR/zed/settings.json" "$stlink"
        echo "    Copied settings.json (EDIT it: replace OLLAMA_HOST with your Ollama host:port)"
    else
        echo "    settings.json already exists — left untouched (see zed/README.md to re-sync)"
    fi
}

# ---------------------------------------------------------------------------
# Symlink Ghostty config (OS-specific: the two platforms need different shells
# and keybind modifiers, so there are two source files)
#   - Linux (this box): ghostty/config.linux — bash, ctrl+shift keybinds,
#     GNOME/Adwaita desktop integration (dark header, tabs-in-titlebar).
#   - macOS:            ghostty/config       — fish, cmd keybinds, quick-term.
# ---------------------------------------------------------------------------
link_ghostty() {
    echo "==> Linking Ghostty config..."
    mkdir -p "$HOME/.config/ghostty"
    local src link="$HOME/.config/ghostty/config"
    case "$OS" in
        Linux)  src="$DOTFILES_DIR/ghostty/config.linux" ;;
        Darwin) src="$DOTFILES_DIR/ghostty/config" ;;
        *)      echo "    Skipping Ghostty (no config for $OS)"; return ;;
    esac
    if [ -e "$link" ] && [ ! -L "$link" ]; then
        echo "    Backing up existing config -> config.bak"
        mv "$link" "${link}.bak"
    fi
    ln -sf "$src" "$link"
    echo "    Linked $link -> $src"
}

# ---------------------------------------------------------------------------
# Symlink rofi config + Catppuccin Mocha theme (Linux only — the GNOME box's
# app launcher, bound to Ctrl+Alt+Space; must be launched forced onto XWayland,
# see rofi/config.rasi). No rofi on the Macs.
# ---------------------------------------------------------------------------
link_rofi() {
    [ "$OS" = "Linux" ] || { echo "==> Skipping rofi config (not Linux)"; return; }
    echo "==> Linking rofi config..."
    mkdir -p "$HOME/.config/rofi"
    for name in config.rasi catppuccin-mocha.rasi; do
        local src="$DOTFILES_DIR/rofi/$name" link="$HOME/.config/rofi/$name"
        if [ -e "$link" ] && [ ! -L "$link" ]; then
            echo "    Backing up existing rofi/$name -> ${name}.bak"
            mv "$link" "${link}.bak"
        fi
        ln -sf "$src" "$link"
        echo "    Linked $link -> $src"
    done
}

# ---------------------------------------------------------------------------
# Symlink ~/.local/bin helper scripts (all platforms)
# ---------------------------------------------------------------------------
link_bin() {
    echo "==> Linking ~/.local/bin scripts..."
    mkdir -p "$HOME/.local/bin"
    for script in "$DOTFILES_DIR"/bin/*; do
        [ -f "$script" ] || continue
        local name
        name="$(basename "$script")"
        ln -sf "$script" "$HOME/.local/bin/$name"
        echo "    Linked ~/.local/bin/$name"
    done
}

# ---------------------------------------------------------------------------
# Symlink neomutt config (neomuttrc + mailcap) into ~/.config/neomutt.
# File-level so machine-local files in the dir are left alone.
# ---------------------------------------------------------------------------
link_neomutt() {
    mkdir -p "$HOME/.config/neomutt"
    for name in neomuttrc mailcap; do
        local target="$DOTFILES_DIR/neomutt/$name"
        local link="$HOME/.config/neomutt/$name"
        if [ -e "$link" ] && [ ! -L "$link" ]; then
            echo "==> Backing up existing neomutt/$name to ${name}.bak"
            mv "$link" "${link}.bak"
        fi
        ln -sf "$target" "$link"
        echo "==> Linked $link -> $target"
    done
}

# ---------------------------------------------------------------------------
# Symlink irssi config into ~/.irssi. File-level on purpose: never link the
# whole dir (it holds OTR private keys in otr/, control sockets, and large
# third-party scripts/ that are not tracked here).
# ---------------------------------------------------------------------------
link_irssi() {
    mkdir -p "$HOME/.irssi"
    for name in config default.theme startup; do
        local target="$DOTFILES_DIR/irssi/$name"
        local link="$HOME/.irssi/$name"
        if [ -e "$link" ] && [ ! -L "$link" ]; then
            echo "==> Backing up existing irssi/$name to ${name}.bak"
            mv "$link" "${link}.bak"
        fi
        ln -sf "$target" "$link"
        echo "==> Linked $link -> $target"
    done
}

# ---------------------------------------------------------------------------
# Symlink Doom Emacs private config (init/config/packages.el) into ~/.config/doom.
# Doom itself must be installed first:
#   git clone --depth 1 --recurse-submodules https://github.com/doomemacs/doomemacs ~/.config/emacs
#   ~/.config/emacs/bin/doom sync        # (--recurse-submodules matters: modules
#                                        #  live in the doomemacs/modules submodule)
# ---------------------------------------------------------------------------
link_doom() {
    mkdir -p "$HOME/.config/doom"
    for name in init.el config.el packages.el; do
        local target="$DOTFILES_DIR/doom/$name"
        local link="$HOME/.config/doom/$name"
        if [ -e "$link" ] && [ ! -L "$link" ]; then
            echo "==> Backing up existing doom/$name to ${name}.bak"
            mv "$link" "${link}.bak"
        fi
        ln -sf "$target" "$link"
        echo "==> Linked $link -> $target"
    done
}

# ---------------------------------------------------------------------------
# Terminal-mail sync script + its cron. mail-sync.sh drives mbsync (gmail +
# novalconsultancy-via-DavMail) and `notmuch new`; both mbsync calls are wrapped
# in `timeout` so a hung DavMail connection can't hold the lock and starve every
# later run. Linked into ~/bin (where the cron expects it), not ~/.local/bin.
# The mail stack itself (neomuttrc/msmtp/mbsync/davmail accounts + app passwords)
# is set up separately — this only installs the sync driver and its schedule.
# ---------------------------------------------------------------------------
link_mail() {
    mkdir -p "$HOME/bin"
    local target="$DOTFILES_DIR/mail/mail-sync.sh"
    local link="$HOME/bin/mail-sync.sh"
    if [ -e "$link" ] && [ ! -L "$link" ]; then
        echo "==> Backing up existing bin/mail-sync.sh to mail-sync.sh.bak"
        mv "$link" "${link}.bak"
    fi
    ln -sf "$target" "$link"
    echo "==> Linked $link -> $target"

    # Install the */10 cron entry if it isn't already scheduled.
    if crontab -l 2>/dev/null | grep -Fq "$HOME/bin/mail-sync.sh"; then
        echo "==> mail-sync cron already present"
    else
        {
            crontab -l 2>/dev/null
            echo "# Sync mail (mbsync) + reindex (notmuch) every 10 min"
            echo "*/10 * * * * $HOME/bin/mail-sync.sh"
        } | crontab -
        echo "==> Installed mail-sync cron (*/10 * * * *)"
    fi
}

# ---------------------------------------------------------------------------
# Conky cheatsheet panel (one floating panel, tmux/neomutt tabs). The config
# and its GNOME autostart are linked here; the render/switch scripts
# (conky-cheatsheet, conky-tab) ride along via link_bin into ~/.local/bin, which
# the config calls by absolute path. Flip tabs with `conky-tab [tmux|neomutt]`.
# ---------------------------------------------------------------------------
link_conky() {
    mkdir -p "$HOME/.config/conky" "$HOME/.config/autostart" "$HOME/.cache"
    for pair in \
        "conky/cheatsheet.conf:.config/conky/cheatsheet.conf" \
        "conky/conky-cheatsheet.desktop:.config/autostart/conky-cheatsheet.desktop"
    do
        local target="$DOTFILES_DIR/${pair%%:*}"
        local link="$HOME/${pair##*:}"
        if [ -e "$link" ] && [ ! -L "$link" ]; then
            echo "==> Backing up existing $(basename "$link") to $(basename "$link").bak"
            mv "$link" "${link}.bak"
        fi
        ln -sf "$target" "$link"
        echo "==> Linked $link -> $target"
    done
    # Seed the active-tab state file if absent.
    [ -f "$HOME/.cache/conky-cheatsheet.tab" ] || echo tmux > "$HOME/.cache/conky-cheatsheet.tab"
}

# ---------------------------------------------------------------------------
# Run
# ---------------------------------------------------------------------------
install_fish
install_starship
install_zoxide
install_eza
install_nvim
install_tmux
link_config
link_nvim
link_tmux
link_xfce
link_sway
link_claude
link_zed
link_ghostty
link_rofi
link_bin
link_neomutt
link_irssi
link_doom
link_mail
link_conky
set_default_shell

echo ""
echo "==> Done! Start a new shell or run: exec fish"
echo "==> Open nvim and run :Lazy sync to install plugins"
