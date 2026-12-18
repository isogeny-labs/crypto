import Init

/-! Pullback and pushforward on geometric points of the cyclic triple cover.
    Z denotes the group of the full Jacobian. The two quotient Jacobians
    are A and D, with i and j their pullbacks and u and v their norms. -/
namespace ThetaCover
open Lean.Grind

structure Diagram where
  A : Type
  D : Type
  Z : Type
  [ordGroup : IntModule A]
  [ellGroup : IntModule D]
  [jacGroup : IntModule Z]
  i : A → Z
  j : D → Z
  u : Z → A
  v : Z → D
  deck : Z → Z
  refl : Z → Z
  iAdd : ∀ x y, i (x+y) = i x + i y
  jAdd : ∀ x y, j (x+y) = j x + j y
  uAdd : ∀ x y, u (x+y) = u x + u y
  vAdd : ∀ x y, v (x+y) = v x + v y
  deckAdd : ∀ x y, deck (x+y) = deck x + deck y
  cycle : ∀ x, deck (deck (deck x)) = x
  dihedral : ∀ x, refl (deck x) = deck (deck (refl x))
  fixedI : ∀ a, deck (i a) = i a
  fixedU : ∀ z, u (deck z) = u z
  negI : ∀ a, refl (i a) = -i a
  negU : ∀ z, u (refl z) = -u z
  fixedJ : ∀ b, refl (j b) = j b
  fixedV : ∀ z, v (refl z) = v z
  triple : ∀ a, u (i a) = a+a+a
  traceDeck : ∀ z, i (u z) = z+deck z+deck (deck z)
  double : ∀ b, v (j b) = b+b
  halvesA : ∀ a : A, ∃ a', a = a'+a'
  halvesD : ∀ b : D, ∃ b', b = b'+b'

attribute [instance] Diagram.ordGroup Diagram.ellGroup Diagram.jacGroup

namespace Diagram
variable (h : Diagram)

theorem mapZero {X Y : Type} [IntModule X] [IntModule Y]
    {f : X → Y} (add : ∀ x y, f (x+y) = f x + f y) : f 0 = 0 := by
  have e := add 0 0
  rw [AddCommMonoid.add_zero] at e
  grind

theorem mapNeg {X Y : Type} [IntModule X] [IntModule Y]
    {f : X → Y} (add : ∀ x y, f (x+y) = f x + f y) (x : X) : f (-x) = -f x := by
  have e := add x (-x)
  rw [AddCommGroup.add_neg_cancel,mapZero add] at e
  grind

theorem crossU (b : h.D) : h.u (h.j b) = 0 := by
  obtain ⟨x,rfl⟩ := h.halvesD b
  have e := h.negU (h.j x)
  rw [h.fixedJ] at e
  rw [h.jAdd,h.uAdd]
  grind

theorem crossV (a : h.A) : h.v (h.i a) = 0 := by
  obtain ⟨x,rfl⟩ := h.halvesA a
  have e := h.fixedV (h.i x)
  rw [h.negI,mapNeg h.vAdd] at e
  rw [h.iAdd,h.vAdd]
  grind

theorem sumZero (b : h.D) : h.j b + h.deck (h.j b) + h.deck (h.deck (h.j b)) = 0 := by
  rw [← h.traceDeck,h.crossU,mapZero h.iAdd]

theorem offDiagonal (b : h.D) :
    h.v (h.deck (h.j b)) = -b ∧ h.v (h.deck (h.deck (h.j b))) = -b := by
  obtain ⟨x,rfl⟩ := h.halvesD b
  have e := h.fixedV (h.deck (h.j x))
  rw [h.dihedral,h.fixedJ] at e
  have a := congrArg h.v (h.sumZero x)
  rw [h.vAdd,h.vAdd,h.double,mapZero h.vAdd] at a
  rw [h.jAdd,h.deckAdd,h.deckAdd,h.vAdd,h.vAdd]
  grind

