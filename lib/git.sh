#!/bin/sh

[ -n "${GIT_REVAMPED_GIT_LOADED:-}" ] && return 0
GIT_REVAMPED_GIT_LOADED=1

# shellcheck source=SCRIPTDIR/../lib/state.sh
. "${REVAMPED_LIB:?}/state.sh"
# shellcheck source=SCRIPTDIR/../lib/platform.sh
. "${REVAMPED_LIB}/platform.sh"
# shellcheck source=SCRIPTDIR/../lib/command.sh
. "${REVAMPED_LIB}/command.sh"
# shellcheck source=SCRIPTDIR/../lib/cache.sh
. "${REVAMPED_LIB}/cache.sh"
# shellcheck source=SCRIPTDIR/../lib/publish.sh
. "${REVAMPED_LIB}/publish.sh"
# shellcheck source=SCRIPTDIR/../lib/ticker.sh
. "${REVAMPED_LIB}/ticker.sh"

git_revamped_format() {
  printf '%s\n' "${GIT_REVAMPED_SETTINGS}" | awk -F '\t' -v key="$1" '
    { printf "%s#{@git_revamped_%s}", (NR > 1 ? "\t" : ""), $1 }
    END {
      printf "\t#{@git_revamped_published}"
      printf "\t#{@git_revamped_%s}\t#{@git_revamped_%s_ts}\t#{@git_revamped_%s_lock}\t#{@git_revamped_%s_lock_ts}", key, key, key, key
      printf "\t#{@git_revamped_web_%s}\t#{@git_revamped_web_%s_ts}\t#{@git_revamped_web_%s_lock}\t#{@git_revamped_web_%s_lock_ts}", key, key, key, key
      printf "\t#{@git_revamped_fetch_%s}", key
      printf "\t#{@git_revamped_%s_medium}\t#{@git_revamped_%s_compact}", key, key
      printf "\t#{@revamped_breakpoints}"
    }
  '
}

git_revamped_resolve() {
  git_revamped_resolve_rows="${GIT_REVAMPED_SETTINGS}" git_revamped_resolve_values="$1" awk -v live="${GIT_REVAMPED_LIVE}" "${REVAMPED_TMUX_CODEC}"'
    BEGIN {
      count = split(ENVIRON["git_revamped_resolve_rows"], rows, "\n")
      split(ENVIRON["git_revamped_resolve_values"], given, "\t")
      for (i = 1; i <= count; i++) {
        at = index(rows[i], "\t")
        if (at == 0) { at = length(rows[i]) + 1 }
        name[i] = substr(rows[i], 1, at - 1)
        value[i] = (given[i] != "") ? given[i] : revamped_encode(substr(rows[i], at + 1))
        key = "GIT_REVAMPED_" toupper(name[i])
        if (key in ENVIRON) { value[i] = revamped_encode(ENVIRON[key]) }
      }
      for (i = 1; i <= count; i++) { print name[i] "\t" value[i] }
      extra = split(live, state, " ")
      for (i = 1; i <= extra; i++) { print state[i] "\t" given[count + i] }
      print "breakpoints\t" given[count + extra + 1]
    }
  '
}

git_revamped_setting_rows() {
  git_revamped_setting_rows_format=$(git_revamped_format "${GIT_REVAMPED_KEY:-unkeyed}") || return
  git_revamped_setting_rows_live=$(revamped_tmux_fields "${git_revamped_setting_rows_format}") || return
  git_revamped_resolve "${git_revamped_setting_rows_live}"
}

git_revamped_load() {
  git_revamped_load_values=$(git_revamped_setting_rows) || return
  while IFS='	' read -r git_revamped_load_name git_revamped_load_value; do
    revamped_tmux_decode "${git_revamped_load_value}" || return
    eval "GIT_REVAMPED_S_${git_revamped_load_name}=\${REVAMPED_TMUX_VALUE}"
  done <<EOF
${git_revamped_load_values}
EOF
  revamped_tmux_unword "${GIT_REVAMPED_S_cache}" || return
  GIT_REVAMPED_S_cache="${REVAMPED_TMUX_VALUE}"
  revamped_tmux_unword "${GIT_REVAMPED_S_webcache}" || return
  GIT_REVAMPED_S_webcache="${REVAMPED_TMUX_VALUE}"
  revamped_tmux_unword "${GIT_REVAMPED_S_cache_medium}" || return
  GIT_REVAMPED_S_cache_medium="${REVAMPED_TMUX_VALUE}"
  revamped_tmux_unword "${GIT_REVAMPED_S_cache_compact}" || return
  GIT_REVAMPED_S_cache_compact="${REVAMPED_TMUX_VALUE}"
}

git_revamped_load_for() {
  GIT_REVAMPED_DIR="$1"
  git_revamped_key_of "$1" || return
  git_revamped_load
}

git_revamped_key_of() {
  git_revamped_key_of_text=$(printf '%s' "$1" | cksum) || return
  read -r git_revamped_key_of_sum git_revamped_key_of_size <<EOF || return
${git_revamped_key_of_text}
EOF
  GIT_REVAMPED_KEY="status_${git_revamped_key_of_sum}_${git_revamped_key_of_size}"
}

git_revamped_parse_version() {
  printf '%s\n' "$1" | sed -En 's/^tmux[ -]([a-z]+-)?([0-9]+\.[0-9]+).*/\2/p'
}

git_revamped_version_ge() {
  case "$1:$2" in
  *[!0-9.:]* | :* | *:) return 1 ;;
  *) ;;
  esac
  git_revamped_version_ge_have="${1%%.*}"
  git_revamped_version_ge_want="${2%%.*}"
  [ "${git_revamped_version_ge_have}" -gt "${git_revamped_version_ge_want}" ] && return 0
  [ "${git_revamped_version_ge_have}" -eq "${git_revamped_version_ge_want}" ] || return 1
  git_revamped_version_ge_have="${1#*.}"
  git_revamped_version_ge_want="${2#*.}"
  [ "${git_revamped_version_ge_have%%.*}" -ge "${git_revamped_version_ge_want%%.*}" ]
}

git_revamped_version() {
  git_revamped_version_raw=$(tmux -V 2>/dev/null) || git_revamped_version_raw=""
  GIT_REVAMPED_TMUX=$(git_revamped_parse_version "${git_revamped_version_raw}")
}

git_revamped_now() {
  GIT_REVAMPED_NOW=$(revamped_cache_now)
}

git_revamped_number() {
  GIT_REVAMPED_NUMBER="$1"
  revamped_cache_is_number "$1" || GIT_REVAMPED_NUMBER="$2"
}

git_revamped_replace() {
  revamped_publish_replace '#' '##' "$1"
  GIT_REVAMPED_DOUBLED="${revamped_publish_replace_out}"
}

git_revamped_cut() {
  revamped_publish_count "$1"
  git_revamped_number "$2" "${GIT_REVAMPED_DEFAULT_MAX_BRANCH}"
  GIT_REVAMPED_OUT="$1"
  [ "${revamped_publish_count_out}" -gt "${GIT_REVAMPED_NUMBER}" ] || return 0
  git_revamped_cut_rest="$1" git_revamped_cut_chars=0 GIT_REVAMPED_OUT=""
  git_revamped_cut_locale="${LC_ALL-}" git_revamped_cut_set="${LC_ALL+set}"
  LC_ALL=C
  while [ -n "${git_revamped_cut_rest}" ]; do
    git_revamped_cut_tail="${git_revamped_cut_rest#?}"
    git_revamped_cut_byte="${git_revamped_cut_rest%"${git_revamped_cut_tail}"}"
    case "${REVAMPED_PUBLISH_CONTINUATION}" in
    *"${git_revamped_cut_byte}"*) : ;;
    *)
      [ "${git_revamped_cut_chars}" -lt "${GIT_REVAMPED_NUMBER}" ] || break
      git_revamped_cut_chars=$((git_revamped_cut_chars + 1))
      ;;
    esac
    GIT_REVAMPED_OUT="${GIT_REVAMPED_OUT}${git_revamped_cut_byte}"
    git_revamped_cut_rest="${git_revamped_cut_tail}"
  done
  if [ "${git_revamped_cut_set}" = set ]; then
    LC_ALL="${git_revamped_cut_locale}"
  else
    unset LC_ALL
  fi
  GIT_REVAMPED_OUT="${GIT_REVAMPED_OUT}${3-...}"
}

git_revamped_short_branch() {
  git_revamped_number "${GIT_REVAMPED_S_max_branch}" "${GIT_REVAMPED_DEFAULT_MAX_BRANCH}"
  git_revamped_short_branch_limit="${GIT_REVAMPED_NUMBER}"
  [ "${git_revamped_short_branch_limit}" -le "${GIT_REVAMPED_COMPACT_BRANCH}" ] || git_revamped_short_branch_limit="${GIT_REVAMPED_COMPACT_BRANCH}"
  git_revamped_cut "$1" "${git_revamped_short_branch_limit}" ''
  git_revamped_replace "${GIT_REVAMPED_OUT}"
  GIT_REVAMPED_OUT="${GIT_REVAMPED_DOUBLED}"
}

git_revamped_off() {
  [ "${GIT_REVAMPED_OUT}" != off ] || GIT_REVAMPED_OUT=""
}

git_revamped_wrap() {
  [ -n "${GIT_REVAMPED_OUT}" ] || return 0
  GIT_REVAMPED_OUT="${GIT_REVAMPED_S_before}${GIT_REVAMPED_OUT}${GIT_REVAMPED_S_after}"
}

git_revamped_reset() {
  GIT_REVAMPED_OUT="${GIT_REVAMPED_S_reset}"
  git_revamped_off
}

git_revamped_relative() {
  GIT_REVAMPED_OUT=""
  revamped_cache_is_number "$1" || return 0
  revamped_cache_is_number "$2" || return 0
  git_revamped_relative_span=$(($1 - $2))
  [ "${git_revamped_relative_span}" -ge 0 ] || git_revamped_relative_span=0
  if [ "${git_revamped_relative_span}" -lt 3600 ]; then
    GIT_REVAMPED_OUT="$((git_revamped_relative_span / 60))m"
  elif [ "${git_revamped_relative_span}" -lt 86400 ]; then
    GIT_REVAMPED_OUT="$((git_revamped_relative_span / 3600))h"
  else
    GIT_REVAMPED_OUT="$((git_revamped_relative_span / 86400))d"
  fi
}

