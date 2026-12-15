//! Complete implementation-separated oracle for the rational F5 genus-three cover.
//!
//! The exact fixture is
//!
//! ```text
//! E : y^2 = x^3 + 1,
//! H : v^2 = u^7 + 3*u^5 + u^4 + 3*u^3 + u,
//! pi(u,v) = ((u^2+1)/u, v/u^2).
//! ```
//!
//! The inner module imports no production field, polynomial, Mumford,
//! Jacobian, or transfer code.  It enumerates canonical divisors and derives
//! the complete group table from principal divisors of `A(u)+B(u)*v` in
//! `L(9*infinity)=<1,u,u^2,u^3,u^4,v,u*v>`.  Production objects are built
//! only after that table, all induced maps, both compositions, and the
//! mutation refusals are complete.  This is exhaustive evidence for one
//! small public fixture, not a family-wide theorem, solver, scaling result,
//! or computational-advantage claim.

const FIXTURE_EC1: &str = "EC1P3Cfphe20cb33f3186";
const FIXTURE_MODEL_JSON: &str =
    "{\"a\":\"0\",\"b\":\"1\",\"field\":\"fp-5\",\"form\":\"y^2=x^3+a*x+b\",\"p\":\"5\",\"v\":\"1\"}";
const FIXTURE_MODEL_SHA256: &str =
    "0388b21e05d1f549724ddbaa09467e992d75c51e9ce10f1afca24b685d2b2b97";

mod independent {
    use std::collections::{BTreeMap, HashMap};

    const P: u8 = 5;
    const MAX_POLY_COEFFICIENTS: usize = 24;
    const MAX_POLE: usize = 9;

    #[derive(Clone, Copy, Debug, Hash, PartialEq, Eq, PartialOrd, Ord)]
    pub(super) struct Poly {
        coefficients: [u8; MAX_POLY_COEFFICIENTS],
    }

    impl Poly {
        fn zero() -> Self {
            Self {
                coefficients: [0; MAX_POLY_COEFFICIENTS],
            }
        }

        fn one() -> Self {
            Self::from_coefficients(&[1])
        }

        fn x() -> Self {
            Self::from_coefficients(&[0, 1])
        }

        pub(super) fn from_coefficients(coefficients: &[u8]) -> Self {
            assert!(coefficients.len() <= MAX_POLY_COEFFICIENTS);
            let mut result = Self::zero();
            for (index, coefficient) in coefficients.iter().copied().enumerate() {
                result.coefficients[index] = coefficient % P;
            }
            result
        }

        pub(super) fn coefficient(self, index: usize) -> u8 {
            self.coefficients[index]
        }

        fn degree(self) -> Option<usize> {
            self.coefficients
                .iter()
                .rposition(|coefficient| *coefficient != 0)
        }

        fn is_zero(self) -> bool {
            self.degree().is_none()
        }

        fn add(self, other: Self) -> Self {
            let mut result = Self::zero();
            for index in 0..MAX_POLY_COEFFICIENTS {
                result.coefficients[index] =
                    (self.coefficients[index] + other.coefficients[index]) % P;
            }
            result
        }

        fn sub(self, other: Self) -> Self {
            let mut result = Self::zero();
            for index in 0..MAX_POLY_COEFFICIENTS {
                result.coefficients[index] =
                    (self.coefficients[index] + P - other.coefficients[index]) % P;
            }
            result
        }

        fn neg(self) -> Self {
            Self::zero().sub(self)
        }

        fn mul(self, other: Self) -> Self {
            if self.is_zero() || other.is_zero() {
                return Self::zero();
            }
            let mut result = Self::zero();
            for left in 0..=self.degree().unwrap() {
                for right in 0..=other.degree().unwrap() {
                    assert!(left + right < MAX_POLY_COEFFICIENTS);
                    result.coefficients[left + right] = (result.coefficients[left + right]
                        + self.coefficients[left] * other.coefficients[right])
                        % P;
                }
            }
            result
        }

        fn square(self) -> Self {
            self.mul(self)
        }

        fn divrem(self, divisor: Self) -> (Self, Self) {
            let divisor_degree = divisor.degree().expect("nonzero polynomial divisor");
            let divisor_inverse = inverse(divisor.coefficient(divisor_degree));
            let mut quotient = Self::zero();
            let mut remainder = self;
            while let Some(remainder_degree) = remainder.degree() {
                if remainder_degree < divisor_degree {
                    break;
                }
                let shift = remainder_degree - divisor_degree;
                let coefficient = remainder.coefficient(remainder_degree) * divisor_inverse % P;
                quotient.coefficients[shift] = (quotient.coefficients[shift] + coefficient) % P;
                let mut term = Self::zero();
                for index in 0..=divisor_degree {
                    term.coefficients[index + shift] = divisor.coefficient(index) * coefficient % P;
                }
                remainder = remainder.sub(term);
            }
            (quotient, remainder)
        }

        fn rem(self, divisor: Self) -> Self {
            self.divrem(divisor).1
        }

        fn pow(mut self, mut exponent: usize) -> Self {
            let mut result = Self::one();
            while exponent != 0 {
                if exponent & 1 != 0 {
                    result = result.mul(self);
                }
                exponent >>= 1;
                if exponent != 0 {
                    self = self.square();
                }
            }
            result
        }

        fn pow_mod(mut self, mut exponent: usize, modulus: Self) -> Self {
            let mut result = Self::one();
            self = self.rem(modulus);
            while exponent != 0 {
                if exponent & 1 != 0 {
                    result = result.mul(self).rem(modulus);
                }
                exponent >>= 1;
                if exponent != 0 {
                    self = self.square().rem(modulus);
                }
            }
            result
        }
    }

    fn inverse(value: u8) -> u8 {
        match value % P {
            1 => 1,
            2 => 3,
            3 => 2,
            4 => 4,
            _ => panic!("zero has no inverse"),
        }
    }

    fn p_power(exponent: usize) -> usize {
        (0..exponent).fold(1usize, |value, _| value * usize::from(P))
    }

    fn polynomial_from_code(mut code: usize, degree_bound: usize) -> Poly {
        let mut coefficients = vec![0u8; degree_bound];
        for coefficient in &mut coefficients {
            *coefficient = (code % usize::from(P)) as u8;
            code /= usize::from(P);
        }
        Poly::from_coefficients(&coefficients)
    }

    fn polynomials_below(degree_bound: usize) -> impl Iterator<Item = Poly> {
        (0..p_power(degree_bound)).map(move |code| polynomial_from_code(code, degree_bound))
    }

    fn monic_polynomials(degree: usize) -> impl Iterator<Item = Poly> {
        polynomials_below(degree).map(move |mut polynomial| {
            polynomial.coefficients[degree] = 1;
            polynomial
        })
    }

    fn is_irreducible(polynomial: Poly) -> bool {
        let degree = polynomial.degree().expect("monic polynomial");
        if degree == 1 {
            return true;
        }
        for divisor_degree in 1..=degree / 2 {
            for divisor in monic_polynomials(divisor_degree) {
                if polynomial.rem(divisor).is_zero() {
                    return false;
                }
            }
        }
        true
    }

    fn irreducibles() -> Vec<Poly> {
        let mut result: Vec<_> = (1..=3)
            .flat_map(monic_polynomials)
            .filter(|polynomial| is_irreducible(*polynomial))
            .collect();
        result.sort();
        assert_eq!(result.len(), 55);
        result
    }

    fn source_polynomial() -> Poly {
        Poly::from_coefficients(&[0, 1, 0, 3, 1, 3, 0, 1])
    }

    fn source_equation(ordinate: Poly) -> Poly {
        ordinate.square().sub(source_polynomial())
    }

    #[derive(Clone, Copy, Debug, Hash, PartialEq, Eq, PartialOrd, Ord)]
    pub(super) struct DivisorKey {
        pub(super) u: Poly,
        pub(super) v: Poly,
    }

    impl DivisorKey {
        fn support_degree(self) -> usize {
            self.u.degree().expect("nonzero divisor support")
        }

        fn involution(self) -> Self {
            Self {
                u: self.u,
                v: self.v.neg().rem(self.u),
            }
        }
    }

