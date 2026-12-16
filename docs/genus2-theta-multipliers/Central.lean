import Descent

namespace ThetaIntersection
open ThetaWitness Lean.Grind
open ThetaCover.Diagram (mapZero mapNeg)

variable {d e : Fin 3} {K H : Triple → Plane → Prop}
variable {s : DeckData d K} {t : DeckData e H}
variable {c : Alignment s t} {a : Polar c}

/-- The trace of a geometric elliptic endomorphism is integral.
    Conjugation by geometric Frobenius preserves endomorphisms. -/
structure EllipticLaws (a : Polar c) : Prop where
  trace : ∀ {u v}, a.law.rel .D .D u v → ∃ n : Int, ∀ x, u x + v x = n • x
  twist : ∀ {u v}, a.law.rel .D .D u v →
    ∃ r z, a.law.rel .D .D r z ∧ ∀ x, r (s.ar.pi x) = s.ar.pi (u x)

theorem squareCast {k : Type} [Field k] (x : k) (h : x*x = 0) : x = 0 := by grind

theorem noSquare (k : Type) [Field k] [IsCharP k p.toNat] (n m : Int)
    (h : 2*(n*n) + p*m = 0) : n%p = 0 := by
  have div : (n*n)%p = 0 := by
    have e : n*n = p*(-819304752*m-n*n) := by
      unfold p at *
      grind
    rw [e,Int.mul_emod_right]
  have e := (IsCharP.intCast_eq_zero_iff (α:=k) p.toNat (n*n)).mpr div
  rw [Ring.intCast_mul] at e
  have zero := squareCast _ e
  exact (IsCharP.intCast_eq_zero_iff p.toNat _).mp zero

theorem Polar.minus {u v r z : s.geom.D → s.geom.D} (h : a.law.rel .D .D u v)
    (g : a.law.rel .D .D r z) :
    a.law.rel .D .D (fun x => u x - r x) (fun x => v x - z x) := by
  apply a.law.changeMaps (a.law.sum h (a.law.scale g (-1)))
  all_goals intro x; grind

namespace EllipticLaws
variable (k : Type) [Field k] [IsCharP k p.toNat]
variable (o : EllipticLaws a) (h : Factors s)
variable (third : ∀ x : s.geom.D, ∃ y, x = y+y+y) (onto : ∀ x, ∃ y, s.ar.pi y = x)

include k o h third in
theorem skewDivides {w : s.geom.D → s.geom.D}
    (skew : a.law.rel .D .D w (fun x => -w x)) (n : Int)
    (eq : ∀ x, w (s.ar.pi x) = n • x) : n%p = 0 := by
  have add := a.law.additive skew
  obtain ⟨m,hm⟩ := o.trace (a.law.comp skew skew)
  apply noSquare k n m
  apply RotationData.scalarZero third
  intro x
  have sq := hm (s.ar.pi (s.ar.pi x))
  simp only [mapNeg add,AddCommGroup.neg_neg] at sq
  rw [eq,mapCoeff add,eq,h.elliptic,IntModule.zsmul_neg,← IntModule.mul_zsmul,
    ← IntModule.mul_zsmul,Int.mul_comm m] at sq
  rw [IntModule.add_zsmul,IntModule.mul_zsmul]
  grind

