import GeometricChart

/-! An affine integral scheme of finite type over an algebraically
closed field is the spectrum of its evaluated coordinate algebra. -/
noncomputable section
open Filter Topology TopologicalSpace AlgebraicGeometry CategoryTheory
namespace ThetaSquare.Geometric
variable {K : Type} [Field K] {X Y Z : Scheme.{0}}
variable (k : X ⟶ Spec (CommRingCat.of K)) (l : Y ⟶ Spec (CommRingCat.of K))

def allValues : Γ(X, ⊤) →+* functions k where
  toFun s := ⟨fun p => value k p s,s,fun _ => rfl⟩
  map_one' := Subtype.ext (funext fun p => map_one (value k p))
  map_zero' := Subtype.ext (funext fun p => map_zero (value k p))
  map_add' s t := Subtype.ext (funext fun p => map_add (value k p) s t)
  map_mul' s t := Subtype.ext (funext fun p => map_mul (value k p) s t)

variable [IsAlgClosed K] [LocallyOfFiniteType k] [AlgebraicGeometry.IsIntegral X]

def valuesEquiv : Γ(X, ⊤) ≃+* functions k :=
  RingEquiv.ofBijective (allValues k) ⟨fun _ _ e =>
    value_ext k (congrFun (congrArg Subtype.val e)),by
    rintro ⟨_,s,h⟩
    exact ⟨s,Subtype.ext (funext h)⟩⟩

theorem values_domain : IsDomain (functions k) :=
  (valuesEquiv k).symm.injective.isDomain (valuesEquiv k).symm

variable [IsAffine X]

def valuesChart : Spec (CommRingCat.of (functions k)) ≅ X :=
  Scheme.Spec.mapIso (valuesEquiv k).toCommRingCatIso.op ≪≫ X.isoSpec.symm

theorem values_over : (valuesChart k).hom ≫ k = toField K (functions k) := by
  let ρ : Γ(X, ⊤) ⟶ CommRingCat.of (functions k) := CommRingCat.ofHom (allValues k)
  have e : (Scheme.ΓSpecIso (CommRingCat.of K)).inv ≫ k.appTop ≫ ρ =
      CommRingCat.ofHom (algebraMap K (functions k)) := by
    apply CommRingCat.hom_ext
    exact RingHom.ext fun t => Subtype.ext (funext fun p => value_scalar k p t)
  change (Spec.map ρ ≫ X.isoSpec.inv) ≫ k = _
  rw [Category.assoc,← Scheme.isoSpec_inv_naturality,Scheme.isoSpec_Spec_inv,
    ← Spec.map_comp_assoc,← Spec.map_comp,e]

end ThetaSquare.Geometric
#print axioms ThetaSquare.Geometric.values_over
