import Infinity
import Mathlib.Topology.Sheaves.LocalPredicate
import Mathlib.RingTheory.Spectrum.Prime.Topology

/-!
Complete the affine spectrum by the valuation at W. Nonempty opens contain
the generic point. A section is one rational function lying in the indicated
local module at every point. The gluing proof uses the generic point.
-/

noncomputable section
open TopologicalSpace TopCat Polynomial
open scoped nonZeroDivisors
namespace ThetaSquare.Quintic
variable {K : Type} [Field K] (c : Model K)

abbrev FinitePlace := PrimeSpectrum (R c)
abbrev Place := Option (FinitePlace c)

@[instance_reducible] def curveTopology : TopologicalSpace (Place c) where
  IsOpen U := IsOpen (some ⁻¹' U) ∧ (U.Nonempty → some ⊥ ∈ U)
  isOpen_univ := ⟨isOpen_univ,fun _ => trivial⟩
  isOpen_inter := by
    intro U V h k
    exact ⟨h.1.inter k.1,fun ⟨x,hx⟩ => ⟨h.2 ⟨x,hx.1⟩,k.2 ⟨x,hx.2⟩⟩⟩
  isOpen_sUnion := by
    intro S h
    constructor
    · rw [Set.preimage_sUnion]
      exact isOpen_biUnion fun U hu => (h U hu).1
    · rintro ⟨x,U,hU,hx⟩
      exact ⟨U,hU,(h U hU).2 ⟨x,hx⟩⟩

def curve : TopCat := @TopCat.of (Place c) (curveTopology c)

theorem affineOpen : @Topology.IsOpenEmbedding (FinitePlace c) (Place c)
    _ (curveTopology c) some := by
  let _ := curveTopology c
  have op : IsOpenMap (some : FinitePlace c → Place c) := by
    intro U hU
    constructor
    · rwa [Set.preimage_image_eq _ (Option.some_injective _)]
    · rintro ⟨_,x,hx,rfl⟩
      exact ⟨⊥,((PrimeSpectrum.le_iff_specializes _ x).mp bot_le).mem_open hU hx,rfl⟩
  exact .of_continuous_injective_isOpenMap
    (continuous_def.mpr fun _ h => h.1) (Option.some_injective _) op

abbrev FI := FractionalIdeal (R c)⁰ (FF c)

def denom (M : FI c) (f : FF c) : Ideal (R c) where
  carrier := {r | inc c r * f ∈ M}
  zero_mem' := by simp; exact M.val.zero_mem
  add_mem' := by
    intro a b h k
    change inc c (a+b) * f ∈ M
    rw [map_add, add_mul]
    exact M.val.add_mem h k
  smul_mem' := by
    intro a b h
    change inc c (a*b)*f ∈ M
    rw [map_mul,mul_assoc,← Algebra.smul_def]
    exact M.val.smul_mem a h

def localSection (M : FI c) (n : ℤ) (x : Place c) (f : FF c) : Prop :=
  match x with
  | none => parameter c ^ n * f ∈ (atInfinity c).valuationSubring
  | some P => ¬ denom c M f ≤ P.asIdeal

theorem allAffine (M : FI c) (n : ℤ) (f : FF c) :
    (∀ P, localSection c M n (some P) f) ↔ f ∈ M := by
  constructor
  · intro h
    have ht : denom c M f = ⊤ := by
      by_contra hn
      obtain ⟨P,hP,e⟩ := Ideal.exists_le_maximal _ hn
      exact h ⟨P,hP.isPrime⟩ e
    have h1 : inc c 1 * f ∈ M := (Ideal.eq_top_iff_one _).mp ht
    simpa using h1
  · intro h P e
    exact P.isPrime.one_notMem (e (show inc c 1 * f ∈ M by simpa using h))

def allowed (M : FI c) (n : ℤ) :
    LocalPredicate (fun _ : curve c => FF c) where
  pred f := (∀ x y, f x = f y) ∧ ∀ x, localSection c M n x.val (f x)
  res := fun i _ h => ⟨fun x y => h.1 (i x) (i y),fun x => h.2 (i x)⟩
  locality := by
    intro U f h
    constructor
    · intro x y
      obtain ⟨V,hx,i,hi⟩ := h x
      obtain ⟨W,hy,j,hj⟩ := h y
      have gx : some (⊥ : FinitePlace c) ∈ V := V.isOpen.2 ⟨_,hx⟩
      have gy : some (⊥ : FinitePlace c) ∈ W := W.isOpen.2 ⟨_,hy⟩
      exact (hi.1 ⟨_,hx⟩ ⟨_,gx⟩).trans (hj.1 ⟨_,gy⟩ ⟨_,hy⟩)
    · intro x
      obtain ⟨V,hx,i,hi⟩ := h x
      exact hi.2 ⟨_,hx⟩

def divisorSheaf (M : FI c) (n : ℤ) : TopCat.Sheaf (Type _) (curve c) :=
  subsheafToTypes (allowed c M n)

abbrev Global (M : FI c) (n : ℤ) :=
  (divisorSheaf c M n).obj.obj (.op ⊤)

def globals (M : FI c) (n : ℤ) :
    Global c M n ≃ {f : FF c // f ∈ M ∧
      parameter c ^ n * f ∈ (atInfinity c).valuationSubring} where
  toFun s := ⟨s.val ⟨none,trivial⟩, by
    constructor
    · apply (allAffine c M n _).mp
      intro P
      rw [s.property.1 _ ⟨some P,trivial⟩]
      exact s.property.2 ⟨some P,trivial⟩
    · exact s.property.2 ⟨none,trivial⟩⟩
  invFun f := ⟨fun _ => f.val,fun _ _ => rfl,by
    rintro ⟨x,_⟩
    cases x with
    | none => exact f.property.2
    | some P => exact (allAffine c M n f.val).mpr f.property.1 P⟩
  left_inv s := Subtype.ext (funext fun x => s.property.1 _ x)
  right_inv _ := rfl


variable [CharZero K]

/-- On the finite chart use the point ideals; at W allow d + m poles. -/
def chartComparison (p q : Points c) (red : Reduced c p q) (d : ℤ) :
    sections c p q red d ≃
      Global c (↑(I c p * I c q)) (d + weight c p q) := by
  let n := d + weight c p q
  let M : FI c := ↑(I c p * I c q)
  let embed : K[X] × K[X] → FF c := fun w => inc c ⟨w.1,w.2⟩
  have inj : Function.Injective embed := by
    rintro ⟨a,b⟩ ⟨d,e⟩ h
    have he : (⟨a,b⟩ : R c) = ⟨d,e⟩ := IsFractionRing.injective (R c) (FF c) h
    exact Prod.ext (congrArg QuadraticAlgebra.re he) (congrArg QuadraticAlgebra.im he)
  have test (w : K[X] × K[X]) :
      w ∈ sections c p q red d ↔ embed w ∈ M ∧
      parameter c ^ n * embed w ∈ (atInfinity c).valuationSubring := by
    rcases w with ⟨A,B⟩
    rw [mem_sections]
    unfold embed M
    rw [extendsAtW,FractionalIdeal.mem_coeIdeal]
    have hi := IsFractionRing.injective (R c) (FF c)
    simp only [inc,hi.eq_iff,exists_eq_right]
    rfl
  let f : sections c p q red d → {z : FF c // z ∈ M ∧
        parameter c ^ n * z ∈ (atInfinity c).valuationSubring} :=
      fun w => ⟨embed w.val,(test _).mp w.property⟩
  refine (Equiv.ofBijective f ⟨?_,?_⟩).trans (globals c M n).symm
  · exact fun _ _ e => Subtype.ext (inj (congrArg Subtype.val e))
  · rintro ⟨z,hz,hw⟩
    obtain ⟨r,hr,rfl⟩ := (FractionalIdeal.mem_coeIdeal _).mp hz
    exact ⟨⟨(r.re,r.im),(test _).mpr ⟨hz,hw⟩⟩,rfl⟩

end ThetaSquare.Quintic
#print axioms ThetaSquare.Quintic.chartComparison
