#!/usr/bin/env bash
# see https://github.com/maxgoedjen/secretive/issues/795
# Secretive is macOS-only; only point at its agent socket when it exists
socket="${HOME}/Library/Containers/com.maxgoedjen.Secretive.SecretAgent/Data/socket.ssh"
if [ -S "${socket}" ]; then
  export SSH_AUTH_SOCK="${socket}"
fi
exec ssh-keygen "$@"
