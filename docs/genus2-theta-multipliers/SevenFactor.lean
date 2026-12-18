import Surface
import Sixth
import Sections

/-! Construct the ordinary conjugate pair from the action on seven-torsion.
    All point statements refer to the same additive group and projection. -/
namespace ThetaWitness
open Lean.Grind ThetaIntersection
open ThetaCover.Diagram (mapZero mapNeg Three)

variable {X : Type} [IntModule X] {F : X → X}

/-- The ordinary Frobenius and projection, before choosing any endomorphism
    with a specified trace. Rationality is tested on the first summand. -/
structure SevenFactor (F : X → X) where
  V : X → X
  P : X → X
  fAdd : ∀ x y, F (x+y) = F x + F y
  vAdd : ∀ x y, V (x+y) = V x + V y
  pAdd : ∀ x y, P (x+y) = P x + P y
  onto : ∀ x, ∃ y, F y = x
  fv : ∀ x, F (V x) = p • x
  vf : ∀ x, V (F x) = p • x
  exchange : ∀ x, P (F x) = F x - F (P x)
  trace : ∀ x, P (F (F x)) + P (V (V x)) = (3-2*p) • P x
  sevenths : ∀ x : X, ∃ y, (7:Int) • y = x

namespace SevenFactor
variable (r : SevenFactor F)

def RationalSeven : Prop :=
  ∀ x, (7:Int) • x = 0 → r.P (F (F (F (F x)))) = r.P x

def top (x : X) := r.P (F (F x)) + (p+9) • r.P x

def other (x : X) := r.P (r.V (r.V x)) + (p+9) • r.P x

theorem topAdd (x y : X) : r.top (x+y) = r.top x + r.top y := by
  simp only [top,r.pAdd,r.fAdd,IntModule.zsmul_add]
  grind

theorem project (x : X) : r.P (F (F x)) = F (F (r.P x)) := by
  rw [r.exchange,r.exchange,AddCommGroup.sub_eq_add_neg _ (F (r.P x)),r.fAdd,mapNeg r.fAdd]
  grind

theorem traceAtSquare (x : X) :
    r.P (F (F (F (F x)))) + (p*p) • r.P x = (3-2*p) • r.P (F (F x)) := by
  have h := r.trace (F (F x))
  rw [r.vf,mapCoeff r.vAdd,r.vf,mapCoeff r.pAdd,mapCoeff r.pAdd,
    ← IntModule.mul_zsmul] at h
  exact h

private theorem red {x : X} (hx : (7:Int) • x = 0) {n k : Int} (e : n%7 = k%7) :
    n • x = k • x := by
  have eq : n = (n/7-k/7)*7+k := by omega
  conv => lhs; rw [eq,IntModule.add_zsmul,IntModule.mul_zsmul,hx,IntModule.zsmul_zero,
    AddCommMonoid.zero_add]

theorem torsionTest : r.RationalSeven ↔
    ∀ x, (7:Int) • x = 0 → r.P (F (F x)) = -r.P x := by
  have aux (x : X) (hx : (7:Int) • x = 0) :
      r.P (F (F (F (F x)))) = r.P x ↔ r.P (F (F x)) = -r.P x := by
    have a : (7:Int) • r.P x = 0 := by rw [← mapCoeff r.pAdd,hx,mapZero r.pAdd]
    have b : (7:Int) • r.P (F (F x)) = 0 := by
      rw [r.project,← mapCoeff r.fAdd,← mapCoeff r.fAdd,a,mapZero r.fAdd,mapZero r.fAdd]
    have h := r.traceAtSquare x
    rw [red a (n:=p*p) (k:=1) (by decide),IntModule.one_zsmul,
      red b (n:=3-2*p) (k:=-2) (by decide)] at h
    constructor
    · intro e
      rw [e] at h
      have dbl : (2:Int) • (r.P x + r.P (F (F x))) = 0 := by
        clear a b hx e
        rw [IntModule.zsmul_add]
        grind
      have sev : (7:Int) • (r.P x + r.P (F (F x))) = 0 := by
        rw [IntModule.zsmul_add,a,b,AddCommMonoid.add_zero]
      have sum : r.P x + r.P (F (F x)) = 0 := by
        rw [← IntModule.one_zsmul (r.P x + _),show (1:Int) = 4*2-7 by decide,
          IntModule.sub_zsmul,IntModule.mul_zsmul,dbl,sev,IntModule.zsmul_zero]
        grind
      clear a b hx h e dbl sev
      grind
    · intro e
      rw [e] at h
      clear a b hx e
      grind
  exact ⟨fun h x hx => (aux x hx).mp (h x hx),fun h x hx => (aux x hx).mpr (h x hx)⟩

