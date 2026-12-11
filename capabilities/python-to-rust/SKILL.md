---
name: python-to-rust
description: Incremental Python-to-Rust migration and hot-path acceleration using PyO3, maturin, and differential behavior gates (aligned with erkamyaman/rust-anything). Use when porting slow Python functions or modules to Rust while preserving exact Python API and behavior.
---

# Python to Rust Incremental Migration

Port **one bounded unit at a time**, backed by recorded Python behavior and objective before/after benchmarks. Never rewrite an entire Python application in one shot without incremental parity gates.

## 0. Preflight Check (Mandatory)

Before planning or coding, verify the local toolchain:

```powershell
Get-Command rustc, cargo, maturin, python, rust-anything -ErrorAction SilentlyContinue | Select-Object Name, Source
```

- **Required for compilation**: `rustc`, `cargo`, `maturin`, and `python` (on Windows, MSVC Build Tools are also required by Cargo/PyO3). If any are missing, stop and report the exact missing tool instead of guessing build results.
- **`rust-anything` CLI / MCP**: Optional accelerator (`npm i -g rust-anything` requires Node `>= 18`, or `cargo install rust-anything` requires Rust `>= 1.97`). If `rust-anything` is unavailable, run the same **Capture -> PyO3/Maturin Build -> Differential Replay -> Benchmark** loop with a lightweight Python test harness.

## 1. Profile & Scope Guard (Do Not Over-Port)

- **Measure first**: Profile the real Python workload (`rust-anything profile <repo> -- python ...` or `cProfile`) before choosing targets.
- **Skip poor candidates**:
  - Code already compiled via `numba` (`@njit`), `Cython`, or `@jax.jit`.
  - Cold paths or tiny functions called once per item where FFI boundary crossing costs more than the work itself (batch the loop or port together with its caller).
  - `*args`, `**kwargs`, generators, or heavy dynamic metaprogramming — keep these in Python.
- **Confirm end state** with the user before bridging:
  - `replace`: Rust replaces the original unit after cutover.
  - `bindings`: Callers continue importing the PyO3 module as public API.
  - `scaffold`: Temporary bindings removed after full app lift.

## 2. Capture Baseline Behavior

Record inputs, return values, raised exceptions, mutated arguments, and `stdout` from the original Python unit before writing Rust:

- With `rust-anything`:
  ```sh
  rust-anything bridge <repo> <unit-id> --end-state <replace|bindings|scaffold>
  rust-anything record <crate> --from-tests -- pytest
  ```
- Without `rust-anything`: Write a deterministic golden fixture / `pytest` parity suite capturing edge cases, exceptions, and boundary values.

## 3. Port to Rust (PyO3 + Maturin)

Keep the Python-facing signature and exception contract intact. Watch for Python-vs-Rust semantic traps:

1. **Floor division & modulo**: Python `//` floors and `%` takes the divisor's sign (`-7 // 2 == -4`, `-7 % 2 == 1`); Rust truncates toward zero. Use explicit floor/Euclidean math rather than `/` or `%`.
2. **Rounding**: Python `round(2.5) == 2` (banker's rounding / round-half-to-even); Rust `f64::round()` rounds half away from zero.
3. **Integers & overflow**: Python `int` is arbitrary precision. Guard `i64` boundaries explicitly or handle large ints / float promotion consistently with the original.
4. **Strings**: Python `len()`, indexing, and slicing count Unicode scalar values (`chars()`), never UTF-8 byte offsets. Watch for lone surrogates if handling `surrogateescape` data.
5. **NaN comparisons**: In Python `max(float('nan'), 1)` returns `nan` (first-wins unless a later element compares greater).
6. **Collections & ordering**: Python `dict` preserves insertion order (`IndexMap` when order affects output); `set` iteration order is hash-dependent (sort before comparing/serializing).
7. **`numpy` / C-extensions**: Prefer passing contiguous buffers (`rust-numpy`) or batching plain lists at the boundary rather than per-element FFI calls.

Build locally in the active Python environment with `maturin develop --release` (or `rust-anything build <crate>`).

## 4. Parity Gate & Benchmark (Definition of Done)

A ported unit is **not done** until all three pass and are observed directly:

1. **Differential Parity (`gate` / `diff`)**: Replay all recorded cases and existing `pytest` tests against the PyO3 extension — 100% match on return values, exception types, and outputs.
2. **Benchmark (`bench`)**: Run before/after timing under the real caller pattern (including FFI overhead). If the Rust port is not measurably faster, do **not** cut over — batch the caller or keep Python.
3. **Safe Cutover**: Keep a clean Python fallback or feature flag until parity and benchmark evidence are verified.
