# tmux-git-revamped

Guidance for anyone, human or agent, changing tmux-git-revamped. What it is and how to use it lives in [README.md](README.md).

[FAMILY.md](FAMILY.md) holds everything this plugin shares with the rest of the tmux-revamped family, and it is the same in every member. This file holds only what is exclusive to tmux-git-revamped, under the same headings as the agent guide of every member. Read both before changing anything; a rule that would serve the other members goes into [`FAMILY.md`](FAMILY.md) instead of here.

## Layout

| Path | Holds |
| :----- | :------ |
| [`git-revamped.tmux`](git-revamped.tmux) | The entry point TPM runs: it runs `bin/git-revamped apply` |
| [`bin/git-revamped`](bin/git-revamped) | The command: `apply`, `list`, `status`, `branch`, `show`, `refresh`, `menu`, `checkout`, `lazygit`, `browse`, `daemon`, `doctor`, `version`, `help` and the menu. The commands a key or the status line runs load no interface module |
| [`lib/git.sh`](lib/git.sh) | Reading the settings and the cache, the git readers, the segments and their rendering, the provider calls, the cache refresh, the publisher's tick, the key actions and the binding |
| [`lib/state.sh`](lib/state.sh) | Every global, including `GIT_REVAMPED_SETTINGS`, the table of setting names and defaults, the names of the options that hold the cache, and `GIT_REVAMPED_KINDS` |
| [`lib/core.sh`](lib/core.sh) | The version |
| [`lib/`](lib) | Every other file is the shared library, identical in every member |
| [`test/git.bats`](test/git.bats), [`test/status.bats`](test/status.bats), [`test/provider.bats`](test/provider.bats), [`test/plan.bats`](test/plan.bats), [`test/daemon.bats`](test/daemon.bats), [`test/keys.bats`](test/keys.bats), [`test/entrypoint.bats`](test/entrypoint.bats) | The parsers and renderers, the status of real repositories in temporary folders, the provider counts against stand-ins for `gh`, `glab` and `ssh`, the binding and the placeholders, the publisher, every key pressed through a second tmux client, and the entry point; they share [`test/git_helpers.bash`](test/git_helpers.bash), which starts a private tmux server, and [`test/git_repo_helpers.bash`](test/git_repo_helpers.bash), which builds the repositories with a git identity of a name and an empty mail address |
| [`test/cli.bats`](test/cli.bats), [`test/golden.bats`](test/golden.bats), [`test/install.bats`](test/install.bats) | The commands, the transcripts under [`test/golden/`](test/golden), and the install and the completions |
| [`screens/`](screens) | The tapes and the recording's tmux config. `prepare.sh` copies the plugin to a neutral folder, builds demo repositories whose remote is this repository's own address, and writes stand-ins for `gh`, `glab` and `lazygit` |

## Names

- Settings are the tmux options `@git_revamped_<setting>` listed in `GIT_REVAMPED_SETTINGS`, the long options with dashes, such as `--max-branch`, and the environment variables `GIT_REVAMPED_<SETTING>`.
- The placeholders are `#{git}`, which is `status`, and `#{git_branch}`, which is `branch`; the commands `status` and `branch` print them for a folder.
- The cache of a folder is `@git_revamped_status_<checksum>_<size>` with `_ts`, `_lock` and `_lock_ts`, the provider counts `@git_revamped_web_status_<checksum>_<size>` with the same companions, and the time of the last fetch `@git_revamped_fetch_status_<checksum>_<size>`, where the checksum and the size are the `cksum` of the folder's path. `apply` writes `@git_revamped_published`, the daemon `@git_revamped_out_<name>` on each pane and `@git_revamped_ticker_pid`. None of them is a setting.
- The version constant is `GIT_REVAMPED_VERSION`.
- Per-run values are `GIT_REVAMPED_V_<name>`, so no internal variable shares the name of a setting's environment variable.
- The command's own functions and the library's never share a name, because the command is sourced after the library and would replace it.

## Behaviour

