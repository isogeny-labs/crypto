import Elliptic

namespace ThetaIntersection
open ThetaWitness Lean.Grind
open ThetaCover.Diagram (mapZero mapNeg)
variable {d : Fin 3} {K : Triple → Plane → Prop} {s : DeckData d K}

namespace RotationData
variable (b : RotationData s)

theorem valueAdd (q : Q) (x y : s.geom.D) :
    b.value q (x+y) = b.value q x + b.value q y := by
  simp only [value,b.tauAdd,s.ar.piAdd,IntModule.zsmul_add]
  grind

theorem sum (q r : Q) (x : s.geom.D) :
    b.value (addQ q r) x = b.value q x + b.value r x := by
  obtain ⟨a,b',c,w⟩ := q
  obtain ⟨i,j,k,l⟩ := r
  simp only [addQ,value,IntModule.add_zsmul]
  grind

theorem integer (n : Int) (x : s.geom.D) : b.value (n,0,0,0) x = n • x := by
  simp only [value,IntModule.zero_zsmul,AddCommMonoid.add_zero]

def scaleQ (n : Int) (q : Q) : Q := (n*q.1,n*q.2.1,n*q.2.2.1,n*q.2.2.2)

theorem scaled (n : Int) (q : Q) (x : s.geom.D) :
    b.value (scaleQ n q) x = n • b.value q x := by
  simp only [scaleQ,value,IntModule.zsmul_add,IntModule.mul_zsmul]

def rotateQ (q : Q) : Q := (q.2.1*(-3),q.1,q.2.2.2*(-3),q.2.2.1)
def frobQ (q : Q) : Q := (q.2.2.1*(-p),q.2.2.2*p,q.1,-q.2.1)

theorem rotated (q : Q) (x : s.geom.D) :
    b.value (rotateQ q) x = b.tau (b.value q x) := by
  simp only [rotateQ,value,b.tauAdd,mapCoeff b.tauAdd,b.square,IntModule.mul_zsmul]
  grind

theorem frobenius (a : Factors s) (q : Q) (x : s.geom.D) :
    b.value (frobQ q) x = s.ar.pi (b.value q x) := by
  simp only [frobQ,value,s.ar.piAdd,mapCoeff s.ar.piAdd,b.anti,a.elliptic,
    mapNeg b.tauAdd,mapCoeff b.tauAdd,IntModule.mul_zsmul,IntModule.neg_zsmul,
    IntModule.zsmul_neg]
  grind

theorem galoisValue (q : Q) (x : s.geom.D) :
    s.ar.pi (b.value q x) = b.value (gal q) (s.ar.pi x) := by
  obtain ⟨a,b',c,w⟩ := q
  simp only [gal,value,s.ar.piAdd,mapCoeff s.ar.piAdd,b.anti,IntModule.neg_zsmul,
    IntModule.zsmul_neg]

theorem product (a : Factors s) (q r : Q) (x : s.geom.D) :
    b.value (mulAt p q r) x = b.value q (b.value r x) := by
  have eq : mulAt p q r =
      addQ (addQ (addQ (scaleQ q.1 r) (scaleQ q.2.1 (rotateQ r)))
        (scaleQ q.2.2.1 (frobQ r))) (scaleQ q.2.2.2 (rotateQ (frobQ r))) := by
    obtain ⟨i,j,k,l⟩ := q
    obtain ⟨u,v,w,z⟩ := r
    simp only [mulAt,addQ,scaleQ,rotateQ,frobQ,Prod.mk.injEq]
    grind
  rw [eq,b.sum,b.sum,b.sum,b.scaled,b.scaled,b.scaled,b.scaled,
    b.rotated,b.rotated,b.frobenius a]
  rfl

theorem scalarZero (third : ∀ x : s.geom.D, ∃ y, x = y+y+y)
    (n : Int) (zero : ∀ x : s.geom.D, n • x = 0) : n = 0 := by
  by_cases h : n=0
  · exact h
  have eq := zero (s.ell (1,0))
  rw [ellScalar,← s.ar.ellZero] at eq
  have e := congrArg Prod.fst (s.ar.ellInj eq)
  have hz : residue n = 0 := by simpa [timesPlane,show ∀ t : Fin 3, t*1=t by decide] using e
  have div : n%3=0 := by
    have he := congrArg Fin.val hz
    change (n%3).toNat = 0 at he
    omega
  have hz' : ∀ x : s.geom.D, (n/3) • x = 0 := by
    intro x
    obtain ⟨y,rfl⟩ := third x
    rw [show y+y+y=(3:Int) • y by grind,← IntModule.mul_zsmul,
      show n/3*3=n by omega,zero]
  have smaller := scalarZero third (n/3) hz'
  omega
termination_by n.natAbs
decreasing_by omega

