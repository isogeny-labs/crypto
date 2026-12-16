import Basis

namespace ThetaIntersection
open ThetaWitness Lean.Grind
open ThetaCover.Diagram (mapNeg mapZero)
variable {d e : Fin 3} {K H : Triple → Plane → Prop}
/-- Coordinates on D[2] and D[9]. The integer maps use the bases
    (R,πR) and (τt₋,t₋). The D[3] chart is the triple of the second basis. -/
structure Frame (s : DeckData d K) where
  two : Int → Int → s.geom.D
  nine : Int → Int → s.geom.D
  kerTwo : ∀ i j, two i j = 0 ↔ i%2 = 0 ∧ j%2 = 0
  kerNine : ∀ i j, nine i j = 0 ↔ i%9 = 0 ∧ j%9 = 0
  sub : ∀ i j k l, nine (i-k) (j-l) = nine i j - nine k l
  triple : ∀ i j, nine (3*i) (3*j) = s.ell (residue i,residue j)

variable {s : DeckData d K} {t : DeckData e H}
variable {S : Frame s} {T : Frame t}
variable {f g : s.geom.D → t.geom.D} {q r : Q}

def along (q : Q) (i j : Int) := (q.1+7*q.2.2.1)*i+(q.2.1-7*q.2.2.2)*j
def across (q : Q) (i j : Int) := -3*(q.2.1+7*q.2.2.2)*i+(q.1-7*q.2.2.1)*j

/-- If the sixfold entry has coefficients q, evaluate it at one two-torsion
    basis vector and on nine-torsion. The input to f is multiplied by six. -/
structure Entry (S : Frame s) (T : Frame t) (q : Q) (f : s.geom.D → t.geom.D) : Prop where
  two : f (S.two 6 0) = T.two (q.1+q.2.1) (q.2.2.1+q.2.2.2)
  nine : ∀ i j, f (S.nine (6*i) (6*j)) = T.nine (along q i j) (across q i j)

def combine {X : Type} [IntModule X] (u v : X) (i j : Int) := i • u + j • v

/-- The rotation and the chosen nonfixed two-torsion point on the
    elliptic quotient. The plus basis vector is normalized by the minus one. -/
structure RotationData (s : DeckData d K) where
  alpha : s.geom.D → s.geom.D
  add : ∀ x y, alpha (x+y) = alpha x + alpha y
  cyclo : ∀ x, alpha (alpha x) + alpha x + x = 0
  frob : ∀ x, s.ar.pi (alpha x) = alpha (alpha (s.ar.pi x))
  norm : s.ell (0,1) + alpha (s.ell (0,1)) + alpha (s.ell (0,1)) = s.ell (1,0)
  R : s.geom.D
  double : R + R = 0
  moved : s.ar.pi R ≠ R

namespace RotationData
variable (b : RotationData s)

def tau (x : s.geom.D) := x + b.alpha x + b.alpha x

theorem tauAdd (x y : s.geom.D) : b.tau (x+y) = b.tau x + b.tau y := by
  simp only [tau,b.add]
  grind

theorem square (x : s.geom.D) : b.tau (b.tau x) = (-3:Int) • x := by
  have eq := b.cyclo x
  simp only [tau,b.add]
  grind

theorem anti (x : s.geom.D) : s.ar.pi (b.tau x) = -b.tau (s.ar.pi x) := by
  have eq := b.cyclo (s.ar.pi x)
  simp only [tau,s.ar.piAdd,b.frob]
  grind

theorem fixed (x : s.geom.D) (hx : x+x = 0) : b.tau x = x := by
  have eq := congrArg b.alpha hx
  rw [b.add,mapZero b.add] at eq
  unfold tau
  grind

theorem doublePi : s.ar.pi b.R + s.ar.pi b.R = 0 := by
  rw [← s.ar.piAdd,b.double,mapZero s.ar.piAdd]

