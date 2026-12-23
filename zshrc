# zmodload zsh/zprof
zmodload zsh/datetime
zmodload -F zsh/stat b:zstat

# Performance optimizations
DISABLE_AUTO_UPDATE="true"
DISABLE_MAGIC_FUNCTIONS="true"
DISABLE_COMPFIX="true"

# Autosuggestions performance optimizations
ZSH_AUTOSUGGEST_BUFFER_MAX_SIZE="20"
ZSH_AUTOSUGGEST_MANUAL_REBIND=1
ZSH_AUTOSUGGEST_USE_ASYNC=1

# Clone zcomet if necessary.
# Keep this above the instant prompt block because first-run bootstrapping may touch the network.
typeset -g ZCOMET_FILE="${ZDOTDIR:-${HOME}}/.zcomet/bin/zcomet.zsh"

if [[ ! -r "$ZCOMET_FILE" ]]; then
  if (( $+commands[git] )); then
    command git clone https://github.com/agkozak/zcomet.git "${ZDOTDIR:-${HOME}}/.zcomet/bin" 2>/dev/null || \
      print -u2 "warning: unable to bootstrap zcomet; continuing without plugin manager"
  else
    print -u2 "warning: git not found; unable to bootstrap zcomet"
  fi
fi

# Enable Powerlevel10k instant prompt. Should stay close to the top of ~/.zshrc.
# Initialization code that may require console input (password prompts, [y/n]
# confirmations, etc.) must go above this block; everything else may go below.
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

# Initialize zcomet
if [[ -r "$ZCOMET_FILE" ]]; then
  source "$ZCOMET_FILE"
else
  zcomet() { return 0; }
fi

# PATH (initialized before compinit and aliases so conditional checks see installed tools)
typeset -U path PATH

path_contains() {
  local entry
  for entry in "${path[@]}"; do
    [[ "$entry" == "$1" ]] && return 0
  done
  return 1
}

path_prepend() {
  if [[ -d "$1" ]]; then
    if path_contains "$1"; then
      return 0
    fi
    path=("$1" $path)
  else
    print -u2 "warning: PATH entry does not exist: $1"
  fi
}

# Optional bin warning mode:
# 1 (default) => suppress missing-directory warnings for optional bins.
# 0 => show warnings to audit optional bins that are currently missing.
typeset -gi ZSH_PATH_OPTIONAL_QUIET=${ZSH_PATH_OPTIONAL_QUIET:-1}

path_prepend_optional() {
  if [[ -d "$1" ]]; then
    path=("$1" $path)
  elif (( ZSH_PATH_OPTIONAL_QUIET == 0 )); then
    print -u2 "warning: optional PATH entry does not exist: $1"
  fi
}

# Prefer libexec/gnubin (macOS Homebrew) but fall back to bin (Linux Homebrew).
path_prepend_gnu() {
  if [[ -d "$1/libexec/gnubin" ]]; then
    path_prepend "$1/libexec/gnubin"
  else
    path_prepend "$1/bin"
  fi
}

command_exists() {
  (( $+commands[$1] ))
}

# brew
export HOMEBREW_NO_ASK=1
export HOMEBREW_NO_ENV_HINTS=1
typeset -gi __HOMEBREW_FOUND=0
typeset -g __HOMEBREW_BREW_BIN=""
if [[ -x /opt/homebrew/bin/brew ]]; then
  __HOMEBREW_BREW_BIN="/opt/homebrew/bin/brew"
  eval "$(/opt/homebrew/bin/brew shellenv)"
  __HOMEBREW_FOUND=1
elif [[ -x /home/linuxbrew/.linuxbrew/bin/brew ]]; then
  __HOMEBREW_BREW_BIN="/home/linuxbrew/.linuxbrew/bin/brew"
  eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv)"
  __HOMEBREW_FOUND=1
elif command_exists brew; then
  __HOMEBREW_BREW_BIN="${commands[brew]}"
  eval "$(brew shellenv)"
  __HOMEBREW_FOUND=1
fi

