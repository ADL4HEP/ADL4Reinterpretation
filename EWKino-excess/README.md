# Static overlap of searches around the compressed-electroweakino excess

ATLAS-SUSY-2018-16 sees 383 events in SR-E (mℓℓ < 20 GeV) where 301 ± 23 are expected (2.7σ). Could other searches select these events at all? The answer here comes from the selections alone, with [ADL Overlap Analyzer](https://gitlab.com/openmapp/adl-overlap-analyzer). No simulation and no signal model are used.

| Analysis | Data | ADL file |
|---|---|---|
| ATLAS-SUSY-2018-16 | 139 fb⁻¹ | translated from SimpleAnalysis (EwkCompressed2018) |
| ATLAS-SUSY-2016-25 | 36.1 fb⁻¹ | translated from SimpleAnalysis (EwkCompressed2016) |
| CMS-SUS-18-004 | 137 fb⁻¹ | revised ADL4LHC draft, corrected (J/ψ cut, sign of the muon-corrected MET, half-open bins, ee/μμ split) |
| CMS-EXO-23-017 | 139 fb⁻¹ | written from the PAS |

These files differ from the ADL files of the `main` branch.

## Results

| Result | Number |
|---|---|
| SR-E events that the 2016-25 search could not select (SR-E-med and SR-E-low, MET 120–200 GeV, DISJOINT from all 23 regions) | 231 / 383 = 60% |
| CMS-SUS-18-004 EWK events in bins that can hold those 231 events | 501 / 748 = 67% |
| CMS-SUS-18-004 EWK events in bins proven DISJOINT from them | 41 / 748 = 5% |
| Region pairs of the two CMS searches that share no event | 114 / 144 |

The verdicts are per region. Published observed events only weight the regions: arXiv:1911.12606 Tables 10–12, HEPData ins1966342 Figs. 5–6.

## Files

- `ADL/`: the four ADL files.
- `Static/verdicts.csv`: one verdict per region pair.
- `Static/run_overlap.py`: reproduces `verdicts.csv` (`python3 Static/run_overlap.py /path/to/adl-overlap-analyzer`).
