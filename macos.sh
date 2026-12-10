#!/bin/zsh
# macOS preferences shared by both Macs. install.sh runs this on the FIRST run
# only; re-run it yourself any time:  ./macos.sh
# It overwrites these settings and restarts the Dock, Finder and menu bar.
#
# Settings with no `defaults` key are in README "Manual checklist".

set -e

# --- Dock -------------------------------------------------------------------
defaults write com.apple.dock tilesize -int 45
defaults write com.apple.dock magnification -bool true
defaults write com.apple.dock minimize-to-application -bool true
defaults write com.apple.dock autohide -bool true
defaults write com.apple.dock show-recents -bool false

# --- Desktop & Stage Manager ------------------------------------------------
defaults write com.apple.WindowManager GloballyEnabled -bool false            # Stage Manager off
defaults write com.apple.WindowManager EnableStandardClickToShowDesktop -bool false
defaults write com.apple.WindowManager AppWindowGroupingBehavior -bool true   # app windows: all at once
defaults write com.apple.WindowManager StandardHideWidgets -bool false        # show widgets on desktop

# --- General ----------------------------------------------------------------
defaults write NSGlobalDomain AppleShowAllExtensions -bool true
defaults write NSGlobalDomain com.apple.swipescrolldirection -bool false     # natural scrolling off

# --- Finder -----------------------------------------------------------------
defaults write com.apple.finder FXEnableExtensionChangeWarning -bool false
defaults write com.apple.finder FXDefaultSearchScope -string "SCcf"          # search current folder
defaults write com.apple.finder NewWindowTarget -string "PfHm"               # new windows open Home
defaults write com.apple.finder ShowPathbar -bool true
defaults write com.apple.finder ShowStatusBar -bool true
defaults write com.apple.finder ShowTabView -bool true
defaults write com.apple.finder ShowExternalHardDrivesOnDesktop -bool false
defaults write com.apple.finder ShowHardDrivesOnDesktop -bool false
defaults write com.apple.finder ShowMountedServersOnDesktop -bool false
defaults write com.apple.finder ShowRemovableMediaOnDesktop -bool false

# --- Menu bar clock ---------------------------------------------------------
defaults write com.apple.menuextra.clock ShowDate -int 0                      # date when space allows
defaults write com.apple.menuextra.clock ShowDayOfWeek -bool false
defaults write com.apple.menuextra.clock ShowSeconds -bool true
defaults write com.apple.menuextra.clock FlashDateSeparators -bool false

# --- Apply ------------------------------------------------------------------
killall Dock Finder SystemUIServer 2>/dev/null || true
echo "macOS settings applied."
