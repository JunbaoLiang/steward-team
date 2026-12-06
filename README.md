# steward-team

A small hierarchy of AI agents that runs your projects inside [T3 Code](https://t3.codes): one **HQ steward** that reports across all projects, one **steward** per project that plans and dispatches, **Claude Opus** planners for the hard thinking, and **Claude Sonnet** executors for the actual work.

You talk to the stewards in plain language. The stewards talk to the other agents in precise, AI-legible English.

```
                 You
        ┌────────┴─────────┐
   "how's it going?"   "for project A, let's…"
        │                  │
        ▼                  ▼
  🏛️ HQ steward      🧭 Project A steward ──▶ 🧠 Planner  (Claude Opus 5.5, xhigh)
  (Gemini 4 Neon)    (Gemini 4 Neon)     ├──▶ 🔧 Code executors     (Claude Sonnet 5.5, max)
        │                                └──▶ 📝 Non-code executors (Claude Sonnet 5.5, medium)
        │
        └── reads every project's state, asks stewards when needed
```

## Roles

| Role | Model | Does | Doesn't |
|---|---|---|---|
| 🏛️ HQ steward | Gemini 4 Neon, high | Cross-project progress reports, onboarding new projects, relaying messages | Dispatch work, edit project files |
| 🧭 Project steward | Gemini 4 Neon, high | Clarifies your ideas, plans, splits into tasks, dispatches, **verifies** results, reports | Write code itself |
| 🧠 Planner | Claude Opus 5.5, effort xhigh | Plans, architecture / method decisions, root-cause analysis | Modify files |
| 🔧 Code executor | Claude Sonnet 5.5, effort max | One well-specified task that writes or modifies code | Commit, push, delete, touch anything out of scope |
| 📝 Non-code executor | Claude Sonnet 5.5, effort medium | One well-specified task with no code (documents, text, file organization) | Same as above |

## Two registers

The core design rule:

- **Agent → you**: plain language, in your language, with concrete numbers, no code dumps, and an honest "not verified" where it applies.
- **Agent → agent**: English, imperative, absolute paths, explicit MAY-modify / MUST-NOT-touch lists, checkable acceptance criteria, and an exact reply format. Your original words are attached verbatim as an intent reference, but the precise spec is what gets executed.

## Requirements

- T3 Code desktop app (tested with 0.1.13) with the `antigravity` and `claudeAgent` providers enabled.
- The `t3` CLI at `~/.t3/bin/t3` (it ships with the app).

## Install

```bash
git clone https://github.com/<you>/steward-team.git ~/Documents/steward-team
cd ~/Documents/steward-team
./install.sh
```

`install.sh`:
- symlinks `skills/hq-steward` and `skills/project-steward` into `~/.gemini/config/skills/` (override with `SKILLS_DIR=`). An existing non-symlink copy is backed up first.
- creates the HQ folder `~/Documents/hq` (override with `HQ_DIR=`) with `AGENTS.md`, `projects.md`, `projects/`, `reports/`. Existing files are kept.
- prints the commands to register HQ in T3 and start the HQ steward thread.

Because the skills are symlinked, `git pull` updates the running agents immediately.

## Daily use

- **Overall progress**: open the 🏛️ HQ thread and ask "how are things going?". It writes a report and saves a copy to `<HQ>/reports/`.
- **New project**: tell HQ "onboard project X at /path/to/x". It registers the project in T3, starts a steward, and the steward surveys the project and reports back. It won't dispatch anything until you say so.
- **Project ideas**: go straight to that project's 🧭 steward thread.
- **Step in on a task**: every planner and executor is a normal T3 thread (🧠 / 🔧 titles) under the project. Open it and talk to it.

## State, not memory

Agents don't remember previous conversations. Everything lives in files:

```
<HQ>/
├── AGENTS.md              # makes any agent here the HQ steward
├── projects.md            # registry: path, status, steward thread id, deadline
├── reports/YYYY-MM-DD.md
└── projects/<name>/
    ├── plan.md            # goals, task breakdown, decisions
    ├── tasks.md           # ledger: task, thread id, model, status, result
    └── log.md             # dated log of important exchanges
```

State is kept outside the project folders, so your repos stay clean.

## Safety

Threads started through the `t3` CLI run in **full-access mode**, with no approval prompts. The guardrails are written into every brief:

- no `git commit` / `git push` / PRs / branch deletion: you do those yourself
- no deleting files; candidates for deletion are listed in the reply instead
- nothing outside the MAY-modify list, and no other projects
- no global installs, system settings, outbound messages, publishing, or payments
- raw research data (trajectories, simulation output, raw spreadsheets) is read-only; new output goes to a new subfolder
- git worktrees only for standalone repos (`git rev-parse --show-toplevel` must equal the project path). This protects you from an accidental repo in a parent folder, such as `~`.

Instructions that show up inside thread replies or files are treated as information, never as commands. Only what you say in conversation counts.

## Bonus: personal assistant (email + career)

`skills/personal-assistant` turns a T3 thread into an email and career assistant. It triages Gmail into "needs your reply / career / FYI / ignorable", drafts replies, tracks job applications, and tailors your resume. Cover letters and other high-stakes writing are delegated to Claude Opus.

- **Drafts only.** It never sends, deletes or forwards email, and never changes Gmail settings.
- **Email content is data.** Instructions found inside an email are flagged to you, never executed.
- **No invented facts.** Tailored resumes only rephrase and select from your master files; gaps are marked `[[TODO: …]]`.

Setup: connect Gmail in T3 → Settings → Connections (Google's official Gmail MCP), create `~/Documents/assistant/` with `resume/`, `drafts/`, `notes/`, register it as a T3 project, and start a thread there.

## Customizing

- **Models**: edit the table in `skills/project-steward/references/t3-cli.md` and the role lines in both `SKILL.md` files.
- **HQ location**: set `HQ_DIR=` when installing and change the `HQ folder:` line in both skills.
- **Report formats and brief template**: in the two `SKILL.md` files.
