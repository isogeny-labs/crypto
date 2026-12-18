import Std

/-! The two polarized blocks and the graph at p = 1638609503. -/
namespace ThetaWitness

/-- Test the interval [a,a+2^k) with logarithmic recursion depth. -/
def interval (n a : Nat) : Nat → Bool
  | 0 => n % a != 0
  | k+1 => interval n a k && interval n (a+2^k) k

private theorem sound (n a k t : Nat) (h : interval n a k)
    (lo : a ≤ t) (hi : t < a+2^k) : ¬ t ∣ n := by
  induction k generalizing a with
  | zero =>
    have et : t = a := by simp at hi; omega
    simpa [interval,et,Nat.dvd_iff_mod_eq_zero] using h
  | succ k ih =>
    simp only [interval,Bool.and_eq_true] at h
    rw [Nat.pow_succ] at hi
    by_cases e : t < a+2^k
    · exact ih a h.1 lo e
    · exact ih (a+2^k) h.2 (by omega) (by omega)

def IsPrime (n : Nat) := 1 < n ∧ ∀ a b : Nat, a*b = n → a = 1 ∨ b = 1

private theorem certify (n k : Nat) (hn : 1 < n) (h : interval n 2 k)
    (bound : n < (2+2^k)*(2+2^k)) : IsPrime n := by
  refine ⟨hn,?_⟩
  intro a b e
  have ha : a ≠ 0 := by intro f; rw [f,Nat.zero_mul] at e; omega
  have hb : b ≠ 0 := by intro f; rw [f,Nat.mul_zero] at e; omega
  by_cases s : 2 ≤ a ∧ 2 ≤ b
  · have u : 2+2^k ≤ a := by
      have := sound n 2 k a
      have d : a ∣ n := ⟨b,e.symm⟩
      exact Nat.le_of_not_gt fun l => this h s.1 l d
    have v : 2+2^k ≤ b := by
      have d : b ∣ n := ⟨a,by rw [Nat.mul_comm,e]⟩
      exact Nat.le_of_not_gt fun l => sound n 2 k b h s.2 l d
    have := Nat.mul_le_mul u v
    omega
  · omega

theorem characteristic : IsPrime 1638609503 :=
  certify _ 16 (by decide) (by decide +kernel) (by decide)

theorem factors : IsPrime 17 ∧ IsPrime 1873 ∧ IsPrime 4201 ∧
    17*1873*4201 = (133764041:Nat) :=
  ⟨certify _ 2 (by decide) (by decide) (by decide),
   certify _ 6 (by decide) (by decide) (by decide),
   certify _ 6 (by decide) (by decide) (by decide), by decide⟩

def p : Int := 1638609503
def R : Int := 133764041

theorem fieldData :
    17 ≤ p ∧ p%12 = 11 ∧ (3-2*p)^2 < 4*p^2 ∧ (3-2*p)%p = 3 ∧
    4*p-3 = R*7^2 ∧ R%24 = 17 ∧ (3-2*p)^2-4*p^2 = (-3*R)*7^2 ∧
    57247^2 = 2*p+3 ∧ 52684^2+16*R = 3*(p+1) := by decide


/-- Quaternion coordinates 1, τ, π, τπ.  The matrices below are scaled by six. -/
abbrev Q := Int × Int × Int × Int
abbrev Mat := Q × Q × Q × Q

def addQ : Q → Q → Q
  | (a,b,c,d),(e,f,g,h) => (a+e,b+f,c+g,d+h)

def mulAt (p : Int) : Q → Q → Q
  | (a,b,c,d),(e,f,g,h) =>
    (a*e-3*b*f-p*c*g-3*p*d*h, a*f+b*e+p*(c*h-d*g),
     a*g+c*e+3*(d*f-b*h), a*h+d*e+b*g-c*f)

def mulQ := mulAt p

def negQ : Q → Q
  | (a,b,c,d) => (-a,-b,-c,-d)

