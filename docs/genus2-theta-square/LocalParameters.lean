import Interpolation

noncomputable section
open Filter Polynomial ThetaSquare.Affine
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K)
variable {d : Datum c} {e t : Datum c → K} {p q : Aff c}

theorem branch_tail (h : Presents c d p q) (n : p.val.2 = 0) :
    tailAt c p.val.1 d ≠ 0 := by
  intro z
  have g : c.f.eval p.val.1 = 0 := by rw [← p.property,n]; simp
  apply c.simple _ g
  have w := congrArg (fun a : K[X] => a.derivative.eval p.val.1) (d.factor c)
  have a : d.a.eval p.val.1 = 0 := h.root c
  have b := h.eval c
  rw [n,neg_zero] at b
  change (d.w c).eval p.val.1 = 0 at z
  simpa [derivative_mul,derivative_pow,a,b,z] using w

theorem branch_parameters (h : Presents c d p q)
    (a : SpanAt (datumRing c) d e t (valueAt c p.val.1)) (n : p.val.2 = 0) :
    Expansion (datumRing c) d e t (rootAt c p.val.1) ∧
      Expansion (datumRing c) d e t (valueAt c p.val.1) := by
  have b : valueAt c p.val.1 d = 0 := by
    change d.v.eval p.val.1 = 0
    rw [h.eval c,n,neg_zero]
  have v := global (x := d) (value_mem c p.val.1)
  refine ⟨⟨global (root_mem c _),?_⟩,v,a.change fun _ => by rw [b,sub_zero]⟩
  refine SpanAt.cancel (tailAt c p.val.1) (tail_reg c _ _) (branch_tail c h n) ?_
  apply (a.scale v.neg).change
  intro z
  rw [h.root c,sub_zero,← eval_identity,← p.property,n]
  ring

def otherParameter (p : Aff c) : Datum c → K := by
  classical
  exact if p.val.2 = 0 then valueAt c p.val.1 else rootAt c p.val.1

theorem other_mem (p : Aff c) : otherParameter c p ∈ datumRing c := by
  unfold otherParameter
  split
  · exact value_mem c _
  · exact root_mem c _

theorem other_zero (h : Presents c d p q) : otherParameter c p d = 0 := by
  unfold otherParameter
  split
  · rename_i n
    rw [valueAt,h.eval c,n,neg_zero]
  · exact h.root c

variable [CharZero K]

theorem pair_parameters (h : Presents c d p q)
    (n : p.val.1 ≠ q.val.1) (u : q.val.2 ≠ 0) :
    Parameters (datumRing c) d (rootAt c q.val.1) (otherParameter c p) := by
  have a := ordinary_parameters c (h.swap c) (SpanAt.left _ _ _ (otherParameter c p)) u
  have b : Expansion (datumRing c) d (rootAt c q.val.1) (otherParameter c p) (rootAt c p.val.1) ∧
      Expansion (datumRing c) d (rootAt c q.val.1) (otherParameter c p) (valueAt c p.val.1) := by
    unfold otherParameter
    split
    · exact branch_parameters c h (SpanAt.right _ _ _ _) ‹_›
    · exact ordinary_parameters c h (SpanAt.right _ _ _ _) ‹_›
  exact interpolation c n b.1 a.1 b.2 a.2

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.pair_parameters
