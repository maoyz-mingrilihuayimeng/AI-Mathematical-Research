# AI Mathematical Research

**Erdős–Straus collection** · [中文](README_CN.md) · [Releases](https://github.com/maoyz-mingrilihuayimeng/AI-Mathematical-Research/releases) · [Citation](CITATION.cff)

[![Verify research](https://github.com/maoyz-mingrilihuayimeng/AI-Mathematical-Research/actions/workflows/verify.yml/badge.svg?branch=main)](https://github.com/maoyz-mingrilihuayimeng/AI-Mathematical-Research/actions/workflows/verify.yml) · [What runs](.github/workflows/verify.yml): Python checks for all entries and an axiom audit and kernel replay for the published ES-001 Lean statements.

## ES-001 · How close can the first denominator be to $r^2/4$?

[![For the prime r = 9349928570761, all forty admissible shifts from 3 to 159 fail. The first success is 163, verified in Lean.](assets/es001.png)](ES-001/)

For a [specified family of primes](ES-001/README.md), fix $x=(r^2+A)/4$ and ask whether $4/r^2$ can be written as $1/x+1/y+1/z$ with positive integer denominators. The example above refutes a proposed uniform bound of 159 on the smallest successful shift. **Lean verifies the exact minimum 163**, including exclusion of every smaller shift without any search cutoff on $y,z$.

[Paper · v0.4.0](ES-001/ES-001.pdf) · [Exact minimum](ES-001/lean/ES001.lean) · [Period counterexample](ES-001/lean/Period.lean) · [Formal scope and replay](ES-001/lean/)

**What changed in v0.4.0?** Lean now verifies the two counts at shift 19 (three versus zero) and the [progression construction](ES-001/lean/Prescription.lean). The [proof of unboundedness](ES-001/lean/Density.lean) takes one explicit input: a prime-counting result for a shifted quadratic form. The external theorem itself is not formalized here. This work concerns the size of a shift in a restricted family, not a solution to the full Erdős–Straus conjecture.

## Explore the collection

| Note | Question and result | Evidence |
| :--- | :--- | :--- |
| [ES-001](ES-001/) | Exact minimum **163** and failure of period **1444** | [Lean audit](ES-001/lean/SectionAudit.lean) · [Section 5 hypothesis](ES-001/lean/Density.lean#L28) · [local replay](ES-001/lean/sections-verification.txt) |
| [ES-004](ES-004/) | How can two complementary indices enumerate the same solutions? | Proof manuscript · [2,363 solutions](ES-004/solutions.csv) checked by two enumerations |
| [ES-005](ES-005/) | A 142-digit prime with one denominator shared across **22** consecutive positions | [Exact certificate](ES-005/first22.json) and [standalone checker](ES-005/verify.py) |
| [ES-006](ES-006/) | Same residue but opposite outcomes at shift 59 | Data appendix · [2,065 pairs](ES-006/verify.py) and [the earlier-shift limitation](ES-006/earlier.csv) |

### Open drafts · feedback requested

These two entries contain proposed asymptotic arguments. The accompanying programs check arithmetic and finite models, **not the proposed theorems**.

- [ES-002 · Longest run of failures](ES-002/) — why does 240 appear? Review the transfer to a joint probability model and the large-prime estimate in [§§3–5](ES-002/draft.zh.md).
- [ES-003 · Exceptional-set estimate](ES-003/) — a candidate coefficient below 0.393895. Review the treatment of overlapping terms and the transfer from the model to integers in [Part III](ES-003/block_v1.md).

## Reproduce the finite checks

From the repository root with Python 3.9+ and no third-party packages:

```sh
python3 verify_all.py             # finite checks for all six entries
python3 verify_all.py --extended  # additional checks and negative control
```

The extended run also regenerates the ES-006 early witnesses, checks the restricted ES-004 construction through one million and rejects an insufficient ES-003 certificate. For a separate kernel replay, follow [the pinned Lean instructions](ES-001/lean/). The [release record](RELEASES.md) identifies which files and claims changed.

The project owner organized the investigation. AI systems contributed to exploration, derivations, code, validation and drafting. These manuscripts have not undergone external peer review. No priority claim is made. Please [report an error or related reference](https://github.com/maoyz-mingrilihuayimeng/AI-Mathematical-Research/issues) with the note ID, version and the specific step involved.
