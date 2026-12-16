import Std

/-! Singular anchor estimates for the positive punctured cube.
Quantities X, Y and V in the first section use millionths. -/
namespace AnchorScale
open Std Lean.Grind OrderedRing
variable {R : Type} [CommRing R] [LE R] [LT R] [LawfulOrderLT R]
  [IsLinearOrder R] [OrderedRing R]

theorem nonnegative_square (x : R) : 0 ≤ x*x := by
  by_cases h : 0 ≤ x
  · exact mul_nonneg h h
  · have hn : x ≤ 0 := by grind
    exact mul_nonneg_of_nonpos_of_nonpos hn hn

/-- Convert the two smaller masses from the chart ratios.
A and B are the original anchors. The normalization may lose mass. -/
theorem satellite_sum {A B T W : R} (hb : 0 ≤ B)
    (ht : 0 ≤ T) (hw : W ≤ 1) (sum : A+B ≤ 1) :
    A*T+B*T*W ≤ T := by
  have := mul_le_mul_of_nonneg_left hw (mul_nonneg hb ht)
  have := mul_le_mul_of_nonneg_right sum ht
  grind

/-- X is either anchor, x its smaller partner and y the other
smaller partner. Use the complement bounds of #8452 for the
opposite pair, both anchors, and the opposite anchor respectively. -/
theorem concentration {X x y Y V : R}
    (order : x ≤ X) (sat : x+y ≤ Y)
    (pair : 10 < X+x+V) (anchors : 10 < x+y+V)
    (single : 400 < X+x+y+V) :
    10-V < 2*X ∧ 10-V < Y ∧ 400-V < X+Y := by
  grind

/-- A single expression works throughout 0 ≤ V < 10. -/
theorem product_floor {X Y V b : R} (small : V < 10)
    (radius : 2*b = 10-V) (hx : 10-V < 2*X)
    (hy : 10-V < Y) (sum : 400-V < X+Y) :
    b*(390+b) < X*Y := by
  have hb : 0 < b := by grind
  have prod := mul_pos (show 0 < X-b by grind) (show 0 < Y-b by grind)
  have shift := mul_lt_mul_of_pos_left (show 390+2*b < X+Y by grind) hb
  grind

theorem threshold {X Y V : R} (small : V ≤ 2)
    (hx : 10-V < 2*X) (hy : 10-V < Y) (sum : 400-V < X+Y) :
    4 < X ∧ 8 < Y ∧ 1576 < X*Y := by
  have := mul_pos (show 0 < X-4 by grind) (show 0 < Y-4 by grind)
  grind

/-- All inputs are in ordinary probability units. -/
theorem anchor_bounds {m x y T U : R}
    (small : 1000000*U ≤ 2) (order : x ≤ m) (sat : x+y ≤ T)
    (pair : 10 < 1000000*(m+x+U)) (anchors : 10 < 1000000*(x+y+U))
    (single : 400 < 1000000*(m+x+y+U)) :
    4 < 1000000*m ∧ 8 < 1000000*T ∧ 1576 < 1000000000000*(m*T) := by
  have h := concentration (X := 1000000*m) (Y := 1000000*T)
    (V := 1000000*U) (x := 1000000*x) (y := 1000000*y)
    (by grind) (by grind) (by grind) (by grind) (by grind)
  have := threshold small h.1 h.2.1 h.2.2
  grind

theorem checker_floors {m T : R}
    (h : 4 < 1000000*m ∧ 8 < 1000000*T ∧ 1576 < 1000000000000*(m*T)) :
    4 ≤ 1000000*m ∧ 4 ≤ 1000000*T ∧ 750 ≤ 1000000000000*(m*T) := by
  grind

theorem product_mono {x y X Y : R} (hx : 0 ≤ x) (hy : 0 ≤ y)
    (a : x ≤ X) (b : y ≤ Y) : x*y ≤ X*Y := by
  have := mul_le_mul_of_nonneg_right a hy
  have := mul_le_mul_of_nonneg_left b (show 0 ≤ X by grind)
  grind

theorem face_base {p P m S U : R} (lo : 0 ≤ P) (hp : P ≤ p)
    (hm : 0 ≤ m) (eq : m*S = (1-U)*p) (hs : S ≤ 2)
    (small : 1000000*U ≤ 2) : 499*P ≤ 1000*m := by
  have := mul_le_mul_of_nonneg_left hs hm
  have := mul_le_mul_of_nonneg_right (show 998 ≤ 1000*(1-U) by grind) lo
  have := mul_le_mul_of_nonneg_left hp (show 0 ≤ 1-U by grind)
  grind

theorem signed_loss {d m U e : R}
    (u : 0 ≤ U) (v : 0 < 1-U) (loss : e ≤ m)
    (eq : (1-U)*m*d = e-U*m) : m*d ≤ e := by
  have := mul_le_mul_of_nonneg_left loss u
  by_cases bad : e < m*d
  · have := mul_lt_mul_of_pos_left bad v
    grind
  · grind

