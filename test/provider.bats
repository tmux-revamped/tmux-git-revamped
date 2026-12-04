#!/usr/bin/env bats

# shellcheck source=test/git_helpers.bash
source "${BATS_TEST_DIRNAME:-.}/git_helpers.bash"

setup() {
  git_setup
  export GH_CALLS="${BATS_TEST_TMPDIR}/gh.calls"
  : >"${GH_CALLS}"
  make_repo
  option web 1
}

teardown() {
  git_teardown
}

on_github() {
  git -C "${REPO}" remote add origin https://github.com/tmux-revamped/tmux-git-revamped
}

on_gitlab() {
  git -C "${REPO}" remote add origin https://gitlab.com/gitlab-org/cli.git
}

gh_answers() {
  stand_in gh "printf \"%s|%s\\n\" \"\$*\" \"\${GH_TOKEN:-}\" >>\"\${GH_CALLS}\"
case \"\$*\" in
\"auth token --user \"*) printf \"token-%s\\n\" \"\$4\" ;;
\"pr list\"*) printf \"3\\n\" ;;
\"pr status\"*) printf \"2\\n\" ;;
\"issue list\"*labels*) printf \"1\\n\" ;;
\"issue list\"*) printf \"4\\n\" ;;
\"pr checks\"*) printf \"${1:-pass}"'\n" ;;
*) exit 1 ;;
esac'
}

@test "provider - GitHub counts pull requests, reviews, issues and bugs, and the CI status" {
  # Arrange
  on_github
  gh_answers "pass
fail"

  # Act
  show

  # Assert
  [[ "${output}" == 'main#[default] #[fg=cyan]PR 3#[default] #[fg=magenta]R 2#[default] #[fg=blue]I 3#[default] #[fg=red]B 1#[default] #[fg=red]CI fail#[default]' ]]
  run grep -c '^pr list --limit 1000 --json number --jq length|' "${GH_CALLS}"
  [[ "${output}" == 1 ]]
}

@test "provider - a count of zero is hidden when asked, and the CI status can be dropped" {
  # Arrange
  on_github
  stand_in gh 'exit 1'
  show
  [[ "${output}" == 'main#[default] #[fg=cyan]PR 0#[default] #[fg=magenta]R 0#[default] #[fg=blue]I 0#[default] #[fg=red]B 0#[default]' ]]
  local key
  key="$(key_of "${REPO}")"
  option "web_${key}" ''
  option "web_${key}_ts" 1
  option web_zero 0

  # Act
  show

  # Assert
  [[ "${output}" == 'main#[default]' ]]
}

@test "provider - the CI status comes from the checks, and its word can be turned off" {
  # Arrange
  on_github
  gh_answers pending
  option ci_pending_label off

  # Act
  show

  # Assert
  [[ "${output}" == *'#[fg=yellow]CI#[default]' ]]
}

@test "provider - ci 0 leaves the CI status out" {
  # Arrange
  on_github
  gh_answers pass
  option ci 0

  # Act
  show

  # Assert
  [[ "${output}" != *CI* ]]
  [[ "${output}" == *'#[fg=red]B 1#[default]' ]]
}

@test "provider - the account is the login in a noreply email, then the owner's pair, and gh asks for its token" {
  # Arrange
  on_github
  gh_answers pass
  git -C "${REPO}" config user.email '583231+octocat@users.noreply.github.com'
  show
  run grep -c '|token-octocat$' "${GH_CALLS}"
  [[ "${output}" == 5 ]]
  : >"${GH_CALLS}"
  git -C "${REPO}" config user.email ''
  option gh_accounts 'other=x tmux-revamped=work'
  local key
  key="$(key_of "${REPO}")"
  option "web_${key}_ts" 1

  # Act
  show

  # Assert
  run grep -c '|token-work$' "${GH_CALLS}"
  [[ "${output}" == 5 ]]
}

@test "provider - with no account known gh runs on its own login and is never asked for a token" {
  # Arrange
  on_github
  gh_answers pass

  # Act
  show

  # Assert
  run grep -c 'auth token' "${GH_CALLS}"
  [[ "${output}" == 0 ]]
  run grep -c '^pr list.*|$' "${GH_CALLS}"
  [[ "${output}" == 1 ]]
}

@test "provider - a noreply email without an id names the account" {
  # Arrange
  on_github
  gh_answers pass
  git -C "${REPO}" config user.email 'hubot@users.noreply.github.com'

  # Act
  show

  # Assert
  run grep -c '|token-hubot$' "${GH_CALLS}"
  [[ "${output}" == 5 ]]
}

@test "provider - without gh the GitHub segment is empty" {
  # Arrange
  on_github
  hide_tools gh

  # Act
  show

  # Assert
  [[ "${output}" == 'main#[default]' ]]
}

@test "provider - a remote that is neither GitHub nor GitLab adds nothing" {
  # Arrange
  git -C "${REPO}" remote add origin https://codeberg.org/forgejo/forgejo.git
  stand_in ssh 'printf "hostname codeberg.org\n"'
  gh_answers pass

  # Act
  show

  # Assert
  [[ "${output}" == 'main#[default]' ]]
  [[ ! -s "${GH_CALLS}" ]]
}

@test "provider - a repository without a remote adds nothing" {
  # Arrange
  gh_answers pass

  # Act
  show

  # Assert
  [[ "${output}" == 'main#[default]' ]]
}

