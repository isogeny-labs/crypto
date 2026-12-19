import MoveField
import SurfaceBase
import FieldIsom

/-! Genuine automorphisms over K for translation and inversion on the surface. -/
noncomputable section
open Filter Topology TopologicalSpace AlgebraicGeometry CategoryTheory ThetaSquare.Affine
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K) [CharZero K] [IsAlgClosed K]
attribute [local instance] jacTopology datumTopology

theorem over_scalars {S : Scheme.{0}} {R : CommRingCat.{0}} (m : S ⟶ S)
    (s : R ⟶ Γ(S, ⊤)) (e : s ≫ m.appTop = s) :
    m ≫ S.toSpecΓ ≫ Spec.map s = S.toSpecΓ ≫ Spec.map s := by
  rw [← Category.assoc,Scheme.toSpecΓ_naturality,Category.assoc,← Spec.map_comp,e]

namespace BiRegular
variable {t : Pic c ≃ₜ Pic c} (h : BiRegular c t)

def iso (h : BiRegular c t) : jacScheme c ≅ jacScheme c :=
  Functions.movedScheme (X := SurfaceCat c) (surfaceRing c) (genericJ c) (affine_surface c)
    (ZPoint.move t) (h.field c) (h.local_iff c)

theorem iso_point (h : BiRegular c t) (z : Pic c) :
    (h.iso c).hom (classicalPoint c z) = classicalPoint c (t z) :=
  ZPoint.move_point t z

theorem iso_base (h : BiRegular c t) : (h.iso c).hom ≫ jacBase c = jacBase c := by
  exact over_scalars (h.iso c).hom (CommRingCat.ofHom (constantsJ c ⊤))
    (ConcreteCategory.hom_ext _ _ fun _ => rfl)

end BiRegular

def translation (x : Pic c) : jacScheme c ≅ jacScheme c := (move_regular c x).iso c
def inversion : jacScheme c ≅ jacScheme c := (reflect_regular c).iso c

theorem translation_apply (x z : Pic c) :
    (translation c x).hom (classicalPoint c z) = classicalPoint c (z+x) :=
  (move_regular c x).iso_point c z

theorem inversion_apply (z : Pic c) :
    (inversion c).hom (classicalPoint c z) = classicalPoint c (-z) :=
  (reflect_regular c).iso_point c z

theorem translation_base (x : Pic c) :
    (translation c x).hom ≫ jacBase c = jacBase c := (move_regular c x).iso_base c

theorem inversion_base :
    (inversion c).hom ≫ jacBase c = jacBase c := (reflect_regular c).iso_base c

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.translation_base
#print axioms ThetaSquare.Quintic.inversion_base
