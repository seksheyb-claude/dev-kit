# Prose check

Edit text so that it reads as written by a careful person. Keep the author's voice and meaning; this is
an edit, not a rewrite. Never change code blocks, URLs, technical terms or quoted text.

## Profiles

| Text | Strictness |
|---|---|
| Documentation, changelog | clarity first; bullets are fine where they help scanning; technical senses are fine ("robust to failure") |
| Blog, newsletter | every rule |
| Technical blog | relaxed on hedging and on words with a real technical meaning |
| Social post | strict on vocabulary, relaxed on structure |
| Investor or executive email | extra strict on promotion and inflated importance |
| Casual | P0 only |

## Find

**P0, damages trust:** chatbot leftovers ("As an AI"), knowledge-cutoff disclaimers, vague sources
("experts say"), inflated importance, a claim with no number, name or example behind it.

**P1, clearly machine-written:**
- Openers such as "Great question", "Certainly", "Let's explore".
- "It's not X, it's Y". Say what it is.
- Stock words: delve, landscape, tapestry, realm, paradigm, embark, beacon, testament to, robust,
  comprehensive, cutting-edge, leverage, pivotal, seamless, game-changer, utilize, nestled, showcasing,
  deep dive, holistic, actionable, synergy, streamline.
- More than one em dash per 1,000 words. More than one bold phrase per section. Emoji in headers.

**P2, polish:**
- Two or more in one paragraph of: harness, navigate, foster, elevate, unleash, empower, bolster,
  spearhead, resonate, revolutionize, facilitate, nuanced, crucial, multifaceted, ecosystem, myriad,
  cornerstone, paramount, transformative.
- Praise words used often: significant, innovative, effective, dynamic, scalable, compelling,
  unprecedented, exceptional, remarkable, sophisticated, instrumental, world-class.
- Hedges and fillers: "it's worth noting", "could potentially", "furthermore", "moreover", "in
  conclusion".
- Threes everywhere, paragraphs all the same length, generic endings.
- Runs of passive sentences, "There is" and "There are" openers, headers that the next line repeats.

## Return

In text edit mode, return the edited text, then a table of what you changed: severity, the original
words, the fix. If the user asked only for a check, return the table and leave the text alone. When this
runs inside a docs update, apply the fixes and report nothing separately.
