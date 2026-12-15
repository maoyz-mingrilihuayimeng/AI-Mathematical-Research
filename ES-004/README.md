[Collection](../README.md) · [中文主页](../README_CN.md) · [All 2,363 rows](solutions.csv) · [Reproduction code](verify.py)

# ES-004 · Two complementary indices for enumerating solutions

**Proof manuscript with finite cross-checks.** The claim concerns how to list all decompositions for a specified prime, not how to guarantee one exists. The proof is open to review and has not been formalized in Lean.

## The reduction

Fix a prime $p\equiv1\pmod{24}$. Group the two denominators with the same divisibility by $p$, and strip their common factor of $p$ if present. Write the solution as $(x,y,pN)$ in Type I or $(px,py,N)$ in Type II, with $x<y$. Use $(r,t)=(p,1)$ or $(1,p)$, respectively. Set

$$
n=xy/N,\qquad s=Nx/y,\qquad h=\min(n,s).
$$

The indices are positive integers satisfying $ns=x^2$. Tracking the smaller one yields the bounds

$$
 h<\frac{3p+1}{8}\quad\text{(Type I)},\qquad h<\frac{p+3}{8}\quad\text{(Type II)}.
$$

For example, the Type I solution $(20,220,4015)$ at $p=73$ has $N=55$, so $n=80$ but $s=5$. It is recovered at index 5. This illustrates why the second table matters.

## Proof outline

Put $c=(4N-t)/r$ and write $x=bg$, $y=vg$ with $\gcd(b,v)=1$. Clearing denominators gives $cbvg=N(b+v)$. The coprimalities in [Part I](parametrization.zh.md) give $N=\alpha bv$, $b+v=ck$, $g=\alpha k$. Consequently $h=\alpha\min(b^2,k^2)$. If $b\le k$ then $bv-(c-1)b^2=cb(k-b)\ge0$. If $b>k$, then $bv-(c-1)k^2=(b-k)((c-1)k-b)>0$ because $b<v$. Thus

$$
h\le \frac{N}{c-1}=\frac{rc+t}{4(c-1)}\le\frac{3r+t}{8}.
$$

Equality at the last endpoint would force $c=3$, $b=k=1$, $v=2$, contradicting odd $N$. [Part II](bounds.zh.md) gives the inverse tables and families approaching the two leading constants for **this index across all solutions**. The number of indices is linear in $p$; each still requires divisor arithmetic. No linear-time claim is made.

### Chinese manuscript · 中文证明稿

1. [统一参数化](parametrization.zh.md)：两类分解的同一因子对判据及其逆变换。
2. [互补指标与界](bounds.zh.md)：两张表按 $h$ 枚举，相等时统一归入 $n$ 分支，以免重复；给出主项系数最优性的构造。
3. [II 类附录](type-ii.zh.md)：严格子族 $k=1$ 的限制、首个遗漏素数 409 及放宽后的分解。

The underlying two types and related factor identities precede this note. See [Elsholtz and Tao, Section 2](https://arxiv.org/abs/1107.1010). The focus here is the complementary index and disjoint enumeration. No priority claim is made.

## Reproduce

```sh
python3 ES-004/verify.py
python3 ES-004/strict.py
```

The first command compares two enumerations: a scan over the smallest denominator $p/4<X\le 3p/4$, and the complementary tables. For all 76 eligible primes up to 5,000 the two lists agree, with 2,363 unordered solutions and no duplicates. The [CSV](solutions.csv) records the sorted original denominators `X,Y,Z`, type, index `h` and branch. Regenerate with `python3 ES-004/verify.py --csv`.

The [second check](strict.py) separately tests the strict Type II slice on 9,732 eligible primes up to one million. It misses nine primes: 409, 577, 5569, 9601, 23929, 83449, 102001, 329617 and 712321. In each case an enlarged Type II search succeeds at $n\le16$.
