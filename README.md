# Ix research paper

**Ix: But It Does Fit in the Margin!**\
**Practical zkSNARKs of Formal Proofs**

G.A. Barreto, J.C. Burnham, S.B. Burnham, A.L. Paulino

This repository is the drafting home for the Ix research paper: a
12-page main text, with references and technical appendices outside that
limit. The public preprint is the first publication milestone. The
manuscript currently compiles as an article scaffold with explicit
drafting notes; results and assurance claims remain to be established.

Start with [outline.md](outline.md), the authoritative drafting guide.

## Layout

| Path | Purpose |
|---|---|
| [paper.tex](paper.tex) | Complete manuscript: preamble, abstract, nine sections, references, and appendices |
| [outline.md](outline.md) | Section budgets, contribution/evidence map, and drafting sources |
| [literature.md](literature.md) | Claim-to-citation map, prior-work positioning, and attribution guardrails |
| [figures/](figures/README.md) | Figure sources and generated assets used by the paper |
| [references.bib](references.bib) | Active bibliography, seeded from the book and extended for the paper |

## Building

The default package is the research paper:

```sh
nix build
```

The output is `result/paper.pdf`. While files are newly added and have
not yet been captured by jj, use `path:.` so Nix includes the working tree:

```sh
nix build path:.
nix flake check path:.
```

For editing with rebuild-on-save:

```sh
nix develop path:.
latexmk -pdf -pvc paper.tex
```

The preprint uses the standard LaTeX `article` class in a single-column,
11-point layout, with a centered 6-inch by 9-inch text block on US Letter
paper. Its title spans two lines. References and appendices
start after the main text; the `page:main-end` label in the generated
`paper.aux` records the main-text page count. The limit includes the title,
abstract, figures, and tables. The current scaffold is shorter than the
intended paper.

Prepare conference-specific versions later, using the selected venue's
required template and page limit. The plain article is the primary
preprint and drafting format; all manuscript text remains in `paper.tex`.

## Drafting

Replace the visible drafting notes as evidence and prose become ready.
The outline owns the page budget and scope. Write all manuscript text
and LaTeX setup directly in `paper.tex`, including the appendices. Keep
citations tied to the claims they support, pin implementation and corpus
revisions, and distinguish measured results from proposed work.

Check technical statements against the current implementation. The old
book's chapter structure and historical proof pipeline do not govern the
article. Cybernet.ix's protocol and economic whitepaper remain a separate
publication workstream.

## Version control

This is a jj repository colocated with Git. Use `jj status`,
`jj describe`, and `jj new` for the usual workflow.
