import BackRegular

/-! Regularity of the Abel map on both charts of the completed curve. -/
noncomputable section
open Polynomial Filter Topology ThetaSquare.Affine
namespace ThetaSquare.Quintic
variable {K T : Type} [Field K] (c : Model K)

structure Back where
  point : Points c
  t : K
  s : K
  valid : AtBack c point t s

def origin : Back c := ⟨none,0,0,Or.inl ⟨rfl,rfl,rfl⟩⟩
def backRing : Coord K (Back c) := generated (fun i u => (![u.t,u.s] : Fin 2 → K) i)

def RegularC (A : Coord K T) (x : T) (F : T → Points c) : Prop :=
  (∃ p : T → Aff c, RegFinite c A x p ∧ ∀ᶠ y in around A x, F y = some (p y)) ∨
  (∃ t s : T → K, Loc A x t ∧ Loc A x s ∧ ∀ᶠ y in around A x, AtBack c (F y) (t y) (s y))

theorem finite_family (p : Aff c) : RegularC c (finiteRing c) p some :=
  Or.inl ⟨id,(finite_regular c).mp (regular_id _ _),Eventually.of_forall fun _ => rfl⟩

theorem back_family (p : Back c) : RegularC c (backRing c) p Back.point :=
  Or.inr ⟨Back.t,Back.s,global (coord_mem _ 0),global (coord_mem _ 1),
    Eventually.of_forall fun z => z.valid⟩

theorem regularC_comp {A : Coord K T} {U : Type} {B : Coord K U} {x : T}
    {F : U → Points c} {f : T → U} (h : RegularC c B (f x) F) (k : RegularAt A B f x) :
    RegularC c A x (fun y => F (f y)) := by
  rcases h with ⟨p,hp,e⟩|⟨t,s,r,u,e⟩
  · exact Or.inl ⟨_,(finite_regular c).mp (((finite_regular c).mpr hp).comp k),
      k.tendsto.eventually e⟩
  · exact Or.inr ⟨_,_,Loc.comp k r,Loc.comp k u,k.tendsto.eventually e⟩

variable [CharZero K] [IsAlgClosed K]

theorem backA_good (t : K) : ∃ d : Datum c, backA c d t ≠ 0 := by
  by_cases h : t = 0
  · exact ⟨readChart c 0,by simp [backA,h]⟩
  obtain ⟨x,hx⟩ := (Set.finite_singleton t⁻¹).exists_notMem
  obtain ⟨y,hy⟩ := ((Set.finite_singleton t⁻¹).insert x).exists_notMem
  obtain ⟨p,hp⟩ := affine_at c x
  obtain ⟨q,hq⟩ := affine_at c y
  have n : conjugate c p ≠ q := by
    intro eq
    have e : p.val.1 = q.val.1 := show (conjugate c p).val.1 = q.val.1 by rw [eq]
    exact hy (Or.inl (hq.symm.trans (e.symm.trans hp)))
  obtain ⟨d,r⟩ := presents_exists c p q n
  refine ⟨d,?_⟩
  rw [backA_eq c _ (mul_inv_cancel₀ h),r.1,u,base,base,eval_mul,eval_sub,eval_sub,
    eval_X,eval_C,eval_C,hp,hq]
  exact mul_ne_zero (pow_ne_zero 2 h)
    (mul_ne_zero (sub_ne_zero.mpr (Ne.symm hx)) (sub_ne_zero.mpr fun e => hy (.inr e.symm)))

theorem abel_regular {A : Coord K T} {x : T} {F : T → Points c}
    (h : RegularC c A x F) : RegularJ c A x (fun z => abel c (F z)) := by
  rcases h with ⟨p,u,e⟩ | ⟨t,s,r,u,e⟩
  · exact (regular_addr c u).change c (e.mono fun z g => by rw [g])
  obtain ⟨d,j⟩ := backA_good c (t x)
  have k := (back_in_chart c d r u e j).regular c
  apply (k.translate c (-datumClass c d)).change c
  exact Eventually.of_forall fun z => by rw [add_comm (datumClass c d),add_neg_cancel_right]

theorem pair_regular {A : Coord K T} {x : T} {F G : T → Points c}
    (h : RegularC c A x F) (g : RegularC c A x G) :
    RegularJ c A x (fun z => abel c (F z) + abel c (G z)) :=
  (abel_regular c h).add c (abel_regular c g)

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.abel_regular
#print axioms ThetaSquare.Quintic.pair_regular
