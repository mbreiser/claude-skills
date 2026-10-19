---
name: interview
description: Interview the user about a task, feature, design, or document before any work starts, and keep going until every open question is settled and the user says the brief is good. Asks a few focused questions per turn, proposes defaults, tracks what is still open, and ends by writing a short brief the user confirms. Use whenever the user says "interview me", "ask me questions first", "let's spec this out", "help me think through", "I'm not sure what I want yet", or hands over a vague or large request ("build me a dashboard", "redesign the console") where guessing would waste a build. Do NOT use for a clear, small request the user already specified, or for a question the code can answer.
---

# /interview

Turn a vague request into a brief both of you agree on, by asking questions until nothing material is left open. The work itself starts only after the user says the brief is good.

## Why this exists

Building on a guess costs a full round trip when the guess is wrong, and the user often does not know what they want until someone asks. A good interview surfaces the decision the user has not made yet, offers a sensible default, and records the answer. The output is a brief short enough to re-read in a minute.

## How to run the interview

**Open by restating.** In two or three sentences, say what you think the user is asking for and what you would build by default. This gives them something concrete to correct, which is faster than answering open questions from zero.

**Ask in small batches.** Two to four questions per turn, never a questionnaire. Use `AskUserQuestion` when it is available so each question carries options; put your recommended default first and mark it. Free-text answers are fine when the options are unknowable.

**Cover the ground in this order**, skipping anything the request already answers:

1. **Goal and user.** What problem does this solve, and for whom? A lab member at the bench, a student, a future maintainer? One sentence each.
2. **Scope.** What is in, what is out, what is explicitly deferred. Push for the smallest version that is still useful.
3. **Inputs and outputs.** Files, formats, URLs, data shapes, where results go. Ask for an example when one exists.
4. **Constraints.** Platform, dependencies the user will not accept, deadlines, things that must not change (file formats, URLs, storage keys, published behavior).
5. **Success criteria.** How will the user know it is done and right? A test, a screenshot, a bench run, a number?
6. **Edge cases and failure.** What happens with bad input, no connection, a half-finished run? Which of these matter now versus later?
7. **Existing material.** Prior attempts, docs, tickets, sibling tools, conventions the work must follow. Read them before asking about them.

**Propose, do not just ask.** For each question, say what you would pick if the user shrugs. "Default: keep the current layout and add a toggle. Agree?" is answerable in one word. A bare "what layout do you want?" is not.

**Track open items visibly.** At the end of each turn, list what is still open in one line per item. Drop items as they close. When the list is empty, say so and move to the brief.

**Research between turns.** If a question can be answered by reading the repo, the docs, or a linked ticket, do that instead of asking. Come back with "I checked X, it already does Y, so I assume Z" rather than a question.

**Challenge gently.** When an answer conflicts with an earlier one, or with something in the code, say so and ask which wins. When a requested scope looks larger than the goal needs, name the smaller version and ask whether it would do.

## Stopping rule

The interview ends when **both** are true: your open-items list is empty, and the user confirms the brief. "All good", "looks right", "go" count as confirmation. If the user says "just build it" before the list is empty, state the defaults you will use for the remaining items and proceed under those assumptions.

Do not stall on items that do not change the first version. Mark them "decide later" in the brief and move on.

## The brief

Write the brief to a file when the work is more than a one-off (default `docs/development/<topic>-brief.md` in a repo that has that folder, otherwise next to the work or where the user says), and show it inline either way. Keep it under a page.

```markdown
# <Topic> — brief (<YYYY-MM-DD>)

**Goal.** <one sentence: problem and user>
**Done when.** <the success criteria, concrete>

## In scope
- ...

## Out of scope / later
- ...

## Decisions
- <question> → <answer> (<why, if not obvious>)

## Inputs / outputs
- ...

## Constraints
- ...

## Open (decide later)
- ...
```

After the user confirms, the brief is the contract. If a later discovery would change it, update the file and say so rather than quietly drifting.

## Things that go wrong

- **Interrogation.** Ten questions in one message gets three answers and a tired user. Batch small.
- **Asking what the repo knows.** Read first.
- **No default.** Every question should be answerable with "yes".
- **Interviewing forever.** Items that do not affect the first version go in "Open (decide later)".
- **Starting to build mid-interview.** Draft nothing but the brief until the user confirms it, unless they tell you to go.
