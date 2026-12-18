#!/usr/bin/env bats

# shellcheck source=test/git_helpers.bash
source "${BATS_TEST_DIRNAME:-.}/git_helpers.bash"

bats_require_minimum_version 1.5.0

setup() {
  git_setup
}

teardown() {
  git_teardown
}

conflicted() {
  commit_file f "chore: base" base
  git -C "${REPO}" checkout -q -b side
  commit_file f "chore: side" side
  git -C "${REPO}" checkout -q main
  commit_file f "chore: mainline" mainline
  git -C "${REPO}" merge side >/dev/null 2>&1 || :
}

@test "status - a clean tree shows the branch alone, and the clean flag when asked" {
  # Arrange
  make_repo
  show
  [[ "${status}" -eq 0 ]]
  [[ "${output}" == 'main#[default]' ]]
  option clean 1

  # Act
  show

  # Assert
  [[ "${output}" == 'main#[default] #[fg=green]ok#[default]' ]]
}

@test "status - an edited file shows the files, the lines added and the lines removed" {
  # Arrange
  make_repo
  commit_file a.txt "chore: add a" old
  commit_file b.txt "chore: add b" old
  printf 'new\nmore\n' >"${REPO}/a.txt"
  printf 'new\n' >"${REPO}/b.txt"

  # Act
  show

  # Assert
  [[ "${output}" == 'main#[default] #[fg=yellow]~ 2#[default] #[fg=green]+ 3#[default] #[fg=red]- 2#[default]' ]]
}

@test "status - a staged change shows no edited files, and the staged count only when asked" {
  # Arrange
  make_repo
  commit_file a.txt "chore: add a" old
  printf 'new\n' >"${REPO}/a.txt"
  git -C "${REPO}" add a.txt
  show
  [[ "${output}" == 'main#[default]' ]]
  option staged 1

  # Act
  show

  # Assert
  [[ "${output}" == 'main#[default] #[fg=green]S 1#[default]' ]]
}

@test "status - untracked files are counted, and 0 hides them" {
  # Arrange
  make_repo
  : >"${REPO}/one"
  : >"${REPO}/two"
  show
  [[ "${output}" == 'main#[default] #[fg=blue]? 2#[default]' ]]
  option untracked 0

  # Act
  show

  # Assert
  [[ "${output}" == 'main#[default]' ]]
}

@test "status - a merge in conflict shows the operation and the files, and 0 hides the files" {
  # Arrange
  make_repo
  conflicted
  show
  [[ "${output}" == *'#[fg=red]! 1#[default]'* ]]
  [[ "${output}" == *'#[fg=yellow]merge#[default]'* ]]
  option conflict 0
  option state 0

  # Act
  show

  # Assert
  [[ "${output}" != *'! 1'* ]]
  [[ "${output}" != *merge* ]]
}

@test "status - commits ahead and behind and the upstream show when asked" {
  # Arrange
  make_repo
  make_remote
  commit_file local.txt "chore: local work"
  remote_commit
  git -C "${REPO}" fetch -q
  show
  [[ "${output}" == 'main#[default]' ]]
  option ahead_behind 1
  option upstream 1

  # Act
  show

  # Assert
  [[ "${output}" == 'main#[default] #[fg=cyan]-> origin/main#[default] #[fg=green]^ 1#[default] #[fg=yellow]v 1#[default]' ]]
}

@test "status - a branch with no upstream says local" {
  # Arrange
  make_repo
  option upstream 1

  # Act
  show

  # Assert
  [[ "${output}" == 'main#[default] #[fg=yellow]! local#[default]' ]]
}

@test "status - a detached HEAD shows the short hash, and the nearest tag after it" {
  # Arrange
  make_repo
  local sha
  sha=$(git -C "${REPO}" rev-parse --short HEAD)
  git -C "${REPO}" checkout -q --detach
  option upstream 1
  show
  [[ "${output}" == "${sha}#[default]" ]]
  git -C "${REPO}" tag v1.2.3

  # Act
  show

  # Assert
  [[ "${output}" == "${sha} v1.2.3#[default]" ]]
}