git_revamped_git() {
  git_revamped_git_dir="$1"
  shift
  git -C "${git_revamped_git_dir}" --no-optional-locks "$@" 2>/dev/null
}

git_revamped_read() {
  git_revamped_read_dir="$1"
  shift
  GIT_REVAMPED_TEXT=$(git_revamped_git "${git_revamped_read_dir}" "$@") || GIT_REVAMPED_TEXT=""
  [ -n "${GIT_REVAMPED_TEXT}" ]
}

git_revamped_is_repo() {
  git_revamped_git "$1" rev-parse --git-dir >/dev/null
}

git_revamped_gitdir() {
  git_revamped_read "$1" rev-parse --absolute-git-dir || :
  GIT_REVAMPED_V_gitdir="${GIT_REVAMPED_TEXT}"
}

git_revamped_parse_header() {
  GIT_REVAMPED_V_branch="" GIT_REVAMPED_V_upstream="" GIT_REVAMPED_V_ahead=0 GIT_REVAMPED_V_behind=0
  case "$1" in
  "## "*) git_revamped_parse_header_rest="${1#"## "}" ;;
  *) return 0 ;;
  esac
  case "${git_revamped_parse_header_rest}" in
  "No commits yet on "*) git_revamped_parse_header_rest="${git_revamped_parse_header_rest#"No commits yet on "}" ;;
  "Initial commit on "*) git_revamped_parse_header_rest="${git_revamped_parse_header_rest#"Initial commit on "}" ;;
  *) ;;
  esac
  git_revamped_parse_header_name="${git_revamped_parse_header_rest%%"..."*}"
  GIT_REVAMPED_V_branch="${git_revamped_parse_header_name%% *}"
  case "${git_revamped_parse_header_rest}" in
  *"..."*)
    git_revamped_parse_header_up="${git_revamped_parse_header_rest#*"..."}"
    GIT_REVAMPED_V_upstream="${git_revamped_parse_header_up%% *}"
    ;;
  *) ;;
  esac
  git_revamped_parse_header_count "$1" "[ahead " ahead
  git_revamped_parse_header_count "$1" "behind " behind
}

git_revamped_parse_header_count() {
  case "$1" in
  *"$2"[0-9]*) ;;
  *) return 0 ;;
  esac
  git_revamped_parse_header_tail="${1#*"$2"}"
  git_revamped_parse_header_digits="${git_revamped_parse_header_tail%%[!0-9]*}"
  IFS= read -r "GIT_REVAMPED_V_$3" <<EOF
${git_revamped_parse_header_digits}
EOF
}

git_revamped_porcelain_counts() {
  printf '%s\n' "$1" | LC_ALL=C awk '
    /^##/ { next }
    /^\?\?/ { untracked++; next }
    NF {
      modified++
      x = substr($0, 1, 1)
      y = substr($0, 2, 1)
      if (x == "U" || y == "U" || (x == "D" && y == "D") || (x == "A" && y == "A")) { conflict++ } else if (index("MADRC", x) > 0) { staged++ }
    }
    END { print modified + 0, untracked + 0, staged + 0, conflict + 0 }
  '
}

git_revamped_count_status() {
  git_revamped_count_status_text=$(git_revamped_porcelain_counts "${GIT_REVAMPED_V_status}")
  read -r GIT_REVAMPED_V_modified GIT_REVAMPED_V_untracked GIT_REVAMPED_V_staged GIT_REVAMPED_V_conflict <<EOF
${git_revamped_count_status_text}
EOF
}

git_revamped_diffstat() {
  git_revamped_diffstat_text=$(printf '%s\n' "$1" | awk -F '\t' 'NF == 0 { next } { c++; if ($1 ~ /^[0-9]+$/) { i += $1 } if ($2 ~ /^[0-9]+$/) { d += $2 } } END { print c + 0, i + 0, d + 0 }')
  read -r GIT_REVAMPED_V_changed GIT_REVAMPED_V_insertions GIT_REVAMPED_V_deletions <<EOF
${git_revamped_diffstat_text}
EOF
}

git_revamped_slurp() {
  GIT_REVAMPED_OUT=""
  [ -r "$1" ] || return 0
  read -r GIT_REVAMPED_OUT <"$1" || :
  GIT_REVAMPED_OUT=$(printf '%s' "${GIT_REVAMPED_OUT}" | tr -d ' ')
}

git_revamped_progress() {
  git_revamped_slurp "$1/$2"
  git_revamped_progress_now="${GIT_REVAMPED_OUT}"
  git_revamped_slurp "$1/$3"
  GIT_REVAMPED_SEG=""
  revamped_cache_is_number "${git_revamped_progress_now}" || return 0
  revamped_cache_is_number "${GIT_REVAMPED_OUT}" || return 0
  GIT_REVAMPED_SEG=" ${git_revamped_progress_now}/${GIT_REVAMPED_OUT}"
}

git_revamped_special() {
  GIT_REVAMPED_OUT=""
  if [ -d "$1/rebase-merge" ]; then
    git_revamped_progress "$1/rebase-merge" msgnum end
    GIT_REVAMPED_OUT="rebase${GIT_REVAMPED_SEG}"
  elif [ -d "$1/rebase-apply" ]; then
    git_revamped_progress "$1/rebase-apply" next last
    if [ -f "$1/rebase-apply/applying" ]; then
      GIT_REVAMPED_OUT="am${GIT_REVAMPED_SEG}"
    else
      GIT_REVAMPED_OUT="rebase${GIT_REVAMPED_SEG}"
    fi
  elif [ -f "$1/MERGE_HEAD" ]; then
    GIT_REVAMPED_OUT="merge"
  elif [ -f "$1/CHERRY_PICK_HEAD" ]; then
    GIT_REVAMPED_OUT="cherry-pick"
  elif [ -f "$1/REVERT_HEAD" ]; then
    GIT_REVAMPED_OUT="revert"
  elif [ -f "$1/BISECT_LOG" ]; then
    GIT_REVAMPED_OUT="bisect"
  fi
}

git_revamped_nerd() {
  GIT_REVAMPED_OUT=""
  git_revamped_glyph "$1"
  [ -z "${GIT_REVAMPED_GLYPH}" ] || GIT_REVAMPED_OUT=$(printf '%b' "${GIT_REVAMPED_GLYPH}")
}

git_revamped_icon_of() {
  git_revamped_style "$1"
  GIT_REVAMPED_OUT="${GIT_REVAMPED_ICON}"
  git_revamped_off
  [ -z "${GIT_REVAMPED_ICON}" ] || return 0
  if [ "${GIT_REVAMPED_S_icons}" = nerd ]; then
    git_revamped_nerd "$1"
  else
    git_revamped_ascii "$1"
    GIT_REVAMPED_OUT="${GIT_REVAMPED_ICON}"
  fi
}

git_revamped_count() {
  git_revamped_icon_of "$1"
  git_revamped_count_icon="${GIT_REVAMPED_OUT}"
  git_revamped_reset
  if [ -n "${git_revamped_count_icon}" ]; then
    GIT_REVAMPED_SEG="${GIT_REVAMPED_COLOR}${git_revamped_count_icon} $2${GIT_REVAMPED_OUT}"
  else
    GIT_REVAMPED_SEG="${GIT_REVAMPED_COLOR}$2${GIT_REVAMPED_OUT}"
  fi
}

git_revamped_flag() {
  git_revamped_icon_of "$1"
  git_revamped_flag_icon="${GIT_REVAMPED_OUT}"
  GIT_REVAMPED_SEG=""
  [ -n "${git_revamped_flag_icon}" ] || return 0
  git_revamped_reset
  GIT_REVAMPED_SEG="${GIT_REVAMPED_COLOR}${git_revamped_flag_icon}${GIT_REVAMPED_OUT}"
}

git_revamped_branch_segment() {
  GIT_REVAMPED_OUT="${GIT_REVAMPED_S_branch_icon}"
  git_revamped_off
  git_revamped_branch_icon="${GIT_REVAMPED_OUT}"
  git_revamped_reset
  if [ -n "${git_revamped_branch_icon}" ]; then
    GIT_REVAMPED_SEG="${GIT_REVAMPED_S_branch_color}${git_revamped_branch_icon} $1${GIT_REVAMPED_OUT}"
  else
    GIT_REVAMPED_SEG="${GIT_REVAMPED_S_branch_color}$1${GIT_REVAMPED_OUT}"
  fi
}

git_revamped_ci_pick() {
  case "$1" in
  pass) GIT_REVAMPED_COLOR="${GIT_REVAMPED_S_ci_pass_color}" GIT_REVAMPED_ICON="${GIT_REVAMPED_S_ci_pass_icon}" GIT_REVAMPED_LABEL="${GIT_REVAMPED_S_ci_pass_label}" ;;
  fail) GIT_REVAMPED_COLOR="${GIT_REVAMPED_S_ci_fail_color}" GIT_REVAMPED_ICON="${GIT_REVAMPED_S_ci_fail_icon}" GIT_REVAMPED_LABEL="${GIT_REVAMPED_S_ci_fail_label}" ;;
  *) GIT_REVAMPED_COLOR="${GIT_REVAMPED_S_ci_pending_color}" GIT_REVAMPED_ICON="${GIT_REVAMPED_S_ci_pending_icon}" GIT_REVAMPED_LABEL="${GIT_REVAMPED_S_ci_pending_label}" ;;
  esac
}

git_revamped_ci_icon() {
  GIT_REVAMPED_OUT="${GIT_REVAMPED_ICON}"
  if [ -z "${GIT_REVAMPED_ICON}" ]; then
    GIT_REVAMPED_OUT="CI"
    [ "${GIT_REVAMPED_S_icons}" != nerd ] || git_revamped_nerd "ci_$1"
  fi
  git_revamped_off
}

