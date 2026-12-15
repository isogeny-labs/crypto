//! Induced maps for the odd-prime genus-three rational quadratic cover.
//!
//! The checked geometry in [`super::rational_cover`] is
//!
//! ```text
//! H_gamma : v^2 = u * ((u^2+gamma)^3
//!                      + a*u^2*(u^2+gamma) + b*u^3),
//! pi(u,v) = ((u^2+gamma)/u, v/u^2).
//! ```
//!
//! The source has one point at infinity and the finite Weierstrass point
//! `W=(0,0)` also lies over the elliptic identity.  Consequently a finite
//! degree-two fibre represents `fibre(P)-2*infinity`, while the pullback of
//! `[P]-[O]` needs the explicit correction `-[W-infinity]`.  The deck
//! involution
//!
//! ```text
//! tau(u,v) = (gamma/u, gamma^2*v/u^4)
//! ```
//!
//! exchanges `W` and infinity, so its action on a Mumford class of support
//! degree `d` needs the correction `-d*[W-infinity]` after reciprocating the
//! finite nonzero support.
//!
//! Arbitrary-class pushforward factors the degree-at-most-three reduced
//! support, evaluates each closed point in its residue field, and sums the
//! complete Frobenius orbit of its image.  The deliberately exhaustive
//! base-field factor scan is bounded to `p <= 257`; larger admitted primes
//! receive a structured unsupported result.  Pullback, deck action, and the
//! existing Jacobian arithmetic do not use that scan and retain the
//! constructor's wider field domain.
//!
//! This module implements transfer arithmetic and replayable certificates.
//! It contains no discrete-log solver or computational-advantage claim.

use super::cover_transfer::PrimeEllipticPointP;
use super::curve::{MumfordDivisorP, PrimeHyperellipticError};
use super::fp_poly::{fp_inv, FpPoly};
use super::rational_cover::{
    PrimeGenus3QuadraticCoverError, PrimeGenus3QuadraticCoverP, PrimeGenus3SourcePointP,
};
use num_bigint::BigUint;
use num_traits::{One, ToPrimitive, Zero};
use std::fmt;

/// Inclusive prime bound for the exhaustive support-factorisation route.
pub const MAX_GENUS3_TRANSFER_PRIME: u32 = 257;

/// Checked failure from target arithmetic or an induced genus-three map.
#[derive(Clone, Debug, PartialEq, Eq)]
pub enum PrimeGenus3TransferError {
    Geometry(PrimeGenus3QuadraticCoverError),
    Jacobian(PrimeHyperellipticError),
    UnsupportedTransferPrimeRange {
        maximum_inclusive: u32,
        actual: BigUint,
    },
    NonInvertibleDenominator {
        stage: &'static str,
    },
    GeneratorIsIdentity,
    InvalidSubgroupOrder,
    SubgroupOrderNotCoprime {
        common_factor: u32,
    },
    DeclaredSubgroupOrderOutOfRange {
        maximum_inclusive: u32,
        actual: BigUint,
    },
    DeclaredSubgroupOrderDoesNotKillGenerator,
    DeclaredSubgroupOrderNotExact {
        declared: BigUint,
        actual: BigUint,
    },
    CertificateFailure(&'static str),
}

impl fmt::Display for PrimeGenus3TransferError {
    fn fmt(&self, out: &mut fmt::Formatter<'_>) -> fmt::Result {
        match self {
            Self::Geometry(error) => write!(out, "genus-three cover geometry failed: {error}"),
            Self::Jacobian(error) => write!(out, "genus-three Jacobian arithmetic failed: {error}"),
            Self::UnsupportedTransferPrimeRange {
                maximum_inclusive,
                actual,
            } => write!(
                out,
                "bounded genus-three transfer obligations support primes p <= {maximum_inclusive}; received p={actual}"
            ),
            Self::NonInvertibleDenominator { stage } => {
                write!(out, "noninvertible denominator during {stage}")
            }
            Self::GeneratorIsIdentity => write!(out, "named subgroup generator is the identity"),
            Self::InvalidSubgroupOrder => write!(out, "subgroup order must be positive"),
            Self::SubgroupOrderNotCoprime { common_factor } => write!(
                out,
                "generated-subgroup certificate requires cover degree coprime to the exact order (gcd={common_factor})"
            ),
            Self::DeclaredSubgroupOrderOutOfRange {
                maximum_inclusive,
                actual,
            } => write!(
                out,
                "declared subgroup order {actual} exceeds the checked Hasse upper bound {maximum_inclusive}"
            ),
            Self::DeclaredSubgroupOrderDoesNotKillGenerator => {
                write!(out, "declared subgroup order does not kill the named generator")
            }
            Self::DeclaredSubgroupOrderNotExact { declared, actual } => write!(
                out,
                "declared subgroup order {declared} is not exact; the first identity multiple is {actual}"
            ),
            Self::CertificateFailure(reason) => {
                write!(out, "genus-three transfer certificate failed: {reason}")
            }
        }
    }
}

impl std::error::Error for PrimeGenus3TransferError {
    fn source(&self) -> Option<&(dyn std::error::Error + 'static)> {
        match self {
            Self::Geometry(error) => Some(error),
            Self::Jacobian(error) => Some(error),
            _ => None,
        }
    }
}

impl From<PrimeGenus3QuadraticCoverError> for PrimeGenus3TransferError {
    fn from(error: PrimeGenus3QuadraticCoverError) -> Self {
        Self::Geometry(error)
    }
}

impl From<PrimeHyperellipticError> for PrimeGenus3TransferError {
    fn from(error: PrimeHyperellipticError) -> Self {
        Self::Jacobian(error)
    }
}

/// Replayable decomposition of the corrected pullback of one target point.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct PrimeGenus3PullbackCertificate {
    pub input: PrimeEllipticPointP,
    pub raw_finite_fiber: MumfordDivisorP,
    pub finite_infinity_class: MumfordDivisorP,
    pub finite_infinity_double: MumfordDivisorP,
    pub finite_infinity_is_two_torsion: bool,
    pub infinity_correction: MumfordDivisorP,
    pub pullback: MumfordDivisorP,
    pub canonical_formula_holds: bool,
}

/// Replayable reciprocal-support and infinity correction for the deck action.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct PrimeGenus3DeckCertificate {
    pub input: MumfordDivisorP,
    pub input_support_degree: usize,
    pub zero_support_multiplicity: usize,
    pub raw_reciprocal_transform: MumfordDivisorP,
    pub finite_infinity_class: MumfordDivisorP,
    pub infinity_correction: MumfordDivisorP,
    pub deck_transform: MumfordDivisorP,
    pub involution_holds: bool,
}

/// One irreducible closed-point component of a reduced support.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct PrimeGenus3ClosedPointPushforwardCertificate {
    pub support: FpPoly,
    pub degree: usize,
    pub multiplicity: usize,
    pub closed_point_image: PrimeEllipticPointP,
    pub multiplicity_image: PrimeEllipticPointP,
    pub frobenius_orbit_closed: bool,
    pub trace_frobenius_fixed: bool,
}

