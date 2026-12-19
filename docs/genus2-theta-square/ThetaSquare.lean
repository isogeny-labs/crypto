import Mathlib.Topology.KrullDimension
import Mathlib.FieldTheory.IsAlgClosed.Basic
import Mathlib.Tactic.Abel
import Mathlib.Tactic.NormNum
import Mathlib.Algebra.BigOperators.Group.Multiset.Basic

namespace ThetaSquare
open Set Order TopologicalSpace

/-- A closed continuous map injective outside two points from a space of dimension at least n
into an irreducible space of dimension at most n is surjective. -/
theorem fills {X Y : Type} [TopologicalSpace X] [TopologicalSpace Y]
    [IrreducibleSpace Y] [T1Space X] (f : X → Y) (b c : X)
    (collisions : ∀ x y, f x = f y → x = y ∨ x = b ∨ x = c)
    (cont : Continuous f) (closed : IsClosedMap f) (n : ℕ)
    (source : (n : WithBot ℕ∞) ≤ topologicalKrullDim X)
    (target : topologicalKrullDim Y < ((n+1 : ℕ) : WithBot ℕ∞)) :
    Function.Surjective f := by
  let F : IrreducibleCloseds X → IrreducibleCloseds Y := fun s =>
    ⟨f '' (s : Set X), s.isIrreducible.image f cont.continuousOn, closed _ s.isClosed⟩
  have mono : StrictMono F := by
    intro s t h
    refine lt_of_le_not_ge (image_mono (show (s : Set X) ⊆ t from h.le)) ?_
    intro he
    have split := isPreirreducible_iff_isClosed_union_isClosed.mp
      t.isIrreducible.isPreirreducible
    have single : ∀ w : X, ¬ (t : Set X) ⊆ {w} := by
      intro w hw
      obtain ⟨z,hz⟩ := s.isIrreducible.nonempty
      apply h.not_ge
      intro x hx
      have ez : z = w := hw (h.le hz)
      have ex : x = w := hw hx
      rw [← ez] at ex
      exact ex.symm ▸ hz
    have sub : (t : Set X) ⊆ (s : Set X) ∪ ({b} ∪ {c}) := by
      intro x hx
      obtain ⟨z,hz,e⟩ := he (show f x ∈ F t from ⟨x,hx,rfl⟩)
      rcases collisions x z e.symm with rfl | hb | hc
      · exact Or.inl hz
      · exact Or.inr (Or.inl hb)
      · exact Or.inr (Or.inr hc)
    have small := (split _ _ s.isClosed (isClosed_singleton.union isClosed_singleton)
      sub).resolve_left h.not_ge
    exact single c ((split _ _ isClosed_singleton isClosed_singleton small).resolve_left (single b))
  intro y
  by_contra miss
  let U : IrreducibleCloseds Y :=
    ⟨univ, IrreducibleSpace.isIrreducible_univ Y, isClosed_univ⟩
  have proper : ∀ s, F s < U := by
    intro s
    refine lt_of_le_not_ge (Set.subset_univ _) ?_
    intro h
    obtain ⟨x,_,e⟩ := h (show y ∈ U from trivial)
    exact miss ⟨x,e⟩
  apply (not_lt_of_ge source)
  apply krullDim_lt_coe_iff.mpr
  intro p
  have h := krullDim_lt_coe_iff.mp target
    ((p.map F mono).snoc U (show (p.map F mono).last < U from by
      simpa using proper p.last))
  simpa using h


/-- Zariski data for a proper family with values in an irreducible surface.
No assertion on fibers or on the restriction map is included. -/
structure SurfaceFamily {X Y : Type} (f : X → Y) where
  sourceTopology : TopologicalSpace X
  pointsClosed : @T1Space X sourceTopology
  targetTopology : TopologicalSpace Y
  irreducible : @IrreducibleSpace Y targetTopology
  sourceDim : (2 : WithBot ℕ∞) ≤ @topologicalKrullDim X sourceTopology
  targetDim : @topologicalKrullDim Y targetTopology < (3 : WithBot ℕ∞)
  regular : @Continuous X Y sourceTopology targetTopology f
  proper : @IsClosedMap X Y sourceTopology targetTopology f

