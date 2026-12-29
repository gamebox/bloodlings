# The Bloodlings story bible

Every vessel (exercise) carries a few lines of story in its comments, the way
Ziglings carried elephants and rustlings carried little blue crabs. This file
keeps the tale consistent across fifty-two vessels written by many hands.

## The world

The **Great Body** is a vast, warm, sleeping organism — an entire world seen
from the inside, at the scale of a drop of blood. Its **vessels** are the
little programs that keep it alive: pumps, filters, signalling paths, stores.
The Body has fallen into the **Great Sleep**: one by one its vessels clotted
shut, and the organs they served went quiet. Nobody remembers how it started.
The blood remembers only that it used to flow.

**Bloodlings** are small sentient drops of blood — bright, curious, a little
squishy. They are born (pressed) in the **Marrow**, the academy deep in the
bone, and they spend their lives keeping the Body running. You, the learner,
are a bloodling pressed this very morning: the last one the Marrow finished
before the Sleep took it too.

Characters the story may reference (sparingly!):

- **The Heart** — the ancient, patient pump at the center of everything. It
  still beats, faintly, and it speaks to the learner (the runner's voice IS
  the Heart). Never panicked. Gently pleased by good work. Says things like
  "flow restored" and "the Heart remembers."
- **The Marrow** — the academy where bloodlings are made and taught. Its
  lessons live on in the vessels of chapter 2 even while it sleeps.
- **Auntie Artery** — a big, brisk, no-nonsense vessel elder who has seen
  every clot there is. Occasionally quoted in hints and comments.
- **The Clots** — the antagonists: dark, gelatinous blockages of "still
  code." They are not evil so much as stuck — frozen programs that forgot how
  to flow. Dissolving them is mercy, not war.
- **Leuko and the Platelets** — the immune crew (concurrency chapter).
  Leuko coordinates; the platelets are an eager chorus of tiny workers who
  finish each other's sentences.

## Metaphor map (use these, consistently)

| Code thing | Bloodlings word |
|---|---|
| an exercise | a vessel |
| broken code | a clot (the still, unflowing code) |
| fixing an exercise | restoring flow / dissolving a clot |
| compilation | the vessel's shape |
| a passing test | clear flow, a true pulse |
| types | the shapes a cell may take |
| structs | cells |
| enums | kinds of cells |
| ownership/borrowing | the laws of circulation: one writer or many readers |
| moving a value | giving it away (it leaves you) |
| cloning | pressing a twin drop |
| effects / `needs` | asking the Body for what you need |
| `provide` | wiring, the great service veins |
| errors / `fails` | aches: felt, named, treated |
| the standard library | the Organs |
| concurrency | the immune response |
| the finale | the Waking |

## Tone rules

1. **Short.** Two to six lines of story per vessel, usually at the top,
   before the teaching. The code is the lesson; the story is the reason.
2. **Warm, never saccharine.** The Sleep is melancholy, not grim. Humor is
   gentle and drop-shaped ("hold your shape," "don't spill yourself").
3. **The compiler is a character offstage.** The learner is told to read what
   it says; the story never fights it. ("The Body will tell you where it
   hurts.")
4. **One recurring joke max per chapter.** E.g. Auntie Artery's saying:
   "Declare what you take, and give back what you took."
5. **No real-world medical detail.** This is a fable, not a textbook.
6. `//` story comments never carry the actual instructions — the guide-style
   teaching comments do that.

## Chapter arcs (vessels 001–052, 999)

1. **First Flow** (001–007) — you learn to signal and wire, name, change,
   count, and choose: the first pulses after your pressing. The Body stirs,
   barely.
2. **The Marrow** (008–020) — the academy's surviving lessons: the shapes of
   cells, the grammar of matching, options and results, the rhythms of loops.
   You graduate when you can pass the Marrow's quiz.
3. **Circulation Rules** (021–028) — the deep laws of flow: reading,
   changing, giving, keeping; views and precious handles. "Nothing lost,
   nothing twice-owned."
4. **Pressure** (029–038) — aches and needs: failures named and raised,
   services asked and wired, cleanup on every exit. The Heart begins to trust
   you with real work.
5. **The Organs** (039–047) — a tour of the Body's organs: stores, maps,
   tissue reading, records, plasma (bytes), and the filesystem of the flesh.
6. **Immune Response** (048–051) — Leuko's crew: many hands, channels,
   racing and agreeing, guarded supplies.
7. **The Waking** (052) — the capstone: every lesson at once, in one great
   vessel. And then `999_the_end`: the Body wakes.
