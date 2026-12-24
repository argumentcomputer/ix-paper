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
          runtimeRef := "2.91 m 32t W / 26m 06s--60m 15s GPU"
          peakRamRef := "15.1--23.5 GiB / 94.6 GiB GPU" } ] }

def truthlibCompleteness : TruthLibCompleteness :=
  { catalogRevision := "ix-corpus-v4"
    catalogPackages := 120
    excludedPackages := 4
    nativeDrivers := 77
    paperCohortCount := 29
    status := .measured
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
          status := .measured },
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
          status := .measured } ]
    packages :=
      [ { tierShort := "T1", library := "Init+Std", revision := "v4.34.1", compiled := true,
          totalConsts := some 100399, ixeBytes := some 260566776,
          ixckPassed := some 99462, ixckTargets := some 99462, wholeArtifact100 := true,
          sorryAxCount := some 0, nonStdAxioms := some 0, note := some "Frozen core (117,689 input decls)" },
        { tierShort := "T1", library := "Mathlib", revision := "d13f23b723", compiled := true,
          totalConsts := some 689237, ixeBytes := some 2410127521,
          ixckPassed := some 682679, ixckTargets := some 682884, wholeArtifact100 := false,
          sorryAxCount := some 0, nonStdAxioms := some 0 },
        { tierShort := "T2", library := "Batteries", revision := "f2effa3d80", compiled := true,
          totalConsts := some 137170, ixeBytes := some 269139404,
          ixckPassed := some 116479, ixckTargets := some 116564, wholeArtifact100 := false,
          sorryAxCount := some 0, nonStdAxioms := some 0 },
        { tierShort := "T2", library := "Aesop", revision := "355695d523", compiled := true,
          totalConsts := some 129143, ixeBytes := some 247497268,
          ixckPassed := some 109808, ixckTargets := some 109951, wholeArtifact100 := false,
          sorryAxCount := some 0, nonStdAxioms := some 0 },
        { tierShort := "T2", library := "ImportGraph", revision := "e928b72544", compiled := true,
          totalConsts := some 125057, ixeBytes := some 241244701,
          ixckPassed := some 106031, ixckTargets := some 106073, wholeArtifact100 := false,
          sorryAxCount := some 0, nonStdAxioms := some 0 },
        { tierShort := "T2", library := "ProofWidgets", revision := "106ff4fafc", compiled := true,
          totalConsts := some 121212, ixeBytes := some 237741547,
          ixckPassed := some 103251, ixckTargets := some 103293, wholeArtifact100 := false,
          sorryAxCount := some 0, nonStdAxioms := some 0 },
        { tierShort := "T2", library := "Plausible", revision := "118aa17ee8", compiled := true,
          totalConsts := some 110000, ixeBytes := some 221631697,
          ixckPassed := some 94248, ixckTargets := some 94290, wholeArtifact100 := false,
          sorryAxCount := some 0, nonStdAxioms := some 0 },
        { tierShort := "T2", library := "Qq", revision := "6a489d9af5", compiled := true,
          totalConsts := some 105251, ixeBytes := some 213240157,
          ixckPassed := some 90362, ixckTargets := some 90404, wholeArtifact100 := false,
          sorryAxCount := some 0, nonStdAxioms := some 0 },
        { tierShort := "T2", library := "Cli", revision := "e92c9f15fd", compiled := true,
          totalConsts := some 84296, ixeBytes := some 186983115,
          ixckPassed := some 70195, ixckTargets := some 70195, wholeArtifact100 := true,
          sorryAxCount := some 0, nonStdAxioms := some 0 },
        { tierShort := "T3", library := "FLT", revision := "4342055774", compiled := true,
          totalConsts := some 792905, ixeBytes := some 2479100485,
          ixckPassed := some 690696, ixckTargets := some 691088, wholeArtifact100 := false,
          sorryAxCount := some 37, nonStdAxioms := some 3, note := some "WIP sorryAx declined" },
        { tierShort := "T3", library := "PrimeNumberTheoremAnd", revision := "385152bd28", compiled := true,
          totalConsts := some 561034, ixeBytes := some 1491544891,
          ixckPassed := some 481403, ixckTargets := some 481615, wholeArtifact100 := false,
          sorryAxCount := some 0, nonStdAxioms := some 0 },
        { tierShort := "T3", library := "LeanCert", revision := "7f91b6eb35", compiled := true,
          totalConsts := some 556826, ixeBytes := some 1398994991,
          ixckPassed := some 477128, ixckTargets := some 477340, wholeArtifact100 := false,
          sorryAxCount := some 0, nonStdAxioms := some 0 },
        { tierShort := "T3", library := "LeanMachineLearning", revision := "fece64026d", compiled := true,
          totalConsts := some 455817, ixeBytes := some 1124702535,
          ixckPassed := some 393204, ixckTargets := some 393409, wholeArtifact100 := false,
          sorryAxCount := some 0, nonStdAxioms := some 0 },
        { tierShort := "T3", library := "Toric", revision := "fbb48d0e50", compiled := true,
          totalConsts := some 440010, ixeBytes := some 1038083069,
          ixckPassed := some 384454, ixckTargets := some 384677, wholeArtifact100 := false,
          sorryAxCount := some 6, nonStdAxioms := some 0, note := some "WIP sorryAx declined" },
        { tierShort := "T3", library := "Apportionmentlib", revision := "34e0fb3042", compiled := true,
          totalConsts := some 437757, ixeBytes := some 1014017482,
          ixckPassed := some 380381, ixckTargets := some 380586, wholeArtifact100 := false,
          sorryAxCount := some 0, nonStdAxioms := some 0 },
        { tierShort := "T3", library := "Statlib", revision := "834653e7ca", compiled := true,
          totalConsts := some 434037, ixeBytes := some 1049657393,
          ixckPassed := some 373830, ixckTargets := some 374035, wholeArtifact100 := false,
          sorryAxCount := some 0, nonStdAxioms := some 0 },
        { tierShort := "T3", library := "GibbsMeasure", revision := "b77bbc8857", compiled := true,
          totalConsts := some 427174, ixeBytes := some 1021567555,
          ixckPassed := some 368063, ixckTargets := some 368284, wholeArtifact100 := false,
          sorryAxCount := some 7, nonStdAxioms := some 0, note := some "WIP sorryAx declined" },
        { tierShort := "T3", library := "Carleson", revision := "v4.35.0-rc4", compiled := false,
          note := some "Skipped (upstream targets v4.35.0-rc4)" },
        { tierShort := "T3", library := "PrimeGapsLib", revision := "v4.33.0-rc1", compiled := false,
          note := some "Skipped (upstream targets v4.33.0-rc1)" },
        { tierShort := "T4", library := "Pacioli", revision := "9fa4ff3631", compiled := true,
          totalConsts := some 208750, ixeBytes := some 393272792,
          ixckPassed := some 175797, ixckTargets := some 176002, wholeArtifact100 := false,
          sorryAxCount := some 0, nonStdAxioms := some 0 },
        { tierShort := "T4", library := "Parser", revision := "e2c2439d75", compiled := true,
          totalConsts := some 158791, ixeBytes := some 315621284,
          ixckPassed := some 134079, ixckTargets := some 134164, wholeArtifact100 := false,
          sorryAxCount := some 0, nonStdAxioms := some 0 },
        { tierShort := "T4", library := "SQLite", revision := "f9cdb9eacb", compiled := true,
          totalConsts := some 132144, ixeBytes := some 267358468,
          ixckPassed := some 111850, ixckTargets := some 111892, wholeArtifact100 := false,
          sorryAxCount := some 0, nonStdAxioms := some 0 },
        { tierShort := "T4", library := "LeanSearchClient", revision := "ddf04cf394", compiled := true,
          totalConsts := some 115643, ixeBytes := some 225447528,
          ixckPassed := some 98670, ixckTargets := some 98712, wholeArtifact100 := false,
          sorryAxCount := some 0, nonStdAxioms := some 0 },
        { tierShort := "T4", library := "LSpec", revision := "d8eb3e0d9a", compiled := true,
          totalConsts := some 110534, ixeBytes := some 222609311,
          ixckPassed := some 94608, ixckTargets := some 94650, wholeArtifact100 := false,
          sorryAxCount := some 0, nonStdAxioms := some 0 },
        { tierShort := "T4", library := "VerilLean", revision := "18acff7b33", compiled := true,
          totalConsts := some 70633, ixeBytes := some 153102138,
          ixckPassed := some 60463, ixckTargets := some 60463, wholeArtifact100 := true,
          sorryAxCount := some 0, nonStdAxioms := some 0 },
        { tierShort := "T4", library := "YulSemantics", revision := "d557aacbf4", compiled := true,
          totalConsts := some 68667, ixeBytes := some 161572150,
          ixckPassed := some 58698, ixckTargets := some 58698, wholeArtifact100 := true,
          sorryAxCount := some 0, nonStdAxioms := some 0 },
        { tierShort := "T4", library := "Quantum4Lean", revision := "0a4ec3a764", compiled := true,
          totalConsts := some 67619, ixeBytes := some 148428001,
          ixckPassed := some 57607, ixckTargets := some 57630, wholeArtifact100 := false,
          sorryAxCount := some 0, nonStdAxioms := some 2, note := some "native_decide declined" },
        { tierShort := "T4", library := "MD4Lean", revision := "31907cc18f", compiled := true,
          totalConsts := some 66582, ixeBytes := some 147101239,
          ixckPassed := some 56793, ixckTargets := some 56793, wholeArtifact100 := true,
          sorryAxCount := some 0, nonStdAxioms := some 0 },
        { tierShort := "T4", library := "LeanSha256", revision := "7258ccaa57", compiled := true,
          totalConsts := some 66246, ixeBytes := some 146761745,
          ixckPassed := some 56462, ixckTargets := some 56462, wholeArtifact100 := true,
          sorryAxCount := some 0, nonStdAxioms := some 0 } ]
    gpuMultiToolchain :=
      [ { library := "Init+Std", toolchain := "v4.34.1",
          sizeDesc := "248.5 MiB", shardsDesc := "3", constsCount := 99462,
          ixck32tS := some 48.1, lanesProveS := 395.0, fullProveS := some 950.0,
          shrinkTrS := 270.4, shrinkZkS := 364.8, starkTrKib := 406.8, starkZkKib := 464.6,
          elfVerifyMs := 52.54, costLanesTrUsd := some 3.06 },
        { library := "AlpogeJacobian", toolchain := "v4.32.0",
          sizeDesc := "2.20 GiB", shardsDesc := "27", constsCount := 671394,
          ixck32tS := some 305.0, lanesProveS := 1213.0, fullProveS := some 1797.0,
          shrinkTrS := 269.9, shrinkZkS := 364.4, starkTrKib := 405.0, starkZkKib := 462.7,
          elfVerifyMs := 51.92, costLanesTrUsd := some 6.83 },
        { library := "Mathlib", toolchain := "v4.34.1",
          sizeDesc := "2.24 GiB", shardsDesc := "31", constsCount := 684691,
          ixck32tS := some 313.1, lanesProveS := 1294.0, fullProveS := some 1856.0,
          shrinkTrS := 272.3, shrinkZkS := 367.6, starkTrKib := 401.8, starkZkKib := 466.5,
          elfVerifyMs := 52.15, costLanesTrUsd := some 7.21 },
        { library := "AnthropicISP", toolchain := "v4.34.1",
          sizeDesc := "2.25 GiB", shardsDesc := "27", constsCount := 685241,
          ixck32tS := some 316.0, lanesProveS := 1308.0, fullProveS := some 1869.0,
          shrinkTrS := 269.4, shrinkZkS := 362.7, starkTrKib := 401.5, starkZkKib := 467.4,
          elfVerifyMs := 52.26, costLanesTrUsd := some 7.26 },
        { library := "AnthropicVPneVNP", toolchain := "v4.33.1",
          sizeDesc := "2.29 GiB", shardsDesc := "28", constsCount := 687112,
          ixck32tS := some 315.0, lanesProveS := 1318.0, fullProveS := some 1880.0,
          shrinkTrS := 269.5, shrinkZkS := 361.4, starkTrKib := 407.5, starkZkKib := 465.2,
          elfVerifyMs := 52.13, costLanesTrUsd := some 7.31 },
        { library := "OpenAINavierStokes", toolchain := "v4.34-rc2",
          sizeDesc := "2.86 GiB", shardsDesc := "35", constsCount := 754963,
          ixck32tS := some 411.0, lanesProveS := 1602.0, fullProveS := some 2176.0,
          shrinkTrS := 270.5, shrinkZkS := 363.7, starkTrKib := 401.3, starkZkKib := 466.5,
          elfVerifyMs := 51.64, costLanesTrUsd := some 8.62 },
        { library := "AlpogeAnonAbc", toolchain := "v4.34.1",
          sizeDesc := "3.04 GiB", shardsDesc := "37", constsCount := 756878,
          ixck32tS := some 399.0, lanesProveS := 1783.0, fullProveS := some 2344.0,
          shrinkTrS := 271.2, shrinkZkS := 367.2, starkTrKib := 406.2, starkZkKib := 460.2,
          elfVerifyMs := 51.81, costLanesTrUsd := some 9.46 },
        { library := "AlpogeExoticS4", toolchain := "v4.33.1",
          sizeDesc := "3.76 GiB", shardsDesc := "45", constsCount := 765952,
          ixck32tS := some 482.0, lanesProveS := 1966.0, fullProveS := some 2546.0,
          shrinkTrS := 270.0, shrinkZkS := 362.9, starkTrKib := 402.5, starkZkKib := 463.7,
          elfVerifyMs := 51.70, costLanesTrUsd := some 10.29 },
        { library := "MinifiedGRH", toolchain := "v4.35.0",
          sizeDesc := "3.12 GiB", shardsDesc := "38", constsCount := 731045,
          ixck32tS := some 433.1, lanesProveS := 2295.0, fullProveS := some 2854.5,
          shrinkTrS := 269.4, shrinkZkS := 362.4, starkTrKib := 407.2, starkZkKib := 465.9,
          elfVerifyMs := 52.45, costLanesTrUsd := some 11.81 },
        { library := "AlpogeRiemannFull", toolchain := "v4.35.0",
          sizeDesc := "3.08 GiB", shardsDesc := "38", constsCount := 743749,
          ixck32tS := some 427.4, lanesProveS := 2450.0, fullProveS := some 3015.0,
          shrinkTrS := 268.9, shrinkZkS := 363.0, starkTrKib := 407.8, starkZkKib := 467.7,
          elfVerifyMs := 52.61, costLanesTrUsd := some 12.52 },
        { library := "AnthropicFLT", toolchain := "v4.33.1", singletonTail := true,
          sizeDesc := "16.84 GiB", shardsDesc := "278", constsCount := 1324453,
          ixck32tS := some 6502.0, lanesProveS := 14015.0, fullProveS := none,
          shrinkTrS := 268.5, shrinkZkS := 367.2, starkTrKib := 404.9, starkZkKib := 467.0,
          elfVerifyMs := 52.55, costLanesTrUsd := some 65.75 },
        { library := "TruthLib .ixc Catalog", toolchain := "v4.32..4.35", isCatalogFold := true,
          sizeDesc := "47.5 GB", shardsDesc := "11 joins", constsCount := 8649460,
          ixck32tS := none, lanesProveS := 242.3, fullProveS := none,
          shrinkTrS := 297.1, shrinkZkS := 393.0, starkTrKib := 409.3, starkZkKib := 466.5,
          elfVerifyMs := 51.89, costLanesTrUsd := some 2.48 } ] }

end IxPaper.Data