include k o h third onto in
theorem centralizer {u v : s.geom.D → s.geom.D} (adj : a.law.rel .D .D u v)
    (comm : ∀ x, s.ar.pi (u x) = u (s.ar.pi x)) :
    ∃ i j : Int, ∀ x, u x = combine x (s.ar.pi x) i j := by
  obtain ⟨t',tr⟩ := o.trace adj
  obtain ⟨n,nh⟩ := o.trace (a.law.comp adj (a.pi h onto))
  let w := fun x => u x - v x
  have skew : a.law.rel .D .D w (fun x => -w x) := by
    apply a.law.changeMaps (Polar.minus adj (a.law.swap adj)) (fun _ => rfl)
    intro x
    unfold w
    grind
  have eq (x) : w (s.ar.pi x) = n • x := by
    have e := nh x
    rw [comm,mapNeg (a.law.additive (a.law.swap adj))] at e
    exact (AddCommGroup.sub_eq_add_neg _ _).trans e
  have div := skewDivides k o h third skew n eq
  let j := -(n/p)
  have diff (x) : u x - v x = j • s.ar.pi x := by
    obtain ⟨y,rfl⟩ := onto x
    change w (s.ar.pi y) = _
    have rel : j*p = -n := by
      have e := Int.emod_add_mul_ediv n p
      rw [div,Int.zero_add] at e
      rw [show j = -(n/p) by rfl,Int.neg_mul,Int.mul_comm,e]
    rw [eq,h.elliptic,IntModule.zsmul_neg,← IntModule.mul_zsmul,rel,
      IntModule.neg_zsmul,AddCommGroup.neg_neg]
  have twice (x) : u x + u x = combine x (s.ar.pi x) t' j := by
    rw [combine,← diff,← tr]
    grind
  have par := (c.rot.pairTwo h t' j).mp (by
    rw [← twice,← a.law.additive adj,c.rot.double,mapZero (a.law.additive adj)])
  refine ⟨t'/2,j/2,?_⟩
  intro x
  obtain ⟨y,rfl⟩ := s.geom.halvesD x
  rw [a.law.additive adj,twice,combine,combine,s.ar.piAdd,
    IntModule.zsmul_add,IntModule.zsmul_add,← IntModule.add_zsmul,
    ← IntModule.add_zsmul,show t'/2+t'/2=t' by omega,show j/2+j/2=j by omega]

include k o h third onto in
theorem coordinates {u v : s.geom.D → s.geom.D} (adj : a.law.rel .D .D u v) :
    ∃ q, ∀ x, c.rot.value q x = (6:Int) • u x := by
  obtain ⟨r,z,ar,conj⟩ := o.twist adj
  have back (x) : s.ar.pi (r x) = u (s.ar.pi x) := by
    obtain ⟨y,rfl⟩ := onto x
    rw [conj,h.elliptic,h.elliptic,mapNeg (a.law.additive adj),mapCoeff (a.law.additive adj)]
  have plus (x) : s.ar.pi (u x + r x) = u (s.ar.pi x) + r (s.ar.pi x) := by
    rw [s.ar.piAdd,back,conj,AddCommMonoid.add_comm]
  have diff (x) : s.ar.pi (c.rot.tau (u x - r x)) =
      c.rot.tau (u (s.ar.pi x) - r (s.ar.pi x)) := by
    rw [c.rot.anti,AddCommGroup.sub_eq_add_neg,s.ar.piAdd,mapNeg s.ar.piAdd,back,conj,
      AddCommGroup.sub_eq_add_neg,c.rot.tauAdd,c.rot.tauAdd,mapNeg c.rot.tauAdd,mapNeg c.rot.tauAdd]
    grind
  obtain ⟨i,j,hx⟩ := centralizer k o h third onto (a.law.sum adj ar) plus
  obtain ⟨l,m,hy⟩ := centralizer k o h third onto (a.law.comp (Polar.minus adj ar) a.tau) diff
  refine ⟨(3*i,-l,3*j,-m),?_⟩
  intro x
  have ey := congrArg c.rot.tau (hy x)
  rw [c.rot.square,combine,c.rot.tauAdd,mapCoeff c.rot.tauAdd,mapCoeff c.rot.tauAdd] at ey
  have ex := hx x
  unfold combine at ex
  simp only [RotationData.value,IntModule.neg_zsmul,IntModule.mul_zsmul]
  grind

end EllipticLaws

#print axioms squareCast
#print axioms noSquare
#print axioms Polar.minus
#print axioms EllipticLaws.skewDivides
#print axioms EllipticLaws.centralizer
#print axioms EllipticLaws.coordinates

end ThetaIntersection
