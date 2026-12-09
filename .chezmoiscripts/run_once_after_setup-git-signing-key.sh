#!/bin/bash
#
# Link ~/.ssh/git-signing-key.pub to the public key exported by Secretive.
#
# Previously this symlink had to be created by hand, because Secretive
# exports each key under a unique, per-device filename:
#
#   ~/Library/Containers/com.maxgoedjen.Secretive.SecretAgent/Data/PublicKeys/<id>.pub
#
# This script finds that key and creates the symlink automatically.

set -euo pipefail

key_dir="${HOME}/Library/Containers/com.maxgoedjen.Secretive.SecretAgent/Data/PublicKeys"
link_path="${HOME}/.ssh/git-signing-key.pub"

if ! [ -d "${key_dir}" ]; then
  echo "chezmoi: Secretive PublicKeys directory not found, skipping git-signing-key setup" >&2
  exit 0
fi

shopt -s nullglob
keys=("${key_dir}"/*.pub)

if [ "${#keys[@]}" -eq 0 ]; then
  echo "chezmoi: no .pub keys found in ${key_dir}, skipping git-signing-key setup" >&2
  exit 0
fi

if [ "${#keys[@]}" -gt 1 ]; then
  echo "chezmoi: warning: multiple keys found in ${key_dir}:" >&2
  printf '  %s\n' "${keys[@]}" >&2
  echo "chezmoi: leaving ${link_path} untouched; link it manually if needed" >&2
  exit 0
fi

target="${keys[0]}"

# already linked correctly?
if [ -L "${link_path}" ] && [ "$(readlink "${link_path}")" = "${target}" ]; then
  exit 0
fi

mkdir -p "$(dirname "${link_path}")"
ln -sfn "${target}" "${link_path}"
echo "chezmoi: linked ${link_path} -> ${target}"