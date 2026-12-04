#!/usr/bin/env bats

# shellcheck source=test/git_helpers.bash
source "${BATS_TEST_DIRNAME:-.}/git_helpers.bash"

setup() {
  git_setup
}

teardown() {
  git_teardown
}

@test "git - a status header is split into branch, upstream, ahead and behind" {
  # Arrange
  local script="for header in \"## main...origin/main [ahead 2, behind 13]\" \"## main...origin/main [behind 3]\" \"## No commits yet on dev\" \"## Initial commit on feat/x\" \"## HEAD (no branch)\" \"nonsense\" \"## main...origin/main [gone]\"; do git_revamped_parse_header \"\${header}\"; printf \"[%s|%s|%s|%s]\" \"\${GIT_REVAMPED_V_branch}\" \"\${GIT_REVAMPED_V_upstream}\" \"\${GIT_REVAMPED_V_ahead}\" \"\${GIT_REVAMPED_V_behind}\"; done"

  # Act
  lib_run git "${script}"

  # Assert
  [[ "${output}" == "[main|origin/main|2|13][main|origin/main|0|3][dev||0|0][feat/x||0|0][HEAD||0|0][||0|0][main|origin/main|0|0]" ]]
}

@test "git - the porcelain lines are counted as modified, untracked, staged and in conflict" {
  # Arrange
  local script="GIT_REVAMPED_V_status=\"## main
 M a
M  b
A  c
R  d -> e
?? f
?? g
UU h
DD i
AA j
AU k
 D l\"; git_revamped_count_status; printf \"%s %s %s %s\" \"\${GIT_REVAMPED_V_modified}\" \"\${GIT_REVAMPED_V_untracked}\" \"\${GIT_REVAMPED_V_staged}\" \"\${GIT_REVAMPED_V_conflict}\""

  # Act
  lib_run git "${script}"

  # Assert
  [[ "${output}" == "9 2 3 4" ]]
}

@test "git - a numstat is counted per file, a binary file adds no lines, and nothing is zero" {
  # Arrange
  local script="git_revamped_diffstat \"\$(printf \"3\\t1\\ta\\n-\\t-\\tb\\n10\\t0\\tc\")\"; printf \"[%s %s %s]\" \"\${GIT_REVAMPED_V_changed}\" \"\${GIT_REVAMPED_V_insertions}\" \"\${GIT_REVAMPED_V_deletions}\"; git_revamped_diffstat \"\"; printf \"[%s %s %s]\" \"\${GIT_REVAMPED_V_changed}\" \"\${GIT_REVAMPED_V_insertions}\" \"\${GIT_REVAMPED_V_deletions}\""

  # Act
  lib_run git "${script}"

  # Assert
  [[ "${output}" == "[3 13 1][0 0 0]" ]]
}

@test "git - an operation in progress is read from the git folder, with its step" {
  # Arrange
  local dir="${BATS_TEST_TMPDIR}/gitdir"
  mkdir -p "${dir}/a/rebase-merge" "${dir}/b/rebase-merge" "${dir}/c/rebase-apply" "${dir}/d/rebase-apply" "${dir}/e" "${dir}/f" "${dir}/g" "${dir}/h" "${dir}/i"
  printf '2\n' >"${dir}/a/rebase-merge/msgnum"
  printf '5\n' >"${dir}/a/rebase-merge/end"
  printf '1\n' >"${dir}/b/rebase-merge/msgnum"
  printf '3\n' >"${dir}/c/rebase-apply/next"
  printf '4\n' >"${dir}/c/rebase-apply/last"
  : >"${dir}/c/rebase-apply/applying"
  printf '7\n' >"${dir}/d/rebase-apply/next"
  printf '9\n' >"${dir}/d/rebase-apply/last"
  : >"${dir}/e/MERGE_HEAD"
  : >"${dir}/f/CHERRY_PICK_HEAD"
  : >"${dir}/g/REVERT_HEAD"
  : >"${dir}/h/BISECT_LOG"
  local script='for name in a b c d e f g h i; do git_revamped_special "'"${dir}""/\${name}\"; printf \"[%s]\" \"\${GIT_REVAMPED_OUT}\"; done"

  # Act
  lib_run git "${script}"

  # Assert
  [[ "${output}" == "[rebase 2/5][rebase][am 3/4][rebase 7/9][merge][cherry-pick][revert][bisect][]" ]]
}

