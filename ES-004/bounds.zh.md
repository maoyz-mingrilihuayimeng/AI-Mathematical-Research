# ES-004 · II · 互补指标、两条线性界与取等问题

> 证明稿 · [概述、前人工作与复算方法](README.md)。搜索界指索引范围，因数分解的成本另计。

沿用 [第一篇](parametrization.zh.md) 的记号。设 $p\equiv1\pmod{24}$ 为素数，I 类写作 $(x,y,pN)$，II 类写作 $(px,py,N)$，$x<y$，分别取 $(r,t)=(p,1),(1,p)$。下文只改变枚举指标，不要求分母之间额外整除。

## 一、两份互补信息

按原方程，令 $x=\alpha bk,y=\alpha vk,N=\alpha bv$，$1\le b<v$，$(b,v)=1$，$b+v=ck$，$c=(4N-t)/r\equiv3\pmod4$。设

$$
n=xy/N=\alpha k^2,\qquad s=Nx/y=\alpha b^2,\qquad h=\min(n,s).
$$

则 $ns=x^2$。在 $b\le k$ 时 $s\le x\le n$，在 $b\ge k$ 时 $n\le x\le s$。两种指标的优点恰好互补：一个很大时，另一个很小。

**定理。** 所有解都有

$$
h\le \frac{N}{c-1}=\frac{rc+t}{4(c-1)}\le\frac{3r+t}{8}.
$$

最后一个上界在本题中严格，即 I 类 $h<(3p+1)/8$，II 类 $h<(p+3)/8$。两界的主项系数 $3/8,1/8$ 对这个指标及完整解集均为最优。

**证明。** 当 $b\le k$，

$$
bv-(c-1)b^2=c b(k-b)\ge0.
$$

当 $b>k$，

$$
bv-(c-1)k^2=(b-k)((c-1)k-b)>0,
$$

因为 $b<v=ck-b$ 给出 $b<ck/2<(c-1)k$。乘 $\alpha$ 后得第一界。函数 $(rc+t)/(4(c-1))=r/4+(r+t)/(4(c-1))$ 在 $c\ge3$ 严格递减。最终等号要求 $c=3,b=k$，又 $(b,k)=1$，故 $b=k=1,v=2$，$N=2\alpha$。但此时 $N=(3p+1)/4$ 或 $(p+3)/4$，均为奇数，矛盾。证毕。

## 二、逆向枚举：每个解只取一次

记 $R(h)=\prod_{\ell^i\parallel h}\ell^{\lceil i/2\rceil}$。对相应类型，令 $h$ 遍历 $1\le h\le\lfloor(3r+t)/8\rfloor$，从以下两表取因子 $d$。两表均要求 $d\equiv-r\pmod{4R(h)}$，故 $x=(d+r)/4$ 为正整数，$h\mid x^2$。

|分支|因子式及附加条件|恢复方式|
|---|---|---|
|$h=n$|$d e=r^2+4th,\ 0<d<e,\ h\le x$|$y=(e+r)/4,\ N=xy/h$|
|$h=s$|$dc=t+4h,\ d,c>0,\ h<x$|$N=(rc+t)/4,\ y=xN/h$|

第一行是 [第一篇](parametrization.zh.md) 的双射再加 $n\le x$。第二行中正向由 $cx=N+s$ 和 $d=4x-r$ 得 $cd=t+4s$。这里 $d$ 可以是较大因子，必须取全部正约数。逆向由 $d\equiv3\pmod4$ 得 $c\equiv3\pmod4$，从而 $N$ 为整数。代入可得 $cx=N+h$。于是

$$
N=cx-h>2x>h,\qquad y=cx^2/h-x\in\mathbb N,\qquad y>x.
$$

由 $1/x+1/y=(N+h)/(xN)=c/N$ 得到相应的原式。I 类中 $d\le(4h+1)/3$、$4h<d+p$ 给出 $2d<p+1$，故 $x<p$。又 $4N=pc+1$ 保证 $p\nmid N$，由 $hy=xN$ 得 $p\nmid y$。II 类中 $p\mid N$ 会使三个分母全含 $p$，与原式矛盾。逆向所得 $s=h<x$。故两表无交集，等号统一交由第一表。正向 $n,s$ 均由解唯一恢复，表内也无重复。

**范围。** 这是两张线性长度指标表，非线性时间复杂度声明；每个指标的因子分解成本另计。它给出有界的充分必要条件，尚需证明每个 $p$ 至少有一表命中。

## 三、上界主项为何最优

固定任意大的 $b\equiv1\pmod6$，取 $k=b+1,\ v=2b+3$，则 $b+v=3k$ 且 $(b,v)=1$，$bv$ 与 6 互素。分别取

1. I 类：$\alpha bv\equiv1\pmod{18}$，令 $p=(4\alpha bv-1)/3$；
2. II 类：$\alpha bv\equiv1\pmod6$，令 $p=4\alpha bv-3$。

两种情况下把 $\alpha$ 在所给剩余类中递增，$p$ 都形成公差 $24bv$ 的整数进程，模 24 余 1。第一种的 $3p\equiv-1\pmod{bv}$，第二种的 $p\equiv-3\pmod{bv}$，故首项与公差互素。由狄利克雷定理各有无穷多个素数。参数给出真实分解：$N=\alpha bv$ 且 $4N=3r+t$；I 类有 $x,y$ 都不含 $p$，因为 $p\nmid\alpha bv$ 且可取 $p>k$。II 类有 $N<p$。两者均有

$$
\frac{h}{(3r+t)/8}=\frac{2\alpha b^2}{\alpha bv}=\frac{2b}{2b+3}\longrightarrow1.
$$

故对所有解一律把两项系数再降低一个固定正数都将被这两族推翻。这只讨论当前互补指标的最大值，未断言首次成功所需的最小指标也线性增长。
