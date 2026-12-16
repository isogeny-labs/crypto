# Genus-2 obstruction to the elliptic-net \(L[1/2]\) extension

Extension of K. Zhang, *Elliptic Curve Discrete Logarithms in \(L[1/2]\) Time*
(Hexagon `2612.02490v1`; upstream tag `ec-dlog-sqrt12-v1`).

## Main obstruction

Hyperelliptic nets (Uchida--Uchiyama) vanish on the theta divisor `Theta` of
the Jacobian, not at the identity `O`.  For a genus-2 curve with a unique
infinity, `|Theta(F_q)| = |C(F_q)| = q + 1 + O(sqrt q)`, while
`|J(F_q)| ~ q^2`.  On a prime-order cyclic Jacobian a theta-net zero test has
`~ q` false-positive indices, so it does not isolate the identity and destroys
the `L[1/2]` gain.

On an abelian surface every nonconstant rational function has a
codimension-1 zero divisor, so no scalar rational gate can isolate the
codimension-2 identity.  Genus-2 division polynomials satisfy
`div(phi_m) = [m]^* Theta - m^2 Theta`, again detecting `[m]P in Theta`, not
`[m]P = O`.  The genus-2 net recurrence is a `6 x 6` Pfaffian; no analogous
telescoping identity gate supported on `O` is known.

Several other ingredients of the elliptic proof (rational shell weights,
lifting-before-division, Gaussian-sum evaluation, windows, single-tape
locality) are largely genus-independent.  With a hypothetical identity gate
and favorable height/degree bounds, the group-order cost model is
`L[1/2, sqrt(12 gamma)]` where `gamma` is the number of interval/cone
conditions per quotient; converting to field-size normalization gives
`sqrt(24 gamma)`, i.e. approximately `4.899`--`6.928`.  This is conditional
and not proved.

## Rust finite check

`src/cryptanalysis/genus2_theta_obstruction.rs` implements exact polynomial
arithmetic, Cantor addition, Jacobian enumeration and theta-hit counting over
`F_p`.  It reproduces the four small curves in `toy_theta_output.txt`:
`|J| = 36,84,39,220` and `|Theta| = 6,11,7,18`, with a large cyclic generator
meeting `Theta` multiple times (e.g. 10 nonzero theta hits on the order-84
curve).  The unit test checks counts, generator hit lists and the
`|Theta| = 1 + #C_affine` identity.

## Sources checked (KB)

The earlier session queries (`elliptic nets ECDLP`,
`elliptic divisibility sequences discrete logarithm`, `EV-NET-001`) returned
`source:8660fc1adcaaded9fa1206a072f861b8`
(`crypto-autoresearcher:knowledge/techniques/KN-TECH-009.md`),
`source:f0f0be76db5752b110cdd1bb0c01d477`
(`crypto-autoresearcher:knowledge/leads/ecdlp/exotic/LEAD-EXO-elliptic-net-eds.yaml`),
and `source:58e62846b4ad9dcd763f129aca383f00`
(`crypto:research/notes/cm-isogeny/RESEARCH_EDS_RESIDUE.md`).  The KB catalog
(refreshed 2026-11-20) predates the 2026-12-15/16 preprints; the imported
paper is the primary source. [pcc:unverified]
