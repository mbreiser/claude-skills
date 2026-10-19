---
name: animate
description: Add motion to an app or web page the right way — transitions, micro-interactions, enter/exit, loading and progress, attention cues, and animated data or 3D views — following motion best practices for purpose, duration, easing, performance, and reduced-motion accessibility. Use whenever the user asks to "animate", "add a transition", "make it feel smoother", "fade/slide this in", "add a spinner or progress", "make the change noticeable", "the UI feels abrupt", or wants motion in canvas, SVG, CSS, or three.js, even if they do not use the word animation. Do NOT use for general UI polish without motion (use /better-ui) or for video or GIF production.
---

# /animate

Add motion that helps the user understand what just happened, and nothing more. Good animation is short, purposeful, cheap to render, and optional.

## Principles

1. **Motion explains change.** Every animation answers one of: where did this come from, where did it go, what is related to what, is the system busy, did my action register? If it answers none, leave it out.
2. **Fast and decisive.** Interface motion lives between roughly 100 and 300 ms. Longer reads as lag; a UI someone uses hundreds of times a day must never make them wait for a flourish.
3. **Cheap to render.** Animate `transform` and `opacity`; they run on the compositor and do not trigger layout. Avoid animating `width`, `height`, `top`, `left`, `margin`, `box-shadow`, or anything that reflows.
4. **Optional.** Respect `prefers-reduced-motion`: drop or shorten non-essential motion and replace large movement with a fade. Keep motion that conveys essential state (a progress indicator) but make it calm.
5. **Never animate the measurement.** In scientific or instrument UIs, anything the user reads as data (a plot, a frame index, a timestamp, a live value, an arena preview that mirrors hardware) must update instantly and exactly. Easing a value that represents reality lies about it.

## Workflow

### 1. Name the job of each animation

Before writing code, write one line per animation: trigger → what moves → what it tells the user. Example: "Panel expands → content slides down 8 px and fades in, 180 ms → the new controls belong to the header I clicked." If the line is hard to write, the animation is decoration.

### 2. Check the project's constraints

Read the project's `CLAUDE.md` and design notes for an existing motion scale (durations, easings, tokens), framework (vanilla CSS and JS, three.js, a UI library), performance budgets, and anything explicitly forbidden (for example animating live canvases that are re-filtered per frame). Reuse existing tokens; add new ones to the same place rather than scattering literals.

### 3. Pick the mechanism

| Need | Use |
|---|---|
| State change on one element (hover, open, active) | CSS `transition` on `transform` / `opacity` |
| Enter / exit of an element | CSS `@keyframes` or the Web Animations API; for exit, keep the node until `animationend` or `finished` |
| Reorder or resize that would cause layout | FLIP (measure First, Last, Invert with a transform, Play) |
| Route or view swap | View Transitions API where supported, with a plain swap fallback |
| Continuous or data-driven motion (canvas, SVG, three.js) | `requestAnimationFrame` loop that advances by elapsed time, not by frame count; pause when `document.hidden` |
| Scroll-linked effects | CSS scroll-driven animations or an `IntersectionObserver`, not a scroll handler |
| Indeterminate waiting | A small looping indicator, visible only after ~300 ms, so instant operations never flash |

`references/motion-cheatsheet.md` has concrete durations, easing curves, CSS snippets, and the FLIP and rAF patterns.

### 4. Implement with the defaults

- Durations: micro feedback 100–150 ms, element enter 150–250 ms, element exit 100–200 ms (exits are faster than enters), view-level 250–350 ms. Scale down for small elements and short distances.
- Easing: `ease-out` for entering and expanding (fast start, settles), `ease-in` for leaving, `ease-in-out` for things that move from A to B on screen. Linear only for opacity-only fades and for indicators that must not look like they are slowing.
- Stagger lists by 20–40 ms per item, capped at about 6 items so a long list does not take a second to appear.
- Put `will-change` on an element only while it animates, and remove it afterward.
- Use `transform-origin` deliberately: a menu grows from the control that opened it.

### 5. Add the reduced-motion path

```css
@media (prefers-reduced-motion: reduce) {
    *, *::before, *::after {
        animation-duration: 0.01ms !important;
        animation-iteration-count: 1 !important;
        transition-duration: 0.01ms !important;
        scroll-behavior: auto !important;
    }
}
```

That blanket rule is the floor. Better: give the specific animations a fade-only or instant variant, and in JS check `matchMedia('(prefers-reduced-motion: reduce)').matches` before starting rAF loops that exist only for feel.

### 6. Verify

- Open the page, trigger each animation, and record a screenshot or short capture.
- Confirm no layout jank: in DevTools Performance, the animation should show no Layout or Paint work per frame, only Composite.
- Toggle reduced motion (DevTools rendering panel, or the OS setting) and confirm the page still makes sense.
- Check that exit animations do not leave orphaned nodes or block the next action.
- On a live-data view, confirm that values and indices still change instantly.

## Things that go wrong

- **Animating for delight in a tool used all day.** It gets turned off or resented. Keep it short or leave it out.
- **Easing a number.** A counter that rolls up to 47 is fine on a marketing page and wrong on an instrument readout.
- **Layout properties in transitions.** `height: auto` transitions, animated margins, `left/top` positioning. Use transforms, FLIP, or `grid-template-rows: 0fr → 1fr` for collapsibles.
- **A rAF loop that never stops.** Cancel it on unmount, on `document.hidden`, and when the thing it animates is gone.
- **Frame-count time.** Advance by `(now - last) / 1000` seconds so speed is the same at 60 and 120 Hz.
- **Blanket filters or transforms on a whole-page ancestor.** They create stacking contexts that break menus and re-filter every frame underneath.
- **Forgetting the first paint.** An enter animation on initial load delays content; usually skip it on first render.
