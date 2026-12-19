import MoveScheme
import ModuleConstruction

/-! Sections of a Cartier divisor inside the common field on the surface. -/
noncomputable section
open Filter Topology TopologicalSpace AlgebraicGeometry CategoryTheory ThetaSquare.Affine
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K) [CharZero K] [IsAlgClosed K]
attribute [local instance] jacTopology datumTopology
open Opposite ThetaSquare.Functions

abbrev JOpen := Opens (Surface c)

theorem classical_on {p : Surface c} {U : JOpen c} (hp : p ∈ U) :
    ∃ z ∈ p.locus, classicalPoint c z ∈ U := by
  exact (Set.ext_iff.mp (ZPoint.opens_eq U.isOpen) p).mpr hp

theorem on_classical (U : JOpen c) (r : U → Mer c) (fixed : ∀ p q, r p = r q) :
    r ∈ ringOn (surfaceRing c) U ↔
    ∀ z (hz : classicalPoint c z ∈ U), JGood c z (r ⟨classicalPoint c z,hz⟩) := by
  refine ⟨fun a z hz => ?_,fun a => ⟨fixed,fun p => ?_⟩⟩
  · have e := a.2 ⟨classicalPoint c z,hz⟩
    change _ ∈ surfaceRing c (classicalPoint c z) at e
    rw [surface_classical] at e
    exact e
  obtain ⟨z,u,v⟩ := classical_on c p.property
  exact ⟨z,u,(fixed p ⟨_,v⟩).symm ▸ a z v⟩

def cartierGerm (D : Cartier c) (z : Pic c) (r : Mer c) :=
  JGood c z (localFactor c D z * r)

theorem cartierGerm_zero (D : Cartier c) (z : Pic c) : cartierGerm c D z 0 := by
  rw [cartierGerm,mul_zero]
  exact (rep_zero c z).good c

theorem cartierGerm_plus {D : Cartier c} {z : Pic c} {r s : Mer c}
    (h : cartierGerm c D z r) (k : cartierGerm c D z s) : cartierGerm c D z (r+s) := by
  rw [cartierGerm,mul_add]
  exact JGood.add c h k

theorem cartierGerm_times {D E : Cartier c} {z : Pic c} {r s : Mer c}
    (h : cartierGerm c D z r) (k : cartierGerm c E z s) : cartierGerm c (D*E) z (r*s) := by
  rw [cartierGerm,factor_mul,mul_mul_mul_comm]
  exact JGood.mul c h k

theorem cartierGerm_one (z : Pic c) (r : Mer c) :
    cartierGerm c 1 z r ↔ JGood c z r := by rw [cartierGerm,factor_one,one_mul]

def surfaceSections (D : Cartier c) (U : JOpen c) :
    Submodule (ringOn (surfaceRing c) U) (U → Mer c) where
  carrier := {f | (∀ p q, f p = f q) ∧
    ∀ z (hz : classicalPoint c z ∈ U), cartierGerm c D z (f ⟨classicalPoint c z,hz⟩)}
  zero_mem' := ⟨fun _ _ => rfl,fun z _ => cartierGerm_zero c D z⟩
  add_mem' := by
    intro f g a b
    exact ⟨fun p q => congrArg₂ (· + ·) (a.1 p q) (b.1 p q),
      fun z h => cartierGerm_plus c (a.2 z h) (b.2 z h)⟩
  smul_mem' := by
    intro r f a
    refine ⟨fun p q => congrArg₂ (· * ·) (r.property.1 p q) (a.1 p q),fun z h => ?_⟩
    have b := (on_classical c U _ r.property.1).mp r.property z h
    have e := cartierGerm_times c ((cartierGerm_one c z _).mpr b) (a.2 z h)
    rw [one_mul] at e
    exact e

def surfaceData (D : Cartier c) :
    ModuleData (presheaf (X := SurfaceCat c) (surfaceRing c) ⋙ forget₂ CommRingCat RingCat) :=
  vectorData (X := SurfaceCat c) (surfaceRing c) (surfaceSections c D)
    (fun i s => ⟨fun _ _ => s.property.1 _ _,fun z h => s.property.2 z (i h)⟩)

end ThetaSquare.Quintic
