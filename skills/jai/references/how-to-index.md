# Jai `how_to` Tutorial Index & Recent Changelog (0.2.029 -> 0.3.002)

All tutorial files live in `C:\Dev\jai\how_to\` and are runnable single-file or directory programs ordered numerically.

## `how_to/` Map

### Basics & Data Types
- `001_first.jai` — entry point, basic structure
- `002_number_types.jai` — integer/float types, implicit widening vs `cast`/`cast,no_check`, `0h` hex floats
- `003_booleans.jai` — `bool`
- `004_arrays.jai` — `[N]T`, `[]T`, `[..]T`, `array_add`, views and invalidation
- `005_strings.jai` — `string` as `[]u8`, zero-terminated constants, escapes, `#string` / `#string,cr`
- `006_structs.jai` — layout, defaults, sub-struct defaults, `*x`, `size_of(type_of(x))`
- `007_struct_literals.jai` — `{...}`, `Type.{...}`, positional vs named, constant literals
- `008_types.jai` — first-class `Type`, `#as using`, tagged hierarchies
- `013_enums.jai` — `enum`, `enum_names`, `enum_values_as_s64`, `#specified`
- `014_enum_unary_dot.jai` — `.VALUE`, `enum_flags`, `~.FLAG`
- `015_array_literals.jai` — `[...]`, `T.[...]`, empty `[]` has `data == null`
- `020_type_info.jai` — runtime `Type_Info` reflection
- `030_any.jai` — `Any` (`type`, `value_pointer`), non-owning lifetime caveat
- `180_type_variants.jai` — `#type,distinct`, `#type,isa`

### Control Flow, Procedures & Context
- `010_calling_procedures.jai` — defaults, named args, varargs `..T` & spread, multiple & named returns, comma assignments
- `011_context.jai` — `context`, `push_context`, `#add_context`, `#c_call`
- `012_temporary_storage.jai` — `Temporary_Storage`, `tprint`, `temp`, `reset_temporary_storage`
- `018_print_functions.jai` — `print`/`sprint`/`tprint`, `\%` literal percent, `%1` positional, `%00`, `formatInt`/`formatFloat`/`formatStruct`, `write_string`
- `019_looping.jai` — `while`, `defer` in loops, named loops, `for` ranges & arrays, `for *`, `for <`, `remove it`
- `022_if.jai` — `if`/`then`/`else`, truthiness
- `025_ifx.jai` — `ifx` expressions, block form, omitted `else` / `then`
- `027_if_case.jai` — `if x == { case ...; }`, `#through`, `#complete`
- `225_comma_comma.jai` — `,,` per-call context override (`f(a,, temp)`, `f(a,, logger=...)`)
- `250_how_parameters_are_passed.jai` — "Maybe By Reference", out-parameter returns, default arg types
- `350_logging.jai` — `context.logger`, `Log_Info`, `Log_Flags`, `Log_Level`

### Scoping, Modules, Operators & Polymorphism
- `040_import_and_load/` — `#import`, namespaced imports, `#import,file`/`,dir`/`,string`, `#load`
- `042_using.jai` — `using` on structs, pointers, enums, params, imports
- `044_using_advanced/` — `using,except`, `using,only`, `using,map`
- `050_this.jai` — `#this` in procs, structs, macros (`defer,scope(caller)`)
- `080_scopes.jai` — data vs imperative scopes, no closures, macro `#scope_caller`, `#if` non-scoping braces
- `085_default_types_for_literals.jai` — default `s64`, `float32`/`float64`, `::` constant fitting
- `090_how_typechecking_works.jai` — bottom-up type inference, limited downward flow (literals, `.ENUM`, `[]`, `{}`)
- `093_operator_overloading.jai` — `operator +`, `+=`, `==`, `!=`, `#symmetric`, forbidden `=` and `.`
- `094_array_operators.jai` — `operator []`, `[]=`, `*[]`
- `095_static_if.jai` — `#if`, `#ifx`, cross-platform `OS`, no subscope
- `100_polymorphic_procedures.jai` — `$T`, deduplication, `#procedure_of_call`
- `110_polymorphic_arguments.jai` — polymorphic proc params, quick procedures `x => ...`
- `115_auto_bakes.jai` — `$x: T` mandatory bake, `$$x: T` optional bake
- `120_polymorphic_structs.jai` — parameterized structs, default struct params
- `151_file_and_global_scopes/` — `#scope_export`, `#scope_file`, `#scope_module`, Preload/App/Module isolation
- `160_type_restrictions.jai` — `$T/Base`, `$T/interface Matchable`, `#assert` in body
- `170_modify.jai` — `#modify` blocks on polymorphic procs and structs
- `380_module_parameters/` — `#module_parameters`, `#program_parameters`

