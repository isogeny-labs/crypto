import PrimeCharts
import CartierSquare
import Ringed

/-! The underlying space of the Jacobian model, with a ring of regular
rational functions at each point, closed or otherwise. -/
noncomputable section
open Filter Topology TopologicalSpace AlgebraicGeometry CategoryTheory ThetaSquare.Affine
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K) [CharZero K] [IsAlgClosed K]
attribute [local instance] jacTopology datumTopology

abbrev Surface := ZPoint (Pic c)
abbrev SurfaceCat := TopCat.of (Surface c)

def classicalPoint (z : Pic c) : Surface c := ZPoint.point z

theorem classical_locus (z : Pic c) : (classicalPoint c z).locus = {z} := by
  have := closed_points c
  exact ZPoint.point_locus z

def genericJ : Functions.Generic (SurfaceCat c) where
  pt := ⟨Set.univ,(jac_irreducible c).isIrreducible_univ,isClosed_univ⟩
  common U x := by
    obtain ⟨V,_,w⟩ := ZPoint.open_iff.mp U.isOpen
    have g : (x.val : Surface c) ∈ ZPoint.touch V := w.symm ▸ x.property
    obtain ⟨z,_,h⟩ := g
    change _ ∈ (U : Set (Surface c))
    rw [← w]
    exact ⟨z,Set.mem_univ z,h⟩

theorem common_good (p : Surface c) {r s : Mer c}
    (a : ∃ z ∈ p.locus, JGood c z r) (b : ∃ z ∈ p.locus, JGood c z s) :
    ∃ z ∈ p.locus, JGood c z r ∧ JGood c z s :=
  p.irr.isPreirreducible _ _ (good_open c r) (good_open c s) a b

def surfaceRing (p : Surface c) : Subring (Mer c) where
  carrier := {r | ∃ z ∈ p.locus, JGood c z r}
  one_mem' := ⟨_,p.irr.nonempty.choose_spec,(rep_one c _).good c⟩
  zero_mem' := ⟨_,p.irr.nonempty.choose_spec,(rep_zero c _).good c⟩
  add_mem' := by
    intro x y a b
    obtain ⟨z,w,m,n⟩ := common_good c p a b
    exact ⟨z,w,m.add c n⟩
  neg_mem' := by
    rintro _ ⟨z,w,m⟩
    exact ⟨z,w,m.neg c⟩
  mul_mem' := by
    intro x y a b
    obtain ⟨z,w,m,n⟩ := common_good c p a b
    exact ⟨z,w,m.mul c n⟩

theorem mem_surface (p : Surface c) (r : Mer c) :
    r ∈ surfaceRing c p ↔ ∃ z ∈ p.locus, JGood c z r := Iff.rfl

theorem surface_classical (z : Pic c) : surfaceRing c (classicalPoint c z) = jRing c z := by
  ext r
  rw [mem_surface,classical_locus]
  exact Set.exists_mem_singleton

theorem surface_open (r : Mer c) : IsOpen {p : Surface c | r ∈ surfaceRing c p} :=
  ZPoint.open_iff.mpr ⟨_,good_open c r,Set.ext fun p => (mem_surface c p r).symm⟩

def surfaceSpace := Functions.space (X := SurfaceCat c) (surfaceRing c) (genericJ c)

def surfaceChart (b : Pic c) : PrimeSpectrum (datumRing c) → Surface c :=
  ZPoint.push (chart_open c b).continuous ∘ primeHomeo (datumRing c) (datum_points c)

theorem surface_embedding (b : Pic c) : IsOpenEmbedding (surfaceChart c b) :=
  (ZPoint.push_openEmbedding (chart_open c b)).comp
    (primeHomeo (datumRing c) (datum_points c)).isOpenEmbedding

theorem surface_range (b : Pic c) :
    Set.range (surfaceChart c b) = ZPoint.touch {z | Outside c (z+b)} := by
  rw [surfaceChart,(primeHomeo (datumRing c) (datum_points c)).surjective.range_comp,
    ZPoint.push_range (chart_open c b),chart_image]

theorem surface_cover (p : Surface c) : ∃ b, p ∈ Set.range (surfaceChart c b) := by
  obtain ⟨z,m⟩ := p.irr.nonempty
  obtain ⟨b,u⟩ := choose_chart c z
  exact ⟨b,by rw [surface_range]; exact ⟨z,m,u⟩⟩

end ThetaSquare.Quintic
