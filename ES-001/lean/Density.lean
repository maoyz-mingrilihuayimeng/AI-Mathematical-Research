import Prescription
import Mathlib.Analysis.SpecialFunctions.Pow.Asymptotics

/-!
# ES-001, Section 5: quantitative and infinitude conclusions

The *only* external mathematical hypothesis is `ShiftedFormInput` below.
It is an explicit argument to the final theorems, not an axiom or a proof
of the analytic sieve theorem. `progression` in Prescription.lean is independent
of this input. All cutoffs and the counted objects are natural numbers.
-/

open Filter
open scoped Classical
namespace ES001

noncomputable def countUpTo (S : ℕ → Prop) (Y : ℕ) : ℕ :=
  ((Finset.range (Y+1)).filter S).card

/-- A lower bound of order Y/(log Y)^(3/2), written with the denominator cleared. -/
def Many (S : ℕ → Prop) : Prop :=
  ∃ c : ℝ, 0 < c ∧ ∀ᶠ Y : ℕ in atTop,
    c * Y ≤ (countUpTo S Y : ℝ) * (Real.log (Y:ℝ)) ^ (3 / 2 : ℝ)

/-- The specialization of Fuchs--Hsu--Rickards--Schindler--Stange,
arXiv:2504.20289, Theorem 1.1(2), used here. It refers only to primes
represented by the shifted form and contains no unit-fraction assumption. -/
def ShiftedFormInput : Prop :=
  ∀ W a : ℕ, Admissible W a → Many (fun r => Represented r ∧ r ≡ a [MOD W])

theorem count_mono {S T : ℕ → Prop} (h : ∀ r, S r → T r) (Y : ℕ) :
    countUpTo S Y ≤ countUpTo T Y := by
  apply Finset.card_le_card
  intro r hr
  obtain ⟨hm,hs⟩ := Finset.mem_filter.mp hr
  exact Finset.mem_filter.mpr ⟨hm,h r hs⟩

private theorem logPower_nonneg {Y : ℕ} (hY : 1 ≤ Y) :
    0 ≤ (Real.log (Y:ℝ)) ^ (3 / 2 : ℝ) :=
  Real.rpow_nonneg (Real.log_nonneg (by exact_mod_cast hY)) _

theorem Many.mono {S T : ℕ → Prop} (hS : Many S) (h : ∀ r, S r → T r) : Many T := by
  obtain ⟨c,hc,hb⟩ := hS
  refine ⟨c,hc,?_⟩
  filter_upwards [hb,eventually_ge_atTop (1 : ℕ)] with Y hY hy
  exact hY.trans (mul_le_mul_of_nonneg_right (by exact_mod_cast count_mono h Y) (logPower_nonneg hy))

