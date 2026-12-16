import Std

/-! The selected-class inequalities in the concentration proof.
All square-root hypotheses are expressed by polynomial inequalities. -/
namespace PairScale
open Std Lean.Grind OrderedRing
variable {R : Type} [CommRing R] [LE R] [LT R] [LawfulOrderLT R]
  [IsLinearOrder R] [OrderedRing R]

theorem sq (x : R) : 0 ≤ x*x := by
  by_cases h : 0 ≤ x
  · exact mul_nonneg h h
  · have hn : x ≤ 0 := by grind
    exact mul_nonneg_of_nonpos_of_nonpos hn hn

theorem mono {a b c d : R} (a0 : 0 ≤ a) (b0 : 0 ≤ b)
    (ac : a ≤ c) (bd : b ≤ d) : a*b ≤ c*d := by
  have := mul_le_mul_of_nonneg_right ac b0
  have := mul_le_mul_of_nonneg_left bd (show 0 ≤ c by grind)
  grind

/-- Scale a crossing label by B. The heavy contacts contribute
at most one. The missing light contacts satisfy a matching bound. -/
theorem crossing {s f U : R} (s0 : 0 ≤ s) (f1 : f ≤ 1)
    (light : (s-f)*(s-f) ≤ 2*s*U)
    (small : 62500*U ≤ 9) : 50*s ≤ 51 := by
  by_cases bad : 51 < 50*s
  · have := mono (show 0 ≤ s-1 by grind) (show 0 ≤ s-1 by grind)
      (show s-1 ≤ s-f by grind) (show s-1 ≤ s-f by grind)
    have := mul_le_mul_of_nonneg_left small s0
    have := mul_pos (show 0 < 50*s-51 by grind) (show 0 < s-1 by grind)
    grind
  · grind

theorem single_crossing {s f U : R} (s0 : 0 ≤ s) (f1 : f ≤ 1)
    (light : (s-f)*(s-f) ≤ 2*s*U)
    (small : 10000*U ≤ 13) : 50*s ≤ 53 := by
  by_cases bad : 53 < 50*s
  · have := mono (show 0 ≤ s-1 by grind) (show 0 ≤ s-1 by grind)
      (show s-1 ≤ s-f by grind) (show s-1 ≤ s-f by grind)
    have := mul_le_mul_of_nonneg_left small s0
    have := mul_pos (show 0 < 50*s-53 by grind) (show 0 < s-1 by grind)
    grind
  · grind

/-- Charge inside-outside products from inside, outside-outside
products from both ends. Values are divided by B. -/
theorem product_charge {i o p q U : R} (total : i+o = U)
    (nn : 0 ≤ o) (inside : p ≤ 2*i) (outside : 2*q ≤ 2*o) :
    p+q ≤ 2*U ∧ (i = 0 → p+q ≤ U) := by grind

/-- Normalize both contact errors by sqrt U. For the first class
the product sum costs one unit and for the second at most two. -/
theorem contact_sum {e f a b : R} (first : e*e ≤ 2*a) (second : f*f ≤ 4*b) :
    (e+f)*(e+f) ≤ 6*(a+b) := by
  have := sq (2*e-f)
  grind

theorem contact_line {E H : R} (energy : E*E ≤ 6*(2-H)) :
    2*E + 3*H ≤ 8 := by
  have := sq (E-2)
  grind

theorem contact_charge {e f a b h k : R} (first : e*e ≤ 2*a)
    (second : f*f ≤ 4*b) (split : a+b+h+k ≤ 2) :
    2*(e+f)+3*(h+k) ≤ 8 := by
  have := contact_sum first second
  apply contact_line
  grind

/-- h is the horizontal fraction. Its square is charged against
the selected rows before bounding the remaining contacts. -/
theorem other_line {K h e : R} (energy : e*e ≤ K*K*(4-h*h)) :
    25*K*e + 10*K*h ≤ 50*K*K+4 := by
  have := sq (e-2*K)
  have := sq (5*K*h-4)
  grind

theorem other_first {h e : R} (energy : e*e ≤ 4-h*h) :
    25*e+10*h ≤ 54 := by
  have := other_line (K := 1) (h := h) (e := e) (by grind)
  grind

theorem other_second {h e : R} (energy : 50*(e*e) ≤ 101*(4-h*h)) :
    100*e+40*h ≤ 297 := by
  have := sq (40*e-114)
  have := sq (285*h-160)
  have := sq e
  grind