    #[derive(Clone, Copy, Debug, Hash, PartialEq, Eq, PartialOrd, Ord)]
    pub(super) struct Place {
        polynomial: Poly,
        branch: Poly,
    }

    impl Place {
        fn degree(self) -> usize {
            self.polynomial.degree().expect("place polynomial")
        }

        fn is_ramified(self) -> bool {
            self.branch.is_zero() && source_polynomial().rem(self.polynomial).is_zero()
        }

        fn is_finite_infinity(self) -> bool {
            self.polynomial == Poly::x() && self.branch.is_zero()
        }
    }

    fn enumerate_places(irreducible: &[Poly]) -> Vec<Place> {
        let mut places = Vec::new();
        for polynomial in irreducible.iter().copied() {
            let degree = polynomial.degree().unwrap();
            for branch in polynomials_below(degree) {
                if source_equation(branch).rem(polynomial).is_zero() {
                    places.push(Place { polynomial, branch });
                }
            }
        }
        places.sort();
        assert_eq!(places.iter().filter(|place| place.is_ramified()).count(), 4);
        assert_eq!(
            places
                .iter()
                .filter(|place| place.is_finite_infinity())
                .count(),
            1
        );
        places
    }

    fn enumerate_divisors() -> (Vec<DivisorKey>, usize, [usize; 4]) {
        let mut candidates = 1usize;
        let mut divisors = vec![DivisorKey {
            u: Poly::one(),
            v: Poly::zero(),
        }];
        for degree in 1..=3 {
            for u in monic_polynomials(degree) {
                for v in polynomials_below(degree) {
                    candidates += 1;
                    if source_equation(v).rem(u).is_zero() {
                        divisors.push(DivisorKey { u, v });
                    }
                }
            }
        }
        divisors.sort_by_key(|divisor| (divisor.support_degree(), divisor.u, divisor.v));
        let mut distribution = [0usize; 4];
        for divisor in &divisors {
            distribution[divisor.support_degree()] += 1;
        }
        assert_eq!(candidates, 16_276);
        assert_eq!(divisors.len(), 240);
        assert_eq!(distribution, [1, 7, 37, 195]);
        (divisors, candidates, distribution)
    }

    fn place_vector(divisor: DivisorKey, places: &[Place], irreducible: &[Poly]) -> Vec<u8> {
        let mut vector = vec![0u8; places.len()];
        let mut remaining = divisor.u;
        for polynomial in irreducible.iter().copied() {
            let mut multiplicity = 0u8;
            loop {
                let (quotient, remainder) = remaining.divrem(polynomial);
                if !remainder.is_zero() {
                    break;
                }
                remaining = quotient;
                multiplicity += 1;
            }
            if multiplicity == 0 {
                continue;
            }
            let branch = divisor.v.rem(polynomial);
            let index = places
                .iter()
                .position(|place| place.polynomial == polynomial && place.branch == branch)
                .expect("divisor branch defines a retained place");
            vector[index] = multiplicity;
        }
        assert_eq!(remaining, Poly::one());
        let weighted_degree: usize = vector
            .iter()
            .zip(places)
            .map(|(multiplicity, place)| usize::from(*multiplicity) * place.degree())
            .sum();
        assert_eq!(weighted_degree, divisor.support_degree());
        vector
    }

    #[derive(Clone, Debug)]
    struct PlaceLift {
        place: Place,
        powers: Vec<Poly>,
        branch_lift: Option<Poly>,
    }

    fn place_lifts(places: &[Place]) -> Vec<PlaceLift> {
        places
            .iter()
            .copied()
            .map(|place| {
                let maximum = MAX_POLE / place.degree();
                let powers: Vec<_> = (1..=maximum)
                    .map(|exponent| place.polynomial.pow(exponent))
                    .collect();
                if place.is_ramified() {
                    return PlaceLift {
                        place,
                        powers,
                        branch_lift: None,
                    };
                }
                let mut branch_lift = place.branch;
                for exponent in 2..=maximum {
                    let previous_modulus = powers[exponent - 2];
                    let modulus = powers[exponent - 1];
                    let roots: Vec<_> = polynomials_below(place.degree())
                        .map(|correction| branch_lift.add(previous_modulus.mul(correction)))
                        .filter(|candidate| source_equation(*candidate).rem(modulus).is_zero())
                        .collect();
                    assert_eq!(roots.len(), 1, "unique Hensel branch for {place:?}");
                    branch_lift = roots[0].rem(modulus);
                }
                PlaceLift {
                    place,
                    powers,
                    branch_lift: Some(branch_lift),
                }
            })
            .collect()
    }

    fn finite_valuation(a: Poly, b: Poly, lift: &PlaceLift) -> usize {
        if lift.place.is_ramified() {
            let mut norm = a.square().sub(b.square().mul(source_polynomial()));
            assert!(!norm.is_zero(), "nonzero function has nonzero norm");
            let mut valuation = 0usize;
            loop {
                let (quotient, remainder) = norm.divrem(lift.place.polynomial);
                if !remainder.is_zero() {
                    break;
                }
                norm = quotient;
                valuation += 1;
            }
            return valuation;
        }
        let value = a.add(b.mul(lift.branch_lift.expect("unramified branch lift")));
        lift.powers
            .iter()
            .take_while(|modulus| value.rem(**modulus).is_zero())
            .count()
    }

    fn function_pole(a: Poly, b: Poly) -> usize {
        let a_pole = a.degree().map_or(0, |degree| 2 * degree);
        let b_pole = b.degree().map_or(0, |degree| 7 + 2 * degree);
        a_pole.max(b_pole)
    }

    fn principal_zero_vectors(places: &[Place]) -> (HashMap<Vec<u8>, usize>, usize) {
        let lifts = place_lifts(places);
        let mut principal = HashMap::new();
        let mut normalized_functions = 0usize;
        for code in 1..p_power(7) {
            let coefficients = polynomial_from_code(code, 7);
            let first_nonzero = (0..7)
                .find(|index| coefficients.coefficient(*index) != 0)
                .expect("nonzero function coefficient vector");
            if coefficients.coefficient(first_nonzero) != 1 {
                continue;
            }
            normalized_functions += 1;
            let a = Poly::from_coefficients(
                &(0..5)
                    .map(|index| coefficients.coefficient(index))
                    .collect::<Vec<_>>(),
            );
            let b = Poly::from_coefficients(&[
                coefficients.coefficient(5),
                coefficients.coefficient(6),
            ]);
            let pole = function_pole(a, b);
            assert!(pole <= MAX_POLE);
            let vector: Vec<u8> = lifts
                .iter()
                .map(|lift| finite_valuation(a, b, lift) as u8)
                .collect();
            let known_degree: usize = vector
                .iter()
                .zip(places)
                .map(|(multiplicity, place)| usize::from(*multiplicity) * place.degree())
                .sum();
            if known_degree == pole {
                assert_eq!(principal.insert(vector, pole), None);
            }
        }
        assert_eq!(normalized_functions, 19_531);
        (principal, normalized_functions)
    }

    fn add_vectors(left: &[u8], right: &[u8], third: &[u8]) -> Vec<u8> {
        left.iter()
            .zip(right)
            .zip(third)
            .map(|((left, right), third)| left + right + third)
            .collect()
    }

    fn build_group_table(
        divisors: &[DivisorKey],
        vectors: &[Vec<u8>],
        involution_vectors: &[Vec<u8>],
        principal: &HashMap<Vec<u8>, usize>,
    ) -> (Vec<Vec<usize>>, usize, usize) {
        let mut table = vec![vec![usize::MAX; divisors.len()]; divisors.len()];
        let mut upper_triangle_pairs = 0usize;
        let mut candidate_lookups = 0usize;
        for left in 0..divisors.len() {
            for right in left..divisors.len() {
                upper_triangle_pairs += 1;
                let matches: Vec<_> = (0..divisors.len())
                    .filter(|candidate| {
                        candidate_lookups += 1;
                        let zeros = add_vectors(
                            &vectors[left],
                            &vectors[right],
                            &involution_vectors[*candidate],
                        );
                        principal.get(&zeros).is_some_and(|pole| {
                            *pole
                                == divisors[left].support_degree()
                                    + divisors[right].support_degree()
                                    + divisors[*candidate].support_degree()
                        })
                    })
                    .collect();
                assert_eq!(matches.len(), 1, "sum ({left},{right}) must be unique");
                table[left][right] = matches[0];
                table[right][left] = matches[0];
            }
        }
        assert_eq!(upper_triangle_pairs, 28_920);
        assert_eq!(candidate_lookups, 6_940_800);
        (table, upper_triangle_pairs, candidate_lookups)
    }

