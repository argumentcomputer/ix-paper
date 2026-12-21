# Generated Ix 0.5 Paper Tables (`IxPaper/Manifest.lean`)

- **Release Target:** `v0.5.0`
- **Manifest Status:** `partial`
- **Security Profile:** `v6`, `X^3 - X - 1`, 124b/123b ROM (123.7b outer ZK), 128b full-cap / 133b guarded RBR, 64.0b direct / 61.5b full-cap QROM (84.0b BHT / 83.0b CMS), 257 B margin <= 262 B

## Table 4: Multi-Hardware AWS EC2 Proving (`Init+Std` & `Mathlib`)

| Corpus | EC2 Instance | GPU Slice | Shards | Leaf+Aggr | 4-Hop TR / ZK | Total Wall TR / ZK | STARK / ZK (KiB) | Verify (Rust ms / Dual s) | Cost ($) |
|---|---|---|---:|---:|---|---|---|---:|---:|
| Init+Std | `g7e.8xlarge` | 1x RTX PRO 6000 Blackwell (96 GB) | 3 | 517.7 s | 263.5 s / 378.3 s | 788.0 s / 903.0 s | 407.1 KiB / 470.8 KiB | 3.72 ms / 3.5 s | [TBD: v0.5 pin] |
| Init+Std | `g7e.24xlarge` | 4x RTX PRO 6000 Blackwell (384 GB) | [TBD: v0.5 pin] | [TBD: v0.5 pin] | [TBD: v0.5 pin] | [TBD: v0.5 pin] | [TBD: v0.5 pin] / [TBD: v0.5 pin] | [TBD: v0.5 pin] / [TBD: v0.5 pin] | [TBD: v0.5 pin] |
| Init+Std | `p5en.48xlarge` | 1x H200 (141 GB, 1/8 p5en.48xlarge) | [TBD: v0.5 pin] | [TBD: v0.5 pin] | [TBD: v0.5 pin] | [TBD: v0.5 pin] | [TBD: v0.5 pin] / [TBD: v0.5 pin] | [TBD: v0.5 pin] / [TBD: v0.5 pin] | [TBD: v0.5 pin] |
| Init+Std | `p5en.48xlarge` | 4x H200 (564 GB, 4/8 p5en.48xlarge) | [TBD: v0.5 pin] | [TBD: v0.5 pin] | [TBD: v0.5 pin] | [TBD: v0.5 pin] | [TBD: v0.5 pin] / [TBD: v0.5 pin] | [TBD: v0.5 pin] / [TBD: v0.5 pin] | [TBD: v0.5 pin] |
| Init+Std | `r8i.16xlarge` | CPU-only (64 vCPU) | [TBD: v0.5 pin] | [TBD: v0.5 pin] | [TBD: v0.5 pin] | [TBD: v0.5 pin] | [TBD: v0.5 pin] / [TBD: v0.5 pin] | [TBD: v0.5 pin] / [TBD: v0.5 pin] | [TBD: v0.5 pin] |
| Mathlib | `g7e.8xlarge` | 1x RTX PRO 6000 Blackwell (96 GB) | 31 | 3,307.7 s | 264.5 s / 377.3 s | 3,649.0 s / 3,762.0 s | 404.3 KiB / 467.7 KiB | 3.73 ms / 3.5 s | [TBD: v0.5 pin] |
| Mathlib | `g7e.24xlarge` | 4x RTX PRO 6000 Blackwell (384 GB) | [TBD: v0.5 pin] | [TBD: v0.5 pin] | [TBD: v0.5 pin] | [TBD: v0.5 pin] | [TBD: v0.5 pin] / [TBD: v0.5 pin] | [TBD: v0.5 pin] / [TBD: v0.5 pin] | [TBD: v0.5 pin] |
| Mathlib | `p5en.48xlarge` | 8x H200 (1.13 TB, full p5en.48xlarge) | [TBD: v0.5 pin] | [TBD: v0.5 pin] | [TBD: v0.5 pin] | [TBD: v0.5 pin] | [TBD: v0.5 pin] / [TBD: v0.5 pin] | [TBD: v0.5 pin] / [TBD: v0.5 pin] | [TBD: v0.5 pin] |

## Table 5: Flagship Frontier Proofs (`g7e.24xlarge` Only)

_`Margin` shows the depth-8 demonstration path (`257 B`, 256-theorem table `<= 262 B`); practical Merkle paths over unlimited environments (`d=32..64`) are `1--2 KiB`. `ElabFLT` (`IxonLite`) is certified over link-gate certificates across the 4 `VerifyParams`-ABI frontend circuits (`0xE8 0x0B` / `0xF8 0x02`, `ix dev verify --elab-proof`). `ELF Verify` applies to transparent `--stark` proofs only._

