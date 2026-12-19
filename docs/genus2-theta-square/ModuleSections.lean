import RecoverFrames

noncomputable section
open CategoryTheory Opposite AlgebraicGeometry TopologicalSpace
namespace ThetaSquare
namespace ModuleData
variable {X : TopCat} {O : TopCat.Presheaf RingCat X}

def ofPresheaf (M : PresheafOfModules O) : ModuleData O where
  obj U := M.obj (op U)
  res i s := M.map (homOfLE i).op s
  add i := map_add (M.map (homOfLE i).op).hom
  smul i := M.map_smul (homOfLE i).op
  identity U s := by
    change M.map (𝟙 (op U)) s = s
    rw [PresheafOfModules.map_id]
    rfl
  comp i j s := M.map_comp_apply (homOfLE i).op (homOfLE j).op s

theorem recover (M : PresheafOfModules O) : (ofPresheaf M).toPresheaf = M := rfl

end ModuleData

variable {X : Scheme.{0}} (M : X.Modules)

def ust (M : X.Modules) : TopCat.Sheaf (Type) X :=
  ⟨M.val.presheaf ⋙ forget Ab,(TopCat.Presheaf.isSheaf_iff_isSheaf_comp _ _).mp M.isSheaf⟩

structure Frames where
  chart : X → X.Opens
  center : ∀ i, i ∈ chart i
  frame : ∀ i, LocalIso M (trivial X) (chart i)

def frames (h : RankOne M) : Frames M where
  chart p := ((rankOne_iff M).mp h p).choose
  center p := ((rankOne_iff M).mp h p).choose_spec.1
  frame p := ((rankOne_iff M).mp h p).choose_spec.2.some

end ThetaSquare
