import LineDivisor

/-! An isomorphism of divisor frames determines one rational function.
    Conversely, fix its exceptional values by the unit part at each center. -/
namespace ThetaSections.Line
open Lean.Grind Atlas
open ThetaWitness.OrdinaryModel.Cubic
open ThetaWitness.OrdinaryModel (poly)
open Classical
noncomputable section
variable {k : Type} [Field k] {a b x y u v : k} {P Q : Point a b}
  {f g l r : k → k → k} {i j : Int} {U : Point a b → Prop}

def Part (P : Point a b) (f : k → k → k) (i : Int) (t : k) : Prop :=
  ∃ l r, PlanePoly l ∧ PlanePoly r ∧ valueAt P l ≠ 0 ∧ valueAt P r ≠ 0 ∧
    t * valueAt P r = valueAt P l ∧
    Generic a b (fun x y => f x y * localChart P r x y = (param P x y)^i*localChart P l x y)

theorem partExists (p : OrderAt P f i) : ∃ t, Part P f i t := by
  obtain ⟨l,r,u,v,n,m,e⟩ := p
  exact ⟨_,_,_,u,v,n,m,show valueAt P l*(valueAt P r)⁻¹*valueAt P r = _ by
    rw [Semiring.mul_assoc,Field.inv_mul_cancel m,Semiring.mul_one],e⟩

theorem partNZ (p : Part P f i x) : x ≠ 0 := by
  obtain ⟨_,_,_,_,n,_,e,_⟩ := p
  exact (nonzeroMul.mp (show x*_ ≠ 0 from fun z => n (e.symm.trans z))).1

variable (D E : DivZero a b)

theorem parts (d : NonzeroRatio a b f)
    (p : ∀ P, OrderAt P f (E.coeff P-D.coeff P)) :
    ∃ b' : Point a b → k, (∀ P, Part P f (E.coeff P-D.coeff P) (b' P)) ∧
      Generic a b (fun x y => b' (point a b x y) = f x y) := by
  let raw := fun P : Point a b => f (entry false false P) (entry false true P)
  let b' := fun P => if Part P f (E.coeff P-D.coeff P) (raw P) then raw P
    else (partExists (p P)).choose
  refine ⟨b',fun P => ?_,?_⟩
  · unfold b'; split
    · assumption
    exact (partExists (p P)).choose_spec
  obtain ⟨t,l,r,u,v,m,s⟩ := d
  refine (s.and (Generic.and (Generic.and t m) (Generic.and (supported D) (supported E)))).mono ?_
  intro x y e z
  have i := z.2.2.1
  have j := z.2.2.2
  rw [point_eq e] at i j ⊢
  have lz : l x y ≠ 0 := z.1 ▸ nzMul z.2.1.1 z.2.1.2
  have good : Part (.aff x y e) f (E.coeff (.aff x y e)-D.coeff (.aff x y e))
      (raw (.aff x y e)) := by
    rw [i,j,show (0:Int)-0 = 0 by decide]
    exact ⟨_,_,u,v,lz,z.2.1.2,z.1,s.mono fun _ _ _ h => by
      rw [Field.zpow_zero,Semiring.one_mul]; exact h⟩
  unfold b'
  rw [ite_eq_left good]
  rfl

theorem adjust {g l r t : k} (n : t ≠ 0) (i j : Int) :
    g*t^(-j)*(t^(-i))⁻¹*r = l ↔ g*r = t^(j-i)*l := by
  have a := Field.zpow_add n (j-i) (-j)
  rw [show j-i + -j = -i by omega] at a
  have nz := Field.zpow_add n (-i) i
  rw [AddCommGroup.neg_add_cancel,Field.zpow_zero] at nz
  have c := Field.mul_inv_cancel (nonzeroMul.mp (show t^(-i)*t^i ≠ 0 by
    rw [← nz]; exact Ne.symm Field.zero_ne_one)).1
  have q := Field.zpow_add n (j-i) (i-j)
  rw [show j-i+(i-j) = 0 by omega,Field.zpow_zero] at q
  constructor <;> intro h <;> grind

#print axioms partExists
#print axioms partNZ
#print axioms parts
#print axioms adjust
end
end ThetaSections.Line
