# 2026-11-29: = delphes_card_ATLAS_pcbt_public_paperiso.tcl with Tight-LH electron identification (ElectronEfficiency)
# Fixed seed; = delphes_card_ATLAS_pcbt_public.tcl (public DL1r PCBT efficiencies) + the paper isolation below
# Fixed seed (2026-10-05) so that runs are reproducible and comparable
# 2026-11-29: copy of delphes_card_ATLAS_pcbt_seeded.tcl with the lepton isolation of ATLAS EXOT-2021-31:
#   track isolation  I_R = sum pT(tracks pT>1, dR < min(r_min, 10 GeV/pT)) / pT < 0.15, r_min = 0.2 (e) / 0.3 (mu)
#   calo isolation   sum ET(towers, 0.05 < dR < 0.2) / pT < 0.20 (e) / 0.30 (mu)
#   needs the VarConePtScale option of modules/Isolation.cc (added 2026-11-29).
set RandomSeed 20261005

#######################################
# Order of execution of various modules
#######################################

set ExecutionPath {
 ParticlePropagator

  ChargedHadronTrackingEfficiency
  ElectronTrackingEfficiency
  MuonTrackingEfficiency

  ChargedHadronMomentumSmearing
  ElectronMomentumSmearing
  MuonMomentumSmearing

  TrackMerger

  ECal
  HCal

  Calorimeter
  EFlowMerger
  EFlowFilter
  
  PhotonEfficiency
  PhotonIsolation

  ElectronFilter
  ElectronEfficiency
  IsoCaloTowers
  ElectronTrackIsolation
  ElectronCaloIsolation

  ChargedHadronFilter

  MuonEfficiency
  MuonTrackIsolation
  MuonCaloIsolation

  MissingET

  NeutrinoFilter
  GenJetFinder
  GenMissingET

  FastJetFinder

  JetEnergyScale

  JetFlavorAssociation

  PCBTagging
  TauTagging

  UniqueObjectFinder

  ScalarHT

  TreeWriter
}

#################################
# Propagate particles in cylinder
#################################

module ParticlePropagator ParticlePropagator {
  set InputArray Delphes/stableParticles

  set OutputArray stableParticles
  set ChargedHadronOutputArray chargedHadrons
  set ElectronOutputArray electrons
  set MuonOutputArray muons

  # radius of the magnetic field coverage, in m
  set Radius 1.15
  # half-length of the magnetic field coverage, in m
  set HalfLength 3.51

  # magnetic field
  set Bz 2.0
}

####################################
# Charged hadron tracking efficiency
####################################

module Efficiency ChargedHadronTrackingEfficiency {
  set InputArray ParticlePropagator/chargedHadrons
  set OutputArray chargedHadrons

  # add EfficiencyFormula {efficiency formula as a function of eta and pt}

  # tracking efficiency formula for charged hadrons
  set EfficiencyFormula {                                                    (pt <= 0.1)   * (0.00) +
                                           (abs(eta) <= 1.5) * (pt > 0.1   && pt <= 1.0)   * (0.70) +
                                           (abs(eta) <= 1.5) * (pt > 1.0)                  * (0.95) +
                         (abs(eta) > 1.5 && abs(eta) <= 2.5) * (pt > 0.1   && pt <= 1.0)   * (0.60) +
                         (abs(eta) > 1.5 && abs(eta) <= 2.5) * (pt > 1.0)                  * (0.85) +
                         (abs(eta) > 2.5)                                                  * (0.00)}
}

##############################
# Electron tracking efficiency
##############################

module Efficiency ElectronTrackingEfficiency {
  set InputArray ParticlePropagator/electrons
  set OutputArray electrons

  # set EfficiencyFormula {efficiency formula as a function of eta and pt}

  # tracking efficiency formula for electrons
  set EfficiencyFormula {                                                    (pt <= 0.1)   * (0.00) +
                                           (abs(eta) <= 1.5) * (pt > 0.1   && pt <= 1.0)   * (0.73) +
                                           (abs(eta) <= 1.5) * (pt > 1.0   && pt <= 1.0e2) * (0.95) +
                                           (abs(eta) <= 1.5) * (pt > 1.0e2)                * (0.99) +
                         (abs(eta) > 1.5 && abs(eta) <= 2.5) * (pt > 0.1   && pt <= 1.0)   * (0.50) +
                         (abs(eta) > 1.5 && abs(eta) <= 2.5) * (pt > 1.0   && pt <= 1.0e2) * (0.83) +
                         (abs(eta) > 1.5 && abs(eta) <= 2.5) * (pt > 1.0e2)                * (0.90) +
                         (abs(eta) > 2.5)                                                  * (0.00)}
}

##########################
# Muon tracking efficiency
##########################

module Efficiency MuonTrackingEfficiency {
  set InputArray ParticlePropagator/muons
  set OutputArray muons

  # set EfficiencyFormula {efficiency formula as a function of eta and pt}