theorem negScalar (r : Int) (x : Q) : mulAt r (-1,0,0,0) x = negQ x := by
  obtain ⟨a,b,c,d⟩ := x
  simp [mulAt,negQ]

def bar : Q → Q
  | (a,b,c,d) => (a,-b,-c,-d)

def gal : Q → Q
  | (a,b,c,d) => (a,-b,c,-d)

def mmAt (p : Int) : Mat → Mat → Mat
  | (a,b,c,d),(e,f,g,h) =>
    (addQ (mulAt p a e) (mulAt p b g),addQ (mulAt p a f) (mulAt p b h),
     addQ (mulAt p c e) (mulAt p d g),addQ (mulAt p c f) (mulAt p d h))

def mm := mmAt p

def star : Mat → Mat
  | (a,b,c,d) => (bar a,bar c,bar b,bar d)

def conjugate : Mat → Mat
  | (a,b,c,d) => (gal a,gal b,gal c,gal d)

def sym (a b : Int) : Mat :=
  ((a,0,0,0),(b,0,0,0),(b,0,0,0),(a,0,0,0))

def forward : Mat :=
  ((-6,0,-6,0),(3,57247,3,1),(-6,0,-6,0),(3,-57247,3,-1))
def reverseMap : Mat :=
  ((-3,-57247,3,-1),(-3,57247,3,1),(0,-114494,0,-2),(0,114494,0,2))

def entryOK : Q → Bool
  | (a,b,c,d) => a%3 == 0 && c%3 == 0 && (a/3-b)%2 == 0 &&
    (c/3-d)%2 == 0 && (b-d)%3 == 0

def integral : Mat → Bool
  | (a,b,c,d) => entryOK a && entryOK b && entryOK c && entryOK d

theorem pryms :
    integral forward ∧ integral reverseMap ∧
    conjugate forward = mm (sym 0 1) forward ∧
    conjugate reverseMap = mm reverseMap (sym 0 1) ∧
    mm (star forward) (sym 2 (-1)) = mm (sym 2 (-1)) reverseMap ∧
    mm reverseMap forward = sym (36*(p+1)) 0 ∧
    mm forward reverseMap = sym (36*(p+1)) 0 := by
  exact ⟨rfl,rfl,rfl,rfl,rfl,rfl,rfl⟩

theorem weights :
    mm (mm (star forward) (sym 2 (-1))) forward =
      sym (72*(p+1)) (-36*(p+1)) ∧
    mm (mm (star reverseMap) (sym 2 (-1))) reverseMap =
      sym (72*(p+1)) (-36*(p+1)) := ⟨rfl,rfl⟩

abbrev Plane := Fin 3 × Fin 3
def residue (v : Int) : Fin 3 := ⟨(v%3).toNat,by omega⟩

/-- Apply a numerator to lifts of a point, then divide by 6.
    The first component checks that both divisions by three are exact. -/
def onLift : Q → Plane → Bool × Plane
  | (a,b,c,d),(i,j) =>
    let x : Int := i.val
    let y : Int := j.val
    let u := (a+7*c)*x+(b-7*d)*y
    let v := -3*(b+7*d)*x+(a-7*c)*y
    (u%3 == 0 && v%3 == 0, residue (2*(u/3)),residue (2*(v/3)))

def onAnti : Mat → Plane → (Bool × Plane) × (Bool × Plane)
  | (a,b,c,d),z =>
    let neg := negQ
    (onLift (addQ a (neg b)) z, onLift (addQ c (neg d)) z)

theorem prymAction :
    (7*7+p)%9 = 0 ∧ (2*2+p)%9 = 0 ∧
    ∀ x y : Fin 3,
      onAnti forward (x,y) = ((true,0,x),(true,0,-x)) ∧
      onAnti reverseMap (x,y) = ((true,0,-x),(true,0,x)) := by decide +kernel

/-- On the component of sign e, write a lift as x+yS modulo nine.
    Coordinates are ordered source-sign first, opposite-sign second. -/
abbrev Local := Fin 9 × Fin 9
def timesS : Local → Local
  | (x,y) => (3*y,x)
