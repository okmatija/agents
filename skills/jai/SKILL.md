---
name: jai
description: >-
  Reference and gotchas for writing, reading, and debugging Jai code (compiler beta 0.3.002).
  Use whenever writing or editing `.jai` files, macros, `for_expansion` iterators,
  metaprograms, or resolving Jai compiler errors.
---

# Writing Jai (beta 0.3.002)

Jai is a statically-typed systems language (closed beta). Focus below is on places where Jai differs from C/C++/Rust/Go and where recent compiler changes (through **beta 0.3.002**) matter.

When you hit something not covered here, check the numbered tutorials in `C:\Dev\jai\how_to\` (indexed in [how-to-index.md](./references/how-to-index.md)) or the standard modules in `C:\Dev\jai\modules\`. Don't guess at syntax; check the relevant file.

## The #1 Gotcha: No Implicit Numeric Narrowing

Numeric *constants* (and `::` bindings) auto-convert to any numeric type they fit in. Numeric *variables* only implicitly convert when the target holds the entire source range (widening, and never signed -> unsigned). Everything else requires an explicit `cast`.

```jai
a: u8;
b: u16 = 50;
b = a;                     // ok: u16 holds all u8
// a = b;                  // ERROR: needs cast(u8) b
a = cast(u8) b;            // ok: runtime range-check in debug builds
a = cast,no_check(u8) b;   // skip range check when truncation is intended
a = xx b;                  // auto-cast to target type (still range-checked)
```

- Always write explicit `cast(T)` up front when mixing `int`/`s32`/`u32`/`u64` etc.
- `int` is `s64`. `float` is `float32`.
- Untyped integer literals default to `s64`. Float literals default to `float32`, unless they require more precision than IEEE-754 32-bit, in which case they default to `float64`. Hex floats use `0h` (e.g., `0h7fbf_ffff`).

## Core Syntax & Control Flow

- **Declarations:** `name: Type = value;` | constant `name :: value;` | inferred `name := value;` | zero-initialized default `name: Type;` | uninitialized `name: Type = ---;` | multi-decl `x, y, z: float;` or `a, b = 1, 2;`.
- **Pointers:** `*T` is pointer type. `*x` takes address (C's `&x`). `x.*` dereferences (C's `*x`). Member access auto-derefs (`ptr.field`; no `->`).
- **Statements & conditions:** Statements end with `;`. Use `==` (not `=`) in conditions. Truthiness: `0`, `null`, `""`, empty slices, `void` (`Type`), and null `Scope` are falsy.
- **`if` / `ifx`:** `if cond { ... } else { ... }` (`then` optional). Expression form: `x := ifx cond then a else b;` (supports `{ ...; value; }` blocks; omitting `else` yields default value; omitting `then` reuses condition subject).
- **`if`-case (switch):**
  ```jai
  if #complete value == {
      case .A; #through;      // explicit fallthrough required
      case .B; do_b();
      case;    do_default();  // bare case is default
  }
  ```
  Each `case` creates its own scope and does **not** fall through without `#through;`. Works on any compile-time-constant built-in `==` type (ints, enums, strings, `Type`, procedures — not structs).
- **Enums:** Unary dot `.RED` works wherever the enum type is known (including bitwise flags like `f &= ~.HUNGRY;`). Use `enum_flags` for bitmasks, `#specified` when explicit integer values must remain stable for serialization.

## Struct & Array Literals (Dot-less Syntax)

When the target type is known from context, omit the leading `.` on struct and array literals (updated in beta 0.2.022 / 0.2.031):

```jai
v: Vector3 = {1, 2, 3};                   // positional (must list all settable fields)
order: Ice_Cream = {flavor = "mint"};     // named (omitted fields get struct defaults)
empty: Ice_Cream = {};                    // all defaults
explicit := Vector3.{1, 2, 3};            // explicit type keeps the dot

nums: [] int = [1, 4, 9];                 // dot-less array literal
none: [] string = [];                     // empty array literal: count == 0, data == null
explicit_arr := int.[1, 3, 5];            // explicit type keeps the dot
```

