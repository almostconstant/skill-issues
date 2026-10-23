#!/usr/bin/env bash
set -euo pipefail

runner=$(cd "$(dirname "$0")" && pwd)/run.sh
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
mkdir -p "$tmp/bin" "$tmp/task" "$tmp/state"
export XDG_STATE_HOME="$tmp/state" PATH="$tmp/bin:$PATH"
export EXPECTED_PROMPT=$'-Prompt with '\''quotes'\'' and $(touch should-not-exist)\nsecond line\n'

# Stub only the process boundary; no network or real model calls.
printf '%s\n' '#!/usr/bin/env bash' \
  'set -euo pipefail' \
  '[[ $# == 10 && $1 == --mode && $2 == json && $3 == --session-dir ]]' \
  '[[ $5 == --model && $6 == test/model && $7 == --thinking && $8 == high ]]' \
  '[[ $9 == -- && ${10} == "$EXPECTED_PROMPT" ]]' \
  '[[ -z $(read -r -n 1 char && printf unexpected) ]]' \
  'printf "{\"type\":\"agent_settled\",\"aborted\":false}\n"' \
  'printf "stub diagnostic\n" >&2' \
  'case "$SCENARIO" in' \
  '  success|error|hang) printf "{\"type\":\"session\"}\n" > "$4/session.jsonl" ;;' \
  '  empty) : > "$4/session.jsonl" ;;' \
  '  missing) ;;' \
  'esac' \
  'if [[ $SCENARIO == error ]]; then exit 7; fi' \
  'if [[ $SCENARIO == hang ]]; then' \
  '  sleep 60 &' \
  '  worker=$!' \
  '  trap '\''wait "$worker" || true; exit 143'\'' TERM' \
  '  printf "%s\\n" "$worker" > "$CONTROL_DIR/worker.pid"' \
  '  printf "%s\\n" "$$" > "$CONTROL_DIR/ready"' \
  '  wait "$worker"' \
  '  printf unexpected > "$CONTROL_DIR/finished"' \
  'fi' \
  > "$tmp/bin/pi"
chmod +x "$tmp/bin/pi"
cd "$tmp/task"
printf '%s' "$EXPECTED_PROMPT" > "$tmp/expected-prompt"

for scenario in success error missing empty; do
  export SCENARIO=$scenario
  status=0
  dir=$(bash "$runner" test/model high "$EXPECTED_PROMPT" 2> "$tmp/error") || status=$?
  case "$scenario" in
    success) [[ $status == 0 ]] ;;
    error) [[ $status == 7 ]] ;;
    missing|empty) [[ $status == 1 ]]; grep -q 'No nonempty session' "$tmp/error" ;;
  esac
  cmp "$tmp/expected-prompt" "$dir/prompt.txt"
  grep -Fxq "cwd=$PWD" "$dir/metadata.txt"
  grep -Fxq 'model=test/model' "$dir/metadata.txt"
  grep -Fxq 'effort=high' "$dir/metadata.txt"
  grep -Eq '^start=.+Z$' "$dir/metadata.txt"
  grep -Eq '^end=.+Z$' "$dir/metadata.txt"
  grep -Fxq "exit_status=$status" "$dir/metadata.txt"
  pi_status=0
  if [[ $scenario == error ]]; then pi_status=7; fi
  grep -Fxq "pi_exit_status=$pi_status" "$dir/metadata.txt"
  [[ -s "$dir/events.jsonl" && -s "$dir/stderr.log" ]]
  [[ $(stat -c %a "$dir") == 700 ]]
  [[ $(stat -c %a "$dir/prompt.txt") == 600 ]]
  if [[ $scenario == success || $scenario == error ]]; then
    grep -Fxq "$dir/sessions/session.jsonl" "$dir/session-paths.txt"
  else
    [[ ! -s "$dir/session-paths.txt" ]]
  fi
done

export SCENARIO=success
bash "$runner" test/model high "$EXPECTED_PROMPT" > "$tmp/parallel-1" &
first=$!
bash "$runner" test/model high "$EXPECTED_PROMPT" > "$tmp/parallel-2" &
second=$!
wait "$first"
wait "$second"
[[ $(< "$tmp/parallel-1") != "$(< "$tmp/parallel-2")" ]]
[[ -s "$(< "$tmp/parallel-1")/session-paths.txt" ]]
[[ -s "$(< "$tmp/parallel-2")/session-paths.txt" ]]

for signal in TERM INT; do
  export SCENARIO=hang CONTROL_DIR="$tmp/$signal"
  mkdir "$CONTROL_DIR"
  # Reset INT ignored by asynchronous shell jobs before starting the runner.
  env --default-signal=INT bash "$runner" test/model high "$EXPECTED_PROMPT" \
    > "$CONTROL_DIR/run-dir" &
  runner_pid=$!
  for attempt in {1..100}; do
    [[ -s "$CONTROL_DIR/ready" ]] && break
    sleep 0.02
  done
  [[ -s "$CONTROL_DIR/ready" ]]
  kill -s "$signal" "$runner_pid"
  status=0
  wait "$runner_pid" || status=$?
  expected=143
  if [[ $signal == INT ]]; then expected=130; fi
  [[ $status == "$expected" ]]
  dir=$(< "$CONTROL_DIR/run-dir")
  grep -Fxq "exit_status=$expected" "$dir/metadata.txt"
  grep -Fxq 'pi_exit_status=143' "$dir/metadata.txt"
  grep -Fxq "$dir/sessions/session.jsonl" "$dir/session-paths.txt"
  grep -Eq '^end=.+Z$' "$dir/metadata.txt"
  ! kill -0 "$(< "$CONTROL_DIR/ready")" 2> /dev/null
  ! kill -0 "$(< "$CONTROL_DIR/worker.pid")" 2> /dev/null
  [[ ! -e "$CONTROL_DIR/finished" ]]
done

for args in missing invalid-effort empty-model empty-prompt; do
  status=0
  case "$args" in
    missing) bash "$runner" ;;
    invalid-effort) bash "$runner" test/model bogus "$EXPECTED_PROMPT" ;;
    empty-model) bash "$runner" '' high "$EXPECTED_PROMPT" ;;
    empty-prompt) bash "$runner" test/model high '' ;;
  esac > /dev/null 2> "$tmp/error" || status=$?
  [[ $status == 2 ]]
done
mkdir "$tmp/no-commands"
for missing in pi setsid; do
  dependency_path="$tmp/no-commands"
  if [[ $missing == setsid ]]; then dependency_path="$tmp/bin"; fi
  status=0
  PATH="$dependency_path" "$BASH" "$runner" test/model high "$EXPECTED_PROMPT" \
    > /dev/null 2> "$tmp/error" || status=$?
  [[ $status == 127 ]]
  grep -Fxq "Required command not found: $missing" "$tmp/error"
done
[[ ! -e should-not-exist ]]
printf 'Runner tests passed: success, failures, parallel runs, TERM/INT cancellation, metadata, quoting, privacy, validation.\n'
