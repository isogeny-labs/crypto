import PullBasis
import GlueChanges

/-! Compare modules by checking the image of one generating section on each chart. -/
noncomputable section
open AlgebraicGeometry CategoryTheory TopologicalSpace Opposite
namespace ThetaSquare
namespace Sections
variable {X Y : Scheme.{0}} {M N P Q : X.Modules} {U V W : X.Opens}
open Scheme.Modules
variable (f : X ⟶ Y) {A B C : Y.Modules} {T : Y.Opens}

theorem basis_bijective (j : M ⟶ N) {s : Sec M U} (h : Basis M U s)
    (k : Basis N U (evalHom j U s)) (V : X.Opens) (i : V ≤ U) :
    Function.Bijective (evalHom j V) := by
  have w (r : Ring V) : evalHom j V (r • res M i s) = r • res N i (evalHom j U s) :=
    (map_smul (evalHom j V) r _).trans (congrArg (r • ·) (res_map i j s).symm)
  constructor
  · intro a b e
    obtain ⟨r,rfl⟩ := (h V i).surjective a
    obtain ⟨t,rfl⟩ := (h V i).surjective b
    rw [w,w] at e
    rw [(k V i).injective e]
  intro b
  obtain ⟨r,rfl⟩ := (k V i).surjective b
  exact ⟨_,w r⟩

theorem iso_by_basis (j : M ⟶ N)
    (h : ∀ p : X, ∃ U : X.Opens, p ∈ U ∧ ∃ s : Sec M U,
      Basis M U s ∧ Basis N U (evalHom j U s)) : Nonempty (M ≅ N) := by
  choose U a s b d using h
  refine ⟨ModuleData.ChartChanges.moduleIso M N {
    chart := U
    center := a
    localMap := fun p => {
      app := fun V i => (LinearEquiv.ofBijective (evalHom j V)
        (basis_bijective j (b p) (d p) V i)).toEquiv
      add := fun V _ => map_add (evalHom j V)
      smul := fun V _ => map_smul (evalHom j V)
      natural := fun i _ t => (res_map i j t).symm }
    agree := fun _ _ _ _ _ _ => rfl }⟩

theorem pull_criterion (j : A ⟶ (pushforward f).obj M)
    (h : ∀ p : X, ∃ T : Y.Opens, f p ∈ T ∧ ∃ s : Sec A T, Basis A T s ∧
      ∃ U : X.Opens, p ∈ U ∧ ∃ i : U ≤ f ⁻¹ᵁ T, Basis M U (res M i (evalHom j T s))) :
    Nonempty ((pullback f).obj A ≅ M) := by
  let e := (pullbackPushforwardAdjunction f).homEquiv A M
  obtain ⟨g,rfl⟩ := e.surjective j
  apply iso_by_basis g
  intro p
  obtain ⟨T,_,s,b,U,m,i,t⟩ := h p
  refine ⟨U,m,_,(pull_basis f b).restrict i,?_⟩
  rw [← res_map,← adjoint_value]
  exact t

theorem near_basis (h : RankOne M) (p : X) :
    ∃ U : X.Opens, p ∈ U ∧ ∃ s : Sec M U, Basis M U s := by
  obtain ⟨U,m,⟨e⟩⟩ := (rankOne_iff M).mp h p
  exact ⟨U,m,_,basis_local e.symm (unit_basis U)⟩

end Sections
end ThetaSquare
#print axioms ThetaSquare.Sections.pull_criterion
