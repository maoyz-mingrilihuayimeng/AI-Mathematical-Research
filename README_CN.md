# AI 辅助数学研究

**埃尔德什–施特劳斯研究集** · [English](README.md) · [版本记录](RELEASES.md) · [引用信息](CITATION.cff)

[![自动复核状态](https://github.com/maoyz-mingrilihuayimeng/AI-Mathematical-Research/actions/workflows/verify.yml/badge.svg?branch=main)](https://github.com/maoyz-mingrilihuayimeng/AI-Mathematical-Research/actions/workflows/verify.yml) · [复核范围](.github/workflows/verify.yml)：六项研究的 Python 有限检查，以及 ES-001 已公开 Lean 命题的公理审计与内核重放。

## ES-001 · 第一个分母可以离 $r^2/4$ 多近？

[![素数 r = 9349928570761 的前 40 个合法位移全部失败，第一个成功位移为 163，已通过 Lean 验证。](assets/es001.png)](ES-001/README_CN.md)

对[指定的素数族](ES-001/README_CN.md)，固定第一个分母 $x=(r^2+A)/4$，再问能否找到正整数 $y,z$，使 $4/r^2=1/x+1/y+1/z$。图中每个空心圆代表一个已排除的位移。这个例子推翻了 159 这一候选统一上界。

**v0.4.0 的 Lean 核验范围**：最小成功位移恰为 163，位移 19 的两组样本分别有 3 和 0 组无序解，且第 5 节的同余类构造成立。数量下界、无穷多性和无界性的推导以[移位二次型素数计数定理的特例](ES-001/lean/Density.lean#L28)为明确前提。该外部定理本身尚未在此形式化。研究对象是受限素数族的位移问题，原猜想仍待解决。

[中文证明](ES-001/README_CN.md) · [英文论文](ES-001/ES-001.pdf) · [最小位移证明](ES-001/lean/ES001.lean) · [周期反例](ES-001/lean/Period.lean) · [核验范围与复现方法](ES-001/lean/)

## 研究成果与计算附录

| 编号 | 核心问题 | 证据与边界 |
| :--- | :--- | :--- |
| [ES-001](ES-001/README_CN.md) | 最小位移 **163** 与周期 **1444** 反例 | [Lean 命题审计](ES-001/lean/SectionAudit.lean) · [第 5 节前提](ES-001/lean/Density.lean#L28) · [本机重放记录](ES-001/lean/sections-verification.txt) |
| [ES-004](ES-004/) | 怎样用两个互补指标缩短完整枚举的索引范围？ | [证明稿](ES-004/bounds.zh.md)；两种枚举在 76 个素数的 [2,363 组解](ES-004/solutions.csv) 上一致 |
| [ES-005](ES-005/) | 同一个分母能否在连续多个位置使用？ | [142 位素数的证书](ES-005/first22.json)：从位移 11 开始恰好连续 22 项 |
| [ES-006](ES-006/) | 给定模数能否决定 59 处的成败？ | 2,065 对反例；[每对至少一方在更早位置有解](ES-006/earlier.csv)，满足更强筛选条件的配对为零 |

## 公开征求审阅的草稿

以下两项的程序核验范围限于常数和有限模型。渐近论证仍需独立审查。

- **[ES-002 · 连续失败段为何出现 240？](ES-002/draft.zh.md)** 重点检查第 3 节的联合概率模型转移、第 5.4 节含大素因子的估计。[临界值复算](ES-002/verify.py)
- **[ES-003 · 异常集估计的候选系数](ES-003/)** 固定 $0<c<0.393895$ 的候选上界。重点检查[多素数分块](ES-003/block_v1.md)中重叠项的处理和误差控制。[数值证书](ES-003/verify.py)

## 本地复核

下载仓库后，在根目录使用 Python 3.9 或更高版本执行，依赖仅为标准库：

```sh
python3 verify_all.py             # 六项材料的有限检查
python3 verify_all.py --extended  # 补充枚举、负例测试和数据再生成
```

Lean 内核重放请另按 [ES-001 复核说明](ES-001/lean/) 操作。版本范围与变动见[发布记录](RELEASES.md)。

研究由项目发起人组织，AI 参与探索、推导、编程、核验和撰稿。各手稿尚未经过外部同行评审，未主张首创性。欢迎在 [Issues](https://github.com/maoyz-mingrilihuayimeng/AI-Mathematical-Research/issues) 中提供勘误和相关文献，请标注编号、版本与具体推导步骤。
