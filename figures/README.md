# Ix 0.5 Paper Figures

Editable vector TikZ/PGF sources for the five architectural and proof-stack
figures of the Release 0.5 manuscript (`outline.md` / `paper.tex`).
Each file is a self-contained `\input`-able LaTeX fragment sized to the
manuscript's 6-inch single-column text block (`11pt`, `mathpazo` body font,
`beramono` monospace, muted color palette aligned with `linkblue`, `boxbg`,
and `boxborder`), parameterized by `generated/numbers_v05.tex` macros, and
wrapped in `\resizebox{\linewidth}{!}{...}`.

Keep editable sources in this directory and keep temporary LaTeX build
artifacts out of `figures/`.

## Figure Inventory (Rendered Order)

| File | Figure | Section | Summary |
|---|---|---|---|
| `fig1_architecture.tex` | Figure 1 | §1 | Unified Ix 0.5 & Argument-Carrying Code architecture (`Lean 4 -> IxCK` direct terms / `lean4export` and `Lean 4 -> IxON v5 -> IxCK / IxCC`, branching left to the backward-sound Formal Aiur ZK backend + `IxVM` / `CertiFRI` / 4-hop shrinker / `1--2 kB` practical Merkle path (`257 B` demo) and right to the forward-refined zero-libc x86-64 backend + `OuterCompiled` STARK verifier, with log-scale compression ladder). |
| `fig2_ixcc_ir_ladder.tex` | Figure 2 | §3 | `IxCC` multi-target produce-and-recheck IR ladder (`IxON v5 -> Src/SrcShape -> SrcG -> Lam -> Anf -> Fir`), prominent `IxCK` denotational grounding (`Ix.Kernel.Model` / `IxCCGrounding` / `KeptExactX`), Formal Aiur ZK backend (left), and Native x86-64 backend (right). |
| `fig5_dynlink_elab.tex` | Figure 3 | §5.2 | Dynamic circuit linking inside 19-shape `ix_aggr` (Shapes 17–18, `IxCCAiur.EvalAbi`) with symmetric peer circuits (`ElabClaim` and `verifySoundShipped`) verified under a single fixed `IxVM` + `ix_aggr` verifying key and default-deny consumer allowlisting. |
| `fig4_shrinker_margin.tex` | Figure 4 | §5.4 | 4-hop compiled shrinker (`LeanTiling2V1`, pinned VK chain) emitting a single `<500 kB` transparent post-quantum zkSTARK over a library or 256-theorem root, canonical 8-level BLAKE3 Merkle tree and `Ix.Margin` depth-8 demonstration (`257 B <= 262 B` Fermat margin), and practical deployment scaling (`1--2 kB` path at depth `32--64` over $2^{32}\text{--}2^{64}$ declarations with consensus & DA via `TruthLib`). |
| `fig3_ixvm_proof_stack.tex` | Figure 5 | §6 | End-to-end 7-layer `IxVM` consistency (`No-False`) proof stack (Layers 0–6) from Layer 0 axioms (`VSet.OmegaUniverses`) through `IxCK` (on Lean terms & `IxON`), 8-stage compiler-to-AIR refinement (`CompiledDriverBridge` / `CompiledIxVM128`), `CertiFRI` ROM/QRO (`127.71 b` / `64.0 b` / `61.7 b`), 19-shape `ix_aggr`, 4-hop shrinker + Merkle inclusion (`OuterTiling2Sound`/`OuterZkSound`, `1--2 kB` / `257 B` demo), and `OuterCompiled`, paired with explicit trust boundaries (including out-of-circuit `ixvm_vk` and `FixedKeygen` derivation). |

Each TikZ figure corresponds to its matching architectural diagram in
`outline.md`.

## Including Figures in `paper.tex`

Add `tikz`, the five core PGF/TikZ libraries (included in TeX Live's `pgf`
package), and the manifest macro file `generated/numbers_v05.tex` to the
document preamble:

```latex
\usepackage{amsmath,amssymb,graphicx,xcolor,tikz}
\usetikzlibrary{arrows.meta,positioning,fit,backgrounds,calc}
\input{generated/numbers_v05.tex}
```

Then include any figure inside a standard floating environment without
duplicating color definitions (each fragment scopes its local palette inside
`{ ... }`):

```latex
\begin{figure}[tbp]
  \centering
  \input{figures/fig1_architecture.tex}
  \caption{Unified Ix 0.5 and Argument-Carrying Code architecture.}
  \label{fig:architecture}
\end{figure}
```

`flake.nix` includes `pgf` and `python3` in `packages.paper` and
`devShells.default`, so `nix build` renders all five vector
diagrams reproducibly.

## Compiling Standalone PDF Previews

To smoke-test or preview any figure without leaving auxiliary files in
`figures/`, compile a temporary wrapper in `/tmp` from the repository root
using a TeX Live environment with `pgf`, `mathpazo`, `beramono`, and
`microtype`:

```bash
mkdir -p /tmp/ix-fig-preview
for f in fig1_architecture fig2_ixcc_ir_ladder fig5_dynlink_elab fig4_shrinker_margin fig3_ixvm_proof_stack; do
  cat > "/tmp/ix-fig-preview/${f}.tex" <<EOF
\documentclass[11pt,letterpaper]{article}
\usepackage[T1]{fontenc}
\usepackage{mathpazo}
\usepackage[scaled=0.84]{beramono}
\usepackage{microtype}
\usepackage[textwidth=6in,textheight=9in,centering]{geometry}
\usepackage{amsmath,amssymb,graphicx,xcolor,tikz}
\usetikzlibrary{arrows.meta,positioning,fit,backgrounds,calc}
\providecommand{\gate}[1]{\texttt{[#1]}}
\input{generated/numbers_v05.tex}
\pagestyle{empty}
\begin{document}
\noindent\input{figures/${f}.tex}
\end{document}
EOF
  pdflatex -interaction=nonstopmode -halt-on-error \
    -output-directory=/tmp/ix-fig-preview "/tmp/ix-fig-preview/${f}.tex"
done
```

For cropped single-figure PDFs, substitute `\documentclass[border=4pt]{standalone}`
(adding `standalone` to TeX Live) or crop with `pdfcrop`.

## Evaluation Charts

Any future quantitative charts generated from pinned Release 0.5 benchmark runs
must be derived deterministically from `data/v05_manifest.json` via
`scripts/gen_paper_assets.py` (with generation commands recorded here and any
added tools pinned in `flake.nix`).
