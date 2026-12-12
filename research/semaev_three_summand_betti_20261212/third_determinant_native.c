#include <errno.h>
#include <limits.h>
#include <stdio.h>
#include <stdlib.h>
#include <flint/nmod_mat.h>
#include <flint/ulong_extras.h>

_Static_assert(sizeof(unsigned long)*CHAR_BIT == 64, "this replay requires a 64-bit FLINT word");

enum {
    SIZE = 107,
    ENTRIES = SIZE*SIZE+4,
    D_DEGREE = 989,
    B_ORDER = 379,
    QUOTIENT_B_DEGREE = 186,
    QUOTIENT_WEIGHT = 462
};
static const unsigned long BASE = 1UL<<61;
static unsigned long P, GAP;

static inline unsigned long reduce(__uint128_t value)
{
    /* For p = 2^61 - GAP, fold twice using 2^61 == GAP modulo p.
       Inputs are at most 32 products of reduced residues plus one residue. */
    value = (value & (BASE-1))+(value>>61)*GAP;
    unsigned long reduced = (value & (BASE-1))+(value>>61)*GAP;
    return reduced >= P ? reduced-P : reduced;
}
typedef struct { unsigned int b, d; unsigned long value; } term;
typedef struct { size_t count; unsigned int degree; term *terms; unsigned long *specialized; } polynomial;
static polynomial polys[ENTRIES];

static unsigned long parse_integer(const char *text)
{
    char *end;
    errno = 0;
    unsigned long result = strtoul(text, &end, 10);
    if (!*text || *end || errno || text[0] == '-') {
        fprintf(stderr, "Invalid unsigned integer: %s\n", text);
        exit(2);
    }
    return result;
}

static unsigned long *coefficients, *next_rows;
static nmod_mat_t transposed, kernel;
static int degrees;
#define ENTRY(level,row,column) coefficients[((level)*SIZE+(row))*SIZE+(column)]

static int local_valuation(int target)
{
    for (int i = 0; i < SIZE; ++i)
        for (int j = 0; j < SIZE; ++j) {
            const polynomial *f = &polys[i*SIZE+j];
            for (int k = 0; k <= degrees; ++k)
                ENTRY(k,i,j) = k <= (int)f->degree ? f->specialized[k] : 0;
        }
    int valuation = 0;
    while (valuation < target) {
        int max_deg = 0;
        for (int i = 0; i < SIZE; ++i) {
            int shift;
            for (shift = 0; shift <= degrees; ++shift) {
                int nonzero = 0;
                for (int j = 0; j < SIZE; ++j)
                    if (ENTRY(shift,i,j)) { nonzero = 1; break; }
                if (nonzero) break;
            }
            if (shift > degrees) return target;
            valuation += shift;
            if (shift)
                for (int k = 0; k <= degrees; ++k)
                    for (int j = 0; j < SIZE; ++j)
                        ENTRY(k,i,j) = k+shift <= degrees ? ENTRY(k+shift,i,j) : 0;
        }
        if (valuation >= target) break;
        for (int k = degrees; k >= 0; --k) {
            int nonzero = 0;
            for (int i = 0; i < SIZE && !nonzero; ++i)
                for (int j = 0; j < SIZE; ++j)
                    if (ENTRY(k,i,j)) { nonzero = 1; break; }
            if (nonzero) { max_deg = k; break; }
        }
        for (int i = 0; i < SIZE; ++i)
            for (int j = 0; j < SIZE; ++j)
                nmod_mat_entry(transposed, i, j) = ENTRY(0,j,i);
        int dimension = nmod_mat_nullspace(kernel, transposed);
        if (!dimension) break;
        /* Choose distinct replacement rows from an invertible diagonal minor
           of the kernel basis, so the simultaneous row update is invertible. */
        int free_rows[SIZE];
        for (int j = 0; j < dimension; ++j) {
            int source_indices[SIZE], count = 0;
            unsigned long source_coefficients[SIZE];
            free_rows[j] = -1;
            for (int i = 0; i < SIZE; ++i) {
                const unsigned long coefficient = nmod_mat_get_entry(kernel, i, j);
                if (!coefficient) continue;
                if (free_rows[j] < 0) {
                    int isolated = 1;
                    for (int k = 0; k < dimension; ++k)
                        if (k != j && nmod_mat_get_entry(kernel, i, k)) { isolated = 0; break; }
                    if (isolated) free_rows[j] = i;
                }
                source_indices[count] = i;
                source_coefficients[count++] = coefficient;
            }
            if (free_rows[j] < 0) abort();
            for (int degree = 0; degree <= max_deg; ++degree) {
                __uint128_t accumulator[SIZE] = {0};
                for (int source = 0; source < count; ++source) {
                    const unsigned long coefficient = source_coefficients[source];
                    const unsigned long *row = &ENTRY(degree,source_indices[source],0);
                    for (int column = 0; column < SIZE; ++column)
                        accumulator[column] += (__uint128_t)coefficient*row[column];
                    if ((source&31)==31)
                        for (int column = 0; column < SIZE; ++column)
                            accumulator[column] = reduce(accumulator[column]);
                }
                for (int column = 0; column < SIZE; ++column) {
                    const unsigned long value = reduce(accumulator[column]);
                    if (degree == 0 && value != 0)
                        abort();
                    next_rows[(degree*SIZE+j)*SIZE+column] = value;
                }
            }
        }
        for (int j = 0; j < dimension; ++j) {
            const int row = free_rows[j];
            for (int column = 0; column < SIZE; ++column)
                ENTRY(0,row,column) = 0;
            for (int k = 1; k <= max_deg; ++k)
                for (int column = 0; column < SIZE; ++column)
                    ENTRY(k,row,column) = next_rows[(k*SIZE+j)*SIZE+column];
        }
    }
    return valuation;
}