@test "status - a folder whose name holds a space, a hash and a percent sign is read like any other" {
  # Arrange
  make_repo 'dir #1 100% done'
  : >"${REPO}/new"

  # Act
  show

  # Assert
  [[ "${output}" == 'main#[default] #[fg=blue]? 1#[default]' ]]
}

@test "status - outside a repository the status and the branch are empty, and show refuses" {
  # Arrange
  mkdir -p "${WORK}/plain"
  tool status "${WORK}/plain"
  [[ "${status}" -eq 0 ]]
  [[ "${output}" == "" ]]
  tool branch "${WORK}/plain"
  [[ "${status}" -eq 0 ]]
  [[ "${output}" == "" ]]

  # Act
  tool show "${WORK}/plain"

  # Assert
  [[ "${status}" -eq 1 ]]
  [[ "${output}" == "git-revamped: ${WORK}/plain is not a git repository" ]]
}

@test "status - stashes, a linked worktree, the distance from a base branch and a dirty submodule show when asked" {
  # Arrange
  isolate_git_from_shell_options
  make_repo
  commit_file a.txt "chore: add a" old
  printf 'new\n' >"${REPO}/a.txt"
  git -C "${REPO}" stash -q
  git -C "${REPO}" branch base
  commit_file b.txt "chore: add b"
  git -C "${REPO}" worktree add -q "${WORK}/linked" -b linked
  local library="${WORK}/library"
  git init -q "${library}"
  git -C "${library}" commit -q --allow-empty -m "chore: library"
  git -C "${REPO}" submodule add -q "${library}" lib >/dev/null 2>&1
  git -C "${REPO}" commit -q -m "chore: add the library"
  git -C "${REPO}/lib" commit -q --allow-empty -m "chore: library moves"
  option stash 1
  option base_branch base
  option submodule 1

  # Act
  show

  # Assert
  [[ "${output}" == *'#[fg=magenta]$ 1#[default]'* ]]
  [[ "${output}" == *'#[fg=magenta]~> 2#[default]'* ]]
  [[ "${output}" == *'#[fg=yellow]sub 1#[default]'* ]]
  option worktree 1
  tool show "${WORK}/linked"
  [[ "${output}" == 'linked#[default]'*'#[fg=cyan]wt#[default]'* ]]
}

@test "status - a worktree flag stays off for the main folder, and the age of the last commit shows in minutes" {
  # Arrange
  make_repo
  local now
  now="$(date +%s)"
  local past=$(($(date +%s) - 600))
  GIT_COMMITTER_DATE="${past} +0000" GIT_AUTHOR_DATE="${past} +0000" git -C "${REPO}" commit -q --allow-empty -m "chore: old"
  option worktree 1
  option last_commit 1

  # Act
  show

  # Assert
  [[ "${output}" == 'main#[default] #[fg=blue]@ 10m#[default]' ]]
}

@test "status - a commit made days ago shows its age in days" {
  # Arrange
  make_repo
  local now
  now="$(date +%s)"
  local past=$(($(date +%s) - 864000))
  GIT_COMMITTER_DATE="${past} +0000" GIT_AUTHOR_DATE="${past} +0000" git -C "${REPO}" commit -q --allow-empty -m "chore: old"
  option last_commit 1

  # Act
  show

  # Assert
  [[ "${output}" == 'main#[default] #[fg=blue]@ 10d#[default]' ]]
}

@test "status - a repository with no commit shows its branch and no age" {
  # Arrange
  local fresh="${WORK}/fresh"
  mkdir -p "${fresh}"
  git -C "${fresh}" init -q
  option last_commit 1
  show "${fresh}"
  [[ "${output}" == 'main#[default]' ]]

  # Act
  tool branch "${fresh}"

  # Assert
  [[ "${output}" == "" ]]
}