- Caveats: `if x == { ... }` still parses as a switch statement (not a struct literal comparison), and `ifx cond then val else {}` parses `{}` as an empty block (error — omit `else` to get the default value: `ifx cond then val`).
- Array literals live in read-only memory when constant; do not mutate or `remove` from them.

## Procedures & Parameter Passing

```jai
foo :: (a: int, b := 10, names: .. string) -> ok: bool = false, total: int = 0 {
    return ok = true, total = a + b;
}
```

- **Named & default args:** Can reorder via names (`foo(b = 2, a = 1)`). Varargs `.. T` have type `[] T`; forward/spread an array with `..arr`.
- **Multiple returns:** Implemented as implicit non-null out parameters (no tuples). Named returns can have defaults and be returned selectively (`return status = .ERR;`).
- **Quick procedures (lambdas):** `x => x * x` or `(a, b) => a - b` (polymorphic; return type inferred from body).
- **No closures:** Nested procedures cannot capture local variables from enclosing imperative scopes (only constants and globals). Use macros (`#expand`) with `#scope_caller` when local variable access is needed.
- **"Maybe By Reference" (big parameters are immutable):** Values > 8 bytes (`string`, `Any`, `[] T`) and *all* structs are passed by const-reference or copy at the compiler's choice — you cannot mutate them directly; copy locally (`s := arg;`) or pass a pointer (`*T`).
- **Operators:** `operator + :: (a: V, b: V) -> V #symmetric { ... }`. Defining `+` enables `+=`; `==` enables `!=`. For subscripting, prefer `operator *[] :: (x: *T, i: int) -> *Elem` (enables read, write, and `*x[i]`), or define `operator []` + `operator []=`. Overloading `=` and `.` is forbidden.

## Arrays, Strings, Loops & Hash_Table

- **Three native array kinds:** `[N] T` fixed (inline), `[] T` view (`count: s64`, `data: *T`), `[..] T` resizable (40 bytes: `count`, `data`, `allocated`, `allocator`). Fixed and resizable arrays auto-cast to views. Grow `[..]` with `array_add(*arr, x)`.
- **Beware stale views/pointers:** `array_add` may reallocate and move a `[..]` array, invalidating existing `[]` views and element pointers.
- **`for` loops:**
  - Ranges are **inclusive**: `for 0..n-1` (beware underflow if `n` is unsigned and `0`!).
  - Arrays: `for arr` (`it`, `it_index`), `for v, i: arr`, `for * arr` (by pointer to mutate), `for < arr` (reverse), `for <* arr` (both).
  - Unordered removal during array iteration: `remove it;`.
  - Labeled `break`/`continue`: name the iterator (`for outer: items`) or while condition (`while loop := cond`), then `break outer;` / `continue outer;`.
  - Custom iterators: `for :custom_iter x`.
- **Strings:** Effectively `[] u8` (UTF-8 by convention, **not** null-terminated; substrings just adjust `.count`/`.data`). String *constants* are zero-terminated and implicitly cast to `*u8`/`*s8` for C interop; runtime strings do not.
  - Multi-line verbatim: `#string DONE ... DONE` (normalizes line endings to `\n`; use `#string,cr` for `\r\n`, `#string,\%` to allow `\%` print escapes).
  - No `+` concatenation: build strings with `tprint`/`sprint` or `String_Builder` (`append`, `print_to_builder`, `builder_to_string`).
- **`Hash_Table` (updated 0.2.029+):** Do **not** call `init(*table)` — it is `#deprecated`; default-initialized tables work immediately (or call `table_resize(*table, expected_count)` to pre-size). `table_reset(*table)` frees memory; use `table_reset_keeping_memory(*table)` to clear slots without freeing.

## Print & Logging

