# cvc5 emits `:rule trust` for `macro-arrays-normalize-constant` in CPC proofs

With `:arrays-exp true`, `cvc5` 1.5.0 emits a `:rule trust` step (`THEORY_REWRITE macro-arrays-normalize-constant`) when normalizing a redundant store onto a constant array (`(store ((as const (Array Int Int)) 0) 9 0) = ((as const (Array Int Int)) 0)`), causing `ethos` 0.3.0 to report `incomplete` instead of `correct`.

- **Affected versions:** `cvc5` 1.5.0 (tag `cvc5-1.5.0`, commit `2a078f0693`) with `ethos` 0.3.0 (tag `ethos-0.3.0`).
- **Component:** `cvc5` arrays RARE/CPC proof reconstruction (`src/theory/arrays/rewrites`, `proofs/eo/cpc/expert/rules/ArraysExt.eo`).
- **Upstream status:** Not yet reported on `cvc5/cvc5`.
- **Patch status:** Fix written in [fix.patch](fix.patch).

## Minimal reproduction

See [repro.smt2](repro.smt2):

```smt2
(set-logic QF_ALL)
(set-option :arrays-exp true)
(assert (not (= (store ((as const (Array Int Int)) 0) 9 0)
                ((as const (Array Int Int)) 0))))
(check-sat)
```

## Observed vs. expected output

- **Observed:** `cvc5` returns `unsat`, emitting `; trust THEORY_REWRITE macro-arrays-normalize-constant` with `:rule trust`, and `ethos` prints `incomplete`.
- **Expected:** Complete CPC proof with zero `:rule trust` steps, where `ethos` prints `correct`.

## Fix

See [fix.patch](fix.patch), which implements `BasicRewriteRCons::ensureProofMacroArraysNormalizeConstant` in `src/rewriter/basic_rewrite_rcons.{h,cpp}` to elaborate `ProofRewriteRule::MACRO_ARRAYS_NORMALIZE_CONSTANT` into existing trust-free CPC/RARE rules (no new CPC signature rules required):

- **Overwrite and swap steps:** Walks the outer constant `store` down the normalized `store` chain using `TConvProofGenerator` with existing RARE rules `array-store-overwrite` (when matching an existing index) and `array-store-swap` (when sorting indices or pushing a default-value write down to the base constant array).
- **Default-value elimination:** At the base `(store ((as const (Array T U)) d) i d)`, proves equality to `((as const (Array T U)) d)` via `arrays-select-const` (`(select (const d) i) = d`), congruence + symmetry (`(store (const d) i d) = (store (const d) i (select (const d) i))`), and RARE `array-store-self`.
- **Fallback:** If a finite index sort flips the underlying base constant array (`baseLhs != baseRhs`), safely returns `false` to fall back to the existing behavior.

- **Focused upstream tests:** Adds `regress0/proofs/cpc-arrays-normalize-constant.smt2` and `regress0/proofs/cpc-arrays-normalize-constant-multi.smt2` (both with `--check-proofs --check-proofs-complete`) in `test/regress/cli/CMakeLists.txt`.

## Usage

- **Reproduce:** `just repro` (checks out `cvc5-1.5.0` into `./cvc5`, dumps the CPC proof with `../script/tool.sh cvc5 1.5.0`, displays the `:rule trust` step, and confirms `ethos` reports `incomplete`).
- **Verify fix:** `just fix` (applies `fix.patch` to `./cvc5`, rebuilds if C++ sources changed, and requires zero `:rule trust` steps and `ethos` output `correct`).
- **Run repo tests:** `just test` (applies `fix.patch`, builds `cvc5` with assertions and unit tests, runs all `cvc5` repository tests via `ctest`, and runs CPC verification with `ethos` on the new focused tests).
- **Clean:** `just clean` (deletes `./cvc5`, `out/`, and any generated files).