git_revamped_ci_render() {
  git_revamped_ci_pick "$1"
  git_revamped_ci_render_color="${GIT_REVAMPED_COLOR}"
  git_revamped_ci_render_label="${GIT_REVAMPED_LABEL}"
  git_revamped_ci_icon "$1"
  git_revamped_ci_render_icon="${GIT_REVAMPED_OUT}"
  GIT_REVAMPED_OUT="${git_revamped_ci_render_label}"
  git_revamped_off
  git_revamped_ci_render_label="${GIT_REVAMPED_OUT}"
  git_revamped_reset
  GIT_REVAMPED_SEG=""
  [ -n "${git_revamped_ci_render_icon}${git_revamped_ci_render_label}" ] || return 0
  GIT_REVAMPED_SEG="${git_revamped_ci_render_color}${git_revamped_ci_render_icon}${git_revamped_ci_render_icon:+${git_revamped_ci_render_label:+ }}${git_revamped_ci_render_label}${GIT_REVAMPED_OUT}"
}

git_revamped_put() {
  git_revamped_count "$1" "$2"
  GIT_REVAMPED_BUILT="${GIT_REVAMPED_BUILT} ${GIT_REVAMPED_SEG}"
}

git_revamped_put_flag() {
  git_revamped_flag "$1"
  [ -z "${GIT_REVAMPED_SEG}" ] || GIT_REVAMPED_BUILT="${GIT_REVAMPED_BUILT} ${GIT_REVAMPED_SEG}"
}

git_revamped_positive() {
  revamped_cache_is_number "$1" || return 1
  [ "$1" -gt 0 ]
}

git_revamped_detached() {
  GIT_REVAMPED_OUT="HEAD"
  git_revamped_read "$1" rev-parse --short HEAD || return 0
  git_revamped_detached_sha="${GIT_REVAMPED_TEXT}"
  GIT_REVAMPED_OUT="${git_revamped_detached_sha}"
  git_revamped_read "$1" describe --tags --abbrev=0 || return 0
  GIT_REVAMPED_OUT="${git_revamped_detached_sha} ${GIT_REVAMPED_TEXT}"
}

git_revamped_build_head() {
  GIT_REVAMPED_OUT="${GIT_REVAMPED_V_branch}"
  GIT_REVAMPED_V_detached=0
  if [ "${GIT_REVAMPED_V_branch}" = HEAD ]; then
    GIT_REVAMPED_V_detached=1
    git_revamped_detached "$1"
  fi
  git_revamped_build_head_name="${GIT_REVAMPED_OUT}"
  git_revamped_cut "${GIT_REVAMPED_OUT}" "${GIT_REVAMPED_S_max_branch}"
  git_revamped_replace "${GIT_REVAMPED_OUT}"
  git_revamped_branch_segment "${GIT_REVAMPED_DOUBLED}"
  GIT_REVAMPED_BUILT="${GIT_REVAMPED_SEG}"
  git_revamped_short_branch "${git_revamped_build_head_name}"
  git_revamped_build_head_mark=""
  if [ "$((GIT_REVAMPED_V_modified + GIT_REVAMPED_V_untracked))" -gt 0 ]; then
    git_revamped_build_head_mark="${GIT_REVAMPED_DIRTY_MARK}"
  fi
  git_revamped_branch_segment "${GIT_REVAMPED_OUT}${git_revamped_build_head_mark}"
  GIT_REVAMPED_BUILT_COMPACT="${GIT_REVAMPED_SEG}"
}

git_revamped_build_upstream() {
  [ "${GIT_REVAMPED_S_upstream}" = 1 ] || return 0
  [ "${GIT_REVAMPED_V_detached}" = 0 ] || return 0
  if [ -n "${GIT_REVAMPED_V_upstream}" ]; then
    git_revamped_replace "${GIT_REVAMPED_V_upstream}"
    git_revamped_put upstream "${GIT_REVAMPED_DOUBLED}"
  else
    git_revamped_put noupstream local
  fi
}

git_revamped_build_changes() {
  GIT_REVAMPED_V_changed=0 GIT_REVAMPED_V_insertions=0 GIT_REVAMPED_V_deletions=0
  if [ "${GIT_REVAMPED_V_modified}" -gt 0 ]; then
    git_revamped_read "$1" diff --numstat || :
    git_revamped_diffstat "${GIT_REVAMPED_TEXT}"
  fi
  ! git_revamped_positive "${GIT_REVAMPED_V_changed}" || git_revamped_put changed "${GIT_REVAMPED_V_changed}"
  ! git_revamped_positive "${GIT_REVAMPED_V_insertions}" || git_revamped_put insertions "${GIT_REVAMPED_V_insertions}"
  ! git_revamped_positive "${GIT_REVAMPED_V_deletions}" || git_revamped_put deletions "${GIT_REVAMPED_V_deletions}"
}

git_revamped_build_counts() {
  if [ "${GIT_REVAMPED_S_untracked}" = 1 ] && [ "${GIT_REVAMPED_V_untracked}" -gt 0 ]; then
    git_revamped_put untracked "${GIT_REVAMPED_V_untracked}"
  fi
  if [ "${GIT_REVAMPED_S_staged}" = 1 ] && [ "${GIT_REVAMPED_V_staged}" -gt 0 ]; then
    git_revamped_put staged "${GIT_REVAMPED_V_staged}"
  fi
  if [ "${GIT_REVAMPED_S_conflict}" = 1 ] && [ "${GIT_REVAMPED_V_conflict}" -gt 0 ]; then
    git_revamped_put conflict "${GIT_REVAMPED_V_conflict}"
  fi
}

git_revamped_build_stash() {
  [ "${GIT_REVAMPED_S_stash}" = 1 ] || return 0
  git_revamped_stash_list=$(git_revamped_git "$1" stash list) || git_revamped_stash_list=""
  git_revamped_stash_text=$(printf '%s' "${git_revamped_stash_list}" | awk 'END { print NR }') || git_revamped_stash_text=0
  ! git_revamped_positive "${git_revamped_stash_text}" || git_revamped_put stash "${git_revamped_stash_text}"
}

git_revamped_build_ahead_behind() {
  [ "${GIT_REVAMPED_S_ahead_behind}" = 1 ] || return 0
  ! git_revamped_positive "${GIT_REVAMPED_V_ahead}" || git_revamped_put ahead "${GIT_REVAMPED_V_ahead}"
  ! git_revamped_positive "${GIT_REVAMPED_V_behind}" || git_revamped_put behind "${GIT_REVAMPED_V_behind}"
}