@test "git - a branch is cut by characters, not bytes, and a bad length means 25" {
  # Arrange
  local script="for pair in \"short 25\" \"abcdefghijklmnopqrstuvwxyz 25\" \"abcdef 3\" \"abcdef x\" \"abcdef 0\" \"ééééé 3\" \"日本語日本語 4\"; do set -- \${pair}; git_revamped_cut \"\$1\" \"\$2\"; printf \"[%s]\" \"\${GIT_REVAMPED_OUT}\"; done"

  # Act
  lib_run git "${script}"

  # Assert
  [[ "${output}" == "[short][abcdefghijklmnopqrstuvwxy...][abc...][abcdef][...][ééé...][日本語日...]" ]]
}

@test "git - cutting a branch leaves the locale of the caller as it was" {
  # Arrange
  local script="LC_ALL=POSIX; git_revamped_cut abcdef 3; printf \"%s %s\" \"\${GIT_REVAMPED_OUT}\" \"\${LC_ALL}\"; unset LC_ALL; git_revamped_cut abcdef 3; printf \" %s [%s]\" \"\${GIT_REVAMPED_OUT}\" \"\${LC_ALL-unset}\""

  # Act
  lib_run git "${script}"

  # Assert
  [[ "${output}" == "abc... POSIX abc... [unset]" ]]
}

@test "git - the age of a commit is shown in minutes, hours or days, and junk is nothing" {
  # Arrange
  local script="for pair in \"1000 400\" \"10000 400\" \"1000000 400\" \"100 900\" \"x 1\" \"1 x\"; do set -- \${pair}; git_revamped_relative \"\$1\" \"\$2\"; printf \"[%s]\" \"\${GIT_REVAMPED_OUT}\"; done"

  # Act
  lib_run git "${script}"

  # Assert
  [[ "${output}" == "[10m][2h][11d][0m][][]" ]]
}

@test "git - a tmux version is read out of its banner and compared part by part" {
  # Arrange
  local script="for banner in \"tmux 3.6a\" \"tmux next-3.7\" \"nonsense\"; do printf \"[%s]\" \"\$(git_revamped_parse_version \"\${banner}\")\"; done; for pair in \"3.6 3.2\" \"3.2 3.2\" \"3.1 3.2\" \"4.0 3.2\" \"2.9 3.2\" \" 3.2\" \"x 3.2\"; do if git_revamped_version_ge \${pair}; then printf y; else printf n; fi; done"

  # Act
  lib_run git "${script}"

  # Assert
  [[ "${output}" == "[3.6][3.7][]yynynnn" ]]
}

@test "git - a remote url gives its host, its owner and its provider" {
  # Arrange
  local script="for url in https://github.com/tmux-revamped/tmux-git-revamped.git git@gitlab.com:gitlab-org/cli.git ssh://git@github-work/tmux-revamped/tmux-git-revamped.git; do git_revamped_host_of \"\${url}\"; printf \"[%s \" \"\${GIT_REVAMPED_OUT}\"; git_revamped_owner_of \"\${url}\"; git_revamped_provider_of \"\${url}\"; printf \"%s %s]\" \"\${GIT_REVAMPED_OUT}\" \"\${GIT_REVAMPED_V_provider}\"; done"

  # Act
  lib_run git "${script}"

  # Assert
  [[ "${output}" == "[github.com tmux-revamped github][gitlab.com gitlab-org gitlab][github-work tmux-revamped ]" ]]
}

