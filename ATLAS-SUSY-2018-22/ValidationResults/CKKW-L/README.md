# ATLAS-SUSY-2018-22 — Validation with CKKW-L samples

**Reference:** ATLAS cutflows of the model-independent signal regions from HEPData, weighted yields for 139 fb⁻¹.

## Generation chain

MadGraph5_aMC@NLO 3.5.7 → Pythia 8.312 (interface 1.3.0), A14 tune, NNPDF2.3LO → Delphes 3.5.1 (anti-kt R = 0.4 jets) → CutLang 2.16.0 with the ADL of this analysis.
Merging: CKKW-L, merging scale m/4 (at most 500 GeV), with m the gluino or squark mass, up to two extra partons.
Libraries: LHAPDF 6.5.6, HepMC2 2.06.11, ROOT 6.30/02.
Models: gluino pair (`GG_direct`, g̃ → qq̄χ̃⁰₁) and squark pair (`SS_direct`, q̃ → qχ̃⁰₁) with direct decays.

CutLang yields are normalised to the ATLAS weighted number of generated events W: N = W · n_pass / n_gen.

## Selection

Only benchmark/region pairs whose CutLang/ATLAS yield ratio lies within 5% (0.95–1.05) at every cut are listed.

| Benchmark (GeV) | Regions | Final ratio |
|---|---|---|
| `GG_direct_2200_600` | SR4j-1000, SR4j-2200, SR4j-3400, SR5j-1600 | 1.04, 1.03, 1.00, 1.02 |
| `GG_direct_1800_1000` | SR4j-1000, SR4j-2200 | 1.01, 1.03 |
| `GG_direct_1400_1000` | SR5j-1600 | 1.04 |
| `SS_direct_1400_600` | SR2j-1600, SR2j-2200, SR2j-2800 | 1.01, 1.01, 0.99 |
| `SS_direct_1200_600` | SR2j-1600, SR2j-2200 | 1.01, 0.96 |

## Files

| File | Content |
|---|---|
| `CutflowComparison_<model>_<m1>_<m2>.txt` | every cut of the listed regions: ATLAS and ADL/CutLang yields, cut-by-cut efficiencies and their ratios |
| `<model>_<m1>_<m2>_cutflow.png` | CutLang/ATLAS cumulative yield after every region cut; band ±5% |

Error bars in the figures: statistical uncertainty of the CutLang sample only; the ATLAS uncertainties are not included.

Results by Kagan Sahan (7 December 2026).