theorem pairTwo (a : Factors s) (i j : Int) :
    combine b.R (s.ar.pi b.R) i j = 0 ↔ i%2=0 ∧ j%2=0 := by
  have x0 : b.R ≠ 0 := by
    intro he
    apply b.moved
    rw [he,mapZero s.ar.piAdd]
  have red : ∀ x : s.geom.D, x+x=0 → ∀ n : Int, n • x = (n%2) • x := by
    intro x hx n
    have z : (2:Int) • x = 0 := by grind
    conv => lhs; rw [show n=n%2+n/2*2 by omega]
    rw [IntModule.add_zsmul,IntModule.mul_zsmul,z,IntModule.zsmul_zero,AddCommMonoid.add_zero]
  have y0 : s.ar.pi b.R ≠ 0 := by
    intro he
    have eq := a.elliptic b.R
    rw [he,mapZero s.ar.piAdd] at eq
    rw [red _ b.double,show p%2=1 by decide,IntModule.one_zsmul] at eq
    apply x0
    grind
  unfold combine
  rw [red _ b.double,red _ b.doublePi]
  have ne := b.moved
  have hx := b.double
  have bad : b.R + s.ar.pi b.R ≠ 0 := by
    have cancel : ∀ x y : s.geom.D, x+x=0 → x+y=0 → y=x := by
      intro x y h k
      calc
        y = -x + (x+y) := by rw [← AddCommMonoid.add_assoc,AddCommGroup.neg_add_cancel,AddCommMonoid.zero_add]
        _ = -x + (x+x) := by rw [k,h]
        _ = x := by rw [← AddCommMonoid.add_assoc,AddCommGroup.neg_add_cancel,AddCommMonoid.zero_add]
    exact fun he => ne (cancel _ _ hx he)
  rcases (show i%2=0 ∨ i%2=1 by omega) with hi|hi <;>
    rcases (show j%2=0 ∨ j%2=1 by omega) with hj|hj <;>
    simp [hi,hj,IntModule.zero_zsmul,IntModule.one_zsmul,
      AddCommMonoid.zero_add,AddCommMonoid.add_zero,x0,y0,bad]

end RotationData

theorem eigenLift (a : Factors s) (x : s.geom.D)
    (hx : x+x+x = s.ell (0,1)) :
    let y := s.ar.pi x - (7:Int) • x
    (3:Int) • y = s.ell (0,1) ∧ s.ar.pi y = (-7:Int) • y := by
  have t := s.ar.ellThree (0,1)
  unfold ThetaCover.Diagram.Three at t
  have e := congrArg s.ar.pi hx
  rw [s.ar.piAdd,s.ar.piAdd,s.ar.eigen] at e
  have k := s.ar.ellAdd (0,1) (onPlane 1 (0,1))
  rw [show sumPlane (0,1) (onPlane 1 (0,1)) = (0,0) by decide,s.ar.ellZero] at k
  change x+x+x = s.ar.ell (0,1) at hx
  dsimp only
  rw [AddCommGroup.sub_eq_add_neg,s.ar.piAdd,mapNeg s.ar.piAdd,
    mapCoeff s.ar.piAdd,a.elliptic]
  unfold p
  constructor
  · have aux : ∀ u v z : s.geom.D, u+u+u=z → z+z+z=0 → 0=z+(v+v+v) →
        (3:Int) • (v + -((7:Int) • u)) = z := by
      intro u v z hu hz hv
      calc
        _ = (z+(v+v+v)) + z - (3:Int) • (z+z+z) := by rw [← hu]; grind
        _ = z := by rw [← hv,hz]; grind
    rw [← e] at k
    exact aux x (s.ar.pi x) _ hx t k
  · grind

theorem ellScalar (i : Int) (v : Plane) :
    i • s.ell v = s.ell (timesPlane (residue i) v) := by
  unfold DeckData.ell
  have t := s.ar.ellThree v
  unfold ThetaCover.Diagram.Three at t
  have z : (3:Int) • s.ar.ell v = 0 := by grind
  conv => lhs; rw [show i=i%3+i/3*3 by omega]
  rw [IntModule.add_zsmul,IntModule.mul_zsmul,z,IntModule.zsmul_zero,AddCommMonoid.add_zero]
  have eq : timesPlane 0 v = (0,0) ∧ timesPlane 1 v = v ∧ timesPlane 2 v = sumPlane v v := by
    clear t z
    obtain ⟨x,y⟩ := v
    revert x y; decide
  rcases (show i%3=0 ∨ i%3=1 ∨ i%3=2 by omega) with hi|hi|hi
  · rw [hi,show residue i = 0 by apply Fin.ext; simp [residue,hi],eq.1,s.ar.ellZero,IntModule.zero_zsmul]
  · rw [hi,show residue i = 1 by apply Fin.ext; simp [residue,hi],eq.2.1,IntModule.one_zsmul]
  · rw [hi,show residue i = 2 by apply Fin.ext; simp [residue,hi],eq.2.2,s.ar.ellAdd]
    grind

