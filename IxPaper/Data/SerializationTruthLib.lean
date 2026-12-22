import IxPaper.Schema

/-
Release 0.5 IxON serialization / prior-system comparison data and TruthLib
prototype ecosystem completeness cohort (ix-corpus-v4 catalog + 29-library
paper cohort across 4 tiers).
-/

namespace IxPaper.Data

def ixonSerialization : IxonSerialization :=
  { status := .measured
    formats :=
      [ { id := .ixonV5
          name := "IxON (.ixe v5)"
          status := .measured
          alphaInvariant := true
          verifiedCodec := true
          v05Pin :=
            { initStdRawMb := some 260.6
              initStdZstd3Mb := some 146.0
              initStdZstd19Mb := some 111.8
              mathlibRawMb := some 2410.1
              mathlibZstd3Mb := some 1465.5
              mathlibZstd19Mb := some 1160.1
              mathlibBodyRawMb := some 1204.0
              mathlibBodyZstd19Mb := some 415.5
              notes := some "Full role-bound v5 .ixe (Segments 0-7 incl. 131.0 / 1,153.9 MB display metadata) on c4a3bcaaef: Init+Std = 260,567,743 B (260.6 MB raw / 146.0 MB z3 / 111.8 MB z19; anon prefix Sec 0-3 = 129.6 / 56.4 / 39.6 MB); Mathlib = 2,410,127,521 B (2,410.1 MB / 2.24 GiB raw, 2.57x smaller than 6,184.4 MB lean4export NDJSON; 1,465.5 MB z3 / 1,160.1 MB z19; anon prefix Sec 0-3 = 1,256.2 / 636.6 / 456.0 MB, 4.92x smaller raw than NDJSON and 4.55x smaller at z19 than HashMath Mode B). Section-2 Mathlib constant bodies = 1,204.0 MB raw / 415.5 MB z19 (hash-free info+sharing bodies = 480.7 MB raw / 259.5 MB z19; isolated refs digests = 638.5 MB raw -> 97.9 MB z19)." }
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
          status := .measured
          alphaInvariant := false
          verifiedCodec := false
          v05Pin :=
            { initStdRawMb := some 677.9
              initStdZstd3Mb := some 201.2
              initStdZstd19Mb := some 167.1
              mathlibRawMb := some 5624.7
              mathlibZstd3Mb := some 1718.1
              mathlibZstd19Mb := some 1437.1
              notes := some "Lean 4 v4.34.1 per-module .olean tiers (*.olean + *.olean.private + *.olean.server; excluding .ilean/.ir/.hash/.trace): Init+Std = 677.9 MB raw / 201.2 MB z3 / 167.1 MB z19; Mathlib = 5,624.7 MB raw / 1,718.1 MB z3 / 1,437.1 MB z19." }
          priorReference :=
            { initStdZstd19Mb := some 139.6
              mathlibZstd3Mb := some 1038.6
              mathlibZstd19Mb := some 929.8
              notes := some "Per-module relocated C++ heap files." } },
        { id := .lean4exportNdjson31
          name := "lean4export (NDJSON 3.1)"
          status := .measured
          alphaInvariant := false
          verifiedCodec := false
          v05Pin :=
            { initStdRawMb := some 596.7
              initStdZstd3Mb := some 102.2
              initStdZstd19Mb := some 66.4
              mathlibRawMb := some 6184.4
              mathlibZstd3Mb := some 1014.5
              mathlibZstd19Mb := some 655.9
              notes := some "Patched lean4export v3.1.0 retaining isInternal roots on Lean v4.34.1 (Init+Std = 596,655,086 B; Mathlib = 6,184,415,052 B)." }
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
          status := .measured
          alphaInvariant := true
          verifiedCodec := false
          v05Pin :=
            { initStdRawMb := some 942.8
              initStdZstd3Mb := some 889.0
              initStdZstd19Mb := some 820.6
              mathlibRawMb := some 9232.5
              mathlibZstd3Mb := some 9022.0
              mathlibZstd19Mb := some 8427.6
              mathlibBodyRawMb := some 5880.6
              mathlibBodyZstd19Mb := some 5249.6
              notes := some "Patched HashMath (Subterm.lean fix over HashMath@275b7dc wire format, canonical key-sorted DHT store) on v4.34.1: shatters all subterms >33 B (10.24M Init+Std / 101.57M Mathlib entries)." }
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
          status := .measured
          alphaInvariant := true
          verifiedCodec := false
          v05Pin :=
            { initStdRawMb := some 443.1
              initStdZstd3Mb := some 224.6
              initStdZstd19Mb := some 178.3
              mathlibRawMb := some 4283.2
              mathlibZstd3Mb := some 2429.7
              mathlibZstd19Mb := some 2075.9
              notes := some "Patched HashMath (Subterm.lean fix, canonical key-sorted DHT store) on v4.34.1: shatters per-decl shared DAG nodes >33 B only (1.36M Init+Std / 12.90M Mathlib entries)." }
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
          status := .measured
          unitOrInitStd := "---"
          mathlibScope := "14.1% sample"
          runtimeRef := "242 s/thm"
          peakRamRef := "OOM/TO (62.6%)" },
        { system := "Ixon-Rust (SP1 / ZisK)"
          alphaInvariant := true
          zkArgument := true
          status := .measured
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
          runtimeRef := "2.91 m 32t W / 45m 44s--60m 15s GPU"
          peakRamRef := "15.1--23.5 GiB / 95.0 GiB GPU" } ] }

def truthlibCompleteness : TruthLibCompleteness :=
  { catalogRevision := "ix-corpus-v4"
    catalogPackages := 120
    excludedPackages := 4
    nativeDrivers := 77
    paperCohortCount := 29
    status := .partial_
    tiers :=
      [ { tier := "Core Spine"
          count := 2
          libraries :=
            [ "Init+Std",
              "Mathlib" ]
          status := .measured },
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
          status := .measured },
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
          status := .partial_ } ] }

end IxPaper.Data
