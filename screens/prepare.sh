#!/bin/sh
set -eu

: "${SCREENS_REPO:?}"
demo=/Users/Shared/demo
rm -rf "${demo}"
mkdir -p "${demo}/home" "${demo}/bin" "${demo}/work" "${demo}/tmux-git-revamped"
cp -Rpf "${SCREENS_REPO}/bin" "${SCREENS_REPO}/lib" "${SCREENS_REPO}/git-revamped.tmux" "${demo}/tmux-git-revamped/"
for tool in tmux gum git awk sed; do
  tool_path=$(command -v "${tool}")
  ln -s "${tool_path}" "${demo}/bin/${tool}"
done

cat >"${demo}/home/.gitconfig" <<'CONFIG'
[user]
	name = Demo
	email =
[init]
	defaultBranch = main
[protocol "file"]
	allow = always
[advice]
	detachedHead = false
CONFIG

export HOME="${demo}/home" GIT_CONFIG_GLOBAL="${demo}/home/.gitconfig" GIT_CONFIG_SYSTEM=/dev/null
now=$(date +%s)
own=https://github.com/tmux-revamped/tmux-git-revamped

commit() {
  printf '%s\n' "$3" >"$1/$2"
  git -C "$1" add -- "$2"
  GIT_AUTHOR_DATE="${4:-${now}} +0000" GIT_COMMITTER_DATE="${4:-${now}} +0000" git -C "$1" commit -q -m "chore: $2"
}

fresh() {
  mkdir -p "${demo}/work/$1"
  git -C "${demo}/work/$1" init -q
}

app="${demo}/work/app"
fresh app
commit "${app}" README.md "one" $((now - 86400))
commit "${app}" main.c "int main(void) { return 0; }" $((now - 86400))
printf 'two\nthree\n' >"${app}/README.md"
git -C "${app}" add README.md
GIT_AUTHOR_DATE="$((now - 9000)) +0000" GIT_COMMITTER_DATE="$((now - 9000)) +0000" git -C "${app}" commit -q -m "chore: docs"
git -C "${app}" remote add origin "${own}"
git -C "${app}" branch feature/login
git -C "${app}" branch fix/billing
git -C "${app}" checkout -q -b side main~1
commit "${app}" side.c "side" $((now - 80000))
side=$(git -C "${app}" rev-parse HEAD)
git -C "${app}" checkout -q main
git -C "${app}" update-ref refs/remotes/origin/main "${side}"
git -C "${app}" branch -q -D side
git -C "${app}" branch --set-upstream-to=origin/main main >/dev/null
printf 'stashed\n' >"${app}/main.c"
git -C "${app}" stash -q
printf 'int main(void) {\n  puts("hi");\n  return 0;\n}\n' >"${app}/main.c"
printf 'two\nthree\nfour\n' >"${app}/README.md"
printf 'new\n' >"${app}/staged.txt"
git -C "${app}" add staged.txt
: >"${app}/notes.txt"
: >"${app}/ideas.txt"
: >"${app}/scratch.txt"

fresh clean
commit "${demo}/work/clean" README.md "clean" $((now - 3000))
git -C "${demo}/work/clean" remote add origin "${own}"
git -C "${demo}/work/clean" branch feature/login
git -C "${demo}/work/clean" branch fix/billing

fresh merge
merge="${demo}/work/merge"
commit "${merge}" file.txt base $((now - 5000))
git -C "${merge}" checkout -q -b topic
commit "${merge}" file.txt topic $((now - 4000))
git -C "${merge}" checkout -q main
commit "${merge}" file.txt mainline $((now - 3000))
git -C "${merge}" merge topic >/dev/null 2>&1 || :

fresh rebase
rebase="${demo}/work/rebase"
commit "${rebase}" file.txt base $((now - 5000))
git -C "${rebase}" checkout -q -b topic
commit "${rebase}" file.txt topic $((now - 4000))
git -C "${rebase}" checkout -q main
commit "${rebase}" file.txt mainline $((now - 3000))
git -C "${rebase}" checkout -q topic
git -C "${rebase}" rebase main >/dev/null 2>&1 || :

fresh detached
detached="${demo}/work/detached"
commit "${detached}" README.md one $((now - 9000))
git -C "${detached}" tag v1.4.0
commit "${detached}" README.md two $((now - 8000))
git -C "${detached}" checkout -q --detach

git -C "${app}" worktree add -q "${demo}/work/linked" -b linked >/dev/null 2>&1

