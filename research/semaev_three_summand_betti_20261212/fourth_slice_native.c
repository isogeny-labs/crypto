#include <limits.h>
#include <stdio.h>
#include <stdlib.h>
#include <flint/nmod.h>
#include <flint/nmod_mat.h>
#include <flint/nmod_poly.h>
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

static int row_is_zero(const nmod_mat_t matrix, size_t row, size_t size)
{
    for (size_t j = 0; j < size; ++j)
        if (nmod_mat_entry(matrix, row, j))
            return 0;
    return 1;
}

static int column_is_zero(const nmod_mat_t matrix, size_t column, size_t size)
{
    for (size_t i = 0; i < size; ++i)
        if (nmod_mat_entry(matrix, i, column))
            return 0;
    return 1;
}

static int check_local_order(const polynomial *entries, size_t size, size_t width,
                             unsigned long prime, unsigned long root, unsigned long target,
                             int complete)
{
    const size_t allocated_width = width;
    nmod_mat_t *layers = calloc(width, sizeof(*layers));
    size_t *replaced = calloc(size, sizeof(*replaced));
    if (!layers || !replaced)
        exit(2);
    for (size_t k = 0; k < width; ++k)
        nmod_mat_init(layers[k], size, size, prime);
    nmod_t modulus;
    nmod_init(&modulus, prime);
    nmod_poly_t input, shifted;
    nmod_poly_init(input, prime);
    nmod_poly_init(shifted, prime);
    unsigned long *prefix = calloc(width, sizeof(*prefix));
    if (!prefix)
        exit(2);
    for (size_t i = 0; i < size; ++i) {
        for (size_t j = 0; j < size; ++j) {
            const polynomial *entry = &entries[i * size + j];
            if (!entry->length)
                continue;
            const size_t length = entry->length < width ? entry->length : width;
            if (!root) {
                for (size_t k = 0; k < length; ++k)
                    nmod_mat_entry(layers[k], i, j) = entry->coefficients[k];
            } else if (complete) {
                nmod_poly_zero(input);
                for (size_t k = 0; k < entry->length; ++k)
                    nmod_poly_set_coeff_ui(input, k, entry->coefficients[k]);
                nmod_poly_taylor_shift(shifted, input, root);
                for (size_t k = 0; k < length; ++k)
                    nmod_mat_entry(layers[k], i, j) = nmod_poly_get_coeff_ui(shifted, k);
            } else {
                /* Horner's rule at root+z, retaining only the needed jet. */
                for (size_t k = 0; k < length; ++k)
                    prefix[k] = 0;
                for (size_t k = entry->length; k > 0; --k) {
                    for (size_t l = length - 1; l > 0; --l)
                        prefix[l] = nmod_addmul(prefix[l - 1], prefix[l], root, modulus);
                    prefix[0] = nmod_addmul(entry->coefficients[k - 1], prefix[0], root, modulus);
                }
                for (size_t k = 0; k < length; ++k)
                    nmod_mat_entry(layers[k], i, j) = prefix[k];
            }
        }
    }
    free(prefix);
    nmod_poly_clear(shifted);
    nmod_poly_clear(input);

    nmod_mat_t transposed, kernel;
    nmod_mat_init(transposed, size, size, prime);
    nmod_mat_init(kernel, size, size, prime);
    unsigned long order = 0;
    while (order < target) {
        size_t max_shift = 0;
        int exhausted = 0;
        for (size_t i = 0; i < size; ++i) {
            size_t shift = 0;
            while (shift < width && row_is_zero(layers[shift], i, size))
                ++shift;
            if (shift == width) {
                if (complete) {
                    order = target; /* A zero row makes the determinant identically zero. */
                    break;
                }
                order += width;
                exhausted = 1;
                continue;
            }
            order += shift;
            if (shift > max_shift)
                max_shift = shift;
            if (!shift)
                continue;
            for (size_t k = 0; k < width; ++k)
                for (size_t j = 0; j < size; ++j)
                    nmod_mat_entry(layers[k], i, j) = k + shift < width
                        ? nmod_mat_entry(layers[k + shift], i, j) : 0;
        }
        if (order >= target || exhausted)
            break;
        if (!root && complete) {
            /* Remove visible column factors before forming another kernel. */
            for (size_t j = 0; j < size; ++j) {
                size_t shift = 0;
                while (shift < width && column_is_zero(layers[shift], j, size))
                    ++shift;
                if (shift == width) {
                    order = target;
                    break;
                }
                order += shift;
                if (!shift)
                    continue;
                for (size_t k = 0; k < width; ++k)
                    for (size_t i = 0; i < size; ++i)
                        nmod_mat_entry(layers[k], i, j) = k + shift < width
                            ? nmod_mat_entry(layers[k + shift], i, j) : 0;
            }
            if (order >= target)
                break;
        }
        if (complete) {
            while (width > 1 && nmod_mat_is_zero(layers[width - 1]))
                --width;
        } else {
            /* Each division lowers the precision of that row. Retain only
               the common precision before mixing rows again. */
            width -= max_shift;
        }

        nmod_mat_transpose(transposed, layers[0]);
        const size_t nullity = nmod_mat_nullspace(kernel, transposed);
        if (!nullity)
            break;
        nmod_mat_t operations, product;
        nmod_mat_init(operations, nullity, size, prime);
        nmod_mat_init(product, nullity, size, prime);
        for (size_t i = 0; i < nullity; ++i) {
            replaced[i] = size;
            for (size_t j = 0; j < size; ++j) {
                const unsigned long coefficient = nmod_mat_entry(kernel, j, i);
                nmod_mat_entry(operations, i, j) = coefficient;
                if (!coefficient || replaced[i] != size)
                    continue;
                size_t k = 0;
                while (k < nullity && (k == i || !nmod_mat_entry(kernel, j, k)))
                    ++k;
                if (k == nullity)
                    replaced[i] = j;
            }
            if (replaced[i] == size) {
                fprintf(stderr, "The local kernel basis lacks a diagonal replacement minor.\n");
                exit(2);
            }
        }
        for (size_t k = 0; k < width; ++k) {
            if (nmod_mat_is_zero(layers[k]))
                continue;
            nmod_mat_mul(product, operations, layers[k]);
            for (size_t i = 0; i < nullity; ++i) {
                if (!k && !row_is_zero(product, i, size)) {
                    fprintf(stderr, "A local row relation failed its constant-layer check.\n");
                    exit(2);
                }
                for (size_t j = 0; j < size; ++j)
                    nmod_mat_entry(layers[k], replaced[i], j) = nmod_mat_entry(product, i, j);
            }
        }
        nmod_mat_clear(product);
        nmod_mat_clear(operations);
    }
    nmod_mat_clear(kernel);
    nmod_mat_clear(transposed);
    for (size_t k = 0; k < allocated_width; ++k)
        nmod_mat_clear(layers[k]);
    free(replaced);
    free(layers);
    return order >= target;
}

