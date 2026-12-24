/-
Strongly typed Lean 4 schema and domain-invariant validator for the Ix Release 0.5
paper benchmark and artifact manifest (`data/v05_manifest.schema.json`).

Pure Lean 4 stdlib only (zero external Lake dependencies).
-/

namespace IxPaper

-- ============================================================================
-- Core Enumerations
-- ============================================================================

inductive ManifestStatus where
  | placeholder
  | partial_
  | measured
  deriving BEq, DecidableEq, Repr, Inhabited

namespace ManifestStatus

def toString : ManifestStatus → String
  | .placeholder => "placeholder"
  | .partial_ => "partial"
  | .measured => "measured"

instance : ToString ManifestStatus := ⟨toString⟩

def isPlaceholder : ManifestStatus → Bool
  | .placeholder => true
  | _ => false

def isPartial : ManifestStatus → Bool
  | .partial_ => true
  | _ => false

def isMeasured : ManifestStatus → Bool
  | .measured => true
  | _ => false

end ManifestStatus

inductive ProvingCorpus where
  | initStd
  | mathlib
  deriving BEq, DecidableEq, Repr, Inhabited

namespace ProvingCorpus

def toString : ProvingCorpus → String
  | .initStd => "Init+Std"
  | .mathlib => "Mathlib"

instance : ToString ProvingCorpus := ⟨toString⟩

end ProvingCorpus

inductive FlagshipId where
  | anthropicFLT
  | elabFLT
  | navierStokesAndEuler
  | alpogeRiemannFull
  | minifiedGRH
  deriving BEq, DecidableEq, Repr, Inhabited

namespace FlagshipId

def toString : FlagshipId → String
  | .anthropicFLT => "AnthropicFLT"
  | .elabFLT => "ElabFLT"
  | .navierStokesAndEuler => "NavierStokesAndEuler"
  | .alpogeRiemannFull => "AlpogeRiemannFull"
  | .minifiedGRH => "MinifiedGRH"

instance : ToString FlagshipId := ⟨toString⟩

def expectedOrder : List FlagshipId :=
  [.anthropicFLT, .elabFLT, .navierStokesAndEuler, .alpogeRiemannFull, .minifiedGRH]

end FlagshipId

inductive IxccSuite where
  | scalars
  | lists
  | trees
  | arraysCrypto
  | bignums
  deriving BEq, DecidableEq, Repr, Inhabited

namespace IxccSuite

def toString : IxccSuite → String
  | .scalars => "scalars"
  | .lists => "lists"
  | .trees => "trees"
  | .arraysCrypto => "arrays_crypto"
  | .bignums => "bignums"

instance : ToString IxccSuite := ⟨toString⟩

def all : List IxccSuite :=
  [.scalars, .lists, .trees, .arraysCrypto, .bignums]

def expectedFixtureCount : IxccSuite → Nat
  | .scalars => 9
  | .lists => 5
  | .trees => 8
  | .arraysCrypto => 6
  | .bignums => 6

end IxccSuite

inductive IxccProfile where
  | entry
  | process
  deriving BEq, DecidableEq, Repr, Inhabited

namespace IxccProfile

def toString : IxccProfile → String
  | .entry => "entry"
  | .process => "process"

instance : ToString IxccProfile := ⟨toString⟩

end IxccProfile

inductive IxccStratification where
  | rc
  | pureBignat
  deriving BEq, DecidableEq, Repr, Inhabited

namespace IxccStratification

def toString : IxccStratification → String
  | .rc => "rc"
  | .pureBignat => "pure_bignat"

instance : ToString IxccStratification := ⟨toString⟩

end IxccStratification

inductive PeerCompiler where
  | lean4
  | compcert
  | cakeml
  | ocaml
  | koka
  | oxcaml
  | rust
  | clang
  | gcc
  deriving BEq, DecidableEq, Repr, Inhabited

namespace PeerCompiler

def toString : PeerCompiler → String
  | .lean4 => "lean4"
  | .compcert => "compcert"
  | .cakeml => "cakeml"
  | .ocaml => "ocaml"
  | .koka => "koka"
  | .oxcaml => "oxcaml"
  | .rust => "rust"
  | .clang => "clang"
  | .gcc => "gcc"

instance : ToString PeerCompiler := ⟨toString⟩

def all : List PeerCompiler :=
  [.lean4, .compcert, .cakeml, .ocaml, .koka, .oxcaml, .rust, .clang, .gcc]

def headlinePeers : List PeerCompiler :=
  [.lean4, .compcert, .cakeml, .ocaml, .oxcaml, .koka, .rust, .clang, .gcc]

end PeerCompiler

inductive FormatId where
  | ixonV5
  | olean
  | lean4exportNdjson31
  | hashmathModeA
  | hashmathModeB
  deriving BEq, DecidableEq, Repr, Inhabited

namespace FormatId

def toString : FormatId → String
  | .ixonV5 => "ixon_v5"
  | .olean => "olean"
  | .lean4exportNdjson31 => "lean4export_ndjson31"
  | .hashmathModeA => "hashmath_mode_a"
  | .hashmathModeB => "hashmath_mode_b"

instance : ToString FormatId := ⟨toString⟩

def expectedOrder : List FormatId :=
  [.ixonV5, .olean, .lean4exportNdjson31, .hashmathModeA, .hashmathModeB]

end FormatId

inductive MarginProvenance where
  | deterministicRcDemo
  | frozenV050
  deriving BEq, DecidableEq, Repr, Inhabited

namespace MarginProvenance

def toString : MarginProvenance → String
  | .deterministicRcDemo => "deterministic-rc-demo"
  | .frozenV050 => "frozen-v0.5.0"

instance : ToString MarginProvenance := ⟨toString⟩

end MarginProvenance

-- ============================================================================
-- Pins & Corpora
-- ============================================================================

structure IxvmCPin where
  packageBytes : Nat
  programBytes : Nat
  circuits : Nat
  allowlistedBindings : Nat
  rowCap : Nat
  fuelEraseMin : Nat
  chosenMaxDegree : Nat
  packageBlake3 : String
  programBlake3 : String
  deriving BEq, Repr, Inhabited

structure CorpusPin where
  repo : String
  toolchain : String
  commit : String
  status : ManifestStatus
  unrefereed : Bool := false
  blake3Hex : Option String := none
  ixeBytes : Option Nat := none
  totalConstants : Option Nat := none
  claimableConstants : Option Nat := none
  ixck8wS : Option Float := none
  notes : Option String := none
  deriving BEq, Repr, Inhabited

structure CorporaPins where
  initStd : CorpusPin
  mathlib : CorpusPin
  anthropicFlt : CorpusPin
  navierStokesAndEuler : CorpusPin
  alpogeRiemannFull : CorpusPin
  minifiedGrh : CorpusPin
  truthlibCatalog : CorpusPin
  deriving BEq, Repr, Inhabited

def CorporaPins.toList (c : CorporaPins) : List (String × CorpusPin) :=
  [ ("init_std", c.initStd),
    ("mathlib", c.mathlib),
    ("anthropic_flt", c.anthropicFlt),
    ("navier_stokes_and_euler", c.navierStokesAndEuler),
    ("alpoge_riemann_full", c.alpogeRiemannFull),
    ("minified_grh", c.minifiedGrh),
    ("truthlib_catalog", c.truthlibCatalog) ]

structure ManifestPins where
  status : ManifestStatus
  ixCommit : String
  certifriCommit : String
  soundcalcCommit : String
  blake3Commit : Option String := none
  leanHostToolchain : String
  ixonWireFormat : String
  ixvmCPin : Option IxvmCPin := none
  corpora : CorporaPins
  deriving BEq, Repr, Inhabited

-- ============================================================================
-- Security Profile & Outer Shrinker Profiles
-- ============================================================================

structure OuterShrinkerProfile where
  id : String
  logBlowup : Nat
  numQueries : Nat
  commitPowBits : Nat
  queryPowBits : Nat
  maxLogArity : Nat
  logFinalPolyLen : Nat
  johnsonM16Bits : Float
  udBits : Float
  conjecturedBits : Float
  rbrBits : Nat
  qromFullCapBits : Float
  classicalRomTrBits : Float
  classicalRomZkBits : Float
  isDefault : Bool
  notes : Option String := none
  deriving BEq, Repr, Inhabited

