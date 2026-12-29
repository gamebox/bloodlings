# Bloodlings

Welcome to Bloodlings!

This project contains a series of tiny broken Blood programs — clotted
vessels of the Great Body. By dissolving the clots and restoring their flow,
you'll learn to read and write [Blood](https://github.com/anomalyco/blood).

```
            _
           / \
          /   \
         /  o  \
        ( o   o )
         \  v  /
          \   /
           \_/
     B L O O D L I N G S
```

The Great Body has fallen into the Great Sleep. You are a bloodling — a
small, sentient drop of blood, pressed from the Marrow only this morning —
and every vessel you heal wakes a little more of it. The Heart still beats,
faintly, and it will walk with you the whole way.

This project is directly inspired by
[Ziglings](https://codeberg.org/ziglings/exercises), which was directly
inspired by [rustlings](https://github.com/rust-lang/rustlings). Indirect
inspiration comes from [Ruby Koans](http://rubykoans.com/) and the Little
LISPer/Little Schemer series of books.

## Intended audience

This will probably be difficult if you have _never_ programmed before. But no
specific programming experience is required, and you are not expected to know
systems programming — just patience and a willingness to read what the
compiler tells you. Each vessel is self-contained and self-explained.

You are encouraged to also keep the language's own references at hand:

* `blood guide list` — the offline reference cards (`blood guide language`,
  `blood guide ownership`, `blood guide effects`, ...)
* [blood-in-30-minutes.md](blood-in-30-minutes.md) — a tour of the whole
  language in about half an hour
* [The Blood repository](https://github.com/anomalyco/blood)

## Getting started

Step 1: Install Blood `0.0.25` and check the version:

```
blood --version
blood 0.0.25 (...)
```

(If `blood toolchain` speaks of other versions, every vessel's manifest pins
`0.0.25` — Bloodlings expects exactly that one.)

Step 2: Run the Heart from this directory:

```
blood run
```

The Heart checks the next unhealed vessel, shows you exactly what the
compiler or the tests say, whispers a hint, and waits for you to edit:

```
Checking exercises/001_first_pulse ...
[check] rejected service_wiring: this call needs `std.sys.Stdio`, ...
  hint: ... or at `main` or `test` provide a layer ...

Bloodlings hint: The compiler says the call "needs std.sys.Stdio" ...

Edit exercises/001_first_pulse/src/main.blood and run 'blood run' again.
```

Step 3: Follow the Heart. Open the file it names, read the story and the
lesson in the comments, fix the clot, and run `blood run` again. When a
vessel runs clear, the Heart asks you to proceed and names the next file to
open. Fifty-three vessels and the Waking wait for you.

### Every spell the Heart knows

```
blood run                    check the next closed vessel, one clot at a time
blood run -- --only N        check vessel N only
blood run -- --start N       begin at vessel N
blood run -- --random        a vessel of the Heart's choosing
blood run -- --list          every vessel, numbered and named
blood run -- --reset         forget all progress (start over)
blood run -- --logo          just the sigil
blood run -- --no-color      no ANSI paint, whatever the terminal says
```

Progress lives in a `.pulse` file at the root; delete it (or `--reset`) to
begin the circulation again. `NO_COLOR` is honored.

## How it works

* Every vessel is its own little Blood package under `exercises/`. Nothing
  you break in one can stop the Heart or the others.
* A healed vessel must pass `blood check` and `blood test` (and, for vessels
  with an `expected.txt`, print exactly the expected output under
  `blood run`).
* The Heart is itself written in Blood (`src/`) — it runs the `blood` tool
  for each vessel and paces your progress the way Ziglings' Elrond does for
  Zig.

## No peeking!

The patches in `patches/` heal every vessel back to working form — which
means the answers are all there in plain sight. Do yourself a favor and
finish your own circulation first. (For maintainers: `patches/README.md`
explains the enzymes — `plasmin.sh` and `macrophage.sh`.)

## Contributing a vessel

Read `docs/exercise-conventions.md` (the binding recipe) and
`docs/story-bible.md` (the tale), then follow the exemplar
`exercises/001_first_pulse`. Verification from the root:

```
./patches/plasmin.sh        # heals everything and walks the whole Body
blood check && blood test   # the Heart's own health
```

## Credits

Bloodlings was made for the Blood language, patterned faithfully on
[Ziglings](https://codeberg.org/ziglings/exercises) — same small broken
programs, same friendly compiler, same ending you have to earn. The blood is
ours; the idea's debt is theirs.