@test "status - a long branch is cut with three dots, and a hash in its name is doubled" {
  # Arrange
  make_repo
  git -C "${REPO}" checkout -q -b 'fix/#(cmd)-with-a-very-long-name'
  option max_branch 12
  show
  [[ "${output}" == 'fix/##(cmd)-w...#[default]' ]]
  tool branch "${REPO}"
  [[ "${output}" == 'fix/##(cmd)-w...#[default]' ]]
  option max_branch 40

  # Act
  tool branch "${REPO}"

  # Assert
  [[ "${output}" == 'fix/##(cmd)-with-a-very-long-name#[default]' ]]
}

@test "status - the branch command prints the name of a detached HEAD" {
  # Arrange
  make_repo
  git -C "${REPO}" checkout -q --detach

  # Act
  tool branch "${REPO}"

  # Assert
  [[ "${output}" == 'HEAD#[default]' ]]
}

@test "status - the medium form keeps the branch, the change counts and ahead and behind, and drops the provider segments" {
  # Arrange
  make_repo
  make_remote
  commit_file a.txt "chore: add a" old
  printf 'new\n' >"${REPO}/a.txt"
  : >"${REPO}/one"
  option ahead_behind 1
  option web 1
  local key now
  key=$(key_of "${REPO}")
  now=$(date +%s)
  option "web_${key}" ' #[fg=cyan]PR 3#[default]'
  option "web_${key}_ts" "${now}"
  tool refresh "${REPO}"

  # Act
  tool status medium "${REPO}"

  # Assert
  [[ "${output}" == 'main#[default] #[fg=yellow]~ 1#[default] #[fg=green]+ 1#[default] #[fg=red]- 1#[default] #[fg=blue]? 1#[default] #[fg=green]^ 1#[default]' ]]
}

@test "status - the full form of the same cache keeps the provider segments" {
  # Arrange
  make_repo
  make_remote
  commit_file a.txt "chore: add a" old
  printf 'new\n' >"${REPO}/a.txt"
  : >"${REPO}/one"
  option ahead_behind 1
  option web 1
  local key now
  key=$(key_of "${REPO}")
  now=$(date +%s)
  option "web_${key}" ' #[fg=cyan]PR 3#[default]'
  option "web_${key}_ts" "${now}"
  tool refresh "${REPO}"

  # Act
  tool status "${REPO}"

  # Assert
  [[ "${output}" == *'PR 3'* ]]
}

@test "status - the compact form cuts the branch to 16 characters and adds one mark when the tree has any change" {
  # Arrange
  make_repo
  git -C "${REPO}" checkout -q -b feature-walk-long-name
  : >"${REPO}/one"
  tool refresh "${REPO}"

  # Act
  tool status compact "${REPO}"

  # Assert
  [[ "${output}" == 'feature-walk-lon*#[default]' ]]
}

@test "status - the compact form of a clean tree is the branch alone, with no mark" {
  # Arrange
  make_repo
  tool refresh "${REPO}"

  # Act
  tool status compact "${REPO}"

  # Assert
  [[ "${output}" == 'main#[default]' ]]
}

@test "status - the compact form is cut before a hash in the branch name is doubled" {
  # Arrange
  make_repo
  git -C "${REPO}" checkout -q -b 'a#bcdefghijklmnopqrstuvwxyz'
  tool refresh "${REPO}"

  # Act
  tool status compact "${REPO}"

  # Assert
  [[ "${output}" == 'a##bcdefghijklmno#[default]' ]]
}

@test "status - the compact form never exceeds the longest branch the settings allow" {
  # Arrange
  make_repo
  git -C "${REPO}" checkout -q -b feature-walk-long-name
  option max_branch 8
  tool refresh "${REPO}"

  # Act
  tool status compact "${REPO}"

  # Assert
  [[ "${output}" == 'feature-#[default]' ]]
}

@test "status - the branch command prints the whole branch in its medium form and the cut branch in its compact form" {
  # Arrange
  make_repo
  git -C "${REPO}" checkout -q -b feature-walk-long-name
  : >"${REPO}/one"
  tool branch medium "${REPO}"
  [[ "${output}" == 'feature-walk-long-name#[default]' ]]

  # Act
  tool branch compact "${REPO}"

  # Assert
  [[ "${output}" == 'feature-walk-lon#[default]' ]]
}

