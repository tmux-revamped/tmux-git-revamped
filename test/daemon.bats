#!/usr/bin/env bats

# shellcheck source=test/git_helpers.bash
source "${BATS_TEST_DIRNAME:-.}/git_helpers.bash"

setup() {
  git_setup
}

teardown() {
  git_teardown
}

pane_holds() {
  local actual
  actual="$(pane_value "$1" "$2")"
  [[ "${actual}" == "$3" ]]
}

@test "daemon - a tick writes the status and the branch of each pane in a repository, as pane options" {
  # Arrange
  make_repo
  : >"${REPO}/new"
  local pane other
  pane=$(pane_in "${REPO}")
  other=$(pane_in "${WORK}/plain")
  option published "status branch"

  # Act
  lib_run git 'git_revamped_tick'

  # Assert
  [[ "${status}" -eq 0 ]]
  actual="$(pane_value "${pane}" status)"
  [[ "${actual}" == 'main#[default] #[fg=blue]? 1#[default]' ]]
  actual="$(pane_value "${pane}" branch)"
  [[ "${actual}" == 'main#[default]' ]]
  actual="$(pane_value "${other}" status)"
  [[ "${actual}" == "" ]]
}

@test "daemon - a tick publishes the medium and compact forms beside the full status and branch" {
  # Arrange
  make_repo
  git -C "${REPO}" checkout -q -b feature-walk-long-name
  : >"${REPO}/new"
  local pane
  pane=$(pane_in "${REPO}")
  option published "status branch"

  # Act
  lib_run git 'git_revamped_tick'

  # Assert
  [[ "${status}" -eq 0 ]]
  pane_holds "${pane}" status 'feature-walk-long-name#[default] #[fg=blue]? 1#[default]'
  pane_holds "${pane}" status_medium 'feature-walk-long-name#[default] #[fg=blue]? 1#[default]'
  pane_holds "${pane}" status_compact 'feature-walk-lon*#[default]'
  pane_holds "${pane}" branch 'feature-walk-long-name#[default]'
  pane_holds "${pane}" branch_medium 'feature-walk-long-name#[default]'
  pane_holds "${pane}" branch_compact 'feature-walk-lon#[default]'
}

@test "daemon - a percent sign in a branch is doubled for the status line, and the before and after text wrap it" {
  # Arrange
  make_repo
  git -C "${REPO}" checkout -q -b 'rate-100%'
  local pane
  pane=$(pane_in "${REPO}")
  option published branch
  option before '<'
  option after '>'

  # Act
  lib_run git 'git_revamped_tick'

  # Assert
  actual="$(pane_value "${pane}" branch)"
  [[ "${actual}" == '<rate-100%%#[default]>' ]]
}

@test "daemon - a pane that left its repository keeps its last value, and a name nobody asked for is empty" {
  # Arrange
  make_repo
  local pane
  pane=$(pane_in "${WORK}/plain")
  tmux set-option -p -t "${pane}" @git_revamped_out_status 'last value'
  option published "bogus status"

  # Act
  lib_run git 'git_revamped_tick'

  # Assert
  actual="$(pane_value "${pane}" status)"
  [[ "${actual}" == 'last value' ]]
}

@test "daemon - with no metric used a tick does nothing" {
  # Arrange
  make_repo
  local pane
  pane=$(pane_in "${REPO}")

  # Act
  lib_run git 'git_revamped_tick'

  # Assert
  actual="$(pane_value "${pane}" status)"
  [[ "${actual}" == "" ]]
}

@test "daemon - a bogus metric in the used names publishes an empty value for it" {
  # Arrange
  make_repo
  local pane
  pane=$(pane_in "${REPO}")
  option published "bogus"

  # Act
  lib_run git 'git_revamped_tick'

  # Assert
  [[ "${status}" -eq 0 ]]
  run tmux show-option -pq -t "${pane}" @git_revamped_out_bogus
  [[ "${output}" == "@git_revamped_out_bogus ''" ]]
}

@test "daemon - a tick with no panes listed publishes nothing" {
  # Arrange
  stand_in_tmux
  "${REVAMPED_TESTS_DIR}/bin/tmux" set-option -gq @git_revamped_published status

  # Act
  with_stand_in_tmux lib_run git 'git_revamped_tick'

  # Assert
  [[ "${status}" -eq 0 ]]
  run grep -c 'set-option -pq' "${REVAMPED_TEST_TMUX_LOG}"
  [[ "${output}" == 0 ]]
}

@test "daemon - the command claims the ticker, publishes, and ends when another process owns the claim" {
  # Arrange
  make_repo
  local pane
  pane=$(pane_in "${REPO}")
  option published status
  stand_in sleep 'tmux set-option -gq @git_revamped_ticker_pid someone-else'

  # Act
  tool daemon

  # Assert
  [[ "${status}" -eq 0 ]]
  actual="$(pane_value "${pane}" status)"
  [[ "${actual}" == 'main#[default]' ]]
  actual="$(held ticker_pid)"
  [[ "${actual}" == someone-else ]]
}

@test "daemon - in options mode apply starts a daemon that keeps the pane options current until another process owns the claim" {
  # Arrange
  make_repo
  local pane real_sleep
  pane=$(pane_in "${REPO}")
  real_sleep=$(command -v sleep)
  option render options
  option interval 1
  tmux set-option -g status-right '#{git}'
  stand_in sleep "if [ -e '${BATS_TEST_TMPDIR}/slept' ]; then tmux set-option -gq @git_revamped_ticker_pid someone-else; exit 0; fi
: >'${BATS_TEST_TMPDIR}/slept'
: >'${REPO}/new'
exec '${real_sleep}' 2"

  # Act
  tool apply

  # Assert
  [[ "${status}" -eq 0 ]]
  wait_for pane_holds "${pane}" status 'main#[default] #[fg=blue]? 1#[default]'
  actual="$(held ticker_pid)"
  [[ "${actual}" == someone-else ]]
}
