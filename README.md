# Minimal reproduction for elixir-lang/elixir#15445

Type checker crashes with `expected <struct module> to return struct metadata, but got none`
when Mix re-verifies an already-compiled dep module from its BEAM (debug_info chunk)
in a context where the struct's app is no longer on the code path.

## Layout

- `struct_dep` — defines `%StructDep.Response{}`
- `user_dep` — builds `%StructDep.Response{}` in a function body; `struct_dep` is an **optional** dep
- `app_a` — depends on `user_dep` **and** `struct_dep`
- `app_b` — depends only on `user_dep`; shares `build_path`, `deps_path` and `lockfile` with `app_a`
  (poncho-style setup, same as umbrella apps sharing the root `_build`)

## Reproduce

```sh
cd app_a && mix compile   # user_dep compiled with struct_dep available
cd ../app_b && mix compile  # crash
```

Elixir 1.20.0, Erlang/OTP 28.5.

## Mechanism

1. `app_a` compiles `user_dep` into the shared `_build`; `UserDep.make/1` references
   `%StructDep.Response{}`.
2. `app_b`'s dep graph has no `struct_dep`, so its modules count as "changed apps".
   `user_dep`'s sources are unchanged, so Mix does not recompile them — it only
   re-verifies the affected modules from BEAM via `Module.ParallelChecker.verify/2`
   (`Mix.Compilers.Elixir.each_cycle/5` collects them as `runtime_paths`).
3. During re-verification `Module.Types.Of.struct_info/5` cannot load
   `StructDep.Response` (not on the code path) and returns `nil`,
   registering an `:unknown_struct` diagnostic.
4. `Module.Types.Of.struct_instance/7` (`lib/module/types/of.ex:473`) raises on the
   `nil` instead of letting the diagnostic through:

   ```elixir
   if is_nil(info) do
     raise "expected #{inspect(struct)} to return struct metadata, but got none"
   end
   ```

Originally hit with `tesla` (compiled with optional `finch`) in a shared `_build`,
re-verified by a sibling project that does not depend on `finch`.
