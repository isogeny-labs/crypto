import Witness

namespace ThetaWitness

/-! Derive the normal form of the graph from its two distinct Frobenius lines. -/
def sumPlane (x y : Plane) : Plane := (x.1+y.1,x.2+y.2)
def timesPlane (n : Fin 3) (x : Plane) : Plane := (n*x.1,n*x.2)
def onPlane (d : Fin 3) (x : Plane) : Plane := (d*x.1,-d*x.2)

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


/-! Kernels on W_e × Δ. The coordinates of W_e are i,j,k and H_e is
    the middle axis. On W_e, F acts by e + S/2 on the first component
    and by -e on the last axis. Here d = -e in F₃. -/
abbrev Triple := Fin 3 × Fin 3 × Fin 3
def addW (a b : Triple) : Triple := (a.1+b.1,a.2.1+b.2.1,a.2.2+b.2.2)
def subW (a b : Triple) : Triple := (a.1-b.1,a.2.1-b.2.1,a.2.2-b.2.2)
def subPlane (a b : Plane) : Plane := (a.1-b.1,a.2-b.2)
def frobW (d : Fin 3) (a : Triple) : Triple := (-d*a.1,-d*a.2.1+2*a.1,d*a.2.2)
def projectW (a : Triple) : Plane := (a.2.2,a.1)
def sectionW (x : Plane) : Triple := (x.2,0,x.1)

structure KernelData (d : Fin 3) (K : Triple → Plane → Prop) : Prop where
  size : ∃ f : Fin 27 → Triple × Plane, Function.Injective f ∧ ∀ i, K (f i).1 (f i).2
  add : ∀ {a b z w}, K a z → K b w → K (addW a b) (sumPlane z w)
  sub : ∀ {a b z w}, K a z → K b w → K (subW a b) (subPlane z w)
  prym : ∀ z, K (0,0,0) z → z = (0,0)
  ordinary : ∀ a, K a (0,0) ↔ projectW a = (0,0)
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

theorem kernelTotal (h : KernelData d K) (a : Triple) : ∃ z, K a z := by
  obtain ⟨f,inj,mem⟩ := h.size
  let c := fun i => codeW (f i).1
  have hi : Function.Injective c := by
    intro i j e
    have eq : (f i).1 = (f j).1 := codeInjective e
    exact inj (Prod.ext eq (singleValue h (mem i) (eq ▸ mem j)))
  let l := (List.finRange 27).map c
  have nd : l.Nodup := by
    unfold l List.Nodup
    rw [List.pairwise_map]
    exact (List.nodup_finRange 27).imp fun ne e => ne (hi e)
  have all : codeW a ∈ l := by
    by_cases ha : codeW a ∈ l
    · exact ha
    · have ext : (codeW a :: l).Nodup := List.nodup_cons.mpr ⟨ha,nd⟩
      have bad := ext.length_le_of_subset (l₂ := List.finRange 27) (by intro i _; simp)
      simp [l] at bad
  obtain ⟨i,_,e⟩ := List.mem_map.mp all
  exact ⟨(f i).2,codeInjective e ▸ mem i⟩


def neg3 (x : Plane) : Plane := (-x.1,-x.2)
def scalarW (b : Fin 3) (x : Triple) : Triple := (b*x.1,b*x.2.1,b*x.2.2)

/-- Geometric data on the three-torsion of the cover. Z stands for the
    Jacobian's geometric three-torsion. The invariant descent law says that
    deck-fixed classes come from the base, where reflection is inversion. -/
structure DeckData (d : Fin 3) (K : Triple → Plane → Prop) where
  size : ∃ f : Fin 27 → Triple × Plane, Function.Injective f ∧ ∀ i, K (f i).1 (f i).2
  add : ∀ {a b z w}, K a z → K b w → K (addW a b) (sumPlane z w)
  sub : ∀ {a b z w}, K a z → K b w → K (subW a b) (subPlane z w)
  frob : ∀ {a z}, K a z → K (frobW d a) (onPlane d z)
  Z : Type
  j : Plane → Z
  deck : Z → Z
  reflect : Z → Z
  inv : Z → Z
  push : Z → Plane
  faithful : Function.Injective deck
  anti : ∀ z, K (0,0,0) z → deck (j z) = deck (deck (j z))
  descend : ∀ b, deck b = b → reflect b = inv b
  fixed : ∀ z, reflect (j z) = j z
  pull : ∀ z, push (j z) = sumPlane z z
  negative : ∀ b, push (inv b) = neg3 (push b)
  character : Fin 3 → Triple
  distinct : Function.Injective character
  trivial : character 0 = (0,0,0)
  chars : ∀ a, K a (0,0) ↔ ∃ t, a = character t
  sign : ∀ t, frobW d (character t) = scalarW (-d) (character t)

