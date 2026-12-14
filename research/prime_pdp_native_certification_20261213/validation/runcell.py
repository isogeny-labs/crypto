import subprocess, sys, time, resource, os, json, hashlib
S = "/tmp/claude-0/s/445972754893/scratchpad/cadbuild/src/build/cadical"
D = "/tmp/claude-0/s/445972754893/scratchpad/bin/drat-trim"
def run(cmd, outf):
    r0 = resource.getrusage(resource.RUSAGE_CHILDREN)
    t0 = time.perf_counter()
    with open(outf, "wb") as fo:
        rc = subprocess.run(cmd, stdout=fo, stderr=subprocess.STDOUT).returncode
    t1 = time.perf_counter()
    r1 = resource.getrusage(resource.RUSAGE_CHILDREN)
    return rc, t1 - t0, (r1.ru_utime - r0.ru_utime) + (r1.ru_stime - r0.ru_stime), r1.ru_maxrss / 1024
def main(cnf, tag, check=True, cap=900):
    drat = tag + ".drat"
    rc, wall, cpu, rss = run(["nice", S, "--binary=false", "-q", "-t", str(cap), cnf, drat], tag + ".solver.out")
    out = open(tag + ".solver.out").read()
    verdict = [l for l in out.splitlines() if l.startswith("s ")]
    res = dict(cnf=cnf, solver_rc=rc, solver_wall_s=round(wall, 2), solver_cpu_s=round(cpu, 2), solver_verdict=verdict, drat_bytes=os.path.getsize(drat) if os.path.exists(drat) else None)
    if rc == 20 and check:
        rc2, wall2, cpu2, rss2 = run([D, cnf, drat], tag + ".dt.out")
        txt = open(tag + ".dt.out", "rb").read().decode("latin1").replace("\r", "\n")
        keep = [l for l in txt.splitlines() if l.startswith("s ") or "verification time" in l or "WARNING" in l or "core lemmas" in l or "resolution steps" in l or "RAT" in l]
        res.update(checker_rc=rc2, checker_wall_s=round(wall2, 2), checker_lines=keep)
    print(json.dumps(res))
if __name__ == "__main__":
    main(sys.argv[1], sys.argv[2])
