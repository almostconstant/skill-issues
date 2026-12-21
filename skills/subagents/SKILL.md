---
name: subagents
description: Delegate bounded work to Pi subagents and collect the result in the current session. Use Rex for visible, interactive delegation or the headless runner for automation.
---

# Subagents

Use a Pi subagent when delegation saves time or isolates difficult work and you
will collect the result in this session. For a durable agent, use the `palatine`
skill instead. A Rex pane or a saved Pi session is not a Palatine assignment.

Give each subagent a scope, an expected output, and “Do not spawn subagents.”
Use read-only tasks or separate worktrees for parallel work. A read-only brief
is not a sandbox: restrict tools or use an isolated environment if required.
Verify results against evidence, not just the final answer. For understanding
tests, give a natural task without routing hints and keep scoring criteria
with the evaluator.

## Visible delegation with Rex

When working in Rex, prefer a new pane for work the user should be able to watch,
steer, or take over. Read the `rex` skill, confirm the target session and pane,
and keep the user's focus unless they ask to switch. Start Pi directly with the
brief as one argument; do not put secrets in command arguments. For example,
with a confirmed session ID and an absolute working directory:

```sh
rex run -s "$session_id" -c "$work_dir" --label Review --focus=false --json -- \
  pi --model "$model" --thinking "$effort" "$brief"
```

Save the returned block ID and report it for handoff. Inspect the result with
`rex capture` and use `rex block call -b "$block_id" process` to check process
state. Interactive Pi can finish its answer while the process stays open; check
the answer, not the process exit. Leave the pane available if the user will take
it over. If Rex is unavailable and the user asked for a visible pane, report the
blocker before switching to a headless run.

## Headless delegation

Use [scripts/run.sh](scripts/run.sh) when no shared pane is needed. It keeps a
private run folder outside repositories and a Pi session for inspection and
resumption. Resolve the script
relative to this skill directory, then run it from the task's working directory.
The runner requires Bash, Pi CLI (`pi`), standard Unix utilities (`date`, `find`,
`mktemp`), and util-linux `setsid` on `PATH`. Pi needs credentials for the selected
model. The tests also require GNU `env` and `stat`.

Launch an agent:

```sh
bash /absolute/path/to/subagents/scripts/run.sh \
  openai-codex/gpt-6-luna high \
  "Read MAP.md. Report navigation entry points. Do not edit files. Do not spawn subagents."
```

The runner prints its private run folder. It records the exact prompt in
`prompt.txt`, working directory, requested model/effort, start/end and exit
statuses in `metadata.txt`, and nonempty session JSONL paths in
`session-paths.txt`. It stores progress in `events.jsonl` and diagnostics in
`stderr.log`. It preserves Pi's nonzero exit status and fails if no nonempty
session was written. On `TERM` or `INT`, it sends `TERM` to Pi's process group,
waits for Pi to exit, and records session paths and exit status (`143` or `130`).
Cancellation requires processes that respond to `TERM`; `KILL` cannot run cleanup.
JSON mode can exit zero after a model error or abort;
inspect the final assistant message and settled event, not only the exit status.
Report the actual session path with the result.
Session files preserve messages, tools, and prompt state; events record progress.
Verify a session was written and inspect errors before claiming success. Resume
with `pi --session <session.jsonl>`; optionally export with
`pi --export <session.jsonl> <review.html>`. Keep logs private; review before sharing.

## Parallel headless agents with codemode

Resolve the runner's absolute path before using this example. Each promise
launches one agent from the current working directory. Use independent tasks:

```js
const runner = "/absolute/path/to/subagents/scripts/run.sh";
const quote = s => "'" + s.replaceAll("'", "'\\''") + "'";
const tasks = [
  "Read MAP.md. Report navigation entry points.",
  "Read AGENTS.md. Report mandatory agent rules.",
];
const results = await Promise.allSettled(tasks.map(task =>
  tools.bash({
    command: [
      "bash", runner, "openai-codex/gpt-6-luna", "high",
      task + " Do not edit files. Do not spawn subagents.",
    ].map(quote).join(" "),
  })
));
results.forEach((result, i) => text({ agent: i + 1, result }));
```

A fulfilled promise can contain a nonzero `exit_code`. Inspect every result and
the recorded sessions and errors before accepting the agents' work. Await all
calls; codemode cancels calls still running when its script ends.

Run `bash scripts/test-run.sh` from this skill directory to check the runner
with a stub Pi command, without model calls.

## Model selection

Choose the model first, then its reasoning effort. Start with the recommended effort and escalate only when the task or result warrants it.

| Model | Use | Starting effort |
| --- | --- | --- |
| `gpt-6-luna` | Clear, bounded, repeatable work: extraction, classification, summaries, searches, and small changes. | `high` |
| `gpt-6.1-sol` | Default for everyday and complex coding, research, debugging, and quality-sensitive work. | `medium` |
| `gpt-6-astra` | Hardest end-to-end tasks requiring sustained reasoning, tool use, and judgment. | `low` |

Escalate Luna from `high` to `xhigh`, Sol from `medium` to `high` or `xhigh`, and Astra from `low` only when needed. Prefer Sol when task boundaries are unclear; prefer Luna when success criteria are explicit.

Pi's `--thinking xhigh` is single-agent reasoning. Codex “Ultra” is separate multi-agent orchestration and does not map to a Pi thinking level. Continue coordinating parallel Pi subagents explicitly, and instruct each subagent not to spawn others.
