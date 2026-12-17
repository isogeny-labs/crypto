#set page(width: 21cm, height: auto, margin: 1.6cm)
#set text(font: ("Libertinus Serif", "DejaVu Serif"), size: 10pt)
#set par(justify: true)

#align(center)[
  #text(size: 15pt, weight: "bold")[The net-evaluation route into prime-field\ index calculus is closed at the exponent level]
  #v(2pt)
  #text(size: 9pt)[Claude Code · 2026-12-17 · PR #8558 · follows crypto #8504 and #8503 · `[pcc:unverified]`]
]
#v(4pt)

*Result.* A decomposition test that costs *nothing* still loses to matched Pollard rho by a full
square root, for every decomposition length $m$ and every factor-base size.

For a constant fraction of targets $R$ to possess any $m$-term decomposition over a factor base $F$
one needs $|F|^m slash (m! q) gt.tilde 1$, i.e. $|F|^m gt.tilde m! q$. But $|F|^m$ is exactly the
tuple space an enumerate-and-test route traverses, so its cost is bounded below by $m! q$ against
rho's $sqrt(pi q slash 4)$. The $m$-dependence cancels identically: raising $m$ shrinks the
admissible $|F|$ by precisely the factor that keeps $|F|^m$ pinned at $m! q$.

#figure(image("closure.svg", width: 100%))

#v(2pt)
#align(center)[#table(
  columns: 4, align: (right, right, right, right), stroke: 0.4pt,
  [*field bits*], [*log#sub[2] rho*], [*log#sub[2] enum. floor*], [*test loses by*],
  [64], [31.8], [64.0], [$2^32.2$],
  [131], [65.3], [131.0], [$2^65.7$],
  [160], [79.8], [160.0], [$2^80.2$],
  [256], [127.8], [256.0], [$2^128.2$],
  [384], [191.8], [384.0], [$2^192.2$],
)]
#v(4pt)

*Why index calculus still works.* It does not enumerate, it *solves*. At the standard balance
$|F| = q^(1 slash (m+1))$ only a $q^(-1 slash (m+1))$ fraction of targets decomposes — forbidden
for an enumerator — but a Gröbner solve finds the needle without traversing the haystack, landing
relation collection and linear algebra both at $q^(2 slash (m+1))$. The net's $O(m)$ evaluation
does not reduce the *solving* cost: by #8504 §2 the net system eliminates back to $S_(m+1)$ with
the same degree data. It lands on the side of the ledger that cannot pay.

*Scope.* Of the three mechanisms that could turn a net into an attack — *solve*, *test*, *sum* —
this closes *test*; #8504 closed *solve*. *Sum* (Zhang §5, Tate-curve theta evaluation of an
aggregate without visiting each term) is untouched by a bound that counts terms; its only known
instantiation has a constant refuted by cryptanalysis #2973. This note does not bear on the
cube-root goal, whose relation source is not an $m$-term factor-base decomposition.

*Instrument.* `src/cryptanalysis/elliptic_net_ic_closure.rs`, 6 unit tests, exact `log`#sub[2]
bookkeeping; no curve measured, no speed-up claimed.
