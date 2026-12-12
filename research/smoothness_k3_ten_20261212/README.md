# Ten nonzero classes on fixture 4

This study asks whether a dictionary of size 28 can contain ten classes with nonzero ninth coordinate. The [earlier bounds](../smoothness_k3_folded_20261212/) require 18–21 zeros, so ten nonzeros means exactly 18 zeros. The [mixed rows](../smoothness_k3_joint_20261212/subsets.rs) force at least four mixed classes. The two cases below use different thresholds. [pcc:unverified]

## Five exclusions with at least five mixed classes

For these five forced pairs the earlier root proof already excludes ten nonzeros. Lowering the nonzero threshold from 11 to 10 reduces demand by the corresponding weight γ. Every charge and the number of available classes stay fixed. The surplus after subtracting γ is still positive. Both indices and proof IDs are zero-based. [pcc:unverified]

| Pair | First slot | Second slot | Prior proof | New surplus |
|---:|---:|---:|---:|---:|
| 0 | 16521 | 31319 | 11 | 1,312,560 |
| 9 | 16550 | 31305 | 36 | 2,208,594 |
| 63 | 21842 | 29914 | 42 | 396,102 |
| 136 | 23861 | 28838 | 61 | 400,020 |
| 153 | 25207 | 27799 | 46 | 519,526 |

[Compare the assigned margins](compare.rs) in the [earlier ledger](../smoothness_k3_folded_20261212/records/11-cases.tsv). The original 11-nonzero exclusion still covers all 176 choices. The new arithmetic leaves 171 choices open at ten in this larger mixed case. [pcc:unverified]

## Exactly four mixed classes

The twelve mixed rows have disjoint halves with 196 admissible pairs per half at equality. The 38,416 quartets use 124 of the 796 mixed classes. Since the forced pair on rows 277 and 934 is mandatory, 46 choices containing an inactive mixed class are impossible at equality. For the other 130 choices, subtracting γ from the old assigned proof gives a best surplus of −353,146. Each of these choices needs further work at ten. [pcc:unverified]

The ten-nonzero equality certificates are in progress. Until the entire partition passes, use only `bash baseline.sh /path/to/folded-export` to check the assigned-proof arithmetic. Fixture 4 stays 28–34, with separate total 41–47. No general smoothness or speed claim. [pcc:unverified]
