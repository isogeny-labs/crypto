import Intersection

namespace ThetaIntersection
open ThetaWitness Lean.Grind
open ThetaCover.Diagram (mapZero mapNeg Three)
variable {d e : Fin 3} {K H : Triple → Plane → Prop} {s : DeckData d K} {t : DeckData e H}

theorem multiples {q : Q} (ok : entryOK q) (i j : Int) :
    along q i j % 3 = 0 ∧ across q i j % 3 = 0 := by
  obtain ⟨a,b,c,w⟩ := q
  simp only [entryOK,Bool.and_eq_true,beq_iff_eq] at ok
  have lin : ∀ u v : Int, u%3=0 → v%3=0 → (u*i+v*j)%3=0 := by
    intro u v hu hv
    rw [← Int.dvd_iff_emod_eq_zero] at hu hv ⊢
    exact Int.dvd_add (Int.dvd_mul_of_dvd_left hu) (Int.dvd_mul_of_dvd_left hv)
  simp only [along,across]
  constructor <;> apply lin <;> omega

namespace Alignment
variable (c : Alignment s t)

theorem killTwo {q : Q} (ok : entryOK q) (x : s.geom.D) (hx : x+x=0) :
    c.rot.value q x = 0 := by
  obtain ⟨a,b,k,w⟩ := q
  simp only [entryOK,Bool.and_eq_true,beq_iff_eq] at ok
  have hy : s.ar.pi x + s.ar.pi x = 0 := by rw [← s.ar.piAdd,hx,mapZero s.ar.piAdd]
  have even : ∀ n : Int, ∀ z : s.geom.D, n%2=0 → z+z=0 → n • z = 0 := by
    intro n z hn hz
    conv => lhs; rw [show n=n/2*2 by omega]
    rw [IntModule.mul_zsmul,show (2:Int) • z=0 by grind,IntModule.zsmul_zero]
  simp only [RotationData.value,c.rot.fixed x hx,c.rot.fixed _ hy]
  rw [AddCommMonoid.add_assoc _ (k • s.ar.pi x),← IntModule.add_zsmul,
    ← IntModule.add_zsmul,even _ x (by omega) hx,even _ _ (by omega) hy,AddCommMonoid.zero_add]

theorem killThree {q : Q} (ok : entryOK q) (r : Pair c.rot)
    (x : s.geom.D) (hx : Three x) : c.rot.value q x = 0 := by
  obtain ⟨⟨i,j⟩,rfl⟩ := s.ellAll x hx
  have red : ∀ u : Fin 3, residue u.val = u := by decide
  have triple : r.line (3*i.val) (3*j.val) = s.ar.ell (i,j) := by
    rw [r.three,red,red]
  rw [← triple,r.valueNine,
    show along q (3*i.val) (3*j.val) = 3*along q i.val j.val by unfold along; grind,
    show across q (3*i.val) (3*j.val) = 3*across q i.val j.val by unfold across; grind,
    r.kerThree]
  exact multiples ok _ _

theorem killSix {q : Q} (ok : entryOK q) (r : Pair c.rot)
    (x : s.geom.D) (hx : (6:Int) • x = 0) : c.rot.value q x = 0 := by
  have two := c.killTwo ok ((3:Int) • x) (by grind)
  have three := c.killThree ok r ((-2:Int) • x) (by unfold Three; grind)
  conv => lhs; rw [show x = (3:Int) • x + (-2:Int) • x by grind]
  rw [c.rot.valueAdd,two,three,AddCommMonoid.zero_add]

end Alignment

/-- Factor an additive point map through a surjective map when it
    kills the kernel. The statement concerns geometric points. -/
theorem factorPoints {X Y : Type} [IntModule X] [IntModule Y]
    (g : X → Y)
    (h : X → X) (hg : ∀ x y, g (x+y) = g x + g y)
    (hh : ∀ x y, h (x+y) = h x + h y)
    (onto : ∀ x, ∃ y, h y = x)
    (ker : ∀ x, h x = 0 → g x = 0) :
    ∃ v : X → Y, (∀ x y, v (x+y) = v x + v y) ∧ ∀ x, v (h x) = g x := by
  let lift := fun x => Classical.choose (onto x)
  have eq (x) : h (lift x) = x := Classical.choose_spec (onto x)
  have fact (x) : g (lift (h x)) = g x := by
    have he := ker (lift (h x) + -x) (by rw [hh,eq,mapNeg hh,AddCommGroup.add_neg_cancel])
    rw [hg,mapNeg hg] at he
    grind
  refine ⟨fun x => g (lift x),?_,fact⟩
  intro x y
  have e := fact (lift x + lift y)
  rw [hh,eq,eq,hg] at e
  exact e

theorem sixthRoot (third : ∀ x : s.geom.D, ∃ y, x = y+y+y)
    (v : s.geom.D) : ∃ w, (6:Int) • w = v := by
  obtain ⟨y,hy⟩ := third v
  obtain ⟨z,hz⟩ := s.geom.halvesD y
  exact ⟨z,by rw [hy,hz]; grind⟩

theorem Alignment.divide (c : Alignment s t) (a : Factors s)
    (third : ∀ x : s.geom.D, ∃ y, x = y+y+y)
    {q : Q} (ok : entryOK q) :
    ∃ f : s.geom.D → t.geom.D, (∀ x y, f (x+y) = f x + f y) ∧ c.Represents q f := by
  obtain ⟨r⟩ := c.existsPair a third
  apply factorPoints (fun x => c.ident (c.rot.value q x)) (fun x => (6:Int) • x)
  · intro x y; rw [c.rot.valueAdd,c.add]
  · exact IntModule.zsmul_add _
  · exact sixthRoot (s:=s) third
  · intro x hx
    rw [c.killSix ok r x hx,mapZero c.add]

#print axioms multiples
#print axioms Alignment.killTwo
#print axioms Alignment.killThree
#print axioms Alignment.killSix
#print axioms factorPoints
#print axioms sixthRoot
#print axioms Alignment.divide

end ThetaIntersection