/-- Dimensions of sections in the splitting Pic(C) = ℤ × J at W.
The canonical class in this splitting is (2,0). -/
structure LinearSystems {C J : Type} [AddCommGroup J] (a : C → J) where
  h : ℤ → J → ℕ
  rr : ∀ d x, (h d x : ℤ) - h (2-d) (-x) = d - 1
  sections : ∀ (d : ℕ) x, 0 < h d x ↔
    ∃ E : Multiset C, E.card = d ∧ (E.map a).sum = x
  pencil : ∀ E F : Multiset C, E.card = F.card →
    (E.map a).sum = (F.map a).sum → E ≠ F → 2 ≤ h E.card (E.map a).sum

theorem LinearSystems.effective {C J : Type} [AddCommGroup J] {a : C → J}
    (l : LinearSystems a) (x : J) : ∃ p q, a p + a q = x := by
  have e := l.rr 2 x
  obtain ⟨E,hE,r⟩ := (l.sections 2 x).mp (by norm_num; omega)
  obtain ⟨p,q,rfl⟩ := Multiset.card_eq_two.mp hE
  exact ⟨p,q,by simpa using r⟩

theorem LinearSystems.uniquePair {C J : Type} [AddCommGroup J] {a : C → J}
    (l : LinearSystems a) (p q r s : C) (ne : a p + a q ≠ 0)
    (eq : a r + a s = a p + a q) : r = p ∨ r = q := by
  have van : l.h 0 (-(a p + a q)) = 0 := by
    by_contra hv
    obtain ⟨E,hE,h⟩ := (l.sections 0 (-(a p + a q))).mp (by simpa using Nat.pos_of_ne_zero hv)
    rw [Multiset.card_eq_zero.mp hE] at h
    exact (neg_ne_zero.mpr ne) (h.symm.trans (by simp))
  have dim := l.rr 2 (a p + a q)
  rw [sub_self, van] at dim
  have same : ({p,q} : Multiset C) = {r,s} := by
    by_contra hn
    have he := l.pencil {p,q} {r,s} (by simp) (by simp [eq]) hn
    simp at he
    omega
  have hr : r ∈ ({p,q} : Multiset C) := by rw [same]; simp
  simpa using hr