/// Replayable factorisation and component sum for an arbitrary reduced class.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct PrimeGenus3PushforwardCertificate {
    pub input: MumfordDivisorP,
    pub components: Vec<PrimeGenus3ClosedPointPushforwardCertificate>,
    pub reconstructed_support: FpPoly,
    pub component_image_sum: PrimeEllipticPointP,
    pub general_pushforward: PrimeEllipticPointP,
    pub support_reconstruction_holds: bool,
    pub component_sum_holds: bool,
}

/// Replayable certificate for `pi_* pi^* = [2]` on a checked target point.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct PrimeGenus3PullPushCertificate {
    pub input: PrimeEllipticPointP,
    pub pullback: MumfordDivisorP,
    pub pushforward: PrimeEllipticPointP,
    pub twice_input: PrimeEllipticPointP,
    pub identity_holds: bool,
}

/// Replayable certificate for `pi^* pi_* = 1 + tau_*` on a checked class.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct PrimeGenus3PushPullCertificate {
    pub input: MumfordDivisorP,
    pub pushforward: PrimeEllipticPointP,
    pub pullback: MumfordDivisorP,
    pub deck_transform: MumfordDivisorP,
    pub input_plus_deck: MumfordDivisorP,
    pub identity_holds: bool,
}

/// What the degree-two composition identity establishes for a declared order.
/// Exactness of that order remains an external premise.
#[derive(Clone, Debug, PartialEq, Eq)]
pub enum PrimeGenus3SubgroupTransferStatus {
    InjectiveIfExactSubgroupOrder {
        order: BigUint,
        degree_inverse_mod_order: BigUint,
    },
    KernelIntersectionUnresolved {
        order: BigUint,
        common_factor: u32,
    },
}

/// Executable exact-order transfer certificate for one named target point.
///
/// The bounded replay checks the first positive identity multiple directly;
/// it does not infer exactness from catalog metadata or claim primality of the
/// order.  When the exact order is odd, `pi_*pi^*=[2]` makes pullback
/// injective on the generated subgroup and `[2^-1]pi_*` recovers its points.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct PrimeGenus3GeneratedSubgroupTransferCertificate {
    pub claim_scope: &'static str,
    pub generator: PrimeEllipticPointP,
    pub exact_order: BigUint,
    pub map_degree: u32,
    pub degree_inverse_mod_order: BigUint,
    pub generator_is_on_target: bool,
    pub generator_is_nonidentity: bool,
    pub first_identity_multiple: BigUint,
    pub exact_order_verified: bool,
    pub pullback: MumfordDivisorP,
    pub pullback_is_nonidentity: bool,
    pub pullback_is_annihilated: bool,
    pub composition: PrimeGenus3PullPushCertificate,
    pub arbitrary_pushforward: PrimeEllipticPointP,
    pub arbitrary_norm_matches_composition: bool,
    pub recovered_generator: PrimeEllipticPointP,
    pub recovery_matches_generator: bool,
    pub order_primality_claimed: bool,
}

#[derive(Clone, Debug, PartialEq, Eq)]
struct FactorMultiplicity {
    support: FpPoly,
    multiplicity: usize,
}

#[derive(Clone, Debug, PartialEq, Eq)]
enum ResidueTargetPoint {
    Infinity,
    Affine { x: FpPoly, y: FpPoly },
}

#[derive(Clone, Debug)]
struct ClosedPointImage {
    point: PrimeEllipticPointP,
    orbit_closed: bool,
    trace_frobenius_fixed: bool,
}

#[derive(Clone, Debug)]
struct DeckTransformParts {
    input_support_degree: usize,
    zero_support_multiplicity: usize,
    raw_reciprocal_transform: MumfordDivisorP,
    finite_infinity_class: MumfordDivisorP,
    infinity_correction: MumfordDivisorP,
    deck_transform: MumfordDivisorP,
}

impl PrimeGenus3QuadraticCoverP {
    /// The class `[(0,0)-infinity]` of the second source point over `O_E`.
    pub fn finite_infinity_class(&self) -> Result<MumfordDivisorP, PrimeGenus3TransferError> {
        self.validate()?;
        MumfordDivisorP::try_from_point(self.source_curve(), &BigUint::zero(), &BigUint::zero())
            .map_err(Into::into)
    }

    /// Checked target negation.
    pub fn checked_target_neg(
        &self,
        point: &PrimeEllipticPointP,
    ) -> Result<PrimeEllipticPointP, PrimeGenus3TransferError> {
        self.validate_target_point(point)?;
        Ok(match point {
            PrimeEllipticPointP::Infinity => PrimeEllipticPointP::Infinity,
            PrimeEllipticPointP::Affine { x, y } => PrimeEllipticPointP::Affine {
                x: x.clone(),
                y: mod_neg(y, self.modulus()),
            },
        })
    }

    /// Checked affine short-Weierstrass addition on the target.
    pub fn checked_target_add(
        &self,
        left: &PrimeEllipticPointP,
        right: &PrimeEllipticPointP,
    ) -> Result<PrimeEllipticPointP, PrimeGenus3TransferError> {
        self.validate_target_point(left)?;
        self.validate_target_point(right)?;
        let (x1, y1, x2, y2) = match (left, right) {
            (PrimeEllipticPointP::Infinity, _) => return Ok(right.clone()),
            (_, PrimeEllipticPointP::Infinity) => return Ok(left.clone()),
            (
                PrimeEllipticPointP::Affine { x: x1, y: y1 },
                PrimeEllipticPointP::Affine { x: x2, y: y2 },
            ) => (x1, y1, x2, y2),
        };

        let p = self.modulus();
        let lambda = if x1 == x2 {
            if mod_add(y1, y2, p).is_zero() {
                return Ok(PrimeEllipticPointP::Infinity);
            }
            let numerator = mod_add(
                &mod_mul(&BigUint::from(3u32), &mod_square(x1, p), p),
                self.target_a(),
                p,
            );
            let denominator = mod_mul(&BigUint::from(2u32), y1, p);
            let inverse = fp_inv(&denominator, p).ok_or(
                PrimeGenus3TransferError::NonInvertibleDenominator {
                    stage: "target doubling",
                },
            )?;
            mod_mul(&numerator, &inverse, p)
        } else {
            let numerator = mod_sub(y2, y1, p);
            let denominator = mod_sub(x2, x1, p);
            let inverse = fp_inv(&denominator, p).ok_or(
                PrimeGenus3TransferError::NonInvertibleDenominator {
                    stage: "target addition",
                },
            )?;
            mod_mul(&numerator, &inverse, p)
        };
        let x3 = mod_sub(&mod_sub(&mod_square(&lambda, p), x1, p), x2, p);
        let y3 = mod_sub(&mod_mul(&lambda, &mod_sub(x1, &x3, p), p), y1, p);
        let result = PrimeEllipticPointP::Affine { x: x3, y: y3 };
        self.validate_target_point(&result)?;
        Ok(result)
    }

