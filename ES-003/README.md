[Collection](../README.md) · [中文主页](../README_CN.md) · [Numerical certificate](verify.py)

# ES-003 · A candidate constant in an exceptional-set estimate

**Open proof draft.** The numerical lower sums are reproducible. The passage from these sums to the exceptional-set inequality is under review. This entry reports no established improvement over the literature.

Let $E_4(X)$ count integers $2\le n\le X$ for which $4/n$ has no decomposition into three positive unit fractions. The draft proposes that for each fixed $0<c<0.393895$ and all sufficiently large $X$,

$$
E_4(X) \le X\exp\bigl(-c(\log X)^{3/4}\bigr).
$$

The endpoint itself is excluded. The exponent $3/4$ already appears in [D. Trybushnyi's preprint](https://arxiv.org/abs/2611.14167). Background for the constructions and divisor targets includes [Elsholtz–Tao](https://arxiv.org/abs/1107.1010) and [B. Dahan](https://arxiv.org/abs/2611.08717). These sources do not establish the coefficient proposed here.

## Reading order · 中文推导

| Part | What it contributes | Where to challenge it |
| --- | --- | --- |
| [I · 双支构造与分层平方和](base_proof.md) | Two constructions, collision removal, passage to intervals | Uniformity for a fixed integer in §§4–5; the endpoint error in §7 |
| [II · 余因子计数与两支重根](dual_v1.md) | Adds a second parameter region | Multiplicity of bad moduli and the swapped-root correction in §§4–5 |
| [III · 多素数分块与分数标签](block_v1.md) | Products of primes, conditional second moment and numerical optimization | Conductor counting, partial projections and reuse of the preceding bounds in §§3–6 |

第三篇提出最终的候选系数，依赖前两篇。数字证书计算的是给定积分模型的下界。关键待审问题是，合并重根、删去歧义标签并对未保留的坐标求和之后，模型的权重和误差是否仍适用于全部目标整数。

## Reproduce the arithmetic

```sh
python3 ES-003/verify.py
python3 ES-003/projection.py
python3 ES-003/labels.py
```

- [verify.py](verify.py) and [constants_base.py](constants_base.py) use integer and rational bounds, with decimals for display only. At mesh 4096 and at most seven prime factors, the two displayed lower bounds are approximately 0.3312254518 and 0.3938956639. Success requires strict inequalities against **0.331225 and 0.393895**.
- [projection.py](projection.py) tests the projection inequality on 26 finite models, using a fixed seed. [labels.py](labels.py) tests collisions and exact fraction identities in a finite parameter range. These are diagnostic tests of intermediate steps.
- Negative control: `python3 ES-003/verify.py 4096 4` must exit with an error. Four factors give a second lower bound near 0.3938882674, below the stated threshold. The extended collection check exercises this rejection explicitly.
