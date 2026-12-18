import ProductGroup

/-! Local representatives of the chord and tangent line. -/
namespace ThetaWitness.OrdinaryModel.Cubic.Addition
open Lean.Grind
noncomputable section
variable {k : Type} [Field k] {a b x y u v m c z r t N D : k} {P Q : Point a b}

def View (P : Point a b) (i : Bool) (x y : k) :=
  onPatch i P ∧ entry i false P = x ∧ entry i true P = y

theorem affineView (p : View P false x y) : ∃ e, P = .aff x y e := by
  cases P with
  | origin => exact False.elim p.1
  | aff X Y e =>
    have l : X = x := p.2.1
    have s : Y = y := p.2.2
    subst x y
    exact ⟨e,rfl⟩

theorem divided (s : Slice a b m c x u z) (l : y = m*x+c) (q : v = m*u+c) :
    x*x+x*u+u*u+a = (y+v)*m := by
  unfold Slice at s
  grind

def linePair (a x y u v N D : k) :=
  (N = y-v ∧ D = x-u) ∨ (N = x*x+x*u+u*u+a ∧ D = y+v)

theorem lineScale (s : Slice a b m c x u z) (l : y = m*x+c) (q : v = m*u+c)
    (e : linePair a x y u v N D) : N = D*m := by
  have := divided s l q
  unfold linePair at e
  grind

variable (h : CurveData a b)
include h

theorem usable (p : View P false x y) (u v : k) :
    (y-v ≠ 0 ∨ x-u ≠ 0) ∨ (x*x+x*u+u*u+a ≠ 0 ∨ y+v ≠ 0) := by
  obtain ⟨e,_⟩ := affineView p
  have t := h.two
  by_cases l : y-v = 0
  · by_cases f : x-u = 0
    · by_cases d : x*x+x*u+u*u+a = 0
      · have ne := regular h e (m:=0) (by grind)
        exact .inr (.inr (fun w => ne ((Field.of_mul_eq_zero
          (show 2*y = 0 by grind)).resolve_left t)))
      exact .inr (.inl d)
    exact .inl (.inr f)
  exact .inl (.inl l)

theorem direct (p : View P false x y) (q : View Q false u v)
    (l : linePair a x y u v N D) (d : D ≠ 0)
    (sm : m = N*D⁻¹) (sz : z = m*m-x-u) :
    View (plus h P Q) false z (m*(u-z)-v) := by
  obtain ⟨e,rfl⟩ := affineView p
  obtain ⟨f,rfl⟩ := affineView q
  obtain ⟨M,C,Z,L,R,s⟩ := existsSlice h e f (by unfold linePair at l; grind)
  have r := lineScale s L R l
  have i := Field.mul_inv_cancel d
  have em : m = M := by grind
  have t := s.1
  rw [slant h e f s L R,point_eq s.third]
  exact ⟨True.intro,show Z = z by grind,show -(M*Z+C) = m*(u-z)-v by grind⟩

omit h in
theorem rescale (s : Slice a b m c x u z) (w : v = m*u+c) (rm : r*m = 1)
    {B E : k} (b1 : B = 1-(x+u)*r*r) (b2 : E = (u*r*r-B)-v*r*r*r) :
    B = z*r*r ∧ E = (-(m*z+c))*r*r*r := by
  have := s.1
  constructor
  · grind
  have br : B = z*r*r := by grind
  grind

omit h in
theorem toOrigin {B E : k} (p : y*y = poly a b x) (rr : r ≠ 0)
    (hx : B = x*r*r) (hy : E = y*r*r*r) (n : E ≠ 0) :
    View (.aff x y p) true (r*B*E⁻¹) (r*r*r*E⁻¹) := by
  have ny : y ≠ 0 := by grind
  have q := Field.mul_inv_cancel n
  have e := Field.mul_inv_cancel ny
  have f : r*r*r*E⁻¹ = y⁻¹ := by grind
  exact ⟨ny,show x*y⁻¹ = r*B*E⁻¹ by grind,f.symm⟩

theorem reciprocal {B E : k} (p : View P false x y) (q : View Q false u v)
    (l : linePair a x y u v N D) (n : N ≠ 0) (sr : r = D*N⁻¹)
    (b1 : B = 1-(x+u)*r*r) (b2 : E = (u*r*r-B)-v*r*r*r) (ne : E ≠ 0) :
    View (plus h P Q) true (r*B*E⁻¹) (r*r*r*E⁻¹) := by
  obtain ⟨e,rfl⟩ := affineView p
  obtain ⟨f,rfl⟩ := affineView q
  by_cases a1 : x = u ∧ y = -v
  · have d : D = 0 := by unfold linePair at l; grind
    have rr : r = 0 := by grind
    rw [plus,(result h e f).choose_spec.1 a1,rr]
    simp [View,onPatch,entry,Semiring.zero_mul]
  obtain ⟨M,C,Z,L,R,s⟩ := existsSlice h e f a1
  have scale := lineScale s L R l
  have inv := Field.mul_inv_cancel n
  have rm : r*M = 1 := by grind
  have nz : r ≠ 0 := (ThetaSections.Atlas.nonzeroMul.mp
    (show r*M ≠ 0 by rw [rm]; exact Ne.symm Field.zero_ne_one)).1
  rw [slant h e f s L R,point_eq s.third]
  obtain ⟨i,j⟩ := rescale s R rm b1 b2
  exact toOrigin s.third nz i j ne

#print axioms affineView
#print axioms divided
#print axioms lineScale
#print axioms usable
#print axioms direct
#print axioms rescale
#print axioms toOrigin
#print axioms reciprocal
end
end ThetaWitness.OrdinaryModel.Cubic.Addition
