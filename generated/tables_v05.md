# Generated Ix 0.5 Paper Tables (`IxPaper/Manifest.lean`)

- **Release Target:** `v0.5.0`
- **Manifest Status:** `partial`
- **Security Profile:** `v6`, `X^3 - X - 1`, 124b/123b ROM (123.7b outer ZK), 128b full-cap / 133b guarded RBR, 64.0b direct / 61.5b full-cap QROM (84.0b BHT / 83.0b CMS), 257 B margin <= 262 B

## Table 4: Multi-Hardware AWS EC2 Proving (`Init+Std` & `Mathlib`)

| Corpus | EC2 Instance | GPU Slice | Shards | Leaf+Aggr | 4-Hop TR / ZK | Total Wall TR / ZK | STARK / ZK (KiB) | Verify (Rust ms / Dual s) | Cost ($) |
|---|---|---|---:|---:|---|---|---|---:|---:|
| Init+Std | `g7e.8xlarge` | 1x RTX PRO 6000 Blackwell (96 GB) | 3 | 859.1 s | 310.4 s / 441.4 s | 1,176.0 s / 1,307.0 s | 406.8 KiB / 469.5 KiB | 3.09 ms / 2.9 s | 1.72 |
| Init+Std | `g7e.24xlarge` | 4x RTX PRO 6000 Blackwell (384 GB) | 3 | 950.0 s | 270.4 s / 364.8 s | 1,220.4 s / 1,314.8 s | 406.8 KiB / 464.6 KiB | 3.7 ms / 52.5 ms | 5.62 |
| Init+Std | `p5en.48xlarge` | 1x H200 (141 GB, 1/8 p5en.48xlarge) | [TBD: v0.5 pin] | [TBD: v0.5 pin] | [TBD: v0.5 pin] | [TBD: v0.5 pin] | [TBD: v0.5 pin] / [TBD: v0.5 pin] | [TBD: v0.5 pin] / [TBD: v0.5 pin] | [TBD: v0.5 pin] |
| Init+Std | `p5en.48xlarge` | 4x H200 (564 GB, 4/8 p5en.48xlarge) | [TBD: v0.5 pin] | [TBD: v0.5 pin] | [TBD: v0.5 pin] | [TBD: v0.5 pin] | [TBD: v0.5 pin] / [TBD: v0.5 pin] | [TBD: v0.5 pin] / [TBD: v0.5 pin] | [TBD: v0.5 pin] |
| Init+Std | `r8i.16xlarge` | CPU-only (64 vCPU) | [TBD: v0.5 pin] | [TBD: v0.5 pin] | [TBD: v0.5 pin] | [TBD: v0.5 pin] | [TBD: v0.5 pin] / [TBD: v0.5 pin] | [TBD: v0.5 pin] / [TBD: v0.5 pin] | [TBD: v0.5 pin] |
| Mathlib | `g7e.8xlarge` | 1x RTX PRO 6000 Blackwell (96 GB) | 31 | 3,191.6 s | 310.7 s / 437.2 s | 3,615.0 s / 3,741.0 s | 401.8 KiB / 463.3 KiB | 3.06 ms / 2.9 s | 5.29 |
| Mathlib | `g7e.24xlarge` | 4x RTX PRO 6000 Blackwell (384 GB) | 31 | 1,856.0 s | 272.3 s / 367.6 s | 2,128.3 s / 2,223.6 s | 401.8 KiB / 466.5 KiB | 3.7 ms / 52.2 ms | 9.80 |
| Mathlib | `p5en.48xlarge` | 8x H200 (1.13 TB, full p5en.48xlarge) | [TBD: v0.5 pin] | [TBD: v0.5 pin] | [TBD: v0.5 pin] | [TBD: v0.5 pin] | [TBD: v0.5 pin] / [TBD: v0.5 pin] | [TBD: v0.5 pin] / [TBD: v0.5 pin] | [TBD: v0.5 pin] |

## Table 5: Flagship Frontier Proofs (`g7e.24xlarge` Only)

_`Margin` shows the depth-8 demonstration path (`257 B`, 256-theorem table `<= 262 B`; frozen over `AnthropicFLT` `FLT.fermatLastTheorem` at `R_8 = 5bec5c13...`); Figure 8 freezes a `2,032 B` (`< 2 KiB`) two-stage `TruthLib` `CatalogPath64` proof of `riemannHypothesis` (`AlpogeRiemannFull`, unrefereed) into the 12-library, 5-toolchain `.ixc` catalog root `0a9a2e01...` (practical single-tree Merkle paths at `d=32..64` are `1,028--2,056 B`). `AnthropicFLT` reports productive 4-GPU compute across 278 shards (`3h 53m 35s`, `$65.75` TR / `$66.21` ZK). `ElabFLT` (`IxonLite`) reports `138` (`1` target + `137` prelude) constants, `2.7 s` `ix elab --lite`, `135.7 s` `1x` GPU prove (`255.7 MiB` `ElabClaim`), and `408.8 s` `ix dev verify --allow-elab-claim`. `ELF Verify` applies to transparent `--stark` proofs only._