    fn inverse_indices(table: &[Vec<usize>]) -> Vec<usize> {
        (0..table.len())
            .map(|index| {
                (0..table.len())
                    .find(|candidate| table[index][*candidate] == 0)
                    .expect("every class has an inverse")
            })
            .collect()
    }

    pub(super) fn scalar_index(table: &[Vec<usize>], element: usize, scalar: usize) -> usize {
        let mut accumulator = 0usize;
        let mut addend = element;
        let mut scalar = scalar;
        while scalar != 0 {
            if scalar & 1 != 0 {
                accumulator = table[accumulator][addend];
            }
            scalar >>= 1;
            if scalar != 0 {
                addend = table[addend][addend];
            }
        }
        accumulator
    }

    #[derive(Clone, Copy, Debug, Hash, PartialEq, Eq, PartialOrd, Ord)]
    pub(super) enum TargetPoint {
        Infinity,
        Affine { x: u8, y: u8 },
    }

    fn field_add(left: u8, right: u8) -> u8 {
        (left + right) % P
    }

    fn field_sub(left: u8, right: u8) -> u8 {
        (left + P - right) % P
    }

    fn field_mul(left: u8, right: u8) -> u8 {
        left * right % P
    }

    fn target_is_on_curve(point: TargetPoint) -> bool {
        match point {
            TargetPoint::Infinity => true,
            TargetPoint::Affine { x, y } => {
                field_mul(y, y) == field_add(field_mul(field_mul(x, x), x), 1)
            }
        }
    }

    pub(super) fn target_add(left: TargetPoint, right: TargetPoint) -> TargetPoint {
        match (left, right) {
            (TargetPoint::Infinity, point) | (point, TargetPoint::Infinity) => point,
            (TargetPoint::Affine { x: x1, y: y1 }, TargetPoint::Affine { x: x2, y: y2 }) => {
                if x1 == x2 && field_add(y1, y2) == 0 {
                    return TargetPoint::Infinity;
                }
                let lambda = if x1 == x2 {
                    field_mul(field_mul(3, field_mul(x1, x1)), inverse(field_mul(2, y1)))
                } else {
                    field_mul(field_sub(y2, y1), inverse(field_sub(x2, x1)))
                };
                let x3 = field_sub(field_sub(field_mul(lambda, lambda), x1), x2);
                let y3 = field_sub(field_mul(lambda, field_sub(x1, x3)), y1);
                let result = TargetPoint::Affine { x: x3, y: y3 };
                assert!(target_is_on_curve(result));
                result
            }
        }
    }

    pub(super) fn target_scalar(point: TargetPoint, scalar: usize) -> TargetPoint {
        let mut result = TargetPoint::Infinity;
        for _ in 0..scalar {
            result = target_add(result, point);
        }
        result
    }

    fn target_points() -> Vec<TargetPoint> {
        let mut points = vec![TargetPoint::Infinity];
        for x in 0..P {
            for y in 0..P {
                let point = TargetPoint::Affine { x, y };
                if target_is_on_curve(point) {
                    points.push(point);
                }
            }
        }
        assert_eq!(points.len(), 6);
        points
    }

    fn residue_mul(left: Poly, right: Poly, modulus: Poly) -> Poly {
        left.mul(right).rem(modulus)
    }

    fn residue_inverse(value: Poly, modulus: Poly) -> Option<Poly> {
        if value.is_zero() {
            return None;
        }
        let field_size = p_power(modulus.degree().unwrap());
        let candidate = value.pow_mod(field_size - 2, modulus);
        (residue_mul(value, candidate, modulus) == Poly::one()).then_some(candidate)
    }

    #[derive(Clone, Copy, Debug, PartialEq, Eq)]
    enum ExtensionTargetPoint {
        Infinity,
        Affine { x: Poly, y: Poly },
    }

    fn extension_target_add(
        left: ExtensionTargetPoint,
        right: ExtensionTargetPoint,
        modulus: Poly,
    ) -> ExtensionTargetPoint {
        match (left, right) {
            (ExtensionTargetPoint::Infinity, point) | (point, ExtensionTargetPoint::Infinity) => {
                point
            }
            (
                ExtensionTargetPoint::Affine { x: x1, y: y1 },
                ExtensionTargetPoint::Affine { x: x2, y: y2 },
            ) => {
                if x1 == x2 && y1.add(y2).rem(modulus).is_zero() {
                    return ExtensionTargetPoint::Infinity;
                }
                let lambda = if x1 == x2 {
                    let numerator = residue_mul(
                        Poly::from_coefficients(&[3]),
                        residue_mul(x1, x1, modulus),
                        modulus,
                    );
                    let denominator = residue_mul(Poly::from_coefficients(&[2]), y1, modulus);
                    residue_mul(
                        numerator,
                        residue_inverse(denominator, modulus).expect("nonzero tangent"),
                        modulus,
                    )
                } else {
                    residue_mul(
                        y2.sub(y1).rem(modulus),
                        residue_inverse(x2.sub(x1).rem(modulus), modulus)
                            .expect("distinct abscissae"),
                        modulus,
                    )
                };
                let x3 = residue_mul(lambda, lambda, modulus)
                    .sub(x1)
                    .sub(x2)
                    .rem(modulus);
                let y3 = residue_mul(lambda, x1.sub(x3).rem(modulus), modulus)
                    .sub(y1)
                    .rem(modulus);
                ExtensionTargetPoint::Affine { x: x3, y: y3 }
            }
        }
    }

    fn extension_frobenius(point: ExtensionTargetPoint, modulus: Poly) -> ExtensionTargetPoint {
        match point {
            ExtensionTargetPoint::Infinity => ExtensionTargetPoint::Infinity,
            ExtensionTargetPoint::Affine { x, y } => ExtensionTargetPoint::Affine {
                x: x.pow_mod(usize::from(P), modulus),
                y: y.pow_mod(usize::from(P), modulus),
            },
        }
    }

    fn trace_place_image_with_steps(place: Place, steps: usize) -> Option<TargetPoint> {
        if place.is_finite_infinity() {
            return Some(TargetPoint::Infinity);
        }
        let modulus = place.polynomial;
        let coordinate = Poly::x().rem(modulus);
        let coordinate_inverse =
            residue_inverse(coordinate, modulus).expect("nonzero closed-point coordinate");
        let x = coordinate.add(coordinate_inverse).rem(modulus);
        let y = residue_mul(
            place.branch,
            residue_mul(coordinate_inverse, coordinate_inverse, modulus),
            modulus,
        );
        assert_eq!(
            residue_mul(y, y, modulus),
            residue_mul(residue_mul(x, x, modulus), x, modulus)
                .add(Poly::one())
                .rem(modulus)
        );
        let point = ExtensionTargetPoint::Affine { x, y };
        let mut sum = ExtensionTargetPoint::Infinity;
        let mut conjugate = point;
        for _ in 0..steps {
            sum = extension_target_add(sum, conjugate, modulus);
            conjugate = extension_frobenius(conjugate, modulus);
        }
        if steps == place.degree() {
            assert_eq!(conjugate, point);
            assert_eq!(extension_frobenius(sum, modulus), sum);
        }
        match sum {
            ExtensionTargetPoint::Infinity => Some(TargetPoint::Infinity),
            ExtensionTargetPoint::Affine { x, y } => {
                if x.degree().is_some_and(|degree| degree != 0)
                    || y.degree().is_some_and(|degree| degree != 0)
                {
                    return None;
                }
                let result = TargetPoint::Affine {
                    x: x.coefficient(0),
                    y: y.coefficient(0),
                };
                assert!(target_is_on_curve(result));
                Some(result)
            }
        }
    }

