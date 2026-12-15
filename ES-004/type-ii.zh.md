# ES-004 · 附录 · II 类指标、严格子族及例子

> 证明稿 · [概述、前人工作与复算方法](README.md)。搜索界指索引范围，因数分解的成本另计。

$p\equiv1\pmod{24}$ 为素数。II 类指恰有两个分母是 $p$ 的倍数；按无序分母计。

## 1. 从原方程得到唯一参数

写分母为 $(N,pbg,pvg)$，其中 $p\nmid N$，$(b,v)=1$，$b\le v$。通分给出

$$
c=4N-p>0,\qquad cbvg=N(b+v).
$$

因 $(c,N)=1$ 和 $(bv,b+v)=1$，有 $c\mid b+v$ 且 $bv\mid N$。令 $k=(b+v)/c,\ \alpha=N/(bv)$，则 $g=\alpha k$，

$$
p=4\alpha bv-\frac{b+v}{k},\qquad k\mid b+v.\tag{1}
$$

反过来，任取正整数 $(\alpha,b,v,k)$ 满足 (1)，$(b,v)=1$，$b\le v$，就有分母 $(\alpha bv,p\alpha bk,p\alpha vk)$。确实 $p\ge4\alpha bv-b-v>\alpha bv$，故恰为 II 类；$c=(b+v)/k\equiv3\pmod4$，若 $b=v=1$ 则 $c\le2$ 矛盾。因此 $b<v$，且这三个分母依次递增。恢复 $N,b,v$ 后 $\alpha,k$ 均唯一。

## 2. 双射

对 $n\ge1$ 定义

$$
R(n)=\prod_{q^e\parallel n}q^{\lceil e/2\rceil},\qquad R(1)=1.
$$

**定理。** 全部 II 类解一一对应于

$$
d e=4np+1,\qquad 0<d<e,\qquad d\equiv-1\pmod{4R(n)}.\tag{2}
$$

这里 $n$ 是解的唯一指标，$e$ 自动满足同一同余。给定解时

$$
n=\alpha k^2,\quad d=4\alpha kb-1,\qquad e=4\alpha kv-1.
$$

证明：代入 (1) 即得乘积；$n\mid(\alpha k)^2$，所以 $R(n)\mid\alpha k$。反向因 $R(n)\mid n$，模 $4R(n)$ 下 $de\equiv1$，$d\equiv-1$ 给出 $e\equiv-1$。写

$$
A=(d+1)/4,\quad B=(e+1)/4,\quad G=(A,B),\quad b=A/G,\quad v=B/G.
$$

展开 $np=4AB-A-B=G(4Gbv-b-v)$。$R(n)\mid G$ 等价于 $n\mid G^2$，故 $\alpha=G^2/n$ 是正整数。此时

$$
Gp=\alpha(4Gbv-b-v),\qquad p=\alpha\left(4bv-\frac{b+v}{G}\right)\ge2\alpha.
$$

所以 $p\nmid\alpha$。由前式 $p\mid4Gbv-b-v$，令其商为 $k>0$，得 $G=\alpha k$，故 $n=Gk=\alpha k^2$。从 $kp=4Gbv-b-v$ 得 $k\mid b+v$，再除以 $k$ 正是 (1)。两向互逆，证毕。若在 (2) 允许等号，同样反推 $b=v=1$ 得矛盾，故无相等因子遗漏。

**严格子族。** 将模数改为 $4n$ 恰好选出 $k=1$：此时要求 $n\mid G$，而 $n=Gk$。严格条件的互补因子也自动命中，所以每个无序解只需取较小因子。平方自由指标 $n$ 的两种模数相同；扩充只在非平方自由的指标处发生。例 $p=409,n=4$ 时 $4np+1=6545$，两对为 $(7,935)$、$(55,119)$，均模 8 余 7，均未达到模 16 余 15。

## 3. 严格支的有限审查

$k=1$ 时令 $m=4\alpha b-1$。此时 $m\mid p+b$，$v=(p+b)/m$，$m\equiv-1\pmod{4b}$。反之每个这样的因子均给出 $p=4\alpha bv-b-v$，此时 $(b,v)\mid p$，由 $p>\alpha bv$ 得互素。交换两端后可设 $b<v$。因 $p\ge4b^2-2b$，只需检查

$$
1\le b\le\left\lfloor\frac{1+\sqrt{1+4p}}4\right\rfloor.
$$

同一论证对固定 $k$ 使用 $m\mid kp+b$、$m\equiv-1\pmod{4kb}$，检查 $b<v$ 且 $(b,v)=1$。由 $mv=kp+b$ 模 $k$ 立得 $k\mid b+v$。由 $kp\ge4kb^2-2b$，精确的必要上界为 $(1+\sqrt{1+4k^2p})/(4k)$。

