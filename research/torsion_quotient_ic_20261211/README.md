# Torsion-quotient coordinates for prime-field index calculus (2026-12-11)

Research artifacts for the prime-field ECDLP question: can torsion of isogenies yield relations
faster in summation-polynomial index calculus? Toy scale throughout (groups of at most about
2^24 points); no attack on any deployed curve is claimed or approached.

**Headline results**

1. `S_m^{x' o phi_C} = S_m^{E/C}` for every rational torsion subgroup C (proved generally;
   verified exhaustively: 0 mismatches in 1,555,994 fibre pairs at |C| = 1,2,4,8 cyclic and
   |C| = 4 non-cyclic). Explicit coordinates on Edwards models:
   `x' o phi_<T2> = 2B (1+y^2)/(1-y^2)` and `x' o phi_<T4> = 769 + 1592/(xy)^2` on the toy curve;
   for full rational 2-torsion the coordinate is `t(P) = x(2P)`, costing one doubling.
2. Deck type, not deck order, sets the summation degree: translation deck groups of order 6 and 10
   give per-variable degree 2 at m = 3; the automorphism deck group mu_6 (u = x^3 on j = 0) gives 6.
3. Relations per solve scale as k against a matched random base, redundant bundles as k^(m-1), and
   the prime-order tie is exactly k/h (= 1 at k = h, confirmed against a prime-order control).
   Total MITM relation collection at m = 3 is `Theta(N^(2/3) k^(-2/3))`, i.e. `Theta(l^(2/3))` at
   k = h: prime-order parity, no exponent change, no gain over rho.
4. AF-1 (approximate sum-compatible filters): the k-list gain factor `M*delta` is 1.00 +- 0.02 over
   28 filter/size cells up to N ~ 2^24, in sparse and dense regimes; filtered collectors always lose
   on counted cost per relation. The only exact filter is the cofactor homomorphism (delta = 1,
   M = h, a constant).
5. Extension-field embedding lead: the subfield factor base has `beta = log|F|/log l = 1`, so the
   relation count alone (`Omega(|F|) = Omega(l)`) exceeds rho — a solver-independent closure that
   does not rest on the Gaudry heuristic H6. Genuine Gaudry/Diem instances have beta = 1/n.
6. Lattice/Hecke relation constructors: public-data relations are known-scalar dependencies (column
   folds), matching the Hecke D_K = -39 doubling-row control. Prym lead: the duplication/rank cap is
   generator-specific (distinct/A = 1.0; rank K-1 is full rank without a target row); the real
   records remain unlocated and target attachment is the sole remaining structural obstruction.

See `REPORT.md` for the full record, including the formal propositions and the AF-1 plan
(`PLAN_AF.md`, predictions frozen before the data). `GOAL.md` states the next-phase goal: the two
sufficiency gates (beta and the decomposition window), the two surviving surfaces with
pre-registered experiments, the engineering goal (cofactor-dilution removal), and the closure
criterion. **The engineering goal is now closed**: `eng/` (PLAN.md frozen before results,
RESULT.md, harness `eng.rs`, raw `OUTPUT.txt`) runs the GOAL.md acceptance test on the three
registered curves — all four measured items pass within 10% (relations-per-solve ratio k exact;
pair-table memory k²; Bézout number k^m exact; total MITM collection k^(2/3) = 2.66/4.14/4.03 vs
4), and the t-arm optimum is in parity with a prime-order control of the same subgroup order
(ratios 1.0000/0.9949/0.9907). No win over rho is claimed. `PRYM.md` chases the Prym/cover direction:
the measured Prym leads (Recillas/Smith's genus-3 exponent move, the Joux–Vitse weak-class cover
base) live in full higher-genus groups over smaller base fields; for a prime-field instance only a
cheaper decomposition algebra at matched base size and arity survives, with the relation-count
wall, the genus-1 specialisation (an ordinary 2-isogeny), and the L07 exponent table against it.

## Reproduce

```sh
rustc -O -o tors tors.rs           && ./tors all    > results.txt
./tors yield > yield.txt
rustc -O -o af af.rs               && ./af 24       > af_results.txt
rustc -O -o af_dense af_dense.rs   && ./af_dense    > af_dense_results.txt
rustc -O -o ext ext.rs             && ./ext         > ext_results.txt
rustc -O -o eng eng/eng.rs         && ./eng         > eng/OUTPUT.txt
python3 figure.py && rsvg-convert -f pdf -o figure.pdf figure.svg
```

All arithmetic in the harnesses is exact mod p (Rust, u128 products, Tonelli-Shanks where needed);
Python is used only to plot values already recorded in the results files. `figure.pdf` /
`figure.svg` summarise (A) the k-scaling of relations per solve, (B) the AF-1 null, (C) the
extension-embedding beta statistic against the feasible Gaudry regime.
