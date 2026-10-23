#!/usr/bin/env bash
set -euo pipefail

if [[ $# != 3 || -z ${1:-} || -z ${3:-} ]]; then
  printf 'Usage: %s <provider/model> <effort> <prompt>\n' "$0" >&2
  exit 2
fi
case "$2" in
  off|minimal|low|medium|high|xhigh|max) ;;
  *) printf 'Invalid thinking effort: %s\n' "$2" >&2; exit 2 ;;
esac
for dependency in pi setsid; do
  command -v "$dependency" > /dev/null || {
    printf 'Required command not found: %s\n' "$dependency" >&2
    exit 127
  }
done

umask 077
log_root="${XDG_STATE_HOME:-$HOME/.local/state}/pi/subagents"
mkdir -p "$log_root"
run_dir=$(mktemp -d "$log_root/run-XXXXXX")
run_dir=$(cd "$run_dir" && pwd -P)
mkdir "$run_dir/sessions"
printf '%s' "$3" > "$run_dir/prompt.txt"
{
  printf 'cwd=%s\n' "$PWD"
  printf 'model=%s\neffort=%s\n' "$1" "$2"
  printf 'start=%s\n' "$(date -u +%FT%TZ)"
} > "$run_dir/metadata.txt"

child_pid=
pi_status=not-started
cancelled=0
finalize() {
  local status=$?
  trap - EXIT
  find "$run_dir/sessions" -type f -name '*.jsonl' -size +0c \
    > "$run_dir/session-paths.txt" || { if [[ $status == 0 ]]; then status=1; fi; }
  if [[ ! -s "$run_dir/session-paths.txt" ]]; then
    printf 'No nonempty session JSONL written. Inspect %s\n' "$run_dir" >&2
    if [[ $status == 0 ]]; then status=1; fi
  fi
  {
    printf 'pi_exit_status=%s\n' "$pi_status"
    printf 'end=%s\nexit_status=%s\n' "$(date -u +%FT%TZ)" "$status"
  } >> "$run_dir/metadata.txt"
  exit "$status"
}
cancel() {
  cancelled=$1
  if [[ -z "$child_pid" ]]; then return; fi
  trap '' INT TERM
  # Background jobs can ignore INT; use TERM for cancellation.
  # shortcut: TERM-only cleanup needs cooperative processes; add escalation if needed.
  kill -TERM -- "-$child_pid" 2> /dev/null || kill -TERM "$child_pid" 2> /dev/null || true
  pi_status=0
  wait "$child_pid" || pi_status=$?
  exit "$cancelled"
}
trap finalize EXIT
trap 'cancel 130' INT
trap 'cancel 143' TERM

# Isolate Pi so cancellation can signal its process group.
printf '%s\n' "$run_dir"
setsid pi --mode json --session-dir "$run_dir/sessions" \
  --model "$1" --thinking "$2" -- "$3" \
  < /dev/null > "$run_dir/events.jsonl" 2> "$run_dir/stderr.log" &
child_pid=$!
if [[ $cancelled != 0 ]]; then cancel "$cancelled"; fi
pi_status=0
wait "$child_pid" || pi_status=$?
exit "$pi_status"
