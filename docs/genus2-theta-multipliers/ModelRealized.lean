import ModelExample
import ModelGroup

/-! Line sections in the chord group of the smooth cubic. -/

namespace ThetaWitness.OrdinaryModel.Cubic
open Lean.Grind
noncomputable section
open Classical
variable {k : Type} [Field k] {a b m c x u z y v : k}

/-- The coordinate power map, totalized at infinity. Its degree
    and duality properties are separate obligations. -/
def powerMap : Point a b → Point a b
  | .origin => .origin
  | .aff x y _ => point a b (x^size) (y^size)

variable (h : CurveData a b)

theorem vertical (s : ∀ t, t*t-poly a b x = (t-y)*(t-v)) :
    plus h (point a b x y) (point a b x v) = .origin := by
  have f := s y
  have g := s 0
  have i := s 1
  have e : y*y = poly a b x := by grind
  have j : v = -y := by grind
  rw [j,point_eq e,point_eq (show (-y)*(-y) = poly a b x by grind)]
  exact inverse h (.aff x y e)

theorem oblique (s : ∀ t, poly a b t - line m x y t * line m x y t =
      (t-x)*(t-u)*(t-z)) :
    plus h (plus h (point a b x y) (point a b u (line m x y u)))
      (point a b z (line m x y z)) = .origin := by
  have f : Slice a b m (y-m*x) x u z := by
    apply coefficients h
    intro t
    rw [show m*t+(y-m*x) = line m x y t by unfold line; grind,s]
  have i := s x
  have j := s u
  have g := s z
  have l : line m x y x = y := by unfold line; grind
  have p : y*y = poly a b x := by grind
  have q : line m x y u * line m x y u = poly a b u := by grind
  have r : line m x y z * line m x y z = poly a b z := by grind
  rw [point_eq p,point_eq q,slant h p q f (by grind) (by unfold line; grind),
      show m*z+(y-m*x) = line m x y z by unfold line; grind,point_eq r,
      point_eq (show (-(line m x y z))*(-(line m x y z)) = poly a b z by grind)]
  exact (comm h _ _).trans (inverse h (.aff z _ r))

def sections : letI := group h
    LineSections (powerMap (a:=a) (b:=b)) a b := by
  letI := group h
  exact {
    pt := point a b
    affine := by
      intro x y p
      change point a b x y ≠ .origin
      rw [point_eq (a:=a) (b:=b) p]
      nofun
    inject := by
      intro x y u v p q eq
      rw [point_eq (a:=a) (b:=b) p,point_eq (a:=a) (b:=b) q] at eq
      cases eq
      rfl
    frob := by
      intro x y p
      rw [point_eq (a:=a) (b:=b) p]
      rfl
    vertical := fun _ _ _ s => vertical h s
    oblique := fun _ _ _ _ _ s => oblique h s }

#print axioms powerMap
#print axioms vertical
#print axioms oblique
#print axioms sections
end
end ThetaWitness.OrdinaryModel.Cubic

namespace ThetaWitness.OrdinaryModel.Example.Realized

/-! Specialize to the same curve, group and coordinate map. -/
open Lean.Grind
attribute [local instance] Ring.intCast
noncomputable section
variable {k : Type} [Field k] (h : FieldData k)

theorem data : Cubic.CurveData (h.read curve.A) (h.read curve.B) := by
  have z : h.read (2,0) ≠ 0 := h.nonzero (w:=(819304752,0)) (by decide)
  rw [h.readNum 2,Ring.intCast_ofNat 2] at z
  exact ⟨z,(geometry h).1⟩

abbrev Points := Cubic.Point (h.read curve.A) (h.read curve.B)
local instance pointGroup : IntModule (Points h) := Cubic.group (data h)

def phi : Points h → Points h := Cubic.powerMap
def lines : LineSections (phi h) (h.read curve.A) (h.read curve.B) :=
  Cubic.sections (data h)

variable (d : Degrees (phi h)) {w : k} (square : w*w = h.read curve.D)
include d square

theorem trace : ∀ x, phi h x + d.dual x = (3-2*p) • x :=
  Example.trace h (lines h) d square

theorem both (cap : ∃ f : {x : (Points h) // (7:Int) • x = 0} → Fin 49, Function.Injective f)
    (thirds : ∀ x : (Points h), ∃ y, y+y+y = x) :
    ∃ a : Conjugates (exchange (phi h)), a.P = Axes.proj ∧ a.t = 3 ∧ a.s = -6320350935 ∧
      ∃ u v : Jordan.Seed (exchange (phi h)), u.P = Axes.proj ∧ v.P = Axes.proj ∧ u.x = v.x ∧
        ∀ e w, u.read e w = v.read (-e) (w.2,w.1) :=
  Example.both h (lines h) d square cap thirds

theorem product (cap : ∃ f : {x : (Points h) // (7:Int) • x = 0} → Fin 49, Function.Injective f)
    {A : ThetaSections.Space k (Axes (Points h))} (S : ThetaSections.Square A)
    (L : ThetaIntersection.Adjoints (OrdinarySites (Axes (Points h))))
    (m : SevenFactor.ProductModel A L)
    {v : Axes (Points h) → Axes (Points h)}
    (frob : L.rel () () (exchange (phi h)) v) (norm : ∀ z, v (exchange (phi h) z) = p • z)
    (projection : L.rel () () Axes.proj Axes.proj) :
    ∃ r : SevenFactor (exchange (phi h)), ∃ yes : r.RationalSeven,
      r.P = Axes.proj ∧ r.V = v ∧ L.rel () () (r.U yes) (r.W yes) ∧
      L.rel () () (r.pair yes).lam (fun x => (3:Int) • x - (r.pair yes).lam x) ∧
      Function.Injective (SevenFactor.Image.a : SevenFactor.Image r → Axes (Points h)) ∧
      ThetaSections.Regular A (SevenFactor.Image.space r S)
        (SevenFactor.Image.sectionMap r yes) := by
  exact Example.product h (lines h) d square cap S L m frob norm projection

#print axioms data
#print axioms pointGroup
#print axioms lines
#print axioms trace
#print axioms both
#print axioms product
end
end ThetaWitness.OrdinaryModel.Example.Realized
