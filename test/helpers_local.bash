#!/usr/bin/env bash

git_identity() {
  WORK="${BATS_TEST_TMPDIR:?}/work"
  export HOME="${BATS_TEST_TMPDIR}/home"
  mkdir -p "${HOME}" "${WORK}"
  printf '[user]\n\tname = Demo\n\temail =\n[init]\n\tdefaultBranch = main\n[protocol "file"]\n\tallow = always\n' >"${HOME}/gitconfig"
  export GIT_CONFIG_GLOBAL="${HOME}/gitconfig" GIT_CONFIG_SYSTEM=/dev/null
}

make_repo() {
  REPO="${WORK}/${1:-repo with space}"
  mkdir -p "${REPO}"
  git -C "${REPO}" init -q
  git -C "${REPO}" commit -q --allow-empty -m "chore: first"
  REPO="$(cd "${REPO}" && pwd -P)"
}

commit_file() {
  printf '%s\n' "${3:-line}" >"${REPO}/$1"
  git -C "${REPO}" add -- "$1"
  git -C "${REPO}" commit -q -m "${2:-chore: add $1}"
}

make_remote() {
  REMOTE="${WORK}/remote.git"
  git init -q --bare "${REMOTE}"
  git -C "${REPO}" remote add origin "${REMOTE}"
  git -C "${REPO}" push -q -u origin main
}

remote_commit() {
  local other="${WORK}/other"
  [[ -d "${other}" ]] || git clone -q "${REMOTE}" "${other}"
  printf 'more\n' >>"${other}/remote-file"
  git -C "${other}" add remote-file
  git -C "${other}" commit -q -m "chore: remote work"
  git -C "${other}" push -q origin main
}

stand_in() {
  mkdir -p "${BATS_TEST_TMPDIR}/stubs"
  printf '#!/bin/sh\n{ set +x; } 2>/dev/null\n%s\n' "$2" >"${BATS_TEST_TMPDIR}/stubs/$1"
  chmod +x "${BATS_TEST_TMPDIR}/stubs/$1"
}

isolate_git_from_shell_options() {
  local real
  real="$(type -P git)"
  stand_in git "exec env -u SHELLOPTS '${real}' \"\$@\""
}
