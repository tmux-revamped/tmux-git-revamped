#!/usr/bin/env bats

# shellcheck source=test/git_helpers.bash
source "${BATS_TEST_DIRNAME:-.}/git_helpers.bash"

setup() {
  git_setup
}

teardown() {
  git_teardown
}

prefix_table() {
  tmux list-keys -T prefix
}

bound() {
  local table
  table=$(prefix_table)
  grep -c "$1" <<<"${table}" || :
}

@test "plan - apply turns each placeholder into a job that gets the pane's folder, and lists what it used" {
  # Arrange
  tmux set-option -g @revamped_breakpoints off
  tmux set-option -g status-right '[#{git}] #{git_branch} | #{git}'

  # Act
  tool apply

  # Assert
  [[ "${status}" -eq 0 ]]
  run tmux show-option -gqv status-right
  [[ "${output}" == "[#('${ROOT}/bin/git-revamped' status #{q:pane_current_path})] #('${ROOT}/bin/git-revamped' branch #{q:pane_current_path}) | #('${ROOT}/bin/git-revamped' status #{q:pane_current_path})" ]]
  actual="$(held published)"
  [[ "${actual}" == "status branch" ]]
}

@test "plan - a placeholder a tier drops is wrapped in the width conditional with the tiers that keep it" {
  # Arrange
  option compact branch
  option medium status
  tmux set-option -g status-right '#{git} #{git_branch}'

  # Act
  tool list

  # Assert
  [[ "${lines[1]}" == "set-option -gq status-right #{?#{e|>=:#{client_width},200},#('${ROOT}/bin/git-revamped' status #{q:pane_current_path}),#{?#{e|>=:#{client_width},120},#('${ROOT}/bin/git-revamped' status medium #{q:pane_current_path}),}} #{?#{e|>=:#{client_width},200},#('${ROOT}/bin/git-revamped' branch #{q:pane_current_path}),#{?#{e|>=:#{client_width},120},,#('${ROOT}/bin/git-revamped' branch compact #{q:pane_current_path})}}" ]]
}

@test "plan - the default tiers keep both placeholders at every width, each in the form of its tier" {
  # Arrange
  tmux set-option -g status-right '#{git} #{git_branch}'

  # Act
  tool list

  # Assert
  [[ "${lines[1]}" == "set-option -gq status-right #{?#{e|>=:#{client_width},200},#('${ROOT}/bin/git-revamped' status #{q:pane_current_path}),#{?#{e|>=:#{client_width},120},#('${ROOT}/bin/git-revamped' status medium #{q:pane_current_path}),#('${ROOT}/bin/git-revamped' status compact #{q:pane_current_path})}} #{?#{e|>=:#{client_width},200},#('${ROOT}/bin/git-revamped' branch #{q:pane_current_path}),#{?#{e|>=:#{client_width},120},#('${ROOT}/bin/git-revamped' branch medium #{q:pane_current_path}),#('${ROOT}/bin/git-revamped' branch compact #{q:pane_current_path})}}" ]]
}

@test "plan - the medium and compact settings and the shared breakpoints replace the defaults" {
  # Arrange
  option render options
  option medium branch
  option compact status
  tmux set-option -g @revamped_breakpoints '80 100'
  tmux set-option -g status-right '#{git}#{git_branch}'

  # Act
  tool list

  # Assert
  [[ "${lines[1]}" == "set-option -gq status-right #{?#{e|>=:#{client_width},100},#{E:@git_revamped_out_status},#{?#{e|>=:#{client_width},80},,#{E:@git_revamped_out_status_compact}}}#{?#{e|>=:#{client_width},100},#{E:@git_revamped_out_branch},#{?#{e|>=:#{client_width},80},#{E:@git_revamped_out_branch_medium},}}" ]]
}

@test "plan - applying twice changes nothing" {
  # Arrange
  tmux set-option -g status-left '#{git_branch}'
  tool apply
  local first
  first=$(tmux show-options -g)

  # Act
  tool apply

  # Assert
  actual="$(tmux show-options -g)"
  [[ "${actual}" == "${first}" ]]
  actual="$(held published)"
  [[ "${actual}" == "branch" ]]
}

@test "plan - in options mode a placeholder reads a pane option and the daemon claims the ticker" {
  # Arrange
  local claimed="${BATS_TEST_TMPDIR}/claimed"
  option render options
  tmux set-option -g @revamped_breakpoints off
  tmux set-option -g status-right '#{git} #{git_branch}'
  stand_in sleep "tmux show-option -gqv @git_revamped_ticker_pid >'${claimed}'
tmux set-option -gq @git_revamped_ticker_pid someone-else"

  # Act
  tool apply

  # Assert
  run tmux show-option -gqv status-right
  [[ "${output}" == '#{E:@git_revamped_out_status} #{E:@git_revamped_out_branch}' ]]
  wait_for held_is ticker_pid someone-else
  actual="$(cat "${claimed}")"
  [[ "${actual}" =~ ^[0-9]+$ ]]
  actual="$(held published)"
  [[ "${actual}" == "status branch" ]]
}

