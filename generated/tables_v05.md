# Generated Ix 0.5 Paper Tables (`IxPaper/Manifest.lean`)

- **Release Target:** `v0.5.0`
- **Manifest Status:** `partial`
- **Security Profile:** `v6`, `X^3 - X - 1`, 124b/123b ROM (123.7b outer ZK), 128b full-cap / 133b guarded RBR, 64.0b direct / 61.5b full-cap QROM (84.0b BHT / 83.0b CMS), 257 B margin <= 262 B

## Table 4: Multi-Hardware AWS EC2 Proving (`Init+Std` & `Mathlib`)

| Corpus | EC2 Instance | GPU Slice | Shards | Leaf+Aggr | 4-Hop TR / ZK | Total Wall TR / ZK | STARK / ZK (KiB) | Verify (Rust ms / Dual s) | Cost ($) |
|---|---|---|---:|---:|---|---|---|---:|---:|
| Init+Std | `g7e.8xlarge` | 1x RTX PRO 6000 Blackwell (96 GB) | 3 | 859.1 s | 309.5 s / 440.8 s | 1,175.0 s / 1,307.0 s | 406.8 KiB / 468.3 KiB | 3.07 ms / 2.9 s | 1.72 |
| Init+Std | `g7e.24xlarge` | 4x RTX PRO 6000 Blackwell (384 GB) | [TBD: v0.5 pin] | [TBD: v0.5 pin] | [TBD: v0.5 pin] | [TBD: v0.5 pin] | [TBD: v0.5 pin] / [TBD: v0.5 pin] | [TBD: v0.5 pin] / [TBD: v0.5 pin] | [TBD: v0.5 pin] |
| Init+Std | `p5en.48xlarge` | 1x H200 (141 GB, 1/8 p5en.48xlarge) | [TBD: v0.5 pin] | [TBD: v0.5 pin] | [TBD: v0.5 pin] | [TBD: v0.5 pin] | [TBD: v0.5 pin] / [TBD: v0.5 pin] | [TBD: v0.5 pin] / [TBD: v0.5 pin] | [TBD: v0.5 pin] |
| Init+Std | `p5en.48xlarge` | 4x H200 (564 GB, 4/8 p5en.48xlarge) | [TBD: v0.5 pin] | [TBD: v0.5 pin] | [TBD: v0.5 pin] | [TBD: v0.5 pin] | [TBD: v0.5 pin] / [TBD: v0.5 pin] | [TBD: v0.5 pin] / [TBD: v0.5 pin] | [TBD: v0.5 pin] |
| Init+Std | `r8i.16xlarge` | CPU-only (64 vCPU) | [TBD: v0.5 pin] | [TBD: v0.5 pin] | [TBD: v0.5 pin] | [TBD: v0.5 pin] | [TBD: v0.5 pin] / [TBD: v0.5 pin] | [TBD: v0.5 pin] / [TBD: v0.5 pin] | [TBD: v0.5 pin] |
| Mathlib | `g7e.8xlarge` | 1x RTX PRO 6000 Blackwell (96 GB) | 31 | 3,191.6 s | 310.7 s / 439.9 s | 3,615.0 s / 3,744.0 s | 401.8 KiB / 466.4 KiB | 3.09 ms / 2.8 s | 5.29 |
| Mathlib | `g7e.24xlarge` | 4x RTX PRO 6000 Blackwell (384 GB) | [TBD: v0.5 pin] | [TBD: v0.5 pin] | [TBD: v0.5 pin] | [TBD: v0.5 pin] | [TBD: v0.5 pin] / [TBD: v0.5 pin] | [TBD: v0.5 pin] / [TBD: v0.5 pin] | [TBD: v0.5 pin] |
| Mathlib | `p5en.48xlarge` | 8x H200 (1.13 TB, full p5en.48xlarge) | [TBD: v0.5 pin] | [TBD: v0.5 pin] | [TBD: v0.5 pin] | [TBD: v0.5 pin] | [TBD: v0.5 pin] / [TBD: v0.5 pin] | [TBD: v0.5 pin] / [TBD: v0.5 pin] | [TBD: v0.5 pin] |

## Table 5: Flagship Frontier Proofs (`g7e.24xlarge` Only)

_`Margin` shows the depth-8 demonstration path (`257 B`, 256-theorem table `<= 262 B`); practical Merkle paths over unlimited environments (`d=32..64`) are `1--2 KiB`. `ElabFLT` (`IxonLite`) is certified over link-gate certificates across the 4 `VerifyParams`-ABI frontend circuits (`0xE8 0x0B` / `0xF8 0x02`, `ix dev verify --elab-proof`). `ELF Verify` applies to transparent `--stark` proofs only._

| Workload | Toolchain | Source Scale | IxON Consts | IxCK 32c | Leaf+Aggr | 4-Hop | STARK / ZK | ELF Verify | Margin |
|---|---|---|---:|---:|---:|---:|---|---:|---:|
| Anthropic Fermat's Last Theorem | Lean v4.33.1 | 60,474 mods / 49.7 GB .olean | [TBD: v0.5 pin] | [TBD: v0.5 pin] | [TBD: v0.5 pin] | [TBD: v0.5 pin] | [TBD: v0.5 pin] / [TBD: v0.5 pin] | [TBD: v0.5 pin] | 257 B |
| Statement Elaboration (ElabFLT) | Lean v4.33.1 | 252 B UTF-8 stmt -> 232 B IxON | 138 | [TBD: v0.5 pin] | [TBD: v0.5 pin] | [TBD: v0.5 pin] | [TBD: v0.5 pin] / [TBD: v0.5 pin] | [TBD: v0.5 pin] | 257 B |
| OpenAI NavierStokesAndEuler* | Lean v4.34.0-rc2 | 2,659 files / 58,510 LOC | [TBD: v0.5 pin] | [TBD: v0.5 pin] | [TBD: v0.5 pin] | [TBD: v0.5 pin] | [TBD: v0.5 pin] / [TBD: v0.5 pin] | [TBD: v0.5 pin] | 257 B |
| Full Alpoge Riemann (grh-lean)* | Lean v4.35.0 | 1,601 files / 590,005 LOC | [TBD: v0.5 pin] | [TBD: v0.5 pin] | [TBD: v0.5 pin] | [TBD: v0.5 pin] | [TBD: v0.5 pin] / [TBD: v0.5 pin] | [TBD: v0.5 pin] | 257 B |
| Compact GRH (grh-compact)* | Lean v4.35.0 | 796 files / 112,854 LOC | [TBD: v0.5 pin] | [TBD: v0.5 pin] | [TBD: v0.5 pin] | [TBD: v0.5 pin] | [TBD: v0.5 pin] / [TBD: v0.5 pin] | [TBD: v0.5 pin] | 257 B |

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