    fn trace_place_image(place: Place) -> TargetPoint {
        trace_place_image_with_steps(place, place.degree())
            .expect("a complete closed-point orbit descends to the base field")
    }

    fn independent_pushforward(vector: &[u8], places: &[Place]) -> TargetPoint {
        let mut result = TargetPoint::Infinity;
        for (multiplicity, place) in vector.iter().zip(places) {
            let component = trace_place_image(*place);
            for _ in 0..*multiplicity {
                result = target_add(result, component);
            }
        }
        result
    }

    pub(super) fn independent_pullback(point: TargetPoint) -> DivisorKey {
        match point {
            TargetPoint::Infinity => DivisorKey {
                u: Poly::one(),
                v: Poly::zero(),
            },
            TargetPoint::Affine { x, y } => DivisorKey {
                u: Poly::from_coefficients(&[0, 1, (P - x) % P, 1]),
                v: Poly::from_coefficients(&[0, 0, y]),
            },
        }
    }

    fn raw_pullback_without_infinity_correction(point: TargetPoint) -> DivisorKey {
        match point {
            TargetPoint::Infinity => DivisorKey {
                u: Poly::x(),
                v: Poly::zero(),
            },
            TargetPoint::Affine { x, y } => DivisorKey {
                u: Poly::from_coefficients(&[1, (P - x) % P, 1]),
                v: Poly::from_coefficients(&[(P - y) % P, field_mul(x, y)]),
            },
        }
    }

    fn transformed_place_with_ordinate_power(
        place: Place,
        places: &[Place],
        ordinate_power: usize,
    ) -> Option<usize> {
        if place.is_finite_infinity() {
            return None;
        }
        let degree = place.degree();
        let constant_inverse = inverse(place.polynomial.coefficient(0));
        let mut reciprocal = Poly::zero();
        for index in 0..=degree {
            reciprocal.coefficients[degree - index] =
                place.polynomial.coefficient(index) * constant_inverse % P;
        }
        let mut transformed_branch = Poly::zero();
        if let Some(branch_degree) = place.branch.degree() {
            if branch_degree > ordinate_power {
                return None;
            }
            for index in 0..=branch_degree {
                transformed_branch.coefficients[ordinate_power - index] =
                    place.branch.coefficient(index);
            }
        }
        transformed_branch = transformed_branch.rem(reciprocal);
        places.iter().position(|candidate| {
            candidate.polynomial == reciprocal && candidate.branch == transformed_branch
        })
    }

    fn transformed_place(place: Place, places: &[Place]) -> Option<usize> {
        if place.is_finite_infinity() {
            return None;
        }
        Some(
            transformed_place_with_ordinate_power(place, places, 4)
                .expect("deck-transformed place remains in the retained list"),
        )
    }

    fn deck_indices(
        vectors: &[Vec<u8>],
        places: &[Place],
        index_by_key: &BTreeMap<DivisorKey, usize>,
        table: &[Vec<usize>],
        inverses: &[usize],
        include_infinity_correction: bool,
    ) -> Vec<usize> {
        let finite_infinity = index_by_key[&DivisorKey {
            u: Poly::x(),
            v: Poly::zero(),
        }];
        let minus_finite_infinity = inverses[finite_infinity];
        vectors
            .iter()
            .map(|vector| {
                let mut result = 0usize;
                for (multiplicity, place) in vector.iter().zip(places) {
                    for _ in 0..*multiplicity {
                        let transformed = transformed_place(*place, places)
                            .map(|place_index| {
                                index_by_key[&DivisorKey {
                                    u: places[place_index].polynomial,
                                    v: places[place_index].branch,
                                }]
                            })
                            .unwrap_or(0);
                        let contribution = if include_infinity_correction {
                            table[transformed]
                                [scalar_index(table, minus_finite_infinity, place.degree())]
                        } else {
                            transformed
                        };
                        result = table[result][contribution];
                    }
                }
                result
            })
            .collect()
    }

    #[derive(Clone, Debug, PartialEq, Eq)]
    pub(super) struct GroupStructureCertificate {
        pub(super) invariant_factors: [usize; 3],
        pub(super) generator_indices: [usize; 3],
        pub(super) generator_orders: [usize; 3],
        pub(super) unique_coordinate_tuples: usize,
        pub(super) covers_all_classes: bool,
    }

    fn derive_group_structure(
        table: &[Vec<usize>],
        element_orders: &[usize],
    ) -> GroupStructureCertificate {
        let order_two: Vec<_> = element_orders
            .iter()
            .enumerate()
            .filter_map(|(index, order)| (*order == 2).then_some(index))
            .collect();
        let order_sixty: Vec<_> = element_orders
            .iter()
            .enumerate()
            .filter_map(|(index, order)| (*order == 60).then_some(index))
            .collect();
        assert_eq!(order_two.len(), 7);
        assert_eq!(order_sixty.len(), 64);

        for generator_sixty in order_sixty {
            let multiples_sixty: Vec<_> = (0..60)
                .map(|scalar| scalar_index(table, generator_sixty, scalar))
                .collect();
            for (left_position, generator_left) in order_two.iter().copied().enumerate() {
                for generator_right in order_two.iter().copied().skip(left_position + 1) {
                    let mut coordinates = BTreeMap::new();
                    for left_scalar in 0..2 {
                        let left = scalar_index(table, generator_left, left_scalar);
                        for right_scalar in 0..2 {
                            let left_right =
                                table[left][scalar_index(table, generator_right, right_scalar)];
                            for (sixty_scalar, sixty) in multiples_sixty.iter().copied().enumerate()
                            {
                                coordinates.insert(
                                    table[left_right][sixty],
                                    (left_scalar, right_scalar, sixty_scalar),
                                );
                            }
                        }
                    }
                    if coordinates.len() == table.len() {
                        return GroupStructureCertificate {
                            invariant_factors: [2, 2, 60],
                            generator_indices: [generator_left, generator_right, generator_sixty],
                            generator_orders: [
                                element_orders[generator_left],
                                element_orders[generator_right],
                                element_orders[generator_sixty],
                            ],
                            unique_coordinate_tuples: coordinates.len(),
                            covers_all_classes: coordinates.len() == table.len(),
                        };
                    }
                }
            }
        }
        panic!("no C2 x C2 x C60 direct-product decomposition found")
    }

    #[derive(Clone, Debug, PartialEq, Eq)]
    pub(super) struct OracleCounters {
        pub(super) raw_mumford_candidates: usize,
        pub(super) source_classes: usize,
        pub(super) support_degree_strata: [usize; 4],
        pub(super) normalized_principal_functions: usize,
        pub(super) group_table_upper_triangle_pairs: usize,
        pub(super) group_table_candidate_lookups: usize,
        pub(super) repeated_support_classes: usize,
        pub(super) ordered_shared_support_pairs: usize,
        pub(super) ordered_sums: usize,
        pub(super) associativity_triples: usize,
        pub(super) target_order: usize,
        pub(super) target_addition_pairs: usize,
        pub(super) target_fibers: usize,
        pub(super) target_fiber_size: usize,
        pub(super) named_generated_subgroup_order: usize,
        pub(super) ambient_points_outside_named_subgroup: usize,
        pub(super) omitted_pullback_corrections: usize,
        pub(super) omitted_deck_correction_mismatches: usize,
        pub(super) wrong_reciprocal_ordinate_exponent_refusals: usize,
        pub(super) wrong_reciprocal_ordinate_exponent_mismatches: usize,
        pub(super) dropped_multiplicity_mismatches: usize,
        pub(super) dropped_nonsplit_mismatches: usize,
        pub(super) incomplete_frobenius_orbit_mismatches: usize,
        pub(super) finite_infinity_inversion_refusals: usize,
        pub(super) wrong_multiplier_one_mismatches: usize,
        pub(super) wrong_multiplier_three_mismatches: usize,
    }

