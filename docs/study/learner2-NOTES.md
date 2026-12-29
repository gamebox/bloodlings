# Bloodlings Study Notes — learner2 (persona: junior TS/React dev, first time with Blood)

## Vessels
- 001 first_pulse: fix = wrap main body in `provide { std.sys.Host } { ... }`. Diag+hint 5/5 — example was literally in the comments, hint pointed right at it. "no ambient I/O" is a fun concept, like dependency injection built into the language.
- 002 whole_names: fix = `std.strings.join` -> `std.text.join`. Diag 5/5 — compiler suggested candidates like TS autocomplete. Nice touch.
- 003 let_it_flow: fix = `let mut cargo` -> `let cargo`. Diag 5/5 — error told me exactly what to do. Coming from JS this is actually freeing, `let` just works.
- 004 small_counts: fix = `255.to_u8()` -> `255u64.to_u8()`. Diag 5/5. Unusual: literals need types from context. The "Marrow counts wide" phrasing in the hint = u64, cute once decoded.
- 005 tides: fix = add `@overflow(wrap)` attribute above fn. Diag 5/5 — trap message + hint named the fix concept exactly. First runtime failure (not just compile), backtrace was a bit noisy but point was clear.
- 006 oxygen_signal: fix = add `else { "thin" }` to value-binding if. Diag 5/5 — "expected str, found ()" reads oddly at first but hint decoded it ("false condition with nothing to give").
- 007 flow_quiz: 4-in-1 quiz (text.join, 12u64, let not let mut, else arm). Diag 4/5 — compiler reveals clots one at a time, but comments flag all four so I fixed them together; nice review format.
- 008 cell_shapes: fix = add `topic` (shorthand) to struct literal. Diag 5/5 — error named missing field `topic`, hint mentioned shorthand pickup. Structs with defaults + `..base` update syntax = very TS-friendly.
- 009 kinds_of_cells: fix = `Dark` -> `.Dark` (the Law of the Dot). Diag 5/5, hint even said "one character at the front". The dot-prefix for enum variants is unusual but well-taught.
- 010 carrying_payloads: fix = `.Note("done", true)` -> `.Note { tag: "done", loud: true }`. Diag 5/5. Error message "build it as Note { field: .. }" basically gave the answer.
- 011 where_to_flow: fix = missing `.Vein => 2u64` match arm. Diag 5/5 — error named the exact missing variant. Exhaustive match like Rust, got it instantly.
- 012 finer_flow: fix = `Pulse { .. }` -> `Pulse { rate, .. }` in guarded arm. Diag 5/5. Guards + destructuring feel very natural after modern JS.
- 013 maybe_oxygen: fix = `Some(4u64)`/`None` -> `.Some(4u64)`/`.None`. Diag 5/5 — compiler hint literally said `.Some(x)`. `??` operator = JS ?? with Option, nice.
- 014 unwrapping_flow: fix = let-else block `else { 0u64 }` -> `else { return 0u64 }`. Diag 5/5. let-else exists in Rust too; "else must diverge" rule explained well in comments.
- 015 results_not_excuses: fix = missing `.Err(e) => 0u64` match arm on Result. Diag 5/5. Comments taught `try { f()? }` bridge = clean catch-and-return-Result pattern.
- 016 counted_pulses: fix = `for i in 1..n` -> `1..=n`. Diag 5/5 — test failure showed "45 != 55" and hint decoded it to the range op. Off-by-one lesson, felt like a riddle at first.
- 017 in_the_stream: fix = `for c in cells` -> `for c in mut cells` in the stir fn. Diag 5/5 — float/stir/drink metaphor for read/mutate/consume iteration is genuinely clear. `mut`/`move` at call sites will take getting used to.
- 018 pumping_loop: fix = `continue(next)` -> `continue(next, beats + next)` (must pass ALL loop state). Diag 5/5 — "bucket brigade" metaphor, arity error spelled it out. loop-with-state-in-header is like a fold/reduce expressed as a loop; took a beat to grok.
- 019 drifting: fix = `while at < vein.len() - 1` -> `< vein.len()`. Diag 4/5 — hint nudged to "compare the condition with where it stops", test said "3 != 4". Classic off-by-one.
- 020 marrow_quiz: 4-in-1 final: `.Strong(72u64)` positional sugar for sole named field, `.Faint => "faint"` arm, `continue(i+1, acc+i)`, `1..=n`. Diag 5/5 — every clot from earlier lessons, satisfying capstone. Note: "sole named field rides at position 0" — so `Strong { bpm }` can be built as `.Strong(72u64)`, handy.
- 021 reading_the_flow: fix = replace `theirs = theirs + 1; theirs` with `theirs + 1` (compute, don't mutate a read borrow). Diag 5/5 — "readers answer with a gift" framing actually stuck with me.
- 022 changing_the_flow: fix = add `mut` to `beats` param. Diag 4/5 — got THREE overlapping errors (2 convention_mismatch at call sites) but hint explicitly said trust the FIRST one; slightly noisy, hint steered right.
- 023 giving_away: fix = refill moved place: `readings = Vec.new<u64>()` after the move. Diag 5/5. Like Rust moves; "emptied place can refill" idea is neat.
- 024 keeping_copies: fix = `roster.insert(name.clone(), width)`. Diag 5/5. The borrow/move/clone "ladder" rung framing is a really good teaching device.
- 025 narrow_views: fix = `line[0..11]` -> `line[0..11].clone()` (view escaping local scope). Diag 5/5 — "window not a room" metaphor + hint's `.clone()` whisper. Lending vs keeping rule was clearly explained.
- 026 precious_handles: fix = `std.sync.Channel.release(move ch)` — linear values must be consumed. Diag 5/5. Whole new concept (linear types) taught painlessly; like Rust's Drop but explicit.
- 027 circulation_quiz: 4 clots = mut param, refill after move, name.clone() at insert, Channel.release. Diag 4/5 — 6 error blocks at once, noisy, but each mapped cleanly to a rule. Chapter 3 (Circulation Rules) done; ownership model felt learnable this way.
- 028 the_first_ache: fix = add `fails { Spike }` row to gauge signature. Diag 5/5 — sample in comments showed exact shape; follow-on errors healed themselves as hint promised.
- 029 passing_pain: fix = add `?` after both draw() calls + `fails { Starved }` on average. Diag 5/5 — "the passing must happen at BOTH calls" hint saved me from a partial fix. Checked exceptions meet Result propagation.
- 030 soft_landing: fix = `?? 1u64` -> `?? 0u64` (lawful default). Diag 5/5 — comments stated the rule ("a quiet sensor reads as zero"); test failure 1 != 0 confirmed. Subtle trap: compile-checks fine, only the default is wrong.
- 031 catching_clots: fix = missing catch arm `Clot.Hardens { beats } => beats / 2u64`. Diag 5/5. Nice catch that catch arms spell out the enum (no leading dot). try/catch feels like real error handling vs Go's if err.
- 032 asking_permission: fix = add `needs { std.sys.Clock }` to stamp signature. Diag 5/5. The needs row rides "in the same seat an ache's fails row rides" — good symmetry, helpers ask, roots give.
- 033 wiring_the_heart: fix = wrap test in `provide { std.sys.MemFs }`. Diag 5/5 — second test showed the form. MemFs for tests avoids scarring real FS, sensible.
- 034 new_instruments: fix = `needs { Gauge.Steady }` -> `needs { Gauge }` (interface not layer). Diag 5/5 — service/layer = interface/implementation; kinds vs builds framing is crystal.
- 035 tidy_exits: fix = `defer std.sys.Fs.close_quiet(move fd)` right after open. Diag 5/5. defer + linear handles is a really elegant combo; Go deferer meets RAII.
- 036 failure_cleanup: fix = `defer remove_quietly(log)` -> `errdefer ...`. Diag 5/5 — Zig's errdefer! "Watch the word, not the line" hint was a nice riddle, test failure explained it.
- 037 pressure_quiz: 4 clots: `fails { Spike }` row, `std.Overflow { .. } => 999u64` catch arm replacing `_ => ?`, `needs { std.sys.Fs }` on the_page, defer close. Diag 5/5 — first three named by compiler, 4th was the defer pattern from 035. Chapter Pressure complete.
- 038 supply_stores: fix = `store[shelf]` -> `store.get(shelf)?` ("reach with get or bleed" — traps vs aches). Diag 5/5. "wound vs message" distinction for traps vs errors is going to stick with me.
- 039 organ_maps: fix = swap insert order (Map preserves first-naming order). Diag 5/5 — insertion-order Map like JS Map, at home immediately.
- 040 surface_reading: fix = `sample.lines()` -> `sample.split(" ")` in word_count. Diag 5/5 — classic wrong-organ bug, test diffs made it obvious.
- 041 weaving_words: fix = `$cargo.organ` -> `${cargo.organ}` in string interpolation. Diag 5/5 — the wrong-output diff ("the Cargo { organ: heart, ... }.organ carries...") made the bug self-explanatory and honestly funny.
- 042 number_sense: fix = `raw.to_u8()` -> `std.num.clamp(raw, 0, 255).to_u8()`. Diag 5/5 — "clamp FIRST, convert second", 300->44 wrap callout in 004 paid off; test said "44 != 255".
- 043 body_records: fix = missing `?` on `std.json.decode<Vitals>(text)`. Diag 5/5 — @derive(std.Json) serialization with zero boilerplate from my side; nice.
- 044 deep_plasma: fix = `tissue` -> `std.bytes.of_str(tissue)` (str -> Vec<u8>). Diag 5/5. Byte literals b"..." and UTF-8 validation to_str() — very sensible.
- 045 reading_tissue: fix = wrap test in `provide { std.sys.MemFs }`. Diag 5/5. Chapter Organs complete — stdlib tour (Vec/Map/str/num/json/bytes/Fs) well sequenced.
- 046 many_hands: fix = join both forks: east 42 + west 48 = 90. Diag 5/5 — first concurrency vessel; fork/join with linear Task handles made the ownership rule obvious when it bit.
- 047 vessel_channels: fix = add `calls.close()` before try_recv. Diag 5/5 — "a channel never says done by itself" and the three-way try_recv match is a tidy API design.
- 048 together_first: fix = `race { .. }` -> `let (east, west) = all { .. }` for wing census. Diag 5/5 — all vs race is Promise.all vs Promise.race, instantly familiar from JS.
- 049 guarded_supply: fix = `v = haul` -> `v += haul` inside Mutex.with. Diag 5/5 — data race taught by simulating lost-update symptom; "what the Body keeps is what you leave in it" is the right mental model for with-blocks.
- 050 the_waking: 4-in-1 grand finale: `?` on parse_u64, `.Clot { organ, size }` tally arm (lookup + insert organ.clone() + size — the only clot where I had to invent the body), Channel.release(move wire), provide { std.sys.MemFs } around test. Diag 5/5 — all four named at once, and it felt like a real capstone.
- 999 the_end: freebie finale, just the ending message. Uplifting, earned.

## Final Section — Course Complete (51/51, no skips, no STUCK entries)

Diagnostic helpfulness average: **4.9/5** (48 fives, 3 fours).

### Top 3 things that worked well
1. **Diagnostics that teach.** Nearly every clot was fixable from the error alone — `hint:` sub-lines inside compile errors (`.Some(x)` is spelled with a dot), candidate suggestions for wrong paths (like TS autocomplete), and runtime traps/asserts showing exact values (`4 != 5`). The Heart's narrative hint on top of the raw error almost always decoded the last mile.
2. **The metaphor discipline.** One extended circulatory-system metaphor, applied consistently: needs/provide = "ask and give", traps vs aches = "wounds vs messages", defer = "the handle goes home", linear types = "debts paid exactly once". Memorable without getting in the way. The borrow/move/clone "ladder" (021-024) and float/stir/drink iteration (017) are the two best units in the course.
3. **Ramp structure.** Every difficulty spike (loops with state, ownership, effects, concurrency) was previewed, taught, and then re-tested in a chapter quiz. By 050 I fixed four clots at once from memory — proof the repetition works. Rust concepts that scare people (moves, borrow checking) felt learnable here.

### Top 3 things that were confusing or frustrating
1. **Multi-error noise.** Quiz vessels dump 4-7 error blocks at once (027, 037, 050) including follow-on `convention_mismatch` errors at call sites you didn't break. The hints compensate ("trust the FIRST refusal") but a fix-order hint or error grouping would help.
2. **Backtraces on test failures** are raw and unhiding — hex addresses, mangled symbols (`tides_tides.past_the_top__the_tide_finds_the_bottom`). Frame zero was useful; frames below were noise for a beginner.
3. **Ritual verbosity at the start of every main**: `provide { std.sys.Host }`, fails rows, needs rows. Justified (the whole point!) but vessels 001-010 feel like ceremony before you understand why; the payoff only clicks around 032-035.

### Toughest vessel
**018 pumping_loop.** `loop (stroke, beats)` with `continue(next, beats + next)` — I had to derive the bucket-brigade math from the test (`10 beats = 4 strokes`), not just syntax. Most clots are one token; this one was the only real reasoning puzzle. Honorable mention: 016's off-by-one, where "the door counted through" took a re-read.

### What I'd cut or rewrite
- Cut the noisy follow-on call-site errors or fold them into the primary diagnostic.
- 019 (while off-by-one) is nearly the same lesson as 016 (range off-by-one) — merge or differentiate more.
- I'd have loved ONE exercise each on `std.mem.take`/`replace` (mentioned in 026 then never taught) and `@derive` — both appear in copy without a focused vessel.
- Trailing `???`-comment conventions were great; the couple of times the clot WASN'T marked (011's match arm) were my favorite "real bug" moments — more of those.

### Story/copy: helped or annoyed?
Helped. Auntie Artery's one-liners ("Reach with get, or bleed", "say maybe before you say how much") did real mnemonic work. The chapter-complete interstitials gave pacing. Only mild annoyance: needing to translate flavor ("the Marrow counts wide") into concrete facts (u64) on 004 — charming but an extra decode step once in a while.

### Would I recommend it to another junior dev?
**Yes, enthusiastically** — with the caveat that they should know it's ~2x longer than it looks (the ceremony of the first chapter pays off later) and that the error-first workflow means reading compiler output is the actual skill being taught. Coming from JS/TS, the effect system (needs/provide) and explicit ownership were the two genuinely new mental models, and this course got me to "I could write a small Blood program" — which is exactly what a rustlings-style course should do. 9/10.
