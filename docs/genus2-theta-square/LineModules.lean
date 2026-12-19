import CurveScheme
import ModuleConstruction

/-! Divisor data on the completed curve as modules over its structure sheaf. -/
noncomputable section
open AlgebraicGeometry TopologicalSpace CategoryTheory Opposite ThetaSquare.Functions
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K)

theorem zero_germ (x : Patch c) (p : Place c) : germ c x p 0 := by
  cases p with
  | some P => exact (onAffine (patch_local x)).fiber P |>.zero_mem
  | none => rw [atW,map_zero]; exact zero_le

theorem add_germ (x : Patch c) (p : Place c) (f g : FF c)
    (h : germ c x p f) (k : germ c x p g) : germ c x p (f+g) := by
  cases p with
  | some P => exact ((onAffine (patch_local x)).fiber P).add_mem h k
  | none =>
    change parameter c ^ x.2 * (f+g) ∈ atWring c
    rw [mul_add]
    exact (atWring c).add_mem h k

def moduleSection (x : Patch c) (U : Opens (curve c)) :
    Submodule (ringOn (stalkRing c) U) (U → FF c) where
  carrier := {f | (∀ p q, f p = f q) ∧ ∀ p, germ c x p.val (f p)}
  zero_mem' := ⟨fun _ _ => rfl,fun _ => zero_germ c x _⟩
  add_mem' := by
    intro f g h k
    exact ⟨fun p q => congrArg₂ (· + ·) (h.1 p q) (k.1 p q),fun p =>
      add_germ c x p.val _ _ (h.2 p) (k.2 p)⟩
  smul_mem' := by
    intro r f hf
    refine ⟨fun p q => congrArg₂ (· * ·) (r.property.1 p q) (hf.1 p q),fun p => ?_⟩
    have h := product c 0 x p.val ((structure_test c p.val _).mp (r.property.2 p)) (hf.2 p)
    rw [zero_add] at h
    exact h

def data (x : Patch c) : ModuleData (presheaf (stalkRing c) ⋙ forget₂ CommRingCat RingCat) :=
  vectorData (stalkRing c) (moduleSection c x)
    (fun i s => ⟨fun _ _ => s.property.1 _ _,fun p => s.property.2 ⟨p.val,i p.property⟩⟩)

def modulePresheaf (x : Patch c) : (scheme c).PresheafOfModules :=
  (data c x).toPresheaf

def moduleUnderlying (x : Patch c) :
    (modulePresheaf c x).presheaf ⋙ forget Ab ≅
      (divisorSheaf c x.1.toMul.val x.2).obj :=
  NatIso.ofComponents (fun _ => Iso.refl _) (by intros; rfl)

def lineModule (x : Patch c) : (scheme c).Modules where
  val := modulePresheaf c x
  isSheaf := (TopCat.Presheaf.isSheaf_iff_isSheaf_comp _ _).mpr
    (TopCat.Presheaf.isSheaf_of_iso (moduleUnderlying c x).symm
      (divisorSheaf c x.1.toMul.val x.2).property)

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.lineModule
