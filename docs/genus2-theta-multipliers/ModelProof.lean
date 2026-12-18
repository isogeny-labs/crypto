import ModelAxes

/-! Combine affine certificates on one twist into the trace, full
    projected seven-torsion test and the two Jordan labels. -/
namespace ThetaWitness.OrdinaryModel
open Lean.Grind ThetaCover.Diagram

structure Row (c : Curve) (n : Nat) where
  u : Point
  route : List Step
  validPt : valid c u
  last : path c u u 1 n route
  fixedX : power u.1 size 62 = u.1
  fixedY : power u.2 size 62 = u.2

variable {X k : Type} [IntModule X] [Field k] {c : Curve} {h : FieldData k}
  {F P : X → X} (g : Chart F P (h.read c.A) (h.read c.B)) {w : k}

structure Signed (c : Curve) (h : FieldData k) (w : k) : Prop where
  square : w*w = h.read c.D
  nz : w ≠ 0
  powerD : power c.D 1342520551660953504 61 = (1638609502,0)

namespace Chart
variable (t : Signed c h w)

theorem nonzero (hw : w*w = h.read c.D) {u : Point} (ok : valid c u) :
    g.lift w u ≠ 0 := g.affine _ _ (onCurve hw ok)

include t in
theorem evidence {n : Nat} (row : Row c n) :
    g.lift w row.u ≠ 0 ∧ (n:Int) • g.lift w row.u = 0 ∧
    P (g.lift w row.u) = g.lift w row.u ∧ F (F (g.lift w row.u)) = -g.lift w row.u :=
  ⟨g.nonzero t.square row.validPt,
   g.killed t.square t.nz row.validPt row.route row.last,
   g.axis _ _ (onCurve t.square row.validPt),
   g.anti t.square t.powerD row.validPt row.fixedX row.fixedY⟩

theorem xSeparate (hw : w*w = h.read c.D) {u v : Point}
    (hu : valid c u) (hv : valid c v) {z : R}
    (unit : mul (sub u.1 v.1) z = (1,0)) :
    g.lift w u ≠ g.lift w v ∧ g.lift w u ≠ -g.lift w v := by
  have neq := h.nonzero unit
  rw [h.readSub] at neq
  have diff : h.read u.1 ≠ h.read v.1 := fun e => neq (by rw [e]; grind)
  constructor
  · intro e
    exact diff (g.inject _ _ _ _ (onCurve hw hu) (onCurve hw hv) e)
  intro e
  rw [lift,lift,← g.opposite _ _ (onCurve hw hv)] at e
  have eq := onCurve hw hv
  apply diff
  apply g.inject _ _ _ _ (onCurve hw hu) _ e
  rw [← eq]
  grind

end Chart

theorem spanTest {x y : X} (k : (7:Int) • x = 0) (ny : y ≠ 0)
    (a : y ≠ x ∧ y ≠ -x)
    (b : y ≠ x+x ∧ y ≠ -(x+x))
    (c : y ≠ x+x+x ∧ y ≠ -(x+x+x)) :
    ∀ n : Int, y ≠ n • x := by
  intro n
  rw [residue k]
  have hn : n%7 = 0 ∨ n%7 = 1 ∨ n%7 = 2 ∨ n%7 = 3 ∨
    n%7 = 4 ∨ n%7 = 5 ∨ n%7 = 6 := by omega
  rcases hn with h|h|h|h|h|h|h <;> rw [h] <;> grind

structure Independent (u v : Row c 7) where
  twice : Step
  triple : Step
  d : twice.double = true
  s : triple.double = false
  e : check c u.u u.u twice
  f : check c twice.next u.u triple
  a : R
  b : R
  z : R
  ax : mul (sub v.u.1 u.u.1) a = (1,0)
  bx : mul (sub v.u.1 twice.next.1) b = (1,0)
  zx : mul (sub v.u.1 triple.next.1) z = (1,0)

include g in
theorem basis (t : Signed c h w) (u v : Row c 7) (i : Independent u v) :
    Nonempty (Basis F P) := by
  obtain ⟨nx,kx,px,fx⟩ := g.evidence t u
  obtain ⟨ny,ky,py,fy⟩ := g.evidence t v
  have ev := i.e
  have et := i.f
  simp only [check,Bool.and_eq_true] at ev et
  have two := g.plus (s:=i.twice) t.square t.nz u.validPt u.validPt (fun _ => rfl) i.e
  have three := g.plus (s:=i.triple) t.square t.nz ev.2 u.validPt (by simp [i.s]) i.f
  have m := g.xSeparate t.square v.validPt ev.2 i.bx
  have n := g.xSeparate t.square v.validPt et.2 i.zx
  rw [← two] at m
  rw [← three,← two] at n
  exact ⟨⟨_,_,nx,kx,ky,px,py,fx,fy,spanTest kx ny
    (g.xSeparate t.square v.validPt u.validPt i.ax) m n⟩⟩

