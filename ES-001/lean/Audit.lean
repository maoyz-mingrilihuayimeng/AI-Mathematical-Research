import ES001

/-!
An independent statement check: spell out the target without the definitions
`R`, `Eligible`, `Works` or `IsLeast` from the proof. The only proof term
below is the theorem being audited. A change to its mathematical meaning
should make this file fail to elaborate.
-/

namespace ES001Audit

theorem statement :
    let r : ℕ := 9349928570761
    let succeeds := fun A : ℕ => ∃ x y z : ℕ,
      x > 0 ∧ y > 0 ∧ z > 0 ∧ 4*x = r^2 + A ∧
      (4:ℚ) / (r:ℚ)^2 = 1 / (x:ℚ) + 1 / (y:ℚ) + 1 / (z:ℚ)
    (Nat.Prime r ∧ r % 12 = 1 ∧
      ∀ q : ℕ, Nat.Prime q → q ∣ (r + 3) / 4 → q % 3 = 1) ∧
    (succeeds 163 ∧ ∀ ⦃A : ℕ⦄, succeeds A → 163 ≤ A) :=
  ES001.counterexample

/-- Direct negation of a uniform bound of 159 for the given family. -/
theorem no_uniform_159 :
    ¬ (∀ r : ℕ, ES001.Eligible r → ∃ A : ℕ, A ≤ 159 ∧ ES001.Works r A) := by
  intro h
  obtain ⟨A, hA, hw⟩ := h 9349928570761 ES001.counterexample.1
  have : 163 ≤ A := ES001.counterexample.2.2 hw
  omega

#print axioms ES001.obstruction
#print axioms ES001.counterexample
#print axioms ES001Audit.statement
#print axioms ES001Audit.no_uniform_159

end ES001Audit
