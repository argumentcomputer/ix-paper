# TruthLib: Defeating Descartes' Demon with Robust Formal Knowledge Infrastructure
*A Single-zkSTARK Omnilib Closing the Pollack Gap for Formal Mathematics, Software, and AI Alignment*

**Authors:** J.C. Burnham, G.A. Barreto, A.L. Paulino, S.B. Burnham *(Argument Computer Corporation)*

**Document Role & Epistemic Status:** Architecture, specification, and research-agenda companion paper in the Argument-Carrying Code suite. `TruthLib` sits above the shipped **Ix 0.5** core (*Ix: But It Does Fit in the Margin! Argument-Carrying Code with Certified zkSTARK Compilation*, together with companion papers on `IxON`/`IxCK`, `IxCC`, and `CertiFRI`) and **`IxPL`** (*The Ix Programming Language*), and directly beneath **`ACAI`** (*Argument-Carrying AI*). Throughout this outline, **shipped Ix 0.5 primitives** (`IxON` v5 content-addressed DAGs, `IxCK` with 108-role bindings across Lean `v4.29`--`v4.36`, 252-byte `ElabClaim`/`ElabFLT` statement binding, `Eval`, `Reveal`, `--stark-zk`, `ix_aggr` `Catalog` and dynamic circuit linking, `<500 kB` standalone zkSTARKs, and the 257-byte 256-theorem margin demonstration) are explicitly separated from **TruthLib's architecture and research agenda** (cross-toolchain omnilib assembly, canonical root consensus and Merkle inclusion data availability for `1--2 kB` marginal proofs, `PrintClaim`, $\Delta(T)$ audit closures and minimal-core equivalence bridges, `NonVacClaim`, and `ACAI` alignment contracts).

---

## 1. Title & Subtitle

- **Title:** `TruthLib: Defeating Descartes' Demon with Robust Formal Knowledge Infrastructure`
- **Subtitle:** *A Single-zkSTARK Omnilib Closing the Pollack Gap for Formal Mathematics, Software, and AI Alignment*