if (( __HOMEBREW_FOUND )); then
  # Prefer Homebrew's exported prefix; otherwise derive it from brew's absolute path.
  typeset -g BREW_PREFIX="${HOMEBREW_PREFIX:-${__HOMEBREW_BREW_BIN:h:h}}"

  # GNU coreutils/diffutils/findutils
  path_prepend_gnu "$BREW_PREFIX/opt/coreutils"
  # path_prepend_gnu "$BREW_PREFIX/opt/diffutils"
  # path_prepend_gnu "$BREW_PREFIX/opt/findutils"

  # Text processing
  path_prepend_gnu "$BREW_PREFIX/opt/gawk"
  path_prepend_gnu "$BREW_PREFIX/opt/gnu-indent"
  path_prepend_gnu "$BREW_PREFIX/opt/gnu-sed"
  path_prepend_gnu "$BREW_PREFIX/opt/grep"

  # File/archive/compression
  path_prepend_gnu "$BREW_PREFIX/opt/gnu-tar"
  path_prepend "$BREW_PREFIX/opt/unzip/bin"
  path_prepend "$BREW_PREFIX/opt/zip/bin"

  # System/build utilities
  path_prepend_gnu "$BREW_PREFIX/opt/gnu-time"
  path_prepend_gnu "$BREW_PREFIX/opt/gnu-which"
  path_prepend_gnu "$BREW_PREFIX/opt/make"
  path_prepend "$BREW_PREFIX/opt/util-linux/bin"

  # Networking/transfer
  path_prepend "$BREW_PREFIX/opt/curl/bin"
  path_prepend "$BREW_PREFIX/opt/ssh-copy-id/bin"

  # Crypto/TLS
  # Normalize OpenSSL aliases so only one canonical OpenSSL bin is kept in PATH.
  path=("${(@)path:#${BREW_PREFIX}/opt/openssl/bin}")
  path=("${(@)path:#${BREW_PREFIX}/opt/openssl@3/bin}")
  path=("${(@)path:#${BREW_PREFIX}/opt/openssl@4/bin}")

  if [[ -d "$BREW_PREFIX/opt/openssl@4/bin" ]]; then
    path_prepend "$BREW_PREFIX/opt/openssl@4/bin"
  elif [[ -d "$BREW_PREFIX/opt/openssl@3/bin" ]]; then
    path_prepend "$BREW_PREFIX/opt/openssl@3/bin"
  elif [[ -d "$BREW_PREFIX/opt/openssl/bin" ]]; then
    path_prepend "$BREW_PREFIX/opt/openssl/bin"
  fi

  # File/text helper tools
  path_prepend "$BREW_PREFIX/opt/ed/bin"
  path_prepend "$BREW_PREFIX/opt/file-formula/bin"
  path_prepend "$BREW_PREFIX/opt/gnu-getopt/bin"

  # Shell/terminal tools
  # Commands from bash/less/nano/screen remain available via Homebrew's bin directory.

  # Databases
  path_prepend "$BREW_PREFIX/opt/sqlite/bin"
fi

# go
export GOPATH="$HOME/go"
[[ -d $GOPATH/bin ]] && path_prepend "$GOPATH/bin"

# cargo
export CARGO_HOME="$HOME/.cargo"
[[ -d "$CARGO_HOME/bin" ]] && path_prepend "$CARGO_HOME/bin"

# pixi
path_prepend_optional "$HOME/.pixi/bin"

# local bin
path_prepend_optional "$HOME/.local/bin"

export PATH

# Load some plugins
zcomet load agkozak/zsh-z

# The Oh My Zsh ssh-agent plugin expects SHORT_HOST but does not need the full OMZ bootstrap.
if [[ "$OSTYPE" = darwin* ]]; then
  SHORT_HOST=$(scutil --get LocalHostName 2>/dev/null) || SHORT_HOST="${HOST/.*/}"
else
  SHORT_HOST="${HOST/.*/}"
fi

# ssh-agent plugin settings
zstyle :omz:plugins:ssh-agent quiet yes
zstyle :omz:plugins:ssh-agent lazy yes
zstyle :omz:plugins:ssh-agent agent-forwarding no
zcomet load ohmyzsh/ohmyzsh plugins/ssh-agent

# Better host completion for ssh
zcomet load sunlei/zsh-ssh

# Powerlevel10k
zcomet load romkatv/powerlevel10k

# Load additional completion definitions before compinit.
zcomet load zsh-users/zsh-completions
zcomet load conda-incubator/conda-zsh-completion

# Load additional completion definitions from uv/mise
[[ -d "$HOME/.local/share/zsh/site-functions" ]] && fpath=("$HOME/.local/share/zsh/site-functions" $fpath)

# The following lines have been added by Docker Desktop to enable Docker CLI completions.
[[ -d "$HOME/.docker/completions" ]] && fpath=("$HOME/.docker/completions" $fpath)
# End of Docker CLI completions

# Run compinit and compile its cache (cache completions aggressively)
autoload -Uz compinit
typeset -g ZSH_COMPDUMP="${ZDOTDIR:-$HOME}/.zcompdump"
# Refresh completion discovery immediately: rm -f ~/.zcompdump ~/.zcompdump.zwc && exec zsh
typeset -g ZSH_COMPINIT_REFRESH_SECONDS=$((7 * 24 * 60 * 60))
typeset -gi zcompdump_mtime=0

