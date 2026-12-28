This is **Bloodlings** — a Ziglings-style course for the Blood language,
built as one Blood package (the Heart, `src/`) plus one nested Blood package
per vessel (exercise) under `exercises/`.

Language quick facts that matter here: `//` comments only (no `/* */`),
no `let mut` (`let` is mutable until borrowed), `.len()` is a method,
enum values need the leading dot (`.Some(x)`), untyped literals must get a
type from context (`3u64`), and every raising call needs `?`.

Workflow and laws:

- `blood guide <topic>` for the language (`list` shows all topics);
  `blood guide std` for typed stdlib signatures. `blood check` and
  `blood test` auto-sync disk; `blood --json check` is scriptable.
- The Heart (the runner) is invoked as `blood run` from the repo root; its
  source is `src/main.blood` + `src/vessels.blood` + `src/flow.blood` +
  `src/report.blood`, all in `namespace bloodlings`. Its own tests live in
  `src/heart_tests.blood`.
- Vessels (exercises) are authored HEALED FIRST, then broken. The binding
  recipe is `docs/exercise-conventions.md`; the tale is
  `docs/story-bible.md`; the golden exemplar is `exercises/001_first_pulse`.
- Never edit `patches/` output by hand: regenerate patches with
  `./patches/macrophage.sh all` (reads `exercises/` + `answers/`), and
  verify the whole course with `./patches/plasmin.sh` (heals every vessel
  into `patches/healed/` and walks it with `blood run -- --healed`).
- After editing the Heart: `blood check && blood test`.
- After adding or editing any vessel: verify healed (green) and broken (red)
  from inside the vessel dir, then run `./patches/macrophage.sh all` and
  `./patches/plasmin.sh`.
- All manifests pin `toolchain: "0.0.25"`. Keep that pin everywhere.
- The plan of record, including the full curriculum and live status, is
  `PLAN.md`. Update it when phases complete.
