#!/bin/zsh
# Set up (or re-sync) this Mac from ~/Dotfiles. Safe to re-run any time.
#
#   ./install.sh
#
# First run asks "work or personal?" and remembers the answer in
# ~/.config/dotfiles/machine. See README.md for the full new-Mac order.

set -e -u -o pipefail

DOTFILES="${0:A:h}"
MACHINE_FILE="$HOME/.config/dotfiles/machine"
STOW_PACKAGES=(zsh git ssh ghostty starship claude) # streamdeck is NOT stowed
BACKUP_DIR="$HOME/.dotfiles-backup/$(date +%Y-%m-%d_%H%M%S)"
FIRST_RUN=0
BUNDLE_FAILED=0

step() { print -P "\n%F{blue}==>%f %B$1%b"; }
note() { print -P "    $1"; }

# --- 1. Which machine is this? ---------------------------------------------
if [[ -f "$MACHINE_FILE" ]]; then
  MACHINE="$(<"$MACHINE_FILE")"
else
  FIRST_RUN=1
  while true; do
    read "MACHINE?Is this the work or personal Mac? [work/personal] "
    [[ "$MACHINE" == work || "$MACHINE" == personal ]] && break
    echo "Please type 'work' or 'personal'."
  done
  mkdir -p "${MACHINE_FILE:h}"
  print -r -- "$MACHINE" >"$MACHINE_FILE"
fi
if [[ ! -f "$DOTFILES/Brewfile.$MACHINE" ]]; then
  echo "Unknown machine '$MACHINE' in $MACHINE_FILE (expected work or personal)."
  echo "Delete that file and re-run to choose again."
  exit 1
fi
step "Setting up the $MACHINE Mac"

# --- 2. Touch ID for sudo --------------------------------------------------
# /etc/pam.d/sudo_local survives macOS updates. Done first so later sudo
# prompts (some app installers) can use your fingerprint.
step "Touch ID for sudo"
if grep -qs pam_tid.so /etc/pam.d/sudo_local; then
  note "already on"
else
  note "turning it on (asks for your password once)"
  echo "auth       sufficient     pam_tid.so" | sudo tee /etc/pam.d/sudo_local >/dev/null
fi

# --- 3. Homebrew packages --------------------------------------------------
step "Homebrew packages"
if [[ ! -x /opt/homebrew/bin/brew ]]; then
  echo "Homebrew isn't installed. Install it first (README step 2), then re-run."
  exit 1
fi
eval "$(/opt/homebrew/bin/brew shellenv)"
for brewfile in Brewfile "Brewfile.$MACHINE"; do
  note "brew bundle --no-upgrade ($brewfile)"
  brew bundle --no-upgrade --file="$DOTFILES/$brewfile" || BUNDLE_FAILED=1
done

# --- 4. Link config files with Stow -----------------------------------------
# Real directories first: with ~/.ssh or ~/.config missing, files would end
# up written into this repo. --no-folding also links files only, never dirs.
step "Linking config files"
command -v stow >/dev/null || brew install stow
mkdir -p "$HOME/.config"
mkdir -p -m 700 "$HOME/.ssh"
chmod 700 "$HOME/.ssh"

for pkg in "${STOW_PACKAGES[@]}"; do
  # Move anything in the way (old files, Nix links) into a dated backup.
  for src in "$DOTFILES/$pkg"/**/*(.D,@D); do
    [[ "${src:t}" == .DS_Store ]] && continue
    rel="${src#$DOTFILES/$pkg/}"
    target="$HOME/$rel"
    if [[ -e "$target" || -L "$target" ]] && [[ "${target:A}" != "${src:A}" ]]; then
      mkdir -p "$BACKUP_DIR/${rel:h}"
      mv "$target" "$BACKUP_DIR/$rel"
      note "backed up ~/$rel"
    fi
  done
  stow --no-folding --restow --dir="$DOTFILES" --target="$HOME" "$pkg"
  note "linked $pkg"
done
[[ -d "$BACKUP_DIR" ]] && note "backups are in $BACKUP_DIR"

# --- 5. nvm + Node ----------------------------------------------------------
step "nvm and Node"
export NVM_DIR="$HOME/.nvm"
if [[ -s "$NVM_DIR/nvm.sh" ]]; then
  note "nvm already installed"
else
  NVM_TAG="$(curl -fsSL https://api.github.com/repos/nvm-sh/nvm/releases/latest |
    sed -n 's/.*"tag_name": *"\([^"]*\)".*/\1/p')"
  note "installing nvm $NVM_TAG"
  # PROFILE=/dev/null: don't let the installer edit the linked ~/.zshrc
  # (.zprofile already loads nvm).
  curl -fsSL "https://raw.githubusercontent.com/nvm-sh/nvm/$NVM_TAG/install.sh" |
    PROFILE=/dev/null bash
