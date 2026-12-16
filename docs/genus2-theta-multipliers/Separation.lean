import Bridge
namespace ThetaIntersection
open ThetaWitness Lean.Grind
open ThetaCover.Diagram

variable {d e : Fin 3} {K H : Triple → Plane → Prop} {s : DeckData d K} {t : DeckData e H}

/-- Two polynomials without denominators. They are complementary up to
    multiplication by three and the square of Frobenius. -/
def shift {X : Type} [IntModule X] (F : X → X) (x : X) := F (F x) + p • x
def ordOp {X : Type} [IntModule X] (F : X → X) (x : X) := shift F (shift F x)
def prymOp {X : Type} [IntModule X] (F : X → X) (x : X) :=
  F (F (x+x+x)) - ordOp F x

theorem scaleNat {X Y : Type} [IntModule X] [IntModule Y]
    {f : X → Y} (add : ∀ x y, f (x+y) = f x + f y) (n : Nat) (x : X) :
    f ((n : Int) • x) = (n : Int) • f x := by
  induction n with
  | zero => simp only [Int.natCast_zero,IntModule.zero_zsmul,mapZero add]
  | succ n ih =>
    simp only [Int.natCast_add,Int.natCast_one,IntModule.add_zsmul,IntModule.one_zsmul,add,ih]

theorem mapShift {X Y : Type} [IntModule X] [IntModule Y]
    {F : X → X} {G : Y → Y} {f : X → Y}
    (add : ∀ x y, f (x+y) = f x + f y) (comm : ∀ x, G (f x) = f (F x)) (x : X) :
    f (shift F x) = shift G (f x) := by
  have e : f (p • x) = p • f x := scaleNat add p.toNat x
  rw [shift,shift,add,e,comm,comm]

structure Factors (s : DeckData d K) where
  hd : d ≠ 0
  S : s.geom.A → s.geom.A
  add : ∀ x y, S (x+y) = S x + S y
  square : ∀ x, S (S x) = x+x+x
  trace : ∀ a, shift s.ar.FA a = S (s.ar.FA a)
  commute : ∀ a, s.ar.FA (S a) = S (s.ar.FA a)
  elliptic : ∀ b, s.ar.pi (s.ar.pi b) = -(p • b)

namespace Factors
variable (r : Factors s)
include r

theorem ordinary (a : s.geom.A) : ordOp s.ar.F (s.geom.i a) =
    s.geom.i (s.ar.FA (s.ar.FA (a+a+a))) := by
  unfold ordOp
  rw [← mapShift s.geom.iAdd s.ar.pullI,← mapShift s.geom.iAdd s.ar.pullI,
    r.trace,r.trace,r.commute,r.square]
  simp only [s.ar.faAdd]

theorem piSquare (x y : s.geom.D) :
    s.ar.F (s.ar.F (s.geom.includeP (x,y))) =
      s.geom.includeP (s.ar.pi (s.ar.pi x),s.ar.pi (s.ar.pi y)) := by
  have cases3 : d = 1 ∨ d = 2 := by have := r.hd; omega
  rcases cases3 with hd | hd
  · rw [s.ar.splitF hd,s.ar.splitF hd]; rfl
  · rw [s.ar.exchangedF hd,s.ar.exchangedF hd]; rfl

theorem killsPrym (x y : s.geom.D) : shift s.ar.F (s.geom.includeP (x,y)) = 0 := by
  have scale : ∀ n : Nat, s.geom.includeP ((n : Int) • x,(n : Int) • y) =
      (n : Int) • s.geom.includeP (x,y) := by
    intro n
    induction n with
    | zero =>
      simp only [Int.natCast_zero,IntModule.zero_zsmul,includeP,s.geom.thetaOrigin,
        mapZero s.geom.iAdd]
    | succ n ih =>
      simp only [Int.natCast_add,Int.natCast_one,IntModule.add_zsmul,IntModule.one_zsmul,
        s.geom.includeAdd,ih]
  have sc : s.geom.includeP (p • x,p • y) = p • s.geom.includeP (x,y) := scale p.toNat
  rw [shift,r.piSquare,r.elliptic,r.elliptic,← sc,← s.geom.includeAdd,
    AddCommGroup.neg_add_cancel,AddCommGroup.neg_add_cancel,includeP,s.geom.thetaOrigin,
    mapZero s.geom.iAdd]

theorem onProduct (a : s.geom.A) (x y : s.geom.D) :
    ordOp s.ar.F (s.geom.theta (a,x,y)) = s.geom.i (s.ar.FA (s.ar.FA (a+a+a))) := by
  have lin : ∀ z w, shift s.ar.F (z+w) = shift s.ar.F z + shift s.ar.F w := by
    intro z w
    simp only [shift,s.ar.fAdd,IntModule.zsmul_add]
    grind
  rw [s.geom.thetaSplit,ordOp,lin,r.killsPrym,AddCommMonoid.add_zero]
  exact r.ordinary a

