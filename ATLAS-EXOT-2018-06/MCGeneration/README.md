# ATLAS-EXOT-2018-06 — MC generation

Signal model `TT_directCC`: stop pair production, t̃₁ → cχ̃⁰₁ (BR = 1), all other sparticles at 4.5 × 10⁹ GeV.
31 mass points were generated, from (m(t̃₁), m(χ̃⁰₁)) = (300, 220) to (700, 693) GeV. Three are given here as examples.

| Files | Model (masses in GeV) | Setup | Events requested |
|---|---|---|---|
| `TT_directCC_300_220` | t̃₁t̃₁*, t̃₁ → cχ̃⁰₁, 300 / 220 | MLM 0+1+2 partons, `xqcut = 75` | 150 000 |
| `TT_directCC_500_420` | t̃₁t̃₁*, t̃₁ → cχ̃⁰₁, 500 / 420 | MLM 0+1+2 partons, `xqcut = 125` | 150 000 |
| `TT_directCC_700_620` | t̃₁t̃₁*, t̃₁ → cχ̃⁰₁, 700 / 620 | MLM 0+1+2 partons, `xqcut = 175` | 150 000 |

`<model>.txt`: MadGraph process card. `<model>.slha`: parameter card with masses and decay tables.
`run_card_TT_directCC_300_220.dat`: MadGraph run card of the first point. `pythia8_card.dat`: Pythia card, the same for all points.

Chain: MadGraph5_aMC@NLO 3.4.2 (LO, `MSSM_SLHA2`, NNPDF2.3 LO) → Pythia 8 → Delphes.
MLM: `ickkw = 1`, `ptj = 20` GeV and `xqcut = m(t̃₁)/4` in MadGraph; `JetMatching:qCut = -1` (set from `xqcut`), `nJetMax = -1` in Pythia.
The run cards of the 31 points differ only in `xqcut`; the process and Pythia cards are identical.
Delphes card: `delphes_card_ATLAS_R04.tcl`, the ATLAS card with anti-kt R = 0.4 jets (default 0.6) and an added R = 0.8 jet collection.

Mass points (m(t̃₁)_m(χ̃⁰₁), GeV):
300_220, 300_250, 350_270, 350_300, 400_320, 400_350, 400_380, 400_393, 450_370, 450_400, 450_430, 450_443, 500_420, 500_450, 500_480, 500_493, 550_470, 550_500, 550_530, 550_543, 600_520, 600_550, 600_580, 650_570, 650_600, 650_630, 650_643, 700_620, 700_650, 700_680, 700_693.
