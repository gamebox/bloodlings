# No Peeking! :-)

Welcome to the bloodlings/patches directory. This is how Bloodlings is tested,
and it holds every answer.

## The patches

`patches/*.patch` are unified diffs that heal each broken vessel
(`exercises/NNN_name/src/main.blood`) back to its working form. That means
the complete solutions live here in plain sight. No peeking until you've
finished your own circulation!

## Plasmin

A shell script named `plasmin.sh` dwells here. She dissolves every clot by
applying the patches to fresh copies of the vessels, conveys them to
`patches/healed/` (which is NOT committed to the repo), and then asks the
Heart to verify the whole healed Body:

```sh
$ ./patches/plasmin.sh
```

(Invoke her from the project root, or she will politely refuse.)

This is the CI gate: every patch must heal its vessel into something that
passes `blood check` and `blood test` (and `blood run`, where a vessel has an
`expected.txt`).

## Macrophage

Another shell script named `macrophage.sh` salvages and recycles: it
regenerates patches from the broken exercises and the healed answers:

```sh
$ ./patches/macrophage.sh 12     # one vessel
$ ./patches/macrophage.sh all    # everything
```

The answers under `answers/` are the working copies used to build patches;
they are not committed either. With apologies to (and inspiration from)
[Ziglings](https://codeberg.org/ziglings/exercises), whose Éowyn and Gollum
taught these enzymes everything they know.
