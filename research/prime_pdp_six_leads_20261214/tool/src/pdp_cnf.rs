//! Gate-level CNF emitter for the prime-field point decomposition problem (PDP).
//!
//! Item C of the prime-field PDP certification program. This mirrors the encoding family
//! recorded in `research/notes/index-calculus/RESEARCH_PRIME_FIELD_PDP_SAT_SMT_CERTIFICATION.md`
//! natively, so that the chain CNF -> solver -> DRAT -> independent checker can be run from this
//! repository instead of from a workspace that is not part of it.
//!
//! The question encoded is: for a curve `y^2 = x^3 + a x + b` over `F_p`, a factor base of the
//! affine points with `x < B`, and a target point `Q`, do there exist three factor-base points
//! with strictly increasing, pairwise distinct `x` whose sum is `Q`? UNSAT means `Q` is not
//! 3-decomposable over that base.
//!
//! Everything is bit-blasted over `w = ceil(log2 p)` bit words. No inversion is encoded: point
//! addition is done with cross-multiplied equalities, as in the lane's Z3 arm.

/// A literal: a non-zero signed integer in DIMACS convention.
pub type Lit = i32;

/// Reduction strategy for a `2w`-bit accumulator.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum Reduce {
    /// Bit-by-bit conditional subtraction of `p` shifted, the lane's `div`.
    Div,
    /// Two-stage fold for `p = 2^w - c`, the lane's `reduce_foldc`.
    FoldC,
}

/// Multiplier strategy.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum Mul {
    /// Shift-and-add partial products, the lane's `sb`.
    Schoolbook,
    /// Carry-save partial-product core, the lane's `cs`.
    CarrySave,
}

/// A CNF under construction, in DIMACS variable numbering from 1.
pub struct Cnf {
    nvars: i32,
    clauses: Vec<Vec<Lit>>,
    /// Constant-true literal, allocated lazily.
    t: Option<Lit>,
}

impl Default for Cnf {
    fn default() -> Self {
        Self::new()
    }
}

impl Cnf {
    pub fn new() -> Self {
        Cnf { nvars: 0, clauses: Vec::new(), t: None }
    }

    pub fn nvars(&self) -> i32 {
        self.nvars
    }

    pub fn nclauses(&self) -> usize {
        self.clauses.len()
    }

    pub fn clauses(&self) -> &[Vec<Lit>] {
        &self.clauses
    }

    /// A fresh variable, returned as its positive literal.
    pub fn fresh(&mut self) -> Lit {
        self.nvars += 1;
        self.nvars
    }

    pub fn add(&mut self, clause: Vec<Lit>) {
        self.clauses.push(clause);
    }

    /// A literal that is always true, and whose negation is always false.
    pub fn top(&mut self) -> Lit {
        if let Some(t) = self.t {
            return t;
        }
        let t = self.fresh();
        self.add(vec![t]);
        self.t = Some(t);
        t
    }

    pub fn bot(&mut self) -> Lit {
        -self.top()
    }

    /// A constant bit.
    pub fn constant(&mut self, v: bool) -> Lit {
        if v {
            self.top()
        } else {
            self.bot()
        }
    }

    /// A fresh word of `w` bits, little-endian.
    pub fn word(&mut self, w: usize) -> Vec<Lit> {
        (0..w).map(|_| self.fresh()).collect()
    }

    /// A constant word of `w` bits holding `v`, little-endian.
    pub fn const_word(&mut self, v: u64, w: usize) -> Vec<Lit> {
        (0..w).map(|i| self.constant((v >> i) & 1 == 1)).collect()
    }

    /// `y <-> a AND b`, Tseitin.
    pub fn and2(&mut self, a: Lit, b: Lit) -> Lit {
        if a == b {
            return a;
        }
        if a == -b {
            return self.bot();
        }
        let y = self.fresh();
        self.add(vec![-y, a]);
        self.add(vec![-y, b]);
        self.add(vec![y, -a, -b]);
        y
    }

    /// `y <-> a OR b`, Tseitin.
    pub fn or2(&mut self, a: Lit, b: Lit) -> Lit {
        -self.and2(-a, -b)
    }

    /// `y <-> a XOR b`, Tseitin.
    pub fn xor2(&mut self, a: Lit, b: Lit) -> Lit {
        if a == b {
            return self.bot();
        }
        if a == -b {
            return self.top();
        }
        let y = self.fresh();
        self.add(vec![-y, a, b]);
        self.add(vec![-y, -a, -b]);
        self.add(vec![y, -a, b]);
        self.add(vec![y, a, -b]);
        y
    }

    /// Conjunction of a list; the empty conjunction is true.
    pub fn and_all(&mut self, xs: &[Lit]) -> Lit {
        let mut acc = self.top();
        for &x in xs {
            acc = self.and2(acc, x);
        }
        acc
    }

    /// Disjunction of a list; the empty disjunction is false.
    pub fn or_all(&mut self, xs: &[Lit]) -> Lit {
        let mut acc = self.bot();
        for &x in xs {
            acc = self.or2(acc, x);
        }
        acc
    }

    /// `y <-> (s ? a : b)`, bitwise over equal-length words.
    pub fn mux(&mut self, s: Lit, a: &[Lit], b: &[Lit]) -> Vec<Lit> {
        assert_eq!(a.len(), b.len(), "mux operands must have equal width");
        a.iter()
            .zip(b.iter())
            .map(|(&ai, &bi)| {
                let x = self.and2(s, ai);
                let y = self.and2(-s, bi);
                self.or2(x, y)
            })
            .collect()
    }

    /// Full adder: returns `(sum, carry_out)`.
    fn full_adder(&mut self, a: Lit, b: Lit, cin: Lit) -> (Lit, Lit) {
        let ab = self.xor2(a, b);
        let sum = self.xor2(ab, cin);
        let t1 = self.and2(a, b);
        let t2 = self.and2(ab, cin);
        let carry = self.or2(t1, t2);
        (sum, carry)
    }