- `print`, `sprint`, `tprint`, `log`, `log_error` use `%` sequentially for any type (including structs, arrays, enums, `Type`).
- **Literal percent is `\%` (NOT `%%`)!** `%%` is two consecutive argument placeholders with no space between them (`print("%%", "a", "b")` -> `"ab"`).
- Positional placeholders are 1-based: `%1`, `%2`. Use `%00` as a zero-width separator before literal digits (`"%1%0042"`).
- Formatting uses wrapper structs: `formatInt(x, base=16, minimum_digits=2)`, `formatFloat(f, width=4, trailing_width=2, zero_removal=.NO)`, `formatStruct(s, use_newlines_if_long_form=true)`.
- `print` requires manual `\n`; `log` / `log_error` do not (the logger appends a newline if missing).

## Memory Management, Context & `,,`

- No constructors, destructors, RAII, or GC. Memory is explicit and allocator-based.
- **`Temporary_Storage` (`temp`):** Linear per-thread allocator for transient allocations (`tprint`, `array.allocator = temp`, `alloc(n,, temp)`). Reclaimed in bulk via `reset_temporary_storage()` or scoped via `auto_release_temp()`.
- **`context`:** Implicitly passed struct holding `allocator`, `temporary_storage`, `logger`, `assertion_failed`, `thread_index`, `stack_trace`, plus user fields via `#add_context`.
- **Temporary context overrides:**
  - Single call shorthand (`,,`): `join(parts,, temp)` (bare `Allocator` sets `allocator =`), or named `f(a, b,, allocator = pool_alloc, logger = my_log)`.
  - Scoped block: `push_context new_ctx { ... }` or `push_allocator(temp);`.
  - `#c_call` callbacks have no implicit context — wrap native calls inside `push_context { ... }`.
- **Heap allocation (`Basic`):** `New(T, initialize = true)` and `NewArray(count, T, initialize = true)` — note parameter is **`initialize`** (renamed from `initialized` in beta 0.2.032). Free with `free(ptr)` / `array_free(arr)` / `array_reset(*arr)`.
- **`defer`:** `defer stmt;` runs on scope exit (including `break`/`continue`/`return`). See Scoped `defer` below for macro/cross-scope usage.

## Polymorphism, Types & `using`

- **Polymorphic procedures:** `(x: $T)` deduces type `T` (define `$T` on only one argument; other uses write `T`). Value auto-bake: `($N: int)` requires compile-time constant. Optional auto-bake: `($$x: int)` specializes on constants and falls back on runtime values (test with `#if is_constant(x)`).
- **Polymorphic structs:** `Holder :: struct (T: Type, N: s64 = 4) { data: [N] T; }`. Bare `Holder` in a proc parameter matches any instantiation.
- **Constraints & `#modify`:** `$T/Base` (matches `#as using` ancestor or polymorph of `Base`), `$T/interface Matchable` (structural duck typing), or `#modify { ... return true; }` between header and body to inspect/rewrite/reject polymorph variables (cast `T` to `*Type_Info`).
- **Type variants:** `Handle :: #type,distinct u32;` (no implicit cast) and `Filename :: #type,isa string;` (implicitly casts to `string`).
- **`using` & `#as`:** `using` imports names into scope (supports `using,except(...)`, `using,only(...)`, `using,map(fn)`, and `using` a compile-time `Scope` as of `0.3.002`). Put `#as using base: Base;` in structs to allow implicit downcast to `Base`.
- **First-class `Type` & `Type_Info`:**
  - Default-initialized `Type` is **`void`**, and `void` evaluates as `false` (beta 0.2.029+).
  - `size_of` takes a `Type` (`size_of(type_of(x))`, not `size_of(x)`).
  - `Type_Info_Struct.alignment` holds struct alignment (beta 0.2.030+).
  - Prefer `#overlay` over untagged unions (untagged unions are being deprecated).
  - `Any` is `{type: *Type_Info, value_pointer: *void}` — it does **not** own storage; do not return an `Any` pointing to a stack local.
- **`#this`:** Compile-time constant referring to the enclosing procedure, struct type, or data scope.