  # tracking efficiency formula for muons
  set EfficiencyFormula {                                                    (pt <= 0.1)   * (0.00) +
                                           (abs(eta) <= 1.5) * (pt > 0.1   && pt <= 1.0)   * (0.75) +
                                           (abs(eta) <= 1.5) * (pt > 1.0)                  * (0.99) +
                         (abs(eta) > 1.5 && abs(eta) <= 2.5) * (pt > 0.1   && pt <= 1.0)   * (0.70) +
                         (abs(eta) > 1.5 && abs(eta) <= 2.5) * (pt > 1.0)                  * (0.98) +
                         (abs(eta) > 2.5)                                                  * (0.00)}
}

########################################
# Momentum resolution for charged tracks
########################################

module MomentumSmearing ChargedHadronMomentumSmearing {
  set InputArray ChargedHadronTrackingEfficiency/chargedHadrons
  set OutputArray chargedHadrons

  # set ResolutionFormula {resolution formula as a function of eta and pt}

  # resolution formula for charged hadrons
  set ResolutionFormula {                  (abs(eta) <= 0.5) * (pt > 0.1) * sqrt(0.06^2 + pt^2*1.3e-3^2) +
                         (abs(eta) > 0.5 && abs(eta) <= 1.5) * (pt > 0.1) * sqrt(0.10^2 + pt^2*1.7e-3^2) +
                         (abs(eta) > 1.5 && abs(eta) <= 2.5) * (pt > 0.1) * sqrt(0.25^2 + pt^2*3.1e-3^2)}
}

###################################
# Momentum resolution for electrons
###################################

module MomentumSmearing ElectronMomentumSmearing {
  set InputArray ElectronTrackingEfficiency/electrons
  set OutputArray electrons

  # set ResolutionFormula {resolution formula as a function of eta and energy}

  # resolution formula for electrons
  set ResolutionFormula {                  (abs(eta) <= 0.5) * (pt > 0.1) * sqrt(0.03^2 + pt^2*1.3e-3^2) +
                         (abs(eta) > 0.5 && abs(eta) <= 1.5) * (pt > 0.1) * sqrt(0.05^2 + pt^2*1.7e-3^2) +
                         (abs(eta) > 1.5 && abs(eta) <= 2.5) * (pt > 0.1) * sqrt(0.15^2 + pt^2*3.1e-3^2)}
}

###############################
# Momentum resolution for muons
###############################

module MomentumSmearing MuonMomentumSmearing {
  set InputArray MuonTrackingEfficiency/muons
  set OutputArray muons

  # set ResolutionFormula {resolution formula as a function of eta and pt}
  # resolution formula for muons
  set ResolutionFormula {                  (abs(eta) <= 0.5) * (pt > 0.1) * sqrt(0.01^2 + pt^2*1.0e-4^2) +
                         (abs(eta) > 0.5 && abs(eta) <= 1.5) * (pt > 0.1) * sqrt(0.015^2 + pt^2*1.5e-4^2) +
                         (abs(eta) > 1.5 && abs(eta) <= 2.5) * (pt > 0.1) * sqrt(0.025^2 + pt^2*3.5e-4^2)}
}

##############
# Track merger
##############

module Merger TrackMerger {
# add InputArray InputArray
  add InputArray ChargedHadronMomentumSmearing/chargedHadrons
  add InputArray ElectronMomentumSmearing/electrons
  add InputArray MuonMomentumSmearing/muons
  set OutputArray tracks
}


#############
#   ECAL
#############

module SimpleCalorimeter ECal {
  set ParticleInputArray ParticlePropagator/stableParticles
  set TrackInputArray TrackMerger/tracks

  set TowerOutputArray ecalTowers
  set EFlowTrackOutputArray eflowTracks
  set EFlowTowerOutputArray eflowPhotons

  set IsEcal true

  set EnergyMin 0.5
  set EnergySignificanceMin 2.0

  set SmearTowerCenter true

  set pi [expr {acos(-1)}]

  # lists of the edges of each tower in eta and phi
  # each list starts with the lower edge of the first tower
  # the list ends with the higher edged of the last tower

  # assume 0.02 x 0.02 resolution in eta,phi in the barrel |eta| < 1.5

  set PhiBins {}
  for {set i -180} {$i <= 180} {incr i} {
    add PhiBins [expr {$i * $pi/180.0}]
  }

  # 0.02 unit in eta up to eta = 1.5 (barrel)
  for {set i -85} {$i <= 86} {incr i} {
    set eta [expr {$i * 0.0174}]
    add EtaPhiBins $eta $PhiBins
  }

  # assume 0.02 x 0.02 resolution in eta,phi in the endcaps 1.5 < |eta| < 3.0
  set PhiBins {}
  for {set i -180} {$i <= 180} {incr i} {
    add PhiBins [expr {$i * $pi/180.0}]
  }

  # 0.02 unit in eta up to eta = 3
  for {set i 1} {$i <= 84} {incr i} {
    set eta [expr { -2.958 + $i * 0.0174}]
    add EtaPhiBins $eta $PhiBins
  }

  for {set i 1} {$i <= 84} {incr i} {
    set eta [expr { 1.4964 + $i * 0.0174}]
    add EtaPhiBins $eta $PhiBins
  }

  # take present CMS granularity for HF

  # 0.175 x (0.175 - 0.35) resolution in eta,phi in the HF 3.0 < |eta| < 5.0
  set PhiBins {}
  for {set i -18} {$i <= 18} {incr i} {
    add PhiBins [expr {$i * $pi/18.0}]
  }

