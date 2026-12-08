# Ix research paper

**Ix: But It Does Fit in the Margin!**\
**Argument-Carrying Code with Certified zkSTARK Compilation**

J.C. Burnham, G.A. Barreto, A.L. Paulino, S.B. Burnham

This repository is the drafting home for the Release 0.5 Ix research paper
(archival preprint and companion paper outlines). Numeric macros, tables, and
scannable margin QR codes are generated deterministically from
[data/v05_manifest.json](data/v05_manifest.json).

Start with [paper.tex](paper.tex), [outline.md](outline.md), and
[claims.md](claims.md).

## Layout

| Path | Purpose |
|---|---|
| [paper.tex](paper.tex) | Complete Release 0.5 manuscript: abstract, Page-1 margin QR, sections, references, and Appendices A–C |
| [outline.md](outline.md) | Authoritative Release 0.5 outline, section budgets, and drafting plan |
| [claims.md](claims.md) | Claim-to-evidence ledger mapping every technical claim to proof/manifest status |
| [data/v05_manifest.json](data/v05_manifest.json) | Machine-readable measurement and margin-QR manifest (validated by `data/v05_manifest.schema.json`) |
| [generated/](generated/) | Deterministic LaTeX macros (`numbers_v05.tex`), tables (`tab_*.tex`), and vector QR codes (`qr_*.pdf`) |
| [figures/](figures/README.md) | Vector TikZ/PGF architectural and proof-stack figures |
| [references.bib](references.bib) | Unified BibTeX bibliography |
| [literature.md](literature.md) | Claim-to-citation map, prior-work positioning, and attribution guardrails |
| [scripts/gen_paper_assets.py](scripts/gen_paper_assets.py) | Stdlib Python 3 manifest validator and asset/QR generator |
| [scripts/check_paper_guards.py](scripts/check_paper_guards.py) | Automated consistency, Appendix C theorem-grounding, BibTeX, and privacy checks |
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

To validate the manifest, regenerate `generated/`, and run the guard suite:

```sh
python3 scripts/gen_paper_assets.py --check
python3 scripts/gen_paper_assets.py --out-dir generated
python3 scripts/check_paper_guards.py --verbose
```

The preprint uses the standard LaTeX `article` class in a single-column,
11-point layout with a centered 6-inch by 9-inch text block on US Letter paper.
References and appendices follow the main body; the `page:main-end` label in
`paper.aux` records the main-text page count.