| Workload | Toolchain | Source Scale | Consts | IxCK / Elab | Prove | 4-Hop TR / ZK | STARK / ZK | ELF / Verify | Margin |
|---|---|---|---:|---:|---:|---|---|---:|---:|
| Anthropic Fermat's Last Theorem | Lean v4.33.1 | 60,474 mods / 49.7 GB .olean | 1,324,453 | 6,502.0 s | 14,015.0 s | 268.5 s / 367.2 s | 414.7 kB / 478.3 kB | 52.6 ms | 257 B |
| Statement Elaboration (ElabFLT) | Lean v4.33.1 | 252 B UTF-8 stmt -> 232 B IxON | 138 (1+137) | 2.7 s | 135.7 s | — | 255.7 MiB (ElabClaim) | 408.8 s (dev verify) | 257 B |
| OpenAI NavierStokesAndEuler* | Lean v4.34.0-rc2 | 2,659 files / 58,510 LOC | 754,963 | 411.0 s | 2,176.0 s | 270.5 s / 363.7 s | 410.9 kB / 477.7 kB | 51.6 ms | 257 B |
| Full Alpoge Riemann (grh-lean)* | Lean v4.35.0 | 1,601 files / 590,005 LOC | 743,749 | 427.4 s | 3,015.0 s | 268.9 s / 363.0 s | 417.6 kB / 478.9 kB | 52.6 ms | 257 B |
| Compact GRH (grh-compact)* | Lean v4.35.0 | 796 files / 112,854 LOC | 731,045 | 433.1 s | 2,854.5 s | 269.4 s / 362.4 s | 416.9 kB / 477.1 kB | 52.5 ms | 257 B |

## Table 6: Headline `IxCC` Compiler Performance (`ixcc-rc-opt / peer`, `< 1.00x` = faster, lower is better)

| Workload Suite | Fixtures | IxCC v0.5 (ms) | Lean 4 | CompCert | CakeML | OCaml | OxCaml | Koka | Rust | Clang | GCC |
|---|---:|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| Scalar loops & recursion | 9 | 6.03 ms | 0.31x | 0.64x | 0.33x | 0.62x | 0.62x | — | 1.04x | 0.99x | 1.16x |
| Linked lists & FBIP reuse | 5 | 851.54 ms | 0.60x | 1.06x | 0.54x | 0.35x | 0.62x | 1.21x | 1.03x | 1.15x | 1.18x |
| Trees & symbolic rewriting | 8 | 817.35 ms | 1.20x | 1.01x | 0.74x | 1.10x | 1.27x | 0.95x | 0.84x | 1.15x | 1.31x |
| Unboxed arrays, crypto & verifier | 6 | 297.48 ms | 1.00x | 2.38x | 0.37x | 1.71x | 1.78x | — | 4.78x | 4.91x | 4.51x |
| All certified RC workloads combined | 28 | 136.81 ms | 0.66x | 1.06x | 0.46x | 0.82x | 0.96x | 1.09x | 1.37x | 1.52x | 1.63x |
| Arbitrary-precision Nat (Mode 0x03 NatLib vs. CakeML) | 6 | 535.34 ms | — | — | 0.07x | — | — | — | — | — | — |
| Arbitrary-precision Nat (Mode 0x03 NatLib vs. GMP assembly) | 6 | 535.34 ms | 6.84x | 8.92x | — | 7.47x | 7.51x | — | 8.94x | 8.94x | 8.95x |

## Table 7 / Appendix A: IxON Serialization & Hashing Formats

