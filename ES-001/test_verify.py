"""Regression tests, including corrupted certificates, also run under python -O."""

import re
import unittest
from fractions import Fraction
from pathlib import Path

import verify as v


class Certificates(unittest.TestCase):
    def test_exact_rational_solution(self):
        xyz = v.verify_minimum()
        self.assertEqual(sum(Fraction(1, d) for d in xyz), Fraction(4, v.R**2))

    def test_manuscript_table(self):
        tex = Path(__file__).with_name('main.tex').read_text(encoding='utf-8')
        table = tex.split('Square roots $u$ in increasing order of $A$')[1]
        rows = [line for line in table.split(r'\bottomrule')[0].splitlines()
                if line.startswith('$')]
        self.assertEqual(len(rows), 4)
        for i, line in enumerate(rows):
            label, *values = line.rstrip('\\').split('&')
            start = 3 + 40*i
            self.assertEqual(label.strip(), rf'${start},{start+4},\ldots,{start+36}$')
            self.assertEqual(tuple(map(int, values)), v.ROOTS[10*i:10*i+10])

    def test_lean_and_python_use_same_witnesses(self):
        src = (Path(__file__).parent / 'lean' / 'ES001.lean').read_text(encoding='utf-8')
        self.assertIn(f'def R : ℕ := {v.R}', src)
        block = src.split('def roots : List ℕ :=', 1)[1].split(']', 1)[0]
        self.assertEqual(tuple(map(int, re.findall(r'\d+', block))), v.ROOTS)

    def test_period(self):
        self.assertEqual(v.verify_period(), [3, 0])

    def test_even_substitution(self):
        with self.assertRaises(ValueError):
            v.check_family(v.R - 1, v.C_FACTORS)

    def test_composite_factor_same_product(self):
        a, b, c = v.C_FACTORS
        with self.assertRaises(ValueError):
            v.check_family(v.R, (a*b, c))

    def test_missing_witness(self):
        with self.assertRaises(ValueError):
            v.check_obstructions(v.R, v.ROOTS[:-1])

    def test_each_corrupted_witness(self):
        for i in range(40):
            roots = list(v.ROOTS)
            roots[i] = 0
            with self.subTest(shift=3+4*i), self.assertRaises(ValueError):
                v.check_obstructions(v.R, roots)

    def test_wrong_denominator(self):
        x, y, z = v.verify_minimum()
        with self.assertRaises(ValueError):
            v.check_identity(v.R, x, y, z+1)

    def test_missing_x_factor(self):
        with self.assertRaises(ValueError):
            v.pairs_at_19(21169, (5, 11))


if __name__ == '__main__':
    unittest.main()
