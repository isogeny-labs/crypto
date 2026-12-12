# One target versus full rank

[Protocol](PROTOCOL.md) · [Paper](../../papers/relation-target/target.pdf) · [Lean scope](proof/README.md) · [Self-review](REVIEW.md) · [Next leads](LEADS.md)

One attempt fails with probability 1−q or supplies a uniform incidence
row on n labels. A certificate must produce a prescribed difference
from rows actually seen. Take a fresh independent stream and charge
everything to this target.

* The exact mean wait is (n−1)/q attempts. The expected rank at every
  budget equals q times the expected capped wait.
* At fixed success a target takes order n/q attempts and full rank
  takes order n log(n)/q. At failure n^(−a) their budget ratio
  (full over target) tends to (1+a)/a for fixed a>0.
* A direct graph search is optimal in order under the specified
  sequential access. Optional processing cannot beat its order.
  Even a mandatory cheaper stage can lose to setup or rejection costs.
* The pencil schedules from [#7865](https://github.com/isogeny-labs/crypto/pull/7865)
  are conditional prices only. No productive pencil relation source,
  cryptographic comparison or measured speedup is established.

Analytic draft for external review. No experimental observations.