theorem complement (a : s.geom.A) (x y : s.geom.D) :
    prymOp s.ar.F (s.geom.theta (a,x,y)) =
      s.geom.includeP (s.ar.pi (s.ar.pi (x+x+x)),s.ar.pi (s.ar.pi (y+y+y))) := by
  rw [prymOp,r.onProduct,← s.geom.thetaTriple,s.geom.thetaSplit,s.ar.fAdd,s.ar.fAdd,
    s.ar.pullI,s.ar.pullI,r.piSquare]
  grind

theorem prym (x y : s.geom.D) :
    prymOp s.ar.F (s.geom.includeP (x,y)) =
      s.geom.includeP (s.ar.pi (s.ar.pi (x+x+x)),s.ar.pi (s.ar.pi (y+y+y))) :=
  r.complement 0 x y

end Factors

/-- A rational additive map with a product presentation of the target.
    The two factor restrictions are consequences of these laws. -/
structure Separated (s : DeckData d K) (t : DeckData e H) where
  map : s.geom.Z → t.geom.Z
  add : ∀ x y, map (x+y) = map x + map y
  rational : ∀ z, t.ar.F (map z) = map (s.ar.F z)
  src : Factors s
  dst : Factors t
  reflection : t.geom.ReflectionTrace
  thirdA : ∀ x : s.geom.A, ∃ a, x = a+a+a
  thirdD : ∀ x : s.geom.D, ∃ b, x = b+b+b
  faOnto : ∀ x, ∃ a, s.ar.FA a = x
  piOnto : ∀ x, ∃ b, s.ar.pi b = x

namespace Separated
variable (b : Separated s t)

theorem zero : b.map 0 = 0 := mapZero b.add

theorem naturalOrd (z : s.geom.Z) :
    b.map (ordOp s.ar.F z) = ordOp t.ar.F (b.map z) := by
  rw [ordOp,ordOp,mapShift b.add b.rational,mapShift b.add b.rational]

theorem naturalPrym (z : s.geom.Z) :
    b.map (prymOp s.ar.F z) = prymOp t.ar.F (b.map z) := by
  simp only [prymOp,AddCommGroup.sub_eq_add_neg,b.add,mapNeg b.add,b.naturalOrd,← b.rational]

include b in
theorem pairOnto (v : s.geom.D × s.geom.D) : ∃ u, s.ar.piPair u = v := by
  obtain ⟨x,hx⟩ := b.piOnto v.1
  obtain ⟨y,hy⟩ := b.piOnto v.2
  exact ⟨(x,y),Prod.ext hx hy⟩

/-- Only the images of product points need lifts. Take a third in each
    source factor, then use the explicit target trace formula. -/
theorem productLift (a : s.geom.A) (x y : s.geom.D) :
    ∃ w, t.geom.theta w = b.map (s.geom.theta (a,x,y)) := by
  obtain ⟨u,rfl⟩ := b.thirdA a
  obtain ⟨v,rfl⟩ := b.thirdD x
  obtain ⟨w,rfl⟩ := b.thirdD y
  rw [s.geom.thetaTriple,b.add,b.add]
  exact t.geom.liftTriple b.reflection _

theorem ordinaryImage (x : s.geom.A) : ∃ y, b.map (s.geom.i x) = t.geom.i y := by
  obtain ⟨u,rfl⟩ := b.faOnto x
  obtain ⟨v,rfl⟩ := b.faOnto u
  obtain ⟨a,rfl⟩ := b.thirdA v
  rw [← b.src.ordinary,b.naturalOrd]
  obtain ⟨⟨w,y,z⟩,eq⟩ := b.productLift a 0 0
  rw [s.geom.thetaOrigin] at eq
  rw [← eq,b.dst.onProduct]
  exact ⟨_,rfl⟩

theorem prymImage (v : s.geom.D × s.geom.D) :
    ∃ w, b.map (s.geom.includeP v) = t.geom.includeP w := by
  obtain ⟨u,rfl⟩ := b.pairOnto v
  obtain ⟨⟨x,y⟩,rfl⟩ := b.pairOnto u
  obtain ⟨a,rfl⟩ := b.thirdD x
  obtain ⟨c,rfl⟩ := b.thirdD y
  simp only [Arithmetic.piPair]
  rw [← b.src.prym,b.naturalPrym]
  obtain ⟨⟨w,y,z⟩,eq⟩ := b.productLift 0 a c
  change t.geom.theta (w,y,z) = b.map (s.geom.includeP (a,c)) at eq
  rw [← eq,b.dst.complement]
  exact ⟨_,rfl⟩

end Separated

#print axioms scaleNat
#print axioms mapShift
#print axioms Factors.ordinary
#print axioms Factors.piSquare
#print axioms Factors.killsPrym
#print axioms Factors.onProduct
#print axioms Factors.complement
#print axioms Factors.prym
#print axioms Separated.zero
#print axioms Separated.naturalOrd
#print axioms Separated.naturalPrym
#print axioms Separated.pairOnto
#print axioms Separated.productLift
#print axioms Separated.ordinaryImage
#print axioms Separated.prymImage

end ThetaIntersection
