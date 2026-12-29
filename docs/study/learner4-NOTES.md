# Bloodlings Study Notes — learner4

Persona: junior Java/Kotlin dev, first time with Blood. Working only from README + exercise comments + compiler output.

## Vessel 001 first_pulse
Fix: wrap main body in `provide { std.sys.Host } { ... }`.
Diagnostic+hint: 5 — error names exact service needed + line, hint matched comment example. Slight wording confusion: error says "needs Stdio" while fix uses `Host`; comment cleared it up.
Delightful: progress bar + "flow restored" phrasing.

## Vessel 002 whole_names
Fix: `std.strings.join` -> `std.text.join` (comment gave it verbatim; compiler candidates confirmed).
Diagnostic+hint: 5 — "did you mean" candidates are great. Comment taught: no imports, whole paths, prelude names bare.

## Vessel 003 let_it_flow
Fix: drop `mut` from `let mut cargo`. 
Diagnostic+hint: 5 — plain removal. Noted: params are read-borrows by default; locals mutable until borrowed (later chapter).

## Vessel 004 small_counts
Fix: `255.to_u8()` -> `255u64.to_u8()` (suffix the literal). 
Diagnostic+hint: 5 — error listed three remedies (annotate/suffix/type slot). Learned: no `as` casts, `.to_u8()` etc., narrowing WRAPS not traps; clamp first.

## Vessel 005 tides
Fix: add `@overflow(wrap)` attribute above tide_after.
Diagnostic+hint: 5 — runtime trap report includes test name + rerun command; hint named the attribute concept. Learned: `+ - *` and unary `-` trap on overflow by default; division-by-zero always traps.

## Vessel 006 oxygen_signal
Fix: add missing `else { "thin" }` arm to a value-binding if.
Diagnostic+hint: 5 — "expected str, found ()" pinpointed; hint phrase "a bound if owes both arms" is memorable. Learned: if is an expression; bare if-for-effect needs no else.

## Vessel 007 flow_quiz
Fix (quiz, 4 clots): std.text.join; `let drops: u64 = 12`; drop `mut`; add else arm.
Diagnostic+hint: 4 — compiler names clots one at a time (fine), but comments listed all four so I fixed all at once and it passed.

== Chapter: First Flow complete ==

## Vessel 008 cell_shapes
Fix: `Lesson { practiced: true }` -> `Lesson { topic, practiced: true }` (field without default + shorthand).
Diagnostic+hint: 5 — error named the exact missing field `topic`. Learned: struct defaults, shorthand, `..base` update syntax.

## Vessel 009 kinds_of_cells
Fix: `Dark` -> `.Dark` (leading-dot law where return type names the enum).
Diagnostic+hint: 5 — clear rule taught: `.Variant` when type known, `Enum.Variant` in bare lets, never bare. `is` pattern check is nice.

## Vessel 010 carrying_payloads
Fix: `.Note("done", true)` -> `.Note { tag: "done", loud: true }` (braces for named fields).
Diagnostic+hint: 5 — error stated exact remedy. Rule: payload shapes never mix; unit/.Level(n)/.Pt(x,y)/.Note{..}.

## Vessel 011 where_to_flow
Fix: add missing `.Vein => 2u64` match arm.
Diagnostic+hint: 5 — error names the exact uncovered variant; test gave its value. Learned: match is exhaustive + an expression.

## Vessel 012 finer_flow
Fix: `Pulse { .. } if rate > 100` -> `Pulse { rate, .. } if ...` (guard reads only pattern bindings).
Diagnostic+hint: 5. Learned: binding patterns, guards, alternatives `A | B`, tuple matching.

## Vessel 013 maybe_oxygen
Fix: `Some(4u64)`/`None` -> `.Some(4u64)`/`.None` (dots on both variants).
Diagnostic+hint: 5 — compiler hint line literally said "`Some(x)` is `.Some(x)`". Learned: Option prelude enum, ?? default operator.

## Vessel 014 unwrapping_flow
Fix: `else { 0u64 }` -> `else { return 0u64 }` (let-else must diverge).
Diagnostic+hint: 5 — rule stated plainly (fail/return/break/continue). Good contrast: `if is .Some(v)` asking vs `let .. else` committing.

## Vessel 015 results_not_excuses
Fix: add `.Err(_) => 0u64` arm to match on Result.
Diagnostic+hint: 5. Learned: Result<T,E> either-cell, `try { f()? }` bridge (raise-world in, Result out), `fail std.Malformed{...}`.

