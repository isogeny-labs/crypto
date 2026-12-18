import PicardSlant

/-! A principal coefficient function is witnessed by one nonzero
    rational function with the indicated local equations everywhere.
    This definition makes no reference to point addition. -/
namespace ThetaWitness.OrdinaryModel.Cubic
open Lean.Grind
noncomputable section
variable {k : Type} [Field k] {a b x y u v X Z U W t s : k}
variable {A B C D R S : k → k} {f g : k → k → k} {n m : Nat}
open Classical
variable {P Q : Point a b} {i j : Int} {l r : k → k → k}
variable {D₁ D₂ : Point a b → Int}

def Principal (D : Point a b → Int) : Prop :=
  ∃ f, NonzeroRatio a b f ∧ ∀ P, OrderAt P f (D P)

theorem Principal.zero : Principal (fun _ : Point a b => 0) :=
  ⟨_,.one,OrderAt.one⟩

theorem Principal.congr (d : Principal D₁) (h : ∀ P, D₁ P = D₂ P) : Principal D₂ :=
  funext h ▸ d

theorem Principal.add (l : Principal D₁) (r : Principal D₂) :
    Principal (fun P => D₁ P+D₂ P) := by
  obtain ⟨_,u,p⟩ := l
  obtain ⟨_,v,q⟩ := r
  exact ⟨_,u.mul v,fun P => (p P).mul (q P)⟩

theorem Principal.neg (d : Principal D₁) : Principal (fun P => -D₁ P) := by
  obtain ⟨_,u,p⟩ := d
  exact ⟨_,u.inv,fun P => (p P).inv u.1⟩

theorem Principal.sub (l : Principal D₁) (r : Principal D₂) :
    Principal (fun P => D₁ P-D₂ P) :=
  (l.add r.neg).congr fun _ => by omega

def based (P R : Point a b) := mark P R - mark .origin R

theorem basedOrigin (R : Point a b) : based .origin R = 0 := by unfold based; omega

theorem verticalPrincipal (h : CurveData a b) (p : y*y = poly a b x) :
    Principal (fun R => based (.aff x y p) R + based (opp (.aff x y p)) R) := by
  refine ⟨_,barRatio a b x,fun R => ?_⟩
  have d := barOrder h p R
  simp only [based]
  rw [show mark (.aff x y p) R - mark .origin R + (mark (opp (.aff x y p)) R - mark .origin R) =
        mark (.aff x y p) R + mark (opp (.aff x y p)) R - 2*mark .origin R by omega]
  exact d

theorem chordPrincipal (h : CurveData a b) (P Q : Point a b) :
    Principal (fun R => based P R + based Q R - based (plus h P Q) R) := by
  cases P with
  | origin =>
    exact Principal.zero.congr fun R => by rw [basedOrigin,plus]; omega
  | aff x y p =>
    cases Q with
    | origin => exact Principal.zero.congr fun R => by rw [basedOrigin,right]; omega
    | aff u v q =>
      by_cases nv : x = u ∧ y = -v
      · have eq : (Point.aff u v q : Point a b) = opp (.aff x y p) := by
          obtain ⟨rfl,rfl⟩ := nv
          simp [opp,AddCommGroup.neg_neg]
        rw [eq,inverse]
        exact (verticalPrincipal h p).congr fun R => by rw [basedOrigin]; omega
      obtain ⟨m,c,z,l,r,s⟩ := existsSlice h p q nv
      have qz : (m*z+c)*(m*z+c) = poly a b z := by have := s.third; grind
      have line : Principal (fun R => mark (.aff x y p) R + mark (.aff u v q) R +
          mark (.aff z (m*z+c) qz) R - 3*mark .origin R) :=
        ⟨_,slantRatio a b m c,slantOrder h s p q qz l r rfl⟩
      rw [slant h p q s l r,point_eq s.third]
      apply (line.sub (verticalPrincipal h qz)).congr
      intro R
      unfold based
      rw [opp]
      omega

theorem OrderAt.finiteZero (p : y*y = poly a b x)
    (r : OrderAt (.aff x y p) f 1) : LocalValue a b f x y 0 := by
  obtain ⟨L,R,i,j,_,n,h⟩ := r
  obtain ⟨M,m,z,w⟩ := chartParam (.aff x y p)
  have zero : M x y = 0 := z
  refine ⟨_,_,m.times i,j,n,by rw [zero,Semiring.zero_mul,Semiring.zero_mul],
    h.mono fun t v _ e => ?_⟩
  rw [Field.zpow_one,← w] at e
  exact e

theorem OrderAt.finiteRegular (p : y*y = poly a b x)
    (r : OrderAt (.aff x y p) f i) (hi : i = 0 ∨ i = 1) :
    ∃ L R, PlanePoly L ∧ PlanePoly R ∧ R x y ≠ 0 ∧
      OnCurve (poly a b) (fun t v => f t v*R t v = L t v) := by
  rcases hi with rfl|rfl
  · obtain ⟨L,R,l,m,_,z,h⟩ := r
    refine ⟨_,_,l,m,z,h.mono fun t v _ e => ?_⟩
    rw [Field.zpow_zero,Semiring.one_mul] at e
    exact e
  obtain ⟨_,_,l,m,n,_,h⟩ := r.finiteZero p
  exact ⟨_,_,l,m,n,h⟩

theorem OrderAt.simple (p : OrderAt (.origin : Point a b) f (-1)) :
    SimpleAtOrigin a b f := by
  obtain ⟨L,R,l,r,_,z,h⟩ := p
  refine ⟨_,_,l,r,z,((h.and (Generic.ordinate a b)).and (paramLive .origin)).mono
    fun x y _ e w s i j => ?_⟩
  have n := Field.inv_mul_cancel e.1.2
  have a1 : w = x*y⁻¹ := by grind
  have a2 : s = y⁻¹ := by grind
  have eq := e.1.1
  have d := Field.zpow_add e.2 (-1) 1
  rw [show (-1:Int)+1=0 by decide,Field.zpow_zero,Field.zpow_one] at d
  subst w s
  simp only [param,localChart] at d eq
  grind

theorem basedPrincipal (H : Closed k) (h : CurveData a b) (P : Point a b) :
    Principal (based P) ↔ P = .origin := by
  constructor
  · rintro ⟨f,n,d⟩
    cases P with
    | origin => rfl
    | aff x y e =>
      have reg : RegularAffine a b f := by
        intro u v p
        apply OrderAt.finiteRegular p (d _)
        simp [based,mark]
        grind
      have o := d .origin
      have z := d (.aff x y e)
      simp [based,mark] at o z
      exact (noPointZero H h e reg o.simple n.1 (z.finiteZero e)).elim
  rintro rfl
  exact Principal.zero.congr fun R => (basedOrigin R).symm

#print axioms Principal.zero
#print axioms Principal.congr
#print axioms Principal.add
#print axioms Principal.neg
#print axioms Principal.sub
#print axioms basedOrigin
#print axioms verticalPrincipal
#print axioms chordPrincipal
#print axioms OrderAt.finiteZero
#print axioms OrderAt.finiteRegular
#print axioms OrderAt.simple
#print axioms basedPrincipal
end
end ThetaWitness.OrdinaryModel.Cubic
