import ScalarReduce

/-! Clear denominators only where they are known to be nonzero. -/
namespace ThetaSections.Descent
open Lean.Grind ThetaWitness.OrdinaryModel.Cubic
noncomputable section
variable {k X I : Type} [Field k] {C : Atlas.Patch k X I}
  {n m : Nat} {a b d : X → k} {f g : X → k → k}
variable {q : X → X} {G : X → Prop} {u F L R : X → k}
variable {s : Stage C q G u n}

def QuotientAt (s : Stage C q G u n) (F : X → k) : Prop :=
  ∃ A B, Reduced s A ∧ Reduced s B ∧
    ∀ z, G (q z) → B z ≠ 0 ∧ F z * B z = A z

theorem Reduced.quot (p : Reduced s F) : QuotientAt s F :=
  ⟨F,_,p,literal s 1,fun _ _ => ⟨Ne.symm Field.zero_ne_one,Semiring.mul_one _⟩⟩

theorem QuotientAt.agree (p : QuotientAt s F) (e : ∀ z, G (q z) → F z = L z) :
    QuotientAt s L := by
  obtain ⟨A,B,a,b,h⟩ := p
  exact ⟨A,B,a,b,fun z t => ⟨(h z t).1,by rw [← e z t]; exact (h z t).2⟩⟩

theorem QuotientAt.mul (p : QuotientAt s F) (r : QuotientAt s L) :
    QuotientAt s (fun z => F z*L z) := by
  obtain ⟨A,B,a,b,h⟩ := p
  obtain ⟨D,E,d,e,t⟩ := r
  refine ⟨_,_,a.mul d,b.mul e,fun z m => ?_⟩
  obtain ⟨i,j⟩ := h z m
  obtain ⟨l,w⟩ := t z m
  exact ⟨Atlas.nonzeroMul.mpr ⟨i,l⟩,by grind⟩

theorem QuotientAt.add (p : QuotientAt s F) (r : QuotientAt s L) :
    QuotientAt s (fun z => F z+L z) := by
  obtain ⟨A,B,a,b,h⟩ := p
  obtain ⟨D,E,d,e,t⟩ := r
  refine ⟨_,_,(a.mul e).add (d.mul b),b.mul e,fun z m => ?_⟩
  obtain ⟨i,j⟩ := h z m
  obtain ⟨l,w⟩ := t z m
  exact ⟨Atlas.nonzeroMul.mpr ⟨i,l⟩,by grind⟩

theorem fromVars (p : ∀ i, QuotientAt s (C.coord i)) (e : Atlas.Poly C F) :
    QuotientAt s F := by
  induction e with
  | const t => exact (literal s t).quot
  | var i => exact p i
  | add _ _ h l => exact h.add l
  | mul _ _ h l => exact h.mul l
  | pow _ n h =>
    induction n with
    | zero => simp only [Semiring.pow_zero]; exact (literal s 1).quot
    | succ n ih => simp only [Semiring.pow_succ]; exact ih.mul h
  | agree _ l h => exact h.agree fun z d => l z (s.source z d)

/-- Transfer a common proportionality across each good fiber, retaining
    a nonzero denominator at the marked point. -/
def Transfer (C : Atlas.Patch k X I) (q : X → X) (G : X → Prop) : Prop :=
  ∀ z, G (q z) → ∀ A B, Atlas.Poly C A → Atlas.Poly C B → B z ≠ 0 →
    ∃ a b, Atlas.Poly C a ∧ Atlas.Poly C b ∧ b (q z) ≠ 0 ∧
      ∀ y, G y → ∀ t : k, (∀ w, q w = y → A w = t*B w) → a y = t*b y

theorem transfer (p : ∀ i, QuotientAt s (C.coord i)) : Transfer C q G := by
  intro z hz A B a b nz
  obtain ⟨N,D,i,j,e⟩ := fromVars p a
  obtain ⟨M,E,l,r,h⟩ := fromVars p b
  obtain ⟨_,f,m,fEq⟩ := i.mul r
  obtain ⟨_,g,w,gEq⟩ := l.mul j
  refine ⟨_,_,m.specialize (u z),w.specialize (u z),?_,?_⟩
  · rw [← gEq z hz]
    change M z * D z ≠ 0
    rw [← (h z hz).2]
    exact Atlas.nonzeroMul.mpr ⟨Atlas.nonzeroMul.mpr ⟨nz,(h z hz).1⟩,(e z hz).1⟩
  intro y hy t eq
  obtain ⟨v,over,inj⟩ := s.points y hy
  have top := (m.atPoint y).sub ((w.atPoint y).scale t)
  have zero : ∀ a, f y a - t*g y a = 0 := by
    apply vanishes top _ inj
    intro k
    have d : G (q (v k)) := by rw [over]; exact hy
    have fin := fEq (v k) d
    have gin := gEq (v k) d
    rw [over] at fin gin
    have c := eq _ (over k)
    have d₁ := (h _ d).2
    have d₂ := (e _ d).2
    simp only [Function.comp_apply]
    grind
  have := zero (u z)
  grind

theorem Transfer.comp {r : X → X} (p : Transfer C q G) (s : Transfer C r G)
    (stable : ∀ x, G (r x) → G x) : Transfer C (r ∘ q) G := by
  intro z hz A B a b ne
  obtain ⟨f,g,u,v,t,m⟩ := p z (stable _ hz) A B a b ne
  obtain ⟨F,L,e,h,d,w⟩ := s (q z) hz f g u v t
  refine ⟨F,L,e,h,d,fun y hy k eq => w y hy k ?_⟩
  intro x hx
  exact m x (stable x (hx.symm ▸ hy)) k fun i hi =>
    eq i (show r (q i) = y by rw [hi,hx])

#print axioms Reduced.quot
#print axioms QuotientAt.agree
#print axioms QuotientAt.mul
#print axioms QuotientAt.add
#print axioms fromVars
#print axioms transfer
#print axioms Transfer.comp
end
end ThetaSections.Descent
