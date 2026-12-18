import LineGauge

/-! Exactly the principal changes of divisor give isomorphic bundles. -/
namespace ThetaSections.Line
open Lean.Grind Atlas
open ThetaWitness.OrdinaryModel.Cubic
open ThetaWitness.OrdinaryModel (poly)
open Classical
noncomputable section
variable {k : Type} [Field k] {a b x y u v : k} {P Q : Point a b}
  {f g l r : k → k → k} {i j : Int} {U : Point a b → Prop}

variable (H : Closed k) (h : CurveData a b) (D E : DivZero a b)

theorem changeBy (p : Principal (fun P => E.coeff P - D.coeff P)) :
    Iso (line H D) (line H E) := by
  obtain ⟨f,d,m⟩ := p
  obtain ⟨u,partsAt,g⟩ := parts D E d m
  refine ⟨u,fun P => partNZ (partsAt P),fun P => ?_⟩
  obtain ⟨l,r,i,j,n,t,v,e⟩ := partsAt P
  apply unitFrom H i j n t
  · simp only [line,weightSelf,Semiring.mul_one,Field.inv_one]
    exact v
  apply Generic.mono (Generic.and (Generic.and g e)
    (Generic.and (paramLive P) ((weightGeneric D P).and (weightGeneric E P))))
  intro x y _ w
  change u _ * weight E P _ * (weight D P _)⁻¹ * _ = _
  rw [w.1.1,w.2.2.1,w.2.2.2]
  exact (adjust w.2.1 _ _).mpr w.1.2

theorem globalRatio {u : Point a b → k} (n : ∀ P, u P ≠ 0)
    (m : ∀ P, OrderAt P (fun x y => u (point a b x y)) (E.coeff P-D.coeff P))
    (H : Closed k) :
    NonzeroRatio a b (fun x y => u (point a b x y)) := by
  obtain ⟨x,g⟩ := H.witness (Generic.and (supported D) (supported E))
  obtain ⟨y,e⟩ := H.square (poly a b x)
  obtain ⟨i,j⟩ := g y e
  have p := m (point a b x y)
  rw [i,j,show (0:Int)-0 = 0 by decide,point_eq e] at p
  obtain ⟨l,r,w,z,_,t,eq⟩ := p
  refine ⟨Generic.all fun _ _ _ => n _,_,_,w,z,planeLive H e z t,?_⟩
  exact eq.mono fun _ _ _ g => by rw [Field.zpow_zero,Semiring.one_mul] at g; exact g

include h

theorem principalOf (p : Iso (line H D) (line H E)) :
    Principal (fun P => E.coeff P-D.coeff P) := by
  obtain ⟨u,n,m⟩ := p
  have orders (P : Point a b) :
      OrderAt P (fun x y => u (point a b x y)) (E.coeff P-D.coeff P) := by
    obtain ⟨l,r,i,j,d,t,e⟩ := unitTo H h (m P)
    refine ⟨_,_,i,j,d,t,?_⟩
    refine Generic.mono (Generic.and e (Generic.and (paramLive P)
      ((weightGeneric D P).and (weightGeneric E P)))) ?_
    intro x y _ w
    apply (adjust w.2.1 _ _).mp
    rw [← w.2.2.1,← w.2.2.2]
    exact w.1
  exact ⟨_,globalRatio D E n orders H,orders⟩

theorem isoIff : Iso (line H D) (line H E) ↔ classOf D = classOf E :=
  ⟨fun e => ((classEq E D).mpr (principalOf H h D E e)).symm,
    fun e => changeBy H D E ((classEq E D).mp e.symm)⟩

omit h in
def realize (H : Closed k) : PicZero a b → Pic (curve (a:=a) (b:=b)) :=
  Quotient.lift (fun D => cls (line H D)) (by
    intro D E p
    exact same.mpr (Iso.symm (changeBy H E D p)))

theorem faithful : Function.Injective (realize H (a:=a) (b:=b)) := by
  intro x y
  induction x using Quotient.ind with
  | _ D =>
    induction y using Quotient.ind with
    | _ E => exact fun t => (isoIff H h D E).mp (same.mp t)

#print axioms changeBy
#print axioms globalRatio
#print axioms principalOf
#print axioms isoIff
#print axioms faithful
end
end ThetaSections.Line
