## 001_first_pulse
- Fix: wrap main's body in `provide { std.sys.Host } { ... }` (copied from the comment example).
- Diagnostic+hint: 5/5 — error named the exact line, hint pointed at the comment example. Very first impression: compiler talks like a human.
- Confusion: hint said `std.sys.Host` while error said `Stdio` — "Host provides Stdio" wasn't obvious at first.
## 002_whole_names
- Fix: `std.strings.join` -> `std.text.join` (error listed it as a candidate; comment showed it too).
- Diagnostic+hint: 5/5 — "did you mean" suggestions are great, like a linter.
- Nice: no imports, whole paths. Coming from JS import-hell this is... actually kind of refreshing?
## 003_let_it_flow
- Fix: `let mut cargo` -> `let cargo` (no `let mut` in Blood, plain let is mutable).
- Diagnostic+hint: 5/5 — dead obvious, "old words were removed."
- Interesting: opposite of Rust. Params are read-borrows by default?? Noted for later.
## 004_small_counts
- Fix: `255.to_u8()` -> `255u64.to_u8()` (literal needed a type; "wide" = u64 from comments).
- Diagnostic+hint: 4/5 — error listed 3 fix options, comments had examples. Solid.
## 005_tides
- Fix: add `@overflow(wrap)` attribute above the fn — overflow TRAPS by default, wrap is opt-in per function.
- Diagnostic+hint: 5/5 — the trap report (integer_overflow + test name + line) was genuinely great. Backtrace was noisy for a beginner though.
- Big culture shock vs JS: no silent Infinity, it BLOWS UP. I respect it.
## 006_oxygen_signal
- Fix: add missing `else { "thin" }` arm to a value-binding `if`.
- Diagnostic+hint: 5/5 — "expected str, found ()" is exactly how I'd want this explained. if-as-expression is Rust-like but the comment made it easy.
## 007_flow_quiz
- Fix: 4 rerun clots at once (std.text.join, let drops: u64, plain let, else arm).
- Diagnostic+hint: 4/5 — reveals one error at a time even though all 4 are marked in the file; I fixed all four at once, so the drip-feed only matters if you don't read the whole file.
- Liked: quiz recap after 6 vessels is good pacing.
## 008_cell_shapes
- Fix: `Lesson { practiced: true }` -> `Lesson { topic, practiced: true }` (shorthand from local).
- Diagnostic+hint: 5/5 — error named the missing field `topic`; struct literals with defaults + `..base` update syntax feels modern, like JS spread.
## 009_kinds_of_cells
- Fix: `Dark` -> `.Dark` (the "law of the dot": leading dot when return type names the enum, `Enum.Variant` when it doesn't).
- Diagnostic+hint: 5/5 — "one character at the front" nudged without spoiling. The dot law is a bit quirky but consistent so far.
## 010_carrying_payloads
- Fix: `.Note("done", true)` -> `.Note { tag: "done", loud: true }` (braces for named fields).
- Diagnostic+hint: 5/5 — "build it as Note { field: .. }" basically told me the shape. Four payload shapes (unit/sole/positional/named) is a lot to hold, but the comment table helps.
## 011_where_to_flow
- Fix: add `.Vein => 2u64` arm (tests gave the value).
- Diagnostic+hint: 5/5 — non-exhaustive match errors naming the missing variant is the single best compiler feature so far.
## 012_finer_flow
- Fix: `Pulse { .. } if rate > 100u64` -> `Pulse { rate, .. } if rate > 100u64` (guards can only read what the pattern binds).
- Diagnostic+hint: 5/5 — great teaching moment; the error read like a grammar lesson. Match guards + tuple patterns are fun, very Python-match-like.
## 013_maybe_oxygen
- Fix: `Some(4u64)`/`None` -> `.Some(4u64)`/`.None` (dot law again), plus met `??` operator for defaults — like `??` in JS! Cute.
- Diagnostic+hint: 5/5 — error even had an inline "hint: Some(x) is .Some(x)".
## 014_unwrapping_flow
- Fix: `let .Some(v) = x else { 0u64 }` -> `else { return 0u64 }` (let-else must diverge).
- Diagnostic+hint: 5/5 — "the else is a door OUT" is an excellent mental model. let-else is like Swift's guard let.
## 015_results_not_excuses
- Fix: add `.Err(e) => 0u64` arm to the match on Result.
- Diagnostic+hint: 5/5 — also introduced the `try { f()? }` bridge (raise->Result value). Two error-carrying styles (fails/raise vs Result) is a lot to juggle, but comments explained.
## 016_counted_pulses
- Fix: `for i in 1..n` -> `1..=n` (inclusive range; sum 1..10 = 55).
- Diagnostic+hint: 5/5 — test messages "45 != 55" + hint about door/counted-through made it a 10-second fix. The failed-assert output could name the EXPECTED more clearly though (it shows "45 != 55" but I had to squint at which is which).
## 017_in_the_stream
- Fix: `for c in cells` -> `for c in mut cells` (stir = mutate; float/drink = read/move).
- Diagnostic+hint: 5/5 — the float/stir/drink metaphor for read/mut/move iteration is genuinely sticky. Params taking `mut`/`move` at call sites is WEIRD coming from JS — noted.
## 018_pumping_loop
- Fix: `continue(next)` -> `continue(next, beats + next)` (loop state is a bucket brigade; continue passes ALL loop values).
- Diagnostic+hint: 5/5 — loop-with-state-in-header is like a fold/recursion but with continue/break. Very different from while-loops; took a minute to get, comments carried it.
## 019_drifting
- Fix: `while at < vein.len() - 1` -> `at < vein.len()` (off-by-one).
- Diagnostic+hint: 4/5 — straightforward; hint was a bit flowery ("glyph by glyph") but got me there. `.len()` being a method (not a .length property) burned me for a split second.
## 020_marrow_quiz
- Fix: `.Strong() -> .Strong(72u64)` (sole named field rides positional!), `.Faint => "faint"` arm, `continue(i+1, acc+i)`, `1..=n`.
- Diagnostic+hint: 5/5 — quiz hint enumerated all four clots which was handy.
- NOTE: the "sole named field is positional" rule from 010's table apparently has this exception; slightly surprising after lesson 010 said shapes don't mix.
## 021_reading_the_flow
- Fix: delete `theirs = theirs + 1`; return `theirs + 1` (read borrows: compute new, don't mutate).
- Diagnostic+hint: 5/5 — "you may read forever but never WRITE" is the cleanest ownership intro I could imagine.
## 022_changing_the_flow
- Fix: `fn log_beat(beats:...)` -> `fn log_beat(mut beats:...)` (mut declared at BOTH ends).
- Diagnostic+hint: 4/5 — 3 errors at once was intimidating; hint's "read the FIRST refusal" advice saved me. Call-site `mut beats` annotation still feels odd but I get the intent (permission said twice).
## 023_giving_away
- Fix: after `weigh(move readings)`, refill: `readings = Vec.new<u64>()`.
- Diagnostic+hint: 5/5 — use_after_move error even showed the exact line that moved it. "Emptied place can be refilled" rule is nice.
## 024_keeping_copies
- Fix: `roster.insert(name, ...)` -> `insert(name.clone(), ...)` (borrow/move/clone ladder).
- Diagnostic+hint: 5/5 — the ladder (borrow -> move -> clone) is a great teaching device. as_/to_/into_ naming convention appreciated.
## 025_narrow_views
- Fix: `line[0..11]` -> `line[0..11].clone()` (views can't outlive the local they're cut from).
- Diagnostic+hint: 5/5 — "window not a room" metaphor + utf8 boundary warnings. view type is new to me, like a string slice but tracked by the compiler.
## 026_precious_handles
- Fix: add `std.sync.Channel.release(move ch)` (linear values MUST be consumed — "pay the Body").
- Diagnostic+hint: 5/5 — linear types are a wild concept as a JS dev; nothing ever yells at me for abandoning a channel. Error listed cure examples inline.
## 027_circulation_quiz
- Fix: 4 reruns: `mut log` param, refill `sheet = Vec.new()`, `name.clone()` at insert, `Channel.release(move ch)`.
- Diagnostic+hint: 4/5 — SIX errors at once, a wall of text; hint's four-cures summary decoded it. Chapter recap felt earned.
## 028_the_first_ache
- Fix: add `fails { Spike }` to gauge's signature (aches declared on the `fails` row).
- Diagnostic+hint: 5/5 — "fails row" checked-exceptions concept; cascade of 4 errors all cured by one line, hint predicted that.
## 029_passing_pain
- Fix: `average` needed `?` on both draw() calls + `fails { Starved }` on its signature.
- Diagnostic+hint: 5/5 — hint: "the passing must happen at BOTH calls, not just the first" — saved me a round trip.
## 030_soft_landing
- Fix: `?? 1u64` -> `?? 0u64` (quiet sensor reads as zero).
- Diagnostic+hint: 4/5 — same `??` as JS nullish but for aches AND Options. Test-first diagnosis was nice ("shape fine, default wrong").
## 031_catching_clots
- Fix: add `Clot.Hardens { beats } => beats / 2` catch arm (catch arms spell enum IN FULL, no leading dot — quirky!).
- Diagnostic+hint: 5/5 — the full-name-in-catch rule was pre-warned in both comments and hint. try/catch = match over aches, `_ => ?` passes on.
## 032_asking_permission
- Fix: `stamp` needs `needs { std.sys.Clock }` row on signature.
- Diagnostic+hint: 5/5 — "the ask rides the signature the way an ache does" ties effects to the fails-row mental model. Effects = React Context but compiler-checked.
## 033_wiring_the_heart
- Fix: wrap test body in `provide { std.sys.MemFs } { ... }`.
- Diagnostic+hint: 5/5 — MemFs (in-memory fs) for tests is a delightful idea; second test was the template.
## 034_new_instruments
- Fix: `needs { Gauge.Steady }` -> `needs { Gauge }` (needs = interface/service; provide = layer/build).
- Diagnostic+hint: 5/5 — services vs layers = interface vs impl. As a TS person: finally, DI that the compiler understands.
## 035_tidy_exits
- Fix: `defer std.sys.Fs.close_quiet(move fd)` after open (rides every exit incl. `?`).
- Diagnostic+hint: 5/5 — defer + linear handles is a great combo. Go devs will feel at home.
## 036_failure_cleanup
- Fix: `defer` -> `errdefer` (undo only on failure).
- Diagnostic+hint: 5/5 — happy-path test going red for the RIGHT reason is clever exercise design.
## 037_pressure_quiz
- Fix: 4 clots: `fails { Spike }` row, `std.Overflow {..} => 999u64` catch arm, `needs { std.sys.Fs }`, `defer close_quiet(move fd)`.
- Diagnostic+hint: 5/5 — all errors pre-located. Note: judge's old row named IoError it never raised; the "row names never-felt ache" wording guided me to REPLACE not ADD. Slightly ambiguous, got it right 2nd guess.
## 038_supply_stores
- Fix: `store[shelf]` -> `store.get(shelf)?` (bare indexing TRAPS bounds_check; get() fails NotFound).
- Diagnostic+hint: 5/5 — trap output named the exact index ("index 3 out of bounds for len 3"). "Reach with get or bleed."
## 039_organ_maps
- Fix: swap insert order so map's first-naming order = roll call order (heart, lung, liver).
- Diagnostic+hint: 4/5 — insertion-ordered maps! unexpected but pleasant. Assert message quoted both strings which was plenty.
## 040_surface_reading
- Fix: `sample.lines()` -> `sample.split(" ")` (lines vs split-on-separator).
- Diagnostic+hint: 5/5 — split-on-space yields empty pieces; the !is_empty guard was already there. Clear.
## 041_weaving_words
- Fix: `$cargo.organ` -> `${cargo.organ}` (bare $ weaves a NAME only; braces for expressions).
- Diagnostic+hint: 5/5 — the failing assert literally printed the wrong weave with the whole struct, which showed the bug instantly.
## 042_number_sense
- Fix: `raw.to_u8()` -> `std.num.clamp(raw, 0u64, 255u64).to_u8()` (clamp FIRST, convert second — to_u8 wraps 300->44).
- Diagnostic+hint: 5/5 — love that "44 where it wants 255" echoes the earlier lesson comment exactly.
## 043_body_records
- Fix: `std.json.decode<Vitals>(text)` -> add `?` (ache travels up via fails row already on signature).
- Diagnostic+hint: 5/5 — @derive(std.Json) gives encode/decode; the ? was the whole lesson.
## 044_deep_plasma
- Fix: return `std.bytes.of_str(tissue)` (str -> Vec<u8> ford).
- Diagnostic+hint: 4/5 — simple, but "plasma" as a metaphor for bytes made me smile; b"..." literals neat.
## 045_reading_tissue
- Fix: wrap test in `provide { std.sys.MemFs }`.
- Diagnostic+hint: 4/5 — this was vessel 033's lesson almost verbatim; felt like repeat content. Fine as reinforcement.
## 046_many_hands
- Fix: join BOTH forks: `join_ok(move east) + join_ok(move west)` (Tasks are linear handles; scope joins on exit).
- Diagnostic+hint: 5/5 — fork/join + needs { std.tasks.Tasks } + provide { PoolTasks } at root. Clean mental model.
## 047_vessel_channels
- Fix: add `calls.close()` before the try_recv verdict (a channel never says done by itself).
- Diagnostic+hint: 5/5 — Empty vs Closed distinction is exactly the state machine my brain wanted.
## 048_together_first
- Fix: `race { east, west }` (+won+won) -> `all { ... }` destructured tuple, east + west (all = every answer; race = one).
- Diagnostic+hint: 4/5 — hint's "the number may change run to run, which is the symptom" was a genuinely good debugging lesson.
## 049_guarded_supply
- Fix: `supply.with { mut v => v = haul }` -> `v += haul` (leave in the tally what it had, plus your haul).
- Diagnostic+hint: 4/5 — mutex `with` guard; "what the Body keeps is what you leave in it" is the right way to teach replacement-bug-vs-accumulate-bug.
## 050_the_waking
- Fix (4+1): `?` on parse_u64, `.Clot {organ,size}` arm doing lookup+insert, `Channel.release(move wire)`, `provide {std.sys.MemFs}` on test — PLUS a 5th twist I hit myself: pattern-bound `organ` is a borrowed view (f is a read param), so insert needs `organ.clone()`. The view_escapes error taught it, with my past lesson 025 paying off.
- Diagnostic+hint: 5/5 — grand finale pulling every thread; the accidental extra lesson made it feel like a real capstone.
## 999_the_end
- Nothing to fix — just the finale message. "The Heart will remember it." Okay, I felt something.

---

# FINAL REPORT

## Top 3 things that worked
1. The diagnostics. Genuinely the best compiler messages I've ever worked with as a beginner — every error names the exact cure ("hint: Some(x) is .Some(x)"), points at the file:line, and the Bloodlings hint layer adds context without spoiling the answer. Non-exhaustive match errors naming the missing variant is elite.
2. Vessel design: one tiny clot per concept, comments that teach then leave a gap exactly where the lesson is, quiz vessels that recap before moving on. The 010-004 escalation (each clot a rerun of a past lesson) made me feel smart, which is what keeps you going in hour 3.
3. The metaphors actually carry technical content: read/mut/move = float/stir/drink, views = windows not rooms, quiet vs bare reach, race vs all. MemFs ("rehearsal tissue") for tests is a legitimately great idea I wish JS testing had.

## Top 3 confusing/frustrating
1. Multi-clot vessels dump ALL the errors at once (027: six errors, 037: four at once) and cascade errors from one root cause — I had to learn to trust only the FIRST line. A beginner will try to fix all six. The Heart hint does say it, but the wall of text is still scary.
2. The little inconsistencies: catch arms need the full enum name but match arms need the dot (033 vs 011); the "sole named field rides positional" exception (020) vs "shapes do not mix" (010); `.len()` is a method but indexing uses `[]`. I got burned on each at least once.
3. Failed-assert output is bare ("45 != 55", "3 != 4") — no expected/actual labels, no indication of WHICH assert on multi-assert lines (016, 019, 048). On non-obvious tests (019's glyph-count) I had to re-derive which number was "mine."

## Toughest vessel
018_pumping_loop — the loop-with-state-in-header + `continue(...)` bucket brigade is the biggest paradigm shift for a while-loop person; I had to actually trace state by hand to get the beats accumulator right. Dishonorable mention: 050's fifth hidden lesson (pattern-bound fields are views needing .clone() into insert) — the only time a fix the comments didn't fully prepare me for, though the compiler caught me perfectly.

## What I'd cut or rewrite
- 045 is a near-verbatim repeat of 033 (same MemFs test wiring). Merge or differentiate them.
- The story is lovely but the "???" convention occasionally hides in comments I'd already skimmed past; also failed-assert tests would benefit from one comment naming target values when the hint is being coy.
- Rewrite 010 to either teach or not teach the sole-positional-field rule (020 surprised me with it).

## Did the story help or annoy?
Helped, more than I expected. "Auntie Artery says reach with get or bleed" is still in my head. It never got in the way of the technical content, and after 51 vessels the finale message landing ("you did that, bloodling") felt earned. Only mild annoyance: sometimes I had to decode the metaphor to find the instruction (flowerly hints on 019, 036).

## Would I recommend to another junior dev?
Yes, with a caveat: this is NOT a first language (the borrow checker, linear types, and effects will flatten someone who's only known JS/Python). But for a bootcamp grad with a year of experience who wants to find out what compiled languages are actually about — this is the friendliest possible ramp. The failure modes I fear in production (silent wraps, abandoned handles, unwired effects) are exactly the things this course drills.

Score average: (5+5+5+4+5+5+4+5+5+5+5+5+5+4+5+5+5+5+5+4+5+4+5+5+5+5+4+5+5+4+5+5+5+5+5+5+5+5+5+4+5+5+4+5+4+5+5+4+4+5+5)/51 ≈ 4.8/5
