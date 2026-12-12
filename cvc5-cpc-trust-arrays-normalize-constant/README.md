# cvc5 emits `:rule trust` for `macro-arrays-normalize-constant` in CPC proofs

With `:arrays-exp true`, `cvc5` 1.5.0 emits a `:rule trust` step (`THEORY_REWRITE macro-arrays-normalize-constant`) when normalizing a redundant store onto a constant array (`(store ((as const (Array Int Int)) 0) 9 0) = ((as const (Array Int Int)) 0)`), causing `ethos` 0.3.0 to report `incomplete` instead of `correct`.

- **Affected versions:** `cvc5` 1.5.0 (tag `cvc5-1.5.0`, commit `2a078f0693`) with `ethos` 0.3.0 (tag `ethos-0.3.0`).
- **Component:** `cvc5` arrays RARE/CPC proof reconstruction (`src/theory/arrays/rewrites`, `proofs/eo/cpc/expert/rules/ArraysExt.eo`).
- **Upstream status:** Not yet reported on `cvc5/cvc5`.
- **Patch status:** Not yet written (`fix.patch` absent).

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

## Usage

- **Reproduce:** `just repro` (checks out `cvc5-1.5.0` into `./cvc5`, dumps the CPC proof with `../script/tool.sh cvc5 1.5.0`, displays the `:rule trust` step, and confirms `ethos` reports `incomplete`).
- **Verify fix:** `just fix` (applies `fix.patch` to `./cvc5`, rebuilds if C++ sources changed, and requires zero `:rule trust` steps and `ethos` output `correct`).
- **Clean:** `just clean` (deletes `./cvc5`, `out/`, and any generated files).