## 4. 首个漏解

按 $p\equiv1\pmod{24}$ 的素数递增排序，$p=409$ 前只有 73、97、193、241、313、337。它们分别可取 $(\alpha,b,v)=(2,2,5),(2,1,14),(2,2,13),(3,1,22),(1,2,45),(1,5,18)$。409 只须检查下列十项：

| $b$ | $409+b$ 的分解 | $b$ | $409+b$ 的分解 |
|---:|---|---:|---|
|1|$2\cdot5\cdot41$|6|$5\cdot83$|
|2|$3\cdot137$|7|$2^5\cdot13$|
|3|$2^2\cdot103$|8|$3\cdot139$|
|4|$7\cdot59$|9|$2\cdot11\cdot19$|
|5|$2\cdot3^2\cdot23$|10|$419$|

逐个约数均无 $m\equiv-1\pmod{4b}$。故任取严格指标都失败。但 (2) 在 $n=4$ 给出

$$
\frac4{409}=\frac1{117}+\frac1{818}+\frac1{95706}=\frac1{105}+\frac1{5726}+\frac1{12270}.
$$

原猜想在此成立；要从 (2) 推出全局结论，还需逐素数证明存在成功指标，或在 II 类全漏时另给 I 类解。

## 5. 指标的两个尖锐上界

**命题。** 对上述素数 $p$ 的任一 II 类解，记分母为 $(N,pY,pZ)$，$Y<Z$。则

$$
n=\frac{YZ}{N}\le\frac{(p+23)^2}{720}.\tag{3}
$$

有解取得等号恰当 $p\equiv2\pmod5$。若另加 $p\equiv\pm1\pmod5$ 且 $p\bmod7\in\{1,2,4\}$（即模 840 的六个可逆平方类），则

$$
n\le\frac{(p+47)^2}{1584}.\tag{4}
$$

在该范围中有解取得等号恰当 $p\equiv8\pmod{11}$。两式比较的是实际有理数上界，非向下取整之后的相等条件。

**证明。** 从 $Y=\alpha kb,Z=\alpha kv,N=\alpha bv$ 可知 $n=YZ/N$。设 $s=\alpha b^2$，则 $1\le s<N$，$s\mid N^2$，且 $s+N=\alpha b(b+v)=cY$。因此

$$
n=\frac{(N+s)^2}{sc^2}=\frac{(p+c+4s)^2}{16sc^2}.\tag{5}
$$

固定 $c$ 时 $(N+s)^2/s=s+2N+N^2/s$ 在 $0<s<N$ 严格递减，因为导数为 $1-N^2/s^2<0$；固定 $s$ 时 $1+(p+4s)/c$ 随 $c$ 严格递减。先用同一 $c$ 下的 $s$ 下界，再降低 $c$，即可控制 (5)。

若 $c=3$，则 $N=(p+3)/4\equiv1\pmod6$。因 $s\mid N^2$ 及 $s\equiv-N\pmod3$，必有 $s\equiv5\pmod6$，故 $s\ge5$，代入恰得 (3)。若 $c\ge7$，先取 $s=1$ 再取 $c=7$，得 $n\le(p+11)^2/784<(p+23)^2/720$。

在 (4) 的条件下，$5\nmid N$（此处 $c=3$），故 $s\ge11$，代入得 (4)。当 $c=7$，由 $p\equiv-4s\pmod7$，$s=1,2$ 分别要求 $p\equiv3,6\pmod7$，均被排除。因此 $s\ge3$，得 $n\le(p+19)^2/2352$。当 $c\ge11$，$s\ge1$ 给出 $n\le(p+15)^2/1936$。这两项均严格小于 (4) 右端。

两式取等都要求 $c=3$，$s$ 分别为素数 $q=5,11$。由 $s=\alpha b^2$ 得 $\alpha=q,b=1$，必要条件为 $q\mid N$，即 $p\equiv-3\pmod q$。反向取 $v=N/q>1$，因 $N\equiv1\pmod3,q\equiv2\pmod3$，$k=(1+v)/3$ 是正整数，代回 (1) 恰好取等。各个取等输入恰有一组无序解取等。两族均由 CRT 和狄利克雷定理给出无穷多素数，例如分别可取满足条件的 $97,1009$ 所在的模 $120,9240$ 进程。证毕。

**计算意义。** (3)、(4) 给出了扫完所有 II 类解的完整指标终点，非寻找第一组解的最优计算量声明。$R(n)$ 是满足 $n\mid R(n)^2$ 的最小正整数；并未主张对给定 $p$ 不存在其他更粗的等价判据。
