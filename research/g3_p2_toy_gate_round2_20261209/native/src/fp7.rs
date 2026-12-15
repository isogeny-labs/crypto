//! Factorization-type probes over F_{47^7} for the Route-B covers.
//!
//! The candidate C' covers and their fibre quartics have coefficients in
//! F_{47^7} (the subfield of the F_{47^28} tower in which the cover lives;
//! the subfield-profile recon confirmed 197/197 coefficients in F_{47^7} for
//! candidate 5). This module separates the irreducible factors of such a
//! polynomial by degree over F_{47^7} using staged Frobenius gcds:
//!
//!   gcd(f, X^{47^7}-X)    = product of the linear factors,
//!   gcd(f, X^{47^{14}}-X) = product of the factors of degree <= 2,
//!   gcd(f, X^{47^{21}}-X) = product of the factors of degree <= 3,
//!   gcd(f, X^{47^{28}}-X) = product of the factors of degree <= 4.
//!
//! Over the base field F_{47^7} the relevant Frobenius is x -> x^{47^7}, and
//! X^{(47^7)^k}-X is the product of the monic irreducibles of degree dividing
//! k over F_{47^7}. 47^{14}, 47^{21}, 47^{28} do not fit in u64, so each
//! Frobenius step is applied to the previous remainder:
//! X^{47^{7k}} mod f = (X^{47^{7(k-1)}} mod f)^{47^7} mod f.
//!
//! All arithmetic is exact tower arithmetic; the gcds of polynomials with
//! coefficients in F_{47^7} agree with the gcds over F_{47^7} itself.

use crate::ff::Field;
use crate::poly::{poly_gcd, poly_mod, poly_mul, poly_powmod_x};
use crate::tower::{El, Tower};

const Q7: u64 = 506_623_120_463; // 47^7

/// Polynomial power a^e mod m, square-and-multiply.
fn poly_powmod(t: &Tower, a: &[El], mut e: u64, m: &[El]) -> Vec<El> {
    let mut r = vec![t.one()];
    let mut base = poly_mod(t, a, m);
    while e > 0 {
        if e & 1 == 1 {
            r = poly_mod(t, &poly_mul(t, &r, &base), m);
        }
        base = poly_mod(t, &poly_mul(t, &base, &base), m);
        e >>= 1;
    }
    r
}

/// [deg gcd(f, X^{47^7}-X), deg gcd(f, X^{47^{14}}-X),
/// deg gcd(f, X^{47^{21}}-X), deg gcd(f, X^{47^{28}}-X)].
///
/// For squarefree f these are the total degrees of the irreducible factors of
/// f over F_{47^7} of degree <= 1, <= 2, <= 3, <= 4. The factor counts follow:
/// linear = n1, quadratic = (n12 - n1)/2, cubic = (n123 - n1)/3,
/// quartic = (n1234 - n12)/4, and the leftover degree - n1234 is the total
/// degree of the factors of degree >= 5.
pub fn staged_frobenius_gcd_degrees(t: &Tower, f: &[El]) -> [usize; 4] {
    assert!(
        !(f.len() == 1 && t.is_zero(&f[0])),
        "staged Frobenius gcds need a nonzero polynomial"
    );
    // h = X^{47^{7k}} mod f, one Frobenius^7 step per slot.
    let mut h = poly_powmod_x(t, Q7, f);
    let mut out = [0usize; 4];
    for slot in out.iter_mut() {
        // gcd(f, X^{47^{7k}} - X) = gcd(f, h - X), since h = X^{47^{7k}} mod f.
        let mut hm = h.clone();
        if hm.len() < 2 {
            hm.push(t.zero());
        }
        hm[1] = t.sub(&hm[1], &t.one());
        *slot = poly_gcd(t, f, &hm).len() - 1;
        h = poly_powmod(t, &h, Q7, f);
    }
    out
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn staged_gcds_detect_linear_factors_over_fp7() {
        // f = (X - 1)(X - a)(X^2 + 1) over F_{47^7} with a in F_{47^7} \ F_47
        // would exercise the tower; here use F_47-rational factors only:
        // f = (X-1)^1 (X-2)^1 (X^2+X+1): the quadratic X^2+X+1 is irreducible
        // over F_47 iff -3 is a nonsquare... keep it simple: f = (X-1)(X-2)(X-3)
        // splits into linears over F_47, so gcd(f, X^{47^7}-X) = f.
        let t = Tower::new();
        let one = t.one();
        let f = crate::poly::poly_mul(
            &t,
            &crate::poly::poly_mul(
                &t,
                &[t.neg(&one), one.clone()], // X - 1
                &[t.neg(&t.from_u64(2)), one.clone()], // X - 2
            ),
            &[t.neg(&t.from_u64(3)), one.clone()], // X - 3
        );
        let [n1, n12, n123, n1234] = staged_frobenius_gcd_degrees(&t, &f);
        assert_eq!(n1, 3);
        assert_eq!(n12, 3);
        assert_eq!(n123, 3);
        assert_eq!(n1234, 3);
    }

    #[test]
    fn staged_gcds_detect_irreducible_quadratic_over_fp7() {
        // X^2+1 is irreducible over F_47 (47 = 3 mod 4) and stays irreducible
        // over F_{47^7} (its roots live in F_{47^2}, and 2 does not divide 7,
        // so F_{47^2} is NOT a subfield of F_{47^7}): gcd(f, X^{47^7}-X) has
        // degree 0, while gcd(f, X^{47^{14}}-X) = f (degree 2 | 2), picking up
        // the quadratic factor over F_{47^7}.
        let t = Tower::new();
        let f = vec![t.one(), t.zero(), t.one()]; // X^2 + 1
        let [n1, n12, ..] = staged_frobenius_gcd_degrees(&t, &f);
        assert_eq!(n1, 0);
        assert_eq!(n12, 2);
    }
}