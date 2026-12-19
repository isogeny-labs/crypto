import LocalEquation

/-! The filter of neighborhoods of a general point of an irreducible set.
These are ambient neighborhoods. -/
noncomputable section
open Filter Topology
namespace ThetaSquare.Affine
variable {T : Type} [TopologicalSpace T] {S : Set T}

def general (h : IsIrreducible S) : Filter T where
  sets := {s | ∃ x ∈ S, s ∈ 𝓝 x}
  univ_sets := ⟨_,h.nonempty.choose_spec,univ_mem⟩
  sets_of_superset := by
    rintro s t ⟨x,a,b⟩ u
    exact ⟨x,a,mem_of_superset b u⟩
  inter_sets := by
    rintro s t ⟨x,a,b⟩ ⟨y,c,d⟩
    obtain ⟨u,us,hu,xu⟩ := mem_nhds_iff.mp b
    obtain ⟨v,vt,hv,yv⟩ := mem_nhds_iff.mp d
    obtain ⟨z,zs,zu,zv⟩ := h.isPreirreducible u v hu hv ⟨x,a,xu⟩ ⟨y,c,yv⟩
    exact ⟨z,zs,inter_mem (mem_of_superset (hu.mem_nhds zu) us)
      (mem_of_superset (hv.mem_nhds zv) vt)⟩

theorem general_iff (h : IsIrreducible S) {P : T → Prop} :
    (∀ᶠ y in general h, P y) ↔ ∃ x ∈ S, ∀ᶠ y in 𝓝 x, P y := Iff.rfl

theorem general_point {h : IsIrreducible S} {P : T → Prop} (w : ∀ᶠ y in general h, P y) :
    ∃ x ∈ S, P x := by
  obtain ⟨x,xs,u⟩ := (general_iff h).mp w
  exact ⟨x,xs,u.self_of_nhds⟩

instance general_neBot (h : IsIrreducible S) : NeBot (general h) := by
  rw [neBot_iff]
  intro e
  have p : ∀ᶠ _ in general h, False := by rw [e]; exact eventually_bot
  exact (general_point p).choose_spec.2

theorem general_le (h : IsIrreducible S) {x : T} (hx : x ∈ S) : general h ≤ 𝓝 x :=
  fun _ a => ⟨x,hx,a⟩

end ThetaSquare.Affine
open ThetaSquare.Affine
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K) [CharZero K] [IsAlgClosed K]
attribute [local instance] jacTopology datumTopology

def generalJ : Filter (Pic c) :=
  general (jac_irreducible c).isIrreducible_univ

instance generalJ_neBot : NeBot (generalJ c) := general_neBot _

theorem generalJ_iff {P : Pic c → Prop} :
    (∀ᶠ y in generalJ c, P y) ↔ ∃ x, ∀ᶠ y in 𝓝 x, P y := by
  simp only [generalJ,general_iff,Set.mem_univ,true_and]

theorem gen_le (z : Pic c) : generalJ c ≤ 𝓝 z :=
  general_le _ (Set.mem_univ z)

theorem generalJ_map {t : Pic c → Pic c} (h : Continuous t) (e : Function.Surjective t) :
    Tendsto t (generalJ c) (generalJ c) := by
  apply tendsto_def.mpr
  rintro S ⟨x,_,a⟩
  obtain ⟨z,rfl⟩ := e x
  exact ⟨z,Set.mem_univ z,h.continuousAt.preimage_mem_nhds a⟩

theorem generalJ_translate (x : Pic c) : Tendsto (fun y => y+x) (generalJ c) (generalJ c) :=
  generalJ_map c (translation_continuous c x) (moveBy c x).surjective

theorem gen_out (x : Pic c) : ∀ᶠ z in generalJ c, Outside c (z+x) := by
  obtain ⟨b,w⟩ := choose_chart c x
  rw [add_comm] at w
  exact ((theta_closed c).isOpen_compl.preimage (translation_continuous c x)).eventually_mem w
    |>.filter_mono (gen_le c b)

theorem JLoc.agree {x : Pic c} {f g : Pic c → K} (hf : JLoc c x f) (hg : JLoc c x g)
    (e : ∀ᶠ y in generalJ c, f y = g y) : f x = g x := by
  by_contra n
  obtain ⟨z,h,r⟩ := (e.and (((hf.sub c hg).ne c (sub_ne_zero.mpr n)).filter_mono
    (gen_le c x))).exists
  exact r (sub_eq_zero.mpr h)

end ThetaSquare.Quintic
