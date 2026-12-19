import Mathlib.FieldTheory.IsAlgClosed.Basic
import Mathlib.Tactic.Abel

namespace ThetaSquare

-- C denotes geometric points, J = Pic⁰(C), B = Pic(J).
-- a(P) = [P-W] with W Weierstrass. D is the class of a(C).
-- res on Pic⁰(J) is restriction along a.
structure Geometry (K C J B : Type) [Field K] [IsAlgClosed K] [CharZero K]
    [AddCommGroup J] [AddCommGroup B] where
  -- Smooth genus-two model Y² = f(X) with one point at infinity.
  f : Polynomial K
  quintic : f.natDegree = 5
  smooth : ∀ x : K, f.eval x = 0 → f.derivative.eval x ≠ 0
  points : C ≃ Option {p : K × K // p.2 ^ 2 = f.eval p.1}
  a : C → J
  embedding : Function.Injective a
  infinity : a (points.symm none) = 0
  invol : C → C
  branch : ∀ x (h : f.eval x = 0),
    let p := points.symm (some ⟨(x,0), by simp [h]⟩)
    invol p = p
  conjugate : ∀ p, a (invol p) = -a p
  effective : ∀ x, ∃ p q, a p + a q = x
  uniquePair : ∀ p q r s, a p + a q ≠ 0 → a r + a s = a p + a q → r = p ∨ r = q
  D : B
  translate : J → B → B
  zero : translate 0 D = D
  compose : ∀ x z, translate x (translate z D) = translate (x + z) D
  picZero : AddSubgroup B
  algebraic : ∀ x, translate x D - D ∈ picZero
  res : B → J
  additive : ∀ u v, u ∈ picZero → v ∈ picZero → res (u + v) = res u + res v
  faithful : ∀ u v, u ∈ picZero → v ∈ picZero → res u = res v → u = v
  -- Proper intersection of degree two and adjunction D|C ~ 2W.
  cut : ∀ x, x ≠ 0 → ∃ u v, res (translate x D - D) = a u + a v ∧
    ∀ r, (r = u ∨ r = v) ↔ ∃ s, a r + x = a s
  inversePull : B → B
  inversion : ∀ z, inversePull (translate z D) = translate (-z) D

variable {K C J B : Type} [Field K] [IsAlgClosed K] [CharZero K]
  [AddCommGroup J] [AddCommGroup B] (g : Geometry K C J B)

private theorem pair {u v p q : C} (h : ∀ r, (r = u ∨ r = v) ↔ (r = p ∨ r = q)) :
    (u = p ∧ v = q) ∨ (u = q ∧ v = p) := by
  have hu := (h u).mp (.inl rfl)
  have hv := (h v).mp (.inr rfl)
  have hp := (h p).mpr (.inl rfl)
  have hq := (h q).mpr (.inr rfl)
  grind

def delta (x : J) := g.translate x g.D - g.D

theorem restrictDelta (x : J) : g.res (delta g x) = -x := by
  by_cases hx : x = 0
  · have h := g.additive 0 0 g.picZero.zero_mem g.picZero.zero_mem
    rw [add_zero] at h
    have hz : g.res 0 = 0 := by
      exact add_left_cancel ((add_zero (g.res 0)).trans h).symm
    simp [delta, hx, g.zero, hz]
  obtain ⟨p,q,e⟩ := g.effective (-x)
  obtain ⟨u,v,d,h⟩ := g.cut x hx
  have supp : ∀ r, (r = u ∨ r = v) ↔ (r = p ∨ r = q) := by
    intro r
    rw [h]
    constructor
    · rintro ⟨s,hs⟩
      apply g.uniquePair p q r (g.invol s) (by rw [e]; exact neg_ne_zero.mpr hx)
      rw [g.conjugate, ← hs, e]
      abel
    · rintro (rfl|rfl)
      · exact ⟨g.invol q, by rw [g.conjugate, ← neg_neg x, ← e]; abel⟩
      · exact ⟨g.invol p, by rw [g.conjugate, ← neg_neg x, ← e]; abel⟩
  unfold delta
  rw [d, ← e]
  rcases pair supp with ⟨rfl,rfl⟩|⟨rfl,rfl⟩
  · rfl
  · exact add_comm _ _

theorem deltaAdd (x y : J) : delta g (x+y) = delta g x + delta g y := by
  apply g.faithful _ _ (g.algebraic _) (g.picZero.add_mem (g.algebraic x) (g.algebraic y))
  rw [g.additive _ _ (g.algebraic x) (g.algebraic y)]
  change g.res (delta g (x+y)) = g.res (delta g x) + g.res (delta g y)
  rw [restrictDelta, restrictDelta, restrictDelta]
  abel

theorem translated (L : B) (theta : ∃ z, L = g.translate z g.D) (x : J) :
    g.translate x L = delta g x + L := by
  obtain ⟨z,rfl⟩ := theta
  rw [g.compose, ← sub_add_cancel (g.translate (x+z) g.D) g.D]
  change delta g (x+z) + _ = _
  rw [deltaAdd]
  unfold delta
  abel

theorem square (L : B) (theta : ∃ z, L = g.translate z g.D) (x y : J) :
    g.translate x L + g.translate y L = g.translate (x+y) L + L := by
  simp only [translated g L theta, deltaAdd]
  abel

theorem stabilizer (L : B) (theta : ∃ z, L = g.translate z g.D) (x : J) :
    g.translate x L = L ↔ x = 0 := by
  rw [translated g L theta, add_eq_right]
  constructor
  · intro h
    have h0 : delta g 0 = 0 := by simp [delta, g.zero]
    have e := congrArg g.res (h.trans h0.symm)
    rwa [restrictDelta, restrictDelta, neg_inj] at e
  · rintro rfl
    simp [delta, g.zero]

theorem twoTorsion (L : B) (theta : ∃ z, L = g.translate z g.D)
    (x : J) (order : x+x = 0) :
    g.translate x L + g.translate x L = L + L := by
  rw [square g L theta, order, (stabilizer g L theta 0).mpr rfl]

theorem counterexample (L : B) (theta : ∃ z, L = g.translate z g.D)
    (_symmetry : g.inversePull L = L) :
    ∃ x : J, x+x = 0 ∧ g.translate x L ≠ L := by
  obtain ⟨t,ht⟩ := IsAlgClosed.exists_root g.f (by intro he; have hn := g.quintic; simp [Polynomial.natDegree, he] at hn)
  change g.f.eval t = 0 at ht
  let p : C := g.points.symm (some ⟨(t,0), by simp [ht]⟩)
  have fixed : g.invol p = p := g.branch t ht
  have h := g.conjugate p
  rw [fixed] at h
  refine ⟨g.a p, ?_, ?_⟩
  · exact (congrArg (fun z => z + g.a p) h).trans (neg_add_cancel _)
  · intro e
    have eq := g.embedding (((stabilizer g L theta _).mp e).trans g.infinity.symm)
    cases g.points.symm.injective eq

theorem symmetricBase : g.inversePull g.D = g.D := by
  simpa only [neg_zero, g.zero] using g.inversion 0

theorem failsOnBase : ∃ x : J, x+x = 0 ∧ g.translate x g.D ≠ g.D :=
  counterexample g g.D ⟨0, g.zero.symm⟩ (symmetricBase g)

end ThetaSquare
#print axioms ThetaSquare.counterexample
#print axioms ThetaSquare.square
#print axioms ThetaSquare.stabilizer
#print axioms ThetaSquare.twoTorsion
#print axioms ThetaSquare.failsOnBase
