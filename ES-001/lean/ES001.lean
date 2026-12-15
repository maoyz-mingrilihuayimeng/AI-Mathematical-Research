import Mathlib.Data.Nat.Factorization.Induction
import Mathlib.Data.Int.ModEq
import Mathlib.Data.Rat.Cast.Order
import Mathlib.NumberTheory.LegendreSymbol.JacobiSymbol
import Mathlib.Tactic.Primality
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.Ring

/-!
# ES-001: a prime square with first successful shift 163

A kernel-checked counterpart to Sections 2 and 3 of the research note.
The final statement `ES001.counterexample` uses positive natural denominators
and equality in the rational numbers. There is no search cutoff on y or z.
-/

open scoped NumberTheorySymbols

namespace ES001

/-- The restricted prime family in the question, expressed without a supplied factor list. -/
def Eligible (r : ℕ) : Prop :=
  r.Prime ∧ r % 12 = 1 ∧ ∀ q : ℕ, q.Prime → q ∣ (r + 3) / 4 → q % 3 = 1

/-- The first denominator is part of the claim; all three must be positive. -/
def Works (r A : ℕ) : Prop :=
  ∃ x y z : ℕ, 0 < x ∧ 0 < y ∧ 0 < z ∧ 4*x = r^2 + A ∧
    (4 : ℚ) / (r : ℚ)^2 = 1 / (x : ℚ) + 1 / (y : ℚ) + 1 / (z : ℚ)

