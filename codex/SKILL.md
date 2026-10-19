---
name: codex
description: Spawn an OpenAI Codex agent (GPT via the Codex CLI) as a delegate — to research a codebase, answer a question with a second model, draft or implement a bounded change in a sandbox or worktree, or run a long task in the background while Claude continues — and then read, verify, and report its result. Use whenever the user says "/codex", "ask Codex", "have Codex do it", "spawn Codex", "hand this to GPT", "let another model try", "get Codex to implement/investigate X", or wants parallel work from a second agent. Do NOT use for review of a plan or diff (use codex-plan-review / codex-diff-review), and do not use when the task is a handful of tool calls Claude can do directly.
---

# /codex — delegate a task to a Codex agent

Run a Codex CLI agent on a bounded task, keep its outputs on disk, verify what it did, and report. Codex is a capable second pair of hands and a different model; it is not an oracle, so its result is checked like any other contributor's.

## When delegation pays

- **Independent work** that would otherwise block you: a survey of a subsystem, a migration across many files, a draft of a module you then integrate.
- **A second model's view** on an open question where a different training mix may notice something else.
- **Long tasks** the user wants off the critical path while you keep working here.

Skip delegation when the job is a lookup or a few edits; the handoff costs more than the work. For a review of a plan or a diff, the sibling skills `codex-plan-review` and `codex-diff-review` already run the parallel standard + adversarial pattern.

## Workflow

### 1. Write the brief

A Codex agent sees only the prompt and the working directory. Put in the prompt everything you would tell a new teammate:

- the goal in one sentence and what "done" looks like;
- the files or area to start from, with paths;
- constraints: conventions from the project's `CLAUDE.md` that apply, what not to touch, tests to run, formatting rules;
- the shape of the answer you want back (a markdown report with sections, a list of files changed, a patch summary);
- for research tasks: "do not modify files".

Save a brief longer than a few lines to a file and pass `--prompt-file`. State what you already ruled out so Codex does not redo it.

### 2. Choose the mode

| Mode | Use for | Flags |
|---|---|---|
| `read-only` (default) | research, questions, audits, draft text returned in the message | `--mode read-only` |
| `workspace-write` | edits in the current checkout; you will review the diff | `--mode workspace-write` |
| `workspace-write` in a worktree | edits that must not touch this checkout; Codex commits on its own branch | `--mode workspace-write --worktree` |

Default to read-only. Use write mode only when the user asked for Codex to make changes, and prefer `--worktree` when you have uncommitted work of your own or another writer is active. Never pass the Codex "dangerously bypass" flags; the script does not expose them on purpose.

### 3. Run it

```bash
bash ~/.claude/skills/codex/bin/run-codex.sh --mode read-only --prompt-file .codex-review/brief.md
```

The script runs `codex exec` with the prompt on stdin, a wall-clock timeout (default 900 s, `--timeout`), the model from `--model` or `CODEX_MODEL` (default `gpt-6-astra`, the id this account accepts; `~/.codex/config.toml` may name a different default), and writes a run directory under `.codex-review/` with `prompt.md`, `last-message.md`, `events.jsonl`, `stderr.log`, and `meta.json`. It prints the `meta.json` path. `.codex-review/` should be gitignored in the repo; the script warns when it is not.

Anything that may take more than two minutes goes in the background (Bash `run_in_background`), and you keep working until the completion notice arrives. Do not poll.

Other options: `--cd DIR` to point Codex at another repo, `--image FILE` to attach a screenshot, `--resume` to continue the most recent Codex session with a follow-up prompt (useful for "now also do Y" without re-sending the context).

Exit codes: `0` finished, `1` Codex reported failure, `2` setup problem (CLI missing, bad arguments), `124` timeout, `130` interrupted.

### 4. Read the result

Read `last-message.md` first; it is Codex's final answer. Open `events.jsonl` only when you need to see what it ran or which files it touched. If `rc` is non-zero or `timed_out` is true, say so; do not present a partial message as a finished result.

### 5. Verify before you report

Codex's claims get the same treatment as a teammate's pull request:

- **Write mode:** run `git status` and `git diff` (or inspect the worktree branch). Read every changed file. Run the project's tests and formatter check. Look for scope creep, deleted tests, new dependencies, hard-coded values, and changes outside the brief.
- **Research mode:** spot-check two or three of its specific claims against the code before relaying them. A path that does not exist or a function that does not do what it says is a sign to distrust the rest.
- **Disagreement:** when Codex's conclusion differs from yours, present both with the evidence rather than picking silently.

### 6. Report to the user

Lead with the outcome and whether you verified it. Then: what Codex changed or found, what you checked, what you did not check, and the run directory path so the user can read the raw output. Mention the mode and model in one line. Quote Codex only where its wording matters; otherwise summarize.

## Things that go wrong

- **A thin brief.** Codex cannot see this conversation. If the prompt would not get a new hire started, rewrite it.
- **Write mode by default.** Research and questions are read-only. Edits need the user's ask.
- **Trusting the summary.** Codex reports success in the same tone whether or not it succeeded. Verify.
- **Polling a background run.** The completion notice arrives on its own.
- **Leaving a worktree behind.** When the user is done with a `--worktree` run, say where the branch is and offer to clean it up; do not delete it unasked.
- **Reaching for this skill for reviews.** Use `codex-plan-review` or `codex-diff-review`; they already encode the reconciliation format.