## Vessel 016 counted_pulses
Fix: `for i in 1..n` -> `for i in 1..=n` (inclusive range).
Diagnostic+hint: 5 — test failure output shows `45 != 55` which makes it self-evident. Learned: `..` half-open vs `..=` inclusive.

## Vessel 017 in_the_stream
Fix: `for c in cells` -> `for c in mut cells` (stir stroke).
Diagnostic+hint: 5 — hint pointed at loop header convention. Learned: float/stir/drink (`for c in [mut|move] cells`), mut/move markers at call site too; map `.entries()`, str `.chars()`.

## Vessel 018 pumping_loop
Fix: `continue(next)` -> `continue(next, beats + next)` — must pass ALL loop values.
Diagnostic+hint: 5 — arity mismatch caught exactly. Learned: `loop (state) {}` header state, every path ends in continue/break, break value is the loop value.

## Vessel 019 drifting
Fix: `while at < vein.len() - 1` -> `while at < vein.len()`.
Diagnostic+hint: 5 — test failure `3 != 4` made it obvious. Learned: while loops use plain locals; `.byte(at)`, `.len()` methods.

## Vessel 020 marrow_quiz
Fix (4 clots): `.Strong(72u64)`; add `.Faint` arm; `continue(i+1, acc+i)`; `1..=n`.
Diagnostic+hint: 4 — neat detail: compiler catches 3 clots, 4th only via failing test (hint said so). New nuance: sole named field can ride positionally.

== Chapter: The Marrow complete ==

## Vessel 021 reading_the_flow
Fix: `theirs = theirs + 1; theirs` -> `theirs + 1` (compute, never write a borrow).
Diagnostic+hint: 5 — good ownership chapter opener: read borrows are default, no mut keyword at call site.

## Vessel 022 changing_the_flow
Fix: `fn log_beat(beats: Vec<u64>, ...)` -> `fn log_beat(mut beats: Vec<u64>, ...)`.
Diagnostic+hint: 5 — three refusals at once but hint said "read the FIRST"; follow-ons resolve themselves. Rule: writes declared twice (signature mut + call-site mut).

## Vessel 023 giving_away
Fix: refill `readings = Vec.new<u64>()` after the move, before the second push.
Diagnostic+hint: 5 — error trace shows move site + use site, both marked. Rule: borrow/mut/move at call sites; moved place refills by reassignment.

## Vessel 024 keeping_copies
Fix: `roster.insert(name, width)` -> `roster.insert(name.clone(), width)`.
Diagnostic+hint: 5 — "rung three of the ladder" wording. Learned need-ladder: borrow -> move -> clone; `.to_owned()` for views; `as_*`/`to_*`/`into_*` naming convention is very Java-Stream-like, appreciated.

## Vessel 025 narrow_views
Fix: `line[0..11]` -> `line[0..11].clone()` (local view must not escape).
Diagnostic+hint: 5 — view_escapes error with full trace. Learned: slices are views/borrows, `view str` type, utf8 boundary helpers, LENDING vs KEEPING distinction is crisp.

## Vessel 026 precious_handles
Fix: add `std.sync.Channel.release(move ch)` before return (linear value must be consumed).
Diagnostic+hint: 5 — "linear" concept is new but clearly explained (debt paid exactly once). Echoes RAII/try-with-resources from Java.

## Vessel 027 circulation_quiz
Fix (4 clots): `mut log` param; refill sheet after move; `name.clone()` at insert; `Channel.release(move ch)`.
Diagnostic+hint: 5 — all four refusals listed with exact spots; fixed in one pass. A satisfying mid-course capstone.

== Chapter: Circulation Rules complete ==

## Vessel 028 the_first_ache
Fix: add `fails { Spike }` to gauge signature.
Diagnostic+hint: 5 — shows root refusal + follow-on `?` refusals healing themselves (they did). Feels like checked exceptions in Java, minus the noise.

## Vessel 029 passing_pain
Fix: add `fails { Starved }` row + `?` on BOTH draw calls in average.
Diagnostic+hint: 5 — hint explicitly said "at BOTH calls, not just the first". Honest propagation chain: fail/?/fails row/try-catch.

## Vessel 030 soft_landing
Fix: `?? 1u64` -> `?? 0u64` (lawful default per comment). Check passed but test caught it — good layering.
Diagnostic+hint: 4 — hint a bit riddle-y ("law of the Body") but comment above the line literally states the answer. `??` catches failures AND .None — handy.