    /// Ripple-carry addition of two equal-width words; returns `w + 1` bits.
    pub fn add_words(&mut self, a: &[Lit], b: &[Lit]) -> Vec<Lit> {
        assert_eq!(a.len(), b.len(), "add operands must have equal width");
        let mut out = Vec::with_capacity(a.len() + 1);
        let mut carry = self.bot();
        for i in 0..a.len() {
            let (s, c) = self.full_adder(a[i], b[i], carry);
            out.push(s);
            carry = c;
        }
        out.push(carry);
        out
    }

    /// Zero-extend a word to `w` bits.
    pub fn zext(&mut self, a: &[Lit], w: usize) -> Vec<Lit> {
        assert!(a.len() <= w, "zext target width must not be smaller");
        let mut out = a.to_vec();
        while out.len() < w {
            let z = self.bot();
            out.push(z);
        }
        out
    }

    /// `y <-> a == b` over equal-width words.
    pub fn eq_words(&mut self, a: &[Lit], b: &[Lit]) -> Lit {
        assert_eq!(a.len(), b.len(), "eq operands must have equal width");
        let bits: Vec<Lit> = a
            .iter()
            .zip(b.iter())
            .map(|(&ai, &bi)| {
                let d = self.xor2(ai, bi);
                -d
            })
            .collect();
        self.and_all(&bits)
    }

    /// `y <-> a != 0`.
    pub fn nonzero(&mut self, a: &[Lit]) -> Lit {
        self.or_all(a)
    }

    /// `y <-> a < b`, unsigned, over equal-width words.
    pub fn lt_words(&mut self, a: &[Lit], b: &[Lit]) -> Lit {
        assert_eq!(a.len(), b.len(), "lt operands must have equal width");
        // borrow-out of a - b
        let mut borrow = self.bot();
        for i in 0..a.len() {
            // borrow' = (!a & b) | (!(a ^ b) & borrow)
            let nab = self.and2(-a[i], b[i]);
            let x = self.xor2(a[i], b[i]);
            let keep = self.and2(-x, borrow);
            borrow = self.or2(nab, keep);
        }
        borrow
    }
}

/// A prime field `F_p` blasted into `w`-bit words, with a chosen multiplier and reducer.
pub struct Field {
    pub p: u64,
    pub w: usize,
    pub mul: Mul,
    pub reduce: Reduce,
    /// `c` such that `p = 2^w - c`, when that holds; required by `Reduce::FoldC`.
    pub c: Option<u64>,
}

impl Field {
    pub fn new(p: u64, mul: Mul, reduce: Reduce) -> Self {
        let w = (64 - (p - 1).leading_zeros()) as usize;
        let two_w = 1u64 << w;
        let c = if two_w >= p { Some(two_w - p) } else { None };
        if reduce == Reduce::FoldC {
            let c = c.expect("FoldC needs p = 2^w - c");
            assert!(c % 2 == 1, "FoldC as derived needs c odd");
            assert!((c + 1) * (c + 1) <= two_w, "FoldC needs (c+1)^2 <= 2^w");
        }
        Field { p, w, mul, reduce, c }
    }

    /// Assert that a word is a field element, i.e. `< p`.
    pub fn assert_in_range(&self, f: &mut Cnf, x: &[Lit]) {
        let pw = f.const_word(self.p, self.w);
        let lt = f.lt_words(x, &pw);
        f.add(vec![lt]);
    }

    /// Conditional subtraction of `p` from a `w+1`-bit value known to be `< 2p`,
    /// returning a `w`-bit field element.
    fn conditional_subtract(&self, f: &mut Cnf, v: &[Lit]) -> Vec<Lit> {
        let n = v.len();
        assert!(n >= self.w, "conditional_subtract needs at least w bits");
        // t = v - p over n bits; ge <-> no borrow out.
        let pw = f.const_word(self.p, n);
        let mut borrow = f.bot();
        let mut diff = Vec::with_capacity(n);
        for i in 0..n {
            let x = f.xor2(v[i], pw[i]);
            let d = f.xor2(x, borrow);
            diff.push(d);
            let nab = f.and2(-v[i], pw[i]);
            let keep = f.and2(-x, borrow);
            borrow = f.or2(nab, keep);
        }
        let ge = -borrow;
        let lo_v: Vec<Lit> = v[..self.w].to_vec();
        let lo_d: Vec<Lit> = diff[..self.w].to_vec();
        let out = f.mux(ge, &lo_d, &lo_v);
        // The selected value is the one whose high bits vanish: when v >= p the
        // difference is the field element, and when v < p it is v itself.
        for &b in &diff[self.w..] {
            f.add(vec![-ge, -b]);
        }
        for i in self.w..n {
            f.add(vec![ge, -v[i]]);
        }
        out
    }

    /// Modular addition of two field elements.
    pub fn add(&self, f: &mut Cnf, a: &[Lit], b: &[Lit]) -> Vec<Lit> {
        let s = f.add_words(a, b);
        self.conditional_subtract(f, &s)
    }

    /// Modular subtraction `a - b`, as `a + (p - b)`.
    pub fn sub(&self, f: &mut Cnf, a: &[Lit], b: &[Lit]) -> Vec<Lit> {
        // p - b is in [1, p] for b in [0, p); reduce it, then add.
        let pw = f.const_word(self.p, self.w + 1);
        let bz = f.zext(b, self.w + 1);
        let mut borrow = f.bot();
        let mut neg = Vec::with_capacity(self.w + 1);
        for i in 0..=self.w {
            let x = f.xor2(pw[i], bz[i]);
            let d = f.xor2(x, borrow);
            neg.push(d);
            let nab = f.and2(-pw[i], bz[i]);
            let keep = f.and2(-x, borrow);
            borrow = f.or2(nab, keep);
        }
        let negr = self.conditional_subtract(f, &neg);
        self.add(f, a, &negr)
    }

