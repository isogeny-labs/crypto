import SectionResidue
import RationalPoints
import SurfaceSections

/-! Classical values of rational representatives agree with scheme-theoretic evaluation. -/
noncomputable section
open Filter Topology TopologicalSpace AlgebraicGeometry CategoryTheory ThetaSquare.Affine
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K) [CharZero K] [IsAlgClosed K]
attribute [local instance] jacTopology datumTopology
open ThetaSquare.Geometric

def jEval {U : (jacScheme c).Opens} (z : Pic c) (h : classicalPoint c z ∈ U) :
    Γ(jacScheme c, U) →+* K :=
  openValue (jacBase c) (rationalPoint c z)
    (show place _ (rationalPoint c z) ∈ U by
      rw [show place _ (rationalPoint c z) = _ from rational_apply c z]
      exact h)

theorem jEval_const {U : (jacScheme c).Opens} (z : Pic c) (h : classicalPoint c z ∈ U) (r : K) :
    jEval c z h (constantsJ c U r) = r :=
  Functions.open_const (X := SurfaceCat c) (surfaceRing c) (genericJ c) (affine_surface c)
    (constantsJ c ⊤) (U := U) (rationalPoint c z) (by
      change place (jacBase c) _ ∈ U
      rw [show place _ (rationalPoint c z) = _ from rational_apply c z]
      exact h) r

theorem jEval_unit {U : (jacScheme c).Opens} (z : Pic c) (h : classicalPoint c z ∈ U)
    (s : Functions.ringOn (surfaceRing c) U) (n : jEval c z h s ≠ 0) :
    JUnit c z (s.val ⟨_,h⟩) := by
  have t : place (jacBase c) (rationalPoint c z) = classicalPoint c z := rational_apply c z
  have m : place (jacBase c) (rationalPoint c z) ∈ U := t.symm ▸ h
  have a : Chart.UnitAt (surfaceRing c (place (jacBase c) (rationalPoint c z)))
      (s.val ⟨_,m⟩) :=
    Functions.open_nonzero (X := SurfaceCat c) (surfaceRing c) (genericJ c) (affine_surface c)
      (constantsJ c ⊤) (rationalPoint c z) m s n
  rw [s.property.1 _ ⟨_,h⟩,t,surface_classical] at a
  exact ⟨a.1,(on_classical c U _ s.property.1).mp s.property z h,a.2⟩

theorem jEval_rep {U : (jacScheme c).Opens} {z : Pic c} (h : classicalPoint c z ∈ U)
    (s : Functions.ringOn (surfaceRing c) U) {f : Pic c → K}
    (a : JRep c z (s.val ⟨_,h⟩) f) : jEval c z h s = f z := by
  by_contra n
  let t : Γ(jacScheme c, U) := s
  let a₀ : Γ(jacScheme c, U) := constantsJ c U (f z)
  have k : jEval c z h a₀ = f z := jEval_const c z h (f z)
  have w := jEval_unit c z h (show Γ(jacScheme c, U) from t - a₀)
    (by rw [map_sub,k]; exact sub_ne_zero.mpr n)
  exact ((a.sub c (rep_const c z (f z))).unit_iff c).mp w (sub_self _)

def surfaceFunction {U : (jacScheme c).Opens} (r : Mer c)
    (h : ∀ z, classicalPoint c z ∈ U → JGood c z r) : Γ(jacScheme c, U) :=
  (⟨fun _ => r,(on_classical c U _ (fun _ _ => rfl)).mpr h⟩ :
    Functions.ringOn (surfaceRing c) U)

theorem surface_neighborhood {z : Pic c} {P : Pic c → Prop}
    (h : ∀ᶠ w in 𝓝 z, P w) :
    ∃ U : (jacScheme c).Opens, classicalPoint c z ∈ U ∧
      ∀ w, classicalPoint c w ∈ U → P w := by
  obtain ⟨V,m,o',u⟩ := mem_nhds_iff.mp h
  refine ⟨⟨ZPoint.touch V,ZPoint.open_touch o'⟩,⟨z,by rw [classical_locus]; rfl,u⟩,?_⟩
  rintro w ⟨x,v,d⟩
  rw [classical_locus] at v
  exact (Set.mem_singleton_iff.mp v) ▸ m d

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.jEval_rep