    /// Checked target scalar multiplication.
    pub fn checked_target_scalar_mul(
        &self,
        point: &PrimeEllipticPointP,
        scalar: &BigUint,
    ) -> Result<PrimeEllipticPointP, PrimeGenus3TransferError> {
        self.validate_target_point(point)?;
        let mut accumulator = PrimeEllipticPointP::Infinity;
        let mut addend = point.clone();
        for bit in 0..scalar.bits() {
            if scalar.bit(bit) {
                accumulator = self.checked_target_add(&accumulator, &addend)?;
            }
            if bit + 1 < scalar.bits() {
                addend = self.checked_target_add(&addend, &addend)?;
            }
        }
        Ok(accumulator)
    }

    /// Pull a rational target point class back, including the finite point
    /// over target infinity in the divisor-class normalization.
    pub fn pullback_point_class(
        &self,
        point: &PrimeEllipticPointP,
    ) -> Result<MumfordDivisorP, PrimeGenus3TransferError> {
        Ok(self.pullback_point_class_certificate(point)?.pullback)
    }

    /// Return the raw finite fibre, infinity correction, and canonical result.
    pub fn pullback_point_class_certificate(
        &self,
        point: &PrimeEllipticPointP,
    ) -> Result<PrimeGenus3PullbackCertificate, PrimeGenus3TransferError> {
        self.validate()?;
        self.validate_target_point(point)?;
        let source = self.source_curve();
        let finite_infinity_class = self.finite_infinity_class()?;
        let identity = MumfordDivisorP::try_identity(source)?;
        let finite_infinity_double = finite_infinity_class.checked_double(source)?;
        let finite_infinity_is_two_torsion =
            finite_infinity_double.checked_eq(&identity, source)?;
        if !finite_infinity_is_two_torsion {
            return Err(PrimeGenus3TransferError::CertificateFailure(
                "finite point over target infinity is not two-torsion",
            ));
        }
        let (raw_finite_fiber, infinity_correction, pullback, expected) = match point {
            PrimeEllipticPointP::Infinity => {
                let correction = finite_infinity_class.checked_neg(source)?;
                let corrected = finite_infinity_class.checked_add(&correction, source)?;
                (
                    finite_infinity_class.clone(),
                    correction,
                    corrected,
                    identity,
                )
            }
            PrimeEllipticPointP::Affine { x, y } => {
                let p = self.modulus();
                let raw_u = FpPoly::from_coeffs(
                    vec![self.gamma().clone(), mod_neg(x, p), BigUint::one()],
                    p.clone(),
                );
                let raw_v = FpPoly::from_coeffs(
                    vec![mod_neg(&mod_mul(self.gamma(), y, p), p), mod_mul(x, y, p)],
                    p.clone(),
                );
                let raw = MumfordDivisorP::try_from_polynomials(source, raw_u, raw_v)?;
                let correction = finite_infinity_class.checked_neg(source)?;
                let corrected = raw.checked_add(&correction, source)?;
                let expected_u = FpPoly::from_coeffs(
                    vec![
                        BigUint::zero(),
                        self.gamma().clone(),
                        mod_neg(x, p),
                        BigUint::one(),
                    ],
                    p.clone(),
                );
                let expected_v = FpPoly::from_coeffs(
                    vec![BigUint::zero(), BigUint::zero(), y.clone()],
                    p.clone(),
                );
                let expected =
                    MumfordDivisorP::try_from_polynomials(source, expected_u, expected_v)?;
                (raw, correction, corrected, expected)
            }
        };
        let canonical_formula_holds = pullback.checked_eq(&expected, source)?;
        if !canonical_formula_holds {
            return Err(PrimeGenus3TransferError::CertificateFailure(
                "corrected pullback differs from U=u(u^2-xu+gamma), V=y*u^2",
            ));
        }
        Ok(PrimeGenus3PullbackCertificate {
            input: point.clone(),
            raw_finite_fiber,
            finite_infinity_class,
            finite_infinity_double,
            finite_infinity_is_two_torsion,
            infinity_correction,
            pullback,
            canonical_formula_holds,
        })
    }

    /// Apply the deck involution to a canonical one-infinity divisor class.
    pub fn deck_transform(
        &self,
        divisor: &MumfordDivisorP,
    ) -> Result<MumfordDivisorP, PrimeGenus3TransferError> {
        Ok(self.deck_transform_parts(divisor)?.deck_transform)
    }

    /// Return the reciprocal finite support and degree-dependent correction.
    pub fn deck_transform_certificate(
        &self,
        divisor: &MumfordDivisorP,
    ) -> Result<PrimeGenus3DeckCertificate, PrimeGenus3TransferError> {
        let parts = self.deck_transform_parts(divisor)?;
        let twice = self
            .deck_transform_parts(&parts.deck_transform)?
            .deck_transform;
        let involution_holds = twice.checked_eq(divisor, self.source_curve())?;
        if !involution_holds {
            return Err(PrimeGenus3TransferError::CertificateFailure(
                "deck action is not an involution",
            ));
        }
        Ok(PrimeGenus3DeckCertificate {
            input: divisor.clone(),
            input_support_degree: parts.input_support_degree,
            zero_support_multiplicity: parts.zero_support_multiplicity,
            raw_reciprocal_transform: parts.raw_reciprocal_transform,
            finite_infinity_class: parts.finite_infinity_class,
            infinity_correction: parts.infinity_correction,
            deck_transform: parts.deck_transform,
            involution_holds,
        })
    }

    /// Push an arbitrary canonical reduced genus-three class to the target.
    pub fn pushforward_arbitrary_class(
        &self,
        divisor: &MumfordDivisorP,
    ) -> Result<PrimeEllipticPointP, PrimeGenus3TransferError> {
        self.validate()?;
        divisor.validate(self.source_curve())?;
        self.require_bounded_transfer_prime()?;
        let factors = self.factor_small_support(&divisor.u)?;
        let mut image = PrimeEllipticPointP::Infinity;
        for factor in factors {
            let closed_point = self.pushforward_irreducible_support(&factor.support, &divisor.v)?;
            let multiplicity_image = self.checked_target_scalar_mul(
                &closed_point.point,
                &BigUint::from(factor.multiplicity as u32),
            )?;
            image = self.checked_target_add(&image, &multiplicity_image)?;
        }
        Ok(image)
    }

