import SevenFactor

/-! The image of ([7], F² + p + 9) in the square of the ordinary group.
    A companion matrix acts on this image even when the original group
    does not admit the divided endomorphism. -/
namespace ThetaWitness.SevenFactor
open Lean.Grind
open ThetaCover.Diagram (mapZero mapNeg)

variable {X : Type} [IntModule X] {F : X → X} (r : SevenFactor F)

def num (F : X → X) (x : X) := F (F x) + (p+9) • x

include r in
theorem numAdd (x y : X) : num F (x+y) = num F x + num F y := by
  simp only [num,r.fAdd,IntModule.zsmul_add]
  grind

theorem commute (x : X) : F (r.V x) = r.V (F x) := by rw [r.fv,r.vf]

include r in
theorem fullTrace (x : X) : F (F x) + r.V (r.V x) = (3-2*p) • x := by
  obtain ⟨y,rfl⟩ := r.onto x
  have h := r.trace (F y)
  rw [← r.commute,← r.commute,r.exchange (F (F y)),
    r.exchange (r.V (r.V y)),r.exchange y] at h
  have e := congrArg F (r.trace y)
  rw [r.fAdd,mapCoeff r.fAdd] at e
  rw [← r.commute,← r.commute]
  rw [IntModule.zsmul_sub] at h
  grind

include r in
theorem quadratic (x : X) :
    num F (num F x) = (21:Int) • num F x - (49*100323033:Int) • x := by
  have a := r.fullTrace (F (F x))
  rw [r.vf,mapCoeff r.vAdd,r.vf,← IntModule.mul_zsmul] at a
  have e : F (F (F (F x))) = (3-2*p) • F (F x) - (p*p) • x := by grind
  clear a
  simp only [num,r.fAdd,mapCoeff r.fAdd,IntModule.zsmul_add,e]
  unfold p
  grind

/-- The image carries coordinates and a proof of membership, with no
    representative chosen as part of a point. -/
structure Image (r : SevenFactor F) where
  a : X
  b : X
  mem : ∃ x : X, (7:Int) • x = a ∧ num F x = b

namespace Image
variable {r : SevenFactor F}

theorem ext {u v : Image r} (ha : u.a = v.a) (hb : u.b = v.b) : u = v := by
  cases u; cases v; simp_all

def point (r : SevenFactor F) (x : X) : Image r := ⟨(7:Int) • x,num F x,x,rfl,rfl⟩

theorem onto (z : Image r) : ∃ x, point r x = z := by
  obtain ⟨x,a,b⟩ := z.mem
  exact ⟨x,ext a b⟩

instance : Zero (Image r) := ⟨point r 0⟩
instance : Add (Image r) := ⟨fun x y => ⟨x.a+y.a,x.b+y.b,by
  obtain ⟨u,rfl⟩ := onto x
  obtain ⟨v,rfl⟩ := onto y
  exact ⟨u+v,IntModule.zsmul_add _ _ _,r.numAdd _ _⟩⟩⟩
instance : Neg (Image r) := ⟨fun x => ⟨-x.a,-x.b,by
  obtain ⟨u,rfl⟩ := onto x
  exact ⟨-u,IntModule.zsmul_neg _ _,mapNeg r.numAdd _⟩⟩⟩
instance : Sub (Image r) := ⟨fun x y => x + -y⟩
instance : SMul Int (Image r) := ⟨fun n x => ⟨n • x.a,n • x.b,by
  obtain ⟨u,rfl⟩ := onto x
  refine ⟨n • u,?_,mapCoeff r.numAdd _ _⟩
  change (7:Int) • (n • u) = n • ((7:Int) • u)
  rw [← IntModule.mul_zsmul,Int.mul_comm,IntModule.mul_zsmul]⟩⟩
instance : SMul Nat (Image r) := ⟨fun n x => (n:Int) • x⟩

theorem zeroA : (0 : Image r).a = 0 := IntModule.zsmul_zero _
theorem zeroB : (0 : Image r).b = 0 := mapZero r.numAdd

