#!/usr/bin/env bash
# Claude Code status line.
#   Line 1: model, effort, repo, branch, open PR
#   Line 2: context bar, tokens, estimated session cost
# Input fields: https://code.claude.com/docs/en/statusline

R=$'\033[0m'; BOLD=$'\033[1m'; DIM=$'\033[2m'
RED=$'\033[31m'; GREEN=$'\033[32m'; YELLOW=$'\033[33m'; BLUE=$'\033[34m'; CYAN=$'\033[36m'

# One jq call. The unit separator keeps empty fields, which a tab would collapse.
IFS=$'\x1f' read -r cwd model effort pct tokens size cost pr pr_state worktree < <(
  jq -r '[
    (.workspace.current_dir // .cwd // ""),
    (.model.display_name // ""),
    (.effort.level // ""),
    (.context_window.used_percentage // 0 | floor),
    (.context_window.current_usage // {}
      | (.input_tokens // 0) + (.cache_creation_input_tokens // 0) + (.cache_read_input_tokens // 0)),
    (.context_window.context_window_size // 0),
    (.cost.total_cost_usd // 0),
    (.pr.number // ""),
    (.pr.review_state // ""),
    (.workspace.git_worktree // "")
  ] | map(tostring) | join("\u001f")'
)
pct=${pct:-0}; tokens=${tokens:-0}; size=${size:-0}; cost=${cost:-0}

format_tokens() {
  if [ "$1" -ge 1000000 ]; then
    local tenths=$(( $1 / 100000 ))
    if [ $(( tenths % 10 )) -eq 0 ]; then printf '%dM' $(( tenths / 10 ))
    else printf '%d.%dM' $(( tenths / 10 )) $(( tenths % 10 )); fi
  elif [ "$1" -ge 1000 ]; then printf '%dk' $(( $1 / 1000 ))
  else printf '%d' "$1"; fi
}

# Location: repo folder plus any subfolder, or the ~ path outside a repo.
location="$cwd"
case "$cwd" in "$HOME"|"$HOME"/*) location="~${cwd#"$HOME"}" ;; esac
git_info=""

if [ -n "$cwd" ] && common=$(git -C "$cwd" rev-parse --path-format=absolute --git-common-dir 2>/dev/null); then
  # The common dir belongs to the main checkout, so worktrees show the real repo.
  repo=${common%/.git}
  prefix=$(git -C "$cwd" rev-parse --show-prefix 2>/dev/null)
  location="${repo##*/}${prefix:+/${prefix%/}}"

  branch=""; oid=""; ahead=0; behind=0; changed=0
  while IFS= read -r line; do
    case "$line" in
      "# branch.head "*) branch=${line#"# branch.head "} ;;
      "# branch.oid "*) oid=${line#"# branch.oid "} ;;
      "# branch.ab "*) read -r _ _ ahead behind <<< "$line"; ahead=${ahead#+}; behind=${behind#-} ;;
      "#"*) ;;
      ?*) changed=$((changed + 1)) ;;
    esac
  done < <(git --no-optional-locks -C "$cwd" status --porcelain=v2 --branch 2>/dev/null)
  [ "$branch" = "(detached)" ] && branch=${oid:0:7}

  if [ -n "$branch" ]; then
    color=$GREEN; [ "$changed" -gt 0 ] && color=$YELLOW
    git_info=" on ${color}${branch}"
    [ "$changed" -gt 0 ] && git_info+=" *${changed}"
    git_info+="$R"
    [ "$ahead" -gt 0 ] && git_info+=" ${CYAN}↑${ahead}${R}"
    [ "$behind" -gt 0 ] && git_info+=" ${CYAN}↓${behind}${R}"
  fi
  [ -n "$worktree" ] && git_info+=" ${DIM}[worktree]${R}"
fi

pr_info=""
if [ -n "$pr" ]; then
  case "$pr_state" in
    approved) color=$GREEN ;;
    changes_requested) color=$RED ;;
    draft) color=$DIM ;;
    *) color=$YELLOW ;;
  esac
  pr_info="   ${color}PR #${pr}${R}"
fi

if [ "$pct" -ge 75 ]; then color=$RED
elif [ "$pct" -ge 50 ]; then color=$YELLOW
else color=$GREEN; fi

filled=$(( (pct + 5) / 10 )); [ "$filled" -gt 10 ] && filled=10
bar=""; rest=""
for ((i = 0; i < 10; i++)); do
  if [ "$i" -lt "$filled" ]; then bar+="█"; else rest+="░"; fi
done

usage=""
[ "$size" -gt 0 ] && usage=" ${DIM}· $(format_tokens "$tokens")/$(format_tokens "$size")${R}"

printf '%s%s%s%s   %s%s%s%s%s\n' "$BLUE" "$model" "$R" "${effort:+ ${DIM}· ${effort}${R}}" \
  "$BOLD" "$location" "$R" "$git_info" "$pr_info"
printf '%s%s%s%s%s %s%d%%%s%s   %s$%.2f%s\n' "$color" "$bar" "$R$DIM" "$rest" "$R" \
  "$color" "$pct" "$R" "$usage" "$DIM" "$cost" "$R"
