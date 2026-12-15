# ES-001 · Lean verification of the exact minimum 163

[Paper](../ES-001.pdf) · [Main proof](ES001.lean) · [Statement audit](Audit.lean) · [Recheck script](check.sh) · [Local run](verification.txt)

For the prime `9349928570761`, Lean proves that **163 is the least successful shift**. This refutes the proposed upper bound 159 on the specified prime family. The formalization is confined to the obstruction and the concrete example (Sections 2–3 of the manuscript). The period example in Section 4 and the infinite-family result in Section 5 are outside this formalization.

## Read the claim before the proof

```lean
theorem counterexample : Eligible 9349928570761 ∧
    IsLeast {A : ℕ | Works 9349928570761 A} 163
```

`Eligible r` asserts that `r` is prime, is 1 modulo 12, and that **every** prime divisor of `(r+3)/4` is 1 modulo 3. `Works r A` asks for three positive natural numbers `x,y,z` with `4*x = r^2 + A` and the usual equality of fractions in ℚ. `IsLeast` requires both existence at 163 and a lower bound for every successful natural shift. There is no cutoff on the denominators.

[Audit.lean](Audit.lean) restates the complete target with the definitions expanded. Its proof term is the main theorem itself, so Lean checks the match by definitional equality. It also proves `ES001Audit.no_uniform_159`, the direct negation of the bound.

## Reproduce

Use the pinned Lean toolchain (`lean-toolchain`) and Mathlib commit (`lake-manifest.json`). With [elan](https://lean-lang.org/install/) and Git available, run from the repository root:

```sh
cd ES-001/lean
lake exe cache get $(awk '/^import Mathlib\./ {print $2}' ES001.lean)
lake env sh check.sh
```

The script compiles both files in sequence, checks the four axiom reports, and runs `leanchecker` separately on the two project modules against their imports. Look for the final `PASS` line **and exit code 0**. This is module replay, not a source rebuild or a fresh replay of all of Mathlib. No Python files, generated data files or external number theory programs are read by the proof.

## Proof map

| Declaration | Content |
| --- | --- |
| `ES001.divisor_of_solution` | Clears the rational equation and obtains a divisor of the square of the residual denominator in the forbidden class. |
| `ES001.obstruction` | Quadratic reciprocity and multiplicativity of the Jacobi symbol exclude such a divisor. |
| `ES001.root_prime`, `ES001.family` | Lucas witnesses establish primality; a complete factorization discharges the universal prime-factor condition. |
| `ES001.no_earlier` | Checks all 40 modular square-root witnesses and applies the obstruction. |
| `ES001.at_163` | Constructs the three denominators and checks the exact integer identity underlying the rational equality. |
| `ES001.counterexample` | Deduces the congruence for any successful shift from the defining equation and proves minimality. |

The audit expects exactly `propext`, `Classical.choice`, and `Quot.sound`. The proof uses neither `sorry` nor `native_decide`. The local verification record documents the scope and the source hashes; the Lean files are the reproducible evidence.
