import Quaternion

/-! Point maps of polarized abelian varieties. Only maps equipped with
    a dual are used. In particular no pairing on the full divisible
    torsion group is required. -/
namespace ThetaIntersection
open ThetaWitness Lean.Grind
open ThetaCover.Diagram (mapNeg mapZero)

structure Adjoints {I : Type} (V : I → Type) [∀ i, IntModule (V i)] where
  rel : ∀ i j, (V i → V j) → (V j → V i) → Prop
  unique : ∀ {i j f g h}, rel i j f g → rel i j f h → g = h
  swap : ∀ {i j f g}, rel i j f g → rel j i g f
  additive : ∀ {i j f g}, rel i j f g → ∀ x y, f (x+y) = f x + f y
  comp : ∀ {i j k f g u v}, rel i j f g → rel j k u v →
    rel i k (fun x => u (f x)) (fun z => g (v z))
  sum : ∀ {i j f g u v}, rel i j f g → rel i j u v →
    rel i j (fun x => f x + u x) (fun y => g y + v y)
  scale : ∀ {i j f g}, rel i j f g → ∀ n : Int,
    rel i j (fun x => n • f x) (fun y => n • g y)
  one : ∀ i, rel i i (fun x => x) (fun x => x)

namespace Adjoints
variable {I : Type} {V : I → Type} [∀ i, IntModule (V i)] (a : Adjoints V)

theorem transfer {i j : I} {f u : V i → V j} {g v : V j → V i}
    (h : a.rel i j f g) (k : a.rel i j u v) (eq : ∀ x, f x = u x) :
    ∀ y, g y = v y := by
  rw [funext eq] at h
  exact congrFun (a.unique h k)

theorem changeMaps {i j : I} {f u : V i → V j} {g v : V j → V i}
    (h : a.rel i j f g) (left : ∀ x, f x = u x) (right : ∀ x, g x = v x) :
    a.rel i j u v := by
  rw [← funext left,← funext right]
  exact h

end Adjoints

inductive Site where
  | D | E | Z | W | A | B

abbrev fiber (s t : ThetaCover.Diagram) : Site → Type
  | .D => s.D
  | .E => t.D
  | .Z => s.Z
  | .W => t.Z
  | .A => s.A
  | .B => t.A

instance fiberModule (s t : ThetaCover.Diagram) : ∀ i, IntModule (fiber s t i)
  | .D => s.ellGroup
  | .E => t.ellGroup
  | .Z => s.jacGroup
  | .W => t.jacGroup
  | .A => s.ordGroup
  | .B => t.ordGroup

variable {d e : Fin 3} {K H : Triple → Plane → Prop}
variable {s : DeckData d K} {t : DeckData e H}

abbrev Duals (s t : ThetaCover.Diagram) := Adjoints (fiber s t)

/-- The normalized identification between the elliptic factors is an
    isometry. Frobenius has degree p, and the rotation preserves the
    principal polarization. -/
structure Polar (c : Alignment s t) where
  law : Duals s.geom t.geom
  back : t.geom.D → s.geom.D
  identify : law.rel .D .E c.ident back
  undo : Function.LeftInverse back c.ident
  rotate : law.rel .D .D c.rot.alpha (fun x => c.rot.alpha (c.rot.alpha x))
  frob : ∃ f, law.rel .D .D s.ar.pi f ∧ ∀ x, f (s.ar.pi x) = p • x
  source : law.rel .D .Z s.geom.j s.geom.v
  target : law.rel .E .W t.geom.j t.geom.v
  deck : law.rel .Z .Z s.geom.deck (fun z => s.geom.deck (s.geom.deck z))
  deck' : law.rel .W .W t.geom.deck (fun z => t.geom.deck (t.geom.deck z))

namespace Polar
variable {c : Alignment s t} (a : Polar c)
include a

theorem tau : a.law.rel .D .D c.rot.tau (fun x => -c.rot.tau x) := by
  apply a.law.changeMaps (a.law.sum (a.law.sum (a.law.one .D) a.rotate) a.rotate)
  · intro x; rfl
  · intro x
    have eq := c.rot.cyclo x
    change x + c.rot.alpha (c.rot.alpha x) + c.rot.alpha (c.rot.alpha x) =
      -(x + c.rot.alpha x + c.rot.alpha x)
    grind

theorem pi (h : Factors s) (onto : ∀ x, ∃ y, s.ar.pi y = x) :
    a.law.rel .D .D s.ar.pi (fun x => -s.ar.pi x) := by
  obtain ⟨f,hf,eq⟩ := a.frob
  apply a.law.changeMaps hf (fun _ => rfl)
  intro x
  obtain ⟨y,rfl⟩ := onto x
  rw [eq,h.elliptic,AddCommGroup.neg_neg]

theorem mixed (h : Factors s) (onto : ∀ x, ∃ y, s.ar.pi y = x) :
    a.law.rel .D .D (fun x => c.rot.tau (s.ar.pi x)) (fun x => -c.rot.tau (s.ar.pi x)) := by
  apply a.law.changeMaps (a.law.comp (a.pi h onto) a.tau) (fun _ => rfl)
  intro x
  change -s.ar.pi (-c.rot.tau x) = -c.rot.tau (s.ar.pi x)
  rw [mapNeg s.ar.piAdd,AddCommGroup.neg_neg,c.rot.anti]

