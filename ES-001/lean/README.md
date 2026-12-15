# ES-001 · Lean verification, Sections 2–5

[Paper](../ES-001.pdf) · [Expanded statements](SectionAudit.lean) · [Run all checks](check.sh) · [Sections 4–5 log](sections-verification.txt) · [中文证明](../README_CN.md)

**v0.4.0 adds a second counterexample and a conditional reduction.** Both counterexamples are checked without a prime-distribution hypothesis. The infinite-family implication has an explicit analytic premise. Read the type of a declaration alongside the output of `#print axioms`: a theorem parameter is not a declared axiom.

| Manuscript | What the code checks | Entry point |
| --- | --- | --- |
| §§2–3 | Family membership, all earlier obstructions and the exact minimum 163 | [ES001.counterexample](ES001.lean) · [expanded statement](Audit.lean) |
| §4 | The complete unordered pairs at shift 19: three for 21169 and none for 47161. Both roots are 953 modulo 1444. | [ES001.pairs21, ES001.no_pair47, ES001.no_period_1444](Period.lean) |
| §5, construction | For every allowed target prime, a reduced progression exists on which every primitively represented prime has that exact minimum. | [ES001.progression](Prescription.lean) |
| §5, distribution | From `ShiftedFormInput`: a quantitative lower bound, infinitely many roots for each target, and unbounded attained minima. | [ES001.prescribed_many, ES001.prescribed_infinite, ES001.minima_unbounded](Density.lean) |

## Analytic input

[ShiftedFormInput](Density.lean#L28) is the specialization of [Fuchs et al., Theorem 1.1(2)](https://arxiv.org/abs/2504.20289) to the polynomial $4(u^2+uv+v^2)-3$ with coprime integral coordinates. It concerns only primes in admissible arithmetic progressions. [SectionAudit.lean](SectionAudit.lean) restates both the input and conclusions, including the counting function at natural cutoffs. The external sieve theorem itself is not formalized here.

## 形式化范围与外部前提

| 核验目标 | Lean 声明 | 证明范围 |
| --- | --- | --- |
| 第 4 节：同余素数对 | [Period.lean](Period.lean) 中的 `period19`、`pairs21`、`no_pair47`、`no_period_1444` | 无外部数学假设。两枚素数模 1444 均余 953；固定 19 后，无序解各有 3 组和 0 组。 |
| 第 5 节：同余类构造 | [Prescription.lean](Prescription.lean) 中的 `progression` | 无外部数学假设。构造符合解析定理要求的进程，证明其中每个由指定二次型本原表示的素数都具有规定的最小位移。 |
| 第 5 节：数量与无界性 | [Density.lean](Density.lean) 中的 `prescribed_many`、`prescribed_infinite`、`minima_unbounded` | 以 `ShiftedFormInput` 为显式前提，推出数量下界、无穷多性和可实现最小位移的无界性。 |
| 展开命题 | [SectionAudit.lean](SectionAudit.lean) 中的 `counts`、`quantitative`、`infinitely_many`、`unbounded` | 用原始有理数方程及独立写出的计数条件匹配结论。 |

`ShiftedFormInput` 取自 [Fuchs 等人定理 1.1(2)](https://arxiv.org/abs/2504.20289) 在判别式 −3、倍数 4、平移 −3 的特例。它只谈本原表示的素数分布，不涉及单位分数。`Many` 用自然数截点，将分母移至不等式右侧。外部筛法定理本身没有在这里形式化。该输入是定理的参数，所以阅读时需要同时看定理签名与公理清单。

## Reproduce · 复核命令

Use the pinned Lean toolchain and Mathlib revision. With [elan](https://lean-lang.org/install/) and Git installed, run from the repository root:

```sh
cd ES-001/lean
lake exe cache get $(awk '/^import Mathlib\./ {print $2}' ./*.lean | sort -u)
lake env sh check.sh
```

[GitHub Actions](../../.github/workflows/verify.yml) uses the same entry point. [check.sh](check.sh) runs [check_sections.sh](check_sections.sh) first, then compiles and replays `Audit` against the same `ES001.olean`. It checks **15 axiom reports** and replays **six modules** against their imports. Expect `propext`, `Classical.choice` and `Quot.sound` in each report, a final `PASS` message and exit status 0. This is module replay, not a rebuild of all Mathlib. The Lean proofs read no Python output or external data files.

`lake env sh check.sh` 是完整入口。它先复核第 4、5 节及依赖的主模块，再核对原始的最小位移审计。请同时检查 6 个模块的内核重放、15 个声明的公理清单与最终退出码。`lake env sh check_sections.sh` 可以单独运行扩展部分。

### Local evidence

- [Sections 4–5 record](sections-verification.txt): five modules including the shared `ES001` dependency, eleven declarations. Its hashes apply to the files in this release.
- [Original record](verification.txt): two modules, four declarations. This historical record and its `check.sh` hash refer to the [v0.2.0 source tree](https://github.com/maoyz-mingrilihuayimeng/AI-Mathematical-Research/tree/v0.2.0/ES-001/lean). The current runner includes the extra checks. The original Lean declarations and the locally checked dependency pins are unchanged.

## Read the claim before the proof

```lean
theorem counterexample : Eligible 9349928570761 ∧
    IsLeast {A : ℕ | Works 9349928570761 A} 163
```

`Eligible r` asserts that `r` is prime, is 1 modulo 12, and that **every** prime divisor of `(r+3)/4` is 1 modulo 3. `Works r A` asks for three positive natural numbers `x,y,z` with `4*x = r^2 + A` and the usual equality of fractions in ℚ. `IsLeast` requires both existence at 163 and a lower bound for every successful natural shift. There is no cutoff on the denominators.

[Audit.lean](Audit.lean) restates the complete target with the definitions expanded. Its proof term is the main theorem itself, so Lean checks the match by definitional equality. It also proves `ES001Audit.no_uniform_159`, the direct negation of the bound.

## Proof map for the original counterexample

| Declaration | Content |
| --- | --- |
| `ES001.divisor_of_solution` | Clears the rational equation and obtains a divisor of the square of the residual denominator in the forbidden class. |
| `ES001.obstruction` | Quadratic reciprocity and multiplicativity of the Jacobi symbol exclude such a divisor. |
| `ES001.root_prime`, `ES001.family` | Lucas witnesses establish primality; a complete factorization discharges the universal prime-factor condition. |
| `ES001.no_earlier` | Checks all 40 modular square-root witnesses and applies the obstruction. |
| `ES001.at_163` | Constructs the three denominators and checks the exact integer identity underlying the rational equality. |
| `ES001.counterexample` | Deduces the congruence for any successful shift from the defining equation and proves minimality. |