- `apply` reads every setting with one `tmux display-message` call and `list-keys` once, and sends the binding and the replaced status strings in one tmux call. When that call fails, it sends each command alone and `apply` exits 1.
- In `jobs` mode each placeholder in `status-left` or `status-right` becomes `#(<tool> status #{q:pane_current_path})` or `#(<tool> branch #{q:pane_current_path})`, with the tool's path and every carried value quoted for a shell and every `#` and `%` doubled. In `options` mode it becomes `#{E:@git_revamped_out_<name>}`, `apply` starts the daemon, and a status refresh starts no process. A render mode other than `options` means `jobs`. A string already rewritten is not written again, and the names it uses stay in `@git_revamped_published`.
- Each placeholder that `@git_revamped_medium` or `@git_revamped_compact` drops is wrapped, through `revamped_publish_placeholders`, in the `#{client_width}` conditional of the shared `@revamped_breakpoints`, which `apply` reads in the same `display-message` call; `GIT_REVAMPED_PLACEHOLDERS` maps `#{git}` to `status` and `#{git_branch}` to `branch`, and the pane's folder stays in each target. One every tier keeps is written bare. Both placeholders have short forms, listed in `GIT_REVAMPED_SHORT`: `status` and `branch` take `medium` or `compact` before the folder, so a job target reads `status medium <folder>`. The medium form of `status` is the branch with ahead and behind and the change counts, without the provider segments; its compact form is the branch cut to `GIT_REVAMPED_COMPACT_BRANCH` characters, before `#` is doubled, followed by `GIT_REVAMPED_DIRTY_MARK` when the tree has any change. The medium form of `branch` is the branch and its compact form is the same cut. A refresh stores the three forms of `status` in the cache entry and `@<key>_medium` and `_compact`, and the daemon publishes `@git_revamped_out_<name>_medium` and `_compact` beside the full value. The defaults keep both placeholders at every width, so a narrow client shortens git, and a person hides one by naming the other alone.
- `status` makes one `git rev-parse`, one `cksum` and one tmux read, and prints the cache of the folder at once. Only when the cache is older than `@git_revamped_interval` and no refresh is under way does it start one in the background through the shared cache module. A folder outside a repository prints an empty line.
- A refresh reads `git status -b --porcelain` once, and the numstat, the stash list, the submodule status, the last commit time, the base distance and the git folder only for a segment that is on. `show` is a refresh that runs in the foreground, and `refresh` is the same without printing.
- The provider segment is cached apart from the status for `@git_revamped_web_interval` seconds. Each `gh` or `glab` call runs in the background with its output in a temporary file, watched by a helper that ends it after 10 seconds; the first call that times out skips the rest and keeps the last counts. `REVAMPED_TEST_PROVIDER_LIMIT` shortens the limit in tests.
- A count the provider call did not give, because the call failed, shows as 0, and `@git_revamped_web_zero` at 0 hides it.
- `@git_revamped_autofetch` runs `git fetch --quiet --prune --tags` in the background at most once per `@git_revamped_autofetch_interval` minutes per folder, and records the time.
- The daemon is the shared ticker: it claims `@git_revamped_ticker_pid`, and every tick writes the status and the branch of every pane in a repository, as pane options, in one tmux call, reading each folder synchronously. A pane outside a repository keeps its last value. It ends when another process holds the claim or the server is gone. At the ticker's tick cap it starts itself again.
- `M-v` opens the branch menu: the local branches, and picking one runs `checkout`. The lazygit and browse keys are bound only when named. A key that cannot act says why in a tmux message and exits 0, so it never ends in silence or in tmux's raw error screen: outside a repository, with no branch, without `lazygit`, `gh` or `glab`, with a remote that is neither GitHub nor GitLab, or when the provider tool fails. `checkout` returns git's own status.
- A key set to `off` binds nothing. Only the default menu key is skipped when someone else holds it, and `doctor` names it; a key the person names is bound whoever holds it, and when it equals the default menu key the default menu key is left unbound and `doctor` names that as well.
- A setting `apply` got from the command line or the environment rides, as an option, on every key and every status call; `GIT_REVAMPED_CARRIED` lists the ones that ride. The daemon inherits the environment of the `apply` that started it.

## Domain rules

