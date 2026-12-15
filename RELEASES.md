# Release record · 发布记录

[Collection](README.md) · [中文主页](README_CN.md) · [GitHub Releases](https://github.com/maoyz-mingrilihuayimeng/AI-Mathematical-Research/releases)

## v0.4.0 · 2026-12-15 · Extended Lean formalization of ES-001

- **Section 4:** [Period.lean](ES-001/lean/Period.lean) verifies the exact 3 versus 0 count at shift 19 and refutes the proposed period 1444.
- **Section 5:** [Prescription.lean](ES-001/lean/Prescription.lean) builds the progression without an analytic premise. [Density.lean](ES-001/lean/Density.lean) proves the distribution consequences given `ShiftedFormInput`. The cited prime-distribution theorem remains external.
- **Reproducibility:** [SectionAudit.lean](ES-001/lean/SectionAudit.lean) expands the new statements. The [CI entry point](ES-001/lean/check.sh) checks 15 axiom reports and six module replays. See the [local extension record](ES-001/lean/sections-verification.txt) and [revised paper](ES-001/ES-001.pdf).

本版扩展 ES-001 的 Lean 复核：第 4 节完成周期反例和精确计数；第 5 节完成同余类构造，并在显式外部前提下推出数量下界、无穷多性与无界性。其余研究条目的审查状态保持不变。

## [v0.3.0](https://github.com/maoyz-mingrilihuayimeng/AI-Mathematical-Research/releases/tag/v0.3.0) · 2026-12-15 · Collection edition

This collection release retained the v0.2.0 ES-001 paper and formalization.

| ID | Added in this release | Review boundary |
| --- | --- | --- |
| [002](ES-002/) | Six-section argument, rational bounds and 18 finite-group checks | Proposed probability limit |
| [003](ES-003/) | Three-part argument, corrected numerical threshold and finite model tests | Proposed exceptional-set estimate |
| [004](ES-004/) | Complementary index proof manuscript, two exact enumerations and strict-slice audit | Linear index range; factorization costs separate |
| [005](ES-005/) | Self-contained 142-digit prime certificate and reader | Exact length for the stated prime and start only |
| [006](ES-006/) | Five prime-pair data files, starting table and independent earlier witnesses | All pairs excluded by the stronger five-shift filter |

The Chinese mathematical drafts were edited for standalone reading. The English guides summarize their scope and link to the underlying arguments. The supplementary calculations use explicit runtime checks even with optimized Python. Drafts have not been externally peer-reviewed. No claim of literature priority is made.

本次发布为研究集扩充版，沿用 ES-001 v0.2.0 的论文和 Lean 证明。002、003 为待审稿；004 是带有限交叉核验的证明稿；005 是指定样本的精确证书；006 为数据附录。此次未扩大 Lean 证明范围。

## [v0.2.0](https://github.com/maoyz-mingrilihuayimeng/AI-Mathematical-Research/releases/tag/v0.2.0) · 2026-12-15

ES-001 added the Lean proof of the exact minimum 163, the expanded statement and the module replay record.

## [v0.1.0](https://github.com/maoyz-mingrilihuayimeng/AI-Mathematical-Research/releases/tag/v0.1.0) · 2026-12-15

Initial ES-001 manuscript and Python certificates.
