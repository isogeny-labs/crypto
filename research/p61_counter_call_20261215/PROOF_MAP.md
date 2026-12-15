# Source application and proof map

[PR #8412](https://github.com/isogeny-labs/crypto/pull/8412) · [Compiler proof](../p61_compiler_20261215/PROOF_MAP.md) · [pcc:unverified]

## Instance review before the first study declaration

| Field | Application |
|---|---|
| Structure | Mathlib naturals, ZMod, WeierstrassCurve.Affine.Nonsingular and Turing machine configurations. Use the pinned source PLib.Cmd and PLib.St from the parent. The [CryptoLean inventory](../p61_interval_expectation_20261215/PROOF_MAP.md) explains the library boundary. This is a specialization to a particular program. |
| Theorems as stated | Use lucas_lehmer_sufficiency, cseq_final, gate_hook', parse_run, lenCmd_spec, lenCmd_keep, good_iff, pre_frame', cntTop_out, outOf_wrapFn and CostBridge.onWire. Match the published hypotheses on the actual configuration. |
| Object | The command in countingRate_ge2 with r equal to six, its explicit register wrapper and the recoder in tm_of_source_gen. No uniqueness of an existentially specified machine is assumed. |
| Probe | Check the seven-letter length, the two boundaries of the length test, the discriminant and the affine equation. Probe the shifted command and dispatcher equalities at variable size before substituting the threshold. |
| Missing components | Identify the prepared state after the two checks, certify its scalar 1400, and substitute the original command. Connect the same machine to its specified output. These are instance calculations. No new general library law is needed. |
| Inheritance | Primality from the Lucas–Lehmer residue, the root from cseq_final, input representation from CostBridge.encoding, comparison from the length specification, state preservation from Keep, frame agreement from FrameIn', halting time from the parent theorem and output from the command specification. |

## Dependencies and trust

The parent pins Lean 4.35.0, Mathlib 56a005855ea17e0b0958f73ec801ae140b0a1679 and [the two source projects](https://github.com/kaarelkaarelson/fast-ecdlp/tree/d1deb5abe008e981206ed58cbd83012b6afc3740). Check the transitive axiom report on every study declaration. In particular the imported challenge file contains an admitted countingRate statement. Do not use it as evidence. [pcc:unverified]
