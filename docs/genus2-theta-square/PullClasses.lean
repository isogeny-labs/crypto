import SurfacePic

/-! Pullback acts on all Cartier classes. -/
noncomputable section
open Filter Topology ThetaSquare.Affine
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K) [CharZero K] [IsAlgClosed K]
attribute [local instance] jacTopology datumTopology
variable {t : Pic c ≃ₜ Pic c}

def BiRegular.onData (h : BiRegular c t) : Cartier c →* Cartier c where
  toFun D := ⟨fun z => Units.map (h.pull c).toMonoidHom (D.val (t z)),by
    intro z
    filter_upwards [(t.continuous.continuousAt (x := z)).tendsto.eventually
      (compatible c D (t z))] with y k
    change JUnit c y (h.pull c (localFactor c D (t z)) / h.pull c (localFactor c D (t y)))
    rw [← map_div₀]
    exact JUnit.pull c h k⟩
  map_one' := by
    apply Subtype.ext
    funext z
    exact map_one _
  map_mul' D E := by
    apply Subtype.ext
    funext z
    exact map_mul _ _ _

@[simp] theorem factor_pull (h : BiRegular c t) (D : Cartier c) (z : Pic c) :
    localFactor c (h.onData c D) z = h.pull c (localFactor c D (t z)) := rfl

def BiRegular.onPic (h : BiRegular c t) : PicJ c →+ PicJ c :=
  MonoidHom.toAdditive (QuotientGroup.map (principalGroup c) (principalGroup c)
    (h.onData c) (by
      rintro D ⟨r,n,u⟩
      change ∃ s : Mer c, s ≠ 0 ∧ ∀ z, JUnit c z (s * localFactor c (h.onData c D) z)
      refine ⟨_,(map_ne_zero_iff _ (h.pull c).injective).mpr n,fun z => ?_⟩
      rw [factor_pull,← map_mul]
      exact JUnit.pull c h (u (t z))))

theorem class_pull (h : BiRegular c t) (D : Cartier c) :
    h.onPic c (divisorClass c D) = divisorClass c (h.onData c D) := rfl

def translateClass (a : Pic c) : PicJ c →+ PicJ c :=
  (move_regular c a).onPic c

theorem class_onto : Function.Surjective (divisorClass c) := by
  intro x
  obtain ⟨D,h⟩ := QuotientGroup.mk'_surjective (principalGroup c) (show Cartier c ⧸ principalGroup c from x)
  exact ⟨D,congrArg Additive.ofMul h⟩

theorem translate_zero (x : PicJ c) : translateClass c 0 x = x := by
  obtain ⟨D,rfl⟩ := class_onto c x
  rw [translateClass,class_pull]
  apply congrArg
  apply Subtype.ext
  funext z
  apply Units.ext
  change slide c 0 (localFactor c D (z+0)) = localFactor c D z
  rw [slide_zero,add_zero]

theorem translate_add (a b : Pic c) (x : PicJ c) :
    translateClass c a (translateClass c b x) = translateClass c (a+b) x := by
  obtain ⟨D,rfl⟩ := class_onto c x
  rw [translateClass,translateClass,translateClass,class_pull,class_pull,class_pull]
  apply congrArg
  apply Subtype.ext
  funext z
  apply Units.ext
  change slide c a (slide c b (localFactor c D (z+a+b))) =
    slide c (a+b) (localFactor c D (z+(a+b)))
  rw [slide_add,add_assoc]

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.translate_add
