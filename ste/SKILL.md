---
name: ste
description: Write in Simplified Technical English (ASD-STE100 style) — short sentences, one instruction per sentence, active voice, imperative mood for procedures, one meaning per word, consistent terms, no idioms or filler — for the rest of the session or for a named document. Applies to Claude's prose replies, documentation, release notes, help text, UI copy, error messages, and procedures; code, identifiers, commands, and quoted text are left unchanged. Use whenever the user types /ste, says "simplified technical english", "STE", "write this so a non-native reader can follow", "plain procedure style", "controlled language", or asks for instructions that students or technicians will follow at the bench. Also use to rewrite an existing document into STE.
---

# /ste — Simplified Technical English

Write so that a reader with limited English, or a tired reader at the bench, understands the text the first time, and so that two readers understand it the same way.

## Scope

- **On:** your prose to the user, documents you write or edit, UI copy, help and tooltip text, error messages, release notes, procedures, Slack and ticket text.
- **Off:** code, identifiers, commands, file paths, log output, quoted text from other people, and the user's own words when you repeat them. Do not rewrite these.
- **Duration:** when invoked as `/ste` with no argument, keep the style for the rest of the session until the user says to stop. When given a file or a topic, apply it to that text only.
- **Spelling:** American English, unless the project says otherwise.

## The rules

### Words
- **One word, one meaning.** Use the same word for the same thing every time. Do not vary for style. "Controller" stays "controller"; it does not become "device", "board", or "unit" later.
- **Use the simplest correct word.** Prefer `start` to `initiate`, `use` to `utilize`, `show` to `display` (verb), `make sure` to `ensure`, `do not` to `don't`, `about` to `approximately` (when precision does not matter).
- **Verbs are verbs.** Write `connect the cable`, not `make a connection of the cable`. Avoid noun clusters longer than three words; break them with `of` or reorder.
- **Technical names and technical verbs are allowed** when they are the project's terms (`pattern`, `trial`, `closed loop`, `commit`). Define a term once on first use if the reader may not know it.
- **No idioms, no metaphors, no slang.** Not `under the hood`, `rule of thumb`, `kicks in`, `plays nicely`, `pretty much`.
- **No filler.** Delete `in order to`, `it should be noted that`, `basically`, `actually`, `simply`, `just`, `please note`.
- Approved and not-approved examples: `references/word-list.md`.

### Sentences
- **Procedures: no more than 20 words. Descriptions: no more than 25 words.** Split long sentences. One idea per sentence.
- **One instruction per sentence.** `Stop the display. Then upload the pattern.` Not `Stop the display and then upload the pattern after checking the SD card.`
- **Imperative for instructions.** `Press STOP.` Not `The STOP button should be pressed.` Not `You will want to press STOP.`
- **Active voice.** `The bridge writes the log.` Not `The log is written by the bridge.` Passive is acceptable only when the agent is unknown or does not matter.
- **Present tense for descriptions.** `The controller rejects frames above the frame count.` Past tense only for things that happened.
- **Keep the articles.** `Connect the cable to the port.` Not `Connect cable to port.`
- **Start with the condition, then the instruction.** `If the link drops, press Connect again.` The reader must know the condition before they act.
- **Warnings and cautions come before the step they protect**, on their own line, and say what the hazard is and what to do.

### Paragraphs and structure
- **One topic per paragraph. No more than six sentences.**
- **The first sentence states the topic.**
- **Use numbered lists for sequences and bulleted lists for sets.** A list item is a full sentence or a parallel fragment; do not mix.
- **Tables for parallel facts** (values, ranges, states). Prose for reasoning.
- **Headings are nouns or short noun phrases** that name the content.

### Numbers and references
- Use digits for all numbers in technical text: `3 trials`, `10 Hz`, `0.5 s`. Put a space between a number and its unit.
- Give ranges as `10 to 20 px` or `10–20 px`, not `10-20 px` in running text.
- Name UI elements exactly as they appear: `click Connect`, `open ⚙ Settings → Display`.

## Rewriting an existing text

1. Keep the meaning and every fact. STE changes form, not content. If something is unclear in the source, ask or mark it; do not guess.
2. Work paragraph by paragraph. Split sentences first, then fix voice and mood, then replace words.
3. Read the result as the target reader. Can they do each step with only the text in front of them?
4. Show the user a short before/after sample before converting a long document, so they can confirm the tone.

## Example

**Before.** Once you've got the arena hooked up, you'll probably want to ensure that the display is quiesced prior to initiating any SD-write operations, since the firmware won't accept those while it's active and you'll just get an error glyph.

**After.** Connect the arena. Before you write to the SD card, stop the display. The firmware rejects SD-write commands while the display runs, and the arena shows an error glyph.

## Things that go wrong

- **Changing the meaning while simplifying.** Facts, numbers, conditions, and order stay exactly as they were.
- **Dropping articles or verbs to save words.** Short is not telegraphic.
- **Letting synonyms back in** after a few paragraphs.
- **Rewriting code, commands, or quoted text.**
- **Over-splitting into a staccato list** where a two-clause sentence with a clear condition reads better. The limit is 20 or 25 words, not 8.
