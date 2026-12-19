import CartierIdentity

/-! Cartier classes of the point atlas. We store local equations of D.
The fractional module for O(D) has generators given by their inverses. -/
noncomputable section
open Filter Topology ThetaSquare.Affine
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K) [CharZero K] [IsAlgClosed K]
attribute [local instance] jacTopology datumTopology

theorem unit_one (z : Pic c) : JUnit c z 1 :=
  (rep_one c z).unit c one_ne_zero

def dataGroup : Subgroup (Pic c → (Mer c)ˣ) where
  carrier := {F | ∀ z, ∀ᶠ y in 𝓝 z, JUnit c y ((F z).val / (F y).val)}
  one_mem' := fun z => Eventually.of_forall fun y => by
    simp only [Pi.one_apply,Units.val_one,div_one]
    exact unit_one c y
  mul_mem' := by
    intro F G h k z
    filter_upwards [h z,k z] with y a b
    simp only [Pi.mul_apply,Units.val_mul,mul_div_mul_comm]
    exact a.mul c b
  inv_mem' := by
    intro F h z
    filter_upwards [h z] with y u
    simp only [Pi.inv_apply,Units.val_inv_eq_inv_val,inv_div_inv]
    simpa only [inv_div] using u.inv c

abbrev Cartier := ↥(dataGroup c)

def localFactor (D : Cartier c) (z : Pic c) : Mer c := (D.val z).val

theorem factor_ne (D : Cartier c) (z : Pic c) : localFactor c D z ≠ 0 :=
  (D.val z).ne_zero

theorem compatible (D : Cartier c) (z : Pic c) :
    ∀ᶠ y in 𝓝 z, JUnit c y (localFactor c D z / localFactor c D y) :=
  D.property z

@[simp] theorem factor_one (z : Pic c) : localFactor c 1 z = 1 := rfl

@[simp] theorem factor_mul (D E : Cartier c) (z : Pic c) :
    localFactor c (D*E) z = localFactor c D z * localFactor c E z := rfl

@[simp] theorem factor_inv (D : Cartier c) (z : Pic c) :
    localFactor c D⁻¹ z = (localFactor c D z)⁻¹ :=
  Units.val_inv_eq_inv_val _

@[simp] theorem factor_div (D E : Cartier c) (z : Pic c) :
    localFactor c (D/E) z = localFactor c D z / localFactor c E z :=
  Units.val_div_eq_div_val _ _

def principalGroup : Subgroup (Cartier c) where
  carrier := {D | ∃ r : Mer c, r ≠ 0 ∧ ∀ z, JUnit c z (r * localFactor c D z)}
  one_mem' := ⟨1,one_ne_zero,fun z => by rw [factor_one,mul_one]; exact unit_one c z⟩
  mul_mem' := by
    rintro D E ⟨r,n,h⟩ ⟨s,m,k⟩
    refine ⟨r*s,mul_ne_zero n m,fun z => ?_⟩
    rw [factor_mul,mul_mul_mul_comm]
    exact (h z).mul c (k z)
  inv_mem' := by
    rintro D ⟨r,n,h⟩
    exact ⟨r⁻¹,inv_ne_zero n,fun z => by
      rw [factor_inv,← mul_inv]; exact (h z).inv c⟩

def PicJ := Additive (Cartier c ⧸ principalGroup c)

instance picJGroup : AddCommGroup (PicJ c) :=
  inferInstanceAs (AddCommGroup (Additive (Cartier c ⧸ principalGroup c)))

def divisorClass (D : Cartier c) : PicJ c :=
  Additive.ofMul (QuotientGroup.mk' (principalGroup c) D)

@[simp] theorem class_one : divisorClass c 1 = 0 :=
  congrArg Additive.ofMul (map_one (QuotientGroup.mk' (principalGroup c)))

@[simp] theorem class_mul (D E : Cartier c) :
    divisorClass c (D*E) = divisorClass c D + divisorClass c E :=
  congrArg Additive.ofMul (map_mul (QuotientGroup.mk' (principalGroup c)) D E)

@[simp] theorem class_div (D E : Cartier c) :
    divisorClass c (D/E) = divisorClass c D - divisorClass c E :=
  congrArg Additive.ofMul (map_div (QuotientGroup.mk' (principalGroup c)) D E)

theorem divisor_eq_iff (D E : Cartier c) :
    divisorClass c D = divisorClass c E ↔
      ∃ r : Mer c, r ≠ 0 ∧ ∀ z, JUnit c z (r * (localFactor c D z / localFactor c E z)) := by
  change (QuotientGroup.mk' (principalGroup c) D = QuotientGroup.mk' (principalGroup c) E) ↔ _
  rw [QuotientGroup.mk'_apply,QuotientGroup.mk'_apply,
    QuotientGroup.eq_iff_div_mem]
  change (∃ r : Mer c, r ≠ 0 ∧ ∀ z, JUnit c z (r * localFactor c (D/E) z)) ↔ _
  simp only [factor_div]

end ThetaSquare.Quintic
