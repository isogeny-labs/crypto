import ThetaOverlap
import Mathlib.Order.Filter.Germ.Basic
import Mathlib.Algebra.Field.IsField

/-! Rational functions on the irreducible point atlas. A rational function
has a regular representative near at least one point. -/
noncomputable section
open Filter Topology ThetaSquare.Affine
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K) [CharZero K] [IsAlgClosed K]
attribute [local instance] jacTopology datumTopology

def jGerm : (Pic c → K) →+* Germ (generalJ c) K := Germ.coeRingHom _

theorem jGerm_eq {f g : Pic c → K} :
    jGerm c f = jGerm c g ↔ ∀ᶠ y in generalJ c, f y = g y :=
  Germ.coe_eq

def rationalRing : Subring (Germ (generalJ c) K) where
  carrier := {r | ∃ f z, JLoc c z f ∧ jGerm c f = r}
  one_mem' := ⟨_,0,jConst c 0 1,rfl⟩
  zero_mem' := ⟨_,0,jConst c 0 0,rfl⟩
  add_mem' := by
    rintro _ _ ⟨f,x,h,rfl⟩ ⟨g,y,k,rfl⟩
    obtain ⟨z,a,b⟩ := (((h.near c).filter_mono (gen_le c x)).and
      ((k.near c).filter_mono (gen_le c y))).exists
    exact ⟨_,z,a.add c b,rfl⟩
  neg_mem' := by
    rintro _ ⟨f,x,h,rfl⟩
    exact ⟨_,x,h.neg c,rfl⟩
  mul_mem' := by
    rintro _ _ ⟨f,x,h,rfl⟩ ⟨g,y,k,rfl⟩
    obtain ⟨z,a,b⟩ := (((h.near c).filter_mono (gen_le c x)).and
      ((k.near c).filter_mono (gen_le c y))).exists
    exact ⟨_,z,a.mul c b,rfl⟩

abbrev Mer := ↥(rationalRing c)

variable {z : Pic c} {f g : Pic c → K}

def JLoc.rat (h : JLoc c z f) : Mer c :=
  ⟨jGerm c f, f,z,h,rfl⟩

theorem rat_eq (h : JLoc c z f) {y : Pic c} (k : JLoc c y g) :
    h.rat c = k.rat c ↔ ∀ᶠ t in generalJ c, f t = g t :=
  Subtype.ext_iff.trans (jGerm_eq c)

theorem rat_zero (h : JLoc c z f) :
    h.rat c = 0 ↔ ∀ᶠ t in generalJ c, f t = 0 :=
  rat_eq c h (jConst c z 0)

theorem JLoc.rat_ne (h : JLoc c z f) (e : f z ≠ 0) : h.rat c ≠ 0 := by
  intro a
  exact e (h.agree c (jConst c z 0) ((rat_zero c h).mp a))

theorem rep_rat (r : Mer c) : ∃ f z, ∃ h : JLoc c z f, h.rat c = r := by
  obtain ⟨f,z,h,u⟩ := r.property
  exact ⟨f,z,h,Subtype.ext u⟩

theorem rat_inverse (h : JLoc c z f) (e : f z ≠ 0) :
    h.rat c * (h.inv c e).rat c = 1 := by
  apply (rat_eq c (h.mul c (h.inv c e)) (jConst c z 1)).mpr
  exact ((h.ne c e).filter_mono (gen_le c z)).mono fun y u => mul_inv_cancel₀ u

theorem rational_field : IsField (Mer c) := by
  refine ⟨⟨1,0,(jConst c 0 1).rat_ne c one_ne_zero⟩,mul_comm,?_⟩
  intro r n
  obtain ⟨f,x,h,rfl⟩ := rep_rat c r
  have w : ∃ y, JLoc c y f ∧ f y ≠ 0 := by
    by_contra! u
    exact n ((rat_zero c h).mpr (((h.near c).filter_mono (gen_le c x)).mono u))
  obtain ⟨y,k,e⟩ := w
  exact ⟨_,rat_inverse c k e⟩

instance merField : Field (Mer c) := (rational_field c).toField

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.rational_field