    pub(super) struct Oracle {
        pub(super) counters: OracleCounters,
        pub(super) divisors: Vec<DivisorKey>,
        pub(super) vectors: Vec<Vec<u8>>,
        pub(super) places: Vec<Place>,
        pub(super) table: Vec<Vec<usize>>,
        pub(super) inverses: Vec<usize>,
        pub(super) index_by_key: BTreeMap<DivisorKey, usize>,
        pub(super) target_points: Vec<TargetPoint>,
        pub(super) images: Vec<TargetPoint>,
        pub(super) decks: Vec<usize>,
        pub(super) group_structure: GroupStructureCertificate,
    }

    impl Oracle {
        pub(super) fn build() -> Self {
            let irreducible = irreducibles();
            let places = enumerate_places(&irreducible);
            let (divisors, raw_candidates, distribution) = enumerate_divisors();
            assert_eq!(raw_candidates, 16_276);
            assert_eq!(distribution, [1, 7, 37, 195]);
            let vectors: Vec<_> = divisors
                .iter()
                .map(|divisor| place_vector(*divisor, &places, &irreducible))
                .collect();
            let index_by_key: BTreeMap<_, _> = divisors
                .iter()
                .copied()
                .enumerate()
                .map(|(index, divisor)| (divisor, index))
                .collect();
            let involution_vectors: Vec<_> = divisors
                .iter()
                .map(|divisor| vectors[index_by_key[&divisor.involution()]].clone())
                .collect();
            let (principal, normalized_functions) = principal_zero_vectors(&places);
            assert_eq!(normalized_functions, 19_531);
            let (table, group_table_upper_triangle_pairs, group_table_candidate_lookups) =
                build_group_table(&divisors, &vectors, &involution_vectors, &principal);
            let inverses = inverse_indices(&table);

            let mut ordered_sum_count = 0usize;
            let mut associativity_count = 0usize;
            for left in 0..divisors.len() {
                assert_eq!(table[0][left], left);
                assert_eq!(table[left][0], left);
                assert_eq!(table[left][inverses[left]], 0);
                assert_eq!(inverses[left], index_by_key[&divisors[left].involution()]);
                for right in 0..divisors.len() {
                    ordered_sum_count += 1;
                    assert_eq!(table[left][right], table[right][left]);
                    for third in 0..divisors.len() {
                        associativity_count += 1;
                        assert_eq!(
                            table[table[left][right]][third], table[left][table[right][third]],
                            "associativity ({left},{right},{third})"
                        );
                    }
                }
            }
            assert_eq!(ordered_sum_count, 57_600);
            assert_eq!(associativity_count, 13_824_000);

            let repeated_support = vectors
                .iter()
                .filter(|vector| vector.iter().any(|multiplicity| *multiplicity > 1))
                .count();
            assert_eq!(repeated_support, 42);
            let shared_support = (0..divisors.len())
                .flat_map(|left| (0..divisors.len()).map(move |right| (left, right)))
                .filter(|(left, right)| {
                    vectors[*left]
                        .iter()
                        .zip(&vectors[*right])
                        .any(|(left, right)| *left > 0 && *right > 0)
                })
                .count();
            assert_eq!(shared_support, 17_993);

            let expected_orders = [
                (1usize, 1usize),
                (2, 7),
                (3, 2),
                (4, 8),
                (5, 4),
                (6, 14),
                (10, 28),
                (12, 16),
                (15, 8),
                (20, 32),
                (30, 56),
                (60, 64),
            ];
            let mut order_distribution = BTreeMap::new();
            let element_orders: Vec<_> = (0..divisors.len())
                .map(|element| {
                    (1..=60)
                        .find(|order| scalar_index(&table, element, *order) == 0)
                        .expect("fixture exponent divides 60")
                })
                .collect();
            for order in element_orders.iter().copied() {
                *order_distribution.entry(order).or_insert(0usize) += 1;
            }
            assert_eq!(
                order_distribution.into_iter().collect::<Vec<_>>(),
                expected_orders
            );
            let group_structure = derive_group_structure(&table, &element_orders);
            assert_eq!(group_structure.invariant_factors, [2, 2, 60]);
            assert_eq!(group_structure.generator_orders, [2, 2, 60]);
            assert_eq!(group_structure.unique_coordinate_tuples, 240);
            assert!(group_structure.covers_all_classes);

            let target_points = target_points();
            let mut target_addition_pairs = 0usize;
            for left in target_points.iter().copied() {
                for right in target_points.iter().copied() {
                    let _ = target_add(left, right);
                    target_addition_pairs += 1;
                }
            }
            assert_eq!(target_addition_pairs, 36);
            let images: Vec<_> = vectors
                .iter()
                .map(|vector| independent_pushforward(vector, &places))
                .collect();
            let mut fiber_counts = BTreeMap::new();
            for image in &images {
                *fiber_counts.entry(*image).or_insert(0usize) += 1;
            }
            assert_eq!(fiber_counts.len(), 6);
            assert!(fiber_counts.values().all(|count| *count == 40));
            for left in 0..divisors.len() {
                for right in 0..divisors.len() {
                    assert_eq!(
                        images[table[left][right]],
                        target_add(images[left], images[right]),
                        "pushforward additivity ({left},{right})"
                    );
                }
            }

            let decks = deck_indices(&vectors, &places, &index_by_key, &table, &inverses, true);
            for index in 0..divisors.len() {
                assert_eq!(decks[decks[index]], index);
                let pulled_image = index_by_key[&independent_pullback(images[index])];
                assert_eq!(pulled_image, table[index][decks[index]]);
            }
            for point in target_points.iter().copied() {
                let pullback = index_by_key[&independent_pullback(point)];
                assert_eq!(images[pullback], target_scalar(point, 2));
            }

            let named_generator = TargetPoint::Affine { x: 0, y: 1 };
            let mut named_generated_subgroup: Vec<_> = (0..3)
                .map(|scalar| target_scalar(named_generator, scalar))
                .collect();
            named_generated_subgroup.sort();
            named_generated_subgroup.dedup();
            assert_eq!(named_generated_subgroup.len(), 3);
            assert_eq!(target_scalar(named_generator, 3), TargetPoint::Infinity);
            let ambient_points_outside_named_subgroup = target_points
                .iter()
                .filter(|point| !named_generated_subgroup.contains(*point))
                .count();
            assert_eq!(ambient_points_outside_named_subgroup, 3);
            let named_pullback = index_by_key[&independent_pullback(named_generator)];
            assert_ne!(named_pullback, 0);
            assert_eq!(scalar_index(&table, named_pullback, 3), 0);
            assert_eq!(decks[named_pullback], named_pullback);
            assert_eq!(images[named_pullback], target_scalar(named_generator, 2));
            assert_eq!(target_scalar(images[named_pullback], 2), named_generator);

            let omitted_pullback_corrections = target_points
                .iter()
                .copied()
                .filter(|point| {
                    raw_pullback_without_infinity_correction(*point) != independent_pullback(*point)
                })
                .count();
            assert_eq!(omitted_pullback_corrections, 6);
            let raw_decks =
                deck_indices(&vectors, &places, &index_by_key, &table, &inverses, false);
            let omitted_deck_correction_mismatches = raw_decks
                .iter()
                .zip(&decks)
                .filter(|(mutated, correct)| mutated != correct)
                .count();
            assert!(omitted_deck_correction_mismatches > 0);
            let mut wrong_reciprocal_ordinate_exponent_refusals = 0usize;
            let mut wrong_reciprocal_ordinate_exponent_mismatches = 0usize;
            for place in places
                .iter()
                .copied()
                .filter(|place| !place.is_finite_infinity())
            {
                let correct = transformed_place(place, &places)
                    .expect("nonzero support has a finite deck transform");
                match transformed_place_with_ordinate_power(place, &places, 3) {
                    None => wrong_reciprocal_ordinate_exponent_refusals += 1,
                    Some(mutated) if mutated != correct => {
                        wrong_reciprocal_ordinate_exponent_mismatches += 1;
                    }
                    Some(_) => {}
                }
            }
            assert!(
                wrong_reciprocal_ordinate_exponent_refusals
                    + wrong_reciprocal_ordinate_exponent_mismatches
                    > 0
            );

            let drop_multiplicity_mismatches = vectors
                .iter()
                .zip(&images)
                .filter(|(vector, correct)| {
                    let reduced: Vec<_> = vector
                        .iter()
                        .map(|multiplicity| u8::from(*multiplicity > 0))
                        .collect();
                    independent_pushforward(&reduced, &places) != **correct
                })
                .count();
            assert!(drop_multiplicity_mismatches > 0);
            let drop_nonsplit_mismatches = vectors
                .iter()
                .zip(&images)
                .filter(|(vector, correct)| {
                    let reduced: Vec<_> = vector
                        .iter()
                        .zip(&places)
                        .map(|(multiplicity, place)| {
                            if place.degree() == 1 {
                                *multiplicity
                            } else {
                                0
                            }
                        })
                        .collect();
                    independent_pushforward(&reduced, &places) != **correct
                })
                .count();
            assert!(drop_nonsplit_mismatches > 0);
            let incomplete_frobenius_orbit_mismatches = places
                .iter()
                .copied()
                .filter(|place| {
                    place.degree() > 1
                        && trace_place_image_with_steps(*place, place.degree() - 1)
                            != Some(trace_place_image(*place))
                })
                .count();
            assert!(incomplete_frobenius_orbit_mismatches > 0);
            let finite_infinity_place = places
                .iter()
                .copied()
                .find(|place| place.is_finite_infinity())
                .expect("the finite point W=(0,0) is present");
            assert_eq!(
                trace_place_image(finite_infinity_place),
                TargetPoint::Infinity
            );
            let finite_infinity_coordinate = Poly::x().rem(finite_infinity_place.polynomial);
            assert!(finite_infinity_coordinate.is_zero());
            let finite_infinity_inversion_refusals =
                if residue_inverse(finite_infinity_coordinate, finite_infinity_place.polynomial)
                    .is_none()
                {
                    1
                } else {
                    0
                };
            assert_eq!(finite_infinity_inversion_refusals, 1);
            let wrong_multiplier_one_mismatches = target_points
                .iter()
                .copied()
                .filter(|point| target_scalar(*point, 1) != target_scalar(*point, 2))
                .count();
            let wrong_multiplier_three_mismatches = target_points
                .iter()
                .copied()
                .filter(|point| target_scalar(*point, 3) != target_scalar(*point, 2))
                .count();
            assert_eq!(wrong_multiplier_one_mismatches, 5);
            assert_eq!(wrong_multiplier_three_mismatches, 5);

            Self {
                counters: OracleCounters {
                    raw_mumford_candidates: raw_candidates,
                    source_classes: divisors.len(),
                    support_degree_strata: distribution,
                    normalized_principal_functions: normalized_functions,
                    group_table_upper_triangle_pairs,
                    group_table_candidate_lookups,
                    repeated_support_classes: repeated_support,
                    ordered_shared_support_pairs: shared_support,
                    ordered_sums: ordered_sum_count,
                    associativity_triples: associativity_count,
                    target_order: target_points.len(),
                    target_addition_pairs,
                    target_fibers: fiber_counts.len(),
                    target_fiber_size: *fiber_counts
                        .values()
                        .next()
                        .expect("surjective target has a fiber"),
                    named_generated_subgroup_order: named_generated_subgroup.len(),
                    ambient_points_outside_named_subgroup,
                    omitted_pullback_corrections,
                    omitted_deck_correction_mismatches,
                    wrong_reciprocal_ordinate_exponent_refusals,
                    wrong_reciprocal_ordinate_exponent_mismatches,
                    dropped_multiplicity_mismatches: drop_multiplicity_mismatches,
                    dropped_nonsplit_mismatches: drop_nonsplit_mismatches,
                    incomplete_frobenius_orbit_mismatches,
                    finite_infinity_inversion_refusals,
                    wrong_multiplier_one_mismatches,
                    wrong_multiplier_three_mismatches,
                },
                divisors,
                vectors,
                places,
                table,
                inverses,
                index_by_key,
                target_points,
                images,
                decks,
                group_structure,
            }
        }

