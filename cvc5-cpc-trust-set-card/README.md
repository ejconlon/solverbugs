# cvc5 emits `:rule trust` in CPC proofs for finite set cardinality (`set.card`)

`cvc5` 1.5.0 solves `set.card` queries under `:sets-exp true` as `unsat`, but emits `:rule trust` steps in its CPC proofs for both cardinality theory inferences (`THEORY_INFERENCE_SETS`) and cardinality theory rewrites (`TRUST_THEORY_REWRITE`), causing `ethos` 0.3.0 to report `incomplete` instead of `correct`.

- **Affected versions:** `cvc5` 1.5.0 (tag `cvc5-1.5.0`, commit `2a078f0693`) with `ethos` 0.3.0 (tag `ethos-0.3.0`).
- **Component:** `cvc5` sets cardinality solver / CPC proof generation (`src/theory/sets/cardinality_extension.*`, `proofs/eo/cpc/expert/rules/SetsExt.eo`).
- **Upstream status:** Not yet separately reported on `cvc5/cvc5`.
- **Patch status:** Fix written in [fix.patch](fix.patch).

## Minimal reproductions

- **Cardinality theory inference (`THEORY_INFERENCE_SETS`) — [repro.smt2](repro.smt2):**

  ```smt2
  (set-logic QF_ALL)
  (set-option :sets-exp true)
  (declare-const s (Set Int))
  (assert (set.member 0 s))
  (assert (set.member 1 s))
  (assert (not (>= (set.card s) 2)))
  (check-sat)
  ```

- **Cardinality theory rewrite (`TRUST_THEORY_REWRITE`) — [repro_rewrite.smt2](repro_rewrite.smt2):**

  ```smt2
  (set-logic QF_ALL)
  (set-option :sets-exp true)
  (assert (not (= (set.card (set.union (set.singleton 0) (set.singleton 1))) 2)))
  (check-sat)
  ```

## Observed vs. expected output

- **Observed:** `cvc5` returns `unsat`, but both CPC proofs contain `:rule trust` steps (`; trust TRUST THEORY_INFERENCE_SETS` on `repro.smt2` and `; trust TRUST_THEORY_REWRITE` on `repro_rewrite.smt2`), and `ethos` prints `incomplete`.
- **Expected:** Complete CPC proofs with zero `:rule trust` steps, where `ethos` prints `correct`.

## Fix

See [fix.patch](fix.patch), which resolves both `:rule trust` sources in `cvc5` 1.5.0 and its CPC expert signature:

- **Cardinality theory rewrites (`TRUST_THEORY_REWRITE`, `src/theory/sets/theory_sets_rewriter.cpp`):** Reorders `case Kind::SET_CARD` in `TheorySetsRewriter::postRewrite` so `SET_EMPTY`, `SET_SINGLETON`, `SET_UNION`, and `SET_MINUS` are handled before the monolithic `node[0].isConst()` shortcut (returning `REWRITE_AGAIN_FULL` when `node[0]` is a constant union/difference). This lets `cvc5`'s existing RARE rules in `src/theory/sets/rewrites-card` (`sets-card-union`, `sets-card-singleton`, `sets-card-emp`, already exported in `RewritesExpert.eo`) prove constant-set cardinality evaluations step-by-step with zero `:rule trust` steps.
- **Cardinality theory inferences (`THEORY_INFERENCE_SETS`):** Adds two sound expert proof rules — `ProofRule::SETS_CARD_POSITIVE` (`(>= (set.card S) 0)`) and `ProofRule::SETS_CARD_MINIMAL` (`(set.member x_1 S) ... (set.member x_k S)` plus `(distinct x_1 ... x_k)` when `k > 1` entails `(>= (set.card S) k)`) — across `include/cvc5/cvc5_proof_rule.h`, `src/api/cpp/cvc5_proof_rule_template.cpp`, `src/proof/eo/eo_printer.cpp`, `src/theory/sets/proof_checker.cpp`, `src/theory/sets/infer_proof_cons.cpp`, and `proofs/eo/cpc/expert/rules/SetsExt.eo` (which checks the membership list and matching `distinct` list strictly via `$sets_card_minimal` / `$sets_card_minimal_rec`).

- **Focused upstream tests:** Adds `regress0/proofs/cpc-sets-card-minimal.smt2`, `cpc-sets-card-positive.smt2`, and `cpc-sets-card-const-union.smt2` (all with `--check-proofs --check-proofs-complete`) in `test/regress/cli/CMakeLists.txt`.

## Usage

- **Reproduce:** `just repro` (checks out `cvc5-1.5.0` into `./cvc5`, dumps CPC proofs for both cases with `../script/tool.sh cvc5 1.5.0`, displays the `:rule trust` steps, and confirms `ethos` reports `incomplete`).
- **Verify fix:** `just fix` (applies `fix.patch` to `./cvc5`, rebuilds if C++ sources changed, and requires zero `:rule trust` steps and `ethos` output `correct` on both cases).
- **Run repo tests:** `just test` (applies `fix.patch`, builds `cvc5` with assertions and unit tests, runs all `cvc5` repository tests via `ctest`, and runs CPC verification with `ethos` on the new focused tests).
- **Clean:** `just clean` (deletes `./cvc5`, `out/`, and any generated files).
