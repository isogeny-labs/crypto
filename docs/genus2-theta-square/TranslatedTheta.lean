import PullClasses

/-! The class of the reduced theta divisor. The proof is independent
of the chosen local equations. -/
noncomputable section
open Filter Topology ThetaSquare.Affine
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K) [CharZero K] [IsAlgClosed K]
attribute [local instance] jacTopology datumTopology

def thetaData (a : Pic c) : Cartier c :=
  ⟨fun z => Units.mk0 (frame_exists c a z).choose (frame_exists c a z).choose_spec.ne,
    fun z => ((frame_exists c a z).choose_spec.near c).mono fun y h =>
      (frame_exists c a y).choose_spec.overlap c h⟩

def thetaClass (a : Pic c) := divisorClass c (thetaData c a)

theorem theta_frame (a z : Pic c) :
    ThetaFrame c a z (localFactor c (thetaData c a) z) :=
  (frame_exists c a z).choose_spec

theorem theta_class_of_frames (a : Pic c) (D : Cartier c)
    (h : ∀ z, ThetaFrame c a z (localFactor c D z)) :
    divisorClass c D = thetaClass c a := by
  refine (divisor_eq_iff c D (thetaData c a)).mpr ⟨1,one_ne_zero,fun z => ?_⟩
  rw [one_mul]
  exact (theta_frame c a z).overlap c (h z)

theorem translate_theta (x a : Pic c) :
    translateClass c x (thetaClass c a) = thetaClass c (x+a) := by
  rw [translateClass,thetaClass,class_pull]
  exact theta_class_of_frames c _ _ fun z => (theta_frame c a (z+x)).shift c x

theorem theta_symmetric :
    (reflect_regular c).onPic c (thetaClass c 0) = thetaClass c 0 := by
  rw [thetaClass,class_pull]
  exact theta_class_of_frames c _ _ fun z => (theta_frame c 0 (reflectJ c z)).reflect c

theorem ordinary_square {p q : Aff c} (n : p.val.1 ≠ q.val.1)
    (o : p.val.2 ≠ 0) (w : q.val.2 ≠ 0) :
    thetaClass c (addr c p) + thetaClass c (addr c q) =
      thetaClass c (addr c p + addr c q) + thetaClass c 0 := by
  rw [add_comm _ (thetaClass c 0)]
  unfold thetaClass
  rw [← class_mul,← class_mul,divisor_eq_iff]
  refine ⟨_,difference_ne c n,fun z => ?_⟩
  rw [factor_mul,factor_mul,← mul_div_assoc]
  exact four_frame c n o w (theta_frame c _ z) (theta_frame c _ z)
    (theta_frame c _ z) (theta_frame c _ z)

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.theta_symmetric
#print axioms ThetaSquare.Quintic.ordinary_square