abbrev Product (h : Diagram) := h.A × h.D × h.D

def theta (x : h.Product) : h.Z :=
  h.i x.1 + h.deck (h.j x.2.1) + h.deck (h.deck (h.j x.2.2))

def adjoint (z : h.Z) : h.Product :=
  (h.u z,h.v (h.deck (h.deck z)),h.v (h.deck z))

def Gram (h : Diagram) : Prop :=
  ∀ (a : h.A) (b c : h.D), h.adjoint (h.theta (a,b,c)) = (a+a+a,b+b-c,c+c-b)

/-- The product polarization is [3] on A and the integral matrix with
    diagonal 2 and off-diagonal -1 on D². -/
theorem polarization : h.Gram := by
  intro a b c
  simp only [theta,adjoint,h.uAdd,h.fixedU,h.triple,h.crossU,h.deckAdd,h.fixedI,
    h.cycle,h.vAdd,h.crossV,h.double,(h.offDiagonal b).2,(h.offDiagonal c).1]
  exact Prod.ext (by grind) (Prod.ext (by grind) (by grind))

/-- Coefficients of the product form before substituting the covering degrees. -/
def GramAt (h : Diagram) (n x y : Int) : Prop :=
  ∀ (a : h.A) (b c : h.D), h.adjoint (h.theta (a,b,c)) =
    (n • a,x • b + y • c,y • b + x • c)

theorem coefficients : h.GramAt 3 2 (-1) := by
  intro a b c
  rw [h.polarization]
  exact Prod.ext (by grind) (Prod.ext (by grind) (by grind))

def Three {G : Type} [IntModule G] (x : G) : Prop := x+x+x = 0

theorem gramKernel (a : h.A) (b c : h.D) :
    h.adjoint (h.theta (a,b,c)) = (0,0,0) ↔ Three a ∧ Three b ∧ c = -b := by
  rw [h.polarization]
  simp only [Prod.mk.injEq,Three]
  constructor
  · rintro ⟨ha,e,f⟩
    exact ⟨ha,by grind,by grind⟩
  · rintro ⟨ha,hb,rfl⟩
    exact ⟨ha,by grind,by grind⟩

theorem support (x : h.Product) (hx : h.theta x = 0) :
    Three x.1 ∧ Three x.2.1 ∧ x.2.2 = -x.2.1 := by
  apply (h.gramKernel x.1 x.2.1 x.2.2).mp
  change h.adjoint (h.theta x) = _
  rw [hx]
  simp only [adjoint,mapZero h.uAdd,mapZero h.vAdd,mapZero h.deckAdd]

