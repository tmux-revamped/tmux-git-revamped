#!/usr/bin/env bats

# shellcheck source=test/helpers.bash
source "${BATS_TEST_DIRNAME:-.}/helpers.bash"
# shellcheck source=test/git_repo_helpers.bash
source "${BATS_TEST_DIRNAME:-.}/git_repo_helpers.bash"

setup() {
  harness_setup
  git_identity
  unset KODOUGU_THEME KODOUGU_ACCENT NO_COLOR GIT_REVAMPED_THEME GIT_REVAMPED_ACCENT
  export REVAMPED_TEST_GUM_LOG="${BATS_TEST_TMPDIR}/gum.log"
  : >"${REVAMPED_TEST_GUM_LOG}"
}

tool() {
  run ${REVAMPED_TEST_SHELL:-sh} "${REVAMPED_TESTS_DIR}/../bin/git-revamped" "$@"
}

tool_by_name() {
  run ${REVAMPED_TEST_SHELL:-sh} git-revamped version
}

on_tty() {
  local shell_words
  read -r -a shell_words <<<"${REVAMPED_TEST_SHELL:-sh}"
  run python3 "${REVAMPED_TESTS_DIR}/on_tty.py" "${shell_words[@]}" "${REVAMPED_TESTS_DIR}/../bin/git-revamped" "$@"
}

answers() {
  export REVAMPED_TEST_GUM_ANSWERS="${BATS_TEST_TMPDIR}/answers"
  printf '%s\n' "$@" >"${REVAMPED_TEST_GUM_ANSWERS}"
}

@test "cli - version prints the name and version, then the tmux version" {
  # Arrange
  local tmux_version=3.8

  # Act
  REVAMPED_TEST_TMUX_VERSION="${tmux_version}" tool version

  # Assert
  [[ "${status}" -eq 0 ]]
  [[ "${lines[0]}" =~ ^git-revamped\ [0-9]+\.[0-9]+\.[0-9]+$ ]]
  [[ "${lines[1]}" == "tmux: 3.8" ]]
}

@test "cli - version says tmux is missing when it cannot run" {
  # Arrange
  local tmux_fail=1

  # Act
  REVAMPED_TEST_TMUX_FAIL="${tmux_fail}" tool --version

  # Assert
  [[ "${lines[1]}" == "tmux: missing" ]]
}

@test "cli - -V is the version too" {
  # Arrange
  local flag=-V

  # Act
  tool "${flag}"

  # Assert
  [[ "${lines[0]}" == git-revamped\ * ]]
}

@test "cli - help prints the plain page" {
  # Arrange
  local command=help

  # Act
  tool "${command}"

  # Assert
  [[ "${status}" -eq 0 ]]
  [[ "${lines[0]}" == "git-revamped - the branch, changes and provider counts in the status bar" ]]
  [[ "${output}" == *"tmux options:"* ]]
}

@test "cli - help is drawn with gum format where gum draws" {
  # Arrange
  local gum=1

  # Act
  REVAMPED_TEST_GUM="${gum}" tool --help

  # Assert
  [[ "${status}" -eq 0 ]]
  grep -q '^format --theme pink' "${REVAMPED_TEST_GUM_LOG}"
}

@test "cli - doctor lists every tool and exits 0" {
  # Arrange
  local tmux_version=3.6

  # Act
  REVAMPED_TEST_TMUX_VERSION="${tmux_version}" tool doctor

  # Assert
  [[ "${status}" -eq 0 ]]
  [[ "${lines[0]}" =~ ^tmux\ +ok\ +.*,\ 3\.6$ ]]
  [[ "${output}" =~ git\ +ok ]]
  [[ "${output}" =~ awk\ +ok ]]
}

@test "cli - doctor exits 1 when a required tool is missing" {
  # Arrange
  harness_hide cksum

  # Act
  tool doctor

  # Assert
  [[ "${status}" -eq 1 ]]
  [[ "${output}" =~ cksum\ +missing\ +required ]]
}

@test "cli - doctor exits 1 and names git when it is missing" {
  # Arrange
  harness_hide git

  # Act
  tool doctor

  # Assert
  [[ "${status}" -eq 1 ]]
  [[ "${output}" =~ git\ +missing\ +brew\ install\ git ]]
}

@test "cli - doctor warns about each optional tool that is missing, and exits 0" {
  # Arrange
  harness_hide gh glab lazygit ssh

  # Act
  tool doctor

  # Assert
  [[ "${status}" -eq 0 ]]
  [[ "${output}" =~ gh\ +warn\ +brew\ install\ gh ]]
  [[ "${output}" =~ glab\ +warn\ +brew\ install\ glab ]]
  [[ "${output}" =~ lazygit\ +warn\ +brew\ install\ lazygit ]]
  [[ "${output}" =~ ssh\ +warn\ +without\ ssh ]]
}

