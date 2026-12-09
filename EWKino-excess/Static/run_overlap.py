"""Pairwise overlap verdicts for the four analyses in adl/.

Usage: python3 run_overlap.py /path/to/adl-overlap-analyzer
Reads ../ADL and writes verdicts.csv next to this script.
"""
import sys, os, csv, collections
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(sys.argv[1], "Overlap_pipeline"))
from cpp_parser_bridge import load_adl_file_cpp
from overlap_checker import compare

A = {k: load_adl_file_cpp(os.path.join(HERE, "..", "ADL", k + ".adl")) for k in
     ["ATLAS-SUSY-2018-16", "ATLAS-SUSY-2016-25", "CMS-SUS-18-004", "CMS-EXO-23-017"]}
# ATLAS-SUSY-2018-16: the four channels of SR-E with mll < 20 GeV
SRE = {"SR_E_high_iMLLf", "SR_E_med_iMLLf", "SR_E_low_iMLLf", "SR_E_lT_iMLLf"}

def regs(k):
    if k == "ATLAS-SUSY-2018-16":
        return SRE
    if k == "CMS-EXO-23-017":
        return {r for r in A[k].regions if r.startswith("SR")}
    return None

out, ks = [], list(A)
for i in range(len(ks)):
    for j in range(i + 1, len(ks)):
        a, b = ks[i], ks[j]
        rep = compare(A[a], A[b], regions_a=regs(a))
        rr = [r for r in rep.region_results if not regs(b) or r.region_b in regs(b)]
        out += [dict(a=a, ra=r.region_a, b=b, rb=r.region_b, v=r.verdict) for r in rr]
        print(a, b, dict(collections.Counter(r.verdict for r in rr)), flush=True)
with open(os.path.join(HERE, "verdicts.csv"), "w", newline="") as f:
    w = csv.writer(f)
    w.writerow(["analysis_a", "region_a", "analysis_b", "region_b", "verdict"])
    for r in out:
        w.writerow([r["a"], r["ra"], r["b"], r["rb"], r["v"]])
