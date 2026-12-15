[Collection](../README.md) · [中文主页](../README_CN.md) · [Certificate](first22.json) · [Checker](verify.py) · [Primality code](primality.py)

# ES-005 · One denominator shared by 22 consecutive decompositions

**Exact computational certificate for a single 142-digit prime.** The maximum is for this prime and the specified starting shift. No global record or arbitrary-length result is claimed.

```text
p = 2346854658988432625779602345529365431485761066603684829875502179498347637172862970796223794967980051779700370940918051882362156364620951132641
```

Set $x_m=(p+m)/4$. Can a single denominator $Y$ occur in a representation of $4/p$ for each of **several consecutive values of $x_m$**? The other denominator $Z_m$ is allowed to change.

| Shifts | What the certificate verifies |
| --- | --- |
| 3 and 7 | Neither first denominator can be completed. |
| 11 | Six unordered pairs give 12 possible values for the shared denominator. |
| 11, 15, …, 95 | Exactly one of those 12 works beyond the first position. It works at all 22 positions. |
| 99 | That same denominator no longer works. Other decompositions at 99 are outside the claim. |

The shared denominator has the compact form

$$
Y=p\frac{229215p+1}{4}.
$$

For any candidate $Y$, the last denominator is forced:

$$
Z_m=\frac{p x_m Y}{4x_mY-p(x_m+Y)}.
$$

The checker tests positivity and exact divisibility. To prove that no competitor was missed at 11 it first enumerates every divisor of $(p x_{11})^2$ via the identity $(11y-px_{11})(11z-px_{11})=(px_{11})^2$. The same procedure handles 3 and 7. The sets before filtering have 9, 81 and 243 divisors, respectively.

## Reproduce from the repository root

```sh
python3 ES-005/verify.py
python3 ES-005/verify.py --full
```

`--full` prints the shared denominator and each step. [The primality reader](primality.py) checks small leaves by trial division and larger nodes by multiplicative or elliptic order certificates. At a node $n$, the certified prime order $q$ satisfies $(q-1)^2>4n$. If $n$ were composite, reduction at a prime divisor $s\le\sqrt n$ would give an element of order $q$ in a group with at most $2s+1$ elements, a contradiction. For elliptic nodes the checker verifies good reduction and invertible denominators throughout the point arithmetic.

## 中文摘要

在上述素数上，固定首分母 $x_m$，要求同一个 $Y$ 能与不同的 $Z_m$ 组成分解。位移 3 和 7 无解；从 11 开始，12 个候选 $Y$ 中有 11 个只持续一项，另一个恰好持续 22 项，至 95 为止。99 处失效的是这个指定的 $Y$。本目录已包含全部必需的素性证书和验证代码，读者无需下载原始搜索环境。
