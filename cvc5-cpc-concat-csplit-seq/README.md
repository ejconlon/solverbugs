# cvc5 CPC `concat_csplit` fails Ethos verification on `Seq` concatenation

`cvc5` 1.5.0 emits a CPC proof step using rule `concat_csplit` on a `Seq` term whose right-hand side is `(str.++ (seq.unit 2) (as seq.empty (Seq Int)))`. `ethos` 0.3.0 rejects the proof against `cvc5`'s own `proofs/eo/cpc/Cpc.eo` signature because the `concat_csplit` side condition evaluates to `false`.

- **Affected versions:** `cvc5` 1.5.0 (tag `cvc5-1.5.0`, commit `2a078f0693`) with `ethos` 0.3.0 (tag `ethos-0.3.0`).
- **Component:** `cvc5` strings/sequences proof rule `concat_csplit` (`proofs/eo/cpc/rules/Strings.eo` and/or `cvc5` string solver proof generation).
- **Upstream status:** Not yet reported on `cvc5/cvc5`.
- **Patch status:** Not yet written (`fix.patch` absent).

## Minimal reproduction

See [repro.smt2](repro.smt2):

```smt2
(set-logic QF_SLIA)
(declare-const x Int)
(declare-const y Int)
(declare-const s (Seq Int))
(assert (= (seq.++ s (seq.unit x)) (seq.++ (seq.unit 1) (seq.unit 2))))
(assert (= (seq.++ (seq.unit x) (seq.unit y)) (seq.++ (seq.unit 3) (seq.unit 4))))
(check-sat)
```

## Observed vs. expected output

- **Observed:** `cvc5` returns `unsat` with a 0-trust CPC proof, then `ethos` aborts with:

  ```text
  Error: out/repro.cpc:78.52: A step of rule concat_csplit failed to check.
  Evaluation failed: (eo::requires false true ...)
  ```

- **Expected:** `ethos` checks `out/repro.cpc` against `cvc5/proofs/eo/cpc/Cpc.eo` and prints `correct`.

## Usage

- **Reproduce:** `just repro` (checks out `cvc5-1.5.0` into `./cvc5`, dumps the CPC proof with `../script/tool.sh cvc5 1.5.0`, and verifies the failure with `../script/tool.sh ethos 0.3.0`).
- **Verify fix:** `just fix` (applies `fix.patch` to `./cvc5`, rebuilds `cvc5` if C++ sources changed, and requires `ethos` to report `correct` with zero `:rule trust` steps).
- **Clean:** `just clean` (deletes `./cvc5`, `out/`, and any generated files).
