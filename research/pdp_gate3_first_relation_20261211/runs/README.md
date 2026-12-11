# PDP-gate 3 deterministic controls

`controls-20261211T0726Z/` contains the raw native census records and their
`SHA256SUMS`. It is a local deterministic correctness/census run, not an EKS
performance comparison. All results are `[pcc:unverified]`.

Command from the repository root:

```sh
research/pdp_gate3_first_relation_20261211/controls.sh \
  research/pdp_gate3_first_relation_20261211/runs/controls-20261211T0726Z
```

The run used `CARGO_BUILD_JOBS=1`, `CARGO_INCREMENTAL=0`,
`CARGO_PROFILE_DEV_DEBUG=0`, and `--no-default-features`. Native tests passed
5/5 (`pdp_gate3`), 6/6 (`pdp_gate3_first`), and 2/2 (`pdp_gate3_analyze`).
The 12 executed census cells accepted exactly 168/168 reference encodings from
9,024 candidates, with 105,768 field-equation checks and zero missing,
spurious, field, numeric-RCB, or target failures. Four plantC cells are
explicit skipped records because the planted collision chart does not exist.
The 1,092 CLI numeric-RCB pair checks also had zero failures; the separate unit
test covered all 564,001 p=769 pairs.

Repack and verify deterministically:

```sh
tar --sort=name --mtime='2026-12-11 00:00:00Z' --owner=0 --group=0 \
  --numeric-owner --mode='u+rwX,go+rX,go-w' --format=gnu -cf - \
  controls-20261211T0726Z | xz -6 -T1 > controls-20261211T0726Z.tar.xz
sha256sum controls-20261211T0726Z.tar.xz > controls-20261211T0726Z.tar.xz.sha256
sha256sum -c controls-20261211T0726Z.tar.xz.sha256
```

The extracted raw directory is ignored; the archive, hash, and this README are
the versioned metadata. Object-storage custody uses `AWS_PROFILE=isogeny` and
`ARTIFACTS_REMOTE=s3://clyde-frog/store`.