structure Certificate (c : Curve) where
  u : Row c 7
  v : Row c 7
  pair : Independent u v
  a : Row c 23539
  b : Row c 51673
  third : Row { c with D := (1,0) } 3

namespace Certificate
variable (C : Certificate c)
include C

theorem trace (s : Source F) (j : Chart F s.P (h.read c.A) (h.read c.B))
    (t : Signed c h w) : s.T = 3-2*p :=
  s.exactTrace ⟨_,j.evidence t C.u⟩ ⟨_,j.evidence t C.a⟩ ⟨_,j.evidence t C.b⟩

include g in
theorem three : ∃ z : X, Three z ∧ z ≠ 0 := by
  let d := { c with D := (1,0) }
  have hw : (1:k)*1 = h.read d.D := by
    change _ = h.read (1,0)
    rw [h.readOne,Semiring.one_mul]
  have ne := g.nonzero (c:=d) hw C.third.validPt
  have hz := g.killed (c:=d) hw (Ne.symm Field.zero_ne_one)
    C.third.validPt C.third.route C.third.last
  refine ⟨_,?_,ne⟩
  change (3:Int) • g.lift (c:=d) 1 C.third.u = 0 at hz
  unfold Three
  grind

variable {E : Type} [IntModule E] {pi : E → E}
    (j : PlaneModel pi (h.read c.A) (h.read c.B)) (d : Degrees pi)
    (t : Signed c h w)
include d j t

/-- Determine the geometric trace on the original elliptic group
    without the characteristic polynomial or a supplied point count. -/
theorem ordinary :
    ∀ x, pi x + d.dual x = (3-2*p) • x := by
  let chart := j.axes (mapZero d.add)
  obtain ⟨nz,killed,_⟩ := chart.evidence t C.u
  have ne : j.pt (h.read C.u.u.1) (w*h.read C.u.u.2) ≠ 0 := by
    intro e
    exact nz (Axes.ext e rfl)
  have hz : (7:Int) • j.pt (h.read C.u.u.1) (w*h.read C.u.u.2) = 0 :=
    congrArg Axes.x killed
  obtain ⟨f,trace⟩ := d.law ne hz
  have eq : f.T = 3-2*p := C.trace f.source chart t
  rw [← eq]
  exact trace

noncomputable def law : FrobeniusLaw pi where
  add := d.add
  onto := d.onto
  inj := d.inj
  T := 3-2*p
  low := by decide
  high := by decide
  polynomial x := by
    rw [← d.norm,C.ordinary j d t]
  sevenths := d.sevenths

theorem direct (cap : ∃ f : {x : E // (7:Int) • x = 0} → Fin 49, Function.Injective f) :
    ∃ r : SevenFactor (exchange pi), r.P = Axes.proj ∧ r.RationalSeven ∧
      (∀ z, r.V (exchange pi z) = p • z) ∧ ∃ z : Axes E, Three z ∧ z ≠ 0 := by
  let f := C.law j d t
  let r := f.source.factor rfl
  let chart := j.axes (mapZero d.add)
  obtain ⟨b⟩ := basis chart t C.u C.v C.pair
  exact ⟨r,rfl,rational r b Axes.idem (Axes.bound cap),r.vf,C.three chart⟩

theorem both (cap : ∃ f : {x : E // (7:Int) • x = 0} → Fin 49, Function.Injective f)
    (thirds : ∀ x : E, ∃ y, y+y+y = x) :
    ∃ a : Conjugates (exchange pi), a.P = Axes.proj ∧ a.t = 3 ∧ a.s = -6320350935 ∧
      ∃ u v : Jordan.Seed (exchange pi), u.P = Axes.proj ∧ v.P = Axes.proj ∧ u.x = v.x ∧
        ∀ e w, u.read e w = v.read (-e) (w.2,w.1) := by
  obtain ⟨r,pr,test,_,z,kz,nz⟩ := C.direct j d t cap
  have idem : ∀ x, r.P (r.P x) = r.P x := by rw [pr]; exact Axes.idem
  obtain ⟨u,v,pu,pv,x,swap⟩ := r.compatible r.fAdd id id (fun _ _ => rfl) (fun _ _ => rfl)
    (fun _ => rfl) (fun _ => rfl) (fun _ => rfl) idem (Axes.thirds thirds) kz nz test
  exact ⟨r.pair test,pr,rfl,rfl,u,v,pu.trans pr,pv.trans pr,x,swap⟩

end Certificate

#print axioms Chart.evidence
#print axioms Chart.xSeparate
#print axioms spanTest
#print axioms basis
#print axioms Certificate.trace
#print axioms Certificate.three
#print axioms Certificate.ordinary
#print axioms Certificate.direct
#print axioms Certificate.both
end ThetaWitness.OrdinaryModel