if [[ -f "$ZSH_COMPDUMP" ]]; then
  typeset -A _zcompdump_stat
  if zstat -H _zcompdump_stat -- "$ZSH_COMPDUMP" 2>/dev/null; then
    zcompdump_mtime=${_zcompdump_stat[mtime]:-0}
  fi
  unset _zcompdump_stat
fi
if (( EPOCHSECONDS - zcompdump_mtime > ZSH_COMPINIT_REFRESH_SECONDS )); then
  compinit -d "$ZSH_COMPDUMP"
  zcompile "$ZSH_COMPDUMP" &! 2>/dev/null
else
  compinit -C -d "$ZSH_COMPDUMP"
fi

# Register explicitly because the cached compinit scan may predate the plugin.
autoload -Uz _conda
compdef _conda conda mamba micromamba

# To customize prompt, run `p10k configure` or edit ~/.p10k.zsh.
[[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh

# fzf
[ -f ~/.fzf.zsh ] && source ~/.fzf.zsh

# You may need to manually set your language environment.
# Avoid LC_ALL globally so category-specific locale settings can still apply.
export LANG=en_US.UTF-8

# Preferred editor for local and remote sessions
export EDITOR='nvim'
export VISUAL="$EDITOR"

# Aliases
[ -f ~/.aliases.zsh ] && source ~/.aliases.zsh

# Terraform
[ -f ~/.terraform.zsh ] && source ~/.terraform.zsh

# History settings
setopt extended_history
setopt share_history
setopt hist_ignore_dups
setopt hist_ignore_all_dups
setopt hist_expire_dups_first
setopt hist_save_no_dups
setopt hist_ignore_space
setopt hist_verify
setopt interactivecomments
HISTFILE="$HOME/.zsh_history"
HISTSIZE=50000
SAVEHIST=50000
HISTORY_IGNORE="(ls|ll|cd *|pwd|exit|clear)"

# It is good to load these popular plugins last, and in this order:
zcomet load zsh-users/zsh-autosuggestions
zcomet load zsh-users/zsh-syntax-highlighting

if (( $+commands[atuin] )); then
  autoload -Uz add-zsh-hook
  _load_atuin() {
    add-zsh-hook -d precmd _load_atuin
    eval "$(atuin init zsh)"
    unfunction _load_atuin
  }
  add-zsh-hook precmd _load_atuin
fi

# Lazy-load conda/mamba to keep interactive startup fast.
export _CONDA_ROOT="$HOME/miniforge3"
export MAMBA_ROOT_PREFIX="$HOME/miniforge3"

load_conda_stack() {
  [[ -n ${__CONDA_STACK_LOADED:-} ]] && return 0

  unset -f conda mamba 2>/dev/null

  if [[ -f "$_CONDA_ROOT/etc/profile.d/conda.sh" ]]; then
    . "$_CONDA_ROOT/etc/profile.d/conda.sh"
  fi

  if [[ -f "$_CONDA_ROOT/etc/profile.d/mamba.sh" ]]; then
    . "$_CONDA_ROOT/etc/profile.d/mamba.sh"
  fi

  typeset -g __CONDA_STACK_LOADED=1
  return 0
}

if [[ -x "$_CONDA_ROOT/bin/conda" || -x "$_CONDA_ROOT/bin/mamba" ]]; then
  conda() { load_conda_stack && conda "$@"; }
  mamba() { load_conda_stack && mamba "$@"; }
fi

_source_cached_completion() {
  local name="$1" bin="$2"
  shift 2
  local cache_dir="${XDG_CACHE_HOME:-$HOME/.cache}/zsh"
  local cache_file="$cache_dir/_${name}.zsh"
  if [[ ! -s "$cache_file" || "$bin" -nt "$cache_file" ]]; then
    command mkdir -p "$cache_dir" || return 1
    if "$bin" "$@" >| "${cache_file}.tmp" 2>/dev/null; then
      command mv -f "${cache_file}.tmp" "$cache_file"
    else
      command rm -f "${cache_file}.tmp"
      return 1
    fi
  fi
  source "$cache_file"
}

if [[ -x "$HOME/.local/bin/mise" ]]; then
  eval "$("$HOME/.local/bin/mise" activate --quiet zsh)"
  _source_cached_completion mise "$HOME/.local/bin/mise" completion zsh
fi

if [[ -x "$HOME/.pixi/bin/pixi" ]]; then
  _source_cached_completion pixi "$HOME/.pixi/bin/pixi" completion --shell zsh
fi

# zprof

[[ -f "$HOME/.zshrc.local" ]] && source "$HOME/.zshrc.local"
