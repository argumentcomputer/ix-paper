import IxPaper.Schema

/-
Release 0.5 IxON serialization / prior-system comparison data and TruthLib
prototype ecosystem completeness cohort (ix-corpus-v4 catalog + 29-library
paper cohort across 4 tiers).
-/

namespace IxPaper.Data

def ixonSerialization : IxonSerialization :=
  { status := .partial_
    formats :=
      [ { id := .ixonV5
          name := "IxON (.ixe v5)"
          status := .partial_
          alphaInvariant := true
          verifiedCodec := true
          v05Pin :=
            { initStdRawMb := some 260.6
              mathlibRawMb := some 2405.2
              notes := some "Role-bound v5 .ixe artifacts on c4a3bcaaef: Init+Std = 260,567,743 B (248.5 MiB / 260.6 MB, 100,402 unique constants); Mathlib = 2.24 GiB (2,405.2 MB, 689,237 unique constants, 2.62x smaller than lean4export NDJSON; prior 122.7 / 1,195.5 MB references were anonymous v4)." }
          priorReference :=
            { initStdRawMb := some 122.7
              initStdZstd3Mb := some 54.4
              initStdZstd19Mb := some 38.1
              mathlibRawMb := some 1195.5
              mathlibZstd3Mb := some 621.4
              mathlibZstd19Mb := some 443.7
              mathlibBodyRawMb := some 882.2
              mathlibBodyZstd19Mb := some 194.2
              notes := some "Anonymous .ixe (Sections 1-3); Mathlib constant bodies alone are 882.2 MB raw / 194.2 MB zstd -19." } },
        { id := .olean
          name := "Lean 4 .olean"
          status := .placeholder
          alphaInvariant := false
          verifiedCodec := false
          v05Pin := {}
          priorReference :=
            { initStdZstd19Mb := some 139.6
              mathlibZstd3Mb := some 1038.6
              mathlibZstd19Mb := some 929.8
              notes := some "Per-module relocated C++ heap files." } },
        { id := .lean4exportNdjson31
          name := "lean4export (NDJSON 3.1)"
          status := .placeholder
          alphaInvariant := false
          verifiedCodec := false
          v05Pin := {}
          priorReference :=
            { initStdRawMb := some 622.4
              initStdZstd3Mb := some 106.9
              initStdZstd19Mb := some 69.5
              mathlibRawMb := some 6342.7
              mathlibZstd3Mb := some 1043.8
              mathlibZstd19Mb := some 675.0
              notes := some "Patched exporter retaining isInternal roots; stock drops 13,630 Init+Std and 64,538 Mathlib decls." } },
        { id := .hashmathModeA
          name := "HashMath Mode A (Full Shatter >33 B)"
          status := .placeholder
          alphaInvariant := true
          verifiedCodec := false
          v05Pin := {}
          priorReference :=
            { initStdRawMb := some 958.7
              initStdZstd3Mb := some 904.3
              initStdZstd19Mb := some 832.7
              mathlibRawMb := some 9280.1
              mathlibZstd3Mb := some 9073.4
              mathlibBodyRawMb := some 5910.1
              mathlibBodyZstd19Mb := some 5263.7
              notes := some "Patched Subterm.lean; shatters all subterms >33 B (10.26M Init+Std / 101.11M Mathlib entries)." } },
        { id := .hashmathModeB
          name := "HashMath Mode B (DAG Shatter >33 B)"
          status := .placeholder
          alphaInvariant := true
          verifiedCodec := false
          v05Pin := {}
          priorReference :=
            { initStdRawMb := some 451.4
              initStdZstd3Mb := some 212.7
              initStdZstd19Mb := some 161.1
              mathlibRawMb := some 4262.7
              mathlibZstd3Mb := some 2413.8
              mathlibZstd19Mb := some 1999.1
              notes := some "Patched Subterm.lean; shatters shared DAG nodes >33 B only (1.11M Init+Std / 11.03M Mathlib entries)." } } ]
    priorSystems :=
      [ { system := "zkPi (Lean 3 R1CS)"
          alphaInvariant := false
          zkArgument := true
          status := .placeholder
          unitOrInitStd := "---"
          mathlibScope := "14.1% sample"
          runtimeRef := "242 s/thm"
          peakRamRef := "OOM/TO (62.6%)" },
        { system := "Ixon-Rust (SP1 / ZisK)"
          alphaInvariant := true
          zkArgument := true
          status := .placeholder
          unitOrInitStd := "14.0--17.6 s (1 thm)"
          mathlibScope := "OOM"
          runtimeRef := "23.5 m (mergeSort)"
          peakRamRef := "147 GiB" },
        { system := "con-leche (NDJSON, 4w)"
          alphaInvariant := false
          zkArgument := false
          status := .measured
          unitOrInitStd := "15.1 s W / 49.4 s CPU"
          mathlibScope := "100% safe-exported"
          runtimeRef := "2.72 m W / 10.76 m CPU"
          peakRamRef := "4.78 GiB" },
        { system := "Ix 0.5 (IxCK + IxVM)"
          alphaInvariant := true
          zkArgument := true
          status := .measured
          unitOrInitStd := "12.6 s native / 45.9 s ixck (16t)"
          mathlibScope := "99.97% / 100% safe"
          runtimeRef := "2.91 m CPU / 45m 44s--60m 15s GPU"
          peakRamRef := "15.1--23.5 GiB / 95.0 GiB GPU" } ] }

def truthlibCompleteness : TruthLibCompleteness :=
  { catalogRevision := "ix-corpus-v4"
    catalogPackages := 120
    excludedPackages := 4
    nativeDrivers := 78
    paperCohortCount := 29
    status := .placeholder
    tiers :=
      [ { tier := "Core Spine"
          count := 2
          libraries :=
            [ "Init+Std",
              "Mathlib" ]
          status := .placeholder },
        { tier := "Mathlib Spine & Tactic Infrastructure"
          count := 7
          libraries :=
            [ "Batteries",
              "Aesop",
              "Qq",
              "Plausible",
              "ImportGraph",
              "ProofWidgets",
              "Cli" ]
          status := .placeholder },
        { tier := "Frontier Mathematics"
          count := 10
          libraries :=
            [ "FLT",
              "Carleson",
              "PrimeNumberTheoremAnd",
              "PrimeGapsLib",
              "Toric",
              "Apportionmentlib",
              "GibbsMeasure",
              "Statlib",
              "LeanCert",
              "LeanMachineLearning" ]
          status := .placeholder },
        { tier := "CS, Verification, Crypto & Standalone"
          count := 10
          libraries :=
            [ "LeanSha256",
              "Quantum4Lean",
              "Pacioli",
              "Parser",
              "MD4Lean",
              "LSpec",
              "LeanSearchClient",
              "YulSemantics",
              "VerilLean",
              "SQLite" ]
          status := .placeholder } ] }

end IxPaper.Data