    /// Reconstruct the complete support and retain every closed-point image.
    pub fn jacobian_pushforward_certificate(
        &self,
        divisor: &MumfordDivisorP,
    ) -> Result<PrimeGenus3PushforwardCertificate, PrimeGenus3TransferError> {
        self.validate()?;
        divisor.validate(self.source_curve())?;
        self.require_bounded_transfer_prime()?;
        let factors = self.factor_small_support(&divisor.u)?;
        let reconstructed_support = reconstruct_support(self.modulus(), &factors);
        let support_reconstruction_holds = reconstructed_support == divisor.u;
        if !support_reconstruction_holds {
            return Err(PrimeGenus3TransferError::CertificateFailure(
                "closed-point factors did not reconstruct the Mumford support",
            ));
        }

        let mut components = Vec::with_capacity(factors.len());
        let mut component_image_sum = PrimeEllipticPointP::Infinity;
        for factor in factors {
            let degree =
                factor
                    .support
                    .degree()
                    .ok_or(PrimeGenus3TransferError::CertificateFailure(
                        "closed-point support is the zero polynomial",
                    ))?;
            let closed_point = self.pushforward_irreducible_support(&factor.support, &divisor.v)?;
            let multiplicity_image = self.checked_target_scalar_mul(
                &closed_point.point,
                &BigUint::from(factor.multiplicity as u32),
            )?;
            component_image_sum =
                self.checked_target_add(&component_image_sum, &multiplicity_image)?;
            components.push(PrimeGenus3ClosedPointPushforwardCertificate {
                support: factor.support,
                degree,
                multiplicity: factor.multiplicity,
                closed_point_image: closed_point.point,
                multiplicity_image,
                frobenius_orbit_closed: closed_point.orbit_closed,
                trace_frobenius_fixed: closed_point.trace_frobenius_fixed,
            });
        }
        let general_pushforward = self.pushforward_arbitrary_class(divisor)?;
        let component_sum_holds = component_image_sum == general_pushforward;
        if !component_sum_holds {
            return Err(PrimeGenus3TransferError::CertificateFailure(
                "closed-point component sum differs from general pushforward",
            ));
        }
        Ok(PrimeGenus3PushforwardCertificate {
            input: divisor.clone(),
            components,
            reconstructed_support,
            component_image_sum,
            general_pushforward,
            support_reconstruction_holds,
            component_sum_holds,
        })
    }

    /// Check `pi_* pi^*=[2]` on one target point.
    pub fn pull_push_composition_certificate(
        &self,
        point: &PrimeEllipticPointP,
    ) -> Result<PrimeGenus3PullPushCertificate, PrimeGenus3TransferError> {
        self.validate()?;
        self.validate_target_point(point)?;
        self.require_bounded_transfer_prime()?;
        let pullback = self.pullback_point_class(point)?;
        let pushforward = self.pushforward_arbitrary_class(&pullback)?;
        let twice_input = self.checked_target_add(point, point)?;
        let identity_holds = pushforward == twice_input;
        if !identity_holds {
            return Err(PrimeGenus3TransferError::CertificateFailure(
                "pi_* pi^* = [2] failed",
            ));
        }
        Ok(PrimeGenus3PullPushCertificate {
            input: point.clone(),
            pullback,
            pushforward,
            twice_input,
            identity_holds,
        })
    }

    /// Check `pi^* pi_*=1+tau_*` on one arbitrary canonical class.
    pub fn push_pull_composition_certificate(
        &self,
        divisor: &MumfordDivisorP,
    ) -> Result<PrimeGenus3PushPullCertificate, PrimeGenus3TransferError> {
        self.validate()?;
        divisor.validate(self.source_curve())?;
        self.require_bounded_transfer_prime()?;
        let pushforward = self.pushforward_arbitrary_class(divisor)?;
        let pullback = self.pullback_point_class(&pushforward)?;
        let deck_transform = self.deck_transform(divisor)?;
        let input_plus_deck = divisor.checked_add(&deck_transform, self.source_curve())?;
        let identity_holds = pullback.checked_eq(&input_plus_deck, self.source_curve())?;
        if !identity_holds {
            return Err(PrimeGenus3TransferError::CertificateFailure(
                "pi^* pi_* = 1 + tau_* failed",
            ));
        }
        Ok(PrimeGenus3PushPullCertificate {
            input: divisor.clone(),
            pushforward,
            pullback,
            deck_transform,
            input_plus_deck,
            identity_holds,
        })
    }

    /// Classify the consequence of `pi_*pi^*=[2]` for a declared order.
    /// The bounded transfer route is required because this status depends on
    /// the implemented composition, not on cover existence alone.
    pub fn subgroup_transfer_status(
        &self,
        order: &BigUint,
    ) -> Result<PrimeGenus3SubgroupTransferStatus, PrimeGenus3TransferError> {
        self.validate()?;
        if order.is_zero() {
            return Err(PrimeGenus3TransferError::InvalidSubgroupOrder);
        }
        self.require_bounded_transfer_prime()?;
        if order.bit(0) {
            let inverse = (order + BigUint::one()) / 2u32;
            Ok(
                PrimeGenus3SubgroupTransferStatus::InjectiveIfExactSubgroupOrder {
                    order: order.clone(),
                    degree_inverse_mod_order: inverse,
                },
            )
        } else {
            Ok(
                PrimeGenus3SubgroupTransferStatus::KernelIntersectionUnresolved {
                    order: order.clone(),
                    common_factor: 2,
                },
            )
        }
    }

