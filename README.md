# yet another dotfiles thang

this is my dotfiles repo

highly opinionated&mdash;if you want to use it, you may need to fork it first 😛

## requirements

* `brew install font-meslo-lg-nerd-font`
* `brew install chroma`
* `brew install neovim` (optional)
* `brew install fzf`
* `brew install fd`
* `brew install tree-sitter`
* `brew install tree-sitter-cli`
* `brew install chezmoi`
* `brew install starship`

optional extras:

* `brew install terminal-notifier` (optional)
* `brew tap nodenv/nodenv && brew install nodenv nodenv-aliases nodenv-default-packages`
* `brew install jenv`
* `brew install rbenv`

## installing the dotfiles

The dotfiles are managed with
[chezmoi](https://www.chezmoi.io)&mdash;this repo _is_ the chezmoi source
state. It uses chezmoi's naming convention for home dotfiles, e.g.
`dot_zshrc` &rarr; `~/.zshrc` and `dot_config/` &rarr; `~/.config/`.
Files that shouldn't be installed into the home directory (this README,
`scripts/`, `system/`, ...) are excluded with
[`.chezmoiignore`](.chezmoiignore).

```bash
brew install chezmoi
chezmoi init --apply bennettp123/dotfiles
```

`chezmoi init --apply` clones this repo into `~/.local/share/chezmoi` and
applies it to your home directory. Unlike `stow`, chezmoi manages
individual files (creating parent folders as needed), so there's no
need to pre-create target folders, and unmanaged files like
`~/.ssh/id_rsa` are never touched.

chezmoi won't silently clobber existing files&mdash;when migrating an
existing setup, review the pending changes first and let chezmoi walk
you through conflicts:

```bash
chezmoi diff
chezmoi apply
```

Some everyday commands:

* `chezmoi status` / `chezmoi diff`&mdash;show drift between the home directory and the repo
* `chezmoi re-add`&mdash;pull edits made to managed files back into the repo
* `chezmoi update`&mdash;pull and apply changes from the remote repo

## git signing key

Commit signing uses an SSH key managed by [Secretive](https://github.com/maxgoedjen/secretive).
On each device, `~/.ssh/git-signing-key.pub` is a symlink to the key
exported by the agent&mdash;the exported filename is unique per device, so
this used to be a manual setup step. It's now handled automatically by
[`.chezmoiscripts/run_once_after_setup-git-signing-key.sh`](.chezmoiscripts/run_once_after_setup-git-signing-key.sh),
which runs on `chezmoi apply`.

## linux support

The same source state applies on Linux, with a few differences:

* `dot_macos` and `Library/` (VS Code settings, ccache config) are skipped
  via a conditional entry in [`.chezmoiignore`](.chezmoiignore).
* Commit signing is disabled (`gpgsign = false`): Secretive is macOS-only,
  and the signing-key run script skips itself when the agent isn't present.
* The `gh` credential helper (hardcoded to the macOS homebrew path) is not
  configured.
* macOS-specific paths in the shell configs (Postgres.app, Tailscale,
  Android SDK, miniconda via Caskroom, homebrew) are guarded at runtime,
  so the same `~/.zshrc` etc. works on both platforms.

## private dotfiles

The private repo (`bennettp123/dotfiles-private` — currently just the aws
profile config) is fetched by [`.chezmoiexternal.toml`](.chezmoiexternal.toml)
into `~/.dotfiles-private`, and wired into the home directory by
[`.chezmoiscripts/run_after_link-private-dotfiles.sh`](.chezmoiscripts/run_after_link-private-dotfiles.sh)
(`~/.aws/config`, `~/.aws/credentials.example`).

The fetch uses git over SSH, so machines applying this source state need read
access to the private repo (e.g. a deploy key on miniserver). The clone is a
normal git checkout&mdash;commit and push there as usual; chezmoi refreshes it
roughly weekly.

## custom helpers

A custom zsh plugin is installed, which warns noisily if dotfiles are
modified without being committed & pushed. The same plugin provides
`commit_and_push_dotfiles` and `install_dotfiles` (`chezmoi apply`).

There's currently no way to suppress the warning.

## system-level scripts

optionally, system-level dotfiles can be installed using the
commands below:

```bash
mkdir -p ~/src
git clone <this-repo> ~/src/dotfiles
cd ~/src/dotfiles/system

sudo ./install.sh
```

# Prompt

Currently done using [starship](https://starship.rs), using a modified version
of the [Catppuccin Powerline](https://starship.rs/presets/catppuccin-powerline)
preset&mdash;changes can be found in
[`patches/starship-customizations.patch`][1].

The prompt config is selected per machine via
[`dot_config/starship.toml.tmpl`](dot_config/starship.toml.tmpl): hosts named
`miniserver` get [`.starship_miniserver`](.starship_miniserver), every other
host gets [`.starship_macos`](.starship_macos) (the patched preset below).

Upstream changes can be applied by resetting the config and re-applying the
customizations:

```bash
# enter the chezmoi source directory
chezmoi cd

# re-generate the preset
starship preset catppuccin-powerline -o .starship_macos

# re-apply the changes from the patch
git apply patches/starship-customizations.patch
```

The starship-customizations.patch can be regenerated using
[`./scripts/refresh-starship-patch`][2].

[1]: ./patches/starship-customizations.patch
[2]: ./scripts/refresh-starship-patch
