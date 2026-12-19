import RelativeSurface
import LocalRealization

/-! Field points of schemes over K, with the topology induced by the
underlying scheme. We use the topology of the scheme product when
working with pairs. -/
noncomputable section
open Filter Topology TopologicalSpace AlgebraicGeometry CategoryTheory
open MonoidalCategory CartesianMonoidalCategory SemiCartesianMonoidalCategory
open scoped MonoidalCategory MonObj
open ThetaSquare.Geometric
namespace ThetaSquare.Quintic.KPoints
variable {K : Type} [Field K] {S T A B : OverK K}

def toPoint (S : OverK K) : FieldPoint S ≃ Point S.hom where
  toFun p := ⟨p.left,Over.w p⟩
  invFun t := Over.homMk t.val t.property
  left_inv _ := rfl
  right_inv _ := rfl

def atPoint (p : FieldPoint S) : S.left := place S.hom (toPoint S p)

local instance fieldTopology (S : OverK K) : TopologicalSpace (FieldPoint S) :=
  TopologicalSpace.induced atPoint inferInstance

variable {p : FieldPoint S}

theorem near_iff {P : FieldPoint S → Prop} :
    (∀ᶠ y in 𝓝 p, P y) ↔ ∃ U : S.left.Opens, atPoint p ∈ U ∧
      ∀ y, atPoint y ∈ U → P y := by
  change {y | P y} ∈ 𝓝 p ↔ _
  rw [show 𝓝 p = comap atPoint (𝓝 (atPoint p)) from nhds_induced _ _,mem_comap]
  constructor
  · rintro ⟨W,h,i⟩
    obtain ⟨V,b,v,m⟩ := mem_nhds_iff.mp h
    exact ⟨⟨V,v⟩,m,fun _ e => i (b e)⟩
  rintro ⟨U,m,e⟩
  exact ⟨U,U.isOpen.mem_nhds m,fun {y} => e y⟩

theorem at_continuous (S : OverK K) : Continuous (atPoint (S := S)) :=
  continuous_induced_dom

theorem mem_near {U : S.left.Opens} (h : atPoint p ∈ U) :
    ∀ᶠ q in 𝓝 p, atPoint q ∈ U := near_iff.mpr ⟨_,h,fun _ m => m⟩

theorem at_comp (f : S ⟶ T) (p : FieldPoint S) : atPoint (p ≫ f) = f.left (atPoint p) :=
  rfl

theorem continuous (f : S ⟶ T) : Continuous fun p : FieldPoint S => p ≫ f :=
  continuous_induced_rng.mpr (f.left.continuous.comp (at_continuous _))

def sub (S : OverK K) (U : S.left.Opens) : OverK K := Over.mk (U.ι ≫ S.hom)

def inc (S : OverK K) (U : S.left.Opens) : sub S U ⟶ S := Over.homMk U.ι rfl

theorem mem_inc {U : S.left.Opens} (q : FieldPoint (sub S U)) :
    atPoint (q ≫ inc S U) ∈ U := (show U from atPoint q).property

theorem exists_lift {U : S.left.Opens} (i : atPoint p ∈ U) :
    ∃ q : FieldPoint (sub S U), q ≫ inc S U = p := by
  obtain ⟨q,h⟩ := lift_point S.hom U.ι (toPoint S p) (by rwa [U.range_ι])
  exact ⟨(toPoint (sub S U)).symm q,(toPoint S).injective h⟩

theorem kext [IsAlgClosed K] [LocallyOfFiniteType S.hom] [AlgebraicGeometry.IsReduced S.left]
    [LocallyOfFiniteType T.hom] [IsSeparated T.hom] {f g : S ⟶ T}
    (e : ∀ p : FieldPoint S, p ≫ f = p ≫ g) : f = g := by
  apply Over.OverMorphism.ext
  apply separate S.hom T.hom (Over.w f) (Over.w g)
  intro p
  exact congrArg Over.Hom.left (e ((toPoint S).symm p))

end ThetaSquare.Quintic.KPoints
#print axioms ThetaSquare.Quintic.KPoints.kext