@test "provider - a host alias in the remote is resolved through ssh" {
  # Arrange
  git -C "${REPO}" remote add origin git@github-work:tmux-revamped/tmux-git-revamped.git
  stand_in ssh 'printf "user git\nhostname github.com\nport 22\n"'
  gh_answers pass

  # Act
  show

  # Assert
  [[ "${output}" == *'#[fg=cyan]PR 3#[default]'* ]]
}

@test "provider - an alias ssh cannot resolve adds nothing" {
  # Arrange
  git -C "${REPO}" remote add origin git@github-work:tmux-revamped/tmux-git-revamped.git
  hide_tools ssh
  gh_answers pass

  # Act
  show

  # Assert
  [[ "${output}" == 'main#[default]' ]]
}

@test "provider - GitLab counts merge requests over their pages, reviews, issues and the pipeline" {
  # Arrange
  on_gitlab
  stand_in glab "lines() {
  i=0
  while [ \"\${i}\" -lt \"\$2\" ]; do
    printf \"%s%s title\\n\" \"\$1\" \"\${i}\"
    i=\$((i + 1))
  done
}
case \"\$*\" in
\"mr list --per-page 100 --page 1\") lines \"!\" 100 ;;
\"mr list --per-page 100 --page 2\") lines \"!\" 5 ;;
\"mr list --reviewer=@me --per-page 100 --page 1\") lines \"!\" 2 ;;
\"issue list --per-page 100 --page 1\") lines \"#\" 7 ;;
\"ci status\") printf \"Pipeline: Running\\n\" ;;
*) exit 1 ;;
esac"

  # Act
  show

  # Assert
  [[ "${output}" == 'main#[default] #[fg=cyan]PR 105#[default] #[fg=magenta]R 2#[default] #[fg=blue]I 7#[default] #[fg=red]B 0#[default] #[fg=yellow]CI pending#[default]' ]]
}

@test "provider - GitLab pages stop at the tenth even when every page is full" {
  # Arrange
  on_gitlab
  stand_in glab "case \"\$1 \$2\" in
\"mr list\"|\"issue list\")
  i=0
  while [ \"\${i}\" -lt 100 ]; do
    printf \"!%s x\\n\" \"\${i}\"
    i=\$((i + 1))
  done
  ;;
*) exit 1 ;;
esac"
  option web_zero 0

  # Act
  show

  # Assert
  [[ "${output}" == 'main#[default] #[fg=cyan]PR 1000#[default] #[fg=magenta]R 1000#[default]'* ]]
}

@test "provider - without glab the GitLab segment is empty" {
  # Arrange
  on_gitlab
  hide_tools glab

  # Act
  show

  # Assert
  [[ "${output}" == 'main#[default]' ]]
}

@test "provider - a pipeline that passed shows CI pass" {
  # Arrange
  on_gitlab
  stand_in glab "case \"\$1\" in ci) printf \"Pipeline success\\n\" ;; *) ;; esac"
  option web_zero 0

  # Act
  show

  # Assert
  [[ "${output}" == 'main#[default] #[fg=green]CI pass#[default]' ]]
}

@test "provider - a call that outlasts the limit is stopped, and the last counts stay" {
  # Arrange
  on_github
  stand_in gh "printf \"%s\\n\" \"\$*\" >>\"\${GH_CALLS}\"
exec sleep 30"
  local key
  key="$(key_of "${REPO}")"
  option "web_${key}" ' PR 9'
  option "web_${key}_ts" 1
  local provider_limit=1

  # Act
  REVAMPED_TEST_PROVIDER_LIMIT="${provider_limit}" show

  # Assert
  [[ "${output}" == 'main#[default] PR 9' ]]
  run wc -l <"${GH_CALLS}"
  [[ "${output// /}" == 1 ]]
  actual="$(held "web_${key}")"
  [[ "${actual}" == ' PR 9' ]]
}

@test "provider - a limit that is not a number means ten seconds" {
  # Arrange
  on_github
  gh_answers pass
  local provider_limit=soon

  # Act
  REVAMPED_TEST_PROVIDER_LIMIT="${provider_limit}" show

  # Assert
  [[ "${output}" == *'#[fg=cyan]PR 3#[default]'* ]]
}

@test "provider - fresh counts are not read again, and counts under way are not started twice" {
  # Arrange
  on_github
  gh_answers pass
  local key
  key=$(key_of "${REPO}")
  option "web_${key}" ' PR 9'
  local now
  now="$(date +%s)"
  option "web_${key}_ts" "${now}"
  show
  [[ "${output}" == 'main#[default] PR 9' ]]
  option "web_${key}_ts" 1
  option "web_${key}_lock" 1
  option "web_${key}_lock_ts" "${now}"

  # Act
  show

  # Assert
  [[ "${output}" == 'main#[default] PR 9' ]]
  [[ ! -s "${GH_CALLS}" ]]
}

@test "provider - counts are cached by the status line and shown by the next read" {
  # Arrange
  on_github
  gh_answers pass
  option interval 1
  tool status "${REPO}"
  wait_for cache_filled "${REPO}"
  local key
  key="$(key_of "${REPO}")"
  option "${key}_ts" 1
  tool status "${REPO}"
  wait_for held_filled "web_${key}"
  option "${key}_ts" 1

  # Act
  tool status "${REPO}"
  wait_for held_filled "${key}_ts"
  sleep 0.3
  tool status "${REPO}"

  # Assert
  [[ "${output}" == 'main#[default] #[fg=cyan]PR 3#[default]'* ]]
}