@test "git - an owner finds its account in the owner=account pairs" {
  # Arrange
  local script="map=\"octocat=work  org=home acme\"; for owner in org octocat nobody; do git_revamped_account_of \"\${owner}\" \"\${map}\"; printf \"[%s]\" \"\${GIT_REVAMPED_OUT}\"; done; git_revamped_account_of org \"\"; printf \"[%s]\" \"\${GIT_REVAMPED_OUT}\""

  # Act
  lib_run git "${script}"

  # Assert
  [[ "${output}" == "[home][work][][]" ]]
}

@test "git - the checks of gh and glab are folded into one status" {
  # Arrange
  local script="for text in \"pass
fail
pending\" \"pass
pending\" \"pass
skipping\" \"\" \"  \"; do git_revamped_ci_buckets \"\${text}\"; printf \"[%s]\" \"\${GIT_REVAMPED_OUT}\"; done; for text in \"Pipeline FAILED\" \"pipeline canceled\" \"Cancelled\" \"running\" \"Pending\" \"created\" \"preparing\" \"SUCCESS\" \"passed\" \"skipped\" \"\"; do git_revamped_ci_glab \"\${text}\"; printf \"[%s]\" \"\${GIT_REVAMPED_OUT}\"; done"

  # Act
  lib_run git "${script}"

  # Assert
  [[ "${output}" == "[fail][pending][pass][][][fail][fail][fail][pending][pending][pending][pending][pass][pass][][]" ]]
}

@test "git - every kind renders its count in both icon sets, and a flag shows its icon alone" {
  # Arrange
  local script="for set in ascii nerd; do GIT_REVAMPED_S_icons=\"\${set}\"; for kind in changed insertions deletions untracked staged conflict state stash ahead behind commit pr review issue bug upstream noupstream divergence worktree submodule clean; do git_revamped_count \"\${kind}\" 3; printf \"%s\\n\" \"\${GIT_REVAMPED_SEG}\"; done; git_revamped_flag clean; printf \"%s\\n\" \"\${GIT_REVAMPED_SEG}\"; done"

  # Act
  lib_run git "${script}"

  # Assert
  [[ "${lines[0]}" == '#[fg=yellow]~ 3#[default]' ]]
  [[ "${lines[3]}" == '#[fg=blue]? 3#[default]' ]]
  [[ "${lines[6]}" == '#[fg=yellow]3#[default]' ]]
  [[ "${lines[14]}" == '#[fg=red]B 3#[default]' ]]
  [[ "${lines[17]}" == '#[fg=magenta]~> 3#[default]' ]]
  [[ "${lines[20]}" == '#[fg=green]ok 3#[default]' ]]
  [[ "${lines[21]}" == '#[fg=green]ok#[default]' ]]
  [[ "${lines[22]}" == $'#[fg=yellow]\357\221\231 3#[default]' ]]
  [[ "${lines[25]}" == $'#[fg=blue]\363\261\200\266 3#[default]' ]]
  [[ "${lines[43]}" == $'#[fg=green]\363\260\204\254#[default]' ]]
}

@test "git - an icon set to off is left out, a flag without an icon is left out, and a colour keeps its place" {
  # Arrange
  local script="GIT_REVAMPED_S_changed_icon=off GIT_REVAMPED_S_changed_color=\"#[fg=red]\" GIT_REVAMPED_S_reset=off GIT_REVAMPED_S_clean_icon=off GIT_REVAMPED_S_worktree_icon=\">>\"; git_revamped_count changed 4; printf \"[%s]\" \"\${GIT_REVAMPED_SEG}\"; git_revamped_flag clean; printf \"[%s]\" \"\${GIT_REVAMPED_SEG}\"; git_revamped_flag worktree; printf \"[%s]\" \"\${GIT_REVAMPED_SEG}\""

  # Act
  lib_run git "${script}"

  # Assert
  [[ "${output}" == "[#[fg=red]4][][#[fg=cyan]>>]" ]]
}