@test "cli - doctor names the path and the version of each optional tool it finds" {
  # Arrange
  stand_in gh 'printf "gh version 2.40.1 (2023-12-13)\nhttps://github.com/cli/cli/releases/tag/v2.40.1\n"'
  stand_in glab 'printf "glab 1.36.0 (2023-12-27)\n"'
  stand_in lazygit 'printf "commit=abc, build date=2024-01-01, build source=binaryRelease, version=0.40.2, os=linux, arch=amd64, git version=2.43.0\n"'
  stand_in ssh 'printf "OpenSSH_9.6p1 Ubuntu-3ubuntu13, OpenSSL 3.0.13 30 Jan 2024\n" >&2'

  # Act
  tool doctor

  # Assert
  [[ "${output}" =~ gh\ +ok\ +[^,]+/gh,\ 2\.40\.1 ]]
  [[ "${output}" =~ glab\ +ok\ +[^,]+/glab,\ 1\.36\.0 ]]
  [[ "${output}" =~ lazygit\ +ok\ +[^,]+/lazygit,\ 0\.40\.2 ]]
  [[ "${output}" =~ ssh\ +ok\ +[^,]+/ssh,\ 9\.6 ]]
}

@test "cli - doctor says whether the folder is a repository, and which provider it talks to" {
  # Arrange
  make_repo
  git -C "${REPO:?}" remote add origin https://github.com/tmux-revamped/tmux-git-revamped
  tool doctor "${REPO}"
  [[ "${output}" =~ repo\ +ok\ +${REPO} ]]
  [[ "${output}" =~ provider\ +ok\ +github ]]
  git -C "${REPO}" remote set-url origin https://codeberg.org/forgejo/forgejo.git
  tool doctor "${REPO}"
  [[ "${output}" =~ provider\ +warn\ +no\ GitHub\ or\ GitLab\ remote ]]

  # Act
  tool doctor "${WORK:?}"

  # Assert
  [[ "${output}" =~ repo\ +warn\ +${WORK}\ is\ not\ a\ git\ repository ]]
  [[ ! "${output}" =~ provider\ +(ok|warn) ]]
}

@test "cli - doctor checks the folder it is in when none is given" {
  # Arrange
  make_repo
  cd "${REPO}"

  # Act
  tool doctor

  # Assert
  [[ "${output}" =~ repo\ +ok\ +${REPO} ]]
}

@test "cli - doctor says whether the tmux in use opens the lazygit popup" {
  # Arrange
  local tmux_version=3.1
  REVAMPED_TEST_TMUX_VERSION="${tmux_version}" tool doctor
  [[ "${output}" =~ popup\ +warn\ +the\ lazygit\ popup\ needs\ tmux\ 3\.2 ]]
  local tmux_version=3.6

  # Act
  REVAMPED_TEST_TMUX_VERSION="${tmux_version}" REVAMPED_TEST_TMUX_VERSION="${tmux_version}" tool doctor

  # Assert
  [[ "${output}" =~ popup\ +ok\ +tmux\ 3\.6\ opens\ the\ lazygit\ popup ]]
}

@test "cli - doctor reports the settings and the keys it checked" {
  # Arrange
  local tmux_version=3.6

  # Act
  REVAMPED_TEST_TMUX_VERSION="${tmux_version}" tool doctor

  # Assert
  [[ "${output}" =~ settings\ +ok\ +every\ option\ holds\ a\ value\ it\ knows ]]
  [[ "${output}" =~ keys\ +ok\ +every\ key\ it\ binds\ is\ free\ or\ its\ own ]]
}

@test "cli - doctor draws a table and a closing sentence where gum draws" {
  # Arrange
  local gum=1

  # Act
  REVAMPED_TEST_GUM="${gum}" tool doctor

  # Assert
  [[ "${status}" -eq 0 ]]
  [[ "${output}" == *"Ready. Every tool git-revamped needs is here."* ]]
}

@test "cli - doctor names the missing tools where gum draws" {
  # Arrange
  local gum=1
  REVAMPED_TEST_GUM="${gum}" harness_hide cksum

  # Act
  REVAMPED_TEST_GUM="${gum}" tool doctor

  # Assert
  [[ "${status}" -eq 1 ]]
  [[ "${output}" == *"1 required tool(s) missing"* ]]
}

@test "cli - an unknown command is a usage error" {
  # Arrange
  local command=bogus

  # Act
  tool "${command}"

  # Assert
  [[ "${status}" -eq 1 ]]
  [[ "${output}" == "git-revamped: unknown command 'bogus'. run 'git-revamped help' for usage." ]]
}

