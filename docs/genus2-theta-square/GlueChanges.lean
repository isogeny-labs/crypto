import ChartChanges

/-! Local compatible isomorphisms give a global isomorphism on the scheme. -/
noncomputable section
open TopologicalSpace CategoryTheory Opposite AlgebraicGeometry
namespace ThetaSquare.ModuleData
variable {X : TopCat} {O : TopCat.Presheaf RingCat X}
variable {M N : ModuleData O}

namespace ChartChanges
variable (D : ChartChanges M N) (G : M.SheafCondition) (H : N.SheafCondition)

def glue (U : Opens X) (s : M.obj U) : N.obj U := (D.exists_glue H U s).choose

theorem glue_res (U : Opens X) (s : M.obj U) (p : X) :
    N.res (show D.patches U p ≤ U from inf_le_left) (D.glue H U s) = D.piece U s p :=
  (D.exists_glue H U s).choose_spec p

theorem glue_small {U V : Opens X} (s : M.obj U) (p : X) (i : V ≤ U) (j : V ≤ D.chart p) :
    N.res i (D.glue H U s) = (D.localMap p).app V j (M.res i s) := by
  have w := congrArg (N.res (le_inf i j)) (D.glue_res H U s p)
  exact (N.comp inf_le_left (le_inf i j) _).trans (w.trans (D.piece_res s p (le_inf i j)))

theorem glue_natural {U V : Opens X} (i : V ≤ U) (s : M.obj U) :
    D.glue H V (M.res i s) = N.res i (D.glue H U s) := by
  refine D.ext V _ _ (fun p => ?_) H
  rw [glue_res,piece,← M.comp,← N.comp,D.glue_small H s p _ inf_le_right]

theorem glue_inverse (U : Opens X) (s : M.obj U) :
    D.inverse.glue G U (D.glue H U s) = s := by
  refine D.inverse.ext U _ _ (fun p => ?_) G
  rw [glue_res]
  change ((D.localMap p).app (D.patches U p) inf_le_right).symm
    (N.res inf_le_left (D.glue H U s)) = _
  rw [glue_res]
  exact Equiv.symm_apply_apply _ _

def change : Change M N where
  app U := ⟨D.glue H U,D.inverse.glue G U,D.glue_inverse G H U,D.inverse.glue_inverse H G U⟩
  add U s t := by
    refine D.ext U _ _ (fun p => ?_) H
    change N.res _ (D.glue H U (s+t)) = N.res _ (D.glue H U s + D.glue H U t)
    rw [N.add,glue_res,glue_res,glue_res,piece,piece,piece,M.add,LocalChange.add]
  smul U r s := by
    refine D.ext U _ _ (fun p => ?_) H
    change N.res _ (D.glue H U (r • s)) = N.res _ (r • D.glue H U s)
    rw [N.smul,glue_res,glue_res,piece,piece,M.smul,LocalChange.smul]
  natural := D.glue_natural H

def moduleIso {Y : Scheme.{0}} (A B : Y.Modules)
    (d : ChartChanges (ofPresheaf A.val) (ofPresheaf B.val)) : A ≅ B :=
  Scheme.Modules.fullyFaithfulToPresheafOfModules.preimageIso
    (d.change (ust A).property (ust B).property).iso

end ChartChanges
end ThetaSquare.ModuleData
#print axioms ThetaSquare.ModuleData.ChartChanges.moduleIso
