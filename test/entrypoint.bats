#!/usr/bin/env bats

# shellcheck source=test/git_helpers.bash
source "${BATS_TEST_DIRNAME:-.}/git_helpers.bash"

setup() {
  git_setup
}

teardown() {
  git_teardown
}

@test "entrypoint - git tracks the entry point and the tool as executable" {
  # Arrange
  local modes

  # Act
  modes=$(git -C "${ROOT}" ls-files --stage -- git-revamped.tmux bin/git-revamped)

  # Assert
  run awk '$1 != "100755" { bad++ } END { print NR ":" bad + 0 }' <<<"${modes}"
  [[ "${output}" == "2:0" ]]
}

@test "entrypoint - loading through run-shell prints nothing, binds M-v and turns the placeholders into jobs" {
  # Arrange
  tmux set-option -g @revamped_breakpoints off
  tmux set-option -g status-right '#{git} #{git_branch}'

  # Act
  run tmux run-shell "'${ROOT}/git-revamped.tmux'"

  # Assert
  [[ "${output}" == "" ]]
  run tmux show-option -gqv status-right
  [[ "${output}" == "#('${ROOT}/bin/git-revamped' status #{q:pane_current_path}) #('${ROOT}/bin/git-revamped' branch #{q:pane_current_path})" ]]
  run tmux list-keys -T prefix
  [[ "${output}" == *"M-v"*"git-revamped"* ]]
}

@test "entrypoint - the entry point runs on its own when executed, as TPM does, and a second load changes nothing" {
  # Arrange
  tmux set-option -g status-left '#{git_branch}'
  "${ROOT}/git-revamped.tmux"
  local first
  first=$(tmux show-options -g)

  # Act
  "${ROOT}/git-revamped.tmux"

  # Assert
  actual="$(tmux show-options -g)"
  [[ "${actual}" == "${first}" ]]
}

@test "entrypoint - a plugin folder with a space in its name loads" {
  # Arrange
  local home="${WORK}/my plugins"
  mkdir -p "${home}"
  cp -Rf "${ROOT}/bin" "${ROOT}/lib" "${ROOT}/git-revamped.tmux" "${home}/"
  tmux set-option -g @revamped_breakpoints off
  tmux set-option -g status-right '#{git_branch}'

  # Act
  load_plugin "${home}"

  # Assert
  run tmux show-option -gqv status-right
  [[ "${output}" == "#('${home}/bin/git-revamped' branch #{q:pane_current_path})" ]]
}

host_walk() {
  while [[ "$#" -ge 2 ]]; do
    command tmux -S "${TMUX_SOCKET}-host" resize-window -t host -x "$1"
    wait_for host_shows "$2" && printf '%s|' "$1"
    shift 2
  done
}

@test "entrypoint - a client draws the full, medium and compact forms as its width crosses the breakpoints" {
  # Arrange
  make_repo
  git -C "${REPO}" checkout -q -b walk
  printf 'x\n' >"${REPO}/new.txt"
  attach_client "${REPO}"
  tmux set-option -g status-interval 1
  tmux set-option -g status-right '[#{git_branch}][#{git}]'
  tmux set-option -g @git_revamped_compact branch
  load_plugin

  # Act
  run host_walk 250 '[walk][walk ? 1]' 150 '[walk][walk ? 1]' 90 '[walk][]'

  # Assert
  [[ "${output}" == "250|150|90|" ]]
}

@test "entrypoint - a client draws the provider counts at full width, the branch and changes at medium width and the cut branch with one mark at compact width" {
  # Arrange
  make_repo
  git -C "${REPO}" checkout -q -b feature-walk-long-name
  git -C "${REPO}" remote add origin https://github.com/tmux-revamped/tmux-git-revamped
  printf 'x\n' >"${REPO}/new.txt"
  stand_in gh 'case "$*" in
"pr list"*) printf "3\n" ;;
"pr status"*) printf "2\n" ;;
"issue list"*labels*) printf "1\n" ;;
"issue list"*) printf "4\n" ;;
"pr checks"*) printf "pass\n" ;;
*) exit 1 ;;
esac'
  option web 1
  option interval 1
  attach_client "${REPO}"
  tmux set-option -g status-interval 1
  tmux set-option -g status-right-length 120
  tmux set-option -g status-right '[#{git}]'
  load_plugin

  # Act
  run host_walk 250 '[feature-walk-long-name ? 1 PR 3 R 2 I 3 B 1 CI pass]' 150 '[feature-walk-long-name ? 1]' 90 '[feature-walk-lon*]'

  # Assert
  [[ "${output}" == "250|150|90|" ]]
}

