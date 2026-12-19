import Mathlib.AlgebraicGeometry.StructureSheaf
import Mathlib.RingTheory.Localization.FractionRing

/-!
A domain's affine structure sheaf in a fixed fraction field. The section
model uses functions on the open, so it also handles the empty open.
-/
noncomputable section
open AlgebraicGeometry TopologicalSpace CategoryTheory Opposite
open scoped nonZeroDivisors
namespace ThetaSquare

namespace Functions
variable {X : Type} [TopologicalSpace X] {F : Type} [Field F] (L : X → Subring F)

def ringOn (U : Opens X) : Subring (U → F) where
  carrier := {f | (∀ x y, f x = f y) ∧ ∀ x, f x ∈ L x.val}
  zero_mem' := ⟨fun _ _ => rfl,fun x => (L x.val).zero_mem⟩
  one_mem' := ⟨fun _ _ => rfl,fun x => (L x.val).one_mem⟩
  add_mem' := by
    intro f g h k
    exact ⟨fun x y => congrArg₂ (· + ·) (h.1 x y) (k.1 x y),
      fun x => (L x.val).add_mem (h.2 x) (k.2 x)⟩
  mul_mem' := by
    intro f g h k
    exact ⟨fun x y => congrArg₂ (· * ·) (h.1 x y) (k.1 x y),
      fun x => (L x.val).mul_mem (h.2 x) (k.2 x)⟩
  neg_mem' := by
    intro f h
    exact ⟨fun x y => congrArg Neg.neg (h.1 x y),fun x => (L x.val).neg_mem (h.2 x)⟩

def restrict {U V : Opens X} (i : V ≤ U) : ringOn L U →+* ringOn L V where
  toFun f := ⟨fun x => f.val ⟨x.val,i x.property⟩,fun _ _ => f.property.1 _ _,
    fun x => f.property.2 ⟨x.val,i x.property⟩⟩
  map_zero' := rfl
  map_one' := rfl
  map_add' _ _ := rfl
  map_mul' _ _ := rfl

end Functions

namespace Chart
variable {R : Type} [CommRing R] [IsDomain R]
variable (F : Type) [Field F] [Algebra R F] [IsFractionRing R F]
variable (P : PrimeSpectrum R)

theorem denom_ne (b : P.asIdeal.primeCompl) : algebraMap R F b.val ≠ 0 := by
  apply IsFractionRing.to_map_ne_zero_of_mem_nonZeroDivisors
  exact mem_nonZeroDivisors_iff_ne_zero.mpr (fun e => b.property (e.symm ▸ P.asIdeal.zero_mem))

def embed : Localization P.asIdeal.primeCompl →+* F :=
  IsLocalization.lift (fun b => isUnit_iff_ne_zero.mpr (denom_ne F P b))

theorem embed_mk (a : R) (b : P.asIdeal.primeCompl) :
    embed F P (LocalizedModule.mk a b) = algebraMap R F a / algebraMap R F b.val := by
  change embed F P (Localization.mk a b) = _
  rw [Localization.mk_eq_mk'_apply,embed,IsLocalization.lift_mk'_spec,
    mul_div_cancel₀ _ (denom_ne F P b)]

theorem injective : Function.Injective (embed F P) := by
  unfold embed
  apply (IsLocalization.lift_injective_iff _).mpr
  intro a b
  rw [(IsFractionRing.injective R F).eq_iff]
  exact (IsLocalization.injective (Localization P.asIdeal.primeCompl)
    (show P.asIdeal.primeCompl ≤ R⁰ from fun b h =>
      mem_nonZeroDivisors_iff_ne_zero.mpr (fun e => h (e.symm ▸ P.asIdeal.zero_mem)))).eq_iff

def localRing : Subring F := (embed F P).range

theorem regular_iff (f : F) :
    f ∈ localRing F P ↔ ∃ a b : R, b ∉ P.asIdeal ∧ f = algebraMap R F a / algebraMap R F b := by
  constructor
  · rintro ⟨x,rfl⟩
    induction x using LocalizedModule.induction_on with
    | _ a b => exact ⟨a,b.val,b.property,embed_mk F P a b⟩
  · rintro ⟨a,b,hb,rfl⟩
    exact ⟨_,embed_mk F P a ⟨b,hb⟩⟩

