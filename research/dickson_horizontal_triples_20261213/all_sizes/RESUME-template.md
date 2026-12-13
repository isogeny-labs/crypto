# Resume for DICKSON-ALL-SIZES-20261213

## Goal
Check the proposed exact count for every subset size in the formal model, with no conclusions about cryptographic performance.

## Lead / hypothesis
PR #8120 supplies the calibration cases. The class intervals in PROTOCOL.md predict distinct counts under the horizontal equation for all sizes. An unequal entry refutes the finite assertion.

## Spec
See research/dickson_horizontal_triples_20261213/all_sizes/protocol.json, protocol hash c0a7cd43fde33b4651ebd7349805c12c51041666c8c0c130966cc89baa3e9eff. All formal signed subsets for t=1 through 4. No PRNG. Reference is direct enumeration, reverse traversal is the repeat.

## State
Frozen and awaiting launch. No all-size observations. Prior calibration is in research/dickson_horizontal_triples_20261213/data/bounds.csv and was limited to m=2,3,4.

## Next steps
From the repository root run bash research/dickson_horizontal_triples_20261213/all_sizes/run.sh once with a configured checkpoint transport. Preserve raw rows and any error in the same directory. Run bash research/dickson_horizontal_triples_20261213/validate.sh all_sizes to check the export and update checkpoint state.

## Runs in flight
None. Replace this section with actual job details upon launch.

## Stop and success conditions
One process, 512 MiB, 180 seconds, no retries. Stop on checkpoint failure, mismatch or incomplete evidence. Require equal vectors for all arms, controls and schema checks. Preserve invalid attempts separately.

## Open questions
Independent review of the formal count remains pending. A finite check does not establish a result for arbitrary curves.