theorem criterion : r.RationalSeven ↔
    ∃ u : X → X, (∀ x y, u (x+y) = u x + u y) ∧ ∀ x, u ((7:Int) • x) = r.top x := by
  rw [r.torsionTest]
  constructor
  · intro sign
    apply factorPoints r.top (fun x => (7:Int) • x) r.topAdd (IntModule.zsmul_add _) r.sevenths
    intro x hx
    have a : (7:Int) • r.P x = 0 := by rw [← mapCoeff r.pAdd,hx,mapZero r.pAdd]
    rw [top,sign x hx]
    rw [red a (n:=p+9) (k:=1) (by decide),IntModule.one_zsmul]
    grind
  · rintro ⟨u,add,eq⟩ x hx
    have a : (7:Int) • r.P x = 0 := by rw [← mapCoeff r.pAdd,hx,mapZero r.pAdd]
    have h := eq x
    rw [hx,mapZero add,top] at h
    rw [red a (n:=p+9) (k:=1) (by decide),IntModule.one_zsmul] at h
    clear a hx eq
    grind

noncomputable def U (h : r.RationalSeven) := Classical.choose (r.criterion.mp h)

noncomputable def W (h : r.RationalSeven) (x : X) := (3:Int) • r.P x - r.U h x

variable (h : r.RationalSeven)

theorem uAdd : ∀ x y, r.U h (x+y) = r.U h x + r.U h y :=
  (Classical.choose_spec (r.criterion.mp h)).1

theorem uSeven : ∀ x, r.U h ((7:Int) • x) = r.top x :=
  (Classical.choose_spec (r.criterion.mp h)).2

theorem wAdd (x y : X) : r.W h (x+y) = r.W h x + r.W h y := by
  simp only [W,r.uAdd h,r.pAdd,IntModule.zsmul_add]
  grind

theorem first (x : X) : r.U h x + r.W h x = (3:Int) • r.P x := by
  unfold W
  grind

theorem wSeven (x : X) : r.W h ((7:Int) • x) = r.other x := by
  rw [W,mapCoeff r.pAdd,r.uSeven h,top,other]
  have ht := r.trace x
  unfold p at *
  grind

def secondTrace : Int := -6320350935

theorem residue : (3-2*p)*3-2*secondTrace = 7*ThetaConductor.D ∧
    ((3-2*p)*3-2*secondTrace)%49 = 7 := by decide

theorem summed (x : X) : r.top (F (F x)) + r.other (r.V (r.V x)) =
    (secondTrace*7) • r.P x := by
  have a := r.traceAtSquare x
  have b := r.trace (r.V (r.V x))
  rw [r.fv,mapCoeff r.fAdd,r.fv,mapCoeff r.pAdd,mapCoeff r.pAdd,
    ← IntModule.mul_zsmul] at b
  have c := congrArg (fun z : X => (3-2*p+(p+9)) • z) (r.trace x)
  rw [IntModule.zsmul_add,← IntModule.mul_zsmul] at c
  have eliminate {u v w : X} (e : u+v=w) : u=w-v := by grind
  rw [AddCommMonoid.add_comm] at b
  unfold top other
  rw [eliminate a,eliminate b]
  clear a b
  rw [show secondTrace*7 = (3-2*p+(p+9))*(3-2*p) - 2*(p*p) by decide,
    IntModule.sub_zsmul _ (2*(p*p)),← c,IntModule.mul_zsmul 2 (p*p),
    IntModule.add_zsmul (3-2*p),IntModule.add_zsmul (3-2*p)]
  clear c
  grind

