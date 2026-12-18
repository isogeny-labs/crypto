import PicardPole

/-! Local equations on a smooth short cubic. Orders are witnessed by a
    parameter power times a quotient of two polynomial units on the
    indicated chart. All function equalities hold on a cofinite open. -/
namespace ThetaWitness.OrdinaryModel.Cubic
open Lean.Grind
noncomputable section
variable {k : Type} [Field k] {a b x y u v X Z U W t s : k}
variable {A B C D R S : k → k} {f g : k → k → k} {n m : Nat}
open Classical
variable {P Q : Point a b} {i j : Int} {l r : k → k → k}

def Generic (a b : k) (r : k → k → Prop) := OnCurve (poly a b) r

theorem Generic.all {p : k → k → Prop}
    (h : ∀ x y, y*y = poly a b x → p x y) : Generic a b p := Almost.all h

theorem Generic.and {p q : k → k → Prop} (h : Generic a b p) (g : Generic a b q) :
    Generic a b (fun x y => p x y ∧ q x y) :=
  Almost.mono (Almost.and h g) fun _ i y e => ⟨i.1 y e,i.2 y e⟩

theorem Generic.mono {p q : k → k → Prop} (h : Generic a b p)
    (g : ∀ x y, y*y = poly a b x → p x y → q x y) : Generic a b q :=
  Almost.mono h fun x i y e => g x y e (i y e)

theorem Generic.away (a b u : k) : Generic a b (fun x _ => x ≠ u) :=
  Almost.mono (Almost.away u) fun _ i _ _ => i

theorem Generic.ordinate (a b : k) : Generic a b (fun _ y => y ≠ 0) :=
  Almost.mono ((cubicTop a b).nonzero (Ne.symm Field.zero_ne_one)) fun _ _ _ _ => by grind

def Live (a b : k) (f : k → k → k) := Generic a b (fun x y => f x y ≠ 0)

def NonzeroRatio (a b : k) (f : k → k → k) : Prop :=
  Live a b f ∧ ∃ L R, PlanePoly L ∧ PlanePoly R ∧ Live a b R ∧
    Generic a b (fun x y => f x y*R x y = L x y)

theorem NonzeroRatio.poly (p : PlanePoly f) (n : Live a b f) : NonzeroRatio a b f :=
  ⟨n,_,_,p,.const 1,Generic.all fun _ _ _ => Ne.symm Field.zero_ne_one,
    .all fun _ _ _ => Semiring.mul_one _⟩

theorem NonzeroRatio.one : NonzeroRatio a b (fun _ _ => 1) :=
  .poly (.const _) (Generic.all fun _ _ _ => Ne.symm Field.zero_ne_one)

theorem NonzeroRatio.mul (p : NonzeroRatio a b f) (q : NonzeroRatio a b g) :
    NonzeroRatio a b (fun x y => f x y*g x y) := by
  obtain ⟨l,_,_,u,v,s,t⟩ := p
  obtain ⟨m,_,_,w,z,i,j⟩ := q
  exact ⟨Generic.mono (Generic.and l m) fun _ _ _ e => nzMul e.1 e.2,
    _,_,u.times w,v.times z,Generic.mono (Generic.and s i) fun _ _ _ e => nzMul e.1 e.2,
    (t.and j).mono fun _ _ _ _ => by grind⟩

theorem NonzeroRatio.inv (p : NonzeroRatio a b f) :
    NonzeroRatio a b (fun x y => (f x y)⁻¹) := by
  obtain ⟨l,_,_,u,v,s,t⟩ := p
  refine ⟨Generic.mono l fun _ _ _ e => fun z => e (Field.inv_eq_zero_iff.mp z),
    _,_,v,u,Generic.mono (Generic.and (Generic.and l s) t) fun x y _ e => ?_,
    (Generic.and l t).mono fun x y _ e => ?_⟩
  · exact fun bad => nzMul e.1.1 e.1.2 (e.2.trans bad)
  · have := Field.inv_mul_cancel e.1
    grind

def localChart (P : Point a b) (L : k → k → k) : k → k → k :=
  match P with
  | .origin => fun x y => L (x*y⁻¹) y⁻¹
  | .aff .. => L

