# Authoring a Bloodlings vessel (exercise)

This is the binding recipe for every exercise. Follow it exactly; the Heart,
the patches, and the whole learner experience depend on the shape staying
uniform. The golden exemplar is `exercises/001_first_pulse` (broken) with its
healed twin `answers/001_first_pulse` — read both before writing anything.

References you will keep open while you work:
- `docs/story-bible.md` — characters, tone, metaphor map, chapter arcs
- `PLAN.md` section 5 — the curriculum table (your assigned vessels' lessons)
- `blood-in-30-minutes.md` — a full tour of the language (repo root)
- `blood guide <topic>` in the shell — the authoritative cards
  (`language`, `ownership`, `effects`, `std`, `testing`, `concurrency`, `traps`)
- `exercises/001_first_pulse/` — the exemplar

## 1. Layout of one vessel

```
exercises/NNN_name/            NNN = three digits (001..052; 999 is reserved)
  package.blood                exactly the template in § 2
  src/main.blood               the broken exercise: story, teaching, code, tests
  hint.txt                     1–3 sentences, a nudge never the answer
  expected.txt                 ONLY for run-kind vessels: exact `blood run` stdout
answers/NNN_name/
  src/main.blood               the healed twin (broken + the fix)
```

Package names: strip the number prefix (`018_pumping_loop` → `pumping_loop`).
Names are `lower_snake` and must start with a letter.

## 2. package.blood template (verbatim, only `name` changes)

```
Package {
    name: "<name>"
    entry: "<name>.main"
    toolchain: "0.0.25"
}
```

## 3. src/main.blood shape

- Starts with `namespace <name>` — one namespace, matching the package name.
- Then `//` comment blocks, in this order:
  1. **Story** (2–6 lines, per the story bible),
  2. **Teaching**: the concept, shown with small code samples in comments
     (this is where the learner learns; think Ziglings' comment-first style),
  3. **Task**: what single thing is wrong or missing, phrased as a hint at
     the repair ("Restore...", "Give...", "Un-block...").
- Then the code. Exactly one focused break for normal vessels; quizzes carry
  three or four. Mark extraction points with a bare `// ???` comment where
  code was removed, like the exemplar does with its comments.
- Then at least one `test "..."` block, lowercase descriptive names
  ("a line without its newline still counts its word"). Tests are the spec:
  they must exercise the learner's completed behavior (see § 5).
- Every file compiles under `blood check` when healed, and every test passes
  under `blood test` when healed. `pub fn main` exists in every vessel (a
  small flavor program is fine; the real spec lives in the tests unless the
  vessel is run-kind).
- One lesson per vessel. If you need two ideas, you have two vessels.

### Line-level rules
- `//` and `///` comments only — there are no `/* */` comments in Blood.
- No `let mut` — plain `let` is mutable until borrowed.
- No semicolons after tail expressions; blocks end in a value.
- `.len()` is a method. Enum values use the leading dot: `.Some(x)`,
  never bare `Some(x)`.
- Untyped literals need a type from context: annotate (`let n: u64 = 3`)
  or suffix (`3u64`), or `check` refuses with `untyped_literal`.
- Every raising call needs `?` (or a `try`/`catch`, or `??` a default) —
  the compiler walks you through it; let it.
- If `blood check` refuses and the language disagrees with the guides, TRUST
  THE COMPILER for 0.0.25 and adapt the lesson (note it in your report).
- `blood guide style` and `blood guide naming` are the law for idioms.

## 4. The two kinds of vessel

- **TEST-kind** (the default): `blood check` + `blood test` must pass when
  healed. The break must fail at least one of them (a refused check, or a
  red test).
- **RUN-kind**: additionally has `expected.txt`, and healing must make
  `blood run` print exactly that (trailing whitespace is trimmed per line by
  the Heart). Use it only where stdout IS the lesson (like 001 and 999).

Every vessel, of either kind, MUST contain at least one test block:
`blood test` exits 2 on a package with no tests, which would look like a clot.

## 5. Authoring workflow (do it in this exact order)

1. Write the HEALED vessel first at `exercises/NNN_name/src/main.blood`
   (story + teaching + task comments + fully working code + tests).
2. Verify, from inside the vessel dir:

   ```sh
   cd exercises/NNN_name && blood check && blood test
   # run-kind only: blood run must print expected.txt exactly
   ```

3. Copy the healed source to `answers/NNN_name/src/main.blood`.
4. Now break it: remove or obfuscate the learner's part (one focused clot),
   marking removed spots with `// ???` where that helps the learner aim.
5. Verify the broken form FAILS: `blood check` or `blood test` (or the run
   output for run-kind) must be non-zero. Copy the refusing diagnostic into
   your notes — it is the learner's steering wheel, and it should name the
   lesson (the exemplar's `service_wiring` refusal is the model).
6. Write `hint.txt` (and `expected.txt` if run-kind) in the exercise dir.
7. Final sanity pass: healed → green; broken → red. Only then report.

Never commit anything to `patches/` — the orchestrator generates patches with
`patches/macrophage.sh` once all vessels are in. Never edit shared files:
`src/`, `patches/`, `README.md`, `PLAN.md`, `AGENTS.md`, other vessels.

## 6. Testing rules for vessels

- Tests must be deterministic: no seeds, no sleeps, no wall-clock, no real
  filesystem, no network. Use test layers: `provide { std.sys.MemFs }`,
  `std.sys.Clock.Fixed`, `std.sys.Stdio.Capture`, and friends.
- Tests omit `fails` rows — `?` just works inside a test.
- Prefer several small tests over one big one, mirroring the stdlib's own
  test files (see `apps/bwc/bwc_tests.blood` for the house style).
- A semantic break (wrong value, right shape) must live in code the tests
  call, or the break will not be visible. A static break can live anywhere.

## 7. Difficulty calibration

Ziglings-tiny: a healed vessel is ~30–60 lines including comments; the
learner repairs one thing (quizzes: three or four). The compiler diagnostic
or an assert diff (`0 != 1`) should be the star of the experience wherever
possible. If your lesson needs more than one new concept to repair, cut the
lesson down.