  foreach eta {-5 -4.7 -4.525 -4.35 -4.175 -4 -3.825 -3.65 -3.475 -3.3 -3.125 -2.958 3.125 3.3 3.475 3.65 3.825 4 4.175 4.35 4.525 4.7 5} {
    add EtaPhiBins $eta $PhiBins
  }


  add EnergyFraction {0} {0.0}
  # energy fractions for e, gamma and pi0
  add EnergyFraction {11} {1.0}
  add EnergyFraction {22} {1.0}
  add EnergyFraction {111} {1.0}
  # energy fractions for muon, neutrinos and neutralinos
  add EnergyFraction {12} {0.0}
  add EnergyFraction {13} {0.0}
  add EnergyFraction {14} {0.0}
  add EnergyFraction {16} {0.0}
  add EnergyFraction {1000022} {0.0}
  add EnergyFraction {1000023} {0.0}
  add EnergyFraction {1000025} {0.0}
  add EnergyFraction {1000035} {0.0}
  add EnergyFraction {1000045} {0.0}
  # energy fractions for K0short and Lambda
  add EnergyFraction {310} {0.3}
  add EnergyFraction {3122} {0.3}

  # set ResolutionFormula {resolution formula as a function of eta and energy}

  # set ECalResolutionFormula {resolution formula as a function of eta and energy}
  # http://arxiv.org/pdf/physics/0608012v1 jinst8_08_s08003
  # http://villaolmo.mib.infn.it/ICATPP9th_2005/Calorimetry/Schram.p.pdf
  # http://www.physics.utoronto.ca/~krieger/procs/ComoProceedings.pdf
  set ResolutionFormula {                      (abs(eta) <= 3.2) * sqrt(energy^2*0.0017^2 + energy*0.101^2) +
                             (abs(eta) > 3.2 && abs(eta) <= 4.9) * sqrt(energy^2*0.0350^2 + energy*0.285^2)}


}



#############
#   HCAL
#############

module SimpleCalorimeter HCal {
  set ParticleInputArray ParticlePropagator/stableParticles
  set TrackInputArray ECal/eflowTracks

  set TowerOutputArray hcalTowers
  set EFlowTrackOutputArray eflowTracks
  set EFlowTowerOutputArray eflowNeutralHadrons

  set IsEcal false

  set EnergyMin 1.0
  set EnergySignificanceMin 2.0

  set SmearTowerCenter true

 set pi [expr {acos(-1)}]

  # lists of the edges of each tower in eta and phi
  # each list starts with the lower edge of the first tower
  # the list ends with the higher edged of the last tower

  # 10 degrees towers
  set PhiBins {}
  for {set i -18} {$i <= 18} {incr i} {
    add PhiBins [expr {$i * $pi/18.0}]
  }
  foreach eta {-3.2 -2.5 -2.4 -2.3 -2.2 -2.1 -2 -1.9 -1.8 -1.7 -1.6 -1.5 -1.4 -1.3 -1.2 -1.1 -1 -0.9 -0.8 -0.7 -0.6 -0.5 -0.4 -0.3 -0.2 -0.1 0 0.1 0.2 0.3 0.4 0.5 0.6 0.7 0.8 0.9 1 1.1 1.2 1.3 1.4 1.5 1.6 1.7 1.8 1.9 2 2.1 2.2 2.3 2.4 2.5 2.6 3.3} {
    add EtaPhiBins $eta $PhiBins
  }

  # 20 degrees towers
  set PhiBins {}
  for {set i -9} {$i <= 9} {incr i} {
    add PhiBins [expr {$i * $pi/9.0}]
  }
  foreach eta {-4.9 -4.7 -4.5 -4.3 -4.1 -3.9 -3.7 -3.5 -3.3 -3 -2.8 -2.6 2.8 3 3.2 3.5 3.7 3.9 4.1 4.3 4.5 4.7 4.9} {
    add EtaPhiBins $eta $PhiBins
  }

  # default energy fractions {abs(PDG code)} {Fecal Fhcal}
  add EnergyFraction {0} {1.0}
  # energy fractions for e, gamma and pi0
  add EnergyFraction {11} {0.0}
  add EnergyFraction {22} {0.0}
  add EnergyFraction {111} {0.0}
  # energy fractions for muon, neutrinos and neutralinos
  add EnergyFraction {12} {0.0}
  add EnergyFraction {13} {0.0}
  add EnergyFraction {14} {0.0}
  add EnergyFraction {16} {0.0}
  add EnergyFraction {1000022} {0.0}
  add EnergyFraction {1000023} {0.0}
  add EnergyFraction {1000025} {0.0}
  add EnergyFraction {1000035} {0.0}
  add EnergyFraction {1000045} {0.0}
  # energy fractions for K0short and Lambda
  add EnergyFraction {310} {0.7}
  add EnergyFraction {3122} {0.7}

