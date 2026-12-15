import ES001
import Mathlib.Data.Nat.GCD.BigOperators
import Mathlib.Data.Nat.ChineseRemainder
import Mathlib.Data.Nat.Factorial.Basic
import Mathlib.FieldTheory.Finite.Basic

/-!
# ES-001, Section 5: the elementary part

Construct the progression *before* introducing any analytic hypothesis.
`progression` says that every prime represented primitively by the shifted
form in that class has the desired minimum. It makes no existence assumption.
-/

open scoped NumberTheorySymbols
namespace ES001

/-- Primitive representation by 4(u²+uv+v²) - 3. The variables have both signs. -/
def Represented (r : ℕ) : Prop :=
  r.Prime ∧ ∃ u v : ℤ, IsCoprime u v ∧ (r:ℤ) + 3 = 4*(u^2 + u*v + v^2)

/-- Coprimality requirements for Theorem 1.1(2) at discriminant -3,
multiplier 4 and shift -3. We take a nonnegative class representative. -/
def Admissible (W a : ℕ) : Prop :=
  0 < W ∧ W.Coprime 24 ∧ a.Coprime W ∧ (a+3).Coprime W

/-- A prime with *exactly* the prescribed minimum. -/
def Exact (P r : ℕ) : Prop := Eligible r ∧ IsLeast {A : ℕ | Works r A} P

private theorem third_root {q : ℕ} [Fact q.Prime] (z : ZMod q)
    (hz : z^2 + z + 1 = 0) (h3 : ¬q ∣ 3) : q % 3 = 1 := by
  have hc : z^3 = 1 := by
    calc
      _ = (z-1)*(z^2+z+1)+1 := by ring
      _ = _ := by rw [hz]; ring
  have hn : z ≠ 1 := by
    intro h
    apply h3
    rw [← ZMod.natCast_eq_zero_iff]
    rw [h] at hz
    convert hz using 1; norm_num
  have hpow : z^(q%3) = z := by
    calc
      _ = z^(q%3 + 3*(q/3)) := by rw [pow_add, pow_mul, hc, one_pow, mul_one]
      _ = z^q := congrArg (fun k : ℕ => z^k) (Nat.mod_add_div q 3)
      _ = z := ZMod.pow_card z
  rcases (show q%3=0 ∨ q%3=1 ∨ q%3=2 by omega) with h | h | h
  · rw [h,pow_zero] at hpow
    exact (hn hpow.symm).elim
  · exact h
  · rw [h] at hpow
    apply False.elim
    apply hn
    calc
      z = z^2 := hpow.symm
      _ = z^3 := by rw [pow_succ z 2, hpow, ← sq, hpow]
      _ = 1 := hc

private theorem split_prime {q c : ℕ} {u v : ℤ} (hq : q.Prime) (hd : q ∣ c)
    (h3 : ¬ q ∣ 3) (hcop : IsCoprime u v) (hf : (c:ℤ) = u^2 + u*v + v^2) :
    q % 3 = 1 := by
  let _ : Fact q.Prime := ⟨hq⟩
  have hf' : (c:ZMod q) = (u:ZMod q)^2 + (u:ZMod q)*(v:ZMod q) + (v:ZMod q)^2 := by
    have h := congrArg (fun n : ℤ => (n : ZMod q)) hf
    simpa only [Int.cast_natCast, Int.cast_add, Int.cast_pow, Int.cast_mul] using h
  have hz : (c : ZMod q) = 0 := (ZMod.natCast_eq_zero_iff c q).mpr hd
  have eq : (u:ZMod q)^2 + (u:ZMod q)*(v:ZMod q) + (v:ZMod q)^2 = 0 := hf'.symm.trans hz
  have hv : (v:ZMod q) ≠ 0 := by
    intro bad
    have hu : (u:ZMod q) = 0 := by simpa [bad] using eq
    obtain ⟨a,b,hab⟩ := hcop.map (Int.castRingHom (ZMod q))
    simp [hu,bad] at hab
  apply third_root ((u:ZMod q)/(v:ZMod q)) _ h3
  field_simp
  ring_nf at eq ⊢
  exact eq

/-- All prime factors being 1 mod 3 also excludes 2. -/
private theorem one_mod_six : ∀ n : ℕ, 0 < n →
    (∀ q : ℕ, q.Prime → q ∣ n → q%3=1) → n%6=1 := by
  refine induction_on_primes (by omega) (by intros; rfl) ?_
  intro p d hp ih hpos h
  have hd : d ≠ 0 := by intro hd; simp [hd] at hpos
  have h1 := h p hp (dvd_mul_right p d)
  have h2 := ih (by omega) (fun q hq hqd => h q hq (dvd_mul_of_dvd_right hqd p))
  have hp6 : p%6=1 := by
    rcases hp.eq_two_or_odd' with h3 | h3
    · omega
    · have := Nat.odd_iff.mp h3; omega
  rw [Nat.mul_mod, hp6, h2]

