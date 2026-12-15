# AI Mathematical Research

**Number theory · Research notes and reproducible computations** &nbsp; | &nbsp; [中文说明与证明](README_CN.md)

## ES-001 · Unbounded minimal additive shifts for a family of prime squares in the Erdős–Straus equation

[Read the paper (PDF)](ES-001/ES-001.pdf) · [LaTeX source](ES-001/main.tex) · [Certificate checker](ES-001/verify.py) · [Tests](ES-001/test_verify.py) · [Lean proof and replay](ES-001/lean/)

**Research manuscript · v0.2.0 · 15 December 2026.** A proposed absolute bound of 159 for the first successful shift fails: for the prime $r=9\,349\,928\,570\,761$, the exact minimum is **163**. In fact, the minimum can be arbitrarily large in the same restricted family.

**Lean 4.36.0 · Exact minimum 163.** [The main theorem](ES-001/lean/ES001.lean) proves membership in the specified family, rules out all earlier shifts without bounding the other denominators, and exhibits a solution at 163. [The audit](ES-001/lean/Audit.lean) restates the result directly in rational arithmetic and deduces the failure of the uniform bound 159. The period example and infinite-family result have separate evidence below.

### What is being minimized?

Let $r$ be a prime congruent to 1 modulo 12 such that every prime divisor of $(r+3)/4$ is 1 modulo 3. For each positive shift $A\equiv3\pmod4$, fix the first denominator and ask whether the following equation has positive integer solutions $y,z$:

$$
\frac{4}{r^2}=\frac{1}{x_A}+\frac{1}{y}+\frac{1}{z},\qquad x_A=\frac{r^2+A}{4}.
$$

The least successful $A$ is denoted by $A_{\min}(r)$. This question comes from the Tier 3 family of [CribaGIT's research sketch, revision `12fff3e37472`](https://github.com/CribaGIT/erdos-straus-solver/blob/12fff3e37472e978e95d35243fcd7a6c78ba859e/PROOF_SKETCH.md). The example lies outside the finite search range in that sketch. It challenges the proposed universal bound, **not the Erdős–Straus conjecture itself**.

### Results and evidence

| Result | How to check it |
| --- | --- |
| Exact minimum 163 | **Lean + Python.** Sections 2–3. Forty modular square roots certify the earlier obstructions by quadratic reciprocity. At 163 the note gives explicit denominators. |
| Failure of the proposed period 1444 at shift 19 | **Divisor enumeration in Python.** Section 4. The primes 21169 and 47161 are both 953 modulo 1444, yet give three and zero unordered pairs, respectively. |
| Infinitely many examples for each prescribed prime shift | **Written proof.** Section 5. For every fixed prime $P\ge7$ with $P\equiv3\pmod4$, infinitely many eligible primes $r$ satisfy $A_{\min}(r)=P$. The proof applies [Fuchs, Hsu, Rickards, Schindler and Stange, Theorem 1.1(2)](https://arxiv.org/abs/2504.20289) to a shifted quadratic form. |

### Reproduce the finite certificates

From the repository root, with Python 3.9 or newer. No package installation or network connection is required.

```sh
python3 ES-001/verify.py
python3 ES-001/test_verify.py
python3 -O ES-001/test_verify.py
```

The checker uses trial division, exact integer identities and full divisor enumeration for the two period examples. Expect three `PASS` lines and ten tests passing in each mode. The tests also compare the LaTeX and Lean witness tables with the checker and reject corrupted witnesses. The infinite-family theorem is a written proof, outside the scope of the program.

To rebuild the manuscript with Tectonic, run `cd ES-001 && tectonic main.tex`. The resulting `main.pdf` corresponds to the published `ES-001.pdf`.

### Context and scope

[Elsholtz and Tao, Proposition 1.6 and Section 4](https://arxiv.org/abs/1107.1010) prove a related reciprocity obstruction for Type I and Type II solutions at odd squares. This note fixes a **first denominator** and allows arbitrary positive integers for the other two. It asks which shift works first in a restricted family, not just whether a decomposition exists. The theorem used to produce infinitely many prime roots is due to Fuchs et al.; see Section 5 for the application and all congruence conditions.

### Provenance and review status

The project owner organized the investigation. AI systems contributed to mathematical exploration, derivations, code, checks and drafting. The manuscript identifies the external theorem used in the argument. The formalization covers the counterexample to 159. The manuscript has not undergone external peer review. No priority claim is made.

Corrections and related references are welcome in [Issues](https://github.com/maoyz-mingrilihuayimeng/AI-Mathematical-Research/issues). Please include the note ID, version and the relevant claim or test.
