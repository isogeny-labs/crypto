import Frobenius
import Divisors

namespace ThetaWitness

/-! Derive the normal form of the graph from its two distinct Frobenius lines. -/
structure Identification (d : Fin 3) (g : Plane → Plane) : Prop where
  additive : ∀ x y, g (sumPlane x y) = sumPlane (g x) (g y)
  faithful : Function.Injective g
  frobenius : ∀ z, g (onPlane d z) = onPlane d (g z)

private theorem linear3 {d : Fin 3} {g : Plane → Plane} (h : Identification d g)
    (n : Fin 3) (z : Plane) : g (timesPlane n z) = timesPlane n (g z) := by
  have h0 : ∀ v : Plane, sumPlane v v = v → v = (0,0) := by
    intro ⟨m,n⟩; revert m n; decide
  have zero : g (0,0) = (0,0) := h0 _ (h.additive (0,0) (0,0)).symm
  have cases3 : n=0 ∨ n=1 ∨ n=2 := by omega
  rcases cases3 with rfl | rfl | rfl
  · have e : ∀ v : Plane, timesPlane 0 v = (0,0) := by
      intro ⟨m,n⟩; revert m n; decide
    rw [e,e,zero]
  · have e : ∀ v : Plane, timesPlane 1 v = v := by
      intro ⟨m,n⟩; revert m n; decide
    rw [e,e]
  · have e : ∀ v : Plane, timesPlane 2 v = sumPlane v v := by
      intro ⟨m,n⟩; revert m n; decide
    rw [e,e,h.additive]