open Functions
abbrev Sec (U : Opens (PrimeSpectrum.Top R)) := (structureSheafInType R R).obj.obj (op U)

variable (U : Opens (PrimeSpectrum.Top R))

theorem toGeneric (s : Sec U) (x : U) :
    ∃ h : (⊥ : PrimeSpectrum R) ∈ U,
      embed F x.val (s.val x) = embed F (⊥ : PrimeSpectrum R) (s.val ⟨(⊥ : PrimeSpectrum R),h⟩) := by
  obtain ⟨V,hx,i,a,b,e⟩ := s.property x
  have ht : (⊥ : PrimeSpectrum R) ∈ V :=
    ((PrimeSpectrum.le_iff_specializes _ x.val).mp bot_le).mem_open V.isOpen hx
  obtain ⟨hb,eb⟩ := e ⟨x.val,hx⟩
  obtain ⟨ht',et⟩ := e ⟨(⊥ : PrimeSpectrum R),ht⟩
  refine ⟨i.le ht,?_⟩
  change embed F x.val (s.val (i ⟨x.val,hx⟩)) =
    embed F (⊥ : PrimeSpectrum R) (s.val (i ⟨(⊥ : PrimeSpectrum R),ht⟩))
  change s.val (i ⟨x.val,hx⟩) = LocalizedModule.mk a ⟨b,hb⟩ at eb
  change s.val (i ⟨(⊥ : PrimeSpectrum R),ht⟩) = LocalizedModule.mk a ⟨b,ht'⟩ at et
  rw [eb,et,embed_mk,embed_mk]

def evaluate : Sec U →+* ringOn (localRing (R := R) F) U where
  toFun s := ⟨fun x => embed F x.val (s.val x),by
    intro x y
    obtain ⟨_,hx⟩ := toGeneric F U s x
    obtain ⟨_,hy⟩ := toGeneric F U s y
    exact hx.trans hy.symm,fun x => ⟨s.val x,rfl⟩⟩
  map_one' := Subtype.ext (funext fun x => map_one (embed F x.val))
  map_zero' := Subtype.ext (funext fun x => map_zero (embed F x.val))
  map_mul' s t := Subtype.ext (funext fun x => map_mul (embed F x.val) (s.val x) (t.val x))
  map_add' s t := Subtype.ext (funext fun x => map_add (embed F x.val) (s.val x) (t.val x))

theorem onto : Function.Surjective (evaluate F U) := by
  intro f
  choose v hv using (show ∀ x : U, ∃ z, embed F x.val z = f.val x from f.property.2)
  refine ⟨⟨v,?_⟩,Subtype.ext (funext hv)⟩
  intro x
  obtain ⟨a,b,hb,e⟩ := (regular_iff F x.val (f.val x)).mp (f.property.2 x)
  let V := U ⊓ PrimeSpectrum.basicOpen b
  refine ⟨V,⟨x.property,hb⟩,homOfLE inf_le_left,a,b,fun y => ⟨y.property.2,?_⟩⟩
  apply injective F y.val
  change embed F y.val (v ⟨y.val,y.property.1⟩) =
    embed F y.val (LocalizedModule.mk a ⟨b,y.property.2⟩)
  exact (hv ⟨y.val,y.property.1⟩).trans ((f.property.1 _ x).trans
    (e.trans (embed_mk F y.val a ⟨b,y.property.2⟩).symm))

def equivalence : Sec U ≃+* ringOn (localRing (R := R) F) U :=
  RingEquiv.ofBijective (evaluate F U) ⟨by
    intro s t e
    apply Subtype.ext
    funext x
    exact injective F x.val (congrArg (fun f => f.val x) e),onto F U⟩

theorem natural {V : Opens (PrimeSpectrum.Top R)} (i : V ⟶ U) (s : Sec U) :
    equivalence F V ((structureSheafInType R R).obj.map i.op s) =
      restrict (localRing F) i.le (equivalence F U s) := rfl

end Chart
end ThetaSquare
#print axioms ThetaSquare.Chart.equivalence
#print axioms ThetaSquare.Chart.natural
