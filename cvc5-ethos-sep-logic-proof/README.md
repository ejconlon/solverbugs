# Separation logic CPC proofs emit `:rule trust` in `cvc5` and fail to parse `declare-heap` in `ethos`

Solving a basic separation logic query with `(declare-heap (Int Int))` exposes two gaps across `cvc5` 1.5.0 and `ethos` 0.3.0:

1. `cvc5` 1.5.0 emits 20 `:rule trust` steps (`THEORY_LEMMA` and `THEORY_INFERENCE_SEP`) because `THEORY_SEP` has no CPC proof generator.
2. `ethos` 0.3.0 rejects `--reference=repro.smt2` at `(declare-heap (Int Int))` because its SMT-LIB reference parser does not recognize the `declare-heap` command.

- **Affected versions:** `cvc5` 1.5.0 (tag `cvc5-1.5.0`, commit `2a078f0693`) and `ethos` 0.3.0 (tag `ethos-0.3.0`, commit `74756fb0c4`).
- **Components:** `cvc5` separation logic theory (`src/theory/sep/`) and `ethos` SMT-LIB reference parser (`src/cmd_parser.cpp`).
- **Upstream status:** Not yet reported on `cvc5/cvc5` or `cvc5/ethos`.
- **Patch status:** Ethos fix written in [ethos.patch](ethos.patch); `cvc5` `THEORY_SEP` proof generation remains unimplemented (`cvc5.patch` absent).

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

## Fix status

- **Ethos (`declare-heap` reference parser) — Fixed in [ethos.patch](ethos.patch):** Adds `Token::DECLARE_HEAP` in `src/tokens.{h,cpp}` and registers `(declare-heap (<sort> <sort>))` in `CmdParser` (`src/cmd_parser.cpp`) for SMT-LIB2 reference files, parsing and validating the two sort arguments (matching `cvc5`'s `smt2_cmd_parser.cpp` and `SepLogic.eo`, which already declares polymorphic `pto`/`sep`/`wand`/`sep.nil`/`sep.emp`), along with focused upstream tests `tests/reference-declare-heap.{eo,smt2}` and `tests/reference-declare-heap-fail.{eo,smt2}` registered in `tests/CMakeLists.txt`. With [ethos.patch](ethos.patch) applied, `ethos` parses `repro.smt2` cleanly, passes all 293 repository tests, and checks `out/repro.cpc` (reporting `incomplete` solely due to `cvc5`'s `:rule trust` steps). Run `just fix-ethos` or `just test-ethos` to verify independently.
- **`cvc5` (`THEORY_SEP` CPC proof generation) — Not fixed:** `TheorySep::getProofChecker()` currently returns `nullptr` (`src/theory/sep/theory_sep.cpp:104`), and all 12 separation-logic lemma families (`SEP_LABEL_INTRO`, `SEP_EMP`, `SEP_LABEL_DEF`, `SEP_NIL_NOT_IN_HEAP`, `SEP_POS_REDUCTION`, `SEP_NEG_REDUCTION`, `SEP_REFINEMENT`, `SEP_WITNESS_FINITE_DATA`, `SEP_DISTINCT_REF`, `SEP_REF_BOUND`, `SEP_SYM_BREAK`, and heap partitioning/injectivity) emit untrusted `THEORY_LEMMA` / `THEORY_INFERENCE_SEP` steps with no CPC rules in `proofs/eo/cpc/expert/`. Eliminating those `:rule trust` steps soundly requires designing and implementing a full separation-logic proof calculus in both `cvc5` and CPC.

## Usage

- **Reproduce:** `just repro` (checks out `cvc5-1.5.0` into `./cvc5` and `ethos-0.3.0` into `./ethos`, dumps the CPC proof, counts `:rule trust` steps, and demonstrates the `ethos` `declare-heap` parse error).
- **Verify Ethos fix:** `just fix-ethos` (applies [ethos.patch](ethos.patch) to `./ethos`, rebuilds `ethos`, and verifies `ethos` parses `(declare-heap (Int Int))` and checks `out/repro.cpc` without a parse error).
- **Run repo tests:** `just test` (runs `just test-ethos` — all `ethos` repository tests via `ctest`, including the new `declare-heap` tests — and also runs `cvc5` tests once a `cvc5` patch is present).
- **Verify full fix:** `just fix` (applies both `cvc5.patch`/`fix.patch` and `ethos.patch` once a `cvc5` `THEORY_SEP` proof generator exists, requiring zero `:rule trust` steps and `ethos` output `correct`).
- **Clean:** `just clean` (deletes `./cvc5`, `./ethos`, `out/`, and any generated files).
