#!/bin/bash
#
# Special handling for certain folders and files.
# Replaces the old scripts/fix-permissions script; runs on every `chezmoi apply`.
#
# Note: run scripts may execute before the dotfiles themselves are
# created, so create the folder if needed rather than assuming it exists.
# Also note: this version of chezmoi does not preserve the executable
# bit of source files, so re-apply it to managed executables here.

mkdir -p "${HOME}/.ssh"
chmod go-rw "${HOME}/.ssh"

for f in \
  "${HOME}/.bin/_check_dependencies.zsh" \
  "${HOME}/.bin/docker.wrapper.disabled" \
  "${HOME}/.bin/ecr-login-swm" \
  "${HOME}/.bin/git-gpg-ssh-wrapper.sh" \
  "${HOME}/.bin/psql"
do
  if [ -e "${f}" ]; then chmod +x "${f}"; fi
done