    /// Replay exact order and the degree-two recovery identity for one named
    /// rational target generator.
    ///
    /// This is deliberately bounded with the arbitrary-class norm.  Exact
    /// order is checked by adding the generator until its first positive
    /// identity multiple, through a deterministic Hasse upper bound.  No
    /// primality property of `exact_order` is assumed or reported.
    pub fn generated_subgroup_transfer_certificate(
        &self,
        generator: &PrimeEllipticPointP,
        exact_order: &BigUint,
    ) -> Result<PrimeGenus3GeneratedSubgroupTransferCertificate, PrimeGenus3TransferError> {
        self.validate()?;
        if exact_order.is_zero() {
            return Err(PrimeGenus3TransferError::InvalidSubgroupOrder);
        }
        self.validate_target_point(generator)?;
        if *generator == PrimeEllipticPointP::Infinity {
            return Err(PrimeGenus3TransferError::GeneratorIsIdentity);
        }
        self.require_bounded_transfer_prime()?;

        let prime = self
            .modulus()
            .to_u32()
            .expect("bounded transfer prime fits u32");
        let maximum_inclusive = hasse_upper_bound(prime);
        let order_word = exact_order
            .to_u32()
            .filter(|order| *order <= maximum_inclusive)
            .ok_or(PrimeGenus3TransferError::DeclaredSubgroupOrderOutOfRange {
                maximum_inclusive,
                actual: exact_order.clone(),
            })?;
        let degree_inverse_mod_order = match self.subgroup_transfer_status(exact_order)? {
            PrimeGenus3SubgroupTransferStatus::InjectiveIfExactSubgroupOrder {
                degree_inverse_mod_order,
                ..
            } => degree_inverse_mod_order,
            PrimeGenus3SubgroupTransferStatus::KernelIntersectionUnresolved {
                common_factor,
                ..
            } => {
                return Err(PrimeGenus3TransferError::SubgroupOrderNotCoprime { common_factor });
            }
        };

        let mut multiple = PrimeEllipticPointP::Infinity;
        let mut first_identity_multiple = None;
        for index in 1..=order_word {
            multiple = self.checked_target_add(&multiple, generator)?;
            if multiple == PrimeEllipticPointP::Infinity {
                first_identity_multiple = Some(index);
                break;
            }
        }
        let first_identity_multiple = match first_identity_multiple {
            None => {
                return Err(PrimeGenus3TransferError::DeclaredSubgroupOrderDoesNotKillGenerator);
            }
            Some(actual) if actual != order_word => {
                return Err(PrimeGenus3TransferError::DeclaredSubgroupOrderNotExact {
                    declared: exact_order.clone(),
                    actual: BigUint::from(actual),
                });
            }
            Some(actual) => BigUint::from(actual),
        };

        let pullback = self.pullback_point_class(generator)?;
        let pullback_is_nonidentity = !pullback.is_identity();
        if !pullback_is_nonidentity {
            return Err(PrimeGenus3TransferError::CertificateFailure(
                "named nonidentity generator had identity pullback",
            ));
        }
        let pullback_is_annihilated = pullback
            .checked_scalar_mul(exact_order, self.source_curve())?
            .is_identity();
        if !pullback_is_annihilated {
            return Err(PrimeGenus3TransferError::CertificateFailure(
                "exact order did not kill the generator pullback",
            ));
        }

        let composition = self.pull_push_composition_certificate(generator)?;
        if composition.pullback != pullback {
            return Err(PrimeGenus3TransferError::CertificateFailure(
                "composition certificate used a different pullback witness",
            ));
        }
        let arbitrary_pushforward = self.pushforward_arbitrary_class(&pullback)?;
        let arbitrary_norm_matches_composition = arbitrary_pushforward == composition.pushforward;
        if !arbitrary_norm_matches_composition {
            return Err(PrimeGenus3TransferError::CertificateFailure(
                "arbitrary norm differs from the composition witness",
            ));
        }
        let recovered_generator =
            self.checked_target_scalar_mul(&arbitrary_pushforward, &degree_inverse_mod_order)?;
        let recovery_matches_generator = recovered_generator == *generator;
        if !recovery_matches_generator {
            return Err(PrimeGenus3TransferError::CertificateFailure(
                "degree-inverse pushforward did not recover the named generator",
            ));
        }

        Ok(PrimeGenus3GeneratedSubgroupTransferCertificate {
            claim_scope: "pullback_is_injective_on_the_named_exact_order_generated_subgroup; order_primality_not_claimed",
            generator: generator.clone(),
            exact_order: exact_order.clone(),
            map_degree: 2,
            degree_inverse_mod_order,
            generator_is_on_target: true,
            generator_is_nonidentity: true,
            first_identity_multiple,
            exact_order_verified: true,
            pullback,
            pullback_is_nonidentity,
            pullback_is_annihilated,
            composition,
            arbitrary_pushforward,
            arbitrary_norm_matches_composition,
            recovered_generator,
            recovery_matches_generator,
            order_primality_claimed: false,
        })
    }

    fn require_bounded_transfer_prime(&self) -> Result<(), PrimeGenus3TransferError> {
        if self.modulus() > &BigUint::from(MAX_GENUS3_TRANSFER_PRIME) {
            return Err(PrimeGenus3TransferError::UnsupportedTransferPrimeRange {
                maximum_inclusive: MAX_GENUS3_TRANSFER_PRIME,
                actual: self.modulus().clone(),
            });
        }
        Ok(())
    }

    fn deck_transform_parts(
        &self,
        divisor: &MumfordDivisorP,
    ) -> Result<DeckTransformParts, PrimeGenus3TransferError> {
        self.validate()?;
        divisor.validate(self.source_curve())?;
        let p = self.modulus();
        let input_support_degree = divisor.u.degree().expect("validated nonzero support");
        let coordinate = FpPoly::x(p.clone());
        let (zero_support_multiplicity, nonzero_support) = if divisor.u.coeff(0).is_zero() {
            let (quotient, remainder) = divisor.u.divrem(&coordinate);
            if !remainder.is_zero() || quotient.coeff(0).is_zero() {
                return Err(PrimeGenus3TransferError::CertificateFailure(
                    "zero support is not a single exact factor",
                ));
            }
            (1usize, quotient)
        } else {
            (0usize, divisor.u.clone())
        };
        let nonzero_degree = nonzero_support
            .degree()
            .expect("division of nonzero support remains nonzero");
        let constant = nonzero_support.coeff(0);
        let constant_inverse =
            fp_inv(&constant, p).ok_or(PrimeGenus3TransferError::NonInvertibleDenominator {
                stage: "deck reciprocal support normalization",
            })?;

        let mut reciprocal_coefficients = vec![BigUint::zero(); nonzero_degree + 1];
        let mut gamma_power = BigUint::one();
        for index in 0..=nonzero_degree {
            reciprocal_coefficients[nonzero_degree - index] = mod_mul(
                &mod_mul(&nonzero_support.coeff(index), &gamma_power, p),
                &constant_inverse,
                p,
            );
            gamma_power = mod_mul(&gamma_power, self.gamma(), p);
        }
        let reciprocal_support = FpPoly::from_coeffs(reciprocal_coefficients, p.clone());

        let gamma_inverse =
            fp_inv(self.gamma(), p).ok_or(PrimeGenus3TransferError::NonInvertibleDenominator {
                stage: "deck ordinate gamma inverse",
            })?;
        let gamma_inverse_squared = mod_square(&gamma_inverse, p);
        let mut transformed_v_coefficients = vec![BigUint::zero(); 5];
        let mut gamma_power = BigUint::one();
        if let Some(v_degree) = divisor.v.degree() {
            for index in 0..=v_degree {
                let coefficient = mod_mul(
                    &mod_mul(&divisor.v.coeff(index), &gamma_power, p),
                    &gamma_inverse_squared,
                    p,
                );
                transformed_v_coefficients[4 - index] = coefficient;
                gamma_power = mod_mul(&gamma_power, self.gamma(), p);
            }
        }
        let transformed_v =
            FpPoly::from_coeffs(transformed_v_coefficients, p.clone()).rem(&reciprocal_support);
        let raw_reciprocal_transform = MumfordDivisorP::try_from_polynomials(
            self.source_curve(),
            reciprocal_support,
            transformed_v,
        )?;
        let finite_infinity_class = self.finite_infinity_class()?;
        let infinity_correction = finite_infinity_class
            .checked_scalar_mul(
                &BigUint::from(input_support_degree as u32),
                self.source_curve(),
            )?
            .checked_neg(self.source_curve())?;
        let deck_transform =
            raw_reciprocal_transform.checked_add(&infinity_correction, self.source_curve())?;
        Ok(DeckTransformParts {
            input_support_degree,
            zero_support_multiplicity,
            raw_reciprocal_transform,
            finite_infinity_class,
            infinity_correction,
            deck_transform,
        })
    }

