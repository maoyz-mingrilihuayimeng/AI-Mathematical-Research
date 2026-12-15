[Collection](../README.md) · [中文主页](../README_CN.md) · [Verifier](verify.py) · [Input classes](input38.csv) · [Earlier witnesses](earlier.csv)

# ES-006 · Same residue, different outcomes at shift 59

**Computational appendix · 2,065 pairs, 4,130 distinct primes.** Each pair is congruent modulo the same integer

$$
P=36506498164594928870400.
$$

With $x=(p+59)/4$, one prime in each pair admits a completion of $4/p=1/x+1/y+1/z$ and the other does not. Thus the residue modulo this particular $P$ alone cannot decide success at 59 on the listed progressions. Every failure-side prime also has a solution at a different shift.

**Important scope restriction.** In **all 2,065 pairs**, at least one member already has a solution at one of 3, 7, 11, 15 or 23. **Zero pairs** meet the stronger condition that both members fail at all five earlier positions. The table [earlier.csv](earlier.csv) supplies a positive witness per pair; it does not assert that the reported shift is the smallest one.

## Selection and evidence

- The fixed starting table contains 2,325 representatives `n`, with `base` their projection modulo 14186404213581600. Its status is input data, not an exhaustive classification of all residue classes.
- Remove rows for which one of $n+257$, $n+15520679$, $n+385999$ is divisible by 329987, 12312120, 67106600, respectively. The disjoint removal counts are 85, 53 and 122. The remaining 2,065 representatives project to 17 base classes.
- `paired-LO-HI.jsonl` stores the sorted rows with zero-based indices in `[LO, HI)`. Each line contains `n` and two records `yes`, `no` with `p=n+jP`, a triple `xyz`, and recursive primality certificates `cert`. Integers must be read at full precision.
- At a prime-certificate node for $n$, `fs` factors $n-1$, and `g` has full order modulo each prime divisor, verified recursively using `sub`. The checker uses trial division below 20,000.
- On the failure side $t=(p+59)/1740$ is also prime and $N=px=3\cdot5\cdot29\cdot p\cdot t$. Enumerating all $3^5$ divisors of $N^2$ misses exactly the target $-N\equiv52\pmod{59}$ among nonzero residues. This excludes all completions by $(59y-N)(59z-N)=N^2$.
- Each supplementary CSV row contains `n,side,shift,d`. At the recorded shift $m$, set $N=p(p+m)/4$. Recover the last two denominators as $(N+d)/m$ and $(N+N^2/d)/m$. The checker tests divisibility, positivity and the original equation.

## Reproduce

```sh
python3 ES-006/verify.py
python3 ES-006/make_earlier.py > earlier-rebuilt.csv
```

The first command checks all certificates. The second regenerates the earlier-shift witnesses without using the stored triples. The search only needs a positive witness, so composite blocks can be left intact. Use `python3 verify_all.py --extended` to compare the regenerated table automatically.

## 中文摘要

对这里列出的 2,065 个剩余类，每类各有一对素数，在给定模数下同余，在位移 59 处一成一败。更早位置的证据也一并公开：每对至少一方在 3、7、11、15、23 之一已有解。若额外要求双方都在这五处失败，则本数据集满足条件的配对数为零。该附录用于说明固定模数判据的边界。
