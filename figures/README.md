# Ix 0.5 Paper Figures

Editable vector TikZ/PGF sources for the eight architectural, proof-stack, and
evaluation figures of the Release 0.5 manuscript (`paper.tex`).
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
| `fig1_architecture.tex` | Figure 1 | Intro | Unified Ix 0.5 & Argument-Carrying Code architecture: Lean 4 source ingress (`Ix.LeanIngress.checkSource`) and `IxON v5` (`.ixe`, including `lean4export -> .ixe`) checked by `IxCK` and lowered by `IxCC` to the backward-sound Formal Aiur ZK backend (left: `IxVM-C` & `IxVM-A`, Shape-17/18 `FibCert` dynamic linking, certified 4-circuit `ElabClaim` (`dev`), `19`-shape `ix_aggr` & `4`-hop `lb=5` `lean-tiling2-v1` shrinker at `124 b` TR / `123.7 b` ZK ROM and `61.5 b` full-cap QRO, and `1--2 KiB` whole-env / `257 B` demo Merkle inclusion) and to the forward-refined zero-libc x86-64 backend (right: `.ix.cert` Mode `0x03` and 8 transparent-only key- and claim-pinning `OuterCompiled` / `OuterClaim` verifier ELFs), with 5-rung phase-labeled compression scale ladder. |
| `fig2_ixcc_ir_ladder.tex` | Figure 2 | §6.1 | `IxCC` multi-target produce-and-recheck IR ladder (`Recheck.runFir`: `IxON v5 -> Src/SrcShape -> Lam -> Anf -> Fir`, with `SrcG` / `Src.EvalG` relational overlay over `Src`), `IxCK` denotational grounding (`IxCCGrounding`), Formal Aiur ZK backend (left: `--certified-build` Goldilocks passes, shipped `IxVM-C`, `FibCert`, and 4-circuit `ElabClaim` frontend), and Native x86-64 backend (right: grounded `NatLib`/`IxMP`, validated SSA `Lir/Opt`, static `PT_LOAD` + 5 syscalls, `.ix.cert` Mode `0x03`, and 8 key-/claim-pinning verifier ELFs). |
| `fig6_ixcc_perf.tex` | Figure 3 | §6.2 | Two-panel `IxCC` native x86-64 performance chart on dedicated `r8i.16xlarge` (Xeon 6975P-C, unified Mode `0x03`): (a) single-core paired geometric-mean normalized runtime `IxCC / peer` across all 28/28 non-GMP `--rc on --opt` fixtures against 9 peer compilers (`-O3` native peers, CompCert `-O`, Koka `-O2`, CakeML `--reg_alg=2`), with 6/6 grounded `NatLib` (`0.07x` CakeML) and 34/34 combined (`0.36x` CakeML, `1.00x` Lean 4) callouts; (b) 1–24 physical core grounded `ThreadShell` self-speedup curves (`6/6` `--grounded`, `648/648` parity) with 24-thread normalized runtime summary. |
| `fig5_dynlink_elab.tex` | Figure 4 | §8.2 | Dynamic circuit linking inside `19`-shape `ix_aggr` (Shapes 17–18, shipped `18`-word `IxCCAiur.EvalAbi` with `FibCert` witness) under the fixed `IxVM-C` + `aggregation-c` verifying key and default-deny consumer allowlist, alongside the 4 certified `VerifyParams`-ABI `Ix.Frontend` (`IxonLite`) statement-elaboration circuits paired via `ix dev verify --elab-proof` (`ElabClaim` `0xE8 0x0B` / `0xF8 0x02`). |
| `fig4a_shrinker.tex` | Figure 5 | §8.3 | Pure Formal Aiur `4`-hop `lean-tiling2-v1` shrinker ladder (zero binary-FRI hops: wide `129`-circuit `CompressWrap` Hop 1 and `FixedHop` `W=12` Hops 2–3 (`64 -> 14` tiled verifier chips packing `317` and `309` source circuits) at `8`-ary `lb=4, q=55`, and `4`-chip `FixedHop` `W=20` Hop 4 (packing `316` source circuits) at blowup-32 `lb=5`, `q=44` compact / `q=45` balanced emitting `401.3--473.6 KiB` PQ STARKs verified in `2.9--3.8 ms` in Rust and `40--53 ms` in standalone Mode-`0x03` static ELFs; 1-hop `lb=4` also noted). |
| `fig4c_truthlib_proving.tex` | Figure 6 | §8.4 | Two-panel `TruthLib` multi-toolchain GPU proving, catalog fold, and ecosystem completeness chart: (a) active `4x` Blackwell `[lanes]` + `4`-hop `compact-lb5` proving across all `11` cold-timed multi-toolchain corpora (`v4.32.0--v4.35.0`, including `16.84 GiB` `AnthropicFLT` in `3h 54m`) plus the `4m 02s` Shape-15/16 `TruthLib` `.ixc` catalog fold (`8.65M` constants `-> 409.3 KiB` TR / `466.5 KiB` ZK, `51.89 ms` ELF); (b) `27/29` `v4.34.1` `TruthLib` `IxCK` package admission (`0` kernel rejections, `6/27` whole-artifact `100%`) and the `47.5 GB -> 409.3 KiB -> 2,032 B` catalog compression ladder. |
| `fig3_ixvm_proof_stack.tex` | Figure 7 | §9.3 | End-to-end 7-layer `IxVM` consistency (`No-False`) proof stack (Layers 0–6) distinguishing unconditional mechanized arrows from dashed conditional/open links across `VSet.OmegaUniverses`, `IxCK`, `IxVM-C`, `CertiFRI`, `ix_aggr`, `4`-hop `lb=5` outer STARKs (`129 -> 64 -> 14 -> 4` tiled chips), and 8 Mode `0x03` `OuterCompiled` / `OuterClaim` verifier ELFs, paired with right-rail trust boundaries. |
| `fig4b_margin.tex` | Figure 9 | §10.1 | Logarithmic BLAKE3 Merkle inclusion (`Ix.Margin`) into a certified outer STARK root $R$, contrasting the `257 B <= 262 B` depth-8 curated 256-theorem Fermat margin layout against `1--2 KiB` depth-32..64 universal paths over up to $2^{64}$ theorems (following Figure 8's scannable `2,032 B` `TruthLib` catalog QR code). |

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
  \caption{Unified architecture of Ix 0.5.}
  \label{fig:architecture}
\end{figure}
```

`flake.nix` includes `pgf` and the Lean `ix-paper-tools` package in
`packages.paper` and `devShells.default`, so `nix build` renders all vector
diagrams reproducibly.

## Compiling Standalone PDF Previews

To smoke-test or preview any figure without leaving auxiliary files in
`figures/`, compile a temporary wrapper in `/tmp` from the repository root
using a TeX Live environment with `pgf`, `mathpazo`, `beramono`, and
`microtype`:

```bash
mkdir -p /tmp/ix-fig-preview
for f in fig1_architecture fig4a_shrinker fig2_ixcc_ir_ladder fig6_ixcc_perf fig5_dynlink_elab fig3_ixvm_proof_stack fig4b_margin; do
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

## Evaluation Charts & Assets

All numeric macros, tables, and QR PDFs are derived deterministically from the
pure Lean 4 manifest `IxPaper/Manifest.lean` via `lake exe gen-paper-assets`.