**Framing rationale:**
- **1637 Fermat's Margin and 1641 Descartes' Demon:** Around 1637, Pierre de Fermat's note in Diophantus's *Arithmetica* posed the *proof-checking gap*: how to convey compact, independently checkable evidence of a large formal proof without replaying the entire derivation. Four years later, in his 1641 *Meditations on First Philosophy*, René Descartes introduced the *malin génie* (evil demon), posing the complementary *epistemic and specification-fidelity gap*: even when the reasoning checker is sound, how can a verifier be sure an adversary has not made a formal theorem appear to state one proposition while proving another? The flagship **Ix** paper addresses Fermat's proof-checking gap; **TruthLib** addresses Descartes' specification-fidelity gap.
- **Why the single-zkSTARK omnilib pairs consensus, data availability, and Pollack-gap defenses:** Aggregating formalized Lean libraries across toolchain releases into one recursively composed post-quantum zkSTARK root turns standalone `<500 kB` proofs into practical **`1--2 kB` Merkle inclusion proofs** over an effectively unbounded environment ($2^{32}$--$2^{64}$ declarations, i.e., 32--64 sibling hashes, generalizing Ix's 257-byte depth-8 demonstration on 256 theorems). Making those `1--2 kB` marginal proofs usable in practice requires two pieces of shared infrastructure: (1) **consensus on canonical omnilib Merkle roots** together with **reliable data availability over the Merkle inclusion structure** (sibling paths, root certificates, and statement closures), and (2) **epistemic defenses closing the Pollack Gap**, so neither an external adversary nor a reward-hacking AI agent can spoof notation, smuggle altered transitive definitions, or satisfy vacuous preconditions inside the shared omnilib. Conversely, the omnilib's immutable canonical library anchors are what allow TruthLib to reduce human statement auditing to a small novel delta $\Delta(T)$.

---

## 2. arXiv-Ready Abstract

> **Verification metadata:** Pure 7-bit ASCII (`0` non-ASCII characters) | Exact length: **`1,901` characters** raw with line breaks / **`1,899` characters** collapsed single-line (strictly `<= 1,920`, `19` characters of headroom) | Single-`$` MathJax only (`$\alpha$`, `$2^{32}$`, `$2^{64}$`, `$<500$`, `$\Delta(T)$`; `0` `$$` displays) | Zero internal milestones, codenames, or local paths | Explicit shipped-Ix-0.5 vs. TruthLib-architecture distinction.

```text
In 1637, Fermat's margin posed the proof-checking gap of certifying large
proofs succinctly, addressed by Ix. In 1641, Descartes' evil demon posed the
epistemic and specification-fidelity gap: even a sound kernel cannot stop an
adversary from making a theorem look like what we intended while proving
something else. Once kernel soundness is closed, adversaries and reward-hacking
AI agents target this Pollack gap via notation/homoglyph spoofing, elaborator
ambiguity, transitive definition smuggling, vacuous preconditions, and
alignment-spec explosion.

We present TruthLib, an architecture and research agenda for formal knowledge
infrastructure built on shipped Ix 0.5 primitives: $\alpha$-invariant IxON
DAGs, IxCK 108-role bindings across Lean v4.29--v4.36, 252-byte
ElabClaim/ElabFLT statement binding, Eval, Reveal, --stark-zk, and ix_aggr
Catalog and dynamic linking. First, TruthLib defines a universal
cross-toolchain Lean omnilib unifying Mathlib, FLT, Navier--Stokes, GRH, and
ecosystem formalizations under one post-quantum zkSTARK root, providing root
consensus and Merkle data availability so 1--2 kB inclusion proofs over
$2^{32}$--$2^{64}$ declarations (beyond Ix's 257 B, 256-theorem demo) replace
per-theorem $<500$ kB STARKs.

Second, TruthLib proposes four epistemic pillars against Descartes' Demon:
(1) Pollack-immune bidirectional elaboration and canonical round-trip
pretty-printing (extending ElabClaim with PrintClaim) over notation-pinned
grammars; (2) content-addressed audit closures separating pinned canonical
anchors from novel definitions $\Delta(T)$, with ix_aggr minimal-core
equivalence bridges; (3) certified non-vacuity and witness-carrying
specifications (NonVacClaim with Eval behavioral checks) blocking
vacuous-premise reward hacking; and (4) human-auditable alignment contracts
bridging IxPL to Argument-Carrying AI (ACAI) under Reveal/--stark-zk privacy.
```

---

## 3. Target Venues & Positioning

### 3.1 Target Venues

`TruthLib` connects programming-language metatheory, interactive theorem proving, distributed/cryptographic security, and AI alignment. Depending on which contribution leads the final manuscript cut, five venues are natural targets:

| Venue | Fit & Core Referee Appeal | Expected Format |
|---|---|---|
| **POPL** *(Primary — Principles of Programming Languages)* | Metatheory of Pollack-immune bidirectional elaboration and canonical pretty-printing (`elab_G(print_G(t)) = t`), formal calculus of content-addressed statement audit closures ($\Delta(T)$), semantic equivalence bridges across dependent-type definitions, and certified non-vacuity obligations over dependent type theory. | 22--25 pp PACMPL |
| **OOPSLA** *(Primary — Systems, Languages & Formal Knowledge Infrastructure)* | Architecture and systems design of the **universal cross-toolchain Lean omnilib** across Lean `v4.29`--`v4.36`, canonical root consensus and Merkle inclusion data availability enabling `1--2 kB` marginal proofs over $2^{32}$--$2^{64}$ declarations, anchor governance, and developer/auditor contract workflows atop `IxPL`. | 20--25 pp PACMPL |
| **IEEE S&P** *(Primary — Security & Privacy)* | Adversarial threat model of **Descartes' Demon / the Pollack Gap** once kernel soundness is closed (homoglyph spoofing, elaborator ambiguity, definition smuggling, vacuous preconditions, spec explosion); authenticated root consensus and Merkle data availability; default-deny linked-circuit verification; and privacy-preserving contract auditing via `Reveal` and `--stark-zk`. | 13--15 pp IEEE two-column |
| **ITP** *(Co-Primary — Interactive Theorem Proving)* | Direct successor to Pollack (1998) and Wiedijk (2012 *Pollack-Inconsistency*) in the autoformalization setting. Highlights cross-toolchain Lean omnilib composition via `IxCK` 108-role bindings and `ix_aggr` `Catalog`, minimal-core equivalence bridges reducing multi-million-line formalizations to compact core statements, and verified parser/printer round-trip circuits. | 16 pp LIPIcs (excl. refs) |
| **NeurIPS (Safety / Alignment Track)** *(Co-Primary — AI Safety & Alignment)* | Formulates formal reward hacking and autoformalization specification gaming as concrete **Pollack-gap exploits**; replaces heuristic LLM-as-a-judge equivalence checks with cryptographically auditable alignment contracts, $\Delta(T)$ dependency minimization, `NonVacClaim` + `Eval` behavioral checks, and zero-knowledge privacy (`Reveal`/`--stark-zk`) for downstream `ACAI` systems. | 9 pp NeurIPS (+ checklist & appendices) |

### 3.2 Comparative Positioning Against Prior Work

| Lineage / System | Primary Problem Addressed | Cross-Toolchain Omnilib, Consensus & DA | Syntax-to-Kernel Fidelity (Pollack Gap) | Transitive Dependency & Equivalence Auditing | Non-Vacuity & Reward-Hacking Defense | Privacy-Preserving Alignment Contracts |
|---|---|---|---|---|---|---|
| **Pollack (1998)** (*How to Believe a Machine-Checked Proof*) | Analyzed the trust boundary spanning kernel, parser, pretty-printer, and surface notation | None (single-prover epistemic analysis) | Diagnoses the gap; no formal round-trip proof or cryptographic statement binding | Informal preference for small trusted definitions | Not addressed | None |
| **Wiedijk (2012)** (*Pollack-Inconsistency*) | Defined parser/printer round-trip failure (`parse(print(t)) != t`) and concrete spoofing examples | None | Formalizes local syntactic criteria for proof-assistant front ends; no notation-pinned ZK circuits | Does not address transitive definition smuggling or content-addressed closures | Not addressed | None |
| **Mathlib / Formal Abstracts (Hales) / Isabelle AFP / Dedukti & Logipedia** | Community formalization repositories, separated statement summaries (*Formal Abstracts*), and cross-prover translation | Single-release builds (Mathlib/AFP) or external translation; no single zkSTARK root, root consensus, or Merkle DA | Unverified elaborators and printers; Formal Abstracts separates statements without certified syntax-to-kernel proofs | Nominal module imports; manual review of transitive closures without canonical anchor factoring | Manual community review (`#print axioms`, linters) | None (cleartext public libraries) |
| **Proof-Carrying Code** (Necula & Lee 1997; Appel 2001 FPCC) **& zkVMs** | Machine-checkable safety proofs or succinct execution arguments for untrusted code/traces | Per-program or fixed-VK standalone proofs; no shared mathematical omnilib or `1--2 kB` Merkle DA layer | Treats translation from human policy to formal predicate as part of the untrusted front end | Assumes the verifier already comprehends and trusts the target safety predicate | Vacuous safety policies or unsatisfiable premises lie outside kernel soundness | Succinctness/ZK on execution, not human-auditable alignment specs |
| **AI-Safety Spec Auditing & Autoformalization Verifiers** (LLM judges, `ProofNet`/`MiniF2F`, formal-reward RL) | Checking whether AI-generated theorems or policies match informal intent | Isolated benchmark snapshots across incompatible Lean/Isabelle versions | Uses unverified elaborators and heuristic LLM judges susceptible to spoofing and subtle semantic drift | Cannot deterministically factor deep transitive definition graphs | Susceptible to vacuous preconditions, degenerate definitions, and RL specification gaming | No cryptographic selective disclosure or post-quantum contract binding |
| **`TruthLib`** *(This Paper, atop Ix 0.5)* | **Single-zkSTARK cross-toolchain omnilib (with root consensus & Merkle DA) + Pollack-gap defenses** | **Yes:** Unifies Mathlib, FLT, Navier--Stokes, GRH, and ecosystem packages across Lean `v4.29`--`v4.36` under **one zkSTARK root**, with consensus + Merkle DA for **`1--2 kB`** proofs over $2^{32}$--$2^{64}$ decls | **Yes:** Notation-pinned bidirectional `ElabClaim` (shipped) + proposed `PrintClaim` canonical round-trip circuits blocking homoglyphs and ambiguity | **Yes:** Content-addressed closures factoring statements into pinned canonical anchors + novel $\Delta(T)$, with `ix_aggr` minimal-core equivalence bridges | **Yes:** Proposed `NonVacClaim` witness obligations + shipped `Eval` behavioral checks blocking vacuous-premise reward hacking | **Yes:** Human-auditable cryptographic alignment contracts bridging `IxPL` to `ACAI` under shipped `Reveal` and `--stark-zk` privacy |

### 3.3 Key Differentiators for Referees

1. **Separating Kernel Soundness from Specification Fidelity:** Kernel verification guarantees that an accepted internal term is well-typed, while leaving open whether that term expresses the proposition a human verifier intended. As AI autoformalization and succinct zkSTARK checking reduce the cost of producing and verifying derivations, adversarial and RL optimization pressure shifts toward the unverified boundary between human specifications and internal kernel terms.
2. **Consensus and Data Availability for Practical `1--2 kB` Marginal Proofs:** In Ix 0.5, a standalone transparent zkSTARK occupies `<500 kB`, while a 256-theorem curated table demonstrates a 257-byte Merkle inclusion path. Scaling amortized verification to an open ecosystem of $2^{32}$--$2^{64}$ declarations yields `1--2 kB` Merkle paths (depth 32--64), which are only useful in practice if verifiers agree on canonical omnilib roots and can reliably fetch inclusion paths and pinned statement closures. `TruthLib` provides both the cross-toolchain omnilib root and the consensus and data-availability layer over its Merkle tree, while reusing pinned omnilib declarations as canonical anchors for statement auditing.
3. **Certified Bidirectional Syntax Binding and Minimal-Core Equivalence:** Hales's *Formal Abstracts* proposed curating readable theorem statements separately from proofs, and Wiedijk identified parser/printer round-trip failures (*Pollack inconsistency*). `TruthLib` combines these ideas cryptographically: extending shipped 252-byte `ElabClaim`/`ElabFLT` binding with proposed `PrintClaim` circuits over notation-pinned, homoglyph-restricted grammars, and pairing $\Delta(T)$ dependency factoring with `ix_aggr` equivalence bridges ($T_{\mathrm{working}} \leftrightarrow T_{\mathrm{core}}$).
4. **Treating Reward Hacking as a Checkable Specification Property:** Instead of relying on heuristic LLM judges to catch autoformalization gaming, `TruthLib` pairs proposed `NonVacClaim` witness obligations (constructive premise inhabitants and non-degeneracy checks) with shipped `Eval` normalization tests and `Reveal`/`--stark-zk` privacy to form explicit alignment contracts consumed by `ACAI`.
5. **Clear Separation Between Shipped Primitives, Proposed Extensions, and Epistemic Limits:** `TruthLib` distinguishes shipped Ix 0.5 components from proposed circuits throughout, treats unrefereed 2026 formalizations (Navier--Stokes, GRH) strictly as typechecking workloads that motivate $\Delta(T)$ auditing and equivalence bridges, and states the irreducible limits of formal specification (human comprehension of minimal core anchors, anchor-registry governance, and undecidability of general non-vacuity).

---

## 4. Scope Boundary & Role in the Argument-Carrying Code Paper Sequence

### 4.1 Position in the Publication Sequence

Within the four-layer Argument-Carrying Code publication sequence, `TruthLib` provides the **shared omnilib, consensus/data-availability layer, and epistemic specification bridge** connecting verified proof and language infrastructure (`Ix` 0.5 + `IxPL`) to verified AI systems (`ACAI`):

```mermaid
flowchart LR
    subgraph L1["Layer 1: Certified Core & Cryptography (Shipped Ix 0.5)"]
        IX["Flagship Ix 0.5\n(<500 kB zkSTARKs, IxVM, ix_aggr,\n257 B Demo, ElabFLT)"]
        IXCK["IxON & IxCK\n(Alpha-Invariant Wire,\n108-Role Kernel, VSet Model)"]
        IXCC["IxCC\n(Dual-Target Certified Compiler:\nZero-libc x86-64 & Aiur)"]
        CFRI["CertiFRI\n(Johnson ROM, Standard-QRO,\nHVZK, Negative Controls)"]
    end

    subgraph L2["Layer 2: Programming & Proving Environment"]
        IXPL["IxPL\n(Pure Ix.Frontend, IxVCS,\nIxStore, Lane, Ix.Modes)"]
    end

    subgraph L3["Layer 3: Omnilib, Consensus/DA & Epistemic Infrastructure (This Paper)"]
        TL["TruthLib\n(Single-zkSTARK Omnilib + Root Consensus/DA\nfor 1-2 kB Proofs, ElabClaim/PrintClaim,\nDelta(T), NonVacClaim, Alignment Contracts)"]
    end

    subgraph L4["Layer 4: Verified AI Deployment"]
        ACAI["ACAI\n(Argument-Carrying AI:\nProof-Carrying Agents, Models,\nInference & Action Compliance)"]
    end

    IXCK --> IX
    IXCC --> IX
    CFRI --> IX
    IX --> IXPL
    IX --> TL
    IXPL --> TL
    TL --> ACAI
```

### 4.2 Ownership Matrix Across the Series

| Technical Layer | Owned by **Ix 0.5 Flagship** + **`IxON`/`IxCK`**, **`IxCC`**, **`CertiFRI`** *(Shipped Foundations)* | Owned by **`IxPL`** *(Language & Collaboration Companion)* | Owned in Full Depth by **`TruthLib`** *(This Paper — Omnilib & Epistemic Companion)* | Owned Downstream by **`ACAI`** *(Argument-Carrying AI Companion)* |
|---|---|---|---|---|
| **Omnilib Aggregation, Root Consensus & Merkle Data Availability** | `IxON v5` $\alpha$-invariant wire format; `IxCK` ZFC + $\omega$-inaccessible model & 108-role bindings (`v4.29`--`v4.36`); `IxVM`, 19-shape `ix_aggr` (`Catalog`, dynamic linking), 4-hop `<500 kB` shrinker, `OuterCompiled`, and the 257 B 256-theorem `Ix.Margin` demonstration. | Content-addressed developer tooling: pure `Ix.Frontend`, `IxVCS` commutative merges, `IxStore` 4-tier cache + Iroh P2P transport, `Lane` multi-agent workbench, `Ix.Modes` (`IxCK/Resource`), and `IxOS` SIPs. | **Universal Cross-Toolchain Omnilib, Consensus & DA:** unifying Mathlib, FLT, Navier--Stokes, GRH, and ecosystem libraries across Lean releases under **one post-quantum zkSTARK root**, plus **canonical root consensus and Merkle inclusion data availability** enabling **`1--2 kB` marginal proofs** over $2^{32}$--$2^{64}$ declarations. | Verifies `1--2 kB` inclusion paths and pinned anchor digests against consensus TruthLib omnilib roots during agent deployment and inter-agent exchange. |
| **Syntax-to-Kernel Binding & Pollack Immunity** | Shipped statement-only `ElabClaim` / `ElabFLT` circuit (252 B UTF-8 FLT statement $\to$ 232 B IxON commitment) dynamically linked under one fixed verifying key via `EvalAbi`. | Full pure Lean-compatible elaborator (`Ix.Frontend`) with deterministic reflective tactics and source formatter round-trip for software engineering. | **Pollack-immune bidirectional specification binding:** formal threat model (Descartes' Demon), notation-pinned homoglyph-restricted grammar profiles, proposed **`PrintClaim`** canonical round-trip pretty-printing circuits, and Pollack-immunity theorems (`elab_G(print_G(t)) = t`). | Renders human-inspectable claims and checks that AI-proposed goals, plans, or theorems bind to Pollack-immune TruthLib specifications. |
| **Dependency Auditing & Statement Equivalence** | Content-addressed constant DAGs and `CheckEnv` assumption-discharge composition (`ix_aggr` Shapes 2--9, 15--16). | Declaration-granular caching (`IxStore`) and type-contract-preserving 3-way merges (`IxVCS`). | **Statement audit closures & equivalence bridges:** factoring any theorem's transitive closure into pinned canonical omnilib anchors + novel delta **$\Delta(T)$**, audit-surface metrics, and `ix_aggr`-composed **minimal-core equivalence bridges** ($T_{\mathrm{working}} \leftrightarrow T_{\mathrm{core}}$). | Enforces $\Delta(T)$ bounds and equivalence bridges on autonomous AI proof and code submissions to block definition smuggling. |
| **Non-Vacuity & Behavioral Witnesses** | Shipped `Eval` strong-normalization claims (`EvalSound`) and dynamic circuit linking (`EvalAbi`). | Reflective decision tactics (`norm_num`, `ring`, `omega`) and operational mode checking (`IxCK/Resource`). | **Certified non-vacuity & witness-carrying specs:** proposed **`NonVacClaim`** circuits (constructive premise inhabitants, non-degeneracy and counterfactual witnesses) composed with `Eval` behavioral checks blocking vacuous-premise reward hacking. | Applies non-vacuous reward and safety checks during agent training, proof search, tool calls, and runtime policy enforcement. |
| **Zero-Knowledge Privacy & Alignment Contracts** | Shipped `Reveal` blinded commitments and `--stark-zk` odd-coset hiding outer proofs (`CertiFRI` interactive HVZK). | Multi-agent capability delegation and workspace isolation (`Lane`, `IxOS`). | **Human-auditable cryptographic alignment contracts:** contract schema binding `IxPL` behavioral/safety invariants to TruthLib anchors, `ElabClaim`/`PrintClaim` renderings, and `NonVacClaim` checks under `Reveal` and `--stark-zk` privacy. | **Agent execution & AI compliance:** neural/neuro-symbolic inference proving, action-level arguments, and multi-agent alignment protocols executing against TruthLib contracts. |

### 4.3 Shipped-vs.-Proposed Implementation Ledger

| Component | Status | Concrete Basis & Scope Disclosure |
|---|---|---|
| `IxON v5` $\alpha$-invariant DAGs, `IxCK` ZFC model & 108-role bindings (`v4.29`--`v4.36`) | **Shipped (Ix 0.5)** | Mechanized on Lean's three standard axioms, 0 `sorry`; checks 100% safe Mathlib; collapses 16.3% of named Mathlib declarations into shared alias fibers. |
| `ix_aggr` cross-toolchain `Catalog` / Shape-15 composition, `<500 kB` shrinker & 257 B `Ix.Margin` demo | **Shipped (Ix 0.5)** | 19-shape mechanized aggregation under one fixed verifying key; 4-hop shrinker emits `<500 kB` standalone STARKs; depth-8 Merkle table yields 257 B inclusion paths for up to 256 theorems. |
| `ElabClaim` / `ElabFLT` statement binding (252 B UTF-8 $\to$ 232 B IxON) | **Shipped (Ix 0.5)** | Pure statement-oriented `Ix.Frontend` compiled via `IxCCAiur` and dynamically linked to `AnthropicFLT`; covers a pure statement syntax subset rather than arbitrary tactic-driven Mathlib elaboration. |
| `Eval`, `Reveal`, and `--stark-zk` hiding outer zkSTARKs | **Shipped (Ix 0.5)** | `Eval` strong normalization certified via `EvalSound`; `Reveal` blinded field opening; `--stark-zk` backed by mechanized interactive HVZK on `CertiFRI`'s Lean `v6-zk` model. |
| **Universal Cross-Toolchain Omnilib + Root Consensus & Merkle Data Availability (`1--2 kB` paths)** | **Architecture & Agenda** | Composes shipped `IxON` + `IxCK` + `ix_aggr` `Catalog` across Mathlib, FLT, Navier--Stokes, GRH, and ecosystem packages (noting that 2026 Navier--Stokes and GRH formalizations are unrefereed developments checked relative to their stated definitions), adding epoch root consensus and Merkle tree DA over $2^{32}$--$2^{64}$ declarations. |
| **Pillar 1:** `PrintClaim` canonical round-trip pretty-printing & notation-pinned grammar profiles | **Proposed (TruthLib Agenda)** | Extends shipped `ElabClaim` / `Ix.Frontend` into a certified bidirectional parser/printer pair preventing Wiedijk's Pollack inconsistency inside linked `Aiur` circuits. |
| **Pillar 2:** Content-addressed statement audit closures ($\Delta(T)$) & minimal-core equivalence bridges | **Proposed (TruthLib Agenda)** | Defines canonical anchor registries, automated $\Delta(T)$ graph factoring, and `ix_aggr`-verified semantic-equivalence bridges atop `IxON` DAGs. |
| **Pillar 3:** `NonVacClaim` non-vacuity circuits & witness-carrying behavioral specifications | **Proposed (TruthLib Agenda)** | Composes new non-vacuity witness circuits with shipped `Eval` normalization checks to reject vacuous-premise reward hacking. |
| **Pillar 4:** Human-auditable cryptographic alignment contracts (`IxPL` $\to$ `TruthLib` $\to$ `ACAI`) | **Proposed (TruthLib Agenda)** | Specifies the public contract schema, selective-disclosure workflow (`Reveal`/`--stark-zk`), and governance interface consumed by `ACAI`. |

---

## 5. Section Outline (15-Page Target Budget)

Target length: **15.00 pages** single-column archival preprint (or **14--16 pages** LIPIcs / IEEE two-column / ACM `acmart`; references, grammar tables, and red-team exploit listings in appendices outside the page limit).

| Section | Budget | Core Technical Content & Organizing Questions |
|---|---:|---|
| **§1. Introduction: From Fermat's Margin (1637) to Descartes' Demon (1641)** | 1.75 pp | Historical framing: Fermat's proof-checking gap (`Ix`) and Descartes' specification-fidelity gap (`TruthLib`); why succinct proof checking and AI autoformalization shift attacks to the Pollack Gap; why a **single-zkSTARK omnilib** requires both **root consensus + Merkle data availability** (for `1--2 kB` marginal proofs) and **epistemic specification defenses**; shipped Ix 0.5 baseline vs. TruthLib agenda; summary of contributions. |
| **§2. Threat Model: Five Attack Surfaces of the Pollack Gap** | 1.75 pp | Formal security game for *Descartes' Demon* against a verifier holding a sound kernel and post-quantum zkSTARK verifier (`IxCK` + `IxVM`). Concrete taxonomy and minimal Lean/IxON examples across five vectors: (1) Unicode/homoglyph and notation/precedence spoofing, (2) elaborator ambiguity (implicit coercions, metavariable/typeclass drift, name shadowing), (3) transitive definition smuggling in deep import DAGs, (4) vacuous preconditions and degenerate models under automated/RL proving, and (5) alignment-specification explosion exceeding human review capacity. |
| **§3. Universal Cross-Toolchain Omnilib, Root Consensus & Merkle Data Availability** | 2.25 pp | Aggregating formalized Lean theorems across libraries and releases (`v4.29`--`v4.36` and subsequent toolchains), including Mathlib, Anthropic FLT, unrefereed 2026 Navier--Stokes and GRH formalizations, and TruthLib ecosystem packages, under **one recursively composed post-quantum zkSTARK root** via $\alpha$-invariant `IxON` DAGs, `IxCK` 108-role compatibility classes $K(B)$, and `ix_aggr` `Catalog` joins. Scaling beyond Ix's 257-byte 256-theorem demonstration to **`1--2 kB` Merkle inclusion proofs** (depth $d = 32\text{--}64$, $2^{32}\text{--}2^{64}$ declarations), and designing **canonical epoch root consensus** plus **Merkle inclusion data availability** (serving sibling paths, root STARKs, and pinned statement closures over content-addressed mirrors) so `1--2 kB` marginal proofs practically replace per-theorem `<500 kB` STARKs. |
| **§4. Pillar 1: Bidirectional Certified Elaboration & Canonical Printing (`ElabClaim` / `PrintClaim`)** | 1.75 pp | Building on shipped Ix 0.5 `ElabClaim`/`ElabFLT` (252-byte UTF-8 statement $\to$ 232-byte IxON commitment via `IxCCAiur` and `ix_aggr` dynamic linking). Notation-pinned, homoglyph-restricted grammar profiles $G$ (forbidding bidirectional overrides, mixed-script confusables, and unparenthesized precedence collisions); proposed `PrintClaim` circuit design; round-trip Pollack-immunity theorems ($\operatorname{elab}_G(\operatorname{print}_G(t)) = t$ and canonical injectivity modulo $\alpha$-equivalence). |
| **§5. Pillar 2: Statement Audit Closures ($\Delta(T)$) & Minimal-Core Equivalence Bridges** | 2.00 pp | Factoring any statement $T$'s transitive `IxON` dependency DAG relative to a consensus set $\mathcal{A}$ of canonical omnilib anchors into trusted anchors plus the novel delta $\Delta(T) = \operatorname{Closure}(T) \setminus \mathcal{A}$ (tracking axioms and opaque constants explicitly). **`ix_aggr`-composed minimal-core equivalence bridges** proving $T_{\mathrm{working}} \leftrightarrow T_{\mathrm{core}}$, allowing complex working formalizations (FLT, Navier--Stokes, GRH) to discharge statement review against compact, textbook-level definitions. |
| **§6. Pillar 3: Certified Non-Vacuity & Witness-Carrying Specifications (`NonVacClaim` + `Eval`)** | 1.75 pp | Characterizing vacuous-premise reward hacking ($P \to Q$ proved by rendering $P$ uninhabited or degenerate). Design of proposed **`NonVacClaim`** circuits requiring constructive premise witnesses, domain non-degeneracy proofs, and counterfactual boundary checks, composed via `ix_aggr` with shipped **`Eval`** strong-normalization behavioral tests. Explicit discussion of Gödelian undecidability boundaries (soundness of exhibited witnesses vs. incompleteness of general satisfiability). |
| **§7. Pillar 4: Human-Auditable Cryptographic Alignment Contracts (`IxPL` $\to$ `TruthLib` $\to$ `ACAI`)** | 1.75 pp | Contract format binding human-audited safety and behavioral specifications written in `IxPL` to consensus omnilib anchors, `ElabClaim`/`PrintClaim` canonical text, $\Delta(T)$ audit summaries, and `NonVacClaim` witnesses. Selective disclosure and zero-knowledge auditing via shipped **`Reveal`** commitments and **`--stark-zk`** hiding outer proofs, preserving confidentiality of proprietary proofs, weights, and private inputs while exposing exact public safety guarantees to `ACAI` verifiers. |
| **§8. Prototype Baselines, Case Studies & Evaluation Plan** | 1.25 pp | Empirical baselines from shipped Ix 0.5 (`ElabFLT` 252 B statement binding, Mathlib/Init+Std alias collapse and dependency-closure distributions, cross-toolchain `v4.29`--`v4.36` omnilib sizing across Mathlib + FLT + Navier--Stokes + GRH + 29-library TruthLib cohort), alongside TruthLib's evaluation plan: `1--2 kB` Merkle proof generation/DA retrieval latency, `PrintClaim` circuit cost, $|\Delta(T)|$ reduction via equivalence bridges, Pollack red-team suite results, and `NonVacClaim` filtering on synthetic reward-hacking benchmarks. |
| **§9. Related Work, Epistemic Boundaries & Conclusion** | 0.75 pp | Comparison with Pollack (1998), Wiedijk (2012), Formal Abstracts / Mathlib / AFP / Dedukti, PCC/FPCC, and AI-safety specification auditing; candid accounting of remaining human-trust and governance assumptions (consensus governance of canonical anchors and natural-language-to-anchor grounding); conclusion. |
| **Total (Main Text)** | **15.00 pp** | *(References, notation-pinned grammar rules, and Pollack-gap exploit catalog in appendices outside page limit)* |
