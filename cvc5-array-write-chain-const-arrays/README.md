# cvc5 errors on array write-chains connecting two different constant arrays

With `:arrays-exp true`, `cvc5` 1.5.0 aborts with an unsupported-feature error when two stores onto different constant arrays (`const 0` and `const 2`) are equated in `QF_ALIA`, even though the query is straightforwardly `unsat` over the infinite index sort `Int`.

- **Affected versions:** `cvc5` 1.4.2 and `cvc5` 1.5.0 (tag `cvc5-1.5.0`, commit `2a078f0693`).
- **Component:** `cvc5` array theory solver (`src/theory/arrays/`).
- **Upstream status:** Not yet reported on `cvc5/cvc5`.
- **Patch status:** Fix written in [fix.patch](fix.patch).

## Minimal reproduction

See [repro.smt2](repro.smt2):

```smt2
(set-logic QF_ALIA)
(set-option :arrays-exp true)
(declare-const a (Array Int Int))
(declare-const i Int)
(assert (= a (store ((as const (Array Int Int)) 0) i 1)))
(assert (= a (store ((as const (Array Int Int)) 2) i 1)))
(check-sat)
```

## Observed vs. expected output

- **Observed:** `cvc5 --lang=smt2 --produce-models repro.smt2` exits 1 with:

  ```text
  (error "Array theory solver does not yet support write-chains connecting two different constant arrays")
  ```

- **Expected:** `unsat`.

## Fix

See [fix.patch](fix.patch), which replaces the `LogicException` in `TheoryArrays::mergeArrays` (`src/theory/arrays/theory_arrays.cpp`) and adds a proof-producing `InferenceManager::selectCongruenceLemma` helper (`src/theory/arrays/inference_manager.{h,cpp}`):

- **Distinct default values (`defValue1 != defValue2`):** Counts the total `store` terms `k` across both `d_mayEqualEqualityEngine` equivalence classes (including nested `store` layers in constant arrays), enumerates up to `k + 1` distinct index constants via `TypeEnumerator` (stopping early if the index sort is smaller), and emits `(=> (= a b) (= (select a c) (select b c)))` with a trust-free `REFL` + `CONG` + `SCOPE` proof. Over infinite or larger finite index sorts, pigeonhole guarantees at least one constant avoids every stored index, exposing `defValue1 = defValue2` via standard `ROW2` propagation; over small finite index sorts (such as `Bool`), enumerating all indices enforces full extensionality (allowing SAT models when every index is overwritten).
- **Distinct constant representatives with the same default value:** Skips merging them in `d_mayEqualEqualityEngine` (which treats distinct constant terms as inconsistent) so both classes retain their shared default value cleanly, and updates `computeCareGraph` not to drop read pairs on arrays that are already equal in `d_equalityEngine`.

- **Focused upstream tests:** Adds `regress0/arrays/const-arr-write-chain-unsat.smt2`, `const-arr-write-chain-multi-unsat.smt2`, `const-arr-write-chain-same-def-sat.smt2`, and `const-arr-write-chain-bool-sat.smt2` in `test/regress/cli/CMakeLists.txt`.

## Usage

- **Reproduce:** `just repro` (checks out `cvc5-1.5.0` into `./cvc5` and runs `../script/tool.sh cvc5 1.5.0 --lang=smt2 --produce-models repro.smt2`).
- **Verify fix:** `just fix` (applies `fix.patch` to `./cvc5`, builds `cvc5/build/bin/cvc5`, and requires `unsat`).
- **Run repo tests:** `just test` (applies `fix.patch`, builds `cvc5` with assertions and unit tests, runs all `cvc5` repository tests via `ctest`, and runs CPC verification with `ethos` on the new UNSAT tests).
- **Clean:** `just clean` (deletes `./cvc5`, `out/`, and any generated files).