    fn factor_small_support(
        &self,
        polynomial: &FpPoly,
    ) -> Result<Vec<FactorMultiplicity>, PrimeGenus3TransferError> {
        self.require_bounded_transfer_prime()?;
        if polynomial.p != *self.modulus() {
            return Err(PrimeGenus3TransferError::CertificateFailure(
                "support polynomial belongs to another field",
            ));
        }
        let degree = polynomial
            .degree()
            .ok_or(PrimeGenus3TransferError::CertificateFailure(
                "cannot factor the zero support polynomial",
            ))?;
        if degree > 3 || polynomial.lead() != BigUint::one() {
            return Err(PrimeGenus3TransferError::CertificateFailure(
                "small-support factorization requires a monic polynomial of degree at most three",
            ));
        }
        let prime = self
            .modulus()
            .to_u32()
            .ok_or(PrimeGenus3TransferError::CertificateFailure(
                "bounded transfer prime does not fit u32",
            ))?;
        let mut remaining = polynomial.clone();
        let mut factors = Vec::<FactorMultiplicity>::new();
        for root_word in 0..prime {
            let root = BigUint::from(root_word);
            let mut multiplicity = 0usize;
            while remaining.degree().is_some_and(|d| d > 0) && remaining.eval(&root).is_zero() {
                let linear = FpPoly::from_coeffs(
                    vec![mod_neg(&root, self.modulus()), BigUint::one()],
                    self.modulus().clone(),
                );
                let (quotient, remainder) = remaining.divrem(&linear);
                if !remainder.is_zero() {
                    return Err(PrimeGenus3TransferError::CertificateFailure(
                        "base-field root did not divide support exactly",
                    ));
                }
                remaining = quotient;
                multiplicity += 1;
            }
            if multiplicity > 0 {
                factors.push(FactorMultiplicity {
                    support: FpPoly::from_coeffs(
                        vec![mod_neg(&root, self.modulus()), BigUint::one()],
                        self.modulus().clone(),
                    ),
                    multiplicity,
                });
            }
        }
        match remaining.degree() {
            Some(0) => {
                if remaining != FpPoly::one(self.modulus().clone()) {
                    return Err(PrimeGenus3TransferError::CertificateFailure(
                        "factorization left a nonunit constant",
                    ));
                }
            }
            Some(1) => {
                return Err(PrimeGenus3TransferError::CertificateFailure(
                    "complete base-field scan left a linear factor",
                ));
            }
            Some(2 | 3) => factors.push(FactorMultiplicity {
                support: remaining,
                multiplicity: 1,
            }),
            Some(_) | None => {
                return Err(PrimeGenus3TransferError::CertificateFailure(
                    "factorization left an invalid residual support",
                ));
            }
        }
        if reconstruct_support(self.modulus(), &factors) != *polynomial {
            return Err(PrimeGenus3TransferError::CertificateFailure(
                "small-support factorization did not reconstruct the input",
            ));
        }
        Ok(factors)
    }

    fn pushforward_irreducible_support(
        &self,
        factor: &FpPoly,
        source_v: &FpPoly,
    ) -> Result<ClosedPointImage, PrimeGenus3TransferError> {
        let degree = factor
            .degree()
            .ok_or(PrimeGenus3TransferError::CertificateFailure(
                "zero residue-field modulus",
            ))?;
        if degree == 1 {
            let root = mod_neg(&factor.coeff(0), self.modulus());
            let v = source_v.eval(&root);
            let point = self.map_source_point(&PrimeGenus3SourcePointP::Affine { u: root, v })?;
            return Ok(ClosedPointImage {
                point,
                orbit_closed: true,
                trace_frobenius_fixed: true,
            });
        }
        if !(2..=3).contains(&degree) {
            return Err(PrimeGenus3TransferError::CertificateFailure(
                "residue-field support degree exceeds three",
            ));
        }

        let coordinate = FpPoly::x(self.modulus().clone()).rem(factor);
        let coordinate_inverse = residue_inverse(&coordinate, factor)?;
        let x = coordinate
            .add(&residue_mul(
                &FpPoly::constant(self.gamma().clone(), self.modulus().clone()),
                &coordinate_inverse,
                factor,
            ))
            .rem(factor);
        let coordinate_inverse_squared =
            residue_mul(&coordinate_inverse, &coordinate_inverse, factor);
        let y = residue_mul(&source_v.rem(factor), &coordinate_inverse_squared, factor);
        let point = ResidueTargetPoint::Affine { x, y };
        if !self.residue_target_is_on_curve(&point, factor) {
            return Err(PrimeGenus3TransferError::CertificateFailure(
                "residue-field image is not on the elliptic target",
            ));
        }

        let mut trace = ResidueTargetPoint::Infinity;
        let mut conjugate = point.clone();
        for _ in 0..degree {
            trace = self.residue_target_add(&trace, &conjugate, factor)?;
            conjugate = residue_frobenius(&conjugate, self.modulus(), factor);
        }
        let orbit_closed = conjugate == point;
        if !orbit_closed {
            return Err(PrimeGenus3TransferError::CertificateFailure(
                "residue-field Frobenius orbit did not close",
            ));
        }
        let trace_frobenius_fixed = residue_frobenius(&trace, self.modulus(), factor) == trace;
        if !trace_frobenius_fixed {
            return Err(PrimeGenus3TransferError::CertificateFailure(
                "closed-point trace is not Frobenius fixed",
            ));
        }
        let point = self.residue_point_to_base(&trace)?;
        Ok(ClosedPointImage {
            point,
            orbit_closed,
            trace_frobenius_fixed,
        })
    }

    fn residue_target_is_on_curve(&self, point: &ResidueTargetPoint, modulus: &FpPoly) -> bool {
        let ResidueTargetPoint::Affine { x, y } = point else {
            return true;
        };
        let y_squared = residue_mul(y, y, modulus);
        let x_squared = residue_mul(x, x, modulus);
        let x_cubed = residue_mul(&x_squared, x, modulus);
        let a_x = residue_mul(
            &FpPoly::constant(self.target_a().clone(), self.modulus().clone()),
            x,
            modulus,
        );
        let rhs = x_cubed
            .add(&a_x)
            .add(&FpPoly::constant(
                self.target_b().clone(),
                self.modulus().clone(),
            ))
            .rem(modulus);
        y_squared == rhs
    }