instance : IntModule (Image r) where
  add_zero x := ext (by change x.a + (0 : Image r).a = x.a; rw [zeroA,AddCommMonoid.add_zero])
    (by change x.b + (0 : Image r).b = x.b; rw [zeroB,AddCommMonoid.add_zero])
  add_comm x y := ext (AddCommMonoid.add_comm x.a y.a) (AddCommMonoid.add_comm x.b y.b)
  add_assoc x y z := ext (AddCommMonoid.add_assoc x.a y.a z.a)
    (AddCommMonoid.add_assoc x.b y.b z.b)
  neg_add_cancel x := ext ((AddCommGroup.neg_add_cancel x.a).trans zeroA.symm)
    ((AddCommGroup.neg_add_cancel x.b).trans zeroB.symm)
  sub_eq_add_neg _ _ := rfl
  zero_zsmul x := ext ((IntModule.zero_zsmul x.a).trans zeroA.symm)
    ((IntModule.zero_zsmul x.b).trans zeroB.symm)
  one_zsmul x := ext (IntModule.one_zsmul x.a) (IntModule.one_zsmul x.b)
  add_zsmul n m x := ext (IntModule.add_zsmul n m x.a) (IntModule.add_zsmul n m x.b)
  zsmul_natCast_eq_nsmul _ _ := rfl

theorem pointAdd (r : SevenFactor F) (x y) :
    point r (x+y) = point r x + point r y :=
  ext (IntModule.zsmul_add _ x y) (r.numAdd x y)

theorem kernel (r : SevenFactor F) (x : X) :
    point r x = 0 ↔ (7:Int) • x = 0 ∧ num F x = 0 := by
  constructor
  · intro e
    exact ⟨(congrArg a e).trans zeroA,(congrArg b e).trans zeroB⟩
  · rintro ⟨h,k⟩
    exact ext (h.trans zeroA.symm) (k.trans zeroB.symm)

/-- Apply the same operator to both coordinates. -/
def lift (r : SevenFactor F) (g : X → X) (add : ∀ x y, g (x+y) = g x + g y)
    (comm : ∀ x, g (F (F x)) = F (F (g x))) (z : Image r) : Image r :=
  ⟨g z.a,g z.b,by
    obtain ⟨x,rfl⟩ := onto z
    refine ⟨g x,(mapCoeff add _ _).symm,?_⟩
    change num F (g x) = g (num F x)
    rw [num,num,add,comm,mapCoeff add]⟩

theorem liftPoint (g : X → X) (add : ∀ x y, g (x+y) = g x + g y)
    (comm : ∀ x, g (F (F x)) = F (F (g x))) (x : X) :
    lift r g add comm (point r x) = point r (g x) := by
  apply ext
  · exact mapCoeff add _ _
  · change g (num F x) = num F (g x)
    rw [num,num,add,comm,mapCoeff add]

theorem liftAdd (g : X → X) (add : ∀ x y, g (x+y) = g x + g y)
    (comm : ∀ x, g (F (F x)) = F (F (g x))) (z w : Image r) :
    lift r g add comm (z+w) = lift r g add comm z + lift r g add comm w :=
  ext (add z.a w.a) (add z.b w.b)

variable (r : SevenFactor F)
def frob := lift r F r.fAdd (fun _ => rfl)
def versch := lift r r.V r.vAdd (fun x => by rw [← r.commute,← r.commute])
def proj := lift r r.P r.pAdd r.project

theorem atF (x : X) : frob r (point r x) = point r (F x) := liftPoint _ _ _ x
theorem atV (x : X) : versch r (point r x) = point r (r.V x) := liftPoint _ _ _ x
theorem atP (x : X) : proj r (point r x) = point r (r.P x) := liftPoint _ _ _ x

def factor : SevenFactor (frob r) where
  V := versch r
  P := proj r
  fAdd := liftAdd _ _ _
  vAdd := liftAdd _ _ _
  pAdd := liftAdd _ _ _
  onto := by
    intro z
    obtain ⟨x,rfl⟩ := onto z
    obtain ⟨u,rfl⟩ := r.onto x
    exact ⟨point r u,atF r u⟩
  fv := by
    intro z
    obtain ⟨x,rfl⟩ := onto z
    rw [atV,atF,r.fv,mapCoeff (pointAdd r)]
  vf := by
    intro z
    obtain ⟨x,rfl⟩ := onto z
    rw [atF,atV,r.vf,mapCoeff (pointAdd r)]
  exchange := by
    intro z
    obtain ⟨x,rfl⟩ := onto z
    rw [atF,atP,atP,atF,r.exchange,AddCommGroup.sub_eq_add_neg,
      pointAdd,mapNeg (pointAdd r),AddCommGroup.sub_eq_add_neg]
  trace := by
    intro z
    obtain ⟨x,rfl⟩ := onto z
    rw [atF,atF,atV,atV,atP,atP,atP,← pointAdd,r.trace,mapCoeff (pointAdd r)]
  sevenths := by
    intro z
    obtain ⟨x,rfl⟩ := onto z
    obtain ⟨y,rfl⟩ := r.sevenths x
    exact ⟨point r y,(mapCoeff (pointAdd r) _ _).symm⟩