- The branch comes from the header of `git status -b --porcelain`, in the status segment, and from `git rev-parse --abbrev-ref HEAD` in `branch`, so `branch` prints nothing for a repository with no commit where the status shows its branch. A detached HEAD shows the short hash and the nearest tag, or `HEAD` while the hash cannot be read.
- Branch, tag and upstream names have every `#` doubled before they reach the status line, so a name such as `fix/#(cmd)` shows literally. The branch is cut by characters, to `@git_revamped_max_branch` characters followed by three dots, and a length that is not a number means 25.
- The edited files are the lines of `git diff --numstat`, the unstaged ones, with the lines added and removed summed; a binary file adds none. Staged files are counted separately, from the porcelain lines whose first column is one of `M`, `A`, `D`, `R` or `C` and that are not in conflict. A conflict is `UU`, `AA`, `DD` or any line with a `U`. Untracked is `??`.
- The operation in progress is read from the git folder: `rebase-merge` with `msgnum` and `end`, `rebase-apply` with `next` and `last` and the `applying` file for an am, then `MERGE_HEAD`, `CHERRY_PICK_HEAD`, `REVERT_HEAD` and `BISECT_LOG`. A step that is not a number is left out.
- A linked worktree is a git folder whose path holds `/worktrees/`. The age of the last commit is in whole minutes under an hour, hours under a day, else days.
- The provider is `github` when `remote.origin.url` holds `github.com` and `gitlab` when it holds `gitlab.com`; otherwise the host of the url is resolved with `ssh -G`, and the same test runs on its `hostname`. `browse` and `doctor` read the url only, without the alias.
- On GitHub the account is the login in a noreply `user.email`, the part after a `+` when there is one, then the pair of `@git_revamped_gh_accounts` for the owner, then the active `gh` account; the token comes from `gh auth token --user` and goes only to the calls of that segment through `GH_TOKEN`.
- GitHub counts `gh pr list`, the `needsReview` of `gh pr status`, `gh issue list --assignee @me`, and the same issues that carry the `bug` label, which leave the issue count. GitLab counts the lines that start with `!` or `#` of `glab mr list`, `glab mr list --reviewer=@me` and `glab issue list`, in pages of 100 up to 10 pages, and shows a bug count of 0. The CI status is `fail` when any check failed, else `pending` when any is pending, else `pass`, and for GitLab it is read from the words of `glab ci status`.
- A flag is a segment that is an icon alone: the worktree and the clean flag. A flag whose icon is `off` is left out, a count whose icon is `off` shows the value alone, and a CI status whose icon and word are both `off` is left out. The colours and styles are not texts, and print `off` as given; `@git_revamped_reset` is the exception, where `off` closes nothing.
- A branch name with a space cannot exist, and a folder name may hold anything: the folder is passed to tmux with every `#` doubled where tmux expands formats, and as a quoted word where a shell reads it.

## Release

- `GIT_REVAMPED_VERSION` in [`lib/core.sh`](lib/core.sh) holds the version. Nobody edits it by hand.
- After a green `ci` run on `main`, [`release.yml`](.github/workflows/release.yml) runs semantic-release: a `feat` or `fix` since the last tag publishes a release, [`set-version.sh`](.github/scripts/set-version.sh) stamps the constant, and the notes go into [`CHANGELOG.md`](CHANGELOG.md).

## Gaps against FAMILY.md

As of 2026-12-17:

- No screen records the medium and compact forms a narrower client draws yet.
- The screens are written and not recorded: `screens/*.png` and `screens/hero.gif` do not exist until `make screens` runs, so the README gallery shows nothing yet.
- The 100 percent bashcov gate of `lib/git.sh` and `bin/git-revamped` is unmeasured, because `make coverage` has not run. The suites are written to reach every line.
- The suites ran on macOS under `dash`, `/bin/bash`, `/bin/bash --posix` and `/bin/zsh`, and in the Ubuntu container under `dash`. Homebrew's bash and zsh, bash and zsh on Linux, the three Linux toolsets other than the container's default, and the macOS toolsets other than the one on the author's PATH have not run.
- A provider call that times out ends only the tool it started, not the processes that tool started.
- A person who gives the lazygit key and the browse key the same key gets the browse action; only a clash with the default menu key is detected and named.
- A provider call that fails with an error and no output shows its counts as 0, as the bash version did, where an empty segment would say more.
