import FrameGrid

/-! A separating regular function on the affine product for any fiber
    with both coordinates distinct from their negatives. -/
namespace ThetaWitness.OrdinaryModel.Example.Geometric
open Lean.Grind Realized Cubic ThetaSections
noncomputable section
attribute [local instance] Realized.pointGroup
variable {k : Type} [Field k] [IsCharP k FrobField.primeSize] (h : FieldData k) (H : Closed k)

omit [IsCharP k FrobField.primeSize] in
theorem affineLift {p x : Points h} (ne : p ≠ -p) (e : (7:Int) • x = p) :
    onPatch false x := by
  cases x with
  | origin =>
    change (7:Int) • (0 : Points h) = p at e
    rw [IntModule.zsmul_zero] at e
    exact (ne (by grind)).elim
  | aff _ _ _ => exact True.intro

omit [IsCharP k FrobField.primeSize] in
theorem separateLift {p x y : Points h} (ne : p ≠ -p)
    (e : (7:Int) • x = p) (g : (7:Int) • y = p)
    (eq : entry false false x = entry false false y) : x = y := by
  have l := affineLift h ne e
  have r := affineLift h ne g
  cases x with
  | origin => exact False.elim l
  | aff x v a =>
    cases y with
    | origin => exact False.elim r
    | aff y w b =>
      change x = y at eq
      subst y
      rcases signs a b with rfl|d
      · rfl
      have opp : (Point.aff x v a : Points h) = -(Point.aff x w b : Points h) := by
        change _ = Cubic.opp _
        subst v; rfl
      rw [opp,IntModule.zsmul_neg,g] at e
      exact (ne e.symm).elim

def affinePair := (patches h (false,false)).dom

def separator (c : k) (z : Axes (Points h)) :=
  entry false false z.x + c*entry false false (across h z.y)

omit [IsCharP k FrobField.primeSize] in
theorem sepRegular (c : k) : (productSpace h).reg (affinePair h) (separator h c) := by
  intro z hz
  let i := (false,false)
  have u := (Atlas.Poly.var (c:=patches h i) (false,false)).frac (z:=z) hz
  have v := (Atlas.Poly.var (c:=patches h i) (true,false)).frac (z:=z) hz
  exact Atlas.asSection (C:=patches h) (i:=i) (Atlas.neighborhood hz)
    (u.add (((Atlas.Poly.const c).frac hz).mul v))

theorem pairAffine {p z : Axes (Points h)} (x : p.x ≠ -p.x) (y : p.y ≠ -p.y)
    (e : (7:Int) • z = p) : affinePair h z :=
  ⟨affineLift h x (congrArg Axes.x e),
   (patchPower rfl rfl false z.y).mpr (affineLift h y (congrArg Axes.y e))⟩

include H in
theorem sepFiber (p : Axes (Points h)) (x : p.x ≠ -p.x) (y : p.y ≠ -p.y) :
    ∃ c, ∀ z w : Axes (Points h), (7:Int) • z = p → (7:Int) • w = p →
      separator h c z = separator h c w → z = w := by
  obtain ⟨f,inj,e,onto⟩ := grid h H p
  let u := fun i => entry false false (f i).x
  let v := fun i => entry false false (across h (f i).y)
  have pair : ∀ i j, u i = u j → v i = v j → i = j := by
    intro i j l r
    apply inj
    refine Axes.ext (separateLift h x (congrArg Axes.x (e i)) (congrArg Axes.x (e j)) l)
      (separateLift h y (congrArg Axes.y (e i)) (congrArg Axes.y (e j)) ?_)
    have power (i) : v i = (entry false false (f i).y)^FrobField.primeSize :=
      entryPower rfl rfl _ _ _ (affineLift h y (congrArg Axes.y (e i)))
    rw [power,power] at r
    exact injP r
  obtain ⟨c,d⟩ := sepLinear H u v pair
  refine ⟨c,fun z w l r t => ?_⟩
  obtain ⟨i,rfl⟩ := onto z l
  obtain ⟨j,rfl⟩ := onto w r
  exact congrArg f (d t)

#print axioms affineLift
#print axioms separateLift
#print axioms sepRegular
#print axioms pairAffine
#print axioms sepFiber
end
end ThetaWitness.OrdinaryModel.Example.Geometric