/-- From e² ≤ 6mU² obtain m d² ≤ 25·10⁻¹² when d is positive. -/
theorem deficit_energy {m e U d : R} (pos : 0 < m) (hd : 0 ≤ d)
    (u : 0 ≤ U) (small : 1000000*U ≤ 2)
    (budget : e*e ≤ 6*m*(U*U)) (bound : m*d ≤ e) :
    1000000000000*(m*(d*d)) ≤ 25 := by
  have nn : 0 ≤ m := by grind
  have h := product_mono (mul_nonneg nn hd) (mul_nonneg nn hd) bound bound
  have uu := product_mono (show 0 ≤ 1000000*U by grind)
    (show 0 ≤ 1000000*U by grind) small small
  have := mul_le_mul_of_nonneg_left uu nn
  by_cases bad : 25 < 1000000000000*(m*(d*d))
  · have := mul_lt_mul_of_pos_left bad pos
    grind
  · grind

/-- A positive base need only bound m/w², even as w tends to zero. -/
theorem weighted_loss {B m d w L : R} (hb : 0 < B) (hw : 0 ≤ w) (hl : 0 ≤ L)
    (base : B*(w*w) ≤ m) (loss : 1000000000000*(B*(L*L)) = 25)
    (energy : 0 ≤ d → 1000000000000*(m*(d*d)) ≤ 25) :
    w*d ≤ L := by
  by_cases hd : 0 ≤ d
  · have := energy hd
    have := mul_le_mul_of_nonneg_right base (nonnegative_square d)
    by_cases bad : L < w*d
    · have diff := mul_pos (show 0 < w*d-L by grind) (show 0 < w*d+L by grind)
      have := mul_lt_mul_of_pos_left (show L*L < w*d*(w*d) by grind) hb
      grind
    · grind
  · have := mul_le_mul_of_nonneg_left (show d ≤ 0 by grind) hw
    grind

theorem small_factor {B L : R} (base : 750 ≤ 1000000000000*B)
    (loss : 1000000000000*(B*(L*L)) = 25) : 4*L < 1 := by
  have := mul_le_mul_of_nonneg_right base (nonnegative_square L)
  by_cases bad : 1 ≤ 4*L
  · have := product_mono (show (0:R) ≤ 1 by grind) (show (0:R) ≤ 1 by grind) bad bad
    grind
  · grind

/-- Undivided row, in which a zero lower endpoint is permitted. -/
theorem additive_row {L w d S : R} (hl : 0 ≤ L) (hs : 0 ≤ S)
    (top : S ≤ 2) (deficit : w*d ≤ L) :
    w*S-2*L ≤ w*S*(1-d) := by
  have := mul_le_mul_of_nonneg_left deficit hs
  have := mul_le_mul_of_nonneg_left top hl
  grind

theorem divided_row {L w W d D : R} (hW : 1 ≤ 4*W) (hw : W ≤ w)
    (hl : 0 ≤ L) (small : 4*L < 1) (deficit : w*d ≤ L)
    (ratio : W*D = L) : 0 < 1-D ∧ 1-D ≤ 1-d := by
  have wp : 0 < W := by grind
  have hD : 0 ≤ D := by
    by_cases neg : D < 0
    · have := mul_lt_mul_of_pos_left neg wp
      grind
    · grind
  have := mul_le_mul_of_nonneg_right hw hD
  constructor
  · by_cases bad : 1 ≤ D
    · have := mul_le_mul_of_nonneg_left bad (show 0 ≤ W by grind)
      grind
    · grind
  · by_cases bad : D < d
    · have := mul_lt_mul_of_pos_left bad (show 0 < w by grind)
      grind
    · grind

theorem light_factor {U a : R} (small : 1000000*U ≤ 2)
    (odds : a*(1-U) = U) : 999997 ≤ 1000000*(1-a) := by
  by_cases bad : 3 < 1000000*a
  · have := mul_lt_mul_of_pos_right bad (show 0 < 1-U by grind)
    have := congrArg (fun x => 1000000*x) odds
    grind
  · grind

theorem odds_interval {U a : R} (lower : 1 ≤ 2000000*U)
    (upper : 500000*U ≤ 1) (odds : a*(1-U) = U) :
    500000 ≤ 1000000000000*a ∧ 1000000000000*a ≤ 2000005 := by
  have pos : 0 < 1-U := by grind
  have eq : 1000000000000*a*(1-U) = 1000000000000*U := by
    rw [Semiring.mul_assoc, odds]
  constructor
  · by_cases bad : 1000000000000*a < 500000
    · have := mul_lt_mul_of_pos_right bad pos
      grind
    · grind
  · by_cases bad : 2000005 < 1000000000000*a
    · have := mul_lt_mul_of_pos_right bad pos
      grind
    · grind