theorem second (x : X) :
    r.U h (F (F x)) + r.W h (r.V (r.V x)) = secondTrace • r.P x := by
  obtain ⟨y,rfl⟩ := r.sevenths x
  rw [mapCoeff r.fAdd,mapCoeff r.fAdd,mapCoeff r.vAdd,mapCoeff r.vAdd,
    r.uSeven h,r.wSeven h,r.summed,mapCoeff r.pAdd,IntModule.mul_zsmul]

noncomputable def pair (r : SevenFactor F) (h : r.RationalSeven) : Conjugates F where
  V := r.V
  P := r.P
  U := r.U h
  W := r.W h
  t := 3
  s := secondTrace
  fAdd := r.fAdd
  vAdd := r.vAdd
  pAdd := r.pAdd
  uAdd := r.uAdd h
  wAdd := r.wAdd h
  onto := r.onto
  fv := r.fv
  vf := r.vf
  exchange := r.exchange
  trace := r.trace
  first := r.first h
  second := r.second h
  outside := by decide
  sevenths := r.sevenths

variable (L : Adjoints (OrdinarySites X))

theorem numeratorDual (frob : L.rel () () F r.V) (proj : L.rel () () r.P r.P) :
    L.rel () () r.top r.other := by
  have raw := L.sum (L.comp proj (L.comp frob frob)) (L.scale proj (p+9))
  apply L.changeMaps raw
  · intro x
    rw [top,r.project]
  · intro x
    rfl

/-- Cancel multiplication by seven on the argument, where it is onto. -/
theorem dualUnique (frob : L.rel () () F r.V) (proj : L.rel () () r.P r.P)
    {g : X → X} (given : L.rel () () (r.U h) g) : g = r.W h := by
  have seven := L.transfer (L.scale given 7) (r.numeratorDual L frob proj)
    (fun x => (mapCoeff (r.uAdd h) 7 x).symm.trans (r.uSeven h x))
  funext x
  obtain ⟨y,rfl⟩ := r.sevenths x
  rw [mapCoeff (L.additive (L.swap given)),r.wSeven h]
  exact seven y

/-- The product adjunction relation contains the geometric additive maps.
    A local frame for [7] allows regularity of the numerator to descend. -/
structure ProductModel {k : Type} [Field k] (A : ThetaSections.Space k X)
    (L : Adjoints (OrdinarySites X)) : Prop where
  cover : ThetaSections.FiniteCover A (fun z => (7:Int) • z)
  regular : ∀ {u v}, L.rel () () u v → ThetaSections.Regular A A u
  adjoint : ∀ u : X → X, (∀ x y, u (x+y) = u x + u y) →
    ThetaSections.Regular A A u → ∃ v, L.rel () () u v

theorem component {k : Type} [Field k] {A : ThetaSections.Space k X}
    (model : ProductModel A L) (frob : L.rel () () F r.V) (proj : L.rel () () r.P r.P) :
    L.rel () () (r.U h) (r.W h) := by
  have mul : (r.U h) ∘ (fun x => (7:Int) • x) = r.top := funext (r.uSeven h)
  have reg : ThetaSections.Regular A A (r.U h) := by
    apply model.cover.cancel
    rw [mul]
    exact model.regular (r.numeratorDual L frob proj)
  obtain ⟨g,hg⟩ := model.adjoint _ (r.uAdd h) reg
  rw [← r.dualUnique h L frob proj hg]
  exact hg

/-- A pre-existing conjugate pair forces the same rationality test.
    No choice of the traces is involved in this direction. -/
theorem iffPair : r.RationalSeven ↔
    ∃ c : Conjugates F, c.V = r.V ∧ c.P = r.P := by
  constructor
  · exact fun yes => ⟨r.pair yes,rfl,rfl⟩
  rintro ⟨c,_,_⟩
  apply r.criterion.mpr
  refine ⟨fun x => r.P (c.lam x),fun x y => ?_,fun x => ?_⟩
  · simp only [c.lamAdd,r.pAdd]
  · dsimp only
    rw [mapCoeff c.lamAdd,c.order,shift,r.pAdd,r.pAdd,
      mapCoeff r.pAdd,mapCoeff r.pAdd,top,IntModule.add_zsmul]
    grind

