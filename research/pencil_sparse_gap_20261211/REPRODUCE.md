# Reproducing the sparse rank study

Use a 64-bit Linux host with Rust 1.100.1. Both programs use only the
standard library. The producer adapts the Taylor shifts and point
enumeration of [#7831](https://github.com/isogeny-labs/crypto/pull/7831).
The checker has no producer imports. It uses a different input construction,
substitution, quotient expansion, rank representation, incidence enumeration
and work reconstruction. Both programs have the same author.

## Build and arithmetic tests

Run from this directory. Keep compiled binaries and any partial data outside
the tracked source tree until review.

```sh
set -eu
out=$(mktemp -d)
for tool in producer checker
do
    rustc --edition 2021 -Dwarnings -O "$tool.rs" -o "$out/$tool"
    rustc --edition 2021 -Dwarnings --test "$tool.rs" -o "$out/$tool-tests"
    "$out/$tool-tests"
done
```

The hand-written arithmetic tests do not read the development or holdout
inputs. Both cohort commands below are experiments. Finish the repository
checkpoint procedure first. Use the same shell so that the private output
directory above is still available. Preserve it even after a failed check.

## One cohort at a time

Update the branch resume file with the absolute output directory, selected
cohort, logs and commands before calling this function. It checks the
checkpoint gate from the root. The run uses one logical CPU. Substitute
an available CPU if CPU 0 is not in the affinity mask and record the choice.

```sh
audit_cohort() (
    set -eu
    case "$1" in development|holdout) c=$1 ;; *) exit 2 ;; esac
    root=$(git rev-parse --show-toplevel)
    (cd "$root" && scripts/checkpoint.sh gate)
    mkdir "$out/$c"
    cd "$out/$c"
    timeout 180s taskset -c 0 "$out/producer" "$c" > "$c.csv" 2> "$c.txt"
    timeout 180s taskset -c 0 "$out/checker" "$c" "$c.csv" "$c.txt" \
        > "$c-totals.csv" 2> "$c-review.txt"
    # Change only the first positive visits1 field, preserving all other rows.
    awk -F, 'BEGIN {OFS=","}
        NR == 1 && $16 != "visits1" {exit 2}
        NR > 1 && !changed && $16 > 0 {$16 += 1; changed=1; print NR > "row.txt"}
        {print}
        END {if (!changed) exit 3}' "$c.csv" > altered.csv
    status=0
    timeout 180s taskset -c 0 "$out/checker" "$c" altered.csv "$c.txt" \
        > altered-totals.csv 2> altered-review.txt || status=$?
    printf '%s\n' "$status" > altered-status.txt
    test "$status" -eq 101
    grep -Fq 'record differs' altered-review.txt
    diff -u "$c.csv" altered.csv > altered.diff || test "$?" -eq 1
)
audit_cohort development
```

Inspect the records, totals, every exclusion, two grid map failures, changed
row and checker diagnostic before accepting development. Confirm the single
change is an increment by one on the documented line. Update the checkpoint,
retain all streams including failures, then invoke `audit_cohort holdout`.
Preserve its entire output directory and update the checkpoint again.
A new failure or timeout stops the protocol. Never replace a failed fixture.

## Reading the records

The case name encodes family, degree and prime. Mixed, unmixed and reversed
belong to one base pencil for each (d,p). A line control is a separate
pencil. Grid rows are replication only. The paired policies have identical
starting arrays per presentation.

- `add,mul,inv` are unit-weight field charges. `tests` counts explicit
  field-value comparisons. The selector includes both negations and the
  inverse checks. An inversion is one primitive in the declared model.
- `keys` counts ordered merge and pivot verification comparisons.
  `probes` counts leading-key table lookups. `shifts` counts monomial
  translations in sparse row construction. `writes` includes coefficient
  conversion to sparse form, shifted entries, merge output including
  copies, and normalization overwrites. Moving a vector into its table
  slot copies no entries.
- `inserted,deleted` record pivot-only keys added during a merge and
  matched keys canceled. `hits1,hits2` and `visits1,visits2` refer to
  the generator that produced the stored pivot. A hit of support r charges
  r visits, r subtractions, r multiplications and r field zero tests.
- `current,live,table,dense` aggregate by maximum. These measure current
  row length, all simultaneously live sparse entries, direct table slots,
  and coefficient slots in the dense setup arrays. Dense setup includes the
  input, working copy and one additional form during successful reversal.
  Logical lengths omit capacity, integer indices, output metadata, allocator
  overhead and separate geometry checks. Report process high-water RSS from
  the log when available. It covers the producer including validation.
- `dimension` is the quotient dimension. `pivots` lists sorted column and
  support pairs, separated by pipes. Setup has zero as a dimension
  placeholder. The checker rejects missing, changed or extra ledger rows.
  In the summary `total` sums the three field counts and `changed_degrees`
  compares the pivot keys with the given policy for this presentation.

For admission the producer computes gcd degrees and the checker tests the
only possible multiple root directly. Quotient entries use increasing total
degree in (y,z), then increasing z exponent. A zero in the quotient is
retained. The checker uses the finite geometric sum in y+z. A missing
parameter map on a grid must produce a discrepancy in the transported
singular set. The checker transports the new points back, while the
producer evaluates all corresponding images of old points.

For a dense replay step with current row v and earlier pivot u at j, the
checker replaces v by u[j]v−v[j]u. This is a nonzero scalar multiple of
the corresponding sparse result. The count of two-way key comparisons
is the size of the union of the two supports through the smaller last
key. The current and output rows coexist during the merge. This recovers
the logical peak without sharing the sparse implementation.

### Accounting identities added before measurement

The checker also tests section 10 of the paper. For each rank degree
exclude setup and let M be the sum of the final pivot supports. Then

- shifts + inserted = M + deleted
- visits1 + visits2 = add
- add + M = mul
- writes + deleted = shifts + mul + copies

The checker counts copies directly at positions with a nonzero current
value and no pivot value, before each update. This is an audit of the
committed counters. No new field is needed in the producer's CSV.
For the fixed mixed input the centered peak is 7 times (1 + binom(d,2)).
The given frame has at least binom(d,2) times (1 + binom(d,2)) live entries.
The uniform family of section 9 has a different centered support and
is outside this finite study.
