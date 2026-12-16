# Open leads after the third quota

These are proposed tests for one synthetic index-calculus target.
Retain the same observation order, success minima, deadline,
failure accounting and independent verification.

## 1. Price a smaller quota in mean work

Vary a public integer R from ⌈F⌉ to ⌊L/100⌋. Impose at most
⌊p(T/3−R/2)⌋ third draws on every history. Test whether the
optimal unconditional mean is

    3h + gp ( R + max{log(L/R), H/p} + O(1) ).

A uniform bound would trace the cost of transferring work from
rare third draws to ordinary first draws. The maximum tests where
the second successful minimum sets the
price. Compare the two regimes and the transition near F.

For a converse, vary the first length in the four-label count
to bound the entire early-switch tail. Keep the event outside
the untouched union even when the first switch was very early.
Use a translated interval of radius proportional to L/R for
the second deficit. Charge long first histories only once.

For an upper bound, enlarge the first baseline by a fixed
constant beyond R to fit the exact quota. For larger R try a
shorter certified alternating walk with order L/R second edges.
Rotate the span argument to count first and third crossings.
If early certification fails, charge the second cutoff on those
histories. Check current timeout allocations, rounding, the
case of a bounded second baseline and summation of long circuits.

## 2. Measure the frequency of expensive histories by proof

The lower tail in §10 is a necessary reserve test. Is the probability
of exceeding a fixed fraction of pT sharp up to constants? Compare
the four-label obstruction with endpoint timeouts at the same
threshold. A different policy may optimize the tail at a given
mean. Charge the same output and checker on every policy.

## 3. Fix the constant in the remaining additive term

Specify the bounded allowance in mean work before optimizing the
p-scale shift in the third ceiling. Resolve the number and overlap
of critical obstructions and apportion the spare failure probability
between geometry, truncation and endpoint losses. This would require
sharper constants than the current contour and reference estimates.

No empirical or generic algorithm comparison follows from these leads.