  # http://arxiv.org/pdf/hep-ex/0004009v1
  # http://villaolmo.mib.infn.it/ICATPP9th_2005/Calorimetry/Schram.p.pdf
  # set HCalResolutionFormula {resolution formula as a function of eta and energy}
  set ResolutionFormula {                      (abs(eta) <= 1.7) * sqrt(energy^2*0.0302^2 + energy*0.5205^2 + 1.59^2) +
                             (abs(eta) > 1.7 && abs(eta) <= 3.2) * sqrt(energy^2*0.0500^2 + energy*0.706^2) +
                             (abs(eta) > 3.2 && abs(eta) <= 4.9) * sqrt(energy^2*0.09420^2 + energy*1.00^2)}
}


#################
# Electron filter
#################

module PdgCodeFilter ElectronFilter {
  set InputArray HCal/eflowTracks
  set OutputArray electrons
  set Invert true
  add PdgCode {11}
  add PdgCode {-11}
}

######################
# ChargedHadronFilter
######################

module PdgCodeFilter ChargedHadronFilter {
  set InputArray HCal/eflowTracks
  set OutputArray chargedHadrons
  
  add PdgCode {11}
  add PdgCode {-11}
  add PdgCode {13}
  add PdgCode {-13}
}



###################################################
# Tower Merger (in case not using e-flow algorithm)
###################################################

module Merger Calorimeter {
# add InputArray InputArray
  add InputArray ECal/ecalTowers
  add InputArray HCal/hcalTowers
  add InputArray MuonMomentumSmearing/muons
  set OutputArray towers
}

####################
# Energy flow merger
####################

module Merger EFlowMerger {
# add InputArray InputArray
  add InputArray HCal/eflowTracks
  add InputArray ECal/eflowPhotons
  add InputArray HCal/eflowNeutralHadrons
  set OutputArray eflow
}

######################
# EFlowFilter
######################

module PdgCodeFilter EFlowFilter {
  set InputArray EFlowMerger/eflow
  set OutputArray eflow
  
  add PdgCode {11}
  add PdgCode {-11}
  add PdgCode {13}
  add PdgCode {-13}
}

###################
# Photon efficiency
###################

module Efficiency PhotonEfficiency {
  set InputArray ECal/eflowPhotons
  set OutputArray photons

  # set EfficiencyFormula {efficiency formula as a function of eta and pt}

  # efficiency formula for photons
  set EfficiencyFormula {                                      (pt <= 10.0) * (0.00) +
                                           (abs(eta) <= 1.5) * (pt > 10.0)  * (0.95) +
                         (abs(eta) > 1.5 && abs(eta) <= 2.5) * (pt > 10.0)  * (0.85) +
                         (abs(eta) > 2.5)                                   * (0.00)}
}

##################
# Photon isolation
##################

module Isolation PhotonIsolation {
  set CandidateInputArray PhotonEfficiency/photons
  set IsolationInputArray EFlowFilter/eflow

  set OutputArray photons

  set DeltaRMax 0.5

  set PTMin 0.5

  set PTRatioMax 0.12
}


#####################
# Electron efficiency
#####################

module Efficiency ElectronEfficiency {
  set InputArray ElectronFilter/electrons
  set OutputArray electrons

  # 2026-11-29: original ATLAS-card electron efficiency (0.95 |eta| <= 1.5, 0.85 1.5-2.5, treated as loose-like)
  # x Tight/Loose likelihood identification ratio vs ET, ATLAS JINST 14 (2019) P12006 (arXiv:1908.00005), Fig. 17a
  #   (Z->ee data, 2015-2017). Above 150 GeV the 80-150 GeV value is used. No eta dependence of the ratio (Fig. 17b: 0.82-0.87).
  #   Values: R21_setup/session_2026-11-28/electron_id_fig17/
  set EfficiencyFormula { (pt > 10.0) *
                          ( (abs(eta) <= 1.5) * (0.95) + (abs(eta) > 1.5 && abs(eta) <= 2.5) * (0.85) ) *
                          ( (pt <= 15.0)              * (0.760) +
                            (pt > 15.0 && pt <= 20.0) * (0.786) +
                            (pt > 20.0 && pt <= 25.0) * (0.792) +
                            (pt > 25.0 && pt <= 30.0) * (0.810) +
                            (pt > 30.0 && pt <= 35.0) * (0.828) +
                            (pt > 35.0 && pt <= 40.0) * (0.834) +
                            (pt > 40.0 && pt <= 45.0) * (0.841) +
                            (pt > 45.0 && pt <= 50.0) * (0.850) +
                            (pt > 50.0 && pt <= 60.0) * (0.869) +
                            (pt > 60.0 && pt <= 80.0) * (0.905) +
                            (pt > 80.0)               * (0.932) ) }
}


####################
# Electron isolation
####################

#################################################
# Calorimeter towers for lepton calo isolation (2026-11-29): ECal + HCal, no muons
#################################################
module Merger IsoCaloTowers {
  add InputArray ECal/ecalTowers
  add InputArray HCal/hcalTowers
  set OutputArray towers
}

module Isolation ElectronTrackIsolation {
  set CandidateInputArray ElectronEfficiency/electrons
  set IsolationInputArray TrackMerger/tracks
  set OutputArray electrons
  set DeltaRMax 0.2
  set VarConePtScale 10.0
  set UseMiniCone true
  set DeltaRMin 0.01
  set PTMin 1.0
  set PTRatioMax 0.15
  set UseRhoCorrection false
}