@test "git - a kind that does not exist has no colour and no icon in either set" {
  # Arrange
  local script="GIT_REVAMPED_COLOR=x GIT_REVAMPED_ICON=x GIT_REVAMPED_GLYPH=x; git_revamped_style nowhere; printf \"[%s][%s]\" \"\${GIT_REVAMPED_COLOR}\" \"\${GIT_REVAMPED_ICON}\"; git_revamped_glyph nowhere; printf \"[%s]\" \"\${GIT_REVAMPED_GLYPH}\"; GIT_REVAMPED_ICON=x; git_revamped_ascii nowhere; printf \"[%s]\" \"\${GIT_REVAMPED_ICON}\""

  # Act
  lib_run git "${script}"

  # Assert
  [[ "${status}" -eq 0 ]]
  [[ "${output}" == "[][][][]" ]]
}

@test "git - text that is no status header gives no branch and no counts" {
  # Arrange
  local script="git_revamped_parse_header \" M file\"; printf \"[%s][%s][%s][%s]\" \"\${GIT_REVAMPED_V_branch}\" \"\${GIT_REVAMPED_V_upstream}\" \"\${GIT_REVAMPED_V_ahead}\" \"\${GIT_REVAMPED_V_behind}\""

  # Act
  lib_run git "${script}"

  # Assert
  [[ "${status}" -eq 0 ]]
  [[ "${output}" == "[][][0][0]" ]]
}

@test "git - the branch takes its own colour and icon, and off drops the icon" {
  # Arrange
  local script="git_revamped_branch_segment main; printf \"[%s]\" \"\${GIT_REVAMPED_SEG}\"; GIT_REVAMPED_S_branch_color=\"#[bold]\" GIT_REVAMPED_S_branch_icon=\"B\"; git_revamped_branch_segment main; printf \"[%s]\" \"\${GIT_REVAMPED_SEG}\"; GIT_REVAMPED_S_branch_icon=off; git_revamped_branch_segment main; printf \"[%s]\" \"\${GIT_REVAMPED_SEG}\""

  # Act
  lib_run git "${script}"

  # Assert
  [[ "${output}" == "[main#[default]][#[bold]B main#[default]][#[bold]main#[default]]" ]]
}

@test "git - the CI status renders its icon and word in both sets, and off removes either" {
  # Arrange
  local script="for set in ascii nerd; do GIT_REVAMPED_S_icons=\"\${set}\"; for phase in pass fail pending; do git_revamped_ci_render \"\${phase}\"; printf \"%s\\n\" \"\${GIT_REVAMPED_SEG}\"; done; done; GIT_REVAMPED_S_icons=ascii GIT_REVAMPED_S_ci_pass_label=off; git_revamped_ci_render pass; printf \"[%s]\" \"\${GIT_REVAMPED_SEG}\"; GIT_REVAMPED_S_ci_pass_icon=off GIT_REVAMPED_S_ci_pass_label=pass; git_revamped_ci_render pass; printf \"[%s]\" \"\${GIT_REVAMPED_SEG}\"; GIT_REVAMPED_S_ci_pass_label=off; git_revamped_ci_render pass; printf \"[%s]\" \"\${GIT_REVAMPED_SEG}\""

  # Act
  lib_run git "${script}"

  # Assert
  [[ "${lines[0]}" == '#[fg=green]CI pass#[default]' ]]
  [[ "${lines[1]}" == '#[fg=red]CI fail#[default]' ]]
  [[ "${lines[2]}" == '#[fg=yellow]CI pending#[default]' ]]
  [[ "${lines[3]}" == $'#[fg=green]\363\260\227\240 pass#[default]' ]]
  [[ "${lines[4]}" == $'#[fg=red]\363\260\205\231 fail#[default]' ]]
  [[ "${lines[5]}" == $'#[fg=yellow]\363\260\205\220 pending#[default]' ]]
  [[ "${lines[6]}" == '[#[fg=green]CI#[default]][#[fg=green]pass#[default]][]' ]]
}

