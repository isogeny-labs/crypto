# Tonelli–Shanks square root for the extension field `F_{p^n}`

Date: 2026-12-17. OpenCode session (T-707 follow-on), branch
`research/enet-fq-sqrt-20261217`, off `main`. Closes the open thread recorded
in the elliptic-net summation mode's note (PR #8527):

> No lift in characteristic two, and no square root in `Fq` except by
> enumeration in the test; a Tonelli–Shanks or by-brute-force lift for `Fq`
> would make the extension-field decision routine rather than a test.

`Fq::sqrt` (`src/cryptanalysis/elliptic_net_lhalf/field.rs`) is that square
root. It is total over every `F_{p^n}` the module represents (`p < 2^32`,
`n <= MAX_DEGREE = 8`) and every characteristic. [pcc:unverified]

## The algorithm

- **Characteristic two.** The squaring map is the Frobenius automorphism, so
  `a^(2^(n-1))` is the unique square root: `(a^(2^(n-1)))^2 = a^(2^n) = a` on
  `F_{2^n}`. One `u64`-exponent power.
- **Odd `p`.** Tonelli–Shanks over `F_{p^n}`. The exponent `p^n - 1` does not
  fit a `u64` (`p^n` reaches `2^256`), so it is carried as four `u64` limbs
  (`u256_*` helpers) and exponentiated by `Fq::pow256` (square-and-multiply
  from the most significant bit). Euler's criterion `a^((p^n-1)/2) = 1` decides
  squareness; `p^n ≡ 3 (mod 4)` (i.e. `p ≡ 3` and `n` odd) is the single
  exponentiation `a^((p^n+1)/4)`; otherwise the loop runs over the 2-adic
  decomposition `p^n - 1 = 2^s q`.
- **The non-residue `z`** (`z^((p^n-1)/2) = -1`) is found by a walk in the
  base-`p` enumeration (`Fq::next_element`). The subtlety: for **even `n` every
  element of `F_p` is a square in `F_{p^n}`** — write `p^n - 1 = (p-1)·S` with
  the geometric sum `S = p^{n-1} + ... + 1`; `S` has `n` odd terms, so `S` is
  even for even `n`, and for `c` in `F_p`, `c^{(p^n-1)/2} = (c^{p-1})^{S/2} =
  1`. So walking integers — which stays in the prime subfield — never leaves
  it. For even `n` the walk therefore starts at `t` (index `p`); for odd `n` a
  small integer works (a non-square of `F_p` stays a non-square of `F_{p^n}`,
  since `S` is then odd and `c^{(p^n-1)/2} = (c^{(p-1)/2})^S` keeps the
  Legendre symbol). Both walks meet a non-residue in expectation after O(1)
  steps, since half the field is non-squares.

## How it is checked

`rustc --edition 2021 --test src/cryptanalysis/elliptic_net_lhalf.rs`: the five
`field::tests::fq_sqrt_*` tests pass, and the whole module suite is 22 passed,
0 failed, 2 ignored (8.3 s).

| test | oracle | coverage |
|:--|:--|:--|
| `fq_sqrt_small_fields_exhaustive` | squares every element, so `Some` exactly on the squares | `F_{2^3}, F_{2^5}, F_{3^2}, F_{3^4}, F_{5^2}, F_{7^2}, F_{11^3}`, every element |
| `fq_sqrt_characteristic_two_is_frobenius` | the root squares back; every element is a square | `F_{2^2}, F_{2^3}, F_{2^5}, F_{2^8}`, every element |
| `fq_sqrt_larger_fields_sampled` | a root squares back; a `None` is confirmed a non-square by Euler's criterion computed independently | `F_{101^2}, F_{47^2}, F_{13^4}, F_{1021^2}, F_{3^6}, F_{5^5}`, 300 spread samples each |
| `fq_sqrt_edges` | `sqrt(0) = 0`; `sqrt(1)` squares back | both characteristics |
| `fq_sqrt_enables_extension_field_lift` | the lifted point satisfies the curve equation | short Weierstrass curves over `F_{47^2}, F_{61^2}, F_{101^2}`; scans the prime subfield for an abscissa pointless over `F_p` and lifts it over `F_{p^2}` by `y = (s - L(x))/2`, `s = sqrt(L(x)^2 + 4 N(x))` — the mode's `lift`, routine rather than by enumeration |

## What this is and is not

- It is the missing square root, so the mode's `lift` — which takes the square
  root as a closure — can now be called over `Fq` with `|z| z.sqrt()` instead
  of the test's enumeration. The mode's own code (PR #8527) is not changed
  here; wiring its `Fq` tests onto `Fq::sqrt` is the follow-on once #8527
  lands, and `fq_sqrt_enables_extension_field_lift` already demonstrates the
  lift working routinely.
- Characteristic two is handled for the square root itself, but the mode's
  `lift` still returns `None` in characteristic two (the curve equation is
  inseparable there); that is the mode's separate open thread, not this one.
- No cost claim: the 256-bit exponentiation is `O(256)` squarings per power,
  and a `sqrt` needs several powers. It is exact and total, not fast.

## Sources checked

- A. Tonelli, E. Shanks (classical); the extension-field form as in the
  standard references, mirrored from this repository's own `Fp::sqrt`
  (`field.rs`), which the tests already cover.
- The even-`n` prime-subfield fact (`F_p` all squares in `F_{p^n}`) is derived
  above and is what forces the non-residue walk to start at `t`.
- Sources checked (KB): not re-queried for this step; the prior-art context is
  the summation-mode note and PR #8504 recorded in the ledger note
  (`research/elliptic_net_summation_ledger_20261217/README.md`, branch
  `research/ecdlp-net-summode-ledger-20261217`).
