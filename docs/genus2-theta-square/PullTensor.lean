import TensorBasis

/-! Pullback by an arbitrary scheme morphism commutes with tensor products of lines. -/
noncomputable section
open AlgebraicGeometry CategoryTheory TopologicalSpace Opposite
namespace ThetaSquare
namespace Sections
variable {X Y : Scheme.{0}} {M N P Q : X.Modules} {U V W : X.Opens}
open Scheme.Modules
variable (f : X ⟶ Y) {A B C : Y.Modules} {T : Y.Opens}

def pushPair (b : Bilinear M N P) :
    Bilinear ((pushforward f).obj M) ((pushforward f).obj N) ((pushforward f).obj P) where
  app U := b.app (f ⁻¹ᵁ U)
  addLeft U := b.addLeft (f ⁻¹ᵁ U)
  addRight U := b.addRight (f ⁻¹ᵁ U)
  smulLeft U r := b.smulLeft (f ⁻¹ᵁ U) (f.app U r)
  smulRight U r := b.smulRight (f ⁻¹ᵁ U) (f.app U r)
  natural i := b.natural (f.preimage_mono i)

theorem joint_basis (a : RankOne A) (b : RankOne B) (p : Y) :
    ∃ T : Y.Opens, p ∈ T ∧ ∃ s : Sec A T, Basis A T s ∧ ∃ t : Sec B T, Basis B T t := by
  obtain ⟨U,i,s,r⟩ := near_basis a p
  obtain ⟨V,j,t,w⟩ := near_basis b p
  exact ⟨U ⊓ V,⟨i,j⟩,_,r.restrict inf_le_left,_,w.restrict inf_le_right⟩

theorem pull_tensor (a : RankOne A) (b : RankOne B) (T : TensorObject A B)
    (S : TensorObject ((pullback f).obj A) ((pullback f).obj B)) :
    Nonempty ((pullback f).obj T.obj ≅ S.obj) := by
  let u := (pullbackPushforwardAdjunction f).unit
  obtain ⟨j,h⟩ := (T.universal _ (prePair (pushPair f S.pair) (u.app A) (u.app B))).exists
  apply pull_criterion f j
  intro p
  obtain ⟨U,i,s,r,t,w⟩ := joint_basis a b (f p)
  refine ⟨U,i,_,basis_tensor r w T,_,i,le_rfl,?_⟩
  erw [res_id]
  have e : (show Sec S.obj (f ⁻¹ᵁ U) from evalHom j U (T.pair.app U s t)) =
      S.pair.app (f ⁻¹ᵁ U) (pullSection f A U s) (pullSection f B U t) := h U s t
  apply (congrArg (Basis S.obj (f ⁻¹ᵁ U)) e).mpr
  exact basis_tensor (pull_basis f r) (pull_basis f w) S

theorem tensor_rank (a : RankOne A) (b : RankOne B) (T : TensorObject A B) :
    RankOne T.obj := by
  apply rankOne_of_local
  intro p
  obtain ⟨U,i,s,r,t,w⟩ := joint_basis a b p
  exact ⟨U,i,⟨(basis_tensor r w T).iso.symm⟩⟩

end Sections
end ThetaSquare
#print axioms ThetaSquare.Sections.pull_tensor
#print axioms ThetaSquare.Sections.tensor_rank