int main(void)
{
    const unsigned long prime = read_word();
    const unsigned long size = read_word();
    const unsigned long points = read_word();
    const unsigned long locals = read_word();
    if (!n_is_prime(prime) || !size || size > 1024 || (!points && !locals))
        return 2;

    polynomial *entries = calloc(size * size, sizeof(*entries));
    size_t width = 1;
    if (!entries)
        return 2;
    for (size_t i = 0; i < size * size; ++i) {
        polynomial *entry = &entries[i];
        entry->length = read_word();
        if (!entry->length)
            continue;
        if (entry->length > 4096)
            return 2;
        if (entry->length > width)
            width = entry->length;
        entry->coefficients = calloc(entry->length, sizeof(unsigned long));
        if (!entry->coefficients)
            return 2;
        for (size_t k = 0; k < entry->length; ++k) {
            entry->coefficients[k] = read_word();
            if (entry->coefficients[k] >= prime)
                return 2;
        }
    }

    for (unsigned long index = 0; index < locals; ++index) {
        const unsigned long root = read_word();
        const unsigned long target = read_word();
        if (root >= prime || !target)
            return 2;
        int proved = root && width > 4
            && check_local_order(entries, size, 4, prime, root, target, 0);
        if (!proved)
            proved = check_local_order(entries, size, width, prime, root, target, 1);
        if (!proved) {
            fprintf(stderr, "Order below %lu at b=%lu.\n", target, root);
            return 1;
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
