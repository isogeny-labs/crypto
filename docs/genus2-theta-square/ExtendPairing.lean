import BasisCriterion

/-! Extend a pairing from U into a module whose sections are recovered on U. -/
noncomputable section
open AlgebraicGeometry CategoryTheory TopologicalSpace Opposite
namespace ThetaSquare
namespace Sections
variable {X Y : Scheme.{0}} {M N P Q : X.Modules} {U V W : X.Opens}

variable (h : FromOpen P U) (a : On M (trivial X) U) (d : On N P U)

def scalarAt (V : X.Opens) (i : V ≤ U) (s : Sec M V) : Ring V :=
  a.app V i s

theorem scalar_add (i : V ≤ U) (s t : Sec M V) :
    scalarAt a V i (s+t) = scalarAt a V i s + scalarAt a V i t :=
  map_add (a.app V i) s t

theorem scalar_mul (i : V ≤ U) (r : Ring V) (s : Sec M V) :
    scalarAt a V i (r • s) = r * scalarAt a V i s :=
  map_smul (a.app V i) r s

theorem scalar_res (i : V ≤ U) (j : W ≤ V) (s : Sec M V) :
    remap j (scalarAt a V i s) = scalarAt a W (j.trans i) (res M j s) :=
  a.natural i j s

def FromOpen.product (V : X.Opens) (s : Sec M V) (t : Sec N V) : Sec P V :=
  ((h V).surjective (scalarAt a _ inf_le_right (res M inf_le_left s) •
    d.app _ inf_le_right (res N inf_le_left t))).choose

theorem FromOpen.product_res (V : X.Opens) (s : Sec M V) (t : Sec N V) :
    res P (show V ⊓ U ≤ V from inf_le_left) (h.product a d V s t) =
      scalarAt a _ inf_le_right (res M inf_le_left s) •
      d.app _ inf_le_right (res N inf_le_left t) :=
  ((h V).surjective _).choose_spec

theorem FromOpen.product_small (i : W ≤ V) (j : W ≤ U) (s : Sec M V) (t : Sec N V) :
    res P i (h.product a d V s t) =
      scalarAt a W j (res M i s) • d.app W j (res N i t) := by
  have w := congrArg (res P (le_inf i j)) (h.product_res a d V s t)
  rw [res_res,res_smul,scalar_res,d.natural,res_res,res_res] at w
  exact w

theorem FromOpen.product_natural (i : W ≤ V) (s : Sec M V) (t : Sec N V) :
    res P i (h.product a d V s t) = h.product a d W (res M i s) (res N i t) := by
  apply (h W).injective
  rw [res_res,h.product_small a d _ inf_le_right,h.product_res,res_res,res_res]

theorem section_comm (x y : Ring U) : x * y = y * x :=
  mul_comm (show Γ(X, U) from x) y

def FromOpen.pair : Bilinear M N P where
  app := h.product a d
  addLeft V s t u := by
    apply (h V).injective
    change res _ _ (h.product a d V (s+t) u) =
      res P _ (h.product a d V s u + h.product a d V t u)
    erw [res_add,h.product_res,h.product_res,h.product_res,res_add,scalar_add,add_smul]
  addRight V s t u := by
    apply (h V).injective
    change res _ _ (h.product a d V s (t+u)) =
      res P _ (h.product a d V s t + h.product a d V s u)
    erw [res_add,h.product_res,h.product_res,h.product_res,res_add,map_add,smul_add]
  smulLeft V r s t := by
    apply (h V).injective
    change res _ _ (h.product a d V (r • s) t) = res P _ (r • h.product a d V s t)
    erw [res_smul,h.product_res,h.product_res,res_smul,scalar_mul,mul_smul]
  smulRight V r s t := by
    apply (h V).injective
    change res _ _ (h.product a d V s (r • t)) = res P _ (r • h.product a d V s t)
    erw [res_smul,h.product_res,h.product_res,res_smul,map_smul,← mul_smul,← mul_smul,section_comm]
  natural i s t := h.product_natural a d i s t

theorem FromOpen.pair_here (s : Sec M U) (t : Sec N U) :
    (h.pair a d).app U s t = scalarAt a U le_rfl s • d.app U le_rfl t := by
  have w := h.product_small a d le_rfl le_rfl s t
  rw [res_id,res_id,res_id] at w
  exact w

end Sections
end ThetaSquare