fi
set +e +u +o pipefail # nvm breaks under `set -e -u -o pipefail`
source "$NVM_DIR/nvm.sh"
# Only install Node when there is none. Never change an existing default:
# global npm tools live under one specific Node version.
if [[ -z "$(ls -A "$NVM_DIR/versions/node" 2>/dev/null)" ]]; then
  nvm install --lts && nvm alias default "$(nvm version current)"
fi
NVM_OK=0
if nvm use default >/dev/null; then
  # `brew shellenv` above moved /opt/homebrew/bin to the front, and `nvm use`
  # leaves nvm's folder where it is when it's already on PATH. Put it first so
  # Homebrew's node (a rulesync dependency) can't win.
  path=("$NVM_BIN" ${path:#$NVM_BIN})
fi
if [[ "$(command -v node)" == "$NVM_DIR"/* ]]; then
  NVM_OK=1
  note "Node $(node -v) is the default"
else
  print -P "    %F{yellow}couldn't switch to nvm's default Node (node is ${$(command -v node):-missing}) — skipping global npm tools%f"
fi

# --- 5b. Global npm tools ---------------------------------------------------
# npm-globals (both Macs) + npm-globals.<machine>: one package per line.
# Installed into the default Node; anything already there is left alone.
step "Global npm tools"
(( NVM_OK )) && for list in npm-globals "npm-globals.$MACHINE"; do
  [[ -f "$DOTFILES/$list" ]] || continue
  for pkg in ${(f)"$(grep -Ev '^[[:space:]]*(#|$)' "$DOTFILES/$list")"}; do
    if npm ls -g --depth=0 "$pkg" >/dev/null 2>&1; then
      note "$pkg already installed"
    else
      note "installing $pkg"
      npm install -g "$pkg"
    fi
  done
done
set -e -u -o pipefail

# --- 6. Claude Code (native installer, auto-updates) ------------------------
step "Claude Code"
if [[ -x "$HOME/.local/bin/claude" ]]; then
  note "already installed"
elif brew list --cask claude-code >/dev/null 2>&1; then
  note "installed via Homebrew — run 'brew uninstall --cask claude-code', then re-run"
else
  curl -fsSL https://claude.ai/install.sh | bash
fi

# The status line script is stowed from claude/. settings.json isn't stowed
# (Claude Code rewrites it), so only add the statusLine entry if it's missing.
# jq ships with macOS.
CLAUDE_SETTINGS="$HOME/.claude/settings.json"
[[ -s "$CLAUDE_SETTINGS" ]] || print '{}' > "$CLAUDE_SETTINGS"
if ! jq empty "$CLAUDE_SETTINGS" 2>/dev/null; then
  note "~/.claude/settings.json isn't valid JSON — status line not set"
elif jq -e '.statusLine' "$CLAUDE_SETTINGS" >/dev/null; then
  note "status line already set"
else
  settings_tmp="$(mktemp)"
  jq '.statusLine = {type: "command", command: "bash ~/.claude/statusline-command.sh"}' \
    "$CLAUDE_SETTINGS" > "$settings_tmp"
  cat "$settings_tmp" > "$CLAUDE_SETTINGS" # keeps the file's permissions
  rm "$settings_tmp"
  note "status line added to ~/.claude/settings.json"
fi

# --- 7. Small things --------------------------------------------------------
[[ -f "$HOME/.hushlogin" ]] || touch "$HOME/.hushlogin"

# --- 8. macOS settings (first run only) -------------------------------------
if (( FIRST_RUN )); then
  step "macOS settings (first run only — re-apply any time with ./macos.sh)"
  "$DOTFILES/macos.sh"
fi

# --- Done -------------------------------------------------------------------
step "Done"
if (( BUNDLE_FAILED )); then
  print -P "%F{yellow}Some Homebrew items failed — scroll up for 'brew bundle' errors.%f"
  note "App already installed outside Homebrew? brew install --cask --adopt <name>"
  note "App Store app failed? Sign in to the App Store, then re-run."
fi
cat <<'EOF'

Next (see README "After the script"):
  1. Open a NEW terminal window and check the prompt, aliases and `git whoami`.
  2. SSH keys: ~/.ssh/id_ed25519 (+ ~/.ssh/id_ed25519_bc on work) -> GitHub.
  3. AI tools: git clone git@github.com:chris-nowicki/ai-dotfiles.git ~/AI-Tools && make -C ~/AI-Tools setup
  4. Manual checklist: System Settings toggles, app sign-ins, Mintlify.
EOF
