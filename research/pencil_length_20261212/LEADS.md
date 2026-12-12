# Leads after the certificate-length bound

Each lead is an open question with a prediction and a test that
could overturn it. Keep the [single-target protocol](PROTOCOL.md).

## 1. Can one construction attain both storage and length orders?

Target total working memory of order p/L bits with no extra mean
cap, including the sampler, final list, independent verifier and
all temporary arrays. Report the sealed trace separately and bill
all reads and writes. Retain mean length of order √p, cap of order
√(p/(ηδ)) and the intermediate upper tail. Test the full range of
mean allowances in #7986 if possible.

Try restricting the search to a neighborhood of a reference walk.
Excluding long dual circuits alone may leave open chains of missing
edges that reach the boundary of that neighborhood. Control their
length before discarding distant vertices. Charge the work to find
the reference walk, index the neighborhood, supply edges, reconstruct
and check a frozen list in one pass. A necessary larger workspace or
a length loss under the smaller budget would refute joint attainment.

## 2. What coefficient governs the rare long routes?

For radii much larger than √p but smaller than the cutoff, compare
both parity conditions on short primitive periods. Test whether
the observed tail divided by p/r² has a limit, keeping the same
mean bill. A coarse constant-factor detour estimate leaves the
coefficient unresolved. Two distinct subsequential limits would
refute a universal coefficient.

## 3. How much does the evidence format cost?

Compare a list of edges with a lossless encoding by an initial
label and matching choices. Keep every edge fixed before the
verifier starts, with identical correctness and no feedback.
Test the optimal number of bits, including all side information,
against the support size. A short deterministic description of a
long path could separate row complexity from communication cost.

None of these leads supplies empirical or cryptographic conclusions.
