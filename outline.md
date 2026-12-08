# Ix: But It Does Fit in the Margin!
*Argument-Carrying Code with Certified zkSTARK Compilation*

## Abstract

Around 1637, Fermat wrote a note in the margin of Diophantus's Arithmetica
claiming: (1) $a^n + b^n = c^n$ has no positive integer solutions for $n > 2$ and (2) a
"marvelous proof" too large for that margin. Wiles proved (1) in 1994, and
Anthropic PBC formalized it in Lean in 2026 using AI. As autoformalization makes
proofs abundant, verification becomes a bottleneck. Succinct zero-knowledge
arguments of Lean 4 typechecking refute (2), enabling efficient
privacy-preserving deployment of formal proofs in resource-limited contexts and
realizing a practical "argument-carrying code" instantiation of Necula and Lee's
proof-carrying code paradigm.

We present Ix, an argument-carrying code system. The Ix Certified Compiler
(IxCC) compiles Lean programs to Ix Objective Notation (IxON), an $\alpha$-invariant,
content-addressed format checked by the Ix Certified Kernel (IxCK), proven
sound relative to ZFC with countably many inaccessible cardinals; IxCC also
supports certified elaboration binding a Lean syntax subset directly to IxON
commitments. IxCC compiles IxON to zero-libc x86-64 binaries and AIR circuits
via Aiur, a multi-field verified zkDSL. Compiling IxCK yields IxVM, a certified
universal zkVM supporting recursive aggregation of dynamically linked circuits
under a fixed verifying key. Over CertiFRI, a Lean-verified STARK protocol on
Goldilocks $\mathbb{F}_{p^3}$, IxVM compresses Mathlib typechecking into a sub-500 kB
zkSTARK in under an hour on one Blackwell GPU, with $\approx$128-bit
Johnson-bound ROM and $\approx$64-bit QROM security. Pairing-based zkSNARKs
reach sub-kilobyte proofs via trusted setups but are quantum-insecure. Instead,
Ix amortizes an aggregated zkSTARK via transparent Merkle inclusion: a
256-theorem table gives each a 257-byte path, so Fermat could have fit
post-quantum evidence of his "marvelous proof" in his 262-byte margin note!



---

## Document Metadata, 16-Page Budget, and Asset Index

- **Authors:** J.C. Burnham, G.A. Barreto, A.L. Paulino, S.B. Burnham *(Argument Computer Corporation)*
- **Target Format:** Single-column archival preprint (`article`, 11 pt, centered 6" × 9" text block on US Letter; **16.00 pp** main text including title, abstract, figures, and tables; references and Appendices A–C outside the page limit).
- **Release Baseline:** Ix **Release 0.5** (`v0.5.0` architecture: transparent post-quantum `CertiFRI` zkSTARKs `--stark` / `--stark-zk` + 257-byte BLAKE3 Merkle margin amortization as the sole production proof endpoint; pairing SNARKs demoted to `--allow-legacy`).
- **Synchronized Paper Assets:**
  - Vector TikZ/PGF sources: `figures/fig1_architecture.tex` … `figures/fig5_dynlink_elab.tex` (synchronized with inline Mermaid previews below; see `figures/README.md`).
  - Manifest-driven reproducible numbers & tables: `data/v05_manifest.schema.json`, `data/v05_manifest.json`, `scripts/gen_paper_assets.py`.
  - Claims & bibliography ledgers: `claims.md`, `references.bib`.
  - Companion PL paper: `outline_ixpl.md` (*The Ix Programming Language*: `Ix.Frontend`, `IxVCS`, `IxStore`, `Lane`, and surface `Ix.Modes` metatheory).

### Main-Text Page Budget (16.00 pp) & Appendices

| Section | Title | Budget | Key Visuals & Tables |
|---|---|---:|---|
| **Title & Abstract** | *Ix: But It Does Fit in the Margin!* (1,888-char ASCII abstract) | *(in §1)* | — |
| **§1** | Introduction: From Proof-Carrying Code to Argument-Carrying Code | 2.00 pp | Figure 1 |
| **§2** | Background and Related Work | 1.25 pp | Table 1 |
| **§3** | Certificate Contract, IxON, and Certified Lean 4 Typechecking (`IxCK`) | 2.00 pp | — |
| **§4** | `IxCC`: Certified Multi-Target Compilation (`Lean → IxON → {x86-64, Aiur}`) | 2.25 pp | Figure 2 |
| **§5** | Compiled `IxVM`, `CertiFRI`, and Post-Quantum Soundness | 2.25 pp | — |
| **§6** | Recursive Aggregation, Dynamic Linking, Certified Elaboration, & Marginal Compression | 2.00 pp | Table 2, Figures 4–5 |
| **§7** | End-to-End Formal Assurance & Trust Architecture | 1.25 pp | Figure 3, Table 3 |
| **§8** | Evaluation — Headline Results | 2.00 pp | Tables 4–7 |
| **§9** | Limitations, Future Work: Ix 1.0, and Conclusion | 1.00 pp | — |
| **Main Text Total** | **§§1–9** | **16.00 pp** | **5 Figures, 7 Main Tables** |
| **Appendix A** | IxON — Wire Specification, Compact Margin Format, Worked Example, and Format Comparison | *outside* | TagN, Expr, Const, Claim, & Format Tables |
| **Appendix B** | IxCC — IR Ladder, Dual Lowering, Compiled Verifier, and Full Compiler Benchmarks | *outside* | `OuterCompiled`, 34×10 K1–K5/`IxMP` Suite, `IxVM-C` vs. `IxVM-HW` |
| **Appendix C** | IxVM Proofs — Mechanized Theorem Inventories, TruthLib Prototype Completeness, Hardware Normalization, and Reproducible 0.5 Build | *outside* | Tables C.1–C.5, 29-Library Cohort, AWS EC2 Tiers |

### Figures Index (Inline Mermaid Previews & Vector TikZ Sources)

| Figure | Placement | Description | TikZ Source |
|---|---|---|---|
| **Figure 1** | §1.4 | Unified Ix 0.5 and Argument-Carrying Code architecture | `figures/fig1_architecture.tex` |
| **Figure 2** | §4.2 | `IxCC` multi-target produce-and-recheck IR and grounding ladder | `figures/fig2_ixcc_ir_ladder.tex` |
| **Figure 3** | §7.1 | End-to-end `IxVM` consistency proof stack (`No-False` chain) and trust boundaries | `figures/fig3_ixvm_proof_stack.tex` |
| **Figure 4** | §6.4 | 4-hop compiled shrinker (`LeanTiling2V1`) and 257-byte transparent Merkle margin amortization | `figures/fig4_shrinker_margin.tex` |
| **Figure 5** | §6.2 | Dynamic circuit linking (`ix_aggr` Shapes 17–18, `EvalAbi`) and certified statement elaboration (`ElabClaim`) | `figures/fig5_dynlink_elab.tex` |

### Tables Index (Main Text & Appendices)

| Table | Placement | Scope |
|---|---|---|
| **Table 1** | §2 | Comparative matrix across ZK proof checkers, RISC-V zkVMs, verified host kernels, verified compilers, FRI/STARK formalizations, content-addressed formats, and Ix 0.5 |
| **Table 2** | §6.1 | Multi-toolchain 108-role bindings and cross-toolchain aggregation across Lean `v4.29.0`–`v4.36.0` under one fixed VK |
| **Table 3** | §7.2 | Unified seven-layer trust architecture and explicit boundaries of Ix 0.5 |
| **Table 4** | §8.2 | Multi-hardware AWS EC2-normalized whole-library proving (`Init+Std`, `Mathlib` across `g7e.8xlarge`, `g7e.24xlarge`, `p5en.48xlarge`, `r8i.16xlarge`) |
| **Table 5** | §8.3 | Flagship 2026 frontier formalizations on `g7e.24xlarge` (`AnthropicFLT`, `ElabFLT`, OpenAI `NavierStokesAndEuler`, full Alpoge `Riemann`, extracted minified `GRH`, 257 B margin) |
| **Table 6** | §8.4 | Headline `IxCC` native compiler ladder (34 fixtures × 10 compilers, K1–K5 / `IxMP`) and `OuterCompiled` EP1 balanced STARK verifier ELF + `.ix.cert` mode `0x02` |
| **Table 7** | §8.5 | Headline IxON v5 serialization & hashing summary (vs. `.olean`, `lean4export`, `HashMath` Mode A/B) and matched prior-system comparisons (`zkPi`, `SP1`/`ZisK`, `con-leche`/`con-ron`) |
| **App. A Tables** | Appendix A | `TagN(0/2/4)` rungs, expression flags, constant payloads, claim/proof wire framing, and full multi-format comparison (`HashMath`, `.olean`, `lean4export`, `.mmb`, `lean2dk`) |
| **App. B Tables** | Appendix B | `OuterCompiled` verifier metrics, full 34-fixture × 10-compiler K1–K5/`IxMP` suite, K4 Pillars 1–3 ablations, and `IxVM-C` vs. `IxVM-HW` FFT & proof-LOC ablations |
| **Tables C.1–C.5** | Appendix C | `git grep`-verified mechanized theorem inventories across all layers, 29-library TruthLib prototype completeness schema, and AWS EC2 cost-normalization table |

---

## §1. Introduction: From Proof-Carrying Code to Argument-Carrying Code *(2.00 pp)*

### 1.1 Fermat's Margin and the Shifting Economics of Formal Verification
- **The three-way mathematical asymmetry:** Stating a proposition, discovering a proof, and independently verifying that proof occupy radically different resource regimes. Around 1637, Pierre de Fermat recorded a famous handwritten observation in his copy of Bachet's 1621 edition of Diophantus's *Arithmetica* (`diophantus1621arithmetica`), published posthumously by Samuel de Fermat in 1670 (`diophantus1670arithmetica`):
  > *"It is impossible to separate a cube into two cubes, or a fourth power into two fourth powers, or in general, any power higher than the second, into two like powers. I have discovered a truly marvelous proof of this, which this margin is too narrow to contain."*
  - Exact 262-byte ASCII Latin transcription (spaces and punctuation included; verified verbatim with `in duas eiusdem`):
    `Cubum autem in duos cubos, aut quadratoquadratum in duos quadratoquadratos & generaliter nullam in infinitum ultra quadratum potestatem in duas eiusdem nominis fas est dividere cuius rei demonstrationem mirabilem sane detexi. Hanc marginis exiguitas non caperet.`
  - Fermat's note makes two distinct claims: (1) $a^n + b^n = c^n$ has no positive integer solutions for $n > 2$, and (2) he possessed a "marvelous proof" too large to fit in that 262-byte margin. Andrew Wiles—with Richard Taylor—proved (1) in 1994 (published 1995, `wiles1995flt`, `taylor1995hecke`) across over a hundred pages of elliptic-curve and modular-form machinery.
