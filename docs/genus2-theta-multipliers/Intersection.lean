import Adjoint
namespace ThetaIntersection
open ThetaWitness
open Lean.Grind
variable {d e : Fin 3} {K H : Triple → Plane → Prop}

/-- Every anti-diagonal three-torsion point belongs to the intersection. -/
theorem everyAnti (s : DeckData d K) (hd : d ≠ 0) (z : Plane) :
    ∃ a, s.geom.theta (a,s.ell z,-s.ell z) = 0 := by
  obtain ⟨g,hg,rel,_⟩ := kernelGraph (factorKernels s hd)
  obtain ⟨v,u,hv,hu,eq⟩ := graphCoordinates hd hg
  have inv : ∀ a b : Fin 3, a ≠ 0 → a*(a*b) = b := by decide
  refine ⟨s.ord (u*z.2,0,v*z.1),?_⟩
  apply (s.coords _ _).mp
  apply (rel _ _).mpr
  rw [eq]
  exact Prod.ext (inv v z.1 hv).symm (inv u z.2 hu).symm

variable {s : DeckData d K} {t : DeckData e H}
variable {S : Frame s} {T : Frame t}
variable {f g : s.geom.D → t.geom.D} {q r : Q}

theorem Entry.zero (h : Entry S T q f) : f 0 = 0 := by
  have eq := h.nine 0 0
  simp only [along,across,Int.mul_zero,Int.add_zero] at eq
  rw [(S.kerNine _ _).mpr (by decide),(T.kerNine _ _).mpr (by decide)] at eq
  exact eq

theorem lattice (h : Entry S T q f) : entryOK q := by
  obtain ⟨a,b,c,w⟩ := q
  have two := h.two
  rw [(S.kerTwo _ _).mpr (by decide),h.zero] at two
  have par := (T.kerTwo _ _).mp two.symm
  have left := h.nine 3 0
  have right := h.nine 0 3
  rw [(S.kerNine _ _).mpr (by decide),h.zero] at left right
  have one := (T.kerNine _ _).mp left.symm
  have two' := (T.kerNine _ _).mp right.symm
  simp only [along,across,Int.mul_zero,Int.zero_add,Int.add_zero] at one two' par
  simp only [entryOK,Bool.and_eq_true,beq_iff_eq]
  omega

def diffQ (q r : Q) := addQ q (negQ r)

theorem difference (hq : Entry S T q f) (hr : Entry S T r g) :
    Entry S T (diffQ q r) (fun x => f x - g x) := by
  obtain ⟨a,b,c,w⟩ := q
  obtain ⟨a',b',c',w'⟩ := r
  constructor
  · rw [(S.kerTwo _ _).mpr (by decide),hq.zero,hr.zero]
    have p := hq.two
    have l := hr.two
    rw [(S.kerTwo _ _).mpr (by decide),hq.zero] at p
    rw [(S.kerTwo _ _).mpr (by decide),hr.zero] at l
    have v := (T.kerTwo _ _).mp p.symm
    have u := (T.kerTwo _ _).mp l.symm
    rw [show (0 : t.geom.D) - 0 = 0 by grind]
    symm
    apply (T.kerTwo _ _).mpr
    simp only [diffQ,addQ,negQ] at v u ⊢
    omega
  · intro i j
    rw [hq.nine,hr.nine,← T.sub]
    congr 1 <;> simp only [along,across,diffQ,addQ,negQ] <;> grind

/-- Exact division on a lift. Evaluating the sixfold identity at twice
    the lift gives the value of f at the original three-torsion point. -/