theorem faithfulValue (a : Factors s) (third : ∀ x : s.geom.D, ∃ y, x = y+y+y)
    (q r : Q) (eq : ∀ x, b.value q x = b.value r x) : q=r := by
  let z := addQ q (negQ r)
  have van : ∀ x, b.value z x = 0 := by
    intro x
    rw [show z=addQ q (negQ r) by rfl,b.sum,eq]
    obtain ⟨i,j,k,l⟩ := r
    simp only [negQ,value,IntModule.neg_zsmul]
    grind
  let norm := z.1^2 + 3*z.2.1^2 + p*z.2.2.1^2 + 3*p*z.2.2.2^2
  have prod : mulAt p (bar z) z = (norm,0,0,0) := by
    simp only [norm,bar,mulAt,Prod.mk.injEq]
    grind
  have zn : norm = 0 := by
    apply scalarZero third
    intro x
    rw [← b.integer,← prod,b.product a,van,mapZero (b.valueAdd _)]
  have hz : z.1^2 = 0 ∧ z.2.1^2 = 0 ∧ z.2.2.1^2 = 0 ∧ z.2.2.2^2 = 0 := by
    have h1 := Int.sq_nonneg z.1
    have h2 := Int.sq_nonneg z.2.1
    have h3 := Int.sq_nonneg z.2.2.1
    have h4 := Int.sq_nonneg z.2.2.2
    unfold norm p at zn
    omega
  obtain ⟨i,j,k,l⟩ := q
  obtain ⟨u,v,w,t⟩ := r
  simp only [z,addQ,negQ,Int.pow_succ,Int.pow_zero,Int.one_mul,Int.mul_eq_zero,or_self] at hz
  simp only [Prod.mk.injEq]
  omega

end RotationData

abbrev Points (s : DeckData d K) := s.geom.D × s.geom.D

def weighted (v : Points s) : Points s :=
  (v.1+v.1-v.2,v.2+v.2-v.1)

/-- The integral quaternion matrices act on the geometric square D².
    All products here are products of numerators, before division by six. -/
structure Action (s : DeckData d K) where
  act : Mat → Points s → Points s
  faithful : Function.Injective act
  compose : ∀ a b v, act (mm a b) v = act a (act b v)
  scalar : ∀ n v, act (sym n 0) v = (n • v.1,n • v.2)
  form : ∀ v, act (sym 2 (-1)) v = weighted (s:=s) v
  swap : ∀ v, act (sym 0 1) v = (v.2,v.1)
  galois : ∀ a v, s.ar.piPair (act a v) = act (conjugate a) (s.ar.piPair v)

namespace RotationData
variable (b : RotationData s)

def act (m : Mat) (v : Points s) : Points s :=
  (b.value m.1 v.1 + b.value m.2.1 v.2,b.value m.2.2.1 v.1 + b.value m.2.2.2 v.2)

theorem first (m : Mat) (x : s.geom.D) :
    b.act m (x,0) = (b.value m.1 x,b.value m.2.2.1 x) := by
  simp only [act,mapZero (b.valueAdd _),AddCommMonoid.add_zero]

theorem second (m : Mat) (x : s.geom.D) :
    b.act m (0,x) = (b.value m.2.1 x,b.value m.2.2.2 x) := by
  simp only [act,mapZero (b.valueAdd _),AddCommMonoid.zero_add]

theorem faithful (a : Factors s) (third : ∀ x : s.geom.D, ∃ y, x = y+y+y) :
    Function.Injective b.act := by
  intro m n eq
  have col1 (x : s.geom.D) := congrFun eq (x,0)
  have col2 (x : s.geom.D) := congrFun eq (0,x)
  simp only [b.first,Prod.mk.injEq] at col1
  simp only [b.second,Prod.mk.injEq] at col2
  exact Prod.ext (b.faithfulValue a third _ _ (fun x => (col1 x).1))
    (Prod.ext (b.faithfulValue a third _ _ (fun x => (col2 x).1))
      (Prod.ext (b.faithfulValue a third _ _ (fun x => (col1 x).2))
        (b.faithfulValue a third _ _ (fun x => (col2 x).2))))

theorem compose (a : Factors s) (m n : Mat) (v : Points s) :
    b.act (mm m n) v = b.act m (b.act n v) := by
  obtain ⟨i,j,k,l⟩ := m
  obtain ⟨u,w,y,z⟩ := n
  simp only [mm,mmAt,act,b.sum,b.product a,b.valueAdd,Prod.mk.injEq]
  constructor <;> grind

theorem galois (m : Mat) (v : Points s) :
    s.ar.piPair (b.act m v) = b.act (conjugate m) (s.ar.piPair v) := by
  obtain ⟨i,j,k,l⟩ := m
  simp only [Arithmetic.piPair,act,conjugate,s.ar.piAdd,b.galoisValue]

def action (a : Factors s) (third : ∀ x : s.geom.D, ∃ y, x = y+y+y) : Action s where
  act := b.act
  faithful := b.faithful a third
  compose := b.compose a
  scalar := by
    intro n v
    simp only [act,sym,b.integer,IntModule.zero_zsmul,AddCommMonoid.add_zero,AddCommMonoid.zero_add]
  form := by
    intro v
    simp only [act,sym,b.integer,weighted,Prod.mk.injEq]
    constructor <;> grind
  swap := by
    intro v
    simp only [act,sym,b.integer,IntModule.zero_zsmul,IntModule.one_zsmul,
      AddCommMonoid.add_zero,AddCommMonoid.zero_add]
  galois := b.galois

end RotationData

#print axioms RotationData.valueAdd
#print axioms RotationData.sum
#print axioms RotationData.integer
#print axioms RotationData.scaled
#print axioms RotationData.rotated
#print axioms RotationData.frobenius
#print axioms RotationData.galoisValue
#print axioms RotationData.product
#print axioms RotationData.scalarZero
#print axioms RotationData.faithfulValue
#print axioms RotationData.first
#print axioms RotationData.second
#print axioms RotationData.faithful
#print axioms RotationData.compose
#print axioms RotationData.galois
#print axioms RotationData.action

end ThetaIntersection
