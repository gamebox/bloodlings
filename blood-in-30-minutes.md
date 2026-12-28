# Blood in 30 minutes

A single-file tour of the Blood language for working engineers. Sections 1–14 are the timed path: follow them at a keyboard with a fresh install and you'll be productive in about half an hour. The appendices are reference material you'll come back to.

Everything here is distilled from the built-in guides. When this document and `blood guide <topic>` disagree, the guide wins — run `blood guide list` to see them all.

| Section | Minutes |
|---|---|
| 1. Setup and the tool of the trade | 0–2 |
| 2. Read a real `main` | 2–4 |
| 3. The language core | 4–9 |
| 4. Ownership: read, `mut`, `move` | 9–13 |
| 5. Effects: `needs`, `fails`, `provide` | 13–18 |
| 6. The stdlib you'll use daily | 18–21 |
| 7. Bytes, when it's not `str` | 21–22 |
| 8. Testing and verification | 22–24 |
| 9. Concurrency and parallelism | 24–25 |
| 10. Performance and budgets | 25–26 |
| 11. FFI, C ABI, and WebAssembly | 26–27 |
| 12. Native UI and terminal UI | 27–28 |
| 13. Style and naming | 28–29 |
| 14. Traps and what's missing | 29–30 |
| A–D. Appendices (cheat sheet, guide map, ecosystem, upgrading) | reference |

## What is Blood?

Blood is a compiled language (LLVM; native builds use Clang 16+) for programs that talk to the real world — files, sockets, windows, other processes. Its defining choices:

- **Effects live in signatures.** Every function declares the services it needs (`needs { S }`) and the errors it can raise (`fails { E }`). No ambient I/O, no service locator, no unchecked exception channel.
- **Ownership without lifetime syntax.** One writer or many readers; the checker works out where each view came from. Linear types make resource handles impossible to leak.
- **No imports.** Names are fully qualified with dots: `std.sys.Fs.read_text(path)`. The prelude (`Vec`, `Map`, `Set`, `Option`, `Result`, `Eq`) is bare.
- **One tool.** The `blood` CLI handles packages, checking, testing, benchmarking, profiling, linting, automated rewrites, UI apps, FFI, and cross-builds (macOS, Linux, Windows, iOS, Android, wasm32).
- **Batteries included.** First-party packages cover HTTP, SQLite, regex, CSV/TOML/JSON, native GUI and terminal UI, and much more (appendix C).
- **It's pre-alpha.** No backward compatibility before 1.0. Pin your compiler (`toolchain: "X.Y.Z"` in the manifest) and read appendix D when upgrading.

### The five laws

If you remember nothing else, remember these:

1. **Ownership** — params borrow; write or take at call sites: `f(mut x)`, `f(move x)`. `let` is mutable by default (no `let mut`).
2. **Length** — `.len()`, never `.len`.
3. **Failures** — `fn f() -> T needs { S } fails { E }`; propagate with `?`, default with `??`, handle with `try { f()? } catch { E { .. } => .. }`. Tests omit `fails`.
4. **Effects** — `provide { std.sys.Host } { .. }` wires services at the root (`std.os.Libc` is provided separately).
5. **Syntax** — `@derive(Copy)`, `continue(..)`, `pub`/`priv`, `.` not `::`, `if x is .Some(v)`, `"$x ${e}"`, tail returns.

---

## 1. Setup and the tool of the trade (minutes 0–2)

Create a package and look around:

```sh
blood new demo && cd demo
```

You get a manifest (`package.blood`) and a first source file (`src/app.blood` in namespace `app`). `--lib` makes a library, `--workspace` a multi-package tree. Only `name` is required in the manifest — up to 128 ASCII letters, digits, `_`, `-`, `.`, each dot-part starting with a letter or `_`.

Every **public `fn main()`** in your package is a runnable program: `blood run app.tools.main`. The manifest's `entry` names the default. Programs live anywhere; there's no special file name.

The `blood` verbs, grouped by when you use them:

| When | Verbs |
|---|---|
| While coding | `check` (types/effects), `test`, `lint`, `show SYM --sig --callers --expanded`, `map` (tree/deps/hotspots/sigs) |
| Build & run | `build`, `run`, `bench`, `profile` |
| Packages | `new`, `pkg`, `load`, `cache`, `update`, `toolchain`, `rewrite` |
| Infra | `guide`, `lsp`, `daemon` |

The inner loop the guides recommend: bind once with `blood load . bind`, then **iterate with `blood test`** (`--read-only-store` skips disk sync), check with `blood check`, and `blood lint` at the end. A full native build is `blood check && blood test && blood build app.main -o ./demo`.

Useful to know on day one:

- Outside a `package.blood`/`workspace.blood` tree, `check`/`test`/`build` exit 2. Everything happens inside a package.
- `blood --json check` prints `{ ok, diagnostics }` — scriptable.
- `blood toolchain use X.Y.Z` pins the compiler in your manifest; `blood toolchain list` shows what's installed. `BLOOD_TOOLCHAIN=X.Y.Z` overrides, `=local` ignores the pin.
- There's an LSP: `blood lsp`.

> ▸ **Try it:** `blood new demo && cd demo && blood check && blood test`

---

## 2. Read a real `main` (minutes 2–4)

This is the canonical CLI program from the guides — one screen of code that shows most of the language's shape:

```blood
pub fn main() fails { std.sys.IoError, std.Malformed } {
    provide { std.sys.Host } {
        let a = std.os.args()
        let s = if a.len() > 0 { std.sys.Fs.read_text(a[0])? }
                else { std.sys.Stdio.read_all_bytes(std.u64.MAX)?.to_str()? }
        std.sys.Stdio.write_out(s)?
    }
}
```

Line by line:

