import Central

namespace ThetaIntersection
open ThetaWitness Lean.Grind
open ThetaCover.Diagram (mapZero)
variable {d e : Fin 3} {K H : Triple → Plane → Prop}
variable {s : DeckData d K} {t : DeckData e H}

/-- On the chosen frame the annihilator of D[9] in the integral
    quaternion span lies in three times that span. -/
theorem Pair.thirdCoefficients {b : RotationData s} (r : Pair b) (q : Q)
    (kill : ∀ x, (9:Int) • x = 0 → b.value q x = 0) :
    ∃ u, q = RotationData.scaleQ 3 u := by
  have test (i j : Int) : along q i j % 9 = 0 ∧ across q i j % 9 = 0 := by
    rw [← r.kerNine,← r.valueNine]
    apply kill
    rw [← r.scale,r.kerNine]
    omega
  obtain ⟨a,b',c,w⟩ := q
  have l := test 1 0
  have h := test 0 1
  simp only [along,across,Int.mul_zero,Int.mul_one,Int.zero_add,Int.add_zero] at l h
  exact ⟨(a/3,b'/3,c/3,w/3),by simp only [RotationData.scaleQ,Prod.mk.injEq]; omega⟩

/-- Divide the argument before comparing values. Cancellation of
    multiplication by three on individual points would be invalid. -/
theorem Alignment.reduceEighteen (c : Alignment s t) (r : Pair c.rot)
    (third : ∀ x : s.geom.D, ∃ y, x = y+y+y)
    {f : s.geom.D → t.geom.D} (add : ∀ x y, f (x+y) = f x + f y)
    (q : Q) (eq : ∀ x, c.ident (c.rot.value q x) = (18:Int) • f x) :
    ∃ u, c.Represents u f := by
  have kill (x) (hx : (9:Int) • x = 0) : c.rot.value q x = 0 := by
    apply c.inj
    rw [eq,show (18:Int) = 2*9 by decide,IntModule.mul_zsmul,
      ← mapCoeff add,hx,mapZero add,mapZero c.add,IntModule.zsmul_zero]
  obtain ⟨u,rfl⟩ := r.thirdCoefficients q kill
  refine ⟨u,?_⟩
  intro x
  obtain ⟨y,hy⟩ := third x
  have val := eq y
  rw [c.rot.scaled, mapCoeff c.add] at val
  rw [mapCoeff add,hy,add,add,c.rot.valueAdd,c.rot.valueAdd,c.add,c.add]
  grind

variable {c : Alignment s t} {a : Polar c}

/-- A fixed denominator bound for the elliptic endomorphism ring.
    Neither a Jacobian map nor an entry of its restriction occurs here. -/
def SixOrder (a : Polar c) : Prop :=
  ∀ {u v}, a.law.rel .D .D u v → ∃ q, ∀ x, c.rot.value q x = (6:Int) • u x

theorem Polar.projections (a : Polar c) :
    (∃ j, a.law.rel .W .D (fun z => a.back (t.geom.projectP z).1) j) ∧
    (∃ j, a.law.rel .W .D (fun z => a.back (t.geom.projectP z).2) j) := by
  have leg := a.law.comp (a.law.comp a.identify a.target) a.deck'
  refine ⟨⟨_,a.law.swap leg⟩,⟨fun x => t.geom.deck (t.geom.deck (t.geom.j (c.ident x))),a.law.swap ?_⟩⟩
  apply a.law.changeMaps (a.law.comp leg a.deck') (fun _ => rfl)
  intro z
  simp only [ThetaCover.Diagram.projectP,ThetaCover.Diagram.adjoint,t.geom.cycle]

theorem SixOrder.coordinate (o : SixOrder a) (redo : ∀ z, c.ident (a.back z) = z)
    (r : Pair c.rot) (third : ∀ x : s.geom.D, ∃ y, x = y+y+y)
    {u v : s.geom.D → t.geom.D} (add : ∀ x y, u (x+y) = u x + u y)
    {i j : s.geom.D → s.geom.D}
    (l : a.law.rel .D .D (fun x => a.back (u x + u x - v x)) i)
    (h : a.law.rel .D .D (fun x => a.back (v x + v x - u x)) j) :
    ∃ q, c.Represents q u := by
  obtain ⟨q,eq⟩ := o (a.law.sum (a.law.sum l l) h)
  apply c.reduceEighteen r third add q
  intro x
  rw [eq]
  rw [mapCoeff c.add,c.add,c.add,redo,redo]
  grind

/-- Recover both rows from the same source axis. Composing the actual
    projections with the adjugate of the Prym form produces three times
    each coordinate, hence eighteen after applying the elliptic order. -/
theorem SixOrder.axis (o : SixOrder a) (redo : ∀ z, c.ident (a.back z) = z)
    (r : Pair c.rot) (third : ∀ x : s.geom.D, ∃ y, x = y+y+y)
    {u v : s.geom.D → t.geom.D}
    (add : ∀ x y, u (x+y) = u x + u y ∧ v (x+y) = v x + v y)
    {F : s.geom.D → t.geom.Z} {G : t.geom.Z → s.geom.D}
    (adj : a.law.rel .D .W F G) (eq : ∀ x, F x = t.geom.includeP (u x,v x)) :
    (∃ q, c.Represents q u) ∧ (∃ q, c.Represents q v) := by
  obtain ⟨⟨i,hi⟩,⟨j,hj⟩⟩ := a.projections
  have l : a.law.rel .D .D (fun x => a.back (u x + u x - v x)) (fun z => G (i z)) := by
    apply a.law.changeMaps (a.law.comp adj hi) _ (fun _ => rfl)
    intro x
    simp only [eq,t.geom.prymForm]
  have h : a.law.rel .D .D (fun x => a.back (v x + v x - u x)) (fun z => G (j z)) := by
    apply a.law.changeMaps (a.law.comp adj hj) _ (fun _ => rfl)
    intro x
    simp only [eq,t.geom.prymForm]
  exact ⟨o.coordinate redo r third (fun x y => (add x y).1) l h,
    o.coordinate redo r third (fun x y => (add x y).2) h l⟩

theorem SixOrder.matrix (o : SixOrder a) (redo : ∀ z, c.ident (a.back z) = z)
    (b : Separated s t) {G : t.geom.Z → s.geom.Z} (adj : a.law.rel .Z .W b.map G) :
    ∃ m, ∀ v : Points s, b.restrict ((6:Int) • v.1,(6:Int) • v.2) =
      (c.ident (c.rot.act m v).1,c.ident (c.rot.act m v).2) := by
  obtain ⟨r⟩ := c.existsPair b.src b.thirdD
  have left (x y) : b.row11 (x+y) = b.row11 x + b.row11 y ∧
      b.row21 (x+y) = b.row21 x + b.row21 y := by
    have eq := b.restrictAdd (x,0) (y,0)
    simp only [AddCommMonoid.add_zero] at eq
    exact ⟨congrArg Prod.fst eq,congrArg Prod.snd eq⟩
  have right (x y) : b.row12 (x+y) = b.row12 x + b.row12 y ∧
      b.row22 (x+y) = b.row22 x + b.row22 y := by
    have eq := b.restrictAdd (0,x) (0,y)
    simp only [AddCommMonoid.add_zero] at eq
    exact ⟨congrArg Prod.fst eq,congrArg Prod.snd eq⟩
  obtain ⟨⟨i,hi⟩,⟨k,hk⟩⟩ := o.axis redo r b.thirdD left (a.law.comp a.srcOne adj)
    (fun x => b.restrictionEq (x,0))
  obtain ⟨⟨j,hj⟩,⟨l,hl⟩⟩ := o.axis redo r b.thirdD right (a.law.comp a.srcTwo adj)
    (fun x => b.restrictionEq (0,x))
  refine ⟨(i,j,k,l),?_⟩
  intro v
  simp only [b.expand,hi _,hj _,hk _,hl _,RotationData.act,c.add]

/-- Fixed data for comparing maps oriented from split to exchanged.
    The two quotients, the trace law and the divisibility laws are shared
    by all maps. -/
structure Comparison (a : Polar c) where
  redo : ∀ z, c.ident (a.back z) = z
  equivariant : ∀ x, t.ar.pi (c.ident x) = c.ident (s.ar.pi x)
  elliptic : EllipticLaws a
  src : Factors s
  dst : Factors t
  reflection : t.geom.ReflectionTrace
  thirdA : ∀ x : s.geom.A, ∃ y, x = y+y+y
  thirdD : ∀ x : s.geom.D, ∃ y, x = y+y+y
  faOnto : ∀ x, ∃ y, s.ar.FA y = x
  piOnto : ∀ x, ∃ y, s.ar.pi y = x

theorem Comparison.present (k : Type) [Field k] [IsCharP k p.toNat] (h : Comparison a)
    {F : s.geom.Z → t.geom.Z} {G : t.geom.Z → s.geom.Z}
    (adj : a.law.rel .Z .W F G) (rat : ∀ x, t.ar.F (F x) = F (s.ar.F x)) :
    ∃ m : Mat, ∃ b : Separated s t, ∃ g : Geometry b m, b.map = F ∧ g.dual = G := by
  let b : Separated s t := ⟨F,a.law.additive adj,rat,h.src,h.dst,h.reflection,
    h.thirdA,h.thirdD,h.faOnto,h.piOnto⟩
  have order : SixOrder a := fun adj => EllipticLaws.coordinates k h.elliptic h.src h.thirdD h.piOnto adj
  obtain ⟨m,eq⟩ := SixOrder.matrix order h.redo b (G:=G) adj
  exact ⟨m,b,⟨c,h.equivariant,eq,G,a,adj⟩,rfl,rfl⟩

#print axioms Pair.thirdCoefficients
#print axioms Alignment.reduceEighteen
#print axioms Polar.projections
#print axioms SixOrder.coordinate
#print axioms SixOrder.axis
#print axioms SixOrder.matrix
#print axioms Comparison.present

end ThetaIntersection

namespace ThetaWitness.Polarization
open Lean.Grind ThetaIntersection
open ThetaCover.Diagram (mapNeg)
variable {d : Fin 3} {K H : Triple → Plane → Prop}
variable {l : DeckData d K} {t : DeckData (-d) H}
variable {b : Ambient l t} (a : Polarization b)

/-- Carry the same real multiplication to the other ordinary surface. -/
def targetFactors (a : Polarization b) (onto : ∀ y, ∃ x, b.ident x = y)
    (square : ∀ y, t.ar.pi (t.ar.pi y) = -(p • y)) : Factors t where
  hd := (show ∀ i : Fin 3, i ≠ 0 → -i ≠ 0 by decide) d b.surface.hd
  S y := b.ident (b.ord.ops.S (a.back y))
  add := by
    intro x y
    rw [a.ell.law.additive (a.ell.law.swap a.identify),b.ord.ops.add,b.add]
  square := by
    intro y
    obtain ⟨x,rfl⟩ := onto y
    rw [a.undo,a.undo,b.ord.ops.square,b.add,b.add]
  trace := by
    intro y
    obtain ⟨x,rfl⟩ := onto y
    rw [← mapShift b.add a.equivA,b.ord.ops.trace,a.equivA,a.undo]
  commute := by
    intro y
    obtain ⟨x,rfl⟩ := onto y
    rw [a.undo,a.equivA,a.equivA,a.undo,b.ord.ops.commute]
  elliptic := square

def forwardComparison (onto : ∀ y, ∃ x, b.ident x = y)
    (redo : ∀ z, b.rows.align.ident (a.ell.back z) = z)
    (law : EllipticLaws a.ell) (tr : t.geom.ReflectionTrace) : Comparison a.ell where
  redo := redo
  equivariant := a.equivD
  elliptic := law
  src := b.ord.ops
  dst := a.targetFactors onto (by
    intro y
    rw [← redo y,a.equivD,a.equivD,b.surface.elliptic,mapNeg b.rows.align.add,
      mapCoeff b.rows.align.add])
  reflection := tr
  thirdA := by
    intro x
    obtain ⟨y,hy⟩ := b.surface.thirds x
    exact ⟨y,hy.symm⟩
  thirdD := b.third
  faOnto := b.surface.pair.onto
  piOnto := a.piOnto

def reverseComparison (a : Polarization b) (onto : ∀ y, ∃ x, b.ident x = y)
    {c : Alignment t l} {pol : Polar c}
    (redo : ∀ z, c.ident (pol.back z) = z)
    (equiv : ∀ z, l.ar.pi (c.ident z) = c.ident (t.ar.pi z))
    (law : EllipticLaws pol) : Comparison pol where
  redo := redo
  equivariant := equiv
  elliptic := law
  src := a.targetFactors onto (by
    intro y
    apply c.inj
    rw [← equiv,← equiv,b.surface.elliptic,mapNeg c.add,mapCoeff c.add])
  dst := b.ord.ops
  reflection := a.reflection
  thirdA := by
    intro x
    obtain ⟨u,rfl⟩ := onto x
    obtain ⟨y,hy⟩ := b.surface.thirds u
    exact ⟨b.ident y,by rw [← b.add,← b.add,hy]⟩
  thirdD := by
    intro x
    obtain ⟨y,hy⟩ := b.third (c.ident x)
    exact ⟨pol.back y,c.inj (by rw [c.add,c.add,redo,← hy])⟩
  faOnto := by
    intro x
    obtain ⟨u,rfl⟩ := onto x
    obtain ⟨y,hy⟩ := b.surface.pair.onto u
    exact ⟨b.ident y,by rw [a.equivA,hy]⟩
  piOnto := by
    intro x
    obtain ⟨y,hy⟩ := a.piOnto (c.ident x)
    exact ⟨pol.back y,c.inj (by rw [← equiv,redo,hy])⟩

#print axioms targetFactors
#print axioms forwardComparison
#print axioms reverseComparison
end ThetaWitness.Polarization