### Memory, Compile-Time, Macros & Metaprograms
- `200_memory_management.jai` — memory philosophy, lifetimes, arenas/pools
- `400_workspaces.jai` & `420_command_line.jai` — workspaces & build CLI
- `450_basic_metaprogram/` through `495_default_metaprogram.jai` — message loop, AST browsing, hooks, custom checks
- `497_caller_code.jai` — `#caller_code` default macro arg
- `500_use_of_compile_time_execution.jai` — `#run`
- `550_is_constant.jai` & `551_things_that_are_constant.jai` — `is_constant(...)`, `#bake_arguments`
- `560_no_reset.jai` — `#no_reset` globals across compile-time -> runtime
- `600_insert.jai` — `#insert` strings and `Code`, `#insert -> string { ... }`
- `630_compiler_get_nodes.jai` — `compiler_get_nodes` / `compiler_get_code` AST manipulation
- `700_stack_trace.jai` — `context.stack_trace`
- `730_for_expansions.jai` — 0.3.001+ `for_expansion` with `iterators: Scope, body_scope: Scope`, `#scope_bind`, `#insert,scope(...)`, `For_Flags`, `<=` / `*=`
- `800_allocators.jai` — `Allocator_Proc`, `Allocator_Mode`, `Allocator_Caps`
- `900_inline_assembly.jai` — `#asm` x64 inline assembly
- `935_type_info_reduction.jai` — stripping RTTI
- `950_cross-compiling/` — cross-compiling, `#run,host`, host vs target workspace rules
- `999_temperance.jai` — keeping metaprogramming restrained

---

## Notable Changes: beta 0.2.029 -> beta 0.3.002

- **0.2.029 (25 Apr 2026):**
  - Default-initialized `Type` is now `void` (index 0 in type table) and evaluates to `false`.
  - Struct literals can assign to tagged unions.
  - `Hash_Table`: `init()` deprecated; added `table_resize()` and `table_reset_keeping_memory()`; `table_reset()` now frees memory.
  - `Basic`: `__temporary_allocator` removed (use `temporary_allocator` or `temp`); `array_find`/`array_add_if_unique`/`array_unordered_remove_by_value` accept optional baked `compare`.
- **0.2.030 (2 Jul 2026):**
  - `Type_Info_Struct.alignment` added (replacing `Code_Struct.alignment`).
  - `NewArray` returns `[], null` on failure.
  - `Bindings_Generator` emits `#overlay` instead of untagged unions.
  - Added `how_to/950_cross-compiling` documenting `#run,host`.
  - Added `atomic_exchange`, `atomic_load`, `atomic_store` intrinsics.
  - `Thread`: `thread_init` / `init(Thread_Group, ...)` accept thread/group `name`.
- **0.2.031 (25 Nov 2026):**
  - Dot-less array literals `[1, 4, 9]` and `[]` (matching dot-less struct literals `{...}`).
  - `#asm` blocks get LLVM `~{memory}` clobber unless `#asm,no_barrier` is specified.
  - `String_Builder.builder_string_length` is O(1); `initialized`/`failed` merged into `flags`.
- **0.2.032 (26 Nov 2026):**
  - `Basic.New` and `Basic.NewArray` parameter renamed `initialized` -> `initialize`.
  - LLVM backend emits `MemMove` for `memcpy()` (safe on overlapping ranges).
- **0.3.001 (3 Dec 2026 — Macro Revamp Part 1):**
  - First-class compile-time `Scope` type and `#scope_current`, `#scope_ident`, `#scope_arguments`, `#scope_returns`, `#scope_constants`, `#scope_body`, `#scope_parent`, `#scope_caller`, `#scope_make`, `#scope_bind`, `#insert,scope(...)`.
  - `for_expansion` now takes `(..., iterators: Scope, body_scope: Scope)` and uses `#scope_bind` + `#insert,scope(body_scope)`.
  - `defer,scope(s)` replaces `` `defer `` (warning) and only runs if control flow actually reached the `defer`.
  - `push_context,defer_pop(s)` replaces `` `push_context,defer_pop `` (warning).
  - `return,invoker` replaces `` `return `` (warning).
  - `Compiler`: `Code_Directive_Scope` -> `Code_Directive_Set_Scope` (`DIRECTIVE_SET_SCOPE`), `Code_Directive_Get_Scope` & `Code_Directive_Bind_Scope` added, `add_build_string` takes `Scope` (deprecating `Code` overload), `STATEMENT_IS_DEFERRED` removed.
  - Dot-less struct literals improved after `==` in expressions (except `if x == { ... }`).
- **0.3.002 (6 Dec 2026 — Macro Revamp Part 2):**
  - `using` now works on a `Scope`.
  - `return,macro_constant expr;` lets a `#expand` macro return a constant expression (including a `Scope`) to the call site (must be the only `return` in the macro). Combined with `using Macro()`, this replaces backticked declarations — all backtick functionality is now fully deprecated.
  - Fixed chained dereferences through a `Scope` computing the wrong field offset.
  - Fixed `Scope` implicit coercion to `bool`.
  - Fixed x64 Codeview `"Warning: Unhandled type Scope in Codeview debug output."`.
  - Fixed missing error/crash when dereferencing a non-constant `Scope`, and crash adding constant declarations to `Context`.
  - Attempted fix for `defer,scope()` inside `for_expansion`s (compiles now, but still silently fails to execute at runtime without a nested `{ ... }` block).