- `pub fn main() fails { ... }` — the failures this process might not catch. A failure that escapes `main` prints `blood failure: <error>` and exits **1**.
- `provide { std.sys.Host } { ... }` — the root wires the host platform's services (filesystem, stdio, clock, env…), lazily. What a root provides itself, it leaves out of its own `needs`.
- `let a = std.os.args()` — `let` is mutable; `std.os.args()` returns `Vec<str>`.
- `let s = if ... else ...` — `if` is an expression; no semicolons anywhere.
- `?` — propagate a failure up; here it reaches `main`'s `fails` row.
- `main` may return `()` or a `u8` exit status. Traps — the untyped runtime channel (overflow, bounds, contracts) — exit **101** and skip deferred cleanup.

---

## 3. The language core (minutes 4–9)

A whole little program, covering structs, enums, `match`, `fail`, and tests:

```blood
namespace app

@derive(Copy)
pub struct Point { x: i64, y: i64 }

@derive(Copy)
pub enum Shape { Dot, Line { a: Point, b: Point } }

pub fn area(s: Shape) -> i64 {
    match s {
        Shape.Line { a, b } => (b.x - a.x) * (b.y - a.y),
        Shape.Dot => 0,
    }
}

pub fn checked(n: i64) -> i64 fails { std.Malformed } {
    if n < 0 { fail std.Malformed { at: 0 } }
    n                       // tail return
}

test "shapes" {
    let p = Point { x: 1, y: 2 }
    let s = Shape.Line { a: p, b: Point { x: 5, y: 6 } }
    let total = area(s)
    total = total + checked(2)?      // `let` rebinds; `?` works in tests
    assert total == 18
    assert area(Shape.Dot) == 0
}
```

### Namespaces, paths, visibility

- `namespace shop.cart` runs to the next `namespace` or end of file. Each `.blood` file belongs to one package.
- No imports: `p.thing` always; prelude names (`Vec`, `Option`, `Result`, `Map`, `Eq`) bare.
- Comments are `//` and `///` only — **no `/* */`**.
- `pub` exports; `priv` is for the file (and, by bare name, other files of the same namespace/package; a `priv fn T.f` stays in its file). Unmarked items are public *for now* — mark everything explicitly.

### Structs and enums

- Fields may have defaults: `struct Line { sku: str, qty: u64 = 1 }`. Update syntax `Row { n: 6, ..old }` takes the rest from `old` (moving non-`Copy` fields); `Row { next, n: 0 }` shorthands a local. Recursive structs go through `Vec`/`Box`; enums can recurse.
- Enum payloads: positional `.Pt(3, 4)`; a sole named field sits at position 0 (`.Some(x)`, `.Ok(v)`); multi-field uses braces (`.Note { tag: "ok" }`); units are `.None`, `.Empty`. Leading dot where the type is known; never bare `Some(x)`/`Ok(x)` — write `.Some(x)` or `Option.Some(x)`.

### `let`, copies, moves

`let` is mutable by default. Params are read borrows unless marked `mut`/`move`, and you repeat that at call sites. `@derive(Copy)` types copy; `linear` types must be consumed exactly once; everything else is affine — move it or `.clone()` it.

### Pattern matching

```blood
if x is .Some(v) { use(v) }
if k is .A | .B { .. }
let .Some(v) = x else { return }
match x { .Some(v) if v > 0 => v, .Some(_) => 0, .None => 0 }
match (a, b) { (.Some(x), .Some(y)) => x + y, _ => 0 }   // tuples: match only
match move owned { .. }                                   // hand over ownership
```

`match` is exhaustive; `Row { a, .. }` skips the rest; guards only read; no range/slice patterns. `is` binds tighter than `??`.

### Loops

```blood
for i in 0..n { }        // or 1..=n
for x in xs { }          // borrow
for x in mut xs { }      // edit in place
for x in move xs { }     // consume the Vec
loop (i: u64 = 0, acc: u64 = 0) {
    if i > n { break acc }
    continue(i + 1, acc + i)    // passes all loop state
}
```

`for` walks ranges, arrays, slices, `Vec`s and `std.Iter`s, and may take `else`. `if`/`match` are expressions; `break val` is the loop's value. Stateful loops must end every path in `continue(..)`/`break`. A `loop` needs a `break`/`return` (or write `while true { .. }`).

### Text and numbers

- Interpolation: `"$name"`, or `"${user.name}"` for anything longer — `"$user.name"` interpolates `user` then appends literal `.name`. Types need `Show`; a derived one prints `Status.Open`, not `Open`. `$$` is a dollar; `r#"..."#` is raw. Append with `s.push(t)` — there is no `+`.
- Integers `u8..u64`, `i8..i64`; floats `f32`, `f64`. Untyped literals need context: `let x: u64 = 5` or `5u64` (else `untyped_literal`).
- **No `as`.** Convert with `x.to_u64()`, `.to_u8()`, …. Integer conversions wrap rather than trap — clamp first: `std.num.clamp(n, 0, 255).to_u8()`. Floats stop at the type's limits; NaN gives 0.
- Arithmetic traps on overflow by default; `@overflow(wrap)` opts a function into wrapping (though `/ 0` and signed `MIN / -1` always trap).
- Refined types: `type Percent = u64 where self <= 100` traps on violation; `Percent.check(n)` returns an `Option`.

### Closures, generics, traits

- Closures go straight into calls: `xs.filter { x => x.ok }`, sorted with `{ (a: T, b: T) -> Ordering => b.n.cmp(a.n) }`, zero-arg `retry() { refresh() }`. Types: `A -> B` (right-assoc), `(A, B) -> R`, `(mut T) -> R`. Captures are declared with `from { .. }`. Stored function types (`fn(T) -> R`) can't capture.
- Generics infer from arguments: `fn twice<T>(x: T, f: T -> T from { f }) -> T { f(f(x)) }`. Plain `<T>` requires `Discard`; `?Discard` accepts linear values; struct/enum headers have no implicit `Discard`.
- `@derive(...)` writes impls: `Copy`, `Eq`, `Show`, `Ord`, `std.Json`, …. `==`/`!=` dispatch via `std.Eq`, ordering via `std.Ord` (those are the only operator traits). `.clone()` is built in — never derive or impl `std.Clone`, `std.Copy`, or `Discard`.
- No `dyn`, associated types, or generic trait methods. Use an `enum`, `<T: Trait>`, or a `service` with one `layer` per case (§5).
- Call labels fill one struct parameter: `list("ab", offset: 5)` is `list("ab", .{ offset: 5 })`. A label never names a parameter.