## Macros, First-Class `Scope` & `for_expansion` (Beta 0.3.001–0.3.002)

Beta `0.3.001`–`0.3.002` replaced all backtick macro constructs with first-class compile-time `Scope` values. **Backticks are now fully deprecated — do not write backticked macro constructs** (`` `defer ``, `` `push_context ``, `` `return `` already emit compiler warnings; backtick reads, declarations, and backtick-style `for_expansion`s are all superseded).

### Scope Directives

| Directive | Meaning |
| --- | --- |
| `#scope_caller` | Default macro arg capturing caller's scope (`caller := #scope_caller`) |
| `#scope_current` | Current enclosing scope |
| `#scope_ident(x)` | Scope where identifier `x` is bound |
| `#scope_parent(x)` / `#scope_parent()` | Parent scope of `Scope`/`Code` `x` (or current scope with empty `()`) |
| `#scope_arguments(x)` / `#scope_returns(x)` | Arguments / returns scope of procedure (or struct args) |
| `#scope_constants(x)` | Constants (baked vars) scope of procedure or struct type (may be null) |
| `#scope_body(x)` | Body scope of procedure or `Code` (note: see known bug below) |
| `#scope_make(parent)` | Create a new imperative scope chained under `parent` (`null` for standalone) |
| `#scope_bind(scope)(a, b)` | Bind locals `a`, `b` into a `#scope_make` scope |

`Scope` is compile-time-only (constant). `null` casts to null `Scope`, and `Scope` supports `==` / `!=` as well as implicit coercion to `bool` (`#assert(caller)`, `if s { ... }`).

### Macro Patterns (0.3.002 Style)

```jai
// 1. Accessing caller variables without backticks
Increment_X :: (caller := #scope_caller) #expand {
    caller.x += 1;
}

// 2. Deferring cleanup in the caller's scope
// NOTE: defer,scope(s) only fires if execution actually reached the defer statement!
Scoped_Allocator :: (alloc: Allocator, caller := #scope_caller) #expand {
    old := context.allocator;
    context.allocator = alloc;
    defer,scope(caller) context.allocator = old;
}

// 3. Deferred push_context in caller's scope
//    push_context,defer_pop(caller) new_ctx;

// 4. Returning from the procedure that invoked the macro(s)
Check_Or_Bail :: (ok: bool) #expand {
    if !ok  return,invoker false;
}

// 5. Hygienic macro inserting user Code with exported bindings
Repeat :: (n: int, body: Code) #expand {
    iter :: #scope_make(#scope_parent(body));
    user :: #scope_make(iter);
    for idx: 0..n-1 {
        #scope_bind(iter)(idx);
        #insert,scope(user) body;
    }
}

// 6. Exporting variables to the caller without backticks (0.3.002+)
//    return,macro_constant must be the ONLY return statement in the macro
//    (also works for returning any constant value, e.g. `val :: Const_Macro();`).
Export_Vars :: () -> Scope #expand {
    s :: #scope_make(null);
    x := 7;
    #scope_bind(s)(x);
    return,macro_constant s;
}
// Call site makes the namespace addition explicit:
//   using Export_Vars();
//   print("x is %\n", x);
```

### `for_expansion` (0.3.001+ Style)

`for_expansion` takes 5 parameters (`iterators: Scope, body_scope: Scope`) and binds `it` and `it_index` into `iterators` (do **not** mix old backtick-style and new-style `for_expansion`s):

```jai
for_expansion :: (table: *$T/My_Map, body: Code, flags: For_Flags, iterators: Scope, body_scope: Scope) #expand {
    #assert !(flags & .REVERSE);
    for * entry: table.entries {
        if !entry.valid  continue;
        #if flags & .POINTER  it := *entry.value;
        else                  it := entry.value;
        it_index := entry.key;

        #scope_bind(iterators)(it, it_index);
        #insert,scope(body_scope) (remove = { entry.valid = false; }) body;
    }
}
```

### `Scope` Patterns & Limitations (WAI)

- **Multiple `#insert`s in a `for_expansion`:** Do not reuse `body_scope` directly across multiple `#insert` statements in the same expansion — `body_scope` is a single concrete scope, so inserting `body` twice into it causes redeclaration errors if the loop body declares a local variable (or leaks names across branches). Give each insert its own child scope: `#insert,scope(#scope_make(body_scope)) body;`.
- **Outer scope inside `for_expansion`:** `#scope_parent(iterators)` returns a null `Scope` (the compiler remaps `iterators` into a fresh internal scope); use `caller :: #scope_parent(body);` to reach the `for` loop's enclosing scope.
- **`return,macro_constant` restriction:** A macro using `return,macro_constant` may have only that single `return` statement.

### Known Compiler Bugs in Beta 0.3.002 (Verified)

Runnable minimal repros live in [references/bug_repros/](./references/bug_repros/) (each exits `0` once fixed; re-run by `jai-update` on every compiler upgrade):

- **`defer,scope(caller)` directly inside a `for_expansion` loop body silently does not run** ([defer_scope_in_for_expansion.jai](./references/bug_repros/defer_scope_in_for_expansion.jai)): In `0.3.001` this was a compile error; in `0.3.002` it compiles without error, **but the deferred statement never executes at runtime**. **Workaround:** wrap the macro call in an explicit `{ ... }` block so `caller` targets an inner block scope (then the defer fires normally).
- **`#scope_body` returns `null`** ([scope_body_returns_null.jai](./references/bug_repros/scope_body_returns_null.jai)): `#scope_body(#this)`, `#scope_body(proc)`, and `#scope_body(code)` still evaluate to `null` in `0.3.002`.

*(Fixed in `0.3.002`: chained `Scope` member-offset bug `caller.s.field` / `caller.ptr.field`, `Scope` implicit `bool` coercion, and x64 Codeview `Scope` debug warning.)*

## Modules, Compile-Time Execution & Metaprograms

- **Modules & files:** `#import "Basic";` (flat) or `Math :: #import "Math";` (namespaced), `#import,file`, `#import,dir`, `#import,string`. Modules are isolated from application scope. `#load "file.jai";` adds a file to the current application/module.
- **Visibility directives:** `#scope_export;` (default), `#scope_file;`, `#scope_module;` (module-internal).
- **Compile-time execution:**
  - `#if` / `#ifx`: compile-time conditional; braces do **not** create a subscope; both branches must parse.
  - `#run expr;` / `#run -> T { ... }`: execute at compile-time and yield a constant. Globals are reset before runtime unless marked `#no_reset`.
  - `#run,host -> T { ... }`: run on the host when cross-compiling (isolated from target workspace; must `#import` needed modules locally; returns primitives/arrays).
  - `#insert str_or_code;` / `#insert -> string { ... }`: insert generated code (optional `,scope(s)` and loop-control rewrites like `(break = break outer)`).
  - `#assert cond "msg";`: compile-time assertion.
  - `#asm { ... }`: inline x64 assembly (LLVM backend adds `~{memory}` clobber unless `#asm,no_barrier` is used).
- **`modules/Compiler` (0.3.001+ renames):**
  - `Code_Directive_Scope` -> `Code_Directive_Set_Scope` (`DIRECTIVE_SCOPE` -> `DIRECTIVE_SET_SCOPE`).
  - `Code_Directive_Get_Scope` / `Code_Directive_Bind_Scope` added.
  - `add_build_string(data, w, scope)` replaces the deprecated `Code` overload.

## Compiling & Verification

The Jai compiler lives in `C:\Dev\jai\bin\` (`jai-linux` in WSL at `/mnt/c/Dev/jai/bin/jai-linux`, `jai.exe` on native Windows, `jai-macos` on macOS). Always compile to typecheck before claiming a change works — first-pass compiles commonly catch missing numeric casts; fix them and recompile.
