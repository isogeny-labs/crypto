import SevenImage

/-! The induced structure of regular functions on the ordinary image.
    No local basis for multiplication by seven on that image is used. -/
namespace ThetaSections
open Lean.Grind
variable {k X Y Z : Type} {A : Space k X} {B : Space k Y} {C : Space k Z}

theorem Regular.after {f : X → Y} {g : Y → Z} (hg : Regular B C g)
    (hf : Regular A B f) : Regular A C (fun x => g (f x)) where
  cont U h := hf.cont _ (hg.cont U h)
  pull U h t ht := hf.pull _ (hg.cont U h) _ (hg.pull U h t ht)

/-- Opens are traces. A section is locally the restriction of an ambient section. -/
def induced (A : Space k X) (i : Y → X) : Space k Y where
  opened U := ∃ V, A.opened V ∧ U = pre i V
  reg U f := ∀ y, U y → ∃ V g, A.opened V ∧ V (i y) ∧ (∀ z, V (i z) → U z) ∧
    A.reg V g ∧ ∀ z, V (i z) → f z = g (i z)
  glue := by
    intro U f _ localEq y hy
    obtain ⟨W,t,_,wy,sub,reg,eq⟩ := localEq y hy
    obtain ⟨V,g,hv,vy,inc,hg,agree⟩ := reg y wy
    exact ⟨V,g,hv,vy,fun z hz => sub z (inc z hz),hg,
      fun z hz => (eq z (inc z hz)).trans (agree z hz)⟩

theorem inclusion (A : Space k X) (i : Y → X) : Regular (induced A i) A i where
  cont U h := ⟨U,h,rfl⟩
  pull U h g hg _ hy := ⟨U,g,h,hy,fun _ t => t,hg,fun _ _ => rfl⟩

theorem into {i : Y → X} {f : Z → Y} :
    Regular C (induced A i) f ↔ Regular C A (fun z => i (f z)) := by
  constructor
  · exact fun h => (inclusion A i).after h
  intro h
  constructor
  · rintro _ ⟨V,hv,rfl⟩
    exact h.cont V hv
  rintro _ ⟨W,hw,rfl⟩ t ht
  apply C.glue (h.cont W hw)
  intro z hz
  obtain ⟨V,g,hv,vz,inc,hg,eq⟩ := ht (f z) hz
  exact ⟨_,_,h.cont V hv,vz,fun y hy => inc (f y) hy,h.pull V hv g hg,
    fun y hy => eq (f y) hy⟩

/-- The product test and group laws are imposed on the ambient variety only. -/
structure Square (A : Space k X) [IntModule X] where
  space : Space k (X × X)
  first : Regular space A Prod.fst
  second : Regular space A Prod.snd
  pair : ∀ {f g : X → X}, Regular A A f → Regular A A g →
    Regular A space (fun x => (f x,g x))
  pairSquare : ∀ {f g : X × X → X}, Regular space A f → Regular space A g →
    Regular space space (fun z => (f z,g z))
  sum : Regular space A (fun z => z.1 + z.2)
  scale : ∀ n : Int, Regular A A (fun x => n • x)

end ThetaSections

namespace ThetaWitness.SevenFactor.Image
open Lean.Grind ThetaSections
variable {k X : Type} [IntModule X] {F : X → X}
variable (r : SevenFactor F) {A : Space k X} (S : Square A)

def embed (z : Image r) : X × X := (z.a,z.b)

def space := induced S.space (embed r)

theorem first : Regular (space r S) A a :=
  S.first.after (inclusion S.space (embed r))

theorem second : Regular (space r S) A b :=
  S.second.after (inclusion S.space (embed r))

theorem chart (f : Regular A A F) : Regular A (space r S) (point r) :=
  into.mpr (S.pair (S.scale 7) (S.sum.after (S.pair (f.after f) (S.scale (p+9)))))

theorem firstOnto (x : X) : ∃ z : Image r, z.a = x := by
  obtain ⟨u,h⟩ := r.sevenths x
  exact ⟨point r u,h⟩

theorem coordinate {g : X → X} {add comm} (h : Regular A A g) :
    Regular (space r S) (space r S) (lift r g add comm) :=
  into.mpr ((S.pairSquare (h.after S.first) (h.after S.second)).after (inclusion S.space (embed r)))