> ▸ **Try it:** paste the program above into `src/app.blood` and run `blood test -k shapes`.

---

## 4. Ownership: read, `mut`, `move` (minutes 9–13)

The model: **one writer or many readers**, with no lifetime syntax. A *place* is a local or a path into one (`rows[i].n`); the checker tracks where each view came from (its *origins*). There's no hidden reference counting and no copy-on-write; a value is freed after its **last use**, not at the end of its block.

Access is stated at call sites:

| Param | Meaning |
|---|---|
| `x: T` | read borrow |
| `mut x: T` | exclusive borrow; may write |
| `move x: T` | takes ownership |

The rules that bite most often, with their diagnostics:

- `move s` is gone until reassigned (`use_after_move`). A field can move out alone; refill it before using the whole struct.
- A live view blocks writes to its place; sibling fields stay writable (`live_view`).
- `rows[i].n = ..` writes in place; `let r = rows[i]` takes a view. Copy out of an element, never move (`move_from_index`).
- A `mut` place is empty between statements and full again at exit (`mut_place_empty`).
- Returned views carry their sources' origins; locals can't escape (`view_escapes`). A slice of an arena is confined to its `provide { std.mem.Arena }` block (`region_escape_return`).
- Aliasing rules at calls: `cannot_mutate_immutable_borrow`, `moved_read_param`, `call_aliases`, `aliased_call_arguments`.

Slices (`s[a..b]`, `xs[..2]`, `xs[1..]`) are views, even as `str`. You can return a slice of a borrowed parameter; to keep an owned copy, write `s[a..b].clone()`.

### The clone ladder

When you need data you're only looking at, climb in order:

1. **Borrow** — `view`, `get_view`, `get_view_str`, `view_of`/`view_of_mut`.
2. **Move** into a single-consumer sink (`Vec.push`, `Map.insert` store by `move`).
3. **Copy** — `.to_owned()`/`.to_vec()` own what a view shows; `.clone()` duplicates an owner.

The naming system tells you what a call does: `as_*` borrows, `to_*` copies, `into_*` consumes, `from_*` constructs.

### Buffers

A 64-bit `Vec<T>`/`str` is a 24-byte `{ ptr, len, cap }`; `str` stores up to 23 bytes inline; `Box<T>` is 8 bytes. `v[i]`, `v[i].field`, `for x in v`, `Map.get_view` view until last use; `Map.get`/`Vec.get` clone. Static and borrowed text is never freed in place.

### Linear types

`linear` values release exactly once (`linear_not_consumed`): `std.os.Fd`, `DirFd`, `Task<T, E>`, `kv.KvDb`, `Shared<T>`. Swap instead of moving: `std.mem.take(mut x)`, `std.mem.replace(mut x, move v)`, `Vec.replace`/`Vec.take`. `Option<linear T>`: `if x is .Some(v)` borrows unless you match `move x`; `Vec.new_linear<T>()`/`push_linear`/`pop_linear`/`drain_with` handle linear elements.

---

## 5. Effects: `needs`, `fails`, `provide` (minutes 13–18)

Two effect tracks ride in the signature, after the return type:

```blood
fn f(x: T) -> U needs { S } fails { E }
```

- **`needs { S }`** — the services the body uses: clock, filesystem, stdio, randomness. Type-checked dependency injection: a function can't reach a service it hasn't declared. `needs` names interfaces only — services and bundles; naming a layer, value, or fn is `effect_kind_mismatch`.
- **`fails { E }`** — the error values the body can raise: structs/enums satisfying `Discard` (`invalid_error_type` otherwise). A `fail` the row doesn't name is `unhandled_failure`.

Both propagate upward: handle the effect or re-declare it. Tests infer their `fails` set automatically. The dividing line to hold onto: **`needs` names interfaces; `provide` names implementations.**

### Services and layers

A `service` is an open interface — any package can implement it with a `layer`. Libraries ask with `needs { S }` and stay pure; applications and tests pick implementations at the root.

- A **plain layer** implements one or more services; single-service layers are bare in a wiring list (`std.sys.Clock.Fixed`), and `S = L` disambiguates.
- A **wrapping layer** consumes what it implements — `layer S.Wrap: S needs { S }` — decorator/middleware stacked over a base.
- A **bundle** groups layers: `bundle B = { A, C }`.
- `std.sys.Host` is roots-only and lazy: the host platform's services, built on demand.

Layers run once, at wiring time: they capture state by `view` or `move` (mutating a `view` capture is `layer_captures_borrow`), may declare `fails`, bind `let` steps, and register one direct, non-generic `defer`/`errdefer` call with no nested arguments. A layer's ops may narrow or omit the operation's declared `fails` — fail less than the interface allows, never more.

### Wiring with `provide`

Only roots (`main`, tests) wire, and a root leaves what it provides out of its own `needs`:

```blood
test "clock" {
    provide { std.sys.Clock.Fixed } { assert std.sys.Clock.now() == 0 }
}
```

- One `provide` sorts dependencies automatically and releases stateful layers **LIFO**.
- Wrapping layers stack left-to-right above the base, wherever the base appears: `provide { S.Live, S.Auth, S.Log }` puts `S.Log` closest to the body — calls pass through `Log`, then `Auth`, then `Live`.
- A `service S default L` default layer must be trivially constructible for `main` (no `fails`, params, `let`, or `defer`); tests always write `provide` themselves.
- Helpers don't wire — they declare `needs` for host services (`service_wiring` if they try otherwise); a layer whose dependencies aren't covered is `missing_provider`.

