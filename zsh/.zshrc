# Interactive shell config. Linked into ~ by Stow — edit this repo file.

export HOMEBREW_NO_ENV_HINTS=1
BREW_PREFIX="${HOMEBREW_PREFIX:-/opt/homebrew}"

# PATH: user bins first (Claude Code lives in ~/.local/bin).
export PATH="$HOME/.local/bin:$HOME/bin:$PATH"
typeset -U path PATH

# --- Completion ------------------------------------------------------------
fpath=("$BREW_PREFIX/share/zsh/site-functions" $fpath)
autoload -U compinit && compinit

# --- History ---------------------------------------------------------------
HISTFILE="$HOME/.zhistory"
HISTSIZE=10000
SAVEHIST=10000
setopt hist_fcntl_lock hist_expire_dups_first hist_ignore_dups hist_ignore_space
setopt share_history hist_verify

# Up/down arrows search history for what you've typed so far.
bindkey '^[[A' history-search-backward
bindkey '^[[B' history-search-forward

# --- Tools -----------------------------------------------------------------
eval "$(zoxide init zsh)"
eval "$(starship init zsh)"

# --- Aliases ---------------------------------------------------------------
alias bu="brew upgrade"
alias c="clear"
alias ls="eza --icons=always --group-directories-first"
alias ll="eza -l --git --header --git-ignore --icons=always --group-directories-first"
alias lla='eza -la --git -T --header --git-ignore --ignore-glob=".git" --group-directories-first'
alias rz="source ~/.zshrc"
alias flushdns="sudo dscacheutil -flushcache;sudo killall -HUP mDNSResponder"

alias ..="cd .."
alias ...="cd ../.."
alias ....="cd ../../.."

alias nd="npm run dev"
alias nb="npm run build"
alias pd="pnpm run dev"
alias pb="pnpm run build"
alias lg="lazygit"
alias cc="claude --dangerously-skip-permissions"

# Git
alias g="git"
alias gs="git status"
alias ga="git add"
alias gaa="git add --all"
alias gc="git commit -m"
alias gca="git commit --amend"
alias gco="git checkout"
alias gcb="git checkout -b"
alias gb="git branch"
alias gbd="git branch -d"
alias gp="git push"
alias gpf="git push --force-with-lease"
alias gpu="git push -u origin HEAD"
alias gl="git pull"
alias gf="git fetch"
alias gfa="git fetch --all --prune"
alias gd="git diff"
alias gds="git diff --staged"
alias glog="git log --oneline --graph --decorate"
alias gst="git stash"
alias gstp="git stash pop"
alias gcl="git clone"
alias gm="git merge"
alias gr="git rebase"
alias gri="git rebase -i"

# Work repos: clone the GitHub URL on the clipboard through the github-bc SSH
# alias (work key). Harmless on the personal Mac.
alias gcw='echo "Cloning work repo:" && git clone $(pbpaste | sed "s/github.com/github-bc/g")'
alias gcwm='echo "Mirroring work repo:" && git clone --mirror $(pbpaste | sed "s/github.com/github-bc/g")'

# --- Functions -------------------------------------------------------------

# Prune remote-tracking refs and delete local branches whose upstream is gone.
# Usage: gone            # safe delete (-d, refuses unmerged)
#        gone -f | -D    # force delete (-D)
gone() {
  local flag="-d"
  case "$1" in
    -f|-D|--force) flag="-D" ;;
  esac
  git fetch --prune || return
  local branches
  # Skip branches checked out in the current (*) or another (+) worktree; git can't delete them
  branches=$(git branch -vv | awk '/: gone]/ && $1 != "*" && $1 != "+" {print $1}')
  if [ -z "$branches" ]; then
    echo "No gone branches."
    return
  fi
  echo "$branches" | xargs git branch "$flag"
}

# --- Plugins (keep syntax highlighting last) -------------------------------
ZSH_AUTOSUGGEST_STRATEGY=(history)
[ -f "$BREW_PREFIX/share/zsh-autosuggestions/zsh-autosuggestions.zsh" ] &&
  source "$BREW_PREFIX/share/zsh-autosuggestions/zsh-autosuggestions.zsh"

ZSH_HIGHLIGHT_HIGHLIGHTERS=(main)
[ -f "$BREW_PREFIX/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh" ] &&
  source "$BREW_PREFIX/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh"
