import LocalMap
import Mathlib.RingTheory.Spectrum.Prime.Basic
import Mathlib.Topology.Irreducible

noncomputable section
open Filter Topology
namespace ThetaSquare.Affine
variable {K T X : Type} [Field K] (A : Coord K T)

def vanish (S : Set T) : Ideal A where
  carrier := {p | ∀ t ∈ S, (p : T → K) t = 0}
  zero_mem' _ _ := rfl
  add_mem' := by
    intro a b h k t m
    change a.val t + b.val t = 0
    rw [h _ m,k _ m,add_zero]
  smul_mem' := by
    intro a b h t m
    change a.val t * b.val t = 0
    rw [h _ m,mul_zero]

theorem nonvanishing_open (p : A) :
    @IsOpen T (zariski A) {t | p.val t ≠ 0} := by
  let := zariski A
  rw [isOpen_iff_mem_nhds]
  intro t m
  rw [zariski_nhds]
  exact basic p.property m

theorem vanish_prime {S : Set T} (h : @IsIrreducible T (zariski A) S) :
    (vanish A S).IsPrime := by
  let := zariski A
  constructor
  · intro e
    obtain ⟨t,m⟩ := h.nonempty
    have g : (1 : A) ∈ vanish A S := by rw [e]; exact Submodule.mem_top
    exact one_ne_zero (g t m)
  · intro a b e
    by_contra! k
    have l (p : A) (hp : p ∉ vanish A S) : (S ∩ {t | p.val t ≠ 0}).Nonempty := by
      change ¬∀ t ∈ S, p.val t = 0 at hp
      push Not at hp
      exact hp
    obtain ⟨t,m,x,y⟩ := h.isPreirreducible _ _ (nonvanishing_open A a) (nonvanishing_open A b)
      (l a k.1) (l b k.2)
    exact mul_ne_zero x y (e t m)

theorem affine_separate {S : Set T} (h : @IsClosed T (zariski A) S)
    {t : T} (m : t ∉ S) : ∃ p : A, p ∈ vanish A S ∧ p.val t ≠ 0 := by
  let := zariski A
  have e := h.isOpen_compl.mem_nhds m
  rw [zariski_nhds] at e
  obtain ⟨p,hp,n,g⟩ := e
  exact ⟨⟨p,hp⟩,fun a k => by_contra fun ne => g a ne k,n⟩

end ThetaSquare.Affine
