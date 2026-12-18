#include <assert.h>
#include <stdbool.h>
#include <stdio.h>

enum { characteristic = 7 };

typedef struct {
    int x, y;
    bool infinity;
} Point;

static const Point origin = {0, 0, true};

static int residue(int x)
{
    return (x % characteristic + characteristic) % characteristic;
}

static int power(int base, unsigned exponent)
{
    int result = 1;
    for (unsigned i = 0; i < exponent; ++i)
        result = residue(result * base);
    return result;
}

static bool same(Point p, Point q)
{
    return p.infinity == q.infinity &&
        (p.infinity || (p.x == q.x && p.y == q.y));
}

static int quotient(int numerator, int denominator)
{
    assert(residue(denominator) != 0);
    for (int q = 0; q < characteristic; ++q)
        if (residue(denominator * q - numerator) == 0)
            return q;
    assert(false);
    return 0;
}

static Point chord(Point p, Point q)
{
    if (p.infinity)
        return q;
    if (q.infinity)
        return p;
    if (p.x == q.x && residue(p.y + q.y) == 0)
        return origin;

    int slope = p.x == q.x
        ? quotient(3 * p.x * p.x + 1, 2 * p.y)
        : quotient(q.y - p.y, q.x - p.x);

    // Recover the third intersection by substituting the line into the cubic.
    for (int x = 0; x < characteristic; ++x) {
        int y = residue(p.y + slope * (x - p.x));
        if (residue(x + p.x + q.x - slope * slope) == 0) {
            assert(residue(y * y - x * x * x - x - 3) == 0);
            return (Point){x, residue(-y), false};
        }
    }
    assert(false);
    return origin;
}

static Point frobenius(Point p)
{
    if (p.infinity)
        return p;
    return (Point){power(p.x, 7), power(p.y, 7), false};
}

static Point multiple(unsigned n, Point p)
{
    Point result = origin;
    for (unsigned i = 0; i < n; ++i)
        result = chord(result, p);
    return result;
}

typedef struct { int x, y, z; } Lift;

static Lift multiply(Lift a, Lift b)
{
    return (Lift){a.x + b.x, a.y + b.y, a.z + b.z + a.x * b.y};
}

static Lift inverse(Lift a)
{
    return (Lift){-a.x, -a.y, -a.z + a.x * a.y};
}

static bool same_lift(Lift a, Lift b)
{
    return a.x == b.x && a.y == b.y && a.z == b.z;
}

static Lift scale(Lift a, int r, int s)
{
    return (Lift){r * a.x, s * a.y, r * s * a.z};
}

static int central_commutator(Lift a, Lift b)
{
    Lift commutator = multiply(multiply(multiply(a, b), inverse(a)), inverse(b));
    assert(commutator.x == 0 && commutator.y == 0);
    return commutator.z;
}

static int line_class(int x)
{
    return x * x;
}

static int pulled_class(int x)
{
    return line_class(2 * x);
}

