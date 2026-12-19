import TensorUniversal
noncomputable section
open AlgebraicGeometry TopologicalSpace CategoryTheory Opposite
namespace ThetaSquare
variable {X : Scheme.{0}} {M N L P M' N' : X.Modules}

def evalHom (f : M ⟶ N) (U : X.Opens) := (f.val.app (op U)).hom

theorem eval_comp (f : M ⟶ N) (g : N ⟶ L) (U : X.Opens) (s : M.val.obj (op U)) :
    evalHom (f ≫ g) U s = evalHom g U (evalHom f U s) := rfl

theorem eval_inv (e : M ≅ N) (U : X.Opens) (s : M.val.obj (op U)) :
    evalHom e.inv U (evalHom e.hom U s) = s :=
  congrArg (fun f : M ⟶ M => evalHom f U s) e.hom_inv_id

def prePair (b : Bilinear M' N' L) (f : M ⟶ M') (g : N ⟶ N') : Bilinear M N L where
  app U s t := b.app U (evalHom f U s) (evalHom g U t)
  addLeft U s t y := by
    exact (congrArg (fun a => b.app U a (evalHom g U y)) (map_add (evalHom f U) s t)).trans
      (b.addLeft U _ _ _)
  addRight U x s t := by
    exact (congrArg (b.app U (evalHom f U x)) (map_add (evalHom g U) s t)).trans
      (b.addRight U _ _ _)
  smulLeft U r x y := by
    exact (congrArg (fun a => b.app U a (evalHom g U y)) (map_smul (evalHom f U) r x)).trans
      (b.smulLeft U r _ _)
  smulRight U r x y := by
    exact (congrArg (b.app U (evalHom f U x)) (map_smul (evalHom g U) r y)).trans
      (b.smulRight U r _ _)
  natural i s t := by
    exact (b.natural i _ _).trans (congrArg₂ (b.app _)
      (PresheafOfModules.naturality_apply f.val (homOfLE i).op s).symm
      (PresheafOfModules.naturality_apply g.val (homOfLE i).op t).symm)

theorem tensor_ext {b : Bilinear M N L} (h : IsTensor M N L b)
    (f : L ⟶ L) (k : ∀ U s t, evalHom f U (b.app U s t) = b.app U s t) : f = 𝟙 L :=
  (h L b).unique k (fun _ _ _ => rfl)

def tensorIso {b : Bilinear M N L} {d : Bilinear M' N' P}
    (h : IsTensor M N L b) (a : IsTensor M' N' P d) (e : M ≅ M') (f : N ≅ N') :
    L ≅ P := by
  let r := (h P (prePair d e.hom f.hom)).exists
  let s := (a L (prePair b e.inv f.inv)).exists
  have hr (U : X.Opens) (x : M.val.obj (op U)) (y : N.val.obj (op U)) :
      evalHom r.choose U (b.app U x y) = d.app U (evalHom e.hom U x) (evalHom f.hom U y) :=
    r.choose_spec U x y
  have hs (U : X.Opens) (x : M'.val.obj (op U)) (y : N'.val.obj (op U)) :
      evalHom s.choose U (d.app U x y) = b.app U (evalHom e.inv U x) (evalHom f.inv U y) :=
    s.choose_spec U x y
  refine ⟨r.choose,s.choose,tensor_ext h _ ?_,tensor_ext a _ ?_⟩
  · intro U x y
    exact (congrArg (evalHom s.choose U) (hr U x y)).trans
      ((hs U _ _).trans (congrArg₂ (b.app U) (eval_inv e U x) (eval_inv f U y)))
  · intro U x y
    exact (congrArg (evalHom r.choose U) (hs U x y)).trans
      ((hr U _ _).trans (congrArg₂ (d.app U) (eval_inv e.symm U x) (eval_inv f.symm U y)))

end ThetaSquare