/-- A bound on all members would bound their count, contradicting
(log Y)^(3/2) = o(Y). This step uses no distribution hypothesis. -/
theorem Many.infinite {S : ℕ → Prop} (h : Many S) : Set.Infinite {r | S r} := by
  obtain ⟨c,hc,hb⟩ := h
  apply Set.infinite_of_not_bddAbove
  rintro ⟨b,hbnd⟩
  let B : ℝ := (b:ℝ)+1
  have hB : 0 < B := by unfold B; positivity
  have eps : 0 < c/(2*B) := by positivity
  have small := Asymptotics.isLittleO_iff.mp
    (isLittleO_log_rpow_rpow_atTop (3/2:ℝ) (show (0:ℝ) < 1 by norm_num)) eps
  have castT : Tendsto (fun n : ℕ => (n:ℝ)) atTop atTop := tendsto_natCast_atTop_atTop
  obtain ⟨Y,hy,hlo,hhi⟩ := ((eventually_ge_atTop (1:ℕ)).and (hb.and (castT.eventually small))).exists
  have hcard : countUpTo S Y ≤ b+1 := by
    rw [← Finset.card_range (b+1)]
    apply Finset.card_le_card
    intro r hr
    have hle : r ≤ b := hbnd (show r ∈ {r | S r} from (Finset.mem_filter.mp hr).2)
    exact Finset.mem_range.mpr (by omega)
  have hreal : (countUpTo S Y : ℝ) ≤ B := by unfold B; exact_mod_cast hcard
  have hu : (Real.log (Y:ℝ)) ^ (3/2:ℝ) ≤ c/(2*B) * Y := by
    refine (le_abs_self _).trans ?_
    simpa only [Real.rpow_one,Real.norm_eq_abs,abs_of_nonneg (Nat.cast_nonneg Y : (0:ℝ) ≤ Y)] using hhi
  have hy' : (0 : ℝ) < Y := by exact_mod_cast (show 0 < Y by omega)
  exact (lt_irrefl (c*(Y:ℝ))) (calc
    c*(Y:ℝ) ≤ _ := hlo
    _ ≤ B*((Real.log (Y:ℝ)) ^ (3/2:ℝ)) := mul_le_mul_of_nonneg_right hreal (logPower_nonneg hy)
    _ ≤ B*(c/(2*B)*Y) := mul_le_mul_of_nonneg_left hu hB.le
    _ = c*Y/2 := by field_simp
    _ < c*Y := half_lt_self (mul_pos hc hy'))

/-- The quantitative conclusion of Section 5 with the analytic input visible. -/
theorem prescribed_many (input : ShiftedFormInput) {P : ℕ} (hp : P.Prime)
    (h7 : 7 ≤ P) (h4 : P%4 = 3) : Many (Exact P) := by
  obtain ⟨W,a,hWa,hs⟩ := progression hp h7 h4
  exact (input W a hWa).mono (fun r h => hs r h.1 h.2)

theorem prescribed_infinite (input : ShiftedFormInput) {P : ℕ} (hp : P.Prime)
    (h7 : 7 ≤ P) (h4 : P%4 = 3) : Set.Infinite {r | Exact P r} :=
  (prescribed_many input hp h7 h4).infinite

private theorem factor_three : ∀ n : ℕ, n%4=3 → ∃ p, p.Prime ∧ p ∣ n ∧ p%4=3 := by
  refine induction_on_primes (by omega) (by omega) ?_
  intro p d hp ih hm
  by_cases h : p%4=3
  · exact ⟨p,hp,dvd_mul_right p d,h⟩
  have hd : d%4=3 := by
    rw [Nat.mul_mod] at hm
    rcases (show p%4=0 ∨ p%4=1 ∨ p%4=2 by omega) with e | e | e <;> rw [e] at hm <;> omega
  obtain ⟨q,hq,hqd,h4⟩ := ih hd
  exact ⟨q,hq,dvd_mul_of_dvd_right hqd p,h4⟩

/-- Euclid's construction provides the needed primes without Dirichlet's theorem. -/
theorem large_prime_three (B : ℕ) : ∃ P : ℕ, P.Prime ∧ B < P ∧ P%4=3 := by
  let n := 4*B.factorial - 1
  have hf := Nat.factorial_pos B
  have hn : n+1 = 4*B.factorial := by unfold n; omega
  obtain ⟨p,hp,hpd,h4⟩ := factor_three n (by omega)
  refine ⟨p,hp,?_,h4⟩
  by_contra! hle
  have hd : p ∣ n+1 := by rw [hn]; exact dvd_mul_of_dvd_right (Nat.dvd_factorial hp.pos hle) _
  exact hp.not_dvd_one ((Nat.dvd_add_right hpd).mp hd)

/-- Unbounded *attained* minima, not merely unbounded unsuccessful prefixes. -/
theorem minima_unbounded (input : ShiftedFormInput) (B : ℕ) :
    ∃ P r : ℕ, B < P ∧ Eligible r ∧ IsLeast {A : ℕ | Works r A} P := by
  obtain ⟨P,hp,hbig,h4⟩ := large_prime_three (B+6)
  obtain ⟨r,hr,_⟩ := (prescribed_infinite input hp (by omega) h4).exists_gt 0
  exact ⟨P,r,by omega,hr⟩

end ES001