/-- The two translates agree only at the origin on the anti-diagonal. -/
theorem prymKernel (h : DeckData d K) (z : Plane) (hz : K (0,0,0) z) : z = (0,0) := by
  have fixed := (h.faithful (h.anti z hz)).symm
  have eq := congrArg h.push ((h.fixed z).symm.trans (h.descend _ fixed))
  rw [h.negative,h.pull] at eq
  exact (by intro ⟨i,j⟩; revert i j; decide :
    ∀ u : Plane, sumPlane u u = neg3 (sumPlane u u) → u = (0,0)) z eq

/-- The characters fill exactly the middle axis of W. -/
theorem ordinaryKernel (h : DeckData d K) (hd : d ≠ 0) (a : Triple) :
    K a (0,0) ↔ projectW a = (0,0) := by
  have eig : ∀ (b : Fin 3) (x : Triple), b ≠ 0 →
      frobW b x = scalarW (-b) x → projectW x = (0,0) := by
    intro b ⟨i,j,k⟩; revert b i j k; decide +kernel
  have line : ∀ t, projectW (h.character t) = (0,0) :=
    fun t => eig d _ hd (h.sign t)
  constructor
  · intro ha
    obtain ⟨t,rfl⟩ := (h.chars a).mp ha
    exact line t
  · intro ha
    have axis : ∀ x, projectW x = (0,0) → x = (0,x.2.1,0) := by
      intro ⟨i,j,k⟩; revert i j k; decide
    let j := (h.character 1).2.1
    have e : h.character 1 = (0,j,0) := axis _ (line 1)
    have ne : j ≠ 0 := by
      intro he
      rw [he,← h.trivial] at e
      exact (by decide : (1 : Fin 3) ≠ 0) (h.distinct e)
    have gen := (h.chars (0,j,0)).mpr ⟨1,e.symm⟩
    have span : ∀ u v : Fin 3, u ≠ 0 → v = 0 ∨ v = u ∨ v = u+u := by decide
    rw [axis a ha]
    rcases span j a.2.1 ne with zero | one | two
    · rw [zero]
      exact (h.chars _).mpr ⟨0,h.trivial.symm⟩
    · rw [one]; exact gen
    · rw [two]; exact h.add gen gen

theorem factorKernels (h : DeckData d K) (hd : d ≠ 0) : KernelData d K :=
  ⟨h.size,h.add,h.sub,prymKernel h,ordinaryKernel h hd,h.frob⟩


def graphAt (K : Triple → Plane → Prop) (w : Lift) (z : Plane) : Prop :=
  ∃ i j k : Fin 3, w = ((embed i,embed j),(0,embed k)) ∧ K (i,j,k) z

/-- Recover the whole relation from the two factor kernels and the size.
    The Frobenius law is only needed to identify the two lines. -/
theorem kernelGraph (h : KernelData d K) :
    ∃ g : Plane → Plane, Identification d g ∧
      (∀ a z, K a z ↔ z = g (projectW a)) ∧
      (∀ w z, graphAt K w z ↔ inGraph g w z) := by
  let g := fun x => Classical.choose (kernelTotal h (sectionW x))
  have sec : ∀ x, K (sectionW x) (g x) := fun x =>
    Classical.choose_spec (kernelTotal h (sectionW x))
  have full : ∀ a, K a (g (projectW a)) := by
    intro a
    have axis := (h.ordinary (0,a.2.1,0)).mpr rfl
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
  · intro x y eq
    have H := h.sub (sec x) (sec y)
    have zero : ∀ z : Plane, subPlane z z = (0,0) := by
      intro ⟨i,j⟩; revert i j; decide
    rw [eq,zero] at H
    exact (by intro ⟨i,j⟩ ⟨k,l⟩; revert i j k l; decide +kernel :
      ∀ u v, projectW (subW (sectionW u) (sectionW v)) = (0,0) → u = v)
      x y ((h.ordinary _).mp H)
  · intro x
    exact ((rel _ _).mp (h.frob (sec x))).symm
  · intro w z
    constructor
    · rintro ⟨i,j,k,e,hz⟩
      exact ⟨i,j,k,e,(rel _ _).mp hz⟩
    · rintro ⟨i,j,k,e,hz⟩
      exact ⟨i,j,k,e,(rel _ _).mpr hz⟩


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

/-! Direct product forms on the cover. The ordinary coordinate is in the
    commutative basis 1,S,J,SJ. On the real part we use the basis 1,S.
    The Prym block is given by six times the actual homomorphism. -/
abbrev Ordinary := Int × Int × Int × Int
abbrev Form := (Int × Int) × Mat