theorem companion : Regular (space r S) (space r S) (generator r) := by
  apply into.mpr
  have e : (fun z : Image r => embed r (generator r z)) =
      fun z => (z.b,(3:Int) • z.b + (-100323033:Int) • z.a) := by
    funext z
    change (z.b,(3:Int) • z.b - (100323033:Int) • z.a) = _
    rw [AddCommGroup.sub_eq_add_neg,IntModule.neg_zsmul]
  rw [e]
  exact (S.pairSquare S.second (S.sum.after (S.pairSquare
    ((S.scale 3).after S.second) ((S.scale (-100323033)).after S.first)))).after
      (inclusion S.space (embed r))

theorem componentReg (h : Regular A A r.P) :
    Regular (space r S) (space r S) ((factor r).U (rational r)) := by
  rw [funext (chosen r)]
  exact (coordinate r S (add:=r.pAdd) (comm:=r.project) h).after (companion r S)

theorem axis (idem : ∀ x, r.P (r.P x) = r.P x) (z : Image r) :
    proj r z = z ↔ ∃ x, r.P x = x ∧ point r x = z := by
  constructor
  · intro hz
    obtain ⟨x,rfl⟩ := onto z
    exact ⟨r.P x,idem x,(atP r x).symm.trans hz⟩
  rintro ⟨x,hx,rfl⟩
  rw [atP,hx]

theorem opposite (idem : ∀ x, r.P (r.P x) = r.P x) (z : Image r) :
    proj r z = 0 ↔ ∃ x, r.P x = 0 ∧ point r x = z := by
  constructor
  · intro hz
    obtain ⟨x,rfl⟩ := onto z
    refine ⟨x + -r.P x,?_,?_⟩
    · rw [r.pAdd,ThetaCover.Diagram.mapNeg r.pAdd,idem]
      grind
    rw [pointAdd,ThetaCover.Diagram.mapNeg (pointAdd r),← atP,hz]
    grind
  rintro ⟨x,hx,rfl⟩
  rw [atP,hx,ThetaCover.Diagram.mapZero (pointAdd r)]


theorem returnSeven (z : Image r) : point r z.a = (7:Int) • z := by
  obtain ⟨x,rfl⟩ := onto z
  exact mapCoeff (pointAdd r) 7 x

def fiber (side : Bool) (z : Image r) : Prop :=
  z.a = 0 ∧ proj r z = if side then z else 0

def count (side : Bool) (n : Nat) : Prop :=
  ∃ label : Fin n → Image r, Function.Injective label ∧
    ∀ z, fiber r side z ↔ ∃ i, label i = z

theorem killed {z : Image r} (e : z.a = 0) : (7:Int) • z = 0 := by
  rw [← returnSeven,e,ThetaCover.Diagram.mapZero (pointAdd r)]

theorem minus {z : Image r} (e : z.a = 0) : p • z = -z := by
  have h := killed r e
  have eq : p = (234087072:Int)*7 - 1 := by decide
  rw [eq,IntModule.sub_zsmul,IntModule.mul_zsmul,h,IntModule.zsmul_zero,IntModule.one_zsmul]
  rw [AddCommGroup.sub_eq_add_neg,AddCommMonoid.zero_add]

theorem forward {z : Image r} (h : fiber r true z) : fiber r false (frob r z) := by
  obtain ⟨e,hz⟩ := h
  refine ⟨?_,?_⟩
  · change F z.a = 0
    rw [e,ThetaCover.Diagram.mapZero r.fAdd]
  change (factor r).P (frob r z) = 0
  change (factor r).P z = z at hz
  rw [(factor r).exchange,hz]
  grind

def reverse (z : Image r) := -versch r z

theorem back {z : Image r} (h : fiber r false z) : fiber r true (reverse r z) := by
  obtain ⟨e,hz⟩ := h
  refine ⟨?_,?_⟩
  · change -r.V z.a = 0
    rw [e,ThetaCover.Diagram.mapZero r.vAdd]
    grind
  change (factor r).P z = 0 at hz
  change (factor r).P (-(factor r).V z) = -(factor r).V z
  rw [ThetaCover.Diagram.mapNeg (factor r).pAdd]
  obtain ⟨w,rfl⟩ := (factor r).onto z
  rw [(factor r).vf,mapCoeff (factor r).pAdd]
  rw [(factor r).exchange] at hz
  have e' := congrArg (factor r).V hz
  rw [AddCommGroup.sub_eq_add_neg,(factor r).vAdd,ThetaCover.Diagram.mapNeg (factor r).vAdd,
    (factor r).vf,(factor r).vf,ThetaCover.Diagram.mapZero (factor r).vAdd] at e'
  grind

