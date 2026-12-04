#!/usr/bin/env bats

# shellcheck source=test/git_helpers.bash
source "${BATS_TEST_DIRNAME:-.}/git_helpers.bash"

setup() {
  git_setup
  export GH_CALLS="${BATS_TEST_TMPDIR}/gh.calls"
  : >"${GH_CALLS}"
}

teardown() {
  git_teardown
}

on_branch() {
  local actual
  actual="$(git -C "${REPO}" branch --show-current)"
  [[ "${actual}" == "$1" ]]
}

browsed() {
  [[ -s "${GH_CALLS}" ]]
}

serve() {
  attach_client "${1:-${REPO}}"
  option key_browse F1
  option key_lazygit F2
  load_plugin
}

go_to() {
  tmux respawn-pane -k -c "${1//#/##}" -t test:0.0 "env PS1='$ ' sh"
}

waiting_stand_in() {
  stand_in "$1" 'printf "%s stand-in running in %s\n" "'"$1\" \"\$(pwd -P)\"
read -r stand_in_wait"
}

@test "keys - prefix M-v lists the branches, and picking one checks it out" {
  # Arrange
  make_repo
  git -C "${REPO}" branch feature
  serve
  press C-b M-v
  wait_for host_shows "git branches"
  wait_for host_shows "feature"

  # Act
  press Enter

  # Assert
  wait_for on_branch feature
}

@test "keys - a branch name with a quote, a dollar sign and a hash is listed as it is and checked out" {
  # Arrange
  make_repo
  git -C "${REPO}" branch "a\"b\$c#d'e"
  serve
  press C-b M-v
  wait_for host_shows "a\"b\$c#d'e"

  # Act
  press Enter

  # Assert
  wait_for on_branch "a\"b\$c#d'e"
}

@test "keys - the menu of a folder with a space and a hash in its name checks out too" {
  # Arrange
  make_repo 'dir #S 100% x'
  git -C "${REPO}" branch feature
  serve
  press C-b M-v
  wait_for host_shows "feature"

  # Act
  press Enter

  # Assert
  wait_for on_branch feature
}

@test "keys - prefix M-v outside a repository says so" {
  # Arrange
  serve "${WORK}/plain"

  # Act
  press C-b M-v

  # Assert
  wait_for said "this pane is not in a git repository"
}

@test "keys - prefix M-v with uncommitted changes refuses to switch" {
  # Arrange
  make_repo
  : >"${REPO}/untracked"
  serve

  # Act
  press C-b M-v

  # Assert
  wait_for said "working tree dirty, not switching branch"
}

@test "keys - prefix M-v in a repository with no branch yet says so" {
  # Arrange
  local fresh="${WORK}/fresh"
  mkdir -p "${fresh}"
  git -C "${fresh}" init -q
  serve "${fresh}"

  # Act
  press C-b M-v

  # Assert
  wait_for said "no branch to switch to yet"
}

@test "keys - the browse key opens the repository page through gh" {
  # Arrange
  make_repo
  git -C "${REPO}" remote add origin https://github.com/tmux-revamped/tmux-git-revamped
  stand_in gh "printf \"%s\\n\" \"\$*\" >>\"\${GH_CALLS}\""
  serve

  # Act
  press C-b F1

  # Assert
  wait_for browsed
  actual="$(cat "${GH_CALLS}")"
  [[ "${actual}" == "browse" ]]
}

@test "keys - the browse key opens a GitLab repository through glab" {
  # Arrange
  make_repo
  git -C "${REPO}" remote add origin https://gitlab.com/gitlab-org/cli.git
  stand_in glab "printf \"%s\\n\" \"\$*\" >>\"\${GH_CALLS}\""
  serve

  # Act
  press C-b F1

  # Assert
  wait_for browsed
  actual="$(cat "${GH_CALLS}")"
  [[ "${actual}" == "repo view --web" ]]
}