## Vessel 031 catching_clots
Fix: add missing `Clot.Hardens { beats } => beats / 2u64` catch arm.
Diagnostic+hint: 5 — taught that catch spells enum in full (no leading dot), `|` joins, `_ => ?` passes on. Catch-as-match over failures is elegant.

## Vessel 032 asking_permission
Fix: add `needs { std.sys.Clock }` to stamp signature.
Diagnostic+hint: 5 — error message itself shows exact syntax; `needs` rides beside `fails`. DI-without-magic, very testable (Fixed clock test doubles!). This is the Spring dev in me approving.

## Vessel 033 wiring_the_heart
Fix: wrap test body in `provide { std.sys.MemFs } { ... }`.
Diagnostic+hint: 5 — error pointed at the test root; second test showed the shape (multiple layers comma-separated). MemFs = in-memory test double for fs, love it.

## Vessel 034 new_instruments
Fix: `needs { Gauge.Steady }` -> `needs { Gauge }` (needs names the service/interface, provide names the layer/build).
Diagnostic+hint: 5 — interface vs implementation distinction crystal clear. Maps cleanly to Spring: service = @Bean interface, layer = @TestConfiguration.

## Vessel 035 tidy_exits
Fix: add `defer std.sys.Fs.close_quiet(move fd)` after open.
Diagnostic+hint: 5 — defer rides every structured exit (?, fail, return); reverse order for multiple. try-with-resources energy.

## Vessel 036 failure_cleanup
Fix: `defer remove_quietly(log)` -> `errdefer remove_quietly(log)`.
Diagnostic+hint: 5 — red test described exact symptom (happy-path report swept away). defer vs errdefer distinction is textbook-quality.

## Vessel 037 pressure_quiz
Fix (4 clots): `fails { Spike }`; `_ => 999u64` treat not pass; `needs { std.sys.Fs }` on the_page; defer close_quiet on fd.
Diagnostic+hint: 5 — again 3 static + 1 flow-only clot makes a good final exam.

== Chapter: Pressure complete ==

## Vessel 038 supply_stores
Fix: `store[shelf]` -> `store.get(shelf)?` (quiet reach, fails NotFound).
Diagnostic+hint: 5 — trap-vs-ache distinction: `[]` traps (bounds_check), `get` fails, `get_view` Options. "Reach with get, or bleed." Also learned `push(move x)`.

## Vessel 039 organ_maps
Fix: swap insert order so keys_view() walks heart, lung, liver (Map keeps first-naming order).
Diagnostic+hint: 4 — failure message showed both strings, self-explanatory once you read the law. Insertion-ordered Map is a fun design choice (like LinkedHashMap).

## Vessel 040 surface_reading
Fix: `sample.lines()` -> `sample.split(" ")` in word_count.
Diagnostic+hint: 5 — two red tests with mismatch values made diagnosis quick. Learned: split returns Vec<str> with empty pieces on runs, trim is owned copy.

## Vessel 041 weaving_words
Fix: `$cargo.organ` -> `${cargo.organ}` (braces for expressions; bare $ is whole-value only).
Diagnostic+hint: 5 — failure text showed the Show-derive output vs expected, hint explained the rule. Echo of Kotlin string templates but with a stricter grammar.

## Vessel 042 number_sense
Fix: `raw.to_u8()` -> `std.num.clamp(raw, 0u64, 255u64).to_u8()` (clamp FIRST, convert second).
Diagnostic+hint: 5 — recalls lesson 004 nicely (wrapping law). parse_u64 fails { Malformed, Overflow }.

## Vessel 043 body_records
Fix: add `?` to `std.json.decode<Vitals>(text)` call.
Diagnostic+hint: 5 — instant fix; json organ usage (derive Json, encode/decode, fails std.json.Bad) maps to Jackson minus annotations.

## Vessel 044 deep_plasma
Fix: `tissue` -> `std.bytes.of_str(tissue)` (str -> Vec<u8> ford).
Diagnostic+hint: 5 — hint named the std.bytes ford directly. Learned: bytes builder, b"..." literals, to_str()? validates utf8.

## Vessel 045 reading_tissue
Fix: wrap test body in `provide { std.sys.MemFs } { ... }`.
Diagnostic+hint: 5 — repeat of the wiring pattern with fs calls (make_dir_all, list, DirEntry.name). Organ tour chapter was well-paced.

== Chapter: The Organs complete ==

