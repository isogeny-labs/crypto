# P-192 shared sections and signed dependencies

The old two passes each supplied a distinct signed unit pivot for every row.
For any finite sequence where each row has a nonzero nuisance column absent
from earlier passes and private within its pass, choose one such column per row.
The selected square submatrix is block lower triangular with diagonal blocks
diagonal and invertible. This proves full row rank on nuisance columns for any
number of such passes. The condition concerns coefficients after signed merging.

## Shared components

The first panel included the original fixed trace. Nine subsequent panels used
six previously unselected fibers each. Each panel used six secant lines through
quadratic places. The second construction replaced two secants by tangents at
two rational points. Both constructions used the same four other secants.
All conics in this experiment are reducible. The section of a product of lines
is the sum of their sections with multiplicity. The code factors each quartic
line restriction, maps its factors to signed P-192 traces, subtracts a common
reference hyperplane, and verifies component and product group sums.

Every six-cycle and every matched pair of triangles retained all six rows
after peeling. The six-cycle had rank five. Alternating signs on the edges
cancel both occurrences of every component, including the fixed trace.
This generates its entire dependency space. The control had rank six because
the alternating recurrence around an odd cycle forces twice the starting
coefficient to vanish in odd characteristic. Each component had a private
residual label at the component level. The same outcomes held in all 20
comparisons. These comparisons share components and are dependent.

## Global check

After deduplicating products across designs and panels, 120 distinct sections
survived peeling. Their incidence matrix on the 80 distinct line components
and their projected matrix both have rank 80. Every component dependency
projects to zero, so equal ranks prove equality of the two dependency spaces.
Adding the 2,476 archived rows gives 2,596 rows of rank 2,556 even after
removing the original target and generator columns. All 40 dependencies
therefore cancel the target. Whether smooth sections can force a dependency
that survives projection remains open.

## Cost and reproduction

Run bash replay.sh with Node.js in the extracted directory. The measured
local wall times were 0.073 s for the prior pivot check, 0.867 s for setup,
construction, factorization, trace and group verification and panel ranks,
and 0.344 s for pooled reconstruction and rank checks. A separate full replay
including input hash checks took 0.916 s and matched byte for byte. The
1.284 s primary total and 2.200 s including replay treat saved input files
as given. Historical fixture generation, development, preliminary runs and
packaging are excluded. Timings are single observations. Raw sections and
coefficients are in rows.out, with aggregate ranks in pooled.out.

## Reproduction from a full checkout

Run `bash research/p192_section_cycles_20261213/replay.sh` from the repository
root with Git history including b60f6d4fe49d709f153460eda03435d6127140da,
C++17, GMP, OpenSSL, Node.js, GNU tar and coreutils. Both deterministic C++
passes run locally and the script prints the temporary output directory.
An optional absolute directory argument reuses first.json and the four
verified-*.jsonl shards. Both paths check all nine input hashes before
running the section study. The timings above use the saved inputs.

The first pass fixes census place zero and varies three rational anchors
over 512 shared-grid and 512 spread triples. The second promotes each of
the 1,915 residual places at least once across 1,024 conics. The 1,898 new
second-pass labels are private. The corrected interpolator checks five
geometric incidences, including all three rational anchors when present.
The aggregate ranks include 428 retained rows and both passes.

The reported results are local and await independent replication.
[pcc:unverified]