        pub(super) fn pushforward_components(
            &self,
            index: usize,
        ) -> Vec<(Poly, usize, TargetPoint)> {
            self.vectors[index]
                .iter()
                .zip(&self.places)
                .filter(|(multiplicity, _)| **multiplicity != 0)
                .map(|(multiplicity, place)| {
                    (
                        place.polynomial,
                        usize::from(*multiplicity),
                        trace_place_image(*place),
                    )
                })
                .collect()
        }
    }
}

use crypto_lib::prime_hyperelliptic::{
    FpPoly, MumfordDivisorP, PrimeEllipticPointP, PrimeGenus3QuadraticCoverP,
    PrimeGenus3TransferError, MAX_GENUS3_TRANSFER_PRIME,
};
use independent::{DivisorKey, Oracle, Poly, TargetPoint};
use num_bigint::BigUint;
use num_traits::ToPrimitive;
use sha2::{Digest, Sha256};

fn production_polynomial(polynomial: Poly) -> FpPoly {
    let degree = (0..24)
        .rev()
        .find(|index| polynomial.coefficient(*index) != 0);
    let coefficients = degree.map_or_else(Vec::new, |degree| {
        (0..=degree)
            .map(|index| BigUint::from(polynomial.coefficient(index)))
            .collect()
    });
    FpPoly::from_coeffs(coefficients, BigUint::from(5u32))
}

fn independent_polynomial(polynomial: &FpPoly) -> Poly {
    Poly::from_coefficients(
        &polynomial
            .coeffs
            .iter()
            .map(|coefficient| coefficient.to_u8().unwrap())
            .collect::<Vec<_>>(),
    )
}

fn production_divisor(key: DivisorKey, cover: &PrimeGenus3QuadraticCoverP) -> MumfordDivisorP {
    MumfordDivisorP::try_from_polynomials(
        cover.source_curve(),
        production_polynomial(key.u),
        production_polynomial(key.v),
    )
    .unwrap()
}

fn production_key(divisor: &MumfordDivisorP) -> DivisorKey {
    DivisorKey {
        u: independent_polynomial(&divisor.u),
        v: independent_polynomial(&divisor.v),
    }
}

fn production_target(point: TargetPoint) -> PrimeEllipticPointP {
    match point {
        TargetPoint::Infinity => PrimeEllipticPointP::Infinity,
        TargetPoint::Affine { x, y } => PrimeEllipticPointP::Affine {
            x: BigUint::from(x),
            y: BigUint::from(y),
        },
    }
}

fn target_from_production(point: &PrimeEllipticPointP) -> TargetPoint {
    match point {
        PrimeEllipticPointP::Infinity => TargetPoint::Infinity,
        PrimeEllipticPointP::Affine { x, y } => TargetPoint::Affine {
            x: x.to_u8().unwrap(),
            y: y.to_u8().unwrap(),
        },
    }
}