    fn residue_target_add(
        &self,
        left: &ResidueTargetPoint,
        right: &ResidueTargetPoint,
        modulus: &FpPoly,
    ) -> Result<ResidueTargetPoint, PrimeGenus3TransferError> {
        if !self.residue_target_is_on_curve(left, modulus)
            || !self.residue_target_is_on_curve(right, modulus)
        {
            return Err(PrimeGenus3TransferError::CertificateFailure(
                "residue-field addition received an off-curve point",
            ));
        }
        let result = match (left, right) {
            (ResidueTargetPoint::Infinity, point) | (point, ResidueTargetPoint::Infinity) => {
                point.clone()
            }
            (
                ResidueTargetPoint::Affine { x: x1, y: y1 },
                ResidueTargetPoint::Affine { x: x2, y: y2 },
            ) => {
                let lambda = if x1 == x2 {
                    if y1.add(y2).rem(modulus).is_zero() {
                        return Ok(ResidueTargetPoint::Infinity);
                    }
                    let numerator = residue_mul(
                        &FpPoly::constant(BigUint::from(3u32), self.modulus().clone()),
                        &residue_mul(x1, x1, modulus),
                        modulus,
                    )
                    .add(&FpPoly::constant(
                        self.target_a().clone(),
                        self.modulus().clone(),
                    ))
                    .rem(modulus);
                    let denominator = residue_mul(
                        &FpPoly::constant(BigUint::from(2u32), self.modulus().clone()),
                        y1,
                        modulus,
                    );
                    residue_mul(
                        &numerator,
                        &residue_inverse(&denominator, modulus)?,
                        modulus,
                    )
                } else {
                    let numerator = y2.sub(y1).rem(modulus);
                    let denominator = x2.sub(x1).rem(modulus);
                    residue_mul(
                        &numerator,
                        &residue_inverse(&denominator, modulus)?,
                        modulus,
                    )
                };
                let x3 = residue_mul(&lambda, &lambda, modulus)
                    .sub(x1)
                    .sub(x2)
                    .rem(modulus);
                let y3 = residue_mul(&lambda, &x1.sub(&x3).rem(modulus), modulus)
                    .sub(y1)
                    .rem(modulus);
                ResidueTargetPoint::Affine { x: x3, y: y3 }
            }
        };
        if !self.residue_target_is_on_curve(&result, modulus) {
            return Err(PrimeGenus3TransferError::CertificateFailure(
                "residue-field addition left the curve",
            ));
        }
        Ok(result)
    }

    fn residue_point_to_base(
        &self,
        point: &ResidueTargetPoint,
    ) -> Result<PrimeEllipticPointP, PrimeGenus3TransferError> {
        let base_coordinate = |value: &FpPoly| match value.degree() {
            None => Ok(BigUint::zero()),
            Some(0) => Ok(value.coeff(0)),
            Some(_) => Err(PrimeGenus3TransferError::CertificateFailure(
                "Frobenius-fixed residue-field coordinate is not constant",
            )),
        };
        let result = match point {
            ResidueTargetPoint::Infinity => PrimeEllipticPointP::Infinity,
            ResidueTargetPoint::Affine { x, y } => PrimeEllipticPointP::Affine {
                x: base_coordinate(x)?,
                y: base_coordinate(y)?,
            },
        };
        self.validate_target_point(&result)?;
        Ok(result)
    }
}

fn reconstruct_support(p: &BigUint, factors: &[FactorMultiplicity]) -> FpPoly {
    let mut product = FpPoly::one(p.clone());
    for factor in factors {
        for _ in 0..factor.multiplicity {
            product = product.mul(&factor.support);
        }
    }
    product
}

fn residue_mul(left: &FpPoly, right: &FpPoly, modulus: &FpPoly) -> FpPoly {
    left.mul(right).rem(modulus)
}

fn residue_inverse(value: &FpPoly, modulus: &FpPoly) -> Result<FpPoly, PrimeGenus3TransferError> {
    let (gcd, coefficient, _) = value.ext_gcd(modulus);
    if gcd != FpPoly::one(modulus.p.clone()) {
        return Err(PrimeGenus3TransferError::NonInvertibleDenominator {
            stage: "residue-field inversion",
        });
    }
    Ok(coefficient.rem(modulus))
}

fn residue_frobenius(
    point: &ResidueTargetPoint,
    p: &BigUint,
    modulus: &FpPoly,
) -> ResidueTargetPoint {
    match point {
        ResidueTargetPoint::Infinity => ResidueTargetPoint::Infinity,
        ResidueTargetPoint::Affine { x, y } => ResidueTargetPoint::Affine {
            x: x.pow_mod(p, modulus),
            y: y.pow_mod(p, modulus),
        },
    }
}

fn mod_add(left: &BigUint, right: &BigUint, p: &BigUint) -> BigUint {
    (left + right) % p
}

fn mod_sub(left: &BigUint, right: &BigUint, p: &BigUint) -> BigUint {
    (left + p - right % p) % p
}

fn mod_neg(value: &BigUint, p: &BigUint) -> BigUint {
    if value.is_zero() {
        BigUint::zero()
    } else {
        (p - value % p) % p
    }
}

fn mod_mul(left: &BigUint, right: &BigUint, p: &BigUint) -> BigUint {
    left * right % p
}

fn mod_square(value: &BigUint, p: &BigUint) -> BigUint {
    mod_mul(value, value, p)
}

fn hasse_upper_bound(prime: u32) -> u32 {
    let radicand = 4 * prime;
    let mut square_root_floor = 0u32;
    while (square_root_floor + 1) * (square_root_floor + 1) <= radicand {
        square_root_floor += 1;
    }
    prime + 1 + square_root_floor
}

#[cfg(test)]
mod tests {
    use super::*;

    fn b(value: u32) -> BigUint {
        BigUint::from(value)
    }

    fn f5_cover() -> PrimeGenus3QuadraticCoverP {
        PrimeGenus3QuadraticCoverP::try_new(b(5), b(0), b(1), b(1)).unwrap()
    }

    #[test]
    fn corrected_pullback_uses_the_finite_infinity_class() {
        let cover = f5_cover();
        let point = PrimeEllipticPointP::Affine { x: b(0), y: b(1) };
        let certificate = cover.pullback_point_class_certificate(&point).unwrap();
        assert!(certificate.canonical_formula_holds);
        assert!(certificate.finite_infinity_is_two_torsion);
        assert!(certificate.finite_infinity_double.is_identity());
        assert_eq!(
            certificate.raw_finite_fiber.u.coeffs,
            vec![b(1), b(0), b(1)]
        );
        assert_eq!(certificate.raw_finite_fiber.v.coeffs, vec![b(4)]);
        assert_eq!(certificate.finite_infinity_class.u.coeffs, vec![b(0), b(1)]);
        assert_eq!(certificate.pullback.u.coeffs, vec![b(0), b(1), b(0), b(1)]);
        assert_eq!(certificate.pullback.v.coeffs, vec![b(0), b(0), b(1)]);
        assert_ne!(certificate.raw_finite_fiber, certificate.pullback);

        let infinity = cover
            .pullback_point_class_certificate(&PrimeEllipticPointP::Infinity)
            .unwrap();
        assert_eq!(infinity.raw_finite_fiber, infinity.finite_infinity_class);
        assert_eq!(
            infinity.infinity_correction,
            infinity
                .finite_infinity_class
                .checked_neg(cover.source_curve())
                .unwrap()
        );
        assert!(infinity.pullback.is_identity());
    }

