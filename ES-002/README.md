[Collection](../README.md) · [中文主页](../README_CN.md) · [论证全文](draft.zh.md) · [Arithmetic checks](verify.py)

# ES-002 · How long can a run of missing denominators be?

**Open proof draft · not a verified limit theorem.** This entry publishes a proposed argument for scrutiny. It is separate from the Lean proof in ES-001.

Choose a prime $p\equiv1\pmod{24}$ uniformly from $[X,2X]$. At shifts $m=3,7,11,\ldots$ up to $\log p$, fix $x_m=(p+m)/4$. A failure means that no positive integers $y,z$ complete the decomposition of $4/p$ with this $x_m$. Let $G(p)$ be the largest number of consecutive failures **anywhere** in the window, taking zero if there are none.

**Proposed limit:** $\Pr(G(p)=240)\to1$ as $X\to\infty$. This is a density statement, not a maximum over all primes. A run of 240 positions uses 240 consecutive first denominators, with the shifts increasing by four.

## Where 240 enters

For $I(u)=1-u+u\log u$, the critical value in the draft is

$$
\frac{1}{I(1/\log3)}=240.6882819886\ldots
$$

The two inequalities on either side of 1 have different jobs. Section 4 uses a second-moment estimate and a union bound against runs of 241. Section 5 attempts to show that runs of 240 survive after excluding all ways to complete a decomposition. Rounding the critical value by itself establishes neither step.

```sh
python3 ES-002/verify.py
```

Run from the repository root. The program bounds logarithms by a rational series with an explicit remainder. It checks the numerical margins with $a=0.91020$ and $\epsilon=10^{-5}$, then exhausts 18 small finite-group moment examples. It does not sample astronomical primes or certify the probabilistic model.

## Questions for reviewers · 审阅重点

1. **§3:** Does the transfer to independent labelled Poisson variables retain the stated error uniformly for up to 480 distinct shifts and after summing over the auxiliary divisor?
2. **§5.2–5.3:** When the small-prime part is specified, is the union bound over exponent vectors justified for both kinds of solutions?
3. **§5.4:** Does the weighted upper sieve retain the small exponent saving after summing over the large prime and cofactor? The margin $1-a\log 3$ is only about $0.0000431$.

[中文草稿](draft.zh.md) 给出上述候选命题的六节推导。程序逐项复算常数和有限群例子；联合分布转移、稀有事件误差与含大素因子的筛法仍需独立审阅。若发现错误，请指出具体节号和失效的估计。

**Related work.** [Baohua Wang, *Missing least denominators in the Erdős–Straus equation*](https://aixiv.online/abs/2611.03602) describes a different, conditional missing-position question in six residue classes. The overlap has been assessed at abstract level only. For supporting distribution estimates see also [Elsholtz–Tao, Appendix A](https://arxiv.org/abs/1107.1010). No priority claim is made.