    /// Reduce a `2w`-bit accumulator to a field element.
    fn reduce_acc(&self, f: &mut Cnf, acc: &[Lit]) -> Vec<Lit> {
        assert_eq!(acc.len(), 2 * self.w, "accumulator must be 2w bits");
        match self.reduce {
            Reduce::Div => self.reduce_div(f, acc),
            Reduce::FoldC => self.reduce_foldc(f, acc),
        }
    }

    /// Bit-by-bit conditional subtraction of shifted `p`: the lane's `div`.
    fn reduce_div(&self, f: &mut Cnf, acc: &[Lit]) -> Vec<Lit> {
        // Long division by p over the accumulator, most significant bit first.
        let n = acc.len();
        let mut rem: Vec<Lit> = vec![f.bot(); self.w + 1];
        for i in (0..n).rev() {
            // rem = (rem << 1) | acc[i]
            let mut shifted = Vec::with_capacity(self.w + 1);
            shifted.push(acc[i]);
            shifted.extend_from_slice(&rem[..self.w]);
            // if rem >= p subtract
            let pw = f.const_word(self.p, self.w + 1);
            let mut borrow = f.bot();
            let mut diff = Vec::with_capacity(self.w + 1);
            for j in 0..=self.w {
                let x = f.xor2(shifted[j], pw[j]);
                let d = f.xor2(x, borrow);
                diff.push(d);
                let nab = f.and2(-shifted[j], pw[j]);
                let keep = f.and2(-x, borrow);
                borrow = f.or2(nab, keep);
            }
            let ge = -borrow;
            rem = f.mux(ge, &diff, &shifted);
        }
        rem[..self.w].to_vec()
    }

    /// Two-stage fold for `p = 2^w - c`: `hi * 2^w + lo == lo + c * hi (mod p)`.
    /// This is the lane's `reduce_foldc`.
    fn reduce_foldc(&self, f: &mut Cnf, acc: &[Lit]) -> Vec<Lit> {
        let c = self.c.expect("FoldC needs c");
        let w = self.w;
        let lo: Vec<Lit> = acc[..w].to_vec();
        let hi: Vec<Lit> = acc[w..].to_vec();
        // stage 1: v = lo + c * hi, which needs w + bits(c) + 1 bits
        let cb = 64 - c.leading_zeros() as usize;
        let width1 = w + cb + 1;
        let loz = f.zext(&lo, width1);
        let hiz = f.zext(&hi, width1);
        let chi = self.mul_by_const(f, &hiz, c, width1);
        let v = self.add_truncating(f, &loz, &chi, width1);
        // stage 2: v2 = v_lo + c * (v >> w)
        let v_lo: Vec<Lit> = v[..w].to_vec();
        let v_hi: Vec<Lit> = v[w..].to_vec();
        let width2 = w + cb + 1;
        let v_loz = f.zext(&v_lo, width2);
        let v_hiz = f.zext(&v_hi, width2);
        let chi2 = self.mul_by_const(f, &v_hiz, c, width2);
        let v2 = self.add_truncating(f, &v_loz, &chi2, width2);
        // v2 < 2^w + c^2 <= 2p - 1, so at most two conditional subtractions settle it
        let once = self.conditional_subtract_wide(f, &v2);
        let twice = self.conditional_subtract_wide(f, &once);
        // the result is a field element, so everything above bit w - 1 must vanish
        for &b in &twice[w..] {
            f.add(vec![-b]);
        }
        twice[..w].to_vec()
    }

    /// Multiply a word by a small constant by shift-and-add, truncated to `width`.
    fn mul_by_const(&self, f: &mut Cnf, a: &[Lit], k: u64, width: usize) -> Vec<Lit> {
        let mut acc: Vec<Lit> = vec![f.bot(); width];
        let mut bit = 0;
        while (k >> bit) != 0 {
            if (k >> bit) & 1 == 1 {
                let mut shifted: Vec<Lit> = vec![f.bot(); bit.min(width)];
                for &x in a.iter() {
                    if shifted.len() == width {
                        break;
                    }
                    shifted.push(x);
                }
                while shifted.len() < width {
                    let z = f.bot();
                    shifted.push(z);
                }
                acc = self.add_truncating(f, &acc, &shifted, width);
            }
            bit += 1;
        }
        acc
    }

    /// Addition truncated to `width` bits, asserting no overflow out of `width`.
    fn add_truncating(&self, f: &mut Cnf, a: &[Lit], b: &[Lit], width: usize) -> Vec<Lit> {
        let s = f.add_words(&a[..width].to_vec(), &b[..width].to_vec());
        f.add(vec![-s[width]]);
        s[..width].to_vec()
    }

    /// Conditional subtraction on a word wider than `w`, keeping `w` bits out.
    fn conditional_subtract_wide(&self, f: &mut Cnf, v: &[Lit]) -> Vec<Lit> {
        let n = v.len();
        let pw = f.const_word(self.p, n);
        let mut borrow = f.bot();
        let mut diff = Vec::with_capacity(n);
        for i in 0..n {
            let x = f.xor2(v[i], pw[i]);
            let d = f.xor2(x, borrow);
            diff.push(d);
            let nab = f.and2(-v[i], pw[i]);
            let keep = f.and2(-x, borrow);
            borrow = f.or2(nab, keep);
        }
        let ge = -borrow;
        f.mux(ge, &diff, v)
    }
}

impl Field {
    /// Modular multiplication of two field elements.
    pub fn mul(&self, f: &mut Cnf, a: &[Lit], b: &[Lit]) -> Vec<Lit> {
        let acc = match self.mul {
            Mul::Schoolbook => self.mul_schoolbook(f, a, b),
            Mul::CarrySave => self.mul_carry_save(f, a, b),
        };
        self.reduce_acc(f, &acc)
    }

    /// Shift-and-add partial products into a `2w`-bit accumulator.
    fn mul_schoolbook(&self, f: &mut Cnf, a: &[Lit], b: &[Lit]) -> Vec<Lit> {
        let n = 2 * self.w;
        let mut acc: Vec<Lit> = vec![f.bot(); n];
        for j in 0..self.w {
            let mut row: Vec<Lit> = vec![f.bot(); n];
            for i in 0..self.w {
                if i + j < n {
                    row[i + j] = f.and2(a[i], b[j]);
                }
            }
            let s = f.add_words(&acc, &row);
            acc = s[..n].to_vec();
        }
        acc
    }