include r in
/-- This identity holds in X, so no division of a torsion identity is used. -/
theorem companionAt (t : X) :
    num F ((7:Int) • t) = (7:Int) • num F t ∧
    (3:Int) • num F ((7:Int) • t) - (100323033:Int) • ((7:Int) • ((7:Int) • t)) =
      num F (num F t) := by
  rw [mapCoeff r.numAdd,r.quadratic]
  constructor
  · rfl
  · grind

def generator (z : Image r) : Image r :=
  ⟨z.b,(3:Int) • z.b - (100323033:Int) • z.a,by
    obtain ⟨x,rfl⟩ := onto z
    obtain ⟨t,rfl⟩ := r.sevenths x
    exact ⟨num F t,(companionAt r t).1.symm,(companionAt r t).2.symm⟩⟩

theorem genAdd (x y : Image r) :
    generator r (x+y) = generator r x + generator r y := by
  apply ext
  · rfl
  · change (3:Int) • (x.b+y.b) - (100323033:Int) • (x.a+y.a) =
      ((3:Int) • x.b - (100323033:Int) • x.a) + ((3:Int) • y.b - (100323033:Int) • y.a)
    rw [IntModule.zsmul_add,IntModule.zsmul_add]
    grind

theorem genPoint (x : X) :
    generator r (point r ((7:Int) • x)) = point r (num F x) :=
  ext (companionAt r x).1 (companionAt r x).2

theorem genSeven (z : Image r) :
    generator r ((7:Int) • z) = num (frob r) z := by
  obtain ⟨x,rfl⟩ := onto z
  rw [← mapCoeff (pointAdd r),genPoint,num,num,atF,atF,pointAdd,mapCoeff (pointAdd r)]

theorem genPolynomial (z : Image r) :
    generator r (generator r z) = (3:Int) • generator r z - (100323033:Int) • z := by
  apply ext
  · exact AddCommGroup.sub_eq_add_neg ((3:Int) • z.b) ((100323033:Int) • z.a)
  · exact AddCommGroup.sub_eq_add_neg ((3:Int) • (generator r z).b) ((100323033:Int) • z.b)

theorem rational : (factor r).RationalSeven := by
  apply (factor r).criterion.mpr
  refine ⟨fun z => (factor r).P (generator r z),?_,?_⟩
  · intro x y
    simp only [genAdd,(factor r).pAdd]
  · intro x
    dsimp only
    rw [genSeven,num,(factor r).pAdd,mapCoeff (factor r).pAdd,top]

theorem chosen (z : Image r) :
    (factor r).U (rational r) z = proj r (generator r z) := by
  obtain ⟨w,rfl⟩ := (factor r).sevenths z
  change (factor r).U (rational r) ((7:Int) • w) = (factor r).P (generator r ((7:Int) • w))
  rw [(factor r).uSeven,genSeven,num,(factor r).pAdd,mapCoeff (factor r).pAdd,top]

theorem injectThree {x : X} (hx : x+x+x = 0) (h : point r x = 0) : x = 0 := by
  have kill := ((kernel r x).mp h).1
  have eq : (7:Int) • x = (x+x+x)+(x+x+x)+x := by clear hx kill h; grind
  rw [eq,hx,AddCommMonoid.add_zero,AddCommMonoid.zero_add] at kill
  exact kill

theorem divisibleThree (thirds : ∀ x : X, ∃ y, y+y+y = x) (z : Image r) :
    ∃ w, w+w+w = z := by
  obtain ⟨x,rfl⟩ := onto z
  obtain ⟨y,rfl⟩ := thirds x
  exact ⟨point r y,by rw [pointAdd,pointAdd]⟩

theorem projector (idem : ∀ x, r.P (r.P x) = r.P x) (z : Image r) :
    (factor r).P ((factor r).P z) = (factor r).P z := by
  obtain ⟨x,rfl⟩ := onto z
  change proj r (proj r (point r x)) = proj r (point r x)
  rw [atP,atP,idem]