@test "plan - going back to jobs mode clears the claim and rewrites nothing that is already a read" {
  # Arrange
  option ticker_pid 4242
  tmux set-option -g status-right '#{E:@git_revamped_out_status}'

  # Act
  tool apply

  # Assert
  actual="$(held ticker_pid)"
  [[ "${actual}" == "" ]]
  actual="$(held published)"
  [[ "${actual}" == "status" ]]
  run tmux show-option -gqv status-right
  [[ "${output}" == '#{E:@git_revamped_out_status}' ]]
}

@test "plan - a job that was written earlier is found again, so the used names stay" {
  # Arrange
  tmux set-option -g status-right '#{git}'
  tool apply

  # Act
  tool --max-branch 9 apply

  # Assert
  actual="$(held published)"
  [[ "${actual}" == "status" ]]
}

@test "plan - M-v opens the branch menu by default, and lazygit and browse are bound only when named" {
  # Arrange
  option key_lazygit F2
  option key_browse F1

  # Act
  tool apply

  # Assert
  run bound "git-revamped' menu"
  [[ "${output}" == 1 ]]
  run bound "git-revamped' lazygit"
  [[ "${output}" == 1 ]]
  run bound "git-revamped' browse"
  [[ "${output}" == 1 ]]
  actual="$(prefix_table)"
  [[ "${actual}" == *"M-v"* ]]
}

@test "plan - a key set to off binds nothing, and an empty option means the default key" {
  # Arrange
  option key_menu ''
  option key_lazygit off

  # Act
  tool apply

  # Assert
  run bound "git-revamped' lazygit"
  [[ "${output}" == 0 ]]
  run bound "git-revamped' menu"
  [[ "${output}" == 1 ]]
}

@test "plan - a menu key set to off binds no menu" {
  # Arrange
  local flag=--key-menu

  # Act
  tool "${flag}" off apply

  # Assert
  run bound "git-revamped"
  [[ "${output}" == 0 ]]
}

@test "plan - a default key someone else holds is left alone and doctor says so, and a key the person names is bound" {
  # Arrange
  tmux bind-key -T prefix M-v display-message taken
  tool apply
  run bound "git-revamped"
  [[ "${output}" == 0 ]]
  tool doctor "${WORK}"
  [[ "${output}" =~ keys\ +warn\ +already\ bound\ and\ left\ alone:\ M-v ]]
  tmux bind-key -T prefix x display-message taken-too
  option key_menu x

  # Act
  tool apply

  # Assert
  run bound "git-revamped' menu"
  [[ "${output}" == 1 ]]
}

@test "plan - a key the person gives to lazygit or browse outranks the default menu key, and doctor says so" {
  # Arrange
  option key_lazygit M-v
  tool apply
  run bound "git-revamped' menu"
  [[ "${output}" == 0 ]]
  tool doctor "${WORK}"
  [[ "${output}" =~ keys\ +warn\ +M-v\ went\ to\ another\ key\ this\ plugin\ binds ]]
  option key_lazygit ''
  option key_browse M-v

  # Act
  tool apply

  # Assert
  run bound "git-revamped' menu"
  [[ "${output}" == 0 ]]
  run bound "git-revamped' browse"
  [[ "${output}" == 1 ]]
}

@test "plan - one key that tmux refuses leaves every other key bound, and apply exits 1" {
  # Arrange
  option key_lazygit 'not a key'

  # Act
  tool apply

  # Assert
  [[ "${status}" -eq 1 ]]
  run bound "git-revamped' menu"
  [[ "${output}" == 1 ]]
}

@test "plan - an option from the command line rides on the jobs and the keys, quoted for the shell and for tmux" {
  # Arrange
  tmux set-option -g @revamped_breakpoints off
  tmux set-option -g status-right '#{git}'

  # Act
  tool --icons nerd --before "it's #1 100%" apply

  # Assert
  run tmux show-option -gqv status-right
  [[ "${output}" == "#('${ROOT}/bin/git-revamped' --before 'it'\\''s ##1 100%%' --icons 'nerd' status #{q:pane_current_path})" ]]
  run bound "icons"
  [[ "${output}" == 1 ]]
  actual="$(prefix_table)"
  [[ "${actual}" == *'--before'*'\\0043'*'100%'*'--icons'* ]]
}

