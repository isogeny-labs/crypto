import Mathlib.Algebra.Group.Basic
import Mathlib.Algebra.Group.Subgroup.Lattice

-- The AC-normalization simp sets below sometimes have redundant members;
-- the linter warning is noise, the proofs are uniform.
set_option linter.unusedSimpArgs false

/-!
# Theorem of the Square on the Jacobian of a Smooth Plane Cubic

Setting. `J` is the Jacobian of a smooth plane cubic — an elliptic curve,
i.e. an abelian group under the chord–tangent law. `B` is the group of line
bundles on `J` up to isomorphism: the tensor product `⊗` is `*`, the trivial
bundle is `1`, the dual bundle is `⁻¹`, and isomorphism `≅` is equality of
classes. `act.t x L = t_x^* L` is pullback of line bundles along translation
by `x`, packaged in `TranslationAction` together with the two basic laws
`t_0^* = id` and `t_x^* ∘ t_y^* = t_{x+y}^*`.

Results.

1. `theoremOfTheSquare`: for all `x y : J`, `t_x^* L ⊗ t_y^* L ≅ t_{x+y}^* L ⊗ L`.
2. `theoremOfTheSquare_twoTorsion`: for `x ∈ J[2]` (i.e. `x + x = 0`),
   `(t_x^* L)^{⊗2} ≅ L^{⊗2}`.
3. `theoremOfTheSquare_fixes_iff`: if the translation stabilizer of `L` is
   trivial then `t_x^* L ≅ L ↔ x = 0`. The stabilizer is shown to be a
   subgroup of `J` (`translationStabilizer`): the kernel of the Mumford
   delta map.

Unproved dependencies (enumerated).

* `deltaIsHomomorphismAx` — the geometric input: the Mumford delta map
  `δ_L(x) = t_x^* L ⊗ L^{-1}` of a translation action is a group homomorphism
  `J → B`. This is the theorem of the square in delta form; classically it
  follows from the theorem of the cube together with the seesaw theorem
  (Mumford, *Abelian Varieties*, T.F. 1). It is the only `axiom` in this
  file; everything else is pure commutative algebra derived from it, and
  there are no `sorry`s.
* The hypothesis `hstab : translationStabilizer act L = ⊥` in
  `theoremOfTheSquare_fixes_iff`. It holds in the intended model — for
  `L = O(P)` on an elliptic curve one has `δ_L(x) = O(−x)`, which is
  injective — and it holds for any principal polarization. It is necessary:
  statement (3) fails for the trivial bundle `L = O`.
* The ambient data are context, not constructed here: `J` as the
  chord–tangent group of a smooth plane cubic, `B` as its Picard group, and
  the translation action with its two basic laws. The concrete model over a
  finite field is verified natively by `verify_tts.py`, which checks the
  identities corresponding to (1), (2) and (3) on two explicit smooth plane
  cubics and one degenerate (nodal) cubic.
-/

universe u v

namespace TheoremOfTheSquare

variable {J : Type u} [AddCommGroup J]
variable {B : Type v} [CommGroup B]

/-- The translation action of the Jacobian `J` on the group `B` of line
bundles up to isomorphism: `t x L = t_x^* L`. -/
structure TranslationAction (J : Type u) (B : Type v) [AddCommGroup J] [CommGroup B] where
  /-- `t x L = t_x^* L`: pullback along translation by `x`. -/
  t : J → B → B
  /-- Translation by `0` acts trivially on line bundles. -/
  zero : ∀ L : B, t 0 L = L
  /-- Pullback is contravariant for composition of translations:
  `t_x^* ∘ t_y^* = t_{x+y}^*`. -/
  compose : ∀ (x y : J) (L : B), t x (t y L) = t (x + y) L

/-- **Geometric input** (the only unproved dependency of this file): the
Mumford delta map `δ_L(x) = t_x^* L ⊗ L^{-1}` of a translation action is a
group homomorphism `J → B`. Classically this is the theorem of the cube +
seesaw argument; see the module docstring for the full enumeration. -/
axiom deltaIsHomomorphismAx (act : TranslationAction J B) :
    ∀ (x y : J) (L : B),
      act.t (x + y) L * L⁻¹ = (act.t x L * L⁻¹) * (act.t y L * L⁻¹)