module Isolation ElectronCaloIsolation {
  set CandidateInputArray ElectronTrackIsolation/electrons
  set IsolationInputArray IsoCaloTowers/towers
  set OutputArray electrons
  set DeltaRMax 0.2
  set VarConePtScale 0.0
  set UseMiniCone true
  set DeltaRMin 0.05
  set PTMin 0.5
  set PTRatioMax 0.2
  set UseRhoCorrection false
}

#################
# Muon efficiency
#################

module Efficiency MuonEfficiency {
  set InputArray MuonMomentumSmearing/muons
  set OutputArray muons

  # set EfficiencyFormula {efficiency as a function of eta and pt}

  # efficiency formula for muons
  set EfficiencyFormula {                                      (pt <= 10.0) * (0.00) +
                                           (abs(eta) <= 1.5) * (pt > 10.0)  * (0.95) +
                         (abs(eta) > 1.5 && abs(eta) <= 2.7) * (pt > 10.0)  * (0.85) +
                         (abs(eta) > 2.7)                                   * (0.00)}
}

################
# Muon isolation
################

module Isolation MuonTrackIsolation {
  set CandidateInputArray MuonEfficiency/muons
  set IsolationInputArray TrackMerger/tracks
  set OutputArray muons
  set DeltaRMax 0.3
  set VarConePtScale 10.0
  set UseMiniCone true
  set DeltaRMin 0.01
  set PTMin 1.0
  set PTRatioMax 0.15
  set UseRhoCorrection false
}

module Isolation MuonCaloIsolation {
  set CandidateInputArray MuonTrackIsolation/muons
  set IsolationInputArray IsoCaloTowers/towers
  set OutputArray muons
  set DeltaRMax 0.2
  set VarConePtScale 0.0
  set UseMiniCone true
  set DeltaRMin 0.05
  set PTMin 0.5
  set PTRatioMax 0.3
  set UseRhoCorrection false
}

###################
# Missing ET merger
###################

module Merger MissingET {
# add InputArray InputArray
  add InputArray Calorimeter/towers
  set MomentumOutputArray momentum
}

##################
# Scalar HT merger
##################

module Merger ScalarHT {
# add InputArray InputArray
  add InputArray UniqueObjectFinder/jets
  add InputArray UniqueObjectFinder/electrons
  add InputArray UniqueObjectFinder/photons
  add InputArray UniqueObjectFinder/muons
  set EnergyOutputArray energy
}


#####################
# Neutrino Filter
#####################

module PdgCodeFilter NeutrinoFilter {

  set InputArray Delphes/stableParticles
  set OutputArray filteredParticles

  set PTMin 0.0

  add PdgCode {12}
  add PdgCode {14}
  add PdgCode {16}
  add PdgCode {-12}
  add PdgCode {-14}
  add PdgCode {-16}

}

#####################
# MC truth jet finder
#####################

module FastJetFinder GenJetFinder {
  set InputArray NeutrinoFilter/filteredParticles

  set OutputArray jets

  # algorithm: 1 CDFJetClu, 2 MidPoint, 3 SIScone, 4 kt, 5 Cambridge/Aachen, 6 antikt
  set JetAlgorithm 6
  set ParameterR 0.4

  set JetPTMin 20.0
}


#########################
# Gen Missing ET merger
########################

module Merger GenMissingET {
# add InputArray InputArray
  add InputArray NeutrinoFilter/filteredParticles
  set MomentumOutputArray momentum
}



############
# Jet finder
############

module FastJetFinder FastJetFinder {
  set InputArray Calorimeter/towers

  set OutputArray jets

  # algorithm: 1 CDFJetClu, 2 MidPoint, 3 SIScone, 4 kt, 5 Cambridge/Aachen, 6 antikt
  set JetAlgorithm 6
  set ParameterR 0.4

  set JetPTMin 20.0
}

##################
# Jet Energy Scale
##################

module EnergyScale JetEnergyScale {
  set InputArray FastJetFinder/jets
  set OutputArray jets

  # scale formula for jets
  set ScaleFormula {  sqrt( (3.0 - 0.2*(abs(eta)))^2 / pt + 1.0 )  }
}

########################
# Jet Flavor Association
########################

module JetFlavorAssociation JetFlavorAssociation {

  set PartonInputArray Delphes/partons
  set ParticleInputArray Delphes/allParticles
  set ParticleLHEFInputArray Delphes/allParticlesLHEF
  set JetInputArray JetEnergyScale/jets

  set DeltaR 0.3          ;# ATLAS HadronConeExclTruthLabelID: dR(q,jet) < 0.3
  set PartonPTMin 5.0     ;# ATLAS: parton pT > 5 GeV
  set PartonEtaMax 2.5

}

###########
# b-tagging
###########

###################################
# Pseudo-continuous DL1r b-tagging -- PUBLIC efficiencies
#   Source: ATLAS, "ATLAS flavour-tagging algorithms for the LHC Run 2 pp collision
#   dataset", Eur.Phys.J.C 83 (2023) 681, arXiv:2211.16345, Figure 15
#   (DL1r, ttbar, anti-kt R=0.4 PFlow jets, f_c=0.018, |eta|<2.5 inclusive).
#   Values extracted from the vector graphics of the figure (session_2026-10-05/
#   extract_fig15.py, fig15_values.json).
#   b: efficiency (panel a); c, light: 1/rejection (panels c, b).
#   pT bins of the figure: 20,30,40,60,85,110,140,175,210,250 GeV.
#   Below 30 GeV the 20-30 value is used; ABOVE 250 GeV THE 210-250 VALUE IS
#   EXTRAPOLATED FLAT (the paper gives nothing there). No eta dependence.
#   Taus are not labelled separately in Delphes and get the light rate.
#   one random number per jet -> working points are correctly nested
###################################

