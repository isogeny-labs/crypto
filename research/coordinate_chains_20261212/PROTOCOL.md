# Reduced maps

Use P-224, P-256, P-384, P-521 and secp256k1. Compute all polynomial coefficients over the prime field, from the first through eighth doubling. Use x and y times a rational function of x as the common endpoints, in the function field y² = x³ + ax + b. Report degrees, nonzero coefficients and denominator cancellation. Require the curve equation, the invariant differential, independently expanded duplication on the x-line and public point agreement at each depth. Retain all rows. No PRNG, fitting or timings. These are deterministic algebraic checks. [pcc:unverified]

After observing the degree and support rows, compare partitions of eight doublings into equal blocks of widths 1, 2, 4 and 8. Count the two coordinate equations with and without an explicit inverse guard. The latter variant requires a proof that a pole cannot satisfy the other equations. Compare with the local slope equations. This is derived bookkeeping from the exact rows. [pcc:unverified]