### Failures, `?`, `??`, try/catch

```blood
@derive(Copy, Show) struct TooBig { n: u64 }

fn checked(n: u64) -> u64 fails { TooBig } {
    if n > 100 { fail TooBig { n } } else { n }
}

fn use(x: u64) -> u64 {
    let a = try { checked(x)? } catch { TooBig { .. } => 100 }
    a + (checked(x) ?? 100)
}

pub fn main() -> u8 needs { std.sys.Stdio } {
    try { let _ = checked(200)?; 0 }
    catch { e => { std.sys.Stdio.eprintln("app: $e"); 1 } }
}
```

- `fail .NotFound`, `fail .Bad { code: 42 }`, `fail .Bad(42)` infer the enum from a unique `fails` variant.
- `?` is one operator with three behaviors:

| Context | `expr?` does |
|---|---|
| fn returns `Result<T, E>` | early-return `.Err(e)`; same `E` required |
| fn has `fails { E }`, a `try` block, or a test | raises `e` (must be a real error type, not `str`) |
| fn returns `Option<T>` | early-returns `.None` (options only) |

- `??` defaults a failure or `.None`; right-associative.
- `try f()` or `try { .. }` without a `catch` converts one error type into a `Result<T, E>` — the bridge between raise-world and Result-world.
- `catch` is a pattern match: name variants (`TooBig { .. }`), destructure (`std.sys.IoError { path, kind } => ..`), join with `|` even across error types. Cover every failure or end with `_ => ?` (re-raise) or `_ => v`. A final `e => ..` binding works for one remaining type (`"$e"` prints via `Show`); for several, only `fail e` is legal — write one arm per type.
- Catch guards must be pure read-only — no assignment, mutation, `move`, `defer`, `fail`, or service calls (`invalid_pattern_guard`). Two lints police swallowing: `SilentCatch` (dropped catch-all), `EmptyCatchSwallow` (arm yielding `()` or `""`).

### `defer` and `errdefer`

```blood
fn write_line(path: str, line: str) -> () needs { std.sys.Fs } fails { std.sys.IoError } {
    let fd: std.os.Fd = std.sys.Fs.open(path, std.sys.OpenHow.Truncate)?
    defer std.sys.Fs.close_quiet(move fd)
    std.sys.Fs.write_all(fd, line)?
}
```

`defer` runs in reverse order on every structured exit — fallthrough, `return`, `?`, `fail`, `break`, `continue`; traps skip it. `errdefer` runs only on failure and cannot itself fail. A trailing `?` (`defer close(move fd)?`) propagates a cleanup error on normal exit — during unwinding, the original failure wins. Handle cleanup errors locally before returning a linear value, or the transfer is cancelled (`linear_not_consumed`). Jumping out of a deferred action (including an early `?` return) is `jump_out_of_defer`.

---

## 6. The stdlib you'll use daily (minutes 18–21)

`std` spans `Vec`, `Map`, `Set`, `Option`, `Result`, `bytes`, `text`, `json`, `num`, `math`, `slice`, `iter`, `hash`, `ord`, `path`, `fs_ops`, `os`, `sys`, `time`, `rand`, `tasks`, `test`, `meta` — plus the `bind`, `cli`, and `ws` packages. The essentials:

### `Vec<T>` and `Map<K, V>` / `Set<T>`

```blood
let xs: Vec<u64> = []                 // literal
xs.push(1)                            // mut: push(move x), pop() fails NotFound
let third = xs.get(2)?                // fails { NotFound }
let maybe: Option<view u64> = xs.get_view(2)   // borrows instead of cloning
m.insert(move k, move v)
let v = m.lookup(k)                   // Option<V>; get_view(k) borrows, get_cloned(k) copies
for k in m.keys_view() { .. }         // also values_view(); m.for_each { k, v => .. }
```

`v[i]` traps on bounds — prefer `v.get(i)?`. `Map` keeps insertion order until `.remove` (`shift_remove` keeps it); `std.OrderedMap` always keeps it. Hostile keys can slow unseeded `Map`/`Set` — use `std.SecureMap<K, V>` for untrusted input.

### `str` and `std.text`

`s.len()`, `.byte(i)`, `.is_empty()`, `.starts_with`, `.ends_with`, `.contains`, `.find` (fails `NotFound`), `.trim()` (owned copy), `.split(sep) -> Vec<str>`, `.lines()`, `.replace(a, b)`, `.push(t)`; `std.text.join(parts, sep)`, `std.text.show(x)`; `.chars()` iterates `u32` code points; `s[a..b]` is a `view str` that traps on `utf8_boundary`.

### Parsing and numbers

`std.num.parse_u64(s)` / `parse_i64` fail `{ std.Malformed, std.Overflow }`; `parse_f64` fails `Malformed`. `std.num.min/max(a, b)`, `clamp(x, lo, hi)`.

### JSON

`@derive(std.Json)` on your types (fields can opt out with `@std.Json(omit_empty)`), then `std.json.encode(t) -> str` and `decode<T>(s)` (fails `std.json.Bad`). For unknown shapes, walk a `Cursor`: `std.json.Cursor.new(bytes).field("items").as_u64()`.

### Files, stdio, processes

Everything below arrives via `provide { std.sys.Host }` (plus `needs { std.sys.Fs }`-style declarations on your functions); all fail `std.sys.IoError`:

- `std.sys.Fs.read_text(path)` (also fails `Malformed` on non-UTF-8), `Fs.read(path) -> Vec<u8>`, `Fs.write(path, bytes)`, `Fs.list(path)`, `Fs.exists`, `Fs.make_dir_all`, `Fs.open(path, std.sys.OpenHow) -> std.os.Fd`, `Fs.close(move fd)`.
- `std.sys.Stdio.read_all_bytes(cap) -> Bytes` (caps input), `Stdio.write_out(bytes)`, `Stdio.eprintln(s)`.
- `std.sys.Env.var(name) -> Option<str>`, `std.sys.Process.run(command)` (fails `Nonzero`), `std.os.args()`.
- `std.os` proper (`print`, `eprint`, `Libc`) is **not** in `Host` — it needs its own `ffi: Ffi {}` and `provide { std.os.Libc }`.

