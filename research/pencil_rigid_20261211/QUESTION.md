# Frozen question for #7844

Analytic study following [#7834](https://github.com/isogeny-labs/crypto/pull/7834).
The finite audit there is still pending. No experimental inputs are reused.

For every integer d at least 4 and every prime p above 4d, does there
exist an ordered pair A,B of degree-d forms over the prime field with
reduced complete-intersection base, geometrically smooth generic pencil
member, and **trivial stabilizer of the unordered base in PGL(3) over
the algebraic closure**, with the following property?

Draw r,s independently and uniformly in the entire field. Substitute
Y+rX+sZ for Y in both forms. Independently take a uniform matrix in
GL(2,p) acting on the resulting column of forms on the left. Call the
ordered result F,G. Include zero shifts, failed selectors, zero matrix
entries and all cancellations in the denominator. No retries. Target at
least 1/8 of this distribution with given/centered field-work ratio
at least d⁴/100000. Establish a matching universal upper order or
identify a sharp obstruction. The measure concerns presentations of
one pencil and makes no assertion about the prevalence of such pencils.

Both policies receive identical dense arrays of F,G. Use the
[normalized sparse specification](https://github.com/isogeny-labs/crypto/blob/44adb0bc56a81deb9af4269c21621b8424aef19d/research/pencil_sparse_gap_20261211/PROTOCOL.md).
Keep F,G as supplied or derive the centering shift from the two
coefficients of XY^(d−1) and ZY^(d−1) in G divided by d times its
Y^d coefficient. Charge the attempt on failure and retain F,G. On
success apply the negative shift to both forms and reverse both shifts
for coefficient checks. No generator change inside either policy.

Return the base Hilbert function through 2d−2 by fresh normalized sparse
Macaulay elimination at each degree, descending lexicographic X,Y,Z,
first F then G in descending multiplier order. Charge each nonzero
pivot entry visited including the leading one, all normalizations,
selector, setup and reversal. Count field addition, subtraction, multiplication
and inversion at unit weight. Separate tests, shifts, support movement,
fill-in, output checks and logical storage. The input distribution,
geometric promise certification and external review are outside this
input-to-output metric. No elapsed-time or cryptographic claim.

Review obligations include transport of singular witnesses, an explicit
failure of a weaker symmetry test, finite-characteristic restrictions,
a checked Lean component and precise delineation of the written proof.
