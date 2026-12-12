# cvc5 emits `:rule trust` in CPC proofs for finite set cardinality (`set.card`)

`cvc5` 1.5.0 solves `set.card` queries under `:sets-exp true` as `unsat`, but emits `:rule trust` steps in its CPC proofs for both cardinality theory inferences (`THEORY_INFERENCE_SETS`) and cardinality theory rewrites (`TRUST_THEORY_REWRITE`), causing `ethos` 0.3.0 to report `incomplete` instead of `correct`.

- **Affected versions:** `cvc5` 1.5.0 (tag `cvc5-1.5.0`, commit `2a078f0693`) with `ethos` 0.3.0 (tag `ethos-0.3.0`).
- **Component:** `cvc5` sets cardinality solver / CPC proof generation (`src/theory/sets/cardinality_extension.*`, `proofs/eo/cpc/expert/rules/SetsExt.eo`).
- **Upstream status:** Not yet separately reported on `cvc5/cvc5`.
- **Patch status:** Not yet written (`fix.patch` absent).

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

## Usage

- **Reproduce:** `just repro` (checks out `cvc5-1.5.0` into `./cvc5`, dumps CPC proofs for both cases with `../script/tool.sh cvc5 1.5.0`, displays the `:rule trust` steps, and confirms `ethos` reports `incomplete`).
- **Verify fix:** `just fix` (applies `fix.patch` to `./cvc5`, rebuilds if C++ sources changed, and requires zero `:rule trust` steps and `ethos` output `correct` on both cases).
- **Clean:** `just clean` (deletes `./cvc5`, `out/`, and any generated files).