/-- A three-torsion point on the image lifts to a three-torsion point
    by multiplying any preimage by seven. -/
theorem liftThree (z : Image r) (hz : z+z+z = 0) :
    ∃ x : X, x+x+x = 0 ∧ point r x = z := by
  obtain ⟨y,rfl⟩ := onto z
  have ker : point r (y+y+y) = 0 := by rw [pointAdd,pointAdd,hz]
  have eq := ((kernel r _).mp ker).1
  rw [IntModule.zsmul_add,IntModule.zsmul_add] at eq
  refine ⟨(7:Int) • y,eq,?_⟩
  have expand (v : Image r) : (7:Int) • v = (v+v+v)+(v+v+v)+v := by grind
  rw [mapCoeff (pointAdd r),expand,hz,AddCommMonoid.add_zero,AddCommMonoid.zero_add]

theorem boundThree (bound : ∃ label : {x : X // x+x+x = 0} → Fin 81,
      Function.Injective label) :
    ∃ label : {z : Image r // z+z+z = 0} → Fin 81, Function.Injective label := by
  obtain ⟨label,inj⟩ := bound
  let pre (z : {z : Image r // z+z+z = 0}) : {x : X // x+x+x = 0} :=
    ⟨Classical.choose (liftThree r z.val z.property),
      (Classical.choose_spec (liftThree r z.val z.property)).1⟩
  have eq (z) : point r (pre z).val = z.val :=
    (Classical.choose_spec (liftThree r z.val z.property)).2
  refine ⟨fun z => label (pre z),?_⟩
  intro z w h
  exact Subtype.ext ((eq z).symm.trans ((congrArg (fun a => point r a.val)
    (inj h)).trans (eq w)))

/-- The integral ordinary generator appearing in the existing witness
    computation is the companion operator, on both summands. -/
theorem actual (z : Image r) :
    ((factor r).pair (rational r)).lam z = generator r z := by
  let c := (factor r).pair (rational r)
  obtain ⟨w,rfl⟩ := (factor r).sevenths z
  change c.lam ((7:Int) • w) = _
  rw [mapCoeff c.lamAdd,c.order,genSeven,num,ThetaIntersection.shift,IntModule.add_zsmul]
  grind

theorem seeds {Y : Type} [IntModule Y] {G : Y → Y}
    (gAdd : ∀ x y, G (x+y) = G x + G y)
    (i : Image r → Y) (j : Y → Image r)
    (iAdd : ∀ x y, i (x+y) = i x + i y) (jAdd : ∀ x y, j (x+y) = j x + j y)
    (ji : ∀ x, j (i x) = x) (ij : ∀ y, i (j y) = y)
    (comm : ∀ x, G (i x) = i (frob r x))
    (idem : ∀ x, r.P (r.P x) = r.P x)
    (thirds : ∀ x : X, ∃ y, y+y+y = x) {x : X} (hx : x+x+x = 0) (nz : x ≠ 0) :
    ∃ u : Jordan.Seed (frob r), ∃ v : Jordan.Seed G,
      u.P = proj r ∧ v.P = (fun y => i (proj r (j y))) ∧ i u.x = v.x ∧
      ∀ d w, i (u.read d w) = v.read (-d) (w.2,w.1) := by
  have ht : point r x + point r x + point r x = 0 := by
    rw [← pointAdd,← pointAdd,hx,mapZero (pointAdd r)]
  exact (factor r).compatible gAdd i j iAdd jAdd ji ij comm (projector r idem)
    (divisibleThree r thirds) ht (fun e => nz (injectThree r hx e)) (rational r)

#print axioms ext
#print axioms onto
#print axioms zeroA
#print axioms zeroB
#print axioms pointAdd
#print axioms kernel
#print axioms liftPoint
#print axioms liftAdd
#print axioms atF
#print axioms atV
#print axioms atP
#print axioms companionAt
#print axioms genAdd
#print axioms genPoint
#print axioms genSeven
#print axioms genPolynomial
#print axioms rational
#print axioms chosen
#print axioms injectThree
#print axioms divisibleThree
#print axioms projector
#print axioms liftThree
#print axioms boundThree
#print axioms actual
#print axioms seeds

end Image

#print axioms numAdd
#print axioms commute
#print axioms fullTrace
#print axioms quadratic

end ThetaWitness.SevenFactor
