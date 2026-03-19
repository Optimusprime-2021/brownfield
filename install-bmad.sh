#!/usr/bin/env bash
# ==============================================================================
# BMAD Setup Script — macOS / Linux (Bash)
# Installs Node.js, VS Code, then BMAD with selectable tool + modules.
# Opens VS Code at the install directory when complete.
#
# Usage:
#   chmod +x install-bmad.sh && ./install-bmad.sh
#   TOOL=github-copilot MODULES=bmm,bmb INSTALL_DIR=~/projects/bmad ./install-bmad.sh
#
# TOOL options      : claude-code (default) | github-copilot | cursor | cline | none
# MODULES options   : comma-separated list of:
#     core (always auto-included, no need to specify)
#     bmm  — BMad Method Agile-AI (DEFAULT — always included)
#     bmb  — BMad Builder (Agent builder)
#     cis  — Creative Intelligence Suite
#     gds  — Game Dev Studio
#     tea  — Test Architect (Enterprise)
#     wds  — Whiteport Design Studio (UX)
# ==============================================================================

set -euo pipefail

INSTALL_DIR="${INSTALL_DIR:-$HOME/bmad-workspace}"
TOOL="${TOOL:-claude-code}"
MODULES="${MODULES:-bmm}"
NVM_VERSION="v0.39.7"

# ── Colors ────────────────────────────────────────────────────────────────────
CYAN='\033[0;36m'; GREEN='\033[0;32m'; YELLOW='\033[1;33m'
RED='\033[0;31m'; BOLD='\033[1m'; GRAY='\033[0;90m'; NC='\033[0m'

step() { echo -e "\n${CYAN}▶  $1${NC}"; }
ok()   { echo -e "   ${GREEN}✔ $1${NC}"; }
warn() { echo -e "   ${YELLOW}⚠ $1${NC}"; }
fail() { echo -e "   ${RED}✖ $1${NC}"; exit 1; }

# ── Validate TOOL ─────────────────────────────────────────────────────────────
valid_tools="claude-code github-copilot cursor cline roo windsurf none"
if ! echo "$valid_tools" | grep -qw "$TOOL"; then
    fail "Invalid TOOL '$TOOL'. Valid options: $valid_tools"
fi

# ── Normalise MODULES ─────────────────────────────────────────────────────────
# Ensure bmm is always present; strip 'core' (CLI auto-includes it); deduplicate

normalise_modules() {
    local raw="$1"
    local result=""
    local has_bmm=false

    IFS=',' read -ra parts <<< "$raw"
    for m in "${parts[@]}"; do
        m="${m// /}"      # trim spaces
        m="${m,,}"        # lowercase
        [[ "$m" == "core" || -z "$m" ]] && continue
        [[ "$m" == "bmm" ]] && has_bmm=true
        result="${result:+$result,}$m"
    done

    # Prepend bmm if missing
    if [[ "$has_bmm" == false ]]; then
        result="bmm${result:+,$result}"
    fi
    echo "$result"
}

MODULE_ARG="$(normalise_modules "$MODULES")"

# ── Banner ────────────────────────────────────────────────────────────────────

echo ""
echo -e "${CYAN}${BOLD}══════════════════════════════════════════════════${NC}"
echo -e "${CYAN}  BMAD Install — $(uname -s)${NC}"
echo -e "  Tool    : ${BOLD}$TOOL${NC}"
echo -e "  Modules : ${BOLD}core (locked) + $MODULE_ARG${NC}"
echo -e "  Dir     : ${BOLD}$INSTALL_DIR${NC}"
echo -e "${CYAN}${BOLD}══════════════════════════════════════════════════${NC}"

# ── OS detection ──────────────────────────────────────────────────────────────
case "$OSTYPE" in
    darwin*) OS="mac" ;;
    linux*)  OS="linux" ;;
    *)       fail "Unsupported OS: $OSTYPE" ;;
esac

# ── Homebrew (macOS only) ─────────────────────────────────────────────────────
if [[ "$OS" == "mac" ]]; then
    step "Checking Homebrew"
    if ! command -v brew &>/dev/null; then
        warn "Not found — installing Homebrew..."
        /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
        [[ -f /opt/homebrew/bin/brew ]] && eval "$(/opt/homebrew/bin/brew shellenv)"
        ok "Homebrew installed"
    else
        ok "Homebrew already installed"
    fi
fi

# ── Node.js via nvm ───────────────────────────────────────────────────────────
step "Checking Node.js"

NVM_DIR="${NVM_DIR:-$HOME/.nvm}"

