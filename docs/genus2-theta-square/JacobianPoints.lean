import Atlas

/-! The Zariski topology of the point group and the closed Abel image. -/
noncomputable section
open Filter Topology ThetaSquare.Affine
namespace ThetaSquare.Quintic
variable {K T : Type} [Field K] (c : Model K) [CharZero K] [IsAlgClosed K]

@[instance_reducible] def jacTopology := TopologicalSpace.mkOfNhds (jacNear c)
@[instance_reducible] def datumTopology := zariski (datumRing c)
attribute [local instance] jacTopology datumTopology

theorem jac_nhds (z : Pic c) : 𝓝 z = jacNear c z := by
  apply TopologicalSpace.nhds_mkOfNhds
  · intro y S h
    obtain ⟨b,t⟩ := choose_chart c y
    rw [jacNear_eq c t] at h
    change y ∈ S
    rw [← chart_read c t]
    exact center (p := fun d => chart c b d ∈ S) h
  · intro y S h
    obtain ⟨b,t⟩ := choose_chart c y
    rw [jacNear_eq c t,aroundChart] at h ⊢
    exact eventually_map.mpr ((localize (p := fun d => chart c b d ∈ S) h).mono
      fun d k => by rw [jacNear_chart]; exact k)

theorem jac_chart_nhds (b : Pic c) (d : Datum c) :
    𝓝 (chart c b d) = Filter.map (chart c b) (𝓝 d) := by
  rw [jac_nhds,jacNear_chart,zariski_nhds]

theorem chart_open (b : Pic c) : IsOpenEmbedding (chart c b) := by
  refine IsOpenEmbedding.of_continuous_injective_isOpenMap ?_ (chart_inj c b) ?_
  · exact continuous_iff_continuousAt.mpr fun d => le_of_eq (jac_chart_nhds c b d).symm
  · exact isOpenMap_iff_nhds_le.mpr fun d => le_of_eq (jac_chart_nhds c b d)

theorem outside_open (b : Pic c) : IsOpen {z | Outside c (z+b)} := by
  rw [← chart_image]
  exact (chart_open c b).isOpen_range

theorem theta_closed : IsClosed (thetaSet c) := by
  rw [← isOpen_compl_iff]
  change IsOpen {z | Outside c z}
  simpa only [add_zero] using outside_open c 0

theorem RegularJ.tendsto {A : Coord K T} {x : T} {F : T → Pic c} (h : RegularJ c A x F) :
    Tendsto F (around A x) (𝓝 (F x)) := by
  obtain ⟨b,hb⟩ := choose_chart c (F x)
  rw [jac_nhds,jacNear_eq c hb]
  exact regular_into_chart c h b hb

theorem continuous_jac {Y : Type} [TopologicalSpace Y] {f : Pic c → Y}
    (h : ∀ b, Continuous (f ∘ chart c b)) : Continuous f := by
  apply continuous_iff_continuousAt.mpr
  intro z
  obtain ⟨b,hb⟩ := choose_chart c z
  obtain ⟨d,rfl⟩ := Set.mem_range.mp (show z ∈ Set.range (chart c b) by
    rw [chart_image]; exact hb)
  rw [ContinuousAt,jac_chart_nhds]
  exact tendsto_map' ((h b).continuousAt)

theorem translation_continuous (a : Pic c) : Continuous (fun z : Pic c => z+a) := by
  apply continuous_jac
  intro b
  apply continuous_iff_continuousAt.mpr
  intro d
  rw [ContinuousAt,zariski_nhds]
  exact ((chart_regular c b d).translate c a).tendsto c

def moveBy (a : Pic c) : Pic c ≃ₜ Pic c where
  toFun z := z+a
  invFun z := z + -a
  left_inv _ := add_neg_cancel_right _ _
  right_inv _ := neg_add_cancel_right _ _
  continuous_toFun := translation_continuous c a
  continuous_invFun := translation_continuous c (-a)

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.chart_open
#print axioms ThetaSquare.Quintic.theta_closed
