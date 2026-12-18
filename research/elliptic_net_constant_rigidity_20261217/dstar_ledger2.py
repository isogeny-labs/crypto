#!/usr/bin/env python3
"""D* ledger, second pass: (i) the preprint-faithful count with the precision-driven step count of
Lemma 9.1, and (ii) a ledger-optimised variant valid at every size with g = 1 (all sizes <= 1024 bits
under rule (4.1)), where the redundant-digit expansions of Section 6.3 and the short-box rounds of
Lemma 9.1 are replaced by what they bound.  Nothing here changes the algorithm's mathematics; it only
removes constructions that are needed for the asymptotic statement (g -> infinity) but cost
2^{11.17 s} per extra lattice variable at practical sizes.

Faithful count (sources in dstar_ledger.py):
  s = a + (4d-1)(2g+1) + d(6g+3) + 2d + 2m*ell,   m = 2d
  ell = first integer with (3/5)^ell ceil(log2(2 B0)) <= 1,  B0 ~ J = D R  [Lemma 9.1 / (9.6)]
  R = P + b + 20 d + 32, D = 8 R, P = 16 l0, l0 = 1024 Lambda0, Lambda0 = M + b + 5d + ceil(log2 N_G) + 32  [(9.4), (9.5)]
  per level: 2^{(2s+1)+(2r+1)+r log2 3+(r+1)}, r = 2s   [Appendix A]
Optimised count at g = 1:
  nets: the theta index l_mu has range <= sqrt(2K) ~ 2B = 2^{O(sqrt n)}; keep it as ONE variable
        (the only requirement, (7.3), is a bound C <= 2^{O(sqrt n)} on every variable; J0 grows from ~B^2 to ~4B^2)
  quotient: l as above (1); nu and k: one level of (v, w) plus a top variable (3 each) -> 7 per quotient
  intervals: keep (j_i, k_i) (2d variables) but ENUMERATE the polynomial boxes of (9.6)-(9.7) instead of
        Lemma 9.1's ell rounds: cost (2 B0)^{2d} outside the lattice, no short-box variables;
        compare: each round adds 2m = 4d variables (2^{11.17*4d} per round) and only shrinks W to 41 W^{3/5}
  nodes: J0 ~ 4B^2 instead of ~B^2 multiplies the node count by at most 4B^2 (counted)
Floor: s_min = a + (4d-1) + 3d with any routine of cost 2^{c0 s}; rho-competitive at 256 bits needs c0 < 128/s_min.
"""
import math

def params(n):
    a = math.ceil(math.sqrt(n)); d = math.ceil(math.sqrt(12 * n / math.ceil(math.log2(n)))); g = math.ceil(a / d)
    B = 2 ** (2 * math.ceil(n / (2 * a))) + 1; Y = B ** g
    return a, d, g, B, Y

def precision_chain(n, d):
    # (9.4): M = requested absolute precision (take M = n, the final answer needs only ~n bits), b = mass bound (poly, take 4n)
    M = n; b = 4 * n; logNG = d * math.log2(1 + 2 * (2 * math.log2(2 ** (n / d)) + 10))   # N_G = prod (1+2J_i), J_i ~ log2(2 A0 L_i)
    Lambda0 = M + b + 5 * d + math.ceil(logNG) + 32
    l0 = 1024 * Lambda0; P = 16 * l0
    R = P + b + 20 * d + 32; D = 8 * R; J = D * R           # (9.5)
    B0 = J                                                   # short boxes -J <= j_i < J, 0 <= k_i < P'
    ell = 0
    while (3 / 5) ** ell * math.ceil(math.log2(2 * B0)) > 1: ell += 1
    return dict(Lambda0=Lambda0, P=P, R=R, J=J, B0=B0, ell=ell)

def gauss_bits(s):
    r = 2 * s
    return (2 * s + 1) + (2 * r + 1) + r * math.log2(3) + (r + 1)

def row(bits):
    n = bits + 3; a, d, g, B, Y = params(n); pc = precision_chain(n, d); ell = pc['ell']
    logB = math.log2(B); logY = math.log2(Y)
    # faithful
    s_f = a + (4 * d - 1) * (2 * g + 1) + d * (6 * g + 3) + 2 * d + 4 * d * ell
    g_f = gauss_bits(s_f)
    # optimised (g = 1 only)
    assert g == 1
    s_o = a + (4 * d - 1) + 7 * d + 2 * d
    enum_bits = 2 * d * math.log2(2 * pc['B0'])
    extra_nodes = math.log2(4) + 2 * logB
    g_o = gauss_bits(s_o) + enum_bits + extra_nodes
    # floor
    s_min = a + (4 * d - 1) + 3 * d
    rho = bits / 2 - 0.17
    return dict(bits=bits, a=a, d=d, logB=logB, ell=ell, P=pc['P'], logB0=math.log2(pc['B0']),
                s_f=s_f, g_f=g_f, k_f=g_f / math.sqrt(n), s_o=s_o, enum=enum_bits, g_o=g_o, k_o=g_o / math.sqrt(n),
                s_min=s_min, c0=rho / s_min, rho=rho)

if __name__ == "__main__":
    print("per-tuple exponent (bits) of the preprint's own Appendix-A count, faithful vs ledger-optimised (g = 1), and the floor")
    print(f"{'bits':>5} {'d':>3} {'log2B':>5} {'ell':>3} {'log2P':>5} {'log2B0':>6} | {'s_faith':>7} {'bits_f':>7} {'kappa_f':>7} | {'s_opt':>5} {'enum':>6} {'bits_o':>7} {'kappa_o':>7} | {'s_min':>5} {'c0 needed':>9} {'rho':>6}")
    for bits in (64, 128, 256, 512, 1024):
        r = row(bits)
        print(f"{r['bits']:>5} {r['d']:>3} {r['logB']:>5.0f} {r['ell']:>3} {math.log2(r['P']):>5.1f} {r['logB0']:>6.1f} | {r['s_f']:>7} {r['g_f']:>7.0f} {r['k_f']:>7.0f} | {r['s_o']:>5} {r['enum']:>6.0f} {r['g_o']:>7.0f} {r['k_o']:>7.0f} | {r['s_min']:>5} {r['c0']:>9.2f} {r['rho']:>6.0f}")
    print()
    print("bits_f / bits_o: log2 of the Appendix-A operations per frequency tuple per recursion level (faithful) and of")
    print("(Appendix-A on the reduced lattice) x (box enumeration) x (extra nodes) (optimised). kappa = bits/sqrt(n).")
    print("c0 needed: exponent constant per lattice dimension a Gaussian-sum routine would need for 2^(c0 s_min) <= matched rho.")
