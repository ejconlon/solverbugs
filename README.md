# solverbugs

Minimal, self-contained reproductions and patches for upstream SMT solver and proof-checker bugs.

## Tool runner

Use [script/tool.sh](script/tool.sh) to download and invoke pinned upstream release binaries for `cvc5` or `ethos`:

```sh
./script/tool.sh cvc5 1.5.0 --version
./script/tool.sh ethos 0.3.0 --help
```

Binaries are downloaded once from the official GitHub releases, verified against pinned SHA-256 archive digests (for the 3 most recent releases of each tool: `cvc5` `1.5.0`, `1.4.2`, `1.4.1` and `ethos` `0.3.0`, `0.2.5`, `0.2.4`; unpinned versions error out), and cached inside the gitignored `.bin/` directory (override with `SOLVERBUGS_BIN_DIR`).

## Subdirectory workflow

Each bug directory contains a checked-in minimal `.smt2` test case, a `README.md`, a `.gitignore`, and a `justfile` exposing three standard recipes:

- **`just repro`:** Clones or resets the affected solver checkout locally inside the bug directory, runs the pinned release binary via `../script/tool.sh`, and demonstrates the bug on the checked-in `.smt2` file.
- **`just fix`:** Applies the bug directory's patch file (`fix.patch`, or `cvc5.patch` / `ethos.patch` for multi-repo bugs) to the local checkout, rebuilds when C++ sources are modified, and verifies the bug is resolved.
- **`just test`:** (On fixed cases) Applies the patch (including focused upstream regression tests), builds the repository's test targets, and runs all repository tests via `ctest` (plus `--tester cpc` on focused `cvc5` proof tests).
- **`just clean`:** Removes local solver checkouts, build directories, and generated proof/log outputs inside the bug directory.

## Bugs

- **[cvc5-cpc-seq-eval-op-update](cvc5-cpc-seq-eval-op-update/README.md):**
  - **Tools:** `cvc5` 1.5.0, `ethos` 0.3.0
  - **Symptom:** `ethos` rejects `cvc5`'s CPC proof (`A step of rule seq-eval-op failed to check`) because `$seq_eval` in `proofs/eo/cpc/rules/Strings.eo` omits `str.update`.
  - **Upstream status:** Not yet reported on `cvc5/cvc5` (closest related issue: `cvc5/cvc5#13217`).
  - **Fix:** [fix.patch](cvc5-cpc-seq-eval-op-update/fix.patch) (pure `.eo` fix; verified `ethos` `correct`, 0 trust).
- **[cvc5-cpc-concat-csplit-seq](cvc5-cpc-concat-csplit-seq/README.md):**
  - **Tools:** `cvc5` 1.5.0, `ethos` 0.3.0
  - **Symptom:** `ethos` rejects `cvc5`'s CPC proof (`A step of rule concat_csplit failed to check`) on a concrete `Seq` concatenation step.
  - **Upstream status:** Not yet reported on `cvc5/cvc5`.
  - **Fix:** [fix.patch](cvc5-cpc-concat-csplit-seq/fix.patch) (pure `.eo` fix; verified `ethos` `correct`, 0 trust).
- **[cvc5-cpc-trust-arrays-normalize-constant](cvc5-cpc-trust-arrays-normalize-constant/README.md):**
  - **Tools:** `cvc5` 1.5.0, `ethos` 0.3.0
  - **Symptom:** `cvc5` emits `:rule trust` (`THEORY_REWRITE macro-arrays-normalize-constant`) in CPC proofs for redundant stores onto constant arrays, causing `ethos` to report `incomplete`.
  - **Upstream status:** Not yet reported on `cvc5/cvc5`.
  - **Fix:** [fix.patch](cvc5-cpc-trust-arrays-normalize-constant/fix.patch) (`cvc5` C++ proof elaboration using existing CPC/RARE rules; verified `ethos` `correct`, 0 trust).
- **[cvc5-array-write-chain-const-arrays](cvc5-array-write-chain-const-arrays/README.md):**
  - **Tools:** `cvc5` 1.4.2, `cvc5` 1.5.0
  - **Symptom:** `cvc5` errors (`Array theory solver does not yet support write-chains connecting two different constant arrays`) on a valid UNSAT `QF_ALIA` query under `:arrays-exp true`.
  - **Upstream status:** Not yet reported on `cvc5/cvc5`.
  - **Fix:** [fix.patch](cvc5-array-write-chain-const-arrays/fix.patch) (`cvc5` array solver congruence-lemma fix; verified `unsat` + `ethos` `correct` on UNSAT cases and `--check-models` on SAT cases).
- **[cvc5-cpc-trust-set-card](cvc5-cpc-trust-set-card/README.md):**
  - **Tools:** `cvc5` 1.5.0, `ethos` 0.3.0
  - **Symptom:** `cvc5` emits `:rule trust` (`THEORY_INFERENCE_SETS` and `TRUST_THEORY_REWRITE`) in CPC proofs for finite set cardinality (`set.card`), causing `ethos` to report `incomplete`.
  - **Upstream status:** Not yet separately reported on `cvc5/cvc5`.
  - **Fix:** [fix.patch](cvc5-cpc-trust-set-card/fix.patch) (`cvc5` C++ + `SetsExt.eo` rules `sets_card_positive`/`sets_card_minimal` + `SET_CARD` rewriter ordering; verified `ethos` `correct`, 0 trust on both cases).
- **[cvc5-ethos-sep-logic-proof](cvc5-ethos-sep-logic-proof/README.md):**
  - **Tools:** `cvc5` 1.5.0, `ethos` 0.3.0
  - **Symptom:** `cvc5` emits `:rule trust` (`THEORY_LEMMA`, `THEORY_INFERENCE_SEP`) for separation logic queries and `ethos` fails to parse `(declare-heap ...)` in `--reference` files.
  - **Upstream status:** Not yet reported on `cvc5/cvc5` or `cvc5/ethos`.
  - **Fix:** Partial — [ethos.patch](cvc5-ethos-sep-logic-proof/ethos.patch) fixes `declare-heap` reference parsing in `ethos`; `cvc5` `THEORY_SEP` proof generation remains an unimplemented subsystem.
- **[cvc5-cpc-trust-nl-covering](cvc5-cpc-trust-nl-covering/README.md):**
  - **Tools:** `cvc5` 1.5.0, `ethos` 0.3.0
  - **Symptom:** `cvc5` emits `:rule trust` (`ARITH_NL_COVERING_DIRECT`, `ARITH_NL_COVERING_RECURSIVE`) in CPC proofs for `QF_NRA` real-division identities, causing `ethos` to report `incomplete`.
  - **Upstream status:** Known architectural gap; no dedicated open issue found on `cvc5/cvc5`.
  - **Fix:** Not fixed locally (requires certifying LibPoly CAD real root isolation and sign-invariant cells in CPC).
