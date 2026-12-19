import SectionBasis

/-! Linear maps on opens and determination by a basis. -/
noncomputable section
open AlgebraicGeometry CategoryTheory TopologicalSpace Opposite
namespace ThetaSquare
namespace Sections
variable {X Y : Scheme.{0}} {M N P Q : X.Modules} {U V W : X.Opens}

structure On (M N : X.Modules) (U : X.Opens) where
  app : ∀ V, V ≤ U → Sec M V →ₗ[Ring V] Sec N V
  natural : ∀ {V W} (i : V ≤ U) (j : W ≤ V) (s : Sec M V),
    res N j (app V i s) = app W (j.trans i) (res M j s)

def On.comp (g : On N P U) (f : On M N U) : On M P U where
  app V i := (g.app V i).comp (f.app V i)
  natural i j s := by
    simp only [LinearMap.comp_apply,g.natural,f.natural]

def On.ofHom (f : M ⟶ N) (U : X.Opens) : On M N U where
  app V _ := evalHom f V
  natural _ j s := res_map j f s

def On.ofIso (e : LocalIso M N U) : On M N U where
  app V i := (e.app V i).toLinearMap
  natural i j s := (e.natural j i s).symm

theorem On.by_basis (f g : On M N U) {s : Sec M U} (b : Basis M U s)
    (e : f.app U le_rfl s = g.app U le_rfl s) (V : X.Opens) (i : V ≤ U) (t : Sec M V) :
    f.app V i t = g.app V i t := by
  obtain ⟨r,rfl⟩ := (b V i).surjective t
  rw [map_smul,map_smul]
  exact congrArg (r • ·) (((f.natural le_rfl i s).symm.trans (congrArg (res N i) e)).trans
    (g.natural le_rfl i s))

variable {s : Sec M U}

def Basis.iso (b : Basis M U s) : LocalIso (trivial X) M U where
  app V i := LinearEquiv.ofBijective
    (show Sec (trivial X) V →ₗ[Ring V] Sec M V from {
      toFun := fun r : Ring V => r • res M i s
      map_add' := fun _ _ => add_smul _ _ _
      map_smul' := fun _ _ => mul_smul _ _ _ }) (b V i)
  natural {V W} i j r := by
    change (remap i r) • res M (i.trans j) s = res M i ((show Ring V from r) • res M j s)
    rw [res_smul,res_res]

def times (t : Sec N U) : On (trivial X) N U where
  app V i := {
    toFun := fun r : Ring V => r • res N i t
    map_add' := fun _ _ => add_smul _ _ _
    map_smul' := fun _ _ => mul_smul _ _ _ }
  natural {V W} i j r := by
    change res N j ((show Ring V from r) • res N i t) = (remap j r) • res N (j.trans i) t
    rw [res_smul,res_res]

def Basis.send (b : Basis M U s) (t : Sec N U) : On M N U :=
  (times t).comp (On.ofIso b.iso.symm)

theorem Basis.send_applied (b : Basis M U s) (t : Sec N U) :
    (b.send t).app U le_rfl s = t := by
  have e : b.iso.app U le_rfl (1 : Ring U) = s := by
    change (1 : Ring U) • res M le_rfl s = s
    rw [res_id,one_smul]
  change (show Ring U from (b.iso.app U le_rfl).symm s) • res N le_rfl t = t
  have d : (show Ring U from (b.iso.app U le_rfl).symm s) = 1 := (b.iso.app U le_rfl).symm_apply_eq.mpr e.symm
  rw [d,res_id,one_smul]

end Sections
end ThetaSquare
