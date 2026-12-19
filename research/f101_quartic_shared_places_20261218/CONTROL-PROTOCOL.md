# Recorded-row controls for the F101 witness

The baseline is the 17 contributing rows in the pinned #8593 ledger.
A nuisance column is a nonzero signed coefficient other than the fixed
trace or the reference point after merging signs within a row. Match row
count and the multiset of residual degree patterns exactly. In the strict
arm also match each row's nuisance width. Exclude the 17 witness rows and
require all selected residual-place keys to be unique across control rows.

Draw 8,192 greedy schedules per arm using a fixed xorshift32 seed and
deterministic candidate order. Process the rarest row profiles first.
Use generator output modulo the eligible pool size at each slot. Discard a trial
if a slot has no eligible row. The sensitivity arm drops the width
restriction while preserving the degree and row-count restrictions.
Deduplicate completed panels by row IDs. In each arm retain up to 32
panels at the closest distance from the witness's nuisance union width,
then nuisance incidence count as a tie-breaker. Record all selection
counts. The selection makes no use of elimination outcomes. Compare
the local fixed-coefficient ideals modulo 9 and modulo 11 and check a
full-order witness if one exists. These bounded controls compare
sets of rows and do not estimate a population probability.
