import ScalarProduct

/-! Fix a nonzero basis in each individual fiber, with no regularity
    required of that choice. A local generator at x has coordinate F x y
    in the chosen basis at y. Only ratios of generators must be regular.
    Entries away from the domain of a generator are arbitrary nonzeros. -/
namespace ThetaSections.Line
open Lean.Grind Atlas
noncomputable section
variable {k X Y I J : Type} [Field k] {C : X → Patch k X I} {D : Y → Patch k Y J}
  {f g h : X → k} {x : X}

def UnitAt (C : X → Patch k X I) (x : X) (f : X → k) := Frac (C x) x f ∧ f x ≠ 0

theorem UnitAt.one (d : (C x).dom x) : UnitAt C x (fun _ => 1) :=
  ⟨(Poly.const _).frac d,Ne.symm Field.zero_ne_one⟩

theorem UnitAt.mul (p : UnitAt C x f) (q : UnitAt C x g) :
    UnitAt C x (fun y => f y*g y) :=
  ⟨p.1.mul q.1,nonzeroMul.mpr ⟨p.2,q.2⟩⟩

theorem UnitAt.inv (p : UnitAt C x f) : UnitAt C x (fun y => (f y)⁻¹) :=
  ⟨p.1.inv p.2,fun z => p.2 (Field.inv_eq_zero_iff.mp z)⟩

theorem UnitAt.eq (p : UnitAt C x f) (e : ∀ y, f y = g y) : UnitAt C x g :=
  funext e ▸ p

theorem UnitAt.pull {h' : Y → k} {r : X → Y} (m : LocalMap (C x) x (D (r x)) r)
    (p : UnitAt D (r x) h') : UnitAt C x (h' ∘ r) := ⟨m.frac p.1,p.2⟩

structure Frames (C : X → Patch k X I) where
  scale : X → X → k
  nz : ∀ x y, scale x y ≠ 0
  overlap : ∀ x, Near (C x) x (fun y =>
    UnitAt C y (fun z => scale x z * (scale y z)⁻¹))

variable {F G L : Frames C}

/-- A fiberwise change of basis, regular in the two local generators. -/
def Iso (F G : Frames C) : Prop :=
  ∃ b : X → k, (∀ z, b z ≠ 0) ∧ ∀ x, UnitAt C x
    (fun z => b z * G.scale x z * (F.scale x z)⁻¹)

theorem ratioMul {a b c d : k} (u : b ≠ 0) (v : d ≠ 0) :
    a*b⁻¹*(c*d⁻¹) = a*c*(b*d)⁻¹ := by
  have := Field.mul_inv_cancel (nonzeroMul.mpr ⟨u,v⟩)
  have := Field.mul_inv_cancel u
  have := Field.mul_inv_cancel v
  grind

theorem Iso.refl (F : Frames C) : Iso F F := by
  refine ⟨fun _ => 1,fun _ => Ne.symm Field.zero_ne_one,fun x => ?_⟩
  have d := (F.overlap x).here
  exact d.eq fun z => by rw [Semiring.one_mul]

theorem Iso.symm (a : Iso F G) : Iso G F := by
  obtain ⟨b,n,h⟩ := a
  refine ⟨fun z => (b z)⁻¹,fun z e => n z (Field.inv_eq_zero_iff.mp e),fun x =>
    (h x).inv.eq fun z => ?_⟩
  have := Field.mul_inv_cancel (n z)
  have := Field.mul_inv_cancel (F.nz x z)
  have := Field.mul_inv_cancel (G.nz x z)
  have w := Field.mul_inv_cancel (nonzeroMul.mpr ⟨nonzeroMul.mpr ⟨n z,G.nz x z⟩,
    show (F.scale x z)⁻¹ ≠ 0 from fun e => F.nz x z (Field.inv_eq_zero_iff.mp e)⟩)
  grind

theorem Iso.trans (a : Iso F G) (b : Iso G L) : Iso F L := by
  obtain ⟨f,m,h⟩ := a
  obtain ⟨g,n,j⟩ := b
  refine ⟨fun z => f z*g z,fun z => nonzeroMul.mpr ⟨m z,n z⟩,fun x =>
    ((h x).mul (j x)).eq fun z => ?_⟩
  have := Field.mul_inv_cancel (G.nz x z)
  grind

def tensor (F G : Frames C) : Frames C where
  scale x y := F.scale x y * G.scale x y
  nz x y := nonzeroMul.mpr ⟨F.nz x y,G.nz x y⟩
  overlap x := ((F.overlap x).both (G.overlap x)).mono fun y p =>
    (p.1.mul p.2).eq fun z => ratioMul (F.nz y z) (G.nz y z)

theorem Iso.tensor {M : Frames C} (a : Iso F G) (b : Iso L M) :
    Iso (Line.tensor F L) (Line.tensor G M) := by
  obtain ⟨f,m,h⟩ := a
  obtain ⟨g,n,j⟩ := b
  refine ⟨fun z => f z*g z,fun z => nonzeroMul.mpr ⟨m z,n z⟩,fun x =>
    ((h x).mul (j x)).eq fun z => ?_⟩
  dsimp only [Line.tensor]
  rw [ratioMul (F.nz x z) (L.nz x z)]
  grind

def Map (C : X → Patch k X I) (D : Y → Patch k Y J) (r : X → Y) :=
  ∀ x, LocalMap (C x) x (D (r x)) r

variable {r : X → Y}

def pull (m : Map C D r) (F : Frames D) : Frames C where
  scale x z := F.scale (r x) (r z)
  nz x z := F.nz (r x) (r z)
  overlap x := ((m x).near (F.overlap (r x))).mono fun y h => UnitAt.pull (m y) h

theorem Iso.pull {U V : Frames D} (e : Iso U V) (m : Map C D r) :
    Iso (Line.pull m U) (Line.pull m V) := by
  obtain ⟨b,n,h⟩ := e
  exact ⟨b ∘ r,fun _ => n _,fun x => UnitAt.pull (m x) (h _)⟩

#print axioms UnitAt.one
#print axioms UnitAt.mul
#print axioms UnitAt.inv
#print axioms UnitAt.eq
#print axioms UnitAt.pull
#print axioms ratioMul
#print axioms Iso.refl
#print axioms Iso.symm
#print axioms Iso.trans
#print axioms Iso.tensor
#print axioms Iso.pull
end
end ThetaSections.Line