structure OuterShrinkerProfiles where
  lowering : String
  hops : Nat
  hopCircuitCounts : List Nat
  hops1To3Profile : String
  hop4Blowup : Nat
  hop4LogBlowup : Nat
  hop4UdFloorBits : Nat
  oneHopLowering : String
  oneHopLogBlowup : Nat
  profiles : List OuterShrinkerProfile
  deriving BEq, Repr, Inhabited

structure Ix10Roadmap where
  targetWindow : String
  protocolVersion : String
  extensionField : String
  hashFunction : String
  pcsScheme : String
  targetRomBits : Nat
  targetQromBits : Nat
  targetProofMaxKb : Nat
  deriving BEq, Repr, Inhabited

structure SecurityProfile where
  protocolVersion : String
  baseField : String
  extensionPolynomial : String
  hashFunction : String
  stage1Pinning : Bool
  classicalRomSpongeCeilingBits : Float
  compiledIxvmSingleRunBits : Nat
  compiledIxvmTwoRunBits : Nat
  outerZkRomBits : Float
  certifriRbrFullCapBits : Nat
  certifriRbrGuardedBits : Nat
  certifriRbrTightBits : Nat
  qromConcreteBits : Float
  qromFullCapBits : Float
  qromHashBhtBits : Float
  qromCmsBits : Float
  zkLeafSaltBytes : Nat
  aggrShapes : Nat
  roleCount : Nat
  literalClassRoles : Nat
  defaultRoleTableBytes : Nat
  shrinkerHops : Nat
  outerShrinkerProfiles : OuterShrinkerProfiles
  marginNoteBytes : Nat
  marginNoteLatinPhrase : String
  marginProofBytes : Nat
  marginPathMaxTheorems : Nat
  marginEmbeddedMaxTheorems : Nat
  elabFltSourceBytes : Nat
  elabFltIxonBytes : Nat
  ix10Roadmap : Ix10Roadmap
  deriving BEq, Repr, Inhabited

-- ============================================================================
-- EC2 Hardware & Proving Tables
-- ============================================================================

structure Ec2Hardware where
  instanceType : String
  accelerator : String
  gpuCount : Nat
  vramGbTotal : Nat
  vcpu : Nat
  ramGib : Nat
  region : String
  onDemandUsdPerHr : Option Float := none
  status : ManifestStatus
  notes : Option String := none
  deriving BEq, Repr, Inhabited

structure ProvingMultiHwRow where
  corpus : ProvingCorpus
  instanceType : String
  gpuSlice : String
  ec2NormFactor : Float
  status : ManifestStatus
  shards : Option Nat := none
  totalConstants : Option Nat := none
  claimableConstants : Option Nat := none
  compileIxeS : Option Float := none
  bindingProveS : Option Float := none
  shardS : Option Float := none
  leafAggrS : Option Float := none
  shrink4hopS : Option Float := none
  shrink4hopTrS : Option Float := none
  shrink4hopZkS : Option Float := none
  shrink4hopZkBalancedS : Option Float := none
  totalWallS : Option Float := none
  totalWallTrS : Option Float := none
  totalWallZkS : Option Float := none
  starkBytes : Option Nat := none
  starkIxpBytes : Option Nat := none
  starkKib : Option Float := none
  starkKb : Option Float := none
  starkZkBytes : Option Nat := none
  starkZkIxpBytes : Option Nat := none
  starkZkKib : Option Float := none
  starkZkKb : Option Float := none
  starkZkBalancedBytes : Option Nat := none
  starkZkBalancedIxpBytes : Option Nat := none
  starkZkBalancedKib : Option Float := none
  verifyLeanMs : Option Float := none
  verifyRustTrMs : Option Float := none
  verifyRustZkMs : Option Float := none
  verifyCliWallTrS : Option Float := none
  verifyCliWallZkS : Option Float := none
  verifyBoundWallTrS : Option Float := none
  verifyBoundWallZkS : Option Float := none
  verifyOuterCompiledMs : Option Float := none
  elfTransparentOnly : Option Bool := none
  peakVramGib : Option Float := none
  peakVramTrGib : Option Float := none
  peakVramZkGib : Option Float := none
  peakRssGib : Option Float := none
  peakRssTrGib : Option Float := none
  peakRssZkGib : Option Float := none
  ec2CostUsd : Option Float := none
  notes : Option String := none
  deriving BEq, Repr, Inhabited

structure HistoricalIxvmHwRef where
  corpus : String
  gpu : String
  traceShards : Option Nat := none
  totalWallS : Float
  wall4hopTrS : Option Float := none
  wall4hopZkS : Option Float := none
  starkKib : Option Float := none
  starkZkKib : Option Float := none
  peakVramGib : Option Float := none
  peakRssGib : Option Float := none
  note : String
  deriving BEq, Repr, Inhabited

structure ProvingMultihardware where
  status : ManifestStatus
  rows : List ProvingMultiHwRow
  historicalIxvmHwReference : List HistoricalIxvmHwRef
  deriving BEq, Repr, Inhabited

structure FlagshipRow where
  id : FlagshipId
  workload : String
  toolchain : String
  unrefereed : Bool
  experimental : Bool := false
  status : ManifestStatus
  sourceScale : String
  ixonConsts : Option Nat := none
  ixck32cpuS : Option Float := none
  ixvmLeafAggrS : Option Float := none
  shrink4hopS : Option Float := none
  shrink4hopTrS : Option Float := none
  shrink4hopZkS : Option Float := none
  starkKb : Option Float := none
  starkZkKb : Option Float := none
  verifyLeanMs : Option Float := none
  verifyOuterCompiledMs : Option Float := none
  elfTransparentOnly : Option Bool := none
  marginProofBytes : Nat
  notes : Option String := none
  deriving BEq, Repr, Inhabited

structure ProvingFlagshipsG7e24 where
  instanceType : String
  status : ManifestStatus
  rows : List FlagshipRow
  deriving BEq, Repr, Inhabited

-- ============================================================================
-- IxCC Compiler Benchmarks & OuterCompiled Verifier
-- ============================================================================

structure PeerTimings where
  lean4Ms : Option Float := none
  compcertMs : Option Float := none
  cakemlMs : Option Float := none
  ocamlMs : Option Float := none
  kokaMs : Option Float := none
  oxcamlMs : Option Float := none
  rustMs : Option Float := none
  clangMs : Option Float := none
  gccMs : Option Float := none
  deriving BEq, Repr, Inhabited

def PeerTimings.get (t : PeerTimings) : PeerCompiler → Option Float
  | .lean4 => t.lean4Ms
  | .compcert => t.compcertMs
  | .cakeml => t.cakemlMs
  | .ocaml => t.ocamlMs
  | .koka => t.kokaMs
  | .oxcaml => t.oxcamlMs
  | .rust => t.rustMs
  | .clang => t.clangMs
  | .gcc => t.gccMs

structure PeerRatios where
  lean4 : Option Float := none
  compcert : Option Float := none
  cakeml : Option Float := none
  ocaml : Option Float := none
  koka : Option Float := none
  oxcaml : Option Float := none
  rust : Option Float := none
  clang : Option Float := none
  gcc : Option Float := none
  deriving BEq, Repr, Inhabited

def PeerRatios.get (r : PeerRatios) : PeerCompiler → Option Float
  | .lean4 => r.lean4
  | .compcert => r.compcert
  | .cakeml => r.cakeml
  | .ocaml => r.ocaml
  | .koka => r.koka
  | .oxcaml => r.oxcaml
  | .rust => r.rust
  | .clang => r.clang
  | .gcc => r.gcc

structure IxccAuditRef where
  productionModules : Nat
  ciProofModules : Nat
  ciGroundingModules : Nat
  ciTargetModules : Nat
  ciCoveredModules : Nat
  proofAxiomAssertions : Nat
  groundingAxiomAssertions : Nat
  targetAxiomAssertions : Nat
  trustedNativeBlake3Externs : Nat
  deriving BEq, Repr, Inhabited

structure IxccSummarySuite where
  id : String
  label : String
  profile : IxccProfile
  fixtures : Nat
  status : ManifestStatus
  ixccV05GeomeanMs : Option Float := none
  v05CleanroomRatios : PeerRatios := {}
  directionalRefRatios : PeerRatios := {}
  notes : Option String := none
  deriving BEq, Repr, Inhabited

structure IxccV05Cleanroom where
  ixccMs : Option Float := none
  rssMib : Option Float := none
  textBytes : Option Nat := none
  compileS : Option Float := none
  recheckS : Option Float := none
  verifyExeS : Option Float := none
  peers : PeerTimings := {}
  deriving BEq, Repr, Inhabited