module PseudoContinuousBTagging PCBTagging {
  set JetInputArray JetEnergyScale/jets

  # writes the pseudo-continuous bin (1..5) into Jet.BTag
  #   bin = 1 + #{WP passed among 85, 77, 70, 60}

  # --- b-jets, 85% WP ---
  add EfficiencyFormula {5} {85} {
    (pt > 0 && pt <= 30) * (abs(eta) <= 2.5) * (0.7764) +
    (pt > 30 && pt <= 40) * (abs(eta) <= 2.5) * (0.8219) +
    (pt > 40 && pt <= 60) * (abs(eta) <= 2.5) * (0.8509) +
    (pt > 60 && pt <= 85) * (abs(eta) <= 2.5) * (0.864) +
    (pt > 85 && pt <= 110) * (abs(eta) <= 2.5) * (0.8723) +
    (pt > 110 && pt <= 140) * (abs(eta) <= 2.5) * (0.8759) +
    (pt > 140 && pt <= 175) * (abs(eta) <= 2.5) * (0.8774) +
    (pt > 175 && pt <= 210) * (abs(eta) <= 2.5) * (0.8738) +
    (pt > 210 && pt <= 1e+09) * (abs(eta) <= 2.5) * (0.8702)
  }

  # --- b-jets, 77% WP ---
  add EfficiencyFormula {5} {77} {
    (pt > 0 && pt <= 30) * (abs(eta) <= 2.5) * (0.6668) +
    (pt > 30 && pt <= 40) * (abs(eta) <= 2.5) * (0.7317) +
    (pt > 40 && pt <= 60) * (abs(eta) <= 2.5) * (0.7711) +
    (pt > 60 && pt <= 85) * (abs(eta) <= 2.5) * (0.7905) +
    (pt > 85 && pt <= 110) * (abs(eta) <= 2.5) * (0.8011) +
    (pt > 110 && pt <= 140) * (abs(eta) <= 2.5) * (0.8056) +
    (pt > 140 && pt <= 175) * (abs(eta) <= 2.5) * (0.8062) +
    (pt > 175 && pt <= 210) * (abs(eta) <= 2.5) * (0.7984) +
    (pt > 210 && pt <= 1e+09) * (abs(eta) <= 2.5) * (0.7954)
  }

  # --- b-jets, 70% WP ---
  add EfficiencyFormula {5} {70} {
    (pt > 0 && pt <= 30) * (abs(eta) <= 2.5) * (0.5738) +
    (pt > 30 && pt <= 40) * (abs(eta) <= 2.5) * (0.6522) +
    (pt > 40 && pt <= 60) * (abs(eta) <= 2.5) * (0.7006) +
    (pt > 60 && pt <= 85) * (abs(eta) <= 2.5) * (0.7258) +
    (pt > 85 && pt <= 110) * (abs(eta) <= 2.5) * (0.7386) +
    (pt > 110 && pt <= 140) * (abs(eta) <= 2.5) * (0.7445) +
    (pt > 140 && pt <= 175) * (abs(eta) <= 2.5) * (0.7446) +
    (pt > 175 && pt <= 210) * (abs(eta) <= 2.5) * (0.733) +
    (pt > 210 && pt <= 1e+09) * (abs(eta) <= 2.5) * (0.7291)
  }

  # --- b-jets, 60% WP ---
  add EfficiencyFormula {5} {60} {
    (pt > 0 && pt <= 30) * (abs(eta) <= 2.5) * (0.4473) +
    (pt > 30 && pt <= 40) * (abs(eta) <= 2.5) * (0.5396) +
    (pt > 40 && pt <= 60) * (abs(eta) <= 2.5) * (0.6006) +
    (pt > 60 && pt <= 85) * (abs(eta) <= 2.5) * (0.6342) +
    (pt > 85 && pt <= 110) * (abs(eta) <= 2.5) * (0.6477) +
    (pt > 110 && pt <= 140) * (abs(eta) <= 2.5) * (0.6527) +
    (pt > 140 && pt <= 175) * (abs(eta) <= 2.5) * (0.6494) +
    (pt > 175 && pt <= 210) * (abs(eta) <= 2.5) * (0.6349) +
    (pt > 210 && pt <= 1e+09) * (abs(eta) <= 2.5) * (0.622)
  }

