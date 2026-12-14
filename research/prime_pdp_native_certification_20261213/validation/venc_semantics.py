import sys, json
sys.path.insert(0, '.')
from vcensus import *
out = {}
for B in (6, 10, 12, 20, 30, 40, 50, 53, 55, 57, 60):
    reps = census(B)
    # encoder semantics: some triple with x(P3) != x(Q)
    enc = set()
    for T, lst in reps.items():
        if any(P3[0] != T[0] for (_, _, P3) in lst):
            enc.add(T)
    lost = sorted(set(reps) - enc)
    out[B] = lost
    print(B, "true-decomposable", len(reps), "encoder-decomposable", len(enc), "lost to x(P3)!=x(Q) clause:", len(lost), lost[:10])
json.dump({str(k): v for k, v in out.items()}, open("enc_lost.json", "w"))
