#include "cubic_reference.inc"
#include "conic_geometry.inc"

struct Place {
    Poly<Z> field, x, y;
};

Poly<Z> variable;
Poly<Z> one;

Place rational(const GeneralPoint& point) {
    return {variable, {point.x}, {point.y}};
}

Poly<Z> reduce_ratio(const Poly<Z>& numerator, const Poly<Z>& denominator,
                     const Poly<Z>& field) {
    auto [gcd, inverse, unused] = xgcd(denominator, field);
    require(gcd == one, "projective chart denominator");
    return (numerator * inverse) % field;
}

std::vector<Poly<Z>> factor_cubic(const Poly<Z>& cubic) {
    auto linear = std::get<0>(xgcd(cubic, powmod(variable, prime, cubic) - variable));
    std::vector<Poly<Z>> factors;
    if (linear.degree() > 0) cb_equal_degree(linear, 1, factors);
    auto remaining = cubic.exact(linear).monic();
    if (remaining.degree() > 0) {
        int degree = remaining.degree();
        mpz_class extension_size;
        mpz_pow_ui(extension_size.get_mpz_t(), prime.get_mpz_t(), unsigned(degree));
        require(powmod(variable, extension_size, remaining) == variable % remaining,
                "irreducible residual Frobenius certificate");
        factors.push_back(remaining);
    }
    Poly<Z> product = one;
    for (const auto& factor : factors) product = product * factor;
    require(product == cubic.monic(), "residual factor product");
    return factors;
}

bool fit_conic(const std::vector<Place>& anchors, Conic& out) {
    Space conditions;
    auto append = [&](const Place& point) {
        auto x = point.x;
        auto y = point.y;
        std::array<Poly<Z>, 6> values{x*x, x*y, y*y, x, y, one};
        for (auto& value : values) value = value % point.field;
        for (int i = 0; i < point.field.degree(); ++i) {
            Vector row;
            for (const auto& value : values) row.push_back(cb_coefficient(value, i));
            conditions.push_back(std::move(row));
        }
    };
    for (const auto& anchor : anchors) append(anchor);
    auto kernel = nullspace(conditions, 6);
    if (kernel.size() != 1) return false;
    auto first = std::find_if(kernel[0].begin(), kernel[0].end(),
                             [](Z z) { return z != Z(0); });
    Z scale = first->inv();
    for (size_t i = 0; i < out.c.size(); ++i) out.c[i] = kernel[0][i] * scale;
    return true;
}

Poly<Z> quadratic_slopes(const Place& fixed, const GeneralPoint& base) {
    auto slope = reduce_ratio(fixed.y - Poly<Z>{base.y},
                              fixed.x - Poly<Z>{base.x}, fixed.field);
    auto constant = cb_coefficient(slope, 0), linear = cb_coefficient(slope, 1);
    if (linear == Z(0)) return {};
    auto u0 = fixed.field.at(0), u1 = fixed.field.at(1);
    return {constant*constant - linear*u1*constant + linear*linear*u0,
            linear*u1 - Z(2)*constant, Z(1)};
}

EC trace_place(const CBExtensionMap& backmap, const Place& place,
               const mpz_class& order) {
    const auto original_modulus = modulus;
    modulus = place.field;
    F x(place.x), y(place.y);
    const F curve_b(Poly<Z>{Z(mpz_class("2455155546008943817740293915197451784769108058161191238065"))});
    EC trace, first;
    for (int i = 0; i < place.field.degree(); ++i) {
        auto image = backmap.image(x,y).point;
        require(image.zero || image.y*image.y == image.x*image.x*image.x-F(3)*image.x+curve_b,
                "P192 extension equation");
        if (i == 0) {
            first = image;
        } else if (!first.zero) {
            first = EC(first.x.power(prime), first.y.power(prime));
        }
        require(image == first, "back map commutes with Frobenius");
        trace = trace.add(image);
        if (i + 1 < place.field.degree()) {
            x = x.power(prime);
            y = y.power(prime);
        }
    }
    require(trace.zero || (trace.x == trace.x.power(prime) && trace.y == trace.y.power(prime)),
            "trace is rational");
    Z tx, ty;
    if (!trace.zero) {
        tx = scalar(trace.x);
        ty = scalar(trace.y);
    }
    modulus = original_modulus;
    if (trace.zero) return {};
    EC result(F(Poly<Z>{tx}), F(Poly<Z>{ty}));
    require(times(result, order).zero, "trace subgroup");
    return result;
}

bool km_section(QuarticKM& km, const std::vector<Place>& section) {
    auto divisor = section;
    for (const auto& fiber : km.fibers) {
        bool disjoint = true;
        for (const auto& place : section) {
            disjoint &= (place.x - Poly<Z>{Z(fiber.x)}).degree() >= 0;
        }
        if (!disjoint) continue;
        for (int i : fiber.support) {
            const auto& point = km.points.at(size_t(i));
            divisor.push_back(rational({Z(point.x),point.y}));
        }
        break;
    }
    Space constraints;
    for (const auto& place : divisor) {
        std::vector<Poly<Z>> values;
        for (const auto& monomial : km.mons) {
            values.push_back((poly_power(place.x, monomial[0]) *
                              poly_power(place.y, monomial[1])) % place.field);
        }
        for (int j = 0; j < place.field.degree(); ++j) {
            Vector row;
            for (const auto& value : values) row.push_back(cb_coefficient(value,j));
            constraints.push_back(std::move(row));
        }
    }
    require(constraints.size() == 12, "degree twelve KM representative");
    auto coefficients = nullspace(constraints, int(km.mons.size()));
    require(coefficients.size() == 22, "KM expected RR dimension");
    Space values;
    for (const auto& row : coefficients) values.push_back(linear_combination(row, km.v3));
    return km.zero(Class{row_basis(values,evaluation_count)});
}
