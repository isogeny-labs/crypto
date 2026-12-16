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
  g : Plane → Plane
  g' : Plane → Plane
  leftId : Identification dir g
  rightId : Identification (-dir) g'
  /- Geometric kernel of d = Θ_source(S,1). -/
  kerD : X → Prop
  point : Lift → Plane → X
  kernel : ∀ x, kerD x → ∃ w z, inGraph g (coverS w) z ∧ x = point w z
  /- The image in the target product, before applying Θ_target.
     The false flags in the lift computation are never used. -/
  move : Fin 3 → X → Y
  point' : Lift → ((Bool × Plane) × (Bool × Plane)) → Y
  action : ∀ s w z, s ≠ 0 → move s (point w z) =
    point' (image s w) (onAnti (block dir) z)
  kerTheta : Y → Prop
  target : ∀ w z, inGraph g' (w.2,w.1) z → kerTheta (point' w (anti z))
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
  obtain ⟨s,hs,matchAll⟩ := mapsKernel hd h.leftId h.rightId
  refine ⟨s,hs,h.quotient (h.h s) ?_⟩
  intro x hx
  obtain ⟨w,z,hz,rfl⟩ := h.kernel x hx
  obtain ⟨z',target,eq⟩ := matchAll w z hz
  apply h.composite s _ hs
  rw [h.action s w z hs,eq]
  exact h.target _ _ target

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
#print axioms mapsKernel
#print axioms gramIdentity
#print axioms factorThroughCover
#print axioms polarizedDescent

end ThetaWitness