theorem graphCoordinates {d : Fin 3} {g : Plane → Plane} (hd : d ≠ 0)
    (h : Identification d g) : ∃ v u : Fin 3, v ≠ 0 ∧ u ≠ 0 ∧ g = identify v u := by
  have axes : ∀ i : Fin 3, onPlane i (1,0) = timesPlane i (1,0) ∧
      onPlane i (0,1) = timesPlane (-i) (0,1) := by decide
  have lines : ∀ (i : Fin 3) (z : Plane), i ≠ 0 →
      (onPlane i z = timesPlane i z → z.2 = 0) ∧
      (onPlane i z = timesPlane (-i) z → z.1 = 0) := by
    intro i ⟨m,n⟩; revert i m n; decide +kernel
  have one : (g (1,0)).2 = 0 := (lines d _ hd).1 (by
    rw [← h.frobenius,(axes d).1,linear3 h])
  have two : (g (0,1)).1 = 0 := (lines d _ hd).2 (by
    rw [← h.frobenius,(axes d).2,linear3 h])
  let v := (g (1,0)).1
  let u := (g (0,1)).2
  have one' : g (1,0) = (v,0) := Prod.ext rfl one
  have two' : g (0,1) = (0,u) := Prod.ext two rfl
  have decomp : ∀ z : Plane, z = sumPlane (timesPlane z.1 (1,0)) (timesPlane z.2 (0,1)) := by
    intro ⟨m,n⟩; revert m n; decide
  have form : g = identify v u := by
    funext z
    calc
      g z = g (sumPlane (timesPlane z.1 (1,0)) (timesPlane z.2 (0,1))) := congrArg g (decomp z)
      _ = identify v u z := by
        rw [h.additive,linear3 h,linear3 h,one',two']
        exact (by intro i j ⟨m,n⟩; revert i j m n; decide +kernel : ∀ i j : Fin 3, ∀ a : Plane,
          sumPlane (timesPlane a.1 (i,0)) (timesPlane a.2 (0,j)) = identify i j a) v u z
  have z0 : g (0,0) = (0,0) := by
    rw [form]
    exact (by decide : ∀ i j, identify i j (0,0) = (0,0)) _ _
  refine ⟨v,u,?_,?_,form⟩
  · intro eq
    rw [eq,← z0] at one'
    exact (by decide : ((1,0) : Plane) ≠ (0,0)) (h.faithful one')
  · intro eq
    rw [eq,← z0] at two'
    exact (by decide : ((0,1) : Plane) ≠ (0,0)) (h.faithful two')


/-- Source order puts the sign-e component first. The argument of g
    is the residue class in W_e/H_e, in opposite-sign, sign-e order. -/
def inGraph (g : Plane → Plane) (w : Lift) (z : Plane) : Prop :=
  ∃ i j k : Fin 3, w = ((embed i,embed j),(0,embed k)) ∧ z = g (k,i)

def coverS (w : Lift) : Lift := (timesS w.1,timesS w.2)

theorem kernelLifts (g : Plane → Plane) (w : Lift) (z : Plane) :
    inGraph g (coverS w) z ↔ ∃ r y t : Fin 3, ∃ x : Fin 9,
      w = sourcePoint r y t x ∧ z = g (y,low x) := by
  constructor
  · obtain ⟨⟨a,b⟩,⟨c,d⟩⟩ := w
    rintro ⟨i,j,k,e,rfl⟩
    change ((3*b,a),(3*d,c)) = ((embed i,embed j),(0,embed k)) at e
    have h : ∀ m : Fin 9, ∀ n : Fin 3, 3*m = embed n → low m = n := by decide
    have h1 : 3*b=embed i := congrArg (fun l : Lift => l.1.1) e
    have h2 : a=embed j := congrArg (fun l : Lift => l.1.2) e
    have h3 : 3*d=0 := congrArg (fun l : Lift => l.2.1) e
    have h4 : c=embed k := congrArg (fun l : Lift => l.2.2) e
    refine ⟨j,k,high d,b,?_,by rw [h b i h1]⟩
    exact Prod.ext (Prod.ext h2 rfl) (Prod.ext h4 ((liftShape d 0).1.mp h3))
  · rintro ⟨r,y,t,x,rfl,rfl⟩
    have ⟨h1,h2,_⟩ := sourceLift r y t x
    refine ⟨low x,r,y,?_,rfl⟩
    exact Prod.ext h1 h2


def sectionW (x : Plane) : Triple := (x.2,0,x.1)

structure KernelData (d : Fin 3) (K : Triple → Plane → Prop) : Prop where
  total : ∀ a, ∃ z, K a z
  add : ∀ {a b z w}, K a z → K b w → K (addW a b) (sumPlane z w)
  sub : ∀ {a b z w}, K a z → K b w → K (subW a b) (subPlane z w)
  prym : ∀ z, K (0,0,0) z → z = (0,0)
  axis : ∀ j, K (0,j,0) (0,0)
  onto : ∀ z, ∃ a, K a z
  frob : ∀ {a z}, K a z → K (frobW d a) (onPlane d z)

variable {d : Fin 3} {K : Triple → Plane → Prop}

private theorem singleValue (h : KernelData d K) {a : Triple} {z w : Plane}
    (hz : K a z) (hw : K a w) : z = w := by
  have eq : ∀ v : Triple, subW v v = (0,0,0) := by
    intro ⟨i,j,k⟩; revert i j k; decide
  have diff := h.sub hz hw
  rw [eq] at diff
  exact (by intro ⟨i,j⟩ ⟨k,l⟩; revert i j k l; decide +kernel :
    ∀ x y : Plane, subPlane x y = (0,0) → x = y) z w (h.prym _ diff)

private def codeW (a : Triple) : Fin 27 :=
  ⟨9*a.1.val+3*a.2.1.val+a.2.2.val, by omega⟩

private theorem codeInjective : Function.Injective codeW := by
  intro ⟨i,j,k⟩ ⟨x,y,z⟩ eq
  have e := congrArg Fin.val eq
  simp only [codeW] at e
  have a : i = x := by omega
  have b : j = y := by omega
  have c : k = z := by omega
  rw [a,b,c]

/-- The relation K is the actual zero test in the two charts. The kernel
    of the ordinary quotient is specified as (F−d)V, before computing W. -/
structure DeckData (d : Fin 3) (K : Triple → Plane → Prop) where
  geom : ThetaCover.Diagram
  ar : Arithmetic d geom
  divisors : ThetaCover.Divisors geom
  ellAll : ∀ b : geom.D, ThetaCover.Diagram.Three b → ∃ z, ar.ell z = b
  Q : Type
  zeroQ : Q
  toQ : geom.Z → Q
  quotient : geom.A → Q
  zero : toQ 0 = zeroQ
  compose : ∀ x, toQ (geom.theta x) = quotient x.1
  kernelImage : ∀ a, quotient a = zeroQ ↔ ∃ v, ar.read (differenceV d v) = a
  coords : ∀ w z, K w z ↔ geom.theta (ar.ord w,ar.ell z,-ar.ell z) = 0

namespace DeckData
variable (h : DeckData d K)
abbrev ord := h.ar.ord
abbrev ell := h.ar.ell

theorem invariant : h.geom.Descent := h.divisors.descend

theorem descend : h.geom.Invariants := h.geom.reflectionOnFixed h.invariant

theorem kernelU (hd : d ≠ 0) (a : h.geom.A) :
    h.quotient a = h.zeroQ ↔ ∃ w, h.ord w = a := by
  rw [h.kernelImage]
  constructor
  · rintro ⟨v,rfl⟩
    obtain ⟨w,e⟩ := (imageW d hd _).mp ⟨v,rfl⟩
    exact ⟨w,congrArg h.ar.read e⟩
  · rintro ⟨w,rfl⟩
    obtain ⟨v,e⟩ := (imageW d hd _).mpr ⟨w,rfl⟩
    exact ⟨v,congrArg h.ar.read e⟩

include h

theorem add {a b : Triple} {z w : Plane} (hz : K a z) (hw : K b w) :
    K (addW a b) (sumPlane z w) := by
  apply (h.coords _ _).mpr
  have plus : h.ar.ord (addW a b) = h.ar.ord a + h.ar.ord b :=
    h.ar.readAdd (inW a) (inW b)
  rw [plus,h.ar.ellAdd,Lean.Grind.AddCommGroup.neg_add,h.geom.thetaAdd,
    (h.coords _ _).mp hz,(h.coords _ _).mp hw,Lean.Grind.AddCommMonoid.add_zero]

theorem sub {a b : Triple} {z w : Plane} (hz : K a z) (hw : K b w) :
    K (subW a b) (subPlane z w) := by
  apply (h.coords _ _).mpr
  have neg : ∀ x y : h.geom.D, -(x-y) = -x - -y := by intro x y; grind
  rw [h.ar.onSub,h.ar.ellSub,neg,h.geom.thetaSub,
    (h.coords _ _).mp hz,(h.coords _ _).mp hw]
  grind

theorem frob (hd : d ≠ 0) {a z} (hz : K a z) : K (frobW d a) (onPlane d z) :=
  (h.coords _ _).mpr (h.ar.onKernel hd a z ((h.coords _ _).mp hz))

theorem ontoPlane (hd : d ≠ 0) (z : Plane) : ∃ w, K w z := by
  obtain ⟨a,e⟩ := h.geom.antiPreimage h.invariant _ (h.ar.ellThree z)
  have q := (h.compose (a,h.ell z,-h.ell z)).symm
  rw [e,h.zero] at q
  obtain ⟨w,hw⟩ := (h.kernelU hd a).mp q
  refine ⟨w,(h.coords _ _).mpr ?_⟩
  change h.ar.ord w = a at hw
  rw [hw]
  exact e
end DeckData

/-- Each kernel point projects into W. The projection to the 27 ordinary
    triples is bijective by vertical injectivity and the lower count. -/
theorem kernelCoordinates (h : DeckData d K) (hd : d ≠ 0) :
    ∃ lab : h.geom.Kernel → Triple, (∀ x, h.ord (lab x) = x.val.1) ∧
      Function.Injective lab ∧ ∀ a, ∃ x, lab x = a := by
  have has : ∀ x : h.geom.Kernel, ∃ w, h.ord w = x.val.1 := by
    intro x
    apply (h.kernelU hd _).mp
    rw [← h.compose x.val,x.property,h.zero]
  let lab := fun x => Classical.choose (has x)
  have chart : ∀ x, h.ord (lab x) = x.val.1 := fun x => Classical.choose_spec (has x)
  have inj : Function.Injective lab := by
    intro x y e
    apply h.geom.ordinaryInjective h.descend
    change x.val.1 = y.val.1
    rw [← chart,← chart,e]
  refine ⟨lab,chart,inj,?_⟩
  intro a
  obtain ⟨x,hx⟩ := h.divisors.coversLabels h.ar.torsion (fun x => codeW (lab x))
    (fun _ _ eq => inj (codeInjective eq)) (codeW a)
  exact ⟨x,codeInjective hx⟩

theorem kernelTotal (h : DeckData d K) (hd : d ≠ 0) (a : Triple) : ∃ z, K a z := by
  obtain ⟨lab,chart,_,surj⟩ := kernelCoordinates h hd
  obtain ⟨x,rfl⟩ := surj a
  have ⟨_,hb,hc⟩ := h.geom.support x.val x.property
  obtain ⟨z,hz⟩ := h.ellAll _ hb
  refine ⟨z,(h.coords _ _).mpr ?_⟩
  change h.geom.theta (h.ord (lab x),h.ell z,-h.ell z) = 0
  change h.ell z = x.val.2.1 at hz
  rw [chart,hz,← hc]
  exact x.property

theorem prymKernel (h : DeckData d K) (z : Plane) (hz : K (0,0,0) z) : z = (0,0) := by
  have e := (h.coords _ _).mp hz
  rw [show h.ar.ord (0,0,0) = 0 from h.ar.readZero] at e
  exact h.ar.ellInj ((h.geom.vertical h.descend _ _ e).1.trans h.ar.ellZero.symm)

/-- Squaring Frobenius and subtracting the original kernel point kills
    the plane coordinate. Its ordinary differences fill the middle axis. -/
theorem middleAxis (h : DeckData d K) (hd : d ≠ 0) (j : Fin 3) :
    K (0,j,0) (0,0) := by
  obtain ⟨z,hz⟩ := kernelTotal h hd (-d*j,0,0)
  have e := h.sub (h.frob hd (h.frob hd hz)) hz
  have triv : ∀ b : Fin 3, ∀ v : Plane, b ≠ 0 →
      subPlane (onPlane b (onPlane b v)) v = (0,0) := by
    intro b ⟨x,y⟩; revert b x y; decide +kernel
  have drift := secondDifference d hd j
  dsimp only at drift
  rw [drift,triv _ _ hd] at e
  exact e

theorem factorKernels (h : DeckData d K) (hd : d ≠ 0) : KernelData d K :=
  ⟨kernelTotal h hd,h.add,h.sub,prymKernel h,middleAxis h hd,h.ontoPlane hd,h.frob hd⟩

def graphAt (K : Triple → Plane → Prop) (w : Lift) (z : Plane) : Prop :=
  ∃ i j k : Fin 3, w = ((embed i,embed j),(0,embed k)) ∧ K (i,j,k) z

/-- Recover the whole relation from the two factor kernels and surjectivity.
    Both projections are total. -/
theorem kernelGraph (h : KernelData d K) :
    ∃ g : Plane → Plane, Identification d g ∧
      (∀ a z, K a z ↔ z = g (projectW a)) ∧
      (∀ w z, graphAt K w z ↔ inGraph g w z) := by
  let g := fun x => Classical.choose (h.total (sectionW x))
  have sec : ∀ x, K (sectionW x) (g x) := fun x =>
    Classical.choose_spec (h.total (sectionW x))
  have full : ∀ a, K a (g (projectW a)) := by
    intro a
    have axis := h.axis a.2.1
    have eq : ∀ b : Triple, addW (sectionW (projectW b)) (0,b.2.1,0) = b := by
      intro ⟨i,j,k⟩; revert i j k; decide
    have unit : ∀ z : Plane, sumPlane z (0,0) = z := by
      intro ⟨i,j⟩; revert i j; decide
    have H := h.add (sec (projectW a)) axis
    rwa [eq,unit] at H
  have rel : ∀ a z, K a z ↔ z = g (projectW a) := by
    intro a z
    exact ⟨fun hz => singleValue h hz (full a),fun e => e.symm ▸ full a⟩
  refine ⟨g,⟨?_,?_,?_⟩,rel,?_⟩
  · intro x y
    exact singleValue h (sec (sumPlane x y)) (h.add (sec x) (sec y))
  · apply planeInjective
    intro z
    obtain ⟨a,hz⟩ := h.onto z
    exact ⟨projectW a,((rel a z).mp hz).symm⟩
  · intro x
    exact ((rel _ _).mp (h.frob (sec x))).symm
  · intro w z
    constructor
    · rintro ⟨i,j,k,e,hz⟩
      exact ⟨i,j,k,e,(rel _ _).mp hz⟩
    · rintro ⟨i,j,k,e,hz⟩
      exact ⟨i,j,k,e,(rel _ _).mpr hz⟩


/-- The ordinary kernel is determined by the graph, without specifying
    the deck characters or their Frobenius action. -/
theorem ordinaryKernel (h : DeckData d K) (hd : d ≠ 0) (a : Triple) :
    K a (0,0) ↔ projectW a = (0,0) := by
  obtain ⟨g,hg,rel,_⟩ := kernelGraph (factorKernels h hd)
  have zero : (0,0) = g (0,0) := (rel _ _).mp (middleAxis h hd 0)
  rw [rel]
  exact ⟨fun e => hg.faithful (e.symm.trans zero),fun e => by rw [e]; exact zero⟩

/-- The signs of the actual source and target are not supplied as hypotheses. -/
theorem mapsKernel {dir : Fin 3} {g g' : Plane → Plane}
    (hd : dir ≠ 0) (hg : Identification dir g) (hh : Identification (-dir) g') :
    ∃ s : Fin 3, s ≠ 0 ∧ ∀ w z, inGraph g (coverS w) z →
      ∃ z', inGraph g' ((image s w).2,(image s w).1) z' ∧
        onAnti (block dir) z = anti z' := by
  have ht : -dir ≠ 0 := (by decide : ∀ x : Fin 3, x ≠ 0 → -x ≠ 0) dir hd
  obtain ⟨v,u,hv,hu,rfl⟩ := graphCoordinates hd hg
  obtain ⟨a,b,ha,hb,rfl⟩ := graphCoordinates ht hh
  obtain ⟨s,hs,gmap⟩ := graphImage dir v u a b hd hv hu ha hb
  refine ⟨s,hs,?_⟩
  intro w z hz
  obtain ⟨r,y,t,x,rfl,rfl⟩ := (kernelLifts _ w z).mp hz
  obtain ⟨i,j,l,ord,pr⟩ := gmap r y t x
  refine ⟨identify a b (i,j),?_,pr⟩
  rw [ord]
  exact ⟨j,l,i,rfl,rfl⟩

/-- Ordinary nine-torsion with the two S-components in source order
    for the corresponding product. -/
structure Chart (h : DeckData d K) where
  read : Lift → h.geom.A
  inj : Function.Injective read
  matchW : ∀ i j k, read ((embed i,embed j),(0,embed k)) = h.ord (i,j,k)
  S : h.geom.A → h.geom.A
  add : ∀ x y, S (x+y) = S x + S y
  square : ∀ x, S (S x) = x+x+x
  all : ∀ a, ThetaCover.Diagram.Three (a+a+a) → ∃ w, read w = a
  action : ∀ w, S (read w) = read (coverS w)

namespace Chart
variable {h : DeckData d K} (c : Chart h)

def point (w : Lift) (z : Plane) : h.geom.Product := (c.read w,h.ell z,-h.ell z)
def cover (x : h.geom.Product) : h.geom.Z := h.geom.theta (c.S x.1,x.2)

/-- If S a is three-torsion, then a is nine-torsion. -/
theorem lift (a : h.geom.A) (e : ThetaCover.Diagram.Three (c.S a)) : ∃ w, c.read w = a := by
  apply c.all
  have zero : c.S 0 = 0 := by
    have t := c.add 0 0
    rw [Lean.Grind.AddCommMonoid.add_zero] at t
    grind
  unfold ThetaCover.Diagram.Three at e ⊢
  have eq := congrArg c.S e
  rw [c.add,c.add,c.square,zero] at eq
  exact eq

theorem membership (hd : d ≠ 0) (w : Lift) (z : Plane) :
    h.geom.theta (c.point w z) = 0 ↔ graphAt K w z := by
  constructor
  · intro e
    have q := (h.compose (c.point w z)).symm
    rw [e,h.zero] at q
    obtain ⟨⟨i,j,k⟩,hw⟩ := (h.kernelU hd _).mp q
    have eq : w = ((embed i,embed j),(0,embed k)) := c.inj (hw.symm.trans (c.matchW i j k).symm)
    refine ⟨i,j,k,eq,(h.coords _ _).mpr ?_⟩
    change h.ord (i,j,k) = c.read w at hw
    change h.geom.theta (h.ord (i,j,k),h.ell z,-h.ell z) = 0
    rw [hw]
    exact e
  · rintro ⟨i,j,k,rfl,hz⟩
    unfold point
    rw [c.matchW]
    exact (h.coords _ _).mp hz

theorem coverKernel (hd : d ≠ 0) (x : h.geom.Product) :
    c.cover x = 0 ↔ ∃ w z, graphAt K (coverS w) z ∧ x = c.point w z := by
  constructor
  · intro e
    obtain ⟨ha,hb,hc⟩ := h.geom.support (c.S x.1,x.2) e
    obtain ⟨w,hw⟩ := c.lift x.1 ha
    obtain ⟨z,hz⟩ := h.ellAll _ hb
    change h.ell z = x.2.1 at hz
    have eq : x = c.point w z := by
      unfold point
      rw [hw,hz]
      exact Prod.ext rfl (Prod.ext rfl hc)
    refine ⟨w,z,(c.membership hd _ _).mp ?_,eq⟩
    rw [eq] at e
    change h.geom.theta (c.S (c.read w),h.ell z,-h.ell z) = 0 at e
    rw [c.action] at e
    exact e
  · rintro ⟨w,z,hz,rfl⟩
    change h.geom.theta (c.S (c.read w),h.ell z,-h.ell z) = 0
    rw [c.action]
    exact (c.membership hd _ _).mpr hz
end Chart

/-! Direct product forms on the cover. The ordinary coordinate is in the
    commutative basis 1,S,J,SJ. On the real part we use the basis 1,S.
    The Prym block is given by six times the actual homomorphism. -/
abbrev Ordinary := Int × Int × Int × Int
abbrev Form := (Int × Int) × Mat

def ordNorm : Ordinary → Int × Int
  | (a,b,c,d) => (a*a+3*b*b+R*(c*c+3*d*d),2*a*b+2*R*c*d)

def gramAt36 (n x y : Int) (u : Ordinary) (m : Mat) : Form :=
  let a := ordNorm u
  ((36*n*a.1,36*n*a.2),mm (mm (star m) (sym x y)) m)

def gram36 := gramAt36 3 2 (-1)

def sourceGram : Form := gram36 (0,1,0,0) (sym 6 0)

def signZ (s : Fin 3) : Int := if s = 1 then 1 else -1
def numerator (dir s : Fin 3) : Ordinary :=
  (52684*signZ s,0,-4*signZ dir*signZ s,0)
def targetGram (dir s : Fin 3) : Form := gram36 (numerator dir s) (block dir)
def timesForm (m : Int) (f : Form) : Form :=
  ((m*f.1.1,m*f.1.2),mm (sym m 0) f.2)

/-- Evaluate both full Gram matrices at either ordinary sign. -/
theorem gramIdentity (dir s : Fin 3) (hd : dir ≠ 0) (hs : s ≠ 0) :
    targetGram dir s = timesForm (p+1) sourceGram := by
  have d : dir = 1 ∨ dir = 2 := by omega
  have e : s = 1 ∨ s = 2 := by omega
  rcases d with rfl | rfl <;> rcases e with rfl | rfl <;> rfl


/-- Interface to a pair of polarized isogeny presentations. M is the type of
    base-field homomorphisms between the two Jacobians. L is the type from
    the source product to the target Jacobian. P and U are homomorphisms to the duals of
    the source Jacobian and source product. No map in M is supplied. -/
structure Covers (dir : Fin 3) (M L P U : Type) where
  left : Triple → Plane → Prop
  right : Triple → Plane → Prop
  leftKer : DeckData dir left
  rightKer : DeckData (-dir) right
  source : Chart leftKer
  target : Chart rightKer
  /- The ambient block acts on all ordinary nine-torsion and all Prym
     anti-diagonal points. The target chart uses the opposite order. -/
  move : Fin 3 → leftKer.geom.Product → rightKer.geom.Product
  action : ∀ s w z, s ≠ 0 → move s (source.point w z) =
    target.point ((image s w).2,(image s w).1) (prym dir z)
  /- h_s = Θ_target ∘ move_s. pre f means f ∘ d. -/
  h : Fin 3 → L
  pre : M → L
  eval : L → leftKer.geom.Product → rightKer.geom.Z
  composite : ∀ s x, s ≠ 0 → eval (h s) x = rightKer.geom.theta (move s x)
  quotient : ∀ l, (∀ x, source.cover x = 0 → eval l x = 0) → ∃ f, pre f = l
  /- Pullback into the dual Hom groups. rep encodes the form multiplied
     by 36 in the coordinates used in gram36. -/
  lambda : P
  pullTarget : M → P
  pullLift : L → U
  pullD : P → U
  rep : Form → U
  scaleP : Int → P → P
  scaleU : Int → U → U
  functorial : ∀ f, pullD (pullTarget f) = pullLift (pre f)
  cancel : Function.Injective pullD
  linear : ∀ n x, pullD (scaleP n x) = scaleU n (pullD x)
  homogeneous : ∀ n v, rep (timesForm n v) = scaleU n (rep v)
  inputForm : ∀ n x y, leftKer.geom.GramAt n x y →
    pullD lambda = rep (gramAt36 n x y (0,1,0,0) (sym 6 0))
  outputForm : ∀ n x y, rightKer.geom.GramAt n x y → ∀ s, s ≠ 0 →
    pullLift (h s) = rep (gramAt36 n x y (numerator dir s) (block dir))

variable {dir : Fin 3} {M L P U : Type}

theorem factorThroughCover (h : Covers dir M L P U) (hd : dir ≠ 0) :
    ∃ s : Fin 3, s ≠ 0 ∧ ∃ f : M, h.pre f = h.h s := by
  obtain ⟨g,hg,_,src⟩ := kernelGraph (factorKernels h.leftKer hd)
  obtain ⟨g',hg',_,tgt⟩ := kernelGraph (factorKernels h.rightKer
    ((by decide : ∀ b : Fin 3, b ≠ 0 → -b ≠ 0) dir hd))
  obtain ⟨s,hs,matchAll⟩ := mapsKernel hd hg hg'
  refine ⟨s,hs,h.quotient (h.h s) ?_⟩
  intro x hx
  obtain ⟨w,z,hz,rfl⟩ := (h.source.coverKernel hd x).mp hx
  obtain ⟨z',target,eq⟩ := matchAll w z ((src _ _).mp hz)
  rw [antiAction dir hd] at eq
  have zEq : prym dir z = z' := congrArg (fun y : (Bool × Plane) × (Bool × Plane) => y.1.2) eq
  rw [h.composite s _ hs,h.action s w z hs,zEq]
  exact (h.target.membership ((by decide : ∀ b : Fin 3, b ≠ 0 → -b ≠ 0) dir hd) _ _).mpr ((tgt _ _).mpr target)

/-- Existence of a morphism with the polarization equality. The argument
    factors an actual ambient morphism via the quotient law, then cancels d*. -/
theorem polarizedDescent (h : Covers dir M L P U) (hd : dir ≠ 0) :
    ∃ f : M, h.pullTarget f = h.scaleP (p+1) h.lambda ∧
      ∃ s : Fin 3, s ≠ 0 ∧ h.pre f = h.h s := by
  obtain ⟨s,hs,f,hf⟩ := factorThroughCover h hd
  refine ⟨f,h.cancel ?_,s,hs,hf⟩
  calc
    h.pullD (h.pullTarget f) = h.pullLift (h.pre f) := h.functorial f
    _ = h.pullLift (h.h s) := congrArg h.pullLift hf
    _ = h.rep (targetGram dir s) := h.outputForm 3 2 (-1) h.rightKer.geom.coefficients s hs
    _ = h.rep (timesForm (p+1) sourceGram) := congrArg h.rep (gramIdentity dir s hd hs)
    _ = h.scaleU (p+1) (h.rep sourceGram) := h.homogeneous _ _
    _ = h.scaleU (p+1) (h.pullD h.lambda) := congrArg (h.scaleU (p+1)) (h.inputForm 3 2 (-1) h.leftKer.geom.coefficients).symm
    _ = h.pullD (h.scaleP (p+1) h.lambda) := (h.linear _ _).symm

#print axioms graphCoordinates
#print axioms kernelLifts
#print axioms DeckData.invariant
#print axioms DeckData.descend
#print axioms DeckData.kernelU
#print axioms DeckData.add
#print axioms DeckData.sub
#print axioms DeckData.frob
#print axioms DeckData.ontoPlane
#print axioms middleAxis
#print axioms kernelCoordinates
#print axioms kernelTotal
#print axioms prymKernel
#print axioms ordinaryKernel
#print axioms factorKernels
#print axioms kernelGraph
#print axioms mapsKernel
#print axioms Chart.lift
#print axioms Chart.membership
#print axioms Chart.coverKernel
#print axioms gramIdentity
#print axioms factorThroughCover
#print axioms polarizedDescent

end ThetaWitness
