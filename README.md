# My Dotfiles 🧊

Everything my two Macs (work and personal) need: apps, CLI tools, shell, Git,
SSH config, terminal and macOS preferences. Apple Silicon only.

- **Apps and tools:** `Brewfile` (both Macs) + `Brewfile.work` / `Brewfile.personal`, installed with Homebrew.
- **Config files:** linked into `~` with [GNU Stow](https://www.gnu.org/software/stow/). The files in `~` *are* the repo files, so edits take effect right away.
- **One command:** `./install.sh` sets up a new Mac and is safe to re-run any time.

## Contents

1. [Set up a new Mac](#set-up-a-new-mac)
2. [Daily use](#daily-use)
3. [Work vs personal](#work-vs-personal)
4. [Manual checklist](#manual-checklist)
5. [App notes](#app-notes)
6. [Troubleshooting](#troubleshooting)

## Set up a new Mac

### Before the script

1. **Update macOS** (System Settings → General → Software Update).
2. **Sign in to the App Store** with your Apple ID. The App Store apps in the
   Brewfile can't install without it.
3. **Install Homebrew.** This also installs Apple's command line tools (git):
   ```sh
   /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
   ```
4. **Clone this repo over HTTPS.** It's public, so no SSH key is needed yet:
   ```sh
   git clone https://github.com/chris-nowicki/dotfiles.git ~/Dotfiles
   ```

### Run the script

```sh
cd ~/Dotfiles && ./install.sh
```

The first run asks **work or personal?** and saves the answer to
`~/.config/dotfiles/machine`. Then it:

1. Turns on **Touch ID for `sudo`** (asks for your password once).
2. Installs `Brewfile` + `Brewfile.<machine>` with `brew bundle --no-upgrade`.
3. Links the config packages (`zsh`, `git`, `ssh`, `ghostty`, `starship`, `claude`) with
   Stow. Anything already in the way is moved to `~/.dotfiles-backup/<date>/`,
   never deleted.
4. Installs **nvm** (latest) and, only if there's no Node yet, the current
   **Node LTS**. Then installs any missing global npm tools from `npm-globals`
   + `npm-globals.<machine>` (work: the Mintlify CLI, `mint`; personal: the Cloudflare CLI, `cf`).
5. Installs **Claude Code** with its native installer (it updates itself), and
   points its status line at the linked `~/.claude/statusline-command.sh` if
   `~/.claude/settings.json` has none yet.
6. Creates `~/.hushlogin`.
7. **First run only:** applies the macOS settings in `macos.sh`.

### After the script

1. **Open a new terminal window** and check that the prompt, `ll`, `gs` and `git whoami` work.
2. **Create SSH keys** and add each `.pub` to the matching GitHub account:
   ```sh
   ssh-keygen -t ed25519 -f ~/.ssh/id_ed25519      # personal (both Macs)
   ssh-keygen -t ed25519 -f ~/.ssh/id_ed25519_bc   # work (work Mac only)
   ssh -T git@github.com                           # test personal
   ssh -T git@github-bc                            # test work
   ```
3. **Switch this repo to SSH** so you can push:
   ```sh
   git -C ~/Dotfiles remote set-url origin git@github.com:chris-nowicki/dotfiles.git
   ```
4. **Set up AI tools** (Claude Code rules, skills and, on work, the private work
   vault and MCP servers). Needs the SSH key from step 2:
   ```sh
   git clone git@github.com:chris-nowicki/ai-dotfiles.git ~/AI-Tools && make -C ~/AI-Tools setup
   ```
5. Work through the [manual checklist](#manual-checklist).

## Daily use

| I want to… | Do this |
|---|---|
| Change a shell alias / function | Edit `zsh/.zshrc`, then `rz` (or open a new terminal) |
| Change Git settings | Edit `git/.config/git/config` (work email: `git/.config/git/work`) |
| Change SSH hosts | Edit `ssh/.ssh/config` |
| Change Ghostty / Starship | Edit `ghostty/.config/ghostty/config` / `starship/.config/starship.toml` |
| Change the Claude Code status line | Edit `claude/.claude/statusline-command.sh` (shows up on the next refresh) |
| Add an app or CLI tool | Add a `cask "…"` / `brew "…"` / `mas "…", id: …` line to the right Brewfile, then `./install.sh` |
| Remove an app or tool | Delete its line, then `brew uninstall <name>` (installs never remove anything) |
| Add a global npm tool | Add the package name to `npm-globals` (both) or `npm-globals.work` / `.personal`, then `./install.sh` |
| Change a macOS setting | Edit `macos.sh`, then `./macos.sh` |
| Find apps I installed by hand | `scripts/audit-apps.sh` |
| Update everything | `brew update && brew upgrade`, `mas upgrade`, and `npm update -g` (`install.sh` never upgrades) |

Commit changes on a branch and open a PR. Then on **the other Mac**:

```sh
cd ~/Dotfiles && git switch main && git pull --ff-only && ./install.sh
```

`install.sh` never re-applies `macos.sh` after the first run, so re-running it
won't undo settings you changed by hand. Run `./macos.sh` yourself when you want
the repo's settings back.

## Work vs personal

Almost everything is shared. The differences:

| | Work Mac | Personal Mac |
|---|---|---|
| Extra apps / tools | `Brewfile.work` | `Brewfile.personal` |
| Git email | Work email for repos under `~/code/commerce/` (via `includeIf`) | Personal only (no such folder) |
| SSH keys | `id_ed25519` + `id_ed25519_bc` | `id_ed25519` |

The same `.zshrc`, Git config and SSH config are used on both. The work-only
bits (the `gcw` / `gcwm` aliases, the `github-bc` SSH host, the work `includeIf`)
are simply unused on the personal Mac.

**Never in a Brewfile:** the IT/security tools on the work Mac (Cloudflare WARP,
Okta Verify, Jamf Protect, Self Service, SentinelOne, Obsidian Security). IT
installs and updates them.

## Manual checklist

Things no script can do:

- **System Settings**
  - General → AutoFill & Passwords → turn off **AutoFill Passwords and Passkeys**
  - Control Center → **Spotlight** → Don't Show in Menu Bar
  - Control Center → **Siri** → Don't Show in Menu Bar
- **Sign in and grant permissions:** 1Password, Raycast, Slack, Zoom, Google
  Drive (work Mac), CleanShot, Rectangle Pro, AltTab, Logi Options+, Elgato apps, etc.
  Approve the accessibility / screen-recording prompts as they come up.
- **Install by hand:**
  - Work Mac: the [Mintlify](https://mintlify.com/) desktop app (no Homebrew
    version; the `mint` CLI is installed by `install.sh`)
  - Work Mac: [DisplayLink Manager](https://www.synaptics.com/products/displaylink-graphics/downloads/macos)
    for the dock (the installed version is newer than Homebrew's)
  - Work Mac: **Zoom** comes from IT (Self Service); Homebrew's installer won't
    replace that copy. On the personal Mac it's in `Brewfile.personal`.
- **Bring over Claude Code's memory** (what Claude learned per project). With
  the old Mac's home folder reachable (mounted drive or a copied backup), run
  `scripts/migrate-claude-memory.sh <old-home> --dry-run`, then again without
  `--dry-run`. It copies only `~/.claude/projects/*/memory/` and never
  overwrites. Memory is tied to each repo's full path, so clone repos to the
  same locations as before.
- **Check the macOS settings** (Dock, Finder, clock). Log out and back in if a
  change hasn't shown up.

## App notes

- **Raycast** replaces Spotlight (faster, and apps/folders come first, not web
  results). Plugins: [1Password](https://www.raycast.com/khasbilegt/1password),
  [Homebrew](https://www.raycast.com/nhojb/brew).
- **AltTab** replaces `⌘ Tab` with full window previews, including every window
  of every app (even minimized ones). Set it to take over `⌘ Tab`.
- **Browsers:** Dia / Safari for everyday browsing, Google Chrome for work and
  local development previews (work Mac only).
- **Ghostty** is the terminal: Tokyo Night Storm, MesloLGS Nerd Font Mono 18,
  opacity 0.8, blur 10.
- **Node** is managed by nvm (`nvm install <version>`, `nvm use <version>`).
  `pnpm` comes from Homebrew. Global npm tools belong to one Node version: if
  you change the default (`nvm alias default <version>`), run `./install.sh`
  to reinstall the listed ones under it.
- **Stream Deck:** the Stream Deck runs `streamdeck/restart-streamdeck.sh`
  straight from this repo. It isn't linked with Stow; keep the path.

## Troubleshooting

- **`brew bundle` says an app already exists.** It was installed outside Homebrew.
  Let Homebrew take it over: `brew install --cask --adopt <name>`.
  `scripts/audit-apps.sh` prints the exact commands.
- **`--adopt` fails with `chgrp … Operation not permitted`.** macOS is blocking
  the terminal from changing apps. Turn on your terminal under System Settings →
  Privacy & Security → **App Management**, quit and reopen it, and retry.
- **An App Store app failed.** Sign in to the App Store, then re-run `./install.sh`.
- **A config file looks wrong after `install.sh`.** The old version is in
  `~/.dotfiles-backup/<date>/`. Compare with `diff`.
- **Stow says a file "is not owned by stow".** Something replaced a link with a
  real file. Re-run `./install.sh`; it backs the file up and relinks.
- **Wrong machine type chosen.** Delete `~/.config/dotfiles/machine` and re-run.
- **`claude` points at Homebrew.** Run `brew uninstall --cask claude-code` and
  re-run `./install.sh`, which installs the native version.
