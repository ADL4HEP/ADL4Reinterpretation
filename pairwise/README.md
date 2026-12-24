# Pairwise comparison of the four analyses

There is one folder `<A>_vs_<B>` for each of the six pairs of analyses. Rows are regions of A and columns are regions of B.

| Folder | Content |
|---|---|
| `correlations/<sample>.csv` | Every region pair (a in A, b in B), for each of the 9 samples and the mixtures `mixture_0L`, `mixture_SS` and `mixture_all`. The columns are those of the top-level README. |
| `static/verdicts.csv` | Verdicts of CutLang-Overlap-Analyzer. `verdict_real` uses the ADL files of the `main` branch. The other columns use the control files in `static/adl_variants/` (see below). |
| `static/analyzer_output_*.txt` | Full analyzer outputs. |
| `pair_summary.csv` | One row per region pair, combining the static and the event-based results (see below). |
| `figures/` | ρ for the background mixture and the signal side by side, for the zero-lepton pairs only. Nestings derived by the static method are boxed. |

## Summary
| Pair | Region pairs | ℓ | Real verdicts | Control verdicts | Largest κ (mixture) → count correlation ℓκ |
|---|---|---|---|---|---|
| `2015-06_vs_2016-07` | 168 | 0.30 | all POTENTIAL_OVERLAP | control: 11 nestings; control_explicit_order: 15 | 0.69 → 0.20 |
| `2015-06_vs_2018-22` | 70 | 0.15 | all POTENTIAL_OVERLAP | control_implied_cuts: 0 | 0.69 → 0.10 |
| `2015-06_vs_2018-09` | 35 | 0.15 | all POTENTIAL_OVERLAP | – | no shared event |
| `2016-07_vs_2018-22` | 240 | 0.51 | all POTENTIAL_OVERLAP | control_implied_cuts: 5 | 0.93 → 0.47 |
| `2016-07_vs_2018-09` | 120 | 0.51 | all POTENTIAL_OVERLAP | – | no shared event |
| `2018-22_vs_2018-09` | 50 | 1.00 | **all DISJOINT** | – | no shared event |

No nesting found by any verdict column is broken, in any of the nine samples. No pair involving 2018-09 has a shared event in any sample.

## Why the real verdicts between the zero-lepton analyses are POTENTIAL_OVERLAP
The analyses define leptons differently: lepton thresholds, overlap removal, and isolation. Their lepton vetoes and jet collections therefore differ. Cuts on differently defined collections cannot be compared, so the analyzer proves no relation and reports POTENTIAL_OVERLAP. The control files remove this difference:
- **`control`** (2015-06 × 2016-07): the 2016-07 regions are rewritten with the 2015-06 object definitions. Only the event selections then differ.
- **`control_explicit_order`**: as `control`, but with the jet-pT ordering written out explicitly. This gives 4 more nestings.
- **`control_implied_cuts`** (× 2018-22): the 2018-22 regions use the objects of the older analysis. Arithmetic relations between the redefined variables are written out as explicit cuts, for example MET > 357 GeV in SR2j1600, which follows from MET/√HT > 16 GeV^½ and two jets above 250 GeV. This gives 5 nestings with 2016-07 and none with 2015-06.

With the definitions aligned, every cut pair can be compared, and the remaining pairs are proven OVERLAP.

The variants serve only the static comparison. The event-based columns always use the real definitions.

## `pair_summary.csv`
- **`verdict_*`:** the static verdicts.
- **`ell`:** ℓ = √(L_small / L_large). The analyses use nested data sets of 3.2, 36.1 and 139 fb⁻¹. Only the shared data contribute to the covariance of the counts, so

      corr(N_a, N_b) = ℓ · κ_ab.

- **Event columns:** `n_a`, `n_b`, `n_ab`, `kappa`, `kappa_err` for three samples:
  - **`Znunu`.**
  - **`mixture`:** `mixture_0L` for the zero-lepton pairs, `mixture_all` for the pairs with 2018-09.
  - **`signal`:** `GG_onestepCC_2200_1200_200` for the pairs with 2018-22, `GG_onestepCC_1600_1000_100` for 2015-06 × 2016-07, and `Gtt_1600_600` for the pairs with 2018-09.
- **`relation_mixture`, `relation_signal`:** what the events show:
  - `nested in sample`: n_ab = min(n_a, n_b);
  - `partial overlap`;
  - `no shared event`;
  - `empty`: a region has no event.
- **`count_corr_mixture`:** ℓ · κ of the mixture, the correlation of the observed counts.

## 2018-22 × 2018-09: combinability
The analyzer gives DISJOINT for all 50 pairs, and no sample has a shared event. `combinability/` lists the disjoint pairs and the sets of regions that can be combined:
- **`disjoint_pairs.csv`:** the pairs that are disjoint and the reason for each.
  - **All 50 cross pairs.** 2018-09 requires at least two signal leptons, counted in a Union of electrons and muons. The analyzer proves that every 2018-09 signal electron is a 2018-22 baseline electron and every 2018-09 muon a 2018-22 baseline muon. 2018-22 vetoes both collections, so at most 0 + 0 such leptons are allowed (the multiplicity-bound rule of the corrected analyzer).
  - **3 pairs inside 2018-09.** Rpc2L0b against the regions with ≥ 1 b-jet.

For 2015-06 and 2016-07 against 2018-09 the verdict is POTENTIAL_OVERLAP, as it should. The electron–jet overlap removal of these analyses drops electrons with pT > 32 GeV in the band 0.1 + 9.6/pT < ΔR < 0.4, and 2018-09 keeps them. A 2018-09 signal electron is therefore not always a baseline electron of the older analyses, and an event with such an electron can pass both regions. In our samples 3 of 225 777 signal leptons are in the band.
- **`maximal_sets.csv`:** all sets of regions that are pairwise disjoint and cannot be extended. A product of Poisson likelihoods is valid for these sets without correlations. There are:
  - 30 sets of size 3, each with one 2018-22 region, Rpc2L0b and one b-tagged 2018-09 region;
  - 10 sets of size 2, each with one 2018-22 region and Rpv2L.

  Which set to use depends on the expected sensitivity to the model tested.

For the pairs of 2015-06 and 2016-07 with 2018-09 the hand proof does not hold. A band in the electron–jet distance leaves the older analyses formally overlapping with 2018-09, even though no sample has a shared event.
