#!/bin/zsh

# chezmoi keeps the dotfiles repo in a known location (default:
# ~/.local/share/chezmoi), so unlike the old stow-based setup there's no
# config file to hunt for; the source path is resolved once at shell
# startup via `chezmoi source-path`.

typeset -g _bennetts_dotfiles_source
if command -v chezmoi >/dev/null 2>&1; then
  _bennetts_dotfiles_source="$(chezmoi source-path 2>/dev/null)"
fi

commit_and_push_dotfiles() {
  (
    set -e -o pipefail
    if [ -z "${_bennetts_dotfiles_source}" ]; then
      echo "chezmoi is not installed; cannot find the dotfiles source" >&2
      return 1
    fi
    cd "${_bennetts_dotfiles_source}"
    git add .
    git commit
    git push
  )
}

install_dotfiles() {
  chezmoi apply --verbose
}

dotfiles_are_committed_867a65() {
  (
    set -e -o pipefail
    cd "${_bennetts_dotfiles_source}"
    test -z "$(git status --porcelain)"
  )
}

changes_are_pushed_d2faff() {
  (
    set -e -o pipefail
    cd "${_bennetts_dotfiles_source}"
    test -z "$(git log HEAD --not --remotes)"
  )
}

warn_about_uncommitted_dotfiles_dc75e1() {
  [ -n "${_bennetts_dotfiles_source}" ] || return 0
  [ -d "${_bennetts_dotfiles_source}" ] || return 0
  WARNING="$(<<EOF_7f55d7
    ${fg[red]}
    warning${reset_color}: there are uncommitted dotfiles
    in ${_bennetts_dotfiles_source}! to suppress this warning, commit
    and push all modified dotfiles, or run the command below:

    ${fg_no_bold[white]}
      commit_and_push_dotfiles
    ${reset_color}
EOF_7f55d7
  )"
  if ! ( dotfiles_are_committed_867a65 && changes_are_pushed_d2faff ); then
    echo
    echo "  ${fg_no_bold[white]}----------${reset_color}"
    echo "${WARNING}" | sed 's/^  //'
    echo
    echo "  ${fg_no_bold[white]}----------${reset_color}"
    echo
  fi
}

if (( $precmd_functions[(Ie)warn_about_uncommitted_dotfiles] )); then
  precmd_functions[$precmd_functions[(Ie)warn_about_uncommitted_dotfiles]]=()
fi

if (( $precmd_functions[(Ie)warn_about_uncommitted_dotfiles_dc75e1] )); then
  precmd_functions[$precmd_functions[(Ie)warn_about_uncommitted_dotfiles_dc75e1]]=()
fi

precmd_functions+=(warn_about_uncommitted_dotfiles_dc75e1)