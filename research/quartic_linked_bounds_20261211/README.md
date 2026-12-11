# Lower bounds for first linkage on synthetic plane quartics

The signed collector in [#7807](https://github.com/isogeny-labs/crypto/pull/7807) needs a linked row before recovery. The two notes ask how long that event takes, even with free elimination. Their conclusions are conditional on the declared input distribution and collector rules. [pcc:unverified]

| Model | Conditions before the first link | Expected work for constant success |
| --- | --- | --- |
| [L1](L1/NOTE.md) | Fixed stride per input, reset descent edges, predetermined lines | Ω(r^(5/18)) |
| [L2](L2/NOTE.md) | Retain edges, adapt lines between walks, select from m public strides before each start | Ω(max{r^(1/6), min{r^(5/18), r^(1/3)/√m}}) |

Both models fix a base of size O(√p) independently of the sampled generator. The proof charges every line and trial. It uses the number of all previously exposed labels, including vertices in disconnected components. For L2 the threshold m = O(r^(1/9)) retains the entire first bound. The guarantee stays strictly above the fourth-root exponent for m = O(r^α) with α < 1/6.

The [archived matrix audit](L1/AUDIT.md) and [adaptive finite checks](L2/CHECKS.md) give the test scopes, source assumptions and reproduction commands. The two Rust checkers use only the standard library. The notes do not claim an unconditional lower bound for all discrete-log algorithms or all generators. The proofs are written arguments with finite tests. Lean formalization remains open.

From the study root, run `sha256sum -c SHA256SUMS` to check the study files. For the original empirical evidence see the separate L1 archive referenced in the audit.
