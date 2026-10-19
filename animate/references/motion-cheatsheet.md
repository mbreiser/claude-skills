# Motion cheat sheet

## Durations (starting points)

| Case | ms |
|---|---|
| Hover / press feedback, color or opacity | 100–150 |
| Toggle, checkbox, small reveal | 120–180 |
| Menu, popover, tooltip enter | 150–200 |
| Menu, popover exit | 100–150 |
| Panel or drawer slide | 200–300 |
| Modal or dialog enter | 200–250 |
| Page or view transition | 250–350 |
| Skeleton / spinner appear delay | 300 before showing anything |
| List stagger step | 20–40 per item, max ~6 items |

Rule of thumb: duration grows with distance travelled and element size, but caps around 350 ms for anything the user waits on.

## Easing

```css
:root {
    --ease-out: cubic-bezier(0.2, 0, 0, 1);       /* enter, expand: fast start, soft landing */
    --ease-in: cubic-bezier(0.4, 0, 1, 1);        /* exit, collapse */
    --ease-in-out: cubic-bezier(0.4, 0, 0.2, 1);  /* move on screen A → B */
    --ease-spring: cubic-bezier(0.34, 1.56, 0.64, 1); /* overshoot; use rarely, small amplitude */
    --dur-fast: 120ms;
    --dur-base: 180ms;
    --dur-slow: 260ms;
}
```

Linear only for: opacity-only fades, infinite rotation (spinners), progress bars that represent real progress.

## CSS patterns

### State transition on transform/opacity

```css
.btn { transition: transform var(--dur-fast) var(--ease-out), opacity var(--dur-fast) linear; }
.btn:active { transform: scale(0.97); }
```

### Enter (fade + rise)

```css
@keyframes rise-in {
    from { opacity: 0; transform: translateY(6px); }
    to   { opacity: 1; transform: none; }
}
.pop { animation: rise-in var(--dur-base) var(--ease-out); transform-origin: top left; }
```

### Exit, then remove the node

```js
function closePop(el) {
    const anim = el.animate(
        [{ opacity: 1, transform: 'none' }, { opacity: 0, transform: 'translateY(4px)' }],
        { duration: 120, easing: 'cubic-bezier(0.4,0,1,1)', fill: 'forwards' }
    );
    anim.finished.then(() => el.remove(), () => el.remove());
}
```

### Collapsible without animating height

```css
.collapsible { display: grid; grid-template-rows: 0fr; transition: grid-template-rows var(--dur-base) var(--ease-out); }
.collapsible[open] { grid-template-rows: 1fr; }
.collapsible > * { overflow: hidden; }
```

### Stagger a short list

```css
.list > * { animation: rise-in var(--dur-base) var(--ease-out) both; animation-delay: calc(var(--i, 0) * 30ms); }
```
Set `style="--i: n"` on each child, capped at 5.

## FLIP (reorder / resize without layout animation)

```js
function flip(el, mutate) {
    const first = el.getBoundingClientRect();
    mutate();                                   // DOM change that would jump
    const last = el.getBoundingClientRect();
    const dx = first.left - last.left, dy = first.top - last.top;
    const sx = first.width / last.width, sy = first.height / last.height;
    el.animate(
        [{ transform: `translate(${dx}px,${dy}px) scale(${sx},${sy})` }, { transform: 'none' }],
        { duration: 220, easing: 'cubic-bezier(0.2,0,0,1)' }
    );
}
```

## View Transitions API with fallback

```js
function swapView(update) {
    if (!document.startViewTransition) { update(); return; }
    document.startViewTransition(update);
}
```
Give persistent elements `view-transition-name: <unique>` so they morph instead of cross-fading.

## requestAnimationFrame loop (time-based, pausable)

```js
let rafId = 0, last = 0;
function start() {
    if (rafId) return;
    last = performance.now();
    const tick = (now) => {
        const dt = Math.min((now - last) / 1000, 0.1);   // seconds; clamp after a tab switch
        last = now;
        step(dt);                                          // advance by elapsed time, never per frame
        rafId = requestAnimationFrame(tick);
    };
    rafId = requestAnimationFrame(tick);
}
function stop() { cancelAnimationFrame(rafId); rafId = 0; }
document.addEventListener('visibilitychange', () => (document.hidden ? stop() : start()));
```

For three.js, drive `renderer.render` from the same loop and skip rendering when nothing changed (dirty flag) to keep idle CPU near zero.

## Reduced motion

```css
@media (prefers-reduced-motion: reduce) {
    .pop { animation: fade-in 80ms linear; }            /* keep a hint, drop the movement */
}
```
```js
const reduceMotion = matchMedia('(prefers-reduced-motion: reduce)');
if (!reduceMotion.matches) start();                      // feel-only loops stay off
reduceMotion.addEventListener('change', e => e.matches ? stop() : start());
```

## Performance checks

- DevTools → Performance: during the animation, frames should show Composite only (no purple Layout, no green Paint).
- DevTools → Rendering → "Paint flashing" and "Layer borders" show what repaints and what is promoted.
- `will-change: transform` only on the element and only while animating; remove it in `animationend`/`finished`.
- Keep promoted layers few and small; each one costs GPU memory.