git_revamped_build_state() {
  if [ "${GIT_REVAMPED_S_state}" != 1 ] && [ "${GIT_REVAMPED_S_worktree}" != 1 ]; then
    return 0
  fi
  git_revamped_gitdir "$1"
  if [ "${GIT_REVAMPED_S_state}" = 1 ]; then
    git_revamped_special "${GIT_REVAMPED_V_gitdir}"
    [ -z "${GIT_REVAMPED_OUT}" ] || git_revamped_put state "${GIT_REVAMPED_OUT}"
  fi
  [ "${GIT_REVAMPED_S_worktree}" = 1 ] || return 0
  case "${GIT_REVAMPED_V_gitdir}" in
  */worktrees/*) git_revamped_put_flag worktree ;;
  *) ;;
  esac
}

git_revamped_build_base() {
  [ -n "${GIT_REVAMPED_S_base_branch}" ] || return 0
  git_revamped_read "$1" rev-list --count "${GIT_REVAMPED_S_base_branch}..HEAD" || :
  ! git_revamped_positive "${GIT_REVAMPED_TEXT}" || git_revamped_put divergence "${GIT_REVAMPED_TEXT}"
}

git_revamped_build_submodule() {
  [ "${GIT_REVAMPED_S_submodule}" = 1 ] || return 0
  git_revamped_read "$1" submodule status || :
  git_revamped_submodule_count=$(printf '%s\n' "${GIT_REVAMPED_TEXT}" | awk '/^\+/ { c++ } END { print c + 0 }')
  ! git_revamped_positive "${git_revamped_submodule_count}" || git_revamped_put submodule "${git_revamped_submodule_count}"
}

git_revamped_build_commit() {
  if [ "${GIT_REVAMPED_S_last_commit}" = 1 ]; then
    git_revamped_read "$1" log -1 --format=%ct || :
    git_revamped_now
    git_revamped_relative "${GIT_REVAMPED_NOW}" "${GIT_REVAMPED_TEXT}"
    [ -z "${GIT_REVAMPED_OUT}" ] || git_revamped_put commit "${GIT_REVAMPED_OUT}"
  fi
  [ "${GIT_REVAMPED_S_clean}" = 1 ] || return 0
  if [ "${GIT_REVAMPED_V_modified}" -eq 0 ] && [ "${GIT_REVAMPED_V_untracked}" -eq 0 ]; then
    git_revamped_put_flag clean
  fi
}

git_revamped_build() {
  GIT_REVAMPED_BUILT="" GIT_REVAMPED_BUILT_MEDIUM="" GIT_REVAMPED_BUILT_COMPACT=""
  git_revamped_read "$1" status -b --porcelain || return 0
  GIT_REVAMPED_V_status="${GIT_REVAMPED_TEXT}"
  IFS= read -r GIT_REVAMPED_V_header <<EOF
${GIT_REVAMPED_V_status}
EOF
  git_revamped_parse_header "${GIT_REVAMPED_V_header}"
  git_revamped_count_status
  git_revamped_build_head "$1"
  git_revamped_build_upstream
  git_revamped_build_changes "$1"
  git_revamped_build_counts
  git_revamped_build_stash "$1"
  git_revamped_build_ahead_behind
  git_revamped_build_state "$1"
  git_revamped_build_base "$1"
  git_revamped_build_submodule "$1"
  git_revamped_build_commit "$1"
  GIT_REVAMPED_BUILT_MEDIUM="${GIT_REVAMPED_BUILT}"
  [ "${GIT_REVAMPED_S_web}" != 1 ] || git_revamped_web_cached "$1"
}

git_revamped_style() {
  case "$1" in
  changed) GIT_REVAMPED_COLOR="${GIT_REVAMPED_S_changed_color}" GIT_REVAMPED_ICON="${GIT_REVAMPED_S_changed_icon}" ;;
  insertions) GIT_REVAMPED_COLOR="${GIT_REVAMPED_S_insertions_color}" GIT_REVAMPED_ICON="${GIT_REVAMPED_S_insertions_icon}" ;;
  deletions) GIT_REVAMPED_COLOR="${GIT_REVAMPED_S_deletions_color}" GIT_REVAMPED_ICON="${GIT_REVAMPED_S_deletions_icon}" ;;
  untracked) GIT_REVAMPED_COLOR="${GIT_REVAMPED_S_untracked_color}" GIT_REVAMPED_ICON="${GIT_REVAMPED_S_untracked_icon}" ;;
  staged) GIT_REVAMPED_COLOR="${GIT_REVAMPED_S_staged_color}" GIT_REVAMPED_ICON="${GIT_REVAMPED_S_staged_icon}" ;;
  conflict) GIT_REVAMPED_COLOR="${GIT_REVAMPED_S_conflict_color}" GIT_REVAMPED_ICON="${GIT_REVAMPED_S_conflict_icon}" ;;
  state) GIT_REVAMPED_COLOR="${GIT_REVAMPED_S_state_color}" GIT_REVAMPED_ICON="${GIT_REVAMPED_S_state_icon}" ;;
  stash) GIT_REVAMPED_COLOR="${GIT_REVAMPED_S_stash_color}" GIT_REVAMPED_ICON="${GIT_REVAMPED_S_stash_icon}" ;;
  ahead) GIT_REVAMPED_COLOR="${GIT_REVAMPED_S_ahead_color}" GIT_REVAMPED_ICON="${GIT_REVAMPED_S_ahead_icon}" ;;
  behind) GIT_REVAMPED_COLOR="${GIT_REVAMPED_S_behind_color}" GIT_REVAMPED_ICON="${GIT_REVAMPED_S_behind_icon}" ;;
  commit) GIT_REVAMPED_COLOR="${GIT_REVAMPED_S_commit_color}" GIT_REVAMPED_ICON="${GIT_REVAMPED_S_commit_icon}" ;;
  pr) GIT_REVAMPED_COLOR="${GIT_REVAMPED_S_pr_color}" GIT_REVAMPED_ICON="${GIT_REVAMPED_S_pr_icon}" ;;
  review) GIT_REVAMPED_COLOR="${GIT_REVAMPED_S_review_color}" GIT_REVAMPED_ICON="${GIT_REVAMPED_S_review_icon}" ;;
  issue) GIT_REVAMPED_COLOR="${GIT_REVAMPED_S_issue_color}" GIT_REVAMPED_ICON="${GIT_REVAMPED_S_issue_icon}" ;;
  bug) GIT_REVAMPED_COLOR="${GIT_REVAMPED_S_bug_color}" GIT_REVAMPED_ICON="${GIT_REVAMPED_S_bug_icon}" ;;
  upstream) GIT_REVAMPED_COLOR="${GIT_REVAMPED_S_upstream_color}" GIT_REVAMPED_ICON="${GIT_REVAMPED_S_upstream_icon}" ;;
  noupstream) GIT_REVAMPED_COLOR="${GIT_REVAMPED_S_noupstream_color}" GIT_REVAMPED_ICON="${GIT_REVAMPED_S_noupstream_icon}" ;;
  divergence) GIT_REVAMPED_COLOR="${GIT_REVAMPED_S_divergence_color}" GIT_REVAMPED_ICON="${GIT_REVAMPED_S_divergence_icon}" ;;
  worktree) GIT_REVAMPED_COLOR="${GIT_REVAMPED_S_worktree_color}" GIT_REVAMPED_ICON="${GIT_REVAMPED_S_worktree_icon}" ;;
  submodule) GIT_REVAMPED_COLOR="${GIT_REVAMPED_S_submodule_color}" GIT_REVAMPED_ICON="${GIT_REVAMPED_S_submodule_icon}" ;;
  clean) GIT_REVAMPED_COLOR="${GIT_REVAMPED_S_clean_color}" GIT_REVAMPED_ICON="${GIT_REVAMPED_S_clean_icon}" ;;
  *) GIT_REVAMPED_COLOR="" GIT_REVAMPED_ICON="" ;;
  esac
}

git_revamped_glyph() {
  case "$1" in
  changed) GIT_REVAMPED_GLYPH='\0357\0221\0231' ;;
  insertions) GIT_REVAMPED_GLYPH='\0357\0221\0227' ;;
  deletions) GIT_REVAMPED_GLYPH='\0357\0221\0230' ;;
  untracked) GIT_REVAMPED_GLYPH='\0363\0261\0200\0266' ;;
  staged) GIT_REVAMPED_GLYPH='\0363\0260\0204\0255' ;;
  conflict) GIT_REVAMPED_GLYPH='\0357\0220\0241' ;;
  state) GIT_REVAMPED_GLYPH='\0357\0220\0231' ;;
  stash) GIT_REVAMPED_GLYPH='\0363\0260\0200\0274' ;;
  ahead) GIT_REVAMPED_GLYPH='\0363\0260\0201\0235' ;;
  behind) GIT_REVAMPED_GLYPH='\0363\0260\0201\0205' ;;
  commit) GIT_REVAMPED_GLYPH='\0357\0221\0244' ;;
  pr) GIT_REVAMPED_GLYPH='\0357\0220\0207' ;;
  review) GIT_REVAMPED_GLYPH='\0357\0221\0201' ;;
  issue) GIT_REVAMPED_GLYPH='\0357\0220\0233' ;;
  bug) GIT_REVAMPED_GLYPH='\0357\0206\0210' ;;
  upstream) GIT_REVAMPED_GLYPH='\0357\0221\0277' ;;
  noupstream) GIT_REVAMPED_GLYPH='\0363\0260\0205\0244' ;;
  divergence) GIT_REVAMPED_GLYPH='\0363\0260\0223\0201' ;;
  worktree) GIT_REVAMPED_GLYPH='\0363\0260\0211\0225' ;;
  submodule) GIT_REVAMPED_GLYPH='\0357\0220\0224' ;;
  clean) GIT_REVAMPED_GLYPH='\0363\0260\0204\0254' ;;
  ci_pass) GIT_REVAMPED_GLYPH='\0363\0260\0227\0240' ;;
  ci_fail) GIT_REVAMPED_GLYPH='\0363\0260\0205\0231' ;;
  ci_pending) GIT_REVAMPED_GLYPH='\0363\0260\0205\0220' ;;
  *) GIT_REVAMPED_GLYPH='' ;;
  esac
}

git_revamped_ascii() {
  case "$1" in
  changed) GIT_REVAMPED_ICON='~' ;;
  insertions) GIT_REVAMPED_ICON='+' ;;
  deletions) GIT_REVAMPED_ICON='-' ;;
  untracked) GIT_REVAMPED_ICON='?' ;;
  staged) GIT_REVAMPED_ICON='S' ;;
  conflict) GIT_REVAMPED_ICON='!' ;;
  state) GIT_REVAMPED_ICON='' ;;
  stash) GIT_REVAMPED_ICON='$' ;;
  ahead) GIT_REVAMPED_ICON='^' ;;
  behind) GIT_REVAMPED_ICON='v' ;;
  commit) GIT_REVAMPED_ICON='@' ;;
  pr) GIT_REVAMPED_ICON='PR' ;;
  review) GIT_REVAMPED_ICON='R' ;;
  issue) GIT_REVAMPED_ICON='I' ;;
  bug) GIT_REVAMPED_ICON='B' ;;
  upstream) GIT_REVAMPED_ICON='->' ;;
  noupstream) GIT_REVAMPED_ICON='!' ;;
  divergence) GIT_REVAMPED_ICON='~>' ;;
  worktree) GIT_REVAMPED_ICON='wt' ;;
  submodule) GIT_REVAMPED_ICON='sub' ;;
  clean) GIT_REVAMPED_ICON='ok' ;;
  *) GIT_REVAMPED_ICON='' ;;
  esac
}

git_revamped_stale() {
  revamped_cache_is_number "$1" || return 0
  [ "$((GIT_REVAMPED_NOW - $1))" -gt "$2" ]
}

git_revamped_locked() {
  [ "$1" = 1 ] || return 1
  revamped_cache_is_number "$2" || return 1
  [ "$((GIT_REVAMPED_NOW - $2))" -lt "${REVAMPED_CACHE_MAX_RUN_DEFAULT}" ]
}

git_revamped_host_of() {
  git_revamped_host_of_rest="${1#*://}"
  git_revamped_host_of_rest="${git_revamped_host_of_rest#*@}"
  GIT_REVAMPED_OUT="${git_revamped_host_of_rest%%[:/]*}"
}

git_revamped_provider_of() {
  case "$1" in
  *github.com*) GIT_REVAMPED_V_provider=github ;;
  *gitlab.com*) GIT_REVAMPED_V_provider=gitlab ;;
  *) GIT_REVAMPED_V_provider="" ;;
  esac
}

git_revamped_remote() {
  GIT_REVAMPED_V_url=$(git -C "$1" config remote.origin.url 2>/dev/null) || GIT_REVAMPED_V_url=""
  git_revamped_provider_of "${GIT_REVAMPED_V_url}"
  [ -z "${GIT_REVAMPED_V_provider}" ] || return 0
  git_revamped_host_of "${GIT_REVAMPED_V_url}"
  [ -n "${GIT_REVAMPED_OUT}" ] || return 0
  git_revamped_remote_config=$(ssh -G "${GIT_REVAMPED_OUT}" 2>/dev/null) || git_revamped_remote_config=""
  git_revamped_remote_alias=$(printf '%s' "${git_revamped_remote_config}" | awk '$1 == "hostname" { print $2; exit }') || git_revamped_remote_alias=""
  git_revamped_provider_of "${git_revamped_remote_alias}"
}

git_revamped_owner_of() {
  git_revamped_owner_of_rest="${1#*://}"
  git_revamped_owner_of_rest="${git_revamped_owner_of_rest#*@}"
  git_revamped_owner_of_rest="${git_revamped_owner_of_rest#*[:/]}"
  GIT_REVAMPED_OUT="${git_revamped_owner_of_rest%%/*}"
}

git_revamped_account_of() {
  GIT_REVAMPED_OUT=""
  git_revamped_account_of_rest="$2"
  while [ -n "${git_revamped_account_of_rest}" ]; do
    git_revamped_account_of_pair="${git_revamped_account_of_rest%% *}"
    git_revamped_account_of_rest="${git_revamped_account_of_rest#"${git_revamped_account_of_pair}"}"
    git_revamped_account_of_rest="${git_revamped_account_of_rest# }"
    [ "${git_revamped_account_of_pair%%=*}" = "$1" ] || continue
    GIT_REVAMPED_OUT="${git_revamped_account_of_pair#*=}"
    return 0
  done
}

git_revamped_account() {
  [ "${GIT_REVAMPED_V_provider}" = github ] || return 0
  git_revamped_account_email=$(git config user.email 2>/dev/null) || git_revamped_account_email=""
  git_revamped_account_login=""
  case "${git_revamped_account_email}" in
  *"@users.noreply.github.com")
    git_revamped_account_login="${git_revamped_account_email%"@users.noreply.github.com"}"
    git_revamped_account_login="${git_revamped_account_login#*+}"
    ;;
  *) ;;
  esac
  if [ -z "${git_revamped_account_login}" ]; then
    git_revamped_owner_of "${GIT_REVAMPED_V_url}"
    git_revamped_account_of "${GIT_REVAMPED_OUT}" "${GIT_REVAMPED_S_gh_accounts}"
    git_revamped_account_login="${GIT_REVAMPED_OUT}"
  fi
  [ -n "${git_revamped_account_login}" ] || return 0
  git_revamped_account_token=$(gh auth token --user "${git_revamped_account_login}" 2>/dev/null) || git_revamped_account_token=""
  [ -z "${git_revamped_account_token}" ] || export GH_TOKEN="${git_revamped_account_token}"
}

git_revamped_watch() {
  git_revamped_watch_limit="${REVAMPED_TEST_PROVIDER_LIMIT:-${GIT_REVAMPED_PROVIDER_LIMIT}}"
  revamped_cache_is_number "${git_revamped_watch_limit}" || git_revamped_watch_limit="${GIT_REVAMPED_PROVIDER_LIMIT}"
  git_revamped_watch_ticks=$((git_revamped_watch_limit * 5))
  while [ ! -e "$2.done" ]; do
    if [ "${git_revamped_watch_ticks}" -le 0 ]; then
      : >"$2.late"
      kill -TERM "$1" 2>/dev/null || :
      return 0
    fi
    sleep 0.2
    git_revamped_watch_ticks=$((git_revamped_watch_ticks - 1))
  done
}

git_revamped_provider() {
  GIT_REVAMPED_TEXT=""
  [ "${GIT_REVAMPED_V_timedout}" = 0 ] || return 1
  git_revamped_provider_file=$(mktemp "${TMPDIR:-/tmp}/git-revamped.XXXXXX") || return 1
  trap 'rm -f "${git_revamped_provider_file}" "${git_revamped_provider_file}.done" "${git_revamped_provider_file}.late"; exit 1' HUP INT TERM
  "$@" </dev/null >"${git_revamped_provider_file}" 2>/dev/null &
  git_revamped_provider_pid=$!
  git_revamped_watch "${git_revamped_provider_pid}" "${git_revamped_provider_file}" &
  git_revamped_provider_watcher=$!
  git_revamped_provider_status=0
  wait "${git_revamped_provider_pid}" 2>/dev/null || git_revamped_provider_status=$?
  : >"${git_revamped_provider_file}.done"
  wait "${git_revamped_provider_watcher}" || :
  trap - HUP INT TERM
  if [ -e "${git_revamped_provider_file}.late" ]; then
    GIT_REVAMPED_V_timedout=1
  else
    GIT_REVAMPED_TEXT=$(cat "${git_revamped_provider_file}") || GIT_REVAMPED_TEXT=""
  fi
  rm -f "${git_revamped_provider_file}" "${git_revamped_provider_file}.done" "${git_revamped_provider_file}.late"
  return "${git_revamped_provider_status}"
}

git_revamped_provider_number() {
  git_revamped_provider "$@" || :
  IFS= read -r git_revamped_provider_number_line <<EOF
${GIT_REVAMPED_TEXT}
EOF
  git_revamped_provider_number_line="${git_revamped_provider_number_line#"${git_revamped_provider_number_line%%[![:space:]]*}"}"
  git_revamped_provider_number_line="${git_revamped_provider_number_line%"${git_revamped_provider_number_line##*[![:space:]]}"}"
  git_revamped_number "${git_revamped_provider_number_line}" 0
}

git_revamped_glab_count() {
  git_revamped_glab_count_marker="$1"
  shift
  git_revamped_glab_count_total=0
  git_revamped_glab_count_page=1
  while [ "${git_revamped_glab_count_page}" -le "${GIT_REVAMPED_PROVIDER_PAGES}" ]; do
    git_revamped_provider "$@" --per-page "${GIT_REVAMPED_PROVIDER_PAGE}" --page "${git_revamped_glab_count_page}" || :
    git_revamped_glab_count_here=$(printf '%s\n' "${GIT_REVAMPED_TEXT}" | awk -v marker="${git_revamped_glab_count_marker}" 'index($0, marker) == 1 { n++ } END { print n + 0 }')
    git_revamped_glab_count_total=$((git_revamped_glab_count_total + git_revamped_glab_count_here))
    if [ "${git_revamped_glab_count_here}" -lt "${GIT_REVAMPED_PROVIDER_PAGE}" ]; then
      break
    fi
    git_revamped_glab_count_page=$((git_revamped_glab_count_page + 1))
  done
  GIT_REVAMPED_NUMBER="${git_revamped_glab_count_total}"
}

git_revamped_web_add() {
  git_revamped_number "$2" 0
  if [ "${GIT_REVAMPED_NUMBER}" -eq 0 ] && [ "${GIT_REVAMPED_S_web_zero}" = 0 ]; then
    return 0
  fi
  git_revamped_count "$1" "${GIT_REVAMPED_NUMBER}"
  GIT_REVAMPED_V_web="${GIT_REVAMPED_V_web} ${GIT_REVAMPED_SEG}"
}

git_revamped_github_counts() {
  git_revamped_provider_number gh pr list --limit "${GIT_REVAMPED_PROVIDER_LIST}" --json number --jq length
  git_revamped_github_counts_pr="${GIT_REVAMPED_NUMBER}"
  git_revamped_provider_number gh pr status --json reviewRequests --jq '.needsReview | length'
  git_revamped_github_counts_review="${GIT_REVAMPED_NUMBER}"
  git_revamped_provider_number gh issue list --assignee @me --limit "${GIT_REVAMPED_PROVIDER_LIST}" --json number --jq length
  git_revamped_github_counts_total="${GIT_REVAMPED_NUMBER}"
  git_revamped_provider_number gh issue list --assignee @me --limit "${GIT_REVAMPED_PROVIDER_LIST}" --json labels --jq '[.[] | select(any(.labels[].name; . == "bug"))] | length'
  git_revamped_github_counts_bug="${GIT_REVAMPED_NUMBER}"
  git_revamped_github_counts_issue=$((git_revamped_github_counts_total - git_revamped_github_counts_bug))
  [ "${git_revamped_github_counts_issue}" -ge 0 ] || git_revamped_github_counts_issue=0
  git_revamped_web_add pr "${git_revamped_github_counts_pr}"
  git_revamped_web_add review "${git_revamped_github_counts_review}"
  git_revamped_web_add issue "${git_revamped_github_counts_issue}"
  git_revamped_web_add bug "${git_revamped_github_counts_bug}"
}

git_revamped_gitlab_counts() {
  git_revamped_glab_count '!' glab mr list
  git_revamped_gitlab_counts_pr="${GIT_REVAMPED_NUMBER}"
  git_revamped_glab_count '!' glab mr list --reviewer=@me
  git_revamped_gitlab_counts_review="${GIT_REVAMPED_NUMBER}"
  git_revamped_glab_count '#' glab issue list
  git_revamped_gitlab_counts_issue="${GIT_REVAMPED_NUMBER}"
  git_revamped_web_add pr "${git_revamped_gitlab_counts_pr}"
  git_revamped_web_add review "${git_revamped_gitlab_counts_review}"
  git_revamped_web_add issue "${git_revamped_gitlab_counts_issue}"
  git_revamped_web_add bug 0
}

git_revamped_ci_buckets() {
  GIT_REVAMPED_OUT=$(printf '%s\n' "$1" | awk '$0 == "fail" { failed = 1 } $0 == "pending" { waiting = 1 } NF { seen = 1 } END { if (failed) { print "fail" } else if (waiting) { print "pending" } else if (seen) { print "pass" } }')
}

git_revamped_ci_glab() {
  git_revamped_ci_glab_text=$(printf '%s' "$1" | tr '[:upper:]' '[:lower:]')
  case "${git_revamped_ci_glab_text}" in
  *failed* | *canceled* | *cancelled*) GIT_REVAMPED_OUT=fail ;;
  *running* | *pending* | *created* | *preparing*) GIT_REVAMPED_OUT=pending ;;
  *success* | *passed*) GIT_REVAMPED_OUT=pass ;;
  *) GIT_REVAMPED_OUT="" ;;
  esac
}

git_revamped_web_ci() {
  [ "${GIT_REVAMPED_S_ci}" = 1 ] || return 0
  GIT_REVAMPED_OUT=""
  if [ "${GIT_REVAMPED_V_provider}" = github ]; then
    git_revamped_provider gh pr checks --json bucket --jq '.[].bucket' || :
    git_revamped_ci_buckets "${GIT_REVAMPED_TEXT}"
  else
    git_revamped_provider glab ci status || :
    git_revamped_ci_glab "${GIT_REVAMPED_TEXT}"
  fi
  [ -n "${GIT_REVAMPED_OUT}" ] || return 0
  git_revamped_ci_render "${GIT_REVAMPED_OUT}"
  [ -z "${GIT_REVAMPED_SEG}" ] || GIT_REVAMPED_V_web="${GIT_REVAMPED_V_web} ${GIT_REVAMPED_SEG}"
}

git_revamped_web_counts() {
  GIT_REVAMPED_V_web="" GIT_REVAMPED_V_timedout=0
  if [ "${GIT_REVAMPED_V_provider}" = github ] && revamped_has_command gh; then
    git_revamped_github_counts
  elif [ "${GIT_REVAMPED_V_provider}" = gitlab ] && revamped_has_command glab; then
    git_revamped_gitlab_counts
  else
    return 0
  fi
  git_revamped_web_ci
  [ "${GIT_REVAMPED_V_timedout}" = 0 ] || return 1
  printf '%s' "${GIT_REVAMPED_V_web}"
}

git_revamped_web_segment() {
  git_revamped_remote "$1"
  [ -n "${GIT_REVAMPED_V_provider}" ] || return 0
  cd "$1" 2>/dev/null || return 0
  git_revamped_account
  git_revamped_web_counts
}

git_revamped_web_refresh() {
  GIT_REVAMPED_V_webran=1
  GIT_REVAMPED_V_webvalue=$(git_revamped_web_segment "$1") || GIT_REVAMPED_V_webvalue="${GIT_REVAMPED_S_webcache}"
  revamped_tmux_word "${GIT_REVAMPED_V_webvalue}"
  revamped_cache_set "web_${GIT_REVAMPED_KEY}" "${REVAMPED_TMUX_VALUE}"
}

git_revamped_web_cached() {
  git_revamped_number "${GIT_REVAMPED_S_web_interval}" "${GIT_REVAMPED_DEFAULT_WEB_INTERVAL}"
  git_revamped_web_cached_limit="${GIT_REVAMPED_NUMBER}"
  GIT_REVAMPED_V_webran=0
  if git_revamped_stale "${GIT_REVAMPED_S_webcache_ts}" "${git_revamped_web_cached_limit}" && ! git_revamped_locked "${GIT_REVAMPED_S_webcache_lock}" "${GIT_REVAMPED_S_webcache_lock_ts}"; then
    revamped_cache_refresh_if_stale "web_${GIT_REVAMPED_KEY}" "${git_revamped_web_cached_limit}" git_revamped_web_refresh "$1" || :
  fi
  GIT_REVAMPED_OUT="${GIT_REVAMPED_S_webcache}"
  [ "${GIT_REVAMPED_V_webran}" != 1 ] || GIT_REVAMPED_OUT="${GIT_REVAMPED_V_webvalue}"
  GIT_REVAMPED_BUILT="${GIT_REVAMPED_BUILT}${GIT_REVAMPED_OUT}"
}

git_revamped_autofetch() {
  [ "${GIT_REVAMPED_S_autofetch}" = 1 ] || return 0
  git_revamped_number "${GIT_REVAMPED_S_fetched}" 0
  git_revamped_autofetch_last="${GIT_REVAMPED_NUMBER}"
  git_revamped_number "${GIT_REVAMPED_S_autofetch_interval}" "${GIT_REVAMPED_DEFAULT_FETCH_INTERVAL}"
  [ "$((GIT_REVAMPED_NOW - git_revamped_autofetch_last))" -ge "$((GIT_REVAMPED_NUMBER * 60))" ] || return 0
  revamped_cache_set "fetch_${GIT_REVAMPED_KEY}" "${GIT_REVAMPED_NOW}"
  (git -C "$1" --no-optional-locks fetch --quiet --prune --tags) </dev/null >/dev/null 2>&1 &
}

git_revamped_refresh() {
  GIT_REVAMPED_RAN=1
  git_revamped_now
  git_revamped_autofetch "$1"
  git_revamped_build "$1"
  revamped_tmux_word "${GIT_REVAMPED_BUILT_MEDIUM}"
  revamped_tmux_set "@git_revamped_${GIT_REVAMPED_KEY}_medium" "${REVAMPED_TMUX_VALUE}" || :
  revamped_tmux_word "${GIT_REVAMPED_BUILT_COMPACT}"
  revamped_tmux_set "@git_revamped_${GIT_REVAMPED_KEY}_compact" "${REVAMPED_TMUX_VALUE}" || :
  revamped_tmux_word "${GIT_REVAMPED_BUILT}"
  revamped_cache_set "${GIT_REVAMPED_KEY}" "${REVAMPED_TMUX_VALUE}"
}

git_revamped_serve() {
  git_revamped_now
  git_revamped_number "${GIT_REVAMPED_S_interval}" "${GIT_REVAMPED_DEFAULT_INTERVAL}"
  git_revamped_serve_limit="${GIT_REVAMPED_NUMBER}"
  GIT_REVAMPED_RAN=0
  if git_revamped_stale "${GIT_REVAMPED_S_cache_ts}" "${git_revamped_serve_limit}" && ! git_revamped_locked "${GIT_REVAMPED_S_cache_lock}" "${GIT_REVAMPED_S_cache_lock_ts}"; then
    revamped_cache_refresh_if_stale "${GIT_REVAMPED_KEY}" "${git_revamped_serve_limit}" git_revamped_refresh "${GIT_REVAMPED_DIR}" || :
  fi
  git_revamped_pick
}

git_revamped_pick() {
  case "${GIT_REVAMPED_FORM}" in
  medium)
    GIT_REVAMPED_OUT="${GIT_REVAMPED_S_cache_medium}"
    [ "${GIT_REVAMPED_RAN}" != 1 ] || GIT_REVAMPED_OUT="${GIT_REVAMPED_BUILT_MEDIUM}"
    ;;
  compact)
    GIT_REVAMPED_OUT="${GIT_REVAMPED_S_cache_compact}"
    [ "${GIT_REVAMPED_RAN}" != 1 ] || GIT_REVAMPED_OUT="${GIT_REVAMPED_BUILT_COMPACT}"
    ;;
  *)
    GIT_REVAMPED_OUT="${GIT_REVAMPED_S_cache}"
    [ "${GIT_REVAMPED_RAN}" != 1 ] || GIT_REVAMPED_OUT="${GIT_REVAMPED_BUILT}"
    ;;
  esac
  git_revamped_wrap
}

git_revamped_branch_value() {
  GIT_REVAMPED_OUT=""
  git_revamped_read "$1" rev-parse --abbrev-ref HEAD || return 0
  if [ "${GIT_REVAMPED_FORM}" = compact ]; then
    git_revamped_short_branch "${GIT_REVAMPED_TEXT}"
    git_revamped_branch_segment "${GIT_REVAMPED_OUT}"
  else
    git_revamped_cut "${GIT_REVAMPED_TEXT}" "${GIT_REVAMPED_S_max_branch}"
    git_revamped_replace "${GIT_REVAMPED_OUT}"
    git_revamped_branch_segment "${GIT_REVAMPED_DOUBLED}"
  fi
  GIT_REVAMPED_OUT="${GIT_REVAMPED_SEG}"
  git_revamped_wrap
}

git_revamped_value_for() {
  case "$1" in
  status) git_revamped_serve ;;
  branch) git_revamped_branch_value "$2" ;;
  *) GIT_REVAMPED_OUT="" ;;
  esac
}

git_revamped_form_args() {
  GIT_REVAMPED_FORM=full
  GIT_REVAMPED_ARG="${PWD}"
  if [ -n "${2:-}" ]; then
    GIT_REVAMPED_ARG="$2"
    case "${1:-}" in
    medium | compact) GIT_REVAMPED_FORM="$1" ;;
    *) ;;
    esac
    return 0
  fi
  case "${1:-}" in
  medium | compact) GIT_REVAMPED_FORM="$1" ;;
  '') ;;
  *) GIT_REVAMPED_ARG="$1" ;;
  esac
}

git_revamped_status() {
  git_revamped_form_args "$@"
  set -- "${GIT_REVAMPED_ARG}"
  if ! git_revamped_is_repo "$1"; then
    printf '\n'
    return 0
  fi
  git_revamped_load_for "$1" || return
  git_revamped_serve
  [ -z "${GIT_REVAMPED_OUT}" ] || printf '%s\n' "${GIT_REVAMPED_OUT}"
}

git_revamped_branch() {
  git_revamped_form_args "$@"
  set -- "${GIT_REVAMPED_ARG}"
  if ! git_revamped_is_repo "$1"; then
    printf '\n'
    return 0
  fi
  GIT_REVAMPED_KEY=""
  git_revamped_load || return
  git_revamped_branch_value "$1"
  [ -z "${GIT_REVAMPED_OUT}" ] || printf '%s\n' "${GIT_REVAMPED_OUT}"
}

git_revamped_repo_state() {
  GIT_REVAMPED_V_repo=0
  ! git_revamped_is_repo "$1" || GIT_REVAMPED_V_repo=1
}

git_revamped_refresh_command() {
  git_revamped_repo_state "$1"
  [ "${GIT_REVAMPED_V_repo}" = 1 ] || return 0
  git_revamped_load_for "$1" || return
  git_revamped_refresh "$1" || :
}

git_revamped_show_status() {
  git_revamped_load_for "$1" || return
  REVAMPED_CACHE_SYNC=1
  git_revamped_refresh "$1" || :
  REVAMPED_CACHE_SYNC=""
  GIT_REVAMPED_OUT="${GIT_REVAMPED_BUILT}"
  git_revamped_wrap
  [ -z "${GIT_REVAMPED_OUT}" ] || printf '%s\n' "${GIT_REVAMPED_OUT}"
}

git_revamped_publish_pane() {
  git_revamped_load_for "$2"
  git_revamped_publish_pane_rest="$3"
  while [ -n "${git_revamped_publish_pane_rest}" ]; do
    git_revamped_publish_pane_metric="${git_revamped_publish_pane_rest%% *}"
    git_revamped_publish_pane_rest="${git_revamped_publish_pane_rest#"${git_revamped_publish_pane_metric}"}"
    git_revamped_publish_pane_rest="${git_revamped_publish_pane_rest# }"
    [ -n "${git_revamped_publish_pane_metric}" ] || continue
    GIT_REVAMPED_FORM=full
    git_revamped_value_for "${git_revamped_publish_pane_metric}" "$2"
    revamped_publish_add "@git_revamped_out_${git_revamped_publish_pane_metric}" "${GIT_REVAMPED_OUT}" "$1"
    git_revamped_publish_forms "$1" "$2" "${git_revamped_publish_pane_metric}"
  done
}

git_revamped_publish_forms() {
  case " ${GIT_REVAMPED_SHORT} " in
  *" $3 "*) : ;;
  *) return 0 ;;
  esac
  for GIT_REVAMPED_FORM in medium compact; do
    case "$3" in
    status) git_revamped_pick ;;
    *) git_revamped_value_for "$3" "$2" ;;
    esac
    revamped_publish_add "@git_revamped_out_$3_${GIT_REVAMPED_FORM}" "${GIT_REVAMPED_OUT}" "$1"
  done
  GIT_REVAMPED_FORM=full
}

git_revamped_tick() {
  GIT_REVAMPED_KEY=""
  git_revamped_load
  git_revamped_tick_metrics="${GIT_REVAMPED_S_published}"
  [ -n "${git_revamped_tick_metrics}" ] || return 0
  git_revamped_tick_panes=$(tmux list-panes -a -F '#{pane_id}|#{pane_current_path}' 2>/dev/null) || git_revamped_tick_panes=""
  REVAMPED_CACHE_SYNC=1
  while IFS='|' read -r git_revamped_tick_pane git_revamped_tick_dir; do
    [ -n "${git_revamped_tick_pane}" ] && [ -n "${git_revamped_tick_dir}" ] || continue
    git_revamped_is_repo "${git_revamped_tick_dir}" || continue
    git_revamped_publish_pane "${git_revamped_tick_pane}" "${git_revamped_tick_dir}" "${git_revamped_tick_metrics}"
  done <<EOF
${git_revamped_tick_panes}
EOF
  REVAMPED_CACHE_SYNC=""
  revamped_publish_commit || :
}

git_revamped_daemon() {
  revamped_ticker_run git_revamped git_revamped_tick "$$" "${GIT_REVAMPED_DEFAULT_INTERVAL}"
}

git_revamped_say() {
  tmux display-message "git-revamped: $1" 2>/dev/null || :
}

git_revamped_outside() {
  git_revamped_say "this pane is not in a git repository"
}

git_revamped_popup_check() {
  GIT_REVAMPED_POPUP_OK=0
  ! git_revamped_version_ge "${GIT_REVAMPED_TMUX}" "${GIT_REVAMPED_POPUP_SINCE}" || GIT_REVAMPED_POPUP_OK=1
}

git_revamped_lazygit() {
  if ! git_revamped_is_repo "$1"; then
    git_revamped_outside
    return 0
  fi
  if ! revamped_has_command lazygit; then
    git_revamped_say "lazygit is not installed"
    return 0
  fi
  git_revamped_version || return
  git_revamped_popup_check
  git_revamped_replace "$1"
  if [ "${GIT_REVAMPED_POPUP_OK}" = 1 ]; then
    tmux display-popup -d "${GIT_REVAMPED_DOUBLED}" -E -w 90% -h 90% lazygit 2>/dev/null || :
  else
    tmux new-window -c "${GIT_REVAMPED_DOUBLED}" lazygit 2>/dev/null || :
  fi
}

git_revamped_literal() {
  revamped_publish_replace "'" "'\\''" "$1"
  git_revamped_literal_text="${revamped_publish_replace_out}"
  git_revamped_literal_hash="'\"\$(printf '%b' '\\0043')\"'"
  revamped_publish_replace '#' "${git_revamped_literal_hash}" "${git_revamped_literal_text}"
  GIT_REVAMPED_OUT="'${revamped_publish_replace_out}'"
}

git_revamped_job_quote() {
  revamped_publish_replace "'" "'\\''" "$1"
  git_revamped_job_quote_text="${revamped_publish_replace_out}"
  revamped_publish_replace '#' '##' "${git_revamped_job_quote_text}"
  revamped_publish_replace '%' '%%' "${revamped_publish_replace_out}"
  GIT_REVAMPED_OUT="'${revamped_publish_replace_out}'"
}

git_revamped_menu_command() {
  git_revamped_literal "${REVAMPED_LIB%/lib}/bin/git-revamped"
  git_revamped_menu_command_text="${GIT_REVAMPED_OUT} checkout"
  git_revamped_literal "$1"
  git_revamped_menu_command_text="${git_revamped_menu_command_text} ${GIT_REVAMPED_OUT}"
  git_revamped_literal "$2"
  revamped_publish_replace "\\" "\\\\" "${git_revamped_menu_command_text} ${GIT_REVAMPED_OUT}"
  revamped_publish_replace '"' '\"' "${revamped_publish_replace_out}"
  revamped_publish_replace '$' '\$' "${revamped_publish_replace_out}"
  GIT_REVAMPED_OUT="run-shell \"${revamped_publish_replace_out}\""
}

git_revamped_menu() {
  if ! git_revamped_is_repo "$1"; then
    git_revamped_outside
    return 0
  fi
  if git_revamped_read "$1" status --porcelain; then
    git_revamped_say "working tree dirty, not switching branch"
    return 0
  fi
  if ! git_revamped_read "$1" for-each-ref --format='%(refname:short)' refs/heads/; then
    git_revamped_say "no branch to switch to yet"
    return 0
  fi
  git_revamped_menu_dir="$1"
  git_revamped_menu_list="${GIT_REVAMPED_TEXT}"
  set --
  while IFS= read -r git_revamped_menu_branch; do
    git_revamped_replace "${git_revamped_menu_branch}"
    git_revamped_menu_label="${GIT_REVAMPED_DOUBLED}"
    git_revamped_menu_command "${git_revamped_menu_dir}" "${git_revamped_menu_branch}"
    set -- "$@" "${git_revamped_menu_label}" "" "${GIT_REVAMPED_OUT}"
  done <<EOF
${git_revamped_menu_list}
EOF
  tmux display-menu -T "git branches" "$@" 2>/dev/null || :
}

git_revamped_checkout() {
  git_revamped_is_repo "$1" || return 0
  [ -n "$2" ] || return 0
  git -C "$1" checkout "$2" >/dev/null 2>&1
}

git_revamped_browse() {
  if ! git_revamped_is_repo "$1"; then
    git_revamped_outside
    return 0
  fi
  GIT_REVAMPED_V_url=$(git -C "$1" config remote.origin.url 2>/dev/null) || GIT_REVAMPED_V_url=""
  git_revamped_provider_of "${GIT_REVAMPED_V_url}"
  case "${GIT_REVAMPED_V_provider}" in
  github) git_revamped_browse_tool=gh ;;
  gitlab) git_revamped_browse_tool=glab ;;
  *)
    git_revamped_say "no GitHub or GitLab remote to open"
    return 0
    ;;
  esac
  if ! revamped_has_command "${git_revamped_browse_tool}"; then
    git_revamped_say "${git_revamped_browse_tool} is not installed"
    return 0
  fi
  if [ "${git_revamped_browse_tool}" = gh ]; then
    (cd "$1" && gh browse) >/dev/null 2>&1 && return 0
  else
    (cd "$1" && glab repo view --web) >/dev/null 2>&1 && return 0
  fi
  git_revamped_say "${git_revamped_browse_tool} could not open the repository page"
}

git_revamped_emit() {
  for git_revamped_emit_arg in "$@"; do
    case "${git_revamped_emit_arg}" in
    *\;) git_revamped_emit_arg="${git_revamped_emit_arg%;}\\;" ;;
    *) ;;
    esac
    revamped_tmux_word "${git_revamped_emit_arg}"
    GIT_REVAMPED_PLAN="${GIT_REVAMPED_PLAN}${REVAMPED_TMUX_VALUE:-${GIT_REVAMPED_EMPTY}}
"
  done
  GIT_REVAMPED_PLAN="${GIT_REVAMPED_PLAN}
"
}

git_revamped_send() {
  set --
  git_revamped_send_sep=""
  while IFS= read -r git_revamped_send_line; do
    if [ -z "${git_revamped_send_line}" ]; then
      [ "$#" -eq 0 ] || git_revamped_send_sep=";"
      continue
    fi
    [ -z "${git_revamped_send_sep}" ] || set -- "$@" "${git_revamped_send_sep}"
    git_revamped_send_sep=""
    [ "${git_revamped_send_line}" != "${GIT_REVAMPED_EMPTY}" ] || git_revamped_send_line=""
    revamped_tmux_unword "${git_revamped_send_line}" || return
    set -- "$@" "${REVAMPED_TMUX_VALUE}"
  done <<PLAN
${GIT_REVAMPED_PLAN}
PLAN
  [ "$#" -gt 0 ] || return 0
  tmux "$@" 2>/dev/null
}

git_revamped_send_each() {
  git_revamped_send_each_status=0
  set --
  while IFS= read -r git_revamped_send_each_line; do
    if [ -n "${git_revamped_send_each_line}" ]; then
      [ "${git_revamped_send_each_line}" != "${GIT_REVAMPED_EMPTY}" ] || git_revamped_send_each_line=""
      revamped_tmux_unword "${git_revamped_send_each_line}" || return
      set -- "$@" "${REVAMPED_TMUX_VALUE}"
      continue
    fi
    [ "$#" -gt 0 ] || continue
    tmux "$@" || git_revamped_send_each_status=1
    set --
  done <<PLAN
${GIT_REVAMPED_PLAN}
PLAN
  return "${git_revamped_send_each_status}"
}

git_revamped_deliver() {
  ! git_revamped_send || return 0
  git_revamped_send_each
}

git_revamped_lines() {
  printf '%s' "${GIT_REVAMPED_PLAN}" | awk -v lines="${REVAMPED_TMUX_LINES}" -v empty="${GIT_REVAMPED_EMPTY}" 'index($0, lines) == 1 { $0 = substr($0, length(lines) + 1) } $0 == empty { $0 = "\"\"" } $0 == "" && line != "" { print line; line = ""; next } $0 == "" { next } { line = (line == "" ? $0 : line " " $0) } END { if (line != "") { print line } }'
}

git_revamped_json() {
  printf '%s' "${GIT_REVAMPED_PLAN}" | awk -v lines="${REVAMPED_TMUX_LINES}" -v empty="${GIT_REVAMPED_EMPTY}" '
    function quote(s, kept,    out, i, c) {
      out = ""
      for (i = 1; i <= length(s); i++) {
        c = substr(s, i, 1)
        if (c == "\\" && !kept) { out = out "\\\\" } else if (c == "\"") { out = out "\\\"" } else { out = out c }
      }
      return "\"" out "\""
    }
    /^$/ { if (args != "") { rows = rows (rows == "" ? "" : ",") "[" args "]" } args = ""; next }
    $0 == empty { $0 = "" }
    { args = args (args == "" ? "" : ",") (index($0, lines) == 1 ? quote(substr($0, length(lines) + 1), 1) : quote($0, 0)) }
    END {
      if (args != "") { rows = rows (rows == "" ? "" : ",") "[" args "]" }
      print "{\"bindings\":[" rows "]}"
    }
  '
}

git_revamped_bindings() {
  printf '%s' "${GIT_REVAMPED_PLAN}" | awk 'previous == "" && $0 == "bind-key" { count++ } { previous = $0 } END { print count + 0 }'
}

git_revamped_setting_name() {
  git_revamped_setting_name_raw=$(printf '%s\n' "${1#--}" | tr '-' '_') || return
  case " ${GIT_REVAMPED_NAMES} " in
  *" ${git_revamped_setting_name_raw} "*) printf '%s\n' "${git_revamped_setting_name_raw}" ;;
  *) printf '\n' ;;
  esac
}

git_revamped_bind() {
  case "$1" in
  "" | off) return 0 ;;
  *) ;;
  esac
  git_revamped_emit bind-key "$1" run-shell "${GIT_REVAMPED_TOOL} $2 #{q:pane_current_path}"
}

git_revamped_carried() {
  git_revamped_carried_env=$(env) || git_revamped_carried_env=""
  git_revamped_carried_set=$(printf '%s\n' "${git_revamped_carried_env}" | sed -n 's/^GIT_REVAMPED_\([A-Z_]*\)=\(.*\)$/\1 \2/p') || return
  [ -n "${git_revamped_carried_set}" ] || return 0
  printf '%s\n' "${git_revamped_carried_set}" | GIT_REVAMPED_WANTED="${GIT_REVAMPED_CARRIED}" awk '
    BEGIN { count = split(ENVIRON["GIT_REVAMPED_WANTED"], name, " "); for (i = 1; i <= count; i++) { wanted[toupper(name[i])] = i } }
    {
      key = $1
      if (!(key in wanted)) { next }
      given[wanted[key]] = 1
      value[wanted[key]] = substr($0, length(key) + 2)
    }
    END {
      for (i = 1; i <= count; i++) {
        if (!given[i]) { continue }
        flag = name[i]
        gsub(/_/, "-", flag)
        print flag "\t" value[i]
      }
    }
  '
}

git_revamped_tools() {
  git_revamped_tools_path="${REVAMPED_LIB%/lib}/bin/git-revamped"
  git_revamped_literal "${git_revamped_tools_path}"
  GIT_REVAMPED_TOOL="${GIT_REVAMPED_OUT}"
  git_revamped_job_quote "${git_revamped_tools_path}"
  GIT_REVAMPED_JOB="${GIT_REVAMPED_OUT}"
  git_revamped_tools_rows=$(git_revamped_carried) || return
  while IFS='	' read -r git_revamped_tools_flag git_revamped_tools_value; do
    [ -n "${git_revamped_tools_flag}" ] || continue
    git_revamped_literal "${git_revamped_tools_value}"
    GIT_REVAMPED_TOOL="${GIT_REVAMPED_TOOL} --${git_revamped_tools_flag} ${GIT_REVAMPED_OUT}"
    git_revamped_job_quote "${git_revamped_tools_value}"
    GIT_REVAMPED_JOB="${GIT_REVAMPED_JOB} --${git_revamped_tools_flag} ${GIT_REVAMPED_OUT}"
  done <<EOF
${git_revamped_tools_rows}
EOF
}

git_revamped_held() {
  git_revamped_held_keys=$(tmux list-keys -T prefix 2>/dev/null) || git_revamped_held_keys=""
  printf '%s' "${git_revamped_held_keys}" | awk '
    {
      at = 2
      if ($at == "-r") { at++ }
      if ($at == "-T") { at += 2 }
      key = $at
      if (key ~ /^\\./) { key = substr(key, 2) }
      rest = ""
      for (i = at + 1; i <= NF; i++) { rest = rest " " $i }
      if (index(rest, "git-revamped") == 0) { printf "%s ", key }
    }
  '
}

git_revamped_keys_report() {
  GIT_REVAMPED_OUT=""
  [ -z "${GIT_REVAMPED_SKIPPED}" ] || GIT_REVAMPED_OUT="already bound and left alone: ${GIT_REVAMPED_SKIPPED}"
  [ -z "${GIT_REVAMPED_CLASHED}" ] || GIT_REVAMPED_OUT="${GIT_REVAMPED_OUT}${GIT_REVAMPED_OUT:+, }${GIT_REVAMPED_CLASHED} went to another key this plugin binds"
}

git_revamped_plan_keys() {
  case "${GIT_REVAMPED_S_key_menu}:${GIT_REVAMPED_S_key_lazygit}:${GIT_REVAMPED_S_key_browse}: ${GIT_REVAMPED_KEYS} " in
  "${GIT_REVAMPED_DEFAULT_MENU_KEY}:"*" ${GIT_REVAMPED_DEFAULT_MENU_KEY} "*) GIT_REVAMPED_SKIPPED="${GIT_REVAMPED_SKIPPED}${GIT_REVAMPED_SKIPPED:+ }${GIT_REVAMPED_DEFAULT_MENU_KEY}" ;;
  "${GIT_REVAMPED_DEFAULT_MENU_KEY}:${GIT_REVAMPED_DEFAULT_MENU_KEY}:"* | "${GIT_REVAMPED_DEFAULT_MENU_KEY}:"*":${GIT_REVAMPED_DEFAULT_MENU_KEY}: "*) GIT_REVAMPED_CLASHED="${GIT_REVAMPED_DEFAULT_MENU_KEY}" ;;
  *) git_revamped_bind "${GIT_REVAMPED_S_key_menu}" menu ;;
  esac
  git_revamped_bind "${GIT_REVAMPED_S_key_lazygit}" lazygit
  git_revamped_bind "${GIT_REVAMPED_S_key_browse}" browse
}

git_revamped_replaced() {
  revamped_publish_breakpoints "${GIT_REVAMPED_S_breakpoints}"
  if [ "${GIT_REVAMPED_S_render}" = options ]; then
    revamped_publish_placeholders "$1" '#{' "${GIT_REVAMPED_PLACEHOLDERS}" '#{E:@git_revamped_out_' '}' "${GIT_REVAMPED_S_medium}" "${GIT_REVAMPED_S_compact}" "${GIT_REVAMPED_SHORT}" '_'
    return
  fi
  revamped_publish_placeholders "$1" '#{' "${GIT_REVAMPED_PLACEHOLDERS}" "#(${GIT_REVAMPED_JOB} " ' #{q:pane_current_path})' "${GIT_REVAMPED_S_medium}" "${GIT_REVAMPED_S_compact}" "${GIT_REVAMPED_SHORT}" ' '
}

git_revamped_used() {
  printf '%s\n' "$1" | awk -v kinds="${GIT_REVAMPED_METRICS}" -v holders="${GIT_REVAMPED_HOLDERS}" '
    BEGIN {
      count = split(kinds, kind, " ")
      split(holders, holder, " ")
    }
    { text = text $0 " " }
    END {
      out = ""
      for (i = 1; i <= count; i++) {
        if (index(text, holder[i]) > 0 || index(text, "@git_revamped_out_" kind[i] "}") > 0 || index(text, " " kind[i] " #{q:pane_current_path})") > 0) { out = out (out == "" ? "" : " ") kind[i] }
      }
      print out
    }
  '
}

git_revamped_plan_status() {
  git_revamped_plan_status_all=""
  for git_revamped_plan_status_option in status-left status-right; do
    git_revamped_plan_status_now=$(tmux show-option -gqv "${git_revamped_plan_status_option}" 2>/dev/null) || git_revamped_plan_status_now=""
    git_revamped_plan_status_all="${git_revamped_plan_status_all} ${git_revamped_plan_status_now}"
    case "${git_revamped_plan_status_now}" in
    *"#{git"*"}"*) git_revamped_plan_status_new=$(git_revamped_replaced "${git_revamped_plan_status_now}") || return ;;
    *) continue ;;
    esac
    [ "${git_revamped_plan_status_new}" != "${git_revamped_plan_status_now}" ] || continue
    git_revamped_emit set-option -gq "${git_revamped_plan_status_option}" "${git_revamped_plan_status_new}"
  done
  git_revamped_plan_status_used=$(git_revamped_used "${git_revamped_plan_status_all}") || return
  [ "${git_revamped_plan_status_used}" = "${GIT_REVAMPED_S_published}" ] || git_revamped_emit set-option -gq @git_revamped_published "${git_revamped_plan_status_used}"
  GIT_REVAMPED_S_published="${git_revamped_plan_status_used}"
}

git_revamped_plan() {
  GIT_REVAMPED_KEY=""
  git_revamped_load || return
  git_revamped_version || return
  git_revamped_tools || return
  GIT_REVAMPED_KEYS=$(git_revamped_held) || return
  GIT_REVAMPED_PLAN="" GIT_REVAMPED_SKIPPED="" GIT_REVAMPED_CLASHED=""
  git_revamped_plan_keys
  git_revamped_plan_status
}

git_revamped_apply() {
  git_revamped_plan || return
  git_revamped_apply_status=0
  git_revamped_deliver || git_revamped_apply_status=1
  if [ "${GIT_REVAMPED_S_render}" = options ]; then
    revamped_ticker_start "${REVAMPED_LIB%/lib}/bin/git-revamped" || return
  else
    tmux set-option -gqu @git_revamped_ticker_pid 2>/dev/null || :
  fi
  return "${git_revamped_apply_status}"
}
