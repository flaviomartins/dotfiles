# Dotfiles

Personal shell, Git, SSH, runtime, and CLI configuration for macOS and Linux, managed with [`rcm`](https://github.com/thoughtbot/rcm).

## Install

Clone the repository to `~/.dotfiles` (configured in `rcrc`), install `rcm`, and preview the symlinks before applying:

```sh
git clone https://github.com/flaviomartins/dotfiles.git ~/.dotfiles
brew install rcm
rcup -n -v
```

Back up or move any conflicting files in `$HOME`, then create the links:

```sh
rcup -v
```

### Post-install setup

- **SSH multiplexing socket directory:**

  ```sh
  mkdir -p ~/.ssh/sockets && chmod 700 ~/.ssh/sockets
  ```

- **Homebrew packages, casks, VS Code extensions, Go, and uv tools:**

  ```sh
  brew bundle install --global
  ```

- **macOS system defaults (optional):**

  ```sh
  ~/.macos
  ```

## What is managed

### Shell
- `zshrc`, `zprofile`, `bashrc`: startup, `PATH` ordering (`brew` → `go`/`cargo` → `~/.pixi/bin` → `~/.local/bin` → `mise`), history, and completions (`zcomet`, `powerlevel10k`, deferred `atuin`, lazy-loaded `conda`/`mamba`, cached `mise`/`pixi` completions).
- `p10k.zsh`: Powerlevel10k prompt theme.
- `aliases.zsh`: `eza`/`bat`/`fd`/`fzf`/`rg`/`git`/`docker` helpers, `curlb`/`wgetb`, `wmirror`/`lmirror`, `hparts`, `honey`, `passgen`/`pincode`.
- `terraform.zsh`: `TF_PLUGIN_CACHE_DIR` and cache cleanup aliases.
- `~/.zshrc.local`: optional untracked file sourced at the end of `zshrc` for machine-specific overrides.

### Git
- `gitconfig`, `gitconfig-personal`: global Git defaults (`delta`, `difftastic`, `fsmonitor`, `zdiff3`, `histogram`, SSH signing) with an `includeIf` override for `~/Projects/github.com/flaviomartins/`.
- `gitignore`, `gitattributes`, `gitmessage`: global ignores, SQLite diff driver, and commit message template.

### SSH
- `ssh/config`: `ControlMaster` multiplexing (`~/.ssh/sockets/%C`), `IdentitiesOnly yes`, `HashKnownHosts yes`, `UseKeychain yes` (macOS, ignored elsewhere), AEAD ciphers, and hybrid post-quantum signature preferences (`ssh-mldsa44-ed25519`).
- `ssh/config.d/github.conf`: GitHub over port `443` (`ssh.github.com`) with `~/.ssh/id_ed25519_github`.
- `ssh/allowed_signers`: public signing key mapping for local `git log --show-signature` verification.

### Runtimes & packages
- `Brewfile`: Homebrew taps, formulae, casks, VS Code extensions, Go tools, and `uv` tools.
- `config/mise/config.toml`: global runtimes/tools and automatic `.env`/`.env.local` loading via `[env] _.file`.
- `pixi/manifests/pixi-global.toml`: global `conda-forge` CLI tools (`sqlite`, `duckdb`, `ffmpeg`, `yt-dlp`, `postgresql-client`).
- `condarc`, `config/nix/nix.conf`: Conda (`conda-forge`) and Nix (`nix-command`, `flakes`) defaults.

### Apps & CLI tools
- `config/ghostty/config.ghostty`: Ghostty terminal font and colors.
- `editorconfig`: default formatting rules.
- `curlrc`, `wgetrc`: HTTP client defaults.
- `trippy.toml`: network diagnostic TUI configuration.
- `psqlrc`, `sqliterc`, `duckdbrc`: database shell defaults.

## Notes for other machines

- Update `gitconfig`, `gitconfig-personal`, `ssh/allowed_signers`, and `ssh/config.d/github.conf` if reusing with another identity or key layout.
- `ssh/config` uses `IdentitiesOnly yes` and AEAD-only ciphers; add host-specific `IdentityFile` or algorithm overrides under `ssh/config.d/*.conf` for older servers or non-default keys.
- On macOS, `zshrc` skips the Oh My Zsh `ssh-agent` plugin so all shells share launchd's agent; load passphrases into Keychain once with `/usr/bin/ssh-add --apple-use-keychain ~/.ssh/<key>`.
