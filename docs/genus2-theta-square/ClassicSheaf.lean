import FiberGlobal

/-! Recover the sheaf of a point line by direct image from the
subspace of classical points. -/
noncomputable section
open Filter Topology TopologicalSpace AlgebraicGeometry CategoryTheory
open MonoidalCategory CartesianMonoidalCategory SemiCartesianMonoidalCategory
open scoped MonoidalCategory MonObj
open ThetaSquare.Geometric
namespace ThetaSquare.Quintic.KPoints
variable {K : Type} [Field K] {S T A B : OverK K}
attribute [local instance] fieldTopology
variable {p : FieldPoint S}
open ThetaSquare.Sections Opposite TopCat
namespace PLine
variable (L : PLine S) {U V : S.left.Opens}

abbrev classicalSpace (S : OverK K) := TopCat.of (FieldPoint S)

def toSpace (S : OverK K) : classicalSpace S ⟶ S.left.toPresheafedSpace :=
  TopCat.ofHom ⟨atPoint,at_continuous S⟩

def onPoints : LocalPredicate (fun _ : classicalSpace S => K) where
  pred {W} s := ∀ p ∈ W, ∃ a : FieldPoint S → K, L.RegularAt a p ∧
    ∀ᶠ q in 𝓝 p, ∀ m : q ∈ W, a q = s ⟨q,m⟩
  res i f h p j := by
    obtain ⟨a,b,d⟩ := h p (i.le j)
    exact ⟨a,b,d.mono fun _ e m => e (i.le m)⟩
  locality s h p m := by
    obtain ⟨V,j,i,r⟩ := h ⟨p,m⟩
    obtain ⟨a,b,d⟩ := r p j
    exact ⟨a,b,(d.and (V.isOpen.eventually_mem j)).mono fun _ e _ => e.1 e.2⟩

def onSpace : TopCat.Sheaf (Type) S.left.toPresheafedSpace :=
  (TopCat.Sheaf.pushforward _ (toSpace S)).obj (subsheafToTypes (onPoints L))

abbrev overPoints (U : S.left.Opens) : Opens (classicalSpace S) := (Opens.map (toSpace S)).obj U

def evaluate (U : S.left.Opens) : Sections.Ring U →+* (overPoints (S := S) U → K) :=
  RingHom.pi fun q => openValue S.hom (toPoint S q.val) q.property

local instance action (S : OverK K) (U : S.left.Opens) :
    Module (Sections.Ring U) (overPoints (S := S) U → K) := (evaluate U).toModule

theorem action_apply (r : Sections.Ring U) (s : overPoints (S := S) U → K) (q : overPoints U) :
    (r • s) q = openValue S.hom (toPoint S q.val) q.property r * s q := rfl

theorem scalar_local (r : Sections.Ring U) :
    ∃ a : FieldPoint S → K, (∀ q, atPoint q ∈ U → ScalarAt a q) ∧
      ∀ q (i : atPoint q ∈ U), a q = openValue S.hom (toPoint S q) i r := by
  classical
  let a (q : FieldPoint S) := if i : atPoint q ∈ U then openValue S.hom (toPoint S q) i r else 0
  have d (q : FieldPoint S) (i : atPoint q ∈ U) : a q = openValue S.hom (toPoint S q) i r :=
    dite_eq_left i
  exact ⟨a,fun _ i => ⟨U,i,r,fun p j => (d p j).symm⟩,d⟩

end PLine
end ThetaSquare.Quintic.KPoints
#print axioms ThetaSquare.Quintic.KPoints.PLine.scalar_local
