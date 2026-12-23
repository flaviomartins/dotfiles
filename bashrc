# fzf
[ -f ~/.fzf.bash ] && source ~/.fzf.bash

# You may need to manually set your language environment
export LANG=en_US.UTF-8
# Leave LC_ALL unset so callers can override individual locale categories.

# Preferred editor for local and remote sessions
if [[ -n $SSH_CONNECTION ]]; then
  export EDITOR='nvim'
else
  export EDITOR='nvim'
fi

path_prepend() {
  [ -d "$1" ] || return 0
  case ":$PATH:" in
    *":$1:"*) ;;
    *) PATH="$1${PATH:+:$PATH}" ;;
  esac
}

# Match the toolchain paths configured in zshrc.
if [ -x /opt/homebrew/bin/brew ]; then
  eval "$(/opt/homebrew/bin/brew shellenv)"
elif [ -x /home/linuxbrew/.linuxbrew/bin/brew ]; then
  eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv)"
elif command -v brew >/dev/null 2>&1; then
  eval "$(brew shellenv)"
fi

export GOPATH="${GOPATH:-$HOME/go}"
export CARGO_HOME="${CARGO_HOME:-$HOME/.cargo}"
path_prepend "$GOPATH/bin"
path_prepend "$CARGO_HOME/bin"
path_prepend "$HOME/.local/bin"
path_prepend "$HOME/.pixi/bin"

if [ -x "$HOME/.local/bin/mise" ]; then
  eval "$("$HOME/.local/bin/mise" activate bash)"
fi

# Docker Desktop CLI tools
case ":$PATH:" in
  *":$HOME/.docker/bin:"*) ;;
  *) PATH="${PATH:+$PATH:}$HOME/.docker/bin" ;;
esac
export PATH
