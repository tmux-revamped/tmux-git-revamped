#!/usr/bin/env bash

# shellcheck source=test/helpers.bash
source "${BATS_TEST_DIRNAME:-.}/helpers.bash"
# shellcheck source=test/git_repo_helpers.bash
source "${BATS_TEST_DIRNAME:-.}/git_repo_helpers.bash"
# shellcheck source=test/tmux_helpers.bash
source "${BATS_TEST_DIRNAME:-.}/tmux_helpers.bash"

git_setup() {
  local name
  for name in $(compgen -v GIT_REVAMPED_); do
    unset "${name}"
  done
  unset KODOUGU_THEME KODOUGU_ACCENT NO_COLOR BASH_ENV
  ROOT="$(cd "${REVAMPED_TESTS_DIR}/.." && pwd)"
  STUBS="${BATS_TEST_TMPDIR}/stubs"
  WORK="${BATS_TEST_TMPDIR}/work"
  mkdir -p "${STUBS}"
  git_identity
  PATH="${STUBS}:${PATH}"
  export PATH
  mkdir -p "${WORK}/plain"
  cd "${WORK}/plain" || return 1
  setup_tmux_server
  export TMUX="${TMUX_SOCKET},1,0"
}

git_teardown() {
  local daemon
  daemon=$(tmux show-option -gqv @git_revamped_ticker_pid 2>/dev/null) || daemon=""
  if [[ "${daemon}" =~ ^[0-9]+$ ]]; then
    kill "${daemon}" 2>/dev/null || :
  fi
  command tmux -S "${TMUX_SOCKET}-host" kill-server 2>/dev/null || :
  rm -f "${TMUX_SOCKET}-host"
  teardown_tmux_server
}

tool() {
  run ${REVAMPED_TEST_SHELL:-sh} "${ROOT}/bin/git-revamped" "$@"
}

stand_in_tmux() {
  REVAMPED_TEST_TMUX_DIR="$(mktemp -d "${BATS_TEST_TMPDIR}/tmux-store.XXXXXX")"
  REVAMPED_TEST_TMUX_LOG="${REVAMPED_TEST_TMUX_DIR}.log"
  : >"${REVAMPED_TEST_TMUX_LOG}"
  export REVAMPED_TEST_TMUX_DIR REVAMPED_TEST_TMUX_LOG
}

with_stand_in_tmux() {
  PATH="${REVAMPED_TESTS_DIR}/bin:${PATH}" REVAMPED_TEST_SHELL="env -u BASH_FUNC_tmux%% ${REVAMPED_TEST_SHELL:-sh}" "$@"
}

hide_tools() {
  local farm="${BATS_TEST_TMPDIR}/farm" folder name
  mkdir -p "${farm}"
  local IFS=:
  for folder in ${PATH}; do
    [[ -d "${folder}" ]] || continue
    [[ "${folder}" == "${STUBS}" ]] && continue
    ln -s "${folder}"/* "${farm}/" 2>/dev/null || :
  done
  unset IFS
  for name in "$@"; do
    rm -f "${farm:?}/${name}"
  done
  PATH="${STUBS}:${farm}"
  export PATH
}

wait_for() {
  local delay
  for delay in 0.01 0.02 0.05 0.1 0.1 0.2 0.2 0.5 0.5 1 1 1 2 2; do
    "$@" && return 0
    sleep "${delay}"
  done
  "$@" && return 0
  tmux show-options -g | grep git_revamped | cut -c1-160 || :
  return 1
}

option() {
  tmux set-option -g "@git_revamped_$1" "$2"
}

held() {
  tmux show-option -gqv "@git_revamped_$1"
}

show() {
  tool show "${1:-${REPO}}"
}

key_of() {
  local sum crc size
  sum="$(cksum < <(printf '%s' "$1"))"
  read -r crc size _ <<<"${sum}"
  printf 'status_%s_%s' "${crc}" "${size}"
}

cached() {
  local key
  key="$(key_of "$1")"
  tmux show-option -gqv "@git_revamped_${key}"
}

cache_filled() {
  local actual
  actual="$(cached "$1")"
  [[ -n "${actual}" ]]
}

cache_is() {
  local actual
  actual="$(cached "$1")"
  [[ "${actual}" == "$2" ]]
}

held_is() {
  local actual
  actual="$(held "$1")"
  [[ "${actual}" == "$2" ]]
}

held_filled() {
  local actual
  actual="$(held "$1")"
  [[ -n "${actual}" ]]
}

behind_count_is() {
  local actual
  actual="$(git -C "$1" rev-list --count HEAD..origin/main)"
  [[ "${actual}" == "$2" ]]
}

pane_value() {
  tmux show-option -pqv -t "$1" "@git_revamped_out_$2"
}

host_shows() {
  local screen
  screen=$(command tmux -S "${TMUX_SOCKET}-host" capture-pane -p -t host)
  [[ "${screen}" == *"$1"* ]]
}

host_lacks() {
  ! host_shows "$1"
}

said() {
  local messages
  messages=$(tmux show-messages)
  [[ "${messages}" == *"git-revamped: $1"* ]]
}

attached() {
  local clients
  clients=$(tmux list-clients -F x 2>/dev/null)
  [[ -n "${clients}" ]]
}

press() {
  local key
  for key in "$@"; do
    command tmux -S "${TMUX_SOCKET}-host" send-keys -t host "${key}"
  done
}

attach_client() {
  tmux set-option -g default-command "env PS1='$ ' sh"
  tmux respawn-pane -k -c "${1//#/##}" -t test:0.0 "env PS1='$ ' sh"
  tmux set-environment -g PATH "${PATH}"
  tmux set-environment -g GH_CALLS "${GH_CALLS:-/dev/null}"
  command tmux -S "${TMUX_SOCKET}-host" -f /dev/null new-session -d -s host -x 120 -y 40 \
    "env -u TMUX TERM=xterm-256color tmux -u -S '${TMUX_SOCKET}' attach-session -t test"
  wait_for attached
}

pane_in() {
  tmux new-window -d -c "${1//#/##}" -P -F '#{pane_id}'
}

load_plugin() {
  local quoted
  quoted=$(printf '%s' "${1:-${ROOT}}" | sed "s/'/'\\\\''/g")
  tmux run-shell "'${quoted}/git-revamped.tmux'"
}
