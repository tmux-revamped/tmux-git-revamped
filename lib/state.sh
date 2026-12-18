#!/bin/sh

[ -n "${GIT_REVAMPED_STATE_LOADED:-}" ] && return 0
GIT_REVAMPED_STATE_LOADED=1

GIT_REVAMPED_SETTINGS='render	jobs
medium	status branch
compact	status branch
interval	5
max_branch	25
untracked	1
staged	0
conflict	1
state	1
stash	0
ahead_behind	0
autofetch	0
autofetch_interval	5
last_commit	0
upstream	0
base_branch
worktree	0
submodule	0
clean	0
web	0
web_interval	300
web_zero	1
ci	1
gh_accounts
key_menu	M-v
key_lazygit
key_browse
before
after
reset	#[default]
icons	ascii
branch_color
branch_icon
changed_color	#[fg=yellow]
changed_icon
insertions_color	#[fg=green]
insertions_icon
deletions_color	#[fg=red]
deletions_icon
untracked_color	#[fg=blue]
untracked_icon
staged_color	#[fg=green]
staged_icon
conflict_color	#[fg=red]
conflict_icon
state_color	#[fg=yellow]
state_icon
stash_color	#[fg=magenta]
stash_icon
ahead_color	#[fg=green]
ahead_icon
behind_color	#[fg=yellow]
behind_icon
commit_color	#[fg=blue]
commit_icon
pr_color	#[fg=cyan]
pr_icon
review_color	#[fg=magenta]
review_icon
issue_color	#[fg=blue]
issue_icon
bug_color	#[fg=red]
bug_icon
upstream_color	#[fg=cyan]
upstream_icon
noupstream_color	#[fg=yellow]
noupstream_icon
divergence_color	#[fg=magenta]
divergence_icon
worktree_color	#[fg=cyan]
worktree_icon
submodule_color	#[fg=yellow]
submodule_icon
clean_color	#[fg=green]
clean_icon
ci_pass_color	#[fg=green]
ci_pass_icon
ci_pass_label	pass
ci_fail_color	#[fg=red]
ci_fail_icon
ci_fail_label	fail
ci_pending_color	#[fg=yellow]
ci_pending_icon
ci_pending_label	pending'
GIT_REVAMPED_NAMES='render medium compact interval max_branch untracked staged conflict state stash ahead_behind autofetch autofetch_interval last_commit upstream base_branch worktree submodule clean web web_interval web_zero ci gh_accounts key_menu key_lazygit key_browse before after reset icons branch_color branch_icon changed_color changed_icon insertions_color insertions_icon deletions_color deletions_icon untracked_color untracked_icon staged_color staged_icon conflict_color conflict_icon state_color state_icon stash_color stash_icon ahead_color ahead_icon behind_color behind_icon commit_color commit_icon pr_color pr_icon review_color review_icon issue_color issue_icon bug_color bug_icon upstream_color upstream_icon noupstream_color noupstream_icon divergence_color divergence_icon worktree_color worktree_icon submodule_color submodule_icon clean_color clean_icon ci_pass_color ci_pass_icon ci_pass_label ci_fail_color ci_fail_icon ci_fail_label ci_pending_color ci_pending_icon ci_pending_label'
GIT_REVAMPED_CARRIED='render interval max_branch untracked staged conflict state stash ahead_behind autofetch autofetch_interval last_commit upstream base_branch worktree submodule clean web web_interval web_zero ci gh_accounts before after reset icons branch_color branch_icon changed_color changed_icon insertions_color insertions_icon deletions_color deletions_icon untracked_color untracked_icon staged_color staged_icon conflict_color conflict_icon state_color state_icon stash_color stash_icon ahead_color ahead_icon behind_color behind_icon commit_color commit_icon pr_color pr_icon review_color review_icon issue_color issue_icon bug_color bug_icon upstream_color upstream_icon noupstream_color noupstream_icon divergence_color divergence_icon worktree_color worktree_icon submodule_color submodule_icon clean_color clean_icon ci_pass_color ci_pass_icon ci_pass_label ci_fail_color ci_fail_icon ci_fail_label ci_pending_color ci_pending_icon ci_pending_label'
GIT_REVAMPED_LIVE='published cache cache_ts cache_lock cache_lock_ts webcache webcache_ts webcache_lock webcache_lock_ts fetched cache_medium cache_compact'
GIT_REVAMPED_S_render='jobs'
GIT_REVAMPED_S_medium='status branch'
GIT_REVAMPED_S_compact='status branch'
GIT_REVAMPED_S_breakpoints=''
GIT_REVAMPED_S_interval='5'
GIT_REVAMPED_S_max_branch='25'
GIT_REVAMPED_S_untracked='1'
GIT_REVAMPED_S_staged='0'
GIT_REVAMPED_S_conflict='1'
GIT_REVAMPED_S_state='1'
GIT_REVAMPED_S_stash='0'
GIT_REVAMPED_S_ahead_behind='0'
GIT_REVAMPED_S_autofetch='0'
GIT_REVAMPED_S_autofetch_interval='5'
GIT_REVAMPED_S_last_commit='0'
GIT_REVAMPED_S_upstream='0'
GIT_REVAMPED_S_base_branch=''
GIT_REVAMPED_S_worktree='0'
GIT_REVAMPED_S_submodule='0'
GIT_REVAMPED_S_clean='0'
GIT_REVAMPED_S_web='0'
GIT_REVAMPED_S_web_interval='300'
GIT_REVAMPED_S_web_zero='1'
GIT_REVAMPED_S_ci='1'
GIT_REVAMPED_S_gh_accounts=''
GIT_REVAMPED_S_key_menu='M-v'
GIT_REVAMPED_S_key_lazygit=''
GIT_REVAMPED_S_key_browse=''
GIT_REVAMPED_S_before=''
GIT_REVAMPED_S_after=''
GIT_REVAMPED_S_reset='#[default]'
GIT_REVAMPED_S_icons='ascii'
GIT_REVAMPED_S_branch_color=''
GIT_REVAMPED_S_branch_icon=''
GIT_REVAMPED_S_changed_color='#[fg=yellow]'
GIT_REVAMPED_S_changed_icon=''
GIT_REVAMPED_S_insertions_color='#[fg=green]'
GIT_REVAMPED_S_insertions_icon=''
GIT_REVAMPED_S_deletions_color='#[fg=red]'
GIT_REVAMPED_S_deletions_icon=''
GIT_REVAMPED_S_untracked_color='#[fg=blue]'
GIT_REVAMPED_S_untracked_icon=''
GIT_REVAMPED_S_staged_color='#[fg=green]'
GIT_REVAMPED_S_staged_icon=''
GIT_REVAMPED_S_conflict_color='#[fg=red]'
GIT_REVAMPED_S_conflict_icon=''
GIT_REVAMPED_S_state_color='#[fg=yellow]'
GIT_REVAMPED_S_state_icon=''
GIT_REVAMPED_S_stash_color='#[fg=magenta]'
GIT_REVAMPED_S_stash_icon=''
GIT_REVAMPED_S_ahead_color='#[fg=green]'
GIT_REVAMPED_S_ahead_icon=''
GIT_REVAMPED_S_behind_color='#[fg=yellow]'
GIT_REVAMPED_S_behind_icon=''
GIT_REVAMPED_S_commit_color='#[fg=blue]'
GIT_REVAMPED_S_commit_icon=''
GIT_REVAMPED_S_pr_color='#[fg=cyan]'
GIT_REVAMPED_S_pr_icon=''
GIT_REVAMPED_S_review_color='#[fg=magenta]'
GIT_REVAMPED_S_review_icon=''
GIT_REVAMPED_S_issue_color='#[fg=blue]'
GIT_REVAMPED_S_issue_icon=''
GIT_REVAMPED_S_bug_color='#[fg=red]'
GIT_REVAMPED_S_bug_icon=''
GIT_REVAMPED_S_upstream_color='#[fg=cyan]'
GIT_REVAMPED_S_upstream_icon=''
GIT_REVAMPED_S_noupstream_color='#[fg=yellow]'
GIT_REVAMPED_S_noupstream_icon=''
GIT_REVAMPED_S_divergence_color='#[fg=magenta]'
GIT_REVAMPED_S_divergence_icon=''
GIT_REVAMPED_S_worktree_color='#[fg=cyan]'
GIT_REVAMPED_S_worktree_icon=''
GIT_REVAMPED_S_submodule_color='#[fg=yellow]'
GIT_REVAMPED_S_submodule_icon=''
GIT_REVAMPED_S_clean_color='#[fg=green]'
GIT_REVAMPED_S_clean_icon=''
GIT_REVAMPED_S_ci_pass_color='#[fg=green]'
GIT_REVAMPED_S_ci_pass_icon=''
GIT_REVAMPED_S_ci_pass_label='pass'
GIT_REVAMPED_S_ci_fail_color='#[fg=red]'
GIT_REVAMPED_S_ci_fail_icon=''
GIT_REVAMPED_S_ci_fail_label='fail'
GIT_REVAMPED_S_ci_pending_color='#[fg=yellow]'
GIT_REVAMPED_S_ci_pending_icon=''
GIT_REVAMPED_S_ci_pending_label='pending'
GIT_REVAMPED_S_published=''
GIT_REVAMPED_S_cache=''
GIT_REVAMPED_S_cache_ts=''
GIT_REVAMPED_S_cache_lock=''
GIT_REVAMPED_S_cache_lock_ts=''
GIT_REVAMPED_S_webcache=''
GIT_REVAMPED_S_webcache_ts=''
GIT_REVAMPED_S_webcache_lock=''
GIT_REVAMPED_S_webcache_lock_ts=''
GIT_REVAMPED_S_fetched=''
GIT_REVAMPED_S_cache_medium=''
GIT_REVAMPED_S_cache_compact=''
GIT_REVAMPED_METRICS='status branch'
GIT_REVAMPED_HOLDERS='#{git} #{git_branch}'
GIT_REVAMPED_PLACEHOLDERS='git=status git_branch=branch'
GIT_REVAMPED_SHORT='status branch'
GIT_REVAMPED_FORM=full
GIT_REVAMPED_COMPACT_BRANCH=16
GIT_REVAMPED_DIRTY_MARK='*'
GIT_REVAMPED_BUILT_MEDIUM=''
GIT_REVAMPED_BUILT_COMPACT=''
GIT_REVAMPED_DEFAULT_MENU_KEY='M-v'
GIT_REVAMPED_DEFAULT_INTERVAL=5
GIT_REVAMPED_DEFAULT_MAX_BRANCH=25
GIT_REVAMPED_DEFAULT_WEB_INTERVAL=300
GIT_REVAMPED_DEFAULT_FETCH_INTERVAL=5
GIT_REVAMPED_POPUP_SINCE=3.2
GIT_REVAMPED_PROVIDER_LIMIT=10
GIT_REVAMPED_PROVIDER_LIST=1000
GIT_REVAMPED_PROVIDER_PAGE=100
GIT_REVAMPED_PROVIDER_PAGES=10
GIT_REVAMPED_EMPTY='git-revamped-empty-argument'
GIT_REVAMPED_TMUX=''
GIT_REVAMPED_TOOL=''
GIT_REVAMPED_JOB=''
GIT_REVAMPED_KEYS=''
GIT_REVAMPED_SKIPPED=''
GIT_REVAMPED_PLAN=''
GIT_REVAMPED_DIR=''
GIT_REVAMPED_KEY=''
GIT_REVAMPED_NOW=0
GIT_REVAMPED_OUT=''
GIT_REVAMPED_SEG=''
GIT_REVAMPED_ICON=''
GIT_REVAMPED_COLOR=''
GIT_REVAMPED_GLYPH=''
GIT_REVAMPED_TEXT=''
GIT_REVAMPED_BUILT=''
GIT_REVAMPED_RAN=0
GIT_REVAMPED_NUMBER=0
GIT_REVAMPED_DOUBLED=''
GIT_REVAMPED_V_branch=''
GIT_REVAMPED_V_header=''
GIT_REVAMPED_V_status=''
GIT_REVAMPED_V_gitdir=''
GIT_REVAMPED_V_modified=0
GIT_REVAMPED_V_untracked=0
GIT_REVAMPED_V_staged=0
GIT_REVAMPED_V_conflict=0
GIT_REVAMPED_V_url=''
GIT_REVAMPED_V_provider=''
GIT_REVAMPED_V_timedout=0
GIT_REVAMPED_V_repo=0
GIT_REVAMPED_V_upstream=''
GIT_REVAMPED_V_ahead=0
GIT_REVAMPED_V_behind=0
GIT_REVAMPED_V_detached=0
GIT_REVAMPED_V_changed=0
GIT_REVAMPED_V_insertions=0
GIT_REVAMPED_V_deletions=0
GIT_REVAMPED_V_webran=0
GIT_REVAMPED_POPUP_OK=0
GIT_REVAMPED_CLASHED=''
GIT_REVAMPED_V_web=''
GIT_REVAMPED_V_webvalue=''
GIT_REVAMPED_LABEL=''
REVAMPED_CACHE_PREFIX=git_revamped
GIT_REVAMPED_KINDS='render	jobs options
interval	number
max_branch	number
untracked	0 1
staged	0 1
conflict	0 1
state	0 1
stash	0 1
ahead_behind	0 1
autofetch	0 1
autofetch_interval	number
last_commit	0 1
upstream	0 1
worktree	0 1
submodule	0 1
clean	0 1
web	0 1
web_interval	number
web_zero	0 1
ci	0 1
icons	ascii nerd'
