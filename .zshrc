# If you come from bash you might have to change your $PATH.
# export PATH=$HOME/bin:/usr/local/bin:$PATH/

export PATH=$HOME/bin:$PATH
export PATH="/opt/homebrew/bin:/opt/homebrew/sbin:$PATH"
export PATH="/Users/bjar/.cargo/bin:$PATH"

# Path to your oh-my-zsh installation.
export ZSH="$HOME/.oh-my-zsh"

# Disable theme - we use custom PROMPT below
ZSH_THEME=""

plugins=( git
          zsh-syntax-highlighting
          zsh-autosuggestions
          kube-ps1
        )

source $ZSH/oh-my-zsh.sh

# kube-ps1: only show the k8s segment when a context is set (toggle: kubeon/kubeoff)
KUBE_PS1_HIDE_IF_NOCONTEXT=true
KUBE_PS1_SYMBOL_ENABLE=true

export LIBRARY_PATH=:/usr/local/opt/openssl/lib/

export VISUAL=vim
export EDITOR="$VISUAL"

## Load Git for prompt 
autoload -Uz vcs_info

# Fish-style abbreviated PWD: ~/p/d/project
prompt_pwd_short() {
    local cur="${PWD/#$HOME/~}"
    local -a parts=(${(s:/:)cur})
    (( ${#parts} <= 1 )) && { print -r -- "$cur"; return }
    local out="" seg i
    [[ "$cur" == /* ]] && out="/"
    for (( i = 1; i < ${#parts}; i++ )); do
        seg="${parts[i]}"
        if [[ "$seg" == "~" ]]; then out+="~/"
        elif [[ "$seg" == .* ]]; then out+="${seg[1,2]}/"
        else out+="${seg[1,1]}/"; fi
    done
    out+="${parts[-1]}"
    print -r -- "$out"
}

precmd() {
    vcs_info
    pwd_short="$(prompt_pwd_short)"
    # taken from https://jnrowe.github.io/articles/tips/Zsh_and_the_vcs.html
    if [[ -z "${vcs_info_msg_0_}" ]]; then
        dir_status="%F{2} %f"
    elif [[ -n "$(git diff --cached --name-status 2>/dev/null)" ]]; then
        dir_status="%F{1}*%f"
    elif [[ -n "$(git diff --name-status 2>/dev/null)" ]]; then
        dir_status="%F{3}*%f"
    else
        dir_status="%F{2}*%f"
    fi

    # show status of dotfiles repo (only if bare repo exists)
    config_dir_status=""
    if [[ -d "$HOME/.cfg" ]]; then
        config_dir_status="%F{2} %f"
        if [[ -n "$(config diff --cached --name-status 2>/dev/null)" ]]; then
            config_dir_status="%F{1}#%f"
        elif [[ -n "$(config diff --name-status 2>/dev/null)" ]]; then
            config_dir_status="%F{3}#%f"
        elif [[ -n "$(config log @{u}.. 2>/dev/null)" ]]; then
            config_dir_status="%F{3}#↑%f"
        fi
    fi

}

# Host tag: shown on every machine except a local Mac shell, so a bare prompt means
# "my laptop". Shells a Rex server starts on a remote host have no SSH_CONNECTION,
# so checking only for SSH missed them. CPU and memory never change: computed once.
host_display=""
if [[ -n "$SSH_CONNECTION" || "$OSTYPE" != darwin* ]]; then
    if [[ "$OSTYPE" == darwin* ]]; then
        _cpus=$(sysctl -n hw.ncpu)
        _mem_gb=$(( $(sysctl -n hw.memsize) / 1024**3 ))
    else
        _cpus=$(nproc)
        _mem_gb=$(( $(awk '/^MemTotal/ {print $2}' /proc/meminfo) / 1024**2 ))
    fi
    host_display="[%F{yellow}%m%f %F{8}${_cpus}c·${_mem_gb}G%f] "
    unset _cpus _mem_gb
fi

zstyle ':vcs_info:git:*' formats '%b '

setopt PROMPT_SUBST
PROMPT='%(?..%F{red}x %f)${host_display}%F{cyan}${pwd_short}%f %F{green}${vcs_info_msg_0_}%f${dir_status}${config_dir_status}> '
RPROMPT='$(kube_ps1)'
# Ensure PROMPT_SUBST stays enabled
setopt PROMPT_SUBST

# PERSONAL FUNCTIONS
typeset -U fpath
my_functions=$HOME/.zshfn
fpath=($my_functions $fpath)
autoload -Uz ${my_functions}/*(:t)

export GPG_TTY=$(tty)

PATH=$HOME/.emacs.d/bin:$PATH
PATH+=:/usr/local/opt/coreutils/libexec/gnubin
export PATH

source $HOME/.zsh/aliases

autoload -U +X bashcompinit && bashcompinit

# bun completions
[ -s "/Users/bjar/.bun/_bun" ] && source "/Users/bjar/.bun/_bun"

# bun
export BUN_INSTALL="$HOME/.bun"
export PATH="$BUN_INSTALL/bin:$PATH"

export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"  # This loads nvm
[ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"  # This loads nvm bash_completion

# pnpm
case "$OSTYPE" in
  darwin*) export PNPM_HOME="$HOME/Library/pnpm" ;;
  *) export PNPM_HOME="$HOME/.local/share/pnpm" ;;
esac
case ":$PATH:" in
  *":$PNPM_HOME:"*) ;;
  *) export PATH="$PNPM_HOME:$PATH" ;;
esac
# pnpm end

# Source local env file if it exists
[ -f "$HOME/.local/bin/env" ] && . "$HOME/.local/bin/env"

# Added by Windsurf
export PATH="/Users/bjar/.codeium/windsurf/bin:$PATH"


if command -v pyenv 1>/dev/null 2>&1; then
  eval "$(pyenv init --path)"
  eval "$(pyenv init -)"
fi
#

alias reload='source ~/.zshrc'


# CRITICAL: Ensure prompt substitution is enabled (must be at end of file)
setopt PROMPT_SUBST

export PATH="$HOME/.local/bin:$PATH"

# ── krew (kubectl plugin manager) — adds kubectl stern etc. ──────────────────
export PATH="${KREW_ROOT:-$HOME/.krew}/bin:$PATH"

# ── fzf shell integration (Ctrl-R history, Ctrl-T files, Alt-C dirs) ─────────
command -v fzf >/dev/null && source <(fzf --zsh)

# ── Claude Code multi-session helpers ────────────────────────────────────────
# Pick a worktree with fzf and cd into it.
wt() {
  command -v fzf >/dev/null || { echo "wt: fzf not installed (brew install fzf)" >&2; return 1; }
  git rev-parse --show-toplevel >/dev/null 2>&1 || { echo "wt: not in a git repo" >&2; return 1; }
  local sel
  sel=$(git worktree list | fzf --prompt='worktree> ' --height=40% --reverse \
        --preview 'git -C $(echo {} | awk "{print \$1}") log --oneline -10' \
        | awk '{print $1}')
  [[ -z "$sel" ]] && return 130
  cd "$sel"
}

# Create a new worktree branched from origin/main as a sibling dir, then cd in.
wtnew() {
  local branch="${1:?usage: wtnew <branch-name>}"
  # Note: never name a local `path` in zsh — it's tied to $PATH.
  local root parent dest base
  root=$(git rev-parse --show-toplevel) || return 1
  parent=$(dirname "$root")
  dest="$parent/$(basename "$root")-$branch"
  git fetch origin --quiet
  base=$(git rev-parse --verify --quiet origin/main || git rev-parse --verify --quiet origin/master || echo HEAD)
  git worktree add -b "$branch" "$dest" "$base" || return 1
  cd "$dest"
}

# wt-clean (in ~/.zshfn) for just the current repo. Pass -y to apply.
wt-prune() {
  local main
  main=$(git worktree list --porcelain 2>/dev/null | awk '/^worktree /{print substr($0,10); exit}')
  [[ -n $main ]] || { echo "wt-prune: not in a git repo" >&2; return 1; }
  wt-clean "$@" "$(basename "$main")"
}

# Multi-repo workspace: one dir holding a worktree per repo, all on the same branch.
#   ws <branch> <repo>...   create ~/ws/<branch> with worktrees of ~/git/<repo>, then cd in
#   ws                      pick an existing workspace with fzf and cd in
# Cleanup: worktrees stay registered in their source repos, so wt-prune there handles them.
ws() {
  if (( $# == 0 )); then
    command -v fzf >/dev/null || { echo "ws: fzf not installed (brew install fzf)" >&2; return 1; }
    local sel
    sel=$(ls -d ~/ws/*/ 2>/dev/null | fzf --prompt='workspace> ' --height=40% --reverse \
          --preview 'ls {}')
    [[ -z "$sel" ]] && return 130
    cd "$sel"
    return
  fi
  (( $# >= 2 )) || { echo "usage: ws <branch> <repo>..." >&2; return 1; }
  local branch=$1; shift
  local dir=~/ws/${branch//\//-} repo src base
  # Validate every repo before touching anything, so a typo doesn't leave a half-built workspace.
  for repo in "$@"; do
    [[ -e ~/git/$repo/.git ]] || { echo "ws: no git repo at ~/git/$repo" >&2; return 1; }
  done
  mkdir -p "$dir"
  # Re-runnable: skips repos already in the workspace, reuses the branch if it exists.
  for repo in "$@"; do
    src=~/git/$repo
    if [[ -e $dir/$repo ]]; then
      echo "ws: $repo already in workspace"
    elif git -C "$src" show-ref --verify --quiet "refs/heads/$branch"; then
      git -C "$src" worktree add --quiet "$dir/$repo" "$branch" || return 1
      echo "ws: $repo -> existing $branch"
    else
      git -C "$src" fetch origin --quiet
      base=$(git -C "$src" symbolic-ref --quiet --short refs/remotes/origin/HEAD \
          || git -C "$src" rev-parse --verify --quiet origin/main \
          || git -C "$src" rev-parse --verify --quiet origin/master) \
        || { echo "ws: can't find default branch for $repo" >&2; return 1; }
      # --no-track: with push.default=upstream, tracking origin/main would make `git push` hit main.
      git -C "$src" worktree add --quiet --no-track -b "$branch" "$dir/$repo" "$base" || return 1
      echo "ws: $repo -> new $branch from $base"
    fi
  done
  cd "$dir"
}
# Tab-complete repo names (anything under ~/git with a .git) after the branch argument.
_ws() { (( CURRENT > 2 )) && { local -a repos=(~/git/*/.git(N:h:t)); compadd -a repos; } }
compdef _ws ws

# Claude Code short aliases.
alias cc='claude'
alias ccc='claude --continue'
alias ccr='claude --resume'
alias ccp='claude -p'
alias ccw='claude --worktree'        # creates a worktree, runs claude in current pane
alias nwt='agent --worktree'


# The next line updates PATH for the Google Cloud SDK.
if [ -f '/Users/bjar/Downloads/google-cloud-sdk/path.zsh.inc' ]; then . '/Users/bjar/Downloads/google-cloud-sdk/path.zsh.inc'; fi

# The next line enables shell command completion for gcloud.
if [ -f '/Users/bjar/Downloads/google-cloud-sdk/completion.zsh.inc' ]; then . '/Users/bjar/Downloads/google-cloud-sdk/completion.zsh.inc'; fi

# >>> grok installer >>>
export PATH="$HOME/.grok/bin:$PATH"
fpath=(~/.grok/completions/zsh $fpath)
autoload -Uz compinit && compinit -C
# <<< grok installer <<<