theorem combined {e f a b h k g j : R} (first : e*e ≤ 2*a)
    (second : f*f ≤ 4*b) (split : a+b+h+k ≤ 2)
    (one : g*g ≤ 4-h*h) (two : 50*(j*j) ≤ 101*(4-k*k)) :
    100*(e+f+g+j)+190*(h+k) ≤ 913 := by
  have := contact_charge first second split
  have := other_first one
  have := other_second two
  grind

/-- H denotes the sum of the two horizontal fractions, E all
normalized errors and D the heavy charge. Replace sqrt U by 3/250. -/
theorem scalar {D H E t : R}
    (cost : D ≤ H+t*E) (errors : 100*E+190*H ≤ 913)
    (nn : 0 ≤ E) (scale : 250*t ≤ 3) :
    100000*D ≤ 10956 + 97720*H := by
  have := mul_le_mul_of_nonneg_right scale nn
  grind

theorem scale_bound {t U : R} (root : t*t = U)
    (small : 62500*U ≤ 9) : 250*t ≤ 3 := by
  by_cases bad : 3 < 250*t
  · have := mul_pos (show 0 < 250*t-3 by grind) (show 0 < 250*t+3 by grind)
    grind
  · grind

/-- All constants are cleared, including the slope of the
horizontal term. Strict positivity is necessary before squaring. -/
theorem rejection {D H low rad gap : R}
    (scalarBound : 100000*D ≤ 10956+97720*H)
    (left : low ≤ D) (right : H*H ≤ rad)
    (defn : gap = 100000*low-10956)
    (pos : 0 < gap) (test : 97720*97720*rad < gap*gap) : False := by
  have bound : gap ≤ 97720*H := by grind
  have := mono (show 0 ≤ gap by grind) (show 0 ≤ gap by grind) bound bound
  grind

theorem excluded {e f a b h k g j t U D low rad : R}
    (first : e*e ≤ 2*a) (second : f*f ≤ 4*b)
    (split : a+b+h+k ≤ 2)
    (one : g*g ≤ 4-h*h) (two : 50*(j*j) ≤ 101*(4-k*k))
    (cost : D ≤ h+k+t*(e+f+g+j)) (nn : 0 ≤ e+f+g+j)
    (root : t*t = U) (small : 62500*U ≤ 9)
    (left : low ≤ D) (right : (h+k)*(h+k) ≤ rad)
    (pos : 10956 < 100000*low)
    (test : 97720*97720*rad < (100000*low-10956)*(100000*low-10956)) :
    False := by
  have estimate := scalar cost (combined first second split one two) nn (scale_bound root small)
  exact rejection estimate left right rfl (by grind) test

theorem other_energy {e h C P : R} (nn : 0 ≤ C)
    (spent : C+h*h ≤ 4) (cauchy : e*e ≤ C*P) (cap : 50*P ≤ 101) :
    50*(e*e) ≤ 101*(4-h*h) := by
  have := mul_le_mul_of_nonneg_left cap nn
  grind

theorem weighted_square {a b c d : R} :
    (a*c+b*d)*(a*c+b*d) ≤ (a*a+b*b)*(c*c+d*d) := by
  have := sq (a*d-b*c)
  grind

theorem horizontal {h k x y : R} (first : h*h ≤ x) (second : k*k ≤ y) :
    (h+k)*(h+k) ≤ 2*(x+y) := by
  have := sq (h-k)
  grind

theorem heavy_charge {a b U x y z P Q : R}
    (nn : 0 ≤ a) (mm : 0 ≤ b) (small : 0 ≤ U)
    (norm : a+b+U = 1) (row : P+x+z ≤ 2) (other : Q+y+z ≤ 2) :
    a*P+b*Q + (a*x+b*y+(1-U)*z) ≤ 2 := by
  have := mul_le_mul_of_nonneg_left row nn
  have := mul_le_mul_of_nonneg_left other mm
  have := congrArg (fun s => s*z) norm
  grind

