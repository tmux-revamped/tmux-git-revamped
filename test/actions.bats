#!/usr/bin/env bats

# shellcheck source=test/git_helpers.bash
source "${BATS_TEST_DIRNAME:-.}/git_helpers.bash"

setup() {
  git_setup
  stand_in_tmux
}

teardown() {
  git_teardown
}

act() {
  with_stand_in_tmux tool "$@"
}

told() {
  grep -c -x -F "display-message git-revamped: $1" "${REVAMPED_TEST_TMUX_LOG}"
}

@test "actions - menu, lazygit and browse say so outside a repository" {
  # Arrange
  local plain="${WORK}/plain"
  act menu "${plain}"
  act lazygit "${plain}"

  # Act
  act browse "${plain}"

  # Assert
  [[ "${status}" -eq 0 ]]
  run told "this pane is not in a git repository"
  [[ "${output}" == 3 ]]
}

@test "actions - menu refuses a dirty tree" {
  # Arrange
  make_repo
  : >"${REPO}/untracked"

  # Act
  act menu "${REPO}"

  # Assert
  [[ "${status}" -eq 0 ]]
  run told "working tree dirty, not switching branch"
  [[ "${output}" == 1 ]]
}

@test "actions - menu says so when there is no branch yet" {
  # Arrange
  local fresh="${WORK}/fresh"
  mkdir -p "${fresh}"
  git -C "${fresh}" init -q

  # Act
  act menu "${fresh}"

  # Assert
  [[ "${status}" -eq 0 ]]
  run told "no branch to switch to yet"
  [[ "${output}" == 1 ]]
}

@test "actions - menu lists every branch of the folder it runs in" {
  # Arrange
  make_repo
  git -C "${REPO}" branch "a#b"
  cd "${REPO}" || return 1

  # Act
  act menu

  # Assert
  [[ "${status}" -eq 0 ]]
  run grep -c "^display-menu -T git branches a##b  run-shell .*checkout.* main  run-shell .*checkout" "${REVAMPED_TEST_TMUX_LOG}"
  [[ "${output}" == 1 ]]
}

@test "actions - lazygit says so when it is not installed" {
  # Arrange
  make_repo
  hide_tools lazygit

  # Act
  act lazygit "${REPO}"

  # Assert
  [[ "${status}" -eq 0 ]]
  run told "lazygit is not installed"
  [[ "${output}" == 1 ]]
}

@test "actions - browse opens a GitHub repository through gh and a GitLab one through glab" {
  # Arrange
  local calls="${BATS_TEST_TMPDIR}/browse.calls" actual
  make_repo
  stand_in gh "printf 'gh %s\\n' \"\$*\" >>'${calls}'"
  stand_in glab "printf 'glab %s\\n' \"\$*\" >>'${calls}'"
  git -C "${REPO}" remote add origin https://github.com/tmux-revamped/tmux-git-revamped
  act browse "${REPO}"
  git -C "${REPO}" remote set-url origin https://gitlab.com/gitlab-org/cli.git

  # Act
  act browse "${REPO}"

  # Assert
  [[ "${status}" -eq 0 ]]
  actual="$(cat "${calls}")"
  [[ "${actual}" == $'gh browse\nglab repo view --web' ]]
}

@test "actions - browse names the tool that could not open the page" {
  # Arrange
  make_repo
  stand_in gh 'exit 4'
  git -C "${REPO}" remote add origin https://github.com/tmux-revamped/tmux-git-revamped

  # Act
  act browse "${REPO}"

  # Assert
  [[ "${status}" -eq 0 ]]
  run told "gh could not open the repository page"
  [[ "${output}" == 1 ]]
}

@test "actions - browse names the tool that is not installed" {
  # Arrange
  make_repo
  git -C "${REPO}" remote add origin https://gitlab.com/gitlab-org/cli.git
  hide_tools glab

  # Act
  act browse "${REPO}"

  # Assert
  [[ "${status}" -eq 0 ]]
  run told "glab is not installed"
  [[ "${output}" == 1 ]]
}

@test "actions - browse says so for a remote that is neither GitHub nor GitLab" {
  # Arrange
  make_repo

  # Act
  act browse "${REPO}"

  # Assert
  [[ "${status}" -eq 0 ]]
  run told "no GitHub or GitLab remote to open"
  [[ "${output}" == 1 ]]
}