def scale (t : Fin 9) : Local → Local
  | (x,y) => (t*x,t*y)
def low (x : Fin 9) : Fin 3 := ⟨x.val%3,by omega⟩
def high (x : Fin 9) : Fin 3 := ⟨x.val/3,by omega⟩
def embed (x : Fin 3) : Fin 9 := ⟨3*x.val,by omega⟩

/-- J=(2F-S)/7. On the e and -e components its values are -4e and 4e. -/
theorem ordinaryScalars :
    (4^2+R)%9 = 0 ∧ (52684-4*4 : Int)%9 = 0 ∧ (52684+4*4 : Int)%9 = 5 ∧
    ∀ e : Fin 9, (e=1 ∨ e = -1) →
    low (5*7*(-4*e)) = low e ∧
    52684+4*e*(-4*e) = 0 ∧ 52684+4*e*(4*e) = 5 := by decide +kernel

/-- Q_e S of a lift belongs to I_e exactly when Su is three-torsion
    on both components and its second component is on the S-kernel. -/
theorem liftShape : ∀ u v : Fin 9,
    ((3:Fin 9)*u = 0 ↔ u = embed (high u)) ∧
    timesS (timesS (u,v)) = scale 3 (u,v) := by decide +kernel

theorem sourceLift : ∀ r y z : Fin 3, ∀ x : Fin 9,
    timesS (embed r,x) = (embed (low x),embed r) ∧
    timesS (embed y,embed z) = (0,embed y) ∧
    scale 0 (embed r,x) = (0,0) ∧
    scale 5 (embed y,embed z) = (embed (-y),embed (-z)) := by decide +kernel

/-- W_e consists of all of the first three-torsion plane and the
    S-kernel on the second. The ordinary numerator sends W_e into H_{-e}. -/
theorem ordinaryDescent : ∀ i j l : Fin 3,
    scale 0 (embed i,embed j) = (0,0) ∧
    scale 5 (0,embed l) = (0,embed (-l)) := by decide

def identify (v u : Fin 3) (point : Plane) : Plane := (v*point.1,u*point.2)
def ordinary (s : Fin 3) (point : Plane) : Plane := (0,-s*point.1)
def prym (dir : Fin 3) (point : Plane) : Plane := (0,dir*point.1)

/-- Every Frobenius-compatible pair of graph identifications has a sign.
    dir=1 for split to exchanged and dir=-1 for exchanged to split. -/
theorem matchGraphs : ∀ dir v u r t : Fin 3, dir ≠ 0 → v ≠ 0 → u ≠ 0 → r ≠ 0 → t ≠ 0 →
    let s := -dir*v*t
    s ≠ 0 ∧ ∀ x y : Fin 3,
      identify r t (ordinary s (x,y)) = prym dir (identify v u (x,y)) := by decide +kernel

theorem commonSign : ∀ v u r t : Fin 3, v*u = -(r*t) → u*u=1 → t*t=1 →
    -v*t = r*u := by decide +kernel


/-- Use the two covers Θ_e(S,1) and Θ_{-e}.  In source order a kernel
    lift is indexed by r, y, z modulo three and x modulo nine. -/
abbrev Lift := Local × Local
def sourcePoint (r y z : Fin 3) (x : Fin 9) : Lift :=
  ((embed r,x),(embed y,embed z))
def sign9 (s : Fin 3) : Fin 9 := if s=1 then 1 else -1
def image (s : Fin 3) (w : Lift) : Lift :=
  (scale (sign9 s) (scale 0 w.1),scale (sign9 s) (scale 5 w.2))
def targetPoint (i j l : Fin 3) : Lift :=
  ((0,embed i),(embed j,embed l))

theorem liftedImage : ∀ s r y z : Fin 3, ∀ x : Fin 9, s ≠ 0 →
    image s (sourcePoint r y z x) = targetPoint 0 (-s*y) (-s*z) := by decide +kernel

def block (dir : Fin 3) : Mat := if dir=1 then forward else reverseMap
def anti (z : Plane) : (Bool × Plane) × (Bool × Plane) :=
  ((true,z),(true,-z.1,-z.2))

