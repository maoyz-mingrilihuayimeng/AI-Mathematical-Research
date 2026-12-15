"""Rational lower sums in Part III, Sec. 8. Arguments: mesh h_max."""

from fractions import Fraction as Q
from sys import argv

from constants_base import fourth, logbounds, out, zeta3


def require(ok, detail):
    if not ok:
        raise ValueError(detail)


S = 10**28
N = 2**48
D = 48


def expneg(a, b):
    x = S - (a * S + N * b - 1) // (N * b)
    y = (S * N * b + N * b + a - 1) // (N * b + a)
    for i in range(D):
        x = x * x // S
        y = (y * y + S - 1) // S
    require(0 <= x <= y <= S and y - x < 10**18, "check failed: 0<=x<=y<=S and y-x<10**18")
    return x, y


def layer(a, d, m, hmax):
    # delta=a/(dm) on [b,2b], b=a/d. All bounds lower, in units of 1/S.
    E = expneg(a, d)[1]
    dm = d * m
    J = 0
    byh = [0] * (hmax + 1)
    for j in reversed(range(m)):
        # On [t,t+delta], lower bound A by A(t); I by I(t+delta).
        top = expneg(a * (m + j), dm)[1]
        low = expneg(a * j, dm)[0]
        A1 = S - ((dm + a * (m + j)) * top + dm - 1) // dm
        A2 = S - (dm + a * j) * low // dm
        A = max(0, A1 - (2 * E * A2 + S - 1) // S)
        term = J
        for h in range(2, hmax + 1):
            term = term * J // (h * S)
            byh[h] += A * term * a // (dm * S)
        J += expneg(a * (2 * (m + j) + 1), 2 * dm)[0] * 2 // (2 * (m + j) + 1)
    E0 = expneg(a, d)[0]
    integral = max(0, ((a - 2 * d) * S + (2 * d + a) * E0) // d)
    term = J
    for h in range(2, hmax + 1):
        term = term * J // (h * S)
        byh[h] += integral * term // S
    return byh


def main(m=4096, hmax=7):
    if m < 1 or hmax < 2:
        raise ValueError("need at least one cell and two factors")
    require(2**D == N, "check failed: 2**D==N")
    J = [0] * (hmax + 1)
    for i in range(-9, 4):
        b = Q(3, 2) * Q(2) ** i
        R = layer(b.numerator, b.denominator, m, hmax)
        J = [x + y for x, y in zip(J, R)]
    F = Q(5, 6) - 2 * logbounds(Q(3, 2))[1]
    z = zeta3()[1]
    for h in range(2, hmax + 1):
        g = Q(sum(J[2 : h + 1]), S)
        coeff = [Q(2, 3) * fourth(18 * B * (F + g) / (7 * z))[0] for B in (1, 2)]
        print("h_max", h, "extra", out(g), "c1,c2 lower", *[out(x) for x in coeff])
    print("mesh", m, "layers", -9, 3, "weight denominators", S)
    # Compare exact rational bounds, not the displayed decimals.
    if coeff[1] <= Q(393895, 10**6) or coeff[0] <= Q(331225, 10**6):
        raise SystemExit("FAIL: the chosen partition misses a stated numerical threshold")
    print("PASS: numerical lower bounds only; no asymptotic claim tested")


if __name__ == "__main__":
    main(*map(int, argv[1:]))