theorem singleton_gap {a b c d e f : R}
    (a1 : a*a ≤ 2) (b1 : b*b ≤ 2) (c1 : c*c ≤ 2)
    (d1 : d*d ≤ 2) (e1 : 50*(e*e) ≤ 206) (f1 : 50*(f*f) ≤ 206) :
    a+b+c+d+e+f ≤ 10 := by
  have s : ∀ x : R, x*x ≤ 2 → 50*x ≤ 71 := by
    intro x h
    have := sq (50*x-71)
    grind
  have t : ∀ x : R, 50*(x*x) ≤ 206 → 100*x ≤ 203 := by
    intro x h
    have := sq (100*x-203)
    grind
  have := s a a1
  have := s b b1
  have := s c c1
  have := s d d1
  have := t e e1
  have := t f f1
  grind

theorem singleton_scale {t U : R} (root : t*t = U)
    (small : 10000*U ≤ 13) : 10000*t ≤ 361 := by
  have := sq (10000*t-361)
  grind

theorem small_member {a b U : R} (single : 13 < 10000*(1-a))
    (mass : a+b+U = 1) (small : 62500*U ≤ 9) : 1 < 900*b := by grind

/-- Feed the improved concentration estimates into the face argument.
All masses in this lemma use millionths. -/
theorem face_product {X Y V : R} (small : V ≤ 10)
    (p : 144-V < 2*X) (q : 144-V < Y) (s : 1300-V < X+Y) :
    67 < X ∧ 134 < Y ∧ 81941 < X*Y := by
  have := mul_pos (show 0 < X-67 by grind) (show 0 < Y-67 by grind)
  grind


/-- Division-free single-label replacement of f by f²/s.
The slack is s times the normalized charge before dividing by s. -/
theorem label_error {f s P e : R} (hf : 0 ≤ f) (hs : 0 < s)
    (hp : 0 ≤ P) (sub : f ≤ s) (loss : s*e = f*(s-f))
    (contact : (s-f)*(s-f) ≤ 2*s*P) : e*e ≤ 2*f*P := by
  have first := mul_le_mul_of_nonneg_left contact (sq f)
  have next := mul_le_mul_of_nonneg_right sub
    (mul_nonneg (mul_nonneg hf (show 0 ≤ s by grind)) hp)
  have eq := congrArg (fun x => x*x) loss
  by_cases bad : 2*f*P < e*e
  · have := mul_lt_mul_of_pos_left bad (mul_pos hs hs)
    grind
  · grind

/-- Sum per-label errors using the pairwise form of Cauchy's inequality. -/
theorem merge_errors {e g f a P Q : R}
    (nf : 0 ≤ f) (na : 0 ≤ a) (np : 0 ≤ P) (nq : 0 ≤ Q)
    (first : e*e ≤ 2*f*P) (next : g*g ≤ 2*a*Q) :
    (e+g)*(e+g) ≤ 2*(f+a)*(P+Q) := by
  have prod := mono (sq e) (sq g) first next
  have nn := mul_nonneg nf nq
  have mm := mul_nonneg na np
  have cross : e*g ≤ f*Q+a*P := by
    by_cases bad : f*Q+a*P < e*g
    · have := mul_pos (show 0 < e*g-(f*Q+a*P) by grind)
        (show 0 < e*g+(f*Q+a*P) by grind)
      have := sq (f*Q-a*P)
      grind
    · grind
  grind

variable {I : Type}
def total (is : List I) (f : I → R) : R :=
  match is with
  | [] => 0
  | i :: js => f i + total js f

theorem positive (is : List I) (f : I → R) (nn : ∀ i, 0 ≤ f i) :
    0 ≤ total is f := by
  induction is with
  | nil => simp only [total]; grind
  | cons i js ih =>
    have := nn i
    simp only [total]
    grind

theorem contact_errors (is : List I) (f P e : I → R)
    (nf : ∀ i, 0 ≤ f i) (np : ∀ i, 0 ≤ P i)
    (loss : ∀ i, e i*e i ≤ 2*f i*P i) :
    total is e*total is e ≤ 2*total is f*total is P := by
  induction is with
  | nil => simp only [total]; grind
  | cons i js ih =>
    simp only [total]
    exact merge_errors (nf i) (positive js f nf) (np i) (positive js P np) (loss i) ih

theorem weighted_degree (is : List I) (m neighbors : I → R)
    (B : R) (nn : ∀ i, 0 ≤ m i) (cap : ∀ i, neighbors i ≤ 2*B) :
    total is (fun i => m i*neighbors i) ≤ 2*B*total is m := by
  induction is with
  | nil => simp only [total]; grind
  | cons i js ih =>
    have := mul_le_mul_of_nonneg_left (cap i) (nn i)
    simp only [total]
    grind

end PairScale