theorem value (h : Factors s) (onto : ∀ x, ∃ y, s.ar.pi y = x) (q : Q) :
    a.law.rel .D .D (c.rot.value q) (c.rot.value (bar q)) := by
  obtain ⟨i,j,k,l⟩ := q
  apply a.law.changeMaps (a.law.sum (a.law.sum (a.law.sum
    (a.law.scale (a.law.one .D) i) (a.law.scale a.tau j))
    (a.law.scale (a.pi h onto) k)) (a.law.scale (a.mixed h onto) l))
  · intro x; rfl
  · intro x
    change i • x + j • (-c.rot.tau x) + k • (-s.ar.pi x) + l • (-c.rot.tau (s.ar.pi x)) =
      c.rot.value (i,-j,-k,-l) x
    simp only [RotationData.value,IntModule.neg_zsmul,IntModule.zsmul_neg]

theorem srcOne : a.law.rel .D .Z (fun x => s.geom.includeP (x,0))
    (fun z => (s.geom.projectP z).1) := by
  apply a.law.changeMaps (a.law.comp a.source a.deck) _ (fun _ => rfl)
  intro x
  simp only [ThetaCover.Diagram.includeP,ThetaCover.Diagram.theta,mapZero s.geom.jAdd,
    mapZero s.geom.iAdd,mapZero s.geom.deckAdd,AddCommMonoid.add_zero,AddCommMonoid.zero_add]

theorem srcTwo : a.law.rel .D .Z (fun x => s.geom.includeP (0,x))
    (fun z => (s.geom.projectP z).2) := by
  apply a.law.changeMaps (a.law.comp (a.law.comp a.source a.deck) a.deck)
  · intro x
    simp only [ThetaCover.Diagram.includeP,ThetaCover.Diagram.theta,mapZero s.geom.jAdd,
      mapZero s.geom.iAdd,mapZero s.geom.deckAdd,AddCommMonoid.zero_add]
  · intro z
    simp only [ThetaCover.Diagram.projectP,ThetaCover.Diagram.adjoint,s.geom.cycle]

theorem targetColumn (h : Factors s) (onto : ∀ x, ∃ y, s.ar.pi y = x) (q r : Q) :
    a.law.rel .D .W (fun x => t.geom.includeP
      (c.ident (c.rot.value q x),c.ident (c.rot.value r x)))
      (fun z => c.rot.value (bar q) (a.back (t.geom.projectP z).1) +
        c.rot.value (bar r) (a.back (t.geom.projectP z).2)) := by
  have leg := a.law.comp (a.law.comp a.identify a.target) a.deck'
  apply a.law.changeMaps (a.law.sum (a.law.comp (a.value h onto q) leg)
    (a.law.comp (a.value h onto r) (a.law.comp leg a.deck')))
  · intro x
    simp only [ThetaCover.Diagram.includeP,ThetaCover.Diagram.theta,mapZero t.geom.iAdd,
      AddCommMonoid.zero_add]
  · intro z
    simp only [ThetaCover.Diagram.projectP,ThetaCover.Diagram.adjoint,t.geom.cycle]

def pull (z : t.geom.Z) : Points s :=
  (a.back (t.geom.projectP z).1,a.back (t.geom.projectP z).2)

theorem columns (h : Factors s) (onto : ∀ x, ∃ y, s.ar.pi y = x)
    (m : Mat) {F : s.geom.Z → t.geom.Z} {G : t.geom.Z → s.geom.Z}
    (adj : a.law.rel .Z .W F G)
    (incl : ∀ v : Points s, F (s.geom.includeP ((6:Int) • v.1,(6:Int) • v.2)) =
      t.geom.includeP (c.ident (c.rot.act m v).1,c.ident (c.rot.act m v).2))
    (z : t.geom.Z) :
    c.rot.act (star m) (a.pull z) =
      ((6:Int) • (s.geom.projectP (G z)).1,(6:Int) • (s.geom.projectP (G z)).2) := by
  have six := a.law.scale (a.law.one .D) 6
  have left := a.law.comp (a.law.comp six a.srcOne) adj
  have right := a.law.comp (a.law.comp six a.srcTwo) adj
  obtain ⟨i,j,k,l⟩ := m
  apply Prod.ext
  · symm
    apply a.law.transfer left (a.targetColumn h onto i k) _ z
    intro x
    have eq := incl (x,0)
    rw [c.rot.first,IntModule.zsmul_zero] at eq
    exact eq
  · symm
    apply a.law.transfer right (a.targetColumn h onto j l) _ z
    intro x
    have eq := incl (0,x)
    rw [c.rot.second,IntModule.zsmul_zero] at eq
    exact eq

end Polar


#print axioms Adjoints.transfer
#print axioms Adjoints.changeMaps
#print axioms Polar.tau
#print axioms Polar.pi
#print axioms Polar.mixed
#print axioms Polar.value
#print axioms Polar.srcOne
#print axioms Polar.srcTwo
#print axioms Polar.targetColumn
#print axioms Polar.columns

end ThetaIntersection
