import Mumford

/-! The quadratic chart is in bijection with the complement of theta. -/
noncomputable section
open Polynomial QuadraticAlgebra
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K) [CharZero K]

omit [CharZero K] in
theorem Presents.swap {d : Datum c} {p q : Aff c} (h : Presents c d p q) :
    Presents c d q p := by
  simpa only [Presents,u,mul_comm] using h

theorem Presents.unique {d e : Datum c} {p q : Aff c} (h : Presents c d p q)
    (k : Presents c e p q) : d = e := by
  apply Datum.ext
  · exact h.1.trans k.1.symm
  · have t := (idealBasis c _ _ k.2 d.v 1).mp h.2
    rw [mul_one,← h.1] at t
    by_contra ne
    have g := natDegree_le_of_dvd t (sub_ne_zero.mpr ne)
    rw [d.two] at g
    have := natDegree_sub_le d.v e.v
    have := d.small
    have := e.small
    omega

omit [CharZero K] in
theorem Presents.eval {d : Datum c} {a b : Aff c} (g : Presents c d a b) : d.v.eval a.val.1 = -a.val.2 := by
  have hz := RingHom.mem_ker.mp (vanishes c a (Ideal.mul_le_left g.2))
  change atPoint c a (⟨d.v,1⟩ : R c) = 0 at hz
  simp [atPoint] at hz
  exact eq_neg_of_add_eq_zero_left hz

omit [CharZero K] in
theorem Presents.same {d : Datum c} {p q r s : Aff c} (h : Presents c d p q)
    (k : Presents c d r s) : p = r ∨ p = s := by
  have m := congrArg (Polynomial.eval p.val.1) (h.1.symm.trans k.1)
  have one (a : Aff c) (ea : d.v.eval a.val.1 = -a.val.2) (t : p.val.1 = a.val.1) :
      p = a := by
    have y := Presents.eval c h
    rw [t,ea,neg_inj] at y
    exact Subtype.ext (Prod.ext t y.symm)
  simp [u,base,eq_comm (a := (0:K)),sub_eq_zero] at m
  exact m.imp (one r (Presents.eval c k)) (one s (Presents.eval c (Presents.swap c k)))

variable [IsAlgClosed K]

omit [CharZero K] in
theorem quadratic_split (d : Datum c) :
    ∃ t r : K, d.a = (X - C t) * (X - C r) := by
  obtain ⟨x,b,eq,_,ed⟩ := splitRoot d.a d.monic.ne_zero (by rw [d.two]; decide)
  have hm := (monic_X_sub_C x).of_mul_monic_left (eq ▸ d.monic)
  have hd := d.two
  exact ⟨x,-b.coeff 0,by rw [eq,map_neg,sub_neg_eq_add]; exact congrArg _ (hm.eq_X_add_C (by omega))⟩

theorem find_pair (d : Datum c) : ∃ p q, Presents c d p q := by
  obtain ⟨x,y,e⟩ := quadratic_split c d
  have dv := d.dvd
  rw [e] at dv
  have point (t : K) (h : X - C t ∣ d.v^2 - c.f) :
      ∃ p : Aff c, p.val.1 = t ∧ d.v.eval p.val.1 = -p.val.2 := by
    have a := dvd_iff_isRoot.mp h
    simp [IsRoot,sub_eq_zero] at a
    exact ⟨⟨(t,-d.v.eval t),by simpa using a⟩,rfl,(neg_neg _).symm⟩
  obtain ⟨p,hp,ep⟩ := point x (dvd_of_mul_right_dvd dv)
  obtain ⟨q,hq,eq⟩ := point y (dvd_of_mul_left_dvd dv)
  subst x y
  refine ⟨p,q,e,?_⟩
  rw [← linear_graph c p _ ep,← linear_graph c q _ eq,graph_mul c _ _ _ dv,← plusY]
  exact rightMem c _ _

end ThetaSquare.Quintic