def valueAt (P : Point a b) (L : k → k → k) : k :=
  match P with
  | .origin => L 0 0
  | .aff u v _ => L u v

def param (P : Point a b) : k → k → k :=
  match P with
  | .origin => fun x y => x*y⁻¹
  | .aff u v _ => if v = 0 then fun _ y => y else fun x _ => x-u

theorem paramLive (P : Point a b) : Live a b (param P) := by
  cases P with
  | origin =>
    exact ((Generic.away a b 0).and (Generic.ordinate a b)).mono fun _ _ _ e =>
      nzMul e.1 fun z => e.2 (Field.inv_eq_zero_iff.mp z)
  | aff x y e =>
    simp only [param]
    split
    · exact Generic.ordinate a b
    exact (Generic.away a b x).mono fun _ _ _ _ => by grind

def OrderAt (P : Point a b) (f : k → k → k) (i : Int) : Prop :=
  ∃ L R, PlanePoly L ∧ PlanePoly R ∧ valueAt P L ≠ 0 ∧ valueAt P R ≠ 0 ∧
    Generic a b (fun x y => f x y*localChart P R x y = (param P x y)^i*localChart P L x y)

theorem valueMul (P : Point a b) (l r : k → k → k) :
    valueAt P (fun x y => l x y*r x y) = valueAt P l*valueAt P r := by cases P <;> rfl

theorem chartMul (P : Point a b) (l r : k → k → k) (x y : k) :
    localChart P (fun x y => l x y*r x y) x y =
      localChart P l x y*localChart P r x y := by cases P <;> rfl

theorem OrderAt.one (P : Point a b) : OrderAt P (fun _ _ => 1) 0 := by
  have nz : valueAt P (fun _ _ => (1:k)) ≠ 0 := by
    cases P <;> exact Ne.symm Field.zero_ne_one
  exact ⟨_,_,.const 1,.const 1,nz,nz,.all fun _ _ _ => by rw [Field.zpow_zero]⟩

theorem OrderAt.congr (p : OrderAt P f i)
    (h : Generic a b (fun x y => f x y = g x y)) : OrderAt P g i := by
  obtain ⟨_,_,l,r,u,v,e⟩ := p
  exact ⟨_,_,l,r,u,v,(e.and h).mono fun _ _ _ _ => by grind⟩

theorem OrderAt.mul (p : OrderAt P f i) (q : OrderAt P g j) :
    OrderAt P (fun x y => f x y*g x y) (i+j) := by
  obtain ⟨_,_,l,r,u,v,e⟩ := p
  obtain ⟨_,_,w,z,s,t,h⟩ := q
  refine ⟨_,_,l.times w,r.times z,by rw [valueMul]; exact nzMul u s,
    by rw [valueMul]; exact nzMul v t,((e.and h).and (paramLive P)).mono fun x y _ m => ?_⟩
  rw [Field.zpow_add m.2,chartMul,chartMul]
  grind

theorem OrderAt.inv (p : OrderAt P f i) (nz : Live a b f) :
    OrderAt P (fun x y => (f x y)⁻¹) (-i) := by
  obtain ⟨_,_,l,r,u,v,e⟩ := p
  refine ⟨_,_,r,l,v,u,((e.and nz).and (paramLive P)).mono fun x y _ m => ?_⟩
  have c := Field.inv_mul_cancel m.1.2
  have d := Field.zpow_add m.2 (-i) i
  rw [AddCommGroup.neg_add_cancel,Field.zpow_zero] at d
  grind

#print axioms Generic.all
#print axioms Generic.and
#print axioms Generic.mono
#print axioms Generic.away
#print axioms Generic.ordinate
#print axioms NonzeroRatio.poly
#print axioms NonzeroRatio.one
#print axioms NonzeroRatio.mul
#print axioms NonzeroRatio.inv
#print axioms paramLive
#print axioms valueMul
#print axioms chartMul
#print axioms OrderAt.one
#print axioms OrderAt.congr
#print axioms OrderAt.mul
#print axioms OrderAt.inv
end
end ThetaWitness.OrdinaryModel.Cubic
