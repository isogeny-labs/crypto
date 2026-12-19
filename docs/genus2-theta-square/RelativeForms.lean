import GlueOn
import DerivationAlong

/-! Relative differentials over the specified field of scalars.
The universal property quantifies over all sheaves of modules. -/
noncomputable section
open AlgebraicGeometry CategoryTheory TopologicalSpace Opposite
namespace ThetaSquare
namespace Sections
variable {X Y : Scheme.{0}} {M N P Q : X.Modules} {U V W : X.Opens}
variable {K : Type} [Field K] {k : K →+* Ring (⊤ : X.Opens)}

structure RelativeD (k : K →+* Ring (⊤ : X.Opens)) (M : X.Modules) where
  app : ∀ U : X.Opens, Ring U → Sec M U
  constant : ∀ U a, app U (remap le_top (k a)) = 0
  add : ∀ U x y, app U (x+y) = app U x + app U y
  mul : ∀ U x y, app U (x*y) = x • app U y + y • app U x
  natural : ∀ {U V} (i : V ≤ U) r, res M i (app U r) = app V (remap i r)

namespace RelativeD
variable (d : RelativeD k M) (e : RelativeD k N)

def Universal : Prop :=
  ∀ (P : X.Modules) (D : RelativeD k P),
    ∃! f : M ⟶ P, ∀ U r, evalHom f U (d.app U r) = D.app U r

def Factors (f : On M N U) : Prop :=
  ∀ V (i : V ≤ U) r, f.app V i (d.app V r) = e.app V r

def LocalUniversal (U : X.Opens) : Prop :=
  ∀ (P : X.Modules) (D : RelativeD k P), (∃ f : On M P U, d.Factors D f) ∧
    ∀ V, V ≤ U → ∀ f g : On M P V, d.Factors D f → d.Factors D g →
      ∀ s : Sec M V, f.app V le_rfl s = g.app V le_rfl s

def limitTo (f : On M N U) (i : V ≤ U) : On M N V where
  app W j := f.app W (j.trans i)
  natural _ j s := f.natural _ j s

theorem factors_limit {d : RelativeD k M} {e : RelativeD k N} {f : On M N U}
    (h : d.Factors e f) (i : V ≤ U) : d.Factors e (limitTo f i) :=
  fun _ _ r => h _ _ r

theorem universal_of_local (h : ∀ p : X, ∃ U : X.Opens, p ∈ U ∧ d.LocalUniversal U) :
    d.Universal := by
  choose B b a using h
  intro P D
  choose f hf using fun p => (a p P D).1
  let C : On.Cover M P := {
    chart := B
    mem := b
    part := f
    agree := fun p q _ i j =>
      (a p P D).2 _ i _ _ (factors_limit (hf p) i) (factors_limit (hf q) j) }
  refine ⟨C.toHom,?_,?_⟩
  · intro V r
    apply C.test
    intro p W i j
    rw [res_map,d.natural,D.natural,C.eval _ p j]
    exact hf p _ j _
  · intro g hg
    apply map_ext
    intro V s
    apply C.test
    intro p W i j
    rw [res_map,res_map,C.eval _ p j]
    exact (a p P D).2 W j (On.ofHom g W) (limitTo (f p) j) (fun _ _ => hg _)
      (factors_limit (hf p) j) _

variable {R : Type} [CommRing R] (l : K →+* R) (φ : R →+* Ring U)
    (a : ∀ t, φ (l t) = remap le_top (k t))

include a in
theorem along : Along l φ (d.app U ∘ φ) where
  constant t := by rw [Function.comp_apply,a,d.constant]
  add x y := by simp only [Function.comp_apply,map_add,d.add]
  mul x y := by simp only [Function.comp_apply,map_mul,d.mul]

include a in
theorem along_map (g : On M N U) : Along l φ (g.app U le_rfl ∘ d.app U ∘ φ) where
  constant t := by simp only [Function.comp_apply,a,d.constant,map_zero]
  add x y := by simp only [Function.comp_apply,map_add,d.add]
  mul x y := by simp only [Function.comp_apply,map_mul,d.mul,map_add,map_smul]

end RelativeD
end Sections
end ThetaSquare
#print axioms ThetaSquare.Sections.RelativeD.universal_of_local
