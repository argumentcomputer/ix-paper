# Generated Ix 0.5 Paper Tables (`data/v05_manifest.json`)

- **Release Target:** `v0.5.0`
- **Manifest Status:** `placeholder`
- **Security Profile:** `v6`, `X^3 - X - 1`, 124b/123b ROM, 64.0b/61.7b QROM (84.0b BHT), 257 B margin <= 262 B

## Table 4: Multi-Hardware AWS EC2 Proving (`Init+Std` & `Mathlib`)

| Corpus | EC2 Instance | GPU Slice | Shards | Leaf+Aggr | 4-Hop Shrink | Total Wall | STARK / ZK | Verify (Lean / ELF) | Cost ($) |
|---|---|---|---:|---:|---:|---:|---|---|---:|
| Init+Std | `g7e.8xlarge` | 1x RTX PRO 6000 Blackwell (96 GB) | [TBD: v0.5 pin] | [TBD: v0.5 pin] | [TBD: v0.5 pin] | [TBD: v0.5 pin] | [TBD: v0.5 pin] / [TBD: v0.5 pin] | [TBD: v0.5 pin] / [TBD: v0.5 pin] | [TBD: v0.5 pin] |
| Init+Std | `g7e.24xlarge` | 4x RTX PRO 6000 Blackwell (384 GB) | [TBD: v0.5 pin] | [TBD: v0.5 pin] | [TBD: v0.5 pin] | [TBD: v0.5 pin] | [TBD: v0.5 pin] / [TBD: v0.5 pin] | [TBD: v0.5 pin] / [TBD: v0.5 pin] | [TBD: v0.5 pin] |
| Init+Std | `p5en.48xlarge` | 1x H200 (141 GB, 1/8 p5en.48xlarge) | [TBD: v0.5 pin] | [TBD: v0.5 pin] | [TBD: v0.5 pin] | [TBD: v0.5 pin] | [TBD: v0.5 pin] / [TBD: v0.5 pin] | [TBD: v0.5 pin] / [TBD: v0.5 pin] | [TBD: v0.5 pin] |
| Init+Std | `p5en.48xlarge` | 4x H200 (564 GB, 4/8 p5en.48xlarge) | [TBD: v0.5 pin] | [TBD: v0.5 pin] | [TBD: v0.5 pin] | [TBD: v0.5 pin] | [TBD: v0.5 pin] / [TBD: v0.5 pin] | [TBD: v0.5 pin] / [TBD: v0.5 pin] | [TBD: v0.5 pin] |
| Init+Std | `r8i.16xlarge` | CPU-only (64 vCPU) | [TBD: v0.5 pin] | [TBD: v0.5 pin] | [TBD: v0.5 pin] | [TBD: v0.5 pin] | [TBD: v0.5 pin] / [TBD: v0.5 pin] | [TBD: v0.5 pin] / [TBD: v0.5 pin] | [TBD: v0.5 pin] |
| Mathlib | `g7e.8xlarge` | 1x RTX PRO 6000 Blackwell (96 GB) | [TBD: v0.5 pin] | [TBD: v0.5 pin] | [TBD: v0.5 pin] | [TBD: v0.5 pin] | [TBD: v0.5 pin] / [TBD: v0.5 pin] | [TBD: v0.5 pin] / [TBD: v0.5 pin] | [TBD: v0.5 pin] |
| Mathlib | `g7e.24xlarge` | 4x RTX PRO 6000 Blackwell (384 GB) | [TBD: v0.5 pin] | [TBD: v0.5 pin] | [TBD: v0.5 pin] | [TBD: v0.5 pin] | [TBD: v0.5 pin] / [TBD: v0.5 pin] | [TBD: v0.5 pin] / [TBD: v0.5 pin] | [TBD: v0.5 pin] |
| Mathlib | `p5en.48xlarge` | 8x H200 (1.13 TB, full p5en.48xlarge) | [TBD: v0.5 pin] | [TBD: v0.5 pin] | [TBD: v0.5 pin] | [TBD: v0.5 pin] | [TBD: v0.5 pin] / [TBD: v0.5 pin] | [TBD: v0.5 pin] / [TBD: v0.5 pin] | [TBD: v0.5 pin] |

## Table 5: Flagship Frontier Proofs (`g7e.24xlarge` Only)

_`Margin` shows the depth-8 demonstration path (`257 B`, 256-theorem table `<= 262 B`); practical Merkle paths over unlimited environments (`d=32..64`) are `1--2 kB`._

