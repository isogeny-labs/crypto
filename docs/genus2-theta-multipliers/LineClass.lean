import LineFrames

/-! Isomorphism classes, inverse image, tensor product and constant maps. -/
namespace ThetaSections.Line
open Lean.Grind Atlas
noncomputable section
variable {k X Y I J : Type} [Field k] {C : X → Patch k X I} {D : Y → Patch k Y J}
  {f g h : X → k} {x : X}

variable {Z T : Type} {E : Z → Patch k Z T} {r : X → Y} {s : Y → Z}

theorem Map.comp (m : Map C D r) (n : Map D E s) : Map C E (s ∘ r) :=
  fun x => ⟨(m x).source,(m x).near (n _).dom,fun i => (m x).frac ((n _).coord i)⟩

theorem Map.self (d : ∀ x, (C x).dom x) : Map C C id := fun x => identity (d x)

def congruence (C : X → Patch k X I) : Setoid (Frames C) :=
  ⟨Iso, Iso.refl, Iso.symm, Iso.trans⟩

abbrev Pic (C : X → Patch k X I) := Quotient (congruence C)
def cls (F : Frames C) : Pic C := Quotient.mk _ F

theorem same {F G : Frames C} : cls F = cls G ↔ Iso F G :=
  ⟨Quotient.exact,fun h => Quotient.sound (s:=congruence C) (a:=F) (b:=G) h⟩

def back (m : Map C D r) : Pic D → Pic C :=
  Quotient.lift (fun F => cls (pull m F)) fun _ _ h => same.mpr (Iso.pull h m)

def times : Pic C → Pic C → Pic C :=
  Quotient.lift₂ (fun F G => cls (tensor F G)) fun _ _ _ _ a b => same.mpr (Iso.tensor a b)

theorem backComp (m : Map C D r) (n : Map D E s) (L : Pic E) :
    back m (back n L) = back (m.comp n) L := by
  induction L using Quotient.ind with | _ F => rfl

theorem backId (m : Map C C id) (L : Pic C) : back m L = L := by
  induction L using Quotient.ind with | _ F => rfl

theorem backTimes (m : Map C D r) (L M : Pic D) :
    back m (times L M) = times (back m L) (back m M) := by
  induction L using Quotient.ind with
  | _ F => induction M using Quotient.ind with | _ G => rfl

def flat (d : ∀ x, (C x).dom x) : Frames C where
  scale _ _ := 1
  nz _ _ := Ne.symm Field.zero_ne_one
  overlap x := (neighborhood (d x)).mono fun y _ =>
    (UnitAt.one (d y)).eq fun _ => (Field.mul_inv_cancel (Ne.symm Field.zero_ne_one)).symm

def neutral (d : ∀ x, (C x).dom x) : Pic C := cls (flat d)

theorem flatRight (d : ∀ x, (C x).dom x) (L : Pic C) : times L (neutral d) = L := by
  induction L using Quotient.ind with
  | _ F =>
    apply same.mpr
    refine ⟨fun _ => 1,fun _ => Ne.symm Field.zero_ne_one,fun x => (UnitAt.one (d x)).eq ?_⟩
    intro z
    change 1 = 1*F.scale x z * (F.scale x z * 1)⁻¹
    rw [Semiring.mul_one,Semiring.one_mul,Field.mul_inv_cancel (F.nz x z)]

theorem flip (L M : Pic C) : times L M = times M L := by
  induction L using Quotient.ind with
  | _ F =>
    induction M using Quotient.ind with
    | _ G =>
      change cls (tensor F G) = cls (tensor G F)
      have e : tensor F G = tensor G F := by
        unfold tensor
        congr 1
        funext x z
        exact CommSemiring.mul_comm _ _
      rw [e]

theorem flatLeft (d : ∀ x, (C x).dom x) (L : Pic C) : times (neutral d) L = L := by
  rw [flip,flatRight]

theorem constant (d : ∀ x, (C x).dom x) (m : Map C D r)
    (y : Y) (e : ∀ x, r x = y) (L : Pic D) : back m L = neutral d := by
  induction L using Quotient.ind with
  | _ F =>
    apply same.mpr
    refine ⟨fun _ => F.scale y y,fun _ => F.nz y y,fun x => (UnitAt.one (d x)).eq ?_⟩
    intro z
    change 1 = F.scale y y * 1 * (F.scale (r x) (r z))⁻¹
    rw [e,e,Semiring.mul_one,Field.mul_inv_cancel (F.nz y y)]

#print axioms Map.comp
#print axioms Map.self
#print axioms same
#print axioms backComp
#print axioms backId
#print axioms backTimes
#print axioms flatRight
#print axioms flip
#print axioms flatLeft
#print axioms constant
end
end ThetaSections.Line