structure Pair (b : RotationData s) where
  v : s.geom.D
  triple : (3:Int) • v = s.ell (0,1)
  eigen : s.ar.pi v = (-7:Int) • v

namespace Pair
variable {b : RotationData s} (r : Pair b)

def line (i j : Int) := combine (b.tau r.v) r.v i j

theorem three (i j : Int) : r.line (3*i) (3*j) = s.ell (residue i,residue j) := by
  have et := congrArg b.tau r.triple
  rw [mapCoeff b.tauAdd] at et
  change (3:Int) • b.tau r.v = s.ell (0,1) + b.alpha (s.ell (0,1)) + b.alpha (s.ell (0,1)) at et
  rw [b.norm] at et
  have eq : ∀ x y : Fin 3, sumPlane (timesPlane x (1,0)) (timesPlane y (0,1)) = (x,y) := by decide
  rw [line,combine,Int.mul_comm 3 i,Int.mul_comm 3 j,IntModule.mul_zsmul,
    IntModule.mul_zsmul,et,r.triple,ellScalar,ellScalar,← s.ar.ellAdd,eq]

theorem kerThree (i j : Int) :
    r.line (3*i) (3*j) = 0 ↔ i%3=0 ∧ j%3=0 := by
  rw [r.three,← s.ar.ellZero,s.ar.ellInj.eq_iff,Prod.mk.injEq]
  have zero : ∀ k : Int, residue k = 0 ↔ k%3=0 := by
    intro k
    rw [Fin.ext_iff]
    change (k%3).toNat = 0 ↔ _
    omega
  rw [zero,zero]

theorem scale (i j k : Int) : r.line (k*i) (k*j) = k • r.line i j := by
  simp only [line,combine,IntModule.mul_zsmul,IntModule.zsmul_add]

theorem kerNine (i j : Int) :
    r.line i j = 0 ↔ i%9=0 ∧ j%9=0 := by
  have aux : i%3=0 → j%3=0 → (r.line i j = 0 ↔ i%9=0 ∧ j%9=0) := by
    intro hi hj
    have h := r.kerThree (i/3) (j/3)
    rw [show 3*(i/3)=i by omega,show 3*(j/3)=j by omega] at h
    rw [h]; omega
  constructor
  · intro e
    have h := (r.kerThree i j).mp (by rw [r.scale,e,IntModule.zsmul_zero])
    exact (aux h.1 h.2).mp e
  · intro e
    exact (aux (by omega) (by omega)).mpr e

def frame (a : Factors s) : Frame s where
  two := combine b.R (s.ar.pi b.R)
  nine := r.line
  kerTwo := b.pairTwo a
  kerNine := r.kerNine
  sub := by
    intro i j k l
    simp only [line,combine,IntModule.sub_zsmul]
    grind
  triple := r.three

theorem piLine (i j : Int) : s.ar.pi (r.line i j) = r.line (7*i) (-7*j) := by
  rw [Int.mul_comm 7,Int.mul_comm (-7)]
  simp only [line,combine,s.ar.piAdd,mapCoeff s.ar.piAdd,b.anti,r.eigen,mapCoeff b.tauAdd,
    IntModule.mul_zsmul]
  rw [IntModule.neg_zsmul,AddCommGroup.neg_neg]

theorem tauLine (i j : Int) : b.tau (r.line i j) = r.line j (-3*i) := by
  simp only [line,combine,b.tauAdd,mapCoeff b.tauAdd,b.square]
  rw [Int.mul_comm (-3),IntModule.mul_zsmul,AddCommMonoid.add_comm]