@test "keys - the browse key says so when gh or glab fails, and the pane shows no raw error" {
  # Arrange
  make_repo
  git -C "${REPO}" remote add origin https://github.com/tmux-revamped/tmux-git-revamped
  stand_in gh 'exit 4'
  serve

  # Act
  press C-b F1

  # Assert
  wait_for said "gh could not open the repository page"
  run tmux display-message -p -t test '#{pane_mode}'
  [[ "${output}" == "" ]]
}

@test "keys - the browse key names glab when it fails on GitLab" {
  # Arrange
  make_repo
  git -C "${REPO}" remote add origin https://gitlab.com/gitlab-org/cli.git
  stand_in glab 'exit 4'
  serve

  # Act
  press C-b F1

  # Assert
  wait_for said "glab could not open the repository page"
}

@test "keys - the browse key names the tool when it is not installed" {
  # Arrange
  make_repo
  git -C "${REPO}" remote add origin https://github.com/tmux-revamped/tmux-git-revamped
  hide_tools gh
  serve

  # Act
  press C-b F1

  # Assert
  wait_for said "gh is not installed"
}

@test "keys - the browse key says so for a remote that is neither GitHub nor GitLab, and outside a repository" {
  # Arrange
  make_repo
  serve
  press C-b F1
  wait_for said "no GitHub or GitLab remote to open"
  go_to "${WORK}/plain"

  # Act
  press C-b F1

  # Assert
  wait_for said "this pane is not in a git repository"
}

@test "keys - the lazygit key opens lazygit in a popup rooted at the folder, hash and all" {
  # Arrange
  make_repo 'dir #S 100% x'
  waiting_stand_in lazygit
  serve

  # Act
  press C-b F2

  # Assert
  wait_for host_shows "lazygit stand-in running in"
  wait_for host_shows "dir #S 100% x"
}

@test "keys - the lazygit key says so when lazygit is missing, and outside a repository" {
  # Arrange
  make_repo
  hide_tools lazygit
  serve
  press C-b F2
  wait_for said "lazygit is not installed"
  go_to "${WORK}/plain"

  # Act
  press C-b F2

  # Assert
  wait_for said "this pane is not in a git repository"
}

@test "keys - the lazygit action opens a window on a tmux older than 3.2, and a popup on 3.2" {
  # Arrange
  make_repo 'dir #S x'
  stand_in_tmux
  stand_in lazygit ':'
  local tmux_version=3.1
  local script='git_revamped_lazygit "'"${REPO}"'"'
  REVAMPED_TEST_TMUX_VERSION="${tmux_version}" with_stand_in_tmux lib_run git "${script}"
  REVAMPED_TEST_TMUX_VERSION="${tmux_version}" run grep -c "^new-window -c ${REPO/\#S/##S} lazygit$" "${REVAMPED_TEST_TMUX_LOG}"
  [[ "${output}" == 1 ]]
  local tmux_version=3.2

  # Act
  REVAMPED_TEST_TMUX_VERSION="${tmux_version}" REVAMPED_TEST_TMUX_VERSION="${tmux_version}" with_stand_in_tmux lib_run git "${script}"

  # Assert
  run grep -c "^display-popup -d ${REPO/\#S/##S} -E -w 90% -h 90% lazygit$" "${REVAMPED_TEST_TMUX_LOG}"
  [[ "${output}" == 1 ]]
}

@test "keys - checkout switches a folder to a branch, and a branch that does not exist fails" {
  # Arrange
  make_repo
  git -C "${REPO}" branch feature
  tool checkout "${REPO}" feature
  [[ "${status}" -eq 0 ]]
  actual="$(git -C "${REPO}" branch --show-current)"
  [[ "${actual}" == feature ]]

  # Act
  tool checkout "${REPO}" nowhere

  # Assert
  [[ "${status}" -eq 1 ]]
  actual="$(git -C "${REPO}" branch --show-current)"
  [[ "${actual}" == feature ]]
}

@test "keys - checkout with no branch, or outside a repository, does nothing" {
  # Arrange
  make_repo
  tool checkout "${REPO}"
  [[ "${status}" -eq 0 ]]

  # Act
  tool checkout "${WORK}/plain" main

  # Assert
  [[ "${status}" -eq 0 ]]
  [[ "${output}" == "" ]]
}