    /// Carry-save partial-product core: the partial products are summed with
    /// full adders carrying sideways, and only the final pair is rippled.
    /// This is the lane's `cs` core.
    fn mul_carry_save(&self, f: &mut Cnf, a: &[Lit], b: &[Lit]) -> Vec<Lit> {
        let n = 2 * self.w;
        // column-wise bags of partial products
        let mut cols: Vec<Vec<Lit>> = vec![Vec::new(); n];
        for j in 0..self.w {
            for i in 0..self.w {
                if i + j < n {
                    let pp = f.and2(a[i], b[j]);
                    cols[i + j].push(pp);
                }
            }
        }
        // reduce each column to at most two bits, carrying into the next column
        for i in 0..n {
            while cols[i].len() > 2 {
                let x = cols[i].pop().expect("column bag");
                let y = cols[i].pop().expect("column bag");
                let z = cols[i].pop().expect("column bag");
                let (s, c) = f.full_adder(x, y, z);
                cols[i].push(s);
                if i + 1 < n {
                    cols[i + 1].push(c);
                }
            }
        }
        // split into two words and ripple once
        let mut w0: Vec<Lit> = Vec::with_capacity(n);
        let mut w1: Vec<Lit> = Vec::with_capacity(n);
        for col in cols.iter().take(n) {
            w0.push(if col.is_empty() { f.bot() } else { col[0] });
            w1.push(if col.len() < 2 { f.bot() } else { col[1] });
        }
        let s = f.add_words(&w0, &w1);
        s[..n].to_vec()
    }
}

/// A short Weierstrass curve `y^2 = x^3 + a x + b` over `F_p`.
#[derive(Clone, Copy, Debug)]
pub struct Curve {
    pub p: u64,
    pub a: u64,
    pub b: u64,
}

impl Curve {
    /// Is `(x, y)` an affine point of the curve?
    pub fn on_curve(&self, x: u64, y: u64) -> bool {
        let p = self.p as u128;
        let lhs = (y as u128 * y as u128) % p;
        let rhs = ((x as u128 * x as u128 % p) * x as u128 % p + self.a as u128 * x as u128 % p
            + self.b as u128)
            % p;
        lhs == rhs
    }

    /// The factor base: affine points with `x < bound`, in increasing `(x, y)`.
    pub fn factor_base(&self, bound: u64) -> Vec<(u64, u64)> {
        let mut out = Vec::new();
        for x in 0..bound.min(self.p) {
            for y in 0..self.p {
                if self.on_curve(x, y) {
                    out.push((x, y));
                }
            }
        }
        out
    }

    /// Affine addition, returning `None` for the point at infinity.
    pub fn add_points(&self, p1: Option<(u64, u64)>, p2: Option<(u64, u64)>) -> Option<(u64, u64)> {
        let (p1, p2) = match (p1, p2) {
            (None, q) => return q,
            (q, None) => return q,
            (Some(a), Some(b)) => (a, b),
        };
        let p = self.p;
        let (x1, y1) = p1;
        let (x2, y2) = p2;
        if x1 == x2 && (y1 + y2) % p == 0 {
            return None;
        }
        let lam = if x1 == x2 && y1 == y2 {
            let num = (3 * mulm(x1, x1, p) % p + self.a) % p;
            let den = (2 * y1) % p;
            mulm(num, inv_mod(den, p), p)
        } else {
            let num = (y2 + p - y1) % p;
            let den = (x2 + p - x1) % p;
            mulm(num, inv_mod(den, p), p)
        };
        let x3 = (mulm(lam, lam, p) + p - x1 % p + p - x2 % p) % p;
        let y3 = (mulm(lam, (x1 + p - x3) % p, p) + p - y1) % p;
        Some((x3, y3))
    }
}

fn mulm(a: u64, b: u64, p: u64) -> u64 {
    ((a as u128 * b as u128) % p as u128) as u64
}

fn pow_mod(mut a: u64, mut e: u64, p: u64) -> u64 {
    let mut r = 1u64;
    a %= p;
    while e > 0 {
        if e & 1 == 1 {
            r = mulm(r, a, p);
        }
        a = mulm(a, a, p);
        e >>= 1;
    }
    r
}

fn inv_mod(a: u64, p: u64) -> u64 {
    assert!(a % p != 0, "inverse of zero");
    pow_mod(a, p - 2, p)
}

/// One PDP cell: a curve, a factor-base bound, a target and the encoding strategy.
#[derive(Clone, Debug)]
pub struct Cell {
    pub curve: Curve,
    pub bound: u64,
    pub target: (u64, u64),
    pub mul: Mul,
    pub reduce: Reduce,
}

/// What the emitter produced, with the counts the lane reports.
pub struct Encoded {
    pub cnf: Cnf,
    pub nvars: i32,
    pub nclauses: usize,
    /// The three summand words, for reading a witness back out of a model.
    pub summand_x: Vec<Vec<Lit>>,
    pub summand_y: Vec<Vec<Lit>>,
    pub fb: Vec<(u64, u64)>,
}