theorem eligible_of_represented {r : ℕ} (h : Represented r) (hr : 3 < r) :
    Eligible r ∧ r%24=1 := by
  obtain ⟨hp,u,v,hcop,hf⟩ := h
  have h4 : (4:ℕ) ∣ r+3 := by
    have h4' : (4:ℤ) ∣ (r:ℤ)+3 := ⟨_,hf⟩
    exact_mod_cast h4'
  obtain ⟨c,hc⟩ := h4
  have hc' : (c:ℤ) = u^2 + u*v + v^2 := by
    have hcast : (r:ℤ)+3=4*(c:ℤ) := by exact_mod_cast hc
    linarith only [hf,hcast]
  have hfac : ∀ q : ℕ, q.Prime → q ∣ c → q%3=1 := by
    intro q hq hqc
    have hq3 : ¬ q ∣ 3 := by
      intro h3
      have hqr : q ∣ r := (Nat.dvd_add_left h3).mp (hc.symm ▸ dvd_mul_of_dvd_right hqc 4)
      have := (Nat.prime_dvd_prime_iff_eq hq hp).mp hqr
      have := Nat.le_of_dvd (by decide : 0 < 3) h3
      omega
    exact split_prime hq hqc hq3 hcop hc'
  have h6 := one_mod_six c (by omega) hfac
  refine ⟨⟨hp, by omega, ?_⟩, by omega⟩
  rw [show (r+3)/4=c by omega]
  exact hfac

/-- The reciprocity obstruction needs one congruence per distinct prime,
not a congruence modulo the full prime powers of A. -/
private theorem sign_of_residues (r : ℕ) : ∀ A : ℕ, 0 < A →
    (∀ q : ℕ, q.Prime → q ∣ A → r ≡ 1 [MOD q]) → J(r | A)=1 := by
  refine induction_on_primes (by omega) (by intros; exact jacobiSym.one_right _) ?_
  intro p d hp ih hpos h
  have hd : d ≠ 0 := by intro hd; simp [hd] at hpos
  have h1 := h p hp (dvd_mul_right p d)
  have h2 := ih (by omega) (fun q hq hqd => h q hq (dvd_mul_of_dvd_right hqd p))
  have h3 : (r:ℤ) ≡ 1 [ZMOD p] := by simpa using Int.natCast_modEq_iff.mpr h1
  rw [jacobiSym.mul_right' _ hp.ne_zero hd, jacobiSym.mod_left' h3,
      jacobiSym.one_left, h2, one_mul]

