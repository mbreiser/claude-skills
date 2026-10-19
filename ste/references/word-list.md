# STE word choices

Not the ASD-STE100 dictionary (that is a licensed document). These are the substitutions that come up most in software and lab documentation. The principle is one word per meaning, the simplest correct word, and the same word every time.

## Prefer → avoid

| Prefer | Avoid |
|---|---|
| start | initiate, kick off, launch (unless it is the product term), commence |
| stop | halt, terminate, cease, kill (except the Unix command) |
| use | utilize, leverage, employ, make use of |
| make sure | ensure, verify (unless a verification step), confirm (keep for user confirmation) |
| do not | don't, avoid (as "do not"), refrain from |
| about | approximately, roughly, around, circa |
| show | display (verb), present, surface, render (keep for graphics) |
| connect | hook up, attach (keep for files), plug in (keep for the physical act) |
| remove | delete (keep for data/files), get rid of, strip out, eliminate |
| change | modify, alter, tweak, adjust |
| set | configure (keep for a configuration step), assign |
| check | inspect (keep for a visual inspection), examine, look at |
| get | obtain, acquire, retrieve, fetch (keep for the HTTP/git term) |
| send | transmit, dispatch, push (keep for git) |
| fail / failure | error out, blow up, crash (keep for a process crash), break |
| because | since, as, due to the fact that |
| if | in case, in the event that, should |
| then | subsequently, afterwards, next (acceptable in a list) |
| before | prior to, in advance of |
| after | following, subsequent to |
| also | additionally, furthermore, moreover |
| but | however (acceptable at sentence start), nevertheless, yet |
| so | therefore, thus, hence, consequently |
| now | currently, at this time, at present |
| often | frequently, in many cases |
| usually | typically, generally, normally |
| each | every (keep for "every time"), per (keep in rates) |
| many | numerous, a number of, a lot of |
| some | several, a few, certain |
| large / small | big / little, sizeable, tiny |
| correct | right (keep for direction), proper, appropriate, valid (keep for validation) |
| wrong | incorrect (acceptable), improper, invalid (keep for validation) |
| problem | issue (keep for a tracker ticket), trouble, glitch |
| cause | result in, lead to, trigger (keep for hardware/software triggers), give rise to |
| let | allow, enable (keep for a setting), permit |
| need | require, necessitate, have to |
| can | is able to, is capable of, has the ability to |
| must | has to, needs to (when mandatory), shall |
| try | attempt, endeavor |
| help | assist, aid, facilitate |
| finish | complete, finalize, wrap up |
| find | locate, discover, identify (keep for identification) |
| keep | retain, maintain (keep for maintenance), preserve |
| tell | inform, notify (keep for the notification feature), advise |
| ask | request (keep for HTTP/API), inquire, prompt (keep for the UI element) |

## Filler to delete

`in order to` → `to` · `it should be noted that` → (delete) · `please note that` → (delete) · `basically` · `actually` · `simply` · `just` · `really` · `quite` · `very` · `in terms of` · `with respect to` → `for` · `at this point in time` → `now` · `on a regular basis` → `regularly` · `a number of` → `some` or the number · `the fact that` · `in the process of` · `going forward` · `at the end of the day`

## Idioms to replace

`under the hood` → `inside`, or name the component · `rule of thumb` → `guideline` or `usual value` · `kicks in` → `starts` · `plays nicely with` → `works with` · `out of the box` → `by default` · `heads up` → `note` or `warning` · `gotcha` → `known problem` · `edge case` → `rare case` (or describe it) · `sanity check` → `quick check` · `hand-wavy` → `imprecise` · `boils down to` → `is` · `hit a wall` → `stopped` · `up and running` → `running` · `drill down` → `open` or `look at the details`

## Keep as project terms (do not replace)

Words the project uses as names, even when a plainer word exists: `pattern`, `trial`, `condition`, `protocol`, `rig`, `bench`, `controller`, `bridge`, `closed loop`, `frame`, `commit`, `push`, `merge`, `branch`, `release`, `candidate`, `Production`, `Next`. Use them consistently and define them once if the reader is new.
