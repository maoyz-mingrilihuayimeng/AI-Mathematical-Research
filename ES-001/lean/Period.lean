import ES001

/-!
# ES-001, Section 4: two roots in the same proposed period class

`Pair19 r y z` represents an unordered completion at shift 19, with the
representative chosen by y ≤ z. The finite calculations below enumerate
exponent vectors of divisors, never a bounded range of denominators.
-/
namespace ES001

def Pair19 (r y z : ℕ) : Prop :=
  y ≤ z ∧ ∃ x : ℕ, 0 < x ∧ 0 < y ∧ 0 < z ∧ 4*x = r^2 + 19 ∧
    (4 : ℚ) / (r : ℚ)^2 = 1 / (x : ℚ) + 1 / (y : ℚ) + 1 / (z : ℚ)

theorem works19_iff {r : ℕ} : Works r 19 ↔ ∃ y z, Pair19 r y z := by
  constructor
  · rintro ⟨x,y,z,hx,hy,hz,hs,he⟩
    rcases le_total y z with h|h
    · exact ⟨y,z,h,x,hx,hy,hz,hs,he⟩
    · exact ⟨z,y,h,x,hx,hz,hy,hs,he.trans (by ring)⟩
  · rintro ⟨y,z,_,x,hx,hy,hz,hs,he⟩
    exact ⟨x,y,z,hx,hy,hz,hs,he⟩

private theorem pair_of_int {r x y z : ℕ} (hr : 0 < r) (hx : 0 < x) (hy : 0 < y)
    (hz : 0 < z) (hs : 4*x = r^2 + 19) (ho : y ≤ z)
    (h : 4*x*y*z = r^2*(y*z+x*z+x*y)) : Pair19 r y z := by
  refine ⟨ho, x, hx, hy, hz, hs, ?_⟩
  have h1 : (r : ℚ) ≠ 0 := by exact_mod_cast hr.ne'
  have h2 : (x : ℚ) ≠ 0 := by exact_mod_cast hx.ne'
  have h3 : (y : ℚ) ≠ 0 := by exact_mod_cast hy.ne'
  have h4 : (z : ℚ) ≠ 0 := by exact_mod_cast hz.ne'
  have he : (4:ℚ)*x*y*z = (r:ℚ)^2*(y*z+x*z+x*y) := by exact_mod_cast h
  field_simp
  linarith only [he]

private def decode (m d : ℕ) : ℕ × ℕ := ((m+d)/19, (m+m^2/d)/19)