#[test]
fn independent_f5_oracle_checks_all_source_classes_and_transfers() {
    let oracle = Oracle::build();
    assert_eq!(FIXTURE_EC1, "EC1P3Cfphe20cb33f3186");
    assert_eq!(
        hex::encode(Sha256::digest(FIXTURE_MODEL_JSON.as_bytes())),
        FIXTURE_MODEL_SHA256
    );
    assert_eq!(FIXTURE_MODEL_SHA256.len(), 64);
    assert_eq!(oracle.counters.raw_mumford_candidates, 16_276);
    assert_eq!(oracle.counters.source_classes, 240);
    assert_eq!(oracle.counters.support_degree_strata, [1, 7, 37, 195]);
    assert_eq!(oracle.counters.normalized_principal_functions, 19_531);
    assert_eq!(oracle.counters.group_table_upper_triangle_pairs, 28_920);
    assert_eq!(oracle.counters.group_table_candidate_lookups, 6_940_800);
    assert_eq!(oracle.counters.repeated_support_classes, 42);
    assert_eq!(oracle.counters.ordered_shared_support_pairs, 17_993);
    assert_eq!(oracle.counters.ordered_sums, 57_600);
    assert_eq!(oracle.counters.associativity_triples, 13_824_000);
    assert_eq!(oracle.counters.target_order, 6);
    assert_eq!(oracle.counters.target_addition_pairs, 36);
    assert_eq!(oracle.counters.target_fibers, 6);
    assert_eq!(oracle.counters.target_fiber_size, 40);
    assert_eq!(oracle.counters.named_generated_subgroup_order, 3);
    assert_eq!(oracle.counters.ambient_points_outside_named_subgroup, 3);
    assert_eq!(oracle.counters.omitted_pullback_corrections, 6);
    assert!(oracle.counters.omitted_deck_correction_mismatches > 0);
    assert!(
        oracle.counters.wrong_reciprocal_ordinate_exponent_refusals
            + oracle
                .counters
                .wrong_reciprocal_ordinate_exponent_mismatches
            > 0
    );
    assert!(oracle.counters.dropped_multiplicity_mismatches > 0);
    assert!(oracle.counters.dropped_nonsplit_mismatches > 0);
    assert!(oracle.counters.incomplete_frobenius_orbit_mismatches > 0);
    assert_eq!(oracle.counters.finite_infinity_inversion_refusals, 1);
    assert_eq!(oracle.counters.wrong_multiplier_one_mismatches, 5);
    assert_eq!(oracle.counters.wrong_multiplier_three_mismatches, 5);
    assert_eq!(oracle.group_structure.invariant_factors, [2, 2, 60]);
    assert_eq!(oracle.group_structure.generator_orders, [2, 2, 60]);
    assert!(oracle
        .group_structure
        .generator_indices
        .iter()
        .all(|index| *index < 240));
    assert_eq!(oracle.group_structure.unique_coordinate_tuples, 240);
    assert!(oracle.group_structure.covers_all_classes);
    assert_eq!(MAX_GENUS3_TRANSFER_PRIME, 257);
    assert_ne!(MAX_GENUS3_TRANSFER_PRIME, 256);
    assert_ne!(MAX_GENUS3_TRANSFER_PRIME, 258);

    let boundary_cover = PrimeGenus3QuadraticCoverP::try_new(
        BigUint::from(257u32),
        BigUint::from(0u32),
        BigUint::from(1u32),
        BigUint::from(1u32),
    )
    .unwrap();
    let boundary_identity = MumfordDivisorP::try_identity(boundary_cover.source_curve()).unwrap();
    assert_eq!(
        boundary_cover
            .pushforward_arbitrary_class(&boundary_identity)
            .unwrap(),
        PrimeEllipticPointP::Infinity
    );
    let over_boundary_cover = PrimeGenus3QuadraticCoverP::try_new(
        BigUint::from(263u32),
        BigUint::from(0u32),
        BigUint::from(1u32),
        BigUint::from(1u32),
    )
    .unwrap();
    let over_boundary_identity =
        MumfordDivisorP::try_identity(over_boundary_cover.source_curve()).unwrap();
    assert_eq!(
        over_boundary_cover
            .pushforward_arbitrary_class(&over_boundary_identity)
            .unwrap_err(),
        PrimeGenus3TransferError::UnsupportedTransferPrimeRange {
            maximum_inclusive: 257,
            actual: BigUint::from(263u32),
        }
    );

    let cover = PrimeGenus3QuadraticCoverP::try_new(
        BigUint::from(5u32),
        BigUint::from(0u32),
        BigUint::from(1u32),
        BigUint::from(1u32),
    )
    .unwrap();
    let expected_source_coefficients: Vec<_> = [0u32, 1, 0, 3, 1, 3, 0, 1]
        .into_iter()
        .map(BigUint::from)
        .collect();
    assert_eq!(
        cover.source_coefficients(),
        expected_source_coefficients.as_slice()
    );
    let production: Vec<_> = oracle
        .divisors
        .iter()
        .map(|divisor| production_divisor(*divisor, &cover))
        .collect();
    let mut production_images = Vec::with_capacity(production.len());

    for index in 0..oracle.divisors.len() {
        assert_eq!(
            production_key(&production[index].checked_neg(cover.source_curve()).unwrap()),
            oracle.divisors[oracle.inverses[index]]
        );
        for scalar in [0usize, 1, 2, 3, 5, 12, 60] {
            assert_eq!(
                production_key(
                    &production[index]
                        .checked_scalar_mul(&BigUint::from(scalar), cover.source_curve())
                        .unwrap()
                ),
                oracle.divisors[independent::scalar_index(&oracle.table, index, scalar)]
            );
        }
        for right in 0..oracle.divisors.len() {
            assert_eq!(
                production_key(
                    &production[index]
                        .checked_add(&production[right], cover.source_curve())
                        .unwrap()
                ),
                oracle.divisors[oracle.table[index][right]],
                "production sum ({index},{right})"
            );
        }

        let pushforward = cover
            .pushforward_arbitrary_class(&production[index])
            .unwrap();
        let production_image = target_from_production(&pushforward);
        assert_eq!(production_image, oracle.images[index]);
        production_images.push(production_image);
        let pushforward_certificate = cover
            .jacobian_pushforward_certificate(&production[index])
            .unwrap();
        assert!(pushforward_certificate.support_reconstruction_holds);
        assert!(pushforward_certificate.component_sum_holds);
        assert_eq!(
            pushforward_certificate.reconstructed_support,
            production[index].u
        );
        assert!(pushforward_certificate
            .components
            .iter()
            .all(|component| component.frobenius_orbit_closed && component.trace_frobenius_fixed));
        assert!(pushforward_certificate
            .components
            .iter()
            .all(|component| component.support.degree() == Some(component.degree)));
        let mut production_components: Vec<_> = pushforward_certificate
            .components
            .iter()
            .map(|component| {
                (
                    independent_polynomial(&component.support),
                    component.multiplicity,
                    target_from_production(&component.closed_point_image),
                )
            })
            .collect();
        production_components.sort();
        let mut oracle_components = oracle.pushforward_components(index);
        oracle_components.sort();
        assert_eq!(production_components, oracle_components);
        assert_eq!(
            target_from_production(&pushforward_certificate.component_image_sum),
            oracle.images[index]
        );
        assert_eq!(
            target_from_production(&pushforward_certificate.general_pushforward),
            oracle.images[index]
        );

        let deck = cover.deck_transform(&production[index]).unwrap();
        assert_eq!(production_key(&deck), oracle.divisors[oracle.decks[index]]);
        let deck_certificate = cover
            .deck_transform_certificate(&production[index])
            .unwrap();
        assert!(deck_certificate.involution_holds);
        assert_eq!(
            production_key(&deck_certificate.deck_transform),
            oracle.divisors[oracle.decks[index]]
        );
        let push_pull = cover
            .push_pull_composition_certificate(&production[index])
            .unwrap();
        assert!(push_pull.identity_holds);
        assert_eq!(
            target_from_production(&push_pull.pushforward),
            oracle.images[index]
        );
        assert_eq!(
            production_key(&push_pull.deck_transform),
            oracle.divisors[oracle.decks[index]]
        );
        assert_eq!(
            production_key(&push_pull.pullback),
            oracle.divisors[oracle.table[index][oracle.decks[index]]]
        );
        assert_eq!(
            production_key(&push_pull.input_plus_deck),
            oracle.divisors[oracle.table[index][oracle.decks[index]]]
        );
    }

    for point in oracle.target_points.iter().copied() {
        assert_eq!(
            production_images
                .iter()
                .filter(|image| **image == point)
                .count(),
            40
        );
    }

    let mut production_target_addition_pairs = 0usize;
    for left in oracle.target_points.iter().copied() {
        for right in oracle.target_points.iter().copied() {
            production_target_addition_pairs += 1;
            assert_eq!(
                target_from_production(
                    &cover
                        .checked_target_add(&production_target(left), &production_target(right))
                        .unwrap()
                ),
                independent::target_add(left, right)
            );
        }
        let expected_pullback = independent::independent_pullback(left);
        let pullback = cover
            .pullback_point_class(&production_target(left))
            .unwrap();
        assert_eq!(production_key(&pullback), expected_pullback);
        let pull_push = cover
            .pull_push_composition_certificate(&production_target(left))
            .unwrap();
        assert!(pull_push.identity_holds);
        assert_eq!(production_key(&pull_push.pullback), expected_pullback);
        assert_eq!(
            target_from_production(&pull_push.pushforward),
            independent::target_scalar(left, 2)
        );
        assert_eq!(
            target_from_production(&pull_push.twice_input),
            independent::target_scalar(left, 2)
        );
        assert_eq!(
            oracle.images[oracle.index_by_key[&expected_pullback]],
            independent::target_scalar(left, 2)
        );
    }
    assert_eq!(production_target_addition_pairs, 36);

    let named_generator = PrimeEllipticPointP::Affine {
        x: BigUint::from(0u32),
        y: BigUint::from(1u32),
    };
    assert_eq!(
        cover
            .checked_target_scalar_mul(&named_generator, &BigUint::from(3u32))
            .unwrap(),
        PrimeEllipticPointP::Infinity
    );
    let named_pullback = cover.pullback_point_class(&named_generator).unwrap();
    assert!(!named_pullback.is_identity());
    assert!(named_pullback
        .checked_scalar_mul(&BigUint::from(3u32), cover.source_curve())
        .unwrap()
        .is_identity());
    assert_eq!(
        cover.deck_transform(&named_pullback).unwrap(),
        named_pullback
    );
    let named_pushforward = cover.pushforward_arbitrary_class(&named_pullback).unwrap();
    assert_eq!(
        named_pushforward,
        cover
            .checked_target_scalar_mul(&named_generator, &BigUint::from(2u32))
            .unwrap()
    );
    assert_eq!(
        cover
            .checked_target_scalar_mul(&named_pushforward, &BigUint::from(2u32))
            .unwrap(),
        named_generator
    );
    let subgroup = cover
        .generated_subgroup_transfer_certificate(&named_generator, &BigUint::from(3u32))
        .unwrap();
    assert_eq!(subgroup.generator, named_generator);
    assert_eq!(subgroup.exact_order, BigUint::from(3u32));
    assert_eq!(subgroup.first_identity_multiple, BigUint::from(3u32));
    assert_eq!(subgroup.degree_inverse_mod_order, BigUint::from(2u32));
    assert!(subgroup.exact_order_verified);
    assert!(subgroup.pullback_is_nonidentity);
    assert!(subgroup.pullback_is_annihilated);
    assert_eq!(subgroup.pullback, named_pullback);
    assert!(subgroup.composition.identity_holds);
    assert_eq!(subgroup.arbitrary_pushforward, named_pushforward);
    assert!(subgroup.arbitrary_norm_matches_composition);
    assert_eq!(subgroup.recovered_generator, named_generator);
    assert!(subgroup.recovery_matches_generator);
    assert!(!subgroup.order_primality_claimed);

    assert_eq!(oracle.vectors.len(), 240);
    assert!(!oracle.places.is_empty());
}