| Format | Alpha-Inv | Verified | Init+Std Raw (v0.5 / ref) | Init+Std zstd-19 (v0.5 / ref) | Mathlib Raw (v0.5 / ref) | Mathlib zstd-19 (v0.5 / ref) |
|---|:-:|:-:|---|---|---|---|
| IxON (.ixe v5) | Yes | Yes | 260.6 MB (ref: 122.7 MB) | 111.8 MB (ref: 38.1 MB) | 2,410.1 MB (ref: 1,195.5 MB) | 1,160.1 MB (ref: 443.7 MB) |
| Lean 4 .olean | No | No | 677.9 MB (ref: —) | 167.1 MB (ref: 139.6 MB) | 5,624.7 MB (ref: —) | 1,437.1 MB (ref: 929.8 MB) |
| lean4export (NDJSON 3.1) | No | No | 596.7 MB (ref: 622.4 MB) | 66.4 MB (ref: 69.5 MB) | 6,184.4 MB (ref: 6,342.7 MB) | 655.9 MB (ref: 675.0 MB) |
| HashMath Mode A (Full Shatter >33 B) | Yes | No | 942.8 MB (ref: 958.7 MB) | 820.6 MB (ref: 832.7 MB) | 9,232.5 MB (ref: 9,280.1 MB) | 8,427.6 MB (ref: —) |
| HashMath Mode B (DAG Shatter >33 B) | Yes | No | 443.1 MB (ref: 451.4 MB) | 178.3 MB (ref: 161.1 MB) | 4,283.2 MB (ref: 4,262.7 MB) | 2,075.9 MB (ref: 1,999.1 MB) |

## Appendix C.4a: Multi-Toolchain GPU Proving (11 Timed Libraries) & `TruthLib` `.ixc` Catalog Fold (`g7e.24xlarge`)

| Corpus | Toolchain | `.ixe` | Shards | Consts | 32t IxCK | `[lanes]` Prove | Full Wall | 4-Hop TR/ZK | STARK TR/ZK (KiB) | ELF (ms) | Cost ($) |
|---|---|---:|---:|---:|---:|---:|---:|---|---|---:|---:|
| Init+Std | `v4.34.1` | 248.5 MiB | 3 | 99,462 | 48.1 s | 395.0 s | 950.0 s | 270.4 / 364.8 s | 406.8 / 464.6 | 52.54 | $3.06 |
| AlpogeJacobian | `v4.32.0` | 2.20 GiB | 27 | 671,394 | 305.0 s | 1,213.0 s | 1,797.0 s | 269.9 / 364.4 s | 405.0 / 462.7 | 51.92 | $6.83 |
| Mathlib | `v4.34.1` | 2.24 GiB | 31 | 684,691 | 313.1 s | 1,294.0 s | 1,856.0 s | 272.3 / 367.6 s | 401.8 / 466.5 | 52.15 | $7.21 |
| AnthropicISP | `v4.34.1` | 2.25 GiB | 27 | 685,241 | 316.0 s | 1,308.0 s | 1,869.0 s | 269.4 / 362.7 s | 401.5 / 467.4 | 52.26 | $7.26 |
| AnthropicVPneVNP | `v4.33.1` | 2.29 GiB | 28 | 687,112 | 315.0 s | 1,318.0 s | 1,880.0 s | 269.5 / 361.4 s | 407.5 / 465.2 | 52.13 | $7.31 |
| OpenAINavierStokes | `v4.34-rc2` | 2.86 GiB | 35 | 754,963 | 411.0 s | 1,602.0 s | 2,176.0 s | 270.5 / 363.7 s | 401.3 / 466.5 | 51.64 | $8.62 |
| AlpogeAnonAbc | `v4.34.1` | 3.04 GiB | 37 | 756,878 | 399.0 s | 1,783.0 s | 2,344.0 s | 271.2 / 367.2 s | 406.2 / 460.2 | 51.81 | $9.46 |
| AlpogeExoticS4 | `v4.33.1` | 3.76 GiB | 45 | 765,952 | 482.0 s | 1,966.0 s | 2,546.0 s | 270.0 / 362.9 s | 402.5 / 463.7 | 51.70 | $10.29 |
| MinifiedGRH | `v4.35.0` | 3.12 GiB | 38 | 731,045 | 433.1 s | 2,295.0 s | 2,854.5 s | 269.4 / 362.4 s | 407.2 / 465.9 | 52.45 | $11.81 |
| AlpogeRiemannFull | `v4.35.0` | 3.08 GiB | 38 | 743,749 | 427.4 s | 2,450.0 s | 3,015.0 s | 268.9 / 363.0 s | 407.8 / 467.7 | 52.61 | $12.52 |
| AnthropicFLT | `v4.33.1` | 16.84 GiB | 278 | 1,324,453 | 6,502.0 s | 14,015.0 s | — | 268.5 / 367.2 s | 404.9 / 467.0 | 52.55 | $65.75 |
| TruthLib .ixc Catalog | `v4.32..4.35` | 47.5 GB | 11 joins | 8,649,460 | 123.0 s (assemble) | 242.3 s | — | 297.1 / 393.0 s | 409.3 / 466.5 | 51.89 | $2.48 |

## Appendix C.4b: Per-Package `TruthLib` 29-Library `v4.34.1` Ecosystem Completeness Cohort

