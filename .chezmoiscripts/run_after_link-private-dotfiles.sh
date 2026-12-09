#!/bin/bash
#
# Wire the private dotfiles repo into the home directory.
#
# The repo is fetched into ~/.dotfiles-private by .chezmoiexternal.toml and
# keeps its own layout; this script links the things that need to exist in
# the home directory:
#
#   ~/.aws/config                  (aws profile config)
#   ~/.aws/credentials.example
#
# Runs after files are applied, on every `chezmoi apply`.

set -euo pipefail

private="${HOME}/.dotfiles-private"

if ! [ -d "${private}" ]; then
  echo "chezmoi: ${private} not found; skipping private dotfiles (no access to the private repo?)" >&2
  exit 0
fi

# link <target-in-private-repo> <home-path>
# Replaces an existing symlink; never touches a real file or directory.
link() {
  local src="${private}/$1"
  local dest="${HOME}/$2"
  if [ ! -e "${src}" ]; then
    echo "chezmoi: warning: ${src} not found; skipping ${dest}" >&2
    return 0
  fi
  if [ -e "${dest}" ] && ! [ -L "${dest}" ]; then
    echo "chezmoi: ${dest} exists and is not a symlink; leaving it alone" >&2
    return 0
  fi
  mkdir -p "$(dirname "${dest}")"
  ln -sfn "${src}" "${dest}"
}

link ".aws/config" ".aws/config"
link ".aws/credentials.example" ".aws/credentials.example"