# Dotfiles

Personal shell, Git, SSH, and command-line tool configuration for macOS and
Linux. Files are managed with [`rcm`](https://github.com/thoughtbot/rcm).

## Install

Install `rcm`, then preview the links before applying them:

```sh
brew install rcm
rcup -n -v
```

If the preview looks right, create or update the links:

```sh
rcup -v
```

The repository is expected at `~/.dotfiles`. `rcrc` points `rcm` at that
directory. Back up or move any existing files that would conflict with the
links before running `rcup`.

## What is managed

- `zshrc`, `zprofile`, and `bashrc`: shell startup, PATH, completion, and
  interactive behavior.
- `aliases.zsh` and `terraform.zsh`: optional Zsh helpers and Terraform cache
  commands.
- `gitconfig`, `gitignore`, `gitattributes`, and `gitmessage`: Git defaults.
- `ssh/config` and `ssh/config.d/`: SSH client settings and host-specific
  snippets.
- `Brewfile`: Homebrew formulae, applications, and editor extensions.
- `config/`: application configuration such as Ghostty, direnv, mise, and Nix.

## Personal settings

Review `gitconfig` and `gitconfig-personal` for identity, signing-key, and
credential-helper settings before using them on another machine. The SSH
configuration includes platform and server capabilities; adjust its host-key
and algorithm preferences when a target does not support them.

`zshrc` can load a `~/.zshrc.local` file for machine-specific settings that
should not be committed here. Optional prompt, fzf, and Terraform files are
loaded when present.