int main(void)
{
    assert(residue(4 + 27 * 3 * 3) != 0);
    for (int t = 1; t < characteristic; ++t)
        assert(quotient(1, t) == power(t, 5));

    int curve_count = 1, two_count = 1, three_count = 1;
    int sign_failures = 0, multiplicity_failures = 0, exchange_sign_failures = 0;
    for (int x = 0; x < characteristic; ++x) {
        for (int y = 0; y < characteristic; ++y) {
            Point p = {x, y, false};
            assert(same(frobenius(p), p));
            bool expected = (x == 4 && (y == 1 || y == 6)) ||
                (x == 5 && y == 0) || (x == 6 && (y == 1 || y == 6));
            bool on_curve = residue(y * y - x * x * x - x - 3) == 0;
            assert(on_curve == expected);
            if (!on_curve)
                continue;
            Point twice = multiple(2, p), thrice = multiple(3, p);
            int psi2 = residue(2 * y);
            int psi3 = residue(3 * power(x, 4) + 6 * x * x + 36 * x - 1);
            int wrong_psi3 = residue(3 * power(x, 4) + 6 * x * x + 36 * x + 1);
            assert(twice.infinity == (x == 5 && y == 0));
            assert(thrice.infinity == (x == 6 && (y == 1 || y == 6)));
            ++curve_count;
            two_count += twice.infinity;
            three_count += thrice.infinity;
            assert(twice.infinity == (psi2 == 0));
            assert(thrice.infinity == (psi3 == 0));
            sign_failures += thrice.infinity != (wrong_psi3 == 0);
            if (!twice.infinity) {
                int numerator = power(x, 4) - 2 * x * x - 24 * x + 1;
                assert(twice.x == quotient(numerator, psi2 * psi2));
                multiplicity_failures += twice.x != quotient(numerator, psi2);
            }
            if (!thrice.infinity) {
                int psi4 = residue(4 * y * (power(x, 6) + 5 * power(x, 4) +
                    60 * power(x, 3) - 5 * x * x - 12 * x - 73));
                assert(thrice.x == quotient(x * psi3 * psi3 - psi4 * psi2, psi3 * psi3));
            }
            Point vp = multiple(7, p);
            assert(same(frobenius(vp), vp) && same(multiple(7, frobenius(p)), vp));
            Point neg_vp = vp.infinity ? vp : (Point){vp.x, residue(-vp.y), false};
            exchange_sign_failures += !same(frobenius(neg_vp), vp);
        }
    }
    assert(curve_count == 6 && two_count == 2 && three_count == 3);
    assert(sign_failures > 0 && multiplicity_failures > 0 && exchange_sign_failures > 0);

    // Bool with F the nonidentity permutation. A factor through F is unique.
    int f[] = {1, 0};
    int p_a[] = {1, 0};
    int p_b[] = {1, 0};
    int factors = 0;
    for (int left = 0; left <= 1; ++left) {
        for (int right = 0; right <= 1; ++right) {
            int v[] = {left, right};
            if (v[f[0]] == p_a[0] && v[f[1]] == p_a[1]) {
                ++factors;
                assert(f[v[0]] == p_b[0] && f[v[1]] == p_b[1]);
            }
        }
    }
    assert(factors == 1);

    int weight_failures = 0, theta_sign_failures = 0;
    for (int x = -2; x <= 2; ++x) {
        for (int y = -2; y <= 2; ++y) {
            Lift a = {x, y, 9}, b = {1, -1, -5};
            Lift c = {-3, 2, 1}, identity = {0, 0, 0};
            assert(same_lift(multiply(multiply(a, b), c), multiply(a, multiply(b, c))));
            assert(same_lift(multiply(a, inverse(a)), identity));
            assert(same_lift(multiply(inverse(a), a), identity));
            assert(same_lift(scale(multiply(a, b), 2, 3),
                             multiply(scale(a, 2, 3), scale(b, 2, 3))));
            int base = central_commutator(a, b);
            int pulled = central_commutator(scale(a, 2, 3), scale(b, 2, 3));
            assert(base == -x - y && pulled == 6 * base);
            weight_failures += pulled != (2 + 3) * base;
            theta_sign_failures += pulled != -6 * base;
        }
    }
    assert(weight_failures > 0 && theta_sign_failures > 0);

    int translation_failures = 0;
    for (int x = -2; x <= 2; ++x) {
        for (int a = -2; a <= 2; ++a) {
            int translated_pullback = pulled_class(x + a) - pulled_class(x);
            int pulled_translation = line_class(2 * x + 2 * a) - line_class(2 * x);
            assert(translated_pullback == pulled_translation);
            int wrong_translation = line_class(2 * x + 3 * a) - line_class(2 * x);
            translation_failures += translated_pullback != wrong_translation;
        }
    }
    assert(translation_failures > 0);
    printf("Point count %d, 2-torsion %d, 3-torsion %d\n", curve_count, two_count, three_count);
    printf("Detected mutations: division sign %d, dropped denominator multiplicity %d, "
           "Verschiebung sign %d, theta sign %d, polarization weight %d\n",
           sign_failures, multiplicity_failures, exchange_sign_failures,
           theta_sign_failures, weight_failures);
    printf("Detected translation equivariance mutation in %d cases\n", translation_failures);
}
