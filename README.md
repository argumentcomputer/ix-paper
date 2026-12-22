# Ix research paper

**Ix: But It Does Fit in the Margin!**\
**Argument-Carrying Code with Certified zkSTARK Compilation**

J.C. Burnham, G.A. Barreto, A.L. Paulino, S.B. Burnham

This repository is the drafting home for the Release 0.5 Ix research paper
(archival preprint and companion paper outlines). Numeric macros, tables, and
scannable margin QR codes are generated deterministically from typed Lean 4 data
in [IxPaper/Manifest.lean](IxPaper/Manifest.lean).

Start with [paper.tex](paper.tex), [outline.md](outline.md), and
[claims.md](claims.md).

## Release 0.5 Pin Status

- **Pinned repositories:** `ix` @ `f3530f17a7` (identical runtime, kernel, compiler, circuit, key, ELF, and closure-manifest tree to benchmark snapshot `c4a3bcaaef`),
  `CertiFRI` @ `64a17ec8` (including consolidated `multi-stark/`),
  `Blake3.lean` @ `3f8b8056`, and `soundcalc` @ `aa65454`.
- **Assurance manifests:** All 10 SHA-256 definitional closure manifests in
  `ix@f3530f17a7` match their pinned Lean digests bit-for-bit with zero
  `sorry`, zero `Lean.ofReduceBool`/`Lean.trustCompiler`, and zero custom
  axioms (`[propext, Classical.choice, Quot.sound]` only;
  `CompiledIxVMClosureManifest`: 466 roots / 61,429 constants, SHA-256 prefix
  `7f092388e653`).
- **Measurements & scope:** Completed 1× RTX PRO 6000 Blackwell (96 GiB VRAM)
  4-hop blowup-32 (`lb=5`) runs for `Init+Std` and `Mathlib` (`IxVM-A` and
  `IxVM-C`), dedicated `r8i.16xlarge` Lean Kernel Arena (`ixck-native` and
  direct-`.ixe` `ixck`) and complete 34/34 Mode-`0x03` `IxCC` (including all
  6/6 grounded `NatLib` bignums) / `IxMP` / 6/6 grounded `ThreadShell` /
  `40–50 ms` static verifier ELF benchmarks, and
  end-to-end certified statement elaboration (`ElabClaim`/`ElabFLT`, 4
  `VerifyParams`-ABI frontend circuits) are recorded alongside remaining
  multi-hardware, frontier, and `TruthLib` release-pin placeholders in
  [IxPaper/Manifest.lean](IxPaper/Manifest.lean).

## Layout

| Path | Purpose |
|---|---|
| [paper.tex](paper.tex) | Complete Release 0.5 manuscript: abstract, Page-1 margin QR, sections, references, and Appendices A–C |
| [outline.md](outline.md) | Authoritative Release 0.5 outline, section budgets, and drafting plan |
| [claims.md](claims.md) | Claim-to-evidence ledger (`C01`–`C17`) anchored to `ix@f3530f17a7`, `CertiFRI@64a17ec8`, and `IxPaper/Manifest.lean` |
| [IxPaper/Schema.lean](IxPaper/Schema.lean), [IxPaper/Manifest.lean](IxPaper/Manifest.lean) | Strongly typed Lean 4.34.1 measurement/QR schema, compile-time invariant guards, and manifest data (`IxPaper/Data/*.lean`) |
| [generated/](generated/) | Deterministic LaTeX macros (`numbers_v05.tex`), tables (`tab_*.tex`), and vector QR codes (`qr_*.pdf`) |
| [figures/](figures/README.md) | Vector TikZ/PGF architectural and proof-stack figures |
| [references.bib](references.bib) | Unified BibTeX bibliography |
| [literature.md](literature.md) | Claim-to-citation map, prior-work positioning, and attribution guardrails |
| [scripts/GenPaperAssets.lean](scripts/GenPaperAssets.lean) | Pure Lean 4 manifest validator, BLAKE3/QR PDF generator, and LaTeX table/macro emitter (`lake exe gen-paper-assets`) |
| [scripts/CheckPaperGuards.lean](scripts/CheckPaperGuards.lean) | Pure Lean 4 consistency, Appendix C theorem-grounding, BibTeX, claims, and privacy checker (`lake exe check-paper-guards`) |
| `outline_*.md`, [ixde.md](ixde.md) | Companion paper outlines (`IxCK`, `IxCC`, `CertiFRI`, `IxPL`, `TruthLib`, `Valus`) and `IxDE` spec |

## Building

The default Nix package builds the paper reproducibly into `result/paper.pdf`:

```sh
nix build
nix flake check
```

While editing untracked files, use `path:.`:

```sh
nix build path:.
```

For interactive editing with rebuild-on-save:

```sh
nix develop
latexmk -pdf -pvc paper.tex
```

To validate the Lean 4 manifest, regenerate `generated/`, and run the guard suite
(inside `nix develop` if `lake` is not on your ambient `PATH`):

```sh
lake exe gen-paper-assets --check
lake exe gen-paper-assets --out-dir generated
lake exe check-paper-guards --repos <path-to-ix> <path-to-certifri> --verbose
```

The preprint uses the standard LaTeX `article` class in a single-column,
11-point layout with a centered 6-inch by 9-inch text block on US Letter paper.
References and appendices follow the main body; the `page:main-end` label in
`paper.aux` records the main-text page count.
