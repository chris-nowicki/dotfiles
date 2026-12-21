#!/bin/zsh
# Copy Claude Code's memory from an old Mac (or a backup) to this one.
#
#   scripts/migrate-claude-memory.sh <old-home> [--dry-run]
#
# <old-home> is the old Mac's home folder, e.g. a mounted volume
# (/Volumes/Macintosh HD/Users/chris.nowicki) or a copied backup.
#
# Claude Code keeps memory per project folder in
# ~/.claude/projects/<folder-path>/memory/. Only those memory/ folders are
# copied: no session transcripts, nothing from temporary scratch folders.
# Existing files are never overwritten, so it is safe to re-run.
#
# Memory is keyed by the project's full path, so it only shows up again if
# your username and repo locations are the same as on the old Mac.

set -e -u -o pipefail

if [[ $# -lt 1 || $# -gt 2 || ( $# -eq 2 && "$2" != --dry-run ) ]]; then
  echo "Usage: scripts/migrate-claude-memory.sh <old-home> [--dry-run]"
  exit 1
fi

SRC="${1%/}/.claude/projects"
DST="$HOME/.claude/projects"
DRY_RUN="${2:-}"

if [[ ! -d "$SRC" ]]; then
  echo "No Claude projects folder at $SRC"
  exit 1
fi

copied=0
skipped=0
for memdir in "$SRC"/*/memory(N/); do
  project="${memdir:h:t}"
  # Session scratchpads live under /private/tmp and are never worth keeping.
  [[ "$project" == -private-tmp-* ]] && continue

  for file in "$memdir"**/*(N.); do
    rel="${file#$memdir/}"
    target="$DST/$project/memory/$rel"
    if [[ -e "$target" ]]; then
      skipped=$((skipped + 1))
      continue
    fi
    if [[ "$DRY_RUN" == --dry-run ]]; then
      echo "would copy $project/memory/$rel"
    else
      mkdir -p "${target:h}"
      cp -p "$file" "$target"
    fi
    copied=$((copied + 1))
  done
done

if [[ "$DRY_RUN" == --dry-run ]]; then
  echo "Dry run: $copied file(s) would be copied, $skipped already present."
else
  echo "Copied $copied memory file(s); skipped $skipped that already existed."
fi
