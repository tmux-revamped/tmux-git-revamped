# Changelog

## [4.1.0](https://github.com/tmux-revamped/tmux-git-revamped/compare/v4.0.0...v4.1.0) (2026-12-28)

### Bug Fixes

* **ci:** keep node_modules out of coverage gate ([817e682](https://github.com/tmux-revamped/tmux-git-revamped/commit/817e682fc19e60e5762b37b16cc0317cecc905c8))
* offer no file after a fish option's value ([65fe319](https://github.com/tmux-revamped/tmux-git-revamped/commit/65fe319975a480df7081c7615741b25b5c2d6014))

### Features

* let narrow clients drop git placeholders ([7540a20](https://github.com/tmux-revamped/tmux-git-revamped/commit/7540a201b4a2376ebafe33d0ed874ecd48367bc4))
* shorten git on narrow clients ([f19ef28](https://github.com/tmux-revamped/tmux-git-revamped/commit/f19ef28adc487a7aee9e0f3285b494e39480dcb9))

## [4.0.0](https://github.com/tmux-revamped/tmux-git-revamped/compare/v3.0.0...v4.0.0) (2026-12-04)

* feat!: rewrite the plugin in POSIX sh ([9b33d7d](https://github.com/tmux-revamped/tmux-git-revamped/commit/9b33d7d281749ff86ae2f7da54d3b97f283a1af5))

### BREAKING CHANGES

* the script moved from src/git.sh to bin/git-revamped,
and "git.sh start" is now "git-revamped apply". An unknown command is
a usage error with exit 1, where it printed nothing and exited 0.
bash is no longer required. A tmux option set to nothing now means its
default, where it used to mean nothing: an empty key_menu binds M-v,
so set it to off to bind nothing; an empty icon, ci label or reset
takes its default, so set it to off to hide it; an empty colour takes
its default, so set it to #[default] for none; an empty untracked,
conflict, state or ci shows the segment, so set it to 0 to hide it.
The environment variables CACHE_PREFIX, CACHE_SYNC, CACHE_MAX_RUN,
TICKER_MAX_TICKS and the PLUGIN_LOG ones are gone.

## [3.0.0](https://github.com/tmux-revamped/tmux-git-revamped/compare/v2.0.1...v3.0.0) (2026-11-18)

### Bug Fixes

* say why a key cannot act ([eaaa60a](https://github.com/tmux-revamped/tmux-git-revamped/commit/eaaa60a985dea822d7fa55a23d616ab77c7d0a56))

### Documentation

* add the settings and value rules ([dd6e514](https://github.com/tmux-revamped/tmux-git-revamped/commit/dd6e514632760486447dadd1f02b766acea9e96e))

### BREAKING CHANGES

* decided on its own, apart from the alias rule, which
is about names.

## [2.0.1] - 2026-11-17

### Fixed

* lazygit opened in the wrong folder when the repository's path held a `#`
  that tmux reads as a format, such as `#S`. The folder is now handed to
  tmux with each `#` doubled.

## [2.0.0] - 2026-11-15

### Added

* `@git_revamped_render 'options'` replaces the `#()` calls with pane option
  reads, written for every pane by one background process per server every
  `@git_revamped_interval` seconds, 5 by default. A pane outside a repository keeps its last value,
  so the pill no longer blinks when a program works in another directory.
* `@git_revamped_icons`, a default icon set for every segment. `ascii` keeps
  the plain characters; `nerd` uses Nerd Font glyphs. A per-segment icon option
  still overrides it.
* `@git_revamped_before` and `@git_revamped_after`, placed around the status
  and the branch only when there is something to show, so a theme can draw a
  pill that disappears outside a repository.
* `@git_revamped_web_interval`, a separate cache for the provider segment, 300
  seconds by default, so the GitHub and GitLab APIs are not called on every
  five-second status refresh.
* `@git_revamped_web_zero`. Setting it to `0` hides provider counts that are
  zero.
* A CI label set to an empty string shows the CI icon alone, without a
  trailing space.
* The provider segment speaks to GitHub as the account the project names: the
  login in its `user.email` noreply address, then the `@git_revamped_gh_accounts`
  owner map, then the active `gh` account.
* `@git_revamped_reset`, the style that closes every segment. It defaults to
  `#[default]` as before; a plain foreground keeps the background a pill set.

### Changed

* **Breaking:** the branch menu is now bound to `prefix + M-v` by default, the
  key the family allocation gives this plugin, where it used to stay unbound
  until `@git_revamped_key_menu` was set. Set the option to `''` to keep it
  unbound. The lazygit and browse actions stay unbound.
* The options-mode background process reads every option it needs in one tmux
  call per tick, sends its cache writes and published values in a second, and
  keeps its functions out of the environment of the commands it runs. Options
  mode ticks every `@git_revamped_interval` seconds.

### Fixed

* Two repositories whose paths differed only in punctuation, such as `/a/b-c`
  and `/a/b_c`, shared one cached status. The cache key is now a checksum of
  the full path.
* A stalled GitHub or GitLab call could freeze the options-mode background
  process, because the provider segment ran inline with no time limit. It is
  now stopped after 10 seconds, and the last provider value stays on screen.
* Pull request, issue, and merge request counts stopped at 30, the default
  page size of `gh` and `glab`. GitHub lists now ask for up to 1000 items, and
  GitLab lists read up to ten pages of 100.
* A branch name holding a dot, such as `release/1.2`, was cut at the dot, and a
  repository with no commits showed `No` as its branch. The branch is now read
  up to the `...` upstream separator, and the unborn-branch header yields the
  branch and its upstream.
* The branch menu built each checkout command by pasting the branch name and
  directory inside quotes, so a name holding `'`, `"`, `$`, or `#` could break
  the command or run code. Both are now shell-quoted and escaped for tmux, and
  a `#` in a menu label shows literally.
* A directory name holding a `'` could end the quoting around the pane path in
  the status job and the key bindings and run the rest as a command. The path
  is now passed through tmux's `#{q:}` shell quoting.
* A plugin directory whose path holds a space or a `'` broke the status job and
  the key bindings, because the path went into the command unquoted. It is now
  shell-quoted, with any `#` doubled for tmux.
* Switching `@git_revamped_render` away from `options` and reloading left the
  background process running forever. The entry point now clears the ticker
  ownership, so that process sees it no longer owns the ticker and exits.
* A `#` in a branch, tag, or upstream name is doubled before it reaches the
  status line, so a name such as `fix/#(cmd)` shows literally instead of being
  run or read as a style.
* In options mode, running the entry point a second time, as two overlapping
  config reloads do, found no placeholders left in the status line and
  published nothing, which froze every value. A metric whose option read is
  already on the status line now counts as used.
* The worktree and clean flags printed their text twice, as `wt wt` and
  `ok ok`. They now render their icon once.
* The status and branch jobs passed the pane path unquoted, so a repository
  whose path holds a space, such as `~/Work/Acme Corp/app`, rendered nothing.
  The path is now quoted.
* The provider calls ran in the status worker's working directory rather than
  the repository's, so `gh` and `glab` counted another repository or nothing at
  all. They now run inside the repository of the active pane.
* A remote using an SSH host alias, such as `git@github-work:tmux-revamped/tmux-git-revamped.git`,
  was not recognised as GitHub or GitLab, so its provider segment never ran.
  The alias is now resolved through `ssh -G`.
* In options mode the pane list was split on a tab, which `read` treats as
  whitespace, so a pane directory starting or ending with a tab lost it and
  was not found. The list is now split on `|`.
* The `doctor` report listed `jq` as a tool, but nothing in the plugin runs
  `jq`; the provider counts use `--jq` inside `gh`. It no longer reports `jq`.

## [1.2.0] - 2026-06-29

### Added

* CI check status for the head commit in the opt-in web path. The `gh pr checks`
  or `glab ci status` result renders as a green, red, or yellow `CI` segment.
  Toggle it with `@git_revamped_ci`.
* lazygit popup, branch switcher menu, and open-in-browser actions, bound to keys
  only when `@git_revamped_key_lazygit`, `@git_revamped_key_menu`, or
  `@git_revamped_key_browse` is set. Each action feature-detects its tool and runs
  only inside a repository.
* Upstream ref segment with a no-upstream `local` warning, opt-in through
  `@git_revamped_upstream`.
* Base-divergence segment showing commits ahead of a base branch, enabled by
  setting `@git_revamped_base_branch`.
* Linked-worktree indicator and dirty-submodule count, opt-in through
  `@git_revamped_worktree` and `@git_revamped_submodule`.
* Clean-tree indicator, opt-in through `@git_revamped_clean`.
* `doctor` subcommand that reports the version, repository state, detected tools,
  provider, and popup support.

### Changed

* Detached HEAD now shows the short commit SHA and the nearest tag instead of the
  literal `HEAD`.
* An in-progress rebase or am now shows its step as `X/Y` when the counters are
  available.
* Background autofetch now prunes deleted remote branches and updates tags.

## [1.1.1] - 2026-06-23

### Changed

* Reviewed the git module against catppuccin's gitmux discussion (#581). The
  branch segment already reports ahead and behind counts, staged, modified, and
  untracked totals, and special states such as rebase or merge. Segment colors
  are named colors that survive the tmux 3.7 format-expansion change. No code
  change needed.

## [1.1.0] - 2026-06-20

### Added

* GitHub bug count in the web segment. Issues assigned to you and labeled `bug`
  render as a separate red `B` segment and are excluded from the issue count, so
  the two never double-count the same issue.

### Fixed

* GitLab review and issue counts in the web segment, previously hardcoded to
  zero, now report assigned merge requests under review and open issues.

## [1.0.0] - 2026-06-20

### Added

* Git status placeholders `#{git}` and `#{git_branch}`, scoped to the active
  pane's path and empty outside a repository.
* Core status: branch with length limit, changed files, inserted and deleted
  lines, and untracked files, each with a configurable color and icon.
* Optional segments: stash count, ahead and behind counts, last-commit age, and
  GitHub or GitLab pull-request, review, and issue counts.
* Non-blocking design: the full status is cached per directory in tmux server
  options and refreshed by a detached worker, with no temp files.
