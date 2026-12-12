# cvc5 errors on array write-chains connecting two different constant arrays

With `:arrays-exp true`, `cvc5` 1.5.0 aborts with an unsupported-feature error when two stores onto different constant arrays (`const 0` and `const 2`) are equated in `QF_ALIA`, even though the query is straightforwardly `unsat` over the infinite index sort `Int`.

- **Affected versions:** `cvc5` 1.4.2 and `cvc5` 1.5.0 (tag `cvc5-1.5.0`, commit `2a078f0693`).
- **Component:** `cvc5` array theory solver (`src/theory/arrays/`).
- **Upstream status:** Not yet reported on `cvc5/cvc5`.
- **Patch status:** Not yet written (`fix.patch` absent).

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

## Usage

- **Reproduce:** `just repro` (checks out `cvc5-1.5.0` into `./cvc5` and runs `../script/tool.sh cvc5 1.5.0 --lang=smt2 --produce-models repro.smt2`).
- **Verify fix:** `just fix` (applies `fix.patch` to `./cvc5`, builds `cvc5/build/bin/cvc5`, and requires `unsat`).
- **Clean:** `just clean` (deletes `./cvc5`, `out/`, and any generated files).