/-- Pass from the actual e-bound to the correction for the singular row. -/
theorem row_correction {B m U e d w L : R} (mass : 0 < m)
    (pos : 0 ≤ U) (small : 1000000*U ≤ 2)
    (hb : 0 < B) (hw : 0 ≤ w) (hl : 0 ≤ L)
    (base : B*(w*w) ≤ m) (loss : 1000000000000*(B*(L*L)) = 25)
    (budget : e*e ≤ 6*m*(U*U)) (cap : e ≤ m)
    (eq : (1-U)*m*d = e-U*m) : w*d ≤ L := by
  apply weighted_loss hb hw hl base loss
  intro hd
  exact deficit_energy mass hd pos small budget
    (signed_loss pos (show 0 < 1-U by grind) cap eq)

theorem one_sided {S w d Rhs : R} (row : w*S*(1-d) ≤ Rhs)
    {L : R} (hl : 0 ≤ L) (hs : 0 ≤ S) (top : S ≤ 2)
    (deficit : w*d ≤ L) : w*S-2*L ≤ Rhs := by
  have := additive_row hl hs top deficit
  grind

theorem divided_interpolation {lhs adj rhs D d S : R}
    (nonneg : 0 ≤ 1-D) (bound : 1-D ≤ 1-d)
    (norm : 0 ≤ S) (left : lhs ≤ S) (actual : S*(1-d) ≤ rhs)
    (right : rhs ≤ adj) : lhs*(1-D) ≤ adj := by
  have := mul_le_mul_of_nonneg_right left nonneg
  have := mul_le_mul_of_nonneg_left bound norm
  grind

/- Reference transfer with larger allowances, adapted from #8464. -/
/-- C is the total one-way cross mass. D is the mass of the face block. -/
theorem scale_bound {U C D s : R}
    (off : 0 < U) (small : 500000*U ≤ 1) (cap : C ≤ U)
    (block : D = 1-U-C) (scale : s*D = U) :
    0 < D ∧ 0 < s ∧ 490000*s < 1 := by
  have pos : 0 < D := by grind
  have hs : 0 < s := by
    by_cases bad : s ≤ 0
    · have := mul_le_mul_of_nonneg_right bad (show 0 ≤ D by grind)
      grind
    · grind
  have bound : 490000*s < 1 := by
    by_cases bad : 1 ≤ 490000*s
    · have := mul_le_mul_of_nonneg_right bad (show 0 ≤ D by grind)
      grind
    · grind
  exact ⟨pos, hs, bound⟩

/-- Remove row cross mass e and normalize by the face block total. -/
theorem heavy_shift {U C D s e h k : R}
    (mass : 0 ≤ h) (unit : h ≤ 1) (cross : 0 ≤ C) (cap : C ≤ U)
    (loss : 0 ≤ e) (row : e ≤ C)
    (pos : 0 < D) (block : D = 1-U-C) (scale : s*D = U)
    (norm : k*D = (1-U)*h-e) :
    h-s ≤ k ∧ k ≤ h+s := by
  have a := mul_nonneg cross mass
  have b := mul_le_mul_of_nonneg_left unit cross
  have eq : (k-h)*D = C*h-e := by
    have t : h*D = h*(1-U-C) := by rw [block]
    grind
  constructor
  · by_cases bad : k < h-s
    · have := mul_lt_mul_of_pos_right bad pos
      grind
    · grind
  · by_cases bad : h+s < k
    · have := mul_lt_mul_of_pos_right bad pos
      grind
    · grind

theorem transfer {s h k lo hi : R} (scale : 490000*s < 1)
    (left : 1000000000000*(lo-h) ≤ 1) (right : 1000000000000*(h-hi) ≤ 1)
    (shift : h-s ≤ k ∧ k ≤ h+s) :
    400000*(lo-k) < 1 ∧ 400000*(k-hi) < 1 := by
  grind

/-- Reference cell floors in units of 10⁻²⁵, in #8280 order. -/
def floors : List Nat := [
  933639631098235465723829,
  835126178775361590858879,
  771901601971499459637950,
  951656204780665043668038,
  839010323506927632464020,
  18923865510096717778053,
  824403757773658813020922,
  334559591593408808971768,
  431552722822013178998526,
  780742414698925385120986,
  826231272410884807052843,
  862878249237645914775774,
  893434277812908739993863,
  482330787452631609592912,
  1092864844706623031759338,
  910154249199596622349517,
  1416792083295626442685279,
  174089478427439341734934,
  70038899655634573228073,
  876097656677857793972964]

-- Incidences listed by row in the original reference table.
-- Heavy rows omit outgoing cross entries. Loops appear once.
def rows : List (List Nat) :=
  [[0,1,2], [1,4,5,6], [2,5,9,10], [6,10,12],
   [3,7,14,15,16], [8,15,17,18], [11,13,16,18,19]]

