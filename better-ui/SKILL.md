---
name: better-ui
description: Audit and improve the user interface of an existing app, page, tool, or component — layout, hierarchy, spacing, affordance, feedback, states, tooltips, keyboard use, contrast, and responsiveness — then implement the highest-value fixes within the project's own design system and verify them in the browser. Use whenever the user says "better UI", "improve the interface", "this looks cluttered", "polish this page", "make it easier to use", "UX pass", "the layout is confusing", or asks for a review of how a screen looks or feels, even when they do not say "UI". Do NOT use for a full visual redesign from scratch, for pure styling of a brand-new page, or for animation-only work (use /animate).
---

# /better-ui

Make an existing interface clearer and easier to use, in small verified steps, without breaking the conventions the project already has.

## Principles

- **Fix what users trip over, not what looks unfashionable.** The best improvements remove a question the user had to ask ("which button starts it?", "did that save?"). Restyling for taste is low value and often regresses something.
- **Use the project's system.** Tokens, fonts, spacing scale, component patterns, tooltip rules, tests. A fix that introduces a new color literal or a second button style makes the UI worse even when the one spot looks better.
- **Small diffs, verified.** One concern per change, checked in the browser, so a regression is easy to find and easy to revert.

## Workflow

### 1. Learn the house rules first

Read the project's `CLAUDE.md`, design-system notes, and any UI tests before touching anything. Look for: color tokens and theme blocks, typography, spacing conventions, tooltip rules, accessibility requirements, test files that pin UI text or tokens, and forbidden operations (for example "never run the formatter on HTML"). Note them in one short list; every later change is checked against it.

### 2. Look at it as a user

Open the page (preview tools, or a local server) and walk the main task once without reading the code. Take a snapshot and a screenshot at desktop width and at a narrow width. Record, in the user's words, each moment of friction:

- Where did you hesitate? What were you looking for?
- What did you click that did nothing, or did something unexpected?
- What state was unclear: connected or not, saved or not, running or idle, error or fine?
- What is on screen that you never needed, and what did you need that was hidden?

### 3. Audit against the checklist

Go through `references/audit-checklist.md` and mark each item pass / fail / not applicable, with the element it refers to. The checklist covers hierarchy, grouping, affordance, feedback, states (empty, loading, error, disabled), labels and tooltips, keyboard and focus, contrast and color use, density and responsiveness, and consistency. Skip items the project's rules already settle.

### 4. Prioritize

Rank findings by **frequency × severity**: how often a user meets it, and how bad it is when they do (data loss or wrong action > confusion > mild annoyance). Present the top five to eight as a short table with the proposed fix and the size of the change. If one item needs a decision only the user can make (removing a feature, changing a workflow), ask that one question and proceed with the rest.

### 5. Implement, smallest high-impact first

For each fix:

- Change one concern. Touch the markup, the tokens, and the handler only as far as that concern needs.
- Keep every interactive element's tooltip or label accurate after the change; stale help text is worse than none.
- Add or update the project's UI tests where they pin the thing you changed (text, tokens, contrast).
- Verify in the browser: snapshot for structure and text, inspect for computed styles, resize for narrow width and dark or light theme if the project has them, then screenshot.

### 6. Report

Lead with what changed for the user ("Connect is now the only green button on the bar; status reads 'Connected · rig5' instead of a dot"). List the findings you did not fix and why. Attach the before and after screenshots.

## Heuristics worth keeping in mind

- **Visual hierarchy follows task order.** The thing the user does first or most should be the most prominent; secondary controls recede. One primary action per view.
- **Group by task, separate by whitespace.** Borders and boxes are the weakest grouping tool; proximity and alignment are the strongest.
- **Every action gets feedback within 100 ms**, and every slow operation shows progress and a way out.
- **State must be legible at a glance**, in text, not only in color. Pair color with a word, an icon, or a shape.
- **Labels say what happens, not what the thing is.** "Save pattern" beats "OK"; "Stop display" beats "Stop".
- **Defaults do the common thing**, and dangerous actions are far from common ones and confirmed only when irreversible.
- **Respect the reading order** for keyboard and screen readers: tab order matches visual order, focus is visible, dialogs trap focus and return it.
- **Density is a dial, not a virtue.** Expert tools can be dense, but each cluster still needs a label and breathing room.
- **Consistency beats local optimality.** A control that works like its siblings is faster to learn than a cleverer one that does not.

## Things that go wrong

- **Restyling instead of fixing.** If the diff is mostly colors and radii, stop and re-read the friction list.
- **A new token or color literal** when the system already has one that fits.
- **Breaking a pinned test** because UI text or a token changed without updating the test.
- **Hiding something to reduce clutter** that a bench user needs during a run. Ask before removing.
- **Verifying only at one width or one theme.**
- **Declaring success from the code.** The screenshot is the proof.