- **Interactive theorem provers and Curry–Howard:** Grounded in the Curry–Howard correspondence (`wadler2015propositions`), interactive theorem provers descended from the Calculus of Inductive Constructions (`coquand1988coc`)—such as Rocq (`rocqHistory`) and Lean 4 (`moura2021lean4`, `ullrich2023frontend`)—reduce proof verification to typechecking a proof term in a small trusted *kernel*, shifting human trust from individual arguments to a single general-purpose checker.
- **Autoformalization flips the bottleneck from authoring to verification:** For decades, large formalizations—such as the four-color theorem (`gonthier2008fourcolor`), the seL4 microkernel (`klein2009sel4`), and CompCert (`leroy2009formal`)—were bottlenecked on multi-person-year specialist effort. In 2026, AI-assisted formalization has compressed authoring time by orders of magnitude:
  - Josef Urban reported ~130,000 lines of formal topology in Megalodon over two weeks for roughly \$100 in subscription charges (`urban2026topology`);
  - `LeanMarathon` produced 8,513 Lean 4 lines formalizing Erdős–Graham irrationality results in ~3 days for \$257.17 in API-equivalent usage (`zhang2026leanmarathon`);
  - Automatic textbook formalization produced 340 definitions and theorems (130,000 Lean lines) in one week at an estimated \$100,000 cached inference cost (\$430,000 uncached list price, `gloeckle2026textbook`);
  - Building on Mathlib (`mathlib2020`), Buzzard's Imperial College FLT project (`imperialflt`, `ukri2024formalisingfermat`), and `flt-regular` (`brasca2025regularflt`), Anthropic PBC formalized Fermat's Last Theorem in Lean 4 over 11 days using Claude agents (`anthropic2026flt`, `anthropic2026fltrepo`, alongside Vinogradov's Three Primes Theorem in 3 days on personal subscriptions);
  - Parallel 2026 unrefereed research formalizations have targeted results toward the Generalized Riemann Hypothesis (`grhlean2026`, `alpoge2026remark`) and finite-time blowup for forced 3D Navier–Stokes and 3D Euler equations (`openai2026nsrepo`, `openai2026nsblog`).
  - *(Economic caveat, per `literature.md`):* Subscription and inference tallies are case-study figures rather than full project budgets (excluding human setup, statement-fidelity review, and compute provisioning), and unrefereed 2026 research formalizations are treated strictly as stress-test workloads rather than peer-reviewed mathematical claims.
- **The consumer verification wall:** Cheaper proof generation amplifies *verification* cost. Anthropic's 13-million-line FLT development requires 5 h 32 m to build from scratch (96 jobs, 153 GB peak RAM); independently rechecking its 37.8 GB export requires 30 minutes with a patched `nanoda` kernel (`nanoda`, 16 threads, 40 GB RAM, excluding export) or 14 h 46 m with Lean's `comparator` (`comparator_fro`, 230 GB peak RAM) (`anthropic2026fltrepo`). Every downstream consumer, embedded device, or protocol verifier must otherwise repeat this $O(|E|)$ replay—and see the full proof term in cleartext.

### 1.2 From Proof-Carrying Code to Argument-Carrying Code
- **Refuting Fermat's second claim:** Succinct zero-knowledge arguments of Lean 4 typechecking (`goldwasser1989knowledge`, `bensasson2018stark`) collapse the verification asymmetry: a prover generates a compact, publicly verifiable cryptographic argument once, and any resource-limited verifier checks it in milliseconds without replaying or even inspecting the proof term.
- **Argument-carrying code (ACC):** Necula and Lee's *proof-carrying code* (`necula1997pcc`) and Appel's *foundational proof-carrying code* (`appel2001fpcc`) envisioned binaries and data arriving alongside machine-checkable proofs of their safety. Under Curry–Howard, mathematical theorems, executable programs, elaborated surface statements, and committed datasets inhabit the same dependent type theory. Replacing linear-size proof terms with succinct, composable zero-knowledge arguments (`chiesa2010pcd`, `bitansky2013recursive`) yields practical **argument-carrying code**: a theorem (identified by content hash or provably elaborated source text), a compiled zero-libc x86-64 executable, or a committed dataset can each carry succinct post-quantum evidence of its own correctness across trust boundaries.

### 1.3 The Proving-Performance / Formal-Soundness / Extensibility Trilemma
Realizing argument-carrying code for full Lean 4 confronts a three-way bind that no prior system resolves simultaneously:
1. **Proving performance (general-purpose zkVMs vs. specialized circuits):** Running a host typechecker inside a static RISC-V zkVM (`sp1Overview`, `zisk`) or a double-interpreted Lisp step circuit (`amin2023lurk`, `yatima`) routes every pointer chase, tag dispatch, and heap allocation through instruction fetch/decode and byte-addressed memory (or per-cell Poseidon hashing), inflating each Lean kernel reduction heartbeat to 97,000–162,300 RISC-V cycles even on compact binary inputs (§8) and exhausting host RAM on single `Init` theorems.
2. **Formal soundness under private witnesses (explosion resistance vs. manual proof burden):** Hand-written custom arithmetic circuits recover GPU proving speed, but under zero-knowledge/private witnesses any soundness bug admitting an inhabitant of `False` enables silent `@False.elim` (*ex falso quodlibet*) forgery of *any* public proposition without altering the statement. Yet manually verifying a hand-written Lean 4 kernel circuit (`IxVMRefinement`) required ~487k LOC of brittle, non-reusable per-circuit refinement proofs that break under every optimization.
3. **Extensibility under a fixed verifying key:** Monolithic fixed-circuit zkVMs cannot absorb new verified workloads—such as compiling a binary soundness-trailer checker (`verifySoundShipped`), proving human-readable source-statement elaboration (`ElabClaim`), or linking domain precompiles—without forking the VM and rotating verifying keys across every downstream verifier.

### 1.4 Unified Ix 0.5 Overview
- Ix resolves this trilemma via **certified multi-target compilation** from one $\alpha$-invariant, content-addressed representation (**IxON v5**) and one Mathlib-free certified Lean 4 typechecker (**`IxCK`**) through one produce-and-recheck certified compiler (**`IxCC`**) targeting *both* standalone zero-libc **x86-64 ELF64** binaries and multi-field circuits in **`Aiur`**, our formally verified zkDSL instantiated over **`CertiFRI`**:
  - Compiling `IxCK` through `IxCC` into `Aiur` produces **`IxVM`**, a single-source certified universal zkVM supporting 19-shape recursive aggregation (`ix_aggr`) and **dynamic circuit linking** under a fixed verifying key (powering proof-carrying native binaries and certified source-statement elaboration `ElabClaim` / `ElabFLT`).
  - Executing over **`CertiFRI`** on Goldilocks $\mathbb{F}_{p^3} = \mathbb{F}_p[X]/(X^3 - X - 1)$ with a 4-hop compiled shrinker compresses whole-library typechecking (e.g., Mathlib in under an hour on a single Blackwell GPU) into a single **sub-500 kB transparent post-quantum zkSTARK** (`--stark` / `--stark-zk`), verified either in Lean/Rust or by **`OuterCompiled`**—a standalone zero-libc x86-64 STARK verifier ELF compiled by `IxCC` itself.
  - Rather than relying on pairing-based zkSNARKs (whose trusted setups remain unsatisfying and whose elliptic-curve assumptions are quantum-insecure, demoted to `--allow-legacy` in §6 and §9), Ix achieves sub-margin evidence transparently by **amortizing an aggregated zkSTARK over a 256-theorem BLAKE3 Merkle table**: each theorem carries a **257-byte** transparent post-quantum inclusion path (`1 B index + 8 × 32 B siblings`), fitting strictly inside Fermat's 262-byte margin note.
- *Scope boundary with companion paper (`IxPL`):* Standalone programming-language ergonomics built atop this core—the full pure frontend (`Ix.Frontend`), semantic VCS (`IxVCS`), 4-tier content-addressed P2P store (`IxStore`), multi-agent proving workbench (`Lane`), and surface substructural mode metatheory (`Ix.Modes`)—are presented in a companion paper (`IxPL`).

#### Figure 1 — Unified Ix 0.5 and Argument-Carrying Code Architecture

```mermaid
flowchart TD
    L4["Lean 4 Formal Proofs, Programs, and Statements"]
    IXON["IxON v5 (.ixe, TagN 0/2/4, 5-Tuple Consts, BLAKE3, Sec. 7 Meta)"]
    IXCK["IxCK (Certified Lean 4 Typechecker, ZFC + omega inacc., VSet)"]
    FRONT["IxCC Shared Front-Half (Src -> SrcG -> Lam -> Anf -> Fir)"]

    subgraph TargetZK["Target 1: Backward-Sound ZK Pipeline (Formal Aiur)"]
        AIUR["IxCCAiur -> Formal Aiur (Multi-Field Verified zkDSL)"]
        IXVM["Compiled IxVM (22.5 MB Certified .ixa, Fixed Verifying Key)"]
        DYN["Dynamically Linked Circuits (ElabClaim, verifySoundShipped)"]
        AGGR["ix_aggr (19-Shape Recursive Aggregation over CertiFRI F_p^3)"]
        SHRINK["4-Hop Compiled Shrinker (LeanTiling2V1 -> Sub-500 kB zkSTARK)"]
        MARGIN["Ix.Margin (256-Theorem BLAKE3 Tree -> 257 B Path vs. 262 B Margin)"]
    end

    subgraph TargetNative["Target 2: Forward-Refined Native Pipeline (x86-64)"]
        X86["IxCC Native -> Zero-libc x86-64 ELF64 + .ix.cert Mode 0x02 Trailer"]
        VER["OuterCompiled Zero-libc x86-64 STARK Verifier ELF (verifyEp1BalancedCompiled_eq)"]
    end

    L4 -->|"Ix.Cert (CompileCorrect)"| IXON
    IXON --> IXCK
    IXON --> FRONT
    IXCK -.->|"Compiled from single source"| FRONT
    FRONT -->|"Backward-sound lowering"| AIUR
    FRONT -->|"Forward-refined compilation"| X86
    AIUR --> IXVM
    AIUR --> DYN
    IXVM --> AGGR
    DYN --> AGGR
    AGGR -->|"CertiFRI v6 / v6-zk"| SHRINK
    SHRINK -->|"Single transparent zkSTARK"| MARGIN
    X86 -->|"Dogfooded verifier ELF"| VER
    SHRINK -->|"Sub-500 kB zkSTARK"| VER
    MARGIN -->|"257 B Merkle inclusion"| VER
```

**Caption:** *Unified Ix 0.5 and Argument-Carrying Code architecture.* Lean 4 environments compile to content-addressed IxON v5 via `Ix.Cert` (`CompileCorrect`). A single certified Lean 4 typechecker (`IxCK`) serves both as a standalone host checker and as source input to `IxCC`'s shared front-half, which branches into two certified backends: (1) Formal Aiur (`IxCCAiur`), producing both the compiled universal `IxVM` (under a fixed verifying key) and dynamically linked circuits (`ElabClaim`, `verifySoundShipped`) aggregated by 19-shape `ix_aggr` over `CertiFRI` on Goldilocks $\mathbb{F}_{p^3} = \mathbb{F}_p[X]/(X^3 - X - 1)$, compressed by the 4-hop `LeanTiling2V1` shrinker into a sub-500 kB transparent post-quantum zkSTARK and amortized via `Ix.Margin` to 257 B per theorem; and (2) zero-libc x86-64 ELF64 executables with `.ix.cert` mode `0x02` trailers, including the dogfooded certified STARK verifier (`OuterCompiled`).

**Reading guide:** Solid arrows denote certified data and proof flow; the dashed arrow highlights that `IxVM` is compiled directly from `IxCK`'s verified Lean 4 source rather than hand-written in a circuit DSL. Both the final transparent zkSTARK and amortized 257 B Merkle inclusion proofs are checked by the zero-libc `OuterCompiled` verifier binary.

### 1.5 Contributions
Aligning directly with the paper's abstract, Ix 0.5 makes four contributions:
1. **Explosion-resistant certificate contract, IxON v5, and certified Lean 4 typechecker `IxCK` (§3, Appendix A):** We formalize an argument-carrying certificate contract covering theorems, evaluations, binary trailers, and elaborated statements; design **IxON v5**, an $\alpha$-invariant content-addressed binary format with bijective `TagN(0/2/4)` coding, certified 3-phase subterm sharing, decoupled metadata, and unhashed §7 circuit directives; and build **`IxCK`**, a Mathlib-free certified Lean 4 typechecker (extending `con-leche` with Géran universe sublevels, 108-role multi-toolchain bindings across Lean `v4.29–v4.36`, and standalone `ixck` CPU binary) proved consistent relative to $\mathsf{ZFC}$ with $\omega$ inaccessible cardinals via pure-Lean Aczel `VSet` alongside certified Lean-to-IxON compilation (`Ix.Cert`).
2. **Unified multi-target certified compiler `IxCC` (`Lean → IxON → {x86-64, Aiur}`, §4, Appendix B):** We construct a produce-and-recheck compiler grounded directly in `IxCK`'s set-theoretic model (`IxCCGrounding` + Bridge V3 `KeptExactX`), featuring clocked traced semantics, escape-free `SrcShape` progress, Tier-2 kernel-checked `guess f c θ [θc]` advice, and a shared `IxON → Src → SrcG → Lam → Anf → Fir` front-half. Its **native x86-64 backend** emits standalone zero-libc ELF64 executables with verified inline RC, `@borrowed`, FBIP reuse, K4 unboxed scalar arrays (`.w8`–`.w64`), pure-Lean `IxMP`/`BigNat`, validated SSA `--opt`, 14-GPR IRC, Ring-0 SIP isolation, `.ix.cert` mode `0x02` trailers (`verifySoundShipped`), and **`OuterCompiled`**—our certified zero-libc x86-64 EP1 STARK verifier (`verifyEp1BalancedCompiled_eq`). Its **`Aiur` backend** lowers `Fir` to multi-field verified circuits via shape unboxing, `&D<d>` pointer boxing + `ptrEq`, `FuelErase`, `SplitFastpath`, `Depth` acyclicity, and `MultiStarkBridge` with zero per-circuit refinement proofs.
3. **Single-source compiled `IxVM`, dual ROM/QROM `CertiFRI`, dynamic linking, and 257-byte transparent margin amortization (§§5–6, Appendix C):** Compiling `IxCK` via `IxCC → Aiur` closes Squares 1–8 end-to-end (`CompiledDriverBridge`, `CompiledIxVM128`, `hRunTrans` discharged, live `[CERTIFIED]` `22.5 MB` `.ixa` under fail-closed `PinPolicy::CertifiedIxvm`), retiring ~487k LOC of hand-written `IxVMRefinement` (>640× per-circuit proof reduction). Over **`CertiFRI`** on Goldilocks $\mathbb{F}_{p^3} = \mathbb{F}_p[X]/(X^3 - X - 1)$, we establish **dual mechanized soundness proofs**—$\approx 128$-bit Johnson-bound classical byte-ROM (`127.71b` BLAKE3 ideal-sponge ceiling, `133b` RBR, `123–124b` compiled `IxVM` `VSet` `no-False`) *and* $\approx 64$-bit standard-QRO (`64.0b` concrete-bridge / `~61.7b` full-cap across inner `v6`, pre-adversary honest classical keygen, and 1-shard outer compact transparent + hiding ZK, plus formal `v6-zk` HVZK and constructive negative controls in `Audit05Qrom64`). Together with 19-shape `ix_aggr` dynamic linking (`ElabClaim`/`ElabFLT`, `verifySoundShipped`) and our 4-hop compiled shrinker, Ix delivers **transparent post-quantum zkSTARKs (`< 500 kB`) as its sole production endpoint** and achieves **257-byte transparent Merkle margin amortization** ($\le 262$ B) over a 256-theorem table.
4. **Whole-library, frontier-proof, and multi-compiler evaluation with transparent trust architecture (§§7–9, Appendices A–C):** We evaluate Ix across multi-hardware AWS EC2 clusters (`Init+Std` and Mathlib), `g7e.24xlarge` flagship formalizations (`AnthropicFLT` + `ElabFLT`, OpenAI `NavierStokesAndEuler`, full Alpoge `Riemann`, extracted minified `GRH`), 29 prototype `TruthLib` ecosystem libraries, Sam's 34-fixture × 10-compiler `IxCC` native ladder + `OuterCompiled`, and format/system baselines (`HashMath`, `.olean`, `lean4export`, `zkPi`, `SP1`, `ZisK`, `con-leche`, `con-ron`), backed by a manifest-pinned reproducible artifact pipeline, a 7-layer trust ledger, and an early-2027 **Ix 1.0** roadmap toward ~256-bit ROM / ~128-bit QROM and `< 100 kB` proofs via BLAKE2b-512 + $\mathbb{F}_{p^5}$ + Akita.

---

## §2. Background and Related Work *(1.25 pp)*

Ix synthesizes and advances six research communities—summarized in **Table 1**—that have historically progressed in isolation: recursive functional proving, ZK proof checking for formal logics, general-purpose RISC-V zkVMs, verified host typecheckers and compilers, mechanized FRI/STARK formalizations, and content-addressed code formats.

**Table 1 (`tab:related-work`): Comparison of Ix 0.5 Against Prior Systems Across Verification, Compilation, and ZK Proving Dimensions**

| System | Target / Logic | Execution / Backend | Formal Assurance | Post-Quantum & Soundness Proof | Scale & Speed | Succinct / ZK / Composable |
|---|---|---|---|---|---|---|
| **Lurk / Yatima / Lair** (`amin2023lurk`, `yatima`, `lair`) | Lurk Lisp / early Lean 4 | Lean-in-Lisp CESK circuit (Nova) $\to$ Lair Plonky3 LogUp | Partial prototype; unverified kernel circuit | Classical only (Nova/Plonky3); no mechanized IOP proof | Toy definitions only (double interpretation + per-cell Poseidon) | After Spartan / Optional / Step-fold (Lair: no proof rec.) |
| **zkPi / ZK-UNSAT / ZKSMT** (`laufer2024zkpi`, `luo2022unsat`, `luick2024zksmt_sec24`) | Lean 3 (partial Lean 4) / SAT / QF-SMT | Per-thm R1CS derivation tree (`zkPi`) / interactive VOLE | `zkPi` omits `Quot.sound`, univ. poly., $\eta$, strings; no model proof | `zkPi`: pairing/R1CS (non-PQ); VOLE: interactive designated-verifier | `zkPi`: 14.1% of 1k Mathlib sample ($\le 4.5$ m/thm); 62.6% OOM/timeout | `zkPi`: Yes / Yes / No (inlines defs); VOLE: Linear / DV / No |
| **SP1 / ZisK** running `Ixon-Rust`/`con-ron` (`sp1Overview`, `sp1hypercube2025`, `zisk`, `conron2026`) | Full Lean 4 (via guest binary) | General RISC-V zkVM (+ BLAKE3 precompile) | ISA chips verified (SP1 Hypercube vs. Sail); guest proof separate | Hash-based STARKs (classical); no QROM protocol proof; fixed VK | 97k–162k RISC-V cyc/hb; ZisK OOM $>143$ GB on single `Init` thm | Yes / Wrap only / Shard rec. (VK fixed per precompile set) |
| **Lean4Lean / `con-leche` / `con-ron` / Coq Coq Correct** (`carneiro2025lean4lean`, `conleche2026`, `conron2026`, `sozeau2020coqcoqcorrect`) | Full Lean 4 / Rocq (Gallina) | Verified host Lean 4 / Aeneas-Rust / OCaml checkers | Mechanized metatheory & $\mathsf{ZFC}$ model (`con-leche` base of `IxCK`) | N/A (deterministic host replay; no cryptographic argument) | 100% safe Mathlib in ~18 m (1 CPU `con-leche`); $O(\|E\|)$ consumer replay | No / No / No |
| **CompCert / CakeML / CertiCoq** (`leroy2009formal`, `kumar2014cakeml`, `paraskevopoulou2021certicoq`) | C / SML / Gallina | Native x86-64 / ARM / RISC-V (no ZK target) | Machine-checked compiler simulation; CakeML self-hosted | N/A (native execution only; no ZK circuits or STARK verifiers) | Production native C/ML/Coq speed (CakeML GC; CertiCoq via Clight/C) | No / No / Separate linking |
| **ArkLib / Garreta et al. / Marmsoler** (`arklib2025`, `garreta2025fri`, `marmsoler2026isabelle`) | Abstract FRI / STARK protocols | Lean 4 / Isabelle/HOL formalizations (no deployed prover/VM) | Mechanized round-by-round FRI/STARK soundness specs | Classical ROM / IOP only; no deployed QROM or end-to-end VM bridge | Specification-level (not bound to a GPU prover or Lean kernel VM) | Spec only |
| **Unison / HashMath** (`unisonBigIdea`, `schlesinger2026hashmath`) | Unison FP / Lean 4 ASTs | Content-addressed codebase / global subterm SHA-256 store | Unverified format / AST tooling (no certified kernel or ZK) | Collision-resistant hash only | `HashMath` shatters Mathlib to 101.1M entries (27.1× larger body vs. IxON) | N/A (storage/hashing layer) |
| **Ix 0.5 (`IxCK`)** | Full Lean 4 (`.ixe` v5) | Standalone CPU binary (`ixck`) extending `con-leche` | Mathlib-free `VSet` ZFC+$\omega$ inacc. model, `no-False`, `Ix.Cert` | Deterministic host checker (0 cryptographic assumptions) | 100% safe Mathlib (~6 m 32-CPU, ~20 m 1-CPU); `v4.29–v4.36` | No (host) / No / DAG + `IXHC` |
| **Ix 0.5 (`IxCC → x86-64`)** | Pure Lean / IxON v5 | Zero-libc ELF64 (RC, FBIP, K4 arrays, `IxMP`, `OuterCompiled`) | Produce-and-recheck + `IxCCGrounding` (`KeptExactX`) + `verifySoundShipped` | Proof-carrying `.ix.cert` mode `0x02` + certified PQ STARK verifier ELF | Competitive K1–K5 / `IxMP` native speed (`[TBD: v0.5 pin]`) | Proof-carrying trailer + zero-libc PQ verifier |
| **Ix 0.5 (`IxVM` over `CertiFRI`)** | Full Lean 4 (`.ixe` v5) | Compiled `IxCK → IxCC → Aiur` + `CertiFRI` $\mathbb{F}_{p^3}$ GPU STARK | Squares 1–8 closed (`CompiledDriverBridge`, `CompiledIxVM128`); 0 manual circuit proofs | **~128b classical ROM (`127.71b` BLAKE3 / `123–124b` `VSet`) + ~64b standard-QRO + `v6-zk` HVZK** | Mathlib $<1$ h on 1 Blackwell GPU (`[TBD: v0.5 pin]`); `<500 kB` STARK; **257 B** Merkle margin | **Yes / `--stark-zk` HVZK / 19-shape DynLink (fixed VK)** |

### 2.1 Five Thematic Lineages
1. **Direct lineage — `Lurk`, `Yatima`, and `Lair` (`amin2023lurk`, `yatima`, `lair`):** Ix is the scalable successor to our own prior work on `Lurk` and `Yatima`, which originated zero-knowledge type certificates for content-addressed Lean programs and first articulated the Fermat-margin application (`amin2023lurk` §5.2). Early `Lurk` folded a small-step Lisp CESK evaluator via Nova/SuperNova (`kothapalli2021nova`, `kothapalli2022supernova`) over a Poseidon-hashed heap; running `Yatima`'s Lean kernel inside `Lurk` suffered from *double interpretation* and per-allocation hashing, limiting it to toy definitions. `Lair` (`lair`), `Aiur`'s immediate predecessor, replaced Nova folding with a Plonky3 (`plonky3`) multi-table STARK connected by LogUp lookups (`haboeck2022lookups`) for recursive calls, but lacked recursive proof verification. Ix crosses the scalability boundary by compiling `IxCK` directly through `IxCC` into cost-grouped, hash-free pointer-heap `Aiur` AIRs with trace sharding and recursive aggregation.
2. **ZK proofs for formal logics (`laufer2024zkpi`, `luo2022unsat`, `luick2024zksmt_sec24`):** Independently, `zkPi` (CCS 2024) built a ZoKrates (`eberhardt2018zokrates`) / CirC (`ozdemir2022circ`) / Mirage (`kosba2020mirage`) R1CS circuit for Lean 3 (and partial Lean 4) derivation trees, also invoking Fermat's margin; however, its static template omits `Quot.sound`, universe polymorphism, recursive inductive indices, $\eta$-expansion, and native literals, inlines dependencies per theorem, and times out or OOMs on 62.6% of sampled Lean 3 Mathlib theorems. `ZK-UNSAT` and `ZKSMT` verify propositional/SMT proofs via interactive, linear-size designated-verifier VOLE without dependent types or $\beta\delta\iota\zeta$ conversion. Conceptually, Ix unites Foundational Proof-Carrying Code (`necula1997pcc`, `appel2001fpcc`) with Proof-Carrying Data (`chiesa2010pcd`, `bitansky2013recursive`, `chiesa2015cluster`).
3. **General-purpose RISC-V zkVMs (`sp1Overview`, `sp1hypercube2025`, `zisk`, `p3picus`):** RISC-V zkVMs execute unmodified Rust binaries and have advanced ISA-level circuit assurance (e.g., SP1 Hypercube's Lean 4 verification against Sail RISC-V and Picus determinism checks). Yet our matched benchmarks of a `no_std` Rust IxON kernel (targeting Aeneas-verified `con-ron`, `ho2022aeneas`) on SP1 and ZisK with BLAKE3 precompiles expose severe fetch/decode and byte-memory overhead (97k–162k cycles/heartbeat; ZisK OOM $>143$ GB on single `Init` theorems). Compiling `IxCK` directly to `Aiur` eliminates the RISC-V emulation layer while `ix_aggr` dynamic linking achieves zkVM extensibility without rotating verifying keys.
4. **Verified host checkers & verified native compilers (`carneiro2024lean4lean`, `carneiro2025lean4lean`, `conleche2026`, `conron2026`, `sozeau2020coqcoqcorrect`, `sozeau2020metacoq`, `carneiro2020mm0`, `leroy2009formal`, `kumar2014cakeml`, `anand2017certicoq`, `paraskevopoulou2021certicoq`):** `Lean4Lean`, `con-leche`, `con-ron`, `Coq Coq Correct`/`MetaCoq`, `MM0`, and `cake_lpr` (`tan2021cakelpr`) establish high-assurance host proof checking—with `con-leche` supplying the verified kernel base extended by `IxCK`—but still require $O(|E|)$ consumer replay. `CompCert`, `CakeML`, and `CertiCoq` verify native compilation (alongside reference-counting/reuse work in Perceus `reinking2021perceus`, Lean 4 `ullrich2019counting`, and modal memory in OxCaml `lorenzen2024oxidizing`, `oxcaml`, `ocaml`), yet target only native ISAs. `IxCC` is the first certified compiler targeting *both* zero-libc x86-64 binaries (including its own certified STARK verifier `OuterCompiled`) and multi-field ZK circuits from a single grounded IR.
5. **Mechanized FRI/STARK soundness & content-addressed code (`arklib2025`, `garreta2025fri`, `marmsoler2026isabelle`, `unisonBigIdea`, `maziarz2021hashing_pldi`, `schlesinger2026hashmath`):** Recent Lean 4 and Isabelle efforts (`ArkLib`, Garreta et al., Marmsoler) formalize abstract FRI/STARK classical soundness, whereas `CertiFRI` (`certifri2026`) mechanizes *both* classical byte-ROM Johnson soundness and standard-QRO post-quantum soundness + formal HVZK directly over the shipped Goldilocks $\mathbb{F}_{p^3}$ multi-circuit verifier wired into `IxVM`. On representation, `Unison` and Maziarz et al. pioneered $\alpha$-invariant hashing while `HashMath` shatters every Lean subterm $>33$ B into a global SHA-256 store (inflating Mathlib to 101.1M entries and defeating LZ77 compression by $27.1\times$ on compressed bodies vs. IxON's constant-level BLAKE3 + local sharing; Appendix A).

---

## §3. Certificate Contract, IxON, and Certified Lean 4 Typechecking (`IxCK`) *(2.00 pp)*

### 3.1 Public Claims, Explosion-Attack Threat Model, and Privacy Boundary
- **Content-addressed claims and 65-byte contexts:** Every declaration and literal blob is identified by a 256-bit BLAKE3 digest (`oconnor2020blake3`), and every declaration set by a canonical domain-separated Merkle root $r$. Typing and evaluation claims are parameterized by a 65-byte context $\kappa = (\mathrm{spec}, \mathrm{binding}, \mathrm{axioms})$:
  - $\mathrm{spec}$ (32 B): fixed digest of Lean's 108 toolchain-independent primitive role specifications;
  - $\mathrm{binding}$ (32 B): digest of the environment's 108-role binding to a concrete Lean toolchain's `Init` prelude (or the 13-role *literal class* digest after cross-toolchain aggregation, §6);
  - $\mathrm{axioms}$ (1 B tag + optional 32 B root): Merkle root of extra axioms admitted beyond Lean's three standard axioms (`propext`, `Classical.choice`, `Quot.sound`), or `0x00` when none are permitted.
- **Unified argument-carrying claim algebra:**
  - Core typing claims: $q = \operatorname{Check}(\kappa, a, \alpha)$ (single constant address $a$, 101 B unconditional / 133 B conditional in v5 framing) and $q = \operatorname{CheckEnv}(\kappa, r, \alpha)$ (whole environment root $r$, optional dependency cutoff root $\alpha$ discharged during aggregation), committed via $d = H(\operatorname{encode}(q))$.
  - Companion claims spanning computation, data, binaries, and surface syntax: `Eval` (strong normalization $\operatorname{nf}(\mathrm{in}) = \mathrm{out}$, certified via `EvalSound` and Dynamic Circuit Linking), `Binding` (validating a toolchain's 108-role table against $\mathrm{spec}$), `Reveal` (selective blinded field opening $c = H(\mathtt{E1} \Vert s \Vert a)$), `Contains` (Merkle inclusion $a \in r$), `Catalog` (cross-toolchain composition), Dynamic Circuit Linking (`Shapes 17–18`, authenticating external `IxCC → Aiur` circuits under `EvalAbi`), and **`ElabClaim`** (binding a human-readable Lean source-text hash directly to its elaborated IxON address, closing the statement-reading TCB in §6).
- **Four-step consumer acceptance contract (walked through on `propId`):** For `propId` ($T = \forall (P : \mathrm{Prop}),\, P \to P$, proof $p = \lambda P\,h.\,h$, address $a$), a verifier holding trusted configuration $\theta$ (pinned `IxVM`/`ix_aggr`/shrinker VKs and consumer allowlist):
  1. Checks $\kappa.\mathrm{spec}$ matches the pinned 108-role spec and $\kappa.\mathrm{axioms}$ satisfies its axiom policy (typically `None`);
  2. Binds the intended statement $T$, its statement dependency closure, and safe `Theorem` declaration kind to $a$—either directly via IxON address/decompiled signature or via a companion `ElabClaim`;
  3. Verifies the cryptographic certificate (the sub-500 kB transparent zkSTARK—or a 257-byte Merkle inclusion path into a certified 256-theorem root—via Lean, Rust, or zero-libc `OuterCompiled`);
  4. Confirms no undischarged dependency cutoffs ($\alpha = \mathrm{None}$), unvalidated bindings, or unallowlisted linked circuits remain.
- **The explosion-attack (`False.elim`) threat model:** Under private witnesses, merely committing to public statement $T$ is critically insufficient: if *any* typechecker bug or under-constrained circuit allows a malicious prover to synthesize a private constant of type `False` (or private alias `def P : Prop := False`), the principle of explosion (`@False.elim` / `absurd`) proves *every* proposition $T$ without touching $T$'s statement bytes. Consequently, Ix's contract requires **model-backed circuit consistency**—proving that no accepted execution can inhabit `False` in any environment without breaking cryptographic soundness. Crucially, acceptance certifies that the environment admits a set-theoretic model under `IxCK`'s kernel rules (not acceptance by Lean's C++ binary).
- **Explicit privacy boundary (witness omission vs. cryptographic zero-knowledge):**
  - *Statement-level witness omission:* Public claims reveal only 32-byte addresses (or blinded `Reveal` commitments), never shipping proof bodies or private witness databases.
  - *Cryptographic zero-knowledge:* Formal cryptographic hiding is provided specifically by the single-circuit **`--stark-zk`** outer endpoint ($2\times$ odd-coset polynomial blinding, $W_R = 4$ randomizer columns, 16-byte BLAKE3-CTR Merkle leaf salts, backed by mechanized interactive HVZK in `CertiFRI`, §5.3) and blinded `Reveal` commitments. Intermediate multi-circuit `IxVM` shards and non-ZK `--stark` proofs expose active circuit masks and trace heights in cleartext and are therefore *succinct*, not zero-knowledge.

### 3.2 IxON v5: Content-Addressed Wire Format and Unhashed §7 Circuit Metadata
- **$\alpha$-invariant constants and `BinderBlock`/`PropWhen`:** Extending nameless binary lambda encodings (`debruijn1972nameless`, `tromp2006binary`), IxON represents elaborated universe levels, expressions, and declarations using de Bruijn indices, positional universe parameters, and 32-byte BLAKE3 dependency addresses. Each constant is a 5-tuple $C = (I, S, R, U, B)$: declaration payload $I$, local shared-subexpression table $S$, reference-address table $R$, canonical universe table $U$, and trailing `BinderBlock` table $B$ storing decided `PropWhen` codomain-sort zero-ness (`never`, `zero`, `ifAllZero`, `share`, `undecided`) plus compact binder mode bits (enabling certified $\beta$-reduction without re-annotation in `IxVM`, while remaining ignored by the mode-blind logical kernel). Across Mathlib, $\alpha$-invariant addressing collapses **16.3%** of named declarations into shared alias fibers (**19.8%** on `Init+Std`).
- **Bijective `TagN(0/2/4)` coding (NOT Elias delta):** IxON encodes counts, tags, and indices via a custom bijective variable-length integer family $\operatorname{TagN}(f)$ parameterized by header flag width $f \in \{0, 2, 4\}$ ($f = 4$ for expression/constant/claim tags; $f = 2$ for universe terms; $f = 0$ for counts/indices). Each of its six byte-width rungs ($1, 2, 3, 4, 5, 9$ bytes) starts at the exact cumulative capacity where the previous rung terminates, making every 64-bit encoding unique and forbidding non-minimal wire forms. *(Per `literature.md` Guardrail #9, `TagN` is a custom bijective length-prefix rung encoding, distinct from Elias delta coding.)*
- **Certified 3-phase subterm sharing (`IxSharingVerify`):** Within each constant, a machine-checked 3-phase optimizer (276 audited root theorems, 0 `sorry`) performs (1) uniform-width repeated-subexpression selection (exact subset search on components $\le 16$, deterministic greedy chaining above $16$), (2) top-8 1-byte `Share(0..7)` slot assignment + topological Kahn ordering, and (3) dynamic-programming rematerialization of any entry that fails to amortize its `TagN` reference cost. On Mathlib, this pass cuts constant bytes by **23.64%** over heuristic DAG sharing and yields `zstd -19` constant bodies **$4.79\times$ smaller than `.olean`** ($2.10\times$ for full anonymous `.ixe`, $1.52\times$ vs. `lean4export`).
- **Verbatim mutual/constructor order and `.ixe` v5 layout with unhashed §7 circuit metadata:** IxON preserves Lean 4's elaborated mutual-block and constructor order verbatim so synthesized recursors and auxiliaries align 1-to-1 with Lean's environment for surgery-free `CompileCorrect` (leaving order-independent canonicalization to pure elaboration in `IxPL`). An `.ixe` v5 file separates the anonymous checking prefix (`anon`: header, Merkle root, optional `main`, assumptions, optional role binding, and Segments 1–3 for blobs, length-framed constants, and reducibility hints) from nominal metadata (`meta`: Segments 4–6 for names, binder arenas, and blinded openings) and an optional **unhashed §7 binary circuit metadata trailer** (`Ix/Ixon/CircuitMeta.lean`, `TagN(4, 0xE, 24)` = `0xE8 0x10`) carrying `Ix.Circuit` scheduling directives and Tier-2 `guess` specifications *without altering a single constant digest or Merkle root* (omitted completely when absent).
- *Deep dive:* **Appendix A** specifies the full IxON `(0, 5)` wire grammar, traces a complete `propId` hex example, and compares IxON against `.olean`, `lean4export`, `HashMath` (Mode A/B), `.mmb`, and `lean2dk`.

### 3.3 `IxCK`: Mathlib-Free Certified Lean 4 Typechecking and Relative Consistency
- **Lean 4 typechecking architecture:** `IxCK` is a self-contained, **Mathlib-free** certified Lean 4 typechecker (`Ix.Kernel.Admission.checkBytes`, closure pinned in `IxCK.Kernel.Admission.ClosureManifest`) extending `con-leche` (`conleche2026`) over raw `.ixe` byte streams. Key additions over upstream `con-leche` include:
  - Géran's canonical universe-sublevel decision procedure (`geran`);
  - **108-role multi-toolchain schematic bindings (`v4.29–v4.36`)** validating primitive recursors, literal types, native operations, and standard axioms across Lean releases under one fixed specification digest (while tolerating Lean's 5 compiler-trust constants inertly in `installAnchors` and rejecting any safe reference to them);
  - Linear AST/decode depth bounds and strict separation of Segments 4–7 from kernel admission;
  - A standalone minimal-TCB CPU executable **`ixck`** (`ixck check`, `ixck verify-host`) linking only the certified kernel and minimal CPU support (excluding prover, networking, and CUDA) and emitting/replaying canonical `IXHC` v1 host admission receipts.
- **Theorem 1 (`IxCK` Relative Consistency & `Ix.Cert` Forward Export):** Strictly within Lean's three standard axioms `[propext, Classical.choice, Quot.sound]` (0 `sorry`, independently rechecked by `lean4checker` and `IxCK` self-check):
  - **`checkBytes_has_model` & `checkBytes_no_proof_of_False`** (`Ix/Cert/Statement.lean`): Any `.ixe` byte stream accepted by `Ix.Kernel.Admission.checkBytes` decodes canonically to an IxON environment admitting a set-theoretic model (`Ix.Kernel.Model V env`) and containing no constant of type `False`.
  - **Foundational calibration (`IxCK/Kernel/SetTheory/Core.lean` & pure-Lean Aczel `VSet`):** `Ix.Kernel.SetTheory` axiomatizes $\mathsf{ZF}^-$ plus an $\omega$-chain of Grothendieck universes (`univChain 0 ∈ univChain 1 ∈ …`, matching Carneiro's `OmegaInaccessibles` hypothesis, `carneiro2019type`) and is realized *without Mathlib* by pure-Lean Aczel `VSet` (`aczel1978type`, `Ix.Kernel.VSet.OmegaUniverses`, `FiniteChain`). Because `Core.lean` operates inside Lean with `Classical.choice`, set-level choice (`IxCK/Kernel/SetTheory/Derive/Choice.lean`) is derived directly rather than duplicated as a class field—modeling Lean's `Classical.choice`—while Gödel's constructible universe $L$ establishes equiconsistency of $\mathsf{ZF} + \omega$ inaccessible cardinals with $\mathsf{ZFC} + \omega$ inaccessible cardinals. Thus `IxCK` is proven consistent relative to **$\mathsf{ZFC}$ with countably many inaccessible cardinals**.
  - **Certified Lean-to-IxON compilation (`Ix.Cert`):** `CompileCorrect` and `nominalPullback` (`Ix/Cert/Audit.lean`) prove forward compilation soundness from Lean 4 environments into $\alpha$-quotient IxON environments.

---

## §4. `IxCC`: Certified Multi-Target Compilation (`Lean → IxON → {x86-64, Aiur}`) *(2.25 pp)*

### 4.1 Produce-and-Recheck Architecture and Clocked Traced Semantics
- **Untrusted producers, kernel-verified recheckers:** Rather than verifying complex heuristic optimizers directly, `IxCC` separates each pass into an untrusted native producer (`Recheck.produce`) that computes aggressive lowering decisions (inlining, polyvariant specialization, register allocation, SSA rewrites, FBIP reuse, circuit grouping) and a small structural-recursion validator (`Recheck.run`, `Recheck.RcReplay.runRaw`, `Recheck.RcReplay.runUnified`, zero `HashMap`/`Json`) checked in Lean's kernel. Passes follow two verified patterns: **Style P** (proved sound for all producer choices) and **Style V** (proved validator with checked fallback).
- **Clocked traced semantics (`TLang`/`TSim`/`TRefines`):** Every IR in the compiler shares a uniform clocked traced operational semantics (`TLang`), modular step-simulation interface (`TSim`), and refinement preorder (`TRefines`) so pure transformations lift automatically (`TSim.ofPure`) and compose linearly across the entire ladder.

### 4.2 Shared Certified Front-Half (`IxON → Src → SrcG → Lam → Anf → Fir`) and Set-Theoretic Grounding

#### Figure 2 — `IxCC` Multi-Target Produce-and-Recheck IR and Grounding Ladder

```mermaid
flowchart TD
    subgraph Ground["Semantic Grounding (IxCK -> IxCC)"]
        MODEL["Ix.Kernel.Model V env (ZFC / VSet Semantics)"]
        BRIDGE["IxCCGrounding + Bridge V3 (KeptExactX)"]
        MODEL --> BRIDGE
    end

    subgraph SharedFront["Shared Produce-and-Recheck Front-Half (Recheck.produce / Recheck.run, TLang / TSim / TRefines)"]
        IX["IxON v5 Input"]
        SRC["Src + SrcShape (Escape-Free Progress)"]
        SRCG["SrcG (Tier-2 guess f c theta Advice)"]
        LAM["Lam (Level-Exact Erasure)"]
        ANF["Anf (Defunctionalization, 0-CFA, Direct Calls)"]
        FIR["Fir (Typed Value Shapes)"]
        IX --> SRC --> SRCG --> LAM --> ANF --> FIR
    end

    BRIDGE -->|"Denotational grounding"| SRC

    subgraph NativeTarget["Target 2: Forward-Refined Native x86-64 Backend"]
        OWN["Own (Inline RC, Borrows, FBIP Reuse)"]
        CFG["Cfg (K4 Unboxed Scalar Arrays, IxMP BigNat)"]
        LIR["Lir / Opt (Validated SSA GVN, LICM, BCE)"]
        XV["Xv (14-GPR IRC Register Allocator)"]
        ELF["X86 ELF64 (Zero-libc Binary + .ix.cert Trailer)"]
        OWN --> CFG --> LIR --> XV --> ELF
    end

    subgraph AiurTarget["Target 1: Backward-Sound Formal Aiur Backend"]
        TLO["TypedLower (Shape Unbox, Pointer-Box, PtrEqReflect, FuelErase)"]
        OPT["PartialEval, SplitFastpath, Grouping, DegreeBudget"]
        AIR["Formal Aiur AIR + Depth Acyclicity -> MultiStarkBridge"]
        CERT["CompiledCert (Certified .ixa Circuit Package)"]
        TLO --> OPT --> AIR --> CERT
    end

    FIR -->|"Forward refinement"| OWN
    FIR -->|"Backward soundness"| TLO
```

**Caption:** *`IxCC` multi-target produce-and-recheck IR and grounding ladder.* Untrusted optimization passes (`Recheck.produce`) emit witnesses checked by verified recheckers (`Recheck.run`) over clocked traced semantics (`TLang`, `TSim`, `TRefines`). `IxCCGrounding` and Bridge V3 (`KeptExactX`) connect `IxCK`'s set-theoretic model (`Ix.Kernel.Model`) to escape-free `Src`/`SrcShape`, followed by relational `SrcG` (`guess f c θ`), `Lam`, `Anf`, and typed `Fir`. From `Fir`, the compiler splits into forward-refined native x86-64 compilation (`Own`/FBIP, `Cfg` with unboxed scalar arrays and `IxMP`, validated SSA `Lir`, `Xv` 14-GPR IRC, and zero-libc ELF64) and backward-sound Formal Aiur lowering (`TypedLower`, pointer boxing with `PtrEqReflect`, `FuelErase`, `PartialEval`, `SplitFastpath`, `Grouping`, `DegreeBudget`, `Depth` acyclicity, `MultiStarkBridge`, and `CompiledCert`).

**Reading guide:** Read top-to-bottom from `IxON v5` through the shared front-half to `Fir`, then down either backend column. The left branch preserves forward behavioral refinement for standalone x86-64 binaries (including `OuterCompiled`), while the right branch establishes backward trace soundness for zero-knowledge AIR circuits (including `IxVM`, `ElabClaim`, and `verifySoundShipped`).

- **Five-stage shared lowering ladder:**
  1. **`IxON → Src` + Escape-Free `SrcShape`:** Ingests closed, relevance-annotated IxON terms with an equation/unfolding table (`Src`, lazy sparse `casesOn` avoiding $\Theta(n^2)$ blowups). Static shape checking (`IxCC.SrcShape`, `neverStuck_checked`) enforces *escape freedom*—ensuring erased proofs, types, and universe levels never flow into runtime values—and proves source progress, eliminating the "source goes wrong" escape clause on *both* targets.
  2. **Tier-2 Kernel-Checked Advice (`Src → SrcG`, `guess f c θ [θc]`):** Registers computable Lean functions $f$ paired with a Boolean verifier $c$, a non-circularity check, and a **kernel-checked uniqueness theorem** $\theta : \forall xs\,y\,w,\, c\,xs\,y\,w = \mathtt{true} \to y = f\,xs$ (with `SrcShape` progress on $c$). On x86-64, `IxCC` compiles $f$ directly; on `Aiur`, the host executes $f$ as untrusted prover advice while the circuit checks $c$ in $O(1)$ rows—sharing cryptographic hints across both backends with zero TCB expansion.
  3. **Level-Exact Erasure (`SrcG → Lam`):** Drops proof and type-level positions into an untyped erased $\lambda$-calculus.
  4. **A-Normal Form & Zero Indirect Calls (`Lam → Anf → Fir`):** Performs bounded literal folding, CSE, closed-world defunctionalization (`Anf.Defun`), 0-CFA flow-oracle dispatch narrowing (`Narrow.Proof.run_refines`), and dead-parameter stripping, lowering into flat first-order procedures (`Fir`) annotated with checked `IxCC.Fir.Shape` value facts (`irr`, `enum`, `natLt b`, `word w`, `data d`, `arr e len`)—completely **forbidding indirect calls** on both targets.
- **Set-theoretic grounding (`IxCCGrounding` + Bridge V3 `KeptExactX`):** `readAligned`, `Adapt678` (`lawsNoCanon_of_model`), and Bridge V3 (`KeptExactX`) prove that operational `Src` evaluation of every `IxCK`-accepted declaration denotes the exact same set in every `Ix.Kernel.Model V env`. Composing grounding with the two backends yields **Theorem 2**:
  - *(a) Native forward grounding (`verifySound_sound` / `verifySoundShippedMode02_sound`):* Any shipped x86-64 ELF64 binary accepted by `IxCC`'s binary checker obeys syscall confinement, never enters an unspecified machine state, and outputs a value denoting the exact same set as the Lean term in *every* `Ix.Kernel.Model`—with no source-IR operational escape.
  - *(b) `Aiur` backward circuit soundness (`typed_circuit_sound`):* Any accepted `Aiur` circuit execution over a valid read-only memory table implies a terminating `Fir` evaluation agreeing on all decoded inputs and outputs.

### 4.3 Target 1 — Native x86-64: Zero-libc ELF64, Proof-Carrying Trailers, and `OuterCompiled`
- **Honest TCB boundary:** Every **emitted** native x86-64 ELF64 executable—including our certified compiled EP1 STARK verifier `OuterCompiled`—links **zero C runtime, zero `libc`, and zero GMP**. By contrast, running the host `ixcc` compiler, certificate rechecker, or Lean-side verifier keeps the host Lean 4 compiler/runtime, GMP, and `glibc` in the TCB (§7).
- **Verified memory management, K4 scalar arrays, and `IxMP`/`BigNat`:**
  - *Inline RC, borrows, and FBIP (`Fir → Own → Cfg`):* Building on Perceus (`reinking2021perceus`) and Lean 4 RC (`ullrich2019counting`), `IxCC` certifies a 71-size-class cell allocator with an iterative $O(1)$-stack pointer-reversal deallocator, verified ownership/liveness (`IxCC.Own.Plain.checkOwned`), inline RC fast paths, interprocedural `@borrowed` parameters, dynamic and statically-unique FBIP in-place memory reuse, and unboxed 64-bit word registers.
  - *Certified contiguous & K4 unboxed scalar arrays:* Unified 3-word `header|size|cap` layout for boxed arrays, packed byte arrays/strings, and **K4 unboxed packed scalar arrays (`.w8`, `.w16`, `.w32`, `.w64` in `ArrayInline.lean`)**, backed by `arr_object_call_sound` and unified 12/12 RC replay (`IxCC.Recheck.RcReplay.runUnified`).
  - *Pure-Lean arbitrary-precision arithmetic (`IxMP` / `BigNat`):* Certified limb arithmetic (`IxMP.Spec`, `IxMP.Word`, `IxMP.Mpn`, `IxMP.Algs`, `IxMP.Int`, `IxCC.BigNat`) implementing Karatsuba/Toom-3 multiplication, Knuth Algorithm D (`knuth1997taocp2`) + Möller–Granlund 2-by-1 division (`moller2011division`), and Lehmer GCD, certified on the shipped CLI via `verifyExeBytes_bignat_sound` (retiring the legacy `--uncertified` hatch)—eliminating `libgmp` from emitted binaries.
- **Validated SSA optimization, 14-GPR IRC, Ring-0 SIP, and `.ix.cert` mode `0x02`:**
  - *Validated SSA `--opt` (`IxCC.Recheck.OptReplay`):* Untrusted GVN/CSE, LICM, Granlund–Montgomery constant-division magic (`granlund1994division`), and store-to-load/DSE validated per function via symbolic translation validation.
  - *14-GPR IRC & x86-64 emission (`Lir → Xv → X86`):* Chaitin–Briggs iterated register coalescing (`george1996iterated`) across 14 allocatable GPRs (reclaiming `rbp`), checked by `IxCC.Xv.Validate` + minimal spill-frame `IxCC.Xv.Stacking`, lowering to an unprivileged direct-control x86-64 subset (`plain_exe_sound`, `Rc.plain_exe_sound`) with guard-page + `seccomp` sandboxing and Singularity-style **Ring-0 SIP software isolation** (`admittedRing0Sip_multi_sip_frame`, `hunt2007singularity`) unlocked by zero indirect calls.
  - *Proof-carrying `.ix.cert` mode `0x02` trailers (`VerifySoundShipped`):* Separates `coreHash = H(zeroShdr(core))` from `envelopeHash = H(shipped_elf)` so a shipped binary can carry an embedded ZK proof of its own compilation soundness. Pure-algebraic `verifySoundShipped` (`verifySoundShippedMode02_sound`, zero string/JSON parsing) compiles cleanly to `Aiur` for dynamic linking in `IxVM` (§6).
- **Flagship Dogfooding Verifier — Certified Compiled EP1 STARK Verifier (`Ix.Cert.MultiStark.OuterCompiled`):**
  - Replacing the retired Nov-2026 BN254 `Groth16X86` demo as our headline native dogfooding milestone, `OuterCompiled` is a monomorphized, first-order, structurally-recursive twin of the transparent Endpoint 1 balanced STARK verifier (`Ix.Cert.MultiStark.OuterCompact.outerAccepts false "balanced"`).
  - Under **Path 1A** (`--rc on`, zero new trust), every Goldilocks field element in heap structures is stored as two `UInt32` halves (`F32`, `< 2^32 < 2^63` so tagged-word lowering never triggers 63-bit overflow) and unpacked into raw `UInt64` registers for modular arithmetic and bounded-fuel Euclidean inversion, paired with defunctionalized pure-`UInt32` BLAKE3 (`v6` domains) and indexed `ByteArray` framing (`[u32 vkLen][vk][u32 claimsLen][claims][u32 compactLen][compact]`).
  - **`verifyEp1BalancedCompiled_eq`** proves exact semantic equality `∀ bs, verifyEp1BalancedCompiled bs = verifyEp1BalancedSpec bs` strictly on `[propext, Classical.choice, Quot.sound]`. Compiled by certified `IxCC`, `OuterCompiled` produces a standalone zero-libc x86-64 ELF64 binary that verifies Ix's `< 500 kB` post-quantum zkSTARKs directly—removing the host Lean 4 runtime, GMP, and `glibc` from the **verification-time** TCB!

### 4.4 Target 2 — `Aiur`: Multi-Field Verified zkDSL Backend
- **Verified functional zkDSL (`Aiur`):** Compiles pure recursive functions, algebraic data types, tuples, arrays, and content-addressed read-only memory into multi-circuit AIRs over Goldilocks $\mathbb{F}_p$ (and generically over BN254/BLS12-381 $\mathbb{F}_r$). Every reachable function compiles to an AIR chip emitting one trace row per distinct call with LogUp multiplicity $m \ge 1$, supporting recursion without static unrolling.
- **Call-depth acyclicity (`Aiur.Optimized.Depth`):** Unconstrained LogUp multiplicities permit self-justifying cyclic memoization tables for divergent loops. `Aiur` rules out cyclic forgery via static SCC ranking, 24-bit gap range checks ($N \cdot 2^{24} \le 2^{63} < p$), and machine-checked depth-word omission on structurally/countdown-recursive functions (`Depth.Structural`).
- **Six composable backward-sound passes (`Fir → Aiur`, zero per-circuit refinement proofs):**
  1. *Shape-directed unboxing (`TypedLower`, `TypedBackward`, `PolyShapeInfer`):* Erased values take 0 columns, enums 1 column, bounded naturals $\le 2^{56}$ 1 field element with interval-tracked lazy range checks, `U8`–`U64` + `BigNatLower` unboxed arithmetic, and Steensgaard polyvariant container unboxing (`Option`, `List`, `Prod`, `Except`).
  2. *Pointer-boxed recursive ADTs (`&D<d>`) & $O(1)$ `ptrEq`:* Passes wide/recursive ADTs (`Expr`, `Level`, `FinalTrie`) as 1-column RO memory pointers, matching hand-written pointer-heap width while unlocking $O(1)$ structural equality short-circuits (`PtrEq`).
  3. *Certified `FuelErase` & `DeadFieldErase`:* Eliminates decreasing `fuel` parameters on guarded walks so `Aiur`'s global call-table memoization hits across call depths, and strips unread fields automatically.
  4. *Certified IR & chip optimizations (`InlineFuse`, `PartialEval`, `FieldLower`, `SplitFastpath`, `Grouping`, `DegreeBudget`):* Sharing-aware inlining & ARX peepholes; heap-dereferencing partial evaluation; ambient-field lowering; hot/cold fast-path outlining (`SplitFastpath`); $O(K)$ prefix-sum selector-exclusion grouping; and quotient-aware per-chip degree budgets.
  5. *Verified intrinsics & Tier-2 advice (`GuessLower`, `WitnessIO`, `Blake3KeyedSpec`):* Certifies all 11 `v6`/`v6-zk` BLAKE3 key-derivation domains, existential NP soundness for hash-authenticated witness channels, and lowering of `guess f c θ [θc]` into checked advice calls.
  6. *Row-level AIR bridge & self-contained certificates (`Aiur.MultiStarkBridge`, `IxCC.AiurBackend.CompiledCert`, `EvalAbi`):* Connects lowered AIR equations, boolean enables, and telescoped RO memory back to `Aiur` evaluation (`Plan.checkMemo → Eval`), packaging pinned `.ixa` artifacts (`TypedCert`, `AliasedTypedCert`) and custom ABI wrappers (`EvalAbi`) ready for `ix_aggr` dynamic linking (§6).
- *Pointers:* Surface language tooling (`Ix.Frontend`, `IxVCS`, `IxStore`, `Lane`, `open scoped Ix.Modes`) lives in the companion **`IxPL`** paper; full IR pass inventories, `OuterCompiled` Path 1A details, and Sam's 34-fixture × 10-compiler benchmark suite appear in **Appendix B**.

---

## §5. Compiled `IxVM`, `CertiFRI`, and Post-Quantum Soundness *(2.25 pp)*

### 5.1 Single-Source Compiled `IxVM` (`IxCK → IxCC → Aiur`)
- **Compiling the certified kernel into a universal zkVM:** Rather than hand-writing a separate Lean 4 kernel in a zkDSL and maintaining hundreds of thousands of lines of brittle per-circuit refinement proofs, Ix 0.5 compiles `IxCK` itself through `IxCC → Aiur` into our production **compiled `IxVM`** (unified 8-scalar-field `--params-entry` ABI `d0..d7`, `ixvmClaimLength = 10`, with operational schedules stored in unhashed IxON §7 circuit metadata).
- **Single-source Mathlib-free kernel refinements (all `IxCK`-verified):**
  1. Pure immutable `KeyTrie`/`FinalTrie` environments ($O(\log N)$ lookups and a single shared pointer across declarations enabling cross-declaration `Aiur` memoization);
  2. `PropWhen` + `BinderBlock` certified $\beta$-reduction without subject reduction (validating authenticated binder metadata once in type inference);
  3. First-order monomorphic wiring (`NativeFast`/`CoreFast`) + `SilentM` error erasure + channel-7 modeled advice for mutual/nested inductives;
  4. Open-term `Rebase` (`RebaseAudit`, 51 axiom pins) + `FuelErase`, restoring $O(\text{DAG})$ hash-free pointer-heap memoization across binder depths (closed terms collapse to the empty context pointer; open terms canonically truncate to live bound variables);
  5. Certified primitive accelerations (`Nat`, `Int`, `String`/`Char`, `BitVec`) and fused authenticated `WitnessIO` (`IxonWire`).
- **Squares 1–8 closed end-to-end (`CompiledDriverBridge` & `CompiledIxVM128`):**
  - *Squares 1–7 (`IxCC.AiurBackend.Sq7Bridge`, `Aiur.MultiStarkBridgeExt`):* Closes forward completeness (`ix_to_aiur_forward_sq1_to_sq7_checkMemo`, `ix_to_aiur_forward_sq1_to_sq7_multistark`, zero `ptrEqFree` restriction) and Stage-2 rational LogUp soundness (`ixvmC_sound_of_stage2_segmented_goldilocks`, `typed_circuit_sound_big_of_vectorized_stage2_bounded_goldilocks`), enforcing **`S7-01`/`S7-02` K-lane weighted logical row accounting** (`totalWeightedRows = ∑_i H_i · K_i`, matching `MAX_BATCH_ROWS = 2^39`).
  - *Square 8 (`IxCCAiur.IxVM.CompiledDriverBridge` & `Refine.H3.CompiledIxVM128`):* Connects `Driver.frontCertified` + `Driver.linkTypedWithEnv` + `(evaluateCertifiedCutoverChecks ...).strictOk = true` + `CertifiedBindings23Cert` + `.ixa`/VK pinning directly into `CertiFRI`'s byte-ROM soundness with **zero open `hGate`, `hLow`, `hDepth`, `hbud`, or `hentries` hypotheses** (`compiled_ixvm_driver_single_run_soundness_strict`, `compiled_ixvm_driver_two_run_soundness_strict`), while **`hRunTrans` is completely discharged** via `IxCCTranslate` (`IxccAll.verify_run` / `verify_run_of_agrees`). Specializing via `CompiledIxVM128` yields concrete **124-bit single-run** (`compiled_ixvm_driver_certified_check_no_False_VSet_bits_124`) and **123-bit two-run** (`compiled_ixvm_driver_certified_two_run_no_False_VSet_bits_123`) **`VSet` `no-False` theorems** under `Ix.Kernel.VSet.OmegaUniverses`, strictly on `[propext, Classical.choice, Quot.sound]`.
- **Live `[CERTIFIED]` artifact, fail-closed admission, and >640× proof reduction:** Compiled `IxVM` ships as a live **`[CERTIFIED]` `22.5 MB` `.ixa`** package pinned via `.ixa.pin.json` and enforced by default in Rust under fail-closed **`PinPolicy::CertifiedIxvm`** (`crates/ixvm/src/pin.rs`, refusing any artifact missing certified `--params-entry` provenance or ABI invariants unless explicitly overridden via `PinPolicy::AllowUncertified`). Retiring ~25k LOC of hand-written `IxVM` and ~487k LOC of manual `IxVMRefinement` in favor of ~759 LOC of wrapper composition achieves a **>640× reduction in per-circuit proof burden** while allowing compiler passes (`SplitFastpath`, profile-guided grouping, `DegreeBudget`, `DeadFieldErase`) to outperform hand-written layouts (Appendix B).
- **Hashing architecture — BLAKE3 at coarse boundaries + hash-free pointer heap:** Confining 256-bit BLAKE3 strictly to I/O ingress and Merkle commitments while passing internal expression nodes as 1-column pointers on a 4-column RO heap yields a $1{,}850\times$ cell reduction over in-circuit per-node BLAKE3 and avoids both `HashMath`'s $27.1\times$ compressed wire blowup and algebraic cryptanalysis risks (`bariant2022algebraic`, `merz2026skipping`), field lock-in, and 10–70× slower CPU hashing of arithmetic sponges such as Poseidon2 (`grassi2023poseidon2`).

### 5.2 `CertiFRI`: Multi-Circuit STARKs over Goldilocks $\mathbb{F}_{p^3} = \mathbb{F}_p[X]/(X^3 - X - 1)$
- **Field and multi-circuit AIR design:** `CertiFRI` (`certifri2026`, building on `multistark`, `plonky3`, `bensasson2018stark`, `bensasson2018fri`, `ben2016bcs`) operates over the 64-bit Goldilocks base field $\mathbb{F}_p$ ($p = 2^{64} - 2^{32} + 1$, 2-adicity 32) with kernel-checked irreducible cubic extension **$\mathbb{F}_{p^3} = \mathbb{F}_p[X]/(X^3 - X - 1)$** ($|\mathbb{F}_{p^3}| \approx 2^{192}$), eliminating the ${\sim}2^{64}$ extension-field bottlenecks of quadratic extensions. User AIR constraints have degree $\le 3$; grouped multivariate LogUp (`haboeck2022lookups`) reaches degree $\le 5$, with verifier-enforced `MAX_BATCH_ROWS = 2^39` and `< 2^24` lookups/circuit preventing multiplicity wrap-around ($2^{63} < p$). Mandatory **Stage-1 pinning (`stage_1_pinning = 1`)** closes multi-shard Johnson-regime integer LogUp balance without exponential $L^{(\#\text{circuits}\cdot S)}$ blowup.
- **Vectorized ROM `C6` and `MEMSEG` trace sharding:** **Vectorized ROM (`RomLayout::Vectorized`, `C6`)** (`vectorized_rom_widthROM_valid`) horizontally packs $K = 8$ lanes for widths $w \le 4$ and $K = 4$ lanes for $5 \le w \le 12$, cutting `<ROM:3>` trace cells by ~51% and reducing `max_log` by 3. Across $K$ prover trace shards, Stage-1 Merkle roots bind into a shared batch preamble digest before sampling shared LogUp challenges $(\beta, \gamma) \in \mathbb{F}_{p^3}^2$, while `MEMSEG` telescoping (`+1` at `ptr`, `-1` at `ptr + 1`) enforces a single contiguous read-only address space $[0, N_w)$ across shards.
- **Multi-arity FRI profiles and GPU streaming with 3-tier CUDA LDE spill:** Using `FriBatching::Tensor`, 11 native BLAKE3 `derive_key` domains, and `capHeight = 0`, `CertiFRI` deploys binary FRI in inner `v6` layers (`lb=2, q=128, qpow=20, lfp=0`) and **multi-arity (2/4/8-ary) FRI** in Endpoint 1 outer compact profiles (`compact400KBBalanced`: `lb=4, q=58, qpow=28, lfp=8`; plus `compact400KBFast` and `ultraCompact400KBZk`). On GPU, compact row seeds expand directly in VRAM via compiled CUDA trace writers, paired with pinned staging buffers, sliding-window Stage-1 LDEs, fused CUDA Merkle hashing, and **3-tier CUDA LDE spill** (VRAM $\to$ pinned host RAM $\to$ disk, zero leftover spill files) to sustain whole-library proving within tight VRAM ceilings.

### 5.3 Dual Mechanized Soundness Proofs: ~128-Bit Classical ROM and ~64-Bit Standard-QRO
Release 0.5 ships **both** classical byte-ROM and post-quantum standard-QRO soundness proofs for the exact deployed Protocol `v6` (`Goldilocks^3` + 32-byte `BLAKE3-256` + `stage_1_pinning = 1`), mechanically axiom-pinned in `CertiFri.Audit05Qrom64`, `CertiFri.P3.GoldilocksExt3` (`GoldilocksExt3QromCompact.lean`), and `Ix.Cert.Release05.SecurityAudit` strictly on `[propext, Classical.choice, Quot.sound]` (0 `sorry`, 0 `native_decide`, 0 `bv_decide`):

1. **Proof 1 — ~128-Bit Johnson-Bound Classical Byte-ROM:**
   - Grounded in unconditional `CurveListCA` Johnson-regime proximity gaps (`ben2020proximity`, avoiding unproven beyond-Johnson conjectures) and Tier-2 `batchedLineListCA_of_curveListCA`, `CertiFRI` proves tightened **133-bit round-by-round (RBR) soundness** (`(3/4)/2^{133}`) for both inner `v6` (`rbrSound_sdoomedPinned_v6_553_133`) and multi-arity EP1 outer profiles (`rbrSound_sdoomedPinnedMulti_ep1_289_133` and 133-bit joint multi-arity PCS RBR in `GoldilocksExt3QromCompact.lean`), lifting into keyed byte-level verifier soundness (`verifyBytesPinned_soundness_v6_553_keyed_133`, `verifyBytesPinned_soundness_ep1Balanced_keyed_133_bounded`).
   - Accounting for 32-byte BLAKE3's $c = 3/2$ incremental sponge collision term gives an exact **127.71-bit** classical ideal-sponge ROM ceiling (and **123–124-bit** end-to-end compiled `IxVM` `VSet` `no-False` bounds in `CompiledIxVM128`, §5.1).

2. **Proof 2 — ~64-Bit Post-Quantum Standard-QRO Soundness (Concrete `SpongeDbBridge` Instantiation):**
   - Starting from Zhandry's Lemma 5 standard-QRO $\leftrightarrow$ compressed-oracle equivalence (`stdQro_eq_compressedOracle_advProb_co`, `stdQro_verifier_eq_compressedOracle`) and concrete `ForgePinned` QROM lifting (`forgePinned_implies_flip_or_collision`, `qrom_soundness_verifyBatchPinned`), `CertiFRI` **concretely instantiates `CertiFri.Qrom.SpongeDbBridge`** (`ConcreteBridge.lean`) via reversible oracle permutation over the concrete finite ideal-sponge + Merkle oracle—eliminating all abstract `SpongeDbBridge`, `CompInDomain`, and `hAcc` assumptions from the headline theorems:
     - *Unconditional full-cap `~61.7`-bit (`61.5b` / `61b` / `< 1`) standard-QRO:* Discharged directly from shipped verifier checks (`Pinned.keyOk` up to full $2^{30}$ Goldilocks trace capacity, zero `BatchLogDegLE` restriction: `innerV6_keyOk_stdQroFull`, `stdQroFull_verifyCompactSingle_imported_checked`, `stdQroFull_verifyCompactZk_imported_checked`).
     - *Tightened `64.0`-bit concrete-bridge standard-QRO (`≤ (M / 2^64)^2` / `≤ (7/8)(M / 2^64)^2`, `< 1`):* Proved across inner `v6` production shapes (`BatchLogDegLE 23`, `stdQro64_verifyBatchTensorPinned_v6_concrete_uncond_checked`) and all three 1-shard outer compact 8-ary presets, *both* transparent (`stdQro64_verifySingleMulti_compact400KBBalanced_fixedKeygen_uncond`) and hiding ZK (`stdQro64_verifySingleMultiZk_compact400KBBalanced_fixedKeygen_uncond`).
   - *Pre-adversary honest classical keygen:* When fixed-table Merkle roots are computed honestly before adversary query 0, the standard-QRO theorems strengthen existential field witnesses into full fixed-trace agreement, integer LogUp balance (`IntBalancedBy`), and base-field coefficients (`BatchStatementHoldsBase`, `OneShardStatementHoldsFieldPlain`, `OneShardStatementHoldsFieldPlainFixedZk`).
   - *Honest QRO model boundary:* The QROM theorems operate in the concrete finite ideal-sponge + Merkle standard QRO; lifting the byte-level BLAKE3 compression reductions from classical ROM to a byte-level QROM is tracked transparently in §7.

3. **Formal `v6-zk` Interactive HVZK (`--stark-zk`):**
   - For single-circuit 1-shard outer compact hiding proofs (`--stark-zk`: $2\times$ odd-coset polynomial blinding, $W_R = 4$ randomizer columns, 16-byte BLAKE3-CTR Merkle leaf salts), `CertiFRI` mechanizes both perfect algebraic HVZK (`v6Zk_alg_perfect_hvzk`) and full ROM interactive HVZK (`v6Zk_hvzk`, `goldilocksExt3_ultraCompact400KBZk_hvzk`, distinguishing advantage $\le N_{\mathrm{RO}} \cdot L_{\mathrm{unopened}} / 2^{128}$), alongside classical hiding soundness (`goldilocksExt3_ultraCompact400KBZk_sponge_blake3`) and the 133-bit RBR / 64-bit QRO hiding-soundness theorems above.

4. **Constructive Negative Controls (`CertiFri.Audit05Qrom64`):**
   - To prevent security overclaiming and formally justify our **Ix 1.0** upgrade path (§9), `Audit05Qrom64` proves exact mathematical impossibility boundaries for 32-byte BLAKE3 + $\mathbb{F}_{p^3}$:
     - `negControl_blake3_256_below_128_classical`: $3 \cdot (2^{128})^2 / 2^{257} = 3/2 > 1$ (exact classical ideal-sponge ceiling is `127.71b`, strictly below `128.0b`);
     - `negControl_blake3_256_below_128_qrom`: $16 \cdot (2^{85})^3 / 2^{256} > 1$ (32-byte BLAKE3 cannot reach 128-bit QROM BHT);
     - `negControl_fp3_below_100_qrom`: $p^3 < (2^{100})^2$ (cubic Goldilocks $\mathbb{F}_{p^3}$ cannot reach 100-bit QROM);
     - `posControl_blake3_256_headroom_at_64`: $128 \cdot (2^{64})^3 / 2^{256} = 2^{-57}$ (>19 bits of hash headroom at 64-bit QROM, even under conservative CMS19 constants).
   - Full theorem inventories across `IxCK`, `IxCC`, `Aiur`, Squares 1–8, `CompiledDriverBridge`, `CompiledIxVM128`, `CertiFRI` ROM/QROM/HVZK, and `OuterCompiled` are cataloged in **Appendix C**.

---

## §6. Recursive Aggregation, Dynamic Linking, Certified Elaboration, & Marginal Compression *(2.00 pp)*

Turning single-shard kernel proofs into a practical argument-carrying code primitive—one that scales to whole libraries (`Mathlib`, `AnthropicFLT`, `NavierStokesAndEuler`, `Riemann`/`GRH`), composes across Lean 4 releases without rotating verifying keys, links new certified circuits and statement elaborators, and fits post-quantum evidence inside Fermat's 262-byte margin—requires four tightly coupled layers: (1) our 19-shape recursive aggregator (`ix_aggr`), (2) dynamic circuit linking (`Shapes 17–18` + `EvalAbi`) showcasing proof-carrying native binaries and certified statement elaboration (`ElabClaim` / `ElabFLT`), (3) our 4-hop compiled outer shrinker (`LeanTiling2V1`) producing a single sub-500 kB transparent zkSTARK checked by the zero-`libc` `OuterCompiled` verifier ELF, and (4) 257-byte transparent BLAKE3 Merkle margin amortization (`Ix.Margin`).

### 6.1 19-Shape Recursive Aggregation (`ix_aggr`), Formal Soundness Closure, and Multi-Toolchain Bindings

Ix separates two orthogonal levels of decomposition: *logical environment sharding* across $M$ dependency-cut `CheckEnv` claims $S_1 \sqcup \cdots \sqcup S_M = E$, and *intra-claim trace sharding* (`VectorProof`) across $K$ prover trace shards bounded to host VRAM/RAM. Both levels—together with dynamically linked `Aiur` soundness certificates—are folded by a single heterogeneous recursive circuit (`MultiStark::ix_aggr`), compiled from pure Lean 4 through `IxCC` to `Aiur`.

**19-Shape Dispatch (`Shapes 0–18`) and Fixed Verifying-Key Root.**
`MultiStark::ix_aggr` takes an untrusted 1-byte selector choosing among exactly 19 zero-indexed aggregation shapes (`Shapes 0–18`, kernel-pinned by `aggregateSource_exact_19_shape_arms` in `Ix/Cert/Aggr/Shapes.lean`), outputting $H(\mathrm{allowed}) \mathbin{\Vert} H(\text{output claim})$ where the fixed 80-byte `allowed` blob commits solely to the verifying-key digests and entrypoints of `IxVM` and `ix_aggr`. Every recursive step checks that its child proofs bind the exact same `allowed` digest. The 19 shapes span seven families:
- **Pass-through wraps (`Shapes 0–1`):** Wrap a single `IxVM` or `ix_aggr` proof into the uniform aggregation statement.
- **Flat set union/difference joins (`Shapes 2–5`):** Open both canonical subject and assumption trees (`0xE2`) and check $S_{\mathrm{out}} = S_L \cup S_R$ and $A_{\mathrm{out}} = (A_L \cup A_R) \setminus S_{\mathrm{out}}$ via bytewise 32-byte address order (`aggrAssertUnion_sound`, `joinRel_of_aggrPair_checks`).
- **Structural $O(1)$-subject joins (`Shapes 6–9`):** Set $r_{\mathrm{out}} = J(r_L, r_R)$ in $O(1)$ BLAKE3 hashes and either carry each assumption in $A_L \cup A_R$ forward or discharge it via a verified Merkle inclusion path into $r_L$ or $r_R$.
- **Intra-claim `VectorProof` trace-shard recursion (`Shapes 10–12`):** Fold $K$ trace shards under a shared batch preamble digest by summing per-shard LogUp residuals in $\mathbb{F}_{p^3} = \mathbb{F}_p[X]/(X^3 - X - 1)$ (`aggr_range_leaf`, `aggr_range_join`, `aggr_range_root`), verifying $\sum_{k=0}^{K-1} r_k + r_{\mathrm{pub}} = 0$ at `[0, K)` (`verifyShapeRangeLeaf_sound`, `verifyShapeRangeJoin_sound`, `verifyShapeRangeRoot_sound`).
- **Once-per-aggregate role-binding discharge (`Shapes 13–14`):** Promote assumed-binding shards (validator `4`) to validated scope (validator `3`) by pairing them with a single $\operatorname{Binding}(\kappa.\mathrm{spec}, \kappa.\mathrm{binding})$ proof instead of re-checking 108 roles per shard.
- **Cross-toolchain literal-class and catalog joins (`Shapes 15–16`):** Discharge cross-toolchain dependencies across distinct role bindings sharing the same 13-role *literal class* $K(B)$ (`Shape 15`), or fold unconditional `CheckEnv`/`Catalog` claims across incompatible toolchains into a unified $\operatorname{Catalog}(r_{\mathrm{members}})$ root (`Shape 16`).
- **Dynamic circuit linking (`Shapes 17–18`):** Verify external `Aiur` proofs under a uniform security floor and discharge `Eval` assumptions into explicitly linked validator scopes (§6.2).

**Mechanized Aggregation Closure (`MonolithicRom`, `Blake3BindingOn`, H-2, H-4).**
Stage-isolated deterministic composition across all 19 shapes is mechanized in `Ix/Cert/Aggr/EndToEnd.lean` (`aggregated_root_sound`, `aggregated_root_checkEnv_sound`, `aggregated_root_catalog_sound`, `aggregated_root_dynamicLink_sound`) and bridged to concrete `Ix.Kernel.Model W` via compiled-leaf semantics (`acceptedAggrTree_compiledLeaf_yields_kernel_model` in `IxCCAiur/Compression/AggregateSpec.lean`). Release 0.5 closes four critical aggregation soundness surfaces without changing pinned verifying keys:
1. **Single-Oracle Shared-Log ROM (`MonolithicRom`):** `Ix/Cert/Aggr/MonolithicRom.lean` (`monolithic_aggrTree_rom_sound`, `monolithic_goldilocksExt3_blake3_256_classical_rate_127`) pins every Fiat–Shamir challenge query to a unique `(vkDigest, claims, commitments)` `ProofInstance`, eliminating the $-\log_2 M$ union-bound penalty across $M$-node aggregation DAGs under shared-log extraction `hExtract` (yielding $(Q + M_{\mathrm{verif}})\varepsilon_{\max} + c N^2 / |D|$, clearing `127.71 b` collision / `127.27 b` combined classical ROM on 32-byte BLAKE3). Separately, arbitrary-depth probabilistic PCD composition without `hExtract` or shard caps is proved in `Ix.Cert.Aggr.RecursionPcdDepth.ix_aggregation_consumer_sound_pcd_depth`, explicitly parameterized by `ChildKnowledgeAfter` and per-level extraction error $\kappa$ (§7.2).
2. **Finite-Domain BLAKE3 Binding (`Blake3BindingOn`):** `IxCCAiur/Compression/Refine/AggrTreePinned.lean` replaces global BLAKE3 injectivity axioms with a decidable, concretely inhabitable predicate `Blake3BindingOn tbl` over the observed preimage table `tbl` (proving `Blake3BindingOn tbl ∨ Blake3CollisionWitness tbl`), so any forgery of Merkle tree structure yields an explicit concrete BLAKE3 collision.
3. **Unconditional H-2 Closure (`RecursionMirrorH2`):** `IxCCAiur/Compression/Refine/Outer/EntryH2.lean` (`recursionMirrorH2_lenient`, `outerVerify_source_sound_closed`, `outerVerify_zk_source_sound_closed`) refines the deployed `MultiStark::verify_multi_stark_proof` circuit end-to-end onto its pure mirror `verifyMultiStarkProofPureF` with zero external `hMirror : RecursionMirrorH2` hypothesis.
4. **H-4 256-Bit ROM Acyclicity (`HashAcyclicity`):** `Ix/Cert/Aggr/HashAcyclicity.lean` (`wellFounded_logDep_of_not_hasBad`, `prob_not_wellFounded_logDep_digest_le`, `prob_aggrDerivation19_checkEnv_unsound_le`, `closedShardPartition_of_acyclic_shards`) discharges the `WellFounded Dep` and `ClosedShardPartition.dagClosed` obligations of sharded assumption discharge directly in the 256-bit ROM: any $Q$-query adversary referencing at most $R$ digests per preimage creates a hash cycle with probability at most $R Q (Q + 1) / (2 \cdot 2^{256})$, requiring zero circuit modifications to `ix_aggr`.

**Multi-Toolchain Verification under One Fixed VK (108-Role Bindings).**
Upstream `Init` edits across Lean 4 releases shift the 32-byte content addresses of primitive declarations (`Nat`, `String`, `Quot`, `Eq`, `Iff`, `Nonempty`, fast-path ops, standard axioms). Ix decouples *schematic role specifications* (`specDigest`: 108 closed schematic roles across 25 `block`, 33 `anchor`, 15 `ops`, 29 `eqns`, and 6 `axiom` slots in 77 dependency groups, pinning complete inductive blocks for `Nonempty` and `Iff` to rule out `Classical.choice`/`propext` explosion) from each toolchain's concrete *role-table binding* (`~2.8 KB` in the `.ixe` header). Across Lean `v4.29.0`–`v4.36.0`, a single `Binding` proof per toolchain discharges all shards via `Shapes 13–14`, while `Shapes 15–16` compose libraries across toolchains by comparing the 13-role *literal class* digest $K(B)$ (Table 2).

**Table 2: Multi-toolchain 108-role bindings and cross-toolchain aggregation under a single fixed `IxVM`/`ix_aggr` verifying-key pair across Lean `v4.29.0`–`v4.36.0`.**

| Lean Toolchain | Upstream `Init` Changes Affecting Role Closures | Binding Hash | Literal Class $K(B)$ | In-Circuit Composition (`ix_aggr`) |
|---|---|---|---|---|
| `v4.29.0` | Structural `Nat` recursion via `._f` auxiliaries; all `Nat` ops + `String`/`Char` shift | `[TBD: v0.5 pin]` | Distinct | Validated by Shape 14; joined into root `Catalog` via Shape 16 |
| `v4.33.1` (`AnthropicFLT`) | `Bool.and` and `dif_*` $\to$ `dite_*` shift bitwise `Nat` ops & `String.back`; implicit 13 roles unchanged | `[TBD: v0.5 pin]` | Shared w/ `v4.34.1` | Cross-toolchain assumption discharge via Shape 15 |
| `v4.34.0-rc2` (`NavierStokes`) | Release-candidate `Init` prelude; binding validated directly via `ix prove-binding` | `[TBD: v0.5 pin]` | `[TBD: v0.5 pin]` | Validated by Shape 14; Shape 15 or Shape 16 `Catalog` |
| `v4.34.1` (`Mathlib`) | Intermediate `Init` prelude prior to `Decidable` structure refactor | `[TBD: v0.5 pin]` | Shared w/ `v4.33.1` | Joined with `v4.33.1` via Shape 15 $\to$ class-scoped `CheckEnv` |
| `v4.35.0`–`v4.36.0` (`Riemann`/host) | `Decidable` refactored to structure (`decCases`); compiler-trust sentinels optional | `[TBD: v0.5 pin]` | Distinct | Validated by Shape 14; host baseline + `Catalog` via Shape 16 |

### 6.2 Dynamic Circuit Linking (`Shapes 17–18`) and Certified Elaboration (`ElabClaim` / `ElabFLT`)

To avoid rotating `IxVM`'s verifying key whenever a new verified workload is added, the final two shapes of `ix_aggr` (`Shapes 17–18`, zero-indexed) provide **Dynamic Circuit Linking** under a fixed verifying-key root and a default-deny consumer VK allowlist (`--dynamic-vk` + `--allow-dynamic-circuit` / `--allow-linked-circuit`):
- **Shape 17 (`aggr_dynamic_link`):** Accepts an arbitrary external `Aiur` verifying key as untrusted witness bytes, enforces a uniform binary-FRI security floor (`SecurityEnvelopeOk` / `SecurityEnvelope128Ok`: conjectured $\ge 220$ b, provable UD $\ge 80$ b, finite-$m$ Johnson $\ge 128$ b), verifies the external `CertiFRI` proof (plus optional bridge-theorem proof), and emits a `DynamicLinkStatement` (`0xE8 0x0D`) committing to the external VK digest.
- **Shape 18 (`aggr_discharge_eval`):** Discharges an `EvalAssumption` against either a Mode-2 `@Eq` `Claim.check` proof (landing strictly on unlinked validators `14`/`15`) or a Mode-3a `DynamicLinkStatement` (recording every `LinkedCircuitEntry` into linked validators `12`/`13`). `AggregateSpec` proves strict mode isolation (`verifyAggregateStep_shape18_never_standard_validator`): no Shape 18 execution can ever silently forge standard validators `3`, `4`, or `5`, nor erase a linked VK from the root claim.
- **Discharging `hLinkSound` via `EvalAbi`:** For any `IxCCAiur`-compiled pure-Lean circuit wrapped in the certified `EvalAbi` framing (`IxCCAiur/IxCCAiur/EvalAbi.lean`: `evalAbi_sound_typedCert`), `evalAbi_discharges_hLinkSound` and `acceptedAggrTree_linked_evalAbi_sound` (`IxCCAiur/Compression/AggregateSpec.lean`) unconditionally discharge `hLinkSound` under the fixed `IxVM` verifying key, linking the allowlisted circuit's output directly into `IxCK`'s set-theoretic model.

Dynamic circuit linking powers two production argument-carrying code showcases (Figure 5):
1. **Proof-Carrying Native x86-64 Executables (`verifySoundShipped`):** Compiling `IxCC`'s shipped-binary soundness checker (`verifySoundShipped_sound`, `verifySoundShippedMode02_sound` in `IxCC/IxCCCorrect/VerifySoundShipped.lean`) to `Aiur` and linking it through `EvalAbi` / Shapes `17–18` lets standalone zero-`libc` x86-64 ELF64 executables embed succinct certificates in `.ix.cert` mode `0x02` trailers, replacing host compiler replay with millisecond STARK verification.
2. **Certified Statement Elaboration (`ElabClaim` / `Ix/Frontend` / `ElabFLT`):** An IxON `Check` certificate authenticates an elaborated 32-byte constant address, leaving human-readable Lean syntax outside the kernel's boundary unless elaboration is also certified. Rather than interpreting a full elaborator inside `IxVM` (which suffers double interpretation), Ix compiles its pure, total, IO-free statement frontend (`Ix.Frontend`: `Ix/Frontend/Circuit/Entry.lean` and `IxCCAiur/IxCCAiur/Frontend/Entry.lean`—`verifyParsePure`, `verifyElabPure`, `verifyElabStxPure` over `VerifyParams`, authenticating UTF-8 source text and canonical `ElabClaim` `0xE8 0x0B | 04 03` via `blake3PureWords`) directly to `Aiur` via `IxCCAiur` and links it via `EvalAbi` / Shapes `17–18`. Crucially, certifying that a theorem's *statement* matches its IxON address requires elaborating only the short statement—not a multi-million-line proof body. Our flagship showcase **`ElabFLT`** certifies the human-readable Lean 4 statement of Anthropic's Fermat's Last Theorem directly to its canonical IxON commitment (alpha-invariant on an identical VK), dynamically linked to `AnthropicFLT` under the fixed verifying key. We note explicitly that Release 0.5's `ElabClaim` circuits certify a pure statement-oriented Lean 4 syntax subset (`Ix.Frontend`) rather than arbitrary tactic-driven Mathlib elaboration.

#### Figure 5 — Dynamic Circuit Linking (`ix_aggr` Shapes 17–18, `EvalAbi`) and Certified Statement Elaboration (`ElabClaim`)

```mermaid
flowchart LR
    subgraph External["External IxCCAiur-Compiled Circuits (No VK Rotation)"]
        ELAB["Certified Elaboration (Ix.Frontend.Circuit.Entry: verifyElab / ElabClaim, e.g. ElabFLT Workload)"]
        BIN["Proof-Carrying x86-64 Checker (IxCC.VerifySound: verifySoundShipped for .ix.cert Mode 0x02)"]
        ABI["IxCCAiur.EvalAbi Wrapper (18-Word ixonAddrPair Claim, evalAbi_discharges_hLinkSound_concrete)"]
        ELAB --> ABI
        BIN --> ABI
    end

    subgraph AggrFixed["Fixed-VK 19-Shape ix_aggr (Shapes 0..18)"]
        BASE["Base IxVM Proof (Check / CheckEnv / EvalAssumption, Validators 10-11)"]
        SH17["Shape 17: aggr_dynamic_link (Witness VK, aggr_assert_security_envelope, DynamicLinkStatement 0xE8 0x0D)"]
        SH18["Shape 18: aggr_discharge_eval (Mode 3a Shape 17 or Mode 2 Eq Check -> LinkedCircuitEntry 0xE8 0x0F)"]
        ABI -->|"External CertiFRI proof + witness VK"| SH17
        SH17 -->|"DynamicLinkStatement"| SH18
        BASE -->|"EvalAssumption leaf"| SH18
    end

    subgraph Consumer["Consumer Verification Under Fixed Verifying Key"]
        FVK["Single Fixed IxVM + ix_aggr Verifying Key (Zero Key Rotation)"]
        ALLOW["Default-Deny Consumer Allowlist (Checks LinkedCircuitEntry VK Digests on Disjoint Validators 12-13)"]
        OUT["Accepted Linked Claim (Human-Readable Lean Statement -> IxON Root or Verified ELF64 Binary)"]
        FVK --> ALLOW --> OUT
    end

    SH18 -->|"LinkedClaim (disjoint from validators 3-4)"| FVK
```

**Caption:** *Dynamic circuit linking inside 19-shape `ix_aggr` (0-indexed Shapes 17–18, `EvalAbi`) and certified statement elaboration (`ElabClaim`) under a fixed verifying key.* External pure-Lean checkers—such as certified statement elaboration (`Ix.Frontend.Circuit.Entry`, `ElabClaim`, exercised on the `ElabFLT` benchmark) and binary soundness verification (`verifySoundShipped` for `.ix.cert` mode `0x02` ELF64 trailers)—compile via `IxCCAiur` and wrap in `IxCCAiur.EvalAbi`'s canonical depth-free 18-word `ixonAddrPair` ABI (`evalAbi_discharges_hLinkSound_concrete`). Shape 17 (`aggr_dynamic_link`) verifies the untrusted witness VK under a uniform security floor (`aggr_assert_security_envelope`) and emits a `DynamicLinkStatement` (`0xE8 0x0D`). Shape 18 (`aggr_discharge_eval`) joins this proof with base `IxVM` claims, discharging `EvalAssumption` leaves while recording every external VK in `LinkedCircuitEntry` (`0xE8 0x0F`) under strictly disjoint validators `12`/`13` (never silently aliasing unconditional validators `3`/`4`).

**Reading guide:** Read left-to-right from compiled external checkers through `EvalAbi` into `ix_aggr` Shapes 17–18 (the final two shapes of the 0-indexed `0..18` dispatch) and finally to consumer verification. Because external VKs enter as untrusted witnesses and remain explicitly committed in the output claim, `IxVM` + `ix_aggr` keeps a single fixed verifying key while consumers enforce a default-deny allowlist over linked circuit VKs.

### 6.3 4-Hop Compiled Shrinker (`LeanTiling2V1`) and Certified Compiled Verification (`OuterCompiled`)

Aggregated `ix_aggr` roots are multi-megabyte binary-FRI batch proofs optimized for fast recursive folding rather than small transport size. To compress any aggregated `CheckEnv` or `Catalog` root into a single **sub-500 kB transparent post-quantum zkSTARK** (`IXSTARK6` v3 envelope, via `ix compress --stark` or `--stark-zk`), Ix 0.5 introduces the **4-hop compiled outer shrinker (`LeanTiling2V1`)**:
- **Multi-Hop Narrow-Tiled Compression:** Rather than verifying a wide recursive STARK in a single oversized outer circuit, `LeanTiling2V1` chains up to 4 narrow-tiled `Aiur` verifier hops (`StarkShrinkNarrow`: `recursionProgram`, `compressWrapProgram`, `FixedHopKey.program`), migrating from inner binary FRI (`lb=2, q=128, qpow=20`) to a single-shard 8-ary multi-arity FRI outer proof (`compact400KBBalanced`: `lb=4, q=58, qpow=28, mla=3, lfp=8`; plus `compact400KBFast` and `ultraCompact400KBZk`). Every predecessor hop's verifying-key digest, entrypoint words, and `Tiling2ClaimSpec` are cryptographically bound into `outerTiling2ShrinkerVkDigest` (`Ix/Cert/ProgramBridge/OuterTiling2Key.lean`), audited against `tools/formal-aiur.keys` (`CheckFormalKeys.lean`).
- **End-to-End Mechanized Shrinker Soundness (`OuterTiling2Sound` & `OuterZkSound`):**
  - For transparent `--stark` proofs, `Ix/Cert/ProgramBridge/OuterTiling2Sound.lean` composes `CertiFRI`'s tight compact single-proof soundness (`tightBound 1 NT N SQ Q W`, clearing `124` bits in total byte-level work in `OuterCompiledSound.lean`, and `~61.7 b` full-cap / `64.0 b` concrete-shape standard-QRO in `Ix.Cert.Release05.SecurityAudit`) directly onto `LeanTiling2V1`'s source semantics (`EvalFn`) for both Option B (`MixedCompact`: `outerVerify_tiling2Mixed_sound`, `outerVerify_tiling2Mixed_sound_of_outerCompactStrict`) and Option C (`SingleCircuit`: `outerVerify_tiling2Single_sound`, `outerVerify_tiling2Single_sound_of_outerCompact`, `outerVerify_tiling2Single_sound_of_outerVerify`, which discharges `Admissible.fixedActiveOk` unconditionally), supporting both field-balance and integer-balance (`Model.balanceKeyOk`) profiles alongside `StarkShrinkNarrow` module corollaries (`starkShrinkNarrow_{recursion,compressWrap,fixedHop}_evalFn_of_single`).
  - For hiding `--stark-zk` proofs (adding $2\times$ odd-coset polynomial blinding, $W_R = 4$ randomizer columns, and 16-byte BLAKE3-CTR Merkle leaf salts), `Ix/Cert/MultiStark/OuterZkSound.lean` proves `outerVerify_zk_sound` and its explicit classical bit-level corollaries (`outerVerify_zk_sound_bits_123_7` and `outerVerify_zk_sound_bits_123`), paired with standard-QRO hiding outer soundness (`stdQro61_5_verifyCompactZk_imported_checked`, `stdQro64_verifySingleMultiZk_ultraCompact400KBZk_fixedKeygen_uncond`) and interactive HVZK (`goldilocksExt3_v6Zk_hvzk`) on `CertiFRI`'s Lean `v6-zk` model.
- **Zero-`libc` Compiled STARK Verifier (`OuterCompiled`):** To shrink the verifier's own trusted computing base, `Ix/Cert/MultiStark/OuterCompiled.lean` implements a monomorphized, first-order, structurally recursive Path 1A twin of the Endpoint 1 balanced outer verifier (`verifyEp1BalancedCompiled`), representing every Goldilocks element as two `UInt32` halves (`F32`/`E32`) so `IxCC` compiles it under `--rc on --opt` with zero `checked64` overflow traps and zero new axioms. `verifyEp1BalancedCompiled_eq` proves exact semantic equality against `OuterCompact.outerAccepts false "balanced"` for every input `ByteArray`, and `OuterCompiledSound.lean` packages 124-bit Route D `Ep1Bridge` soundness (`verifyEp1BalancedCompiled_sound_bits_124_ep1`, `endToEnd_bytes_of_verifySoundStdinA`), compiling to a standalone zero-`libc`/zero-GMP x86-64 ELF64 binary that verifies `< 500 kB` transparent zkSTARKs directly.

### 6.4 257-Byte Transparent Merkle Margin Amortization (`Ix.Margin`), Productive Reuse, & Legacy Pairing Note

Fermat's posthumously published 1637 Latin margin note (*"Cubum autem in duos cubos ... in duas eiusdem nominis ... Hanc marginis exiguitas non caperet."*) occupies exactly **262 ASCII bytes** (`diophantus1670arithmetica`). Rather than resorting to trusted-setup, quantum-insecure pairing SNARKs to beat 262 bytes, Ix 0.5 achieves a **100% transparent, post-quantum marginal proof** via amortized BLAKE3 Merkle inclusion (`Ix/Margin.lean`, `ix margin export|prove|verify`):
- **256-Theorem Curated Export Table (`MarginTable`, Path-Only = 257 B):** Up to `maxLeaves = 256` deduplicated, address-sorted theorem constants are committed under a canonical BLAKE3 Merkle root (`merkleRootCanonical`), authenticated once by a single aggregated sub-500 kB transparent zkSTARK `CheckEnv` certificate (verified by `OuterCompiled`). For any theorem in the table (`maxDepth = 8`), its canonical compact inclusion proof (`MarginProof`) encodes `[index : UInt8] [sibling_0 .. sibling_7 : 8 × 32 B]` = **$1 + 8 \times 32 = 257\text{ bytes} \le 262\text{ bytes}$** (`fermatMarginBudget`), where bit $i$ of `index` encodes the left/right orientation at level $i$ and the decoder fails closed on non-canonical high bits (`index ≥ 2^d`) or misaligned lengths.
- **128-Theorem Embedded-Leaf Option (`MarginEmbeddedProof`, 257 B):** When a reader holds only the committed table root (or a hidden proof commitment) and wants the margin note itself to carry the 32-byte leaf digest, `--embed-leaf` encodes up to `maxEmbeddedLeaves = 128` theorems (`maxEmbeddedDepth = 7`) as `[index : UInt8] [leaf : 32 B] [sibling_0 .. sibling_6 : 7 × 32 B]` = **$33 + 7 \times 32 = 257\text{ bytes} \le 262\text{ bytes}$**.

#### Figure 4 — 4-Hop Compiled Shrinker (`LeanTiling2V1`) and 257-Byte Transparent Merkle Margin Amortization

```mermaid
flowchart LR
    subgraph Pipeline["4-Hop Transparent zkSTARK Compression Pipeline"]
        LEAVES["Sharded IxVM Leaves (22.5 MB .ixa, v6 lb=2, q=128, qpow=20)"]
        AGGR["19-Shape ix_aggr Tree (CheckEnv / Catalog Root R over 256 Theorems)"]
        H1["Hop 1: CompressWrap (v6, lb=2, q=128, HopPin 1)"]
        H2["Hop 2: CompressWrap (v6, lb=2, q=128, HopPin 2)"]
        H3["Hop 3: CompressWrap (lb=4, q=58, mla=3, HopPin 3)"]
        H4["Hop 4 Outer EP1: LeanTiling2V1 (v6 / v6-zk, lb=4, q=58, mla=3, lfp=8)"]
        STARK["Single Transparent zkSTARK (Sub-500 kB, Verified by OuterCompiled ELF)"]
        LEAVES --> AGGR --> H1 --> H2 --> H3 --> H4 --> STARK
    end

    subgraph Tree["Canonical 8-Level BLAKE3 Tree (Ix.Margin)"]
        ROOT["Certified Merkle Root R (Bound to zkSTARK Public Claim)"]
        MID["Internal BLAKE3 Nodes (Depth d = 8, Sorted Deduplicated Leaves)"]
        TARGET["Target Theorem Leaf (e.g. FLT Address, Index i in 0..255)"]
        SIBS["8 Sibling Digests (sib_0 .. sib_7, 8 x 32 B = 256 B)"]
        ROOT --- MID
        MID --- TARGET
        MID --- SIBS
    end

    subgraph Wire["Canonical Wire Formats vs. 262 B Fermat Margin Budget"]
        MODEA["Mode A Path-Only (MarginProof, 256 Theorems): index 1 B + sib_0..sib_7 256 B = 257 B"]
        MODEB["Mode B Embedded-Leaf (MarginEmbeddedProof, 128 Theorems): index 1 B + leaf 32 B + sib_0..sib_6 224 B = 257 B"]
        BUDGET["Fermat 1637 Latin Margin Note (fermatMarginBudget = 262 B -> 5 B Slack)"]
        MODEA --> BUDGET
        MODEB --> BUDGET
    end

    STARK -->|"Certifies root R"| ROOT
    SIBS -->|"Compact binary ser/de"| MODEA
    SIBS -->|"Depth d=7 + embedded leaf"| MODEB
```

**Caption:** *4-hop compiled shrinker (`LeanTiling2V1`) and 257-byte transparent Merkle margin amortization (`Ix.Margin`).* Sharded `IxVM` leaves aggregate through `ix_aggr` into a single `CheckEnv`/`Catalog` claim over a canonical sorted table of up to 256 theorems, then traverse four pinned `LeanTiling2V1` compression hops (`HopPin` chain) to yield one sub-500 kB transparent post-quantum zkSTARK (`--stark` / `--stark-zk`) checked once by `OuterCompiled`. Each individual theorem in the table then carries a standalone 257-byte canonical BLAKE3 Merkle inclusion proof (`MarginProof`: 1 B leaf index + 8 x 32 B sibling hashes = 257 B for 256 theorems; or `MarginEmbeddedProof`: 1 B index + 32 B embedded leaf + 7 x 32 B siblings = 257 B for 128 theorems), beating Fermat's 262-byte Latin margin note without trusted setups or elliptic curves.

**Reading guide:** Follow the left-to-right pipeline from sharded proving through the four shrinker hops to the single sub-500 kB zkSTARK, which anchors the canonical BLAKE3 root `R` of `Ix.Margin`. Both canonical binary layouts (`MarginProof` and `MarginEmbeddedProof`) decode fail-closed and leave 5 bytes of headroom beneath the 262-byte Fermat margin budget.

**Productive Incremental Reuse.**
Because `CheckEnv` commitments are content-addressed, any downstream theorem $U$ depending on an already-certified upstream theorem $T \in r_L$ omits $T$'s proof body and private dependencies, proves $\operatorname{CheckEnv}(\kappa, r_U, \operatorname{Some}(L(a_T)))$, and discharges $a_T$ against $\pi_L$ via `Shape 9` (or `Shape 15` across toolchains sharing $K(B)$). Across incremental library updates, only modified declarations and their transitive dependents require re-proving before folding back into the root.

**Demotion of Legacy Pairing SNARKs (`--allow-legacy`).**
Earlier Ix prototypes also emitted universal-setup PLONK (`BN254` at `~100–103 b` exTNFS; EIP-2537 `BLS12-381` at `113.44 b` Cheon $q$-SDH on the Filecoin $2^{28}-2$ SRS) and a 256-byte `BN254` Groth16 demonstration. In Release 0.5, all pairing-based compression commands are **demoted out of production** into `ix legacy` and rejected by `ix verify` unless `--allow-legacy` is explicitly supplied. Trusted setup ceremonies remain unsatisfying even in universal form, and elliptic-curve pairings carry zero post-quantum security—a risk underscored by the cryptographic community's accelerated post-quantum transition guidance (§9.2). Transparent `CertiFRI` zkSTARKs (`--stark` / `--stark-zk`) paired with 257-byte Merkle margin amortization are Ix 0.5's sole production proof endpoint.

---

## §7. End-to-End Formal Assurance & Trust Architecture *(1.25 pp)*

End-to-end formal assurance connects a verified transparent zkSTARK—checked either by Lean's native verifier or by our compiled zero-`libc` `OuterCompiled` x86-64 ELF64 binary—or a proof-carrying `IxCC` executable directly back to the set-theoretic consistency of Lean 4's dependent type theory. Every mechanized theorem across Ix (`IxCK`, `Ix.Cert`, `IxCC`, `Aiur`, `IxCCAiur`, `ix_aggr`, `OuterTiling2Sound`, `OuterCompiledSound`) and `CertiFRI` (`927cad7`) depends strictly on Lean's three standard axioms `[propext, Classical.choice, Quot.sound]`, with zero `sorry`, zero custom axioms, zero `native_decide`, and zero `bv_decide`, enforced continuously by `#guard_msgs #print axioms` fences, definitional closure manifests, and independent replay by `lean4checker` and `IxCK`'s bootstrapping self-check (full theorem inventories appear in Appendix C).

### 7.1 The End-to-End `IxVM` Consistency Proof Stack (`Figure 3`)

Figure 3 traces the seven-layer non-inhabitability (`no-False`) chain from foundational set-theoretic axioms up to live x86-64 verification:

#### Figure 3 — End-to-End `IxVM` Consistency Proof Stack (`No-False` Chain)

```mermaid
flowchart BT
    subgraph Stack["Verified No-False Assurance Chain (Standard Lean Axioms Only)"]
        L0["Layer 0: Foundational Axioms (propext, Classical.choice, Quot.sound + VSet.OmegaUniverses)"]
        L1["Layer 1: IxCK Typechecker Soundness (checkBytes_has_model, checkBytes_no_proof_of_False, CompileCorrect)"]
        L2["Layer 2: Compiled IxVM Squares 1-8 (CompiledDriverBridge, CompiledIxVM128, 123-124 b VSet no-False)"]
        L3["Layer 3: CertiFRI Soundness on F_p^3 = F_p[X]/(X^3-X-1) (127.7 b / 133 b ROM + 64 b / 61.5 b QRO + HVZK)"]
        L4["Layer 4: 19-Shape ix_aggr and Dynamic Linking (MonolithicRom, Blake3BindingOn, RecursionMirrorH2 H-2, HashAcyclicity H-4, EvalAbi)"]
        L5["Layer 5: 4-Hop Compiled Outer Shrinker (LeanTiling2V1, OuterTiling2Sound, OuterZkSound, Sub-500 kB)"]
        L6["Layer 6: Certified Compiled Verifier ELF (OuterCompiled verifyEp1BalancedCompiled_eq + plain_exe_sound)"]
        L0 --> L1 --> L2 --> L3 --> L4 --> L5 --> L6
    end

    subgraph Boundaries["Explicit Trust and Formalization Boundaries"]
        B1["Offline Fixed-Trace Root (FixedKeygen.fixedRoot hRoot)"]
        B2["Arbitrary-Depth Recursive PCD (ChildKnowledgeAfter + per-level kappa)"]
        B3["Idealized Hash Models (Classical Byte-ROM and Standard-QRO for BLAKE3)"]
        B4["Execution Boundaries (x86-64 Sail Semantics + Host Lean/Rust/CUDA Parity)"]
    end

    B3 -.->|"Applies to"| L3
    B2 -.->|"Applies to"| L4
    B1 -.->|"Applies to"| L5
    B4 -.->|"Applies to"| L6
```

**Caption:** *End-to-end `IxVM` consistency proof stack (`No-False` chain) and explicit trust boundaries.* Bottom-up mechanized composition under standard Lean axioms (`propext`, `Classical.choice`, `Quot.sound`) plus `VSet.OmegaUniverses`: Layer 1 proves `IxCK` admits set-theoretic models (`checkBytes_has_model`, `checkBytes_no_proof_of_False`); Layer 2 closes Squares 1–8 (`CompiledDriverBridge`, `CompiledIxVM128`, 123–124 b `VSet` `no-False`); Layer 3 proves `CertiFRI` soundness on Goldilocks $\mathbb{F}_{p^3} = \mathbb{F}_p[X]/(X^3 - X - 1)$ across both classical byte-ROM (127.7 b BLAKE3 ceiling, 133 b RBR `rbrSound_sdoomedPinned_v6_553_133`) and standard-QRO (64.0 b `stdQro64_verifyBatchTensorPinned_v6` / 61.5 b full-cap `stdQro61_5_verifyBatchTensorPinned_v6_uncond_checked` in `Audit05Qrom64`, plus `v6-zk` HVZK); Layer 4 covers 19-shape `ix_aggr` (`MonolithicRom`, `Blake3BindingOn`, `RecursionMirrorH2` (H-2), `HashAcyclicity` (H-4), `RecursionPcdDepth`, `EvalAbi`); Layer 5 certifies the 4-hop `LeanTiling2V1` shrinker (`OuterTiling2Sound`, `OuterZkSound`); and Layer 6 closes the verifier TCB via the compiled x86-64 verifier ELF (`OuterCompiled`, `verifyEp1BalancedCompiled_eq`, `plain_exe_sound`).

**Reading guide:** Read bottom-to-top along the solid assurance spine from Layer 0 to Layer 6. Dashed callouts on the right surface the explicit trust and modeling boundaries documented in Section 7: offline pinned fixed-trace root generation (`FixedKeygen.fixedRoot`), arbitrary-depth PCD knowledge extraction (`ChildKnowledgeAfter`), idealized classical ROM / standard-QRO modeling of BLAKE3, and x86-64 Sail / prover-host parity.

- **Layer 0 — Foundational Axioms:** Lean's `[propext, Classical.choice, Quot.sound]` plus an $\omega$-chain of Grothendieck universes in pure-Lean Aczel sets (`VSet.OmegaUniverses`, `IxCK/Kernel/SetTheory/FiniteChain.lean`). We note that $\mathsf{ZF}$ and $\mathsf{ZFC}$ with $\omega$ inaccessible cardinals are equiconsistent via Gödel's constructible universe $L$, while `Core.lean` directly models Lean's `Classical.choice`.
- **Layer 1 — `IxCK` & `Ix.Cert` (Logical Base):** `IxCK` proves byte-level admission authenticity, canonical decoding, 108-role schematic binding, set-theoretic model existence in every `Ix.Kernel.SetTheory V`, and non-inhabitability of `False` (`checkBytes_authentic`, `checkBytes_binding`, `checkBytes_has_model`, `checkBytes_no_proof_of_False`, `checkBytesTiered_has_model`), alongside certified Lean-to-IxON compilation (`compileCorrect`, `nominalPullback`) and 3-phase sharing optimality (`allocate_optimal`, `optimizeUniform_minimum`).
- **Layer 2 — Compiled `IxVM` Squares 1–8 (`IxCK → IxCC → Aiur → MultiStark`):** `CompiledDriverBridge` and `CompiledIxVM128` (`IxCCAiur/Compression/Refine/H3/CompiledIxVM128.lean`) compose `IxCC`'s set-theoretic grounding (`KeptExactX`), `Aiur`'s `Depth`-certified acyclicity and row-level AIR lowering (`lowerFullSystem`, `typed_circuit_sound_goldilocks`), and `CertiFRI`'s keyed byte-level ROM extraction to prove concrete `VSet.{u}` `no-False` soundness at `124` bits single-run and `123` bits two-run (`compiled_ixvm_driver_certified_check_no_False_VSet_bits_124`, `compiled_ixvm_driver_certified_two_run_no_False_VSet_bits_123`), with zero `hDepth` or `hEntryTransfer` hypotheses and static compile-time ROM depth bounds.
- **Layer 3 — `CertiFRI` Cryptographic Soundness (Classical ROM + Standard-QRO + HVZK):** Over Goldilocks $\mathbb{F}_{p^3} = \mathbb{F}_p[X]/(X^3 - X - 1)$ with 32-byte BLAKE3 and mandatory Stage-1 pinning, `CertiFRI` (`927cad7`) proves unconditional Johnson correlated agreement (`curveListCA_fp3`, `batchedLineListCA_of_curveListCA`), classical byte-ROM soundness (`127.71 b` 32B BLAKE3 ideal-sponge ceiling; `133 b` RBR on `≤ 2^23` shapes; `verifyBytesPinned_soundness_v6_553_keyed_133`), AND **formal standard-QRO post-quantum soundness** (`Audit05Qrom64`, `Ix.Cert.Release05.SecurityAudit`: Zhandry Lemma 5 equivalence `stdQro_eq_compressedOracle_advProb_co`, concrete finite ideal-sponge + Merkle oracle `pinnedOpY` with zero abstract `SpongeDbBridge` or `hAcc`, yielding `~61.7 b` unconditional full-cap and `64.0 b` tightened `≤ 2^23` standard-QRO across inner `v6`, pre-adversary honest classical keygen binding `BatchStatementHoldsBase`, and 1-shard outer compact transparent + hiding ZK), plus 1-circuit interactive HVZK (`goldilocksExt3_v6Zk_hvzk`) and constructive negative controls (`negControl_blake3_256_below_128_classical`, `negControl_blake3_256_below_128_qrom`, `negControl_fp3_below_100_qrom`).
- **Layer 4 — 19-Shape Recursive Aggregation & Dynamic Linking (`ix_aggr`):** Connects `aggregated_root_sound`, `MonolithicRom`, `Blake3BindingOn`, unconditional H-2 (`recursionMirrorH2_lenient`), H-4 256-bit ROM acyclicity (`prob_aggrDerivation19_checkEnv_unsound_le`), arbitrary-depth PCD composition (`ix_aggregation_consumer_sound_pcd_depth` under `ChildKnowledgeAfter`), and `EvalAbi` (`evalAbi_discharges_hLinkSound`) across `Shapes 0–18`.
- **Layer 5 — 4-Hop Compiled Outer Shrinker & 257-Byte Margin:** Composes `OuterTiling2Sound` (`outerVerify_tiling2Single_sound`, `outerVerify_tiling2Mixed_sound_of_outerCompactStrict`), `OuterSound` (`outerVerify_sound`), and `OuterZkSound` (`outerVerify_zk_sound_bits_123_7` / `_123`) over `LeanTiling2V1` with canonical 257-byte Merkle inclusion (`Ix.Margin`).
- **Layer 6 — Certified Compiled x86-64 Verifier ELF (`OuterCompiled`):** Proves exact semantic equality `verifyEp1BalancedCompiled_eq`, 124-bit Route D `Ep1Bridge` soundness (`verifyEp1BalancedCompiled_sound_bits_124_ep1`, `endToEnd_bytes_of_verifySoundStdinA`), and native ELF64 semantic refinement (`plain_exe_sound`, `verifySoundShippedMode02_sound`) down to a zero-`libc`/zero-GMP x86-64 verifier executable.

### 7.2 Unified Seven-Layer Trust & Explicit-Boundary Architecture (`Table 3`)

No security claim in Ix extends beyond the explicit assumptions and engineering boundaries cataloged in Table 3. Seven boundaries require prominent, candid disclosure:
1. **Offline Pinned-VK `FixedKeygen.fixedRoot`:** Deployed verifying keys and preprocessed fixed-trace Merkle roots (`ixvm`, `verifier`, `aggregation`, and 6 shrinker profiles) are computed offline and committed in `tools/formal-aiur.keys` (checked in CI by `CheckFormalKeys.lean`; `--dev-keys` disables pinning and is not production-secure).
2. **Recursive-Composition Heuristic (`ChildKnowledgeAfter` + $\kappa$):** `CertiFRI`'s ROM/QROM theorems apply to verifiers querying a random oracle, whereas a recursive STARK circuit executes concrete BLAKE3 over its witness. Crossing every recursion hop—both inside arbitrary-depth aggregation trees (`ix_aggregation_consumer_sound_pcd_depth`) and from the outer shrinker to the inner aggregate (`outerVerify_sound` / `outerVerify_zk_sound`)—relies explicitly on `ChildKnowledgeAfter` with per-level extraction error $\kappa$ (and `aggregated_root_sound` passes `AcceptedAggrTree` as a stage-isolated witness parameter).
3. **Ideal-Sponge QRO & Lean-Model HVZK Scope:** Our `~61.7 b` full-cap and `64.0 b` (`BatchLogDegLE 23`) post-quantum bounds model domain-separated BLAKE3-256 as a concrete finite ideal-sponge + Merkle standard QRO (`pinnedOpY`) with pre-adversary honest classical keygen for fixed-trace commitments; lifting byte-level multi-block BLAKE3 squeezes into the QROM is deferred past Release 0.5. Likewise, `--stark-zk` hiding (`goldilocksExt3_v6Zk_hvzk`) is proved on `CertiFRI`'s Lean `v6-zk` model rather than for the shipped Rust prover.
4. **Host Compiler/Prover TCB vs. Zero-`libc` `OuterCompiled` Verifier ELF:** While *emitted* `IxCC` x86-64 executables—including our `OuterCompiled` EP1 balanced STARK verifier ELF—link zero C runtime, zero `libc`, and zero GMP, the *host* `ixcc` compiler, certificate rechecker (`verify-exe`), standalone `ixck`, and native Lean verifier all keep the Lean 4 compiler/runtime, GMP, and `glibc` in their TCB (mitigated for proofs by `lean4checker` + `IxCK` self-check). Invoking `OuterCompiled` still requires the consumer to check external key and claim premises (`outerKeyCheck`, `outerClaimOk`).
5. **Rust/CUDA Differential Parity:** The Rust and CUDA provers/verifiers are validated by extensive differential testing against Lean specifications (and default `ix verify` enforces Lean+Rust dual agreement, while `--ixvm-vk`/`--aggr-vk` eliminates Rust from batch verification), rather than being extracted mechanically from Lean.
6. **x86-64 ISA Semantics (Sail Agreement Deferred):** `IxCC`'s 288-row x86-64 machine semantics and Linux ELF/syscall model are cross-validated against real x86-64 hardware and `llvm-mc`, rather than formally proved equivalent to a Sail x86-64 ISA specification; CPU microarchitecture, OS kernel, and ELF loader remain outside the formal model.
7. **Independent Third-Party Human Cryptographic Audit:** Mechanized proofs, negative controls, and internal red-teaming are *not* a substitute for an independent third-party human cryptographic audit, which should precede high-value production deployment.

**Table 3: Unified seven-layer trust architecture and explicit boundaries of Ix 0.5 (full theorem inventories in Appendix C).**

| Layer | Trust Assumptions | Mechanized in Lean 4 (`[propext, Classical.choice, Quot.sound]`) | Explicit Remaining TCB & Scope Boundaries |
|---|---|---|---|
| **1. Wire & Sharing** (`IxON v5`) | Lean's 3 standard axioms. | `TagN(0/2/4)` bijection; 3-phase sharing optimality & preservation (`allocate_optimal`, `optimizeUniform_minimum`); §7 metadata address-invariance. | Initial DAG expansion; Rust codec mirror (differential round-trip tested). |
| **2. Kernel & Export** (`IxCK`, `Ix.Cert`) | Lean 4 meta-kernel; ZFC + $\omega$ inaccessibles (`VSet.OmegaUniverses`); consumer's $\kappa.\mathrm{axioms}$ policy. | Byte authenticity, canonical decoding, 108-role binding, set model & `no-False` (`checkBytes_has_model`, `checkBytes_no_proof_of_False`); forward export (`compileCorrect`, `nominalPullback`). | Host Lean 4 compiler/runtime, GMP, `glibc` (mitigated by `lean4checker` + `IxCK` self-check); `RoleBinding.Compile.finalize` & display metadata; surface syntax unless paired with `ElabClaim`. |
| **3. Hashing** (`BLAKE3-256`) | Collision/2nd-preimage hardness of 7-round 32B BLAKE3 (`127.71 b` classical ROM ceiling; `84.0 b` QROM BHT (`83.0 b` CMS19)). | Pure-Lean BLAKE3; all protocol key-derivation domains; certified `Aiur` BLAKE3 circuit (`blake3PureWords`); finite `Blake3BindingOn` predicate. | Cryptographic hardness of 7-round BLAKE3; Rust/CUDA FFI parity; byte-level multi-block BLAKE3 QROM lift deferred post-0.5. |
| **4. Compiler & Compiled `IxVM`** (`IxCC`, `Aiur`, `IxCCAiur`) | Same 3 axioms; finite-domain BLAKE3 binding at I/O boundary. | Set grounding (`KeptExactX`); `Aiur` `Depth` acyclicity, grouping, row AIR lowering (`lowerFullSystem`); Squares 1–8 `CompiledDriverBridge` & `CompiledIxVM128` (`123–124 b` `VSet` `no-False`). | Host `ixcc` compiler/rechecker runtime; Rust/CUDA tracegen parity; `PinPolicy::CertifiedIxvm` pins the `.ixa` digest. |
| **5. STARK IOP** (`CertiFRI` `927cad7`) | Classical ROM / ideal-sponge + Merkle standard QRO (`pinnedOpY`); Goldilocks $\mathbb{F}_{p^3} = \mathbb{F}_p[X]/(X^3-X-1)$; pre-adversary honest classical keygen. | Unconditional Johnson CA (`curveListCA_fp3`, `batchedLineListCA_of_curveListCA`); `127.71 b`/`133 b` classical byte-ROM; `~61.7 b` full-cap & `64.0 b` (`BatchLogDegLE 23`) standard-QRO; `goldilocksExt3_v6Zk_hvzk` HVZK; constructive negative controls. | Ideal-sponge QRO (byte-level BLAKE3 QROM post-0.5); `BatchLogDegLE 23` scope for `64.0 b` vs. `~61.7 b` full-cap; HVZK proved on Lean model (not shipped Rust prover); Rust/CUDA differential parity. |
| **6. Aggregation, 4-Hop Shrinker & Margin** (`ix_aggr`, `LeanTiling2V1`, `Ix.Margin`) | `ChildKnowledgeAfter` + $\kappa$ for recursive composition; offline `FixedKeygen.fixedRoot` (`tools/formal-aiur.keys`); consumer allowlist for linked VKs. | 19-shape `aggregated_root_sound`, `MonolithicRom`, `Blake3BindingOn`, H-2 `recursionMirrorH2_lenient`, H-4 256-bit ROM acyclicity, `ix_aggregation_consumer_sound_pcd_depth`, `EvalAbi` `evalAbi_discharges_hLinkSound`, `OuterTiling2Sound`, `OuterZkSound` (`123.7 b`/`123 b`), `Ix.Margin` canonical codecs. | `ChildKnowledgeAfter` + $\kappa$ across recursion hops; stage-isolated `AcceptedAggrTree` witness; offline `FixedKeygen.fixedRoot` pinning; bounded `ElabClaim` syntax scope; legacy pairing endpoints gated behind `--allow-legacy`. |
| **7. Native Verifier ELF & Consumer** (`OuterCompiled`, `IxCC` x86-64) | Linux/x86-64 ABI, OS kernel, hardware; consumer checks $\theta, \kappa, \alpha$, `outerKeyCheck`, `outerClaimOk`, allowlist, `Theorem` kind. | `OuterCompiled` `verifyEp1BalancedCompiled_eq` + Route D `verifyEp1BalancedCompiled_sound_bits_124_ep1`; unified RC (`runUnified`), certified `--bignat` (`verifyExeBytes_bignat_sound`), SSA `OptReplay`, 14-GPR IRC, Ring-0 SIPs, `plain_exe_sound`, `verifySoundShippedMode02_sound`. | Zero C/`libc`/GMP in *emitted* ELFs (host `ixcc`/`verify-exe` retains Lean runtime/GMP/`glibc`); 288-row x86-64 model (Sail ISA agreement deferred); third-party human cryptographic audit planned. |

---

## §8. Evaluation — Headline Results *(2.00 pp)*

### 8.1 Manifest-Pinned `v0.5.0` Methodology & Reproducible Build Pipeline

All headline quantitative results in this paper are driven from a single machine-readable release manifest (`data/v05_manifest.json`, validated against `data/v05_manifest.schema.json`) processed deterministically by `scripts/gen_paper_assets.py` into LaTeX macros (`numbers.tex`), publication tables (`tables/tab_*.tex`), and automated guardrails (`scripts/check_paper_guards.py`). Every row pins exact `ix` and `CertiFRI` commits, upstream Lean corpus revisions, compiler versions, and AWS EC2 instance profiles. Because Release `v0.5.0` hardware sweeps execute after the compiled-`IxVM` and 4-hop shrinker cutover freeze, every `v0.5.0` measurement cell below is explicitly tagged `[TBD: v0.5 pin]`—never extrapolated or silently mixed with pre-cutover `IxVM-HW` or shared-host development snapshots. Detailed format tables, full 34-fixture compiler benchmarks, historical `IxVM-HW` ablations, and exact Nix reproduction commands appear in **Appendices A, B, and C**.

**AWS EC2 Hardware Normalization.**
To ensure transparent, reproducible cost and throughput comparisons across GPU and CPU tiers, whole-library proving is normalized to four AWS EC2 configurations (with on-demand USD/hour rates pinned in `data/v05_manifest.json` and Appendix C):
- **`g7e.8xlarge`:** 1× NVIDIA RTX PRO 6000 Blackwell (96 GB GDDR7), 32 vCPU, 256 GiB RAM.
- **`g7e.24xlarge`:** 4× NVIDIA RTX PRO 6000 Blackwell (384 GB GDDR7), 96 vCPU, 1 TiB RAM.
- **`p5en.48xlarge` (H200 EC2-normalized slice):** NVIDIA H200 SXM (141 GB HBM3e per GPU; 1×/4×/8× normalized per-GPU slice of `p5en.48xlarge`, explicitly reporting the slice normalization factor).
- **`r8i.16xlarge` (CPU reference):** 64 vCPU Intel Xeon 6975P-C, 512 GiB RAM (used for `IxCK` checking, CPU proving references, and clean-room `IxCC` / `OuterCompiled` runs).

### 8.2 Multi-Hardware Whole-Library Proving (`Init+Std` & `Mathlib`)

Table 4 evaluates end-to-end compiled `IxVM` proving—from sharded `.ixe` leaf proofs through 19-shape `ix_aggr` folding and 4-hop `LeanTiling2V1` shrinking into sub-500 kB transparent `--stark` / `--stark-zk` certificates verified by both native Lean and `OuterCompiled`—across `Init+Std` and full `Mathlib` on Blackwell, H200, and CPU reference hardware. Historical single-GPU pre-cutover `IxVM-HW` baselines (`Init+Std` 7m 50.7s, `Mathlib` 55m 49.8s) and `IxVM-C` vs. `IxVM-HW` circuit-cost ablations are archived separately in Appendices B and C.

**Table 4: Multi-hardware AWS EC2-normalized whole-library proving (`Init+Std` and `Mathlib`, compiled `IxVM` + 4-hop shrinker $\to$ transparent zkSTARK).**

| Corpus | AWS EC2 Instance (Accel. / VRAM) | Shards | Leaf + Aggr Prove | 4-Hop Shrink | Total Wall Time | Proof Size (`--stark` / `--stark-zk`) | Verify ms (Lean / `OuterCompiled`) | Peak VRAM / RSS | On-Demand EC2 Cost ($) |
|---|---|---:|---:|---:|---:|---:|---:|---:|---:|
| **`Init+Std`** | `g7e.8xlarge` (1× Blackwell 96 GB) | `[TBD: v0.5 pin]` | `[TBD: v0.5 pin]` | `[TBD: v0.5 pin]` | `[TBD: v0.5 pin]` | `[TBD: v0.5 pin]` | `[TBD: v0.5 pin]` | `[TBD: v0.5 pin]` | `[TBD: v0.5 pin]` |
| **`Init+Std`** | `g7e.24xlarge` (4× Blackwell 384 GB) | `[TBD: v0.5 pin]` | `[TBD: v0.5 pin]` | `[TBD: v0.5 pin]` | `[TBD: v0.5 pin]` | `[TBD: v0.5 pin]` | `[TBD: v0.5 pin]` | `[TBD: v0.5 pin]` | `[TBD: v0.5 pin]` |
| **`Init+Std`** | `p5en.48xlarge` (H200 141 GB, norm.) | `[TBD: v0.5 pin]` | `[TBD: v0.5 pin]` | `[TBD: v0.5 pin]` | `[TBD: v0.5 pin]` | `[TBD: v0.5 pin]` | `[TBD: v0.5 pin]` | `[TBD: v0.5 pin]` | `[TBD: v0.5 pin]` |
| **`Init+Std`** | `r8i.16xlarge` (64-vCPU Xeon ref.) | `[TBD: v0.5 pin]` | `[TBD: v0.5 pin]` | `[TBD: v0.5 pin]` | `[TBD: v0.5 pin]` | `[TBD: v0.5 pin]` | `[TBD: v0.5 pin]` | `[TBD: v0.5 pin]` | `[TBD: v0.5 pin]` |
| **`Mathlib`** | `g7e.8xlarge` (1× Blackwell 96 GB) | `[TBD: v0.5 pin]` | `[TBD: v0.5 pin]` | `[TBD: v0.5 pin]` | `[TBD: v0.5 pin]` | `[TBD: v0.5 pin]` | `[TBD: v0.5 pin]` | `[TBD: v0.5 pin]` | `[TBD: v0.5 pin]` |
| **`Mathlib`** | `g7e.24xlarge` (4× Blackwell 384 GB) | `[TBD: v0.5 pin]` | `[TBD: v0.5 pin]` | `[TBD: v0.5 pin]` | `[TBD: v0.5 pin]` | `[TBD: v0.5 pin]` | `[TBD: v0.5 pin]` | `[TBD: v0.5 pin]` | `[TBD: v0.5 pin]` |
| **`Mathlib`** | `p5en.48xlarge` (H200 141 GB, norm.) | `[TBD: v0.5 pin]` | `[TBD: v0.5 pin]` | `[TBD: v0.5 pin]` | `[TBD: v0.5 pin]` | `[TBD: v0.5 pin]` | `[TBD: v0.5 pin]` | `[TBD: v0.5 pin]` | `[TBD: v0.5 pin]` |
| **`Mathlib`** | `r8i.16xlarge` (64-vCPU Xeon ref.) | `[TBD: v0.5 pin]` | `[TBD: v0.5 pin]` | `[TBD: v0.5 pin]` | `[TBD: v0.5 pin]` | `[TBD: v0.5 pin]` | `[TBD: v0.5 pin]` | `[TBD: v0.5 pin]` | `[TBD: v0.5 pin]` |

### 8.3 Flagship Frontier Proofs on `g7e.24xlarge`

Table 5 evaluates Ix 0.5 on five flagship 2026 frontier Lean 4 artifacts—executed uniformly on `g7e.24xlarge` (4× Blackwell 384 GB) under a single fixed `IxVM`/`ix_aggr` verifying key via 108-role multi-toolchain bindings—including our dynamically linked certified statement elaboration proof **`ElabFLT`** and exact **257-byte** (`≤ 262 B`) transparent Merkle margin inclusion proofs (`Ix.Margin`). We explicitly distinguish Anthropic's formalization of Wiles and Taylor–Wiles (`AnthropicFLT`) from 2026 *unrefereed research formalizations* (`NavierStokesAndEuler`, full Alpoge `Riemann`, and extracted `minified GRH`), where Ix certifies type-theoretic soundness of the Lean 4 artifact relative to its stated definitions without claiming human peer review of the underlying mathematical exposition. Appendix C additionally reports completeness across the 29-library prototype `TruthLib` ecosystem catalog (developed further in a dedicated future `TruthLib` paper).

**Table 5: Flagship frontier formalizations proved on `g7e.24xlarge` (4× Blackwell 384 GB) with 4-hop zkSTARK shrinking, `OuterCompiled` verification, and 257-byte transparent Merkle margin amortization.**

| Workload & Lean Toolchain | Source Scale / Unique IxON Consts | `IxCK` Check (32-CPU) | `IxVM` Leaf+Aggr (`g7e.24xlarge`) | 4-Hop Shrink | Final zkSTARK Size (`--stark` / `--stark-zk`) | `OuterCompiled` Verify (ms) | Margin Proof (`Ix.Margin`) |
|---|---|---:|---:|---:|---:|---:|---:|
| **`AnthropicFLT`** (`anthropics/fermats-last-theorem`, `v4.33.1`) | `[TBD: v0.5 pin]` | `[TBD: v0.5 pin]` | `[TBD: v0.5 pin]` | `[TBD: v0.5 pin]` | `[TBD: v0.5 pin]` | `[TBD: v0.5 pin]` | **257 B** ($\le 262$ B) |
| **`ElabFLT`** (certified `ElabClaim` of FLT statement, linked via `EvalAbi`) | `[TBD: v0.5 pin]` | n/a (`Ix.Frontend`) | `[TBD: v0.5 pin]` | `[TBD: v0.5 pin]` | `[TBD: v0.5 pin]` | `[TBD: v0.5 pin]` | **257 B** ($\le 262$ B) |
| **OpenAI `NavierStokesAndEuler`**$^\star$ (`openai/NavierStokesAndEuler`, `v4.34.0-rc2`) | `[TBD: v0.5 pin]` | `[TBD: v0.5 pin]` | `[TBD: v0.5 pin]` | `[TBD: v0.5 pin]` | `[TBD: v0.5 pin]` | `[TBD: v0.5 pin]` | **257 B** ($\le 262$ B) |
| **Alpoge `Riemann` (full)**$^\star$ (`lsernau/grh-lean` / `jsmorph/rh`, `v4.35.0`) | `[TBD: v0.5 pin]` | `[TBD: v0.5 pin]` | `[TBD: v0.5 pin]` | `[TBD: v0.5 pin]` | `[TBD: v0.5 pin]` | `[TBD: v0.5 pin]` | **257 B** ($\le 262$ B) |
| **Minified `GRH`**$^\star$ (`grh-lean/grh` compact closure, `v4.35.0`) | `[TBD: v0.5 pin]` | `[TBD: v0.5 pin]` | `[TBD: v0.5 pin]` | `[TBD: v0.5 pin]` | `[TBD: v0.5 pin]` | `[TBD: v0.5 pin]` | **257 B** ($\le 262$ B) |

*$^\star$Unrefereed 2026 research formalizations. Margin proof size reflects canonical 256-theorem path-only BLAKE3 Merkle inclusion (`1 B index + 8 × 32 B siblings = 257 B`; embedded-leaf mode also fits in `257 B` for up to 128 theorems).*

### 8.4 Headline `IxCC` Native Compiler Ladder & Certified Compiled STARK Verifier (`OuterCompiled`)

Table 6 summarizes certified native `IxCC` x86-64 binaries (zero C/`libc`/GMP, 100% passing `ixcc verify-exe` / `ixcc check-cert`) across our **34-fixture × 10-compiler K1–K5 / `IxMP` benchmark ladder** (Panel A) alongside our dogfooded **Certified Compiled EP1 STARK Verifier (`OuterCompiled`)** ELF64 (Panel B). Peer compilers span verified compilers (**CompCert 3.16**, **CakeML v3479**), production functional compilers (**Lean 4 `leanc -O3`**, **OCaml 5.4+flambda**, **Koka 3.2.2**, **OxCaml**), and optimizing systems compilers (**Rust `rustc -O3`**, **Clang `-O3`**, **GCC `-O3`**), all constrained to portable scalar x86-64 (zero AVX2/AVX-512/AES-NI). K5 arbitrary-precision arithmetic (`IxMP`/`BigNat`) is explicitly stratified into *Pure vs. Pure* (against CakeML) and *Pure vs. GMP Assembly* (against `libgmp`-linked peers). *(Drafting provenance: shared-host Wave 5 + K4 Pillars 1–3 unboxed-array checkpoints in Appendix B already show certified `IxCC` beating CakeML on 33/34 fixtures—by `57.2×` geomean on K5 pure bignums—and Lean 4 on 23/28 non-GMP fixtures while leading every peer on K2 list/FBIP reuse; Table 6 cells will be regenerated on the clean-room `v0.5.0` host from `data/v05_manifest.json`.)* Full per-fixture raw medians, `.text` sizes, peak RSS, and optimization-wave ablations appear in **Appendix B**.

**Table 6: Panel A — Headline `IxCC` native compiler ladder (34 fixtures × 10 compilers; paired geometric-mean ratio `peer / IxCC`, $>1.0\times$ = certified `IxCC` faster). Panel B — Certified Compiled EP1 STARK Verifier (`OuterCompiled`) zero-`libc` x86-64 ELF64 and `.ix.cert` mode `0x02` trailer checking.**

| Panel A: Workload Rung (Fixtures, Profile) | vs. Lean 4 | vs. CompCert | vs. CakeML | vs. OCaml 5 | vs. Koka | vs. OxCaml$^\dagger$ | vs. Rust `-O3` | vs. Clang `-O3` | vs. GCC `-O3` |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| **K1: Scalar Recursion & Loops** (9, `Entry`) | `[TBD: v0.5 pin]` | `[TBD: v0.5 pin]` | `[TBD: v0.5 pin]` | `[TBD: v0.5 pin]` | `[TBD: v0.5 pin]` | `[TBD: v0.5 pin]` | `[TBD: v0.5 pin]` | `[TBD: v0.5 pin]` | `[TBD: v0.5 pin]` |
| **K2: Linked Lists & FBIP Reuse** (5, `Process`) | `[TBD: v0.5 pin]` | `[TBD: v0.5 pin]` | `[TBD: v0.5 pin]` | `[TBD: v0.5 pin]` | `[TBD: v0.5 pin]` | `[TBD: v0.5 pin]` | `[TBD: v0.5 pin]` | `[TBD: v0.5 pin]` | `[TBD: v0.5 pin]` |
| **K3: Trees, Maps & Rewriting** (8, `Process`) | `[TBD: v0.5 pin]` | `[TBD: v0.5 pin]` | `[TBD: v0.5 pin]` | `[TBD: v0.5 pin]` | `[TBD: v0.5 pin]` | `[TBD: v0.5 pin]` | `[TBD: v0.5 pin]` | `[TBD: v0.5 pin]` | `[TBD: v0.5 pin]` |
| **K4: Unboxed Arrays, Crypto & Verifier** (6, `Process`) | `[TBD: v0.5 pin]` | `[TBD: v0.5 pin]` | `[TBD: v0.5 pin]` | `[TBD: v0.5 pin]` | — | `[TBD: v0.5 pin]` | `[TBD: v0.5 pin]` | `[TBD: v0.5 pin]` | `[TBD: v0.5 pin]` |
| **All Certified RC Combined** (28, `Process`) | `[TBD: v0.5 pin]` | `[TBD: v0.5 pin]` | `[TBD: v0.5 pin]` | `[TBD: v0.5 pin]` | `[TBD: v0.5 pin]` | `[TBD: v0.5 pin]` | `[TBD: v0.5 pin]` | `[TBD: v0.5 pin]` | `[TBD: v0.5 pin]` |
| **K5: `IxMP` Bignums — Pure vs. Pure** (6, `Process`) | *(GMP)* | *(GMP)* | `[TBD: v0.5 pin]` | *(GMP)* | — | *(GMP)* | *(GMP)* | *(GMP)* | *(GMP)* |
| **K5: `IxMP` Bignums — Pure vs. GMP** (6, `Process`) | `[TBD: v0.5 pin]` | `[TBD: v0.5 pin]` | *(pure above)* | `[TBD: v0.5 pin]` | — | `[TBD: v0.5 pin]` | `[TBD: v0.5 pin]` | `[TBD: v0.5 pin]` | `[TBD: v0.5 pin]` |

| Panel B: Certified Compiled EP1 STARK Verifier (`OuterCompiled`) & Proof-Carrying Trailers | Binary / Trailer Artifact | `.text` / ELF Size | `ixcc verify-exe` Time | Live Verify Latency (`< 500 kB` zkSTARK) | Ref. Verify (Rust / Lean) | Tamper / Negative Controls |
|---|---|---:|---:|---:|---:|---|
| **`OuterCompiled` EP1 Balanced Verifier** (`verifyEp1BalancedCompiled_eq`) | Zero-`libc`/zero-GMP static ELF64 | `[TBD: v0.5 pin]` | `[TBD: v0.5 pin]` | `[TBD: v0.5 pin]` | `[TBD: v0.5 pin]` | `[TBD: v0.5 pin]` (100% reject) |
| **`.ix.cert` Mode `0x02` Trailer** (`verifySoundShippedMode02_sound`) | Embedded soundness trailer (K1–K5 + `OuterCompiled`) | `[TBD: v0.5 pin]` | `[TBD: v0.5 pin]` | n/a (load-time / linked) | — | `[TBD: v0.5 pin]` (100% reject) |

*$^\dagger$OxCaml uses explicit `local_`/unboxed mode annotations on K2–K3 where applicable. Full 34-fixture per-benchmark breakdown in Appendix B.*

### 8.5 Headline IxON Serialization/Hashing Summary & Matched Prior-System Comparisons

Table 7 pairs our headline IxON v5 serialization and hashing results (Panel A, expanded with complete wire layouts, `HashMath` Mode A/B analysis, and BLAKE3 vs. Poseidon2/hash-consing ablations in **Appendix A**) with matched empirical comparisons against prior ZK proof checkers, general-purpose RISC-V zkVMs, and verified host Lean kernels (Panel B).

**Table 7: Panel A — Headline Mathlib serialization & hashing summary (IxON v5 vs. `.olean`, `lean4export`, and `HashMath` Mode A/B; deep tables in Appendix A). Panel B — Matched comparisons against `zkPi`, `SP1`/`ZisK`, and `con-leche`/`con-ron`.**

| Panel A: Format / Mode (`Mathlib`) | Raw Size | `zstd -19` Size | Ratio vs. `.olean` | Ratio vs. `lean4export` | Addressing / Sharing / Hash Notes |
|---|---:|---:|---:|---:|---|
| **Lean 4 `.olean`** | `[TBD: v0.5 pin]` | `[TBD: v0.5 pin]` | `1.00×` | `[TBD: v0.5 pin]` | Module-granular C++ heap dump; unauthenticated |
| **`lean4export` (NDJSON 3.1)** | `[TBD: v0.5 pin]` | `[TBD: v0.5 pin]` | `[TBD: v0.5 pin]` | `1.00×` | Text export; unauthenticated, non-$\alpha$-invariant |
| **`HashMath` Mode A** (full shatter) | `[TBD: v0.5 pin]` | `[TBD: v0.5 pin]` | `[TBD: v0.5 pin]` | `[TBD: v0.5 pin]` | High-entropy 32B hashes per subterm defeat LZ77 |
| **`HashMath` Mode B** (DAG shatter) | `[TBD: v0.5 pin]` | `[TBD: v0.5 pin]` | `[TBD: v0.5 pin]` | `[TBD: v0.5 pin]` | Per-node content hashing inflates raw & compressed wire |
| **IxON v5 (`.ixe` full `anon`)** | `[TBD: v0.5 pin]` | `[TBD: v0.5 pin]` | `[TBD: v0.5 pin]` | `[TBD: v0.5 pin]` | Constant-level BLAKE3 + certified 3-phase sharing + $\alpha$-collapse |
| **IxON v5 (`.ixe` constant bodies)** | `[TBD: v0.5 pin]` | `[TBD: v0.5 pin]` | `[TBD: v0.5 pin]` | `[TBD: v0.5 pin]` | Excluding naming/metadata; BLAKE3 ($3\text{--}7$ GB/s vs. Poseidon2) |

| Panel B: Prior System / Backend | Matched Workload | Coverage | Prove / Check Wall Time | Amortized / Bottleneck Notes |
|---|---|---:|---:|---|
| **`zkPi`** (Mirage R1CS, CPU) [`laufer2024zkpi`] | Lean 3 `stdlib` / `mathlib` (1k sample) | 57.9% / 14.1% | ~38.0 h / ~9.6 h (242 s/thm) | 54.5% OOM, 20.5% `Quot.sound`; omits univ. poly., $\eta$, strings |
| **`Ixon-Rust` on `SP1` / `ZisK`** (+BLAKE3 precompile) | `Nat.add_comm` (44 consts, GPU) | 100.0% | `[TBD: v0.5 pin]` (ref: 14.0 s / 17.6 s) | 53.2M RISC-V cycles (~97k cyc/hb) |
| **`Ixon-Rust` on `ZisK`** (+BLAKE3 precompile) | `Vector.extract_append` / `List.mergeSort` | 0% / 100.0% | OOM (`>143` GiB) / 23m 30s (3 sh.) | `>7.0B` cycles; 147 GiB RAM |
| **`IxVM` (compiled `IxVM-C`, GPU)** | `Nat.add_comm` / `Vector.extract_append` / `Mathlib` | **100.0% safe** | `[TBD: v0.5 pin]` | Direct `IxCK → IxCC → Aiur`; zero RISC-V fetch/decode |
| **`con-leche` / `con-ron`** (`lean4export`, 1 CPU) [`conleche2026`, `conron2026`] | `Mathlib` (host check; `con-ron` zkVM pending) | 100.0% safe | `[TBD: v0.5 pin]` (ref: 17m 48s `con-leche`) | Unauthenticated text input; no succinct ZK proof |
| **`IxCK` (1 CPU / 32 CPU, `.ixe` bytes)** | `Mathlib` (host check, `ixck`) | **100.0% safe** | `[TBD: v0.5 pin]` | BLAKE3 byte auth + 108-role binding + ZFC model |

---

## §9. Limitations, Future Work: Ix 1.0, and Conclusion *(1.00 pp)*

### 9.1 Limitations of Ix 0.5

Five explicit engineering and cryptographic boundaries frame Release 0.5:
1. **Non-Logical Declarations and Statement Elaboration Scope:** `IxCK`'s ZFC-backed logical tier accepts 100% of safe mathematical declarations (blocking zero theorems), while fencing `partial` and `unsafe` metaprogramming declarations behind a typing-only tier and excluding compiler-trust axioms (`native_decide` must elaborate to kernel terms or `Eval` claims). Dynamically linked `ElabClaim` circuits certify a pure statement-oriented Lean 4 syntax subset (`Ix.Frontend`) rather than arbitrary tactic-driven Mathlib elaboration.
2. **Protocol `v6` Security Ceilings and Proof-Model Scope:** Shipped Protocol `v6` (32-byte BLAKE3 + $\mathbb{F}_{p^3}$) reaches `~128 b` classical ROM (capped at `127.71 b` by 256-bit BLAKE3) and `~64 b` standard-QRO (`~61.7 b` full-cap / `64.0 b` on `BatchLogDegLE 23`) in the idealized domain-separated sponge + Merkle QRO—byte-level multi-block BLAKE3 QROM lifting is post-0.5, arbitrary-depth PCD crosses recursion hops under the explicit `ChildKnowledgeAfter` + $\kappa$ heuristic, and `--stark-zk` HVZK is mechanized on `CertiFRI`'s Lean model rather than for the shipped Rust prover.
3. **Host Prover/Compiler TCB & ISA Model:** While emitted `IxCC` executables—including our `OuterCompiled` STARK verifier ELF—link zero C/`libc`/GMP, the host `ixcc` compiler, certificate rechecker, `ixck`, and native Lean verifier retain Lean's compiler/runtime, GMP, and `glibc` in their TCB; Rust/CUDA provers and verifiers are differentially tested rather than extracted; and `IxCC`'s 288-row x86-64 semantics awaits formal Sail x86-64 ISA agreement.
4. **Prover Hardware Footprint:** Although verification runs in milliseconds on commodity CPUs (and 257-byte margin proofs verify in microseconds), whole-library GPU proving targets server-grade 96–384 GB VRAM nodes (bounded on smaller hosts via trace sharding and 3-tier CUDA/host/disk spill).
5. **Independent Human Cryptographic Audit:** Mechanized Lean 4 theorems and internal red-teaming complement—but do not replace—an independent third-party human cryptographic audit prior to high-value production custody.

### 9.2 Future Work: Ix 1.0

Three architectural convictions—reinforced by recent public cryptographic developments—drive our roadmap from Ix 0.5 to **Ix 1.0**:

1. **Moving Beyond Pairing-Based Trusted Setups:** Pairing-based zkSNARKs (such as Groth16 and KZG-PLONK) rely on trusted setup ceremonies whose cryptographic and operational assumptions remain unsatisfying—even for universal powers-of-tau setups, which still incur concrete Cheon $q$-SDH and exTNFS security degradation alongside elliptic-curve discrete-logarithm exposure. That is why Ix 0.5 already makes transparent zkSTARKs its sole production proof endpoint and demotes pairings to `--allow-legacy`.
2. **Post-Quantum Migration Guidance and Frontier AI Capabilities:** The guidance of the cryptographic community—underscored by the public **Anthropic and OpenAI joint statement on cryptography** [`anthropicOpenai2026crypto`] alongside U.S. government (NSA/CISA) and broader industry post-quantum transition guidance—is clear: move decisively to post-quantum protocols. As the joint statement reports, testing of frontier AI models independently uncovered longstanding mathematical weaknesses in certain classical internet cryptography while NIST post-quantum standards remain unaffected. We view transitioning the entire verification stack to strong post-quantum protocols as prudent *even for components not directly implicated by current events*, as frontier AI mathematical capabilities continue to advance.
3. **Early-2027 Ix 1.0: ~256-Bit Classical ROM / ~128-Bit QROM & Sub-100 kB Proofs:**
   - **Protocol `v7` (`BLAKE2b-512` FRI + Quintic Goldilocks $\mathbb{F}_{p^5}$):** Because `Audit05Qrom64.lean` constructively proves that 32-byte BLAKE3 and cubic Goldilocks $\mathbb{F}_{p^3}$ cannot clear 100-bit or 128-bit QROM, **Ix 1.0 (targeted for early 2027)** upgrades to **64-byte RFC 7693 `BLAKE2b-512` FRI** and the **quintic Goldilocks extension field $\mathbb{F}_{p^5} = \mathbb{F}_p[X]/(X^5 - 3)$** ($\log_2 p^5 \approx 320$ b), achieving **~256-bit classical ROM / ~128-bit unbounded-depth QROM** security with only modest prover and verifier overhead. Key building blocks of Protocol `v7`—including pairwise-distinct 16-byte RFC 7693 domain separation, canonical 40-byte $\mathbb{F}_{p^5}$ serialization, chained-absorb/counter-mode-squeeze transcript injectivity (`V7TranscriptSound.lean`: `blake2bDomain_initState_injective`, `v7_absorb_squeeze_domains_disjoint`, `v7_absorbMsg_injective`, `v7_squeezeMsg_injective`, `v7_squeeze_single_compress`, `goldilocksExt5_ofBytesAt_pushBytes`), and Stage-1-pinned $\mathbb{F}_{p^5}$ Johnson + compressed-oracle QROM soundness (`GoldilocksExt5*.lean`, `Ix.Cert.Pq.Security128PqAudit`)—are already prototyped and machine-checked in `CertiFRI` and `Ix`.
   - **Akita Transparent Lattice-Based PCS (`< 100 kB` Proofs):** To compress final transparent post-quantum proofs from Ix 0.5's `< 500 kB` zkSTARKs down to **`< 100 kB`** without reintroducing elliptic curves or trusted setups, Ix 1.0 will compose Protocol `v7` with an implementation of **Akita** [`dao2026akita`]—a transparent, high-performance Module-SIS lattice-based polynomial commitment scheme (extending *Hachi* via setup offloading and sublinear prover memory)—delivering compact, fully post-quantum certificates at high verifier speed.

**Companion Paper (`IxPL`).**
Standalone programming-language infrastructure built atop Ix's certified `IxON`/`IxCK`/`IxCC` core—including whole-library pure frontend elaboration (`Ix.Frontend`), commutative type-contract-preserving semantic version control (`IxVCS`), 4-tier content-addressed storage with Iroh P2P (`IxStore`), the `Lane` multi-agent theorem-proving workbench, zero-lexer-pollution surface substructural modes (`open scoped Ix.Modes` / `IxCK/Resource`), self-hosting `IxCK`, and `IxOS` Ring-0 software-isolated processes—is detailed in a companion paper (`outline_ixpl.md`), alongside trustless declaration-granular build/binary caches and post-quantum proof markets.

### 9.3 Conclusion

Fermat's 1637 marginal note captured a timeless asymmetry: formal mathematical statements are compact, whereas their proofs—and, in the era of AI autoformalization, the cost of re-verifying them—can grow to tens of millions of lines. By uniting content-addressed $\alpha$-invariant serialization (`IxON`), a $\mathsf{ZFC}$-backed certified Lean 4 typechecker (`IxCK`), a dual-target produce-and-recheck certified compiler (`IxCC` targeting zero-`libc` x86-64 and Formal `Aiur`), a single-source compiled universal zkVM (`IxVM`) over QROM-verified `CertiFRI` STARKs, 19-shape recursive aggregation with dynamic circuit linking and certified statement elaboration (`ElabFLT`), a 4-hop compiled outer shrinker checked by a certified zero-`libc` x86-64 verifier ELF (`OuterCompiled`), and 257-byte transparent BLAKE3 Merkle margin amortization (`Ix.Margin`), Ix turns Necula and Lee's proof-carrying code into practical, post-quantum **argument-carrying code**. Over a 256-theorem table, every theorem carries post-quantum evidence of its proof in 257 bytes—fitting cleanly inside Fermat's 262-byte margin—while Protocol `v7` and Akita chart a clear early-2027 path to ~128-bit QROM security in under 100 kB.

---

## Appendices *(Outside Main-Text Page Budget)*

> **Drafting & Placeholder Convention:** All Release 0.5 clean-room benchmark cells marked `[TBD: v0.5 pin]` are deterministically regenerated from `data/v05_manifest.json` via `scripts/gen_paper_assets.py` once the `v0.5.0` release commit freezes. Prior directional or historical reference measurements (such as Sam's Wave 5 + K4 Pillars 1–3 paired Ryzen 9 7900 suite, pre-cutover `IxVM-HW` GPU runs, and prior `IxON` corpus comparisons) are explicitly labeled as reference rows and never conflated with pinned `v0.5.0` release measurements.

## Appendix A: IxON — Wire Specification, Compact Margin Format, Worked Example, and Format Comparison

### A.1 Scope, Versioning (`ixon-v5` & `(0, 5)` Headers), and Notation

This appendix specifies the **Ix Objective Notation (IxON)** wire format (`wireFormatId = "ixon-v5"` in `IxCK/Ixon/Codec.lean` and `WIRE_FORMAT_ID` in `crates/ixon/src/lib.rs`), mirrored across `Ix/Ixon.lean`, `Ix/Claim.lean`, `Ix/Catalog.lean`, `Ix/Ixon/CircuitMeta.lean`, `Ix/Margin.lean`, and `crates/ixon/src/{serialize,proof,metadata,circuit_meta,catalog}.rs`.

- **Envelope & Scope Versioning:**
  - `.ixe` environments begin with a 1-byte `TagN(4)` envelope header under flag `0xE`: `0xE4` (`LEGACY_ENV_VERSION = 4`, unbound environment without role binding) or `0xE5` (`BINDING_ENV_VERSION = 5`, role-bound environment carrying a mandatory `E8 03` role-table binding header).
  - Checked claims, proof envelopes, and `.ixc` catalog manifests bind their wire grammar via checked scope bytes preceding the payload: current pre-freeze implementation writes `[OBJECT_FORMAT = 0x04][validator: u8]`, upgrading at the `v0.5.0` release freeze to explicit 2-byte `(major: u8, minor: u8)` = `(0, 5)` release headers (`00 05 <validator>` in claims/proofs and `major:u8(0) minor:u8(5) validator:u8(3)` in `.ixc` manifests).
  - Individual constants carry **no** envelope version byte inside their hashed payload, so mathematical content addresses remain invariant across envelope upgrades unless the constant grammar itself changes.
- **Notation:** Write $H$ for 32-byte BLAKE3-256, $A$ for a 32-byte content address, $N(n) = T_0(0, n)$ for a `TagN(0)` unsigned 64-bit integer, $T_f(t, n)$ for a `TagN(f)` header ($f \in \{0, 2, 4\}$) with little-endian continuation bytes, $\Vert$ for byte concatenation, `u8` for one unsigned byte, `Vec(X)` for $N(\text{len})$ followed by `len` entries of `X`, `Bytes` for $N(\text{len})$ followed by `len` raw bytes, and `Option(X)` for `00` (absent) or `01 || X` (present). All indices are zero-based.

### A.2 Bijective Scalar and Tag Encodings (`TagN`)

IxON encodes all variable-length integers and constructor headers with a single bijective 6-rung code family **`TagN(f)`** for flag widths $f \in \{0, 2, 4\}$ (`IxCK/Ixon/Codec.lean`, proved bijective in `IxCK/Ixon/Verify/TagN.lean`). Unlike LEB128 or variable-bit universal codes, `TagN(f)` packs the constructor tag into the high $f$ bits of the first byte and uses exact rung-offset subtraction so every legal $(t, n) \in [0, 2^f - 1] \times [0, 2^{64} - 1]$ has a **unique** byte representation of width $1, 2, 3, 4, 5$, or $9$ bytes.

With payload width $r = 8 - f$, top payload bit $L$ (bit $r - 1$), and second payload bit $M$ (bit $r - 2$) in the header byte $[t : f][L : 1][M : 1][\text{low} : r - 2]$ (MSB first):
- **Rung 1 ($L = 0$, 1 byte):** low $r - 1$ bits directly encode $n \in [0, R_1(f))$, where $R_1(f) = 2^{r-1}$.
- **Rung 2 ($L = 1, M = 0$, 2 bytes):** low $r - 2$ bits (high part) plus 1 trailing byte (low part) encode $n - R_1(f)$ for $n \in [R_1(f), R_2(f))$, where $R_2(f) = R_1(f) + 2^{(r-2)+8}$.
- **Rungs 3–6 ($L = 1, M = 1$, 3/4/5/9 bytes):** low $r - 2$ bits form a selector $c \in \{0, 1, 2, 3\}$ choosing $b \in \{2, 3, 4, 8\}$ trailing little-endian bytes holding $n - R_{c+2}(f)$, where $R_3 = R_2 + 2^{16}$, $R_4 = R_3 + 2^{24}$, $R_5 = R_4 + 2^{32}$, and $R_6 = R_5 + 2^{64}$. Any selector $c \ge 4$ (possible only for $f \in \{0, 2\}$) and any 9-byte payload with $R_5(f) + x \ge 2^{64}$ are rejected fail-closed.

| Code | Header Layout | Rung 1 ($R_1$) | Rung 2 ($R_2$) | Rung 3 ($R_3$) | Rung 4 ($R_4$) | Rung 5 ($R_5$) |
|---|---|---:|---:|---:|---:|---:|
| `TagN(4)` ($T_4$) | `[t:4][L:1][M:1][low:2]` | 0–7 (`8`) | `1,032` | `66,568` | `16,843,784` | `4,311,811,080` |
| `TagN(2)` ($T_2$) | `[t:2][L:1][M:1][low:4]` | 0–31 (`32`) | `4,128` | `69,664` | `16,846,880` | `4,311,814,176` |
| `TagN(0)` ($N$) | `[L:1][M:1][low:6]` | 0–127 (`128`) | `16,512` | `82,048` | `16,859,264` | `4,311,826,560` |

*Concrete examples:* $T_4(1, 5) = \mathtt{15}$; $T_4(1, 8) = \mathtt{18\;00}$; $T_4(1, 256) = \mathtt{18\;F8}$ ($256 - 8 = 248$); $T_4(1, 1032) = \mathtt{1C\;00\;00}$ ($L=1, M=1, c=0$); $T_2(3, 5) = \mathtt{C5}$; $T_2(3, 100) = \mathtt{E0\;44}$ ($100 - 32 = 68$); $N(1000) = \mathtt{83\;68}$ ($1000 - 128 = 3 \times 256 + 104$).

### A.3 Universes and Expressions

- **Universes (`TagN(2)`):** $\operatorname{Sort}(0) = \texttt{Prop}$ and $\texttt{Type} = \operatorname{Sort}(\operatorname{succ}(0))$. $T_2(0, 0)$ encodes `Zero`; $T_2(0, n)$ ($n > 0$) applies $n$ successors to a following base universe (e.g., $\operatorname{succ}^3(0) = \mathtt{03\;00}$); $T_2(1, 0)$ and $T_2(2, 0)$ encode `max(u, v)` and `imax(u, v)` followed by two universes; $T_2(3, i)$ encodes positional universe parameter $i$. Primary table entries $U$ are `canonUniv`-normalized and sorted by serialized key.
- **Expressions (`TagN(4)` flags `0x0`–`0xB`):** Evaluated over enclosing constant tables $(S, R, U)$:

| Flag | Scalar $n$ / Constructor | Wire Payload & Semantics |
|---|---|---|
| `0x0` | Universe index / `Sort` | None; universe $U[n]$. |
| `0x1` | Variable index / `Var` | None; de Bruijn index ($0$ = innermost binder). |
| `0x2` | Univ arity / `Ref` | $N(i)$ then $n$ univ indices ($N$); reference $R[i]$ instantiated from $U$ (e.g., `Ref(0, [0, 1])` = `22 00 00 01`). |
| `0x3` | Univ arity / `Rec` | $N(i)$ then $n$ univ indices ($N$); mutual-block member $i$. |
| `0x4` | Field index / `Prj` | $N(i)$ then $E$; project field $n$ from $E$ of structure $R[i]$. |
| `0x5`, `0x6` | Blob index / `Str`, `Nat` | None; $R[n]$ addresses UTF-8 string (`0x5`) or minimal little-endian natural (`0x6`) blob. |
| `0x7` | Run length / `App` | Function $E$, then $n$ arguments in application order (`(((f a) b) c)` = `73 f a b c`). |
| `0x8` | Binder count / `Lam` | $n$ domain types $E$ (outermost first), then body $E$. (Binder modes & `PropWhen` live in §A.4 `binders`.) |
| `0x9` | Binder count / `All` | $n$ domain types $E$ (outermost first), then codomain $E$. (Binder modes & `PropWhen` live in §A.4 `binders`.) |
| `0xA` | Packed `LetMode` / `Let` | Scalar $n = \text{nonDep} \mathbin{|} (\texttt{LetMode.toCode} \ll 1) < 16$ (`0`/`1` for default Lean `let`), then `ty:E`, `val:E`, `body:E`. |
| `0xB` | Sharing index / `Share` | None; expression $S[n]$ (does not shift de Bruijn indices). |

Decoders reject empty telescopes ($n = 0$ for `App`/`Lam`/`All`) and non-maximal runs whose base or body begins with the same outer constructor. In `ixon-v5`, resource modes (`IxCK/Ixon/Types/Modes.lean`) replace inline v4 contract bytes: `BinderMode` has 7 legal codes (`0=many`, `1=borrowed`, `2=unique`, `3=uniqueBorrowed`, `4=once`, `5=onceBorrowed`, `6=erased`), `ResultMode` has 4 codes (`0=shared`, `1=borrowed`, `2=unique`, `3=uniqueBorrowed`), `AllMode` packs `input | (result << 3)` into 5 bits (28 legal values, default `0`), and `LetMode` adds `7=borrow` to the 7 `BinderMode` values. Plain Lean declarations emit code `0` throughout.

### A.4 5-Tuple Constants, Mutual Blocks, `BinderBlock`/`PropWhen`, and Literal Blobs

Every IxON v5 constant is a **5-tuple** $C = (I, S, R, U, B)$ serialized as
$$\operatorname{encode}(I) \Vert \operatorname{Vec}(E) \Vert \operatorname{Vec}(A) \Vert \operatorname{Vec}(\mathrm{Univ}) \Vert \operatorname{Vec}(\mathrm{BinderBlock})$$
with content address $a = H(\operatorname{encode}(C))$. Ordinary declarations start with $T_4(\mathtt{0xD}, v)$; mutual blocks start with $T_4(\mathtt{0xC}, m)$ followed by $m$ `MutConst` records (`00` Definition, `01` Inductive, `02` Recursor) sharing $(S, R, U, B)$.

| Header | Variant | Wire Payload (counts/indices in `TagN(0)`; Booleans `00`/`01`) |
|---|---|---|
| `D0` | `Definition` | Flags byte: low nibble $(\mathrm{kind}\ll 2)\mathbin{|}\mathrm{safety}$ ($\mathrm{kind}\in\{0\text{ defn},1\text{ opaq},2\text{ thm}\}$, $\mathrm{safety}\in\{0\text{ unsafe},1\text{ safe},2\text{ part}\}$), high nibble `DefAsserts` (`alloc ∈ {0 unrestricted, 1 noRc, 2 noAlloc} | (boundedStack << 2)`, `< 8`, must be `0` on theorems); `lvls:N`; `typ:E`; `value:E`. |
| `D1` | `Recursor` | Flags byte (bit 0 = `k`, bit 1 = `isUnsafe`, `≤ 3`); `lvls`, `params`, `indices`, `motives`, `minors` (`N`); `typ:E`; `Vec(fields:N rhs:E)`. |
| `D2` | `Axiom` | `isUnsafe:u8`; `lvls:N`; `typ:E`. |
| `D3` | `Quotient` | `kind:u8` (`0=type`, `1=ctor`, `2=lift`, `3=ind`); `lvls:N`; `typ:E`. |
| `D4` | `ConstructorProj` | `idx:N`; `cidx:N`; `block:A` (empty $S, R, U, B = \mathtt{00\;00\;00\;00}$). |
| `D5`–`D7` | `Rec`/`Ind`/`Def` Proj | `idx:N`; `block:A` (`D5` recursor, `D6` inductive, `D7` definition; empty $S, R, U, B$). |

Inside mutual blocks, `Inductive = isUnsafe:u8 lvls:N params:N indices:N typ:E ctors:Vec(Constructor)` and `Constructor = flags:u8(bit0=isUnsafe, bit1=listedFieldModes) lvls:N cidx:N params:N fields:N [fieldModes:u8^fields if bit1] typ:E`, where `FieldMode` is `0=inherited` or `1=shared` (when listed, at least one field must be `shared`).

- **Binder-Data Section (`BinderBlock` & `PropWhen`):** Records for every `Lam` and `All` binder both its `AllMode` and its `IxCK` `PropWhen` predicate (whether the binder's codomain sort evaluates to `Prop` = level 0):
  ```text
  binders := nblocks:N block[nblocks]          -- strictly sorted by (shared, index, variant)
  block   := shared:u8(0=root|1=share) index:N variant:N nnodes:N node[nnodes]
  node    := (tag | mode<<3):u8                -- tag 0=never, 1=zero (always Prop), 4=undecided
           | (2   | mode<<3):u8 k:N p[k]:N     -- tag 2=ifAllZero(params) (nonempty, strictly ascending, < lvls)
           | 0x03 variant:N                    -- tag 3=share (references sharing-entry variant; no mode bits)
  ```
  Nodes follow pre-order traversal over every `Lam`, `All`, and binder-bearing `Share` site. `Ixon.Constant.bindersCanonical` requires `lvls < 2^32`, sorted blocks, and valid ascending universe-parameter lists in `ifAllZero`. Because `binders` enters the constant's serialized bytes, content addresses cryptographically commit to both `PropWhen` zero-ness and resource modes.
- **Sharing & Blobs:** Sharing entries $S[i]$ may reference only $S[j]$ with $j < i$, produced by the certified 3-phase `canonicalSharingTiered` optimizer (`IxSharingVerify`). Literal blobs store raw UTF-8 strings or minimal little-endian `Nat` bytes (`0 = 00`, `256 = 00 01`) addressed at $H(\text{bytes})$.

### A.5 Merkle Roots, Assumption Trees, Claims, Commitments, and Selective Revelation

- **Canonical Merkle Trees:** Leaf hash $L(a) = H(\mathtt{00} \Vert a)$, internal join $J(l, r) = H(\mathtt{01} \Vert l \Vert r)$, 32-byte zero sentinel $Z = \mathtt{00}^{32}$ for empty sets and odd-level padding. Leaves are sorted ascending by 32-byte digest and deduplicated; a singleton $\{a\}$ has root $L(a)$. An `AssumptionTree` (`0xE2`) serializes a prefix-coded tree (`00 A` leaf, `01` padding $Z$, `02 Tree Tree` internal node).
- **Claims (`0xE`) and Proof Envelopes (`0xF`):** Each claim $q$ has digest $d = H(\operatorname{encode}(q))$, begins with `TagN(4)` flag `0xE`, followed by checked scope bytes (`[format][validator]`, where `validator ∈ {0 structural-v1, 3 erased-lean-v2, 4 erased-lean-v2-assumed, 5 erased-lean-v2-class, 7 compile-v2}`; retired validators `1`, `2`, `6` and reserved `8`, `9` are refused). Typing claims carry `ClaimContext` $\kappa = \text{spec}{:}A \Vert \text{binding}{:}A \Vert \text{axioms}{:}\operatorname{Option}(A)$ ($c \in \{65, 97\}$ B) and optional assumption root ($o \in \{1, 33\}$ B). Proof envelopes replace the `0xE` tag with the matching `0xF` tag and append `proof:Bytes`.

| Claim Tag | Proof Tag | Validator(s) | Variant | Payload After Scope (Wire Order) |
|---|---|---|---|---|
| `E3` | `F0` | `03` | `Eval` | $\kappa$, `input:A`, `output:A`, `Option(A)` assumptions |
| `E4` | `F1` | `03` / `04` | `Check` | $\kappa$, `const:A`, `Option(A)` assumptions (101 B unconditional / 133 B conditional at 1-byte format) |
| `E5` | `F2` | `03`–`05` | `CheckEnv` | $\kappa$, `root:A`, `Option(A)` assumptions (101 B unconditional / 133 B conditional) |
| `E6` | `F3` | `00` | `Reveal` | `comm:A`, `RevealConstantInfo`, `Option(A)` binders hash |
| `E7` | `F4` | `00` | `Contains` | `tree:A`, `const:A` (67 B) |
| `E8 00` | `F5` | `03` | `Catalog` | `members:A` (canonical Merkle root over unconditional `CheckEnv` claim digests) |
| `E8 01` | `F6` | `02` | *(retired)* | Retired resource claim — unconditionally rejected by all 0.5 readers |
| `E8 02` | `F7` | `03` | `Binding` | `spec:A`, `binding:A` (role table `E8 03` meets `spec`) |
| `E8 05` | `F8 00` | `07` | `Compile` | `env:A`, `Option(A)` roleTable, `target:A`, `policy:u8`, `abiArity:N`, `elfHash:A` |
| `E8 0B` | *(dynlink)* | `03` | `ElabClaim` | `kind:u8`, `flags:u8`, `sourceAddr:A`, `outputAddr:A`, optional `imports`/`syntax`/`exports` ($A$) (70–134 B) |

- **Blinded Commitments & Selective Revelation:** A commitment over 32-byte secret $s$ and constant address $a$ has digest $c = H(\mathtt{E1} \Vert s \Vert a)$ and 65-byte opening $\mathtt{E1} \Vert s \Vert a$. `RevealConstantInfo` starts with a 1-byte variant (`0..8`) and a `TagN(0)` field-presence bitmask (with strict high-bit rejection via `requireMask`), emitting present fields in ascending bit order (variant 0 `Definition` masks 6 fields: `kind`, `safety`, `lvls`, `typ`, `value`, `asserts`; variant 1 `Recursor` masks 9 fields; `Constructor` inside `Inductive` masks 7 fields including `fieldModes`).

### A.6 Compact 257-Byte Merkle Margin Wire Format (`Ix.Margin`)

To fit transparent post-quantum evidence of an individual theorem inside Fermat's **262-byte** 1670 Diophantus margin note (*"...in duas eiusdem..."*), `Ix/Margin.lean` defines two canonical compact Merkle inclusion formats over a curated sorted, deduplicated export table (`MarginTable`) bound to a single aggregated zkSTARK `CheckEnv` root:

1. **Path-Only Mode (`MarginProof`, up to 256 theorems, depth $0 \le d \le 8$):**
   ```text
   [index : u8] [sib_0 : 32 B] [sib_1 : 32 B] ... [sib_{d-1} : 32 B]
   ```
   - Exact wire length: $1 + 32d$ bytes (1 B for $d=0$; 225 B for $d=7$; **257 B** for $d=8 \implies 256$ theorems, $257 \le 262$ bytes).
   - Bit $i$ of `index` (`(index >>> i) &&& 1 == 1`) specifies `isLeft` at tree level $i$, matching `Ix.Merkle.merkleProofCanonical`.
   - **Fail-closed canonicality:** `MarginProof.de` rejects empty buffers, lengths where `(len - 1) % 32 != 0`, depths $d > 8$, and any nonzero high index bit (`index >= 2^d`). Verification requires the reader to know the target constant address $a$ (recomputed from the theorem record or statement) and the committed table root $r$, executing at most 8 BLAKE3-256 compressions (`ix margin verify`).

2. **Embedded-Leaf Mode (`MarginEmbeddedProof`, up to 128 theorems, depth $0 \le d \le 7$):**
   ```text
   [index : u8] [leaf : 32 B] [sib_0 : 32 B] ... [sib_{d-1} : 32 B]
   ```
   - Exact wire length: $33 + 32d$ bytes (**257 B** at $d=7 \implies 128$ theorems, $257 \le 262$ bytes).
   - Used when the reader holds a blinded commitment or wishes the margin note itself to carry the 32-byte leaf digest without transmitting the full constant record. `MarginEmbeddedProof.de` fails closed on `< 33` bytes, misaligned body length, $d > 7$, or `index >= 2^d`.

3. **Curated Export Table (`MarginTable` JSON):** Stores `version = 1`, `root` (64-hex), `count` ($1..256$), `depth`, `proofBytes`, optional aggregate `proof` digest, and strictly address-sorted `entries: [{index, address, name?}]`; `MarginTable.fromJson` recomputes `merkleRootCanonical` and fails closed on any sorting, duplicate, count, depth, or root mismatch.

### A.7 `.ixe` Environments, Optional Unhashed §7 Circuit Metadata, Metadata Arenas, and `.ixc` Catalogs

An `.ixe` file lays out hot anonymous kernel data first, optional nominal metadata second, and an optional unhashed circuit-scheduling trailer last:

```text
Header (unbound)      = E4 root:A main:Option(A) assumptions:Vec(A)
Header (role-bound)   = E5 root:A main:Option(A) assumptions:Vec(A)
                        binding-addr:A binding:Bytes        -- canonical E8 03 role table
1. Blobs              = Vec(A Bytes)                        -- strictly ascending by A
2. Constants          = Vec(A Bytes)                        -- strictly ascending by A; root = Merkle(§2 keys)
3. Anon hints         = Vec(delta:N hint:N)                 -- delta-coded §2 ranks + fused unfold hints
4. Names              = Vec(A NameComponent)                -- 00 anon root; 01 parent utf8; 02 parent nat
5. Named              = Vec(name:N const:N hint:N Bytes)    -- sorted by name hash; ConstantMeta + original?
6. Commitments        = Vec(commit:A secret:A payload:A)
7. CircuitMeta (opt.) = E8 10 version:u8(1) ...             -- TagN(4, 0xE, 24); UNHASHED trailer
```

- **Optional Unhashed §7 Circuit Metadata (`Ix/Ixon/CircuitMeta.lean`):** Tagged `TagN(4, 0xE, 24)` (`0xE8 0x10`, schema version `1`), omitted completely when absent so legacy `.ixe` files remain byte-for-byte identical. Carries `CircuitRangeCheckMode`, auto-inline thresholds, address-keyed `CircuitFnSchedule` bitmasks (11-bit mask covering `inline`, `group`, `unroll`, `lanes`, `isStatic`, `repr`, `intrinsic`, `splitFastpath`, `fuelParam`, `noFuel`), `CircuitBudget` fail-closed ceilings, `CircuitAiurConfig` (`maxDegree = 3`), and address-keyed Tier-2 `CircuitGuessMeta` (`subject`, `checker`, `theoremAddr`, `compAddr?`, optional diagnostic `name`). Because §7 sits outside §2 and never enters any constant's bytes or the environment Merkle root, adding or changing circuit schedules produces **zero** content-address churn.
- **Reconstruction Metadata Arenas (`ConstantMeta`):** Post-order expression metadata arenas (`kind ∈ {0..9}` packed as `(kind << 3) | implicitChildMask`) encode unshared `App` nodes with two implicit predecessors in a single byte (`0x0B`), paired with `meta-sharing`, `meta-refs`, `meta-univs`, and universe `patches`.
- **Catalog Manifests (`.ixc`, `Ix/Catalog.lean`):** Magic `49 58 43 00 00 00 00 00`, `version:u32(3)`, `flags:u32` (bit 0 = chunked vs. fat pieces), scope bytes (`OBJECT_FORMAT` + `validator`, upgrading to `major:u8(0) minor:u8(5) validator:u8(3)` at `v0.5.0` freeze), `membersRoot:A`, `contentRoot:A`, `Vec32(Member)` (pinning per-member `envRoot`, `binding`, `constCount`, `label`, `toolchain`, `sourcePin`, topo-ordered `deps`, optional `preimage`), and storage table.

### A.8 Worked Hex Example: `propId`

Consider `theorem propId (P : Prop) (h : P) : P := h` (`Ix/Ixon/ElabClaim.lean` `propIdSource`). With empty sharing and reference tables, universe table $U = [\text{Zero}]$, and complete v5 `BinderBlock`s (two `BinderNode.zero` = `0x01` nodes for both root 0 `typ` and root 1 `val`), its canonical 5-tuple serialization is exactly **28 bytes**:

```text
Constant (28 B):
  D0 09 00                      -- Defn (D0), thm(2)<<2 | safe(1) | asserts(0)<<4 = 09, lvls = 00
  92 00 10 11                   -- typ: All telescope (len=2): Sort(0), Var(0) -> Var(1)
  82 00 10 10                   -- val: Lam telescope (len=2): Sort(0), Var(0) => Var(0)
  00                            -- sharing: N0(0)
  00                            -- refs:    N0(0)
  01 00                         -- univs:   N0(1), [Zero (00)]
  02                            -- binders: N0(2) BinderBlocks
    00 00 00 02 01 01           --   block 0: root(0), idx=0(typ), var=0, 2 nodes [zero, zero]
    00 01 00 02 01 01           --   block 1: root(0), idx=1(val), var=0, 2 nodes [zero, zero]

a = H(constant) = abc414fda6c86538a26afae4d7e30343093f105d45fd6ebf09adc8ac20b8d7f3
r = H(00 || a)  = db9f60c054ef86eb1d514eb6473957d1955cfbace59eff745f9c6fcf8359ae0c
d = H(E4 || <scope> || s || b || 00 || a || 00)          -- unconditional Check claim (101 B @ 1B fmt)
Bundle (167 B):  E4 [r:32] 01 [a:32] 00 | 00 | 01 [a:32] 1C [const:28]
                 | 00 | 01 [H(00):32] 00 | 00 | 00
```

The matching unconditional `CheckEnv` claim replaces `E4` with `E5` and `a` with `r`; the membership claim is `E7 || <scope:structural> || r || a` (67 B). Renaming `propId`, `P`, or `h` (e.g., to `propIdRenamed`, `Q`, `q`) modifies only optional §4–5 metadata, leaving `a`, `r`, and `d` bit-for-bit invariant.

### A.9 Deep Comparison with Export and Content-Addressed Formats

The table below contrasts **IxON (`.ixe` v5)** against Lean 4's native **`.olean`** format, **`lean4export`** (NDJSON 3.1, consumed by `nanoda_lib`, `Comparator`, and `con-leche`), and **`HashMath`** (both **Mode A** full shatter `> 33 B` and **Mode B** DAG-only shatter `> 33 B`). Other proof-assistant binary formats—such as Metamath Zero's **`.mmb`** (stack-machine proof streams over fixed nominal tables) and Dedukti's **`lean2dk`** (text encoding into $\lambda\Pi$-calculus modulo)—likewise lack cryptographic content addressing for full Lean 4 environments with universes, mutual blocks, and literal blobs.

| Dimension | Lean 4 `.olean` | `lean4export` (NDJSON 3.1) | `HashMath` Mode A (Full Shatter) | `HashMath` Mode B (DAG Shatter) | **IxON (`.ixe` v5)** |
|---|---|---|---|---|---|
| **Wire / Hash** | Relocated C++ heap region | Newline-delimited JSON text | LEB128 + SHA-256 binary | LEB128 + SHA-256 binary | Bijective `TagN(0/2/4)` + BLAKE3-256 |
| **Bound variables** | De Bruijn + binder `Name` | De Bruijn + binder `Name` | Nameless de Bruijn | Nameless de Bruijn | Nameless de Bruijn + maximal telescopes |
| **Universe params** | Nominal `Name` | Nominal `Name` ID (`in`) | Nameless de Bruijn | Nameless de Bruijn | Nameless de Bruijn via sorted `univs` |
| **Constant refs** | Nominal `Name` + 64-bit ptr | File-local integer ID (`in`) | Inline 32 B SHA-256 digest | Inline 32 B SHA-256 digest | 1–2 B `TagN(0)` index into per-const `refs` |
| **Mutual blocks** | Nominal per-decl records | Nominal `inductive` JSON | Source-order block + `iref` | Source-order block + `iref` | Verbatim block (`0xC`) + `Rec`/projections |
| **Subterm sharing** | Heap pointer graph | Exporter-order `ie` table | DHT shatter all nodes $>33$ B (`href`) | DHT shatter shared DAG $>33$ B (`href`) | Certified 3-phase local `Share` (down to 2 B) |
| **$\alpha$-invariant / Merkle** | No / No | No / No | Yes (inductive fragment) | Yes (inductive fragment) | **Yes** (full $\alpha$-quotient + canonical Merkle) |
| **Whole-Mathlib fidelity** | Yes (native) | Requires patches$^a$ | Fails unmodified$^b$ | Fails unmodified$^b$ | **Yes** (100% safe decls; 5 compiler-trust roles fenced) |
| **Literals & modes** | Native `Expr.lit` | `natVal`/`strVal` JSON | None (unary `Nat.succ` only) | None (unary `Nat.succ` only) | Content-addressed `blobs` + `BinderBlock`/`PropWhen` |
| **Nominal metadata** | Mingled in kernel `Expr` | Mingled in `ie` (lossy$^a$) | Permanently discarded | Permanently discarded | Decoupled in §§4–6 + unhashed §7 `CircuitMeta` |
| **Init+Std raw (`v0.5` pin / ref)** | `[TBD: v0.5 pin]` *(per-mod)* | `[TBD: v0.5 pin]` *(ref: 622.4 MB)* | `[TBD: v0.5 pin]` *(ref: 958.7 MB anon / 615.4 body$^c$)* | `[TBD: v0.5 pin]` *(ref: 451.4 MB DAG$^c$)* | `[TBD: v0.5 pin]` *(ref: **122.7 MB** anon)* |
| **Init+Std `zstd -3` / `-19` (ref)** | `[TBD]` *(ref: — / 139.6 MB)* | `[TBD]` *(ref: 106.9 / 69.5 MB)* | `[TBD]` *(ref: 904.3 / 832.7 MB anon$^c$)* | `[TBD]` *(ref: 212.7 / 161.1 MB DAG$^c$)* | `[TBD]` *(ref: **54.4 / 38.1 MB** anon)* |
| **Mathlib raw (`v0.5` pin / ref)** | `[TBD: v0.5 pin]` *(per-mod)* | `[TBD: v0.5 pin]` *(ref: 6,342.7 MB)* | `[TBD: v0.5 pin]` *(ref: 9,280.1 MB anon / 5,910.1 body$^c$)* | `[TBD: v0.5 pin]` *(ref: 4,262.7 MB DAG$^c$)* | `[TBD: v0.5 pin]` *(ref: **1,195.5 MB** anon / 882.2 body)* |
| **Mathlib `zstd -3` / `-19` (ref)** | `[TBD]` *(ref: 1,038.6 / 929.8 MB)* | `[TBD]` *(ref: 1,043.8 / 675.0 MB)* | `[TBD]` *(ref: 9,073.4 MB anon; 5,637.6/5,263.7 body$^c$)* | `[TBD]` *(ref: 2,413.8 / 1,999.1 MB DAG$^c$)* | `[TBD]` *(ref: **621.4 / 443.7 MB** anon; **194.2 MB** body)* |
| **Verified codec / sharing / kernel** | No / No / No | Parser / No / `con-leche` | No / No / No | No / No / No | **Yes** (`TagN` / `IxSharingVerify` / `IxCK`) |

*Notes:* $^a$Stock `lean4export` drops `isInternal` roots by default (omitting 13,630 `Init+Std` and 64,538 `Mathlib` constants in the reference measurement) and keys its `ie` table on `Expr.eqv`, overwriting binder names and implicitness across $\alpha$-equivalent subterms; NDJSON parsing alone took $1.85 \times 10^{12}$ instructions ($18.1\%$ of `con-leche`'s runtime). $^b$Unmodified `HashMath` covers only $64.9\%$ of `Init+Std` and $67.8\%$ of `Mathlib` (omitting literals, opacity/reducibility hints, mutual defs, quotients, and recursors), and a bug in HashMath's `Subterm.lean` explodes unshattered trees to $4.09\,\text{TB}$ (`Init+Std`) / $46.58\,\text{PB}$ (`Mathlib`). $^c$Patched `HashMath` reference measurements: Mode A shatters every subterm $> 33$ B ($10.26\text{M}$ / $101.11\text{M}$ entries on `Init+Std` / `Mathlib`); Mode B shatters only shared DAG subterms $> 33$ B ($1.11\text{M}$ / $11.03\text{M}$ entries).

#### Three Key Design Tradeoffs

1. **Certified 3-Phase Sharing vs. Heuristic Sharing (`IxSharingVerify`):** Inline 32-byte digests (as in `HashMath`) prevent sharing any subterm $\le 33$ B and inject high-entropy hashes across every expression spine, defeating downstream LZ/zstd compression ($9{,}073.4\,\text{MB}$ vs. $443.7\,\text{MB}$ on Mathlib). IxON isolates 32-byte digests into per-constant `refs` tables and runs the machine-checked 3-phase `canonicalSharingTiered` pass (`optimizeUniform_minimum` + `allocate_optimal` in `IxSharingVerify`, 276 audited roots): Phase 1 computes an exact byte-minimum DAG partition over the fixed uniform-cost family; Phase 2 orders entries topologically to assign high-frequency subterms to 1-byte `TagN(4)` `Share` indices (`0..7`) before 2-byte rungs (`8..1,031`); Phase 3 verifies layout length, re-expansion equivalence, and wire bounds fail-closed, compressing Mathlib's unshared $2.14 \times 10^{14}$ B down to $882.2\,\text{MB}$ raw constant bodies ($194.2\,\text{MB}$ `zstd -19`).
2. **$\alpha$-Alias Collapse & Decoupled Metadata:** Stripping nominal names and binder styles into §§4–5 lets syntactically identical declarations across libraries collapse to one canonical Section-2 address (`783,115` Mathlib decls $\to$ `672,938` unique constants in the reference run), while preserving full lossless round-trip decompilation via post-order binder arenas and minimum-merged Section-3 unfold hints.
3. **BLAKE3-256 vs. Arithmetic Sponges (Poseidon2 / Hash-Consing):** Arithmetization-oriented sponges (Poseidon2 over Goldilocks) are attractive for pure in-circuit hash-consing, but incur slower off-circuit hashing across multi-gigabyte libraries, carry shorter algebraic cryptanalysis histories, and tie content addresses to a single proof-system field. IxON therefore commits all mathematical identities with standard **BLAKE3-256** (achieving `~127.7b` classical ROM / `84.0b` concrete QROM BHT (`83.0b` CMS19) collision resistance, multi-GB/s CPU ingestion, and field-independent content addresses), while `IxVM` and `CertiFRI` amortize BLAKE3's in-circuit cost via lookup-accelerated `UInt8`/`UInt32` tables (`Aiur.Library.Blake3`, certified by `Blake3KeyedSpec`) and multi-chip horizontal vectorization.

---

## Appendix B: IxCC — IR Ladder, Dual Lowering, Compiled Verifier, and Full Compiler Benchmarks

### B.1 Shared Produce-and-Recheck Front-Half IR Ladder (`IxON → Src → SrcG → Lam → Anf → Fir`)

`IxCC` uses a uniform **produce-and-recheck** architecture (`Recheck.produce` / `Recheck.run`, Style P/V): an untrusted producer searches for lowering plans, inlining/specialization schedules, ownership annotations, and SSA optimizations, emitting an explicit certificate checked by a small, pure-Lean, Mathlib-free rechecker whose acceptance implies semantic refinement under clocked traced semantics (`IxCC.Sem.Lang` $\to$ `TLang` / `TSim` / `TRefines`, `IxCC/IxCC/Anf/Proof/Convert/Correct.lean`).

1. **`IxON → Src` & Semantic Grounding (`IxCCGrounding` + `IxCCArgument`):** `IxCC.Argument.readAligned` ingests authenticated IxON v5 bytes (`readAligned_closed`), extracts `IxCC.Src` definitions, and links them to `IxCK`'s ZFC set-theoretic model (`Ix.Kernel.Model V env`) via `IxCC.Grounding` (`rootSound`, `rootSound_noCanon`, `rootSound_678`) and Bridge V3 (`KeptExactX` + `aligned_bridge_of_keptExact_readAligned`). `SrcShape` (`SrcShape.certOk`, `SrcShape.rootOk`) certifies escape-free value shapes and progress (`plain_exe_sound_of_neverWrong`).
2. **`Src → SrcG` (Tier-2 Non-Deterministic Advice):** Rewrites `@[circuit_guess]` / `checked def` declarations (`guess f c θ [θc]`, validated by `IxCC.Src.Table.Guess.checkGuess`) into checked non-deterministic hint sites for ZK lowering while preserving pure functional semantics for native compilation.
3. **`SrcG → Lam` (Level-Exact Erasure):** Erases `Prop` terms and universe polymorphism using IxON v5's verified `PropWhen` binder data (`IxCC.Src.Relevance.Proof.ModeEq`).
4. **`Lam → Anf` (Defunctionalization & 0-CFA):** Performs A-normalization, partial-application tracking (`Anf.Specialize.Def.pap`), bounded inlining/shrinking (`IxCC/IxCC/Anf/Pipeline.lean`), and 0-CFA defunctionalization, eliminating all indirect function calls before backend lowering.
5. **`Anf → Fir` (Typed First-Order IR):** Produces typed first-order functions with explicit constructor layouts and value shapes (`IxCC.Fir.Program`, certified by `IxCC.Recheck.runFir`), serving as the exact shared handoff point to both backends.

### B.2 Native x86-64 Target (`Fir → Own → Cfg → Lir/Opt → Xv → X86 ELF64`)

1. **`Fir → Own` (Ownership, Inline RC, `@borrowed`, FBIP, and `SmallInline`):** Computes borrow signatures, inserts Perceus-style reference-count increments/decrements and Functional-But-In-Place (FBIP) reset/reuse pairs, runs Kosaraju-guarded `SmallInline` with exact-clock dead-callee stubbing (`pruneUnreachable` + fail-closed `DefAsserts`), and hoists loop-invariant `@unique` proofs (`PreLoopAlias`).
2. **`Own → Cfg` (Control-Flow, Unboxed Scalar Arrays, and `IxMP`/`BigNat`):** Lowers algebraic types, closures, and monomorphic unboxed scalar arrays (`.w8`, `.w16`, `.w32`, `.w64`, `.boxed` lanes in `Cfg/Rc/{Raw,ArrayNative,ArrayInline,ArrayUniq}`) with 0-RC-check packed `arrSetUniq`/`ensureUnique`, unified 12/12 RC array replay (`RcReplay.runUnified` / `soundUnified`, `arr_object_call_sound`), and certified pure-Lean arbitrary-precision arithmetic (`IxMP`/`BigNat` via `BigNatReplay` and `verifyExeBytes_bignat_sound`, format `"ixcc/bignat-cert/1"`, retired `--uncertified`).
3. **`Cfg → Lir/Opt` (Validated SSA Optimizations):** Runs certificate-checked SSA GVN, LICM, `.w32`/`.w8` store-to-load forwarding, preheader `limit ≤ len` & diamond bounds-check elimination (BCE), `peelArrayLoops`, `ArrLitFuse`, `UnboxProd`, and `IfConv` `cmov` conversion (`Lir/Opt/{Gvn,Licm,Check,IfConv,Driver}` + `Recheck.OptReplay`).
4. **`Lir → Xv → X86 ELF64` (14-GPR IRC, Ring-0 SIP, and `.ix.cert` Mode `0x02`):** Allocates registers via 14-GPR iterated register coalescing (`Xv/Alloc/{GraphColor,Interference}`) with cold-block call clobber isolation, emits standalone zero-libc static Linux x86-64 ELF64 binaries (`plain_exe_sound`), supports Ring-0 software-isolated processes (`admittedRing0Sip_multi_sip_frame`), and optionally appends an authenticated `.ix.cert` mode `0x02` trailer verified by `ixcc verify-exe` (`verifySoundShippedMode02_sound`).

### B.3 Formal Aiur Target (`Fir → TypedLower → Optimizers → Aiur AIR`)

The Formal Aiur backend (`IxCCAiur/`, targeting Goldilocks $p = 2^{64} - 2^{32} + 1$, BN254 $F_r$, and BLS12-381 $F_r$) reverses proof direction to **backward soundness** (any accepting AIR trace implies a valid `IxCC.Src` / `IxCK` evaluation), supplemented by end-to-end Squares 1–7 forward completeness:

- **Zero-TCB `Ix.Circuit` Frontend & §7 Sidecars:** `open scoped Ix.Circuit` attaches operational scheduling directives (`@[circuit_inline/noinline]`, `@[circuit_group]`, `@[circuit_unroll]`, `@[circuit_lanes]`, `@[circuit_split_fastpath]`, `@[circuit_intrinsic]`, `@[circuit_budget]`, `@[circuit_guess]`) strictly to an out-of-band environment extension serialized in unhashed IxON §7 (`CircuitMeta`), guaranteeing bit-for-bit invariant content addresses.
- **Shape-Directed Lowering, Pointer Boxing, and Fuel Erasure:** `TypedLower` + `Peephole` + `TypedWorld` unbox `Nat`/`UInt8`/`UInt32`/`UInt64`, flat records, and enums, fuse BLAKE3 bit rotations, and lower recursive heap types via `&D<d>` pointer boxing with $O(1)$ `ptrEq` (whose exact completeness without `ptrEqFree` is closed in Square 6: `Aiur/Aiur/Optimized/ExactCompleteness.lean` and `IxCCAiur/IxCCAiur/Sq6Bridge.lean`). `FuelErase` removes redundant recursion fuel columns once bounded call-graph depth (`Depth` acyclicity) is certified.
- **Certified Optimizers & Multi-STARK Lowering:** `GuessLower`, `InlineFuse`, `PartialEval` (dereferencing immutable heap DAGs such as fixed VKs), `FieldLower`, `CompressionIntrinsics` (`Blake3KeyedSpec`, `WitnessIO` existential NP streams `StarkIO`/`KzgIO`/`IxVMIO`), `Aiur.Optimized.Split` (`SplitFastpath`), `Vectorize` ($K$-lane horizontal vectorization capped at $K \le 16$, `S7-01`/`S7-02`), `DegreeBudget` (degree-3 AIRs), `MultiStarkBridge` (`lowerFullSystem`, `lowerFullSystemWithPolicy`), and `CompiledCert` (`Cert`/`TypedCert`/`AliasedTypedCert`).

### B.4 Certified Compiled EP1 Balanced STARK Verifier (`Ix.Cert.MultiStark.OuterCompiled`)

Replacing legacy pairing demos as Ix 0.5's headline dogfooding verifier, `Ix/Cert/MultiStark/OuterCompiled.lean` implements a monomorphized, first-order, structurally recursive twin of the transparent Endpoint 1 compact outer verifier (`OuterCompact.outerAccepts false "balanced"`, `(lb=4, q=58, qpow=28, 8-ary, lfp=8)`) designed for certified `IxCC --rc on --opt --embed-cert` x86-64 compilation with **zero new trust** (Path 1A):

1. **`F32` (`2 × UInt32`) Goldilocks Representation:** Every Goldilocks field element in heap structures, arrays, or AST graphs is stored as `(lo hi : UInt32)` (both $< 2^{32} < 2^{63}$), guaranteeing `LowerRaw.toTagged` never triggers `checked64` `natOverflow`. Field operations unpack into raw `UInt64` registers (`add`, `sub`, `neg`, `mul`, `inv` via 128-step Lamé-bounded `invLoop`) and repack to `F32`; `E32` implements Karatsuba/adjugate arithmetic in $\mathbb{F}_{p^3} = \mathbb{F}_p[X]/(X^3 - X - 1)$.
2. **Defunctionalized Pure-`UInt32` BLAKE3 & Bounded Structural Recursion:** `B3Src` (`bytes | f32Row | e32Row`) removes closure arguments from Merkle/transcript hashing; all `WellFounded.fix`, `Id.run do`, `Range.forIn'`, and `String` paths are replaced by bounded-fuel structural loops and 2D-capped structures (`MatF32`, `MatE32`).
3. **Single-`ByteArray` Framed ABI & End-to-End Soundness:** Takes `[u32 vkLen][vk][u32 claimsLen][claims][u32 compactLen][compact]`. `verifyEp1BalancedCompiled_eq` proves exact semantic equality against `verifyEp1BalancedSpec` for all inputs under standard axioms only, and `Ix/Cert/MultiStark/OuterCompiledSound.lean` composes this into Route D 124-bit byte-ROM soundness (`verifyEp1BalancedCompiled_sound_bits_124_ep1`).

| Metric (`OuterCompiled` Zero-libc x86-64 ELF64) | Value (`v0.5.0` Pin) | Reference Baseline (Lean / Rust) |
|---|---|---|
| Core ELF `.text` size / `.ix.cert` mode `0x02` trailer | `[TBD: v0.5 pin]` | N/A (hosted runtimes) |
| `ixcc compile --rc on --opt --embed-cert` / `ixcc verify-exe` | `[TBD: v0.5 pin]` | — |
| Live verification latency on `< 500 kB` `IXSTARK6` v3 proof | `[TBD: v0.5 pin]` | `[TBD: v0.5 pin]` (`< 150 ms` Lean / `< 10 ms` Rust) |
| Tamper negative controls (VK, claims, proof, trailing bytes) | `[TBD: v0.5 pin]` | 100% rejected |

### B.5 Full 34-Fixture × 10-Compiler K1–K5 / `IxMP` Benchmark Suite

#### Protocol & Attribution Rules (`IxCC/docs/benchmark-plan.md`)

- **Timing Boundaries:** `Entry` measures the pure in-process function call with guards and result handoff (zero OS startup bias; K1 scalar fixtures); `Process` / `Lifecycle` measures full process or fresh-input construction, operation, order-sensitive consumption, and normal memory teardown (K2–K5); `Startup` includes process/runtime initialization. Ratios **never** mix profiles.
- **Correctness Before Performance:** Every compiled `IxCC` binary must pass `ixcc verify-exe` (standalone ELF) or `ixcc check-cert` (`.o`-harnessed) **and** match an independent output oracle before timing. Build-graph audit (directional Wave 5 / K4 checkpoint): `1,278` production modules, `8,357` proof + `609` grounding + `289` target axiom assertions, 0 `sorry`, 0 custom axioms, 0 trusted native Blake3 externs (`check-build-graph` & `check-trusted-externs` PASS).
- **Compiler Versions & Portable x86-64 Baseline (zero AVX2/AVX-512/AES-NI):** `IxCC` (`--rc on --opt --embed-cert`; K5 bignums `--rc off --bignat --opt`), `Lean 4` (`4.34.1`, `leanc -O3 -DNDEBUG`), `CompCert` (`3.16`, `ccomp -O -fstruct-passing`, intrusive-RC C99 twins on K2–K3), `CakeML` (`v3479`, `--gc=simple`), `OCaml` (`5.4.0+flambda`, `ocamlopt -O3`, Zarith 1.14), `Koka` (`3.2.2`, `koka -O2`, Perceus RC + FBIP), `OxCaml` (`5.4.0+ox`, mode-annotated K2–K3 where applicable), `Rust` (`1.98.1`, `-C opt-level=3`, safe `Rc::get_mut`/`make_mut` on K2–K3, portable `Vec` on K4, `-lgmp` on K5), `Clang` (`21.1.2 -O3`), `GCC` (`14.3.0 -O3`).
- **Stratification:** On K5 bignums, **IxCC** and **CakeML** execute **100% verified pure-functional bignum arithmetic** (`IxMP`/`BigNat`, zero C/assembly), whereas Lean 4, CompCert, OCaml, Rust, Clang, and GCC link hand-tuned x86-64 **`libgmp`** assembly; we therefore stratify **Pure vs. Pure (CakeML)** separately from **Pure vs. GMP Assembly**.
- **Provenance Separation:** The `v0.5.0` clean-room column (`[TBD: v0.5 pin]`) will be populated on the dedicated `r8i.16xlarge` benchmark host at release freeze via `data/v05_manifest.json`. Directional paired medians below come from Sam's Wave 5 (`29dc8d8cf`, 351/351 built, 702/702 oracle+cert PASS, 0 failures) and K4 Pillars 1–3 checkpoint on AMD Ryzen 9 7900 pinned to CPU 2 (`docs/ixcc-bench-results.md`).

#### Executive Summary: Paired Geometric Means (`peer / IxCC`; `> 1.00×` = IxCC Faster)

| Workload Rung (Profile) | Fixtures | `v0.5` Pin | Ref vs. Lean 4 | Ref vs. CompCert | Ref vs. CakeML | Ref vs. OCaml | Ref vs. Koka | Ref vs. Rust `-O3` | Ref vs. Clang `-O3` | Ref vs. GCC `-O3` |
|---|---:|---|---:|---:|---:|---:|---:|---:|---:|---:|
| **K1: Scalars & Loops** (`entry`) | 9 | `[TBD: v0.5 pin]` | **2.49×** | **1.36×** | **2.96×** | **1.41×** | — | 0.83× | 0.84× | 0.75× |
| **K2: Lists & FBIP Reuse** (`process`) | 5 | `[TBD: v0.5 pin]` | **2.24×** | **1.25×** | **2.95×** | **4.02×** | **1.19×** | **1.21×** | **1.14×** | **1.04×** |
| **K3: Trees & Rewriting** (`process`) | 8 | `[TBD: v0.5 pin]` | **1.26×** | **1.52×** | **1.64×** | **1.06×** | **1.01×** | **1.50×** | **1.05×** | 0.88× |
| **K4: Arrays, Crypto, Verifier** (`process`, W5 / +Pillars 1–3) | 6 | `[TBD: v0.5 pin]` | 0.63× *(→ ~1.07×)* | 0.27× *(→ ~0.46×)* | **1.88×** *(→ ~3.21×)* | 0.38× *(→ ~0.65×)* | — | 0.13× | 0.13× | 0.14× |
| **All Certified RC Combined** (`process`, W5) | **28** | `[TBD: v0.5 pin]` | **1.62×** | **1.03×** | **2.30×** | **1.29×** *(→ ~1.44×)* | **1.15×** | 0.79× | 0.69× | 0.62× |
| **K5: Bignums — Pure vs. Pure** (`process`) | 6 | `[TBD: v0.5 pin]` | *(GMP)* | *(GMP)* | **57.2×** | *(GMP)* | — | *(GMP)* | *(GMP)* | *(GMP)* |
| **K5: Bignums — Pure vs. GMP** (`process`) | 6 | `[TBD: v0.5 pin]` | 0.22× | 0.16× | *(pure above)* | 0.19× | — | 0.15× | 0.15× | 0.15× |

#### Full Per-Fixture Suite: K1 Scalars (9 Fixtures, `entry` Profile)

| Fixture (`input`) | `v0.5` Pin (`ms / .text / cert`) | Ref IxCC (RSS) | Lean 4 | CompCert | CakeML | OCaml | Rust `-O3` | Clang `-O3` | GCC `-O3` |
|---|---|---:|---:|---:|---:|---:|---:|---:|---:|
| `fib` (`40`) | `[TBD: v0.5 pin]` | 236.3 ms (384 KiB) | 404.1 ms | 423.5 ms | 553.3 ms | 373.0 ms | 183.4 ms | 173.6 ms | 84.22 ms |
| `sum-loop` (`100000000`) | `[TBD: v0.5 pin]` | 20.81 ms (384 KiB) | 93.35 ms | 21.36 ms | 132.7 ms | 41.90 ms | 1.0 ns$^*$ | 1.3 ns$^*$ | 20.80 ms |
| `ackermann` (`3 10`) | `[TBD: v0.5 pin]` | 28.95 ms (400 KiB) | 36.01 ms | 41.64 ms | 52.98 ms | 32.21 ms | 24.43 ms | 28.46 ms | 13.38 ms |
| `tak` (`24 24 16 8`) | `[TBD: v0.5 pin]` | 3.12 ms (396 KiB) | 4.52 ms | 4.37 ms | 5.74 ms | 3.16 ms | 2.81 ms | 2.76 ms | 1.70 ms |
| `gcd` (`4.66e18, 2.88e18`) | `[TBD: v0.5 pin]` | 230.0 ns (400 KiB) | 226.0 ns | 158.0 ns | 267.4 ns | 212.0 ns | 163.3 ns | 166.6 ns | 160.4 ns |
| `collatz` (`1000000`) | `[TBD: v0.5 pin]` | 100.3 ms (400 KiB) | 260.1 ms | 144.1 ms | 564.7 ms | 228.2 ms | 82.04 ms | 83.24 ms | 112.1 ms |
| `prime-count` (`2000000`) | `[TBD: v0.5 pin]` | 234.5 ms (424 KiB) | 375.4 ms | 258.2 ms | 622.0 ms | 254.0 ms | 224.0 ms | 219.6 ms | 259.4 ms |
| `even-odd` (`200000`) | `[TBD: v0.5 pin]` | **40.38 µs** (420 KiB) | 951.6 µs | 60.76 µs | 147.9 µs | 80.56 µs | 41.42 µs | 40.97 µs | 80.29 µs |
| `sfib` (`100000000`) | `[TBD: v0.5 pin]` | 43.63 ms (384 KiB) | 130.3 ms | 119.9 ms | 265.3 ms | 59.98 ms | 30.23 ms | 29.32 ms | 30.66 ms |

*$^*$LLVM (`rustc`/Clang) collapses `sum-loop` into closed-form $n(n+1)/2$ (excluded from C/Rust geomeans). Whole-process Koka reference: `fib` 450.3 ms vs. IxCC 248.1 ms (`1.81×` faster); `sfib` 42.46 ms vs. IxCC 44.74 ms.*

#### Full Per-Fixture Suite: K2 Lists & FBIP Reuse (5 Fixtures, `process` Profile)

| Fixture (`input`) | `v0.5` Pin (`ms / .text / cert`) | Ref IxCC (RSS) | Lean 4 | CompCert | CakeML | OCaml | Koka | Rust `-O3` | Clang `-O3` | GCC `-O3` |
|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| `nqueens` (`13`) | `[TBD: v0.5 pin]` | **505.8 ms** (93 MiB) | 956.0 ms | 762.5 ms | 1,316 ms | 746.4 ms | 507.9 ms | 694.7 ms | 702.1 ms | 718.7 ms |
| `queue` (`5000000`) | `[TBD: v0.5 pin]` | **113.1 ms** (114 MiB) | 202.1 ms | 196.6 ms | 486.1 ms | 435.5 ms | 271.3 ms | 276.7 ms | 167.2 ms | 167.4 ms |
| `reverse` (`50000`) | `[TBD: v0.5 pin]` | 2,143 ms (3.6 MiB) | 2,358 ms | 1,931 ms | 2,675 ms | 26,722 ms | 1,152 ms | 1,335 ms | 1,684 ms | 1,576 ms |
| `foldl` (`40000`) | `[TBD: v0.5 pin]` | 1,471 ms (1.9 MiB) | 6,451 ms | 1,914 ms | 4,409 ms | 1,380 ms | 2,837 ms | 1,592 ms | 1,576 ms | 1,454 ms |
| `list-qsort` (`10000`) | `[TBD: v0.5 pin]` | 170.4 ms (2.6 MiB) | 900.3 ms | 160.0 ms | 930.8 ms | 2,660 ms | *(build fail)* | 183.3 ms | 159.7 ms | 142.4 ms |

#### Full Per-Fixture Suite: K3 Trees, Maps & Symbolic Rewriting (8 Fixtures, `process` Profile)

| Fixture (`input`) | `v0.5` Pin (`ms / .text / cert`) | Ref IxCC (RSS) | Lean 4 | CompCert | CakeML | OCaml | Koka | Rust `-O3` | Clang `-O3` | GCC `-O3` |
|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| `rbmap` (`2000000`) | `[TBD: v0.5 pin]` | 516.2 ms (91.5 MiB) | 515.3 ms | 585.3 ms | 922.6 ms | 329.0 ms | *(build fail)* | 680.3 ms | 326.4 ms | 278.2 ms |
| `rbmap_fbip` (`2000000`) | `[TBD: v0.5 pin]` | 301.4 ms (91.5 MiB) | 494.9 ms | 609.9 ms | 1,024 ms | 288.0 ms | — | 767.8 ms | 354.4 ms | 296.0 ms |
| `rbmap_checkpoint` (`2000000 1`) | `[TBD: v0.5 pin]` | 4,744 ms (3.42 GiB) | 5,104 ms | *(C++ only)* | 2,377 ms | 3,531 ms | *(build fail)* | 3,543 ms | 4,216 ms | 4,093 ms |
| `const_fold` (`23`) | `[TBD: v0.5 pin]` | **1,129 ms** (578 MiB) | 2,435 ms | 2,638 ms | 2,271 ms | 6,809 ms | 1,405 ms | 3,286 ms | 2,667 ms | 2,374 ms |
| `binarytrees` (`21`) | `[TBD: v0.5 pin]` | 3,957 ms (194 MiB) | 4,237 ms | *(C++ only)* | 7,029 ms | 4,223 ms | 4,687 ms | 9,898 ms | 2,601 ms | 1,354 ms |
| `deriv` (`9`) | `[TBD: v0.5 pin]` | 27.14 ms (13.0 MiB) | 22.01 ms | 59.31 ms | 36.46 ms | 26.86 ms | 15.96 ms | 55.22 ms | 45.75 ms | 43.33 ms |
| `knuth-bendix` (`1500`) | `[TBD: v0.5 pin]` | 474.5 ms (392 KiB) | 582.7 ms | 343.2 ms | 745.1 ms | 279.9 ms | — | 346.6 ms | 335.4 ms | 277.8 ms |
| `boyer` (`300`) | `[TBD: v0.5 pin]` | 452.1 ms (1.3 MiB) | 509.4 ms | 557.0 ms | 900.2 ms | 375.6 ms | — | 442.0 ms | 551.1 ms | 488.0 ms |

*(Note: OxCaml mode-annotated K2–K3 columns are included as dedicated clean-room slots in `data/v05_manifest.json`.)*

#### Full Per-Fixture Suite: K4 Unboxed Arrays, Crypto & Protocol Verifier (6 Fixtures, `process` Profile)

| Fixture (`input`) | `v0.5` Pin (`ms / .text / cert`) | Ref W5 IxCC (RSS) | Ref K4 Pillars 1–3 | Lean 4 | CompCert | CakeML | OCaml | Rust `-O3` | Clang `-O3` | GCC `-O3` |
|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| `fannkuch` (`10`) | `[TBD: v0.5 pin]` | 950.5 ms (424 KiB) | **442–461 ms** | 1,159 ms | 146.7 ms | 497.7 ms | 159.3 ms | 164.3 ms | 156.0 ms | 160.7 ms |
| `nsieve` (`10`) | `[TBD: v0.5 pin]` | 119.0 ms (25.7 MiB) | **90–93 ms** | 142.3 ms | 40.88 ms | 137.1 ms | 62.84 ms | 35.39 ms | 38.00 ms | 35.62 ms |
| `array-qsort` (`1000000`) | `[TBD: v0.5 pin]` | 139.2 ms (7.7 MiB) | **93 ms** | 116.1 ms | 57.81 ms | 139.4 ms | 89.99 ms | 55.82 ms | 55.31 ms | 55.93 ms |
| `aes` (`200000`) | `[TBD: v0.5 pin]` | 1,684 ms (400 KiB) | **575 ms** | 390.6 ms | 569.0 ms | 3,660 ms | 1,066 ms | 65.53 ms | 61.29 ms | 78.44 ms |
| `blake3` (`4194304`) | `[TBD: v0.5 pin]` | 107.0 ms (13.7 MiB) | **51–59 ms** | 49.40 ms | 21.61 ms | 756.8 ms | 31.85 ms | 11.41 ms | 9.85 ms | 11.29 ms |
| `stark-key-validate` (`4000`) | `[TBD: v0.5 pin]` | 558.3 ms (384 KiB) | **295 ms** | 332.8 ms | 175.1 ms | 2,649 ms | 184.6 ms | 38.14 ms | 45.30 ms | 55.36 ms |

#### K4 Pillars 1–3 Ablation Table (Wave 5 $\to$ Lean Wave 6 $\to$ K4 Pillars 1–3, Portable Scalar x86-64)

| Fixture | W5 Med | Lean W6 Med (`−12,115` LOC) | K4 Pillars 1–3 Med | Speedup (W5 / K4) | `.text` W5 $\to$ K4 | Cert + Oracle | Key Pass Drivers |
|---|---:|---:|---:|---:|---:|---|---|
| `aes` (`200000`) | 1,577 ms | 1,575 ms (`1.002×`) | **575 ms** | **2.74×** | `112.7 → 65.9 KiB` (`−42%`) | `verify-exe` PASS | `IfConv` (`63 cmov`), `.w8`/`.w32` lanes, `SmallInline` |
| `stark-key-validate` (`4000`) | 534.3 ms | 481.3 ms (`1.110×`) | **295 ms** | **1.81×** | `249.5 → 176.7 KiB` (`−29%`) | `verify-exe` PASS | `SmallInline`, `.w32` lanes, `4 rorl` |
| `blake3` (`4194304`) | 98.71 ms | 91.48 ms (`1.079×`) | **51–59 ms** | **1.67–1.93×** | `51.0 → 22.8 KiB` (`−55%`) | `check-cert` PASS | `ArrLitFuse` (`arrOfList: 11→0`), `36 rorl`, BCE |
| `fannkuch` (`10`) | 774.3 ms | 703.8 ms (`1.100×`) | **442–461 ms** | **1.68–1.75×** | `21.6 → 13.7 KiB` (`−37%`) | `verify-exe` PASS | `UnboxProd`, hoisted `ensureUnique`, `.w32` lanes |
| `array-qsort` (`1000000`) | 131.0 ms | 125.0 ms (`1.048×`) | **93 ms** | **1.41×** | `20.1 → 8.8 KiB` (`−56%`) | `verify-exe` PASS | `arrSetUniq` 0-RC-check, preheader BCE |
| `nsieve` (`10`) | 119.0 ms | 118.5 ms (`0.982×`) | **90–93 ms** | **1.28–1.32×** | `8.7 → 4.9 KiB` (`−44%`) | `verify-exe` PASS | `.w8` raw byte-array lanes, diamond BCE |
| **Geomean (6/6)** | — | **`1.052×`** | — | **`1.71×`** | **`−43%`** | **6/6 PASS** | Beats CakeML on 33/34, Lean 4 on 23/28 non-GMP |

*(Structural boundaries: `aes` in Clang/GCC/Rust emits 213–323 baseline SSE2 `%xmm` ops in `InvMixColumns`, whereas IxCC emits portable scalar x86-64 with certified bounds, RC uniqueness, and tagged overflow guards.)*

#### Full Per-Fixture Suite: K5 Arbitrary-Precision Bignums (`IxMP`/`BigNat`, 6 Fixtures, `process` Profile)

| Fixture (`input`) | `v0.5` Pin (`ms / .text / cert`) | Ref IxCC Pure (RSS) | CakeML (Pure) | Lean 4 (GMP) | CompCert (GMP) | OCaml (GMP) | Rust (GMP) | Clang (GMP) | GCC (GMP) |
|---|---|---:|---:|---:|---:|---:|---:|---:|---:|
| `big-fib` (`5000000`) | `[TBD: v0.5 pin]` | 325.7 ms (8.4 MiB) | 70,204 ms (**216×**) | 27.79 ms | 21.25 ms | 21.49 ms | 20.19 ms | 19.62 ms | 19.50 ms |
| `factorial` (`300000`) | `[TBD: v0.5 pin]` | 465.2 ms (19.7 MiB) | 166,463 ms (**358×**) | 68.14 ms | 52.36 ms | 49.35 ms | 47.79 ms | 46.96 ms | 49.65 ms |
| `pi-digits` (`5000`) | `[TBD: v0.5 pin]` | **232.6 ms** (1.3 MiB) | 2,973 ms (**12.8×**) | 292.1 ms (**1.26×**) | 105.1 ms | 253.5 ms (**1.09×**) | 97.45 ms | 93.65 ms | 100.5 ms |
| `big-mul` (`2048 300`) | `[TBD: v0.5 pin]` | 486.1 ms (2.3 MiB) | 30,630 ms (**63.0×**) | 68.31 ms | 60.28 ms | 64.89 ms | 62.27 ms | 62.21 ms | 60.24 ms |
| `big-div` (`1024 200`) | `[TBD: v0.5 pin]` | 580.7 ms (1.7 MiB) | 3,715 ms (**6.40×**) | 73.00 ms | 73.69 ms | 93.40 ms | 69.99 ms | 69.05 ms | 73.14 ms |
| `big-gcd` (`512 100`) | `[TBD: v0.5 pin]` | 106.3 ms (8.3 MiB) | 10,504 ms (**98.8×**) | 37.32 ms | 38.58 ms | 36.83 ms | 34.79 ms | 34.88 ms | 33.53 ms |

*Wave 4 $\to$ Wave 5 `IxMP` improvements cut peak RSS up to `1,440×` (`pi-digits`: `1.83 GiB → 1.3 MiB`), doubled pure-vs-pure speedup over CakeML (`27.6× → 57.2×`), halved the gap to hand-tuned BMI2/ADX `libgmp` assembly (`4.65×–6.65×`), and beat both Lean 4 + GMP (`1.26×`) and OCaml + GMP (`1.09×`) on `pi-digits 5000`.*

### B.6 Compiled `IxVM-C` vs. Hand-Written `IxVM-HW` FFT & Proof-LOC Ablations

| Dimension / Workload Stage | `IxVM-HW` (Retired Hand-Written Baseline) | `IxVM-C` (Single-Source `IxCK → IxCC → Aiur`) | Relative Delta |
|---|---:|---:|---|
| Circuit source / per-circuit refinement proofs | `29.8k` LOC Aiur + **`486,727` LOC** across `810` modules | **`759` LOC** composition (over `294.2k` LOC shared `Aiur`/`IxCC` base) | **`> 640×` per-circuit proof reduction** |
| `Claim Reveal` / `Claim Contains` Exact FFT ratio | `1.00×` | `1.08×` / `1.09×` *(pre-pointer-box cost model)* | Near-parity before `&D<d>` |
| `Init+Std` unoptimized lowering $\to$ + hot grouping | `1.00×` | `31.47×` $\to$ `14.67×` *(Exact FFT cost model)* | `-53%` from grouping alone |
| `Init+Std` + unbox, `&D<d>` ptr-box, `FuelErase`, `SplitFastpath` | `[TBD: v0.5 ref]` *(hist. 1×Blackwell: `7m 50.7s`)* | `[TBD: v0.5 pin]` *(live GPU wall + top-15 circuit FFT)* | `[TBD: v0.5 pin]` |
| `Mathlib` whole-library GPU prove (1× / 4× Blackwell) | `[TBD: v0.5 ref]` *(hist. 1×Blackwell: `55m 49.8s`, 992 shards)* | `[TBD: v0.5 pin]` *(live `[CERTIFIED]` `22.5 MB` `.ixa`)* | `[TBD: v0.5 pin]` |
| Compiled crypto circuits (`Blake3Block`, `MultiStarkV6Pure`, `VectorRom C6`) | 819 cols / 1.82 MB (`Blake3`); $K=1$ ROM | **547 cols / 1.48 MB** (`Blake3`); **1.86× faster**, `-48.4%` cells (`C6 K=4`) | Compiled beats hand-tuned baseline |

---

## Appendix C: IxVM Proofs — Mechanized Theorem Inventories, TruthLib Prototype Completeness, Hardware Normalization, and Reproducible 0.5 Build

### C.1 Complete `git grep`-Verified Mechanized Theorem Inventories

Every theorem, definition, and audit predicate inventoried below has been verified directly against the Release 0.5 `ix` and `CertiFRI` Lean 4 source trees, depends strictly on the three standard Lean axioms `[propext, Classical.choice, Quot.sound]` with zero `sorry`, zero custom axioms, zero `native_decide`, and zero `bv_decide`, and is enforced in CI by `#guard_msgs #print axioms` fences, `ClosureManifest`s, and `Scripts/KernelReplay.lean`.

#### Table C.1: `IxCK`, `IxSharingVerify`, and `Ix.Cert` (Kernel Soundness, Sharing Optimality, Lean-to-IxON Compilation)

| Theorem / Predicate | Repository Module | Statement Summary |
|---|---|---|
| `Ix.Kernel.model_exists`, `Ix.Kernel.model_exists_cfg`, `Ix.Kernel.model_exists_of_no_user_axioms` | `IxCK/Kernel/MainTheorem.lean` | Any certified kernel environment admits a set-theoretic model in every `Ix.Kernel.SetTheory V` (ZFC + $\omega$ Grothendieck universes). |
| `checkBytes_has_model`, `checkBytes_no_proof_of_False`, `checkBytesTiered_has_model`, `checkBytesTiered_typed`, `checkBytesProjection_has_model` | `IxCK/Kernel/Admission/{Theorems,TierTheorems}.lean`, `Ix/Ixon/Authenticated/Theorems.lean` | Acceptance of raw `.ixe` bytes by `checkBytes` under `Address.blake3Pure` yields `Nonempty (Ix.Kernel.Model V env)` and rules out any proof of the bound `False` role (including tiered safety and projection-model soundness). |
| `checkBytes_authentic`, `checkBytes_reading`, `checkBytes_binding` | `IxCK/Kernel/Admission/Theorems.lean`, `Ix/Ixon/Authenticated/Theorems.lean` | Byte acceptance implies `Admission.Authentic` (Section-2 Merkle root and BLAKE3 key integrity), `Admission.RecordsRead`, and `Admission.BindingAdmitted` over the 108-role `E8 03` specification. |
| `optimizeUniform_minimum`, `allocate_optimal` | `IxSharingVerify/{UniformOptimality,TieredGuard}.lean` | Phase-1 fixed-family optimality and tiered index allocation optimality for `canonicalSharingTiered` (276 audited roots). |
| `Ix.Cert.compileCorrect`, `CompileCorrect.nominalPullback`, `IxonCommutesCovering.nominalPullback` | `Ix/Cert/CompileCorrectProof.lean`, `Ix/Cert/CompileCorrect.lean` | Forward Lean-to-IxON compilation soundness (`IxonAcceptsRef`, injective `RenamesSource`, commuting strong value models) and model pullback. |

#### Table C.2: `IxCC`, `IxCCGrounding`, `IxCCArgument`, and `VerifySoundShipped` (Native Compiler & Grounding)

| Theorem / Predicate | Repository Module | Statement Summary |
|---|---|---|
| `IxCC.Grounding.rootSound`, `rootSound_noCanon`, `rootSound_678`, `lawsNoCanon_of_model` | `IxCC/IxCCGrounding/Fence.lean` | Grounds `IxCC.Src` evaluation directly inside `Ix.Kernel.Model V env` without requiring canonicity axioms. |
| `IxCC.Argument.readAligned`, `readAligned_closed`, `KeptExactX`, `aligned_bridge_of_keptExact_readAligned` | `IxCCArgument/IxCCArgument/{AlignedRead,AlignedFence}.lean` | Unconditional `ReadClosed` closure for aligned IxON readings and Bridge V3 exactness export connecting `IxCK`/`IxVM` to `IxCC.Src`. |
| `arr_object_call_sound`, `RcReplay.runUnified`, `soundUnified`, `soundUnified_bytes_at` | `IxCC/IxCC/Cfg/Rc/Proof/Array/Sound.lean`, `IxCC/IxCC/Recheck/Rc/{Replay,Proof/UnifiedSound,Proof/ByteSound}.lean` | Certified unified 12/12 RC array lowering and byte-level object replay. |
| `OptReplayCert.readBack`, `BigNatReplayCert.readBack`, `verifyExeBytes_bignat_sound` | `IxCC/IxCC/Recheck/{OptReplayCore,BigNatReplayCore}.lean`, `IxCC/IxCC/Exe/Cert/Proof.lean` | Validated SSA `--opt` replay and lib-pinned `"ixcc/bignat-cert/1"` replay proving zero `natOverflow`. |
| `plain_exe_sound`, `plain_exe_soundT`, `plain_exe_sound_of_neverWrong`, `admittedRing0Sip_multi_sip_frame` | `IxCC/IxCC/Exe/Plain/{Exe,Trap}.lean`, `IxCC/IxCC/Shape/Progress.lean`, `IxCC/IxCC/Ring0/Proof.lean` | End-to-end zero-libc standalone x86-64 ELF64 semantic refinement and multi-SIP Ring-0 memory isolation. |
| `verifySoundShipped_sound`, `verifySoundShippedMode02_sound`, `verifySoundShippedMode02Ext_sound` | `IxCC/IxCCCorrect/VerifySoundShipped.lean` | Acceptance of a self-contained `.ix.cert` mode `0x02` trailered ELF64 implies compilation soundness, digest integrity, and machine-code refinement. |

#### Table C.3: `Aiur`, `IxCCAiur`, and Squares 1–8 (`CompiledDriverBridge` & `CompiledIxVM128`)

| Theorem / Predicate | Repository Module | Statement Summary |
|---|---|---|
| `Aiur.Generic.Specialized.evalCall_iff`, `Specialized.native_evalCall_iff`, `compiler_heap_sound` | `Aiur/Aiur/Generic/{Correctness,NativeSoundness}.lean`, `Aiur/Aiur/MemoryCorrectness.lean` | End-to-end surface-to-compiled soundness and completeness for Formal Aiur. |
| `Generic.Compiled.checkMemo_acyclic_sound`, `Optimized.ModulesArtifact.checkMemo_acyclic_sound`, `Optimized.Physical.Prepared.grouped_native_heap_sound` | `Aiur/Aiur/Generic/NativeCircuit.lean`, `Aiur/Aiur/Optimized/{NativeCorrectness,Grouping/Plan}.lean` | `Depth` call-graph acyclicity, prefix-sum selector exclusion, and grouped degree-3 AIR soundness. |
| `lowerFullSystem`, `lowerFullSystemWithPolicy`, `lowerFullSystem_satisfied_implies_checkMemo`, `lowerFullSystem_forward_of_checkMemo` | `Aiur/Aiur/{MultiStarkSpec,MultiStarkBridge,MultiStarkBridgeForward}.lean` | Bidirectional Multi-STARK AIR lowering bridge (degree-3 constraints, Stage-2 LogUp, `MEMSEG` ROM, `friAware`/`isZk` policy). |
| `typed_circuit_sound_goldilocks`, `AliasedTypedCert.evalFn_alias_of_checkMemo`, `ValidDomainFlags`, `validDomainFlags_keyed` | `IxCCAiur/IxCCAiur/{TypedBackward,CompressionIntrinsics,Blake3KeyedSpec}.lean` | Multi-field `IxCC → Aiur` backward soundness, `--entry-name` / `--assert-ok` ABI certification, and 11-domain BLAKE3 specs. |
| `Sq4Bridge.typed_circuit_sound_big_firChain_inlineFuse_of_check_goldilocks`, `Sq5BoundHookBelow.ixvmC_sound_of_certifiedBindings23`, `Sq5Forward.ix_to_aiur_forward_sq1_to_sq5` | `IxCCAiur/IxCCAiur/Audit.lean` (`Sq4Bridge`, `Sq5BoundHookBelow`, `Sq5Forward`) | Squares 4–5: certified `BigNat` + `InlineFuse` + 23 certified bindings + end-to-end forward completeness from `IxCC` to Aiur. |
| `sq6_ptrEq_physical_complete_nonvacuous`, `Sq6Bridge.ix_to_aiur_forward_sq1_to_sq6_ptrEq`, `sq7_ptrEq_depth_grouped_multistark_nonvacuous`, `Sq7Bridge.ix_to_aiur_forward_sq1_to_sq7_multistark_VSet`, `Sq7Bridge.ixvmC_sound_of_stage2_segmented_goldilocks` | `Aiur/Aiur/Optimized/ExactCompleteness.lean`, `Aiur/Aiur/MultiStarkBridgeForward.lean`, `IxCCAiur/IxCCAiur/Audit.lean` (`Sq6Bridge`, `Sq7Bridge`) | Squares 6–7: exact `ptrEq` forward completeness without `ptrEqFree`, non-vacuous Goldilocks round-trip witnesses, and segmented Stage-2 Multi-STARK soundness + `S7-01`/`S7-02` $K$-lane ($K \le 16$) row weighting. |
| `CertifiedBuild.RowCapPin.admitsLogicalRows_discharges_groupedClockBound`, `CompiledCert.AliasedTypedCert.artifactBytes_eq_package` | `IxCCAiur/IxCCAiur/Audit.lean` (`CertifiedBuild`, `CompiledCert`) | Square 8: `rowCap` pinning (`S8-04`), schedule-binding allowlist, and `.ixa` package byte binding (`PinPolicy::CertifiedIxvm` in `crates/ixvm/src/pin.rs`). |
| `linkTypedWithEnv_prepared_entries_eq`, `compiled_ixvm_driver_single_run_soundness_strict`, `compiled_ixvm_driver_two_run_soundness_strict`, `compiled_ixvm_driver_single_run_no_False_prob_strict`, `compiled_ixvm_driver_two_run_no_False_prob_strict`, `shipped_ixvm_driver_rowCap_2p30_hfuel_2p55_ok` | `IxCCAiur/IxCCAiur/IxVM/CompiledDriverBridge.lean` | Closes the driver-to-CertiFRI seam on the 8-scalar-field `--params-entry` ABI with zero open `hGate`/`hLow`/`hDesc`/`hDepth`/`hbud` hypotheses (given translator execution `hRunTrans`). |
| `compiled_ixvm_certified_single_run_bits_124`, `compiled_ixvm_certified_two_run_bits_123`, `compiled_ixvm_driver_certified_check_no_False_VSet_bits_124`, `compiled_ixvm_driver_certified_two_run_no_False_VSet_bits_123`, `verify_check_no_False_runHashed_anyAdvice` | `IxCCAiur/Compression/Refine/H3/CompiledIxVM128.lean`, `IxCCAiur/IxCCAiur/Audit.lean` | Concrete **124-bit** single-run and **123-bit** two-run classical byte-ROM `VSet.{u}` `no-False` security corollaries for compiled `IxVM-C` (`≤ 1/2^64` at $T \le 2^{60}$). |

#### Table C.4: `CertiFRI` & `Ix.Cert.Release05.SecurityAudit` (Classical ROM, Standard-QRO, HVZK, Negative Controls, Protocol `v7`)

| Theorem / Predicate | Repository Module | Statement Summary |
|---|---|---|
| `curveListCA_fp3`, `batchedLineListCA_of_curveListCA`, `rbrSound_pcsTensor_johnson` | `Proofs/CertiFriProofs/{Exec/SoundnessSponge,Theory/ProximityGap/TensorMCA,P3/GoldilocksExt3Soundness}.lean` | Unconditional Johnson list decoding over $\mathbb{F}_{p^3} = \mathbb{F}_p[X]/(X^3 - X - 1)$, Tier-2 batched line list CA, and tensor PCS RBR soundness. |
| `rbrSound_sdoomedPinned_v6_553_133`, `rbrSound_sdoomedPinnedMulti_ep1_289_133`, `verifyBytesPinned_soundness_v6_553_keyed_133`, `verifyBytesPinned_soundness_ep1Balanced_keyed_133_bounded`, `innerV6_keyOk_classical_rom_569` | `Proofs/CertiFriProofs/{Audit05Qrom64,P3/VerifyBytesPinnedMultiKeyed}.lean`, `Ix/Cert/Release05/SecurityAudit.lean` | Tightened 133-bit Johnson RBR ($\theta=553/1024$ inner `v6`, $\theta=289/1024$ EP1 balanced) and keyed byte-level classical ROM verifier soundness (`127.71b` BLAKE3 ideal-sponge ceiling). |
| `stdQro_eq_compressedOracle_advProb_co`, `stdQro_verifier_eq_compressedOracle`, `forgePinned_implies_flip_or_collision`, `compressed_oracle_sponge_bad_bound` | `Proofs/CertiFriProofs/{Qrom/StdEquiv,Audit05Qrom64}.lean` | Zhandry Lemma 5 standard-QRO $\leftrightarrow$ compressed-oracle equivalence and concrete finite ideal-sponge QROM lifting. |
| `stdQro64_verifyBatchTensorPinned_v6_concrete_uncond_checked`, `stdQro64_verifyBatchTensorMultiArityPinned_ep1_concrete_uncond_checked`, `stdQroFull_verifyBatchTensorPinned_v6_fixedKeygenBase_uncond_checked`, `stdQro61_5_verifyBatchTensorPinned_v6_fixedKeygenBase_keyChecksPinnedImported` | `Proofs/CertiFriProofs/Audit05Qrom64.lean`, `Ix/Cert/Release05/SecurityAudit.lean` | Unconditional **~61.7b / 61.5b** full-cap and **64.0b** ($\le 2^{23}$) concrete-bridge standard-QRO bounds (including pre-adversary honest classical keygen binding `BatchStatementHoldsBase` and `innerV6_keyOk_stdQroFull` / `ep1Balanced_checked_stdQroFull`). |
| `stdQroFull_verifyCompactSingle_imported_checked`, `stdQro64_verifySingleMulti_compact400KBBalanced_fixedKeygen_uncond`, `stdQroFull_verifyCompactZk_imported_checked`, `stdQro64_verifySingleMultiZk_compact400KBBalanced_fixedKeygen_uncond` | `Proofs/CertiFriProofs/{P3/GoldilocksExt3QromCompact,Audit05Qrom64}.lean` | Full-cap (`~61.7b`) and tightened `64.0b` standard-QRO bounds for 1-shard outer compact verifiers (transparent `--stark` and hiding `--stark-zk` across `balanced`, `fast`, `ultraZk`). |
| `goldilocksExt3_v6Zk_hvzk`, `goldilocksExt3_v6Zk_hvzk_salt32` | `Proofs/CertiFriProofs/Exec/Zk/V6ZkHvzk.lean` | Formal 1-circuit `v6-zk` interactive honest-verifier zero-knowledge (HVZK) in the Lean model. |
| `negControl_blake3_256_below_128_classical`, `negControl_blake3_256_below_128_qrom`, `negControl_fp3_below_100_qrom`, `posControl_blake3_256_headroom_at_64` | `Proofs/CertiFriProofs/Audit05Qrom64.lean`, `Ix/Cert/Release05/SecurityAudit.lean` | Constructive negative controls proving exact ceilings of 32-byte BLAKE3-256 (`< 128.0b` classical, `< 85b` QROM) and $\mathbb{F}_{p^3}$ (`< 100b` QROM), plus `+19b` QROM headroom at 64b. |
| `blake2bDomain_initState_injective`, `v7_absorb_squeeze_domains_disjoint`, `v7_absorbMsg_injective`, `v7_squeezeMsg_injective`, `v7_squeeze_single_compress`, `rbrSound_pcsTensor_johnson_v7_inner_full` | `Proofs/CertiFriProofs/P3/{V7TranscriptSound,GoldilocksExt5JohnsonPinned}.lean` | Early Ix 1.0 Protocol `v7` / `v7-zk` (`BLAKE2b-512` 15-domain RFC 7693 separation + quintic $\mathbb{F}_{p^5}$ 40-byte canonical encoding + Johnson RBR) foundations. |

#### Table C.5: `ix_aggr`, `VerifierRefinement`, `MonolithicRom`, `Blake3BindingOn`, `H-2` & Acyclicity, `EvalAbi`, 4-Hop `OuterTiling2Sound`, and `OuterCompiled`

| Theorem / Predicate | Repository Module | Statement Summary |
|---|---|---|
| `shard_shapeOk`, `shard_verifyClaimsFromTensor`, `verifyBatchTensorCapped_refines_verifyBatchTensor` | `Ix/Cert/MultiStark/VerifierRefinement/{Shape,Pcs,Batch}.lean` | Zero-residual refinement from Ix's runnable batch verifier to CertiFRI's abstract verifier (closing C1/C6). |
| `aggregated_root_sound`, `aggregated_root_sound_fixed_ixvm`, `ix_aggregation_consumer_sound_pcd_depth`, `ix_aggregation_consumer_sound_pcd_tight`, `compiled_aggr_pcd_tight_depth_bits_123`, `compiled_recursive_to_pinnedWeak_bits_124` | `Ix/Cert/Aggr/{EndToEnd,FixedIxvmKey,RecursionPcdDepth,RecursionPcdIxTight}.lean`, `IxCCAiur/Compression/Refine/H3/CompiledE2E128.lean` | 19-shape deterministic composition (`0..18`) and depth-$d$ probabilistic PCD composition (`123–124b`, parameterized by `ChildKnowledgeAfter` + $\kappa$). |
| `monolithic_doomed_of_supports`, `monolithic_multiNode_rom_sound`, `monolithic_aggrTree_rom_sound`, `monolithic_goldilocksExt3_blake3_256_classical_rate_127`, `monolithic_goldilocksExt3_blake2b512_rate_128`, `monolithic_sponge_starkTensor_rom_sound` | `Ix/Cert/Aggr/MonolithicRom.lean` | Single-oracle straight-line multi-node ROM extraction without $-\log_2 M$ union-bound loss (conditional on `hExtract`), comparing BLAKE3-256 (`127b` rate) vs. BLAKE2b-512 (`128b` rate). |
| `Blake3BindingOn`, `blake3BindingOn_of_bool`, `canonicalAggrDecodersOn_commitments`, `canonicalAggrDecodersOn_wireStmts`, `demoTwoLeafTable_binding` | `IxCCAiur/Compression/Refine/AggrTreePinned.lean` | Witness-local decidable finite-domain BLAKE3 collision-freeness (zero global injectivity axiom), non-vacuously inhabited on real `Address.blake3Pure`. |
| `wellFounded_logDep_of_not_hasBad`, `prob_not_wellFounded_logDep_digest_le`, `prob_aggrDerivation19_checkEnv_unsound_le`, `closedShardPartition_of_acyclic_shards` | `Ix/Cert/Aggr/HashAcyclicity.lean` | Discharges conditional-shard `WellFounded Dep` and `ClosedShardPartition.dagClosed` acyclicity under a 256-bit ROM with error $\le R Q (Q+1) / 2^{257}$. |
| `recursionMirrorH2_lenient`, `recursionMirrorH2_of_retainedOkB`, `outerSource_recursionEntry_knownClaims`, `recursionEntryH2_of_strict64` | `IxCCAiur/Compression/Refine/Outer/EntryH2.lean` | Unconditional closure of `H-2` (`RecursionMirrorH2` / `RecursionEntryH2`) connecting outer shrinker entry points to inner recursion mirrors. |
| `evalAbi_discharges_hLinkSound`, `evalAbi_discharges_hLinkSound_concrete`, `acceptedAggrTree_linked_evalAbi_sound` | `IxCCAiur/Compression/AggregateSpec.lean` | Discharges dynamic-circuit linking (`hLinkSound` for Shapes 17–18, covering `ElabClaim`/`ElabFLT` and `verifySoundShipped`) under fixed VK. |
| `outerVerify_sound`, `outerVerify_zk_sound`, `outerVerify_zk_sound_bits_123`, `outerVerify_tiling2Mixed_sound_of_outerCompactStrict`, `outerVerify_tiling2Single_sound_of_outerCompact`, `starkShrinkNarrow_compressWrap_evalFn_of_single`, `starkShrinkNarrow_fixedHop_evalFn_of_single` | `Ix/Cert/MultiStark/{OuterSound,OuterZkSound}.lean`, `Ix/Cert/ProgramBridge/OuterTiling2Sound.lean` | End-to-end 4-hop compiled shrinker (`LeanTiling2V1`) soundness for Option B (`MixedCompact`) and Option C (`SingleCircuit`, unconditionally active) under offline `FixedKeygen.fixedRoot`. |
| `verifyEp1BalancedCompiled_eq`, `verifyEp1BalancedCompiled_frame_accepts`, `verifyEp1BalancedCompiled_sound_tight_ep1`, `verifyEp1BalancedCompiled_sound_bits_124_ep1` | `Ix/Cert/MultiStark/{OuterCompiled,OuterCompiledSound}.lean` | Path 1A semantic equality and Route D 124-bit byte-ROM soundness for the zero-libc x86-64 compiled EP1 balanced STARK verifier ELF. |

### C.2 TruthLib Prototype Ecosystem Completeness Schema (29-Library Paper Cohort & `ix-corpus-v4` Catalog)

To stress-test safe completeness across diverse real-world Lean 4 codebases, Ix maintains the pinned `ix-corpus-v4` prototype `TruthLib` ecosystem catalog (`120` candidate git packages, `4` explicitly excluded, `78` native member fidelity drivers on Lean `v4.34.1`, serving as the empirical prototype for the companion `TruthLib` paper). For the paper evaluation, we report a structured **29-library completeness cohort** comprising `Init+Std`, `Mathlib`, and **27 representative `TruthLib` ecosystem libraries** spanning mathematics, formal verification, physics, and cryptography:

| Cohort Tier | Representative Libraries (29 Total) | Metrics Pinned in `data/v05_manifest.json` (`[TBD: v0.5 pin]`) |
|---|---|---|
| **Core Spine (2)** | `Init+Std`, `Mathlib` (`d13f23b7`) | Source decls, unique IxON v5 consts, `.ixe` raw / `zstd -19`, `IxCK` 1-CPU & 32-CPU wall time, `100%` safe coverage (`99.995%` / `99.999%` of non-internal decls, excluding only the 5 compiler-trust sentinels), `IxVM` prove/verify status |
| **Mathlib Spine & Tactic Infrastructure (7)** | `Batteries`, `Aesop`, `Qq`, `Plausible`, `ImportGraph`, `ProofWidgets`, `Cli` | Same per-library schema (verifying zero blocked safe theorems, role-table binding hash, round-trip decompilation parity) |
| **Frontier Mathematics (10)** | `FLT` (Imperial), `Carleson`, `PrimeNumberTheoremAnd`, `PrimeGapsLib`, `Toric`, `Apportionmentlib`, `GibbsMeasure`, `Statlib`, `LeanCert`, `LeanMachineLearning` | Same per-library schema (explicitly tagging any upstream `sorry` counts separately from `IxCK` safe-theorem acceptance) |
| **CS, Verification, Crypto & Standalone (10)** | `LeanSha256`, `Quantum4Lean`, `Pacioli`, `Parser`, `MD4Lean`, `LSpec`, `LeanSearchClient`, plus 3 additional `ix-corpus-v4` native-driver packages pinned at freeze | Same per-library schema (exercising zero-Mathlib packages, C-vendored FFI wrappers, and cross-toolchain compatibility) |

### C.3 AWS EC2 Hardware Tiers and Cost Normalization

All `v0.5.0` proving and host-checking runs in Tables 4–5 are normalized to four standard AWS EC2 instance types (On-Demand US-East hourly pricing pinned in `data/v05_manifest.json` at release freeze):

| Instance Type | Accelerator / VRAM | Host CPU / RAM | Role in Paper Tables | Cost Normalization Formula |
|---|---|---|---|---|
| **`g7e.8xlarge`** | 1× NVIDIA RTX PRO 6000 Blackwell (96 GB GDDR7) | 32 vCPU / 256 GiB RAM | Table 4 (`Init+Std`, `Mathlib` 1-GPU) | `wall_hours × rate(g7e.8xlarge)` |
| **`g7e.24xlarge`** | 4× NVIDIA RTX PRO 6000 Blackwell (384 GB GDDR7) | 96 vCPU / 1 TiB RAM | Table 4 (`Init+Std`, `Mathlib` 4-GPU) & **Table 5 (all 5 Flagships)** | `wall_hours × rate(g7e.24xlarge)` |
| **`p5en.48xlarge`** *(1×/4×/8× H200 slices)* | 8× NVIDIA H200 (141 GB HBM3e each, 1.13 TB total) | 192 vCPU / 2 TiB RAM | Table 4 (`Init+Std`, `Mathlib` H200 comparison) | `wall_hours × (k / 8) × rate(p5en.48xlarge)` for $k$-GPU slice (clearly labeled) |
| **`r8i.16xlarge`** | None (CPU-only reference) | 64 vCPU (32 Xeon 6975P-C cores) / 512 GiB RAM | Table 4 CPU reference, `IxCK` checking, `OuterCompiled` verify, and `IxCC` clean-room K1–K5 suite | `wall_hours × rate(r8i.16xlarge)` |

*Prover Memory Controls:* Default GPU proving uses `AIUR_TRACE_SHARD_MAX_CELLS=2000000000` (`~84.4 GiB` peak on 96 GB Blackwell), `AIUR_GPU_TRACE=compiled+generated`, `AIUR_RECORD_MAX_BYTES=128 GiB`, and `--max-ram` matching host RAM less 20% headroom (`docs/hardware.md`).

### C.4 Reproducible 0.5 Artifact Pins, Manifest-to-Paper Pipeline, and Nix Build Workflow

Every numeric cell in the paper is generated deterministically from a single versioned manifest (`data/v05_manifest.json`, validated by `data/v05_manifest.schema.json`) with zero manual LaTeX transcription:

```sh
# 1. Validate the frozen 0.5 benchmark manifest & schema (stdlib Python 3 only)
python3 scripts/gen_paper_assets.py --check

# 2. Deterministically emit LaTeX macros (numbers_v05.tex), booktabs tables (tab_*.tex),
#    and synchronized Markdown tables (tables_v05.md) into generated/
python3 scripts/gen_paper_assets.py --out-dir generated

# 3. Verify manuscript consistency, git-grep theorem grounding, BibTeX hygiene, and claims ledger
python3 scripts/check_paper_guards.py --verbose

# 4. Reproducible Nix build of the paper
nix build .#paper

# 5. Core Ix 0.5 verification, theorem-audit, margin, and compiled-verifier reproduction (in ix repo)
lake build IxCK IxCC IxCCAiur ixck ix
lake exe check-build-graph && lake exe check-trusted-externs
lake -d IxCCAiur env lean --run Scripts/KernelReplay.lean --jobs 8 \
  --tree IxCCAiur/IxCCAiur:IxCCAiur --tree IxCCAiur/Compression:IxCCAiur.Compression
ixck check <env.ixe>                                    # standalone CPU kernel check
ix prove --aggregate --out-ixes <proven.ixes> <env.ixe> # sharded GPU proving + 19-shape aggr
ix compress --stark <root.ixp> -o <outer.ixs>           # 4-hop shrinker (< 500 kB zkSTARK)
ix verify <outer.ixs>                                   # native Lean/Rust STARK verification
ix margin prove <table.json> <theorem> -o <proof.bin>   # 257-byte compact Merkle margin proof
ix margin verify <table.json> <theorem> <proof.bin>     # <= 8 BLAKE3 compressions
ixcc compile --rc on --opt --exe --embed-cert --cert-mode 02 OuterCompiled.lean -o ep1-verify
ixcc verify-exe ep1-verify && ./ep1-verify <framed_proof.bin>
```

