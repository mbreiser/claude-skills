# Five new skills — what was built and which option was chosen (2026-10-19)

Request: `/interview`, `/betterUI`, `/animate`, `/codex`, `/ste`. Each had more than one
reasonable reading or implementation. This note records the choice made, the alternatives,
and how to switch. All five live in this repo and are symlinked into `~/.claude/skills/` by
`install.sh`; none has been run through the skill-creator eval loop yet.

## Where they live

| Chosen | Alternative | Why |
|---|---|---|
| `claude-skills/<name>/` + symlink (same as the other personal skills) | `~/.claude/skills/<name>/` directly, or project-level `.claude/skills/` in webDisplayTools | They are general-purpose, not G6-specific, and this repo is where the rest of the personal suite is versioned. |

## Naming

| Requested | Chosen | Why |
|---|---|---|
| `/betterUI` | `/better-ui` | Skill names must be lowercase letters, digits and hyphens. `betterui` would also be legal; the hyphenated form matches the suite (`codex-plan-review`, `pdf-sidecar`). Rename the directory and the `name:` field together if you prefer `betterui`. |
| the other four | unchanged | |

## `/interview`

| Option | Chosen? | Notes |
|---|---|---|
| Open-ended Q&A until the user says stop | partly | The stopping rule is **both** an empty open-items list **and** user confirmation ("all good"); "just build it" ends it early with stated defaults. |
| Fixed questionnaire | no | Batches of 2–4 questions per turn, each with a proposed default, using `AskUserQuestion` when available. |
| Interview only, no artifact | no | Ends with a one-page brief (template in the skill), written to `docs/development/<topic>-brief.md` when that folder exists, otherwise beside the work or inline. |
| Start building during the interview | no | Nothing but the brief is drafted until confirmed. |

## `/better-ui`

| Option | Chosen? | Notes |
|---|---|---|
| Visual redesign / restyle | no | Scope is friction removal in an existing UI within the project's own design system (tokens, tooltip rules, pinned tests). Redesign-from-scratch is excluded in the description. |
| Audit only (report) | no | Audit → prioritize (frequency × severity) → implement the top items → verify in the browser → report with screenshots. |
| Generic heuristics inline | partly | Short heuristics list in `SKILL.md`; the full checklist (hierarchy, affordance, feedback, states, safety, keyboard/contrast, density, consistency) is `references/audit-checklist.md`. |
| Include motion | no | Hands animation work to `/animate`. |

## `/animate`

| Option | Chosen? | Notes |
|---|---|---|
| Framework-specific (React, Framer Motion, GSAP) | no | Vanilla CSS/Web Animations API/rAF/View Transitions/FLIP/three.js, matching the no-build web tools. A library-specific reference file can be added later. |
| Marketing-style "delight" motion | no | Tool-UI defaults: 100–350 ms, compositor-only properties, reduced-motion path required, and an explicit **"never animate a measurement"** rule for instrument and data views. |
| Principles only | no | `references/motion-cheatsheet.md` has durations, easing tokens, and copy-paste snippets (enter/exit, grid-rows collapsible, stagger, FLIP, View Transitions fallback, pausable time-based rAF loop, reduced-motion JS). |

## `/codex`

| Option | Chosen? | Notes |
|---|---|---|
| Thin wrapper: Claude calls `codex exec` ad hoc | no | `bin/run-codex.sh` standardizes flags, timeout, prompt-on-stdin, and a per-run directory (`prompt.md`, `last-message.md`, `events.jsonl`, `stderr.log`, `meta.json`) under `.codex-review/` (already gitignored in webDisplayTools; the script warns elsewhere). |
| Default sandbox | `read-only` | `--mode workspace-write` for edits, `--worktree` to keep them off the current checkout. The "dangerously bypass" flags are deliberately not exposed. |
| Approval handling in write mode | `approval_policy="never"` | `codex exec` has no interactive approver; without this a write run can stall. Verified: write-mode smoke test created a file in a scratch repo. |
| Model | `gpt-6-astra` | `~/.codex/config.toml` names `gpt-6.1-sol`, but the sibling review skills recorded on 2026-10-17 that this account rejects `gpt-5.5` and `gpt-6.1-sol` and accepts `gpt-6-astra`. Smoke test confirmed `gpt-6-astra` works (12 s). Override with `--model` or `CODEX_MODEL`. |
| Overlap with `codex-plan-review` / `codex-diff-review` | kept separate | Those remain the review path; `/codex` is delegation (research, bounded implementation, background work) and says so in its description. |
| Trust Codex's summary | no | Skill requires `git diff` + tests in write mode and spot-checking claims in research mode before reporting. |
| Session continuation | `--resume` | Maps to `codex exec resume --last`. |

## `/ste`

| Option | Chosen? | Notes |
|---|---|---|
| Full ASD-STE100 dictionary | no | The dictionary is a licensed document. `references/word-list.md` holds the common software/lab substitutions, filler to delete, idioms to replace, and project terms to keep. |
| Apply to everything | no | Prose, docs, UI copy, errors, procedures, tickets — **not** code, identifiers, commands, paths, logs, or quoted text. |
| Scope | session-wide by default | `/ste` alone = rest of the session until told to stop; `/ste <file or topic>` = that text only. |
| Spelling | American English | Matches the global CLAUDE.md rule. |
| Sentence limits | 20 words (procedures), 25 (descriptions), ≤6 sentences per paragraph | The usual STE figures. |

## Not done yet

- No eval/benchmark runs (skill-creator loop) and no description-trigger optimization. All five are subjective-output skills except `/codex`; `/codex` had two smoke tests (read-only reply, workspace-write file creation), both passed.
- Nothing committed in this repo.