load_nvm() {
    export NVM_DIR="$HOME/.nvm"
    # shellcheck disable=SC1091
    [ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"
}

if command -v node &>/dev/null; then
    ok "Node.js already installed ($(node --version))"
else
    if [ ! -s "$NVM_DIR/nvm.sh" ]; then
        warn "nvm not found — installing $NVM_VERSION..."
        curl -o- "https://raw.githubusercontent.com/nvm-sh/nvm/$NVM_VERSION/install.sh" | bash
        ok "nvm installed"
    fi
    load_nvm
    warn "Installing Node.js LTS..."
    nvm install --lts
    nvm use --lts
    nvm alias default 'lts/*'
    ok "Node.js installed ($(node --version))"
fi

load_nvm || true

# ── VS Code ───────────────────────────────────────────────────────────────────
step "Checking VS Code"
CODE_BIN=""

if command -v code &>/dev/null; then
    ok "VS Code already installed"
    CODE_BIN="code"
elif [[ "$OS" == "mac" ]]; then
    warn "Not found — installing via Homebrew Cask..."
    brew install --cask visual-studio-code
    MAC_CODE="/Applications/Visual Studio Code.app/Contents/Resources/app/bin/code"
    export PATH="$PATH:/Applications/Visual Studio Code.app/Contents/Resources/app/bin"
    CODE_BIN="${MAC_CODE:-code}"
    ok "VS Code installed"
else
    if command -v snap &>/dev/null; then
        warn "Installing VS Code via snap..."
        sudo snap install code --classic
        CODE_BIN="code"
        ok "VS Code installed"
    elif command -v apt-get &>/dev/null; then
        warn "Installing VS Code via apt..."
        wget -qO- https://packages.microsoft.com/keys/microsoft.asc \
            | gpg --dearmor > /tmp/packages.microsoft.gpg
        sudo install -D -o root -g root -m 644 /tmp/packages.microsoft.gpg \
            /etc/apt/keyrings/packages.microsoft.gpg
        echo "deb [arch=$(dpkg --print-architecture) \
            signed-by=/etc/apt/keyrings/packages.microsoft.gpg] \
            https://packages.microsoft.com/repos/code stable main" \
            | sudo tee /etc/apt/sources.list.d/vscode.list > /dev/null
        sudo apt-get update -q && sudo apt-get install -y code
        CODE_BIN="code"
        ok "VS Code installed"
    else
        warn "Cannot auto-install VS Code. Install manually: https://code.visualstudio.com"
    fi
fi

# Fallback: well-known macOS path
if [[ -z "$CODE_BIN" ]]; then
    MAC_CODE="/Applications/Visual Studio Code.app/Contents/Resources/app/bin/code"
    [[ -f "$MAC_CODE" ]] && CODE_BIN="$MAC_CODE"
fi

# ── Workspace directory ───────────────────────────────────────────────────────
step "Preparing workspace at $INSTALL_DIR"
mkdir -p "$INSTALL_DIR"
ok "Workspace ready"

# ── BMAD install ──────────────────────────────────────────────────────────────
step "Installing BMAD"
echo -e "${GRAY}   Tool    : $TOOL${NC}"
echo -e "${GRAY}   Modules : core (auto) + $MODULE_ARG${NC}"
echo -e "${GRAY}   Dir     : $INSTALL_DIR${NC}"

export CI=true

npx --yes bmad-method@latest install \
    --modules   "$MODULE_ARG" \
    --directory "$INSTALL_DIR" \
    --tools     "$TOOL" \
    --yes

ok "BMAD installed"

# ── Open VS Code ──────────────────────────────────────────────────────────────
step "Opening VS Code at $INSTALL_DIR"

if [[ -n "$CODE_BIN" ]]; then
    if [[ "$OS" == "mac" ]]; then
        open -a "Visual Studio Code" "$INSTALL_DIR" 2>/dev/null \
            || "$CODE_BIN" "$INSTALL_DIR" 2>/dev/null \
            || warn "Could not auto-launch VS Code. Run: code \"$INSTALL_DIR\""
    else
        "$CODE_BIN" "$INSTALL_DIR" &>/dev/null &
        disown
    fi
    ok "VS Code launched"
else
    warn "Open VS Code manually and navigate to: $INSTALL_DIR"
fi

# ── Summary ───────────────────────────────────────────────────────────────────

echo ""
echo -e "${CYAN}${BOLD}══════════════════════════════════════════════════${NC}"
echo -e "${GREEN}${BOLD}  ✔  BMAD setup complete!${NC}"
echo -e "     Workspace : ${BOLD}$INSTALL_DIR${NC}"
echo -e "     Node      : $(node --version 2>/dev/null || echo 'reload shell')"
echo -e "     Tool      : ${BOLD}$TOOL${NC}"
echo -e "     Modules   : ${BOLD}core + $MODULE_ARG${NC}"
echo ""
echo -e "${GRAY}  Available modules for MODULES= env var:${NC}"
echo -e "${GRAY}    bmm  BMad Method Agile-AI (default)${NC}"
echo -e "${GRAY}    bmb  BMad Builder${NC}"
echo -e "${GRAY}    cis  Creative Intelligence Suite${NC}"
echo -e "${GRAY}    gds  Game Dev Studio${NC}"
echo -e "${GRAY}    tea  Test Architect Enterprise${NC}"
echo -e "${GRAY}    wds  Whiteport Design Studio (UX)${NC}"
echo -e "${CYAN}${BOLD}══════════════════════════════════════════════════${NC}"
echo ""
