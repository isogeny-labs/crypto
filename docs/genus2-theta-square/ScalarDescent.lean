import PoleTest
import SurfaceTopology

/-! A rational function descends as a regular function on any open
where its pullback extends regularly on a surjective irreducible source. -/
noncomputable section
open Filter Topology TopologicalSpace AlgebraicGeometry CategoryTheory ThetaSquare.Affine
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K) [CharZero K] [IsAlgClosed K]
attribute [local instance] jacTopology datumTopology
open ThetaSquare.Geometric
attribute [local instance] placeTopology secondAlgebra
open MonoidalCategory CartesianMonoidalCategory SemiCartesianMonoidalCategory
open scoped MonoidalCategory MonObj
open KPoints
attribute [local instance] fieldTopology
variable {S : OverK K} [LocallyOfFiniteType S.hom] [IrreducibleSpace S.left]
    (π : S ⟶ JObj c)

def project (p : FieldPoint S) := jClass c (p ≫ π)

omit [LocallyOfFiniteType S.hom] [IrreducibleSpace S.left] in
theorem project_continuous : Continuous (project c π) :=
  (class_continuous c).comp (KPoints.continuous π)

theorem project_general (h : Function.Surjective (project c π)) :
    Tendsto (project c π) (gen S) (generalJ c) := by
  apply tendsto_def.mpr
  intro R hr
  obtain ⟨x,m⟩ := (generalJ_iff c).mp (show ∀ᶠ z in generalJ c, z ∈ R from hr)
  obtain ⟨p,rfl⟩ := h x
  exact (KPoints.gen_le p) ((project_continuous c π).continuousAt m)

variable {a : FieldPoint S → K} {r : Mer c} {p : FieldPoint S}

theorem test_pull (h : Function.Surjective (project c π))
    (e : ∀ᶠ q in gen S, a q = jval c (project c π q) r) (u : ScalarAt a p) :
    PoleTest c (project c π p) r := by
  intro s f g v w m
  have t : ∀ᶠ q in gen S, g (project c π q) = f (project c π q) * a q := by
    have i : ∀ᶠ z in generalJ c, JRep c z s f ∧ JRep c z (s*r) g ∧ JGood c z r :=
      (((v.near c).and (w.near c)).filter_mono (gen_le c _)).mp
        ((gen_good c r).mono fun _ j l => ⟨l.1,l.2,j⟩)
    filter_upwards [(project_general c π h).eventually i,e] with q l d
    rw [d]
    exact l.2.1.agree c (l.1.mul c (l.2.2.rep c))
  have a₁ : ScalarAt (fun q => f (project c π q)) p := (v.scalar c rfl).comp π
  have a₂ : ScalarAt (fun q => g (project c π q)) p := (w.scalar c rfl).comp π
  exact (a₂.identical (a₁.mul u) t).trans (by simp [m])

theorem descend_regular (h : Function.Surjective (project c π)) {U : Set (Pic c)}
    (o : IsOpen U) (e : ∀ᶠ q in gen S, a q = jval c (project c π q) r)
    (u : ∀ q, project c π q ∈ U → ScalarAt a q) :
    (∀ z ∈ U, JGood c z r) ∧ ∀ q, project c π q ∈ U → a q = jval c (project c π q) r := by
  have g (z : Pic c) (m : z ∈ U) : JGood c z r := by
    apply pole_test c o _ m
    intro y j
    obtain ⟨x,rfl⟩ := h y
    exact test_pull c π h e (u x j)
  refine ⟨g,fun q k => ?_⟩
  have l := (g _ k).rep c
  exact (u q k).identical ((l.scalar c rfl).comp π) e

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.descend_regular
