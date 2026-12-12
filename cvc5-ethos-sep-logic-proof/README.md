# Separation logic CPC proofs emit `:rule trust` in `cvc5` and fail to parse `declare-heap` in `ethos`

Solving a basic separation logic query with `(declare-heap (Int Int))` exposes two gaps across `cvc5` 1.5.0 and `ethos` 0.3.0:

1. `cvc5` 1.5.0 emits 20 `:rule trust` steps (`THEORY_LEMMA` and `THEORY_INFERENCE_SEP`) because `THEORY_SEP` has no CPC proof generator.
2. `ethos` 0.3.0 rejects `--reference=repro.smt2` at `(declare-heap (Int Int))` because its SMT-LIB reference parser does not recognize the `declare-heap` command.

- **Affected versions:** `cvc5` 1.5.0 (tag `cvc5-1.5.0`, commit `2a078f0693`) and `ethos` 0.3.0 (tag `ethos-0.3.0`, commit `74756fb0c4`).
- **Components:** `cvc5` separation logic theory (`src/theory/sep/`) and `ethos` SMT-LIB reference parser (`src/cmd_parser.cpp`).
- **Upstream status:** Not yet reported on `cvc5/cvc5` or `cvc5/ethos`.
- **Patch status:** Not yet written (`cvc5.patch` / `ethos.patch` absent).

## Minimal reproduction

See [repro.smt2](repro.smt2):

```smt2
(set-logic QF_ALL)
(declare-heap (Int Int))
(assert (not (=> (and (sep (pto 2 0) true) (sep (pto 3 0) true))
                 (sep (pto 2 0) (pto 3 0) true))))
(check-sat)
```

## Observed vs. expected output

- **Observed (`cvc5`):** Returns `unsat` with 20 `:rule trust` steps (`THEORY_LEMMA` and `THEORY_INFERENCE_SEP`).
- **Observed (`ethos`):** Aborts on `--reference=repro.smt2` with:

  ```text
  Error: repro.smt2:2.2: Expected Eunoia command, got `declare-heap` (SYMBOL).
  ```

- **Expected:** `cvc5` emits a complete CPC proof with zero `:rule trust` steps, and `ethos` parses `declare-heap` in reference files and reports `correct`.

## Usage

- **Reproduce:** `just repro` (checks out `cvc5-1.5.0` into `./cvc5` and `ethos-0.3.0` into `./ethos`, dumps the CPC proof, counts `:rule trust` steps, and demonstrates the `ethos` `declare-heap` parse error).
- **Verify fix:** `just fix` (applies `cvc5.patch` or `fix.patch` to `./cvc5` and/or `ethos.patch` to `./ethos`, rebuilds patched repo(s), and requires zero `:rule trust` steps and `ethos` output `correct`).
- **Clean:** `just clean` (deletes `./cvc5`, `./ethos`, `out/`, and any generated files).