#[test]
fn gamma_two_fixture_detects_dropped_gamma_factors() {
    let n = |value: u32| BigUint::from(value);
    let cover = PrimeGenus3QuadraticCoverP::try_new(n(5), n(0), n(1), n(2)).unwrap();
    assert_eq!(
        cover.source_coefficients(),
        &[n(0), n(3), n(0), n(2), n(1), n(1), n(0), n(1)]
    );

    // Independently reduced source point P=(3,2): f_2(3)=4.  The exact map
    // gives x=(3^2+2)/3=2 and y=2/3^2=3 in F5.
    let source_point = MumfordDivisorP::try_from_point(cover.source_curve(), &n(3), &n(2))
        .expect("independently checked gamma-two source point");
    let expected_image = PrimeEllipticPointP::Affine { x: n(2), y: n(3) };
    assert_eq!(
        cover.pushforward_arbitrary_class(&source_point).unwrap(),
        expected_image
    );

    // tau(3,2)=(2/3, 2^2*2/3^4)=(4,3).  Thus the raw finite transform is
    // [(4,3)-infinity], before the explicit -[W-infinity] correction.
    let deck = cover.deck_transform_certificate(&source_point).unwrap();
    assert!(deck.involution_holds);
    assert_eq!(deck.input_support_degree, 1);
    assert_eq!(deck.zero_support_multiplicity, 0);
    let expected_raw_deck =
        MumfordDivisorP::try_from_point(cover.source_curve(), &n(4), &n(3)).unwrap();
    assert_eq!(deck.raw_reciprocal_transform, expected_raw_deck);
    assert_eq!(
        deck.infinity_correction,
        deck.finite_infinity_class
            .checked_neg(cover.source_curve())
            .unwrap()
    );
    assert_eq!(
        deck.deck_transform,
        expected_raw_deck
            .checked_add(&deck.infinity_correction, cover.source_curve())
            .unwrap()
    );
    assert_eq!(
        cover
            .pushforward_arbitrary_class(&deck.deck_transform)
            .unwrap(),
        expected_image
    );

    // Dropping gamma from T*U(gamma/T)/U(0) sends u=3 to 1/3=2, not 4.
    let wrong_reciprocal_support = FpPoly::from_coeffs(vec![n(3), n(1)], n(5));
    assert_ne!(wrong_reciprocal_support, deck.raw_reciprocal_transform.u);
    // Dropping gamma^-2 from (T^4/gamma^2)V(gamma/T) produces ordinate 2
    // rather than 3 at the correct transformed support.
    let wrong_ordinate = MumfordDivisorP::try_from_polynomials(
        cover.source_curve(),
        FpPoly::from_coeffs(vec![n(1), n(1)], n(5)),
        FpPoly::from_coeffs(vec![n(2)], n(5)),
    )
    .unwrap();
    assert_ne!(wrong_ordinate, deck.raw_reciprocal_transform);

    let generator = PrimeEllipticPointP::Affine { x: n(0), y: n(1) };
    let pullback = cover.pullback_point_class_certificate(&generator).unwrap();
    assert_eq!(
        pullback.pullback.u,
        FpPoly::from_coeffs(vec![n(0), n(2), n(0), n(1)], n(5))
    );
    assert_eq!(
        pullback.pullback.v,
        FpPoly::from_coeffs(vec![n(0), n(0), n(1)], n(5))
    );
    // This class has nonconstant V=T^2, so its deck transform exercises the
    // inner gamma^i factor in V(gamma/T), not only the outer gamma^-2.
    let pullback_deck = cover
        .deck_transform_certificate(&pullback.pullback)
        .unwrap();
    assert_eq!(pullback_deck.deck_transform, pullback.pullback);
    assert_eq!(
        pullback_deck.raw_reciprocal_transform.u,
        FpPoly::from_coeffs(vec![n(2), n(0), n(1)], n(5))
    );
    assert_eq!(
        pullback_deck.raw_reciprocal_transform.v,
        FpPoly::from_coeffs(vec![n(3)], n(5))
    );
    // Keeping gamma^-2 but dropping the inner gamma^2 changes the reduced
    // ordinate from 3 to 2 on the same reciprocal support.
    let wrong_inner_gamma_power = MumfordDivisorP::try_from_polynomials(
        cover.source_curve(),
        FpPoly::from_coeffs(vec![n(2), n(0), n(1)], n(5)),
        FpPoly::from_coeffs(vec![n(2)], n(5)),
    )
    .unwrap();
    assert_ne!(
        wrong_inner_gamma_power,
        pullback_deck.raw_reciprocal_transform
    );
    let wrong_pullback_support = FpPoly::from_coeffs(vec![n(0), n(0), n(0), n(1)], n(5));
    assert!(MumfordDivisorP::try_from_polynomials(
        cover.source_curve(),
        wrong_pullback_support,
        pullback.pullback.v.clone(),
    )
    .is_err());

    assert_eq!(
        cover
            .pushforward_arbitrary_class(&pullback.pullback)
            .unwrap(),
        PrimeEllipticPointP::Affine { x: n(0), y: n(4) }
    );
    assert!(
        cover
            .pull_push_composition_certificate(&generator)
            .unwrap()
            .identity_holds
    );
    assert!(
        cover
            .push_pull_composition_certificate(&source_point)
            .unwrap()
            .identity_holds
    );

    // Replacing gamma=2 by one in x=u+gamma/u gives the off-target (0,3).
    assert!(cover
        .validate_target_point(&PrimeEllipticPointP::Affine { x: n(0), y: n(3) })
        .is_err());
}
