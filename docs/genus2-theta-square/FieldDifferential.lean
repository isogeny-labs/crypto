import DerivationAlong
import Mathlib.Algebra.TrivSqZeroExt.Basic
import Mathlib.RingTheory.Localization.FractionRing

/-! Extend a derivation across fractions by lifting the
associated ring map to dual numbers. -/
noncomputable section
open scoped nonZeroDivisors
namespace ThetaSquare.Along
open TrivSqZeroExt
variable {K R : Type} [Field K] [CommRing R] {k : K →+* R} {d : R → R}

theorem zero (h : Along k (RingHom.id _) d) : d 0 = 0 := by
  simpa using h.constant 0

theorem one (h : Along k (RingHom.id _) d) : d 1 = 0 := by
  simpa using h.constant 1

theorem product (h : Along k (RingHom.id _) d) (x y : R) :
    d (x*y) = x*d y + y*d x := h.mul x y

variable (F : Type) [Field F] [Algebra R F] [IsFractionRing R F]
local notation "ι" => algebraMap R F

theorem extend (h : Along k (RingHom.id _) d) :
    ∃ D : F → F, Along ((ι).comp k) (RingHom.id _) D ∧ ∀ v : R, D (ι v) = ι (d v) := by
  let φ : R →+* TrivSqZeroExt F F :=
    { toFun := fun r => (ι r, ι (d r))
      map_zero' := TrivSqZeroExt.ext (map_zero ι) (by change ι (d 0) = 0; rw [h.zero,map_zero])
      map_one' := TrivSqZeroExt.ext (map_one ι) (by change ι (d 1) = 0; rw [h.one,map_zero])
      map_add' := fun x y => TrivSqZeroExt.ext (map_add ι x y)
        (by change ι (d (x+y)) = ι (d x) + ι (d y); rw [h.add,map_add])
      map_mul' := fun x y => TrivSqZeroExt.ext (map_mul ι x y)
        (by change ι (d (x*y)) = ι x * ι (d y) + ι (d x) * ι y
            rw [h.product,map_add,map_mul,map_mul,mul_comm (ι y)]) }
  have u (b : R⁰) : IsUnit (φ b) :=
    isUnit_iff_isUnit_fst.mpr (IsLocalization.map_units F b)
  let Φ : F →+* TrivSqZeroExt F F := IsLocalization.lift u
  have e (a : R) : Φ (ι a) = φ a := IsLocalization.lift_eq u a
  have l : (fstHom F F F).toRingHom.comp Φ = RingHom.id F := by
    apply IsLocalization.ringHom_ext R⁰
    exact RingHom.ext fun a => congrArg TrivSqZeroExt.fst (e a)
  have t (x : F) : (Φ x).fst = x := DFunLike.congr_fun l x
  have r (a : R) : (Φ (ι a)).snd = ι (d a) := congrArg TrivSqZeroExt.snd (e a)
  refine ⟨fun x => (Φ x).snd, ⟨?_,?_,?_⟩,r⟩
  · intro a
    rw [RingHom.comp_apply,r,h.constant,map_zero]
  · intro x y
    rw [map_add,snd_add]
  · intro x y
    rw [map_mul,snd_mul,t,t]
    change x * (Φ y).snd + (Φ x).snd * y = x * (Φ y).snd + y * (Φ x).snd
    rw [mul_comm _ y]

end ThetaSquare.Along
#print axioms ThetaSquare.Along.extend
