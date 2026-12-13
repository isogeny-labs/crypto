# A second algebraic check for all sizes

For t positive, let H(t,m) count distinct nonzero formal vectors at size m. An output with an attainable-size interval of width w would contribute w+1 to the sum over m before removing gaps. Across the four classes there are 19 choices per block. Their total interval width is 6 + 6·4 + 6·2 + 6·0 = 42.

Sum the widths over the t blocks, then subtract the gaps described in [the protocol](PROTOCOL.md).

- Without A but with at least one Z, remove two sizes per vector. There are 13^t − 12^t such vectors.
- With only B and C, each B creates one skipped odd offset. Over all choices this costs 6t·12^(t−1).
- The single zero vector was still included at 6t−1 sizes. Remove those contributions.

Thus for t ≥ 1 the sum over all m is

    19^t + 42t·19^(t−1) − 2(13^t − 12^t) − 6t·12^(t−1) − (6t−1).

This is a proposed corollary, separate from the frozen acceptance rule. It supplies a checksum for the counts without enumerating any subsets. It does not count the union across sizes, which contains 19^t − 1 nonzero formal vectors. No execution is claimed. [pcc:unverified]