@test "cli - an unknown option is a usage error" {
  # Arrange
  local option=--bogus

  # Act
  tool "${option}"

  # Assert
  [[ "${status}" -eq 1 ]]
  [[ "${output}" == "git-revamped: unknown option '--bogus'. run 'git-revamped help' for usage." ]]
}

@test "cli - --theme without a value is a usage error" {
  # Arrange
  local option=--theme

  # Act
  tool "${option}"

  # Assert
  [[ "${status}" -eq 1 ]]
  [[ "${output}" == "git-revamped: option '--theme' needs a value. run 'git-revamped help' for usage." ]]
}

@test "cli - an unknown theme names the themes" {
  # Arrange
  local theme=solarized

  # Act
  tool --theme "${theme}" version

  # Assert
  [[ "${status}" -eq 1 ]]
  [[ "${output}" == "git-revamped: --theme must be one of kodougu, catppuccin-mocha, catppuccin-latte, dracula, nord, gruvbox, tokyo-night, mono, got: solarized" ]]
}

@test "cli - --theme=NAME picks the theme" {
  # Arrange
  local gum=1

  # Act
  REVAMPED_TEST_GUM="${gum}" tool --theme=nord help

  # Assert
  [[ "${status}" -eq 0 ]]
  grep -q '^format --theme dark' "${REVAMPED_TEST_GUM_LOG}"
}

@test "cli - the tool's environment variable picks the theme" {
  # Arrange
  local gum=1
  local git_revamped_theme=catppuccin-latte

  # Act
  REVAMPED_TEST_GUM="${gum}" GIT_REVAMPED_THEME="${git_revamped_theme}" tool help

  # Assert
  grep -q '^format --theme light' "${REVAMPED_TEST_GUM_LOG}"
}

@test "cli - KODOUGU_THEME picks the theme when the tool's variable is unset" {
  # Arrange
  local gum=1
  local kodougu_theme=dracula

  # Act
  REVAMPED_TEST_GUM="${gum}" KODOUGU_THEME="${kodougu_theme}" tool help

  # Assert
  grep -q '^format --theme dracula' "${REVAMPED_TEST_GUM_LOG}"
}

@test "cli - the tmux option picks the theme when nothing else does" {
  # Arrange
  local gum=1
  REVAMPED_TEST_GUM="${gum}" tmux set-option -gq @revamped_theme tokyo-night

  # Act
  REVAMPED_TEST_GUM="${gum}" tool help

  # Assert
  grep -q '^format --theme tokyo-night' "${REVAMPED_TEST_GUM_LOG}"
}

@test "cli - a bare run without a terminal is a usage error" {
  # Arrange
  local stdin=/dev/null

  # Act
  tool <"${stdin}"

  # Assert
  [[ "${status}" -eq 1 ]]
  [[ "${output}" == "git-revamped: no command given. run 'git-revamped help' for usage." ]]
}

@test "cli - the gum menu runs doctor" {
  # Arrange
  local gum=1
  REVAMPED_TEST_GUM="${gum}" answers "Check this machine"

  # Act
  REVAMPED_TEST_GUM="${gum}" tool

  # Assert
  [[ "${status}" -eq 0 ]]
  [[ "${output}" == *"Ready. Every tool git-revamped needs is here."* ]]
}

@test "cli - the gum menu shows help" {
  # Arrange
  local gum=1
  REVAMPED_TEST_GUM="${gum}" answers Help

  # Act
  REVAMPED_TEST_GUM="${gum}" tool

  # Assert
  [[ "${status}" -eq 0 ]]
  grep -q '^format ' "${REVAMPED_TEST_GUM_LOG}"
}

@test "cli - a cancelled gum menu exits 1" {
  # Arrange
  local gum=1
  REVAMPED_TEST_GUM="${gum}" answers '<cancel>'

  # Act
  REVAMPED_TEST_GUM="${gum}" tool

  # Assert
  [[ "${status}" -eq 1 ]]
}

@test "cli - the plain menu on a terminal takes a numbered choice" {
  # Arrange
  harness_hide gum

  # Act
  on_tty <<<"5"

  # Assert
  [[ "${status}" -eq 0 ]]
  [[ "${output}" == *"What would you like to do?"* ]]
  [[ "${output}" == *"git-revamped - the branch, changes"* ]]
}

@test "cli - the plain menu refuses a number it does not list" {
  # Arrange
  harness_hide gum

  # Act
  on_tty <<<"9"

  # Assert
  [[ "${status}" -eq 1 ]]
  [[ "${output}" == *"unknown choice '9'"* ]]
}

