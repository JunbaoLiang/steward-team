# T3 CLI cheat sheet

Tested against T3 Code 0.1.13 (December 2026).

CLI path: `~/.t3/bin/t3` (written `t3` below). The T3 Code desktop app must be running; it is the server.
Thread ids look like `mcp:xxxxxxxx-...`; always pass them quoted.

## Models per role (verified)

| Role | provider | model | option |
|---|---|---|---|
| Steward / HQ steward | `antigravity` | `gemini-4-neon` | `thought_level=high` |
| Planner (plans, hard problems, reviews) | `claudeAgent` | `claude-opus-5-5` | `effort=xhigh` |
| Executor | `claudeAgent` | `claude-sonnet-5-5` | `effort=medium` |

Note: T3 rejects `gemini-4-neon-high`. Set the level with `--option thought_level=high`.

## Start a thread

```bash
# Planner (Opus, effort xhigh)
t3 thread start <project path> - --title "🧠 Plan: <topic>" \
  --provider claudeAgent --model claude-opus-5-5 --option effort=xhigh < brief.md

# Executor (Sonnet, effort medium). Standalone git repos only: own worktree per executor
t3 thread start <project path> - --title "🔧 <task>" \
  --provider claudeAgent --model claude-sonnet-5-5 --option effort=medium \
  --worktree main --branch steward/<short-name> < brief.md

# Steward (Gemini Neon, high)
t3 thread start <project path> - --title "🧭 Steward" \
  --provider antigravity --model gemini-4-neon --option thought_level=high < brief.md
```

- `-` reads the message from stdin. Always write long briefs to a file and pass `< file`; never inline them on the command line.
- Without `--wait`: returns immediately and prints the thread id; the task runs in the background. **This is the default.** Don't block on long tasks.
- With `--wait --json`: waits until the agent finishes and prints `{"threadId","status","reply","error"}`. Only for short exchanges that finish within a few minutes. Exit code 1 = failed, 2 = waiting for an answer.
- Non-git folders (papers, data) cannot use `--worktree`; run in place, one executor per file set.
- A project is a standalone repo only if `git -C <path> rev-parse --show-toplevel` prints exactly `<path>`. Only then use `--worktree`.

## Talk to an existing thread

```bash
t3 thread send "<thread id>" - --wait --json < followup.md   # follow-up, continues the same conversation
t3 thread send "<thread id>" "one-line message"              # fire and forget
```

If the thread is busy, the message queues as its next turn; nothing is interrupted.

## Check status

```bash
t3 thread show "<thread id>" --json --messages 3   # .thread.status / .messages[]
t3 thread list --project <project path> --json     # all threads in a project, newest first
```

Each `list` entry has `status`, `title`, `model`, `link` (clickable T3 link), `pendingBackgroundTasks`, `settled`.

## Add a project to T3

```bash
t3 project add --title "<name>" <project path>
```

## Safety

Threads started from the CLI run in **full-access mode**: no approval prompts, ever. The only guardrails are the ones written into the brief; see "Hard rules" in SKILL.md.
