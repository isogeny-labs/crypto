import AbelRigidity

/-! Determine the translation difference on the Abel image and hence
on the whole Jacobian. No regularity at the origin is presumed. -/
noncomputable section
open Filter Topology TopologicalSpace AlgebraicGeometry CategoryTheory ThetaSquare.Affine
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K) [CharZero K] [IsAlgClosed K]
attribute [local instance] jacTopology datumTopology
open ThetaSquare.Geometric
attribute [local instance] placeTopology secondAlgebra
open MonoidalCategory CartesianMonoidalCategory SemiCartesianMonoidalCategory
open scoped MonoidalCategory MonObj
open KPoints
attribute [local instance] fieldTopology
attribute [local instance] jo_proper jo_integral
attribute [local instance] co_smooth co_proper co_integral co_geo smooth_product
  integral_product proper_prod
attribute [local instance] jo_smooth jo_geo
variable {A : OverK K} [GrpObj A] [IsCommMonObj A]
variable (h : CObj c ⟶ A) (w : readC c h none = 1)

include w in
theorem symmetric_abel (p : Points c) :
    symmetricRule c h (abel c p) = readC c h p := by
  by_cases n : abel c p = 0
  · rw [n,symmetric_zero,(zero_iff c p).mp n,w]
  have e := symmetric_pair c h p none (by simpa [abel] using n)
  rwa [show abel c none = 0 from rfl,add_zero,w,mul_one] at e

variable [LocallyOfFiniteType A.hom] [IsSeparated A.hom]

theorem same_increment {t z : Pic c} (a : Outside c t) (n : z ≠ 0)
    (p : Points c) (m : z + abel c p ≠ 0) :
    symmetricRule c h (z + abel c p) / symmetricRule c h z =
      symmetricRule c h (t + abel c p) / symmetricRule c h t := by
  have k := constant_ratio c (symmetricRule c h) (fun _ => regular_away c h) a n p m
  rw [div_eq_div_iff_mul_eq_mul] at k ⊢
  exact k.trans (mul_comm _ _)

include w in
theorem symmetric_shift {z : Pic c} (n : z ≠ 0)
    (p : Points c) (m : z + abel c p ≠ 0) :
    symmetricRule c h (z + abel c p) = symmetricRule c h z * readC c h p := by
  have := infinite_affine c
  obtain ⟨q,u⟩ := ((Set.finite_singleton (-abel c p)).preimage
    (addr_inj c).injOn).exists_notMem
  have j : abel c (some q) + abel c p ≠ 0 := fun e => u (eq_neg_of_add_eq_zero_left e)
  obtain ⟨t,a⟩ := (gen_base c).exists
  have l := (same_increment c h a n p m).trans
    (same_increment c h a (finite_ne c q) p j).symm
  rw [symmetric_pair c h _ _ j,symmetric_abel c h w,div_eq_div_iff_mul_eq_mul] at l
  apply mul_right_cancel (b := readC c h (some q))
  rw [l]
  ac_rfl

include w in
theorem generic_shift (x : Pic c) :
    ∀ᶠ y in generalJ c, symmetricRule c h (y+x) = symmetricRule c h y * symmetricRule c h x := by
  by_cases m : x = 0
  · exact Eventually.of_forall fun _ => by rw [m,add_zero,symmetric_zero,mul_one]
  obtain ⟨p,q,rfl⟩ := covers c x
  filter_upwards [gen_base c,gen_out c (abel c p),gen_out c (abel c p + abel c q)]
    with y a b j
  have u := Outside.ne_zero c j
  rw [← add_assoc] at u ⊢
  rw [symmetric_shift c h w (Outside.ne_zero c b) _ u,
    symmetric_shift c h w (Outside.ne_zero c a) _ (Outside.ne_zero c b),
    symmetric_pair c h _ _ m,mul_assoc]

include w in
theorem symmetric_add (x y : Pic c) :
    symmetricRule c h (x+y) = symmetricRule c h x * symmetricRule c h y := by
  obtain ⟨t,i,j,k⟩ := ((generic_shift c h w (x+y)).and ((generic_shift c h w x).and
    ((generalJ_translate c x).eventually (generic_shift c h w y)))).exists
  rw [← add_assoc,k,j,mul_assoc] at i
  exact mul_left_cancel i.symm

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.symmetric_add