| Workload | Toolchain | Source Scale | IxON Consts | IxCK 32c | Leaf+Aggr | 4-Hop | STARK / ZK | ELF Verify | Margin |
|---|---|---|---:|---:|---:|---:|---|---:|---:|
| Anthropic Fermat's Last Theorem | Lean v4.33.1 | 60,474 mods / 49.7 GB .olean | [TBD: v0.5 pin] | [TBD: v0.5 pin] | [TBD: v0.5 pin] | [TBD: v0.5 pin] | [TBD: v0.5 pin] / [TBD: v0.5 pin] | [TBD: v0.5 pin] | 257 B |
| Statement Elaboration (ElabFLT) | Lean v4.33.1 | 252 B UTF-8 stmt -> 232 B IxON | [TBD: v0.5 pin] | [TBD: v0.5 pin] | [TBD: v0.5 pin] | [TBD: v0.5 pin] | [TBD: v0.5 pin] / [TBD: v0.5 pin] | [TBD: v0.5 pin] | 257 B |
| OpenAI NavierStokesAndEuler* | Lean v4.34.0-rc2 | 2,659 files / 58,510 LOC | [TBD: v0.5 pin] | [TBD: v0.5 pin] | [TBD: v0.5 pin] | [TBD: v0.5 pin] | [TBD: v0.5 pin] / [TBD: v0.5 pin] | [TBD: v0.5 pin] | 257 B |
| Full Alpoge Riemann (grh-lean)* | Lean v4.35.0 | 1,601 files / 590,005 LOC | [TBD: v0.5 pin] | [TBD: v0.5 pin] | [TBD: v0.5 pin] | [TBD: v0.5 pin] | [TBD: v0.5 pin] / [TBD: v0.5 pin] | [TBD: v0.5 pin] | 257 B |
| Minified GRH Closure* | Lean v4.35.0 | [TBD: v0.5 pin] | [TBD: v0.5 pin] | [TBD: v0.5 pin] | [TBD: v0.5 pin] | [TBD: v0.5 pin] | [TBD: v0.5 pin] / [TBD: v0.5 pin] | [TBD: v0.5 pin] | 257 B |

## Table 6: Headline `IxCC` Compiler Performance (`ixcc-rc-opt / peer`, `< 1.00x` = faster, lower is better)

| Workload Suite | Fixtures | IxCC v0.5 (ms) | Lean 4 | CompCert | CakeML | OCaml | OxCaml | Koka | Rust | Clang | GCC |
|---|---:|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| Scalar loops & recursion | 9 | 5.72 ms | 0.30x | 0.60x | 0.31x | 0.59x | 0.59x | — | 1.00x | 0.94x | 1.11x |
| Linked lists & FBIP reuse | 5 | 650.22 ms | 0.47x | 0.80x | 0.41x | 0.27x | 0.48x | 1.15x | 0.78x | 0.88x | 0.89x |
| Trees & symbolic rewriting | 8 | 749.25 ms | 1.09x | 0.87x | 0.68x | 1.00x | 1.16x | 1.34x | 0.77x | 1.05x | 1.20x |
| Unboxed arrays, crypto & verifier | 6 | 156.61 ms | 0.52x | 1.25x | 0.19x | 0.90x | 0.93x | — | 2.50x | 2.57x | 2.36x |
| All certified RC workloads combined | 28 | 163.68 ms | 0.53x | 0.81x | 0.39x | 0.65x | 0.77x | 1.05x | 1.08x | 1.22x | 1.33x |
| Pure bignums (Mode 0x03 --nat-cells vs. pure CakeML; directional ref.) | 6 | [TBD: v0.5] | — | — | 0.02x | — | — | — | — | — | — |
| Pure bignums (Mode 0x03 --nat-cells vs. GMP assembly peers; directional ref.) | 6 | [TBD: v0.5] | 4.55x | 6.25x | — | 5.26x | — | — | 6.67x | 6.67x | 6.67x |

## Table 7 / Appendix A: IxON Serialization & Hashing Formats

| Format | Alpha-Inv | Verified | Init+Std Raw (v0.5 / ref) | Init+Std zstd-19 (v0.5 / ref) | Mathlib Raw (v0.5 / ref) | Mathlib zstd-19 (v0.5 / ref) |
|---|:-:|:-:|---|---|---|---|
| IxON (.ixe v5) | Yes | Yes | 260.6 MB (ref: 122.7 MB) | [TBD] (ref: 38.1 MB) | 2,405.2 MB (ref: 1,195.5 MB) | [TBD] (ref: 443.7 MB) |
| Lean 4 .olean | No | No | [TBD] (ref: —) | [TBD] (ref: 139.6 MB) | [TBD] (ref: —) | [TBD] (ref: 929.8 MB) |
| lean4export (NDJSON 3.1) | No | No | [TBD] (ref: 622.4 MB) | [TBD] (ref: 69.5 MB) | [TBD] (ref: 6,342.7 MB) | [TBD] (ref: 675.0 MB) |
| HashMath Mode A (Full Shatter >33 B) | Yes | No | [TBD] (ref: 958.7 MB) | [TBD] (ref: 832.7 MB) | [TBD] (ref: 9,280.1 MB) | [TBD] (ref: —) |
| HashMath Mode B (DAG Shatter >33 B) | Yes | No | [TBD] (ref: 451.4 MB) | [TBD] (ref: 161.1 MB) | [TBD] (ref: 4,262.7 MB) | [TBD] (ref: 1,999.1 MB) |
