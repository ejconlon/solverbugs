# cvc5 emits `:rule trust` for nonlinear real CAD covering (`ARITH_NL_COVERING_*`)

`cvc5` 1.5.0 proves simple `QF_NRA` real-division identities (`a/(a+b) + b/(a+b) = 1` for `a > 0, b > 0`) as `unsat`, but emits 17 `:rule trust` steps (`ARITH_NL_COVERING_DIRECT` and `ARITH_NL_COVERING_RECURSIVE`) in the CPC proof, causing `ethos` 0.3.0 to report `incomplete` instead of `correct`.

- **Affected versions:** `cvc5` 1.5.0 (tag `cvc5-1.5.0`, commit `2a078f0693`) with `ethos` 0.3.0 (tag `ethos-0.3.0`).
- **Component:** `cvc5` nonlinear arithmetic CAD covering proof generation (`src/theory/arith/nl/coverings/`).
- **Upstream status:** Known architectural gap in `cvc5` CAD covering proof production; no dedicated open issue found on `cvc5/cvc5`.
- **Patch status:** Not feasible as a localized patch (`fix.patch` absent; requires a full CAD proof calculus in `cvc5` and CPC).

## Minimal reproduction

See [repro.smt2](repro.smt2):

```smt2
(set-logic QF_NRA)
(declare-const a Real)
(declare-const b Real)
(assert (> a 0.0))
(assert (> b 0.0))
(assert (not (= (+ (/ a (+ a b)) (/ b (+ a b))) 1.0)))
(check-sat)
```

## Observed vs. expected output

- **Observed:** `cvc5` returns `unsat`, emitting 17 `:rule trust` steps (`ARITH_NL_COVERING_DIRECT` and `ARITH_NL_COVERING_RECURSIVE`), and `ethos` prints `incomplete`.
- **Expected:** Complete CPC proof with zero `:rule trust` steps, where `ethos` prints `correct`.

## Fix status

Not fixed locally. In `cvc5` 1.5.0, `CoveringsProofGenerator` (`src/theory/arith/nl/coverings/proof_generator.cpp`) explicitly emits `TrustId::ARITH_NL_COVERING_DIRECT` and `TrustId::ARITH_NL_COVERING_RECURSIVE` for LibPoly cylindrical algebraic decomposition (CAD) covering cells over real algebraic root bounds (`@indexed_root_predicate`), and `CoveringsProofRuleChecker` (`src/theory/arith/nl/coverings/proof_checker.h`) performs no checking. Replacing those `:rule trust` steps soundly requires certifying real root isolation, sign-invariant cell intervals, and resultant/discriminant projections in Eunoia/CPC, which is an active multi-component upstream architecture effort rather than a localized bug fix.

## Usage

- **Reproduce:** `just repro` (checks out `cvc5-1.5.0` into `./cvc5`, dumps the CPC proof with `../script/tool.sh cvc5 1.5.0`, summarizes the `:rule trust` steps, and confirms `ethos` reports `incomplete`).
- **Verify fix:** `just fix` (applies `fix.patch` to `./cvc5`, rebuilds if C++ sources changed, and requires zero `:rule trust` steps and `ethos` output `correct`).
- **Clean:** `just clean` (deletes `./cvc5`, `out/`, and any generated files).