/-- Transport a single three-torsion seed through the given identification.
    The projection on the second copy is conjugated by the identification. -/
theorem compatible {Y : Type} [IntModule Y] {G : Y → Y}
    (gAdd : ∀ x y, G (x+y) = G x + G y)
    (i : X → Y) (j : Y → X) (iAdd : ∀ x y, i (x+y) = i x + i y)
    (jAdd : ∀ x y, j (x+y) = j x + j y)
    (ji : ∀ x, j (i x) = x) (ij : ∀ y, i (j y) = y)
    (comm : ∀ x, G (i x) = i (F x))
    (proj : ∀ x, r.P (r.P x) = r.P x)
    (thirds : ∀ x, ∃ y, y+y+y = (x:X)) {z : X} (hz : Three z) (nz : z ≠ 0)
    (yes : r.RationalSeven) :
    ∃ u : Jordan.Seed F, ∃ v : Jordan.Seed G,
      u.P = r.P ∧ v.P = (fun y => i (r.P (j y))) ∧ i u.x = v.x ∧
      ∀ d w, i (u.read d w) = v.read (-d) (w.2,w.1) := by
  obtain ⟨u,up⟩ := (r.pair yes).seedExists proj thirds hz nz
  change u.P = r.P at up
  have move (x : X) : Jordan.N G (i x) = i (Jordan.N F x) := by
    simp only [Jordan.N,comm,AddCommGroup.sub_eq_add_neg,iAdd,mapNeg iAdd]
  let v : Jordan.Seed G := {
    add := gAdd
    P := fun y => i (r.P (j y))
    pAdd := fun x y => by rw [jAdd,r.pAdd,iAdd]
    exchange := by
      intro y
      obtain ⟨x,rfl⟩ : ∃ x, i x = y := ⟨j y,ij y⟩
      rw [comm,ji,ji,r.exchange,AddCommGroup.sub_eq_add_neg,iAdd,mapNeg iAdd,comm,
        AddCommGroup.sub_eq_add_neg]
    x := i u.x
    torsion := Jordan.threeImage iAdd u.torsion
    axis := by rw [ji,← up,u.axis]
    moved := by
      intro e
      rw [move] at e
      have eq := congrArg j e
      rw [ji,mapZero jAdd] at eq
      exact u.moved eq
    nil := by rw [move,move,u.nil,mapZero iAdd] }
  exact ⟨u,v,up,rfl,rfl,u.swap v iAdd comm rfl⟩

variable {d : Fin 3} {K : Triple → Plane → Prop} {l : DeckData d K}

noncomputable def surface (r : SevenFactor l.ar.FA) (yes : r.RationalSeven)
    (elliptic : ∀ x, l.ar.pi (l.ar.pi x) = -(p • x))
    (thirds : ∀ x : l.geom.A, ∃ y, y+y+y = x) : Surface l :=
  ⟨r.pair yes,elliptic,thirds⟩

noncomputable def change {g : ThetaCover.Diagram} {smooth : Duals l.geom g}
    (r : SevenFactor l.ar.FA) (yes : r.RationalSeven)
    {k : Type} [Field k] {A : ThetaSections.Space k l.geom.A}
    (D : Adjoints (OrdinarySites l.geom.A)) (model : ProductModel A D)
    (frob : D.rel () () l.ar.FA r.V) (proj : D.rel () () r.P r.P)
    (transport : ∀ {u v w : l.geom.A → l.geom.A}, D.rel () () u v →
      (∀ x, v ((r.pair yes).H x) = (r.pair yes).H (w x)) → smooth.rel .A .A u w) :
    ThetaChange (l:=l) (r.pair yes) smooth :=
  ⟨D,frob,proj,r.component yes D model frob proj,transport⟩

#print axioms topAdd
#print axioms project
#print axioms traceAtSquare
#print axioms torsionTest
#print axioms criterion
#print axioms uAdd
#print axioms uSeven
#print axioms wAdd
#print axioms first
#print axioms wSeven
#print axioms residue
#print axioms summed
#print axioms second
#print axioms numeratorDual
#print axioms dualUnique
#print axioms component
#print axioms iffPair
#print axioms compatible

end SevenFactor
end ThetaWitness