@test "git - a name from outside has its hash doubled, and a path becomes a hash-free shell word" {
  # Arrange
  local script="git_revamped_replace \"fix/#(cmd)#\"; printf \"[%s]\" \"\${GIT_REVAMPED_DOUBLED}\"; git_revamped_literal \"it""'""s #1\"; printf \"[%s]\" \"\${GIT_REVAMPED_OUT}\"; git_revamped_job_quote \"50% #s\"; printf \"[%s]\" \"\${GIT_REVAMPED_OUT}\""

  # Act
  lib_run git "${script}"

  # Assert
  [[ "${output}" == "[fix/##(cmd)##]['it'\\''s '\"\$(printf '%b' '\\0043')\"'1']['50%% ##s']" ]]
}

@test "git - a menu command is a run-shell string whose quotes, dollars and backslashes survive tmux" {
  # Arrange
  local script="git_revamped_menu_command \"/tmp/a b\" \"a\\\"b\\\$c\\\\d\"; printf \"%s\" \"\${GIT_REVAMPED_OUT}\""

  # Act
  lib_run git "${script}"

  # Assert
  [[ "${output}" == 'run-shell "'*"git-revamped' checkout '/tmp/a b' 'a\\\"b\\\$c\\\\d'\"" ]]
}

@test "git - a before and after text wraps a status only when there is one" {
  # Arrange
  local script="GIT_REVAMPED_S_before=\"<\" GIT_REVAMPED_S_after=\">\"; GIT_REVAMPED_OUT=\"x\"; git_revamped_wrap; printf \"[%s]\" \"\${GIT_REVAMPED_OUT}\"; GIT_REVAMPED_OUT=\"\"; git_revamped_wrap; printf \"[%s]\" \"\${GIT_REVAMPED_OUT}\""

  # Act
  lib_run git "${script}"

  # Assert
  [[ "${output}" == "[<x>][]" ]]
}

@test "git - the cache key of a folder is its checksum, and a stale or locked entry is told apart" {
  # Arrange
  local sum
  sum=$(printf '%s' /some/dir | cksum)
  sum="${sum% *}_${sum#* }"
  local script="git_revamped_key_of \"/some/dir\"; printf \"%s \" \"\${GIT_REVAMPED_KEY}\"; GIT_REVAMPED_NOW=100; for pair in \"\" \"x\" \"95\" \"80\"; do if git_revamped_stale \"\${pair}\" 10; then printf s; else printf f; fi; done; for pair in \"1 90\" \"0 90\" \"1 x\" \"1 70\"; do if git_revamped_locked \${pair}; then printf L; else printf u; fi; done"

  # Act
  lib_run git "${script}"

  # Assert
  [[ "${output}" == "status_${sum} ssfsLuuu" ]]
}

@test "git - no internal variable takes the name of a setting's environment variable" {
  # Arrange
  make_repo
  local script
  script=$(
    cat <<'SH'
for name in ${GIT_REVAMPED_NAMES}; do
  upper=$(printf '%s' "${name}" | tr '[:lower:]' '[:upper:]')
  export "GIT_REVAMPED_${upper}=1"
done
git_revamped_show_status "$(cat "${BATS_TEST_TMPDIR}/repo")" >/dev/null
env | awk -F= -v names="${GIT_REVAMPED_NAMES}" '
BEGIN { n = split(names, list, " "); for (i = 1; i <= n; i++) want["GIT_REVAMPED_" toupper(list[i])] = 1 }
($1 in want) && $2 != "1" { print $1 }'
SH
  )
  printf '%s' "${REPO}" >"${BATS_TEST_TMPDIR}/repo"

  # Act
  lib_run git "${script}"

  # Assert
  [[ "${status}" -eq 0 ]]
  [[ "${output}" == "" ]]
}
