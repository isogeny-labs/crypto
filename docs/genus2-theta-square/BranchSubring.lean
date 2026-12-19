import BranchRatios

/-! Recover the quadratic and the two highest free coefficients of the cubic. -/
noncomputable section
open Polynomial ThetaSquare.Affine
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K) {R : Type} [CommRing R]
variable (f : R →+* datumRing c) {u v : Datum c → K}

def InImage (u : Datum c → K) : Prop := ∃ t, (f t).val = u

theorem InImage.add (a : InImage c f u) (b : InImage c f v) :
    InImage c f (fun d => u d + v d) := by
  obtain ⟨t,rfl⟩ := a
  obtain ⟨s,rfl⟩ := b
  exact ⟨t+s,by rw [map_add]; rfl⟩

theorem InImage.sub (a : InImage c f u) (b : InImage c f v) :
    InImage c f (fun d => u d - v d) := by
  obtain ⟨t,rfl⟩ := a
  obtain ⟨s,rfl⟩ := b
  exact ⟨t-s,by rw [map_sub]; rfl⟩

theorem InImage.mul (a : InImage c f u) (b : InImage c f v) :
    InImage c f (fun d => u d * v d) := by
  obtain ⟨t,rfl⟩ := a
  obtain ⟨s,rfl⟩ := b
  exact ⟨t*s,by rw [map_mul]; rfl⟩

theorem InImage.change (a : InImage c f u) (e : ∀ d, v d = u d) :
    InImage c f v := by rwa [funext e]

structure ContainsFour (B : BranchPair c) : Prop where
  scalar : ∀ x : K, InImage c f (fun _ => x)
  left : InImage c f (rootAt c B.p.val.1)
  right : InImage c f (rootAt c B.q.val.1)
  mixed : InImage c f (crossValue c B.p B.q)

variable {B : BranchPair c} (h : ContainsFour c f B)
include h

theorem ContainsFour.quadratic :
    InImage c f (fun d => d.a.coeff 0) ∧ InImage c f (fun d => d.a.coeff 1) := by
  let x := B.p.val.1
  let y := B.q.val.1
  have t : InImage c f (fun d => d.a.coeff 1) := by
    apply ((((h.left.sub c f h.right).sub c f (h.scalar (x^2-y^2))).mul c f
      (h.scalar (x-y)⁻¹))).change c f
    intro d
    rw [root_formula,root_formula,← div_eq_mul_inv,eq_div_iff (sub_ne_zero.mpr B.ne)]
    dsimp [x,y]
    ring
  refine ⟨?_,t⟩
  apply ((h.left.sub c f (t.mul c f (h.scalar x))).sub c f (h.scalar (x^2))).change c f
  intro d
  rw [root_formula]
  dsimp [x]
  ring

theorem ContainsFour.upper (n : ℕ) (hn : 0 < n) :
    InImage c f (fun d => (d.w c).coeff n) := by
  by_cases hi : 3 ≤ n
  · by_cases he : n = 3
    · subst n
      apply (h.scalar c.f.leadingCoeff).change c f
      intro d
      rw [← (d.cubic c).1]
      exact (d.cubic c).2
    apply (h.scalar 0).change c f
    intro d
    exact coeff_eq_zero_of_natDegree_lt (by rw [(d.cubic c).1]; omega)
  obtain ⟨a,b⟩ := h.quadratic c f
  simp_rw [coefficient_w c _ n,ite_eq_right hn.ne',sub_zero]
  exact (h.scalar _).sub c f ((a.mul c f (ContainsFour.upper (n+2) (by omega))).add c f
    (b.mul c f (ContainsFour.upper (n+1) (by omega))))
termination_by 3-n

theorem ContainsFour.difference (x y : K) :
    InImage c f (fun d => tailAt c y d - tailAt c x d) := by
  apply ((((h.upper c f 1 (by decide)).mul c f (h.scalar (y-x))).add c f
    ((h.upper c f 2 (by decide)).mul c f (h.scalar (y^2-x^2)))).add c f
      (h.scalar (c.f.leadingCoeff * (y^3-x^3)))).change c f
  intro d
  rw [tail_formula,tail_formula]
  ring

end ThetaSquare.Quintic