@test "plan - a folder with a space, a hash and a percent sign holds the plugin" {
  # Arrange
  local home="${WORK}/plug #1 100% in"
  mkdir -p "${home}"
  cp -Rf "${ROOT}/bin" "${ROOT}/lib" "${home}/"
  tmux set-option -g @revamped_breakpoints off
  tmux set-option -g status-right '#{git}'

  # Act
  run sh "${home}/bin/git-revamped" apply

  # Assert
  [[ "${status}" -eq 0 ]]
  run tmux show-option -gqv status-right
  [[ "${output}" == "#('${WORK}/plug ##1 100%% in/bin/git-revamped' status #{q:pane_current_path})" ]]
  actual="$(prefix_table)"
  [[ "${actual}" == *'\\0043'* ]]
}

@test "plan - list prints what apply would send, one command per line, and sends nothing" {
  # Arrange
  tmux set-option -g @revamped_breakpoints off
  tmux set-option -g status-right '#{git}'
  option key_lazygit F2

  # Act
  tool list

  # Assert
  [[ "${lines[0]}" == "bind-key M-v run-shell '${ROOT}/bin/git-revamped' menu #{q:pane_current_path}" ]]
  [[ "${lines[1]}" == "bind-key F2 run-shell '${ROOT}/bin/git-revamped' lazygit #{q:pane_current_path}" ]]
  [[ "${lines[2]}" == "set-option -gq status-right #('${ROOT}/bin/git-revamped' status #{q:pane_current_path})" ]]
  [[ "${lines[3]}" == "set-option -gq @git_revamped_published status" ]]
  run tmux show-option -gqv status-right
  [[ "${output}" == '#{git}' ]]
}

@test "plan - list --json prints one object with a binding per command" {
  # Arrange
  local pane='#{q:pane_current_path}'
  local expected
  expected=$(printf '{"bindings":[["bind-key","M-v","run-shell","'"'"'%s/bin/git-revamped'"'"' menu %s"]]}' "${ROOT}" "${pane}")

  # Act
  tool list --json

  # Assert
  [[ "${output}" == "${expected}" ]]
}

@test "plan - a quote and a backslash in a value are escaped in the json form" {
  # Arrange
  local flag=--after

  # Act
  tool "${flag}" 'a "b" \c' list --json

  # Assert
  [[ "${output}" == *'a \"b\" \\c'* ]]
}

@test "plan - an empty argument is kept in the list form, and a trailing semicolon is escaped" {
  # Arrange
  local script='git_revamped_emit set-option -gq @x ""; git_revamped_emit set-option -gq @y "a;"; git_revamped_lines'

  # Act
  lib_run git "${script}"

  # Assert
  [[ "${lines[0]}" == 'set-option -gq @x ""' ]]
  [[ "${lines[1]}" == 'set-option -gq @y a\;' ]]
}

@test "plan - the json form quotes an empty argument" {
  # Arrange
  local script='GIT_REVAMPED_PLAN=""; git_revamped_emit set-option -gq @x ""; git_revamped_json'

  # Act
  lib_run git "${script}"

  # Assert
  [[ "${output}" == '{"bindings":[["set-option","-gq","@x",""]]}' ]]
}

@test "plan - a bad value on the command line is named with its rule" {
  # Arrange
  local flag=--interval

  # Act
  tool "${flag}" soon list

  # Assert
  [[ "${status}" -eq 1 ]]
  [[ "${output}" == "git-revamped: --interval must be a whole number, got: soon" ]]
}

@test "plan - a choice setting names its words, and an empty value passes" {
  # Arrange
  tool --render sideways list
  [[ "${output}" == "git-revamped: --render must be jobs or options, got: sideways" ]]
  tool --ahead-behind 2 list
  [[ "${output}" == "git-revamped: --ahead-behind must be 0 or 1, got: 2" ]]

  # Act
  tool --ahead-behind= list

  # Assert
  [[ "${status}" -eq 0 ]]
}

@test "plan - an unknown option and an option without its value are usage errors, and -- ends the options" {
  # Arrange
  tool --bogus list
  [[ "${output}" == "git-revamped: unknown option '--bogus'. run 'git-revamped help' for usage." ]]
  tool --bogus=1 list
  [[ "${output}" == "git-revamped: unknown option '--bogus'. run 'git-revamped help' for usage." ]]
  tool -x list
  [[ "${output}" == "git-revamped: unknown option '-x'. run 'git-revamped help' for usage." ]]
  tool --interval
  [[ "${output}" == "git-revamped: option '--interval' needs a value. run 'git-revamped help' for usage." ]]

  # Act
  tool -- list

  # Assert
  [[ "${status}" -eq 0 ]]
}

@test "plan - --json works only with list" {
  # Arrange
  local flag=--json

  # Act
  tool "${flag}" version

  # Assert
  [[ "${status}" -eq 1 ]]
  [[ "${output}" == "git-revamped: option '--json' works only with list. run 'git-revamped help' for usage." ]]
}