structure IxccDirectionalRef where
  ixccMs : Float
  rssMib : Float
  unboxedOptMs : Option Float := none
  peers : PeerTimings := {}
  notes : Option String := none
  deriving BEq, Repr, Inhabited

structure IxccFixture where
  id : String
  suite : IxccSuite
  input : String
  profile : IxccProfile
  stratification : IxccStratification
  status : ManifestStatus
  v05Cleanroom : IxccV05Cleanroom := {}
  directionalRef : IxccDirectionalRef
  deriving BEq, Repr, Inhabited

structure UnboxedArrayAblationRow where
  id : String
  input : String
  status : ManifestStatus
  boxedBaselineMs : Float
  leanRefMs : Float
  unboxedOptMs : Float
  textBoxedKib : Float
  textUnboxedKib : Float
  v05CleanroomMs : Option Float := none
  v05TextKib : Option Float := none
  deriving BEq, Repr, Inhabited

structure ShippedOuterElfProfile where
  profile : String
  hops : Nat
  logBlowup : Nat
  regionBytes : Nat
  elfBytes : Nat
  elfBlake3 : String
  vkBlake3 : String
  module : String
  entryFn : String
  theoremEq : String
  theoremSound : String
  deriving BEq, Repr, Inhabited

structure OuterCompiledVerifier where
  module : String
  theoremEq : String
  theoremSound : String
  bridgeTheorem : String
  certMode : String
  zkElfSupported : Bool
  elfVerifyScale : String
  elfMbNominal : Float
  elfMibNominal : Float
  status : ManifestStatus
  textKib : Option Float := none
  certMode01Kib : Option Float := none
  certMode02Kib : Option Float := none
  compileS : Option Float := none
  verifyExeS : Option Float := none
  verifyOuterElfMs : Option Float := none
  verifyOuterLeanMs : Option Float := none
  verifyOuterRustMs : Option Float := none
  shippedProfiles : List ShippedOuterElfProfile
  notes : Option String := none
  deriving BEq, Repr, Inhabited

structure IxccBenchmarks where
  status : ManifestStatus
  fixtureCount : Nat
  compilerCount : Nat
  auditRef : IxccAuditRef
  summarySuites : List IxccSummarySuite
  fixtures : List IxccFixture
  unboxedArrayAblation : List UnboxedArrayAblationRow
  outerCompiledVerifier : OuterCompiledVerifier
  deriving BEq, Repr, Inhabited

-- ============================================================================
-- IxON Serialization & TruthLib Completeness
-- ============================================================================

structure FormatSizes where
  initStdRawMb : Option Float := none
  initStdZstd3Mb : Option Float := none
  initStdZstd19Mb : Option Float := none
  mathlibRawMb : Option Float := none
  mathlibZstd3Mb : Option Float := none
  mathlibZstd19Mb : Option Float := none
  mathlibBodyRawMb : Option Float := none
  mathlibBodyZstd19Mb : Option Float := none
  notes : Option String := none
  deriving BEq, Repr, Inhabited

structure SerializationFormat where
  id : FormatId
  name : String
  status : ManifestStatus
  alphaInvariant : Bool
  verifiedCodec : Bool
  v05Pin : FormatSizes := {}
  priorReference : FormatSizes
  deriving BEq, Repr, Inhabited

structure PriorSystemRow where
  system : String
  alphaInvariant : Bool
  zkArgument : Bool
  status : ManifestStatus
  unitOrInitStd : String
  mathlibScope : String
  runtimeRef : String
  peakRamRef : String
  deriving BEq, Repr, Inhabited

structure IxonSerialization where
  status : ManifestStatus
  formats : List SerializationFormat
  priorSystems : List PriorSystemRow
  deriving BEq, Repr, Inhabited

structure TruthLibTier where
  tier : String
  count : Nat
  libraries : List String
  status : ManifestStatus
  deriving BEq, Repr, Inhabited

structure TruthLibPackageRow where
  tierShort : String
  library : String
  revision : String
  compiled : Bool
  totalConsts : Option Nat := none
  ixeBytes : Option Nat := none
  ixckPassed : Option Nat := none
  ixckTargets : Option Nat := none
  wholeArtifact100 : Bool := false
  sorryAxCount : Option Nat := none
  nonStdAxioms : Option Nat := none
  note : Option String := none
  deriving BEq, Repr, Inhabited

structure TruthLibGpuLibraryRow where
  library : String
  toolchain : String
  unrefereed : Bool := false
  resumedLeaves : Bool := false
  singletonTail : Bool := false
  isCatalogFold : Bool := false
  sizeDesc : String
  shardsDesc : String
  constsCount : Nat
  ixck32tS : Option Float := none
  lanesProveS : Float
  fullProveS : Option Float := none
  shrinkTrS : Float
  shrinkZkS : Float
  starkTrKib : Float
  starkZkKib : Float
  elfVerifyMs : Float
  costLanesTrUsd : Option Float := none
  deriving BEq, Repr, Inhabited

structure TruthLibCompleteness where
  catalogRevision : String
  catalogPackages : Nat
  excludedPackages : Nat
  nativeDrivers : Nat
  paperCohortCount : Nat
  status : ManifestStatus
  tiers : List TruthLibTier
  packages : List TruthLibPackageRow := []
  gpuMultiToolchain : List TruthLibGpuLibraryRow := []
  deriving BEq, Repr, Inhabited

-- ============================================================================
-- Margin & Universal QR Metadata
-- ============================================================================

structure Margin257 where
  depth : Nat
  tableSize : Nat
  proofBytes : Nat
  index : Nat
  rootHex : String
  proofBlake3Hex : String
  proofHex : Option String := none
  deriving BEq, Repr, Inhabited

structure Universal2056 where
  depth : Nat
  proofBytes : Nat
  indexU64Hex : String
  rootHex : String
  proofBlake3Hex : String
  proofHex : Option String := none
  targetName : Option String := none
  leafHex : Option String := none
  validator : Option Nat := none
  constDepth : Option Nat := none
  catDepth : Option Nat := none
  catIndex : Option Nat := none
  specHex : Option String := none
  bindingHex : Option String := none
  classEnvRootHex : Option String := none
  classClaimCommitHex : Option String := none
  deriving BEq, Repr, Inhabited

structure MarginQr where
  status : ManifestStatus
  provenance : MarginProvenance
  verifierBaseUrl : String
  targetName : String
  statementUtf8 : String
  leafHex : String
  margin257 : Margin257
  universal2056 : Universal2056
  deriving BEq, Repr, Inhabited

-- ============================================================================
-- Top-Level Manifest
-- ============================================================================

structure Manifest where
  schemaVersion : String
  releaseTarget : String
  status : ManifestStatus
  generatedUtc : String
  pins : ManifestPins
  securityProfile : SecurityProfile
  ec2Hardware : List Ec2Hardware
  provingMultihardware : ProvingMultihardware
  provingFlagshipsG7e24 : ProvingFlagshipsG7e24
  ixccBenchmarks : IxccBenchmarks
  ixonSerialization : IxonSerialization
  truthlibCompleteness : TruthLibCompleteness
  marginQr : MarginQr
  deriving BEq, Repr, Inhabited

-- ============================================================================
-- Lookup Helpers for Downstream Emitters & Guards
-- ============================================================================

namespace Manifest

def findMultiHwRow (m : Manifest) (corpus : ProvingCorpus) (instanceType : String) :
    Option ProvingMultiHwRow :=
  m.provingMultihardware.rows.find? fun r =>
    r.corpus == corpus && r.instanceType == instanceType

def findFormat (m : Manifest) (fid : FormatId) : Option SerializationFormat :=
  m.ixonSerialization.formats.find? fun f => f.id == fid

def findFlagship (m : Manifest) (fid : FlagshipId) : Option FlagshipRow :=
  m.provingFlagshipsG7e24.rows.find? fun r => r.id == fid

def findEc2 (m : Manifest) (instanceType : String) : Option Ec2Hardware :=
  m.ec2Hardware.find? fun hw => hw.instanceType == instanceType

def findFixture (m : Manifest) (id : String) : Option IxccFixture :=
  m.ixccBenchmarks.fixtures.find? fun fx => fx.id == id

end Manifest

-- ============================================================================
-- Hex, Privacy/Hygiene, & Domain-Invariant Validation
-- ============================================================================

