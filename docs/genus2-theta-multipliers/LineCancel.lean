import LineClass

/-! Tensor identities and the regularity of a change between any two
    local generators that are valid at the same point. -/
namespace ThetaSections.Line
open Lean.Grind Atlas
noncomputable section
variable {k X Y I J : Type} [Field k] {C : X → Patch k X I} {D : Y → Patch k Y J}
  {f g h : X → k} {x : X}

variable {F G : Frames C}
def valid (F : Frames C) (i x : X) :=
  UnitAt C x (fun z => F.scale i z * (F.scale x z)⁻¹)

theorem transition {i j : X} (p : valid F i x) (q : valid F j x) :
    UnitAt C x (fun z => F.scale i z * (F.scale j z)⁻¹) := by
  apply (UnitAt.mul p (UnitAt.inv q)).eq
  intro z
  have e := Field.mul_inv_cancel (F.nz x z)
  have t := Field.mul_inv_cancel (F.nz j z)
  have m := Field.mul_inv_cancel (nonzeroMul.mpr ⟨F.nz j z,show (F.scale x z)⁻¹ ≠ 0
    from fun h => F.nz x z (Field.inv_eq_zero_iff.mp h)⟩)
  grind

theorem assoc (L M N : Pic C) : times (times L M) N = times L (times M N) := by
  induction L using Quotient.ind with
  | _ F =>
    induction M using Quotient.ind with
    | _ G =>
      induction N using Quotient.ind with
      | _ H =>
        change cls (tensor (tensor F G) H) = cls (tensor F (tensor G H))
        have e : tensor (tensor F G) H = tensor F (tensor G H) := by
          unfold tensor
          congr 1
          funext x z
          exact Semiring.mul_assoc _ _ _
        rw [e]

theorem interchange (L M N R : Pic C) :
    times (times L M) (times N R) = times (times L N) (times M R) := by
  rw [assoc,← assoc M,flip M N,assoc N,← assoc]

theorem cancel (L M N : Pic C) (p : times L N = times M N) : L = M := by
  induction L using Quotient.ind with
  | _ F =>
    induction M using Quotient.ind with
    | _ G =>
      induction N using Quotient.ind with
      | _ H =>
        change cls (tensor F H) = cls (tensor G H) at p
        obtain ⟨b,n,t⟩ := same.mp p
        apply same.mpr
        refine ⟨b,n,fun x => (t x).eq fun z => ?_⟩
        dsimp only [tensor]
        have i := Field.mul_inv_cancel (F.nz x z)
        have j := Field.mul_inv_cancel (H.nz x z)
        have l := Field.mul_inv_cancel (nonzeroMul.mpr ⟨F.nz x z,H.nz x z⟩)
        grind

#print axioms transition
#print axioms assoc
#print axioms interchange
#print axioms cancel
end
end ThetaSections.Line
