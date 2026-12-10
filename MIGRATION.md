# Migrating off Nix (temporary)

One-time steps to move each Mac from the old nix-darwin + home-manager setup to
Brewfile + Stow. **Delete this file** once both Macs are done.

The old Nix setup is preserved at tag `archive/nix-darwin`.

> **Order matters.** Your current `~/.zshrc`, `~/.zprofile`, `~/.zshenv`, Git
> and SSH config are links into `/nix/store`. Get the new links in place and
> working **before** removing Nix, or your shell breaks.

## Work Mac (do this first)

**Prepare**

1. Get the new setup: `cd ~/Dotfiles && git fetch && git switch main && git pull --ff-only`
   (or the `refactor/brew-stow` branch before it's merged).
2. Rename the personal SSH key to the standard name:
   ```sh
   mv ~/.ssh/id_ed25519_personal ~/.ssh/id_ed25519
   mv ~/.ssh/id_ed25519_personal.pub ~/.ssh/id_ed25519.pub
   ssh-add --apple-use-keychain ~/.ssh/id_ed25519
   ```
3. Remove what's no longer used:
   ```sh
   brew uninstall corepack
   brew untap aprilnea/tap
   ```
4. Let Homebrew take over the apps installed by hand. `scripts/audit-apps.sh work`
   prints one `brew install --cask --adopt …` line per app; run them.
   - **First** give your terminal (Ghostty) **App Management** permission:
     System Settings → Privacy & Security → App Management, then quit and
     reopen it. Without it every adopt fails with `chgrp … Operation not permitted`.
   - `.pkg` apps (Elgato, Logi, Google Drive) ask for your password.
   - Done on this Mac: everything adopted except Zoom (IT's copy) and
     DisplayLink (newer than Homebrew's), which stay installed by hand.

**Switch**

5. Run `./install.sh` and answer **work**. This first run also applies
   `macos.sh` (Dock size 45 with magnification, etc.).
6. Move the leftover home-manager links aside (`~/.zshenv`, the
   `Home Manager Apps` folder, …):
   ```sh
   cd ~ && find . -maxdepth 4 \( -path ./Library -o -path ./.dotfiles-backup \) -prune -o -lname '/nix/store/*' -print 2>/dev/null | while read -r f; do
     mkdir -p ~/.dotfiles-backup/nix-leftovers/"$(dirname "$f")"
     mv "$f" ~/.dotfiles-backup/nix-leftovers/"$f" && echo "moved $f"
   done
   ```
7. **Open a new terminal.** Check: prompt looks right, `ll` and `gs` work,
   `git whoami` (personal email here, work email inside a `~/code/commerce/`
   repo), `ssh -T git@github.com` and `ssh -T git@github-bc`.
   Don't continue until this all works.

**Remove Nix**

8. Uninstall nix-darwin (restores the `/etc` files it replaced). Use the copy
   that's already installed; answer `y`:
   ```sh
   sudo /run/current-system/sw/bin/darwin-uninstaller
   ```
   Its note that "`/nix/var/nix/profiles/system*` profiles still exist" doesn't
   matter: step 11 deletes all of `/nix`.
9. Run `./install.sh` again. It turns Touch ID for `sudo` back on if the
   restored `/etc/pam.d/sudo_local` doesn't already have it.
10. **Open a new terminal** and repeat the checks from step 7. Also check
    `which eza starship pnpm` all point at `/opt/homebrew/bin`.
11. Uninstall Nix itself (removes the `/nix` volume and the Nix daemon):
    ```sh
    /nix/nix-installer uninstall
    ```
    Then remove what it leaves behind (two small files and an empty folder):
    ```sh
    sudo rm -rf /etc/nix "/Applications/Nix Apps"
    ```
12. Restart the Mac (this also removes the empty `/nix` folder), open a
    terminal, check once more, and run
    `scripts/audit-apps.sh` (every section should say "(none)").

**Repo cleanup (once, from this Mac)**

- [ ] Merge the PR.
- [ ] `git push origin archive/nix-darwin` (the tag).
- [ ] Delete the merged Nix branch: `git branch -D feat/nix-home-manager` and
      `git push origin --delete feat/nix-home-manager`.
- [ ] Drop the stash of old Nix edits (`git stash list`, then `git stash drop`).
      Both edits are already in the new files.
- [ ] Archive `chris-nowicki/mac-setup`: add a "Moved to
      [dotfiles](https://github.com/chris-nowicki/dotfiles)" note at the top of
      its README, push, then `gh repo archive chris-nowicki/mac-setup`.

## Personal Mac

Same idea. No key rename (it already uses `~/.ssh/id_ed25519`) and no work key.

1. `cd ~/Dotfiles && git switch main && git pull --ff-only`
2. **Audit first:** `scripts/audit-apps.sh personal`. For every app or tool it
   lists, decide: shared (`Brewfile`), `Brewfile.personal`, or leave it alone.
   Commit and push the Brewfile changes **before** running `install.sh`.
3. Remove what's no longer used (skip any that aren't installed):
   ```sh
   brew list --cask claude-code && brew uninstall --cask claude-code
   brew uninstall --cask aprilnea/tap/openlogi@latest
   brew untap aprilnea/tap
   ```
   `wispr-flow` is no longer in any Brewfile. Uninstall it too if you don't
   want it on this Mac (`brew uninstall --cask wispr-flow`).
4. Adopt the apps installed by hand (the `--adopt` lines from the audit).
   Give the terminal App Management permission first (see work step 4).
5. Run `./install.sh` and answer **personal**. Before that, check
   `nvm alias default` points at the Node version that has your global npm
   tools (`ls ~/.nvm/versions/node/*/lib/node_modules`); fix it with
   `nvm alias default <version>`. If that Mac has globals you want everywhere,
   add them to `npm-globals` / `npm-globals.personal` first.
6. Then work Mac steps **6 → 12** (leftover links, check, nix-darwin
   uninstaller, re-run, check, Nix uninstall, restart).

## When both Macs are done

- [ ] Delete this file in a small PR (`docs: remove migration guide`).