### Borrow, don't clone

The classic beginner mistakes are silent copies. Prefer the view forms:

| Instead of | Write |
|---|---|
| `Map.get` / `Vec.get` / `find` / `filter` | `get_view`, `v[i]`, `find_index`, `retain` |
| `Map.keys/values/entries` | `keys_view()`, `values_view()`, `for_each`, `into_entries()` |
| `Vec.append_cloned(mut v, more)` | `append_move(mut v, move more)` / `append_copy` |
| `Vec.slice(v, a, b)` | `v.view_of()[a..b]` / `v.slice_mut(a, b)` |
| `to_str().clone()` | `to_str()` — it already owns |

> ▸ **Try it:** `blood map --sig std/text.blood` lists real signatures; `blood show std.Map.get_view --sig` shows one.

---

## 7. Bytes, when it's not `str` (minutes 21–22)

The pattern for binary data: take `[u8]` (a view), build in `std.bytes.Bytes`, return `Vec<u8>` (`b.into_vec()`: zero copy). `b"..."` is a fixed `[u8; N]`. Arrays, `str`, `Vec<T>`, and `Bytes` auto-borrow to `[u8]` params — no `.view_of()` needed.

- **UTF-8**: `b.to_str()?` validates and copies; `Bytes.into_str(move b)` validates and *transfers* storage; `std.text.from_utf8_lossy(d)` replaces invalid bytes with U+FFFD; `std.bytes.validate_utf8(d)` checks without allocating.
- **Scan**: `find_byte(d, from, to, b)` / `find(d, from, to, needle)` return absolute positions or `to`. Read lines with `next_line(src, mut at)` — no allocation:

```blood
let at: u64 = 0
while at < src.len() {
    let start = at
    let end = next_line(src, mut at)
    // src[start..end] is one line (LF and one CR stripped)
}
```

- **Reader/Writer**: `std.bytes.Reader.new(src)` (zero alloc, `Copy`) decodes `u8()`, `u16_le()`, `take(n)`, `skip(n)`; `Writer.new()` encodes `push_u8`, `push_u32_be`, `push_bytes`, `push_hex`.
- **Varints**: `bind.Pack` is canonical unsigned varints (`u16`/`u32`/`u64`, rejects `80 00`) and ZigZag for `i8`–`i64` (`-1` is `0x01`). `@derive(bind.Pack)` gives `v.pack(mut out)` and `bind.reader(b)?`-based unpack.
- **Framing**: write a placeholder, payload, then patch the length:

```blood
let at = out.len()
out.push_u32_be(0)          // placeholder
// ... append payload ...
out.put_u32_be(at, length)  // patch in the real length
```

- **Raw I/O**: `Fs.read_into(path, mut data)?` appends a file (`data.clear()` to replace); `Stdio.write_out(bytes)?` writes raw with no newline.

---

## 8. Testing and verification (minutes 22–24)

Tests are built in, infer their `fails` set, and allow `provide` and `?`:

```blood
test "greets" { assert greet("blood") == "hello, blood" }
test "rt" (seed: u64) { provide { std.sys.MemFs } { assert round_trip()? == "hi" } }
```

Put tests in a sibling `foo_tests.blood` (or `*_spec.blood`, `tests.blood`, or inline). Attributes: `@tag("slow")`, `@skip("why")`, `@timeout(ms: 500)`, `@target(os: "macos")`. A `(seed: u64)` parameter runs seeds 0–7; `(seed: u64, mut t: std.Tape)` draws generated input (`t.pick(100)`) in the VM, which prints a `--replay` token on failure and shrinks failed asserts.

- `assert` shows both values on `==` failures. Helpers: `std.test.assert_eq(label, got, want)`, `fail_msg(label)`. `dbg(expr)` prints to stderr *and returns the value* (except on Wasm or in `--release`).
- **Test layers** give you fresh, deterministic state per `provide`: `std.sys.Clock.Test`, `Env.Test`, `Stdio.Capture` (steerable via their `*Control` types), and stateless ones — `Clock.Fixed`, `Stdio.{Null,BrokenPipe,Full}`, `Random.Fixed`, `Fs.Empty`.
- `provide { std.sys.MemFs }` keeps `std.sys.Fs` in memory. `std.r#test.TempDir` (linear: `close(move t)`) gives you a real scratch directory.
- Useful flags: `-k TEXT` filter, `--list`, `--tag`, `--seeds`, `--fuzz N`, `--replay TOKEN`, `--engine vm|native` (tapes and fibers need `vm`), `--dev`/`--release` with `--asan`/`--tsan`/`--ubsan`, `--trace TEST`, `--show-output`, `--failed`, `--slowest N`. No matching test exits 2.

The `verify` package (add with `blood pkg add verify`) adds property tests and model checking:

```blood
test "zigzag" {
    verify.property(seed: 494, trials: 200) { mut t =>
        let bits = t.draw<u64>()
        zigzag_decode(zigzag_encode(bits)) == bits
    }
}
```

`verify.Model<S, A>` plus `verify.spec` drivers (`explore`, `liveness`, `conform`, `linearizable`) check state machines; `verify.breaks` proves your tests catch mutants.

> ▸ **Try it:** `blood test --list`, then `blood test -k shapes --show-output`.

---

## 9. Concurrency and parallelism (minutes 24–25)

Task code declares `needs { std.tasks.Tasks }`; roots provide `std.tasks.PoolTasks` (OS threads; `main` omits `Tasks` from its `needs`). On `wasm32` everything runs inline with `Tasks.width() == 1`.