theorem antiAction (dir : Fin 3) (h : dir ≠ 0) (z : Plane) :
    onAnti (block dir) z = anti (prym dir z) := by
  obtain ⟨i,j⟩ := z
  have t := prymAction.2.2 i j
  have f : dir=1 ∨ dir=2 := by omega
  rcases f with rfl | rfl
  · change onAnti forward (i,j) = _
    rw [t.1]
    clear t
    revert i j
    decide
  · change onAnti reverseMap (i,j) = _
    rw [t.2]
    clear t
    revert i j
    decide

theorem graphImage (dir v u a b : Fin 3) (hd : dir ≠ 0) (hv : v ≠ 0)
    (hu : u ≠ 0) (ha : a ≠ 0) (hb : b ≠ 0) :
    ∃ s : Fin 3, s ≠ 0 ∧ ∀ (r y z : Fin 3) (x : Fin 9),
    ∃ i j l : Fin 3,
      image s (sourcePoint r y z x) = targetPoint i j l ∧
      onAnti (block dir) (identify v u (y,low x)) = anti (identify a b (i,j)) := by
  obtain ⟨hs,eq⟩ := matchGraphs dir v u a b hd hv hu ha hb
  let s := -dir*v*b
  refine ⟨s,hs,?_⟩
  intro r y z x
  refine ⟨0,-s*y,-s*z,liftedImage s r y z x hs,?_⟩
  rw [antiAction dir hd,← eq y (low x)]
  rfl

/-- Descent for arbitrary quotient presentations. Source and target record
    differences on the finite subgroup in their respective coordinates.
    Transport is the action of the ambient map on these differences. -/
theorem descent {X Y : Type} (src : Setoid X) (dst : Setoid Y)
    (old : X → X → Lift → Plane → Prop)
    (new : Y → Y → Lift → ((Bool × Plane) × (Bool × Plane)) → Prop)
    (ambient : Fin 3 → X → Y)
    (dir v u a b : Fin 3) (hd : dir ≠ 0) (hv : v ≠ 0)
    (hu : u ≠ 0) (ha : a ≠ 0) (hb : b ≠ 0)
    (kernel : ∀ m n, src.r m n → ∃ r y z x,
       old m n (sourcePoint r y z x) (identify v u (y,low x)))
    (transport : ∀ s m n l t, s ≠ 0 → old m n l t →
       new (ambient s m) (ambient s n) (image s l) (onAnti (block dir) t))
    (target : ∀ m n i j l, new m n (targetPoint i j l) (anti (identify a b (i,j))) →
       dst.r m n) :
    ∃ s : Fin 3, s ≠ 0 ∧ ∃ f : Quotient src → Quotient dst,
       ∀ m, f (Quotient.mk src m) = Quotient.mk dst (ambient s m) := by
  obtain ⟨s,hs,h⟩ := graphImage dir v u a b hd hv hu ha hb
  refine ⟨s,hs,Quotient.lift (fun m => Quotient.mk dst (ambient s m)) ?_,fun _ => rfl⟩
  intro m n mn
  obtain ⟨r,y,z,x,w⟩ := kernel m n mn
  obtain ⟨i,j,l,ord,pr⟩ := h r y z x
  have e := transport s m n _ _ hs w
  rw [ord,pr] at e
  exact Quotient.sound (target _ _ i j l e)

theorem pulledBack :
    3*(52684^2 + R*4^2) = 9*(p+1) := by decide

#print axioms characteristic
#print axioms factors
#print axioms fieldData
#print axioms negScalar
#print axioms pryms
#print axioms weights
#print axioms prymAction
#print axioms ordinaryScalars
#print axioms liftShape
#print axioms sourceLift
#print axioms ordinaryDescent
#print axioms matchGraphs
#print axioms commonSign
#print axioms liftedImage
#print axioms antiAction
#print axioms graphImage
#print axioms descent
#print axioms pulledBack

end ThetaWitness
