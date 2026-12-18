import LineProduct

/-! Local parameters generate the vanishing ideal. An invertible regular
    change of variables preserves that generator up to a regular unit. -/
namespace ThetaSections.Line
open Lean.Grind Atlas
open ThetaWitness.OrdinaryModel.Cubic
open ThetaWitness.OrdinaryModel (poly)
open Classical
noncomputable section
variable {k : Type} [Field k] {a b x y u v : k} {P Q : Point a b}
  {f g l r : k → k → k} {i j : Int} {U : Point a b → Prop}

variable {F G : Point a b → k}

def coord (P : Point a b) := evalAt P (chartParam P).choose

theorem coordZero (P : Point a b) : coord P P = 0 := by
  rw [coord,centerEval]; exact (chartParam P).choose_spec.2.1

theorem coordAff (P : Point a b) (e : y*y = poly a b x) :
    coord P (point a b x y) = param P x y := by
  rw [coord,evalAff P _ e]; exact (chartParam P).choose_spec.2.2 _ _

theorem coordReg (P : Point a b) : Frac (curve P) P (coord P) :=
  (toChart P (chartParam P).choose_spec.1).frac (here P)

variable (H : Closed k) (h : CurveData a b)
include H h

theorem germValue (t : Frac (curve P) P F) :
    ThetaWitness.OrdinaryModel.Cubic.Near P (fun x y => F (point a b x y)) (F P) := by
  obtain ⟨L,R,u,v,w⟩ := t
  obtain ⟨l,p,e⟩ := fromChart u
  obtain ⟨r,q,f⟩ := fromChart v
  have i := w.here
  refine ⟨_,_,p,q,?_,?_,?_⟩
  · rw [← centerEval,← f P (here P)]
    exact i.1
  · rw [← centerEval,← centerEval,← f P (here P),← e P (here P)]
    exact i.2.symm
  refine Generic.mono (Generic.and (dense H h w) (oftenDom P)) ?_
  intro x y d m
  have j := m.1.2
  rw [f _ m.2,e _ m.2,evalAff P l d,evalAff P r d] at j
  exact j

theorem extendOne (t : Frac (curve P) P F) (w : Often (fun Q => F Q = 1)) : F P = 1 := by
  obtain ⟨L,R,u,v,n,d,e⟩ := germValue H h t
  have j : valueAt P R = valueAt P L := by
    apply chartEq H h v u
    exact Generic.mono (Generic.and w e) fun _ _ _ m => by
      have g := m.2
      dsimp only at g
      rw [m.1,Semiring.one_mul] at g
      exact g
  have := Field.mul_inv_cancel n
  grind

theorem divideLocal (t : Frac (curve P) P F) (z : F P = 0) :
    ∃ G, Frac (curve P) P G ∧ Atlas.Near (curve P) P (fun Q => F Q = coord P Q * G Q) := by
  have d := germValue H h t
  rw [z] at d
  obtain ⟨l,r,u,v,n,e⟩ := d.ideal h
  have m := (toChart P v).frac (here P)
  have nz : evalAt P r P ≠ 0 := by rw [centerEval]; exact n
  refine ⟨_,((toChart P u).frac (here P)).mul (m.inv nz),shrink H ?_ ?_⟩
  · apply Generic.mono (e.and (chartLive H h v n))
    intro x y g w
    dsimp only
    rw [coordAff P g,evalAff P l g,evalAff P r g,← Semiring.mul_assoc,← w.1,
      Semiring.mul_assoc,Field.mul_inv_cancel w.2,Semiring.mul_one]
  rw [coordZero,z,Semiring.zero_mul]

variable {u v : Point a b → Point a b}

theorem parameterUnit (m : Map curve curve u) (n : Map curve curve v)
    (e : ∀ z, v (u z) = z) (P : Point a b) :
    ∃ G, UnitAt curve P G ∧ Atlas.Near (curve P) P (fun Q => coord (u P) (u Q) = coord P Q * G Q) := by
  obtain ⟨A,p,s⟩ := divideLocal H h ((m P).frac (coordReg (u P))) (coordZero _)
  obtain ⟨B,q,t⟩ := divideLocal H h ((n (u P)).frac (coordReg (v (u P)))) (coordZero _)
  have one : A P * B (u P) = 1 := by
    apply extendOne H h (p.mul ((m P).frac q))
    apply Generic.mono (Generic.and (dense H h (s.both ((m P).near t))) (paramLive P))
    intro x y g w
    have j := w.1.2
    change coord (v (u P)) (v (u (point a b x y))) = _ at j
    rw [e,e] at j
    have a := w.1.1
    simp only [Function.comp_apply] at a ⊢
    rw [a,coordAff _ g] at j
    have := Field.inv_mul_cancel w.2
    grind
  exact ⟨A,⟨p,(nonzeroMul.mp (one.symm ▸ Ne.symm Field.zero_ne_one)).1⟩,s⟩

#print axioms coordZero
#print axioms coordAff
#print axioms coordReg
#print axioms germValue
#print axioms extendOne
#print axioms divideLocal
#print axioms parameterUnit
end
end ThetaSections.Line