end Pair

def RotationData.value (b : RotationData s) (q : Q) (x : s.geom.D) :=
  q.1 • x + q.2.1 • b.tau x + q.2.2.1 • s.ar.pi x + q.2.2.2 • b.tau (s.ar.pi x)

theorem RotationData.valueTwo (b : RotationData s) (q : Q) :
    b.value q b.R = combine b.R (s.ar.pi b.R) (q.1+q.2.1) (q.2.2.1+q.2.2.2) := by
  simp only [value,b.fixed _ b.double,b.fixed _ b.doublePi,combine,IntModule.add_zsmul,
    AddCommMonoid.add_assoc]

namespace Pair
variable {b : RotationData s} (r : Pair b)

theorem plus (i j k l : Int) :
    r.line i j + r.line k l = r.line (i+k) (j+l) := by
  simp only [line,combine,IntModule.add_zsmul]
  grind

theorem valueNine (q : Q) (i j : Int) :
    b.value q (r.line i j) = r.line (along q i j) (across q i j) := by
  rw [RotationData.value,r.tauLine,r.piLine,r.tauLine]
  simp only [← r.scale,r.plus]
  unfold along across
  congr 1 <;> grind

end Pair

structure Alignment (s : DeckData d K) (t : DeckData e H) where
  rot : RotationData s
  ident : s.geom.D → t.geom.D
  inj : Function.Injective ident
  add : ∀ x y, ident (x+y) = ident x + ident y
  basis : ∀ z, ident (s.ell z) = t.ell z

namespace Alignment
variable (c : Alignment s t)

def target (u : Frame s) : Frame t where
  two i j := c.ident (u.two i j)
  nine i j := c.ident (u.nine i j)
  kerTwo i j := by rw [← mapZero c.add,c.inj.eq_iff,u.kerTwo]
  kerNine i j := by rw [← mapZero c.add,c.inj.eq_iff,u.kerNine]
  sub i j k l := by rw [u.sub,AddCommGroup.sub_eq_add_neg,c.add,mapNeg c.add,AddCommGroup.sub_eq_add_neg]
  triple i j := by rw [u.triple,c.basis]

def Represents (q : Q) (f : s.geom.D → t.geom.D) : Prop :=
  ∀ x, f ((6:Int) • x) = c.ident (c.rot.value q x)

theorem entry (a : Factors s) (r : Pair c.rot) {q : Q} {f : s.geom.D → t.geom.D}
    (hf : c.Represents q f) : Entry (r.frame a) (c.target (r.frame a)) q f := by
  constructor
  · change f (combine c.rot.R (s.ar.pi c.rot.R) 6 0) = c.ident (combine _ _ _ _)
    rw [combine,IntModule.zero_zsmul,AddCommMonoid.add_zero,hf,c.rot.valueTwo]
  · intro i j
    change f (r.line (6*i) (6*j)) = c.ident (r.line _ _)
    rw [r.scale,hf,r.valueNine]

theorem existsPair (a : Factors s) (third : ∀ x : s.geom.D, ∃ y, x = y+y+y) :
    Nonempty (Pair c.rot) := by
  obtain ⟨x,hx⟩ := third (s.ell (0,1))
  have h := eigenLift a x hx.symm
  exact ⟨⟨_,h.1,h.2⟩⟩

end Alignment

#print axioms RotationData.tauAdd
#print axioms RotationData.square
#print axioms RotationData.anti
#print axioms RotationData.fixed
#print axioms RotationData.doublePi
#print axioms RotationData.pairTwo
#print axioms eigenLift
#print axioms ellScalar
#print axioms Pair.three
#print axioms Pair.kerThree
#print axioms Pair.scale
#print axioms Pair.kerNine
#print axioms Pair.frame
#print axioms Pair.piLine
#print axioms Pair.tauLine
#print axioms RotationData.valueTwo
#print axioms Pair.plus
#print axioms Pair.valueNine
#print axioms Alignment.target
#print axioms Alignment.entry
#print axioms Alignment.existsPair

end ThetaIntersection
