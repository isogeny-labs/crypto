import Bilinear

noncomputable section
open TopologicalSpace CategoryTheory Opposite
namespace ThetaSquare.ModuleData
variable {X : TopCat.{0}} {O : TopCat.Presheaf RingCat X}
variable {M N L P : ModuleData O}

def SheafCondition (P : ModuleData O) :=
  TopCat.Presheaf.IsSheaf (X := X) (P.toPresheaf.presheaf ⋙ forget Ab)

def sheaf (P : ModuleData O) (h : P.SheafCondition) : TopCat.Sheaf (Type) X :=
  ⟨_,h⟩

namespace Pairing
variable {b : Pairing M N L} (D : b.Cover) (g : Pairing M N P) (H : P.SheafCondition)

abbrev Cover.patches (U : Opens X) (i : X) := U ⊓ D.chart i

theorem Cover.covers (U : Opens X) : U ≤ iSup (D.patches U) := by
  intro p hp
  exact (le_iSup (D.patches U) p : D.patches U p ≤ _) (show p ∈ D.patches U p from ⟨hp,D.center p⟩)

theorem Cover.ext (U : Opens X) (s t : P.obj U)
    (h : ∀ p, P.res (show D.patches U p ≤ U from inf_le_left) s = P.res inf_le_left t)
    (H : P.SheafCondition) : s = t :=
  (P.sheaf H).eq_of_locally_eq' (D.patches U) U (fun _ => homOfLE inf_le_left)
    (D.covers U) s t h

def partialLift (U : Opens X) (t : L.obj U) (p : X) : P.obj (D.patches U p) :=
  small g (D.basis p (D.patches U p) inf_le_right) (L.res inf_le_left t)

theorem partial_res {U V : Opens X} (t : L.obj U) (p : X)
    (i : V ≤ D.patches U p) :
    P.res i (partialLift D g U t p) =
      small g (D.basis p V (i.trans inf_le_right)) (L.res (i.trans inf_le_left) t) := by
  unfold partialLift
  rw [small_natural g _ (D.basis p V (i.trans inf_le_right)),← L.comp]

include H in
theorem lift_exists (U : Opens X) (t : L.obj U) :
    ∃ s : P.obj U, ∀ p, P.res (show D.patches U p ≤ U from inf_le_left) s =
      partialLift D g U t p := by
  apply ExistsUnique.exists
  refine (P.sheaf H).existsUnique_gluing' (D.patches U) U (fun _ => homOfLE inf_le_left)
    (D.covers U) (partialLift D g U t) ?_
  intro p q
  let V := D.patches U p ⊓ D.patches U q
  exact (partial_res D g t p (show V ≤ _ from inf_le_left)).trans
    (partial_res D g t q (show V ≤ _ from inf_le_right)).symm

def lift (U : Opens X) (t : L.obj U) : P.obj U :=
  (lift_exists D g H U t).choose

theorem lift_res (U : Opens X) (t : L.obj U) (p : X) :
    P.res (show D.patches U p ≤ U from inf_le_left) (lift D g H U t) =
      partialLift D g U t p := (lift_exists D g H U t).choose_spec p

theorem restrict_lift {U V : Opens X} (i : V ≤ U) (t : L.obj U) :
    lift D g H V (L.res i t) = P.res i (lift D g H U t) := by
  refine D.ext V _ _ (fun p => ?_) H
  let j : D.patches V p ≤ D.patches U p := inf_le_inf i le_rfl
  rw [lift_res,← P.comp,P.comp (show D.patches U p ≤ U from inf_le_left) j,
    lift_res,partial_res]
  unfold partialLift
  rw [← L.comp]

theorem lift_add (U : Opens X) (s t : L.obj U) :
    lift D g H U (s+t) = lift D g H U s + lift D g H U t := by
  refine D.ext U _ _ (fun p => ?_) H
  rw [P.add,lift_res,lift_res,lift_res]
  unfold partialLift
  rw [L.add,small_add]

theorem lift_smul (U : Opens X) (r : O.obj (op U)) (s : L.obj U) :
    lift D g H U (r • s) = r • lift D g H U s := by
  refine D.ext U _ _ (fun p => ?_) H
  rw [P.smul,lift_res,lift_res]
  unfold partialLift
  rw [L.smul,small_smul]

theorem lift_pair (U : Opens X) (s : M.obj U) (t : N.obj U) :
    lift D g H U (b.app U s t) = g.app U s t := by
  refine D.ext U _ _ (fun p => ?_) H
  rw [lift_res,g.natural]
  unfold partialLift
  rw [b.natural,small_app]

end Pairing
end ThetaSquare.ModuleData
