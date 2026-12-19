import TensorUniversal
import VectorTensor
import ModulePic
noncomputable section
open AlgebraicGeometry TopologicalSpace CategoryTheory Opposite ThetaSquare.Functions
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K) (x y : Patch c)

theorem resClosed : closedRes (stalkRing c) (moduleSection c x) :=
  fun i s => ⟨fun _ _ => s.property.1 _ _,fun p => s.property.2 ⟨p.val,i p.property⟩⟩

def multiply : ModuleData.Pairing (data c x) (data c y) (data c (x+y)) :=
  vectorPair (stalkRing c) (moduleSection c x) (moduleSection c y) (moduleSection c (x+y))
    (resClosed c x) (resClosed c y) (resClosed c (x+y))
    (fun _ s t => ⟨fun p q => congrArg₂ (· * ·) (s.property.1 p q) (t.property.1 p q),
      fun p => product c x y p.val (s.property.2 p) (t.property.2 p)⟩)

def region (u : (FF c)ˣ) : Opens (curve c) :=
  ⟨_,(locus c x u).inter (locus c (-x) (↑u⁻¹))⟩

theorem shift (u : (FF c)ˣ) (p : curve c) (h : p ∈ region c x u) (f : FF c) :
    germ c y p f ↔ germ c (x+y) p (u.val*f) := by
  refine ⟨product c x y p h.1,fun hf => ?_⟩
  have k := product c (-x) (x+y) p h.2 hf
  rw [neg_add_cancel_left,← mul_assoc,Units.inv_mul,one_mul] at k
  exact k

theorem basis_region (u : (FF c)ˣ) (V : Opens (curve c)) (i : V ≤ region c x u) :
    (multiply c x y).BasisAt V := by
  let m : (data c x).obj V := ⟨fun _ => u.val,fun _ _ => rfl,fun p => (i p.property).1⟩
  refine ⟨m,?_,(transport c y (x+y) u V (fun p hp => shift c x y u p (i hp))).bijective⟩
  intro s
  refine ⟨⟨fun p => (↑u⁻¹ : FF c) * s.val p,
    fun p q => congrArg ((↑u⁻¹ : FF c) * ·) (s.property.1 p q),?_⟩,?_⟩
  · intro p
    apply (structure_test c p.val _).mpr
    have h := product c (-x) x p.val (i p.property).2 (s.property.2 p)
    rw [neg_add_cancel] at h
    exact h
  · apply Subtype.ext
    funext p
    change (↑u⁻¹ : FF c) * s.val p * u.val = s.val p
    rw [mul_right_comm,Units.inv_mul,one_mul]

def tensorCover : (multiply c x y).Cover where
  chart p := region c x (basisAt c x p).choose
  center p := (basisAt c x p).choose_spec
  basis _ U i := basis_region c x y _ U i

theorem lineTensor :
    IsTensor (lineModule c x) (lineModule c y) (lineModule c (x+y)) (multiply c x y) :=
  tensor_of_cover (M := lineModule c x) (N := lineModule c y)
    (L := lineModule c (x+y)) (multiply c x y) (tensorCover c x y)

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.lineTensor
