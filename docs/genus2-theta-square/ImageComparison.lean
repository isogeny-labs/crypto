import ImageFrame

/-! The maps defined by local generators agree on overlaps because they
take the same values in the function field. -/
noncomputable section
open AlgebraicGeometry TopologicalSpace CategoryTheory Opposite ThetaSquare.Functions
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K)
attribute [local instance] placeTopology
open ThetaSquare.Sections
variable {A : (scheme c).Modules} (j : A ⟶ trivial (scheme c)) (x : Patch c)

def ImageFrame.change {c : Model K} {A : (scheme c).Modules}
    {j : A ⟶ trivial (scheme c)} {x : Patch c} {U : (scheme c).Opens}
    (D : ImageFrame c j x U) :
    ModuleData.LocalChange (ModuleData.ofPresheaf A.val) (data c x) U where
  app V i := (D.asIso.app V i).toEquiv
  add V i := map_add (D.asIso.app V i)
  smul V i := map_smul (D.asIso.app V i)
  natural i h s := D.asIso.natural i h s

def imageChanges (U : (scheme c) → (scheme c).Opens) (u : ∀ p, p ∈ U p)
    (d : ∀ p, ImageFrame c j x (U p)) :
    ModuleData.ChartChanges (ModuleData.ofPresheaf A.val) (data c x) where
  chart := U
  center := u
  localMap := fun p => (d p).change
  agree p q V i k s := by
    apply Subtype.ext
    funext t
    exact ((d p).matches_value V i s t).trans ((d q).matches_value V k s t).symm

variable [CharZero K] [IsAlgClosed K]
attribute [local instance] schemeSmooth

def Generates (p : Place c) : Prop :=
  ∃ (U : (scheme c).Opens) (h : p ∈ U) (s : Sections.Sec A U),
    Sections.Basis A U s ∧
    ∃ u : (FF c)ˣ, (toRegular c j U s).val ⟨p,h⟩ = u.val ∧ p ∈ region c x u

omit [CharZero K] [IsAlgClosed K] in
theorem generated_chart (p : Place c) (h : Generates c j x p) :
    ∃ V : (scheme c).Opens, p ∈ V ∧ Nonempty (ImageFrame c j x V) := by
  obtain ⟨U,m,s,b,u,e,h⟩ := h
  let V : (scheme c).Opens := U ⊓ region c x u
  have i : V ≤ U := inf_le_left
  refine ⟨V,⟨m,h⟩,⟨⟨_,b.restrict i,u,?_,fun _ v => v.2⟩⟩⟩
  intro q
  have r := (res_map i j s).symm
  exact (congrArg (fun z : ringOn (stalkRing c) V => z.val q) r).trans
    (((toRegular c j U s).property.1 ⟨_,i q.property⟩ ⟨_,m⟩).trans e)

theorem image_iso (h : ∀ p : Points c, Generates c j x (placeOf c p)) :
    Nonempty (A ≅ lineModule c x) := by
  choose V v d using fun p => generated_chart c j x _ (h p)
  have a : iSup V = ⊤ := by
    apply Geometric.cover_points (baseMap c)
    intro p
    obtain ⟨q,rfl⟩ := curve_surj c p
    rw [curve_place]
    exact Opens.mem_iSup.mpr ⟨q,v q⟩
  have k : ∀ p : scheme c, ∃ q, p ∈ V q :=
    fun p => Opens.mem_iSup.mp (show p ∈ iSup V by rw [a]; exact True.intro)
  choose t ht using k
  exact ⟨ModuleData.ChartChanges.moduleIso A (lineModule c x)
    (imageChanges c j x (fun p => V (t p)) ht (fun p => (d (t p)).some))⟩

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.image_iso
