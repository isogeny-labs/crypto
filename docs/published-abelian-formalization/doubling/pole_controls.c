#include <assert.h>
#include <stdio.h>

enum { prime = 13, degree = 2 };

typedef struct {
    int coefficient[degree + 1];
} Jet;

static int mod(int x)
{
    return (x % prime + prime) % prime;
}

static Jet constant(int x)
{
    return (Jet){{mod(x), 0, 0}};
}

static Jet add(Jet a, Jet b)
{
    Jet result;
    for (int i = 0; i <= degree; ++i)
        result.coefficient[i] = mod(a.coefficient[i] + b.coefficient[i]);
    return result;
}

static Jet multiply(Jet a, Jet b)
{
    Jet result = constant(0);
    for (int i = 0; i <= degree; ++i)
        for (int j = 0; i + j <= degree; ++j)
            result.coefficient[i + j] =
                mod(result.coefficient[i + j] + a.coefficient[i] * b.coefficient[j]);
    return result;
}

static int order(Jet a)
{
    for (int i = 0; i <= degree; ++i)
        if (a.coefficient[i] != 0)
            return i;
    return degree + 1;
}

static Jet cubic(Jet x, int a, int b)
{
    return add(add(multiply(multiply(x, x), x), multiply(constant(a), x)), constant(b));
}

static Jet derivative(Jet x, int a)
{
    return add(multiply(constant(3), multiply(x, x)), constant(a));
}

static Jet numerator(Jet x, int a, int b)
{
    Jet d = derivative(x, a);
    return add(multiply(d, d), multiply(constant(-8), multiply(x, cubic(x, a, b))));
}

/* Count solutions of f(x(t)) = t^2 in F_13[t]/(t^3) with fixed center. */
static int lifts(int root, int a, int b, Jet *witness)
{
    int count = 0;
    for (int linear = 0; linear < prime; ++linear) {
        for (int quadratic = 0; quadratic < prime; ++quadratic) {
            Jet x = {{root, linear, quadratic}};
            Jet error = add(cubic(x, a, b), (Jet){{0, 0, prime - 1}});
            if (order(error) > degree) {
                ++count;
                *witness = x;
            }
        }
    }
    return count;
}

int main(void)
{
    // x^3 + 6x + 6 = (x-1)(x-2)(x-10) over F_13.
    const int a = 6, b = 6;
    const Jet denominator = {{0, 0, 4}}, dropped_factor = {{0, 2, 0}};
    int roots = 0, caught = 0;
    for (int root = 0; root < prime; ++root) {
        if (order(cubic(constant(root), a, b)) == 0)
            continue;
        ++roots;
        Jet x;
        assert(lifts(root, a, b, &x) == 1);
        assert(x.coefficient[1] == 0 && x.coefficient[2] != 0);
        int numerator_order = order(numerator(x, a, b));
        assert(numerator_order == 0 && order(denominator) - numerator_order == 2);
        caught += order(dropped_factor) - numerator_order != 2;
    }
    assert(roots == 3 && caught == 3);

    // x^3 - 12x + 16 = (x-2)^2(x+4). At the repeated root, y=t has no lift.
    const int singular_root = 2;
    assert(order(cubic(constant(singular_root), -12, 16)) > degree);
    assert(order(derivative(constant(singular_root), -12)) > degree);
    assert(order(numerator(constant(singular_root), -12, 16)) > degree);
    Jet discarded;
    assert(lifts(singular_root, -12, 16, &discarded) == 0);
    assert(lifts(prime - 4, -12, 16, &discarded) == 1);
    printf("Simple roots: %d. Dropped factor detected at %d roots.\n", roots, caught);
    puts("Repeated root: numerator vanishes and the y=t lift fails modulo t^3.");
}
