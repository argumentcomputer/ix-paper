import IxPaper.Schema
import IxPaper.Data.Core
import IxPaper.Data.Proving
import IxPaper.Data.Ixcc
import IxPaper.Data.SerializationTruthLib

/-
Assembled Release 0.5 paper benchmark and artifact manifest (`data/v05_manifest.json`),
with compile-time `#guard` verification of all schema and domain invariants.
-/

namespace IxPaper

def v05Manifest : Manifest :=
  { schemaVersion := "ix-paper/v05-manifest/2"
    releaseTarget := "v0.5.0"
    status := .partial_
    generatedUtc := "2026-12-23T22:30:00Z"
    pins := Data.pins
    securityProfile := Data.securityProfile
    ec2Hardware := Data.ec2Hardware
    provingMultihardware := Data.provingMultihardware
    provingFlagshipsG7e24 := Data.provingFlagshipsG7e24
    ixccBenchmarks := Data.ixccBenchmarks
    ixonSerialization := Data.ixonSerialization
    truthlibCompleteness := Data.truthlibCompleteness
    marginQr := Data.marginQr }

-- Compile-time invariant guards checked by Lean's elaborator on every build.
#guard (validateDomainInvariants v05Manifest).isEmpty
#guard v05Manifest.ec2Hardware.length == 4
#guard v05Manifest.provingMultihardware.rows.length == 8
#guard v05Manifest.provingFlagshipsG7e24.rows.length == 5
#guard v05Manifest.ixccBenchmarks.fixtures.length == 34
#guard v05Manifest.ixccBenchmarks.summarySuites.length == 7
#guard v05Manifest.ixccBenchmarks.unboxedArrayAblation.length == 6
#guard v05Manifest.ixccBenchmarks.outerCompiledVerifier.shippedProfiles.length == 8
#guard v05Manifest.ixonSerialization.formats.length == 5
#guard v05Manifest.ixonSerialization.priorSystems.length == 4
#guard (v05Manifest.truthlibCompleteness.tiers.foldl (fun acc t => acc + t.libraries.length) 0) == 29
#guard v05Manifest.truthlibCompleteness.packages.length == 29
#guard v05Manifest.truthlibCompleteness.gpuMultiToolchain.length == 12
#guard v05Manifest.marginQr.statementUtf8.toUTF8.size == 252

end IxPaper