def isLowerHexChar (c : Char) : Bool :=
  ('0' ≤ c && c ≤ '9') || ('a' ≤ c && c ≤ 'f')

def isLowerHex (s : String) : Bool :=
  !s.isEmpty && s.toList.all isLowerHexChar

def isHexOfLen (n : Nat) (s : String) : Bool :=
  s.length == n && s.toList.all isLowerHexChar

private def isWordIdentChar (c : Char) : Bool :=
  c.isAlphanum || c == '_' || c == '.' || c == '-'

private def isAsciiAlphaNumOrDash (c : Char) : Bool :=
  ('a' ≤ c && c ≤ 'z') || ('A' ≤ c && c ≤ 'Z') || ('0' ≤ c && c ≤ '9') || c == '-'

private def hasPrefixChars (cs pref : List Char) : Bool :=
  match pref, cs with
  | [], _ => true
  | p :: ps, c :: rest => p == c && hasPrefixChars rest ps
  | _, [] => false

private def hasPrefixCharsCI (cs pref : List Char) : Bool :=
  match pref, cs with
  | [], _ => true
  | p :: ps, c :: rest => p.toLower == c.toLower && hasPrefixCharsCI rest ps
  | _, [] => false

private def matchHomePath : List Char → Bool
  | [] => false
  | cs@(_ :: rest) =>
    let hitHome := hasPrefixChars cs ['/','h','o','m','e','/'] &&
      match cs.drop 6 with
      | c :: _ => isWordIdentChar c
      | [] => false
    let hitUsers := hasPrefixChars cs ['/','U','s','e','r','s','/'] &&
      match cs.drop 7 with
      | c :: _ => isWordIdentChar c
      | [] => false
    hitHome || hitUsers || matchHomePath rest

private def matchS3Uri : List Char → Bool
  | [] => false
  | cs@(_ :: rest) =>
    let hit := hasPrefixCharsCI cs ['s','3',':','/','/'] &&
      match cs.drop 5 with
      | c :: _ => isWordIdentChar c
      | [] => false
    hit || matchS3Uri rest

private def matchLakeCache : List Char → Bool
  | [] => false
  | cs =>
    let rec go (prevOk : Bool) : List Char → Bool
      | [] => false
      | c :: rest =>
        if prevOk && isAsciiAlphaNumOrDash c then
          let span := c :: rest.takeWhile isAsciiAlphaNumOrDash
          let suffix := "-lake-cache".toList
          let after := rest.dropWhile isAsciiAlphaNumOrDash
          let endBoundary := match after with
            | [] => true
            | d :: _ => !(d.isAlphanum || d == '_')
          let endsWithCache :=
            span.length > suffix.length &&
            hasPrefixCharsCI (span.drop (span.length - suffix.length)) suffix
          if endBoundary && endsWithCache then true else go false rest
        else
          go (!(c.isAlphanum || c == '_')) rest
    go true cs

private def parseOctet (cs : List Char) : Option (Nat × List Char) :=
  let digits := cs.takeWhile Char.isDigit
  let rest := cs.dropWhile Char.isDigit
  if digits.isEmpty || digits.length > 3 then
    none
  else
    let val := digits.foldl (fun acc d => acc * 10 + (d.toNat - '0'.toNat)) 0
    if val ≤ 255 then some (val, rest) else none

private def matchIpv4At (cs : List Char) : Bool :=
  match parseOctet cs with
  | some (_, '.' :: r1) =>
    match parseOctet r1 with
    | some (_, '.' :: r2) =>
      match parseOctet r2 with
      | some (_, '.' :: r3) =>
        match parseOctet r3 with
        | some (_, after) =>
          match after with
          | [] => true
          | c :: _ => !(c.isAlphanum || c == '_')
        | none => false
      | _ => false
    | _ => false
  | _ => false

private def matchIpv4 (cs : List Char) : Bool :=
  let rec go (prevBoundary : Bool) : List Char → Bool
    | [] => false
    | cur@(c :: rest) =>
      if prevBoundary && matchIpv4At cur then
        true
      else
        go (!(c.isAlphanum || c == '_')) rest
  go true cs

/-- Check a string for privacy/hygiene violations (local home paths, raw IPv4, S3 URIs,
    private `*-lake-cache` buckets), mirroring `FORBIDDEN_PATTERNS` in `gen_paper_assets.py`. -/
def containsForbiddenPattern (s : String) : Option String :=
  let cs := s.toList
  if matchHomePath cs then some "local home-directory path"
  else if matchIpv4 cs then some "raw IPv4 address"
  else if matchS3Uri cs then some "S3 bucket URI"
  else if matchLakeCache cs then some "private lake-cache bucket name"
  else none

private def collectOptStr (label : String) (o : Option String) : List (String × String) :=
  match o with
  | some s => [(label, s)]
  | none => []

