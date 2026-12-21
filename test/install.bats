#!/usr/bin/env bats

# shellcheck source=test/helpers.bash
source "${BATS_TEST_DIRNAME:-.}/helpers.bash"
# shellcheck source=test/git_repo_helpers.bash
source "${BATS_TEST_DIRNAME:-.}/git_repo_helpers.bash"

setup() {
  harness_setup
  ROOT="$(cd "${REVAMPED_TESTS_DIR}/.." && pwd)"
}

complete_words() {
  # shellcheck source=completions/git-revamped.bash
  source "${ROOT}/completions/git-revamped.bash"
  COMP_WORDS=("$@")
  COMP_CWORD=$(($# - 1))
  _git_revamped
  printf '%s\n' "${COMPREPLY[@]}"
}

@test "install - make install puts a working tool, its man page and completions under PREFIX" {
  # Arrange
  local prefix="${BATS_TEST_TMPDIR}/prefix with space"

  # Act
  make -s -C "${ROOT}" install PREFIX="${prefix}"

  # Assert
  run "${prefix}/bin/git-revamped" version
  [[ "${status}" -eq 0 ]]
  [[ "${lines[0]}" == git-revamped\ * ]]
  [[ -f "${prefix}/share/man/man1/git-revamped.1" ]]
  [[ -f "${prefix}/share/bash-completion/completions/git-revamped" ]]
  [[ -f "${prefix}/share/zsh/site-functions/_git-revamped" ]]
  [[ -f "${prefix}/share/fish/vendor_completions.d/git-revamped.fish" ]]
}

@test "install - a second install replaces the first" {
  # Arrange
  local prefix="${BATS_TEST_TMPDIR}/prefix"
  make -s -C "${ROOT}" install PREFIX="${prefix}"
  PREFIX="${prefix}" printf 'stale\n' >"${prefix}/share/git-revamped/lib/stale.sh"

  # Act
  make -s -C "${ROOT}" install PREFIX="${prefix}"

  # Assert
  [[ ! -e "${prefix}/share/git-revamped/lib/stale.sh" ]]
  [[ -x "${prefix}/bin/git-revamped" ]]
}

@test "install - bash completes the commands" {
  # Arrange
  local word=d

  # Act
  run complete_words git-revamped "${word}"

  # Assert
  [[ "${output}" == $'daemon\ndoctor' ]]
}

@test "install - bash completes a folder after a command that takes one" {
  # Arrange
  mkdir -p "${BATS_TEST_TMPDIR}/alpha" "${BATS_TEST_TMPDIR}/beta"
  local word="${BATS_TEST_TMPDIR}/al"

  # Act
  run complete_words git-revamped status "${word}"

  # Assert
  [[ "${output}" == "${BATS_TEST_TMPDIR}/alpha" ]]
}

@test "install - bash completes the branches of the folder after checkout, and a folder before them" {
  # Arrange
  git_identity
  make_repo
  git -C "${REPO:?}" branch feature
  local word=fea
  run complete_words git-revamped checkout "${REPO}" "${word}"
  [[ "${output}" == "feature" ]]

  # Act
  run complete_words git-revamped checkout "${BATS_TEST_TMPDIR}/wor"

  # Assert
  [[ "${output}" == "${BATS_TEST_TMPDIR}/work" ]]
}

@test "install - bash completes the values of a choice option and offers --json to list" {
  # Arrange
  local word=n
  run complete_words git-revamped --icons "${word}"
  [[ "${output}" == "nerd" ]]
  run complete_words git-revamped --render ""
  [[ "${output}" == $'jobs\noptions' ]]
  run complete_words git-revamped --interval ""
  [[ "${output}" == "" ]]
  run complete_words git-revamped --ci-
  [[ "${output}" == *"--ci-pass-color"* ]]

  # Act
  run complete_words git-revamped list --j

  # Assert
  [[ "${output}" == "--json" ]]
}

@test "install - bash completes the themes after --theme" {
  # Arrange
  local word=no

  # Act
  run complete_words git-revamped --theme "${word}"

  # Assert
  [[ "${output}" == "nord" ]]
}

fish_complete() {
  fish -c "source \$argv[1]; complete -C \$argv[2]" "${ROOT}/completions/git-revamped.fish" "$1"
}

@test "install - fish completes the commands" {
  # Arrange
  local line="git-revamped doct"

  # Act
  run fish_complete "${line}"

  # Assert
  [[ "${status}" -eq 0 ]]
  [[ "${#lines[@]}" -eq 1 ]]
  [[ "${output}" == doctor$'\t'* ]]
}

@test "install - fish completes only the themes after --theme, never a file" {
  # Arrange
  local line="git-revamped --theme "

  # Act
  run fish_complete "${line}"

  # Assert
  [[ "${status}" -eq 0 ]]
  local names
  names="$(cut -f 1 <<<"${output}")"
  [[ "${names}" == $'catppuccin-latte\ncatppuccin-mocha\ndracula\ngruvbox\nkodougu\nmono\nnord\ntokyo-night' ]]
}