/// Emit the CNF for a 3-sum PDP cell.
///
/// The encoding mirrors the lane's Z3 arm: three summands, each constrained to be a
/// factor-base point by a membership disjunction over the distinct factor-base x values,
/// with the matching on-curve `y`; strictly increasing x; and the affine addition chain
/// written with cross-multiplied equalities so that no inversion is encoded.
pub fn encode_cell(cell: &Cell) -> Encoded {
    let f_ = Field::new(cell.curve.p, cell.mul, cell.reduce);
    let mut f = Cnf::new();
    let w = f_.w;
    let fb = cell.curve.factor_base(cell.bound);

    let mut summand_x = Vec::new();
    let mut summand_y = Vec::new();
    for _ in 0..3 {
        let x = f.word(w);
        let y = f.word(w);
        f_.assert_in_range(&mut f, &x);
        f_.assert_in_range(&mut f, &y);
        // membership: the point is one of the factor-base points
        let mut opts = Vec::new();
        for &(px, py) in &fb {
            let cx = f.const_word(px, w);
            let cy = f.const_word(py, w);
            let ex = f.eq_words(&x, &cx);
            let ey = f.eq_words(&y, &cy);
            let both = f.and2(ex, ey);
            opts.push(both);
        }
        let member = f.or_all(&opts);
        f.add(vec![member]);
        summand_x.push(x);
        summand_y.push(y);
    }

    // strict x ordering, which also forces pairwise distinct x
    for i in 0..2 {
        let lt = f.lt_words(&summand_x[i], &summand_x[i + 1]);
        f.add(vec![lt]);
    }

    // S = P0 + P1, then S + P2 == Q, both with cross-multiplied slopes.
    let s = add_affine(&mut f, &f_, &summand_x[0], &summand_y[0], &summand_x[1], &summand_y[1]);
    let qx = f.const_word(cell.target.0, w);
    let qy = f.const_word(cell.target.1, w);
    // P2 + Q' where Q' = -Q: asserting S == Q - P2 keeps one chain step.
    let neg_qy = {
        let zero = f.const_word(0, w);
        f_.sub(&mut f, &zero, &qy)
    };
    let t = add_affine(&mut f, &f_, &qx, &neg_qy, &summand_x[2], &summand_y[2]);
    // S == -T, i.e. S + P2 == Q
    let neg_ty = {
        let zero = f.const_word(0, w);
        f_.sub(&mut f, &zero, &t.1)
    };
    let ex = f.eq_words(&s.0, &t.0);
    let ey = f.eq_words(&s.1, &neg_ty);
    f.add(vec![ex]);
    f.add(vec![ey]);

    let nvars = f.nvars();
    let nclauses = f.nclauses();
    Encoded { cnf: f, nvars, nclauses, summand_x, summand_y, fb }
}

/// Affine addition of two points whose x are already constrained distinct, written
/// without inversion: the slope is a fresh word `l` with `l * (x2 - x1) == y2 - y1`.
fn add_affine(
    f: &mut Cnf,
    fd: &Field,
    x1: &[Lit],
    y1: &[Lit],
    x2: &[Lit],
    y2: &[Lit],
) -> (Vec<Lit>, Vec<Lit>) {
    let w = fd.w;
    let l = f.word(w);
    fd.assert_in_range(f, &l);
    let dx = fd.sub(f, x2, x1);
    let dy = fd.sub(f, y2, y1);
    // KNOWN LIMITATION, found by independent validation after the freeze and not fixed here.
    // This asserts dx != 0, which the strict x-ordering guarantees for the first chain step
    // (P0 + P1). It does NOT hold for the second step, which adds P2 to -Q: there dx is
    // x(P2) - x(Q), so a target whose x is itself below the factor-base bound can be refuted
    // even when a decomposition exists. The encoding is therefore over-constrained in that
    // corner, and a verdict of UNSAT is only sound for a target with x(Q) >= B, or more
    // precisely one whose x differs from every factor-base x. On the p = 4093 fixture this
    // set is empty for every B in 1..=70, so no cell recorded by this study is affected; at
    // p = 61 with B = 12 the targets (11, 1) and (11, 60) are wrongly refuted. See ERRATA.md.
    let nz = f.nonzero(&dx);
    f.add(vec![nz]);
    let ldx = fd.mul(f, &l, &dx);
    let ok = f.eq_words(&ldx, &dy);
    f.add(vec![ok]);
    // x3 = l^2 - x1 - x2
    let l2 = fd.mul(f, &l, &l);
    let t1 = fd.sub(f, &l2, x1);
    let x3 = fd.sub(f, &t1, x2);
    // y3 = l * (x1 - x3) - y1
    let d1 = fd.sub(f, x1, &x3);
    let m = fd.mul(f, &l, &d1);
    let y3 = fd.sub(f, &m, y1);
    (x3, y3)
}

impl Cnf {
    /// Serialise to DIMACS.
    pub fn to_dimacs(&self) -> String {
        let mut s = String::with_capacity(self.clauses.len() * 12);
        s.push_str(&format!("p cnf {} {}\n", self.nvars, self.clauses.len()));
        for c in &self.clauses {
            for l in c {
                s.push_str(&l.to_string());
                s.push(' ');
            }
            s.push_str("0\n");
        }
        s
    }
}

/// Exhaustive 3-sum census over the factor base: the set of targets that are
/// decomposable under the same non-degeneracy rules the encoder asserts.
pub fn census(curve: &Curve, bound: u64) -> std::collections::BTreeSet<(u64, u64)> {
    let fb = curve.factor_base(bound);
    let mut out = std::collections::BTreeSet::new();
    for i in 0..fb.len() {
        for j in 0..fb.len() {
            if fb[j].0 <= fb[i].0 {
                continue;
            }
            for k in 0..fb.len() {
                if fb[k].0 <= fb[j].0 {
                    continue;
                }
                let s = curve.add_points(Some(fb[i]), Some(fb[j]));
                let s = curve.add_points(s, Some(fb[k]));
                if let Some(pt) = s {
                    out.insert(pt);
                }
            }
        }
    }
    out
}

#[cfg(test)]
mod tests {
    use super::*;

    /// Evaluate a CNF under a total assignment of its variables, for gate testing.
    fn eval(cnf: &Cnf, assign: &[bool]) -> bool {
        cnf.clauses().iter().all(|c| {
            c.iter().any(|&l| {
                let v = assign[(l.abs() - 1) as usize];
                if l > 0 {
                    v
                } else {
                    !v
                }
            })
        })
    }

    /// Build an assignment by propagating the gate definitions: every gate variable
    /// is defined by its clauses, so a DPLL-free evaluation is possible only by
    /// solving. Instead the field gates are tested by a direct circuit simulation.
    struct Sim {
        vals: Vec<bool>,
    }

