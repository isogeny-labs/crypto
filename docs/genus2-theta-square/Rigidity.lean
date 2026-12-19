import Comparison
import Incidence

/-! Scalar-compatible isomorphisms on opens have a single rational multiplier. -/
noncomputable section
open TopologicalSpace
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K)

def domainOf (x : Patch c) (f : FF c) : Opens (curve c) :=
  ⟨_,locus c x f⟩

def constantOn (x : Patch c) (f : FF c) (U : Opens (curve c))
    (h : U ≤ domainOf c x f) : sectionsOn c x U :=
  ⟨fun _ => f,fun _ _ => rfl,fun p => h p.property⟩

def narrow (x : Patch c) {V U : Opens (curve c)} (i : V ≤ U)
    (s : sectionsOn c x U) : sectionsOn c x V :=
  ⟨fun p => s.val ⟨_,i p.property⟩,fun _ _ => s.property.1 _ _,
    fun p => s.property.2 ⟨_,i p.property⟩⟩

structure LineEquiv (x y : Patch c) where
  app : ∀ U, sectionsOn c x U ≃ sectionsOn c y U
  natural : ∀ {V U} (i : V ≤ U) (s : sectionsOn c x U),
    app V (narrow c x i s) = narrow c y i (app U s)
  scalar : ∀ U (r : sectionsOn c 0 U) (s t : sectionsOn c x U),
    (∀ p, t.val p = r.val p * s.val p) →
      ∀ p, (app U t).val p = r.val p * (app U s).val p

theorem multiplier (x y : Patch c) (F : LineEquiv c x y) :
    ∃ u : FF c, ∀ U (s : sectionsOn c x U) (p : U), (F.app U s).val p = u*s.val p := by
  let A := domainOf c x 1
  let e := constantOn c x 1 A le_rfl
  let a : A := ⟨some ⊥,generic c x 1⟩
  refine ⟨(F.app A e).val a,?_⟩
  intro U s p
  let W := (U ⊓ A) ⊓ domainOf c 0 (s.val p)
  have i : W ≤ U := le_trans inf_le_left inf_le_left
  have j : W ≤ A := le_trans inf_le_left inf_le_right
  let b : W := ⟨some ⊥,⟨U.isOpen.2 ⟨_,p.property⟩,a.property⟩,generic c 0 _⟩
  let r := constantOn c 0 (s.val p) W inf_le_right
  have h := F.scalar W r (narrow c x j e) (narrow c x i s) (by
    intro q
    change s.val _ = s.val p * 1
    rw [mul_one]
    exact s.property.1 _ _) b
  rw [F.natural,F.natural] at h
  change (F.app U s).val ⟨_,i b.property⟩ =
    s.val p * (F.app A e).val ⟨_,j b.property⟩ at h
  rw [(F.app U s).property.1 _ p,(F.app A e).property.1 _ a,mul_comm] at h
  exact h

theorem induced (x y : Patch c) (F : LineEquiv c x y) : ∃ u, Compatible c x y u := by
  obtain ⟨u,h⟩ := multiplier c x y F
  have back (f : FF c) (p : Place c) (hf : germ c y p f) :
      ∃ g, germ c x p g ∧ u*g = f := by
    let U := domainOf c y f
    let q : U := ⟨p,hf⟩
    obtain ⟨s,hs⟩ := (F.app U).surjective (constantOn c y f U le_rfl)
    refine ⟨s.val q,s.property.2 q,?_⟩
    rw [← h,hs]
    rfl
  obtain ⟨g,_,hg⟩ := back 1 (some ⊥) (generic c y 1)
  have hu : u ≠ 0 := left_ne_zero_of_mul_eq_one hg
  refine ⟨Units.mk0 u hu,fun p f => ⟨fun hf => ?_,fun hf => ?_⟩⟩
  · let U := domainOf c x f
    let q : U := ⟨p,hf⟩
    let s := constantOn c x f U le_rfl
    have t := (F.app U s).property.2 q
    rw [h] at t
    exact t
  · obtain ⟨r,hr,e⟩ := back _ p hf
    exact (mul_left_cancel₀ hu e : r = f) ▸ hr

variable [CharZero K] [IsAlgClosed K]

theorem line_iff (x y : Patch c) :
    Nonempty (LineEquiv c x y) ↔ classify c x = classify c y := by
  rw [classification]
  constructor
  · exact fun ⟨F⟩ => induced c x y F
  · rintro ⟨u,h⟩
    refine ⟨⟨fun U => transport c x y u U (fun p _ => h p),fun _ _ => rfl,?_⟩⟩
    intro U r s t e p
    change u.val * t.val p = r.val p * (u.val * s.val p)
    rw [e,mul_left_comm]

theorem axis_isomorphism (z x y : Pic c) :
    Nonempty (LineEquiv c (axis c (z+x) + axis c (z+y)) (axis c (z+(x+y)) + axis c z)) :=
  (line_iff c _ _).mpr ((class_iff c _ _).mpr (axis_square c z x y))

theorem axis_stabilizer (z x : Pic c) :
    Nonempty (LineEquiv c (axis c (z+x)) (axis c z)) ↔ x = 0 := by
  rw [line_iff,axis_class,axis_class]
  simp

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.line_iff
#print axioms ThetaSquare.Quintic.axis_isomorphism
#print axioms ThetaSquare.Quintic.axis_stabilizer
