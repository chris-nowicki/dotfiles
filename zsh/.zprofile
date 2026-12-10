# Login shell setup. Runs before .zshrc.

# Homebrew: PATH, MANPATH, fpath, HOMEBREW_PREFIX.
eval "$(/opt/homebrew/bin/brew shellenv)"

# nvm (Node versions). Installed by install.sh into ~/.nvm.
export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"
[ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"