abbrev Kernel (h : Diagram) := { x : h.Product // h.theta x = 0 }
abbrev DualKernel (h : Diagram) := { z : h.Z // h.adjoint z = (0,0,0) }

/-- The direction of Cartier duality used here, conditional on a kernel
    killed by three in characteristic prime to three. -/
def Duality (h : Diagram) : Prop :=
  (∀ x : h.Kernel, Three x.val.1 ∧ Three x.val.2.1 ∧ Three x.val.2.2) →
    ∃ m : h.DualKernel → h.Kernel, Function.Injective m

theorem killed (x : h.Kernel) : Three x.val.1 ∧ Three x.val.2.1 ∧ Three x.val.2.2 := by
  have ⟨a,b,c⟩ := h.support x.val x.property
  refine ⟨a,b,?_⟩
  rw [c]
  unfold Three at b ⊢
  grind

private def difference (x y : h.Product) : h.Product :=
  (x.1 + -y.1,x.2.1 + -y.2.1,x.2.2 + -y.2.2)

private theorem inFiber (x y : h.Product) (e : h.theta x = h.theta y) :
    h.theta (h.difference x y) = 0 := by
  unfold theta at e ⊢
  simp only [difference,h.iAdd,h.jAdd,h.deckAdd,mapNeg h.iAdd,mapNeg h.jAdd,mapNeg h.deckAdd]
  grind

private theorem diffCancel (x y z : h.Product) (e : h.difference x z = h.difference y z) :
    x = y := by
  simp only [difference,Prod.mk.injEq] at e
  exact Prod.ext (by grind) (Prod.ext (by grind) (by grind))

/-- Line bundle descent and the action of reflection downstairs. -/
def Invariants (h : Diagram) : Prop := ∀ z, h.deck z = z → h.refl z = -z

theorem trivialPrym (desc : h.Invariants) (b : h.D) (hb : Three b)
    (eq : h.deck (h.j b) = h.deck (h.deck (h.j b))) : b = 0 := by
  have fixed := congrArg (fun z => h.deck (h.deck z)) eq
  change h.deck (h.deck (h.deck (h.j b))) = h.deck (h.deck (h.deck (h.deck (h.j b)))) at fixed
  simp only [h.cycle] at fixed
  have e := congrArg h.v (desc (h.j b) fixed.symm)
  rw [h.fixedJ,mapNeg h.vAdd,h.double] at e
  unfold Three at hb
  have four : b+b+(b+b) = 0 := by
    calc
      _ = -(b+b)+(b+b) := congrArg (fun x => x + (b+b)) e
      _ = 0 := AddCommGroup.neg_add_cancel _
  rw [← AddCommMonoid.add_assoc,hb,AddCommMonoid.zero_add] at four
  exact four

theorem vertical (desc : h.Invariants) (b c : h.D) (hx : h.theta (0,b,c) = 0) :
    b = 0 ∧ c = 0 := by
  have ⟨_,hb,hc⟩ := h.support (0,b,c) hx
  change c = -b at hc
  simp only [theta,hc,mapZero h.iAdd,mapNeg h.jAdd,mapNeg h.deckAdd] at hx
  have e := h.trivialPrym desc b hb (by grind)
  exact ⟨e,by rw [hc,e,AddCommGroup.neg_zero]⟩


/-- The two deck translates, viewed as one map on the Prym product. -/
def includeP (v : h.D × h.D) := h.theta (0,v)
def projectP (z : h.Z) := (h.adjoint z).2

theorem thetaOrigin (a : h.A) : h.theta (a,0,0) = h.i a := by
  simp only [theta,mapZero h.jAdd,mapZero h.deckAdd,AddCommMonoid.add_zero]

theorem includeInjective (desc : h.Invariants) : Function.Injective h.includeP := by
  intro x y e
  have t := h.inFiber (0,x) (0,y) e
  simp only [difference,AddCommGroup.add_neg_cancel] at t
  have hz := h.vertical desc _ _ t
  exact Prod.ext (by grind) (by grind)

theorem prymForm (u : h.D × h.D) :
    h.projectP (h.includeP u) = (u.1+u.1-u.2,u.2+u.2-u.1) := by
  obtain ⟨x,y⟩ := u
  exact congrArg Prod.snd (h.polarization 0 x y)



theorem thetaAdd (a a' : h.A) (b b' c c' : h.D) :
    h.theta (a+a',b+b',c+c') = h.theta (a,b,c) + h.theta (a',b',c') := by
  simp only [theta,h.iAdd,h.jAdd,h.deckAdd]
  grind

theorem includeAdd (b b' c c' : h.D) :
    h.includeP (b+b',c+c') = h.includeP (b,c) + h.includeP (b',c') := by
  have e := h.thetaAdd 0 0 b b' c c'
  rw [AddCommMonoid.add_zero] at e
  exact e

theorem thetaSplit (a : h.A) (b c : h.D) :
    h.theta (a,b,c) = h.i a + h.includeP (b,c) := by
  have e := h.thetaAdd a 0 0 b 0 c
  rw [AddCommMonoid.add_zero,AddCommMonoid.zero_add,AddCommMonoid.zero_add,h.thetaOrigin] at e
  exact e


/-- Every deck-fixed degree-zero class descends to the base. -/
def Descent (h : Diagram) : Prop := ∀ z, h.deck z = z → ∃ a, h.i a = z

theorem reflectionOnFixed (desc : h.Descent) : h.Invariants := by
  intro z e
  obtain ⟨a,rfl⟩ := desc z e
  exact h.negI a

/-- On three-torsion the difference of the two Prym translates is fixed
    by the deck group. This uses the trace-zero relation on all points. -/
theorem fixedDifference (b : h.D) (hb : Three b) :
    h.deck (h.includeP (b,-b)) = h.includeP (b,-b) := by
  unfold Three at hb
  have v := congrArg (fun x => h.deck (h.deck (h.j x))) hb
  simp only [h.jAdd,h.deckAdd,mapZero h.jAdd,mapZero h.deckAdd] at v
  have sum := h.sumZero b
  simp only [includeP,theta,mapZero h.iAdd,AddCommMonoid.zero_add,
    mapNeg h.jAdd,mapNeg h.deckAdd,h.deckAdd,h.cycle]
  have identity : ∀ x y z : h.Z, z + -x = (y + -z) + (z+z+z) - (x+y+z) := by
    intro x y z
    grind
  rw [identity (h.j b) (h.deck (h.j b)) (h.deck (h.deck (h.j b))),v,sum]
  grind

theorem antiPreimage (desc : h.Descent) (b : h.D) (hb : Three b) :
    ∃ a, h.theta (a,b,-b) = 0 := by
  obtain ⟨a,e⟩ := desc _ (h.fixedDifference b hb)
  exact ⟨-a,by rw [h.thetaSplit,mapNeg h.iAdd,e,AddCommGroup.neg_add_cancel]⟩

theorem thetaSub (a a' : h.A) (b b' c c' : h.D) :
    h.theta (a-a',b-b',c-c') = h.theta (a,b,c) - h.theta (a',b',c') := by
  simp only [AddCommGroup.sub_eq_add_neg,h.thetaAdd]
  simp only [theta,mapNeg h.iAdd,mapNeg h.jAdd,mapNeg h.deckAdd]
  grind

theorem thetaTriple (a : h.A) (b c : h.D) :
    h.theta (a+a+a,b+b+b,c+c+c) = h.theta (a,b,c)+h.theta (a,b,c)+h.theta (a,b,c) := by
  rw [h.thetaAdd,h.thetaAdd]

/-- The trace for the degree-two reflection quotient. -/
def ReflectionTrace (h : Diagram) : Prop := ∀ z, h.j (h.v z) = z + h.refl z

/-- Compose the adjoint with the identity on the ordinary component
    and the adjugate of the matrix B on the Prym pair. -/
def back (z : h.Z) : h.Product :=
  let (a,b,c) := h.adjoint z
  (a,b+b+c,b+c+c)

theorem backTheta (a : h.A) (b c : h.D) :
    h.back (h.theta (a,b,c)) = (a+a+a,b+b+b,c+c+c) := by
  rw [back,h.polarization]
  exact Prod.ext rfl (Prod.ext (by grind) (by grind))

theorem thetaBack (tr : h.ReflectionTrace) (z : h.Z) :
    h.theta (h.back z) = z+z+z := by
  unfold ReflectionTrace at tr
  have neg := h.traceDeck (h.refl z)
  rw [h.negU,mapNeg h.iAdd,h.traceDeck] at neg
  simp only [back,adjoint,theta,h.jAdd,h.traceDeck,tr,h.deckAdd,h.dihedral,h.cycle]
  grind

theorem liftTriple (tr : h.ReflectionTrace) (z : h.Z) : ∃ x, h.theta x = z+z+z :=
  ⟨_,h.thetaBack tr z⟩

theorem tripleOrdinary (tr : h.ReflectionTrace) (z : h.Z) (hz : h.projectP z = (0,0)) :
    ∃ a, z+z+z = h.i a := by
  simp only [projectP,adjoint,Prod.mk.injEq] at hz
  refine ⟨h.u z,?_⟩
  rw [← h.thetaBack tr]
  simp only [back,adjoint,hz.1,hz.2,AddCommMonoid.add_zero,h.thetaOrigin]

theorem triplePrym (tr : h.ReflectionTrace) (z : h.Z) (hz : h.u z = 0) :
    ∃ v, z+z+z = h.includeP v := by
  refine ⟨(h.back z).2,?_⟩
  rw [← h.thetaBack tr]
  simp only [back,adjoint,hz,includeP]

theorem projectScale (n : Nat) (z : h.Z) :
    h.projectP ((n : Int) • z) =
      ((n : Int) • (h.projectP z).1,(n : Int) • (h.projectP z).2) := by
  induction n with
  | zero =>
    simp only [Int.natCast_zero,IntModule.zero_zsmul,projectP,adjoint,mapZero h.deckAdd,
      mapZero h.vAdd]
  | succ n ih =>
    have add : ∀ x y : h.Z, h.projectP (x+y) =
        ((h.projectP x).1+(h.projectP y).1,(h.projectP x).2+(h.projectP y).2) := by
      intro x y
      simp only [projectP,adjoint,h.deckAdd,h.vAdd]
    simp only [Int.natCast_add,Int.natCast_one,IntModule.add_zsmul,IntModule.one_zsmul,add,ih]

theorem ordinaryInjective (desc : h.Invariants) :
    Function.Injective (fun x : h.Kernel => x.val.1) := by
  intro x y e
  have eq : x.val.1 = y.val.1 := e
  have same := h.inFiber x.val y.val (x.property.trans y.property.symm)
  unfold difference at same
  rw [eq,AddCommGroup.add_neg_cancel] at same
  have z := h.vertical desc _ _ same
  exact Subtype.ext (Prod.ext eq (Prod.ext (by grind) (by grind)))

/-- Only lower bounds on the two three-torsion spaces are used. -/
structure Torsion (h : Diagram) where
  ord : Fin 81 → h.A
  ell : Fin 9 → h.D
  ordInj : Function.Injective ord
  ellInj : Function.Injective ell
  ordThree : ∀ i, Three (ord i)
  ellThree : ∀ i, Three (ell i)

private theorem gramPoints (t : h.Torsion) :
    ∃ f : Fin 729 → h.Product, Function.Injective f ∧
      ∀ n, h.adjoint (h.theta (f n)) = (0,0,0) := by
  let a (n : Fin 729) : Fin 81 := ⟨n.val/9,by omega⟩
  let b (n : Fin 729) : Fin 9 := ⟨n.val%9,by omega⟩
  refine ⟨fun n => (t.ord (a n),t.ell (b n),-t.ell (b n)),?_,?_⟩
  · intro i j e
    have x : a i = a j := t.ordInj (congrArg Prod.fst e)
    have y : b i = b j := t.ellInj (congrArg (fun z : h.Product => z.2.1) e)
    have l := congrArg Fin.val x
    have m := congrArg Fin.val y
    simp only [a,b] at l m
    omega
  · intro n
    exact (h.gramKernel _ _ _).mpr ⟨t.ordThree _,t.ellThree _,rfl⟩

/-- Partition the composite kernel by its image in the dual kernel.
    Choose a base point only in each occupied fiber and subtract it. -/
theorem kernelPairs (t : h.Torsion) (dual : h.Duality) :
    ∃ f : Fin 729 → h.Kernel × h.Kernel, Function.Injective f := by
  obtain ⟨m,hm⟩ := dual h.killed
  obtain ⟨f,hf,ok⟩ := h.gramPoints t
  let val (i : Fin 729) : h.DualKernel := ⟨h.theta (f i),ok i⟩
  let base := fun y : {z : h.Z // ∃ x, h.theta x = z} => Classical.choose y.property
  have existsLift : ∀ i, ∃ x, h.theta x = (val i).val := fun i => ⟨f i,rfl⟩
  let lift (i : Fin 729) := base ⟨(val i).val,existsLift i⟩
  have image : ∀ i, h.theta (lift i) = h.theta (f i) :=
    fun i => Classical.choose_spec (existsLift i)
  let fiber (i : Fin 729) : h.Kernel :=
    ⟨h.difference (f i) (lift i),h.inFiber _ _ (image i).symm⟩
  refine ⟨fun i => (m (val i),fiber i),?_⟩
  intro i j e
  have same : val i = val j := hm (congrArg Prod.fst e)
  have l : lift i = lift j := congrArg base
    (Subtype.ext (congrArg (fun u : h.DualKernel => u.val) same) :
      (⟨(val i).val,existsLift i⟩ : {z : h.Z // ∃ x, h.theta x = z}) =
        ⟨(val j).val,existsLift j⟩)
  have d : h.difference (f i) (lift i) = h.difference (f j) (lift j) :=
    congrArg (fun z : h.Kernel × h.Kernel => z.2.val) e
  rw [l] at d
  exact hf (h.diffCancel _ _ _ d)

private def encode (a b : Fin 27) : Fin 729 := ⟨27*a.val+b.val,by omega⟩

private theorem splitCode {a b c d : Fin 27} (e : encode a b = encode c d) :
    a = c ∧ b = d := by
  have eq := congrArg Fin.val e
  simp only [encode] at eq
  omega

theorem fills {n : Nat} (f : Fin n → Fin n) (inj : Function.Injective f)
    (z : Fin n) : ∃ n, f n = z := by
  let l := (List.finRange n).map f
  have nd : l.Nodup := by
    unfold l List.Nodup
    rw [List.pairwise_map]
    exact (List.nodup_finRange n).imp fun ne e => ne (inj e)
  have all : z ∈ l := by
    by_cases ha : z ∈ l
    · exact ha
    · have ext : (z :: l).Nodup := List.nodup_cons.mpr ⟨ha,nd⟩
      have bad := ext.length_le_of_subset (l₂ := List.finRange n) (by intro i _; simp)
      simp [l] at bad
      omega
  obtain ⟨i,_,e⟩ := List.mem_map.mp all
  exact ⟨i,e⟩

/-- If the kernel embeds in 27 slots, then it fills them all. -/
theorem exactSize (t : h.Torsion) (dual : h.Duality)
    (code : h.Kernel → Fin 27) (inj : Function.Injective code) :
    ∀ a : Fin 27, ∃ x, code x = a := by
  obtain ⟨f,hf⟩ := h.kernelPairs t dual
  let index := fun i => encode (code (f i).1) (code (f i).2)
  have hi : Function.Injective index := by
    intro i j e
    have ⟨l,r⟩ := splitCode e
    exact hf (Prod.ext (inj l) (inj r))
  intro a
  obtain ⟨n,en⟩ := fills index hi (encode a 0)
  exact ⟨(f n).1,(splitCode en).1⟩

#print axioms mapZero
#print axioms mapNeg
#print axioms reflectionOnFixed
#print axioms fixedDifference
#print axioms antiPreimage
#print axioms thetaSub
#print axioms fills
#print axioms crossU
#print axioms crossV
#print axioms sumZero
#print axioms offDiagonal
#print axioms polarization
#print axioms coefficients
#print axioms gramKernel
#print axioms support
#print axioms killed
#print axioms trivialPrym
#print axioms vertical
#print axioms thetaOrigin
#print axioms includeInjective
#print axioms prymForm
#print axioms thetaAdd
#print axioms includeAdd
#print axioms thetaSplit
#print axioms thetaTriple
#print axioms backTheta
#print axioms thetaBack
#print axioms liftTriple
#print axioms tripleOrdinary
#print axioms triplePrym
#print axioms projectScale
#print axioms ordinaryInjective
#print axioms kernelPairs
#print axioms exactSize

end Diagram
end ThetaCover