def ordNorm : Ordinary → Int × Int
  | (a,b,c,d) => (a*a+3*b*b+R*(c*c+3*d*d),2*a*b+2*R*c*d)

def gram36 (u : Ordinary) (m : Mat) : Form :=
  let n := ordNorm u
  ((108*n.1,108*n.2),mm (mm (star m) (sym 2 (-1))) m)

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
    the source product to the target Jacobian. X and Y are geometric points
    on the respective products, P and U are homomorphisms to the duals of
    the source Jacobian and source product. No map in M is supplied. -/
structure Covers (dir : Fin 3) (X Y M L P U : Type) where
  left : Triple → Plane → Prop
  right : Triple → Plane → Prop
  leftKer : DeckData dir left
  rightKer : DeckData (-dir) right
  /- Geometric kernel of d = Θ_source(S,1). -/
  kerD : X → Prop
  point : Lift → Plane → X
  kernel : ∀ x, kerD x → ∃ w z, graphAt left (coverS w) z ∧ x = point w z
  /- The image in the target product, before applying Θ_target.
     The false flags in the lift computation are never used. -/
  move : Fin 3 → X → Y
  point' : Lift → ((Bool × Plane) × (Bool × Plane)) → Y
  action : ∀ s w z, s ≠ 0 → move s (point w z) =
    point' (image s w) (onAnti (block dir) z)
  kerTheta : Y → Prop
  target : ∀ w z, graphAt right (w.2,w.1) z → kerTheta (point' w (anti z))
  /- h_s = Θ_target ∘ move_s. pre f means f ∘ d. -/
  h : Fin 3 → L
  pre : M → L
  kills : L → X → Prop
  composite : ∀ s x, s ≠ 0 → kerTheta (move s x) → kills (h s) x
  quotient : ∀ l, (∀ x, kerD x → kills l x) → ∃ f, pre f = l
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
  inputForm : pullD lambda = rep sourceGram
  outputForm : ∀ s, s ≠ 0 → pullLift (h s) = rep (targetGram dir s)

variable {dir : Fin 3} {X Y M L P U : Type}

theorem factorThroughCover (h : Covers dir X Y M L P U) (hd : dir ≠ 0) :
    ∃ s : Fin 3, s ≠ 0 ∧ ∃ f : M, h.pre f = h.h s := by
  obtain ⟨g,hg,_,src⟩ := kernelGraph (factorKernels h.leftKer hd)
  obtain ⟨g',hg',_,tgt⟩ := kernelGraph (factorKernels h.rightKer
    ((by decide : ∀ b : Fin 3, b ≠ 0 → -b ≠ 0) dir hd))
  obtain ⟨s,hs,matchAll⟩ := mapsKernel hd hg hg'
  refine ⟨s,hs,h.quotient (h.h s) ?_⟩
  intro x hx
  obtain ⟨w,z,hz,rfl⟩ := h.kernel x hx
  obtain ⟨z',target,eq⟩ := matchAll w z ((src _ _).mp hz)
  apply h.composite s _ hs
  rw [h.action s w z hs,eq]
  exact h.target _ _ ((tgt _ _).mpr target)

/-- Existence of a morphism with the polarization equality. The argument
    factors an actual ambient morphism via the quotient law, then cancels d*. -/
theorem polarizedDescent (h : Covers dir X Y M L P U) (hd : dir ≠ 0) :
    ∃ f : M, h.pullTarget f = h.scaleP (p+1) h.lambda ∧
      ∃ s : Fin 3, s ≠ 0 ∧ h.pre f = h.h s := by
  obtain ⟨s,hs,f,hf⟩ := factorThroughCover h hd
  refine ⟨f,h.cancel ?_,s,hs,hf⟩
  calc
    h.pullD (h.pullTarget f) = h.pullLift (h.pre f) := h.functorial f
    _ = h.pullLift (h.h s) := congrArg h.pullLift hf
    _ = h.rep (targetGram dir s) := h.outputForm s hs
    _ = h.rep (timesForm (p+1) sourceGram) := congrArg h.rep (gramIdentity dir s hd hs)
    _ = h.scaleU (p+1) (h.rep sourceGram) := h.homogeneous _ _
    _ = h.scaleU (p+1) (h.pullD h.lambda) := congrArg (h.scaleU (p+1)) h.inputForm.symm
    _ = h.pullD (h.scaleP (p+1) h.lambda) := (h.linear _ _).symm

#print axioms graphCoordinates
#print axioms kernelLifts
#print axioms kernelTotal
#print axioms prymKernel
#print axioms ordinaryKernel
#print axioms factorKernels
#print axioms kernelGraph
#print axioms mapsKernel
#print axioms gramIdentity
#print axioms factorThroughCover
#print axioms polarizedDescent

end ThetaWitness
