# Current-registry custody binding — fp32 registry repair

Successor of `registry-binding-20261212`. The registry repair in crypto PR #8019 registers a previously named 32-bit benchmark curve and refreshes derived registry entries. This changes `docs/curves/registry.json` from the predecessor's 33,945 rows (SHA-256 `4d05f2a381fac7f4e9a79ab2f42257410af0e4c62414498c973f9a381ab5c2f9`) to 33,959 rows (SHA-256 `ecd8dc6d4820cdcfc4ea2e4b0e9f4ec22e979b45e76cef9b78f71d04562d2ce7`). The frozen aimed-gather report's raw-data pin therefore needs a successor binding. [pcc:unverified]

The inherited checker compares the benchmark target `icv1-f2m53-tm56619371-dac20a85` against the original registry, allowing only provenance `sources` lists to differ. It checks that the content-addressed `curve_uid` is equal, verifies 211 other raw inputs, and changes exactly one registry hash in a copy of the original validator report. `check_numeric_fidelity.py` compares all inherited scientific JSON values under exact decimal parsing. The original report, its prior bindings, and the measurements remain unchanged. Two raw inputs in this checkout were verified through their artifact-store manifests. [pcc:unverified]

Reproduce with the original registry bytes from Git:

```sh
git show ddaba2819f4ee96139c4145fbed905db1c1db46e:docs/curves/registry.json > ORIGINAL_REGISTRY
cargo run --release --manifest-path benchmarks/20261029-ic-aimed-gather/registry-binding-20261212-fp32/Cargo.toml -- ORIGINAL_REGISTRY docs/curves/registry.json benchmarks/20261029-ic-aimed-gather/validator-report.json benchmarks/20261029-ic-aimed-gather benchmarks/20261029-ic-aimed-gather/registry-binding-20261212-fp32/validator-report.json benchmarks/20261029-ic-aimed-gather/registry-binding-20261212-fp32/source-equivalence.json
python3 benchmarks/20261029-ic-aimed-gather/registry-binding-20261212-fp32/check_numeric_fidelity.py benchmarks/20261029-ic-aimed-gather/validator-report.json benchmarks/20261029-ic-aimed-gather/registry-binding-20261212-fp32/validator-report.json
python3 -m unittest discover -s benchmarks/20261029-ic-aimed-gather/registry-binding-20261212-fp32 -p test_numeric_fidelity.py
```