static unsigned long power(unsigned long x, unsigned int n)
{
    unsigned long result = 1, base = x;
    while (n) {
        if (n & 1) result = reduce((__uint128_t)result * base);
        base = reduce((__uint128_t)base * base);
        n /= 2;
    }
    return result;
}

static unsigned long evaluate(const polynomial *f, int b)
{
    unsigned long result = 0;
    for (int i = (int)f->degree; i >= 0; --i)
        result = reduce((__uint128_t)result*b + f->specialized[i]);
    return result;
}

int main(int argc, char **argv)
{
    if (argc != 4) {
        fprintf(stderr, "Usage: %s PRIME SHARD SHARDS < matrix.txt\n", argv[0]);
        return 2;
    }
    P = parse_integer(argv[1]);
    if (P >= BASE || BASE-P > (1UL<<25) || !n_is_prime(P)) {
        fprintf(stderr, "PRIME must be prime and within 2^25 below 2^61.\n");
        return 2;
    }
    GAP = BASE-P;
    const unsigned long shard_index = parse_integer(argv[2]);
    const unsigned long shard_count = parse_integer(argv[3]);
    if (shard_count == 0 || shard_count > D_DEGREE+1 || shard_index >= shard_count)
        return 2;
    const int shard = (int)shard_index;
    const int shards = (int)shard_count;
    unsigned int max_d = 0;
    for (int i = 0; i < ENTRIES; ++i) {
        polynomial *f = &polys[i];
        if (scanf("%zu", &f->count) != 1) return 2;
        f->terms = calloc(f->count, sizeof(term));
        for (size_t k = 0; k < f->count; ++k) {
            term *t = &f->terms[k];
            char coefficient[128];
            if (scanf("%u%u%127s", &t->b, &t->d, coefficient) != 3) return 2;
            int negative = coefficient[0]=='-';
            unsigned long value = 0;
            for (const char *digit = coefficient+negative; *digit; ++digit) {
                if (*digit<'0' || *digit>'9') return 2;
                value = reduce((__uint128_t)value*10 + (*digit-'0'));
            }
            t->value = negative ? P-value : value;
            if (t->value == P) t->value = 0;
            if (t->b > f->degree) f->degree = t->b;
            if (t->d > max_d) max_d = t->d;
        }
        f->specialized = calloc(f->degree+1, sizeof(unsigned long));
    }
    for (int i = 0; i < SIZE*SIZE; ++i)
        if ((int)polys[i].degree > degrees) degrees = polys[i].degree;
    coefficients = calloc((degrees+1)*SIZE*SIZE, sizeof(unsigned long));
    next_rows = calloc((degrees+1)*SIZE*SIZE, sizeof(unsigned long));
    nmod_mat_init(transposed, SIZE, SIZE, P);
    nmod_mat_init(kernel, SIZE, SIZE, P);
    unsigned long *powers = calloc(max_d+1, sizeof(unsigned long));
    const unsigned long scale = reduce((__uint128_t)power(2, 421)*power(3, 228));
    nmod_mat_t matrix;
    nmod_mat_init(matrix, SIZE, SIZE, P);
    unsigned long evaluations = 0, valuation_checks = 0;
    for (int d = shard; d <= D_DEGREE; d += shards) {
        powers[0] = 1;
        for (unsigned int i = 1; i <= max_d; ++i)
            powers[i] = reduce((__uint128_t)powers[i-1]*d);
        for (int i = 0; i < ENTRIES; ++i) {
            polynomial *f = &polys[i];
            for (unsigned int j = 0; j <= f->degree; ++j)
                f->specialized[j] = 0;
            for (size_t j = 0; j < f->count; ++j) {
                const term *t = &f->terms[j];
                f->specialized[t->b] = reduce(f->specialized[t->b]+(__uint128_t)t->value*powers[t->d]);
            }
        }
        const int valuation = local_valuation(B_ORDER);
        if (valuation < B_ORDER) {
            fprintf(stderr,"Unexpected valuation at d=%d: %d\n",d,valuation);
            return 1;
        }
        ++valuation_checks;
        int b_limit = d <= QUOTIENT_WEIGHT ? (QUOTIENT_WEIGHT-d)/2 + 1 : 0;
        if (b_limit > QUOTIENT_B_DEGREE+1)
            b_limit = QUOTIENT_B_DEGREE+1;
        for (int b = 1; b <= b_limit; ++b) {
            for (int i = 0; i < SIZE*SIZE; ++i)
                nmod_mat_entry(matrix, i/SIZE, i%SIZE) = evaluate(&polys[i], b);
            const unsigned long determinant = nmod_mat_det(matrix);
            unsigned long expected = reduce((__uint128_t)scale * power(b, B_ORDER));
            expected = reduce((__uint128_t)expected * power(evaluate(&polys[SIZE*SIZE], b), 56));
            for (int i = SIZE*SIZE+1; i < ENTRIES; ++i)
                expected = reduce((__uint128_t)expected * evaluate(&polys[i], b));
            if (determinant != expected) {
                fprintf(stderr, "Mismatch at b=%d d=%d: got %lu expected %lu\n", b, d, determinant, expected);
                return 1;
            }
            ++evaluations;
        }
        if ((d-shard)/shards % 20 == 0) {
            printf("Shard %d verified through d=%d\n", shard, d);
            fflush(stdout);
        }
    }
    nmod_mat_clear(matrix);
    nmod_mat_clear(kernel);
    nmod_mat_clear(transposed);
    free(powers);
    free(next_rows);
    free(coefficients);
    for (int i = 0; i < ENTRIES; ++i) {
        free(polys[i].terms);
        free(polys[i].specialized);
    }
    printf("Prime %lu shard %d/%d passed: %lu valuations, %lu determinant evaluations\n",
           P, shard, shards, valuation_checks, evaluations);
    return 0;
}