@test "entrypoint - loading in the options mode starts a daemon, and reloading in the jobs mode releases it" {
  # Arrange
  tmux set-option -g @revamped_breakpoints off
  option render options
  tmux set-option -g status-right '#{git}'
  load_plugin
  wait_for held_filled ticker_pid
  option render jobs
  tmux set-option -g status-right '#{git}'

  # Act
  load_plugin

  # Assert
  actual="$(held ticker_pid)"
  [[ "${actual}" == "" ]]
  run tmux show-option -gqv status-right
  [[ "${output}" == "#('${ROOT}/bin/git-revamped' status #{q:pane_current_path})" ]]
}

@test "entrypoint - a value of several lines in every option the loader reads keeps apply working and turns the placeholder into its published option" {
  # Arrange
  local loaded loaded_names several=$'/ 8%\n/System/Volumes/VM 3%\n/x 1%'
  loaded_names=$(sh -c '. "$1/lib/state.sh" && printf "%s\n" "${GIT_REVAMPED_SETTINGS}" | cut -f 1 && printf "%s\n" ${GIT_REVAMPED_LIVE:-}' sh "${ROOT}")
  while IFS= read -r loaded; do
    case "${loaded}" in
    '' | *key* | render) continue ;;
    *) tmux set-option -g "@git_revamped_${loaded}" "${several}" ;;
    esac
  done <<<"${loaded_names}"
  tmux set-option -g @revamped_breakpoints "${several}"
  tmux set-option -g @git_revamped_render options
  tmux set-option -g status-right '#{git_branch} end'

  # Act
  tmux run-shell "'${ROOT}/git-revamped.tmux' >'${BATS_TEST_TMPDIR:?}/apply.out' 2>&1; echo \$? >'${BATS_TEST_TMPDIR}/apply.code'"

  # Assert
  run cat "${BATS_TEST_TMPDIR}/apply.code" "${BATS_TEST_TMPDIR}/apply.out"
  [[ "${output}" == "0" ]]
  run tmux show-option -gqv status-right
  [[ "${output}" == '#{?#{e|>=:#{client_width},200},#{E:@git_revamped_out_branch},#{?#{e|>=:#{client_width},120},,}} end' ]]
}

@test "entrypoint - a status line of several lines keeps them and has its placeholder replaced" {
  # Arrange
  tmux set-option -g @revamped_breakpoints off
  tmux set-option -g @git_revamped_render options
  tmux set-option -g status-right $'a\n#{git_branch} \\n\nb'

  # Act
  tmux run-shell "'${ROOT}/git-revamped.tmux' >'${BATS_TEST_TMPDIR}/apply.out' 2>&1; echo \$? >'${BATS_TEST_TMPDIR}/apply.code'"

  # Assert
  run cat "${BATS_TEST_TMPDIR}/apply.code" "${BATS_TEST_TMPDIR}/apply.out"
  [[ "${output}" == "0" ]]
  run tmux -u show-option -gqv status-right
  [[ "${output}" == $'a\n#{E:@git_revamped_out_branch} \\n\nb' ]]
}

@test "entrypoint - a plan argument of several lines prints on one line and reaches tmux whole" {
  # Arrange
  local -a shell
  read -r -a shell <<<"${REVAMPED_TEST_SHELL:-sh}"
  local value=$'one\n"two" \\n' script="REVAMPED_LIB=\$1/lib; . \"\${REVAMPED_LIB}/git.sh\"; GIT_REVAMPED_PLAN=; git_revamped_emit set-option -g @several \"\$2\"; git_revamped_lines; git_revamped_json; git_revamped_send; GIT_REVAMPED_PLAN=; git_revamped_emit set-option -g @again \"\$2\"; git_revamped_send_each"

  # Act
  TMUX="${TMUX_SOCKET},1,0" run "${shell[@]}" -c "${script}" sh "${ROOT}" "${value}"

  # Assert
  [[ "${lines[0]}" == 'set-option -g @several one\n"two" \\n' ]]
  [[ "${lines[1]}" == '{"bindings":[["set-option","-g","@several","one\n\"two\" \\n"]]}' ]]
  run tmux -u show-option -gqv @several
  [[ "${output}" == "${value}" ]]
  run tmux -u show-option -gqv @again
  [[ "${output}" == "${value}" ]]
}
