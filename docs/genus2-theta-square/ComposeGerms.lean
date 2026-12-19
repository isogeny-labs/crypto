import PointGerms

/-! Composition, group operations, and continuity at a point for maps
locally represented by scheme morphisms. -/
noncomputable section
open Filter Topology TopologicalSpace AlgebraicGeometry CategoryTheory
open MonoidalCategory CartesianMonoidalCategory SemiCartesianMonoidalCategory
open scoped MonoidalCategory MonObj
open ThetaSquare.Geometric
namespace ThetaSquare.Quintic.KPoints
variable {K : Type} [Field K] {S T A B : OverK K}
attribute [local instance] fieldTopology
variable {p : FieldPoint S} {F : FieldPoint S → FieldPoint T} {G : FieldPoint S → FieldPoint A}

local instance inc_open (S : OverK K) (U : S.left.Opens) :
    IsOpenImmersion (inc S U).left := inferInstanceAs (IsOpenImmersion U.ι)

def restrict (f : S ⟶ T) (V : T.left.Opens) :
    sub S (f.left ⁻¹ᵁ V) ⟶ sub T V :=
  Over.homMk (f.left.resLE V _ le_rfl) (by
    change _ ≫ (V.ι ≫ T.hom) = (f.left ⁻¹ᵁ V).ι ≫ S.hom
    rw [← Category.assoc,Scheme.Hom.resLE_comp_ι,Category.assoc,Over.w])

theorem restrict_inc (f : S ⟶ T) (V : T.left.Opens) :
    restrict f V ≫ inc T V = inc S (f.left ⁻¹ᵁ V) ≫ f :=
  Over.OverMorphism.ext (Scheme.Hom.resLE_comp_ι f.left _)

theorem MapAt.comp {H : FieldPoint T → FieldPoint A}
    (g : MapAt H (F p)) (h : MapAt F p) : MapAt (fun q => H (F q)) p := by
  obtain ⟨U,m,f,j⟩ := h
  obtain ⟨V,n,k,d⟩ := g
  obtain ⟨q,rfl⟩ := exists_lift m
  rw [← j] at n
  let W := f.left ⁻¹ᵁ V
  have w : atPoint q ∈ W := n
  obtain ⟨r,rfl⟩ := exists_lift w
  have : IsOpenImmersion (inc (sub S U) W ≫ inc S U).left :=
    inferInstanceAs (IsOpenImmersion ((inc (sub S U) W).left ≫ (inc S U).left))
  apply map_from_open (inc (sub S U) W ≫ inc S U) ⟨atPoint r,rfl⟩ (restrict f V ≫ k)
  intro z
  rw [← Category.assoc,d,Category.assoc,restrict_inc,← Category.assoc,j,Category.assoc]

theorem MapAt.post (g : MapAt F p) (f : T ⟶ A) :
    MapAt (fun q => F q ≫ f) p := (map_hom f _).comp g

theorem MapAt.pre {H : FieldPoint T → FieldPoint A} (f : S ⟶ T)
    (g : MapAt H (p ≫ f)) : MapAt (fun q => H (q ≫ f)) p := g.comp (map_hom f p)

theorem map_const (t : FieldPoint T) (p : FieldPoint S) : MapAt (fun _ => t) p := by
  apply (map_hom (toUnit S ≫ t) p).congr
  exact Eventually.of_forall fun q => by simp

theorem MapAt.mul [GrpObj T] {H : FieldPoint S → FieldPoint T}
    (h : MapAt F p) (k : MapAt H p) : MapAt (fun q => F q * H q) p :=
  (h.pair k).post MonObj.mul

theorem MapAt.inv [GrpObj T] (h : MapAt F p) : MapAt (fun q => (F q)⁻¹) p :=
  h.post GrpObj.inv

theorem MapAt.div [GrpObj T] {H : FieldPoint S → FieldPoint T}
    (h : MapAt F p) (k : MapAt H p) : MapAt (fun q => F q / H q) p := by
  simp only [div_eq_mul_inv]
  exact h.mul k.inv

theorem MapAt.tendsto (h : MapAt F p) : Tendsto F (𝓝 p) (𝓝 (F p)) := by
  obtain ⟨U,m,f,j⟩ := h
  obtain ⟨q,rfl⟩ := exists_lift m
  apply tendsto_def.mpr
  intro R hr
  obtain ⟨V,n,b⟩ := near_iff.mp (show ∀ᶠ t in 𝓝 (F _), t ∈ R from hr)
  rw [← j] at n
  let W := f.left ⁻¹ᵁ V
  change ∀ᶠ t in 𝓝 (q ≫ inc S U), F t ∈ R
  let L : S.left.Opens := ⟨(inc S U).left '' W,
    (inc S U).left.isOpenEmbedding.isOpenMap _ W.isOpen⟩
  apply near_iff.mpr
  refine ⟨L,⟨atPoint q,n,rfl⟩,?_⟩
  rintro t ⟨y,hy,e⟩
  obtain ⟨z,rfl⟩ := exists_lift (p := t) (U := U) (by
    rw [← e]
    exact (show U from y).property)
  have a : y = atPoint z := (inc S U).left.isOpenEmbedding.injective e
  subst y
  rw [← j]
  exact b _ hy

end ThetaSquare.Quintic.KPoints
#print axioms ThetaSquare.Quintic.KPoints.MapAt.comp
