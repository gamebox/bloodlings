## 001 first_pulse
Fix: wrap main body in `provide { std.sys.Host } { ... }`. Diag+hint: 5 — error named the exact fix, comments had a full example. "In Blood there is no ambient I/O" is a nice hook.
## 002 whole_names
Fix: `std.strings.join` -> `std.text.join`. Diag+hint: 5 — compiler suggested 3 candidates, first was right. "Blood has no imports" = fully-qualified paths everywhere.
## 003 let_it_flow
Fix: `let mut cargo` -> `let cargo`. Diag+hint: 5 — trivial, error literally states the rule. String interpolation seen in both `$x` and `${x}` forms.
## 004 small_counts
Fix: `255.to_u8()` -> `255u64.to_u8()`. Diag+hint: 5 — clear untyped-literal error, comments gave suffix pattern. Also learned: no `as`, use .to_u8(); narrowing wraps (300->44).
## 005 tides
Fix: add `@overflow(wrap)` attribute above fn. Diag+hint: 5 — overflow trap named, hint pointed at "one attribute". Rust-style explicit wrap opt-in, attribute syntax like #[overflow(wrap)] but with @.
## 006 oxygen_signal
Fix: add `else { "thin" }` arm to a value-binding if. Diag+hint: 4 — "expected str, found ()" is a decent mental leap from Rust but hint spells it out. `if` is an expression, blocks end w/o semicolon.
## 007 flow_quiz
Fix: 4 review clots — text.join, typed literal, drop `mut`, add else arm. Diag+hint: 4 — errors come one at a time (nice pacing) but I could batch-fix from comment labels. Chapter "First Flow" complete.
## 008 cell_shapes
Fix: `Lesson { practiced: true }` -> `Lesson { topic, practiced: true }` (field shorthand). Diag+hint: 5 — error named the missing field, hint pointed at shorthand. Struct defaults + `..base` update syntax = handy.
## 009 kinds_of_cells
Fix: bare `Dark` -> `.Dark` (leading-dot law for enum variants; `Tint.Dark` where no context). Diag+hint: 5 — clear unbound-name error, comments explain the dot law well. Also saw `is` pattern check in main.
## 010 carrying_payloads
Fix: `.Note("done", true)` -> `.Note { tag: "done", loud: true }` — braced payload can't be parenthesized. Diag+hint: 5 — error + comments give the 4 payload shapes clearly. Zig-style enum payloads.
## 011 where_to_flow
Fix: add missing `.Vein => 2u64` arm (test gave the value). Diag+hint: 5 — non-exhaustive error names the missing variant. Match is exhaustive + expression.
## 012 finer_flow
Fix: `Pulse { .. }` -> `Pulse { rate, .. }` so the guard can read `rate`. Diag+hint: 5 — good error + hint. Guards only read pattern-bound names; tuple patterns + `A | B` alternatives noted.
## 013 maybe_oxygen
Fix: `Some(4u64)`/`None` -> `.Some(4u64)`/`.None` — same dot law for prelude Option. Diag+hint: 5 — hint even shows exact fix. Learned `?? default` operator for Option.
## 014 unwrapping_flow
Fix: `else { 0u64 }` -> `else { return 0u64 }` — let-else must diverge. Diag+hint: 5 — error lists all four exits, hint explains WHY (v wouldn't exist). Two unwrap forms: `is .Some(v)` asking vs `let .Some(v) = ... else` committing.
## 015 results_not_excuses
Fix: add `.Err(_) => 0u64` arm. Diag+hint: 5. Result as value vs `fails` raises; `try { f()? }` bridge = catch-less try converting raise to .Ok/.Err. Neat design, very Unison-ish.
## 016 counted_pulses
Fix: `1..n` -> `1..=n` (inclusive range; sum 1..n gives 45 not 55). Diag+hint: 5 — test failure showed 45 != 55, hint asks the right question. `..` half-open vs `..=` inclusive.
## 017 in_the_stream
Fix: `for c in cells` -> `for c in mut cells` in-stir loop. Diag+hint: 5. Three strokes: read `for x in xs`, write `for x in mut xs`, consume `for x in move xs`; mut must be asked at BOTH signature and call site.
## 018 pumping_loop
Fix: `continue(next)` -> `continue(next, beats + next)` — loop state is a bucket brigade, every value passed each continue. Diag+hint: 5 — arity-mismatch error + story explains `loop (a: T = v) { .. continue(..) }` form. Genuinely new construct to me (no direct Rust/Go analog).
## 019 drifting
Fix: `at < vein.len() - 1` -> `at < vein.len()`. Diag+hint: 4 — off-by-one, test output showed it. `.len()` is a method; `.byte(i)` byte access; while = plain condition loop, no header state.
## 020 marrow_quiz
Fix: 4 clots — `.Strong()` -> `.Strong(72u64)` (sole named field rides at position 0!), add `.Faint` arm, `continue(i+1, acc+i)`, `1..=n`. Diag+hint: 5. Note: sole-named-field-positional seems to contradict 010's braces rule — a bit inconsistent, but comment was explicit. Chapter "The Marrow" complete.
## 021 reading_the_flow
Fix: compute `theirs + 1` and return it; no write to borrowed param. Diag+hint: 5 — "one writer or many readers" law framed nicely. Plain param = read borrow (like `&T` implicitly).
## 022 changing_the_flow
Fix: `fn log_beat(beats:...)` -> `fn log_beat(mut beats:...)`. Diag+hint: 5 — hint explicitly said to read FIRST refusal only; follow-on convention_mismatch errors were noise. mut declared at BOTH ends of a call. In-place mutation, no return.
## 023 giving_away
Fix: after `weigh(move readings)`, refill `readings = Vec.new<u64>()` before pushing again. Diag+hint: 5 — use_after_move error even shows the move site. Emptied place can be reassigned (unlike Rust's moved-away binding — actually similar to Rust's re-assignment, fine).
## 024 keeping_copies
Fix: `roster.insert(name, width)` -> `roster.insert(name.clone(), width)`. Diag+hint: 5 — clone ladder (borrow/move/copy) is a great mental model; as_/to_/into_ naming convention noted.
## 025 narrow_views
Fix: `line[0..11]` -> `line[0..11].clone()` — slice of a local can't escape (view_escapes). Diag+hint: 5 — "window not a room" metaphor lands; lending-vs-keeping law is clear. Also: slices cut BYTES, use floor_char_boundary for unicode.
## 026 precious_handles
Fix: add `std.sync.Channel.release(move ch)` before return. Diag+hint: 5 — linear types concept (must consume exactly once) clearly motivated. Channel capacity 0 = endless?? odd but noted.
## 027 circulation_quiz
Fix: 4 review clots — `mut log` param, refill sheet after move, `name.clone()` at insert, release channel. Diag+hint: 5 — good recap structure, "a word, a refill, a twin, a payment" is memorable. Chapter "Circulation Rules" complete.
## 028 the_first_ache
Fix: add `fails { Spike }` to gauge signature. Diag+hint: 5 — "smaller refusals will heal themselves" is exactly right & teaches to fix the ROOT error first. Aches = struct + fails row + fail expr + ? propagation + try/catch.
## 029 passing_pain
Fix: add `?` to both draw calls + `fails { Starved }` on average. Diag+hint: 4 — 4 errors but all cascade from one root cause; slightly noisy until you learn to read the first. Chains of raises must be admitted at every hop.
## 030 soft_landing
Fix: `sense(cell) ?? 1u64` -> `?? 0u64` (bad default). Diag+hint: 4 — red test with 1 != 0 pointed right at it; nice "test as spec" moment. `??` catches BOTH raises and .None.
## 031 catching_clots
Fix: add `Clot.Hardens { beats } => beats / 2u64` arm. Diag+hint: 5 — catch = exhaustive match over aches; full enum path required in catch arms (no leading dot). `_ => ?` pass-on exists for untretable.
## 032 asking_permission
Fix: add `needs { std.sys.Clock }` to stamp signature. Diag+hint: 5 — needs row rides like the fails row; roots provide layers (Clock.Fixed = motionless test clock). Effect system clicking into place.
## 033 wiring_the_heart
Fix: wrap test body in `provide { std.sys.MemFs } { ... }`. Diag+hint: 4 — took a beat to realize the refusal pointed at the TEST as root, but hint was explicit. MemFs = in-memory test filesystem; multiple layers comma-joined.
## 034 new_instruments
Fix: `needs { Gauge.Steady }` -> `needs { Gauge }` — needs names the SERVICE (interface), provide names the LAYER (build). Diag+hint: 5 — service/layer distinction; layers with `.` naming (Gauge.Steady). Basically typeclasses + instances wired at call sites.
## 035 tidy_exits
Fix: add `defer std.sys.Fs.close_quiet(move fd)` after open. Diag+hint: 5 — defer rides every structured exit (fallthrough/return/?/fail). Linear handle + defer = RAII-ish without destructors.
## 036 failure_cleanup
Fix: `defer` -> `errdefer` (undo only on failure). Diag+hint: 4 — red test + "watch the word, not the line" hint; Zig's errdefer, familiar. Also saw `try { x?; true }` — statements inside try can have semicolons.
## 037 pressure_quiz
Fix: 4 clots — judge row `fails { Spike }`, tape catch arm `std.Overflow { .. } => 999u64` (heal not pass), `needs { std.sys.Fs }` on the_page, defer close on fd. Diag+hint: 5 — chapter grad nicely mixes all four rite types; the "fourth shows in the flow" tease was fair. Chapter "Pressure" complete.
## 038 supply_stores
Fix: `store[shelf]` -> `store.get(shelf)?` (index past end TRAPS, bounds_check; get raises std.NotFound). Diag+hint: 5 — "Reach with get, or bleed" is the slogan of the day. push takes move; get_view returns Option<view>.
## 039 organ_maps
Fix: reorder inserts (lung before liver) — Map keys_view() walks first-naming order. Diag+hint: 4 — needed to read test+hint together, fine. insert takes move twice over; lookup/get_view/get triad for maps.
## 040 surface_reading
Fix: `sample.lines()` -> `sample.split(" ")`. Diag+hint: 4 — test outputs made it obvious; split(sep) vs lines() organs. Runs of separators yield empty pieces.
## 041 weaving_words
Fix: `$cargo.organ` -> `${cargo.organ}` (bare $ weaves only the name; longer exprs need braces). Diag+hint: 5 — failing output printed the misprint itself, instantly diagnostic. Interp braces rule.
## 042 number_sense
Fix: `raw.to_u8()` -> `std.num.clamp(raw, 0u64, 255u64).to_u8()` — wrap-before-convert trap. Diag+hint: 5 — comments gave exact law "clamp FIRST, convert second" and this vessel made me USE it (recall beats re-reading).
## 043 body_records
Fix: add `?` to decode call. Diag+hint: 4 — easy but slight repeat of 028's lesson shape. @derive(std.Json) for codec; fails row already declared.
## 044 deep_plasma
Fix: `tissue` -> `std.bytes.of_str(tissue)` (str -> Vec<u8> plasma). Diag+hint: 5. Two fords; bytes vs str kept distinct; Bytes builder + b"..." literals.
## 045 reading_tissue
Fix: wrap test in `provide { std.sys.MemFs }`. Diag+hint: 4 — same shape as 033, felt like a rerun. make_dir_all/list/DirEntry noted. Chapter "The Organs" complete.
## 046 many_hands
Fix: join both — `join_ok(move east) + join_ok(move west)`. Diag+hint: 5 — fork/scope/provide PoolTasks; Tasks are linear, joined exactly once; join_ok vs Task.join (Result). Scope joins on exit.
## 047 vessel_channels
Fix: add `calls.close()` before the try_recv match. Diag+hint: 5. Channel triad: .Empty vs .Closed; into_vec drains (linear payoff); recv once closed raises ChannelClosed.
## 048 together_first
Fix: `race {..}` -> `all { sweep_east(), sweep_west() }` destructured tuple, east + west. Diag+hint: 5 — all vs race combinators: every answer vs first answer; "the number may change run to run" as race symptom is a nice touch.
## 049 guarded_supply
Fix: `v = haul` -> `v += haul` inside `with { mut v => ... }`. Diag+hint: 5 — Mutex<T>.with exclusive section, into_inner to reclaim; guard released even on ache. Chapter "Immune Response" complete.
## 050 the_waking
Fix: 4 clots — `?` on parse_u64, author `.Clot { organ, size }` arm (upsert into ledger: lookup ?? 0 + size, insert with clone), release(move wire) after recv, provide MemFs in test. Diag+hint: 5 — all four named at once, first-lines were all I needed. Only vessel requiring writing NEW logic rather than restoring a word. Chapter "The Waking" complete.
## 999 the_end
Passed instantly, no edit needed — the finale. "The Marrow stamped your name."

=== FINAL SECTION (study complete: 51/51, zero STUCK) ===

**Diagnostic+hint helpfulness: 39 fives, 11 fours across 50 fixed vessels = 4.78 average.**

TOP 3 THINGS THAT WORKED WELL:
1. The diagnostics themselves: errors named the exact problem AND usually the exact cure (candidate lists, the literal fix text). "Read the FIRST refusal" coaching in quiz hints taught me to find root cause in cascades.
2. One-clot-per-vessel pacing with quiz chapters that force recall — 042's "clamp FIRST, convert second" law silently resurfacing in 050 was the best teaching moment of the course.
3. Story-as-spec comments: memorable slogans ("Reach with get, or bleed", bucket brigade, clone ladder) compactly encoded real rules.

TOP 3 CONFUSING/FRUSTRATING:
1. Cascade errors: one root cause spraying 3-6 refusals (022/029/037/050) is visually overwhelming the first few times; would love errors grouped as "root" vs "follow-on".
2. Inconsistencies: 010 forbids parenthesized braced payloads, then 020's "sole named field rides at position 0" carves an exception; call-site `move` rules (insert(move k,...) vs insert(k.clone(),...)) never clicked — when is it required?
3. Filler/noise: 033 vs 045 were near-duplicates; 043 re-trod 028; test-harness jargon ("query-v2 test scope=workspace", "(depth 0, Direct) native", raw-address backtraces) is learner-hostile.

TOUGHEST VESSEL: 050_the_waking — the only clot requiring authoring new logic (the clot-arm ledger upsert) rather than restoring a torn word; hint gave the metaphor but the pattern was mine to write. Runner-up: 018_pumping_loop (loop-state brigade was the genuinely novel construct).

CUT/REWRITE: merge 033+045; harden 043; add a vessel dedicated to call-site move-vs-clone conventions (my biggest residual uncertainty); keep 050 exactly as it is.

STORY/COPY: helped more than it annoyed — Auntie Artery's one-liners are real mnemonics, chapter-complete beats gave pacing. Occasional purple prose, but skimmable.

RECOMMENDATION: Yes, enthusiastically, to another junior dev — especially one with some Rust exposure. The compiler teaches honestly; nothing was guesswork. A Go-only dev would slow down for 021-027 but the course carries them.
