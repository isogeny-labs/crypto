import DegreeZero

noncomputable section
open AlgebraicGeometry TopologicalSpace CategoryTheory Opposite HomogeneousLocalization
namespace ThetaSquare.Projective
variable {σ : Type*} {A B C : Type} [CommRing A] [CommRing B] [CommRing C]
  [SetLike σ A] [AddSubgroupClass σ A] (G : ℕ → σ) [GradedRing G]
  {f g : A} {d e : ℕ}

def toProj (u : A →+* B) (a : f ∈ G d) (m : 0 < d) (h : IsUnit (u f)) :
    Spec (CommRingCat.of B) ⟶ Proj G :=
  Spec.map (CommRingCat.ofHom (degreeZero G u h)) ≫ Proj.awayι G f a m

theorem changeRing (u : A →+* B) (v : B →+* C) (a : f ∈ G d)
    (m : 0 < d) (h : IsUnit (u f)) :
    Spec.map (CommRingCat.ofHom v) ≫ toProj G u a m h =
      toProj G (v.comp u) a m (h.map v) := by
  unfold toProj
  rw [← Category.assoc,← Spec.map_comp,← CommRingCat.ofHom_comp,functorial G u h a v]

theorem shrink (u : A →+* B) (a : f ∈ G d) (b : g ∈ G e) (m : 0 < d)
    (h : IsUnit (u f)) (k : IsUnit (u g)) {z : A} (w : z = f*g) :
    toProj G u a m h = toProj G u (w ▸ SetLike.mul_mem_graded a b)
      (m.trans_le (Nat.le_add_right d e))
      (show IsUnit (u z) by rw [w,map_mul]; exact h.mul k) := by
  unfold toProj
  rw [← compare_away G u h k a b w,CommRingCat.ofHom_comp,Spec.map_comp,
    Category.assoc,Proj.SpecMap_awayMap_awayι]

/-- A common rescaling on homogeneous pieces does not change the morphism. -/
theorem scaled (u v : A →+* B) (a : f ∈ G d) (m : 0 < d)
    (h : IsUnit (u f)) (k : IsUnit (v f)) (r : B)
    (eq : ∀ n p, p ∈ G n → u p = v p * r^n) :
    toProj G u a m h = toProj G v a m k := by
  have t : degreeZero G u h = degreeZero G v k := by
    apply RingHom.ext
    intro z
    obtain ⟨n,p,hp,rfl⟩ := Away.mk_surjective G a z
    apply (h.pow n).mul_left_inj.mp
    rw [fraction,eq _ _ hp,eq _ _ a,mul_pow,← mul_assoc,fraction,← pow_mul]
    simp [mul_comm]
  unfold toProj
  rw [t]

theorem overlap (u v : A →+* B) (a : f ∈ G d) (b : g ∈ G e)
    (m : 0 < d) (n : 0 < e) (h : IsUnit (u f)) (k : IsUnit (v g))
    (j : IsUnit (v f)) (r : B)
    (eq : ∀ l p, p ∈ G l → u p = v p * r^l) :
    toProj G u a m h = toProj G v b n k := by
  rw [scaled G u v a m h j r eq,shrink G v a b m j k rfl,
    shrink G v b a n k j (mul_comm f g)]
  unfold toProj
  congr 1

end ThetaSquare.Projective
