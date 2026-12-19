import Cone
import ProjectiveBase
import ImageCharts
noncomputable section
open AlgebraicGeometry TopologicalSpace CategoryTheory Opposite MvPolynomial ThetaSquare.Projective
namespace ThetaSquare.Quintic
attribute [local instance] MvPolynomial.gradedAlgebra
variable {K : Type} [Field K] (c : Model K)

theorem someCoordinate (z : P4 K) :
    ∃ i : Fin 5, X i ∉ z.asHomogeneousIdeal.toIdeal := by
  let G := homogeneousSubmodule (Fin 5) K
  have cov := Proj.iSup_basicOpen_eq_top' G X (fun i => ⟨1,variable_deg K i⟩) (generate _ _)
  have a : z ∈ ⨆ i : Fin 5, Proj.basicOpen G (X i) := by rw [cov]; exact True.intro
  obtain ⟨i,h⟩ := TopologicalSpace.Opens.mem_iSup.mp a
  exact ⟨i,(Proj.mem_basicOpen G _ _).mp h⟩

theorem cone_cover (z : P4 K) :
    z ∈ patchOpen (X 0) ∨ z ∈ patchOpen (X 3) ∨
    z ∈ patchOpen leftQuad ∨ z ∈ patchOpen rightQuad ∨ z ∈ patchOpen (curveQuad c) := by
  let P := z.asHomogeneousIdeal.toIdeal
  by_contra! miss
  obtain ⟨a,b,l,r,d⟩ := miss
  have mem {p : Forms K} (w : z ∉ patchOpen p) : p ∈ P :=
    by_contra fun h => w ((Proj.mem_basicOpen _ _ _).mpr h)
  have h0 := mem a
  have h3 := mem b
  have e (t : Forms K) {s : Forms K} (h : s ∈ P) : s*t ∈ P := P.mul_mem_right t h
  have h1 : X 1 ∈ P := z.isPrime.mem_of_pow_mem 2
    ((P.sub_mem_iff_left (e (X 2) h0)).mp (mem l))
  have h2 : X 2 ∈ P := z.isPrime.mem_of_pow_mem 2
    ((P.sub_mem_iff_left (e (X 1) h3)).mp (mem r))
  have h4 : X 4 ∈ P := by
    apply z.isPrime.mem_of_pow_mem 2
    refine (P.sub_mem_iff_left ?_).mp (show _ ∈ P from mem d)
    repeat' first | apply P.add_mem | exact e _ h0 | exact e _ h3 | apply P.mul_mem_left
  obtain ⟨i,t⟩ := someCoordinate z
  apply t
  fin_cases i
  · exact h0
  · exact h1
  · exact h2
  · exact h3
  · exact h4

end ThetaSquare.Quintic
