# Curve25519 quotient isogenies E/<T2> and E/<T4> for the ecdb catalogue

## The gap

Every standardised cofactor curve in ecdb has `isogeny_count = 0`: the
catalogue view counts stored `ec.isogeny` rows incident to the curve, and
no isogeny rows are stored for them. The kernel-certified Velu records on
file from the isogeny walks are horizontal isogenies on the P-256 class
(ell = 3, 5, 11, 13, 17). The Curve25519 mechanism this entry supports runs
on two quotients that were not recorded anywhere:

- `phi2 : E -> E/<T2>`, degree 2, with `T2` the rational 2-torsion point
  (Montgomery `(0,0)`);
- `phi4 : E -> E/<T4>`, degree 4, with `T4 = <P4>` the rational cyclic
  subgroup of order 4 with `2 P4 = T2`.

This study computes both, certifies them in native Rust [pcc:unverified],
and wires them into ecdb's import pipeline. Curve25519 is a public
standard curve; this is catalogue data, with no attack, speed, or ECDLP
claim.

## Models and torsion

`E` is Curve25519 over `F_p`, `p = 2^255 - 19`, Montgomery form
`y^2 = x^3 + 486662 x^2 + x` (registry slug
`icv1-fp255-tm221938542218978828286815502327069187962-5eb6d947`), carried
in short Weierstrass form `y^2 = x^3 + a x + b` with `a = (3 - A^2)/3`,
`b = (2A^3 - 9A)/27` — the registry's W-25519 twin (slug suffix
`36f15f4b`), same j and order `8 * ell`:

- a = 19298681539552699237261830834781317975544997444273427339909597334573241639236
- b = 55751746669818908907645289078257140818241103727901012315294400837956729358436
- j = 39240375672115510010799456308813573486606784421612167109713554819120306934551
- ell = 7237005577332262213973186563042994240857116359379907606001950938285454250989 (prime)

The 2-division cubic `x^3 + a x + b` has exactly one root in `F_p`:

- `x_T2 = A/3 = 19298681539552699237261830834781317975544997444273427339909597334652188435537`,

the Montgomery origin shifted, with `3 x_T2^2 + a = 1` exactly. So the
unique rational 2-isogeny out of `E` has kernel `<T2>`: `E` is a floor
curve of the depth-1 2-volcano (`f_pi = 2`,
`research/cm_p256_curve25519_20261205/`).

Points with `2P = T2` have x-coordinates among the roots of
`(3x^2+a)^2 - 4(x_T2 + 2x)(x^3+ax+b)` in `F_p[x]`: two roots, `x_T2 - 1`
(nonsquare right-hand side — the point lives over `F_p^2` only) and

- `x_P4 = x_T2 + 1 = 19298681539552699237261830834781317975544997444273427339909597334652188435538`,
  `y_P4 = 9094040566125962849133224048217411091405536248825867518642941381412595940312`,

with `2 P4 = T2`, `4 P4 = O`, and `P4 + T2 = -P4` — one rational cyclic
subgroup `<P4>` of order 4.

## The quotients

Degree 2 (Velu, via the walk library's `kernel::verify_kernel` at
ell = 2, which accepts exactly a monic linear kernel whose root is a
rational point with `y = 0`):