theorem liftValue (h : Entry S T q f) (z : Plane) :
    (onLift q z).1 = true ∧ f (s.ell z) = t.ell (onLift q z).2 := by
  obtain ⟨a,b,c,w⟩ := q
  obtain ⟨x,y⟩ := z
  let i : Int := x.val
  let j : Int := y.val
  let u := along (a,b,c,w) i j
  let v := across (a,b,c,w) i j
  have test := h.nine (3*i) (3*j)
  rw [(S.kerNine _ _).mpr (by omega),h.zero] at test
  have l : along (a,b,c,w) (3*i) (3*j) = 3*u := by simp only [u,along]; grind
  have m : across (a,b,c,w) (3*i) (3*j) = 3*v := by simp only [v,across]; grind
  rw [l,m] at test
  have div := (T.kerNine _ _).mp test.symm
  have hu : u%3 = 0 := by omega
  have hv : v%3 = 0 := by omega
  change (u%3 == 0 && v%3 == 0) = true ∧
    f (s.ell (x,y)) = t.ell (residue (2*(u/3)),residue (2*(v/3)))
  refine ⟨by rw [hu,hv]; rfl,?_⟩
  have eval := h.nine (2*i) (2*j)
  have l' : along (a,b,c,w) (2*i) (2*j) = 2*u := by simp only [u,along]; grind
  have m' : across (a,b,c,w) (2*i) (2*j) = 2*v := by simp only [v,across]; grind
  have inv : ∀ n : Fin 3, residue (2*(2*(n.val : Int))) = n := by decide
  rw [show 6*(2*i) = 3*(2*(2*i)) by omega,show 6*(2*j) = 3*(2*(2*j)) by omega,
      S.triple,l',m',show 2*u = 3*(2*(u/3)) by omega,show 2*v = 3*(2*(v/3)) by omega,
      T.triple] at eval
  simpa only [i,j,inv] using eval

theorem negChart (T : Frame t) (z : Plane) :
    -t.ell z = t.ell (-z.1,-z.2) := by
  obtain ⟨x,y⟩ := z
  have r : ∀ a : Fin 3, residue (a.val : Int) = a ∧ residue (-(a.val : Int)) = -a := by decide
  have e := T.sub 0 0 (3*(x.val : Int)) (3*(y.val : Int))
  rw [(T.kerNine 0 0).mpr (by decide),T.triple,(r x).1,(r y).1,
    show 0-3*(x.val : Int) = 3*(-(x.val : Int)) by omega,
    show 0-3*(y.val : Int) = 3*(-(y.val : Int)) by omega,T.triple,(r x).2,(r y).2] at e
  rw [AddCommGroup.sub_eq_add_neg,AddCommMonoid.zero_add] at e
  exact e.symm

namespace Separated
variable (b : Separated s t)

noncomputable def restrict (v : s.geom.D × s.geom.D) : t.geom.D × t.geom.D :=
  Classical.choose (b.prymImage v)

theorem restrictionEq (v : s.geom.D × s.geom.D) :
    b.map (s.geom.includeP v) = t.geom.includeP (b.restrict v) :=
  Classical.choose_spec (b.prymImage v)

theorem restrictAdd (x y : s.geom.D × s.geom.D) :
    b.restrict (x.1+y.1,x.2+y.2) =
      ((b.restrict x).1+(b.restrict y).1,(b.restrict x).2+(b.restrict y).2) := by
  apply t.geom.includeInjective t.descend
  rw [← b.restrictionEq,s.geom.includeAdd,t.geom.includeAdd,b.add]
  change b.map (s.geom.includeP x) + b.map (s.geom.includeP y) =
    t.geom.includeP (b.restrict x) + t.geom.includeP (b.restrict y)
  rw [b.restrictionEq,b.restrictionEq]

noncomputable def row11 (x : s.geom.D) := (b.restrict (x,0)).1
noncomputable def row12 (x : s.geom.D) := (b.restrict (0,x)).1
noncomputable def row21 (x : s.geom.D) := (b.restrict (x,0)).2
noncomputable def row22 (x : s.geom.D) := (b.restrict (0,x)).2

