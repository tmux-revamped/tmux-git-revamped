#!/usr/bin/env bats

# shellcheck source=test/helpers.bash
source "${BATS_TEST_DIRNAME:-.}/helpers.bash"
# shellcheck source=test/git_repo_helpers.bash
source "${BATS_TEST_DIRNAME:-.}/git_repo_helpers.bash"

setup() {
  harness_setup
  local name
  for name in $(compgen -v GIT_REVAMPED_); do
    unset "${name}"
  done
  unset KODOUGU_THEME KODOUGU_ACCENT NO_COLOR
  git_identity
  export REVAMPED_TEST_TMUX_VERSION=3.8
}

transcript() {
  local flow="$1"
  shift
  run ${REVAMPED_TEST_SHELL:-sh} "${REVAMPED_TESTS_DIR}/../bin/git-revamped" "$@"
  TRANSCRIPT="$(printf '$ git-revamped%s\n%s\nexit %s\n' "${*:+ $*}" "${output}" "${status}" | steady)"
  local system
  system="$(/usr/bin/uname -s)"
  case "${system}" in
  Darwin) system=darwin ;;
  *) system=linux ;;
  esac
  GOLDEN="${REVAMPED_TESTS_DIR}/golden/${flow}.${system}.txt"
  if [[ -n "${REVAMPED_TEST_RECORD:-}" ]]; then
    printf '%s\n' "${TRANSCRIPT}" >"${GOLDEN}"
  fi
}

steady() {
  sed -E \
    -e 's#/[^ ,]+#<path>#g' \
    -e 's/, (gnu|bsd|uutils|busybox|mawk|unknown)( [0-9][0-9.]*)?$/, <flavor>/' \
    -e 's/^git-revamped [0-9]+\.[0-9]+\.[0-9]+$/git-revamped <version>/' \
    -e 's/^(git +ok +<path>), [0-9][0-9.]*.*$/\1, <version>/'
}

@test "golden - help" {
  # Arrange
  local flow=help

  # Act
  transcript "${flow}" help

  # Assert
  diff -u "${GOLDEN}" <(printf '%s\n' "${TRANSCRIPT}")
}

@test "golden - version" {
  # Arrange
  local flow=version

  # Act
  transcript "${flow}" version

  # Assert
  diff -u "${GOLDEN}" <(printf '%s\n' "${TRANSCRIPT}")
}

@test "golden - doctor" {
  # Arrange
  local flow=doctor
  harness_hide gh glab lazygit ssh

  # Act
  transcript "${flow}" doctor

  # Assert
  diff -u "${GOLDEN}" <(printf '%s\n' "${TRANSCRIPT}")
}

@test "golden - an unknown command" {
  # Arrange
  local flow=unknown-command

  # Act
  transcript "${flow}" frobnicate

  # Assert
  diff -u "${GOLDEN}" <(printf '%s\n' "${TRANSCRIPT}")
}

@test "golden - an unknown option" {
  # Arrange
  local flow=unknown-option

  # Act
  transcript "${flow}" --frobnicate

  # Assert
  diff -u "${GOLDEN}" <(printf '%s\n' "${TRANSCRIPT}")
}

@test "golden - a bare run without a terminal" {
  # Arrange
  local flow=no-terminal

  # Act
  transcript "${flow}"

  # Assert
  diff -u "${GOLDEN}" <(printf '%s\n' "${TRANSCRIPT}")
}

@test "golden - doctor in a repository with a GitHub remote" {
  # Arrange
  local flow=doctor-repository
  harness_hide gh glab lazygit ssh
  make_repo golden
  git -C "${REPO:?}" remote add origin https://github.com/tmux-revamped/tmux-git-revamped
  cd "${REPO}"

  # Act
  transcript "${flow}" doctor

  # Assert
  diff -u "${GOLDEN}" <(printf '%s\n' "${TRANSCRIPT}")
}

@test "golden - list" {
  # Arrange
  local flow=list

  # Act
  transcript "${flow}" list

  # Assert
  diff -u "${GOLDEN}" <(printf '%s\n' "${TRANSCRIPT}")
}

@test "golden - list as json" {
  # Arrange
  local flow=list-json

  # Act
  transcript "${flow}" list --json

  # Assert
  diff -u "${GOLDEN}" <(printf '%s\n' "${TRANSCRIPT}")
}

@test "golden - show a repository with work in it" {
  # Arrange
  local flow=show
  make_repo golden
  commit_file a.txt "chore: add a" old
  printf 'new\nmore\n' >"${REPO}/a.txt"
  : >"${REPO}/untracked"
  cd "${REPO}"

  # Act
  transcript "${flow}" show

  # Assert
  diff -u "${GOLDEN}" <(printf '%s\n' "${TRANSCRIPT}")
}

@test "golden - show outside a repository" {
  # Arrange
  local flow=show-outside
  mkdir -p "${WORK:?}/plain"
  cd "${WORK}/plain"

  # Act
  transcript "${flow}" show

  # Assert
  diff -u "${GOLDEN}" <(printf '%s\n' "${TRANSCRIPT}")
}

@test "golden - refresh" {
  # Arrange
  local flow=refresh
  make_repo golden
  cd "${REPO}"

  # Act
  transcript "${flow}" refresh

  # Assert
  diff -u "${GOLDEN}" <(printf '%s\n' "${TRANSCRIPT}")
}

@test "golden - a bad value" {
  # Arrange
  local flow=bad-value

  # Act
  transcript "${flow}" --interval soon list

  # Assert
  diff -u "${GOLDEN}" <(printf '%s\n' "${TRANSCRIPT}")
}
