# Shared by both Macs. Machine-only extras live in Brewfile.work /
# Brewfile.personal. install.sh runs this with `brew bundle --no-upgrade`.
#
# Not here on purpose:
# - Claude Code: native installer (install.sh), so it auto-updates. Never add
#   the claude-code cask — it creates a second `claude`.
# - Node: nvm (install.sh). corepack: dropped (conflicts with brew pnpm).
# - IT/security tools on the work Mac (Cloudflare WARP, Okta Verify, Jamf
#   Protect, Self Service, SentinelOne, Obsidian Security) — IT manages them.

# --- CLI tools -------------------------------------------------------------
brew "eza"                     # modern ls
brew "gh"                      # GitHub CLI
brew "lazygit"                 # git TUI
brew "mas"                     # Mac App Store CLI (for the mas lines below)
brew "mole"                    # tw93 Mac cleaner
brew "pnpm"
brew "rulesync"                # sync AI coding rules across projects
brew "starship"                # prompt
brew "stow"                    # links the config packages in this repo
brew "zoxide"                  # smarter cd
brew "zsh-autosuggestions"
brew "zsh-syntax-highlighting"

# --- Apps ------------------------------------------------------------------
cask "1password"
cask "alt-tab"
cask "capcut"
cask "chatgpt"
cask "claude"                  # Claude desktop app (not Claude Code)
cask "cleanshot"
cask "codex"
cask "elgato-camera-hub"
cask "elgato-control-center"
cask "elgato-stream-deck"
cask "ghostty"
cask "google-chrome"
cask "google-drive"
cask "herdr-app"
cask "logi-options+"
cask "obs"
cask "obsidian"
cask "raycast"                 # Raycast 2
cask "rectangle-pro"
cask "screen-studio"
cask "slack"
cask "spotify"
cask "t3-code"
cask "thebrowsercompany-dia"
cask "visual-studio-code"
cask "zed"
cask "zoom"

# --- Fonts -----------------------------------------------------------------
cask "font-anonymous-pro"
cask "font-geist"
cask "font-geist-mono"
cask "font-inter"
cask "font-meslo-lg-nerd-font" # Ghostty's font
cask "font-reenie-beanie"

# --- Mac App Store (sign in to the App Store first) ------------------------
mas "1Password for Safari", id: 1569813296
mas "Final Cut Pro", id: 424389933
mas "Keynote", id: 409183694
mas "Numbers", id: 409203825
mas "Numbers Creator Studio", id: 361304891
mas "Pages", id: 409201541
mas "Pixelmator Pro", id: 1289583905
mas "Speedtest", id: 1153157709