## Vessel 046 many_hands
Fix: join BOTH tasks — `east_tally + west_tally` via two join_ok calls.
Diagnostic+hint: 4 — I initially read join_ok as "counts it in" (side-effectful); the value-returning nature needed a beat of thought. scope joins on exit, fork/scope/provide nesting is structured concurrency like Kotlin coroutines.

## Vessel 047 vessel_channels
Fix: add `calls.close()` after recv, before try_recv.
Diagnostic+hint: 5 — nice 3-way try_recv model (.Ok/.Err(.Empty)/.Err(.Closed)); drain via into_vec or release for the linear debt.

## Vessel 048 together_first
Fix: `race { ... }` -> `all { sweep_east(), sweep_west() }` destructured into a tuple.
Diagnostic+hint: 5 — race vs all taught cleanly (one answer vs every answer). Note: comment admits results may vary run to run — mine failed deterministically (6 != 7).

## Vessel 049 guarded_supply
Fix: `v = haul` -> `v += haul` inside `supply.with { mut v => ... }`.
Diagnostic+hint: 5 — Mutex.with closure hands live tally; failure inside still returns the pen (never jams). Exactly the atomic-check-update idiom I know from Java.

== Chapter: Immune Response complete ==

## Vessel 050 the_waking
Fix (4 clots): `?` on parse_u64; missing `.Clot { organ, size }` arm with an accumulate (lookup ?? 0 + insert organ.clone()); `Channel.release(move wire)`; test wrapped in `provide { MemFs }`.
Diagnostic+hint: 5 — all four named at once, fixed in one pass. The Clot-arm increment was the only real "design" moment (composed from earlier vessels' lookup/insert knowledge — satisfying, slightly under-hinted).

## Vessel 999 the_end
No clot — the finale. "The Body is awake — you did that, bloodling." Legitimately earned after 50 fixes.

=== FINAL REFLECTIONS ===

Top 3 things that worked well:
1. The diagnostics. Errors point at the exact expression, name the concept (use_after_move, view_escapes, linear_not_consumed, loop_arity_mismatch), and the refusal text usually contains the remedy. "Did you mean std.text.join"-style candidates are better than most JVM tooling.
2. The effects system (needs/fails/provide). As a Spring dev: dependency injection without a framework or reflection — helpers ASK, roots WIRE, and tests pick fakes (MemFs, Clock.Fixed) at the supply site. Best feature of the language by far.
3. The pacing: one concept per vessel, comments teach it, a quiz every ~7, chapter capstones combine. By the time each quiz came, I had already internalized the patterns.

Top 3 confusing/frustrating:
1. Hint voice vs error voice: 001's hint says wrap `provide { std.sys.Host }` while the error demands `std.sys.Stdio` — reconciling "the service the CALL needs" vs "the layer that provides it" took me a reread. A one-line "Host provides Stdio" would fix it.
2. The riddle-flavored hints: 030's "land the ache on what the law says, not what a nervous drop might guess" made me hunt the comment for a rule that is literally stated one paragraph above. Metaphor where a plain imperative would be faster.
3. Small rule contradictions: 010 says braced payloads can NEVER be squeezed into parentheses; 020 then teaches a sole named field CAN ride positionally (`.Strong(72u64)`). I stopped and double-checked. Also multi-error dumps (022, 037) look scary until you learn "trust the first refusal" — the tells you, but only after the wall of text.

Toughest vessel: 050_the_waking — not for the four refusals (all repeats) but for the `.Clot` tally arm: no vessel had shown Map-value accumulation, so `lookup ?? 0` + `insert(organ.clone(), ...)` had to be improvised. One worked first try, but it was the only moment I felt genuinely uncertain.

What I'd cut or rewrite: 007 and 020 overlap so heavily (same four clot types) that one could go or be merged; I'd rewrite 030's hint to be one notch plainer; and I'd reconcile the 010/020 braced-payload statements explicitly.

Story/copy: mostly helped. The Body/ache/vessel vocabulary is sticky — "ache" genuinely made failure-handling feel less scary, and chapter banners gave pacing landmarks. It annoys slightly only when the hint poetry delays the fix (see 030).

Recommendation: Yes, without hesitation, for a junior dev from Java/Kotlin. The Borrows-as-default and move/clone discipline is Rust-flavored but the compiler teaches it rather than judging you, and the stdlib tour (Vec/Map/str/bytes/json/tasks) maps onto things I already use daily. Estimated ~4.9/5 average diagnostic helpfulness across the 50 scored vessels; no STUCK skips.
