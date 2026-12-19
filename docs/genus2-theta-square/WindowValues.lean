import Windows
import ProjectiveGluing

noncomputable section
open AlgebraicGeometry TopologicalSpace CategoryTheory Opposite ThetaSquare.Projective
namespace ThetaSquare.Functions
variable {X : TopCat} {F : Type} [Field F] (L : X → Subring F)
  (η : Generic X) (h : AffineCover (space L η))

def valueAt (V : Opens X) (p : V) :
    Γ((show (spaceScheme L η h).Opens from V).toScheme, ⊤) →+* F where
  toFun s := (show ringOn L (up V ⊤) from s).val ⟨p.val,p,True.intro,rfl⟩
  map_add' _ _ := rfl
  map_mul' _ _ := rfl
  map_one' := rfl
  map_zero' := rfl

theorem value_inj (V : Opens X) (p : V) : Function.Injective (valueAt L η h V p) := by
  intro s t e
  let a : ringOn L (up V ⊤) := s
  let b : ringOn L (up V ⊤) := t
  have eq : a = b := by
    apply Subtype.ext
    funext q
    let r : up V ⊤ := ⟨p.val,p,True.intro,rfl⟩
    exact (a.property.1 q r).trans (e.trans (b.property.1 r q))
  exact eq

variable {R : Type} [CommRing R] [IsDomain R] [Algebra R F] [IsFractionRing R F]
  (U : Opens X) (e : PrimeSpectrum R ≃ₜ U)
  (k : ∀ P, L (e P).val = Chart.localRing F P)

theorem iso_return {Y Z : Scheme.{0}} (f : Y ≅ Z) (s : Γ(Y, ⊤)) :
    f.hom.appTop (f.inv.appTop s) = s := by
  have eq := Scheme.Hom.comp_appTop f.hom f.inv
  rw [f.hom_inv_id] at eq
  exact ConcreteCategory.congr_hom eq.symm s

theorem window_value (a : R) (p : U) :
    valueAt L η h U p ((window L η h U e k).inv.appTop
      ((Scheme.ΓSpecIso (CommRingCat.of R)).inv a)) = algebraMap R F a := by
  let s := (Scheme.ΓSpecIso (CommRingCat.of R)).inv a
  let t : ringOn L (up U ⊤) := (window L η h U e k).inv.appTop s
  have w : chartEquiv L U e k ⊤ t = s := iso_return (window L η h U e k) s
  let P := e.symm p
  have eq := chartEval L U e k ⊤ t
  rw [w] at eq
  exact (t.property.1 ⟨p.val,p,True.intro,rfl⟩ (onOpen U e ⊤ ⟨P,True.intro⟩)).trans
    ((congrArg (fun b => b.val ⟨P,True.intro⟩) eq).symm.trans (spec_eval a P))

omit [IsDomain R] in
theorem coeff_split {S : Scheme.{0}} {A B : S.Opens}
    (d : Spec (CommRingCat.of R) ≅ A.toScheme) (i : B ≤ A) (a : R) :
    coefficients d i a = S.presheaf.map (homOfLE (Scheme.ι_image_homOfLE_le_ι_image i ⊤)).op
      (d.inv.appTop ((Scheme.ΓSpecIso (CommRingCat.of R)).inv a)) := by
  rw [← Scheme.homOfLE_appTop]
  exact ConcreteCategory.congr_hom (Scheme.Hom.comp_appTop (S.homOfLE i) d.inv)
      ((Scheme.ΓSpecIso (CommRingCat.of R)).inv a)

theorem coefficient_value (V : Opens X) (i : V ≤ U) (p : V) (a : R) :
    valueAt L η h V p (coefficients (window L η h U e k) i a) = algebraMap R F a := by
  refine (congrArg (valueAt L η h V p) (coeff_split (window L η h U e k) i a)).trans ?_
  exact window_value L η h U e k a ⟨p.val,i p.property⟩

end ThetaSquare.Functions