@test "status - a form the status command does not know prints the full form" {
  # Arrange
  make_repo
  : >"${REPO}/one"
  tool refresh "${REPO}"

  # Act
  tool status wide "${REPO}"

  # Assert
  [[ "${output}" == 'main#[default] #[fg=blue]? 1#[default]' ]]
}

@test "status - a form given with no folder reads the current folder" {
  # Arrange
  make_repo
  : >"${REPO}/one"
  cd "${REPO}"
  tool refresh "${REPO}"

  # Act
  tool status compact

  # Assert
  [[ "${output}" == 'main*#[default]' ]]
}

@test "status - the nerd icons, the colours, the icons, the reset, and the text before and after come from the options" {
  # Arrange
  make_repo
  : >"${REPO}/one"
  option icons nerd
  option untracked_color '#[fg=#89b4fa]'
  option before '<'
  option after '>'
  option reset '#[fg=white]'
  option branch_icon 'B'
  show
  [[ "${output}" == $'<B main#[fg=white] #[fg=#89b4fa]\363\261\200\266 1#[fg=white]>' ]]
  option untracked_icon off

  # Act
  show

  # Assert
  [[ "${output}" == '<B main#[fg=white] #[fg=#89b4fa]1#[fg=white]>' ]]
}

@test "status - the reset set to off closes nothing, and an option set to nothing means its default" {
  # Arrange
  make_repo
  : >"${REPO}/one"
  option reset off
  option untracked_color ''
  option untracked_icon ''

  # Act
  show

  # Assert
  [[ "${output}" == 'main #[fg=blue]? 1' ]]
}

@test "status - an option on the command line beats the environment, and the environment beats tmux" {
  # Arrange
  make_repo
  : >"${REPO}/one"
  option icons ascii
  local git_revamped_untracked_icon=u
  GIT_REVAMPED_UNTRACKED_ICON="${git_revamped_untracked_icon}" tool show "${REPO}"
  [[ "${output}" == 'main#[default] #[fg=blue]u 1#[default]' ]]

  # Act
  GIT_REVAMPED_UNTRACKED_ICON="${git_revamped_untracked_icon}" tool --untracked-icon=c show "${REPO}"

  # Assert
  [[ "${output}" == 'main#[default] #[fg=blue]c 1#[default]' ]]
}

@test "status - a bad interval or an unknown value in tmux means the default, and doctor names it" {
  # Arrange
  make_repo
  option interval soon
  option render sideways
  option icons fancy

  # Act
  show

  # Assert
  [[ "${output}" == 'main#[default]' ]]
  tool doctor "${REPO}"
  [[ "${output}" =~ settings\ +warn\ +unknown\ values:\ render=sideways\ interval=soon\ icons=fancy ]]
}

@test "status - the first call prints nothing and caches in the background, and the next call prints the cache" {
  # Arrange
  make_repo
  : >"${REPO}/one"
  tool status "${REPO}"
  [[ "${output}" == "" ]]
  wait_for cache_filled "${REPO}"

  # Act
  tool status "${REPO}"

  # Assert
  [[ "${output}" == 'main#[default] #[fg=blue]? 1#[default]' ]]
  local key
  key="$(key_of "${REPO}")"
  actual="$(held "${key}_lock")"
  [[ "${actual}" == 0 ]]
}

@test "status - a fresh cache is printed as it is, and an old one starts a refresh that replaces it" {
  # Arrange
  make_repo
  local key
  key=$(key_of "${REPO}")
  option "${key}" 'cached text'
  local now
  now="$(date +%s)"
  option "${key}_ts" "${now}"
  tool status "${REPO}"
  [[ "${output}" == 'cached text' ]]
  option "${key}_ts" "$((now - 100))"

  # Act
  tool status "${REPO}"

  # Assert
  [[ "${output}" == 'cached text' ]]
  wait_for cache_is "${REPO}" 'main#[default]'
}