def reflect {K : Type} [Field K] (f : Polynomial K)
    (p : Option {z : K × K // z.2 ^ 2 = f.eval z.1}) :
    Option {z : K × K // z.2 ^ 2 = f.eval z.1} :=
  p.map fun z => ⟨(z.val.1, -z.val.2), by simp [z.property]⟩

/-- Homogeneous coordinates of the canonical direction. -/
def direction {K : Type} [Field K] {f : Polynomial K}
    (p : Option {z : K × K // z.2 ^ 2 = f.eval z.1}) : K × K :=
  match p with
  | none => (0,1)
  | some z => (1,z.val.1)

-- C denotes geometric points, J = Pic⁰(C), B = Pic(J).
-- a(P) = [P-W] with W Weierstrass. D is the class of a(C).
-- res on Pic⁰(J) is restriction along a.
structure Geometry (K C J B : Type) [Field K] [IsAlgClosed K] [CharZero K]
    [AddCommGroup J] [AddCommGroup B] where
  -- Smooth genus-two model Y² = f(X) with one point at infinity.
  f : Polynomial K
  quintic : f.natDegree = 5
  smooth : ∀ x : K, f.eval x = 0 → f.derivative.eval x ≠ 0
  points : C ≃ Option {p : K × K // p.2 ^ 2 = f.eval p.1}
  a : C → J
  infinity : a (points.symm none) = 0
  -- Principal divisor of X − x(P), including a double zero at a branch.
  vertical : ∀ z : {p : K × K // p.2 ^ 2 = f.eval p.1},
    a (points.symm (some z)) + a (points.symm (reflect f (some z))) = 0
  systems : LinearSystems a
  D : B
  translate : J → B → B
  inversePull : B → B
  -- Class of the reduced codimension-one part of a closed support.
  reduced : Set J → B
  originClass : D = reduced (Set.range a)
  move : ∀ x S, translate x (reduced S) = reduced ((fun u => u + x) ⁻¹' S)
  reverse : ∀ S, inversePull (reduced S) = reduced ((fun u => -u) ⁻¹' S)
  picZero : AddSubgroup B
  algebraic : ∀ x, translate x D - D ∈ picZero
  res : B →+ J
  degree : B →+ ℤ
  flat : ∀ b, b ∈ picZero → degree b = 0
  family : SurfaceFamily (fun x : J => (⟨translate x D - D, algebraic x⟩ : picZero))
  -- Divisor of a nonzero restricted theta section, with its support.
  zeros : ∀ x, (∃ r, ¬ ∃ s, a r + x = a s) → ∃ E : Multiset C,
    (E.card : ℤ) = degree (translate x D) ∧
    res (translate x D) = (E.map a).sum ∧
    (∀ r, r ∈ E ↔ ∃ s, a r + x = a s) ∧
    ((∀ r s, a r + x = a s →
      let u := direction (points r)
      let v := direction (points s)
      u.1 * v.2 - u.2 * v.1 ≠ 0) → E.Nodup)

variable {K C J B : Type} [Field K] [IsAlgClosed K] [CharZero K]
  [AddCommGroup J] [AddCommGroup B] (g : Geometry K C J B)

def Geometry.invol (p : C) := g.points.symm (reflect g.f (g.points p))

theorem Geometry.branch (x : K) (h : g.f.eval x = 0) :
    let p := g.points.symm (some ⟨(x,0), by simp [h]⟩)
    g.invol p = p := by
  simp [Geometry.invol, reflect]

theorem Geometry.conjugate (p : C) : g.a (g.invol p) = -g.a p := by
  obtain ⟨z,rfl⟩ := g.points.symm.surjective p
  cases z with
  | none => simp [Geometry.invol, reflect, g.infinity]
  | some z =>
    apply eq_neg_of_add_eq_zero_left
    rw [add_comm]
    simpa only [Geometry.invol, Equiv.apply_symm_apply] using g.vertical z

theorem Geometry.zero : g.translate 0 g.D = g.D := by
  rw [g.originClass, g.move]
  simp

theorem Geometry.compose (x z : J) :
    g.translate x (g.translate z g.D) = g.translate (x + z) g.D := by
  rw [g.originClass, g.move, g.move, g.move]
  congr 1
  ext u
  simp [add_assoc]

theorem Geometry.inversion (z : J) :
    g.inversePull (g.translate z g.D) = g.translate (-z) g.D := by
  rw [g.originClass, g.move, g.reverse, g.move]
  congr 1
  ext u
  change (∃ p, g.a p = -u + z) ↔ ∃ p, g.a p = u + -z
  constructor <;> rintro ⟨p,h⟩ <;> exact ⟨g.invol p, by rw [g.conjugate,h]; abel⟩

theorem nonzeroPoint : ∃ p, g.a p ≠ 0 := by
  by_contra! h
  have trivialJ : ∀ x : J, x = 0 := by
    intro x
    obtain ⟨p,q,rfl⟩ := g.systems.effective x
    rw [h,h,add_zero]
  let _ := g.family.sourceTopology
  have small : ∀ u v : IrreducibleCloseds J, u ≤ v := by
    intro u v x _
    obtain ⟨y,hy⟩ := v.isIrreducible.nonempty
    exact ((trivialJ y).trans (trivialJ x).symm) ▸ hy
  have le : topologicalKrullDim J ≤ 0 :=
    krullDim_nonpos_iff_forall_isMax.mpr (fun u v _ => small v u)
  have h2 : (2 : WithBot ℕ∞) ≤ 0 := g.family.sourceDim.trans le
  norm_num at h2

theorem embedding : Function.Injective g.a := by
  intro p q e
  obtain ⟨r,hr⟩ : ∃ r, g.a p + g.a r ≠ 0 := by
    by_cases h : g.a p = 0
    · obtain ⟨r,hr⟩ := nonzeroPoint g
      exact ⟨r, by rwa [h,zero_add]⟩
    · exact ⟨g.points.symm none, by rwa [g.infinity,add_zero]⟩
  have a := g.systems.uniquePair p r q r hr (by rw [e])
  have b := g.systems.uniquePair q r p r (by rwa [← e]) (by rw [e])
  grind

include g in
theorem thirdPoint (p q : C) : ∃ r, r ≠ p ∧ r ≠ q := by
  classical
  let coord : C → K := fun r => ((g.points r).map (fun z => z.val.1)).getD 0
  obtain ⟨t,ht⟩ := Infinite.exists_notMem_finset ({coord p,coord q} : Finset K)
  obtain ⟨y,hy⟩ := IsAlgClosed.exists_pow_nat_eq (g.f.eval t) zero_lt_two
  let r := g.points.symm (some ⟨(t,y),hy⟩)
  have hr : coord r = t := by simp [coord, r]
  refine ⟨r, ?_, ?_⟩
  · intro h
    exact ht (by rw [← hr,h]; simp)
  · intro h
    exact ht (by rw [← hr,h]; simp)

theorem properCut (x : J) (hx : x ≠ 0) :
    ∃ r, ¬ ∃ s, g.a r + x = g.a s := by
  obtain ⟨p,q,e⟩ := g.systems.effective (-x)
  obtain ⟨r,hp,hq⟩ := thirdPoint g p q
  refine ⟨r, ?_⟩
  rintro ⟨s,hs⟩
  apply (not_or_intro hp hq)
  apply g.systems.uniquePair p q r (g.invol s) (by rw [e]; exact neg_ne_zero.mpr hx)
  rw [g.conjugate, ← hs, e]
  abel

/-- Infinity and a finite branch meet with different canonical directions.
This one translate determines the degree of every translate. -/
theorem selfDegree : g.degree g.D = 2 := by
  obtain ⟨t,ht⟩ := IsAlgClosed.exists_root g.f (by
    intro he
    have hn := g.quintic
    simp [Polynomial.natDegree, he] at hn)
  change g.f.eval t = 0 at ht
  let p : C := g.points.symm (some ⟨(t,0), by simp [ht]⟩)
  let w := g.points.symm none
  have hw : g.a w = 0 := g.infinity
  have hne : p ≠ w := by
    intro h
    cases g.points.symm.injective h
  have hp : g.a p ≠ 0 := fun h => hne (embedding g (h.trans hw.symm))
  have order : g.a p + g.a p = 0 := by
    have h := g.conjugate p
    rw [show g.invol p = p from g.branch t ht] at h
    exact (congrArg (fun z => z + g.a p) h).trans (neg_add_cancel _)
  have pairs : ∀ r s, g.a r + g.a p = g.a s →
      (r = p ∧ s = w) ∨ (r = w ∧ s = p) := by
    intro r s h
    have h' : g.a p = -g.a p := eq_neg_of_add_eq_zero_left order
    have hr := g.systems.uniquePair p w r (g.invol s) (by rwa [hw,add_zero])
      (by rw [g.conjugate, ← h, hw, add_zero]; calc
            _ = -g.a p := by abel
            _ = _ := h'.symm)
    rcases hr with rfl | rfl
    · exact Or.inl ⟨rfl,embedding g (by rw [← h, order, hw])⟩
    · exact Or.inr ⟨rfl,embedding g (by rw [← h, hw, zero_add])⟩
  obtain ⟨E,hd,_,supp,simple⟩ := g.zeros _ (properCut g _ hp)
  have nd : E.Nodup := by
    apply simple
    intro r s h
    rcases pairs r s h with ⟨rfl,rfl⟩|⟨rfl,rfl⟩ <;>
      simp [direction,p,w]
  have eq : E = {p,w} := by
    apply (Multiset.Nodup.ext nd (by simp [hne])).mpr
    intro r
    rw [supp]
    simp only [Multiset.insert_eq_cons, Multiset.mem_cons, Multiset.mem_singleton]
    constructor
    · rintro ⟨s,h⟩
      exact (pairs r s h).imp And.left And.left
    · rintro (rfl | rfl)
      · exact ⟨w,order.trans hw.symm⟩
      · exact ⟨p,by rw [hw,zero_add]⟩
  have flat := g.flat _ (g.algebraic (g.a p))
  rw [map_sub, ← hd,eq] at flat
  norm_num at flat
  omega

theorem cut (x : J) (hx : x ≠ 0) :
    ∃ u v, g.res (g.translate x g.D) = g.a u + g.a v ∧
    ∀ r, (r = u ∨ r = v) ↔ ∃ s, g.a r + x = g.a s := by
  obtain ⟨E,hdeg,hres,hs,_⟩ := g.zeros x (properCut g x hx)
  have hd : g.degree (g.translate x g.D - g.D) = 0 := g.flat _ (g.algebraic x)
  rw [map_sub, selfDegree g, ← hdeg] at hd
  obtain ⟨u,v,rfl⟩ := Multiset.card_eq_two.mp (show E.card = 2 by omega)
  refine ⟨u,v,?_,fun r => ?_⟩
  · rw [hres]
    simp
  · simpa using hs r

private theorem pair {u v p q : C} (h : ∀ r, (r = u ∨ r = v) ↔ (r = p ∨ r = q)) :
    (u = p ∧ v = q) ∨ (u = q ∧ v = p) := by
  have hu := (h u).mp (.inl rfl)
  have hv := (h v).mp (.inr rfl)
  have hp := (h p).mpr (.inl rfl)
  have hq := (h q).mpr (.inr rfl)
  grind

def delta (x : J) := g.translate x g.D - g.D

theorem restrictAway (x : J) (hx : x ≠ 0) :
    g.res (g.translate x g.D) = -x := by
  obtain ⟨p,q,e⟩ := g.systems.effective (-x)
  obtain ⟨u,v,d,h⟩ := cut g x hx
  have supp : ∀ r, (r = u ∨ r = v) ↔ (r = p ∨ r = q) := by
    intro r
    rw [h]
    constructor
    · rintro ⟨s,hs⟩
      apply g.systems.uniquePair p q r (g.invol s) (by rw [e]; exact neg_ne_zero.mpr hx)
      rw [g.conjugate, ← hs, e]
      abel
    · rintro (rfl|rfl)
      · exact ⟨g.invol q, by rw [g.conjugate, ← neg_neg x, ← e]; abel⟩
      · exact ⟨g.invol p, by rw [g.conjugate, ← neg_neg x, ← e]; abel⟩
  rw [d, ← e]
  rcases pair supp with ⟨rfl,rfl⟩|⟨rfl,rfl⟩
  · rfl
  · exact add_comm _ _

/-- The translation family fills Pic⁰(J). -/
theorem allClasses (b : g.picZero) :
    ∃ x, delta g x = b.val := by
  let f : J → g.picZero := fun x => ⟨delta g x, g.algebraic x⟩
  let _ := g.family.sourceTopology
  let _ := g.family.targetTopology
  let _ := g.family.irreducible
  let _ := g.family.pointsClosed
  have collisions : ∀ x y, f x = f y → x = y ∨ x = 0 ∨ x = -g.res g.D := by
    intro x y e
    by_cases hx : x = 0
    · exact Or.inr (Or.inl hx)
    have h : g.translate x g.D = g.translate y g.D :=
      sub_left_inj.mp (congrArg Subtype.val e)
    have eq := congrArg g.res h
    rw [restrictAway g x hx] at eq
    by_cases hy : y = 0
    · rw [hy, g.zero] at eq
      exact Or.inr (Or.inr (by rw [← eq,neg_neg]))
    rw [restrictAway g y hy] at eq
    exact Or.inl (neg_injective eq)
  obtain ⟨x,h⟩ := fills f 0 (-g.res g.D) collisions g.family.regular g.family.proper 2
    g.family.sourceDim (by simpa using g.family.targetDim) b
  exact ⟨x, congrArg Subtype.val h⟩

/-- A subgroup containing every value except possibly one contains that
value too here. This recovers the normalized self-restriction without
assuming the adjunction isomorphism. -/
theorem originRestriction : g.res g.D = 0 := by
  obtain ⟨p,hp⟩ := nonzeroPoint g
  obtain ⟨r,hr,hw⟩ := thirdPoint g p (g.points.symm none)
  obtain ⟨x,hx,hxc⟩ : ∃ x : J, x ≠ 0 ∧ x ≠ -g.res g.D := by
    by_cases he : g.a p = -g.res g.D
    · exact ⟨g.a r, fun h => hw (embedding g (h.trans g.infinity.symm)),
        fun h => hr (embedding g (h.trans he.symm))⟩
    · exact ⟨_,hp,he⟩
  let y := -g.res g.D - x
  have hy : y ≠ 0 := sub_ne_zero.mpr (Ne.symm hxc)
  obtain ⟨z,hz⟩ := allClasses g ⟨_,g.picZero.add_mem (g.algebraic x) (g.algebraic y)⟩
  change delta g z = delta g x + delta g y at hz
  have h := congrArg g.res hz
  unfold delta at h
  rw [map_add, map_sub, map_sub, map_sub, restrictAway g x hx, restrictAway g y hy] at h
  have zero : g.res (g.translate z g.D) = 0 := by
    apply sub_left_inj.mp (show g.res (g.translate z g.D) - g.res g.D = 0 - g.res g.D from ?_)
    rw [h]
    unfold y
    abel
  by_cases he : z = 0
  · rwa [he, g.zero] at zero
  rw [restrictAway g z he] at zero
  exact (neg_ne_zero.mpr he zero).elim

theorem restrictDelta (x : J) : g.res (delta g x) = -x := by
  by_cases hx : x = 0
  · simp [hx, delta, g.zero]
  rw [delta, map_sub, restrictAway g x hx, originRestriction, sub_zero]

theorem faithful (u v : B) (hu : u ∈ g.picZero) (hv : v ∈ g.picZero)
    (h : g.res u = g.res v) : u = v := by
  obtain ⟨x,hx⟩ := allClasses g ⟨u,hu⟩
  obtain ⟨y,hy⟩ := allClasses g ⟨v,hv⟩
  change delta g x = u at hx
  change delta g y = v at hy
  rw [← hx, ← hy, restrictDelta, restrictDelta, neg_inj] at h
  exact hx.symm.trans ((congrArg (delta g) h).trans hy)

theorem deltaAdd (x y : J) : delta g (x+y) = delta g x + delta g y := by
  apply faithful g _ _ (g.algebraic _) (g.picZero.add_mem (g.algebraic x) (g.algebraic y))
  rw [map_add]
  change g.res (delta g (x+y)) = g.res (delta g x) + g.res (delta g y)
  rw [restrictDelta, restrictDelta, restrictDelta]
  abel

theorem translated (L : B) (theta : ∃ z, L = g.translate z g.D) (x : J) :
    g.translate x L = delta g x + L := by
  obtain ⟨z,rfl⟩ := theta
  rw [g.compose, ← sub_add_cancel (g.translate (x+z) g.D) g.D]
  change delta g (x+z) + _ = _
  rw [deltaAdd]
  unfold delta
  abel

theorem square (L : B) (theta : ∃ z, L = g.translate z g.D) (x y : J) :
    g.translate x L + g.translate y L = g.translate (x+y) L + L := by
  simp only [translated g L theta, deltaAdd]
  abel

theorem stabilizer (L : B) (theta : ∃ z, L = g.translate z g.D) (x : J) :
    g.translate x L = L ↔ x = 0 := by
  rw [translated g L theta, add_eq_right]
  constructor
  · intro h
    have h0 : delta g 0 = 0 := by simp [delta, g.zero]
    have e := congrArg g.res (h.trans h0.symm)
    rwa [restrictDelta, restrictDelta, neg_inj] at e
  · rintro rfl
    simp [delta, g.zero]

theorem twoTorsion (L : B) (theta : ∃ z, L = g.translate z g.D)
    (x : J) (order : x+x = 0) :
    g.translate x L + g.translate x L = L + L := by
  rw [square g L theta, order, (stabilizer g L theta 0).mpr rfl]

theorem counterexample (L : B) (theta : ∃ z, L = g.translate z g.D)
    (_symmetry : g.inversePull L = L) :
    ∃ x : J, x+x = 0 ∧ g.translate x L ≠ L := by
  obtain ⟨t,ht⟩ := IsAlgClosed.exists_root g.f (by intro he; have hn := g.quintic; simp [Polynomial.natDegree, he] at hn)
  change g.f.eval t = 0 at ht
  let p : C := g.points.symm (some ⟨(t,0), by simp [ht]⟩)
  have fixed : g.invol p = p := g.branch t ht
  have h := g.conjugate p
  rw [fixed] at h
  refine ⟨g.a p, ?_, ?_⟩
  · exact (congrArg (fun z => z + g.a p) h).trans (neg_add_cancel _)
  · intro e
    have eq := embedding g (((stabilizer g L theta _).mp e).trans g.infinity.symm)
    cases g.points.symm.injective eq

theorem symmetricBase : g.inversePull g.D = g.D := by
  simpa only [neg_zero, g.zero] using g.inversion 0

theorem failsOnBase : ∃ x : J, x+x = 0 ∧ g.translate x g.D ≠ g.D :=
  counterexample g g.D ⟨0, g.zero.symm⟩ (symmetricBase g)

end ThetaSquare
#print axioms ThetaSquare.counterexample
#print axioms ThetaSquare.square
#print axioms ThetaSquare.stabilizer
#print axioms ThetaSquare.twoTorsion
#print axioms ThetaSquare.failsOnBase
#print axioms ThetaSquare.faithful
#print axioms ThetaSquare.LinearSystems.uniquePair
#print axioms ThetaSquare.cut
#print axioms ThetaSquare.embedding
#print axioms ThetaSquare.Geometry.inversion
#print axioms ThetaSquare.originRestriction
#print axioms ThetaSquare.selfDegree
#print axioms ThetaSquare.LinearSystems.effective
#print axioms ThetaSquare.properCut
#print axioms ThetaSquare.fills
#print axioms ThetaSquare.allClasses
