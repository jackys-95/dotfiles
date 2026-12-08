#!/bin/bash
# Status line derived from PS1 in ~/.bash_profile:
#   export PS1="\[\e[0;33m\]\u\[\e[0m\]@\[\e[0;32m\]\h\[\e[0m\]:\[\e[0;34m\]\w\[\e[0m\]\$"
# Colors preserved via printf; trailing "$" removed per conversion rules.
#
# Extended with (all parsed defensively from stdin JSON, omitted if absent):
#   model name | effort level | context-window usage | 5h session usage | 7d weekly usage

input=$(cat)
cwd=$(echo "$input" | jq -r '.workspace.current_dir // empty')
[ -z "$cwd" ] && cwd=$(pwd)

# Shorten home directory prefix to ~
case "$cwd" in
  "$HOME") cwd="~" ;;
  "$HOME"/*) cwd="~${cwd#$HOME}" ;;
esac

DIM_YELLOW=$'\033[2;33m'
DIM_BLUE=$'\033[2;34m'
DIM_CYAN=$'\033[2;36m'
DIM_MAGENTA=$'\033[2;35m'
DIM_RED=$'\033[2;31m'
RESET=$'\033[0m'
SEP=' | '

# --- Line 1: path, model, effort ---
line1=$(printf '%s%s%s' \
  "$DIM_BLUE" "$cwd" "$RESET")

# 1) Model name
model=$(echo "$input" | jq -r '.model.display_name // .model.id // empty' 2>/dev/null)
if [ -n "$model" ]; then
  line1="${line1}${SEP}${DIM_CYAN}${model}${RESET}"
fi

# 2) Reasoning effort level
effort=$(echo "$input" | jq -r '.effort.level // empty' 2>/dev/null)
if [ -n "$effort" ]; then
  case "$effort" in
    medium) effort="med" ;;
  esac
  line1="${line1}${SEP}${DIM_MAGENTA}eft:${effort}${RESET}"
fi

# --- Line 2: usage stats (ctx / 5h / 7d) ---
line2=""

# Format seconds-until-reset from an epoch timestamp, e.g. "2h14m" or "3d5h".
fmt_reset() {
  local resets_at="$1"
  [ -z "$resets_at" ] && return
  local now remaining
  now=$(date +%s)
  remaining=$((resets_at - now))
  [ "$remaining" -le 0 ] && return
  local d=$((remaining / 86400))
  local h=$((remaining % 86400 / 3600))
  local m=$((remaining % 3600 / 60))
  if [ "$d" -gt 0 ]; then
    printf '%dd%dh' "$d" "$h"
  elif [ "$h" -gt 0 ]; then
    printf '%dh%dm' "$h" "$m"
  else
    printf '%dm' "$m"
  fi
}

# 3) Context-window usage
ctx_used=$(echo "$input" | jq -r '.context_window.used_percentage // empty' 2>/dev/null)
if [ -n "$ctx_used" ]; then
  ctx_used_fmt=$(printf '%.0f' "$ctx_used" 2>/dev/null)
  [ -z "$ctx_used_fmt" ] && ctx_used_fmt="$ctx_used"
  line2="${DIM_YELLOW}ctx:${ctx_used_fmt}%${RESET}"
fi

# 4) Current plan session usage (5-hour window)
five_hour=$(echo "$input" | jq -r '.rate_limits.five_hour.used_percentage // empty' 2>/dev/null)
if [ -n "$five_hour" ]; then
  five_hour_fmt=$(printf '%.0f' "$five_hour" 2>/dev/null)
  [ -z "$five_hour_fmt" ] && five_hour_fmt="$five_hour"
  five_hour_reset=$(fmt_reset "$(echo "$input" | jq -r '.rate_limits.five_hour.resets_at // empty' 2>/dev/null)")
  [ -n "$five_hour_reset" ] && five_hour_fmt="${five_hour_fmt}% (${five_hour_reset})" || five_hour_fmt="${five_hour_fmt}%"
  [ -n "$line2" ] && line2="${line2}${SEP}"
  line2="${line2}${DIM_RED}5h:${five_hour_fmt}${RESET}"
fi

# 5) Weekly usage (7-day window)
seven_day=$(echo "$input" | jq -r '.rate_limits.seven_day.used_percentage // empty' 2>/dev/null)
if [ -n "$seven_day" ]; then
  seven_day_fmt=$(printf '%.0f' "$seven_day" 2>/dev/null)
  [ -z "$seven_day_fmt" ] && seven_day_fmt="$seven_day"
  seven_day_reset=$(fmt_reset "$(echo "$input" | jq -r '.rate_limits.seven_day.resets_at // empty' 2>/dev/null)")
  [ -n "$seven_day_reset" ] && seven_day_fmt="${seven_day_fmt}% (${seven_day_reset})" || seven_day_fmt="${seven_day_fmt}%"
  [ -n "$line2" ] && line2="${line2}${SEP}"
  line2="${line2}${DIM_BLUE}7d:${seven_day_fmt}${RESET}"
fi

printf '%s\n' "$line1"
[ -n "$line2" ] && printf '%s\n' "$line2"