/-- An actual solution gives a positive divisor of M² congruent to -M mod A. -/
theorem divisor_of_solution {r A x y z : ℕ} (hr : 0 < r) (hx : 0 < x)
    (hy : 0 < y) (hz : 0 < z) (hs : 4*x = r^2 + A)
    (h : (4 : ℚ) / (r : ℚ)^2 = 1 / (x : ℚ) + 1 / (y : ℚ) + 1 / (z : ℚ)) :
    ∃ d : ℕ, d ∣ (r^2*x)^2 ∧ (d : ℤ) ≡ -((r^2*x : ℕ) : ℤ) [ZMOD A] := by
  have hc : 4*x*y*z = r^2*(y*z + x*z + x*y) := by
    have hr0 : (r : ℚ) ≠ 0 := by exact_mod_cast hr.ne'
    have hx0 : (x : ℚ) ≠ 0 := by exact_mod_cast hx.ne'
    have hy0 : (y : ℚ) ≠ 0 := by exact_mod_cast hy.ne'
    have hz0 : (z : ℚ) ≠ 0 := by exact_mod_cast hz.ne'
    field_simp at h
    have h' : (4:ℚ)*x*y*z = (r:ℚ)^2*(y*z + x*z + x*y) := by
      linarith only [h]
    exact_mod_cast h'
  rw [hs] at hc
  let M := r^2*x
  have h0 : A*y*z = M*y + M*z := by unfold M; nlinarith only [hc]
  have hy' : M ≤ A*y := Nat.le_of_mul_le_mul_right (by rw [h0]; omega) hz
  have hz' : M ≤ A*z := Nat.le_of_mul_le_mul_right (by rw [mul_right_comm A z y, h0]; omega) hy
  let d := A*y - M
  let e := A*z - M
  have hd : d + M = A*y := Nat.sub_add_cancel hy'
  have he : e + M = A*z := Nat.sub_add_cancel hz'
  have heq : (d+M)*(e+M) = M*(d+M) + M*(e+M) := by
    rw [hd, he]
    calc
      _ = A*(A*y*z) := by ring
      _ = _ := by rw [h0]; ring
  refine ⟨d, ⟨e, ?_⟩, ?_⟩
  · change M^2 = d*e
    nlinarith only [heq]
  · apply Int.modEq_iff_dvd.mpr
    refine ⟨-(y:ℤ), ?_⟩
    change -(M:ℤ) - (d:ℤ) = (A:ℤ) * -(y:ℤ)
    have hc' : (d:ℤ) + M = (A:ℤ) * y := by exact_mod_cast hd
    linarith only [hc']

/-- At an odd prime dividing x, quadratic reciprocity converts the sign to
that of -A, which is a nonzero square. The even prime uses A = 7 mod 8. -/
private theorem prime_sign {r A x p : ℕ} (hr : r.Prime) (hr8 : r^2 % 8 = 1)
    (hA : A % 4 = 3) (hcop : r.Coprime A) (hs : 4*x = r^2 + A)
    (hp : p.Prime) (hpx : p ∣ x) : J(p | A) = 1 := by
  have hodd : Odd A := Nat.odd_iff.mpr (by omega)
  rcases hp.eq_two_or_odd' with h2 | ho
  · subst p
    obtain ⟨t, ht⟩ := hpx
    have ha8 : A % 8 = 7 := by omega
    rw [Nat.cast_ofNat, jacobiSym.at_two hodd, ZMod.χ₈_nat_eq_if_mod_eight]
    simp [Nat.odd_iff.mp hodd, ha8]
  have hpr : p.Coprime r := by
    apply hp.coprime_iff_not_dvd.mpr
    intro h
    have heq := (Nat.prime_dvd_prime_iff_eq hp hr).mp h
    subst p
    have hh : r ∣ r^2 + A := hs ▸ dvd_mul_of_dvd_right hpx 4
    exact (hr.coprime_iff_not_dvd.mp hcop) ((Nat.dvd_add_right (by simp : r ∣ r^2)).mp hh)
  have hmod : -(A : ℤ) ≡ (r:ℤ)^2 [ZMOD p] := by
    apply Int.modEq_iff_dvd.mpr
    rw [sub_neg_eq_add]
    have h : p ∣ r^2 + A := hs ▸ dvd_mul_of_dvd_right hpx 4
    exact_mod_cast h
  calc
    J(p | A) = J(-(A : ℤ) | p) := by
      rw [jacobiSym.neg _ ho]
      rcases Nat.odd_mod_four_iff.mp (Nat.odd_iff.mp ho) with h1 | h3
      · rw [ZMod.χ₄_nat_one_mod_four h1, one_mul,
            jacobiSym.quadratic_reciprocity_one_mod_four h1 hodd]
      · rw [ZMod.χ₄_nat_three_mod_four h3, neg_one_mul,
            jacobiSym.quadratic_reciprocity_three_mod_four h3 hA]
    _ = J((r:ℤ)^2 | p) := jacobiSym.mod_left' hmod
    _ = 1 := jacobiSym.sq_one' (by rw [Int.gcd_natCast_natCast]; exact hpr.symm.gcd_eq_one)

/-- Lift the sign calculation on primes to every divisor, including repeated factors. -/
private theorem divisor_sign {M A : ℕ} (hM : 0 < M)
    (hp : ∀ p : ℕ, p.Prime → p ∣ M → J(p | A) = 1) :
    ∀ d : ℕ, d ∣ M^2 → J(d | A) = 1 := by
  refine induction_on_primes ?_ ?_ ?_
  · intro h
    have : 0 < M^2 := by positivity
    exact False.elim (this.ne' (zero_dvd_iff.mp h))
  · intro _
    simp [jacobiSym.one_left]
  · intro p d hpr ih h
    have h1 := hp p hpr (hpr.dvd_of_dvd_pow (dvd_trans (dvd_mul_right p d) h))
    have h2 := ih (dvd_trans (dvd_mul_left d p) h)
    rw [Nat.cast_mul, jacobiSym.mul_left, h1, h2, one_mul]

/-- The Jacobi obstruction, independent of the numerical certificate. -/
theorem obstruction {r A : ℕ} (hr : r.Prime) (hr8 : r^2 % 8 = 1)
    (hA : A % 4 = 3) (hcop : r.Coprime A) (hJ : J(r | A) = 1) : ¬ Works r A := by
  rintro ⟨x, y, z, hx, hy, hz, hs, heq⟩
  obtain ⟨d, hd, he⟩ := divisor_of_solution hr.pos hx hy hz hs heq
  let M := r^2*x
  have hm : 0 < M := Nat.mul_pos (pow_pos hr.pos _) hx
  have hsigned : ∀ t : ℕ, t ∣ M^2 → J(t | A) = 1 := by
    apply divisor_sign hm
    intro p hp hpm
    rcases hp.dvd_mul.mp hpm with h | h
    · have hpr := (Nat.prime_dvd_prime_iff_eq hp hr).mp (hp.dvd_of_dvd_pow h)
      rwa [hpr]
    · exact prime_sign hr hr8 hA hcop hs hp h
  have hdm : J(d | A) = J(-(M : ℤ) | A) := jacobiSym.mod_left' he
  have hodd : Odd A := Nat.odd_iff.mpr (by omega)
  have hM := hsigned M (by rw [sq]; exact dvd_mul_right M M)
  rw [hsigned d hd, jacobiSym.neg _ hodd, ZMod.χ₄_nat_three_mod_four hA, hM] at hdm
  norm_num at hdm

/-- The concrete root; the denominator in the equation is its square. -/
def R : ℕ := 9349928570761

/-- Lucas witnesses supply checkable proofs of primality, not a primality oracle. -/
theorem root_prime : R.Prime := by
  unfold R
  primality (cert := .witnesses [
    .lucas { root := 97, primeFactors := [2, 3, 5, 17, 43, 151, 705883] },
    .lucas { root := 3, primeFactors := [2, 3, 71, 1657] },
    .lucas { root := 11, primeFactors := [2, 3, 23] }])

theorem family : Eligible R := by
  have p₁ : Nat.Prime 1153 := by
    primality (cert := .witnesses [.lucas { root := 5, primeFactors := [2, 3] }])
  have p₂ : Nat.Prime 3373 := by
    primality (cert := .witnesses [.lucas { root := 5, primeFactors := [2, 3, 281] }])
  have p₃ : Nat.Prime 601039 := by
    primality (cert := .witnesses [
      .lucas { root := 3, primeFactors := [2, 3, 33391] },
      .lucas { root := 6, primeFactors := [2, 3, 5, 7, 53] }])
  refine ⟨root_prime, by decide +kernel, ?_⟩
  intro q hq hd
  have h : (R + 3) / 4 = 1153 * 3373 * 601039 := by decide +kernel
  rw [h, hq.dvd_mul, hq.dvd_mul, Nat.prime_dvd_prime_iff_eq hq p₁,
      Nat.prime_dvd_prime_iff_eq hq p₂, Nat.prime_dvd_prime_iff_eq hq p₃] at hd
  rcases hd with (rfl | rfl) | rfl <;> decide

/-- Row-major order of the square roots in Section 3, starting with A=3. -/
def roots : List ℕ :=
  [1, 3, 3, 1, 9, 10, 5, 5, 4, 5,
   1, 9, 1, 14, 19, 4, 14, 23, 19, 31,
   38, 23, 18, 9, 14, 48, 36, 8, 36, 18,
   16, 48, 26, 49, 39, 8, 10, 1, 26, 22]

private theorem check_roots : ∀ i : Fin 40,
    let u := roots.getD i.val 0
    let a := 4*i.val + 3
    u^2 % a = R % a ∧ Nat.gcd u a = 1 := by
  decide +kernel

/-- Every admissible shift below 163 fails, with no bounds on the other denominators. -/
theorem no_earlier {A : ℕ} (ha : A % 4 = 3) (hsmall : A < 163) : ¬ Works R A := by
  let i : Fin 40 := ⟨A / 4, by omega⟩
  let u := roots.getD i.val 0
  have hi : 4*i.val + 3 = A := by change 4*(A/4)+3 = A; omega
  have h : u^2 % (4*i.val + 3) = R % (4*i.val + 3) ∧ Nat.gcd u (4*i.val + 3) = 1 :=
    check_roots i
  rw [hi] at h
  have hc : (R : ℤ) ≡ (u : ℤ)^2 [ZMOD A] := by
    rw [← Nat.cast_pow, Int.natCast_modEq_iff]
    exact h.1.symm
  have hcop : R.Coprime A := by
    apply root_prime.coprime_iff_not_dvd.mpr
    exact Nat.not_dvd_of_pos_of_lt (by omega) (by unfold R; omega)
  apply obstruction root_prime (by decide +kernel) ha hcop
  rw [jacobiSym.mod_left' hc]
  exact jacobiSym.sq_one' (by rw [Int.gcd_natCast_natCast]; exact h.2)

/-- Reduce the positive certificate to a closed identity in naturals. -/
private theorem of_integer_certificate {r A x y z : ℕ} (hr : 0 < r) (hx : 0 < x)
    (hy : 0 < y) (hz : 0 < z) (hs : 4*x = r^2 + A)
    (he : 4*x*y*z = r^2*(y*z + x*z + x*y)) : Works r A := by
  refine ⟨x, y, z, hx, hy, hz, hs, ?_⟩
  have hr0 : (r : ℚ) ≠ 0 := by exact_mod_cast hr.ne'
  have hx0 : (x : ℚ) ≠ 0 := by exact_mod_cast hx.ne'
  have hy0 : (y : ℚ) ≠ 0 := by exact_mod_cast hy.ne'
  have hz0 : (z : ℚ) ≠ 0 := by exact_mod_cast hz.ne'
  have he' : (4:ℚ)*x*y*z = (r:ℚ)^2*(y*z + x*z + x*y) := by exact_mod_cast he
  field_simp
  linarith only [he']

/-- The explicit solution, checked as an exact rational identity. -/
theorem at_163 : Works R 163 := by
  let x := (R^2 + 163) / 4
  let y := R*x*((R+1)/163)
  apply of_integer_certificate (x := x) (y := y) (z := R*y) <;>
    decide +kernel +revert

/-- Main theorem. Taking the least shift over *all* naturals forces the
congruence condition as a consequence of the denominator equation. -/
theorem counterexample : Eligible 9349928570761 ∧
    IsLeast {A : ℕ | Works 9349928570761 A} 163 := by
  refine ⟨family, at_163, ?_⟩
  intro A hA
  change Works R A at hA
  by_contra! hn
  have hm : A % 4 = 3 := by
    obtain ⟨x, _, _, _, _, _, hs, _⟩ := hA
    unfold R at hs
    omega
  exact no_earlier hm hn hA

end ES001
