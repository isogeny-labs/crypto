# Claim map and self-review

[Paper](../../papers/pencil-archive/archive.pdf) · [Frozen comparison at 044588f](https://github.com/isogeny-labs/crypto/commit/044588f127ecb9086c97344faa21cbfa92255493)
· [Formal scope](proof/README.md)

## Claims and dependencies

| Sections | Argument | Evidence |
|---|---|---|
| 1–2 | Definition of combined peak, separate standalone horizon and trust rules. One target, one immutable list, no adaptively selected claims. | Model and synthesis |
| 3, 5 | Few early successes and a small component obstruction before the third sum. | Reproduced from [#7998](https://github.com/isogeny-labs/crypto/pull/7998), written |
| 4, 6 | Fixed cuts count lossless words and force a dense local prefix. Untouched endpoints force much longer histories for the hard cap. | Written adaptation and counting |
| 7 | Distinct words compatible with a list of decoder states. Per state with m keys and at most w positions each, at most w^m p^n words of length m+n. | [Archive.stateCount](proof/Archive.lean) and its named dependencies, [fresh replay](proof/checks.txt) |
| 8–9 | Wide-block presence estimate, union over fixed cuts and common continuation from a full state. Applies to arbitrary mixtures and encodings. | Written bridge to the finite count |
| 10 | Universal recorder capacity from one occurrence per product in assigned blocks. | Written counting and direct storage |
| 11–14 | Aligned epochs, packed low fields and first-hit masks, variance of total mask demand, independent guard and exact fallback. | Written online construction |
| 15–16 | Paged request checker adapted from #7998 §36, exact sequential decoding, examples separating contracts. | Written |
| 17–24 | Affine destinations, lower tail through a small multiple of the length cap scale, lifted geometry and localized search. | Reproduced from #7998 with its earlier finite contact proof linked at §22 |
| 25–34 | Direct product flags, fixed startup, exposure, exceptional events, mean work, exact arithmetic and search. | Adapted from #7998, now including guard risk and the total archive bill |

Only §7 has a new Lean proof. The proof files pin the compiler and bundled
Std and list the axioms. No asymptotic estimate, cost model or full
collector correctness theorem is represented as machine checked.

## Checks against invalid transfers

- Choosing a stopped sample of length p can force a hit at the last draw. Section 6 counts words on each independent extended tape before selecting a cut. A rare set of long raw traces suffices for a cap lower bound but by itself says little about mean peak.
- The witness may be any occurrence. Deletion counts every compatible word even when positions shift, lists overlap or products repeat. The slot bound becomes vacuous at w=p. The independent presence estimate supplies the linear floor.
- At a terminal cut, equal combined states permit a common future of repeated roots. With no new usable edge, any answer for a straddling block still requires a real prefix hit. Removing auditability on failures would invalidate this argument.
- The mask sizes across epochs are correlated. Section 13 sums standard deviations on deterministic prefixes. A guard after opening an excessive epoch would leave a peak violation even if the sampler then failed.
- A sampler coupled to the recorder by hidden overflow feedback would violate isolation. The sampler maintains its own counts. The standalone recorder converts only when the next draw actually arrives. A fully reserved fallback costs its full capacity.
- Nonmonotone first hits preclude a direct monotone gap argument in product order. Section 12 scans shrinking sets with explicit temporary bitmaps. No free product index, receipt replay or per-address high word is used.
- The table in §16 separates verification capability from the ability to replay arbitrary observations. All alternatives assume the recorded summary itself is trustworthy.

## Review priorities

Recheck the dense prefix argument, terminal state model, fallback allocation,
joint local cost and risk margin, and the reused geometric bounds. Constants,
success-only and path-only audit lower bounds remain outside this draft.
No experiment, checkpoint exception or benchmark was used.
