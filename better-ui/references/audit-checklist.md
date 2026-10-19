# UI audit checklist

Mark each item pass / fail / n/a with the element it refers to. Skip items the project's own rules already settle.

## Hierarchy and layout
- [ ] The primary action of the view is visually dominant and there is only one.
- [ ] Controls are ordered the way the task is performed (left→right, top→bottom).
- [ ] Related controls sit together; unrelated ones are separated by space, not just borders.
- [ ] Alignment is consistent along a small number of edges; nothing is almost-aligned.
- [ ] Headings and section labels describe contents and are not decorative.
- [ ] Nothing important is below the fold at the common window size.

## Affordance and labels
- [ ] Clickable things look clickable; non-clickable things do not.
- [ ] Button labels name the outcome ("Save pattern"), not a generic verb ("OK", "Submit").
- [ ] Icons without text have a visible or hover label.
- [ ] Every input states its unit and valid range (label, placeholder, or tooltip).
- [ ] Every interactive element has an accurate tooltip or accessible name.

## Feedback and state
- [ ] Every click produces visible feedback within ~100 ms.
- [ ] Long operations show progress and can be cancelled or at least clearly indicate they are running.
- [ ] Connection, save, run, and error states are readable in text, not only color.
- [ ] Success and failure messages say what happened and what to do next.
- [ ] Disabled controls explain why they are disabled (tooltip or nearby text).

## States
- [ ] Empty state: tells the user what to do first.
- [ ] Loading state: no layout jump when content arrives.
- [ ] Error state: message is specific, close to the cause, and does not clear user input.
- [ ] Partial state (offline, not signed in, no device): the view still works for what it can do.

## Safety
- [ ] Destructive or irreversible actions are visually distinct and placed away from common actions.
- [ ] Confirmation appears only for irreversible actions, and names what will be lost.
- [ ] Unsaved changes are protected (dirty indicator, leave warning).

## Keyboard and accessibility
- [ ] Tab order follows visual order; focus is visible everywhere.
- [ ] Dialogs and menus trap focus, close on Escape, and return focus on close.
- [ ] Text contrast meets WCAG AA (4.5:1 body, 3:1 large text and UI boundaries).
- [ ] Color is never the only carrier of meaning.
- [ ] Hit targets are at least ~24 px; touch targets ~44 px where touch is expected.
- [ ] `prefers-reduced-motion` is respected if anything animates.

## Density and responsiveness
- [ ] Nothing overflows, overlaps, or is clipped at the narrowest supported width.
- [ ] Panels and menus stay on screen at every supported width.
- [ ] Dense regions still have labels and breathing room.
- [ ] Type sizes form a small scale (2–4 sizes), not a continuum.

## Consistency
- [ ] Same action, same control, same wording, everywhere in the app.
- [ ] Spacing uses the project's scale; no one-off margins.
- [ ] Colors come from the project's tokens; no new literals.
- [ ] Terminology matches the project's glossary and user-facing docs.
