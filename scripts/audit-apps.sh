#!/bin/zsh
# What's installed on this Mac but missing from the Brewfiles?
#
#   scripts/audit-apps.sh
#
# Read-only: changes nothing. Checks three things against Brewfile +
# Brewfile.<machine>:
#   1. Homebrew formulae / casks / taps not listed (via `brew bundle cleanup`)
#   2. App Store apps not listed as `mas` lines
#   3. Apps in /Applications that Homebrew doesn't manage, with the Homebrew
#      cask name when one exists (from Homebrew's public cask list)

set -e -u -o pipefail

DOTFILES="${0:A:h:h}"
MACHINE_FILE="$HOME/.config/dotfiles/machine"
MACHINE="${1:-$(cat "$MACHINE_FILE" 2>/dev/null || true)}"
if [[ "$MACHINE" != work && "$MACHINE" != personal ]]; then
  echo "Usage: scripts/audit-apps.sh [work|personal]"
  echo "(defaults to $MACHINE_FILE, which install.sh writes)"
  exit 1
fi

# Apps that are never in a Brewfile: IT/security tools, Apple/system apps,
# Chrome web apps.
IGNORE=(
  "Cloudflare WARP" "Okta Verify" "JamfProtect" "Self Service" "SentinelOne"
  "Obsidian Security" "Safari" "Utilities"
  "Google Docs" "Google Sheets" "Google Slides"
  "Claude Code URL Handler" # created by Claude Code itself
  "DisplayLink Manager" # elgato-camera-hub's installer installs it
)
# Installed by hand on purpose on the work Mac (see README "Manual checklist").
[[ "$MACHINE" == work ]] && IGNORE+=("zoom.us" "Mintlify")

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
cat "$DOTFILES/Brewfile" "$DOTFILES/Brewfile.$MACHINE" >"$TMP/Brewfile"

echo "Auditing the $MACHINE Mac against Brewfile + Brewfile.$MACHINE"

# --- 1. Homebrew items not in the Brewfiles --------------------------------
echo "\n== Homebrew: installed but not in a Brewfile =="
# App Store apps are left to section 2, which knows the IT apps to ignore.
brew bundle cleanup --file="$TMP/Brewfile" 2>/dev/null |
  awk '/^Would / { p = /^Would (uninstall|untap)/ && !/Mac App Store/ } p' || true
echo "(empty = all good; dependencies are ignored)"

# --- 1b. Global npm tools listed but not installed -------------------------
echo "\n== Global npm tools in npm-globals* but not installed (default Node) =="
missing_npm=()
if [[ -s "$HOME/.nvm/nvm.sh" ]]; then
  set +e +u +o pipefail # nvm breaks under `set -e -u -o pipefail`
  source "$HOME/.nvm/nvm.sh"
  nvm use default >/dev/null 2>&1
  [[ "$(command -v node)" == "$HOME/.nvm/"* ]] && for list in npm-globals "npm-globals.$MACHINE"; do
    [[ -f "$DOTFILES/$list" ]] || continue
    for pkg in ${(f)"$(grep -Ev '^[[:space:]]*(#|$)' "$DOTFILES/$list")"}; do
      npm ls -g --depth=0 "$pkg" >/dev/null 2>&1 || missing_npm+=("$pkg")
    done
  done
  set -e -u -o pipefail
fi
print -l -- "${missing_npm[@]:-(none — install.sh installs any that are missing)}"

# --- 2 + 3. Apps --------------------------------------------------------------
curl -fsSL https://formulae.brew.sh/api/cask.json -o "$TMP/cask.json" ||
  echo "(couldn't download Homebrew's cask list — no suggestions this time)"
brew list --cask -1 >"$TMP/installed-casks" 2>/dev/null || true

python3 -I - "$TMP" "${IGNORE[@]}" <<'PY'
import json, os, re, subprocess, sys

tmp, ignore = sys.argv[1], set(sys.argv[2:])
brewfile = open(os.path.join(tmp, "Brewfile")).read()
listed_mas = {int(m) for m in re.findall(r'^mas .*id:\s*(\d+)', brewfile, re.M)}
listed_casks = set(re.findall(r'^cask "([^"]+)"', brewfile, re.M))
installed_casks = set(open(os.path.join(tmp, "installed-casks")).read().split())

# App bundle name -> cask tokens, from Homebrew's public cask list. Uses the
# `app` artifact, plus any "/Applications/X.app" path in the cask (covers
# casks that install from a .pkg, like Zoom or DisplayLink).
app_to_casks = {}
try:
    for c in json.load(open(os.path.join(tmp, "cask.json"))):
        apps = set()
        for art in c.get("artifacts", []):
            for app in art.get("app", []) if isinstance(art, dict) else []:
                if isinstance(app, str):
                    apps.add(app)
        apps.update(re.findall(r'/Applications/([^/"]+\.app)', json.dumps(c)))
        apps.update(f"{n}.app" for n in c.get("name", []) if isinstance(n, str))
        for app in apps:
            app_to_casks.setdefault(app, []).append(c["token"])
except (OSError, ValueError):
    pass
# Casks whose metadata doesn't name the app they install.
for app, tok in {"DisplayLink Manager.app": "displaylink"}.items():
    app_to_casks.setdefault(app, []).append(tok)

# Apps that installed casks own.
owned = set()
for tok in installed_casks:
    owned.update(a for a, toks in app_to_casks.items() if tok in toks)

def app_store_id(path):
    if not os.path.isdir(os.path.join(path, "Contents", "_MASReceipt")):
        return None
    out = subprocess.run(["mdls", "-raw", "-name", "kMDItemAppStoreAdamID", path],
                         capture_output=True, text=True).stdout.strip()
    return int(out) if out.isdigit() else 0

missing_mas, to_adopt, has_cask, no_cask = [], [], [], []
for folder in ("/Applications", os.path.expanduser("~/Applications")):
    if not os.path.isdir(folder):
        continue
    for name in sorted(os.listdir(folder)):
        if not name.endswith(".app") or name[:-4] in ignore or name in owned:
            continue
        path = os.path.join(folder, name)
        if os.path.islink(path):
            continue
        mas_id = app_store_id(path)
        if mas_id is not None:
            if mas_id not in listed_mas:
                missing_mas.append(f'mas "{name[:-4]}", id: {mas_id}')
            continue
        toks = app_to_casks.get(name, [])
        listed = [t for t in toks if t in listed_casks]
        if listed:
            to_adopt.append((name, listed[0]))
        elif toks:
            has_cask.append((name, toks[0]))
        else:
            no_cask.append((name, None))

print("\n== App Store apps not in a Brewfile ==")
print("\n".join(missing_mas) or "(none)")
print("\n== In a Brewfile, but installed by hand (let Homebrew take it over) ==")
print("\n".join(f"brew install --cask --adopt {t}   # {n}" for n, t in to_adopt) or "(none)")
print("\n== Not in any Brewfile, but a cask exists ==")
print("   (add to a Brewfile, then adopt it as above)")
print("\n".join(f'cask "{t}"   # {n}' for n, t in has_cask) or "(none)")
print("\n== Apps with no Homebrew cask (install by hand / README checklist) ==")
print("\n".join(n for n, _ in no_cask) or "(none)")
PY