| Workload | Toolchain | Source Scale | IxON Consts | IxCK 32c | Leaf+Aggr | 4-Hop | STARK / ZK | ELF Verify | Margin |
|---|---|---|---:|---:|---:|---:|---|---:|---:|
| Anthropic Fermat's Last Theorem | Lean v4.33.1 | 60,474 mods / 49.7 GB .olean | [TBD: v0.5 pin] | [TBD: v0.5 pin] | [TBD: v0.5 pin] | [TBD: v0.5 pin] | [TBD: v0.5 pin] / [TBD: v0.5 pin] | [TBD: v0.5 pin] | 257 B |
| Certified Statement Elaboration (ElabFLT) | Lean v4.33.1 | 252 B UTF-8 stmt -> 232 B IxON | [TBD: v0.5 pin] | [TBD: v0.5 pin] | [TBD: v0.5 pin] | [TBD: v0.5 pin] | [TBD: v0.5 pin] / [TBD: v0.5 pin] | [TBD: v0.5 pin] | 257 B |
| OpenAI NavierStokesAndEuler* | Lean v4.34.0-rc2 | 2,659 files / 58,510 LOC | [TBD: v0.5 pin] | [TBD: v0.5 pin] | [TBD: v0.5 pin] | [TBD: v0.5 pin] | [TBD: v0.5 pin] / [TBD: v0.5 pin] | [TBD: v0.5 pin] | 257 B |
| Full Alpoge Riemann (grh-lean)* | Lean v4.35.0 | 1,601 files / 590,005 LOC | [TBD: v0.5 pin] | [TBD: v0.5 pin] | [TBD: v0.5 pin] | [TBD: v0.5 pin] | [TBD: v0.5 pin] / [TBD: v0.5 pin] | [TBD: v0.5 pin] | 257 B |
| Minified GRH Closure* | Lean v4.35.0 | [TBD: v0.5 pin] | [TBD: v0.5 pin] | [TBD: v0.5 pin] | [TBD: v0.5 pin] | [TBD: v0.5 pin] | [TBD: v0.5 pin] / [TBD: v0.5 pin] | [TBD: v0.5 pin] | 257 B |

## Table 6: Headline `IxCC` Compiler Performance (34 Fixtures) & `OuterCompiled`

| Workload Suite | Fixtures | IxCC v0.5 (ms) | Ref Lean 4 | Ref CompCert | Ref CakeML | Ref OCaml | Ref Koka | Ref Rust | Ref Clang | Ref GCC |
|---|---:|---|---:|---:|---:|---:|---:|---:|---:|---:|
| Scalar loops & recursion | 9 | `placeholder` | 2.49x | 1.36x | 2.96x | 1.41x | — | 0.83x | 0.84x | 0.75x |
| Linked lists & FBIP reuse | 5 | `placeholder` | 2.24x | 1.25x | 2.95x | 4.02x | 1.19x | 1.21x | 1.14x | 1.04x |
| Trees & symbolic rewriting | 8 | `placeholder` | 1.26x | 1.52x | 1.64x | 1.06x | 1.01x | 1.50x | 1.05x | 0.88x |
| Unboxed arrays, crypto & verifier | 6 | `placeholder` | 0.63x | 0.27x | 1.88x | 0.38x | — | 0.13x | 0.13x | 0.14x |
| All certified RC workloads combined | 28 | `placeholder` | 1.62x | 1.03x | 2.30x | 1.29x | 1.15x | 0.79x | 0.69x | 0.62x |
| Pure bignums (IxMP vs. pure CakeML) | 6 | `placeholder` | — | — | 57.20x | — | — | — | — | — |
| Pure bignums (IxMP vs. GMP assembly peers) | 6 | `placeholder` | 0.22x | 0.16x | — | 0.19x | — | 0.15x | 0.15x | 0.15x |

## Table 7 / Appendix A: IxON Serialization & Hashing Formats

| Format | Alpha-Inv | Verified | Init+Std Raw (v0.5 / ref) | Init+Std zstd-19 (v0.5 / ref) | Mathlib Raw (v0.5 / ref) | Mathlib zstd-19 (v0.5 / ref) |
|---|:-:|:-:|---|---|---|---|
| IxON (.ixe v5) | Yes | Yes | [TBD] (ref: 122.7 MB) | [TBD] (ref: 38.1 MB) | [TBD] (ref: 1,195.5 MB) | [TBD] (ref: 443.7 MB) |
| Lean 4 .olean | No | No | [TBD] (ref: —) | [TBD] (ref: 139.6 MB) | [TBD] (ref: —) | [TBD] (ref: 929.8 MB) |
| lean4export (NDJSON 3.1) | No | No | [TBD] (ref: 622.4 MB) | [TBD] (ref: 69.5 MB) | [TBD] (ref: 6,342.7 MB) | [TBD] (ref: 675.0 MB) |
| HashMath Mode A (Full Shatter >33 B) | Yes | No | [TBD] (ref: 958.7 MB) | [TBD] (ref: 832.7 MB) | [TBD] (ref: 9,280.1 MB) | [TBD] (ref: —) |
| HashMath Mode B (DAG Shatter >33 B) | Yes | No | [TBD] (ref: 451.4 MB) | [TBD] (ref: 161.1 MB) | [TBD] (ref: 4,262.7 MB) | [TBD] (ref: 1,999.1 MB) |
