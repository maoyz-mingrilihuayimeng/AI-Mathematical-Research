"""Compare all unordered solutions against the two complementary divisor tables."""

import csv
import sys
from collections import Counter
from math import isqrt
from pathlib import Path


def prime(n):
    return n >= 2 and all(n % d for d in range(2, isqrt(n) + 1))


def divisors(n, power=1):
    """All positive divisors of n**power, factoring only n."""
    out, d = [1], 2
    while d * d <= n:
        e = 0
        while n % d == 0:
            n //= d
            e += 1
        if e:
            out = [a * d**k for a in out for k in range(power * e + 1)]
        d += 1 if d == 2 else 2
    if n > 1:
        out = [a * n**k for a in out for k in range(power + 1)]
    return out


def original(p):
    # Independently scan the least denominator p/4 < X <= 3p/4.
    # (mY - M)(mZ - M) = M^2, with M=pX, m=4X-p.
    for X in range(p // 4 + 1, 3 * p // 4 + 1):
        M, m = p * X, 4 * X - p
        for u in divisors(X, 2):
            for d in (u, p * u, p * p * u):
                if d > M or (d + M) % m:
                    continue
                Y = (M + d) // m
                Z, rem = divmod(M + M * M // d, m)
                if rem:
                    raise ArithmeticError("complementary divisor mismatch")
                if Y >= X:
                    yield X, Y, Z


def index(p, den):
    X, Y, Z = den
    if not (0 < X <= Y <= Z and 4 * X * Y * Z == p * (X * Y + X * Z + Y * Z)):
        raise ValueError((p, den, "invalid solution"))
    kind = sum(z % p == 0 for z in den)
    if kind == 1:
        x, y = [z for z in den if z % p]
        (N,) = [z // p for z in den if z % p == 0]
        r, t = p, 1
    elif kind == 2:
        x, y = [z // p for z in den if z % p == 0]
        (N,) = [z for z in den if z % p]
        r, t = 1, p
    else:
        raise ValueError("unexpected type")
    if not (x < y and x * y % N == 0 and N * x % y == 0 and (4 * N - t) % r == 0):
        raise ValueError("invalid reduction")
    n, s, c = x * y // N, N * x // y, (4 * N - t) // r
    h = min(n, s)
    if not (n * s == x * x and h * (c - 1) <= N and 8 * h < 3 * r + t):
        raise ArithmeticError("index bound failed")
    return kind, h, "n" if n <= s else "s"


def tables(p):
    for kind, (r, t) in enumerate(((p, 1), (1, p)), 1):
        for h in range(1, (3 * r + t) // 8 + 1):
            for side, L in [("n", r * r + 4 * t * h), ("s", t + 4 * h)]:
                for d in divisors(L):
                    if (d + r) % 4:
                        continue
                    x = (d + r) // 4
                    if x * x % h:
                        continue
                    if side == "n":
                        if d * d >= L or h > x:
                            continue
                        e = L // d
                        y = (e + r) // 4
                        if (e + r) % 4 or x * y % h:
                            raise ArithmeticError("n branch")
                        N = x * y // h
                    else:
                        if h >= x:
                            continue
                        c = L // d
                        N = (r * c + t) // 4
                        if (r * c + t) % 4 or x * N % h:
                            raise ArithmeticError("s branch")
                        y = x * N // h
                    den = (x, y, p * N) if kind == 1 else (N, p * x, p * y)
                    if index(p, den) != (kind, h, side):
                        raise ValueError("inverse mismatch")
                    yield den, (kind, h, side), x == h, side == "s" and d * d > L


def audit():
    stats = Counter()
    rows = []
    for p in range(25, 5001, 24):
        if not prime(p):
            continue
        direct = sorted(original(p))
        derived = {}
        stats["primes"] += 1
        for den, desc, tie, large in tables(p):
            if den in derived:
                raise ValueError((p, den, "duplicate"))
            derived[den] = desc
            stats["ties"] += tie
            stats["large"] += large
        if direct != sorted(derived):
            raise ValueError((p, "solution sets differ"))
        for den in direct:
            kind, h, side = index(p, den)
            rows.append((p, *den, kind, h, side))
    if (stats["primes"], len(rows), stats["ties"], stats["large"]) != (76, 2363, 150, 630):
        raise ValueError((stats, len(rows)))
    return rows


if __name__ == "__main__":
    rows = audit()
    report = [("p", "X", "Y", "Z", "type", "h", "branch"), *rows]
    if sys.argv[1:] == ["--csv"]:
        csv.writer(sys.stdout, lineterminator="\n").writerows(report)
    else:
        with Path(__file__).with_name("solutions.csv").open(newline="") as src:
            if list(csv.reader(src)) != [list(map(str, r)) for r in report]:
                raise ValueError("solutions.csv mismatch")
        print(
            "PASS: 76 primes; 2363 exact unordered solutions; 150 ties; 630 larger d on s side."
        )
