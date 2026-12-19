import SecondPlane
import StructureMap
import Ground

/-! The structure morphism of the completed curve is smooth. -/
noncomputable section
open AlgebraicGeometry TopologicalSpace CategoryTheory Opposite Polynomial ThetaSquare.Functions
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K)

local instance placeTopology : TopologicalSpace (Place c) := curveTopology c

def baseMap : scheme c ⟶ Spec (CommRingCat.of K) :=
  toField (stalkRing c) (genericPoint c) (cover c) (constants c ⊤)

def firstOpen : (scheme c).Opens :=
  ⟨Set.range (@some (FinitePlace c)),(affineOpen c).isOpen_range⟩

def secondOpen : (scheme c).Opens :=
  ⟨Set.range (toCurve c),(second_embedding c).isOpen_range⟩

def enterFirst : Spec (CommRingCat.of (R c)) ⟶ scheme c :=
  enter (stalkRing c) (genericPoint c) (cover c) (firstOpen c)
    (affineOpen c).isEmbedding.toHomeomorph (fun _ => rfl)

def enterSecond : Spec (CommRingCat.of (second c)) ⟶ scheme c :=
  enter (stalkRing c) (genericPoint c) (cover c) (secondOpen c)
    (second_embedding c).isEmbedding.toHomeomorph (toCurve_ring c)

theorem chart_union : firstOpen c ⊔ secondOpen c = ⊤ := by
  apply top_unique
  intro p _
  cases p with
  | some P => exact Or.inl ⟨P,rfl⟩
  | none => exact Or.inr ⟨_,toCurve_infinity c⟩

theorem first_scalars (a : K) (p : (⊤ : Opens (curve c))) :
    (constants c ⊤ a).val p = algebraMap (R c) (FF c) (algebraMap K (R c) a) := by
  rw [IsScalarTower.algebraMap_apply K K[X] (R c)]
  rfl

theorem second_scalars (a : K) (p : (⊤ : Opens (curve c))) :
    (constants c ⊤ a).val p = algebraMap (second c) (FF c) (scalarChart c a) := rfl

theorem overFirst : enterFirst c ≫ baseMap c =
    Spec.map (CommRingCat.ofHom (algebraMap K (R c))) :=
  enter_over (stalkRing c) (genericPoint c) (cover c) (constants c ⊤) (firstOpen c)
    (affineOpen c).isEmbedding.toHomeomorph (fun _ => rfl) _ (first_scalars c)

theorem overSecond : enterSecond c ≫ baseMap c =
    Spec.map (CommRingCat.ofHom (scalarChart c)) :=
  enter_over (stalkRing c) (genericPoint c) (cover c) (constants c ⊤) (secondOpen c)
    (second_embedding c).isEmbedding.toHomeomorph (toCurve_ring c) _ (second_scalars c)

variable [CharZero K] [IsAlgClosed K]

theorem smoothFirst : Smooth ((firstOpen c).ι ≫ baseMap c) :=
  smooth_open (stalkRing c) (genericPoint c) (cover c) (constants c ⊤) (firstOpen c)
    (affineOpen c).isEmbedding.toHomeomorph (fun _ => rfl) _ (first_scalars c)
    (RingHom.smooth_algebraMap.mpr (affineSmooth c))

theorem smoothSecond : Smooth ((secondOpen c).ι ≫ baseMap c) :=
  smooth_open (stalkRing c) (genericPoint c) (cover c) (constants c ⊤) (secondOpen c)
    (second_embedding c).isEmbedding.toHomeomorph (toCurve_ring c) _ (second_scalars c)
    (secondSmooth c)

theorem schemeSmooth : Smooth (baseMap c) := by
  let U : Bool → (scheme c).Opens := fun b => if b then secondOpen c else firstOpen c
  have cov : iSup U = ⊤ := by
    apply top_unique
    rw [← chart_union c]
    exact sup_le (le_iSup U false) (le_iSup U true)
  refine IsZariskiLocalAtSource.of_iSup_eq_top (P := (show MorphismProperty Scheme.{0} from @Smooth)) U cov ?_
  intro b
  cases b
  · exact smoothFirst c
  · exact smoothSecond c

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.schemeSmooth