- kernel polynomial `x - x_T2`;
- codomain `E'` : a' = a - 5, b' = 36453065130266209670383458243475822842696106283627584975384803503304539949575
  (a' = a - 5 because the Velu `t` for `T2` is 1);
- j(E') = 43568718494741276676866088815864995635559167777804559368335083089150099697741,
  the crater j of the CM study's explicit Velu climb [pcc:unverified].

`E'` has full rational 2-torsion (three rational 2-isogenies): back to
`E` (the dual), to `E''` below, and to a third crater curve with
j = 49448804496334377399414066571719315954670311870371249815798391467038171309892.

Degree 4, by the direct Velu sums over `<P4> = {O, P4, T2, -P4}`:

- `v = 2 g_P4 + g_T2`, `w = (2 x_P4 g_P4 + 4 y_P4^2) + x_T2 g_T2`, where
  `g_Q = 3 x_Q^2 + a` — sums over all nonzero kernel points, so the
  `+-P4` pair counts twice and the singleton `T2` once (the library's
  odd-degree `velu_codomain` assumes every kernel-polynomial root is a
  `+-` pair and is not used for this step);
- codomain `E''` : a'' = 19298681539552699237261830834781317975544997444273427339909597334573231905951,
  b'' = 17154383590713510433121627408694504867151108839354157635475206166441809584440;
- j(E'') = 18734953496051071385294018418999294216227180062912144985581487815619741358693,
  the CM study's second crater neighbour [pcc:unverified].

The direct codomain model is *equal* (not merely isomorphic) to the
composed codomain `E -> E' -> E''` where the second kernel is
`phi2(P4)`, a rational 2-torsion point of `E'`. The closed degree-4 map is

```text
X = x + 2 g_P4/(x - x_P4) + 4 y_P4^2/(x - x_P4)^2 + g_T2/(x - x_T2),
Y = y X'(x),
```

(the pair term follows from `x(P+Q) + x(P-Q)` summed over `Q = P4`), and
it agrees with the composition `phi2' . phi2` on every test point
[pcc:unverified].

Canonical stored models (the walk importer's `a = -3`-first rule): `E'`
at slug suffix `f5bd2cbb`, `E''` at `c0195fb3`, the third crater curve at
`312b00e0` — the same slugs the ell = 2 walk computes [pcc:unverified].

![2-volcano](volcano.svg)

## Artefacts

| artefact | what it carries |
|:--|:--|
| `src/bin/curve25519_quotients.rs` | native producer/certifier; 28 named checks, exits nonzero on any failure, writes the dataset + SVG |
| `curve25519_quotients.json` (this directory) | dataset `ecdb.cofactor-quotients/v1`: models, torsion, both isogeny records (kernel polynomials/generators, codomain_raw, post_isomorphism, rational maps, certificates), 28 certificate results |
| `runs/walk-ell2-depth2/isogeny_routes.json` | walker-format nodes/edges/IW1 routes (4 curves, 4 edges), replayed by `isogeny_walk verify` |
| walker ell = 2 support (`src/cryptanalysis/isogeny_walk/walk.rs`, `src/bin/isogeny_walk.rs`) | `Walk` admits ell = 2 via rational 2-torsion roots certified by `verify_kernel`; `StartCurve::curve25519()`; new regression test |
| `ecdb/src/import/cofactor_quotients.rs` + `walks.rs` DEFAULT_FILES + `ecdb/deploy/build-lambda.sh` | import wiring (below) |

Certificate checks in the producer (all pass [pcc:unverified]): registry
model and j; generator order; one rational 2-torsion and its Montgomery
identification; `g_T2 = 1`; doubling-root census (2 roots, 1 square);
`2 P4 = T2`, `P4 + T2 = -P4`; deg2 codomain nonsingular and crater j
against the CM record; three rational 2-isogenies out of `E'`;
`phi2(P4)` the second kernel; direct deg4 codomain equal to the composed
model; deg4 j against the CM record; both maps land on their codomains,
agree (closed vs composed deg4), and are homomorphisms on 12 test points
each; kernels exactly `<T2>` and `<P4>` on the constructed cosets; both
duals compose to `[2]`; order audits consistent on all three models
(composite order 8*ell, so this is consistency evidence, labelled as
such in the dataset).

Independent replay: the dataset's rational maps, kernel polynomials,
`P4` order, and homomorphism were re-evaluated from the JSON alone with
separate bigint point arithmetic (scratch script, 7 scalar points per
map) and agree [pcc:unverified].

## What lands in ecdb

On the next `ecdb import walks` (and redeploy), with registry and walks
run in the usual order:

1. The walk importer inserts the four curves (short Weierstrass twin
   `...36f15f4b` already present; `E'`, `E''`, and the third crater curve
   as new canonical-model curves) and the four directed degree-2 edges
   between them, direction `unknown` (the walker's level resolution is
   the odd-ell formula and does not claim ell = 2 levels; the dataset
   records the depth-1 levels from the CM study).
2. The cofactor importer then inserts two rows sourced at the
   Montgomery-model Curve25519 curve (`...5eb6d947`, the curve the name
   resolves to): degree 2 -> `E'` (kernel structure {2}) and degree 4 ->
   `E''` (kernel structure {4}, ell 2, direct Velu sums with the
   composition certificate). After this, the Montgomery Curve25519
   curve's `isogeny_count` is 2 instead of 0 [pcc:unverified].

The live import and redeploy were not run from this session (no database
access claimed); the importer counts rows written and reports a problem
if either endpoint curve is missing. `dual_isogeny_id` is left null on
the Montgomery-sourced rows; the dual degree-2 edges are the walk edges
`E' -> E` between the short Weierstrass models.

## Reproduction

```sh
cargo build --bin curve25519_quotients --bin isogeny_walk
./target/debug/curve25519_quotients
./target/debug/isogeny_walk walk --curve curve25519 --primes 2 \
  --max-depth 2 --max-curves 16 --no-class-audits \
  --out research/curve25519_quotients_20261212/runs/walk-ell2-depth2
./target/debug/isogeny_walk verify --curve curve25519 \
  --dir research/curve25519_quotients_20261212/runs/walk-ell2-depth2
cargo test --lib cryptanalysis::isogeny_walk::tests::curve25519_ell2_walk_reverifies_from_its_records
# in ecdb/:
cargo test --lib cofactor_quotients
```

## Sources checked

- KB receipt: `research-kb` unavailable in this runtime
  (`scripts/research-kb status` -> "no executable found"); fallback to
  the repository record.
- `research/cm_p256_curve25519_20261205/REPORT.md` — Curve25519
  2-volcano depth 1, `f_pi = 2`, the Velu climb to the crater with
  j' and j'' (cross-checked above).
- `docs/curves/registry.json` — Curve25519 Montgomery slug `...5eb6d947`,
  W-25519 short Weierstrass twin `...36f15f4b`, orders, generator.
- `src/cryptanalysis/isogeny_walk/kernel.rs` — `verify_kernel` ell = 2
  branch and the odd-degree Velu sums this study extends by the pair
  counting in the degree-4 sums.
- `src/cryptanalysis/curve25519_wide.rs` — p, ell, A constants and the
  short Weierstrass conversion.

## Scope limits

- Volcano levels at ell = 2 are recorded from the CM study and the
  rational-isogeny counts, not walker-certified [pcc:unverified] (its depth formula
  is stated for odd ell); walk edge directions stay `unknown`.
- Group-order checks on the codomains are consistency audits at the
  composite order 8*ell, not order proofs; `#E' = #E'' = #E` also
  follows from isogeny invariance once the maps are certified, and the
  transported generator checks `[ell] phi(G) = O` on both codomains.
- Nothing here is a DLP transfer price, a speedup, or a `dlp_transfer`
  row; the records are kernel-certified isogenies only.
