# shellcheck shell=bash

_git_revamped_reply() {
  local words
  words=$(compgen "$@") || :
  IFS=$'\n' read -r -d '' -a COMPREPLY <<<"${words}" || :
}

_git_revamped() {
  local cur prev first branches
  cur="${COMP_WORDS[COMP_CWORD]}"
  prev="${COMP_WORDS[COMP_CWORD - 1]}"
  first="${COMP_WORDS[1]:-}"

  case "${prev}" in
  --theme)
    _git_revamped_reply -W "kodougu catppuccin-mocha catppuccin-latte dracula nord gruvbox tokyo-night mono" -- "${cur}" || :
    return
    ;;
  --render)
    _git_revamped_reply -W "jobs options" -- "${cur}" || :
    return
    ;;
  --untracked)
    _git_revamped_reply -W "0 1" -- "${cur}" || :
    return
    ;;
  --staged)
    _git_revamped_reply -W "0 1" -- "${cur}" || :
    return
    ;;
  --conflict)
    _git_revamped_reply -W "0 1" -- "${cur}" || :
    return
    ;;
  --state)
    _git_revamped_reply -W "0 1" -- "${cur}" || :
    return
    ;;
  --stash)
    _git_revamped_reply -W "0 1" -- "${cur}" || :
    return
    ;;
  --ahead-behind)
    _git_revamped_reply -W "0 1" -- "${cur}" || :
    return
    ;;
  --upstream)
    _git_revamped_reply -W "0 1" -- "${cur}" || :
    return
    ;;
  --worktree)
    _git_revamped_reply -W "0 1" -- "${cur}" || :
    return
    ;;
  --submodule)
    _git_revamped_reply -W "0 1" -- "${cur}" || :
    return
    ;;
  --last-commit)
    _git_revamped_reply -W "0 1" -- "${cur}" || :
    return
    ;;
  --clean)
    _git_revamped_reply -W "0 1" -- "${cur}" || :
    return
    ;;
  --autofetch)
    _git_revamped_reply -W "0 1" -- "${cur}" || :
    return
    ;;
  --web)
    _git_revamped_reply -W "0 1" -- "${cur}" || :
    return
    ;;
  --web-zero)
    _git_revamped_reply -W "0 1" -- "${cur}" || :
    return
    ;;
  --ci)
    _git_revamped_reply -W "0 1" -- "${cur}" || :
    return
    ;;
  --icons)
    _git_revamped_reply -W "ascii nerd" -- "${cur}" || :
    return
    ;;
  --key-menu | --key-lazygit | --key-browse | --medium | --compact | --interval | --max-branch | --base-branch | --autofetch-interval | --web-interval | --gh-accounts | --before | --after | --reset | --branch-color | --branch-icon | --changed-color | --changed-icon | --insertions-color | --insertions-icon | --deletions-color | --deletions-icon | --untracked-color | --untracked-icon | --staged-color | --staged-icon | --conflict-color | --conflict-icon | --state-color | --state-icon | --stash-color | --stash-icon | --ahead-color | --ahead-icon | --behind-color | --behind-icon | --commit-color | --commit-icon | --pr-color | --pr-icon | --review-color | --review-icon | --issue-color | --issue-icon | --bug-color | --bug-icon | --upstream-color | --upstream-icon | --noupstream-color | --noupstream-icon | --divergence-color | --divergence-icon | --worktree-color | --worktree-icon | --submodule-color | --submodule-icon | --clean-color | --clean-icon | --ci-pass-color | --ci-pass-icon | --ci-pass-label | --ci-fail-color | --ci-fail-icon | --ci-fail-label | --ci-pending-color | --ci-pending-icon | --ci-pending-label)
    return
    ;;
  *) ;;
  esac

  case "${first}" in
  status | branch | show | refresh | menu | lazygit | browse | doctor)
    [[ "${COMP_CWORD}" -eq 2 ]] && _git_revamped_reply -d -- "${cur}" || :
    return
    ;;
  checkout)
    case "${COMP_CWORD}" in
    2) _git_revamped_reply -d -- "${cur}" || : ;;
    3)
      branches=$(git -C "${COMP_WORDS[2]}" for-each-ref --format="%(refname:short)" refs/heads/ 2>/dev/null) || branches=""
      _git_revamped_reply -W "${branches}" -- "${cur}" || :
      ;;
    *) ;;
    esac
    return
    ;;
  list)
    _git_revamped_reply -W "--json" -- "${cur}" || :
    return
    ;;
  *) ;;
  esac

  _git_revamped_reply -W "apply list status branch show refresh menu checkout lazygit browse daemon doctor version help --json --theme --key-menu --key-lazygit --key-browse --render --medium --compact --interval --max-branch --untracked --staged --conflict --state --stash --ahead-behind --upstream --base-branch --worktree --submodule --last-commit --clean --autofetch --autofetch-interval --web --web-interval --web-zero --ci --gh-accounts --before --after --reset --icons --branch-color --branch-icon --changed-color --changed-icon --insertions-color --insertions-icon --deletions-color --deletions-icon --untracked-color --untracked-icon --staged-color --staged-icon --conflict-color --conflict-icon --state-color --state-icon --stash-color --stash-icon --ahead-color --ahead-icon --behind-color --behind-icon --commit-color --commit-icon --pr-color --pr-icon --review-color --review-icon --issue-color --issue-icon --bug-color --bug-icon --upstream-color --upstream-icon --noupstream-color --noupstream-icon --divergence-color --divergence-icon --worktree-color --worktree-icon --submodule-color --submodule-icon --clean-color --clean-icon --ci-pass-color --ci-pass-icon --ci-pass-label --ci-fail-color --ci-fail-icon --ci-fail-label --ci-pending-color --ci-pending-icon --ci-pending-label" -- "${cur}" || :
}

complete -F _git_revamped git-revamped
