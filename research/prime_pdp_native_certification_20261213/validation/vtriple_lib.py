import json, os
from vlib import solve
def solve_with_units(cnf, vj, triple):
    v = json.load(open(vj)); lines = open(cnf).read().split("\n")
    hdr = lines[0].split(); nv, nc = int(hdr[2]), int(hdr[3])
    units = []
    for i, (x, y) in enumerate(triple):
        for word, val in ((v["x"][i], x), (v["y"][i], y)):
            for k, l in enumerate(word):
                units.append(l if (val >> k) & 1 else -l)
    body = "\n".join(lines[1:]).rstrip("\n")
    tmp = cnf + ".u.cnf"
    open(tmp, "w").write(f"p cnf {nv} {nc + len(units)}\n" + body + "\n" + "".join(f"{u} 0\n" for u in units))
    rc, verdict, model = solve(tmp)
    os.remove(tmp)
    return verdict