  # --- c-jets (1/rejection), 85% WP ---
  add EfficiencyFormula {4} {85} {
    (pt > 0 && pt <= 30) * (abs(eta) <= 2.5) * (0.328893) +
    (pt > 30 && pt <= 40) * (abs(eta) <= 2.5) * (0.346248) +
    (pt > 40 && pt <= 60) * (abs(eta) <= 2.5) * (0.353319) +
    (pt > 60 && pt <= 85) * (abs(eta) <= 2.5) * (0.352075) +
    (pt > 85 && pt <= 110) * (abs(eta) <= 2.5) * (0.351605) +
    (pt > 110 && pt <= 140) * (abs(eta) <= 2.5) * (0.345997) +
    (pt > 140 && pt <= 175) * (abs(eta) <= 2.5) * (0.340287) +
    (pt > 175 && pt <= 210) * (abs(eta) <= 2.5) * (0.331752) +
    (pt > 210 && pt <= 1e+09) * (abs(eta) <= 2.5) * (0.327257)
  }

  # --- c-jets (1/rejection), 77% WP ---
  add EfficiencyFormula {4} {77} {
    (pt > 0 && pt <= 30) * (abs(eta) <= 2.5) * (0.18884) +
    (pt > 30 && pt <= 40) * (abs(eta) <= 2.5) * (0.191007) +
    (pt > 40 && pt <= 60) * (abs(eta) <= 2.5) * (0.179953) +
    (pt > 60 && pt <= 85) * (abs(eta) <= 2.5) * (0.168922) +
    (pt > 85 && pt <= 110) * (abs(eta) <= 2.5) * (0.163153) +
    (pt > 110 && pt <= 140) * (abs(eta) <= 2.5) * (0.158788) +
    (pt > 140 && pt <= 175) * (abs(eta) <= 2.5) * (0.158113) +
    (pt > 175 && pt <= 210) * (abs(eta) <= 2.5) * (0.153726) +
    (pt > 210 && pt <= 1e+09) * (abs(eta) <= 2.5) * (0.16398)
  }

  # --- c-jets (1/rejection), 70% WP ---
  add EfficiencyFormula {4} {70} {
    (pt > 0 && pt <= 30) * (abs(eta) <= 2.5) * (0.0942747) +
    (pt > 30 && pt <= 40) * (abs(eta) <= 2.5) * (0.0902283) +
    (pt > 40 && pt <= 60) * (abs(eta) <= 2.5) * (0.0831532) +
    (pt > 60 && pt <= 85) * (abs(eta) <= 2.5) * (0.0793626) +
    (pt > 85 && pt <= 110) * (abs(eta) <= 2.5) * (0.0777508) +
    (pt > 110 && pt <= 140) * (abs(eta) <= 2.5) * (0.0759301) +
    (pt > 140 && pt <= 175) * (abs(eta) <= 2.5) * (0.0759711) +
    (pt > 175 && pt <= 210) * (abs(eta) <= 2.5) * (0.0686997) +
    (pt > 210 && pt <= 1e+09) * (abs(eta) <= 2.5) * (0.0754353)
  }

  # --- c-jets (1/rejection), 60% WP ---
  add EfficiencyFormula {4} {60} {
    (pt > 0 && pt <= 30) * (abs(eta) <= 2.5) * (0.024959) +
    (pt > 30 && pt <= 40) * (abs(eta) <= 2.5) * (0.0245188) +
    (pt > 40 && pt <= 60) * (abs(eta) <= 2.5) * (0.0256947) +
    (pt > 60 && pt <= 85) * (abs(eta) <= 2.5) * (0.0246225) +
    (pt > 85 && pt <= 110) * (abs(eta) <= 2.5) * (0.0247902) +
    (pt > 110 && pt <= 140) * (abs(eta) <= 2.5) * (0.024304) +
    (pt > 140 && pt <= 175) * (abs(eta) <= 2.5) * (0.0261865) +
    (pt > 175 && pt <= 210) * (abs(eta) <= 2.5) * (0.0225826) +
    (pt > 210 && pt <= 1e+09) * (abs(eta) <= 2.5) * (0.0265606)
  }

  # --- light/gluon/other jets (1/rejection), 85% WP ---
  add EfficiencyFormula {0} {85} {
    (pt > 0 && pt <= 30) * (abs(eta) <= 2.5) * (0.0340482) +
    (pt > 30 && pt <= 40) * (abs(eta) <= 2.5) * (0.0252465) +
    (pt > 40 && pt <= 60) * (abs(eta) <= 2.5) * (0.020806) +
    (pt > 60 && pt <= 85) * (abs(eta) <= 2.5) * (0.0181104) +
    (pt > 85 && pt <= 110) * (abs(eta) <= 2.5) * (0.017409) +
    (pt > 110 && pt <= 140) * (abs(eta) <= 2.5) * (0.0177426) +
    (pt > 140 && pt <= 175) * (abs(eta) <= 2.5) * (0.0177138) +
    (pt > 175 && pt <= 210) * (abs(eta) <= 2.5) * (0.0205198) +
    (pt > 210 && pt <= 1e+09) * (abs(eta) <= 2.5) * (0.0218648)
  }

