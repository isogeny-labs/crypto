# Test protocol for repeated roots and squarefree products

Follow-up to [#7935](https://github.com/isogeny-labs/crypto/pull/7935). All checks are finite deterministic integer calculations with overflow checks. They provide no large-field estimates. No timing, fitted exponent or random sampling is used. [pcc:unverified]

## Flags

* Enumerate every ordered symplectic similitude frame in dimension four over the field of three elements, for each nonzero multiplier. Check the group count, invariant-line mean and second moment, self-paired line mean and stable isotropic flag mean with equal diagonal entries against orbit formulas. Compare the direct vector count of flags above each line with the rank of the homogeneous system for its lifts. Detect a simple eigenvalue by the kernel of the squared shifted matrix. On misses require the number of lines to be bounded by self-paired lines plus equal-scalar flags. Require failures on dropping the self term and on requiring two independent eigenvectors instead of a generalized lift.
* In dimension six over the field of five elements use block diagonal matrices with upper triangular first block, all nonzero diagonal triples, upper entries in {0,1}, and multiplier times inverse transpose on the second block. Use every nonzero multiplier. Check similitude and simple roots against the known diagonal polynomial. Check projective line enumeration against eigenspace dimensions and the flag inequality via linear equations. Require examples where the independent-eigenvector control fails. Report group or sample sizes, misses, aggregate moments and control failures. These six-dimensional matrices have prescribed blocks, so do not use their frequencies as group averages.

## Mixed squares

Use four auxiliary labels 17, 29, 37, 41. Take every squarefree subset with product at most 2,000 and weights $2^{-\omega}$. Use seven primary labels numbered 0 through 6 and every five-element subset with index sum 15. Assign to each divisor a nonempty prefix of this sorted list of bit masks, of length one plus the integer part of 34 divided by the divisor, capped at the list length.

For the eleven independent variables take 0,0,3 with equal slot probabilities. Enumerate the product space, aggregating identical assignments by multiplicity. Check each correction-size mean of the mixed square against diagonal orthogonality using variance two and second moment three. Check the restoration identity on every assignment and the Cauchy bound with at most two positive primary coordinates. Require a discrepancy on using a noncentered auxiliary factor. Separately use all auxiliary inputs from {0,1,3,17} and verify that when the sum of counts divided by labels is at most 1/8, the restored value is at least half the unperturbed response. Record violations without that condition. This last check concerns this small panel only.

## Budgets and replay

Verify the shell endpoints and dyadic bin slack at $1/22,1/100$, minimum product after division by $p^{1/10000}$, separation from auxiliary primes through $p^{1/100000}$, mean and rank balances, flag tail with scale exponent $9/10$, and optimized log exponents. Compare replacing the flag degree eight by ten and using a single bin at the long cutoff with a growing logarithmic multiplier. Verify the variance optimization at weight one half. Run clean native Rust with warnings denied. Include [#7935](https://github.com/isogeny-labs/crypto/pull/7935) and its seven predecessors in the replay.
