# Fixed protocol for power eight

Retain #8015 at b7f98d74e9668e4fff6f4be8247bf016d3d46291 and its original prime list and incidence rule. Seek the same estimates uniformly on [8,8.7], additionally testing [7.8,8.7]. All inputs are mathematical or synthetic. No optimum or performance claim. [pcc:unverified]

Use u = 1/g. Retain the cofactor bounds with thin prefix .155. Compare the weight-eight noncentral terms with 6+u before evaluation using coefficient .420 and near switch .0176. Compare the .4095 option at eight. Keep the .04 switch, .16665 cap and alpha = .18530 + .133u. Test the following bands with exact decimals.

| Start | End | b | w |
|---|---|---:|---:|
| alpha | alpha+.001 | .00075 | .00018 |
| alpha+.001 | alpha+.003 | .00195 | .00048 |
| alpha+.003 | alpha+.007 | .0044 | .00104 |
| alpha+.007 | .214 | .0082 | .002 |
| .214 | .238 | none | .0057 |

Use pair exponent (1-4b)/9-.00005, cluster exponent (1-6w)/9-.00005, single long .132 and core bandwidth .077. Use mean savings .36 for global and .372 for cluster cores. At each start with b retain x <= K times p^(4b) up to constants on isolated nonclustered short roots. Use x squared <= K for the last nonclustered band and everywhere from .238. Exploit x bounded by the normalized trace width for horizontal differences. Recheck every mesh and determinant condition.

* Rational interval comparisons include 8, both endpoints, all signed weights, every angular term, tail, depth, mass and incidence. Record failed controls including the old horizontal test and test the best isolated comparison using this capped schedule below 7.8.
* Independently check finite coefficient boxes with offsets and integer shears, including floor cases and actual determinant terms. Test close-frequency counts on finite synthetic cones including equal moduli. Check angular coverage and local scale choices independently of the interval ledger.
* Use deterministic Rust with overflow checking and hashed transcripts. Compare the standalone outputs and run a clean isolated chain through #8015. Report amendments and failures. Arithmetic does not certify the analytic inputs.