fresh library
commit "${demo}/work/library" lib.c "lib" $((now - 9000))
fresh super
super="${demo}/work/super"
commit "${super}" README.md "super" $((now - 9000))
git -C "${super}" submodule add -q "${demo}/work/library" vendor >/dev/null 2>&1
git -C "${super}" commit -q -m "chore: vendor"
GIT_AUTHOR_DATE="${now} +0000" GIT_COMMITTER_DATE="${now} +0000" git -C "${super}/vendor" commit -q --allow-empty -m "chore: moves"

fresh long
git -C "${demo}/work/long" checkout -q -b feature/an-extremely-long-branch-name-for-the-status-line
commit "${demo}/work/long" README.md long $((now - 2000))

fresh hash
git -C "${demo}/work/hash" checkout -q -b 'fix/#(cmd)'
commit "${demo}/work/hash" README.md hash $((now - 2000))

fresh gitlab
git -C "${demo}/work/gitlab" remote add origin https://gitlab.com/gitlab-org/cli.git
commit "${demo}/work/gitlab" README.md gitlab $((now - 2000))

git init -q --bare "${demo}/remote.git"
fresh mirror
mirror="${demo}/work/mirror"
commit "${mirror}" README.md mirror $((now - 2000))
git -C "${mirror}" remote add origin "${demo}/remote.git"
git -C "${mirror}" push -q -u origin main
git clone -q "${demo}/remote.git" "${demo}/other"

mkdir -p "${demo}/work/plain"

cat >"${demo}/bin/push-remote-change" <<'PUSH'
#!/bin/sh
export HOME=/Users/Shared/demo/home GIT_CONFIG_GLOBAL=/Users/Shared/demo/home/.gitconfig GIT_CONFIG_SYSTEM=/dev/null
cd /Users/Shared/demo/other
printf 'more\n' >>remote.txt
git add remote.txt
git commit -q -m "chore: remote work"
git push -q origin main
PUSH

cat >"${demo}/bin/gh" <<'GITHUB'
#!/bin/sh
demo=/Users/Shared/demo
count() {
  if [ -f "${demo}/zero" ]; then
    printf '0\n'
  elif [ "${GH_TOKEN:-}" = token-work ]; then
    printf '%s\n' "$2"
  else
    printf '%s\n' "$1"
  fi
}
case "$*" in
--version) printf 'gh version 2.65.0 (2026-01-01)\n' ;;
"auth token --user "*) printf 'token-%s\n' "$4" ;;
"pr list"*) count 4 11 ;;
"pr status"*) count 2 5 ;;
"issue list"*labels*) count 2 3 ;;
"issue list"*) count 6 9 ;;
"pr checks"*) cat "${demo}/ci" 2>/dev/null || printf 'pass\n' ;;
browse)
  if [ -f "${demo}/browse-fails" ]; then exit 1; fi
  printf 'gh browse opened the repository page\n' >"${demo}/browsed"
  ;;
*) exit 1 ;;
esac
GITHUB

cat >"${demo}/bin/glab" <<'GITLAB'
#!/bin/sh
lines() {
  i=1
  while [ "${i}" -le "$2" ]; do
    printf '%s%s title\n' "$1" "${i}"
    i=$((i + 1))
  done
}
case "$*" in
--version) printf 'glab 1.50.0 (2026-01-01)\n' ;;
"mr list --per-page 100 --page 1") lines '!' 3 ;;
"mr list --reviewer=@me --per-page 100 --page 1") lines '!' 1 ;;
"issue list --per-page 100 --page 1") lines '#' 5 ;;
"ci status") printf 'Pipeline: running\n' ;;
*) exit 1 ;;
esac
GITLAB

cat >"${demo}/bin/lazygit" <<'LAZY'
#!/bin/sh
if [ "${1:-}" = --version ]; then
  printf 'commit=0000000, build date=2026-01-01, build source=binaryRelease, version=0.44.1, os=darwin, arch=arm64, git version=2.50.0\n'
  exit 0
fi
printf '\033[H\033[2J'
printf 'lazygit\n\n'
printf 'Status   %s\n' "$(pwd -P | sed 's#.*/##')"
printf 'Files    README.md  main.c  notes.txt\n'
printf 'Branches main  feature/login  fix/billing\n\n'
printf 'press q to quit\n'
stty -icanon -echo
while key=$(dd bs=1 count=1 2>/dev/null); do
  [ -n "${key}" ] || exit 0
  [ "${key}" != q ] || exit 0
done
LAZY

chmod +x "${demo}/bin/push-remote-change" "${demo}/bin/gh" "${demo}/bin/glab" "${demo}/bin/lazygit"
printf 'pass\n' >"${demo}/ci"