```blood
provide { std.tasks.PoolTasks } {
    scope {
        let t = fork { fetch(url)? }          // linear Task<T, E>
        let first = Task.join(move t)?        // Result<T, E>
        all { ping(), pong() }                // failure cancels+joins siblings, then propagates
        race { udp(), tcp() }                 // first result cancels the rest
        with_timeout(std.time.ns(1_000_000)) { slow() }   // fails std.tasks.Timeout
    }                                          // scope joins everything on exit
}
```

- CPU parallelism: `par_map(items, f) -> Vec<U>` (order-preserving), `par_map_dynamic(items, chunk, f)` (work-stealing), `par_for_chunks_mut(items, chunk, f)` (disjoint `mut` slices per chunk).
- Shared state: `std.sync.Mutex<T>` (linear, zero-heap; `m.with { mut v => .. }`; re-entry traps, failure unlocks), `std.sync.Atomic<T>` (`fetch_add`, `compare_exchange`, orderings), `std.sync.Shared<T>` (linear atomic-RC; `share()` inside `fork`, `release` when done).
- Channels: `std.sync.Channel<T>` is a linear MPMC FIFO — `Channel.new(cap)` (0 = unbounded), `send(move item)` blocks, `recv() -> T fails { ChannelClosed }`, `try_send`/`try_recv` return `.Full`/`.Empty`/`.Closed`. Close inputs before joining; close bounded outputs before joining blocked senders.
- Workers only reach `shareable` services and state — pass data through `Mutex`/`Atomic`/channels.
- `blood test --engine vm` runs tasks deterministically on fibers: `std.tasks.sleep` waits in virtual time, `std.tasks.SimClock` moves the clock with it.

---

## 10. Performance and budgets (minutes 25–26)

Measure first — same machine, one change, old and new runs interleaved:

| Question | Command |
|---|---|
| Where does time go? | `blood profile ENTRY --lines` (`--callers SUBSTR`, `--fn SUBSTR --asm`) |
| What allocates? | `blood profile ENTRY --alloc`, `--heap-live` |
| Did it regress? | `--save TAG`, then `--compare TAG` (exits 2 if instructions/allocs/copies rise) |
| A/B two programs? | `--against CMD` |

In code: `std.perf.now_ns()`, `heap_allocs()`, `buffer_copies()`; keep values alive with `x.black_box()`.

Benchmarks are functions, run with `blood bench`:

```blood
pub fn bench_sum(mut b: std.perf.Bencher) -> u64 {
    let acc: u64 = 0u64
    while b.step() { acc = acc.wrapping_add(1u64) }
    acc
}
```

Budgets make cost a checked contract: `@budget(max_steps: .., max_heap_allocs: .., max_buffer_copies: ..)` is a compile error in `const` and a runtime trap in `fn` — put it on a private test wrapper, not a hot leaf (budgets stop inlining). `@inline(always)`/`@inline(never)`/`@cold` shape codegen; `@derive(std.SoA)` splits struct arrays per field; `std.simd.*` and `@align(128)`/`std.sync.CachePadded<T>` handle the sharp edges.

Build knobs: `--opt 3`, `--lto thin`, `--pgo generate` then `--pgo use=...`; `BLOOD_CPU=native|generic|apple-m4`; `BLOOD_THREADS` sets `PoolTasks` width. Release builds keep overflow checks — compare like with like.

The full hidden-clone list is in `blood guide perf` and `blood guide traps`; the big three are in §6's table.

---

## 11. FFI, C ABI, and WebAssembly (minutes 26–27)

C interop needs an ffi manifest — `ffi: Ffi { symbols: [...] }` (exact or trailing `*`); just `std.os.Libc`? `Ffi {}`. Dependencies that use FFI need `Dep { allow_ffi: true }` and any C callbacks listed in `allow_callbacks`.

Import C by declaring an extern service:

```blood
extern service Name {
    fn op(p: T) -> R = "c_symbol";
}
```

Slices cross as `(ptr, size_t)`; `@ptr x: [T]` flattens to a bare `T *`; `@repr(C)` structs pass by reference unless `move` (by value). A buffer is freed after its last use even if C still holds the address — keep it to block end with `defer keep(v)` (`priv fn keep<T>(_v: T) {}`). `fails { std.os.Errno }` turns a negative result into a failure. NULL handles trap — model them as `Option<H>`.

Export to C with `@export`:

```blood
@export("f") pub fn f(s: [u8], mut e: [u8]) -> i32 { .. }
```

Exports are non-generic, can't `fail`, and `need` only extern services. Native `staticlib`/`cdylib` entries return zero on trap; C checks `blood_last_trap_code()`. `@derive(abi.C)` generates C headers from `@repr(C)` types; `@derive(bind.Pack)` gives binary pack/unpack (§7).

Builds: `--emit cdylib`/`staticlib` (iOS slices like `ios-arm64`), `--emit dylib --state-type app.State` for hot reload. WebAssembly: `blood build app.main --target wasm32-wasip1 -o app.wasm` — one thread, WASI gives `std.sys.Stdio`, SIMD128 is on; on the JS side `u32` is signed (`x >>> 0`), `u64` is `BigInt`.

---

## 12. Native UI and terminal UI (minutes 27–28)

`pkg/ui` builds desktop (macOS/Linux/Windows), iOS, and Wasm windows; `pkg/tui` builds terminal UIs; both share `pkg/ui/tokens`. The model is Elm-style: a `Msg` enum, immutable state, a `draw` function, and an `on` handler — a whole working app:

```blood
@derive(Copy, Eq) pub enum Msg { Flip }
@derive(Copy) pub struct Prefs { checked: bool = false }
fn draw(s: Prefs, mut v: ui.View<Msg>) {
    v.col("s", ui.Box { gap: 8.0 }) { mut v =>
        ui.kit.switch(mut v, "s", "On", s.checked, Msg.Flip, .Dark)
    }
}
fn on(mut s: Prefs, move msg: Msg, mut _cmds: ui.Cmds<Msg>) {
    match move msg { Msg.Flip => s.checked = !s.checked }
}
pub fn main() -> u8 {
    provide { ui.WindowHost } { ui.app.run("Prefs", 320.0, 200.0, Prefs {}, draw, on) }
}
```