private def collectManifestStrings (m : Manifest) : List (String × String) :=
  let base :=
    [ ("schema_version", m.schemaVersion),
      ("release_target", m.releaseTarget),
      ("generated_utc", m.generatedUtc),
      ("pins.ix_commit", m.pins.ixCommit),
      ("pins.certifri_commit", m.pins.certifriCommit),
      ("pins.soundcalc_commit", m.pins.soundcalcCommit),
      ("pins.lean_host_toolchain", m.pins.leanHostToolchain),
      ("pins.ixon_wire_format", m.pins.ixonWireFormat) ]
    ++ collectOptStr "pins.blake3_commit" m.pins.blake3Commit
    ++ (match m.pins.ixvmCPin with
        | some p =>
          [ ("pins.ixvm_c_pin.package_blake3", p.packageBlake3),
            ("pins.ixvm_c_pin.program_blake3", p.programBlake3) ]
        | none => [])
  let corpora := m.pins.corpora.toList.flatMap fun (k, c) =>
    [ (s!"pins.corpora.{k}.repo", c.repo),
      (s!"pins.corpora.{k}.toolchain", c.toolchain),
      (s!"pins.corpora.{k}.commit", c.commit) ]
    ++ collectOptStr s!"pins.corpora.{k}.blake3_hex" c.blake3Hex
    ++ collectOptStr s!"pins.corpora.{k}.notes" c.notes
  let sec := m.securityProfile
  let secStrs :=
    [ ("security_profile.protocol_version", sec.protocolVersion),
      ("security_profile.base_field", sec.baseField),
      ("security_profile.extension_polynomial", sec.extensionPolynomial),
      ("security_profile.hash_function", sec.hashFunction),
      ("security_profile.margin_note_latin_phrase", sec.marginNoteLatinPhrase),
      ("security_profile.outer_shrinker_profiles.lowering", sec.outerShrinkerProfiles.lowering),
      ("security_profile.outer_shrinker_profiles.hops_1_to_3_profile", sec.outerShrinkerProfiles.hops1To3Profile),
      ("security_profile.outer_shrinker_profiles.one_hop_lowering", sec.outerShrinkerProfiles.oneHopLowering),
      ("security_profile.ix10_roadmap.target_window", sec.ix10Roadmap.targetWindow),
      ("security_profile.ix10_roadmap.protocol_version", sec.ix10Roadmap.protocolVersion),
      ("security_profile.ix10_roadmap.extension_field", sec.ix10Roadmap.extensionField),
      ("security_profile.ix10_roadmap.hash_function", sec.ix10Roadmap.hashFunction),
      ("security_profile.ix10_roadmap.pcs_scheme", sec.ix10Roadmap.pcsScheme) ]
    ++ sec.outerShrinkerProfiles.profiles.flatMap fun p =>
      [ (s!"security_profile.outer_shrinker_profiles.{p.id}.id", p.id) ]
      ++ collectOptStr s!"security_profile.outer_shrinker_profiles.{p.id}.notes" p.notes
  let ec2Strs := m.ec2Hardware.flatMap fun hw =>
    [ (s!"ec2_hardware.{hw.instanceType}.instance_type", hw.instanceType),
      (s!"ec2_hardware.{hw.instanceType}.accelerator", hw.accelerator),
      (s!"ec2_hardware.{hw.instanceType}.region", hw.region) ]
    ++ collectOptStr s!"ec2_hardware.{hw.instanceType}.notes" hw.notes
  let multiStrs := m.provingMultihardware.rows.flatMap fun r =>
    [ (s!"proving_multihardware.{r.instanceType}.instance_type", r.instanceType),
      (s!"proving_multihardware.{r.instanceType}.gpu_slice", r.gpuSlice) ]
    ++ collectOptStr s!"proving_multihardware.{r.instanceType}.notes" r.notes
  let histStrs := m.provingMultihardware.historicalIxvmHwReference.flatMap fun h =>
    [ ("proving_multihardware.historical.corpus", h.corpus),
      ("proving_multihardware.historical.gpu", h.gpu),
      ("proving_multihardware.historical.note", h.note) ]
  let flagStrs :=
    [ ("proving_flagships_g7e24.instance_type", m.provingFlagshipsG7e24.instanceType) ]
    ++ m.provingFlagshipsG7e24.rows.flatMap fun r =>
      [ (s!"proving_flagships.{r.id}.workload", r.workload),
        (s!"proving_flagships.{r.id}.toolchain", r.toolchain),
        (s!"proving_flagships.{r.id}.source_scale", r.sourceScale) ]
      ++ collectOptStr s!"proving_flagships.{r.id}.notes" r.notes
  let ixcc := m.ixccBenchmarks
  let oc := ixcc.outerCompiledVerifier
  let ixccStrs :=
    ixcc.summarySuites.flatMap (fun s =>
      [ (s!"ixcc.summary.{s.id}.id", s.id),
        (s!"ixcc.summary.{s.id}.label", s.label) ]
      ++ collectOptStr s!"ixcc.summary.{s.id}.notes" s.notes)
    ++ ixcc.fixtures.flatMap (fun fx =>
      [ (s!"ixcc.fixture.{fx.id}.id", fx.id),
        (s!"ixcc.fixture.{fx.id}.input", fx.input) ]
      ++ collectOptStr s!"ixcc.fixture.{fx.id}.directional_ref.notes" fx.directionalRef.notes)
    ++ ixcc.unboxedArrayAblation.flatMap (fun a =>
      [ (s!"ixcc.ablation.{a.id}.id", a.id),
        (s!"ixcc.ablation.{a.id}.input", a.input) ])
    ++ [ ("ixcc.oc.module", oc.module),
         ("ixcc.oc.theorem_eq", oc.theoremEq),
         ("ixcc.oc.theorem_sound", oc.theoremSound),
         ("ixcc.oc.bridge_theorem", oc.bridgeTheorem),
         ("ixcc.oc.cert_mode", oc.certMode),
         ("ixcc.oc.elf_verify_scale", oc.elfVerifyScale) ]
    ++ collectOptStr "ixcc.oc.notes" oc.notes
    ++ oc.shippedProfiles.flatMap (fun sp =>
      [ (s!"ixcc.oc.{sp.profile}.profile", sp.profile),
        (s!"ixcc.oc.{sp.profile}.elf_blake3", sp.elfBlake3),
        (s!"ixcc.oc.{sp.profile}.vk_blake3", sp.vkBlake3),
        (s!"ixcc.oc.{sp.profile}.module", sp.module),
        (s!"ixcc.oc.{sp.profile}.entry_fn", sp.entryFn),
        (s!"ixcc.oc.{sp.profile}.theorem_eq", sp.theoremEq),
        (s!"ixcc.oc.{sp.profile}.theorem_sound", sp.theoremSound) ])
  let ixonStrs :=
    m.ixonSerialization.formats.flatMap (fun f =>
      [ (s!"ixon.format.{f.id}.name", f.name) ]
      ++ collectOptStr s!"ixon.format.{f.id}.v05_pin.notes" f.v05Pin.notes
      ++ collectOptStr s!"ixon.format.{f.id}.prior_reference.notes" f.priorReference.notes)
    ++ m.ixonSerialization.priorSystems.flatMap (fun p =>
      [ (s!"ixon.prior.{p.system}.system", p.system),
        (s!"ixon.prior.{p.system}.unit_or_init_std", p.unitOrInitStd),
        (s!"ixon.prior.{p.system}.mathlib_scope", p.mathlibScope),
        (s!"ixon.prior.{p.system}.runtime_ref", p.runtimeRef),
        (s!"ixon.prior.{p.system}.peak_ram_ref", p.peakRamRef) ])
  let tlStrs :=
    [ ("truthlib.catalog_revision", m.truthlibCompleteness.catalogRevision) ]
    ++ m.truthlibCompleteness.tiers.flatMap (fun t =>
      (s!"truthlib.tier.{t.tier}", t.tier) :: t.libraries.map fun lib => (s!"truthlib.lib.{lib}", lib))
    ++ m.truthlibCompleteness.packages.flatMap (fun p =>
      [ (s!"truthlib.pkg.{p.library}.tier", p.tierShort),
        (s!"truthlib.pkg.{p.library}.library", p.library),
        (s!"truthlib.pkg.{p.library}.revision", p.revision) ]
      ++ collectOptStr s!"truthlib.pkg.{p.library}.note" p.note)
    ++ m.truthlibCompleteness.gpuMultiToolchain.flatMap (fun g =>
      [ (s!"truthlib.gpu.{g.library}.library", g.library),
        (s!"truthlib.gpu.{g.library}.toolchain", g.toolchain),
        (s!"truthlib.gpu.{g.library}.size", g.sizeDesc),
        (s!"truthlib.gpu.{g.library}.shards", g.shardsDesc) ])
  let mq := m.marginQr
  let mqStrs :=
    [ ("margin_qr.verifier_base_url", mq.verifierBaseUrl),
      ("margin_qr.target_name", mq.targetName),
      ("margin_qr.statement_utf8", mq.statementUtf8),
      ("margin_qr.leaf_hex", mq.leafHex),
      ("margin_qr.margin_257.root_hex", mq.margin257.rootHex),
      ("margin_qr.margin_257.proof_blake3_hex", mq.margin257.proofBlake3Hex),
      ("margin_qr.universal_2056.index_u64_hex", mq.universal2056.indexU64Hex),
      ("margin_qr.universal_2056.root_hex", mq.universal2056.rootHex),
      ("margin_qr.universal_2056.proof_blake3_hex", mq.universal2056.proofBlake3Hex) ]
    ++ collectOptStr "margin_qr.margin_257.proof_hex" mq.margin257.proofHex
    ++ collectOptStr "margin_qr.universal_2056.proof_hex" mq.universal2056.proofHex
    ++ collectOptStr "margin_qr.universal_2056.target_name" mq.universal2056.targetName
    ++ collectOptStr "margin_qr.universal_2056.leaf_hex" mq.universal2056.leafHex
    ++ collectOptStr "margin_qr.universal_2056.spec_hex" mq.universal2056.specHex
    ++ collectOptStr "margin_qr.universal_2056.binding_hex" mq.universal2056.bindingHex
    ++ collectOptStr "margin_qr.universal_2056.class_env_root_hex" mq.universal2056.classEnvRootHex
    ++ collectOptStr "margin_qr.universal_2056.class_claim_commit_hex" mq.universal2056.classClaimCommitHex
  base ++ corpora ++ secStrs ++ ec2Strs ++ multiStrs ++ histStrs ++ flagStrs ++
    ixccStrs ++ ixonStrs ++ tlStrs ++ mqStrs

private def findDuplicates (xs : List String) : List String :=
  let rec go (seen : List String) (dups : List String) : List String → List String
    | [] => dups.reverse
    | x :: rest =>
      if seen.contains x then
        go seen (if dups.contains x then dups else x :: dups) rest
      else
        go (x :: seen) dups rest
  go [] [] xs

private def sameStringSet (a b : List String) : Bool :=
  a.all (fun x => b.contains x) && b.all (fun x => a.contains x)

/-- Validate all schema constraints and domain invariants on a `Manifest`, porting every
    structural and domain check from `scripts/gen_paper_assets.py` (plus status consistency
    and privacy hygiene). Returns an empty list iff all invariants pass. -/
