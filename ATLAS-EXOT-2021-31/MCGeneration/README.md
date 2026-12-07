# ATLAS-EXOT-2021-31: MC generation and Delphes simulation

## Signal samples
| Sample | Model | Mass | Process | Events |
|---|---|---|---|---|
| `VLLmu_D600` | doublet (`VLLD_NLO`) | 600 GeV | p p → L⁺L⁻, L N, N N̄ (NLO QCD) | 100 000 |
| `VLLmu_S200` | singlet (`VLLS_NLO`) | 200 GeV | p p → L⁺L⁻ (NLO QCD) | 100 000 |

Muon mixing only: `epstaupmur = 0.1`, electron and tau mixing 0.

| File | Content |
|---|---|
| `VLLmu_<sample>_proc_card_mg5.dat` | MadGraph process card |
| `VLLmu_<sample>_run_card.dat` | run card: NLO, NNPDF3.0 NLO (LHAPDF 303000), dynamic scale, `iseed = 123456` |
| `VLLmu_<sample>_param_card.dat` | masses, widths and mixings |
| `VLLmu_<sample>_madspin_card.dat` | MadSpin decays: doublet L → Zμ, Hμ and N → Wμ; singlet L → Zμ, Hμ, Wν_μ |
| `Pythia8_A14.cmd` | Pythia 8 shower settings (A14 tune) |
| `delphes350_vll.patch` | Delphes source changes against 3.5.0 (`modules/` only) |
| `delphes_card_ATLAS_VLL.tcl` | ATLAS card with pseudo-continuous b-tagging, the paper's lepton isolation and Tight electron identification |

The process, run, param and MadSpin cards are copied from the banners of the runs that produced the validation samples.

Chain:
1. **MadGraph5_aMC@NLO 2.9.27** at NLO in QCD, with the UFO models `VLLD_NLO` / `VLLS_NLO` from the HEPData record of the paper (https://www.hepdata.net/record/ins2847252).
2. **MadSpin** decays of the heavy leptons and of the W, Z and H bosons.
3. **Pythia 8.316** with the ATLAS A14 tune: `Tune:pp = 21`, MPI on, `ParticleDecays:limitTau0 = on`. This reproduces the "changed settings" table of the ATLAS generation; EvtGen is not used. `Pythia8_A14.cmd` is the input to MadGraph's Pythia 8 driver, and `NEVT_PLACEHOLDER` is filled in by that driver. With a standalone Pythia, drop that line and set `Main:numberOfEvents`.
4. **Delphes 3.5.0** with the patch and card in this folder.

Normalisation: the ADL needs the NLO cross-section of the generated sample, with no generator filter.
- D600: 0.01508 pb, which equals the HEPData theory value.
- S200: 0.1033 pb. The HEPData singlet value of 0.0808 pb includes the ATLAS lepton filter (≥ 1 lepton with pT > 15 GeV, efficiency 0.78), which these samples do not have.

## Delphes
The ADL `ATLAS-EXOT-2021-31_Delphes.adl` needs Delphes 3.5.0 with the source changes in `delphes350_vll.patch` and the card `delphes_card_ATLAS_VLL.tcl`. A standard Delphes build cannot run the card; see the last section.

### Build
```bash
wget https://github.com/delphes/delphes/archive/refs/tags/3.5.0.tar.gz
tar xzf 3.5.0.tar.gz && cd delphes-3.5.0
patch -p1 < /path/to/delphes350_vll.patch
./configure            # regenerates the Makefile so it includes the new module
make -j4
```

### Run
```bash
./DelphesHepMC2 /path/to/delphes_card_ATLAS_VLL.tcl output.root input.hepmc
```
The validation samples were showered with Pythia 8 and the ATLAS A14 tune (`Tune:pp = 21`, MPI on), which is what the card's isolation and flavour labelling were tuned for. The card uses a fixed random seed (`set RandomSeed 20261005`), so the same input always gives the same output.

### Source changes (`delphes350_vll.patch`)
| File | Change |
|---|---|
| `modules/PseudoContinuousBTagging.cc/.h` (new) | **ATLAS pseudo-continuous b-tagging.** The module draws one random number per jet and compares it with the 85/77/70/60% efficiencies, so the working points are nested, as in ATLAS. It writes the bin to `Jet.BTag`: 1 = fails 85%, 2 = 85–77%, 3 = 77–70%, 4 = 70–60%, 5 = passes 60%. Efficiencies are set per flavour and working point with `add EfficiencyFormula {flavour} {WP} {formula}`. |
| `modules/ModulesLinkDef.h` | Registers the new module. |
| `modules/Isolation.cc/.h` | **Variable isolation cone**, new option `VarConePtScale`. If it is > 0, the cone is `min(DeltaRMax, VarConePtScale / pT)` (ATLAS ptvarcone), and the pile-up correction uses that cone. The default 0 keeps the fixed cone, so other cards are unchanged. |
| `modules/JetFlavorAssociation.cc` | **ATLAS-like jet flavour labels.** Only shower partons (Pythia 8 status 51–69) label jets. The original code used every copy of each parton in the event record, which over-assigns b-labels by about 12%. This change affects every card. Partons from multiple interactions (status 31–39) are not used. |

### Card (`delphes_card_ATLAS_VLL.tcl`)
The card is the ATLAS card of Delphes 3.5.0 with these changes:

- **b-tagging:** `PseudoContinuousBTagging` with the public ATLAS DL1r efficiencies for b, c and light jets at 85/77/70/60% (ATLAS, arXiv:2211.16345). It replaces the default `BTagging` module, and the PCBT bin is stored in `Jet.BTag`.
- **Lepton isolation:** the paper's selection, using track and calorimeter isolation together.

  | Isolation | Electrons | Muons |
  |---|---|---|
  | Track | sum pT(tracks, pT > 1 GeV) in ΔR < min(0.2, 10 GeV/pT), divided by pT, < 0.15 | the same with min(0.3, 10 GeV/pT), < 0.15 |
  | Calorimeter | sum ET(towers, 0.05 < ΔR < 0.2), divided by pT, < 0.20 | the same, < 0.30 |

- **Electron identification:** the default electron efficiency multiplied by the public Tight/Loose likelihood ratio as a function of ET (ATLAS, JINST 14 (2019) P12006, Fig. 17a).
- **Jets:** anti-kt R = 0.4, pT > 20 GeV (the default).
- **Random seed:** fixed.

### Why the standard Delphes is not enough
- The ADL selects b-jets with `JetBTag(jets) >= 2` and computes the network input `sumPsbtag` from the PCBT bin. With the default `BTagging` module, `Jet.BTag` is only 0/1, so no jets pass the b-tag selections and the networks get wrong inputs.
- An unpatched Delphes stops at the `PseudoContinuousBTagging` module, which it does not know. It would silently ignore `VarConePtScale` and use the fixed cone, because Delphes reads card parameters only when a module asks for them.
- With the fixed ΔR = 0.5 isolation of the ATLAS card, the signal-region yields came out 6–37% below ATLAS Table 8 (VLLμ doublet 600 GeV and singlet 200 GeV). Signal leptons in the busy VLL final states fail the large cone. With the variable cone, most regions agree within about 10%.