  # --- light/gluon/other jets (1/rejection), 77% WP ---
  add EfficiencyFormula {0} {77} {
    (pt > 0 && pt <= 30) * (abs(eta) <= 2.5) * (0.00700178) +
    (pt > 30 && pt <= 40) * (abs(eta) <= 2.5) * (0.00522918) +
    (pt > 40 && pt <= 60) * (abs(eta) <= 2.5) * (0.00418191) +
    (pt > 60 && pt <= 85) * (abs(eta) <= 2.5) * (0.00383614) +
    (pt > 85 && pt <= 110) * (abs(eta) <= 2.5) * (0.00423607) +
    (pt > 110 && pt <= 140) * (abs(eta) <= 2.5) * (0.00390161) +
    (pt > 140 && pt <= 175) * (abs(eta) <= 2.5) * (0.00402205) +
    (pt > 175 && pt <= 210) * (abs(eta) <= 2.5) * (0.00528633) +
    (pt > 210 && pt <= 1e+09) * (abs(eta) <= 2.5) * (0.00632738)
  }

  # --- light/gluon/other jets (1/rejection), 70% WP ---
  add EfficiencyFormula {0} {70} {
    (pt > 0 && pt <= 30) * (abs(eta) <= 2.5) * (0.00205965) +
    (pt > 30 && pt <= 40) * (abs(eta) <= 2.5) * (0.00157102) +
    (pt > 40 && pt <= 60) * (abs(eta) <= 2.5) * (0.0012845) +
    (pt > 60 && pt <= 85) * (abs(eta) <= 2.5) * (0.00122766) +
    (pt > 85 && pt <= 110) * (abs(eta) <= 2.5) * (0.00144609) +
    (pt > 110 && pt <= 140) * (abs(eta) <= 2.5) * (0.00131913) +
    (pt > 140 && pt <= 175) * (abs(eta) <= 2.5) * (0.00114911) +
    (pt > 175 && pt <= 210) * (abs(eta) <= 2.5) * (0.00207531) +
    (pt > 210 && pt <= 1e+09) * (abs(eta) <= 2.5) * (0.00281906)
  }

  # --- light/gluon/other jets (1/rejection), 60% WP ---
  add EfficiencyFormula {0} {60} {
    (pt > 0 && pt <= 30) * (abs(eta) <= 2.5) * (0.000442507) +
    (pt > 30 && pt <= 40) * (abs(eta) <= 2.5) * (0.000352662) +
    (pt > 40 && pt <= 60) * (abs(eta) <= 2.5) * (0.000306838) +
    (pt > 60 && pt <= 85) * (abs(eta) <= 2.5) * (0.000281688) +
    (pt > 85 && pt <= 110) * (abs(eta) <= 2.5) * (0.000416074) +
    (pt > 110 && pt <= 140) * (abs(eta) <= 2.5) * (0.000335356) +
    (pt > 140 && pt <= 175) * (abs(eta) <= 2.5) * (0.000257548) +
    (pt > 175 && pt <= 210) * (abs(eta) <= 2.5) * (0.000548173) +
    (pt > 210 && pt <= 1e+09) * (abs(eta) <= 2.5) * (0.0010023)
  }

}

#############
# tau-tagging
#############

module TrackCountingTauTagging TauTagging {

  set ParticleInputArray Delphes/allParticles
  set PartonInputArray Delphes/partons
  set TrackInputArray TrackMerger/tracks
  set JetInputArray JetEnergyScale/jets

  set DeltaR 0.2
  set DeltaRTrack 0.2

  set TrackPTMin 1.0

  set TauPTMin 1.0
  set TauEtaMax 2.5

  # instructions: {n-prongs} {eff}

  # 1 - one prong efficiency
  # 2 - two or more efficiency
  # -1 - one prong mistag rate
  # -2 - two or more mistag rate

  set BitNumber 0

  # taken from ATL-PHYS-PUB-2015-045 (medium working point)
  add EfficiencyFormula {1} {0.70}
  add EfficiencyFormula {2} {0.60}
  add EfficiencyFormula {-1} {0.02}
  add EfficiencyFormula {-2} {0.01}

}

#####################################################
# Find uniquely identified photons/electrons/tau/jets
#####################################################

module UniqueObjectFinder UniqueObjectFinder {
# earlier arrays take precedence over later ones
# add InputArray InputArray OutputArray
  add InputArray PhotonIsolation/photons photons
  add InputArray ElectronCaloIsolation/electrons electrons
  add InputArray MuonCaloIsolation/muons muons
  add InputArray JetEnergyScale/jets jets
}

##################
# ROOT tree writer
##################

# tracks, towers and eflow objects are not stored by default in the output.
# if needed (for jet constituent or other studies), uncomment the relevant
# "add Branch ..." lines.

module TreeWriter TreeWriter {
# add Branch InputArray BranchName BranchClass
  add Branch Delphes/allParticles Particle GenParticle

  add Branch TrackMerger/tracks Track Track
  add Branch Calorimeter/towers Tower Tower

  add Branch HCal/eflowTracks EFlowTrack Track
  add Branch ECal/eflowPhotons EFlowPhoton Tower
  add Branch HCal/eflowNeutralHadrons EFlowNeutralHadron Tower

  add Branch GenJetFinder/jets GenJet Jet
  add Branch GenMissingET/momentum GenMissingET MissingET

  add Branch UniqueObjectFinder/jets Jet Jet
  add Branch UniqueObjectFinder/electrons Electron Electron
  add Branch UniqueObjectFinder/photons Photon Photon
  add Branch UniqueObjectFinder/muons Muon Muon
  add Branch MissingET/momentum MissingET MissingET
  add Branch ScalarHT/energy ScalarHT ScalarHT
}

