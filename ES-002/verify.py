"""Check numerical margins and a finite moment identity, not the proposed limit."""

from fractions import Fraction as Q
from itertools import product
from math import gcd, prod


def log_interval(x, n=44):
    """Enclose ln(x) for rational x >= 1 by the atanh series and its geometric tail."""
    if x < 1:
        raise ValueError("use the reciprocal for x < 1")
    t = (x - 1) / (x + 1)
    lo = 2 * sum(t ** (2 * i + 1) / (2 * i + 1) for i in range(n))
    return lo, lo + 2 * t ** (2 * n + 1) / ((2 * n + 1) * (1 - t * t))


def thresholds():
    # Use a slightly wider interval to keep the nested logarithm inexpensive.
    gl = Q("1.0986122886681096")
    gh = Q("1.0986122886681098")
    lo, hi = log_interval(Q(3))
    if not gl < lo <= hi < gh:
        raise ValueError("ln 3 enclosure failed")
    ul, uh = 1 / gh, 1 / gl
    tl = log_interval(gl)[0] / gh
    th = log_interval(gh)[1] / gl
    il, ih = 1 - uh - th, 1 - ul - tl
    if not 0 < il <= ih or not 240 * ih < 1 < 241 * il:
        raise ValueError("critical crossing failed")
    a = Q("0.91020")
    eps = Q("0.00001")
    ia_upper = 1 - a - a * log_interval(1 / a)[0]
    margins = {
        "1 - 240 I(a)": 1 - 240 * ia_upper,
        "1 - a ln(3)": 1 - a * gh,
        "241 delta_epsilon - 1": 241 * ((1 - eps) * (1 - uh) - th) - 1,
    }
    if min(margins.values()) <= 0 or margins["241 delta_epsilon - 1"] <= Q("0.001"):
        raise ValueError("one or more slack conditions failed")
    print("1/I(1/ln 3) ~ %.10f (strictly between 240 and 241)" % float(1 / ih))
    for name, value in margins.items():
        print(f"{name}: positive (lower bound rounded for display ~ {float(value):.10g})")


def moment(m, b):
    """Directly average V and V² over all uniform b-tuples of units modulo m."""
    units = [i for i in range(1, m) if gcd(i, m) == 1]
    exps = [e for e in product((-1, 0, 1), repeat=b) if any(e)]
    g = len(units)
    r = sum((u * u) % m == 1 for u in units)
    M = 3**b - 1
    s = s2 = 0
    for xs in product(units, repeat=b):
        v = sum(prod(pow(u, e, m) for u, e in zip(xs, es)) % m == m - 1 for es in exps)
        s += v
        s2 += v * v
    mean = Q(s, g**b)
    ratio = (Q(s2, g**b) - mean**2) / mean**2
    target = Q(2 * (g - 1), M) + Q((r - 1) * (5**b - 1 - 2 * M), M**2)
    if mean != Q(M, g) or ratio != target:
        raise ArithmeticError((m, b, "moment mismatch"))


if __name__ == "__main__":
    thresholds()
    cases = list(product((3, 7, 11, 15, 19, 27), (1, 2, 3)))
    for case in cases:
        moment(*case)
    print(f"PASS: rational margins and {len(cases)} finite second moments only.")