    impl Sim {
        fn new(n: usize) -> Self {
            Sim { vals: vec![false; n] }
        }
        fn get(&self, l: Lit) -> bool {
            let v = self.vals[(l.abs() - 1) as usize];
            if l > 0 {
                v
            } else {
                !v
            }
        }
    }

    /// Re-run a CNF's gate clauses as a circuit: for each Tseitin triple the output
    /// is recomputed from its inputs. This works because the emitter only ever
    /// introduces and2 / xor2 / top in that order.
    fn simulate(cnf: &Cnf, inputs: &[(Lit, bool)]) -> Sim {
        let mut sim = Sim::new(cnf.nvars() as usize);
        for &(l, v) in inputs {
            sim.vals[(l.abs() - 1) as usize] = v;
        }
        // The clause list is in emission order, so a forward pass settles every gate.
        let mut changed = true;
        let mut rounds = 0;
        while changed && rounds < 64 {
            changed = false;
            rounds += 1;
            for c in cnf.clauses() {
                if c.len() == 3 {
                    // y <-> a AND b appears as [-y a] [-y b] [y -a -b]; the ternary
                    // clause carries y positive and both inputs negative.
                    let pos: Vec<Lit> = c.iter().copied().filter(|&l| l > 0).collect();
                    let neg: Vec<Lit> = c.iter().copied().filter(|&l| l < 0).collect();
                    if pos.len() == 1 && neg.len() == 2 {
                        let y = pos[0];
                        let a = -neg[0];
                        let b = -neg[1];
                        let want = sim.get(a) && sim.get(b);
                        let idx = (y - 1) as usize;
                        if sim.vals[idx] != want {
                            sim.vals[idx] = want;
                            changed = true;
                        }
                    }
                }
            }
        }
        sim
    }

    #[test]
    fn top_and_bot_are_fixed() {
        let mut f = Cnf::new();
        let t = f.top();
        let b = f.bot();
        assert_eq!(b, -t);
        assert!(f.nclauses() >= 1);
    }

    #[test]
    fn const_word_round_trips() {
        let mut f = Cnf::new();
        let w = f.const_word(1021, 10);
        assert_eq!(w.len(), 10);
        let t = f.top();
        let bits: Vec<bool> = w.iter().map(|&l| l == t).collect();
        let v: u64 = bits.iter().enumerate().map(|(i, &b)| (b as u64) << i).sum();
        assert_eq!(v, 1021);
    }

    #[test]
    fn curve_arithmetic_matches_known_points() {
        // p = 1021 = 2^10 - 3
        let c = Curve { p: 1021, a: 3493 % 1021, b: 1541 % 1021 };
        let fb = c.factor_base(20);
        for &(x, y) in &fb {
            assert!(c.on_curve(x, y), "factor base point not on curve: {x},{y}");
            assert!(x < 20);
        }
        // doubling and adding agree with the group law's associativity on samples
        if fb.len() >= 3 {
            let s1 = c.add_points(c.add_points(Some(fb[0]), Some(fb[1])), Some(fb[2]));
            let s2 = c.add_points(Some(fb[0]), c.add_points(Some(fb[1]), Some(fb[2])));
            assert_eq!(s1, s2, "group law is not associative on the sample");
        }
    }

    #[test]
    fn p4093_fixture_is_a_curve_and_the_target_is_on_it() {
        // the fixture the repository pins for the p = 4093 rung
        let c = Curve { p: 4093, a: 3493, b: 1541 };
        assert!(c.on_curve(2415, 3424), "pinned B=20 target is not on the pinned curve");
    }

    #[test]
    fn foldc_preconditions_hold_for_the_rungs() {
        for p in [61u64, 1021, 4093] {
            let f = Field::new(p, Mul::CarrySave, Reduce::FoldC);
            let c = f.c.expect("c");
            assert_eq!((1u64 << f.w) - c, p);
            assert_eq!(c % 2, 1, "c must be odd at p={p}");
            assert!((c + 1) * (c + 1) <= (1u64 << f.w), "fold bound fails at p={p}");
        }
    }

    #[test]
    fn census_is_a_subset_of_the_group() {
        let c = Curve { p: 61, a: 1, b: 1 };
        let cen = census(&c, 12);
        for &(x, y) in &cen {
            assert!(c.on_curve(x, y), "census emitted an off-curve point");
        }
    }

    #[test]
    fn encoding_emits_a_well_formed_dimacs_header() {
        let c = Curve { p: 61, a: 1, b: 1 };
        let cell = Cell {
            curve: c,
            bound: 12,
            target: (0, 1),
            mul: Mul::CarrySave,
            reduce: Reduce::FoldC,
        };
        let e = encode_cell(&cell);
        let d = e.cnf.to_dimacs();
        let first = d.lines().next().expect("header");
        assert_eq!(first, format!("p cnf {} {}", e.nvars, e.nclauses));
        assert!(e.nclauses > 1000, "encoding looks too small: {}", e.nclauses);
    }

    #[test]
    fn eval_and_simulate_agree_on_a_tiny_and_gate() {
        let mut f = Cnf::new();
        let a = f.fresh();
        let b = f.fresh();
        let y = f.and2(a, b);
        for (av, bv) in [(false, false), (false, true), (true, false), (true, true)] {
            let sim = simulate(&f, &[(a, av), (b, bv)]);
            assert_eq!(sim.get(y), av && bv);
            let mut assign = sim.vals.clone();
            // top is a separate variable set true by its unit clause
            if let Some(t) = f.t {
                assign[(t - 1) as usize] = true;
            }
            assert!(eval(&f, &assign), "gate clauses unsatisfied under simulation");
        }
    }
}

