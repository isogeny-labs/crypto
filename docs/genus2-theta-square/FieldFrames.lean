import GlueChanges
import ModuleConstruction

/-! Rational changes of frame on a space with a common generic point. -/
noncomputable section
open TopologicalSpace CategoryTheory Opposite AlgebraicGeometry
namespace ThetaSquare.Functions
variable {X : TopCat} {F : Type} [Field F] (L : X → Subring F)

abbrev ringData := presheaf (X := X) L ⋙ forget₂ CommRingCat RingCat
abbrev unitData := ModuleData.ofPresheaf (PresheafOfModules.unit (ringData L))

structure FieldFrames (M : ModuleData (ringData L)) where
  chart : X → Opens X
  center : ∀ i, i ∈ chart i
  maps : ∀ i, ModuleData.LocalChange M (unitData L) (chart i)

namespace FieldFrames
variable {L} {M : ModuleData (ringData L)} (T : FieldFrames L M)
variable (η : Generic X)

def readFrame (i : X) (U : Opens X) (a : U ≤ T.chart i) :
    M.obj U ≃ ringOn L U := (T.maps i).app U a

def basic (i : X) (U : Opens X) (a : U ≤ T.chart i) : M.obj U :=
  (T.readFrame i U a).symm 1

def entry (i j : X) : ringOn L (T.chart i ⊓ T.chart j) :=
  T.readFrame j _ inf_le_right (T.basic i _ inf_le_left)

theorem common (i : X) : η.pt ∈ T.chart i := η.common _ ⟨i,T.center i⟩

def factor (i j : X) : F := (T.entry i j).val ⟨η.pt,T.common η i,T.common η j⟩

theorem coord_res (i : X) {V U : Opens X} (a : U ≤ T.chart i)
    (k : V ≤ U) (s : M.obj U) (p : V) :
    (T.readFrame i V (k.trans a) (M.res k s)).val p =
      (T.readFrame i U a s).val ⟨_,k p.property⟩ :=
  congrArg (fun f : ringOn L V => f.val p) ((T.maps i).natural k a s)

theorem coord_mul (i : X) {U : Opens X} (a : U ≤ T.chart i)
    (r : (ringData L).obj (op U)) (s : M.obj U) (p : U) :
    (T.readFrame i U a (r • s)).val p =
      (show ringOn L U from r).val p * (T.readFrame i U a s).val p :=
  congrArg (fun f : ringOn L U => f.val p) ((T.maps i).smul U a r s)

theorem change (i j : X) (U : Opens X) (a : U ≤ T.chart i) (b : U ≤ T.chart j)
    (s : M.obj U) (p : U) :
    (T.readFrame i U a s).val p * T.factor η i j = (T.readFrame j U b s).val p := by
  let V := T.chart i ⊓ T.chart j
  let k : U ≤ V := le_inf a b
  let t := T.basic i V inf_le_left
  let r : (ringData L).obj (op U) := T.readFrame i U a s
  have h : r • M.res k t = s := by
    apply (T.readFrame i U a).injective
    apply Subtype.ext
    funext q
    rw [T.coord_mul,T.coord_res i inf_le_left k t]
    have w : T.readFrame i V inf_le_left t = 1 := Equiv.apply_symm_apply _ _
    rw [w]
    exact mul_one _
  have w := T.coord_mul j b r (M.res k t) p
  rw [h,T.coord_res j inf_le_right k t] at w
  refine Eq.trans ?_ w.symm
  exact congrArg ((T.readFrame i U a s).val p * ·) ((T.entry i j).property.1 _ _)

end FieldFrames
end ThetaSquare.Functions
