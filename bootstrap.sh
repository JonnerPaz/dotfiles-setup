#!/usr/bin/env bash
set -euo pipefail

RED='\033[0;31m'; GREEN='\033[0;32m'; YELLOW='\033[1;33m'; BLUE='\033[0;34m'; NC='\033[0m'
info()    { printf "${BLUE}[INFO]${NC}  %s\n" "$*"; }
success() { printf "${GREEN}[OK]${NC}    %s\n" "$*"; }
warn()    { printf "${YELLOW}[WARN]${NC}  %s\n" "$*"; }
error()   { printf "${RED}[ERROR]${NC} %s\n" "$*"; exit 1; }

DOTFILES_DIR="$(cd "$(dirname "$0")" && pwd)/dotfiles"
BIN_DIR="$HOME/.local/bin"

detect_distro() {
    if [ ! -f /etc/os-release ]; then
        error "No se pudo detectar la distro (/etc/os-release no existe)"
    fi
    . /etc/os-release
    case "${ID:-}" in
        ubuntu|debian) echo "apt" ;;
        fedora)        echo "dnf" ;;
        *)             error "Distro no soportada: ${ID:-desconocida}. Solo Ubuntu/Debian/Fedora" ;;
    esac
}

install_system_packages() {
    local pm="$1"
    local pkgs=(git curl wget unzip tar gzip zsh fzf chafa)

    if command -v wayland-sensors &>/dev/null || [ -n "${WAYLAND_DISPLAY:-}" ]; then
        pkgs+=(wl-clipboard)
    else
        pkgs+=(xclip)
    fi

    info "Instalando paquetes del sistema con $pm..."
    case "$pm" in
        apt)
            sudo apt-get update -qq
            sudo apt-get install -y -qq "${pkgs[@]}"
            ;;
        dnf)
            sudo dnf install -y "${pkgs[@]}"
            ;;
    esac
    success "Paquetes del sistema instalados"
}

install_neovim() {
    command -v nvim &>/dev/null && { info "neovim ya instalado"; return; }
    info "Instalando neovim..."
    curl -sL "https://github.com/neovim/neovim/releases/latest/download/nvim-linux64.tar.gz" -o /tmp/nvim-linux64.tar.gz
    tar -xf /tmp/nvim-linux64.tar.gz -C /tmp
    mkdir -p "$HOME/.local"
    rm -rf "$HOME/.local/nvim"
    mv /tmp/nvim-linux64 "$HOME/.local/nvim"
    mkdir -p "$BIN_DIR"
    ln -sf "$HOME/.local/nvim/bin/nvim" "$BIN_DIR/nvim"
    rm -f /tmp/nvim-linux64.tar.gz
    success "neovim instalado"
}

