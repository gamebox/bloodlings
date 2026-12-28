# Bloodlings — Master Plan and Live State

> **This file is the compaction anchor.** It holds the full mission, the validated
> architecture, the exercise curriculum, the phase/workflow state, and the status
> of every work item. Orchestration resumes from this file after any context
> compaction. Keep it updated at every phase transition.

## 1. Mission

Recreate the Ziglings experience for the Blood language: a progression of tiny,
broken Blood programs that the learner repairs, exercise by exercise, until the
whole "Body" is healed. Faithful to Ziglings' UX (numbered exercises, a runner
that walks you through them in order, hints, solution patches, healing/regen
scripts, progress file, story-driven README) but native to Blood:

- The runner is itself a Blood program — the **Heart**.
- Every exercise is a standalone Blood package; the learner works in
  `exercises/NNN_name/src/main.blood` and re-runs the Heart.
- A **completed** exercise must pass `blood check` AND `blood test` (plus
  `blood run` stdout comparison for "run-kind" exercises).
- Exercises are authored healed-first: the correct solution is written and
  verified first, then the part the learner must complete is removed or
  obfuscated (the "clot").

**Story.** The Great Body has fallen into the Great Sleep. You are a bloodling —
a small sentient drop of blood — freshly pressed in the Marrow. The Heart, an
ancient and patient pump, still beats faintly and speaks to you (it is the
runner). Each exercise is a blocked vessel; each fix restores flow and teaches a
lesson of the Blood (language). Clear the clots, wake the organs, end the Great
Sleep.

**Metaphor map** (used consistently in UX copy):
- exercise = vessel · broken code = clot · fixing = restoring flow
- runner = the Heart · hint = a whisper from the Heart · progress file = `.pulse`
- solutions/patches = plasmin (the clot-dissolving enzyme)
- patch regenerator = macrophage (cleans up and recycles)

## 2. Validated architecture (experiments, blood 0.0.25)

Experiments were run in `$TMPDIR/opencode/exp1` (TMPDIR =
`/private/var/folders/tg/8k4nkyy12c7941y0yvb442xc0000gn/T/opencode` on this
machine). All confirmed:

1. **Nested per-exercise packages work.** `exercises/NNN_name/package.blood`
   is an independent package. A broken exercise does NOT fail the root
   package's `blood check` / `blood test` (root tests are not picked up from
   nested packages, and vice versa).
2. **The runner shells out to `blood`.** `std.sys.Process.run_status(cmd)` with
   `cmd.cwd = "exercises/NNN_name"` captures stdout/stderr + exit status.
   `std.sys.command(prog)` builds the Command; `std.sys.arg(mut cmd, s)` appends.
3. **CLI exit codes drive verification.** `blood check` fails → exit 1.
   `blood test` failing-assert → exit 1; refusing (no tests / check refused) →
   non-zero (2 or 1, treated as failure regardless). Success → 0.
4. **Flags pass through:** `blood run -- --only 5` reaches the program via
   `std.os.args()` (clean: only the flags after `--` appear).
5. **Manifest shapes:** root package `bloodlings` with `entry` — verified.
   `toolchain: "0.0.25"` pinned → honored; missing version → clear refusal.
   Exercise `package.blood` may name the package differently from its folder
   (folder `001_first_pulse` → name `first_pulse`).
6. **Pedagogical mechanics verified in tests on 0.0.25:**
   `provide { std.sys.MemFs }` + Fs writes/reads; `provide { std.sys.Clock.Fixed }`;
   `provide { std.tasks.PoolTasks }` + `scope`/`fork`/`Task.join`/`join_ok`;
   custom `service` + `layer` + `provide`; linear Task consumption with
   `let .Ok(v) = ... else { return }`; untyped-literal diagnostics;
   `Fs.write` takes `Vec<u8>` (use `std.bytes.of_str`).
7. Content cache is keyed by content: editing a file re-runs its tests (safe
   to re-invoke `blood run` repeatedly).

