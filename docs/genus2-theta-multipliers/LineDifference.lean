import LineReverse

/-! Realize a difference of two bundle classes by inverting the second
    set of local generators. -/
namespace ThetaSections.Line
open Lean.Grind Atlas
open ThetaWitness.OrdinaryModel.Cubic
open ThetaWitness.OrdinaryModel (poly)
open Classical
noncomputable section
variable {k : Type} [Field k] {a b x y u v : k} {P Q : Point a b}
  {f g l r : k → k → k} {i j : Int} {U : Point a b → Prop}

variable {X I : Type} {C : X → Patch k X I}

def reciprocal (F : Frames C) : Frames C where
  scale x z := (F.scale x z)⁻¹
  nz x z := fun e => F.nz x z (Field.inv_eq_zero_iff.mp e)
  overlap x := (F.overlap x).mono fun y w => w.inv.eq fun z => by
    have m := F.nz y z
    have n : (F.scale y z)⁻¹ ≠ 0 := fun e => m (Field.inv_eq_zero_iff.mp e)
    have := Field.mul_inv_cancel (F.nz x z)
    have := Field.mul_inv_cancel n
    have := Field.mul_inv_cancel (nzMul (F.nz x z) n)
    grind

theorem difference (d : ∀ x, (C x).dom x) (L M : Pic C) :
    ∃ N, times N M = L := by
  induction M using Quotient.ind with
  | _ F =>
    refine ⟨times L (cls (reciprocal F)),?_⟩
    have e : times (cls (reciprocal F)) (cls F) = neutral d := by
      change cls (tensor (reciprocal F) F) = cls (flat d)
      have eq : tensor (reciprocal F) F = flat d := by
        unfold tensor flat
        congr 1
        funext x z
        exact Field.inv_mul_cancel (F.nz x z)
      rw [eq]
    change times (times L (cls (reciprocal F))) (cls F) = L
    rw [assoc,e,flatRight]

#print axioms difference
end
end ThetaSections.Line
