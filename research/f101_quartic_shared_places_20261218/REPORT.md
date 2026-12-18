# Shared residual places on the F101 quartic

**The fixed trace survives with the reference point retained.**
A combination of 17 smooth conic rows from one 47-row component leaves
$T-10G=O$ over the elliptic group of order 99. All auxiliary columns
cancel. Seven actual quartic residual places recur within those 17 rows.
The control with only $T$ retained has no nonzero surviving coefficient.
[pcc:unverified]

| Observed quantity | Count |
| --- | ---: |
| Anchor pairs tried | 496 |
| Distinct smooth sections admitted | 358 |
| Distinct residual places | 412 |
| Shared residual places | 70 |
| Sections with at least one shared residual | 195 |
| Pairs of sections sharing at least one residual | 348 |
| Single-place families with a surviving trace | 0 of 70 |
| Connected components with a surviving trace | 1 of 28 |

The 138 excluded trials comprised 4 singular conics, 25 chart exclusions,
26 nonsimple intersections and 83 duplicate conics. All 70 shared places
were rational. For example, $(x,w)=(76,64)$ is a residual point in trials
0-5 and 4-29. Normalized conic coefficients in
$(X^2,XW,W^2,XZ,WZ,Z^2)$ order are $(1,70,96,18,80,26)$ and
$(1,58,24,37,30,47)$. The complete section calculation confirms the
point's presence after the four designated places are removed.
[pcc:unverified]

## From section to witness

The quartic is smooth because the affine cubic is squarefree and the
derivative in $Z$ is nonzero at its sole point at infinity. The line
at infinity cuts out $4O_C$. Each conic therefore gives a principal
divisor after subtracting $8O_C$. We check the complete factor product,
conic and quartic incidence, and elliptic zero sum after projecting each
closed place by its Frobenius trace.

A place key uses the minimal polynomial of its first primitive coordinate
and the other coordinate in that basis. The degrees here are at most
three. The method distinguishes actual shared quartic places from collisions
of their elliptic traces.

Elimination solves for a row combination modulo 9 and modulo 11, then
combines the coefficients modulo 99. Testing the proper divisors of 99
as fixed coefficients decides whether the image on the fixed column
contains a nonzero element. The ledger check independently sums the
reported traces with the 17 coefficients and recovers $T+89G$.
Native elliptic arithmetic separately gives $2G=(78,15)$, $4G=(22,33)$,
$8G=(58,3)$ and $8G+2G=T=(30,34)$. The finite fixture has no scaling
measurement. [pcc:unverified]

## Replay

From this directory, run bash replay.sh with Node.js 20 or later,
Bash and sha256sum. The script checks the saved summary, regenerates the
raw ledger in a temporary directory, verifies its pinned digest and
replays the witness. The raw ledger stores all admitted conics,
closed-place coordinate records, elliptic traces and the witness
coefficients. Node.js v24.22.3 took 0.830 s wall time on one observed
run including the candidate scan, geometry, elimination and ledger
serialization. The complete two-run replay with the ledger check took
1.700 s wall time. These observations exclude development and packaging.
[pcc:unverified]
