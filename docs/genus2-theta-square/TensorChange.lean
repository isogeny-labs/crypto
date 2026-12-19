import TensorIso

/-! A tensor object remains universal after an isomorphism in either argument. -/
noncomputable section
open AlgebraicGeometry TopologicalSpace CategoryTheory Opposite
namespace ThetaSquare
variable {X : Scheme.{0}} {M N L M' N' : X.Modules}

theorem tensor_change {b : Bilinear M' N' L} (h : IsTensor M' N' L b)
    (e : M ≅ M') (d : N ≅ N') : IsTensor M N L (prePair b e.hom d.hom) := by
  intro P g
  obtain ⟨f,a,u⟩ := h P (prePair g e.inv d.inv)
  refine ⟨f,?_,?_⟩
  · intro U s t
    exact (a U (evalHom e.hom U s) (evalHom d.hom U t)).trans
      (congrArg₂ (g.app U) (eval_inv e U s) (eval_inv d U t))
  intro j w
  apply u
  intro U s t
  have v := w U (evalHom e.inv U s) (evalHom d.inv U t)
  exact (congrArg (evalHom j U) (congrArg₂ (b.app U)
    (eval_inv e.symm U s).symm (eval_inv d.symm U t).symm)).trans v

structure TensorObject {X : Scheme.{0}} (M N : X.Modules) where
  obj : X.Modules
  pair : Bilinear M N obj
  universal : IsTensor M N obj pair

def TensorObject.change (T : TensorObject M' N') (e : M ≅ M') (d : N ≅ N') :
    TensorObject M N :=
  ⟨T.obj,prePair T.pair e.hom d.hom,tensor_change T.universal e d⟩

def TensorObject.compare (T S : TensorObject M N) : T.obj ≅ S.obj :=
  tensorIso T.universal S.universal (Iso.refl _) (Iso.refl _)

end ThetaSquare
#print axioms ThetaSquare.tensor_change