Reference checkouts (re-clone if missing):
- Ziglings: `$TMPDIR/opencode/ziglings` — https://codeberg.org/ziglings/exercises.git
- Blood compiler repo (docs, stdlib, apps, guide sources):
  `$TMPDIR/opencode/blood-docs` — https://github.com/anomalyco/blood

## 3. Target repo layout (repo root = working dir)

```
package.blood                # the Heart package (name "bloodlings", entry "bloodlings.main", toolchain pin)
PLAN.md                      # this file (live state)
AGENTS.md                    # rewritten: Bloodlings development conventions
README.md                    # story + getting started + usage
.gitignore                   # .pulse, answers/, patches/healed/, build artifacts
.gitattributes               # keep existing line-ending policy
blood-in-30-minutes.md       # KEPT (user-authored reference; linked from README)
src/
  main.blood                 # namespace bloodlings.main — entry, arg parse, walk-up, orchestration
  vessels.blood              # namespace bloodlings.vessels — exercise discovery + metadata
  flow.blood                 # namespace bloodlings.flow — runs blood check/test/run, pass/fail logic
  report.blood               # namespace bloodlings.report — colors, logo, output formatting
exercises/                   # one package per exercise (broken form)
  001_first_pulse/
    package.blood            # name "first_pulse", entry "first_pulse.main", toolchain: "0.0.25"
    src/main.blood           # THE exercise: single source file, inline `test` blocks, broken
    hint.txt                 # whisper from the Heart, shown on failure
    expected.txt             # RUN-kind only: expected stdout of `blood run` (used by the Heart)
  ... (002..050, 999_the_end)
patches/
  README.md                  # "No peeking!" (mirrors ziglings)
  patches/NNN_name.patch     # unified diff: broken src/main.blood -> healed (committed answers)
  plasmin.sh                 # heal ALL exercises from patches, then verify all (Éowyn analog)
  macrophage.sh [N|all]      # regenerate patch(es) from answers/ (Gollum/Frodo analog)
answers/                     # gitignored working area: healed sources, one dir per exercise
```

## 4. The Heart (runner) specification

- **Invocation (learner):** `blood run` (entry from manifest) with flags after
  `--`, e.g. `blood run -- --only 12`. Root dir discovery: walk up from cwd
  until a dir contains `package.blood` + `exercises/`; friendly error if none.
  `blood` resolved from PATH (clear message if not found).
- **Normal mode:** read `.pulse` (highest exercise number passed in sequence;
  absent = 0) → verify exercise last+1 → on pass: write `.pulse`, print success
  + next; continue until first failure or all done. All done → celebration
  (exit 0). Failure → exit 1.
