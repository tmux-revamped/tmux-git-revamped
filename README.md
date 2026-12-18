<h1 align="center">tmux-git-revamped</h1>

<div align="center">

<strong>Show the active pane's git branch, changes and provider counts in the tmux status bar without blocking it.</strong>

English &nbsp;|&nbsp; [日本語](README.ja.md) &nbsp;|&nbsp; [简体中文](README.zh-Hans.md) &nbsp;|&nbsp; [繁體中文（香港）](README.zh-HK.md)

[![ci](https://img.shields.io/github/actions/workflow/status/tmux-revamped/tmux-git-revamped/ci.yml?branch=main&style=flat-square&label=ci)](https://github.com/tmux-revamped/tmux-git-revamped/actions/workflows/ci.yml)
[![release](https://img.shields.io/github/v/release/tmux-revamped/tmux-git-revamped?style=flat-square&label=release)](https://github.com/tmux-revamped/tmux-git-revamped/releases/latest)
[![openssf scorecard](https://img.shields.io/ossf-scorecard/github.com/tmux-revamped/tmux-git-revamped?style=flat-square&label=openssf%20scorecard)](https://scorecard.dev/viewer/?uri=github.com/tmux-revamped/tmux-git-revamped)
[![license](https://img.shields.io/github/license/tmux-revamped/tmux-git-revamped?style=flat-square&label=license)](LICENSE)

<p align="center">
  <a href="#quick-start"><strong>Quick start</strong></a> &nbsp;|&nbsp;
  <a href="#usage">Usage</a> &nbsp;|&nbsp;
  <a href="#how-it-works">How it works</a> &nbsp;|&nbsp;
  <a href="#screens">Screens</a>
</p>

</div>

<p align="center">
  <img src="screens/hero.gif" alt="git-revamped showing a repository with edits, opening the branch menu, refusing a switch with changes, a merge in conflict, Nerd Font icons and the options render mode" width="800">
</p>

```console
$ git-revamped branch
main#[default]
$ git-revamped show
main ~ 2 + 5 - 1 ? 3
```

**2** placeholders, **21** segment kinds each with its own colour and icon, **2** render modes, macOS and Linux, tmux **3.2** or later.

---

## Quick start

### Prerequisites

| Tool | Version | Used for |
| :--- | :--- | :--- |
| tmux | 3.2 or later | the family floor, and the lazygit popup |
| git | on `PATH` | every segment of the status |
| gh, glab | optional, logged in | the provider segment and the browse key |
| lazygit | optional | the lazygit key |
| ssh | optional | resolving a host alias in the remote |
| [Nerd Font](https://www.nerdfonts.com) | optional | `@git_revamped_icons nerd` |
| gum | optional | the menu, tables and colours of `git-revamped`; without it every command prints plain text |

It runs on Linux and macOS with BSD, GNU, uutils or BusyBox tools. Every read is a `git` command, so a missing provider tool only leaves the provider segment empty, and `git-revamped doctor` names it.

### Install

With [TPM](https://github.com/tmux-plugins/tpm), add the plugin to `~/.tmux.conf` and press `prefix + I`:

```tmux
set -g @plugin 'tmux-revamped/tmux-git-revamped'
```

To install by hand, clone the repository and run the entrypoint from `~/.tmux.conf`:

```bash
git clone https://github.com/tmux-revamped/tmux-git-revamped ~/.tmux/plugins/tmux-git-revamped
```

```tmux
run-shell ~/.tmux/plugins/tmux-git-revamped/git-revamped.tmux
```

Set `status-left` or `status-right` before the plugin loads. The plugin replaces the placeholders it finds there once, at load time.

`make install` in the clone also puts `git-revamped` in `~/.local/bin`, with its man page and completions under `~/.local/share`.

### Verify

```bash
~/.tmux/plugins/tmux-git-revamped/bin/git-revamped doctor
```

## Usage

`#{git}` shows the repository of the active pane: the branch, then the count of changed files, the lines added and removed, the untracked files, the files in conflict and any rebase, merge, cherry-pick, revert, bisect or am in progress. The status line prints a value tmux already holds, and a background refresh keeps it current. With the default ASCII icons a dirty tree reads like this:

```text
main ~ 2 + 5 - 1 ? 3
```

Outside a repository both placeholders render nothing. A detached HEAD shows the short commit hash and the nearest tag instead of `HEAD`.

| Placeholder | Output |
| :--- | :--- |
| `#{git}` | the full status of the active pane's repository |
| `#{git_branch}` | the branch name only |

Put a placeholder in the status line, and turn on the segments you want:

```tmux
set -g status-right '#{git} | %H:%M'
set -g @git_revamped_ahead_behind '1'
set -g @git_revamped_stash '1'
set -g @git_revamped_web '1'
```

### Segments

After the branch, each segment has a count, a colour and an icon. The first group is on by default, and the rest are opt-in.

| Kind | Default color | `ascii` icon | `nerd` glyph | Shows |
| :--- | :--- | :--- | :--- | :--- |
| `changed` | yellow | `~` | `oct-diff_modified` | the files changed and not staged |
| `insertions` | green | `+` | `oct-diff_added` | the lines added in them |
| `deletions` | red | `-` | `oct-diff_removed` | the lines removed in them |
| `untracked` | blue | `?` | `md-file_question_outline` | the untracked files |
| `conflict` | red | `!` | `oct-alert` | the files in conflict |
| `state` | yellow | none | `oct-git_merge` | the rebase, merge, cherry-pick, revert, bisect or am in progress, with the step of a rebase or an am as `X/Y` |
| `staged` | green | `S` | `md-check_all` | the staged files, with `@git_revamped_staged` |
| `stash` | magenta | `$` | `md-archive` | the stashes, with `@git_revamped_stash` |
| `ahead` | green | `^` | `md-arrow_up` | the commits ahead of the upstream, with `@git_revamped_ahead_behind` |
| `behind` | yellow | `v` | `md-arrow_down` | the commits behind the upstream, with `@git_revamped_ahead_behind` |
| `commit` | blue | `@` | `oct-history` | the age of the last commit in `m`, `h` or `d`, with `@git_revamped_last_commit` |
| `upstream` | cyan | `->` | `oct-git_compare` | the upstream ref, with `@git_revamped_upstream` |
| `noupstream` | yellow | `!` | `md-cloud_off_outline` | `local` when the branch has no upstream |
| `divergence` | magenta | `~>` | `md-source_fork` | the commits on `HEAD` that `@git_revamped_base_branch` lacks |
| `worktree` | cyan | `wt` | `md-folder_multiple_outline` | a flag for a linked worktree, with `@git_revamped_worktree` |
| `submodule` | yellow | `sub` | `oct-file_submodule` | the submodules whose checkout differs from the recorded commit, with `@git_revamped_submodule` |
| `clean` | green | `ok` | `md-check` | a flag when nothing is modified or untracked, with `@git_revamped_clean` |
| `pr` | cyan | `PR` | `oct-git_pull_request` | open pull requests, with `@git_revamped_web` |
| `review` | magenta | `R` | `oct-eye` | review requests, with `@git_revamped_web` |
| `issue` | blue | `I` | `oct-issue_opened` | issues assigned to you, with `@git_revamped_web` |
| `bug` | red | `B` | `fa-bug` | assigned issues labeled `bug`, with `@git_revamped_web` |

### Provider segment

With `@git_revamped_web` set to `1`, the status adds open pull requests, review requests, issues assigned to you and the CI status of the current branch. GitHub goes through `gh`, GitLab through `glab`, and the commands run inside the repository of the active pane. On GitHub, assigned issues labeled `bug` form their own segment and leave the issue count. GitHub lists ask for up to 1000 items, and GitLab lists read up to 10 pages of 100.

The provider is read from `remote.origin.url`. An SSH host alias such as `git@github-work:tmux-revamped/tmux-git-revamped.git` is resolved through `ssh -G`. On GitHub, the account is the login in the project's `user.email` when it is a GitHub noreply address, then the `@git_revamped_gh_accounts` entry for the repository owner, then the active `gh` account. The token comes from `gh auth token --user <account>`, so every account must be logged in to `gh`.

A provider call that runs longer than 10 seconds is stopped, and the last counts stay on screen. Each refresh calls the provider API, so `@git_revamped_web_interval` sets how often that happens.

### Render mode

By default each placeholder becomes a `#()` call with the pane's folder, which tmux reruns on status redraws. With `@git_revamped_render` set to `options`, each placeholder becomes an option read such as `#{E:@git_revamped_out_status}`. One background process per server then walks every pane every `@git_revamped_interval` seconds and writes each pane's value as a pane option, so switching panes shows that pane's repository at once. A pane outside a repository keeps its last value.

```tmux
set -g @git_revamped_render 'options'
```

### Status width

A narrower client first draws shorter forms of `#{git}` and `#{git_branch}` and then hides them, so a crowded status line still fits. This is how a web page adapts to a phone, a tablet and a desktop. In the medium form `#{git}` is the branch with ahead and behind and the change counts, without the provider segments; in the compact form it is the branch cut to 16 characters, followed by `*` when the tree has any change. `#{git_branch}` stays the branch at medium width and is cut to 16 characters at compact width. By default both tiers keep both placeholders, and naming only `branch` in `@git_revamped_compact` hides `#{git}` at compact width. tmux picks the form per client while it draws, so no process runs. Below the higher of the two widths in the shared `@revamped_breakpoints`, `120 200` by default, a client shows only the placeholders `@git_revamped_medium` names; below the lower one, only those `@git_revamped_compact` names. The names are `status` for `#{git}` and `branch` for `#{git_branch}`. `all` keeps every placeholder, `off` none, and `@revamped_breakpoints` set to `off` shows every placeholder at any width.

```tmux
set -g @revamped_breakpoints '100 180'
set -g @git_revamped_compact 'branch'
```

### Styles and icons

Every segment reads `@git_revamped_<kind>_color` and `@git_revamped_<kind>_icon`, and the branch reads `@git_revamped_branch_color` and `@git_revamped_branch_icon`, both empty by default. An icon set to `off` shows the value alone, and a flag, which is its icon alone, set to `off` is left out. `@git_revamped_before` and `@git_revamped_after` wrap the whole status when it is not empty, and `@git_revamped_reset` closes every segment. The colours are the 16 ANSI names, so they follow the terminal theme.

The CI status has its own options. `@git_revamped_ci_pass_color`, `@git_revamped_ci_fail_color` and `@git_revamped_ci_pending_color` default to green, red and yellow. `@git_revamped_ci_<status>_icon` defaults to `CI`, or to a Nerd Font glyph, and `@git_revamped_ci_<status>_label` defaults to the status name; `off` drops either one.

An empty tmux option means its default, so `off` is the one way to hide an icon, a label or the reset. To print a segment with no colour, set its colour to `#[default]`.

### Theme colors

A Catppuccin pill that disappears outside a repository opens and closes around the status and keeps its background across segments:

```tmux
set -g @git_revamped_before "#[fg=#{@thm_peach}]#{@catppuccin_status_left_separator}#[fg=#{@thm_crust},bg=#{@thm_peach}]\U000f02a2 #{@catppuccin_status_middle_separator}#[fg=#{@thm_fg},bg=#{@thm_surface_0}] "
set -g @git_revamped_after '#[fg=#{@thm_surface_0}]#{@catppuccin_status_right_separator}'
set -g @git_revamped_reset '#[fg=#{@thm_fg}]'
```

These palettes map each colour group to the theme. Each value goes in a style, such as `set -g @git_revamped_insertions_color '#[fg=#a6e3a1]'`.

| Theme | insertions, ahead | changed, behind | deletions, bug | untracked, commit, issue | pr | stash, review |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| Catppuccin Mocha | `#a6e3a1` | `#f9e2af` | `#f38ba8` | `#89b4fa` | `#94e2d5` | `#cba6f7` |
| Dracula | `#50fa7b` | `#f1fa8c` | `#ff5555` | `#bd93f9` | `#8be9fd` | `#ff79c6` |
| Nord | `#a3be8c` | `#ebcb8b` | `#bf616a` | `#81a1c1` | `#88c0d0` | `#b48ead` |
| Gruvbox Dark | `#b8bb26` | `#fabd2f` | `#fb4934` | `#83a598` | `#8ec07c` | `#d3869b` |
| Tokyo Night | `#9ece6a` | `#e0af68` | `#f7768e` | `#7aa2f7` | `#7dcfff` | `#bb9af7` |
| Solarized Dark | `#859900` | `#b58900` | `#dc322f` | `#268bd2` | `#2aa198` | `#d33682` |

### Commands

| Command | What it does |
| :--- | :--- |
| `git-revamped apply` | Binds the keys and fills the placeholders now; the entry point runs it when tmux loads the plugin |
| `git-revamped list` | Prints every command `apply` would send and changes nothing; `--json` prints one object |
| `git-revamped status [FORM] [DIR]` | Prints the cached status of a folder, the current one by default, in its `medium` or `compact` form when one is given, and starts a refresh when the cache is old; the status line runs it |
| `git-revamped branch [FORM] [DIR]` | Prints the branch of a folder, cut to 16 characters in the `compact` form; the `#{git_branch}` placeholder runs it |
| `git-revamped show [DIR]` | Reads a folder now and prints its status, without the tmux styles on a terminal |
| `git-revamped refresh [DIR]` | Reads a folder now and caches its status |
| `git-revamped menu [DIR]` | Opens the branch menu in tmux; the menu key runs it |
| `git-revamped checkout DIR BRANCH` | Switches a folder to a branch; the menu runs it |
| `git-revamped lazygit [DIR]` | Opens lazygit in a popup rooted at the folder; the lazygit key runs it |
| `git-revamped browse [DIR]` | Opens the repository page in the browser through `gh browse` or `glab repo view --web`; the browse key runs it |
| `git-revamped daemon` | Publishes the status of every pane on every tick, for the `options` render mode; `apply` starts it |
| `git-revamped doctor [DIR]` | One row per dependency: tmux, the popup, git, gh, glab, lazygit, ssh, the folder and its provider, the settings, the keys, gum and the core tools |
| `git-revamped version` | The version, then the tmux version |
| `git-revamped help` | The help page; `man git-revamped` documents the same commands and settings |
| `git-revamped` | On a terminal, a menu |

## Configuration

Every option is also a command option with dashes, such as `--interval 2`, and an environment variable, such as `GIT_REVAMPED_INTERVAL`; the command line wins over the environment, and the environment over the tmux option. An empty tmux option means its default. `doctor` names any setting that holds a value the plugin does not know. One given to `apply` rides on every key and every status call.

### Status

| Option | Default | Meaning |
| :--- | :--- | :--- |
| `@git_revamped_render` | `jobs` | jobs or options; `options` switches to the render mode described above |
| `@git_revamped_medium` | `status branch` | Placeholders a client between the two breakpoints shows, `all` or `off` |
| `@git_revamped_compact` | `status branch` | Placeholders a client below the lower breakpoint shows, `all` or `off` |
| `@revamped_breakpoints` | `120 200` | The two widths in columns, shared by the family, that pick the full, medium and compact forms; `off` keeps the full form |
| `@git_revamped_interval` | `5` | seconds a cached status stays fresh, and the tick of the options-mode process |
| `@git_revamped_max_branch` | `25` | branch characters kept before it ends in `...` |
| `@git_revamped_untracked` | `1` | `0` hides the untracked count |
| `@git_revamped_staged` | `0` | `1` shows the staged count |
| `@git_revamped_conflict` | `1` | `0` hides the conflict count |
| `@git_revamped_state` | `1` | `0` hides the rebase, merge, cherry-pick, revert, bisect or am label; a rebase or am shows its step as `X/Y` |
| `@git_revamped_stash` | `0` | `1` shows the stash count |
| `@git_revamped_ahead_behind` | `0` | `1` shows commits ahead of and behind the upstream |
| `@git_revamped_upstream` | `0` | `1` shows the upstream ref, or `local` when the branch has none |
| `@git_revamped_base_branch` | empty | a branch such as `main`; shows the commits on `HEAD` that are not on it |
| `@git_revamped_worktree` | `0` | `1` flags a linked worktree |
| `@git_revamped_submodule` | `0` | `1` shows the count of submodules whose checkout differs from the recorded commit |
| `@git_revamped_last_commit` | `0` | `1` shows the age of the last commit in `m`, `h` or `d` |
| `@git_revamped_clean` | `0` | `1` shows a flag when nothing is modified or untracked |
| `@git_revamped_autofetch` | `0` | `1` runs `git fetch --prune --tags` in the background so ahead and behind stay current |
| `@git_revamped_autofetch_interval` | `5` | minutes between background fetches of one repository |

### Provider

| Option | Default | Meaning |
| :--- | :--- | :--- |
| `@git_revamped_web` | `0` | `1` adds the provider segment |
| `@git_revamped_web_interval` | `300` | seconds the provider segment stays cached |
| `@git_revamped_web_zero` | `1` | `0` hides provider counts that are zero |
| `@git_revamped_ci` | `1` | `0` drops the CI status from the provider segment |
| `@git_revamped_gh_accounts` | empty | space-separated `owner=account` pairs naming the `gh` account for a repository owner |

### Keys

| Option | Default | Meaning |
| :--- | :--- | :--- |
| `@git_revamped_key_menu` | `M-v` | key for the branch menu; `off` binds nothing |
| `@git_revamped_key_lazygit` | unset | key for the lazygit action; `off` binds nothing |
| `@git_revamped_key_browse` | unset | key for the browse action; `off` binds nothing |

### Look

| Option | Default | Meaning |
| :--- | :--- | :--- |
| `@git_revamped_before` | empty | format placed before the status, only when the status is not empty |
| `@git_revamped_after` | empty | format placed after the status, only when the status is not empty |
| `@git_revamped_reset` | `#[default]` | style that closes every segment; `off` closes nothing, and a plain `#[fg=...]` keeps a background set by `@git_revamped_before` |
| `@git_revamped_icons` | `ascii` | default icon set: `ascii` or `nerd` |

### Internal state

The plugin writes these options itself. Do not set them.

| Option | Holds |
| :--- | :--- |
| `@git_revamped_published` | The placeholders the status line uses, recorded at load so the options render mode publishes only those |
| `@git_revamped_out_status`, `@git_revamped_out_branch` | Pane options holding each pane's rendered value in the options render mode |
| `@git_revamped_ticker_pid` | The process id of the options-mode background process |
| `@git_revamped_option_names` | The option names the background process reads in one call per tick |
| `@git_revamped_status_*`, `@git_revamped_web_status_*`, `@git_revamped_fetch_status_*` | The cached status, the provider counts and the time of the last fetch of each repository, keyed by a checksum of the path, with `_ts` and `_lock` companions |

## Key bindings

| Key | Action | Default |
| :--- | :--- | :--- |
| `prefix + M-v` | branch menu: lists local branches and checks out the chosen one, refusing while the working tree is dirty | Bound |
| `@git_revamped_key_lazygit` | lazygit in a 90% popup rooted at the pane's folder | Unbound |
| `@git_revamped_key_browse` | open the repository in the browser through `gh browse` or `glab repo view --web` | Unbound |

`M-v` is this plugin's slot in the family key allocation, chosen for version control because `g` is taken. `@git_revamped_key_menu` names another key, and `off` binds none. The default key is left alone when something else already holds it, and `git-revamped doctor` says so. Each action runs only when the pane is inside a repository and the tool it needs is installed; otherwise the key says why in a tmux message, as it does when `gh` or `glab` cannot open the page.

```tmux
set -g @git_revamped_key_lazygit 'G'
set -g @git_revamped_key_browse 'B'
```

<a id="how-it-works"></a>

## How it works

[`git-revamped.tmux`](git-revamped.tmux) runs once when tmux loads the plugin. It records which placeholders `status-left` and `status-right` use in `@git_revamped_published`, then replaces each one with a call to [`bin/git-revamped`](bin/git-revamped) with the pane's folder or, in `options` mode, with an option read, and starts the background process.

In the default mode, each call prints the cache of that folder at once. When the cache is older than `@git_revamped_interval`, the call starts a refresh in the background and takes a lock, so only one refresh of a folder runs at a time. A refresh reads `git status -b --porcelain` once, and the numstat, the stash list, the submodule status, the last commit time and the base distance only for a segment that is on, all with `--no-optional-locks`. The cache lives in tmux options keyed by a checksum of the folder, so the render never waits. Because tmux starts a new job for every new path, the segment renders empty until that job finishes when the foreground program works in another directory.

The provider segment is cached apart from the status. Each `gh` or `glab` call runs in the background with its output in a temporary file, and a helper ends it after 10 seconds. Branch, tag and upstream names have every `#` doubled before they reach the status line, so a name such as `fix/#(cmd)` shows literally. The readers, the segments and the cache live in [`lib/git.sh`](lib/git.sh), and the settings table in [`lib/state.sh`](lib/state.sh).

<a id="screens"></a>

## Screens

<details>
<summary>Every screen, recorded inside a real tmux with <code>make screens</code>, with each key on the status line</summary>
<br>

<table>
<tr>
<td width="50%" valign="top"><img src="screens/status.png" alt="git-revamped: The status line of a repository with edits, an upstream and a stash"><br><sub>The status line of a repository with edits, an upstream and a stash, from <code>hero.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/menu.png" alt="git-revamped: prefix M-v lists the branches, and Enter checks one out"><br><sub>prefix M-v lists the branches, and Enter checks one out, from <code>hero.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/dirty.png" alt="git-revamped: prefix M-v refuses while the working tree has changes"><br><sub>prefix M-v refuses while the working tree has changes, from <code>hero.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/state.png" alt="git-revamped: A merge in conflict, with the files in conflict"><br><sub>A merge in conflict, with the files in conflict, from <code>hero.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/icons.png" alt="git-revamped: @git_revamped_icons set to nerd"><br><sub><code>@git_revamped_icons</code> set to <code>nerd</code>, from <code>hero.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/options.png" alt="git-revamped: @git_revamped_render set to options"><br><sub><code>@git_revamped_render</code> set to <code>options</code>, from <code>hero.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/staged.png" alt="git-revamped: @git_revamped_staged set to 1"><br><sub><code>@git_revamped_staged</code> set to <code>1</code>, from <code>features.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/stash.png" alt="git-revamped: @git_revamped_stash set to 1"><br><sub><code>@git_revamped_stash</code> set to <code>1</code>, from <code>features.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/ahead-behind.png" alt="git-revamped: @git_revamped_ahead_behind set to 1"><br><sub><code>@git_revamped_ahead_behind</code> set to <code>1</code>, from <code>features.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/upstream.png" alt="git-revamped: @git_revamped_upstream set to 1"><br><sub><code>@git_revamped_upstream</code> set to <code>1</code>, from <code>features.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/last-commit.png" alt="git-revamped: @git_revamped_last_commit set to 1"><br><sub><code>@git_revamped_last_commit</code> set to <code>1</code>, from <code>features.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/untracked-off.png" alt="git-revamped: @git_revamped_untracked set to 0"><br><sub><code>@git_revamped_untracked</code> set to <code>0</code>, from <code>features.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/merge.png" alt="git-revamped: A merge in progress, with its state"><br><sub>A merge in progress, with its state, from <code>features.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/conflict-off.png" alt="git-revamped: @git_revamped_conflict set to 0"><br><sub><code>@git_revamped_conflict</code> set to <code>0</code>, from <code>features.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/rebase.png" alt="git-revamped: A rebase in progress, with its step"><br><sub>A rebase in progress, with its step, from <code>features.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/detached.png" alt="git-revamped: A detached HEAD shows the short hash and the nearest tag"><br><sub>A detached HEAD shows the short hash and the nearest tag, from <code>features.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/worktree.png" alt="git-revamped: @git_revamped_worktree set to 1"><br><sub><code>@git_revamped_worktree</code> set to <code>1</code>, from <code>features.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/submodule.png" alt="git-revamped: @git_revamped_submodule set to 1"><br><sub><code>@git_revamped_submodule</code> set to <code>1</code>, from <code>features.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/base.png" alt="git-revamped: @git_revamped_base_branch set to origin/main"><br><sub><code>@git_revamped_base_branch</code> set to <code>origin/main</code>, from <code>features.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/clean.png" alt="git-revamped: @git_revamped_clean set to 1"><br><sub><code>@git_revamped_clean</code> set to <code>1</code>, from <code>features.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/max-branch.png" alt="git-revamped: @git_revamped_max_branch set to 12"><br><sub><code>@git_revamped_max_branch</code> set to <code>12</code>, from <code>features.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/escape.png" alt="git-revamped: A hash in a branch name shows literally"><br><sub>A hash in a branch name shows literally, from <code>features.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/branch-style.png" alt="git-revamped: @git_revamped_branch_color and @git_revamped_branch_icon"><br><sub><code>@git_revamped_branch_color</code> and <code>@git_revamped_branch_icon</code>, from <code>features.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/colors.png" alt="git-revamped: A colour and an icon of their own for the edited files and the lines added"><br><sub>A colour and an icon of their own for the edited files and the lines added, from <code>features.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/off.png" alt="git-revamped: @git_revamped_untracked_icon set to off"><br><sub><code>@git_revamped_untracked_icon</code> set to <code>off</code>, from <code>features.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/wrap.png" alt="git-revamped: @git_revamped_before, @git_revamped_after and @git_revamped_reset"><br><sub><code>@git_revamped_before</code>, <code>@git_revamped_after</code> and <code>@git_revamped_reset</code>, from <code>features.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/branch-only.png" alt="git-revamped: #{git_branch} prints the branch alone"><br><sub><code>#{git_branch}</code> prints the branch alone, from <code>features.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/web.png" alt="git-revamped: @git_revamped_web set to 1"><br><sub><code>@git_revamped_web</code> set to <code>1</code>, from <code>features.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/web-zero.png" alt="git-revamped: @git_revamped_web_zero set to 0"><br><sub><code>@git_revamped_web_zero</code> set to <code>0</code>, from <code>features.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/ci-fail.png" alt="git-revamped: The CI status when a check failed"><br><sub>The CI status when a check failed, from <code>features.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/ci-pending.png" alt="git-revamped: The CI status while a check is pending"><br><sub>The CI status while a check is pending, from <code>features.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/ci-style.png" alt="git-revamped: A colour of its own for the CI status, and its word set to off"><br><sub>A colour of its own for the CI status, and its word set to off, from <code>features.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/ci-off.png" alt="git-revamped: @git_revamped_ci set to 0"><br><sub><code>@git_revamped_ci</code> set to <code>0</code>, from <code>features.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/gh-accounts.png" alt="git-revamped: @git_revamped_gh_accounts set to tmux-revamped=work"><br><sub><code>@git_revamped_gh_accounts</code> set to <code>tmux-revamped=work</code>, from <code>features.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/gitlab.png" alt="git-revamped: GitLab merge requests, reviews, issues and the pipeline through glab"><br><sub>GitLab merge requests, reviews, issues and the pipeline through glab, from <code>features.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/outside.png" alt="git-revamped: prefix M-v outside a repository says so"><br><sub>prefix M-v outside a repository says so, from <code>features.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/lazygit.png" alt="git-revamped: prefix G opens lazygit in a popup rooted at the folder"><br><sub>prefix G opens lazygit in a popup rooted at the folder, from <code>features.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/browse.png" alt="git-revamped: prefix B opens the repository page through gh"><br><sub>prefix B opens the repository page through gh, from <code>features.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/browse-error.png" alt="git-revamped: prefix B says so when gh fails"><br><sub>prefix B says so when gh fails, from <code>features.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/autofetch.png" alt="git-revamped: @git_revamped_autofetch set to 1"><br><sub><code>@git_revamped_autofetch</code> set to <code>1</code>, from <code>features.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/custom-key.png" alt="git-revamped: @git_revamped_key_menu set to b"><br><sub><code>@git_revamped_key_menu</code> set to <code>b</code>, from <code>features.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/status-command.png" alt="git-revamped: status and branch"><br><sub><code>status and branch</code>, from <code>stills.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/show.png" alt="git-revamped: show"><br><sub><code>show</code>, from <code>stills.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/refresh.png" alt="git-revamped: refresh"><br><sub><code>refresh</code>, from <code>stills.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/list.png" alt="git-revamped: list"><br><sub><code>list</code>, from <code>stills.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/json.png" alt="git-revamped: list --json"><br><sub><code>list --json</code>, from <code>stills.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/doctor.png" alt="git-revamped: doctor"><br><sub><code>doctor</code>, from <code>stills.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/menu-start.png" alt="git-revamped: The menu"><br><sub>The menu, from <code>stills.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/menu-show.png" alt="git-revamped: The status of the folder from the menu"><br><sub>The status of the folder from the menu, from <code>stills.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/accent.png" alt="git-revamped: GIT_REVAMPED_ACCENT"><br><sub><code>GIT_REVAMPED_ACCENT</code>, from <code>stills.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/plain-menu.png" alt="git-revamped: The menu without gum"><br><sub>The menu without gum, from <code>stills.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/plain-doctor.png" alt="git-revamped: doctor from the menu, without gum"><br><sub>doctor from the menu, without gum, from <code>stills.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/version.png" alt="git-revamped: The version"><br><sub>The version, from <code>stills.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/error.png" alt="git-revamped: An unknown command"><br><sub>An unknown command, from <code>stills.tape</code></sub></td>
</tr>
<tr>
<td width="50%" valign="top"><img src="screens/themes.png" alt="git-revamped: The header in six themes"><br><sub>The header in six themes, from <code>themes.tape</code></sub></td>
<td width="50%" valign="top"><img src="screens/help.png" alt="git-revamped: The help page"><br><sub>The help page, from <code>help.tape</code></sub></td>
</tr>
</table>

The recordings run the real plugin and tmux, on demo repositories whose remote is this repository's own address. Small scripts stand in for `gh`, `glab` and `lazygit`, so the provider counts and the lazygit screen are theirs.

</details>

## Portability

The plugin is POSIX `sh`. CI runs every suite on each row below.

| Shell | Status |
| :--- | :--- |
| `dash`, `/bin/sh` on macOS | Supported |
| `bash` 3.2 and 5.x, the system's `zsh` and Homebrew's | Supported |

| System | Status |
| :--- | :--- |
| macOS | Tahoe on Apple Silicon, with the tools it ships, Homebrew's GNU tools and Homebrew's uutils |
| Linux | Ubuntu 26.04 on x86_64 and arm64, with GNU coreutils, uutils and BusyBox |

## Development

| Command | What it runs |
| :--- | :--- |
| `make fmt` | shfmt `-i 2` on every script |
| `make lint` | shfmt, ShellCheck, mandoc, yamllint and actionlint, at zero findings |
| `make test` | The bats suites under the system `sh` |
| `make test-all` | The suites under every installed shell, both builds of bash and zsh on macOS |
| `make test-linux` | The suites in an Ubuntu container |
| `make coverage` | bashcov on this Mac and in the Ubuntu container, merged and gated at 100 percent |
| `make screens` | The screens above, recorded from the real plugin inside tmux with VHS, on macOS |
| `make install` | The command, its man page and completions under `PREFIX` |

On macOS, `brew bundle` installs every tool these targets call, from the [`Brewfile`](Brewfile).

Commits follow the conventional commit format and go straight to `main`. After a green `ci` run on `main`, `release.yml` runs semantic-release: every `feat` or `fix` since the last tag publishes a release, stamps the version constant and adds the notes to [`CHANGELOG.md`](CHANGELOG.md).

## License

[MIT](LICENSE), copyright Gustavo Franco.

<!-- family:begin -->

## The tmux-revamped family

This plugin is one member of the tmux-revamped family. Every member carries the same contract in [`FAMILY.md`](FAMILY.md) and the same shared library, and they are built to be installed together: no member claims a key or a tmux option that another member claims.

A defect found in one member is hunted across all of them before the fix is called done.

| Member | What it does |
| --- | --- |
| [`tmux-autoreload-revamped`](https://github.com/tmux-revamped/tmux-autoreload-revamped) | Edit your tmux config, save, and watch it reload itself, no key, no command |
| [`tmux-battery-revamped`](https://github.com/tmux-revamped/tmux-battery-revamped) | Battery status for your tmux status bar, without ever blocking the status render |
| [`tmux-bluetooth-revamped`](https://github.com/tmux-revamped/tmux-bluetooth-revamped) | Every connected Bluetooth device and its battery in your tmux status bar, without blocking the render |
| [`tmux-cpu-revamped`](https://github.com/tmux-revamped/tmux-cpu-revamped) | CPU load, temperature, and frequency in your tmux status bar, without ever blocking the render |
| [`tmux-disk-revamped`](https://github.com/tmux-revamped/tmux-disk-revamped) | Disk usage for your tmux status bar, without ever blocking the status render |
| [`tmux-extract-revamped`](https://github.com/tmux-revamped/tmux-extract-revamped) | Pick a URL, path, hash or any other token off the screen with fzf and type it at the cursor, in pure shell |
| [`tmux-fzf-revamped`](https://github.com/tmux-revamped/tmux-fzf-revamped) | Switch to, kill, rename or create tmux sessions, windows and panes from fzf pickers in a popup |
| [`tmux-git-revamped`](https://github.com/tmux-revamped/tmux-git-revamped) | **this plugin**, Show the active pane's git branch, changes and provider counts in the tmux status bar without blocking it |
| [`tmux-gpu-revamped`](https://github.com/tmux-revamped/tmux-gpu-revamped) | GPU load, temperature, clock, power and memory in the tmux status bar, from NVIDIA, AMD, Intel and Apple GPUs |
| [`tmux-kube-revamped`](https://github.com/tmux-revamped/tmux-kube-revamped) | Current Kubernetes context and namespace in the tmux status bar, parsed from kubeconfig without kubectl |
| [`tmux-launcher-revamped`](https://github.com/tmux-revamped/tmux-launcher-revamped) | Open any terminal app in a tmux popup, window or split from one menu, starting at the project root |
| [`tmux-logging-revamped`](https://github.com/tmux-revamped/tmux-logging-revamped) | Capture any pane to a file: live logging, full scrollback, or a one-shot screenshot |
| [`tmux-music-revamped`](https://github.com/tmux-revamped/tmux-music-revamped) | Now playing in your tmux status bar, without ever blocking the status render |
| [`tmux-network-revamped`](https://github.com/tmux-revamped/tmux-network-revamped) | Network throughput in your tmux status bar, without ever blocking the render |
| [`tmux-pain-control-revamped`](https://github.com/tmux-revamped/tmux-pain-control-revamped) | Pane and window management bindings for tmux, version aware, vim friendly, every prefix key can be disabled |
| [`tmux-persist-revamped`](https://github.com/tmux-revamped/tmux-persist-revamped) | Save every tmux session, window and pane, auto-save on a timer, and restore it all after a reboot |
| [`tmux-plugin-template`](https://github.com/tmux-revamped/tmux-plugin-template) | The starting point for a tmux-revamped plugin: shared library, bats harness and CI |
| [`tmux-pomodoro-revamped`](https://github.com/tmux-revamped/tmux-pomodoro-revamped) | A Pomodoro timer in the tmux status bar that keeps all of its state in tmux options, with no temp files |
| [`tmux-ram-revamped`](https://github.com/tmux-revamped/tmux-ram-revamped) | RAM, swap and memory pressure in the tmux status bar, sampled in the background so the render never waits |
| [`tmux-reorder-revamped`](https://github.com/tmux-revamped/tmux-reorder-revamped) | Drag a window tab along the tmux status bar with the mouse to move that window |
| [`tmux-scroll-revamped`](https://github.com/tmux-revamped/tmux-scroll-revamped) | Send the mouse wheel to apps that scroll themselves and into tmux copy-mode everywhere else |
| [`tmux-sensible-revamped`](https://github.com/tmux-revamped/tmux-sensible-revamped) | Sensible tmux defaults, gated by tmux version and terminal, that leave the options you set alone |
| [`tmux-tiling-revamped`](https://github.com/tmux-revamped/tmux-tiling-revamped) | Tiling window management for tmux: eight layouts including BSP dwindle and spiral, with layout undo |
| [`tmux-time-revamped`](https://github.com/tmux-revamped/tmux-time-revamped) | Local and world clocks for the tmux status bar, colored by time of day, with countdowns and a DST warning |
| [`tmux-weather-revamped`](https://github.com/tmux-revamped/tmux-weather-revamped) | Weather for the tmux status bar from wttr.in, fetched in the background so the status line never waits |

<!-- family:end -->