/-- Keep both coordinates, including the order constraint, in the divisor reduction. -/
private theorem encode {r y z m : ℕ} (hr : 0 < r) (hm : 4*m = r^2*(r^2+19))
    (sol : Pair19 r y z) :
    ∃ d, d ∣ m^2 ∧ d ≤ m ∧ (m+d)%19 = 0 ∧ (y,z) = decode m d := by
  obtain ⟨ho, x, hx, hy, hz, hs, h⟩ := sol
  have hm' : m = r^2*x := by rw [← hs] at hm; nlinarith only [hm]
  have hc : 4*x*y*z = r^2*(y*z+x*z+x*y) := by
    have h1 : (r : ℚ) ≠ 0 := by exact_mod_cast hr.ne'
    have h2 : (x : ℚ) ≠ 0 := by exact_mod_cast hx.ne'
    have h3 : (y : ℚ) ≠ 0 := by exact_mod_cast hy.ne'
    have h4 : (z : ℚ) ≠ 0 := by exact_mod_cast hz.ne'
    field_simp at h
    have he : (4:ℚ)*x*y*z = (r:ℚ)^2*(y*z+x*z+x*y) := by linarith only [h]
    exact_mod_cast he
  rw [hs] at hc
  have eq : 19*y*z = m*y + m*z := by rw [hm']; nlinarith only [hc]
  have hy' : m ≤ 19*y := Nat.le_of_mul_le_mul_right (by rw [eq]; omega) hz
  let d := 19*y-m
  let e := 19*z-m
  have hd : d + m = 19*y := Nat.sub_add_cancel hy'
  have he : e + m = 19*z := Nat.sub_add_cancel (by omega)
  have hde : (d+m)*(e+m) = m*(d+m)+m*(e+m) := by
    rw [hd,he]
    nlinarith only [eq]
  have fac : m^2 = d*e := by nlinarith only [hde]
  have hpos : 0 < d := by
    have pos : 0 < m^2 := by rw [hm']; positivity
    by_contra! h0
    rw [fac, show d=0 by omega, zero_mul] at pos
    omega
  have hle : d ≤ m := by nlinarith [show d ≤ e by omega]
  refine ⟨d, ⟨e,fac⟩, hle, by omega, ?_⟩
  unfold decode
  rw [fac, Nat.mul_div_cancel_left _ hpos]
  exact Prod.ext (by dsimp; omega) (by dsimp; omega)

private theorem h21 : Nat.Prime 21169 := by
  primality (cert := .witnesses [.lucas { root := 13, primeFactors := [2,3,7] }])
private theorem h47 : Nat.Prime 47161 := by
  primality (cert := .witnesses [.lucas { root := 17, primeFactors := [2,3,5,131] }])
private theorem h2m : Nat.Prime 2036939 := by
  primality (cert := .witnesses [.lucas { root := 2, primeFactors := [2,113,9013] },
    .lucas { root := 5, primeFactors := [2,3,751] }])
private theorem h111m : Nat.Prime 111207997 := by
  primality (cert := .witnesses [.lucas { root := 5, primeFactors := [2,3,131,23581] },
    .lucas { root := 6, primeFactors := [2,3,5,131] }])

private theorem eligible_of_two {p a b : ℕ} (hp : p.Prime) (ha : a.Prime) (hb : b.Prime)
    (hmod : p%12 = 1) (hf : (p+3)/4 = a*b) (ha' : a%3=1) (hb' : b%3=1) : Eligible p := by
  refine ⟨hp, hmod, ?_⟩
  intro q hq hd
  rw [hf,hq.dvd_mul,Nat.prime_dvd_prime_iff_eq hq ha,Nat.prime_dvd_prime_iff_eq hq hb] at hd
  rcases hd with rfl | rfl <;> assumption

theorem eligible21 : Eligible 21169 := by
  apply eligible_of_two h21 (a:=67) (b:=79) <;> norm_num

theorem eligible47 : Eligible 47161 := by
  apply eligible_of_two h47 (a:=13) (b:=907) <;> norm_num

private abbrev m21 : ℕ := 50204355797022845
private abbrev m47 : ℕ := 1236721849110441185

def triples19 : Finset (ℕ × ℕ) :=
  {(2642334515694060,113937363091534905476255460),
   (2642391252424480,123060916929662397664),
   (4152667846615530,7265109865469826)}

set_option maxRecDepth 4096 in
private theorem table21 : ∀ (i : Fin 5) (j k l : Fin 3),
    let d := 21169^i.val * 5^j.val * 11^k.val * 2036939^l.val
    d ≤ m21 → (m21+d)%19 = 0 → decode m21 d ∈ triples19 := by
  decide +kernel

private theorem table47 : ∀ (i : Fin 5) (j k : Fin 3),
    let d := 47161^i.val * 5^j.val * 111207997^k.val
    d ≤ m47 → (m47+d)%19 = 0 → False := by
  decide +kernel

/-- These are exactly the three completions up to interchanging y and z. -/
theorem pairs21 (y z : ℕ) : Pair19 21169 y z ↔ (y,z) ∈ triples19 := by
  constructor
  · intro h
    obtain ⟨d, hd, le, hmod, hpair⟩ := encode h21.pos (m:=m21) (by decide +kernel) h
    rw [show m21^2=21169^4*5^2*11^2*2036939^2 by decide +kernel] at hd
    obtain ⟨d₁,d₂,h₁,h₂,rfl⟩ := dvd_mul.mp hd
    obtain ⟨d₃,d₄,h₃,h₄,rfl⟩ := dvd_mul.mp h₁
    obtain ⟨d₅,d₆,h₅,h₆,rfl⟩ := dvd_mul.mp h₃
    obtain ⟨i,hi,rfl⟩ := (Nat.dvd_prime_pow h21).mp h₅
    obtain ⟨j,hj,rfl⟩ := (Nat.dvd_prime_pow (by norm_num : Nat.Prime 5)).mp h₆
    obtain ⟨k,hk,rfl⟩ := (Nat.dvd_prime_pow (by norm_num : Nat.Prime 11)).mp h₄
    obtain ⟨l,hl,rfl⟩ := (Nat.dvd_prime_pow h2m).mp h₂
    rw [hpair]
    exact table21 ⟨i,by omega⟩ ⟨j,by omega⟩ ⟨k,by omega⟩ ⟨l,by omega⟩ le hmod
  · simp only [triples19, Finset.mem_insert, Finset.mem_singleton, Prod.mk.injEq]
    rintro (⟨rfl,rfl⟩ | ⟨rfl,rfl⟩ | ⟨rfl,rfl⟩) <;>
      apply pair_of_int (x:=112031645) <;> decide +kernel

theorem no_pair47 (y z : ℕ) : ¬ Pair19 47161 y z := by
  intro h
  obtain ⟨d, hd, le, hmod, _⟩ := encode h47.pos (m:=m47) (by decide +kernel) h
  rw [show m47^2=47161^4*5^2*111207997^2 by decide +kernel] at hd
  obtain ⟨d₁,d₂,h₁,h₂,rfl⟩ := dvd_mul.mp hd
  obtain ⟨d₃,d₄,h₃,h₄,rfl⟩ := dvd_mul.mp h₁
  obtain ⟨i,hi,rfl⟩ := (Nat.dvd_prime_pow h47).mp h₃
  obtain ⟨j,hj,rfl⟩ := (Nat.dvd_prime_pow (by norm_num : Nat.Prime 5)).mp h₄
  obtain ⟨k,hk,rfl⟩ := (Nat.dvd_prime_pow h111m).mp h₂
  exact table47 ⟨i,by omega⟩ ⟨j,by omega⟩ ⟨k,by omega⟩ le hmod

theorem period19 : Eligible 21169 ∧ Eligible 47161 ∧
    21169 % 1444 = 953 ∧ 47161 % 1444 = 953 ∧
    triples19.card = 3 ∧ Works 21169 19 ∧ ¬ Works 47161 19 := by
  refine ⟨eligible21, eligible47, by decide, by decide, by decide +kernel, ?_, ?_⟩
  · apply works19_iff.mpr
    exact ⟨2642334515694060,113937363091534905476255460,(pairs21 _ _).mpr (by decide +kernel)⟩
  · intro h
    obtain ⟨y,z,hyz⟩ := works19_iff.mp h
    exact no_pair47 y z hyz

theorem no_period_1444 : ¬ (∀ a b : ℕ, Eligible a → Eligible b →
    a % 1444 = b % 1444 → (Works a 19 ↔ Works b 19)) := by
  intro h
  exact period19.2.2.2.2.2.2 ((h _ _ eligible21 eligible47 (by decide)).mp period19.2.2.2.2.2.1)

end ES001