- **Verify one exercise** (dir `exercises/NNN_name`):
  1. `blood check` in that cwd → must exit 0 (show raw output on failure)
  2. `blood test` → must exit 0 (show raw output on failure)
  3. run-kind only (has `expected.txt`): `blood run` → exit 0 AND stdout ==
     expected, compared after trimming trailing whitespace per line + trailing
     newlines (Elrond's `trimLines` behavior)
- **Flags:** `--only N` (verify just that exercise; no .pulse change),
  `--start N` (begin at N), `--random` (random exercise), `--reset` (delete
  .pulse), `--logo`, `--healed [PATH]` (use `patches/healed` default, verify
  all exercises there), `--list` (print exercise table), `--no-color`;
  `NO_COLOR` env honored. Exit codes: 0 ok / 1 exercise failed / 2 usage error.
- **Output style (Ziglings parity):** colored · "Checking exercises/NNN_name
  (i/51)..." · raw blood diagnostics on failure · hint from hint.txt ·
  `Edit exercises/NNN_name/src/main.blood and run 'blood run' again.` ·
  "PASSED — flow restored" on success with a short story beat advancing.
- **Exercise discovery:** scan `exercises/` for `NNN_*` dirs (NNN = 3 digits,
  001..050 then 999), sorted numerically. Validate sequence 1..N-1 with the
  last == 999 (Ziglings' validateExercises analog).

## 5. Exercise curriculum (51 vessels)

Chapters group the numbers; quizzes mirror Ziglings' quiz pattern
(harder, multi-break). Kind: RUN = expected.txt + blood run check; TEST = check
+ test only. "Break" = how the broken form fails (must fail check, test, or
run-output; the compiler diagnostic IS the lesson wherever possible).

### Chapter 1 · First Flow (001–007) — the waking of a bloodling
| # | name | lesson | kind | break (healed→broken) |
|---|------|--------|------|------------------------|
| 001 | first_pulse | `pub fn main`, `fails` row, `provide { std.sys.Host }`, `Stdio.write_out` | RUN | provide wrapper removed → service wiring error |
| 002 | whole_names | namespaces, fully-qualified paths, no imports; prelude names bare | TEST | module path wrong → unresolved name |
| 003 | let_it_flow | `let` is mutable by default; no `let mut`; rebinding | TEST | `let mut` used → syntax_error |
| 004 | small_counts | integer widths u8..u64/i*, untyped literals, annotations vs suffixes, `.to_u8()` | TEST | unsuffixed literal → untyped_literal |
| 005 | tides | arithmetic; overflow traps by default; `@overflow(wrap)` | TEST | runtime overflow trap in test → fix with @overflow(wrap) |
| 006 | oxygen_signal | `if`/`else` as an expression; no semicolons | TEST | if-without-else used as value |
| 007 | flow_quiz | QUIZ: several small clots at once | TEST | 3-4 mixed errors |

### Chapter 2 · The Marrow (008–020) — the shapes of the blood
| # | name | lesson | kind | break |
|---|------|--------|------|-------|
| 008 | cell_shapes | structs: fields, defaults, shorthand, `..old` update | TEST | misuse/missing default in construction |
| 009 | kinds_of_cells | enums: unit vs payload variants, leading-dot values | TEST | variant/value mistakes |
| 010 | carrying_payloads | payload forms: `.Pt(3, 4)` positional, `.Note { tag }`, sole named field at position 0 | TEST | payload shape errors |
| 011 | where_to_flow | `match` basics; exhaustiveness | TEST | missing arm → non-exhaustive |
| 012 | finer_flow | guards, bindings, `Row { a, .. }` rest, `|` alternatives, tuple match | TEST | wrong/missing patterns |
| 013 | maybe_oxygen | `Option`: `.Some`/`.None`, leading dot, `??` | TEST | bare `Some(x)` → dot error |
| 014 | unwrapping_flow | `if x is .Some(v)`, `let .Some(v) = x else { ... }` | TEST | binding form misused |
| 015 | results_not_excuses | `Result`, `.Ok`/`.Err`, `try { }` (raise→Result bridge) | TEST | result handling errors |
| 016 | counted_pulses | `for i in 0..n`, `1..=n` | TEST | range mistakes |
| 017 | in_the_stream | `for x in xs` / `mut xs` / `move xs`; chars(), maps | TEST | wrong access form |
| 018 | pumping_loop | stateful `loop`, `continue(..)` with all state, `break value` | TEST | missing state pass in continue |
| 019 | drifting | `while` loop | TEST | loop-condition break |
| 020 | marrow_quiz | QUIZ | TEST | mixed |

### Chapter 3 · Circulation Rules (021–027) — ownership
| # | name | lesson | kind | break |
|---|------|--------|------|-------|
| 021 | reading_the_flow | read borrows: `x: T` params, plain call sites | TEST | writes to read-only place |
| 022 | changing_the_flow | `mut` at call site + param (push, in-place edits) | TEST | `push` without `mut` → cannot_mutate_immutable_borrow |
| 023 | giving_away | `move` at call site + param; use_after_move; reassign | TEST | use-after-move |
| 024 | keeping_copies | clone ladder: borrow vs `.clone()` vs `.to_owned()`; when a copy is needed | TEST | fix use-after-move by cloning |
| 025 | narrow_views | slices `s[a..b]` as views; keep owned with `.clone()`; utf8 boundary | TEST | view escapes / boundary cut |
| 026 | precious_handles | linear types: release exactly once (Fd-style handle closed exactly once) | TEST | missing close → linear_not_consumed |
| 027 | circulation_quiz | QUIZ | TEST | mixed |

### Chapter 4 · Pressure (028–037) — effects and failures
| # | name | lesson | kind | break |
|---|------|--------|------|-------|
| 028 | the_first_ache | `fail`, error struct, `fails { E }` row | TEST | fail not named in row → unhandled_failure |
| 029 | passing_pain | `?` propagation through a call chain | TEST | missing row mid-chain |
| 030 | soft_landing | `??` default operator | TEST | wrong default handling |
| 031 | catching_clots | `try { } catch { }`: exhaustive arms, `_ => ?` re-raise, pattern arms | TEST | non-exhaustive catch |
| 032 | asking_permission | `needs { S }` — no ambient services | TEST | service used without needs |
| 033 | wiring_the_heart | roots `provide`; test layers (Clock.Fixed, MemFs) | TEST | test uses service without provide |
| 034 | new_instruments | custom `service` + `layer` (needs names interfaces — effect_kind_mismatch) | TEST | layer mistaken for service |
| 035 | tidy_exits | `defer` + `close_quiet(fd)` — cleanup on every structured exit | TEST | handle leak → linear_not_consumed |
| 036 | failure_cleanup | `errdefer` | TEST | cleanup runs on wrong path |
| 037 | pressure_quiz | QUIZ | TEST | mixed |

### Chapter 5 · The Organs (038–045) — stdlib tour
| # | name | lesson | kind | break |
|---|------|--------|------|-------|
| 038 | supply_stores | `Vec`: push/pop, `get(i)?` vs `[i]` trap, `len()` | TEST | indexing/bounds mistakes |
| 039 | organ_maps | `Map`: insert, `lookup`, `get_view`, `keys_view`, insertion order | TEST | lookup/insert misuse |
| 040 | surface_reading | `str`: `len()`, `starts_with`, `contains`, `split`, `trim`, `lines` | TEST | method misuse |
| 041 | weaving_words | interpolation `"$x ${e}`, `push_char`, `std.text.join`, `chars()` | RUN | interpolation/mistake → wrong output |
| 042 | number_sense | `std.num.parse_u64`/`parse_i64`, Malformed/Overflow, `clamp` | TEST | unhandled parse failure |
| 043 | body_records | `@derive(std.Json)`, `encode`/`decode` | TEST | encode/decode misuse |
| 044 | deep_plasma | `Bytes`, `b"..."`, `std.bytes.of_str`, `to_str()?`, `Vec<u8>` | TEST | bytes/str confusion |
| 045 | reading_tissue | `provide { std.sys.MemFs }` + Fs read/write/exists/list | TEST | missing provide / wrong Fs call |

### Chapter 6 · Immune Response (046–049) — concurrency
| # | name | lesson | kind | break |
|---|------|--------|------|-------|
| 046 | many_hands | `provide { std.tasks.PoolTasks }`, `scope`, `fork`, `join`/`join_ok` | TEST | task not joined / wrong join |
| 047 | vessel_channels | `Channel.new/send/recv`, close before join | TEST | channel misuse |
| 048 | together_first | `all { }` and `race { }` (cancel semantics) | TEST | wrong combinator expectations |
| 049 | guarded_supply | `std.sync.Mutex` + `with { mut v }` | TEST | shared state mistakes |

### Chapter 7 · The Waking (050–051) — capstone and end
| # | name | lesson | kind | break |
|---|------|--------|------|-------|
| 050 | the_waking | CAPSTONE: structs/enums + match + parse + Map + errors + defer + MemFs; multi-lesson repair of the whole Body | TEST | several layered holes |
| 999 | the_end | farewell from the Heart | RUN | simple celebratory output |

Exercise bodies follow Ziglings' pattern: a story-flavored comment header
teaching the concept (with code examples in comments), then the broken code
where the learner completes marked holes (`// ??? ...` markers where code was
removed). A quiz every chapter's end.

## 6. Authoring conventions (binding for every exercise)

1. Exactly one source file per exercise: `src/main.blood`, namespace
   `<name>.main`. Manifest identical for all:
   `Package { name: "<name>", entry: "<name>.main", toolchain: "0.0.25" }`.
2. Healed-first workflow (authors MUST, in order):
   a. write the healed `src/main.blood` (story header + teaching comments +
      correct code + ≥1 inline `test`);
   b. `cd exercises/NNN_name && blood check && blood test` (RUN-kind: also
      `blood run`, compare stdout to expected.txt) — must pass;
   c. copy healed to `answers/NNN_name/src/main.blood`;
   d. break ONE focused thing (multi for quizzes): remove or obfuscate the
      learner's part; mark removed spots with `// ??? <hint of what belongs>`;
   e. re-verify: broken form MUST fail `blood check` or `blood test`
      (RUN-kind may fail output instead);
   f. write `hint.txt` (1-3 sentences, a nudge not the answer);
      write `expected.txt` for RUN-kind = exact `blood run` stdout.
3. Every exercise has ≥1 inline `test` (blood test exiting 2 on no tests is a
   failure). Tests assert the learner's actual completed behavior — semantic
   breaks must live in tested code. Tests are deterministic (no seeds, no
   sleeps, no timing races; MemFs instead of host Fs).
4. `pub fn main` exists in every exercise (may print a flavor line); semantic
   lessons are tested, main is usually simple.
5. Numbering: dirs `NNN_lower_snake` (001–050, 999). Never renumber once
   merged. Name must be a valid package name (letters/digits/_/-, dot-parts
   start with a letter; the number prefix is stripped for the package name).
6. Style: `blood guide style` + `naming`; `//` and `///` only (no `/* */`);
   story header ≤ ~12 lines; teach exactly one thing (quizzes excepted);
   the compiler diagnostic should be the star when possible.
7. Never modify shared files (README, src/, PLAN.md, patches/, AGENTS.md) from
   exercise batches — only your exercise dirs + answers/.
8. Language/doc references for authors: `blood guide <topic>` (topics: overview
   language ownership effects bytes packages concurrency testing style naming
   traps), `docs guide sources` at blood-docs `docs/guide/*.md` +
   `docs/guide/examples_tests.blood`, `blood-in-30-minutes.md` in this repo,
   stdlib source at blood-docs `std/`.

## 7. Phases, work breakdown, and live status

### Phase 0 — Scaffold & the Heart (orchestrator; sequential)
- [x] 0.1 Remove old blood code (main.blood, foobar/, package.blood, package.lock); keep blood-in-30-minutes.md
- [x] 0.2 Root scaffold: package.blood (name bloodlings, entry bloodlings.main, toolchain pin), .gitignore, .gitattributes
- [x] 0.3 The Heart runner (src/main.blood, src/vessels.blood, src/flow.blood, src/report.blood) + its own tests (11/11 green)
- [x] 0.4 Exercise 001_first_pulse written by orchestrator as the golden exemplar (healed→broken→patch→hint→expected); 999_the_end written (born whole, no patch)
- [x] 0.5 docs/story-bible.md (characters, tone, terminology, chapter arcs) and docs/exercise-conventions.md (§ 6 expanded)
- [x] 0.6 patches/ scripts (plasmin.sh, macrophage.sh), patches/README.md
- [x] 0.7 README.md + AGENTS.md rewrite
- [x] 0.8 End-to-end smoke: `blood run` on the exemplar (fail → heal → pass → advance → finale), all flags tested, plasmin.sh green

### Phase 1 — Exercise batches (subagents; two waves of four)
Each batch: author exercises per § 5 table + § 6 conventions; verify each
healed (check+test[+run]) and broken (fails); report per-exercise receipts
(diagnostic learner sees, test names, any language surprises). Batches touch
only their exercise dirs + answers/.

Wave 1 (parallel subagents):
- [x] A: 002–007 (Ch1 remainder incl. flow_quiz) — COMPLETE, spot-checked (002, 005): healed green, broken red (005 = check-pass + test-trap as designed)
- [x] B: 008–014 (Ch2 part 1) — COMPLETE, spot-checked (008, 013): healed green in isolation, broken red, tone on-bible
- [x] C: 015–020 (Ch2 part 2 incl. marrow_quiz) — COMPLETE, spot-checked (017, 020): healed green, broken red; 017 accepted at 92 lines (lesson spans all five iteration forms; repair is single-concept)
- [x] D: 021–027 (Ch3 incl. circulation_quiz) — COMPLETE, spot-checked (023, 026, 027): healed green, broken red (Wave 1 fully complete)

Wave-1 language findings for Wave 2 briefs (blood 0.0.25):
- `blood check`/`test` run from a manifest-less dir (e.g. `answers/NNN/src`) silently walk UP
  to the nearest ancestor package — verify healed twins in an isolated temp package copy.
- Bare enum variant names are LEGAL in match-arm patterns; only bare VALUES are refused
  (with tailored `Some(x)` → `.Some(x)` hints). Break values, not arms, for the dot law.
- let-else must diverge: `let_else_falls_through` refusal is clean and teaches well.
- `@derive(Copy)` on structs with `str` fields: avoid; compare fields instead.
- `let mut` refusal code is `old_syntax` (names the fix verbatim). Missing-else has no
  dedicated code: `type_mismatch: expected str, found ()` at the if-expression — acceptable.
- `untyped_literal` fires ONLY in genuinely open slots (ambiguous method receiver like
  `255.to_u8()`, unannotated list literals, unpinned interpolation) — inference pins literals
  from return types, sibling operands, and generic params. Author literal clots in open slots.
- `blood` may not be on subagent PATH — it lives at `~/.blood/bin/blood` (`export PATH="$HOME/.blood/bin:$PATH"`).
- `push_char` takes refined `std.text.Char` — literals need `std.text.Char(100u32)`; `.chars()` values feed it directly. `dbg(x)` MOVES its argument. `assert o is .Some(v)` doesn't bind `v` after. `Fs.make_dir_all` required before MemFs nested writes (bare write → IoError). A `catch` over `parse_u64` must arm both Malformed and Overflow. `"$a$b"` adjacent simple interpolations work; field paths (`"$cargo.organ"`) interpolate the whole cell + literal suffix = compile-ok wrong text (used by 041). `encode` emits compact JSON in declaration order.
- errdefer actions may NOT fail on 0.0.25: route cleanup through a non-failing helper with
  `needs { std.sys.Fs }` returning bool via try/catch (raw `errdefer Fs.remove` refused;
  `catch { ... => () }` risks EmptyCatchSwallow lint). MemFs refuses `write_all` on `Read`-mode
  fds = free deterministic failure exit. `main` may `provide { std.sys.MemFs }` for
  deterministic flavor mains. Dropped linear fd IS caught: `linear_not_consumed` (no fallback needed).
- Call-site missing `mut`/`move` = `convention_mismatch` (hints correct in isolation); param-side
  missing `mut` = leading `cannot_mutate_immutable_borrow`. Quiz hint.txt should tell learners
  to trust the FIRST refusal. `use_after_move`'s hint prescribes `.clone()`.
- `Channel<u64>` works in plain tests with NO PoolTasks provide (unbounded, `try_recv` via
  match; `?` on `recv()` creates an unconsumed-linear exit path — teach "every exit path pays").
- `"$x"` interpolates simple names only; complex exprs need `"${x.len()}"`. `let (a, b) = pair`
  destructuring works; `view str` compares/interpolates fine.
- Catch arms MUST use type-named patterns (`Clot.Blocks { at }`, never `.Blocks` — the latter
  is `unsupported_pattern`); this deviates from the effects guide's enum flavor; vessel 031
  teaches it explicitly. Missing catch-arm = `non_exhaustive_match` (message teaches `_ => ?`).
- Missing `provide` in a test = `service_wiring` attached to the test def (not `missing_provider`).
- Missing `fails` row causes secondary `type_mismatch` "drop the `?`" refusals downstream; they
  self-heal when the row returns. AUTHORING: copy healed → answers/ SEQUENTIALLY before breaking
  (a parallel cp+edit race once shipped broken code to answers — caught by twin verification).
- `loop_arity_mismatch` is a LOAD-stage rejection (fires before check-stage clots, so quizzes self-order); `continue(next, acc)`-style state passing needs every loop value.
- `Map.new()` constructs (no `Map.empty`); unicode escapes braced `\u{00e9}`; sole-field payloads accept BOTH `.Strong(72)` and `.Strong { bpm: 72 }` in patterns and values.
- Assert failures print `got != want`; test refusal exits 2, failed assert exits 1. Don't pipe `blood check`/`test` into `head`/`grep` when you need the real exit code (pipe masks it).

Wave 2 (parallel subagents):
- [x] E: 028–033 (Ch4 part 1) — COMPLETE, spot-checked (030, 031): healed green, broken red (030 = check-pass + test-red as designed)
- [x] F: 034–037 (Ch4 part 2 incl. pressure_quiz) — COMPLETE, spot-checked (035, 036, 037): healed green; broken red (036 check-0/test-1 semantic, 037 layered static+semantic clots)
- [x] G: 038–045 (Ch5, The Organs) — COMPLETE, spot-checked (038, 041 incl. exact expected.txt match, 043): healed green, broken red (mixed trap/static/semantic breaks as designed)
- [ ] H: 046–050 + 999 (Ch6 + capstone + the_end) — session ses_d4278ff84ffegxvNe5hMwA9WRN (IN FLIGHT; 999 verify-only, already written in Phase 0)

### Phase 2 — Integration (orchestrator)
- [ ] 2.1 `macrophage.sh all` — generate patches for every exercise
- [ ] 2.2 `plasmin.sh` — heal everything from patches and verify all 51 through the Heart (`--healed`)
- [ ] 2.3 Fix any drift (patch paths, hints, expected outputs, flaky tests)
- [ ] 2.4 `--random`, `--only`, `--start`, `--reset`, `--list`, `--logo`, NO_COLOR pass
- [ ] 2.5 Root package `blood check` + `blood test` green; heart runner tests green

### Phase 3 — Polish & handoff (orchestrator)
- [ ] 3.1 Fresh end-to-end "learner run": reset .pulse, walk all exercises via healed patches copy, confirm story beats and celebration
- [ ] 3.2 README/AGENTS final pass; PLAN.md status finalized
- [ ] 3.3 Report to user with how-to-run summary

### Status log (append entries as work completes)
- [2026-12-28] Research done: ziglings cloned & studied (elrond runner, eowyn/gollum/frodo, patches), blood guides + docs studied, architecture validated (see § 2), curriculum drafted (§ 5), PLAN.md written. AWAITING USER APPROVAL.
- [2026-12-28] APPROVED: 50 + finale scale; keep blood-in-30-minutes.md; remove old code; ziglings-style tiny difficulty. Phase 0 started.
- [2026-12-28] PHASE 0 COMPLETE. Heart runner green (check + 11/11 tests) and exercised live: fail/hint/edit UX, pulse advance, finale, --only/--list/--random/--reset/--logo/--no-color/NO_COLOR, --healed walk via plasmin.sh. Exemplar 001 + finale 999 in place; patch generated for 001 (999 born whole). Docs (story bible, conventions), README, AGENTS.md, patch enzymes done. Curricular note: 001's lesson is `provide { std.sys.Host }` wiring (removing `pub` from main is NOT detectable by check/test/run on 0.0.25 — verified; `pub` is instead taught in 002 whole_names). Sibling namespaces must not be used: all runner files merge into `namespace bloodlings` (verified; entry resolution needs `bloodlings.main`). Phase 1 Wave 1 (batches A–D, vessels 002–027) launching.

## 8. Risks & mitigations
- **Pre-alpha language gaps** discovered mid-batch → subagents report; orchestrator swaps the lesson to a working aspect (§ 5 break column is "suggested", not binding, when Blood 0.0.25 refuses).
- **Parallel blood store contention** → two waves; batches are told to retry a refused command once after a pause.
- **Compaction context loss** → this file is the anchor; subagent briefs are self-contained; temp checkouts re-clonable (§ 2).
- **Learner confusion re: unrun mains** → tests (not output) are the contract for TEST-kind; the Heart prints raw blood output faithfully.
- **Version drift** → every manifest pins `toolchain: "0.0.25"`; README states requirement.