@test "cli - the plain menu refuses a word" {
  # Arrange
  harness_hide gum

  # Act
  on_tty <<<"two"

  # Assert
  [[ "${status}" -eq 1 ]]
  [[ "${output}" == *"unknown choice 'two'"* ]]
}

@test "cli - the plain menu takes the first choice on Enter, which shows the status here" {
  # Arrange
  harness_hide gum
  make_repo
  cd "${REPO}"

  # Act
  on_tty <<<""

  # Assert
  [[ "${status}" -eq 0 ]]
  [[ "${output}" == *'main'* ]]
  [[ "${output}" != *'#['* ]]
}

@test "cli - show on a terminal drops the tmux styles and keeps a hash in a branch name" {
  # Arrange
  make_repo
  commit_file README.md
  git -C "${REPO}" checkout -q -b 'fix/#x##y'
  printf 'changed\n' >>"${REPO}/README.md"

  # Act
  on_tty show "${REPO}" <<<""

  # Assert
  [[ "${status}" -eq 0 ]]
  [[ "${output}" == *'fix/#x##y ~ 1 + 1'* ]]
  [[ "${output}" != *'#[default]'* ]]
}

@test "cli - the plain menu lists the bindings, applies them and checks the machine" {
  # Arrange
  harness_hide gum
  on_tty <<<"2"
  [[ "${output}" == *"bind-key M-v run-shell"* ]]
  on_tty <<<"3"
  [[ "${output}" == *"Applied. 1 key is bound."* ]]

  # Act
  on_tty <<<"4"

  # Assert
  [[ "${output}" =~ tmux\ +ok ]]
}

@test "cli - a usage error is a log line where gum draws" {
  # Arrange
  local gum=1

  # Act
  REVAMPED_TEST_GUM="${gum}" tool bogus

  # Assert
  [[ "${status}" -eq 1 ]]
  [[ "${output}" == "ERROR git-revamped: unknown command 'bogus'. run 'git-revamped help' for usage." ]]
  grep -q -- '--bold -- ERROR$' "${REVAMPED_TEST_GUM_LOG}"
}

@test "cli - the tool runs from PATH by its bare name" {
  # Arrange
  local bin="${REVAMPED_TESTS_DIR}/../bin"
  PATH="${bin}:${PATH}"
  cd "${bin}"

  # Act
  tool_by_name

  # Assert
  [[ "${status}" -eq 0 ]]
  [[ "${lines[0]}" == git-revamped\ * ]]
}

@test "cli - an inherited internal variable is ignored" {
  # Arrange
  local ui_theme=solarized
  local ui_name=impostor

  # Act
  REVAMPED_UI_THEME="${ui_theme}" REVAMPED_UI_NAME="${ui_name}" tool version

  # Assert
  [[ "${status}" -eq 0 ]]
  [[ "${lines[0]}" == git-revamped\ * ]]
}

@test "cli - the tool's accent variable colours the header" {
  # Arrange
  local gum=1
  local git_revamped_accent="#112233"
  local kodougu_accent="#445566"
  REVAMPED_TEST_GUM="${gum}" answers Help

  # Act
  REVAMPED_TEST_GUM="${gum}" GIT_REVAMPED_ACCENT="${git_revamped_accent}" KODOUGU_ACCENT="${kodougu_accent}" tool

  # Assert
  [[ "${status}" -eq 0 ]]
  grep -q -- '--foreground #112233 --bold -- git-revamped' "${REVAMPED_TEST_GUM_LOG}"
}

@test "cli - KODOUGU_ACCENT colours the header when the tool's accent is unset" {
  # Arrange
  local gum=1
  local kodougu_accent="#445566"
  REVAMPED_TEST_GUM="${gum}" answers Help

  # Act
  REVAMPED_TEST_GUM="${gum}" KODOUGU_ACCENT="${kodougu_accent}" tool

  # Assert
  grep -q -- '--foreground #445566 --bold -- git-revamped' "${REVAMPED_TEST_GUM_LOG}"
}

@test "cli - a malformed accent is a bad value" {
  # Arrange
  local git_revamped_accent=purple

  # Act
  GIT_REVAMPED_ACCENT="${git_revamped_accent}" tool version

  # Assert
  [[ "${status}" -eq 1 ]]
  [[ "${output}" == "git-revamped: GIT_REVAMPED_ACCENT must be a colour such as #CBA6F7, got: purple" ]]
}

@test "cli - applying from the menu counts the keys, and says so when none is bound" {
  # Arrange
  harness_hide gum
  local git_revamped_key_menu=off

  # Act
  GIT_REVAMPED_KEY_MENU="${git_revamped_key_menu}" on_tty <<<"3"

  # Assert
  [[ "${output}" == *"Applied. 0 keys are bound."* ]]
}
