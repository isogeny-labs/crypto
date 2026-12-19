import LocalChange
import TensorGluing

/-! Inverting and gluing mutually compatible local module isomorphisms. -/
noncomputable section
open TopologicalSpace CategoryTheory Opposite
namespace ThetaSquare.ModuleData
variable {X : TopCat} {O : TopCat.Presheaf RingCat X}
variable {M N : ModuleData O} {W : Opens X}

def LocalChange.inverse (e : LocalChange M N W) : LocalChange N M W where
  app U h := (e.app U h).symm
  add U i a b := by
    apply (e.app U i).injective
    rw [Equiv.apply_symm_apply,e.add,Equiv.apply_symm_apply,Equiv.apply_symm_apply]
  smul U i r a := by
    apply (e.app U i).injective
    rw [Equiv.apply_symm_apply,e.smul,Equiv.apply_symm_apply]
  natural j h s := by
    apply (e.app _ (j.trans h)).injective
    rw [Equiv.apply_symm_apply,e.natural j h,Equiv.apply_symm_apply]

structure ChartChanges (M N : ModuleData O) where
  chart : X → Opens X
  center : ∀ p, p ∈ chart p
  localMap : ∀ p, LocalChange M N (chart p)
  agree : ∀ p q V (i : V ≤ chart p) (j : V ≤ chart q) (s : M.obj V),
    (localMap p).app V i s = (localMap q).app V j s

namespace ChartChanges
variable (D : ChartChanges M N)

def inverse : ChartChanges N M where
  chart := D.chart
  center := D.center
  localMap p := (D.localMap p).inverse
  agree p q V i j s := by
    apply ((D.localMap p).app V i).injective
    exact (Equiv.apply_symm_apply _ _).trans
      ((Equiv.apply_symm_apply ((D.localMap q).app V j) s).symm.trans
        (D.agree q p V j i _))

abbrev patches (U : Opens X) (p : X) := U ⊓ D.chart p

theorem covers (U : Opens X) : U ≤ iSup (D.patches U) := by
  intro p hp
  exact (le_iSup (D.patches U) p : D.patches U p ≤ _) (show p ∈ D.patches U p from ⟨hp,D.center p⟩)

theorem ext (U : Opens X) (s t : N.obj U)
    (h : ∀ p, N.res (show D.patches U p ≤ U from inf_le_left) s = N.res inf_le_left t)
    (H : N.SheafCondition) : s = t :=
  (N.sheaf H).eq_of_locally_eq' (D.patches U) U (fun _ => homOfLE inf_le_left)
    (D.covers U) s t h

def piece (U : Opens X) (s : M.obj U) (p : X) : N.obj (D.patches U p) :=
  (D.localMap p).app _ inf_le_right (M.res inf_le_left s)

theorem piece_res {U V : Opens X} (s : M.obj U) (p : X) (j : V ≤ D.patches U p) :
    N.res j (D.piece U s p) =
      (D.localMap p).app V (j.trans inf_le_right) (M.res (j.trans inf_le_left) s) := by
  rw [piece,← LocalChange.natural,← M.comp]

theorem exists_glue (H : N.SheafCondition) (U : Opens X) (s : M.obj U) :
    ∃ t : N.obj U, ∀ p, N.res (show D.patches U p ≤ U from inf_le_left) t = D.piece U s p := by
  apply ExistsUnique.exists
  refine (N.sheaf H).existsUnique_gluing' (D.patches U) U (fun _ => homOfLE inf_le_left)
    (D.covers U) (D.piece U s) ?_
  intro p q
  let V := D.patches U p ⊓ D.patches U q
  exact (D.piece_res s p (show V ≤ _ from inf_le_left)).trans
    ((D.agree p q V _ (inf_le_right.trans inf_le_right) _).trans
      (D.piece_res s q (show V ≤ _ from inf_le_right)).symm)

end ChartChanges
end ThetaSquare.ModuleData
