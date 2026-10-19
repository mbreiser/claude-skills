# claude-skills

Claude Code skills I use across my workflow. Each skill is a self-contained directory with a `SKILL.md` frontmatter file (and optionally helper scripts, tests, fixtures).

## Install

Symlink everything into `~/.claude/skills/`:

```bash
git clone https://github.com/mbreiser/claude-skills.git
cd claude-skills
./install.sh
```

`install.sh` is idempotent. Running again after a `git pull` is safe — symlinks already pointing at the right place are skipped. Pass `--force` to replace pre-existing real directories or symlinks pointing elsewhere (existing real directories are backed up to `<name>.backup-<timestamp>` rather than deleted).

To install a single skill manually:

```bash
ln -s "$(pwd)/codex-plan-review" ~/.claude/skills/codex-plan-review
```

## Skills

| Skill | Purpose |
|---|---|
| [codex-plan-review](codex-plan-review/) | GPT-5.5 second opinion on an implementation plan before code is written. Runs standard + adversarial reviews in parallel via the Codex CLI, reconciles against an independent Claude pass, surfaces agreements / disagreements / open questions. |
| [codex-diff-review](codex-diff-review/) | GPT-5.5 second opinion on a code change (working-tree or branch diff) before commit or merge. Same parallel-reviews + reconciliation pattern as `codex-plan-review`, applied to written code. |
| [codex-skill-review](codex-skill-review/) | GPT-5.5 second opinion on an already-drafted Claude Code skill — description trigger quality, workflow ergonomics, `bin/` robustness, sibling overlap, whether the skill earns its place in the suite. Same parallel-reviews + reconciliation pattern, applied to skills themselves. |
| [instruments](instruments/) | Control Digilent Analog Discovery 3 (AD3) and Saleae Logic Pro 8 test instruments via Python. Capture waveforms, generate trigger/stimulus signals, analyze oscilloscope / logic-analyzer traces. |
| [nano-banana-artwork](nano-banana-artwork/) | Generate consistent character artwork via Google's Nano Banana Pro (gemini-3-pro-image-preview). Themed posters, logos, character sets with cross-image consistency. |
| [kicad-design-review](kicad-design-review/) | KiCad PCB schematic review. Python extractor produces deterministic structured facts (BOM × netlist × schematic × positions, with confidence flags); skill synthesizes the human-readable design-review report. |
| [pdf-sidecar](pdf-sidecar/) | Extract a PDF into a cached sidecar of markdown + images so Claude reads the markdown instead of paying tokens to re-read the raw PDF on every session. Marker backend by default, Docling on `--high-fidelity`. Built-in verification gate compares baseline word/image counts against what the backend actually emitted. |
| [power](power/) | Switch, power-cycle, and measure lab power outlets across devices — Tapo P316M strips over the LAN (python-kasa) and Zigbee plugs via Zigbee2MQTT — with shared outlet aliases, wait-for-boot cycling, per-outlet W/V/A, and CSV logging. CLI plus an importable `labpower` Python module. |
| [interview](interview/) | Requirements interview before work starts: a few questions per turn with proposed defaults, a visible open-items list, and a short brief the user confirms. Invoke with `/interview`. |
| [better-ui](better-ui/) | Audit and improve an existing interface — hierarchy, affordance, feedback, states, tooltips, keyboard, contrast, responsiveness — within the project's design system, with browser-verified fixes. Ships an audit checklist. Invoke with `/better-ui`. |
| [animate](animate/) | Motion best practices for apps: purpose, durations, easing, compositor-only properties, FLIP, rAF loops, View Transitions, reduced motion, and the "never animate a measurement" rule for instrument UIs. Ships a cheat sheet with snippets. Invoke with `/animate`. |
| [codex](codex/) | Spawn a Codex CLI agent as a delegate (research, bounded implementation, background tasks) in read-only or workspace-write / worktree mode; collects prompt, final message, event stream, and metadata per run; Claude verifies the result before reporting. Invoke with `/codex`. |
| [ste](ste/) | Write in Simplified Technical English (ASD-STE100 style): short sentences, one instruction each, active voice, one meaning per word, no idioms or filler. Session-wide or per document; code and quotes untouched. Ships a word-choice list. Invoke with `/ste`. |

## Dependencies

- **codex-plan-review** / **codex-diff-review** / **codex-skill-review** require [Codex CLI](https://github.com/anthropics/codex) (`brew install codex` or follow the upstream install) and `jq` (for orchestrator metadata).
- **instruments** requires Digilent Waveforms SDK (AD3) and/or Saleae Logic 2 (Saleae). Python 3.14 on macOS for AD3.
- **kicad-design-review** requires Python 3.10+ and `kiutils` (installed via `pyproject.toml` in the skill directory).
- **nano-banana-artwork** requires a Google AI Studio API key (`GOOGLE_GENAI_API_KEY`).
- **pdf-sidecar** requires `uv` (for PEP 723 inline-deps). The default invocation is `uv run --script --with marker-pdf bin/pdf-sidecar.py paper.pdf`; `--high-fidelity` uses Docling instead (`--with docling`). Both backends are pulled lazily — only `pypdf` is in the script's PEP 723 header (used for the cheap baseline pass that detects scanned PDFs and seeds verification).
- **power** requires `uv` (the `bin/power` wrapper runs the package from its own `.venv/`; python-kasa is pinned to its unreleased TPAP branch, fetched from GitHub on first sync). Tapo strips need to be reachable on the LAN. Zigbee plugs need a Zigbee coordinator dongle plus Mosquitto and Zigbee2MQTT running locally (setup in the skill's `SKILL.md`).

- **codex** requires the Codex CLI (`codex` on PATH) and a signed-in ChatGPT/OpenAI account; defaults to model `gpt-6-astra` (override with `CODEX_MODEL` or `--model`). The `interview`, `better-ui`, `animate`, and `ste` skills have no dependencies.

Skills that need additional setup describe it in their own `SKILL.md` body.

## Updating

```bash
cd ~/Documents/GitHub/claude-skills   # or wherever you cloned it
git pull
```

Symlinks pick up changes automatically. No re-install needed unless a new skill was added (re-run `./install.sh` to link new skills).

## License

MIT — see [LICENSE](LICENSE).