theorem secondNeg (z : s.geom.D) :
    b.row12 (-z) = -b.row12 z ∧ b.row22 (-z) = -b.row22 z := by
  have origin := b.restrictAdd (0,0) (0,0)
  have pair := b.restrictAdd (0,-z) (0,z)
  simp only [AddCommMonoid.add_zero,AddCommGroup.neg_add_cancel] at origin pair
  have l := congrArg Prod.fst origin
  have r := congrArg Prod.snd origin
  have l' := congrArg Prod.fst pair
  have r' := congrArg Prod.snd pair
  simp only at l r l' r'
  unfold row12 row22
  grind

theorem expand (x y : s.geom.D) :
    b.restrict (x,y) = (b.row11 x + b.row12 y,b.row21 x + b.row22 y) := by
  have eq := b.restrictAdd (x,0) (0,y)
  simp only [AddCommMonoid.add_zero,AddCommMonoid.zero_add] at eq
  exact eq

theorem split (x : s.geom.A) : ∃ y, ∀ u v, b.map (s.geom.theta (x,u,v)) =
    t.geom.theta (y,b.row11 u + b.row12 v,b.row21 u + b.row22 v) := by
  obtain ⟨y,eq⟩ := b.ordinaryImage x
  refine ⟨y,?_⟩
  intro u v
  rw [s.geom.thetaSplit,t.geom.thetaSplit,b.add,eq,b.restrictionEq,b.expand]
end Separated

/-- Each entry is the corresponding column coordinate of the uniquely
    induced Prym map. The data specify the sixfold torsion actions. -/
structure Transport (s : DeckData d K) (t : DeckData e H) (m : Mat) where
  src : Frame s
  dst : Frame t
  base : Separated s t
  aa : Entry src dst m.1 base.row11
  bb : Entry src dst m.2.1 base.row12
  cc : Entry src dst m.2.2.1 base.row21
  ll : Entry src dst m.2.2.2 base.row22

variable {m : Mat}

theorem matrixLattice (h : Transport s t m) : integral m := by
  obtain ⟨i,j,k,n⟩ := m
  simp only [integral,Bool.and_eq_true]
  exact ⟨⟨⟨lattice h.aa,lattice h.bb⟩,lattice h.cc⟩,lattice h.ll⟩

/-- Apply the competing map to an actual equality in the source Jacobian.
    The target composite kernel forces opposite Prym components. -/
theorem opposite (h : Transport s t m) (hd : d ≠ 0) (z : Plane) :
    h.base.row21 (s.ell z) - h.base.row22 (s.ell z) = -(h.base.row11 (s.ell z) - h.base.row12 (s.ell z)) := by
  obtain ⟨x,hx⟩ := everyAnti s hd z
  obtain ⟨y,eq⟩ := h.base.split x
  have hz := eq (s.ell z) (-s.ell z)
  rw [hx,h.base.zero,(h.base.secondNeg _).1,(h.base.secondNeg _).2] at hz
  rw [AddCommGroup.sub_eq_add_neg,AddCommGroup.sub_eq_add_neg]
  exact (t.geom.support _ hz.symm).2.2

