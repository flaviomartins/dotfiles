(( ${+functions[command_exists]} )) || command_exists() {
	(( $+commands[$1] ))
}

alias rm='rm -i'
alias reload='exec zsh'
alias ..='cd ..'
alias ...='cd ../..'
alias ....='cd ../../..'

if command_exists gxargs; then
	alias xargs='gxargs'
fi

if command_exists gfind; then
	alias find='gfind'
fi

dotfiles() {
	cd "$HOME/.dotfiles" || return
}

take() {
	(( $# == 1 )) || {
		print -u2 'usage: take <directory>'
		return 2
	}

	command mkdir -p -- "$1" && cd -- "$1"
}

showpath() {
	print -l -- $path
}

if command_exists nvim; then
	alias v='nvim'
	alias vi='nvim'
	alias vim='nvim'
fi

if command_exists bat; then
	alias cat='bat --paging=never --style=plain'
fi

if command_exists lazygit; then
	alias lg='lazygit'
fi

if command_exists eza; then
	alias l='eza --group-directories-first --icons=auto'
	alias la='eza -A --group-directories-first --icons=auto'
	alias ls='eza --group-directories-first --icons=auto'
	alias ll='eza -lh --group-directories-first --icons=auto'
	alias lsa='eza -lah --group-directories-first --icons=auto'
elif command_exists uu-ls; then
	alias l='uu-ls --color=auto'
	alias la='uu-ls -A --color=auto'
	alias ls='uu-ls --color=auto'
	alias ll='uu-ls -lh --color=auto'
	alias lsa='uu-ls -lah --color=auto'
elif command_exists ls; then
	alias l='ls -F'
	alias la='ls -A'
	alias ll='ls -lh'
	alias lsa='ls -lah'
fi

if command_exists eza; then
	tree() {
		command eza --tree --level="${1:-2}" --group-directories-first --icons=auto "${2:-.}"
	}
elif command_exists tree; then
	tree() {
		command tree -L "${1:-2}" "${2:-.}"
	}
fi

if command_exists fd; then
	ff() {
		local query root
		query=${1:-.}
		root=${2:-.}
		command fd --type f --hidden --exclude .git "$query" "$root"
	}

	lsd() {
		local query root
		query=${1:-.}
		root=${2:-.}
		command fd --max-depth 1 --type d --hidden --exclude .git "$query" "$root"
	}

	if command_exists fzf; then
		cdf() {
			local query root dir
			query=${1:-.}
			root=${2:-.}
			dir=$(command fd --type d --hidden --exclude .git "$query" "$root" | command fzf --select-1 --exit-0) || return
			cd "$dir" || return
		}

		fe() {
			local query root file preview_cmd editor
			query=${1:-.}
			root=${2:-.}
			preview_cmd='command cat {}'
			editor=${VISUAL:-${EDITOR:-vi}}

			if command_exists bat; then
				preview_cmd='bat --paging=never --style=plain --color=always --line-range :200 {}'
			fi

			file=$(command fd --type f --hidden --exclude .git "$query" "$root" | command fzf --select-1 --exit-0 --preview "$preview_cmd") || return
			${=editor} "$file"
		}
	fi
fi

if command_exists git; then
	alias g='git'
	alias ga='git add'
	alias gaa='git add --all'
	alias gap='git add -p'
	alias gb='git branch'
	alias gcl='git clone'
	alias gc='git commit'
	alias gca='git commit --amend'
	alias gcan='git commit --amend --no-edit'
	alias gco='git checkout'
	alias gd='git diff'
	alias gdc='git diff --cached'
	alias gf='git fetch --all --prune --tags'
	alias gfa='git fetch --all --prune'
	alias gl='git log --oneline --decorate --graph --all'
	alias gm='git merge'
	alias gp='git push'
	alias gpf='git push --force-with-lease'
	alias gpl='git pull --rebase --autostash'
	alias gr='git rebase'
	alias gra='git rebase --abort'
	alias grc='git rebase --continue'
	alias grs='git restore'
	alias gs='git status --short --branch'
	alias gst='git stash push'
	alias gstp='git stash pop'
	alias gsw='git switch'
	alias gsu='git submodule update --init --recursive'

	groot() {
		local root
		root=$(command git rev-parse --show-toplevel 2> /dev/null) || return
		cd "$root" || return
	}
fi

if command_exists gh; then
	alias issues='gh issue list'
	alias pr='gh pr view --web'
	alias prs='gh pr status'
	alias repo='gh repo view --web'
fi

if command_exists docker; then
	alias dc='docker compose'
	alias dce='docker compose exec'
	alias dcl='docker compose logs -f'
	alias dcd='docker compose down'
	alias dcr='docker compose run --rm'
	alias dps='docker ps'
	alias dcu='docker compose up'
	alias dcud='docker compose up -d'
fi

if command_exists rg; then
	alias rg='rg --smart-case --hidden --glob !.git/'

	fif() {
		(( $# >= 1 )) || {
			print -u2 'usage: fif <pattern> [path ...]'
			return 2
		}

		local pattern
		pattern=$1
		shift

		if (( $# > 0 )); then
			command rg --smart-case --hidden --glob '!.git/' "$pattern" "$@"
		else
			command rg --smart-case --hidden --glob '!.git/' "$pattern"
		fi
	}
fi

if command_exists gron; then
	alias ungron='gron --ungron'
fi

if command_exists jq; then
	json() {
		if (( $# )); then
			command jq . "$@"
		else
			command jq .
		fi
	}
fi

if command_exists curl; then
	alias curlb='curl -A "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/159.0.0.0 Safari/537.36"'
fi

if command_exists wget; then
	alias wgetb='wget -U "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/159.0.0.0 Safari/537.36"'
fi

if command_exists http; then
	alias h='http'
fi

if command_exists hurl; then
	alias hu='hurl'
fi

if command_exists just; then
	alias j='just'
fi

if command_exists duckdb; then
	alias ddb='duckdb'
fi

if command_exists dua; then
	alias dui='dua interactive'
	alias dus='dua aggregate'
fi

if command_exists nq && command_exists aria2c; then
	qget() {
		local downloads_dir
		downloads_dir="$HOME/Downloads"
		NQDIR="$downloads_dir" command nq aria2c -d "$downloads_dir" "$@"
	}
fi

if command_exists fq; then
	qwait() {
		NQDIR="$HOME/Downloads" command fq -q "$@"
	}
fi

if command_exists rclone; then
	alias rc='rclone'
fi

if command_exists sqlfluff; then
	alias sqlfix='sqlfluff fix'
fi

if command_exists cloudflared; then
	alias cfd='cloudflared'
fi

if command_exists flyctl; then
	alias fly='flyctl'
fi

if command_exists yt-dlp; then
	alias yt='yt-dlp'
fi

if command_exists tar; then
	extract_hadoop_parts() {
		local concat_mode
		concat_mode=0

		if (( $# > 0 )) && [[ $1 == --concat ]]; then
			concat_mode=1
			shift
		fi

		(( $# <= 2 )) || {
			print -u2 'usage: extract_hadoop_parts [--concat] [pattern] [destination]'
			return 2
		}

		local pattern destination
		pattern=${1:-part-*.tar.gz}
		destination=${2:-.}

		local -a files
		files=( ${(N)~pattern} )

		(( ${#files} > 0 )) || {
			print -u2 "no files matching pattern: $pattern"
			return 1
		}

		local -a sorted_files
		sorted_files=( ${(f)"$(printf '%s\n' "${files[@]}" | LC_ALL=C command sort)"} )

		command mkdir -p -- "$destination" || return

		if (( concat_mode )); then
			command cat -- "${sorted_files[@]}" | command tar -xzi -f - -C "$destination" || return
		else
			local file
			for file in "${sorted_files[@]}"; do
				command tar -xzf "$file" -C "$destination" || return
			done
		fi
	}

	alias hparts='extract_hadoop_parts'
fi

if command_exists wget2; then
	mirror_wget2() {
		(( $# >= 1 && $# <= 2 )) || {
			print -u2 'usage: mirror_wget2 <url> [destination]'
			return 2
		}

		local url destination host_and_path url_path trimmed_path cut_dirs
		url=${1%/}
		destination=${2:-.}
		cut_dirs=0

		host_and_path=${url#*://}
		if [[ $host_and_path == */* ]]; then
			url_path=/${host_and_path#*/}
		else
			url_path=/
		fi

		trimmed_path=${url_path#/}
		trimmed_path=${trimmed_path%/}

		if [[ -n $trimmed_path ]]; then
			cut_dirs=${#${(@s:/:)trimmed_path}}
		fi

		command wget2 \
			--mirror \
			--no-parent \
			--no-robots \
			--continue \
			--tries=3 \
			--retry-connrefused \
			--trust-server-names \
			--no-host-directories \
			--cut-dirs="$cut_dirs" \
			--directory-prefix="$destination" \
			"$url/"
	}
	alias wmirror='mirror_wget2'
fi

if command_exists lftp; then
	mirror_lftp() {
		(( $# >= 1 && $# <= 2 )) || {
			print -u2 'usage: mirror_lftp <url> [destination]'
			return 2
		}

		local url destination escaped_dest
		url=${1%/}
		destination=${2:-.}
		escaped_dest=${destination//\\/\\\\}
		escaped_dest=${escaped_dest//\"/\\\"}

		command lftp "$url/" -e "set cmd:fail-exit yes; mirror --continue --only-newer --verbose=1 . \"$escaped_dest\"; bye"
	}
	alias lmirror='mirror_lftp'
fi

# Honeyman's "idiom" command.
honey() {
	local limit
	limit=${1:-0}

	if (( $# > 0 )) && [[ $1 == <-> ]]; then
		shift
	elif (( $# > 0 )); then
		limit=0
	fi

	if [[ $limit != <-> ]]; then
		print -u2 'usage: honey [top_n] [file ...]'
		return 2
	fi

	local -a files
	files=("$@")

	local awk_script='
		{ count[$0]++ }
		END {
			for (line in count) {
				printf "%7d %s\n", count[line], line
			}
		}
	'

	if (( limit > 0 )); then
		command awk "$awk_script" "${files[@]}" | command sort -rn | command head -n "$limit"
	else
		command awk "$awk_script" "${files[@]}" | command sort -rn
	fi
}

if command_exists pwgen; then
	passgen() {
		command pwgen -s "${1:-24}" 1
	}
fi

if command_exists shuf; then
	pincode() {
		command shuf --random-source=/dev/urandom -i 0-9 -r -n "${1:-6}" | paste -sd ''
	}
fi
