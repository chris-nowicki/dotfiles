# AGENTS.md

Instructions for AI agents working in `~/Dotfiles`. Human docs: `README.md`.

## What this is

Config for two Apple Silicon Macs: a **work** laptop (user `chris.nowicki`) and a
**personal** Mac (user `wix`). No Nix (removed; old setup is tag
`archive/nix-darwin`).

- **Apps / CLI tools:** Homebrew. `Brewfile` is shared; `Brewfile.work` and
  `Brewfile.personal` add machine-only items.
- **Config files:** Stow packages, each mirroring `~`: `zsh/`, `git/`, `ssh/`,
  `ghostty/`, `starship/`, `claude/`. Linked file-by-file (`stow --no-folding`).
  `claude/` holds only the status line script. Never stow
  `~/.claude/settings.json`: Claude Code rewrites it, and it differs per Mac.
  `install.sh` adds just the `statusLine` entry when it's missing.
- **`install.sh`:** idempotent setup. Reads the machine type from
  `~/.config/dotfiles/machine` (asks on first run), Touch ID sudo,
  `brew bundle --no-upgrade`, backs up conflicts to `~/.dotfiles-backup/<date>/`
  then stows, nvm (+ Node LTS only if none), global npm tools from
  `npm-globals*`, Claude Code native installer, and `macos.sh` on the first
  run only.
- **`macos.sh`:** `defaults write` preferences. **`scripts/audit-apps.sh`:**
  read-only report of installed things missing from the Brewfiles.
- **`streamdeck/`:** a script the Stream Deck runs from its repo path. Not stowed.

## Where to change what

Use the "Daily use" table in `README.md`; don't duplicate it here. In short:
edit the **repo file** (the `~` copies are links to it), and put apps in the
Brewfile matching where they're needed (shared unless the user says
work-only or personal-only).

## Rules

- **Never commit secrets or keys.** SSH keys live only in `~/.ssh` on each Mac.
  `.gitignore` blocks `id_*`; don't weaken it.
- **Edit repo files, never `~` copies.** If a `~` file isn't a link into this
  repo, `install.sh` will back it up and relink. Don't hand-place config.
- **Ask before** running `./install.sh`, `./macos.sh`, `brew uninstall`,
  `brew bundle cleanup --force`, or anything with `sudo`. Reading and dry runs
  (`scripts/audit-apps.sh`, `brew bundle check`) are fine.
- **Keep `--no-upgrade`.** Upgrading is a separate, explicit user action.
- **Never add to a Brewfile:** the `claude-code` cask (Claude Code uses the
  native installer), `corepack` (conflicts with `pnpm`), `wispr-flow` (not
  allowed at work), `openlogi`, or the work Mac's IT/security tools (Cloudflare
  WARP, Okta Verify, Jamf Protect, Self Service, SentinelOne, Obsidian Security).
- **Work Mac only, not Homebrew-managed on purpose:** Zoom (IT's copy; it's in
  `Brewfile.personal` only) and DisplayLink (installed by hand). Don't add them
  to the shared or work Brewfile.
- **Global npm tools** go in `npm-globals` / `npm-globals.<machine>` (one
  package per line), never `npm install -g` by hand. The Mintlify CLI is npm
  `mint` (work). Homebrew's `mint` formula is an unrelated Swift tool: never
  add it. Don't change the nvm default; the work Mac's globals live under
  Node 22.17.1.
- **Check a token exists** before adding it (`brew info --cask <name>` /
  `brew info <name>`).
- Shared files must work on **both** Macs: no hardcoded usernames or absolute
  `/Users/...` paths; use `~` / `$HOME`.
- **Git:** branch off `main`, Conventional Commits (`feat(brew): add herdr`),
  PR with `gh`. No AI attribution in commits or PRs.

## Checking a change

- Shell: `zsh -n zsh/.zshrc`, then a new terminal (or `rz`).
- Brewfile: `brew bundle check --file=Brewfile` (and the machine file).
- Scripts: `zsh -n install.sh macos.sh scripts/audit-apps.sh`.
- Git / SSH: `git config -f git/.config/git/config --list`,
  `ssh -G github.com | grep identityfile`.
- After app changes: `scripts/audit-apps.sh` should list nothing unexpected.
