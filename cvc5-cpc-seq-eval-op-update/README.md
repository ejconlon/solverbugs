# cvc5 CPC `seq-eval-op` fails Ethos verification on `seq.update` (`str.update`)

`cvc5` 1.5.0 emits a CPC proof step using rule `seq-eval-op` to evaluate a ground `seq.update` (emitted as `str.update`), and `ethos` 0.3.0 rejects that proof against `cvc5`'s own `proofs/eo/cpc/Cpc.eo` signature because `$seq_eval` in `proofs/eo/cpc/rules/Strings.eo` does not define a case for `str.update`.

- **Affected versions:** `cvc5` 1.5.0 (tag `cvc5-1.5.0`, commit `2a078f0693`) with `ethos` 0.3.0 (tag `ethos-0.3.0`).
- **Component:** `cvc5` CPC signature (`proofs/eo/cpc/rules/Strings.eo`, `$seq_eval` / `seq-eval-op`).
- **Upstream status:** Not yet reported on `cvc5/cvc5` for `str.update` / `seq.update` (closest related issue is `cvc5/cvc5#13217` on `$seq_eval` with `str.indexof`).
- **Patch status:** Not yet written (`fix.patch` absent).

## Minimal reproduction

See [repro.smt2](repro.smt2):

```smt2
(set-logic QF_SLIA)
(assert (not (= (seq.update (seq.++ (seq.unit 1) (seq.unit 2) (seq.unit 3)) 1 (seq.unit 4))
                (seq.++ (seq.unit 1) (seq.unit 4) (seq.unit 3)))))
(check-sat)
```

## Observed vs. expected output

- **Observed:** `cvc5` returns `unsat` with a 0-trust CPC proof, then `ethos` aborts with:

  ```text
  Error: out/repro.cpc:20.40: A step of rule seq-eval-op failed to check.
  Evaluation failed: ... (str.update ...)
  ```

- **Expected:** `ethos` checks `out/repro.cpc` against `cvc5/proofs/eo/cpc/Cpc.eo` and prints `correct`.

## Usage

- **Reproduce:** `just repro` (checks out `cvc5-1.5.0` into `./cvc5`, dumps the CPC proof with `../script/tool.sh cvc5 1.5.0`, and verifies the failure with `../script/tool.sh ethos 0.3.0`).
- **Verify fix:** `just fix` (applies `fix.patch` to `./cvc5`, skips rebuilding `cvc5` when only `proofs/eo/` files change, and requires `ethos` to report `correct` with zero `:rule trust` steps).
- **Clean:** `just clean` (deletes `./cvc5`, `out/`, and any generated files).
