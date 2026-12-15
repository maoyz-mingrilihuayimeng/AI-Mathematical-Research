import Period
import Density

/-!
Check Sections 4 and 5 against independently written, expanded statements.
In particular the imported analytic input must be an argument, and its expanded
form must mention only the shifted form and primes in arithmetic progressions.
-/
open Filter
open scoped Classical
namespace SectionAudit

private def family (r : ℕ) : Prop :=
  Nat.Prime r ∧ r % 12 = 1 ∧ ∀ q : ℕ, Nat.Prime q → q ∣ (r+3)/4 → q % 3 = 1

private def succeeds (r A : ℕ) : Prop :=
  ∃ x y z : ℕ, 0 < x ∧ 0 < y ∧ 0 < z ∧ 4*x = r^2 + A ∧
    (4:ℚ) / (r:ℚ)^2 = 1 / (x:ℚ) + 1 / (y:ℚ) + 1 / (z:ℚ)

private def sortedPair (r y z : ℕ) : Prop :=
  y ≤ z ∧ ∃ x : ℕ, 0 < x ∧ 0 < y ∧ 0 < z ∧ 4*x = r^2 + 19 ∧
    (4:ℚ) / (r:ℚ)^2 = 1 / (x:ℚ) + 1 / (y:ℚ) + 1 / (z:ℚ)

/-- Compare the concrete counterexample with the original rational equation. -/
theorem collision : family 21169 ∧ family 47161 ∧
    21169 % 1444 = 47161 % 1444 ∧ succeeds 21169 19 ∧ ¬ succeeds 47161 19 := by
  obtain ⟨h₁,h₂,ha,hb,_,hs,hf⟩ := ES001.period19
  exact ⟨h₁,h₂,ha.trans hb.symm,hs,hf⟩

/-- Both exact counts, with normalized order and no cutoff on y or z. -/
theorem counts : ∃ S : Finset (ℕ × ℕ), S.card = 3 ∧
    (∀ y z : ℕ, sortedPair 21169 y z ↔ (y,z) ∈ S) ∧
    (∀ y z : ℕ, ¬ sortedPair 47161 y z) :=
  ⟨ES001.triples19, ES001.period19.2.2.2.2.1, ES001.pairs21, ES001.no_pair47⟩

private def lowerBound (S : ℕ → Prop) : Prop :=
  ∃ c : ℝ, 0 < c ∧ ∀ᶠ Y : ℕ in atTop,
    c * Y ≤ (((Finset.range (Y+1)).filter S).card : ℝ) * (Real.log (Y:ℝ)) ^ (3/2:ℝ)

/-- This is a hypothesis, never declared as a new axiom. -/
def analyticInput : Prop :=
  ∀ W a : ℕ, (0 < W ∧ Nat.Coprime W 24 ∧ Nat.Coprime a W ∧ Nat.Coprime (a+3) W) →
    lowerBound (fun r => (Nat.Prime r ∧ ∃ u v : ℤ, IsCoprime u v ∧
      (r:ℤ) + 3 = 4*(u^2 + u*v + v^2)) ∧ r % W = a % W)

private def exactAt (P r : ℕ) : Prop :=
  family r ∧ (succeeds r P ∧ ∀ ⦃A : ℕ⦄, succeeds r A → P ≤ A)

theorem quantitative (h : analyticInput) (P : ℕ) (hp : Nat.Prime P)
    (h7 : 7 ≤ P) (h4 : P%4 = 3) : lowerBound (exactAt P) :=
  ES001.prescribed_many h hp h7 h4

theorem infinitely_many (h : analyticInput) (P : ℕ) (hp : Nat.Prime P)
    (h7 : 7 ≤ P) (h4 : P%4 = 3) : Set.Infinite {r | exactAt P r} :=
  ES001.prescribed_infinite h hp h7 h4

theorem unbounded (h : analyticInput) (B : ℕ) :
    ∃ P r : ℕ, B < P ∧ family r ∧ succeeds r P ∧ ∀ ⦃A : ℕ⦄, succeeds r A → P ≤ A :=
  ES001.minima_unbounded h B

#print axioms ES001.period19
#print axioms ES001.no_period_1444
#print axioms ES001.progression
#print axioms ES001.prescribed_many
#print axioms ES001.prescribed_infinite
#print axioms ES001.minima_unbounded
#print axioms SectionAudit.collision
#print axioms SectionAudit.counts
#print axioms SectionAudit.quantitative
#print axioms SectionAudit.infinitely_many
#print axioms SectionAudit.unbounded

end SectionAudit