def validateDomainInvariants (m : Manifest) : List String := Id.run do
  let mut errs : List String := []

  -- 1. Top-level schema constants
  if m.schemaVersion != "ix-paper/v05-manifest/2" then
    errs := errs.concat s!"schema_version: expected 'ix-paper/v05-manifest/2', got '{m.schemaVersion}'"
  if m.releaseTarget != "v0.5.0" then
    errs := errs.concat s!"release_target: expected 'v0.5.0', got '{m.releaseTarget}'"

  -- 2. Privacy & hygiene patterns across all manifest strings
  for (label, text) in collectManifestStrings m do
    if let some desc := containsForbiddenPattern text then
      errs := errs.concat s!"{label}: forbidden {desc} matched"

  -- 3. Top-level status consistency
  let sectionStatuses : List ManifestStatus :=
    [ m.pins.status,
      m.provingMultihardware.status,
      m.provingFlagshipsG7e24.status,
      m.ixccBenchmarks.status,
      m.ixonSerialization.status,
      m.truthlibCompleteness.status,
      m.marginQr.status ]
  if m.status == .measured && !sectionStatuses.all ManifestStatus.isMeasured then
    errs := errs.concat "status: top-level status is 'measured' while one or more sections are not 'measured'"
  if m.status == .placeholder && sectionStatuses.any ManifestStatus.isMeasured then
    errs := errs.concat "status: top-level status is 'placeholder' while a section is 'measured'"

  -- 4. Pins & IxVM-C pin invariants
  if let some p := m.pins.ixvmCPin then
    if p.packageBytes < 1 then errs := errs.concat "pins.ixvm_c_pin.package_bytes < 1"
    if p.programBytes < 1 then errs := errs.concat "pins.ixvm_c_pin.program_bytes < 1"
    if p.circuits < 1 then errs := errs.concat "pins.ixvm_c_pin.circuits < 1"
    if p.allowlistedBindings < 1 then errs := errs.concat "pins.ixvm_c_pin.allowlisted_bindings < 1"
    if p.rowCap < 1 then errs := errs.concat "pins.ixvm_c_pin.row_cap < 1"
    if p.fuelEraseMin < 1 then errs := errs.concat "pins.ixvm_c_pin.fuel_erase_min < 1"
    if p.chosenMaxDegree < 1 then errs := errs.concat "pins.ixvm_c_pin.chosen_max_degree < 1"
    if !isHexOfLen 64 p.packageBlake3 then
      errs := errs.concat "pins.ixvm_c_pin.package_blake3 must be 64 lowercase hex chars"
    if !isHexOfLen 64 p.programBlake3 then
      errs := errs.concat "pins.ixvm_c_pin.program_blake3 must be 64 lowercase hex chars"

  for (k, corp) in m.pins.corpora.toList do
    if let some h := corp.blake3Hex then
      if !isHexOfLen 64 h then
        errs := errs.concat s!"pins.corpora.{k}.blake3_hex must be 64 lowercase hex chars"
    match corp.totalConstants, corp.claimableConstants with
    | some tot, some cl =>
      if cl > tot then
        errs := errs.concat s!"pins.corpora.{k}: claimable_constants ({cl}) > total_constants ({tot})"
    | _, _ => pure ()

  -- 5. Security profile & outer shrinker invariants
  let sec := m.securityProfile
  if sec.extensionPolynomial != "X^3 - X - 1" then
    errs := errs.concat s!"security_profile.extension_polynomial: expected 'X^3 - X - 1', got '{sec.extensionPolynomial}'"
  if !sec.stage1Pinning then
    errs := errs.concat "security_profile.stage1_pinning must be true"
  if sec.zkLeafSaltBytes != 32 then
    errs := errs.concat s!"security_profile.zk_leaf_salt_bytes: expected 32, got {sec.zkLeafSaltBytes}"
  if sec.aggrShapes != 19 then
    errs := errs.concat s!"security_profile.aggr_shapes: expected 19, got {sec.aggrShapes}"
  if sec.roleCount != 108 then
    errs := errs.concat s!"security_profile.role_count: expected 108, got {sec.roleCount}"
  if sec.literalClassRoles != 13 then
    errs := errs.concat s!"security_profile.literal_class_roles: expected 13, got {sec.literalClassRoles}"
  if sec.defaultRoleTableBytes != 5069 then
    errs := errs.concat s!"security_profile.default_role_table_bytes: expected 5069, got {sec.defaultRoleTableBytes}"
  if sec.shrinkerHops != 4 then
    errs := errs.concat s!"security_profile.shrinker_hops: expected 4, got {sec.shrinkerHops}"
  if sec.marginNoteBytes != 262 then
    errs := errs.concat s!"security_profile.margin_note_bytes: expected 262, got {sec.marginNoteBytes}"
  if sec.marginNoteLatinPhrase != "in duas eiusdem" then
    errs := errs.concat s!"security_profile.margin_note_latin_phrase: expected 'in duas eiusdem', got '{sec.marginNoteLatinPhrase}'"
  if sec.marginProofBytes != 257 then
    errs := errs.concat s!"security_profile.margin_proof_bytes: expected 257, got {sec.marginProofBytes}"
  if sec.marginPathMaxTheorems != 256 then
    errs := errs.concat s!"security_profile.margin_path_max_theorems: expected 256, got {sec.marginPathMaxTheorems}"
  if sec.marginEmbeddedMaxTheorems != 128 then
    errs := errs.concat s!"security_profile.margin_embedded_max_theorems: expected 128, got {sec.marginEmbeddedMaxTheorems}"
  if sec.elabFltSourceBytes != 252 then
    errs := errs.concat s!"security_profile.elab_flt_source_bytes: expected 252, got {sec.elabFltSourceBytes}"
  if sec.elabFltIxonBytes != 232 then
    errs := errs.concat s!"security_profile.elab_flt_ixon_bytes: expected 232, got {sec.elabFltIxonBytes}"

  let osp := sec.outerShrinkerProfiles
  if osp.hops < 1 then
    errs := errs.concat "security_profile.outer_shrinker_profiles.hops < 1"
  if osp.hops != sec.shrinkerHops then
    errs := errs.concat s!"security_profile.outer_shrinker_profiles.hops ({osp.hops}) != shrinker_hops ({sec.shrinkerHops})"
  if osp.hopCircuitCounts.length != osp.hops then
    errs := errs.concat s!"security_profile.outer_shrinker_profiles.hop_circuit_counts len ({osp.hopCircuitCounts.length}) != hops ({osp.hops})"
  if osp.hopCircuitCounts.any (· < 1) then
    errs := errs.concat "security_profile.outer_shrinker_profiles.hop_circuit_counts contains value < 1"
  if osp.hop4Blowup < 2 then
    errs := errs.concat "security_profile.outer_shrinker_profiles.hop4_blowup < 2"
  if osp.hop4LogBlowup < 1 then
    errs := errs.concat "security_profile.outer_shrinker_profiles.hop4_log_blowup < 1"
  if osp.hop4Blowup != 2 ^ osp.hop4LogBlowup then
    errs := errs.concat s!"security_profile.outer_shrinker_profiles: hop4_blowup ({osp.hop4Blowup}) != 2^{osp.hop4LogBlowup}"
  if osp.hop4UdFloorBits < 1 then
    errs := errs.concat "security_profile.outer_shrinker_profiles.hop4_ud_floor_bits < 1"
  if osp.oneHopLogBlowup < 1 then
    errs := errs.concat "security_profile.outer_shrinker_profiles.one_hop_log_blowup < 1"
  if osp.profiles.length < 3 then
    errs := errs.concat s!"security_profile.outer_shrinker_profiles.profiles len ({osp.profiles.length}) < 3"
  for dup in findDuplicates (osp.profiles.map (·.id)) do
    errs := errs.concat s!"security_profile.outer_shrinker_profiles: duplicate profile id '{dup}'"
  let defaultCount := (osp.profiles.filter (·.isDefault)).length
  if defaultCount != 1 then
    errs := errs.concat s!"security_profile.outer_shrinker_profiles: expected exactly 1 default profile, found {defaultCount}"
  for p in osp.profiles do
    if p.logBlowup < 1 then
      errs := errs.concat s!"security_profile.outer_shrinker_profiles.{p.id}.log_blowup < 1"
    if p.numQueries < 1 then
      errs := errs.concat s!"security_profile.outer_shrinker_profiles.{p.id}.num_queries < 1"
    if p.maxLogArity < 1 then
      errs := errs.concat s!"security_profile.outer_shrinker_profiles.{p.id}.max_log_arity < 1"

  -- 6. EC2 hardware invariants
  if m.ec2Hardware.length < 4 then
    errs := errs.concat s!"ec2_hardware: len ({m.ec2Hardware.length}) < 4"
  let knownEc2 := m.ec2Hardware.map (·.instanceType)
  for dup in findDuplicates knownEc2 do
    errs := errs.concat s!"ec2_hardware: duplicate instance_type '{dup}'"
  for hw in m.ec2Hardware do
    if hw.vcpu < 1 then
      errs := errs.concat s!"ec2_hardware.{hw.instanceType}.vcpu < 1"
    if hw.ramGib < 1 then
      errs := errs.concat s!"ec2_hardware.{hw.instanceType}.ram_gib < 1"

  -- 7. Proving multi-hardware invariants
  let pm := m.provingMultihardware
  if pm.rows.length < 6 then
    errs := errs.concat s!"proving_multihardware.rows: len ({pm.rows.length}) < 6"
  if pm.status == .measured && !pm.rows.all (fun r => r.status.isMeasured) then
    errs := errs.concat "proving_multihardware: status is 'measured' but some rows are not 'measured'"
  if pm.status == .placeholder && pm.rows.any (fun r => r.status.isMeasured) then
    errs := errs.concat "proving_multihardware: status is 'placeholder' but a row is 'measured'"
  for row in pm.rows do
    if !knownEc2.contains row.instanceType then
      errs := errs.concat s!"proving_multihardware: unknown instance_type '{row.instanceType}'"
    if !(row.ec2NormFactor > 0.0) then
      errs := errs.concat s!"proving_multihardware ({row.corpus}, {row.instanceType}): ec2_norm_factor must be > 0"
    match row.totalConstants, row.claimableConstants with
    | some tot, some cl =>
      if cl > tot then
        errs := errs.concat s!"proving_multihardware ({row.corpus}, {row.instanceType}): claimable_constants ({cl}) > total_constants ({tot})"
    | _, _ => pure ()
    if row.status == .measured then
      if row.shards.isNone || row.leafAggrS.isNone || row.shrink4hopS.isNone ||
         row.totalWallS.isNone || row.starkKb.isNone || row.starkZkKb.isNone ||
         row.peakVramGib.isNone || row.peakRssGib.isNone then
        errs := errs.concat s!"proving_multihardware ({row.corpus}, {row.instanceType}): measured row missing core metrics"

  -- 8. Proving flagships invariants
  let pf := m.provingFlagshipsG7e24
  if pf.instanceType != "g7e.24xlarge" then
    errs := errs.concat s!"proving_flagships_g7e24.instance_type: expected 'g7e.24xlarge', got '{pf.instanceType}'"
  if !knownEc2.contains pf.instanceType then
    errs := errs.concat s!"proving_flagships_g7e24: unknown instance_type '{pf.instanceType}'"
  if pf.rows.length != 5 then
    errs := errs.concat s!"proving_flagships_g7e24.rows: expected len 5, got {pf.rows.length}"
  let flagshipIds := pf.rows.map (·.id)
  if flagshipIds != FlagshipId.expectedOrder then
    errs := errs.concat "proving_flagships_g7e24: flagship ids do not match expected canonical order"
  if pf.status == .measured && !pf.rows.all (fun r => r.status.isMeasured) then
    errs := errs.concat "proving_flagships_g7e24: status is 'measured' but some rows are not 'measured'"
  if pf.status == .placeholder && pf.rows.any (fun r => r.status.isMeasured) then
    errs := errs.concat "proving_flagships_g7e24: status is 'placeholder' but a row is 'measured'"
  for row in pf.rows do
    if row.marginProofBytes != 257 then
      errs := errs.concat s!"proving_flagships_g7e24.{row.id}: margin_proof_bytes ({row.marginProofBytes}) != 257"
    if row.status == .measured then
      if row.ixonConsts.isNone || row.ixck32cpuS.isNone || row.ixvmLeafAggrS.isNone ||
         row.shrink4hopS.isNone || row.starkKb.isNone || row.starkZkKb.isNone then
        errs := errs.concat s!"proving_flagships_g7e24.{row.id}: measured row missing core metrics"

  -- 9. IxCC benchmarks invariants (34 fixtures x 10 compilers + ablations + OuterCompiled)
  let ixcc := m.ixccBenchmarks
  if ixcc.fixtureCount != 34 then
    errs := errs.concat s!"ixcc_benchmarks.fixture_count: expected 34, got {ixcc.fixtureCount}"
  if ixcc.compilerCount != 10 then
    errs := errs.concat s!"ixcc_benchmarks.compiler_count: expected 10, got {ixcc.compilerCount}"
  let ar := ixcc.auditRef
  if ar.trustedNativeBlake3Externs != 0 then
    errs := errs.concat s!"ixcc_benchmarks.audit_ref.trusted_native_blake3_externs: expected 0, got {ar.trustedNativeBlake3Externs}"
  if ar.ciCoveredModules != ar.ciProofModules + ar.ciGroundingModules + ar.ciTargetModules then
    errs := errs.concat s!"ixcc_benchmarks.audit_ref: ci_covered_modules ({ar.ciCoveredModules}) != sum of proof+grounding+target"
  if ixcc.summarySuites.length < 7 then
    errs := errs.concat s!"ixcc_benchmarks.summary_suites: len ({ixcc.summarySuites.length}) < 7"
  for s in ixcc.summarySuites do
    if s.fixtures < 1 then
      errs := errs.concat s!"ixcc_benchmarks.summary_suites.{s.id}: fixtures < 1"
  if ixcc.fixtures.length != ixcc.fixtureCount then
    errs := errs.concat s!"ixcc_benchmarks.fixtures: len ({ixcc.fixtures.length}) != fixture_count ({ixcc.fixtureCount})"
  for dup in findDuplicates (ixcc.fixtures.map (·.id)) do
    errs := errs.concat s!"ixcc_benchmarks.fixtures: duplicate fixture id '{dup}'"
  for suite in IxccSuite.all do
    let cnt := (ixcc.fixtures.filter fun fx => fx.suite == suite).length
    let exp := suite.expectedFixtureCount
    if cnt != exp then
      errs := errs.concat s!"ixcc_benchmarks.fixtures: suite '{suite}' count {cnt} != expected {exp}"
  if ixcc.unboxedArrayAblation.length != 6 then
    errs := errs.concat s!"ixcc_benchmarks.unboxed_array_ablation: expected len 6, got {ixcc.unboxedArrayAblation.length}"
  let arrIds := (ixcc.fixtures.filter fun fx => fx.suite == .arraysCrypto).map (·.id)
  let ablIds := ixcc.unboxedArrayAblation.map (·.id)
  if !sameStringSet arrIds ablIds then
    errs := errs.concat "ixcc_benchmarks.unboxed_array_ablation ids != arrays_crypto fixture ids"
  for fx in ixcc.fixtures do
    if fx.status == .measured && fx.v05Cleanroom.ixccMs.isNone then
      errs := errs.concat s!"ixcc_benchmarks.fixtures.{fx.id}: measured fixture missing v05_cleanroom.ixcc_ms"
  let oc := ixcc.outerCompiledVerifier
  if oc.certMode != "0x03" then
    errs := errs.concat s!"ixcc_benchmarks.outer_compiled_verifier.cert_mode: expected '0x03', got '{oc.certMode}'"
  if oc.zkElfSupported then
    errs := errs.concat "ixcc_benchmarks.outer_compiled_verifier.zk_elf_supported must be false"
  if oc.shippedProfiles.length != 8 then
    errs := errs.concat s!"ixcc_benchmarks.outer_compiled_verifier.shipped_profiles: expected len 8, got {oc.shippedProfiles.length}"
  for sp in oc.shippedProfiles do
    if sp.hops < 1 then errs := errs.concat s!"ixcc.oc.{sp.profile}.hops < 1"
    if sp.logBlowup < 1 then errs := errs.concat s!"ixcc.oc.{sp.profile}.log_blowup < 1"
    if sp.regionBytes < 1 then errs := errs.concat s!"ixcc.oc.{sp.profile}.region_bytes < 1"
    if sp.elfBytes < 1 then errs := errs.concat s!"ixcc.oc.{sp.profile}.elf_bytes < 1"
    if !isHexOfLen 64 sp.elfBlake3 then
      errs := errs.concat s!"ixcc.oc.{sp.profile}.elf_blake3 must be 64 lowercase hex chars"
    if !isHexOfLen 64 sp.vkBlake3 then
      errs := errs.concat s!"ixcc.oc.{sp.profile}.vk_blake3 must be 64 lowercase hex chars"
  if ixcc.status == .measured then
    if !ixcc.fixtures.all (fun fx => fx.status.isMeasured) ||
       !ixcc.summarySuites.all (fun s => s.status.isMeasured) ||
       !ixcc.unboxedArrayAblation.all (fun a => a.status.isMeasured) ||
       !oc.status.isMeasured then
      errs := errs.concat "ixcc_benchmarks: status is 'measured' but some sub-items are not 'measured'"

  -- 10. IxON serialization invariants
  let ixon := m.ixonSerialization
  if ixon.formats.length != 5 then
    errs := errs.concat s!"ixon_serialization.formats: expected len 5, got {ixon.formats.length}"
  let fmtIds := ixon.formats.map (·.id)
  if fmtIds != FormatId.expectedOrder then
    errs := errs.concat "ixon_serialization.formats: ids do not match expected canonical order"
  for f in ixon.formats do
    if f.priorReference.notes.isNone then
      errs := errs.concat s!"ixon_serialization.formats.{f.id}.prior_reference.notes is required"
  if ixon.priorSystems.length < 4 then
    errs := errs.concat s!"ixon_serialization.prior_systems: len ({ixon.priorSystems.length}) < 4"
  if ixon.status == .measured then
    if !ixon.formats.all (fun f => f.status.isMeasured) ||
       !ixon.priorSystems.all (fun p => p.status.isMeasured) then
      errs := errs.concat "ixon_serialization: status is 'measured' but some items are not 'measured'"

  -- 11. TruthLib completeness invariants
  let tm := m.truthlibCompleteness
  if tm.paperCohortCount != 29 then
    errs := errs.concat s!"truthlib_completeness.paper_cohort_count: expected 29, got {tm.paperCohortCount}"
  let tierSum := tm.tiers.foldl (fun acc t => acc + t.count) 0
  if tierSum != tm.paperCohortCount then
    errs := errs.concat s!"truthlib_completeness: tier sum {tierSum} != paper_cohort_count {tm.paperCohortCount}"
  for t in tm.tiers do
    if t.libraries.length != t.count then
      errs := errs.concat s!"truthlib_completeness tier '{t.tier}': len(libraries)={t.libraries.length} != count={t.count}"
  for dup in findDuplicates (tm.tiers.flatMap (·.libraries)) do
    errs := errs.concat s!"truthlib_completeness: duplicate library '{dup}'"
  if tm.status == .measured && !tm.tiers.all (fun t => t.status.isMeasured) then
    errs := errs.concat "truthlib_completeness: status is 'measured' but some tiers are not 'measured'"
  if tm.status == .placeholder && tm.tiers.any (fun t => t.status.isMeasured) then
    errs := errs.concat "truthlib_completeness: status is 'placeholder' but a tier is 'measured'"
  if !tm.packages.isEmpty then
    if tm.packages.length != tm.paperCohortCount then
      errs := errs.concat s!"truthlib_completeness.packages: expected {tm.paperCohortCount}, got {tm.packages.length}"
    if !sameStringSet (tm.packages.map (·.library)) (tm.tiers.flatMap (·.libraries)) then
      errs := errs.concat "truthlib_completeness.packages library names do not match tiers"
  if !tm.gpuMultiToolchain.isEmpty && tm.gpuMultiToolchain.length != 12 then
    errs := errs.concat s!"truthlib_completeness.gpuMultiToolchain: expected 12 rows (11 libs + catalog), got {tm.gpuMultiToolchain.length}"

  -- 12. Margin & universal QR invariants
  let mq := m.marginQr
  let stmtBytes := mq.statementUtf8.toUTF8.size
  if stmtBytes != sec.elabFltSourceBytes then
    errs := errs.concat s!"margin_qr: statement_utf8 length {stmtBytes} != elab_flt_source_bytes {sec.elabFltSourceBytes}"
  if !isHexOfLen 64 mq.leafHex then
    errs := errs.concat "margin_qr.leaf_hex must be 64 lowercase hex chars"
  let m257 := mq.margin257
  if m257.depth != 8 then
    errs := errs.concat s!"margin_qr.margin_257.depth: expected 8, got {m257.depth}"
  if m257.tableSize != 256 then
    errs := errs.concat s!"margin_qr.margin_257.table_size: expected 256, got {m257.tableSize}"
  if m257.proofBytes != 257 then
    errs := errs.concat s!"margin_qr.margin_257.proof_bytes: expected 257, got {m257.proofBytes}"
  if m257.index >= m257.tableSize then
    errs := errs.concat s!"margin_qr.margin_257.index ({m257.index}) >= table_size ({m257.tableSize})"
  if !isHexOfLen 64 m257.rootHex then
    errs := errs.concat "margin_qr.margin_257.root_hex must be 64 lowercase hex chars"
  if !isHexOfLen 64 m257.proofBlake3Hex then
    errs := errs.concat "margin_qr.margin_257.proof_blake3_hex must be 64 lowercase hex chars"
  if let some ph := m257.proofHex then
    if !isHexOfLen (257 * 2) ph then
      errs := errs.concat s!"margin_qr.margin_257.proof_hex must be {257 * 2} lowercase hex chars"
  let u2056 := mq.universal2056
  if !isHexOfLen 16 u2056.indexU64Hex then
    errs := errs.concat "margin_qr.universal_2056.index_u64_hex must be 16 lowercase hex chars"
  if !isHexOfLen 64 u2056.rootHex then
    errs := errs.concat "margin_qr.universal_2056.root_hex must be 64 lowercase hex chars"
  if !isHexOfLen 64 u2056.proofBlake3Hex then
    errs := errs.concat "margin_qr.universal_2056.proof_blake3_hex must be 64 lowercase hex chars"
  if u2056.proofBytes == 2032 then
    match u2056.targetName, u2056.leafHex, u2056.validator, u2056.constDepth,
          u2056.catDepth, u2056.catIndex, u2056.specHex, u2056.bindingHex,
          u2056.classEnvRootHex, u2056.classClaimCommitHex with
    | some tName, some lHex, some val, some dConst, some dCat, some cIdx,
      some sHex, some bHex, some envHex, some claimHex =>
      if tName.isEmpty then
        errs := errs.concat "margin_qr.universal_2056.target_name must be non-empty"
      if val != 3 && val != 5 then
        errs := errs.concat s!"margin_qr.universal_2056.validator: expected 3 or 5, got {val}"
      if dConst + dCat != u2056.depth || u2056.depth == 0 || u2056.depth > 61 then
        errs := errs.concat s!"margin_qr.universal_2056: invalid CatalogPath64 depths d_const={dConst}, d_cat={dCat}, depth={u2056.depth}"
      if dCat < 64 && cIdx >= (1 <<< dCat) then
        errs := errs.concat s!"margin_qr.universal_2056.cat_index ({cIdx}) >= 2^{dCat}"
      for (fld, h) in [("leaf_hex", lHex), ("spec_hex", sHex), ("binding_hex", bHex),
                       ("class_env_root_hex", envHex), ("class_claim_commit_hex", claimHex)] do
        if !isHexOfLen 64 h then
          errs := errs.concat s!"margin_qr.universal_2056.{fld} must be 64 lowercase hex chars"
    | _, _, _, _, _, _, _, _, _, _ =>
      errs := errs.concat "margin_qr.universal_2056: 2,032 B CatalogPath64 requires explicit targetName, leafHex, validator, constDepth, catDepth, catIndex, specHex, bindingHex, classEnvRootHex, and classClaimCommitHex"
    if let some ph := u2056.proofHex then
      if !isHexOfLen (2032 * 2) ph then
        errs := errs.concat s!"margin_qr.universal_2056.proof_hex must be {2032 * 2} lowercase hex chars"
  else if u2056.proofBytes == 2056 then
    if u2056.depth != 64 then
      errs := errs.concat s!"margin_qr.universal_2056.depth: expected 64, got {u2056.depth}"
    if let some ph := u2056.proofHex then
      if !isHexOfLen (2056 * 2) ph then
        errs := errs.concat s!"margin_qr.universal_2056.proof_hex must be {2056 * 2} lowercase hex chars"
  else
    errs := errs.concat s!"margin_qr.universal_2056.proof_bytes: expected 2032 or 2056, got {u2056.proofBytes}"
  if mq.provenance == .frozenV050 && (m257.proofHex.isNone || u2056.proofHex.isNone) then
    errs := errs.concat "margin_qr: frozen-v0.5.0 provenance requires explicit proof_hex for both proofs"
  if mq.status == .measured && mq.provenance != .frozenV050 then
    errs := errs.concat "margin_qr: status 'measured' requires provenance 'frozen-v0.5.0'"

  return errs

end IxPaper
