import FractionGenerators
import PlaneDifferential

/-! The two partial derivatives generate the unit ideal, so the indicated
basis represents all derivations even over the ramification locus. -/
noncomputable section
open AlgebraicGeometry CategoryTheory TopologicalSpace Opposite
namespace ThetaSquare
namespace Sections
variable {X Y : Scheme.{0}} {M N P Q : X.Modules} {U V W : X.Opens}
variable {K : Type} [Field K] {k : K →+* Ring (⊤ : X.Opens)}
open Polynomial Plane

theorem RelativeD.plane [CharZero K] (d : RelativeD k M)
    (f : K[X]) (φ : A f →+* Ring U) (s : Sec M U)
    (a : ∀ t, φ (base f t) = remap le_top (k t)) (b : Basis M U s)
    (c : IsCoprime f (derivative f)) (r : LocalFractions φ)
    (x : d.app U (φ (px f)) = φ (dxFactor f) • s)
    (y : d.app U (φ (py f)) = φ (dyFactor f) • s) : d.LocalUniversal U := by
  obtain ⟨u,v,t⟩ := pair_coprime f c
  intro N e
  have he := e.along (base f) φ a
  have h := derivative_relation f he
  simp only [Function.comp_apply] at h
  let z := φ u • e.app U (φ (px f)) + φ v • e.app U (φ (py f))
  constructor
  · refine ⟨b.send z,d.factors_of_fractions φ e _ r ?_⟩
    suffices (b.send z).app U le_rfl ∘ d.app U ∘ φ = e.app U ∘ φ from congrFun this
    apply derivative_ext f (d.along_map _ φ a _) he
    · simp only [Function.comp_apply,x,map_smul,Basis.send_applied]
      exact recover_first φ _ _ _ _ t _ _ h
    · simp only [Function.comp_apply,y,map_smul,Basis.send_applied,z]
      rw [add_comm]
      exact recover_first φ v u _ _ ((add_comm _ _).trans t) _ _ h.symm
  · intro V i g l hg hl w
    have p : φ u • d.app U (φ (px f)) + φ v • d.app U (φ (py f)) = s := by
      rw [x,y]
      exact span_pair φ _ _ _ _ t _
    apply On.by_basis g l (b.restrict i) _ V le_rfl w
    rw [← p,res_add,res_smul,res_smul,d.natural,d.natural,
      map_add,map_smul,map_smul,hg,hg,map_add,map_smul,map_smul,hl,hl]

end Sections
end ThetaSquare
#print axioms ThetaSquare.Sections.RelativeD.plane
