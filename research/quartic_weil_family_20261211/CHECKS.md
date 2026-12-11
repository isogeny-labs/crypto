# Native verification of the threefold construction

The [protocol](MODEL.md) was frozen in [8e50c245](https://github.com/isogeny-labs/crypto/commit/8e50c24541429d859c851ea03b724f89a029c325) before the new runs. The numerical record is in [finite.txt](finite.txt). The class count, geometric implications and sampling conditions are in [README.md](README.md) and [DESCENT.md](DESCENT.md).

## Clean replay

Use a fresh copy of this directory and a native 64-bit Rust compiler. The recorded build used rustc 1.100.0 (0ef1bc386). There are no external crates or runtime downloads.

```sh
sha256sum -c SHA256SUMS
sha256sum -c FROZEN.sha256
rustc --edition=2021 -D warnings -C overflow-checks=yes -O check.rs -o check
./check > replay.txt
diff -u finite.txt replay.txt
```

## Full coefficient scans

[check.rs](check.rs) computes the endpoints using integer square roots, checks both endpoints and their exterior neighbors by squaring, then sieves the entire interval with every prime up to the square root of its upper end. The first prime and every 100,003rd prime are also checked by trial division. The code tests the exact rounding inequalities for a, including ties. All computations are integer operations.

| Field | Primes in interval | Rejected at a | Nonordinary coefficients removed | Accepted polynomials | Per retained order |
|---:|---:|---:|---:|---:|---:|
| 257 | 3,992 | 3,986 | 0 | 12 | 2 |
| 521 | 20,663 | 11,361 | 27 | 26,497 | 1–3 |
| 1,153 | 133,347 | 27,603 | 365 | 448,258 | 3–5 |
| 4,099 | 2,693,883 | 0 | 5,358 | 21,548,245 | 7–9 |

These are separate field windows. The second column counts prime orders, while the fourth and fifth count individual coefficients or polynomials. No order passing the a condition had an empty admissible set in these scans. The small-field exclusions illustrate why the proof states eventual bounds.

Two routes count admissible b at every retained order. The direct route loops around the quotient of the residual by $2(p+1)$, extending two integers beyond the integer part of the radius on either side. It tests all the box inequalities. The second route intersects the integer intervals for $j=b/2$ and subtracts the exact number in the forbidden congruence class. Both counts of accepted and excluded coefficients must agree. For every accepted polynomial the code checks its value at one, twist value and sum identity, parity, the cubic signs by squared integer comparisons and the sextic identity at $T=2$. For instance the first polynomial at 4099 has $(a,b,c)=(2,-4,28713)$ and $F(1)=68904198217$, while $F(-1)=68836933583$.

## Independent smooth-quartic controls

[curves.rs](curves.rs) revisits the three [L4 curves](https://github.com/isogeny-labs/crypto/blob/7ca2a70afe9f6a8fd99db936bee66697b47852b5/research/quartic_geometric_audit_20261211/GEOMETRY.md). In this table the input triple is $(u,v,w)$ in $y^3+y=x^4+ux^2+vx+w$. The Frobenius triple is $(a,b,c)$ from the monic characteristic polynomial.

| p | Input | Counts in degrees 1, 2, 3 | Frobenius triple | Actual order | Opposite order |
|---:|---|---|---|---:|---:|
| 5 | 1,1,4 | 6,30,159 | 0,2,11 | 149 | 127 |
| 7 | 1,2,0 | 10,38,331 | 2,−4,−15 | 397 | 227 |
| 11 | 0,2,8 | 8,110,1331 | −4,2,13 | 881 | 1831 |

The unique point at infinity is smooth since the partial derivative in the homogenizing variable is one there. Writing the right side as f, a finite singularity would require $f'=27f^2+4=0$. The derivative has degree three, so every possible root is present in at least one of the extensions of degrees one, two and three. Test every element in each extension and reject a common root. The code checks the fixed degree-two and degree-three defining polynomials have no ground-field roots, sufficient for their irreducibility.

Count affine pairs directly by matching all left and right values, independently of the previous histogram method. Add the point at infinity. For counts $N_i$, Newton's identities give

$$
a=N_1-1-p,\qquad
2b=a^2+N_2-1-p^2,\qquad
3c=N_3-1-p^3-a^3+3ab.
$$

Check exact divisibility and compare the order to an effective-divisor count. The number of rational effective degree-three divisors is $\binom{N_1+2}{3}+N_1(N_2-N_1)/2+(N_3-N_1)/3$. The $N_1$ special classes contribute p extra representatives each by Riemann–Roch. Subtracting them gives the same $F(1)$.

All six orders in the last two columns are prime. The cases at 7 and 11 meet the ordinary, nonzero trace and mod-two hypotheses of the geometric criterion. These controls lie outside the rounded family. Their observed signs and opposite-order primality give no lower bound on the corresponding frequencies for larger fields.

## Negative controls and proof status

* Binary polynomial division rules out every monic factor of degree at most three of $T^6+T^3+1$ modulo two. The residue of T has order nine. Enumerate all ordered cycle-length decompositions of eight and check that no least common multiple is divisible by nine.
* At $p=521$, $(a,b,c)=(2,-284,-521)$ satisfies the parity and real-root checks with prime order 141814877, but fails ordinarity. A first attempt with $c=521$ forced a multiple of three for every b. The opposite sign supplies the control.
* The input $p=521$, $(2,4p,1)$ fails the real cubic test. Changing b to an odd value fails the mod-two pattern. The trace-zero control $T^6+T^3+125$ at 5 illustrates failure of absolute simplicity despite prime order 127.
* The Rust checks certify finite arithmetic only. The short-interval prime theorem, Honda–Tate, the polarization theorem, arithmetic Torelli and the general absolute-simplicity proof are mathematical inputs or written arguments. No Lean declarations or kernel certificates are supplied. [pcc:unverified]