def proxy : List Nat := [25440693,25174641,23977992,25406674,47060270,37081377,15858354]

def relabel (i : Nat) : Nat :=
  let j := if i < 4 then i ^^^ 3 else i
  j / 4 * 4 + j % 2 * 2 + j / 2 % 2

theorem permutation : (List.range 7).map relabel = [3,1,2,0,4,6,5] := by decide

-- Common denominator 10²⁷. Each interval is widened by 2.5·10⁻⁶.
def fits (i : Nat) : Bool :=
  let ids := rows[relabel i]?.getD []
  let r := proxy[i]?.getD 0
  let lo := (ids.map fun j => floors[j]?.getD 0).sum
  let hi := lo + ids.length
  ids.all (fun j => j < floors.length) &&
    decide (98*hi + 25*10^20 < 98002*r*10^14) &&
    decide (101998*r*10^14 + 25*10^20 < 102*lo)

theorem all_intervals : (List.range 7).all fits = true := by decide +kernel

/- The same quadratic inequality applies once per light label
and once more to the whole heavy row. -/
variable {I : Type}

def sum (is : List I) (f : I → R) : R :=
  match is with
  | [] => 0
  | i :: js => f i + sum js f

omit [LE R] [LT R] [LawfulOrderLT R] [IsLinearOrder R] [OrderedRing R] in
theorem linear (is : List I) (f g : I → R) (a b : R) :
    sum is (fun i => a*f i + b*g i) = a*sum is f + b*sum is g := by
  induction is <;> simp only [sum, *] <;> grind

theorem sum_mono (is : List I) (f g : I → R) (h : ∀ i, f i ≤ g i) :
    sum is f ≤ sum is g := by
  induction is with
  | nil => simp only [sum]; grind
  | cons i is ih =>
    have := h i
    simp only [sum]
    grind

theorem sos (is : List I) (f : I → R) :
    0 ≤ sum is (fun i => f i*f i) := by
  induction is with
  | nil => simp only [sum]; grind
  | cons i is ih =>
    have := nonnegative_square (f i)
    simp only [sum]
    grind

theorem cauchy_two (is : List I) (x y : I → R)
    (cap : sum is (fun i => x i*x i) ≤ 2) :
    sum is (fun i => x i*y i)*sum is (fun i => x i*y i) ≤
      2*sum is (fun i => y i*y i) := by
  let D := sum is (fun i => x i*y i)
  have h := sos is (fun i => D*x i - 2*y i)
  have eq : (fun i => (D*x i-2*y i)*(D*x i-2*y i)) =
      (fun i => (D*D)*(x i*x i)+1*((-4*D)*(x i*y i)+4*(y i*y i))) := by
    funext i
    grind
  rw [eq, linear, linear] at h
  have := mul_le_mul_of_nonneg_left cap (nonnegative_square D)
  unfold D at *
  grind

/-- x is the square root of the cost and y the square root
of the endpoint mass product for light cells of one label. -/
theorem label_energy {J : Type} (is : List I) (cells : I → List J)
    (x y : I → J → R) (U : R)
    (cap : ∀ i, sum (cells i) (fun j => x i j*x i j) ≤ 2)
    (mass : sum is (fun i => sum (cells i) (fun j => y i j*y i j)) = U*U) :
    sum is (fun i => sum (cells i) (fun j => x i j*y i j) *
        sum (cells i) (fun j => x i j*y i j)) ≤ 2*(U*U) := by
  have h := sum_mono is _ _ (fun i => cauchy_two (cells i) (x i) (y i) (cap i))
  have twice : ∀ f : I → R, sum is (fun i => 2*f i) = 2*sum is f := by
    intro f
    have e := linear is f f 2 0
    simpa only [Semiring.zero_mul, AddCommMonoid.add_zero] using e
  rw [twice, mass] at h
  exact h

/-- y contains the second factors after removing the heavy mass root.
The two parts of its energy are bounded by 2U² and U². -/
theorem heavy_energy (is : List I) (x y : I → R) {m e U H C : R}
    (hm : 0 ≤ m) (cap : sum is (fun i => x i*x i) ≤ 2)
    (parts : sum is (fun i => y i*y i) = H+C)
    (horizontal : H ≤ 2*(U*U)) (cross : C ≤ U*U)
    (root : e*e = m*(sum is (fun i => x i*y i)*sum is (fun i => x i*y i))) :
    e*e ≤ 6*m*(U*U) := by
  have h := cauchy_two is x y cap
  have bound : sum is (fun i => x i*y i)*sum is (fun i => x i*y i) ≤ 6*(U*U) := by grind
  have := mul_le_mul_of_nonneg_left bound hm
  grind

end AnchorScale
