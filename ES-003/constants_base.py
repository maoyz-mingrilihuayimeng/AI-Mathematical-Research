"""Rational enclosures for the volume and resulting exponents, no float used for tests."""

from decimal import Decimal as D
from decimal import getcontext
from fractions import Fraction as R


def require(ok, detail):
    if not ok:
        raise ValueError(detail)


getcontext().prec = 25


def out(x):
    return D(x.numerator) / x.denominator


def logbounds(x, n=45):
    z = (x - 1) / (x + 1)
    require(0 < z < 1, "check failed: 0<z<1")
    p = 2 * sum(z ** (2 * i + 1) / (2 * i + 1) for i in range(n))
    return p, p + 2 * z ** (2 * n + 1) / ((2 * n + 1) * (1 - z * z))


def fourth(x):
    a, b = R(0), R(1)
    while b - a > R(1, 10**18):
        c = (a + b) / 2
        if c**4 < x:
            a = c
        else:
            b = c
    return a, b


def zeta3(N=100):
    # Euler transform of eta(3) with completely monotone terms.
    # Delta^k a_1= integral (1-x)^k log(x)^2/2 dx is between 0 and 1.
    arr = [R(1, i**3) for i in range(1, N + 1)]
    s = R(0)
    for i in range(N):
        require(0 < arr[0] <= 1, "check failed: 0<arr[0]<=1")
        s += arr[0] / 2 ** (i + 1)
        arr = [x - y for x, y in zip(arr, arr[1:])]
    return R(4, 3) * s, R(4, 3) * (s + R(1, 2**N))