install_ripgrep() {
    command -v rg &>/dev/null && { info "ripgrep ya instalado"; return; }
    info "Instalando ripgrep..."
    local url
    url="$(curl -s https://api.github.com/repos/BurntSushi/ripgrep/releases/latest | \
        grep browser_download_url | grep musl | grep x86_64 | head -1 | sed -E 's/.*"([^"]+)".*/\1/')"
    [ -z "$url" ] && { warn "No se pudo obtener URL de ripgrep"; return; }
    local tmp; tmp="$(mktemp -d)"
    curl -sL "$url" | tar -xz -C "$tmp" --strip-components=1
    cp "$tmp/rg" "$BIN_DIR/rg"
    chmod +x "$BIN_DIR/rg"
    rm -rf "$tmp"
    success "ripgrep instalado"
}

install_fd() {
    command -v fd &>/dev/null && { info "fd ya instalado"; return; }
    info "Instalando fd..."
    local url
    url="$(curl -s https://api.github.com/repos/sharkdp/fd/releases/latest | \
        grep browser_download_url | grep musl | grep x86_64 | head -1 | sed -E 's/.*"([^"]+)".*/\1/')"
    [ -z "$url" ] && { warn "No se pudo obtener URL de fd"; return; }
    local tmp; tmp="$(mktemp -d)"
    curl -sL "$url" | tar -xz -C "$tmp" --strip-components=1
    cp "$tmp/fd" "$BIN_DIR/fd"
    chmod +x "$BIN_DIR/fd"
    rm -rf "$tmp"
    success "fd instalado"
}

install_bat() {
    command -v bat &>/dev/null && { info "bat ya instalado"; return; }
    info "Instalando bat..."
    local url
    url="$(curl -s https://api.github.com/repos/sharkdp/bat/releases/latest | \
        grep browser_download_url | grep musl | grep x86_64 | head -1 | sed -E 's/.*"([^"]+)".*/\1/')"
    [ -z "$url" ] && { warn "No se pudo obtener URL de bat"; return; }
    local tmp; tmp="$(mktemp -d)"
    curl -sL "$url" | tar -xz -C "$tmp" --strip-components=1
    cp "$tmp/bat" "$BIN_DIR/bat"
    chmod +x "$BIN_DIR/bat"
    rm -rf "$tmp"
    success "bat instalado"
}

install_delta() {
    command -v delta &>/dev/null && { info "delta ya instalado"; return; }
    info "Instalando delta..."
    local url
    url="$(curl -s https://api.github.com/repos/dandavison/delta/releases/latest | \
        grep browser_download_url | grep musl | grep x86_64 | head -1 | sed -E 's/.*"([^"]+)".*/\1/')"
    [ -z "$url" ] && { warn "No se pudo obtener URL de delta"; return; }
    local tmp; tmp="$(mktemp -d)"
    curl -sL "$url" | tar -xz -C "$tmp" --strip-components=1
    cp "$tmp/delta" "$BIN_DIR/delta"
    chmod +x "$BIN_DIR/delta"
    rm -rf "$tmp"
    success "delta instalado"
}

install_lazygit() {
    command -v lazygit &>/dev/null && { info "lazygit ya instalado"; return; }
    info "Instalando lazygit..."
    local url
    url="$(curl -s https://api.github.com/repos/jesseduffield/lazygit/releases/latest | \
        grep browser_download_url | grep Linux_x86_64 | head -1 | sed -E 's/.*"([^"]+)".*/\1/')"
    [ -z "$url" ] && { warn "No se pudo obtener URL de lazygit"; return; }
    local tmp; tmp="$(mktemp -d)"
    curl -sL "$url" -o "$tmp/lazygit.tar.gz"
    tar -xf "$tmp/lazygit.tar.gz" -C "$tmp"
    cp "$tmp/lazygit" "$BIN_DIR/lazygit"
    chmod +x "$BIN_DIR/lazygit"
    rm -rf "$tmp"
    success "lazygit instalado"
}

install_zoxide() {
    command -v zoxide &>/dev/null && { info "zoxide ya instalado"; return; }
    info "Instalando zoxide..."
    curl -sS https://raw.githubusercontent.com/ajeetdsouza/zoxide/main/install.sh | bash
    success "zoxide instalado"
}

install_rust() {
    command -v rustc &>/dev/null && { info "Rust ya instalado"; return; }
    info "Instalando Rust..."
    curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y
    . "$HOME/.cargo/env"
    success "Rust instalado"
}

install_fnm() {
    command -v fnm &>/dev/null && { info "fnm ya instalado"; return; }
    info "Instalando fnm..."
    curl -fsSL https://fnm.vercel.app/install | bash
    export PATH="$HOME/.local/share/fnm:$PATH"
    eval "$(fnm env --shell bash 2>/dev/null || fnm env 2>/dev/null || true)"
    info "Instalando Node.js LTS via fnm..."
    fnm install --lts 2>/dev/null || true
    success "fnm + Node.js LTS instalados"
}

install_pnpm() {
    command -v pnpm &>/dev/null && { info "pnpm ya instalado"; return; }
    info "Instalando pnpm..."
    curl -fsSL https://get.pnpm.io/install.sh | sh -
    success "pnpm instalado"
}

install_uv() {
    command -v uv &>/dev/null && { info "uv ya instalado"; return; }
    info "Instalando uv..."
    curl -LsSf https://astral.sh/uv/install.sh | sh
    success "uv instalado"
}

install_ohmyzsh() {
    [ -d "$HOME/.oh-my-zsh" ] && { info "Oh My Zsh ya instalado"; return; }
    info "Instalando Oh My Zsh..."
    sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended
    success "Oh My Zsh instalado"
}

install_zsh_plugins() {
    local custom_dir="${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}"
    local plugin_dir="$custom_dir/plugins/zsh-syntax-highlighting"

    if [ -d "$plugin_dir" ]; then
        info "zsh-syntax-highlighting ya instalado"
        return
    fi
    info "Instalando zsh-syntax-highlighting..."
    git clone --depth 1 https://github.com/zsh-users/zsh-syntax-highlighting.git "$plugin_dir"
    success "zsh-syntax-highlighting instalado"
}

install_dotfiles() {
    info "Instalando dotfiles..."

    if [ ! -d "$DOTFILES_DIR" ]; then
        error "Directorio de dotfiles no encontrado: $DOTFILES_DIR"
    fi

    for f in .zshrc .zshenv .bashrc .gitconfig; do
        if [ -f "$HOME/$f" ] && [ ! -L "$HOME/$f" ]; then
            cp "$HOME/$f" "$HOME/$f.bak.$(date +%s)" 2>/dev/null || true
            warn "Backup de $f creado"
        fi
        ln -sf "$DOTFILES_DIR/$f" "$HOME/$f"
    done

    mkdir -p "$HOME/.local/bin"
    if [ -f "$HOME/.local/bin/env" ] && [ ! -L "$HOME/.local/bin/env" ]; then
        cp "$HOME/.local/bin/env" "$HOME/.local/bin/env.bak.$(date +%s)" 2>/dev/null || true
    fi
    ln -sf "$DOTFILES_DIR/.local/bin/env" "$HOME/.local/bin/env"

    mkdir -p "$HOME/.config"
    if [ -d "$HOME/.config/nvim" ] && [ ! -L "$HOME/.config/nvim" ]; then
        cp -r "$HOME/.config/nvim" "$HOME/.config/nvim.bak.$(date +%s)" 2>/dev/null || true
        warn "Backup de nvim config creado"
    fi
    rm -rf "$HOME/.config/nvim"
    ln -sf "$DOTFILES_DIR/.config/nvim" "$HOME/.config/nvim"

    success "Dotfiles instalados como symlinks"
}

set_default_shell() {
    local zsh_path
    zsh_path="$(command -v zsh)" || { warn "zsh no encontrado"; return; }
    if [ "$SHELL" != "$zsh_path" ]; then
        info "Cambiando shell por defecto a zsh..."
        if chsh -s "$zsh_path" 2>/dev/null; then
            success "Shell cambiada a zsh (requiere reiniciar sesión)"
        else
            warn "No se pudo cambiar la shell. Ejecuta: chsh -s $zsh_path"
        fi
    else
        info "zsh ya es la shell por defecto"
    fi
}

post_install_neovim() {
    info "Sincronizando plugins de neovim (Lazy.nvim)..."
    nvim --headless "+Lazy! sync" +qa 2>/dev/null || true
    success "Plugins de neovim sincronizados"
}

# =============================================================================
main() {
    printf "\n${BLUE}╔═══════════════════════════════════════╗${NC}\n"
    printf "${BLUE}║      Bootstrap - Entorno de desarrollo ║${NC}\n"
    printf "${BLUE}╚═══════════════════════════════════════╝${NC}\n\n"

    mkdir -p "$BIN_DIR"
    export PATH="$BIN_DIR:$PATH"

    local pkg_manager; pkg_manager="$(detect_distro)"
    . /etc/os-release
    info "Distro: ${PRETTY_NAME:-$ID}"
    echo ""

    install_system_packages "$pkg_manager"
    echo ""

    install_neovim
    install_ripgrep
    install_fd
    install_bat
    install_delta
    install_lazygit
    install_zoxide
    echo ""

    install_rust
    echo ""

    install_fnm
    install_pnpm
    echo ""

    install_uv
    echo ""

    install_ohmyzsh
    install_zsh_plugins
    echo ""

    install_dotfiles
    echo ""

    set_default_shell
    echo ""

    post_install_neovim

    printf "\n${GREEN}╔═══════════════════════════════════════╗${NC}\n"
    printf "${GREEN}║      ¡Instalación completada!         ║${NC}\n"
    printf "${GREEN}╚═══════════════════════════════════════╝${NC}\n"
    printf "  Cierra y abre una nueva terminal o ejecuta: exec zsh\n\n"
}

main
