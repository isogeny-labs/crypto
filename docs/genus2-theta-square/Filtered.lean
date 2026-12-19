import Ground
import ModulePic
noncomputable section
open AlgebraicGeometry TopologicalSpace CategoryTheory Opposite Polynomial FractionalIdeal
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K)

theorem scalar_embed (a : K) (P Q : K[X]) :
    inc c ⟨a • P,a • Q⟩ = ground c a * inc c ⟨P,Q⟩ := by
  change _ = inc c (i c (C a)) * _
  rw [← map_mul]
  apply congrArg (inc c)
  ext <;> simp [i,smul_eq_C_mul]

variable [CharZero K]

/-- Choose the unit so its first projection is definitionally the ideal
product used in the filtered-space construction. -/
def rawPair (p q : Points c) : (FI c)ˣ := by
  have e : (↑(I c p * I c q) : FI c) = (U c p * U c q).val := by
    rw [coeIdeal_mul,Units.val_mul,val_U,val_U]
  exact ⟨↑(I c p * I c q),↑(U c p * U c q)⁻¹,
    by rw [e,Units.mul_inv],by rw [e,Units.inv_mul]⟩

theorem rawPair_eq (p q : Points c) : rawPair c p q = U c p * U c q := by
  apply Units.ext
  change (↑(I c p * I c q) : FI c) = (U c p * U c q).val
  rw [coeIdeal_mul,Units.val_mul,val_U,val_U]

def filtered (p q : Points c) (d : ℤ) : Patch c :=
  (Additive.ofMul (rawPair c p q),d + weight c p q)

def filteredEquiv (p q : Points c) (red : Reduced c p q) (d : ℤ) :
    (sections c p q red d) ≃ₗ[K] (Hzero c (lineModule c (filtered c p q d)) : Type) where
  toEquiv := chartComparison c p q red d
  map_add' a b := by
    apply Subtype.ext
    funext t
    exact map_add (inc c) (⟨a.val.1,a.val.2⟩ : R c) ⟨b.val.1,b.val.2⟩
  map_smul' a s := by
    apply Subtype.ext
    funext t
    exact scalar_embed c a s.val.1 s.val.2

variable [IsAlgClosed K]

theorem filtered_class (p q : Points c) (d : ℤ) :
    classify c (filtered c p q d) = (-(abel c p + abel c q),d) := by
  unfold filtered
  rw [rawPair_eq]
  apply Prod.ext
  · change Additive.ofMul (ClassGroup.mk (FF c) (U c p * U c q)) = -(abel c p + abel c q)
    rw [map_mul,abel_U,abel_U,← neg_add,neg_neg]
    rfl
  · change d + weight c p q - finiteDegree c (U c p * U c q) = d
    unfold weight u
    rw [degree_mul,pointDegree,pointDegree,natDegree_mul (base_ne c p) (base_ne c q)]
    omega

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.filteredEquiv