    #[test]
    fn bounded_norm_handles_repeated_and_irreducible_support() {
        let cover = f5_cover();
        let branch = PrimeEllipticPointP::Affine { x: b(2), y: b(2) };
        let repeated = cover.pullback_point_class(&branch).unwrap();
        let repeated_certificate = cover.jacobian_pushforward_certificate(&repeated).unwrap();
        assert!(repeated_certificate.support_reconstruction_holds);
        assert!(repeated_certificate.component_sum_holds);
        assert!(repeated_certificate
            .components
            .iter()
            .any(|component| component.multiplicity > 1));

        let irreducible_fiber = cover
            .pullback_point_class(&PrimeEllipticPointP::Affine { x: b(4), y: b(0) })
            .unwrap();
        let irreducible_fiber_certificate = cover
            .jacobian_pushforward_certificate(&irreducible_fiber)
            .unwrap();
        assert!(irreducible_fiber_certificate
            .components
            .iter()
            .any(|component| component.degree == 2));

        let nonsplit = MumfordDivisorP::try_from_polynomials(
            cover.source_curve(),
            FpPoly::from_coeffs(vec![b(3), b(3), b(1)], b(5)),
            FpPoly::zero(b(5)),
        )
        .unwrap();
        let nonsplit_certificate = cover.jacobian_pushforward_certificate(&nonsplit).unwrap();
        assert_eq!(nonsplit_certificate.components.len(), 1);
        assert_eq!(nonsplit_certificate.components[0].degree, 2);
        assert!(nonsplit_certificate.components[0].frobenius_orbit_closed);
        assert!(nonsplit_certificate.components[0].trace_frobenius_fixed);
    }

    #[test]
    fn deck_and_both_compositions_hold_on_the_f5_fixture() {
        let cover = f5_cover();
        let point = PrimeEllipticPointP::Affine { x: b(2), y: b(2) };
        let pullback = cover.pullback_point_class(&point).unwrap();
        assert!(
            cover
                .deck_transform_certificate(&pullback)
                .unwrap()
                .involution_holds
        );
        assert!(
            cover
                .pull_push_composition_certificate(&point)
                .unwrap()
                .identity_holds
        );
        assert!(
            cover
                .push_pull_composition_certificate(&pullback)
                .unwrap()
                .identity_holds
        );

        let identity = MumfordDivisorP::try_identity(cover.source_curve()).unwrap();
        let finite_infinity = cover.finite_infinity_class().unwrap();
        let generic = MumfordDivisorP::try_from_point(cover.source_curve(), &b(2), &b(1)).unwrap();
        let nonsplit = MumfordDivisorP::try_from_polynomials(
            cover.source_curve(),
            FpPoly::from_coeffs(vec![b(3), b(3), b(1)], b(5)),
            FpPoly::zero(b(5)),
        )
        .unwrap();
        for divisor in [&identity, &finite_infinity, &generic, &nonsplit] {
            assert!(
                cover
                    .deck_transform_certificate(divisor)
                    .unwrap()
                    .involution_holds
            );
        }
    }

    #[test]
    fn exact_generated_subgroup_certificate_replays_order_and_recovery() {
        let cover = f5_cover();
        let generator = PrimeEllipticPointP::Affine { x: b(0), y: b(1) };
        let certificate = cover
            .generated_subgroup_transfer_certificate(&generator, &b(3))
            .unwrap();
        assert_eq!(
            certificate.claim_scope,
            "pullback_is_injective_on_the_named_exact_order_generated_subgroup; order_primality_not_claimed"
        );
        assert_eq!(certificate.generator, generator);
        assert_eq!(certificate.exact_order, b(3));
        assert_eq!(certificate.map_degree, 2);
        assert_eq!(certificate.degree_inverse_mod_order, b(2));
        assert_eq!(certificate.first_identity_multiple, b(3));
        assert!(certificate.generator_is_on_target);
        assert!(certificate.generator_is_nonidentity);
        assert!(certificate.exact_order_verified);
        assert!(certificate.pullback_is_nonidentity);
        assert!(certificate.pullback_is_annihilated);
        assert!(certificate.composition.identity_holds);
        assert!(certificate.arbitrary_norm_matches_composition);
        assert_eq!(
            certificate.arbitrary_pushforward,
            certificate.composition.pushforward
        );
        assert_eq!(certificate.recovered_generator, generator);
        assert!(certificate.recovery_matches_generator);
        assert!(!certificate.order_primality_claimed);

        assert_eq!(
            cover.generated_subgroup_transfer_certificate(&PrimeEllipticPointP::Infinity, &b(1),),
            Err(PrimeGenus3TransferError::GeneratorIsIdentity)
        );
        assert_eq!(
            cover.generated_subgroup_transfer_certificate(&generator, &b(6)),
            Err(PrimeGenus3TransferError::SubgroupOrderNotCoprime { common_factor: 2 })
        );
        assert_eq!(
            cover.generated_subgroup_transfer_certificate(&generator, &b(9)),
            Err(PrimeGenus3TransferError::DeclaredSubgroupOrderNotExact {
                declared: b(9),
                actual: b(3),
            })
        );
        assert_eq!(hasse_upper_bound(5), 10);
        assert_eq!(hasse_upper_bound(257), 290);
        assert_eq!(
            cover.generated_subgroup_transfer_certificate(&generator, &b(11)),
            Err(PrimeGenus3TransferError::DeclaredSubgroupOrderOutOfRange {
                maximum_inclusive: 10,
                actual: b(11),
            })
        );
    }

    #[test]
    fn transfer_range_is_structured_and_does_not_block_pullback_or_deck() {
        let supported = PrimeGenus3QuadraticCoverP::try_new(b(257), b(0), b(1), b(1)).unwrap();
        let identity = MumfordDivisorP::try_identity(supported.source_curve()).unwrap();
        assert_eq!(
            supported.pushforward_arbitrary_class(&identity).unwrap(),
            PrimeEllipticPointP::Infinity
        );

        let unsupported = PrimeGenus3QuadraticCoverP::try_new(b(263), b(0), b(1), b(1)).unwrap();
        let target_identity = PrimeEllipticPointP::Infinity;
        let pullback = unsupported.pullback_point_class(&target_identity).unwrap();
        assert_eq!(
            pullback,
            MumfordDivisorP::try_identity(unsupported.source_curve()).unwrap()
        );
        assert_eq!(unsupported.deck_transform(&pullback).unwrap(), pullback);
        assert_eq!(
            unsupported
                .pushforward_arbitrary_class(&pullback)
                .unwrap_err(),
            PrimeGenus3TransferError::UnsupportedTransferPrimeRange {
                maximum_inclusive: 257,
                actual: b(263),
            }
        );
        assert_eq!(
            unsupported
                .pull_push_composition_certificate(&target_identity)
                .unwrap_err(),
            PrimeGenus3TransferError::UnsupportedTransferPrimeRange {
                maximum_inclusive: 257,
                actual: b(263),
            }
        );
        assert_eq!(
            unsupported.subgroup_transfer_status(&BigUint::zero()),
            Err(PrimeGenus3TransferError::InvalidSubgroupOrder)
        );
        assert!(matches!(
            unsupported.pull_push_composition_certificate(&PrimeEllipticPointP::Affine {
                x: b(0),
                y: b(0)
            }),
            Err(PrimeGenus3TransferError::Geometry(
                PrimeGenus3QuadraticCoverError::TargetPointNotOnCurve
            ))
        ));
        let wrong_field_identity = MumfordDivisorP::identity(b(257));
        assert!(matches!(
            unsupported.pushforward_arbitrary_class(&wrong_field_identity),
            Err(PrimeGenus3TransferError::Jacobian(
                PrimeHyperellipticError::DivisorPolynomialFieldMismatch { .. }
            ))
        ));
    }
}
