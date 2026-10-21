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
| [tex-toolchain.json](tex-toolchain.json) | Shared TeX Live snapshot and `latexmk` arguments for Nix and CI |

## Building

[tex-toolchain.json](tex-toolchain.json) selects the frozen TeX Live release,
its upstream repository revision, and the `latexmk` arguments. Nix uses the
matching TeX Live snapshot from `flake.lock` and rejects a mismatch when
evaluating either the build or the dev shell. The LaTeX CI action reads the
same file to select its historical TeX Live image and build arguments.

To upgrade the toolchain, update this file and select a `nixpkgs` revision in
`flake.lock` that provides the same frozen snapshot. System libraries and
packaging can differ between Nix and the CI image while the upstream TeX
toolchain stays aligned.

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

The dev shell also provides `tex-fmt` for LaTeX and BibTeX formatting.
Launch Neovim from this shell to use the project's pinned formatter version.
To format the manuscript and bibliography, or check their formatting:

```sh
tex-fmt paper.tex references.bib
tex-fmt --check paper.tex references.bib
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

## Continuous integration

Pull requests and pushes to `main` run five checks:

| Check | Action | Result |
|---|---|---|
| Links | [lycheeverse/lychee-action](https://github.com/lycheeverse/lychee-action) | Checks local Markdown links and URLs in Markdown, LaTeX, and BibTeX; publishes a link report |
| Spelling | [crate-ci/typos](https://github.com/crate-ci/typos) | Reports known misspellings, with narrow exceptions in [.typos.toml](.typos.toml) for names and quoted Latin |
| Workflow lint | [argumentcomputer/ci-workflows](https://github.com/argumentcomputer/ci-workflows/tree/main/.github/actions/lint-workflows) | Runs actionlint, shellcheck, pinact pin and version-comment verification, and zizmor |
| Nix checks | [cachix/install-nix-action](https://github.com/cachix/install-nix-action) | Checks LaTeX and BibTeX formatting with `tex-fmt`, then verifies that `.#paper` builds using `flake.lock` |
| LaTeX PDF | [xu-cheng/latex-action](https://github.com/xu-cheng/latex-action) | Builds `paper.tex` with `latexmk`, including Biber, and uploads the `paper-pdf` artifact |

Download `paper-pdf` from the successful CI run's **Artifacts** section;
it contains `paper.pdf` and is retained for 30 days.
The LaTeX action uploads available LaTeX and Biber logs for 14 days on
failure. Its frozen TeX Live release comes from `tex-toolchain.json`.
The Nix job runs `tex-fmt --check paper.tex references.bib` through the
development shell before building. It uses the exact environment pinned
by `flake.lock` and fails if a command would require updating the lockfile.

Both workflows run only on pushes to `main` and pull requests. Link reports
appear in the job summary and as artifacts retained for 14 days. Request timeouts,
retries, and any documented URL exceptions live in [lychee.toml](lychee.toml).

Third-party actions are pinned to full commit hashes, with Dependabot proposing
weekly updates grouped into one `actions` pull request. The shared organization
workflow-lint action tracks `main`, with scoped exceptions in
[.github/pinact.yaml](.github/pinact.yaml) and
[.github/zizmor.yml](.github/zizmor.yml). Its pinact check uses `fix: false` and
`verify: true`, so it reports invalid pins or version comments without editing
or pushing files. The workflows use read-only repository permissions and work
on fork pull requests without additional secrets.

To run the checks locally:

```sh
nix develop path:.
tex-fmt --check paper.tex references.bib
typos
lychee --config lychee.toml '**/*.md' '**/*.tex' '**/*.bib'
latexmk -pdf -file-line-error -halt-on-error -interaction=nonstopmode paper.tex
```

Add `--offline` to the Lychee command to check only local links. Typos
catches known misspellings rather than checking every word against a
dictionary; it does not check grammar. CI uses the Lychee and Typos versions
bundled with the pinned actions, while the local tools follow `flake.lock`.
Both local and CI formatting checks use the formatter pinned by `flake.lock`.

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