private theorem succeeds {P r : ℕ} (hp : 0 < P) (hr : 0 < r)
    (hdiv : P ∣ r+1) (h4 : 4 ∣ r^2 + P) : Works r P := by
  obtain ⟨k,hk⟩ := hdiv
  obtain ⟨x,hx⟩ := h4
  have hk' : 0 < k := Nat.pos_of_ne_zero (by intro h; simp [h] at hk)
  have hx' : 0 < x := by omega
  let y := r*x*k
  have hy : 0 < y := by unfold y; positivity
  refine ⟨x,y,r*y,hx',hy,by positivity,hx.symm,?_⟩
  have h1 : (r:ℚ) ≠ 0 := by exact_mod_cast hr.ne'
  have h2 : (x:ℚ) ≠ 0 := by exact_mod_cast hx'.ne'
  have h3 : (k:ℚ) ≠ 0 := by exact_mod_cast hk'.ne'
  have h4' : (r:ℚ)^2 + P = 4*x := by exact_mod_cast hx
  have h5 : (r:ℚ)+1 = P*(k:ℚ) := by exact_mod_cast hk
  dsimp [y]
  push_cast
  field_simp
  nlinarith only [h5, congrArg (fun a : ℚ => a*k) h4']

private def small (P : ℕ) := (Finset.range P).filter (fun q => 5 ≤ q ∧ q.Prime)

/-- Choose one reduced progression satisfying both coprimality tests. -/
private theorem choose_class {P : ℕ} (hp : P.Prime) (hp7 : 7 ≤ P) :
    ∃ W a : ℕ, Admissible W a ∧ P ∣ W ∧ P ∣ a+1 ∧
      ∀ q : ℕ, q.Prime → 5 ≤ q → q < P → q ∣ W ∧ a ≡ 1 [MOD q] := by
  let w := ∏ q ∈ small P, q
  have mem {q : ℕ} : q ∈ small P ↔ q < P ∧ 5 ≤ q ∧ q.Prime := by
    simp only [small,Finset.mem_filter,Finset.mem_range]
  have cop24 {q : ℕ} (hq : q.Prime) (h5 : 5 ≤ q) : q.Coprime 24 := by
    have h2 : q.Coprime 2 := hq.coprime_iff_not_dvd.mpr (Nat.not_dvd_of_pos_of_lt (by decide) (by omega))
    have h3 : q.Coprime 3 := hq.coprime_iff_not_dvd.mpr (Nat.not_dvd_of_pos_of_lt (by decide) (by omega))
    exact Nat.coprime_mul_iff_right.mpr ⟨h2.pow_right 3,h3⟩
  have hwp : w.Coprime P := by
    apply Nat.coprime_prod_left_iff.mpr
    intro q hq
    obtain ⟨hlt,_,hprime⟩ := mem.mp hq
    exact hprime.coprime_iff_not_dvd.mpr (fun h => hlt.ne ((Nat.prime_dvd_prime_iff_eq hprime hp).mp h))
  have hw24 : w.Coprime 24 := by
    apply Nat.coprime_prod_left_iff.mpr
    intro q hq
    obtain ⟨_,h5,hprime⟩ := mem.mp hq
    exact cop24 hprime h5
  have hw : 0 < w := Finset.prod_pos (fun q hq => (mem.mp hq).2.2.pos)
  obtain ⟨a,ha,hb⟩ := Nat.chineseRemainder hwp 1 (P-1)
  have hpa : P ∣ a+1 := by
    apply Nat.modEq_zero_iff_dvd.mp
    exact (hb.add_right 1).trans (by rw [Nat.sub_add_cancel (by omega : 1 ≤ P)]; exact Nat.modEq_zero_iff_dvd.mpr dvd_rfl)
  have haw : a.Coprime w := by rw [Nat.coprime_iff_gcd_eq_one, ha.gcd_eq]; simp
  have haw3 : (a+3).Coprime w := by
    have h4 : (4:ℕ).Coprime w := (hw24.of_dvd_right (by decide : 4 ∣ 24)).symm
    rw [Nat.coprime_iff_gcd_eq_one, (ha.add_right 3).gcd_eq]
    exact h4.gcd_eq_one
  have hap : a.Coprime P := by
    apply Nat.Coprime.symm
    exact hp.coprime_iff_not_dvd.mpr fun h => hp.not_dvd_one ((Nat.dvd_add_right h).mp hpa)
  have hap3 : (a+3).Coprime P := by
    apply Nat.Coprime.symm
    apply hp.coprime_iff_not_dvd.mpr
    rw [show a+3=a+1+2 by omega, Nat.dvd_add_right hpa]
    exact Nat.not_dvd_of_pos_of_lt (by decide) (by omega)
  refine ⟨w*P,a,⟨Nat.mul_pos hw hp.pos, Nat.coprime_mul_iff_left.mpr ⟨hw24,cop24 hp (by omega)⟩,
    Nat.coprime_mul_iff_right.mpr ⟨haw,hap⟩,Nat.coprime_mul_iff_right.mpr ⟨haw3,hap3⟩⟩,
    dvd_mul_left P w,hpa,?_⟩
  intro q hq h5 hlt
  have hd : q ∣ w := Finset.dvd_prod_of_mem (fun z : ℕ => z) (mem.mpr ⟨hlt,h5,hq⟩)
  exact ⟨dvd_mul_of_dvd_left hd P,ha.of_dvd hd⟩

/-- Unconditional algebraic reduction. Every represented prime in this class
has the right properties, so not even a finite exceptional set is needed. -/
theorem progression {P : ℕ} (hp : P.Prime) (hp7 : 7 ≤ P) (h4 : P%4=3) :
    ∃ W a : ℕ, Admissible W a ∧ ∀ r : ℕ, Represented r → r ≡ a [MOD W] → Exact P r := by
  obtain ⟨W,a,hOk,hWP,hPa,hsmall⟩ := choose_class hp hp7
  refine ⟨W,a,hOk,?_⟩
  intro r hrep hres
  have hd : P ∣ r+1 := ((hres.add_right 1).dvd_iff hWP).mpr hPa
  have hle := Nat.le_of_dvd (by omega : 0 < r+1) hd
  obtain ⟨he,h24⟩ := eligible_of_represented hrep (by omega)
  have hr4 : r^2%4=1 := by rw [sq,Nat.mul_mod,show r%4=1 by omega]
  have hr8 : r^2%8=1 := by rw [sq,Nat.mul_mod,show r%8=1 by omega]
  have hsum : 4 ∣ r^2 + P := Nat.dvd_of_mod_eq_zero (by omega)
  refine ⟨he, succeeds hp.pos he.1.pos hd hsum, ?_⟩
  intro A hA
  change Works r A at hA
  have ha : A % 4 = 3 := by
    obtain ⟨x,_,_,_,_,_,heq,_⟩ := hA
    omega
  by_contra! hlt
  have hc : r.Coprime A := he.1.coprime_iff_not_dvd.mpr
    (Nat.not_dvd_of_pos_of_lt (by omega) (by omega))
  apply obstruction he.1 hr8 ha hc _ hA
  apply sign_of_residues r A (by omega)
  intro q hq hqd
  have hl := Nat.le_of_dvd (by omega : 0 < A) hqd
  rcases hq.eq_two_or_odd' with h2|hodd
  · subst q; omega
  have hq1 := hq.two_le
  have hodd' := Nat.odd_iff.mp hodd
  by_cases h3 : q=3
  · subst q; change r%3 = 1%3; omega
  obtain ⟨hw,ha1⟩ := hsmall q hq (by omega) (by omega)
  exact (hres.of_dvd hw).trans ha1

end ES001