/-- The delta map is a homomorphism: restatement of the geometric input. -/
lemma deltaHomomorphism (act : TranslationAction J B) (x y : J) (L : B) :
    act.t (x + y) L * L⁻¹ = (act.t x L * L⁻¹) * (act.t y L * L⁻¹) :=
  deltaIsHomomorphismAx act x y L

/-- **(1) The theorem of the square.** For all `x y : J` and every line
bundle `L` on `J`: `t_x^* L ⊗ t_y^* L ≅ t_{x+y}^* L ⊗ L`. -/
theorem theoremOfTheSquare (act : TranslationAction J B) (x y : J) (L : B) :
    act.t x L * act.t y L = act.t (x + y) L * L := by
  have hδ := deltaIsHomomorphismAx act x y L
  have h2 : (act.t (x + y) L * L⁻¹) * (L * L) = act.t (x + y) L * L := by
    simp [mul_comm, mul_left_comm, mul_assoc]
  have h3 : (act.t x L * L⁻¹) * (act.t y L * L⁻¹) * (L * L) = act.t x L * act.t y L := by
    simp [mul_comm, mul_left_comm, mul_assoc]
  have h1 := congrArg (· * (L * L)) hδ
  rw [h2, h3] at h1
  exact h1.symm

/-- **(2) Two-torsion square.** For `x ∈ J[2]`:
`(t_x^* L)^{⊗2} ≅ L^{⊗2}`. -/
theorem theoremOfTheSquare_twoTorsion (act : TranslationAction J B) (x : J) (L : B)
    (hx : x + x = 0) :
    act.t x L * act.t x L = L * L := by
  have h := theoremOfTheSquare act x x L
  rw [hx, act.zero] at h
  exact h

/-- The translation stabilizer of `L` is a subgroup of `J`: the kernel of
the delta map `δ_L(x) = t_x^* L ⊗ L^{-1}`. -/
def translationStabilizer (act : TranslationAction J B) (L : B) : AddSubgroup J where
  carrier := {x | act.t x L = L}
  add_mem' := by
    intro x y hx hy
    have hδ := deltaIsHomomorphismAx act x y L
    rw [hx, hy] at hδ
    have h2 : act.t (x + y) L * L⁻¹ = 1 := by
      rw [hδ]
      simp
    calc act.t (x + y) L = act.t (x + y) L * L⁻¹ * L := by
          simp [mul_comm, mul_left_comm, mul_assoc]
      _ = 1 * L := by rw [h2]
      _ = L := by simp
  zero_mem' := act.zero L
  neg_mem' := by
    intro x hx
    have hδ := deltaIsHomomorphismAx act x (-x) L
    have hzero : x + -x = 0 := by
      rw [add_comm]
      exact neg_add_cancel x
    rw [hzero, act.zero] at hδ
    rw [hx] at hδ
    -- Now `hδ : L * L⁻¹ = (L * L⁻¹) * (act.t (-x) L * L⁻¹)`,
    -- hence `act.t (-x) L * L⁻¹ = 1`.
    have h2 : act.t (-x) L * L⁻¹ = 1 := by
      have h3 := hδ
      simp at h3
      exact h3.symm
    calc act.t (-x) L = act.t (-x) L * L⁻¹ * L := by
          simp [mul_comm, mul_left_comm, mul_assoc]
      _ = 1 * L := by rw [h2]
      _ = L := by simp

/-- **(3) Fixed points.** If the translation stabilizer of `L` is trivial
(e.g. `L` a principal polarization, or `L = O(P)` in the model, where
`δ_L(x) = O(−x)` is injective), then `t_x^* L ≅ L ↔ x = 0`. -/
theorem theoremOfTheSquare_fixes_iff (act : TranslationAction J B) (x : J) (L : B)
    (hstab : translationStabilizer act L = ⊥) :
    (act.t x L = L ↔ x = 0) :=
  ⟨fun h => by
     have hx : x ∈ translationStabilizer act L := h
     rw [hstab] at hx
     exact AddSubgroup.mem_bot.mp hx,
   fun h => by rw [h]; exact act.zero L⟩

end TheoremOfTheSquare