impl Cnf {
    /// Unit propagation to fixpoint. When every input of a Tseitin circuit is a
    /// constant, propagation alone settles every gate, so this evaluates the circuit
    /// without a solver. Returns `None` on conflict.
    pub fn propagate(&self) -> Option<Vec<Option<bool>>> {
        let mut val: Vec<Option<bool>> = vec![None; self.nvars as usize + 1];
        let lit_val = |val: &Vec<Option<bool>>, l: Lit| -> Option<bool> {
            val[l.unsigned_abs() as usize].map(|v| if l > 0 { v } else { !v })
        };
        let mut changed = true;
        while changed {
            changed = false;
            for c in &self.clauses {
                let mut unassigned: Option<Lit> = None;
                let mut count = 0;
                let mut satisfied = false;
                for &l in c {
                    match lit_val(&val, l) {
                        Some(true) => {
                            satisfied = true;
                            break;
                        }
                        Some(false) => {}
                        None => {
                            count += 1;
                            unassigned = Some(l);
                        }
                    }
                }
                if satisfied {
                    continue;
                }
                if count == 0 {
                    return None;
                }
                if count == 1 {
                    let l = unassigned.expect("unit literal");
                    val[l.unsigned_abs() as usize] = Some(l > 0);
                    changed = true;
                }
            }
        }
        Some(val)
    }

    /// Read a word out of a propagated assignment, if every bit is fixed.
    pub fn read_word(&self, val: &[Option<bool>], word: &[Lit]) -> Option<u64> {
        let mut v = 0u64;
        for (i, &l) in word.iter().enumerate() {
            let b = val[l.unsigned_abs() as usize]?;
            let b = if l > 0 { b } else { !b };
            if b {
                v |= 1 << i;
            }
        }
        Some(v)
    }
}

/// Outcome of a single field-operation gate.
#[derive(Debug, PartialEq, Eq)]
pub enum GateOutcome {
    /// The circuit settled and produced this value.
    Value(u64),
    /// Propagation hit a conflict: the circuit is unsatisfiable on these inputs.
    Conflict,
    /// Propagation settled without fixing every output bit.
    Unsettled,
}

/// Evaluate one field operation on constant inputs, by propagation alone.
pub fn eval_field_op(p: u64, mul: Mul, reduce: Reduce, op: &str, a: u64, b: u64) -> GateOutcome {
    let fd = Field::new(p, mul, reduce);
    let mut f = Cnf::new();
    let aw = f.const_word(a, fd.w);
    let bw = f.const_word(b, fd.w);
    let out = match op {
        "mul" => fd.mul(&mut f, &aw, &bw),
        "add" => fd.add(&mut f, &aw, &bw),
        "sub" => fd.sub(&mut f, &aw, &bw),
        other => panic!("unknown op {other}"),
    };
    match f.propagate() {
        None => GateOutcome::Conflict,
        Some(val) => match f.read_word(&val, &out) {
            Some(v) => GateOutcome::Value(v),
            None => GateOutcome::Unsettled,
        },
    }
}

// ---------------------------------------------------------------------------
// Six-lead wave (2026-12-14): fast point enumeration, curve generation, the
// negation symmetry, and a projective-chain encoder for the L4 comparison.
// The encoder above is inherited unchanged from the Item C study, including
// its documented over-constraint when x(Q) meets the factor base.
// ---------------------------------------------------------------------------

/// Legendre symbol of `a` modulo an odd prime `p`.
pub fn legendre(a: u64, p: u64) -> i8 {
    let a = a % p;
    if a == 0 {
        return 0;
    }
    if pow_mod(a, (p - 1) / 2, p) == 1 {
        1
    } else {
        -1
    }
}

/// A square root of `a` modulo `p` by Tonelli and Shanks, or `None` for a non-residue.
pub fn sqrt_mod(a: u64, p: u64) -> Option<u64> {
    let a = a % p;
    if a == 0 {
        return Some(0);
    }
    if legendre(a, p) != 1 {
        return None;
    }
    if p % 4 == 3 {
        return Some(pow_mod(a, (p + 1) / 4, p));
    }
    let mut q = p - 1;
    let mut s = 0u32;
    while q % 2 == 0 {
        q /= 2;
        s += 1;
    }
    let mut z = 2u64;
    while legendre(z, p) != -1 {
        z += 1;
    }
    let mut m = s;
    let mut c = pow_mod(z, q, p);
    let mut t = pow_mod(a, q, p);
    let mut r = pow_mod(a, (q + 1) / 2, p);
    while t != 1 {
        let mut i = 0u32;
        let mut t2 = t;
        while t2 != 1 {
            t2 = mulm(t2, t2, p);
            i += 1;
            if i == m {
                return None;
            }
        }
        let b = pow_mod(c, 1u64 << (m - i - 1), p);
        m = i;
        c = mulm(b, b, p);
        t = mulm(t, c, p);
        r = mulm(r, b, p);
    }
    Some(r)
}

impl Curve {
    /// Points with `x` in `[0, bound)`, found by one square root per x rather than
    /// by scanning every y: `O(bound log p)` against `O(bound p)`.
    pub fn points_below(&self, bound: u64) -> Vec<(u64, u64)> {
        let p = self.p;
        let mut out = Vec::new();
        for x in 0..bound.min(p) {
            let rhs = (mulm(mulm(x, x, p), x, p) + mulm(self.a, x, p) + self.b) % p;
            match sqrt_mod(rhs, p) {
                None => {}
                Some(0) => out.push((x, 0)),
                Some(y) => {
                    out.push((x, y.min(p - y)));
                    out.push((x, y.max(p - y)));
                }
            }
        }
        out
    }

    /// Every affine point.
    pub fn affine_points_fast(&self) -> Vec<(u64, u64)> {
        self.points_below(self.p)
    }

    /// The factor base: affine points with `x < bound`.
    pub fn factor_base_fast(&self, bound: u64) -> Vec<(u64, u64)> {
        self.points_below(bound)
    }

    /// Non-singular, i.e. the discriminant does not vanish.
    pub fn nonsingular(&self) -> bool {
        let p = self.p;
        let a3 = mulm(mulm(self.a, self.a, p), self.a, p);
        (mulm(4, a3, p) + mulm(27, mulm(self.b, self.b, p), p)) % p != 0
    }
}

