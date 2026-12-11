# Coordinate-only height-six search on the original K3

The target is `(740,786)` on the `p=1021`, seed `20261205` short model from [#7800](https://github.com/isogeny-labs/crypto/pull/7800). The cold polynomial inputs were built from [the model and target alone](positive.tsv). The original #7004 plane pencil supplies a separate geometric check. See the [frozen protocol](PROTOCOL.md).

## Coordinate-only result within the planted subgroup

Starting with the target coordinates, the geometric control enumerated the **256 exact height-six classes** of the planted rank-nine subgroup. It selected the unique class that specializes to the target and reconstructed its polynomial coordinates from the plane-cubic group law. No precomputed section prefix was supplied to this control. The result in [`geometric.json`](records/geometric.json) is

```text
X = [740,636,861,371,150,424,39]
Y = [786,249,189,564,112,197,34,552,912,309]
Z = [1,880]
```

The arrays are in ascending order. Native replay checked the full identity `Y²=X³+A X Z⁴+B Z⁶`, primitivity, the target and the holdout parameters. Singular evaluated the whole order-ten pivot ideal to zero on the recovered witness. The affine target `(0,370)` is outside the planted image through height six, which contains 397 points. This subgroup computation gives positive evidence within its generator lattice. Absence in that image leaves full K3 membership open. `[pcc:unverified]`

## Symbolic system and the primitivity guard

With `X(0),Y(0)` fixed and `Z=1+zs`, the direct system consists of 18 coefficient equations in 16 unknowns. Write `v=X₆`. The formal square root through `Y(0)` gives affine equations `a₁₀v+b₁₀=0` and `a₁₁v+b₁₁=0`. The first two charts invert the first nonzero slope and substitute `v`. The third sets both slopes and constants to zero and retains the order-twelve quadratic. All charts also enforce the remaining polynomial coefficients. Auxiliary inverses ensure the selected pivot is actually nonzero. The F5 chart check placed its known witness in exactly one chart. `[pcc:unverified]`

The original positive target also has a height-four section in the planted subgroup. If `(X₄,Y₄)` is such a section, then `(X₄Z²,Y₄Z³,Z)` satisfies the raw polynomial equations for every `z`. These are padded lower-height representations. The exact-height system adds an inverse for

```text
ρ = z⁶ X(−1/z) = Σᵢ₌₀⁶ (−1)ⁱ Xᵢ z⁶⁻ⁱ.
```

For `z≠0` this checks the finite zero of `Z`. At `z=0` it checks `X₆`, which excludes a common zero at infinity. At a zero of `Z`, `Y²=X³`, so this one homogeneous resultant checks both coordinates. A separate bounded recovery substituted the first five ordinate coefficients instead of expanding the whole last-numerator substitution.

## Solver outcomes

All seven msolve runs reached their wall limits. The direct, three pivot-chart and two primitive runs had 180 seconds each. The five-ordinate elimination had 240 seconds. None returned a rational parametrization or an emptiness certificate. The unrestricted height-six search therefore remains unresolved at both original targets. `[pcc:unverified]`

| Formulation | Variables | Largest reported matrix width |
|---|---:|---:|
| Direct | 16 | 46,573 |
| Order-ten pivot | 7 | 160,179 |
| Order-eleven pivot | 7 | 261,546 |
| Quadratic chart | 7 | 52,819 |
| Five ordinate coefficients eliminated | 11 | 91,161 |
| Primitive positive | 17 | 148,423 |
| Primitive outside | 17 | 148,423 |

The number of variables shrank in the pivot charts while the expanded polynomial systems and their matrices grew. The direct input has 4,624 bytes. The order-ten chart expands to 3.57 MB. The two saturated runs both reached a degree-seven matrix with 113,232 rows and 148,423 columns. A reported matrix includes one whose reduction was still running at timeout. The fixed-prefix F5 control returned an msolve rational parametrization and replayed one exact primitive section. `[pcc:unverified]`

![Largest reported matrix width by solver arm](matrices.svg)

See [the solver receipts](records/) for the per-arm logs, generated-input hashes and finite budgets. The [PDF](REPORT.pdf) collects the witness and the matrix comparison.

## Replay

```sh
study=research/smoothness_k3_cold_20261211
crate=research/smoothness_fp_20261205/native/surface-sections/Cargo.toml
cargo test --release --manifest-path "$crate"
cargo build --release --manifest-path "$crate"
bin="$PWD/$(dirname "$crate")/target/release/surface-sections"
"$bin" --k3-cold geometric "$study/positive.tsv" research/smoothness_k3_20261206/fixtures.tsv
bash "$study/run.sh" primitive-positive /tmp/k3-cold-positive "$bin"
```

`run.sh` also accepts `direct`, `chart10`, `chart11`, `chart12`, `partial5` and `primitive-outside`. Set `MSOLVE` and `SINGULAR` to the installed executables if they are outside the path. The panel used Debian msolve 0.7.5 and Singular 4.4.1 on the Cloud runner. It is a bounded correctness and feasibility diagnostic. The fixed resource limits and matrix logs do not give a performance comparison. `[pcc:unverified]`