theorem leftInv {z : Image r} (h : z.a = 0) : reverse r (frob r z) = z := by
  change -(factor r).V (frob r z) = z
  rw [(factor r).vf,minus r h]
  grind

theorem rightInv {z : Image r} (h : z.a = 0) : frob r (reverse r z) = z := by
  change frob r (-(factor r).V z) = z
  rw [ThetaCover.Diagram.mapNeg (factor r).fAdd,(factor r).fv,minus r h]
  grind

theorem sameCount {n : Nat} (h : count r true n) : count r false n := by
  obtain ⟨b,inj,all⟩ := h
  have mem (i : Fin n) := (all _).mpr ⟨i,rfl⟩
  refine ⟨fun i => frob r (b i),?_,?_⟩
  · intro i j eq
    apply inj
    exact (leftInv r (mem i).1).symm.trans ((congrArg (reverse r) eq).trans (leftInv r (mem j).1))
  intro z
  constructor
  · intro hz
    obtain ⟨i,hi⟩ := (all _).mp (back r hz)
    exact ⟨i,(congrArg (frob r) hi).trans (rightInv r hz.1)⟩
  rintro ⟨i,rfl⟩
  exact forward r (mem i)

/-- A finite list of candidates may have repetitions or irrelevant points. -/
private theorem enumerate {Y : Type} (p : Y → Prop) (xs : List Y) :
    ∃ n, ∃ f : Fin n → Y, Function.Injective f ∧
      ∀ y, y ∈ xs ∧ p y ↔ ∃ i, f i = y := by
  induction xs with
  | nil =>
    refine ⟨0,Fin.elim0,fun i => Fin.elim0 i,?_⟩
    intro y
    constructor
    · simp
    rintro ⟨i,_⟩
    exact Fin.elim0 i
  | cons x xs ih =>
    obtain ⟨n,f,inj,mem⟩ := ih
    by_cases h : p x ∧ x ∉ xs
    · have miss (i) : f i ≠ x := fun e => h.2 ((mem x).mpr ⟨i,e⟩).1
      let b : Fin (n+1) → Y := Fin.cases x f
      refine ⟨n+1,b,?_,?_⟩
      · intro i j
        cases i using Fin.cases <;> cases j using Fin.cases
        · exact fun _ => rfl
        · exact fun e => False.elim (miss _ e.symm)
        · exact fun e => False.elim (miss _ e)
        · exact fun e => congrArg Fin.succ (inj e)
      intro y
      constructor
      · rintro ⟨hy,py⟩
        rcases List.mem_cons.mp hy with rfl | t
        · exact ⟨0,rfl⟩
        obtain ⟨i,hi⟩ := (mem y).mp ⟨t,py⟩
        exact ⟨i.succ,hi⟩
      rintro ⟨i,rfl⟩
      cases i using Fin.cases with
      | zero => exact ⟨List.mem_cons.mpr (.inl rfl),h.1⟩
      | succ i =>
        have t := (mem _).mpr ⟨i,rfl⟩
        exact ⟨List.mem_cons.mpr (.inr t.1),t.2⟩
    refine ⟨n,f,inj,fun y => ?_⟩
    rw [← mem,List.mem_cons]
    grind

theorem finiteAxis (finite : ∃ xs : List X, ∀ x, (7:Int) • x = 0 → x ∈ xs) :
    ∃ n, count r true n := by
  obtain ⟨xs,all⟩ := finite
  obtain ⟨n,f,inj,mem⟩ := enumerate (fiber r true) (xs.map (point r))
  refine ⟨n,f,inj,fun z => ?_⟩
  rw [← mem]
  refine ⟨fun h => ⟨?_,h⟩,fun h => h.2⟩
  obtain ⟨x,rfl⟩ := onto z
  exact List.mem_map.mpr ⟨x,all x h.1,rfl⟩

#print axioms ThetaSections.into
#print axioms chart
#print axioms firstOnto
#print axioms coordinate
#print axioms companion
#print axioms componentReg
#print axioms axis
#print axioms opposite
#print axioms returnSeven
#print axioms killed
#print axioms minus
#print axioms forward
#print axioms back
#print axioms leftInv
#print axioms rightInv
#print axioms sameCount
#print axioms finiteAxis
end ThetaWitness.SevenFactor.Image