@test "status - a refresh that is under way is not started twice" {
  # Arrange
  make_repo
  local key
  key=$(key_of "${REPO}")
  option "${key}" 'cached text'
  local now
  now="$(date +%s)"
  option "${key}_ts" "$((now - 100))"
  option "${key}_lock" 1
  option "${key}_lock_ts" "${now}"

  # Act
  tool status "${REPO}"
  sleep 0.5

  # Assert
  [[ "${output}" == 'cached text' ]]
  actual="$(cached "${REPO}")"
  [[ "${actual}" == 'cached text' ]]
}

@test "status - refresh reads the folder now and caches it, and says nothing outside a repository" {
  # Arrange
  make_repo
  mkdir -p "${WORK}/plain"
  tool refresh "${WORK}/plain"
  [[ "${status}" -eq 0 ]]
  [[ "${output}" == "" ]]

  # Act
  tool refresh "${REPO}"

  # Assert
  [[ "${output}" == "Refreshed. The status of ${REPO} is cached." ]]
  actual="$(cached "${REPO}")"
  [[ "${actual}" == 'main#[default]' ]]
}

@test "status - a folder given by nothing is the current one" {
  # Arrange
  make_repo
  cd "${REPO}"

  # Act
  tool show

  # Assert
  [[ "${output}" == 'main#[default]' ]]
}

@test "status - autofetch fetches in the background once per interval and records the time" {
  # Arrange
  make_repo
  make_remote
  remote_commit
  option autofetch 1
  option ahead_behind 1
  show
  [[ "${output}" == 'main#[default]' ]]
  local key
  key="$(key_of "${REPO}")"
  wait_for held_filled "fetch_${key}"

  # Act
  wait_for behind_count_is "${REPO}" 1
  option "${key}_ts" 1
  show

  # Assert
  [[ "${output}" == 'main#[default] #[fg=yellow]v 1#[default]' ]]
}

@test "status - a second read inside the fetch interval does not fetch again" {
  # Arrange
  make_repo
  make_remote
  option autofetch 1
  local key
  key="$(key_of "${REPO}")"
  local now
  now="$(date +%s)"
  option "fetch_${key}" "${now}"
  remote_commit

  # Act
  show
  sleep 0.5

  # Assert
  actual="$(git -C "${REPO}" rev-list --count HEAD..origin/main)"
  [[ "${actual}" == 0 ]]
}

@test "status - the age of a commit reads the same under a locale with a decimal comma" {
  # Arrange
  make_repo
  local now
  now="$(date +%s)"
  local past=$(($(date +%s) - 600))
  GIT_COMMITTER_DATE="${past} +0000" GIT_AUTHOR_DATE="${past} +0000" git -C "${REPO}" commit -q --allow-empty -m "chore: old"
  option last_commit 1
  local -a shell
  read -r -a shell <<<"${REVAMPED_TEST_SHELL:-sh}"

  # Act
  run --separate-stderr env LC_ALL=pt_BR.UTF-8 "${shell[@]}" "${ROOT}/bin/git-revamped" show "${REPO}"

  # Assert
  [[ "${output}" == 'main#[default] #[fg=blue]@ 10m#[default]' ]]
}

@test "status - show prints the status even when no tmux server answers" {
  # Arrange
  make_repo
  : >"${REPO}/new"
  local dead="${WORK}/no-server"
  local -a shell
  read -r -a shell <<<"${REVAMPED_TEST_SHELL:-sh}"

  # Act
  run env TMUX="${dead},1,0" "${shell[@]}" "${ROOT}/bin/git-revamped" show "${REPO}"

  # Assert
  [[ "${status}" -eq 0 ]]
  [[ "${output}" == 'main#[default] #[fg=blue]? 1#[default]' ]]
}

@test "status - a segment of several lines is cached on one line and printed back whole" {
  # Arrange
  make_repo
  option clean 1
  option clean_icon $'all\nclean'
  tool refresh "${REPO}"

  # Act
  tool status "${REPO}"

  # Assert
  [[ "${output}" == $'main#[default] #[fg=green]all\nclean#[default]' ]]
  run tmux show-options -g
  [[ "${output}" == *'revamped-lines:main'*'all'*'nclean'* ]]
}
