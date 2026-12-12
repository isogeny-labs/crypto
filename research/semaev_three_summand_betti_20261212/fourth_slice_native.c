#include <limits.h>
#include <stdio.h>
#include <stdlib.h>
#include <flint/nmod.h>
#include <flint/nmod_mat.h>
#include <flint/ulong_extras.h>

_Static_assert(sizeof(unsigned long) * CHAR_BIT == 64, "the slice replay requires 64-bit words");

typedef struct {
    size_t length;
    unsigned long *coefficients;
} polynomial;

static unsigned long read_word(void)
{
    unsigned long value;
    if (fread(&value, sizeof(value), 1, stdin) != 1) {
        fprintf(stderr, "Incomplete slice input.\n");
        exit(2);
    }
    return value;
}

int main(void)
{
    const unsigned long prime = read_word();
    const unsigned long size = read_word();
    const unsigned long points = read_word();
    if (!n_is_prime(prime) || !size || size > 1024 || !points)
        return 2;

    polynomial *entries = calloc(size * size, sizeof(*entries));
    if (!entries)
        return 2;
    for (size_t i = 0; i < size * size; ++i) {
        polynomial *entry = &entries[i];
        entry->length = read_word();
        if (!entry->length)
            continue;
        if (entry->length > 4096)
            return 2;
        entry->coefficients = calloc(entry->length, sizeof(unsigned long));
        if (!entry->coefficients)
            return 2;
        for (size_t k = 0; k < entry->length; ++k) {
            entry->coefficients[k] = read_word();
            if (entry->coefficients[k] >= prime)
                return 2;
        }
    }

    nmod_mat_t matrix;
    nmod_mat_init(matrix, size, size, prime);
    nmod_t modulus;
    nmod_init(&modulus, prime);
    for (unsigned long index = 0; index < points; ++index) {
        const unsigned long b = read_word();
        const unsigned long expected = read_word();
        if (b >= prime || expected >= prime)
            return 2;
        for (size_t i = 0; i < size; ++i) {
            for (size_t j = 0; j < size; ++j) {
                const polynomial *entry = &entries[i * size + j];
                unsigned long value = 0;
                for (size_t k = entry->length; k > 0; --k)
                    value = nmod_addmul(entry->coefficients[k - 1], value, b, modulus);
                nmod_mat_entry(matrix, i, j) = value;
            }
        }
        const unsigned long determinant = nmod_mat_det(matrix);
        if (determinant != expected) {
            fprintf(stderr, "Slice mismatch at b=%lu: got %lu, expected %lu.\n", b, determinant, expected);
            return 1;
        }
    }

    nmod_mat_clear(matrix);
    for (size_t i = 0; i < size * size; ++i)
        free(entries[i].coefficients);
    free(entries);
    return 0;
}