Layout is `defer`-scoped groups — `v.col/row/stack/scroll(key, ui.Box { .. }) { mut v => .. }` — with leaves like `v.text`, `v.button`, `ui.kit.button`, `v.field`, and event wiring `v.on_click(move msg)`, `v.key(key, mods, msg)`. `ui.Box` defaults `w: .Fill, h: .Hug`; style with `ui.Style { .. }` and fluent `with_*` copies. `ui.Cmds` schedules work: `push`, `send`, `after`, `focus`, `animate`, `quit`.

The manifest needs `Dep { name: "ui", source: .Blood, allow_ffi: true, allow_callbacks: ["blood_ui_live_relayout_cb"] }` and `Dep { name: "ui.app", source: .Blood, allow_ffi: true }`. UIs are testable headless: `ui.FakeShell {}`, `ui.Window.headless(.Dark)`.

For terminals, `pkg/tui` is retained-frame, whole-cell layout, zero C: `tui.Runtime.new<Msg>(cols, rows, theme, caps, cfg)` and a `tui.run(...)` loop; `v.text_untrusted` renders external strings safely; `tui.VList` handles long lists.

---

## 13. Style and naming (minutes 28–29)

### Idioms that read well

```blood
let names = [entry.name.clone() for entry in entries if entry.ok]
```

The comprehension says which names belong in the list; the `.clone()` stays visible because the copy is worth seeing. Related habits:

- Plain `let`, omitting `;`, binder types, generic args, and numeric suffixes when context fixes them; keep one cue (`0u8`) when ambiguous.
- `m.get_view(k)` when a borrow will do; `m.get(k) ?? fallback` still clones on a hit.
- `errdefer close(move h)` for failure cleanup.
- Model impossible states out of existence — `enum Door { Open, Closed, Locked }` beats `struct Door { open: bool, locked: bool }`, because nobody has to check the combination that can't happen.

### The naming lexicon

Names tell callers what a call does before the dot:

- Conversions: `as_*` reads the same data another way (borrows); `to_*` copies; `into_*` consumes and reuses storage (`buf.to_str()?` copies, `buf.into_str()?` doesn't); `from_*` constructs. Representation before encoding: `load_u32_le`.
- Lookup: `m.get(k)` fails `NotFound` and clones; `get_view` borrows; `get_cloned` copies; `try_*` is reserved for non-blocking calls.
- Mutation: `sort()` edits in place (clone first if you need both); `take()` empties a slot, `pop()` shortens, `remove(i)` shifts the rest, `swap_remove(i)` doesn't (the longer name signals giving up order). `with_*` borrows a `Copy` receiver and consumes an owning one; builders end with `finish`.
- Types: `Options` (per-call), `Config` (long-lived), `Context` (request-scoped) — spelled out, never `Opts`/`Cfg`/`Ctx`. Errors are `Error`, never `Err`. Services don't stutter: `service Fs`, not `FsService`; layers name their service: `std.sys.Net.Live`, `std.sys.Dns.Memory`.
- Case: snake_case for files, functions, fields; UpperCamel for types and variants; kebab-case for app folders and app package names; tests in `*_tests.blood`.

### Layout

Package name matches folder and namespace (`pkg/ui/desktop` ↔ `namespace ui.desktop`). Internal subfolders keep the parent namespace without a manifest; a child `package.blood` marks only capability, FFI, or optional-dependency boundaries. Fold three or more `x_*` files into `x/`. Lint rules live in a root `blood-lint.json` (`{"lexicon": true}` checks naming outside std/ and pkg/).

---

## 14. Traps and what's missing (minutes 29–30)

### The ones everyone hits first

| Trap | Fix |
|---|---|
| `untyped_literal` | Annotate or suffix: `let x: u64 = 5`, `5u64` |
| `syntax_error` | No `/* */`; `region`/`recur` are keywords (`r#region`); parenthesize `{ .. }` values in `if`/`while`/`for`/`match` headers |
| Bare `Some(x)`/`Ok(x)` | Leading dot: `.Some(x)`, or `Option.Some(x)` when the type isn't known |
| `integer_overflow` | Checked by default; `@overflow(wrap)` per function; `/ 0` and `MIN / -1` always trap |
| Conversions wrapping | `(-4).to_u64()` is 18446744073709551612 — clamp first |
| `utf8_boundary` | `s[a..b]` can cut a character; check `s.is_char_boundary(i)` |
| `bounds_check` | `v[i]` traps; use `v.get(i)?` |
| `dot_call` | `.Some(x)`/`.None` are values; check spelling |

Runtime traps print `blood trap: <code>` in tests (exit 1) and exit **101** in built programs; typed failures exit 1 with `blood failure:`. Budget traps: `step_budget_exceeded`, `heap_budget_exceeded`, `buffer_copy_budget_exceeded`.

### Not here yet

No imports (full paths only) · no `dyn`, associated types, or generic trait methods (use `enum`, `<T: Trait>`, or service+layer) · no implicit sharing (`Box<T>` owns one value) · no arithmetic overloads or `as` · no `Map.iter()`/`Vec.iter()` (`for_each`, `map`/`filter`/`fold`) · no `String`/`Substring` (`str`, `std.bytes.Bytes`) · stored closures can't capture.

No guaranteed tail calls — use `loop` + `continue(..)`. Hostile keys can slow unseeded `Map`/`Set` — `std.SecureMap`.

---

## Appendix A · Cheat sheet

**The five laws** — see the top of this document.

**Operators and forms**

| Form | Meaning |
|---|---|
| `f(x)` / `f(mut x)` / `f(move x)` | borrow / write / take |
| `x?` | propagate failure (or `.None`) |
| `x ?? fallback` | default a failure or `.None` |
| `try f()` / `try { }` | one error type → `Result<T, E>` |
| `try { } catch { }` | exhaustive failure patterns |
| `if x is .Some(v)` / `let .Some(v) = x else { }` | test / bind-or-exit |
| `match move x { }` | match on an owned value |
| `defer a` / `errdefer a` | cleanup on all exits / failure only |
| `provide { L } { }` | wire layers at a root |
| `s[a..b]` | slice — a view |
| `"$x ${e}"` / `r#".."#` | interpolation / raw text |

**Exit codes** — 0 clean · 1 uncaught typed failure (`blood failure:`) · 2 CLI refusal (e.g. no matching test, no project) · 101 trap.

## Appendix B · The full guide map

The authoritative references, all one `blood guide <topic>` away:

| Topic | Covers |
|---|---|
| `overview` | Minimal package, the five laws, workflow, verbs |
| `language` | Syntax, types, structs/enums, matching, traits, generics, loops, closures, visibility |
| `ownership` | Borrows, mut/move at call sites, linear types, 24-byte buffers, views, clone ladder |
| `effects` | needs/fails/provide, try/catch, ?/??, defer/errdefer, diagnostic codes |
| `std` | Typed everyday stdlib signature card |
| `bytes` | Bytes, `[u8]`, `str` vs `Vec<u8>`, copies, UTF-8, Reader/Writer, bind.Pack |
| `packages` | Manifests, workspaces, `blood pkg`, toolchain, env vars, first-party package list |
| `concurrency` | Tasks, PoolTasks, scoped parallelism, channels, Mutex, atomics, cancellation |
| `testing` | Test blocks, assert, dbg, TempDir, MemFs, flags, seeds, pkg/verify |
| `ui` | pkg/ui native GUI, pkg/tui terminal UI, pkg/terminal |
| `perf` | profile, bench, @budget, @overflow, SIMD, hidden clones, files and sockets |
| `ffi` | Declaring C, extern services, @export, abi.C, library builds, WebAssembly |
| `style` | Prefer/Avoid idioms, layout, visibility, fluent config, build DSLs |
| `naming` | The lexicon: ownership/conversion suffixes, predicates, no stutter |
| `traps` | Compiler/runtime traps, CLI refusals, what Blood doesn't have yet |
| `upgrading` | blood update, toolchain, UPGRADE.md, rewrite, lint --fix |

Also: `blood show SYM --sig --callers --expanded`, `blood map [PATH|GLOB] [tree,deps,hotspots,sigs] [--sig]`, `blood map 'csv.*' --docs`, and `blood guide --json` for machine-readable output.

## Appendix C · The package ecosystem

No central registry: packages are Git tags. `blood pkg add csv` fetches a Blood package at your compiler's version; `blood pkg add github:owner/repo@v1.0.0` fetches yours. Publish with `blood new mylib --lib`, push, tag `v0.1.0`.

Highlights of the first-party catalog (`blood pkg info NAME` for more):

- **Data formats** — `csv`, `toml`, `xml`, `yaml`, `jsonrpc`, `msgpack`, `cbor`, `proto`, `parquet`, `arrow`, `pdf`, `semver`, `config`
- **Compression/archives** — `zip`, `tar`, `brotli`, `lz4`, `snappy`, `xz` (gzip/deflate/zstd in `std.compress`)
- **Databases** — `bsqlite`, `kv`, `pg`, `redis`, and the `sql` interface over sqlite/postgres
- **Networking** — `http` (+`http.h3`, `http.tls`), `grpc`, `quic`, `tls`, `jsonrpc`, `mcp`, `jwt`
- **Text/search** — `regex`, `diff`, `fuzzy`, `syntax`, `tree_sitter`, `ansi`, `md`, `mermaid`
- **Collections/numbers** — `decimal`, `rational`, `uint` (128–512-bit), `bitmap`, `cache`, `graph`, `kmeans`, `math`, `pool`, `ratelimit`, `schedule`
- **Interfaces** — `ui`, `ui.app`, `ui.desktop`, `ui.terminal`, `tui`, `terminal`, `vt`, `pty`
- **Graphics/audio/time** — `image`, `svg`, `gpu`, `shader`, `audio`, `color`, `noise`, `motion`, `ffv1`, `flac`, `timeline`, `time`
- **Systems/testing** — `abi`, `binfmt`, `git`, `log`, `metrics`, `otel`, `objc`, `lua`, `verify`, `walk`, `watch`

> **Warning:** the cryptography and TLS packages (`std.crypto`, `tls`, `bls`, `kzg`, `merkle`, `secp256k1`, `jwt`, and anything built on them) are early pre-alpha and **unaudited**. Don't use them in production.

## Appendix D · Upgrading (pre-alpha survival)

Blood is pre-alpha with no backward compatibility before 1.0. The upgrade order: compiler → notes → lockfile → rewrites → checks.

1. **Compiler** — `blood update --check` (0 current, 1 available, 2 error), `blood update` to install, `blood toolchain use X.Y.Z` to pin (your manifest's `toolchain:` field).
2. **Notes** — read `UPGRADE.md` and `api-diff.txt` under `~/.blood/toolchains/v<X.Y.Z>/share/migrations/` before anything else.
3. **Packages** — `blood pkg update` rewrites `package.lock`; `blood pkg fetch` verifies it.
4. **Rewrites** — `blood rewrite --list` shows built-in passes (`leading-dot`, `explicit-visibility`, `callable-type`, …); `blood rewrite --to X.Y.Z [--apply]` runs the bundled ones. `--apply` needs a clean Git tree.
5. **Verify** — `blood test && blood check && blood lint` (`blood build` for binaries). `blood lint --fix` auto-fixes four rules (`redundant_self_copy`, `needless_clone`, `dead_provide_arena`, `needless_get_cloned`).

---

*Built from `blood guide` topics: overview, language, ownership, effects, std, bytes, packages, concurrency, testing, ui, perf, ffi, style, naming, traps, upgrading.*
