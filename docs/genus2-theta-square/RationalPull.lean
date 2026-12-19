import SurfaceStalk

/-! Pullback of rational functions by biregular self-maps. -/
noncomputable section
open Filter Topology ThetaSquare.Affine
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K) [CharZero K] [IsAlgClosed K]
attribute [local instance] jacTopology datumTopology
variable {z y : Pic c} {f g : Pic c → K} {r s : Mer c}
variable {t : Pic c ≃ₜ Pic c}

def germPull (t : Pic c ≃ₜ Pic c) : Germ (generalJ c) K →+* Germ (generalJ c) K where
  toFun x := x.compTendsto t (generalJ_map c t.continuous t.surjective)
  map_one' := rfl
  map_zero' := rfl
  map_add' x y := Germ.inductionOn₂ x y fun _ _ => rfl
  map_mul' x y := Germ.inductionOn₂ x y fun _ _ => rfl

theorem germPull_apply (t : Pic c ≃ₜ Pic c) (f : Pic c → K) :
    germPull c t (jGerm c f) = jGerm c (f ∘ t) := rfl

def BiRegular.pull (h : BiRegular c t) : Mer c →+* Mer c :=
  ((germPull c t).comp (rationalRing c).subtype).codRestrict (rationalRing c) (by
    intro x
    obtain ⟨f,z,a,e⟩ := x.property
    change germPull c t x.val ∈ rationalRing c
    rw [← e,germPull_apply]
    exact ⟨f ∘ t,t.symm z,h.forward (by rwa [t.apply_symm_apply]),rfl⟩)

theorem JRep.pull (h : BiRegular c t) (u : JRep c (t z) r f) :
    JRep c z (h.pull c r) (f ∘ t) := by
  refine ⟨h.forward u.regular,?_⟩
  apply Subtype.ext
  exact (germPull_apply c t f).symm.trans (congrArg (germPull c t) (congrArg Subtype.val u.eq))

theorem JGood.pull (h : BiRegular c t) (u : JGood c (t z) r) : JGood c z (h.pull c r) :=
  (JRep.pull c h (u.rep c)).good c

theorem JUnit.pull (h : BiRegular c t) (u : JUnit c (t z) r) : JUnit c z (h.pull c r) :=
  ⟨(map_ne_zero_iff _ (h.pull c).injective).mpr u.1,JGood.pull c h u.2.1,
    by rw [← map_inv₀]; exact JGood.pull c h u.2.2⟩

def slide (a : Pic c) : Mer c →+* Mer c := (move_regular c a).pull c

theorem JRep.slide (a : Pic c) (h : JRep c (z+a) r f) :
    JRep c z (Quintic.slide c a r) (fun y => f (y+a)) :=
  JRep.pull c (move_regular c a) (z := z) h

theorem JUnit.slide (a : Pic c) (h : JUnit c (z+a) r) :
    JUnit c z (Quintic.slide c a r) :=
  JUnit.pull c (move_regular c a) (z := z) h

@[simp] theorem slide_zero (r : Mer c) : slide c 0 r = r := by
  obtain ⟨f,z,h,rfl⟩ := rep_rat c r
  apply Subtype.ext
  change jGerm c (fun y => f (y+0)) = jGerm c f
  simp only [add_zero]

theorem slide_add (a b : Pic c) (r : Mer c) :
    slide c a (slide c b r) = slide c (a+b) r := by
  obtain ⟨f,z,h,rfl⟩ := rep_rat c r
  apply Subtype.ext
  change jGerm c (fun y => f (y+a+b)) = jGerm c (fun y => f (y+(a+b)))
  simp only [add_assoc]

@[simp] theorem slide_const (a : Pic c) (k : K) :
    slide c a (constantJ c k) = constantJ c k := rfl

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.slide_add
