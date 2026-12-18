import DegreeQuadratic

/-! Formal integer span of the identity, Frobenius and its square.
    The evaluation need not be injective. -/
namespace ThetaWitness.OrdinaryModel.Cubic
open Lean.Grind
noncomputable section

structure Span where
  i : Int
  f : Int
  s : Int

theorem Span.ext {x y : Span} (a : x.i = y.i) (b : x.f = y.f) (c : x.s = y.s) :
    x = y := by cases x; cases y; simp_all

instance : Zero Span := ⟨⟨0,0,0⟩⟩
instance : Add Span := ⟨fun x y => ⟨x.i+y.i,x.f+y.f,x.s+y.s⟩⟩
instance : Neg Span := ⟨fun x => ⟨-x.i,-x.f,-x.s⟩⟩
instance : Sub Span := ⟨fun x y => x + -y⟩
instance : SMul Int Span := ⟨fun n x => ⟨n*x.i,n*x.f,n*x.s⟩⟩
instance : SMul Nat Span := ⟨fun n x => (n:Int) • x⟩

instance : IntModule Span where
  add_zero x := Span.ext (by exact Int.add_zero _) (by exact Int.add_zero _) (by exact Int.add_zero _)
  add_comm x y := Span.ext (Int.add_comm x.i y.i) (Int.add_comm x.f y.f) (Int.add_comm x.s y.s)
  add_assoc x y z := Span.ext (Int.add_assoc x.i y.i z.i) (Int.add_assoc x.f y.f z.f)
    (Int.add_assoc x.s y.s z.s)
  neg_add_cancel x := Span.ext (AddCommGroup.neg_add_cancel x.i) (AddCommGroup.neg_add_cancel x.f) (AddCommGroup.neg_add_cancel x.s)
  sub_eq_add_neg _ _ := rfl
  zero_zsmul x := Span.ext (Int.zero_mul x.i) (Int.zero_mul x.f) (Int.zero_mul x.s)
  one_zsmul x := Span.ext (Int.one_mul x.i) (Int.one_mul x.f) (Int.one_mul x.s)
  add_zsmul n m x := Span.ext (Int.add_mul n m x.i) (Int.add_mul n m x.f) (Int.add_mul n m x.s)
  zsmul_natCast_eq_nsmul _ _ := rfl

def unit : Span := ⟨1,0,0⟩
def first : Span := ⟨0,1,0⟩
def second : Span := ⟨0,0,1⟩

variable {E : Type} [IntModule E] (π : E → E)
def run (v : Span) (x : E) := v.i • x + v.f • π x + v.s • π (π x)

theorem runAdd (u v : Span) (x : E) : run π (u+v) x = run π u x + run π v x := by
  change (u.i+v.i) • x + (u.f+v.f) • π x + (u.s+v.s) • π (π x) = _
  unfold run
  rw [IntModule.add_zsmul,IntModule.add_zsmul,IntModule.add_zsmul]
  grind

theorem runSub (u v : Span) (x : E) : run π (u-v) x = run π u x - run π v x := by
  have e := runAdd π (u-v) v x
  rw [show u-v+v = u by grind] at e
  grind

theorem runScale (n : Int) (v : Span) (x : E) : run π (n • v) x = n • run π v x :=
  mapCoeff (f:=fun v => run π v x) (fun u v => runAdd π u v x) n v

theorem runUnit (x : E) : run π unit x = x := by
  simp only [run,unit,IntModule.zero_zsmul,IntModule.one_zsmul,AddCommMonoid.add_zero]

theorem runFirst (x : E) : run π first x = π x := by
  simp only [run,first,IntModule.zero_zsmul,IntModule.one_zsmul,AddCommMonoid.zero_add,AddCommMonoid.add_zero]

theorem runSecond (x : E) : run π second x = π (π x) := by
  simp only [run,second,IntModule.zero_zsmul,IntModule.one_zsmul,AddCommMonoid.zero_add]

variable {π : E → E} (f : Auto π)
include f

theorem runLinear (v : Span) (x y : E) : run π v (x+y) = run π v x + run π v y := by
  simp only [run,f.add,IntModule.zsmul_add]
  grind

theorem runShift (d : Span → Int) (quad : Quadratic d) (pos : ∀ v, 0 ≤ d v)
    (vanish : ∀ v, d v = 0 → ∀ x, run π v x = 0)
    (product : ∀ u v w, (∀ x, run π w x = run π u (run π v x)) → d w = d v*d u)
    (idDeg : d unit = 1) (fDeg : d first = p*p) (n : Int) : f.Shift n := by
  have sq := product first first second (fun x => by rw [runSecond,runFirst,runFirst])
  rw [fDeg] at sq
  have diff := product (first+unit) (first-unit) (second-unit) (fun x => by
    rw [runSub,runSecond,runUnit,runAdd,runUnit,runFirst,runSub,runFirst,runUnit]
    rw [AddCommGroup.sub_eq_add_neg (π x) x,f.add,ThetaCover.Diagram.mapNeg f.add]
    grind)
  have next := product (first+unit) first (second+first) (fun x => by
    rw [runAdd,runSecond,runFirst,runAdd,runFirst,runUnit])
  rw [fDeg] at next
  have z := quad.relation unit first second (p*p) idDeg fDeg sq diff next
  let T := polar d first unit
  have scalar (x : E) : π x + f.dual x = T • x := by
    obtain ⟨y,rfl⟩ := f.onto x
    have e := vanish _ z y
    rw [runAdd,runAdd,runScale,runScale,runSecond,runFirst,runUnit,IntModule.neg_zsmul] at e
    rw [f.norm]
    change π (π y)+(p*p) • y + -(T • π y) = 0 at e
    grind
  refine ⟨d (first+n • unit),pos _,fun x => ?_⟩
  rw [quad.shift,fDeg,idDeg,Int.mul_one,f.expand,scalar,IntModule.add_zsmul (p*p+n*n),
    IntModule.mul_zsmul n T]

#print axioms Span.ext
#print axioms runAdd
#print axioms runSub
#print axioms runScale
#print axioms runUnit
#print axioms runFirst
#print axioms runSecond
#print axioms runLinear
#print axioms runShift
end
end ThetaWitness.OrdinaryModel.Cubic