/// Exact 3-sum census over the factor base, with the inner sum hoisted.
pub fn census_fast(curve: &Curve, bound: u64) -> std::collections::BTreeSet<(u64, u64)> {
    let fb = curve.factor_base_fast(bound);
    let mut out = std::collections::BTreeSet::new();
    for i in 0..fb.len() {
        for j in 0..fb.len() {
            if fb[j].0 <= fb[i].0 {
                continue;
            }
            let s2 = curve.add_points(Some(fb[i]), Some(fb[j]));
            for item in fb.iter().skip(j + 1) {
                if item.0 <= fb[j].0 {
                    continue;
                }
                if let Some(pt) = curve.add_points(s2, Some(*item)) {
                    out.insert(pt);
                }
            }
        }
    }
    out
}

/// The largest `bound` in `[lo, hi]` at which some affine point is not a 3-sum
/// over the factor base, together with the counts along the way.
pub fn boundary_scan(curve: &Curve, lo: u64, hi: u64) -> (Option<u64>, Vec<(u64, usize, usize)>) {
    let pts = curve.affine_points_fast();
    let mut rows = Vec::new();
    let mut best = None;
    for b in lo..=hi {
        let cen = census_fast(curve, b);
        let nd = pts.iter().filter(|q| !cen.contains(q)).count();
        rows.push((b, curve.factor_base_fast(b).len(), nd));
        if nd > 0 {
            best = Some(b);
        }
    }
    (best, rows)
}

/// Encode a 3-sum PDP cell with the addition chain written projectively, with no
/// auxiliary slope variable: the slope is never a named field element, and every
/// equality is asserted cross-multiplied. Lead L4 compares this against
/// `encode_cell`, which names a slope per addition, on identical cells.
///
/// For `P1 + P2 = P3` with distinct abscissae the affine law gives
/// `x3 = l^2 - x1 - x2` and `y3 = l (x1 - x3) - y1` with `l = (y2 - y1)/(x2 - x1)`.
/// Clearing the denominator once gives, with `d = x2 - x1` and `n = y2 - y1`,
///   `(x3 + x1 + x2) d^2 == n^2`      and      `(y3 + y1) d == n (x1 - x3)`,
/// which is the same relation with no inverse and no new variable for `l`. The
/// cost is that `d^2` and `n^2` are recomputed wherever the slope would have been
/// reused, which lengthens the path from the inputs to a contradiction.
pub fn encode_cell_projective(cell: &Cell) -> Encoded {
    let fd = Field::new(cell.curve.p, cell.mul, cell.reduce);
    let mut f = Cnf::new();
    let w = fd.w;
    let fb = cell.curve.factor_base(cell.bound);

    let mut summand_x = Vec::new();
    let mut summand_y = Vec::new();
    for _ in 0..3 {
        let x = f.word(w);
        let y = f.word(w);
        fd.assert_in_range(&mut f, &x);
        fd.assert_in_range(&mut f, &y);
        let mut opts = Vec::new();
        for &(px, py) in &fb {
            let cx = f.const_word(px, w);
            let cy = f.const_word(py, w);
            let ex = f.eq_words(&x, &cx);
            let ey = f.eq_words(&y, &cy);
            let both = f.and2(ex, ey);
            opts.push(both);
        }
        let member = f.or_all(&opts);
        f.add(vec![member]);
        summand_x.push(x);
        summand_y.push(y);
    }
    for i in 0..2 {
        let lt = f.lt_words(&summand_x[i], &summand_x[i + 1]);
        f.add(vec![lt]);
    }

    let s = add_affine_projective(
        &mut f, &fd, &summand_x[0], &summand_y[0], &summand_x[1], &summand_y[1],
    );
    let qx = f.const_word(cell.target.0, w);
    let qy = f.const_word(cell.target.1, w);
    let zero = f.const_word(0, w);
    let neg_qy = fd.sub(&mut f, &zero, &qy);
    let t = add_affine_projective(&mut f, &fd, &qx, &neg_qy, &summand_x[2], &summand_y[2]);
    let zero2 = f.const_word(0, w);
    let neg_ty = fd.sub(&mut f, &zero2, &t.1);
    let ex = f.eq_words(&s.0, &t.0);
    let ey = f.eq_words(&s.1, &neg_ty);
    f.add(vec![ex]);
    f.add(vec![ey]);

    let nvars = f.nvars();
    let nclauses = f.nclauses();
    Encoded { cnf: f, nvars, nclauses, summand_x, summand_y, fb }
}

/// Affine addition with the slope cleared rather than named.
fn add_affine_projective(
    f: &mut Cnf,
    fd: &Field,
    x1: &[Lit],
    y1: &[Lit],
    x2: &[Lit],
    y2: &[Lit],
) -> (Vec<Lit>, Vec<Lit>) {
    let w = fd.w;
    let d = fd.sub(f, x2, x1);
    let n = fd.sub(f, y2, y1);
    let nz = f.nonzero(&d);
    f.add(vec![nz]);
    let d2 = fd.mul(f, &d, &d);
    let n2 = fd.mul(f, &n, &n);

    // x3 is a fresh field element with (x3 + x1 + x2) d^2 == n^2
    let x3 = f.word(w);
    fd.assert_in_range(f, &x3);
    let s1 = fd.add(f, &x3, x1);
    let s2 = fd.add(f, &s1, x2);
    let lhs = fd.mul(f, &s2, &d2);
    let ok1 = f.eq_words(&lhs, &n2);
    f.add(vec![ok1]);

    // y3 is a fresh field element with (y3 + y1) d == n (x1 - x3)
    let y3 = f.word(w);
    fd.assert_in_range(f, &y3);
    let t1 = fd.add(f, &y3, y1);
    let l2 = fd.mul(f, &t1, &d);
    let dx = fd.sub(f, x1, &x3);
    let r2 = fd.mul(f, &n, &dx);
    let ok2 = f.eq_words(&l2, &r2);
    f.add(vec![ok2]);

    (x3, y3)
}
