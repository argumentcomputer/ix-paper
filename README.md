# Ix research paper

**Ix: But It Does Fit in the Margin!**\
**Argument-Carrying Code with Certified zkSTARK Compilation**

J.C. Burnham, G.A. Barreto, A.L. Paulino, S.B. Burnham

**[Read the Paper (`ix_paper.pdf`)](https://github.com/argumentcomputer/ix-paper/blob/main/ix_paper.pdf)** · **[Launch Post (`argument.xyz/blog/ix-0-5/`)](https://argument.xyz/blog/ix-0-5/)** · **[Ix Repository (`argumentcomputer/ix`)](https://github.com/argumentcomputer/ix)**

This repository is the home for the Release 0.5 Ix research paper
(technical report / archival preprint). Numeric macros, tables, and
scannable margin QR codes are generated deterministically from typed Lean 4 data
in [IxPaper/Manifest.lean](IxPaper/Manifest.lean).

Start with [ix_paper.pdf](https://github.com/argumentcomputer/ix-paper/blob/main/ix_paper.pdf),
[paper.tex](paper.tex), [claims.md](claims.md), and
[IxPaper/Manifest.lean](IxPaper/Manifest.lean).

## Release 0.5 Pin Status

- **Pinned repositories:** `ix` @ `773a7d2d50` (formally proved Tier-1 sharing/compile speedup stack with zero diff to runtime, kernel, compiler, circuits, keys, ELFs, or closure manifests and 100% SHA-256 bit-identical `.ixe` output to benchmark snapshot `c4a3bcaaef`),
  `CertiFRI` @ `64a17ec8` (including consolidated `multi-stark/`),
  `Blake3.lean` @ `3f8b8056`, and `soundcalc` @ `aa65454`.
- **Assurance manifests:** All 10 SHA-256 definitional closure manifests in
  `ix@773a7d2d50` match their pinned Lean digests bit-for-bit with zero
  `sorry`, zero `Lean.ofReduceBool`/`Lean.trustCompiler`, and zero custom
  axioms (`[propext, Classical.choice, Quot.sound]` only;
  `CompiledIxVMClosureManifest`: 466 roots / 61,429 constants, SHA-256 prefix
  `7f092388e653`).
- **Measurements & scope:** Completed 1× and 4× RTX PRO 6000 Blackwell
  (`g7e.8xlarge` and `g7e.24xlarge`) 4-hop blowup-32 (`lb=5`) runs across **all
  12/12** whole-library corpora spanning 5 Lean toolchains (`Init+Std`,
  `Mathlib`, `AnthropicFLT` [`16.84 GiB` `.ixe`, `1,324,453` claimable
  constants, `3h 53m 35s` productive 4-GPU compute, `$65.75` TR / `$66.21` ZK,
  `404.9 KiB` TR / `467.0 KiB` ZK STARKs], `NavierStokesAndEuler`,
  `AlpogeRiemannFull`, `grh-compact`, and 6 additional frontier formalizations,
  all 12/12 verified by `40–53 ms` Mode-`0x03` static verifier ELFs), frozen
  Page-1 (`257 B`, $d=8$, $R_8 = \texttt{5bec5c13…}$) `FLT.fermatLastTheorem`
  and Figure-8 (`2,032 B`, two-stage `CatalogPath64`, catalog root
  $\texttt{0a9a2e01…}$) `riemannHypothesis` Margin QR proofs,
  8-toolchain `ix prove binding` sweep, 27/29 `v4.34.1` `TruthLib` ecosystem
  verification (`0` rejections), dedicated `r8i.16xlarge` Lean Kernel Arena
  (`ixck-native` and direct-`.ixe` `ixck`) and complete 34/34 Mode-`0x03`
  `IxCC` / `IxMP` / `ThreadShell` suites, Tier-1 `3.57×` compiler speedup
  (`773a7d2d50`), and end-to-end certified statement elaboration
  (`ElabClaim`/`ElabFLT`, `135.7 s` GPU prove / `408.8 s` verify) are recorded
  in [IxPaper/Manifest.lean](IxPaper/Manifest.lean).

## Layout

| Path | Purpose |
|---|---|
| [ix_paper.pdf](https://github.com/argumentcomputer/ix-paper/blob/main/ix_paper.pdf) | Compiled Release 0.5 technical report PDF (reproducible `FORCE_SOURCE_DATE=1` build from `paper.tex`) |
| [paper.tex](paper.tex) | Complete Release 0.5 manuscript: abstract, Page-1 margin QR, sections, references, and Appendices A–C |
| [claims.md](claims.md) | Claim-to-evidence ledger (`C01`–`C17`) anchored to `ix@773a7d2d50`, `CertiFRI@64a17ec8`, and `IxPaper/Manifest.lean` |
| [IxPaper/Schema.lean](IxPaper/Schema.lean), [IxPaper/Manifest.lean](IxPaper/Manifest.lean) | Strongly typed Lean 4.34.1 measurement/QR schema, compile-time invariant guards, and manifest data (`IxPaper/Data/*.lean`) |
| [generated/](generated/) | Deterministic LaTeX macros (`numbers_v05.tex`), tables (`tab_*.tex`), and vector QR codes (`qr_*.pdf`) |
| [figures/](figures/README.md) | Vector TikZ/PGF architectural and proof-stack figures |
| [references.bib](references.bib) | Unified BibTeX bibliography |
| [literature.md](literature.md) | Claim-to-citation map, prior-work positioning, and attribution guardrails |
| [scripts/GenPaperAssets.lean](scripts/GenPaperAssets.lean) | Pure Lean 4 manifest validator, BLAKE3/QR PDF generator, and LaTeX table/macro emitter (`lake exe gen-paper-assets`) |
| [scripts/CheckPaperGuards.lean](scripts/CheckPaperGuards.lean) | Pure Lean 4 consistency, Appendix C theorem-grounding, BibTeX, claims, and privacy checker (`lake exe check-paper-guards`) |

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