| Tier | Package | Pinned Rev | Unique Consts | `.ixe` (MB) | 32t IxCK Pass / Targets (%) | Whole 100% | `sorryAx` / Non-Std Ax |
|---|---|---|---:|---:|---:|:-:|---:|
| T1 | Init+Std | `v4.34.1` | 100,399 | 260.6 | 99,462 / 99,462 (100.00%) | **Yes** | 0 / 0 |
| T1 | Mathlib | `d13f23b723` | 689,237 | 2,410.1 | 682,679 / 682,884 (99.97%) | No | 0 / 0 |
| T2 | Batteries | `f2effa3d80` | 137,170 | 269.1 | 116,479 / 116,564 (99.93%) | No | 0 / 0 |
| T2 | Aesop | `355695d523` | 129,143 | 247.5 | 109,808 / 109,951 (99.87%) | No | 0 / 0 |
| T2 | ImportGraph | `e928b72544` | 125,057 | 241.2 | 106,031 / 106,073 (99.96%) | No | 0 / 0 |
| T2 | ProofWidgets | `106ff4fafc` | 121,212 | 237.7 | 103,251 / 103,293 (99.96%) | No | 0 / 0 |
| T2 | Plausible | `118aa17ee8` | 110,000 | 221.6 | 94,248 / 94,290 (99.96%) | No | 0 / 0 |
| T2 | Qq | `6a489d9af5` | 105,251 | 213.2 | 90,362 / 90,404 (99.95%) | No | 0 / 0 |
| T2 | Cli | `e92c9f15fd` | 84,296 | 187.0 | 70,195 / 70,195 (100.00%) | **Yes** | 0 / 0 |
| T3 | FLT | `4342055774` | 792,905 | 2,479.1 | 690,696 / 691,088 (99.94%) | No | 37 / 3 |
| T3 | PrimeNumberTheoremAnd | `385152bd28` | 561,034 | 1,491.5 | 481,403 / 481,615 (99.96%) | No | 0 / 0 |
| T3 | LeanCert | `7f91b6eb35` | 556,826 | 1,399.0 | 477,128 / 477,340 (99.96%) | No | 0 / 0 |
| T3 | LeanMachineLearning | `fece64026d` | 455,817 | 1,124.7 | 393,204 / 393,409 (99.95%) | No | 0 / 0 |
| T3 | Toric | `fbb48d0e50` | 440,010 | 1,038.1 | 384,454 / 384,677 (99.94%) | No | 6 / 0 |
| T3 | Apportionmentlib | `34e0fb3042` | 437,757 | 1,014.0 | 380,381 / 380,586 (99.95%) | No | 0 / 0 |
| T3 | Statlib | `834653e7ca` | 434,037 | 1,049.7 | 373,830 / 374,035 (99.95%) | No | 0 / 0 |
| T3 | GibbsMeasure | `b77bbc8857` | 427,174 | 1,021.6 | 368,063 / 368,284 (99.94%) | No | 7 / 0 |
| T3 | Carleson | `v4.35.0-rc4` | — | — | Skipped (upstream targets v4.35.0-rc4) | — | — |
| T3 | PrimeGapsLib | `v4.33.0-rc1` | — | — | Skipped (upstream targets v4.33.0-rc1) | — | — |
| T4 | Pacioli | `9fa4ff3631` | 208,750 | 393.3 | 175,797 / 176,002 (99.88%) | No | 0 / 0 |
| T4 | Parser | `e2c2439d75` | 158,791 | 315.6 | 134,079 / 134,164 (99.94%) | No | 0 / 0 |
| T4 | SQLite | `f9cdb9eacb` | 132,144 | 267.4 | 111,850 / 111,892 (99.96%) | No | 0 / 0 |
| T4 | LeanSearchClient | `ddf04cf394` | 115,643 | 225.4 | 98,670 / 98,712 (99.96%) | No | 0 / 0 |
| T4 | LSpec | `d8eb3e0d9a` | 110,534 | 222.6 | 94,608 / 94,650 (99.96%) | No | 0 / 0 |
| T4 | VerilLean | `18acff7b33` | 70,633 | 153.1 | 60,463 / 60,463 (100.00%) | **Yes** | 0 / 0 |
| T4 | YulSemantics | `d557aacbf4` | 68,667 | 161.6 | 58,698 / 58,698 (100.00%) | **Yes** | 0 / 0 |
| T4 | Quantum4Lean | `0a4ec3a764` | 67,619 | 148.4 | 57,607 / 57,630 (99.96%) | No | 0 / 2 |
| T4 | MD4Lean | `31907cc18f` | 66,582 | 147.1 | 56,793 / 56,793 (100.00%) | **Yes** | 0 / 0 |
| T4 | LeanSha256 | `7258ccaa57` | 66,246 | 146.8 | 56,462 / 56,462 (100.00%) | **Yes** | 0 / 0 |