theorem preserves (h : Transport s t m) (hd : d ≠ 0) (z : Plane) :
    ∃ w, onAnti m z = anti w := by
  obtain ⟨i,j,k,n⟩ := m
  have ⟨flag,top⟩ := liftValue (difference h.aa h.bb) z
  have ⟨flag',bottom⟩ := liftValue (difference h.cc h.ll) z
  have e := opposite h hd z
  rw [top,bottom,negChart h.dst] at e
  have coord := t.ar.ellInj e
  refine ⟨(onLift (diffQ i j) z).2,?_⟩
  exact Prod.ext (Prod.ext flag rfl) (Prod.ext flag' coord)

/-- Sixfold coordinates of the induced restriction and the duality
    of the full map. No dual of the restriction is supplied. -/
structure Geometry (b : Separated s t) (m : Mat) where
  align : Alignment s t
  equivariant : ∀ x, t.ar.pi (align.ident x) = align.ident (s.ar.pi x)
  multiple : ∀ v : Points s, b.restrict ((6:Int) • v.1,(6:Int) • v.2) =
    (align.ident (align.rot.act m v).1,align.ident (align.rot.act m v).2)
  dual : t.geom.Z → s.geom.Z
  polar : Polar align
  adjoint : polar.law.rel .Z .W b.map dual

variable {k : Int} {b : Separated s t}

namespace Geometry
variable (g : Geometry b m)

abbrev alg : Action s := g.align.rot.action b.src b.thirdD

theorem left (x : s.geom.D) :
    b.row11 ((6:Int) • x) = g.align.ident (g.align.rot.value m.1 x) ∧
    b.row21 ((6:Int) • x) = g.align.ident (g.align.rot.value m.2.2.1 x) := by
  have eq := g.multiple (x,0)
  rw [g.align.rot.first,IntModule.zsmul_zero] at eq
  exact ⟨congrArg Prod.fst eq,congrArg Prod.snd eq⟩

theorem right (x : s.geom.D) :
    b.row12 ((6:Int) • x) = g.align.ident (g.align.rot.value m.2.1 x) ∧
    b.row22 ((6:Int) • x) = g.align.ident (g.align.rot.value m.2.2.2 x) := by
  have eq := g.multiple (0,x)
  rw [g.align.rot.second,IntModule.zsmul_zero] at eq
  exact ⟨congrArg Prod.fst eq,congrArg Prod.snd eq⟩

noncomputable def pair : Pair g.align.rot :=
  Classical.choice (g.align.existsPair b.src b.thirdD)

noncomputable def transport : Transport s t m where
  src := g.pair.frame b.src
  dst := g.align.target (g.pair.frame b.src)
  base := b
  aa := g.align.entry b.src g.pair (fun x => (g.left x).1)
  bb := g.align.entry b.src g.pair (fun x => (g.right x).1)
  cc := g.align.entry b.src g.pair (fun x => (g.left x).2)
  ll := g.align.entry b.src g.pair (fun x => (g.right x).2)

def dst (v : Points s) : Points t := (g.align.ident v.1,g.align.ident v.2)

theorem dstInj : Function.Injective g.dst := by
  intro x y e
  exact Prod.ext (g.align.inj (congrArg Prod.fst e)) (g.align.inj (congrArg Prod.snd e))

theorem dstB (v : Points s) :
    g.dst (g.alg.act (sym 2 (-1)) v) = weighted (s:=t) (g.dst v) := by
  simp only [g.alg.form,weighted,dst,AddCommGroup.sub_eq_add_neg,g.align.add,
    ThetaCover.Diagram.mapNeg g.align.add]

theorem dstPi (v : Points s) : t.ar.piPair (g.dst v) = g.dst (s.ar.piPair v) := by
  simp only [ThetaWitness.Arithmetic.piPair,dst,g.equivariant]

end Geometry

theorem inclusion (g : Geometry b m) (v : Points s) :
    b.map (s.geom.includeP (g.alg.act (sym 6 0) v)) =
      t.geom.includeP (g.dst (g.alg.act m v)) := by
  rw [b.restrictionEq,g.alg.scalar,g.multiple]
  rfl

theorem twisted (g : Geometry b m) (hs : d = 1) (ht : e = 2) (v : Points s) :
    g.alg.act (sym 0 1) (s.ar.piPair (g.alg.act m v)) =
      g.alg.act m (s.ar.piPair v) := by
  have eq := b.rational (s.geom.includeP (g.alg.act (sym 6 0) v))
  rw [inclusion g,t.ar.exchangedF ht,g.dstPi,s.ar.splitF hs,g.alg.galois (sym 6 0),
    show conjugate (sym 6 0) = sym 6 0 by rfl,inclusion g] at eq
  rw [g.alg.swap]
  exact g.dstInj (t.geom.includeInjective t.descend eq)

theorem rowExchange (g : Geometry b m) (hs : d = 1) (ht : e = 2) :
    conjugate m = mm (sym 0 1) m := by
  apply g.alg.faithful
  funext v
  obtain ⟨u,rfl⟩ := b.pairOnto v
  have shift := twisted g hs ht u
  rw [g.alg.galois] at shift
  rw [g.alg.compose,← shift,g.alg.swap,g.alg.swap]

theorem adjNumer (g : Geometry b m) (z : t.geom.Z) :
    g.alg.act (star m) (g.polar.pull z) =
      g.alg.act (sym 6 0) (s.geom.projectP (g.dual z)) := by
  rw [g.alg.scalar]
  apply g.polar.columns b.src b.piOnto m g.adjoint _ z
  intro v
  have eq := inclusion g v
  rw [g.alg.scalar] at eq
  exact eq

theorem pullInclusion (g : Geometry b m) (v : Points s) :
    g.polar.pull (b.map (s.geom.includeP (g.alg.act (sym 6 0) v))) =
      g.alg.act (sym 2 (-1)) (g.alg.act m v) := by
  rw [Polar.pull,inclusion g,t.geom.prymForm]
  change (g.polar.back (weighted (s:=t) (g.dst (g.alg.act m v))).1,
    g.polar.back (weighted (s:=t) (g.dst (g.alg.act m v))).2) = _
  rw [← g.dstB]
  exact Prod.ext (g.polar.undo _) (g.polar.undo _)

theorem prymMultiplier (g : Geometry b m) (hk : 0 < k)
    (scale : ∀ z, g.dual (b.map z) = k • z) (v : Points s) :
    g.alg.act (star m) (g.alg.act (sym 2 (-1)) (g.alg.act m v)) =
      g.alg.act (sym 6 0) (g.alg.act (sym k 0)
        (g.alg.act (sym 2 (-1)) (g.alg.act (sym 6 0) v))) := by
  rw [← pullInclusion g,adjNumer,scale,g.alg.scalar k,g.alg.form]
  have f := s.geom.projectScale k.toNat (s.geom.includeP (g.alg.act (sym 6 0) v))
  rw [show (k.toNat : Int) = k by omega,s.geom.prymForm] at f
  rw [f]
  rfl

theorem weightedGram (g : Geometry b m) (hk : 0 < k)
    (scale : ∀ z, g.dual (b.map z) = k • z) :
    mm (mm (star m) (sym 2 (-1))) m = sym (72*k) (-36*k) := by
  have factor : sym (72*k) (-36*k) =
      mm (sym 6 0) (mm (sym k 0) (mm (sym 2 (-1)) (sym 6 0))) := by
    simp [sym,mm,mmAt,mulAt,addQ]
    all_goals grind
  apply g.alg.faithful
  funext v
  rw [factor,g.alg.compose,g.alg.compose,prymMultiplier g hk scale]
  rw [g.alg.compose,g.alg.compose,g.alg.compose]

#print axioms everyAnti
#print axioms Entry.zero
#print axioms lattice
#print axioms difference
#print axioms liftValue
#print axioms negChart
#print axioms Separated.restrictionEq
#print axioms Separated.restrictAdd
#print axioms Separated.secondNeg
#print axioms Separated.expand
#print axioms Separated.split
#print axioms matrixLattice
#print axioms opposite
#print axioms preserves
#print axioms Geometry.left
#print axioms Geometry.right
#print axioms Geometry.transport
#print axioms Geometry.dstInj
#print axioms Geometry.dstB
#print axioms Geometry.dstPi
#print axioms inclusion
#print axioms twisted
#print axioms rowExchange
#print axioms adjNumer
#print axioms pullInclusion
#print axioms prymMultiplier
#print axioms weightedGram

end ThetaIntersection
