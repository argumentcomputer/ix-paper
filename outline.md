# Ix paper: unified outline and drafting plan

Status: revised unified architecture, drafting plan, and v0.5 alpha pre-release
checklist, **2026-11-29**. Consolidates **IxVM** and **IxCC / IxCCAiur** into a
**single flagship Ix paper** (with standalone language/tooling features —
`Ix.Frontend`, `IxVCS`, `IxStore`, `Lane`, and surface `Ix.Modes` metatheory —
deferred to the companion *Ix Programming Language (`IxPL`)* paper,
[outline_ixpl.md](outline_ixpl.md)).

Aligned with live repository state across `origin/main` (`5cb576130`: PR #691 +
Arthur's PR #697 elaboration-time `Obs` rewrite), `CertiFRI` `origin/main`
(`e815d47`: absorbed `multi-stark` + CUDA spill, unconditional `CurveListCA`
Johnson `Fri.verifyTensor`, $\mathbb{F}_{p^3}$ `StarkModel`, multi-arity
2/4/8-ary FRI, and formal `v6-zk` HVZK), `origin/jcb/ixcc` (PR #694 @
`ff011e3e4`: **0% Go** native Rust/CUDA PLONK & Groth16, all 11 formal tracks
`T1–T5.3` + `EndToEndChain`, `IxCC` `8,245` fences, `IxCCAiur`, certified
`Claim.eval`, 3 multi-model audits remediated), `jcb/ixcc-next` Wave 3
(`9f3395777`: `verifySoundShipped` + `.ix.cert` mode `0x02` codec + in-flight
`KeptExactX`/RC arrays 12/12/`--opt`+`rbp`/`PolyShape`), and `jcb/ixcc-ixvm`
(single-source `IxCK → IxCCAiur → IxVM::verify_claim` + unhashed Ixon §7 binary
circuit metadata):

- **Hard v0.5 release freeze gate — Compiled `IxVM` beats hand-written `IxVM`:**
  The v0.5 verifying-key freeze is gated on single-source compiled
  `IxCK → IxCCAiur → IxVM::verify_claim` matching and **beating** hand-written
  `IxVM` in MultiSTARK v6 FFT cost, retiring ~25k LOC of hand-written `IxVM` and
  ~487k LOC (pre-PR #697: ~721k LOC) of manual `IxVMRefinement` in favor of a
  general certified compiler (`IxCC` + `IxCCAiur`) plus ~759 LOC of wrapper
  composition (`IxCCAiur/IxVM/Soundness.lean`).
- **128-bit classical security target for v0.5 alpha (zero PQ overclaiming):**
  Cubic Goldilocks $\mathbb{F}_{p^3}$ multi-STARK backed by **`CertiFRI`**
  (unconditional `CurveListCA` Johnson + unique decoding + multi-arity FRI +
  formal `v6-zk` HVZK) and **`MonolithicRom`** single-oracle aggregation;
  shipped 32B BLAKE3 gives **127.71b formal BCS classical ROM / ~85.3b BHT
  QROM** (48B BLAKE3-XOF / BLAKE2b-512 PQ-128 is formally proved in `CertiFRI`
  as a future wire upgrade).
- **100% Zero-Go three-endpoint compression portfolio (universal-SRS-only for
  production on-chain):** Zero `.go` files anywhere in the stack; pure-Lean
  compiled compression verifiers (`CompressWrapPure`, `KzgPackedPure`,
  `PairingPure`, `AggregatePure`) + pure Rust/Ix-CUDA `plonk::native` and
  `groth16` delivering: (1) transparent hash-based 128-bit classical native
  $\mathbb{F}_{p^3}$ STARK (`--stark-128` ~394–399 KB / ~4.0 ms verify;
  `--stark-128-zk` ~453–457 KB / ~3.8 ms verify, formal `v6-zk` HVZK),
  (2) production on-chain 128-bit classical **EIP-2537 BLS12-381 universal-SRS
  PLONK** (Filecoin `challenge_19` SRS, 749 B native / 1,184 B Solidity / ~374k
  gas; disclosing ~113.6b Cheon $q$-SDH bound), and (3) opt-in legacy
  pre-Pectra **BN254** (~100b classical: Aztec Ignition universal PLONK 584–589
  B / 864 B Solidity / ~279–292k gas) plus a **256-byte BN254 Groth16 Fermat
  Margin Note demo** (`199,785` EVM gas, dev-SRS only, cross-verified both on
  EVM and inside a 207 KB zero-libc x86-64 ELF compiled by `IxCC` itself from
  pure Lean `Groth16X86.lean`).
- **True 2-byte `(major: u8, minor: u8)` wire versioning (`(0, 5)` for v0.5
  alpha)** + unhashed **Ixon §7 binary circuit metadata (`TagN(4, 0xE, 24)`)**
  preserving strict $\alpha$-invariant content addresses.
- **Dynamic Circuit Linking showcase:** Demonstrates **proof-carrying native
  binaries** (`verifySoundShipped` + `.ix.cert` mode `0x02` via accelerated
  `Claim.eval`) **and** **statement-only direct-Aiur `ElabClaim`** (`E8 0B`,
  closing the human-facing statement TCB without pulling full PL/frontend
  material from Paper 2).

**Editorial ("Year Zero"), Style, & Audit-Honesty Rules (`paper_next.tex`):**
1. Write the manuscript as the clean, self-contained foundational presentation
   of **Ix** around Fermat's *marginal proof* primitive (deploying succinct
   zero-knowledge certificates across mathematical theorems, compiled
   executables, datasets, and smart contracts), unifying component names around
   **Ixon** (`(0, 5)` wire header), **`IxCK`** (Ix Certified Kernel), **`IxCC`**
   (Ix Certified Compiler targeting both standalone `x86-64` binaries and
   **`Aiur`**, our multi-field formally verified zkDSL — referring to `IxCC`'s
   `Aiur` backend rather than a separate `IxCCAiur` brand, and dropping
   `"Formal Aiur"`), **`IxVM`** (`IxCK` compiled to `Aiur`), and
   **`CertiFRI`** (our certified multi-arity FRI / multi-circuit STARK protocol
   over Goldilocks $\mathbb{F}_{p^3}$).
2. Keep §§1–8 conceptually crisp like the Abstract: relegate verbose camelCase
   Lean module/theorem identifiers, repository file paths, and internal CLI
   flags to Appendix B (Tables 11–12) and Appendix D reproduction commands;
   present the hand-written `IxVM` circuit (`IxVMRefinement`, 486.7k LOC)
   strictly as an evaluation baseline in §9.2; and use Figure 3 (§7.1) for
   Proof-Carrying Code & Dynamic Circuit Linking via recursive verification of
   `Aiur` soundness certificates under a fixed verifying key.
3. Keep every formal soundness and security statement strictly aligned with the
   remediated multi-model audit record (`STATUS.md`, `sabotage_audit_report.md`,
   `native_plonk_crypto_audit.md`): state exact hypotheses (UD vs. Johnson size
   bounds, Rust/CUDA execution vs. Lean models, `BigNat` RC scope, circuit-CRS
   Groth16 non-production margin-demo caveat, AI red-team $\ne$ human
   cryptographic audit).
4. Drafting gates in [paper_next.tex](paper_next.tex) (including 2026 Riemann
   Hypothesis and Navier–Stokes pins) remain visible until their corresponding
   checklist items pass on pinned `v0.5.0-alpha` artifacts, while
   [paper.tex](paper.tex) and [references.bib](references.bib) remain untouched.

**Title:** Ix: But It Does Fit in the Margin!
**Subtitle:** zkSNARKs of Formal Proofs with Certified Compilation

**Authors:** J.C. Burnham, G.A. Barreto, A.L. Paulino, S.B. Burnham

Typeset the title on two lines, with a line break before "zkSNARKs." The
exclamation mark gives the playful reply to Fermat; the subtitle states the
unifying scientific contribution — practical, consistency-certified zkSNARKs of
whole-library formal proofs *achieved through certified multi-target
compilation* rather than hand-written circuits or double-interpreted zkVMs.

---

## The paper's core argument

Certifying large-scale formal mathematics in zero knowledge faces a three-way
bind that no prior system resolves simultaneously:

1. **The interpretation vs. verification dilemma (solved by certified multi-target compilation):**
   - *Static universal RISC-V zkVMs* (SP1, ZisK) and double-interpreted Lisp
     circuits (Yatima/Lurk) pay $10^2\times$–$10^5\times$ fetch/decode/heap
     overhead on dependent typechecking and cannot add new accelerators without
     forking the VM and rotating its verifying key.
   - *Hand-written custom ZK circuits* recover performance, but an unverified ZK
     typechecker is dangerous under private witnesses: any soundness bug
     admitting a hidden constant of type `False` enables silent `@False.elim` /
     `absurd` explosion on *any* public theorem statement. Yet manually proving
     refinement for a hand-written Lean 4 kernel circuit (`IxVMRefinement`)
     requires **~487k–721k LOC** of brittle per-circuit proofs that must be
     re-proved for every optimization!
   - **Ix breaks this dilemma with one certified compiler (`IxCC`):** From a
     single $\alpha$-invariant, content-addressed IR (**Ixon**) and a single
     Mathlib-free certified Lean 4 kernel (**`IxCK`**), `IxCC`'s
     produce-and-recheck front-half (`Ixon → Src → Lam → Anf → Fir`) lowers with
     machine-checked soundness to **both**:
     1. **Formal Aiur zero-knowledge circuits (`IxCCAiur`)** across Goldilocks,
        BN254, and BLS12-381 — compiling **both** pure-Lean compression
        verifiers **and `IxCK` itself directly into `IxVM::verify_claim`**,
        retiring ~487k–721k LOC of manual circuit refinement (replaced by ~759
        LOC of composition) while **beating hand-written `IxVM`'s MultiSTARK
        FFT cost** via whole-program compiler passes (`PolyShapeInfer`,
        `&D<d>` pointer boxing + `ptrEq`, `FuelErase`, `SplitFastpath`,
        `PartialEval`, Tier-2 `guess f c θ [θc]`, profile-guided grouping); and
     2. **Zero-libc standalone x86-64 ELF binaries (`IxCC → x86-64`)** with
        verified inline RC, `@borrowed`, FBIP `reset`/`reuse`, certified RC
        arrays, validated LIR SSA `--opt`, Chaitin–Briggs IRC, bootstrap-compiled
        pure-Lean `BigNat` (zero C/libc/GMP), `Ring0` SIP isolation, and
        set-theoretic grounding (`IxCCGrounding` + Bridge V3) directly into
        `IxCK`'s ZFC model.
2. **Closed-loop synergy — dynamic universal zkVM + proof-carrying native binaries:**
   Because `IxVM` and `IxCC` share Ixon, `IxCK`'s ZFC model, and `IxCCAiur`:
   - `ix_aggr` **Dynamic Circuit Linking** (`Shapes 17–19`) turns `IxVM` into a
     *dynamic universal zkVM* that accelerates arbitrary pure `Claim.eval`
     computations via `IxCCAiur`-compiled circuits without rotating `IxVM`'s VK
     and with strict trust isolation.
   - We demonstrate this loop on **two flagship workloads**: (a) **proof-carrying
     native x86-64 binaries** (`verifySoundShipped` + self-contained `.ix.cert`
     mode `0x02` ELF64 carrying ZK proofs of compilation soundness, plus
     dogfooding `Groth16X86.lean`: a 207 KB zero-libc `IxCC`-compiled binary
     that cross-verifies our 256-byte Fermat proof in 40 ms), and
     (b) **statement-only direct-Aiur `ElabClaim`** (`E8 0B`), closing the
     human-readable statement TCB without forcing consumers to re-run Lean's
     elaborator.
3. **Whole-library scale at 128-bit classical security with a 0%-Go 3-endpoint stack:**
   Backed by `CertiFRI` (unconditional `CurveListCA` Johnson + multi-arity FRI +
   formal `v6-zk` HVZK + `MonolithicRom`) and a 100% pure Lean + Rust + Ix-CUDA
   compression stack (**zero Go / zero `gnark`**), Ix certifies 29 real Lean 4
   libraries including whole Mathlib and Anthropic's 13M-line Fermat's Last
   Theorem into:
   - transparent hash-based 128-bit classical STARKs (`--stark-128` ~394–399 KB
     / ~4.0 ms verify; `--stark-128-zk` ~453–457 KB / ~3.8 ms verify),
   - production on-chain universal-SRS **EIP-2537 BLS12-381 PLONK** (749 B
     native / 1,184 B Solidity / ~374k gas) and opt-in legacy **BN254 PLONK**
     (584–589 B / 864 B Solidity / ~279–292k gas), and
   - an off-chain/dev-CRS **256-byte BN254 Groth16 Fermat Margin Note demo**
     (`199,785` EVM gas, `< 261/262 B` margin note, cross-verified on EVM and in
     `IxCC`'s own static x86-64 binary).

Use FLT as the running example, Mathlib plus 27 TruthMines libraries (29 real
Lean libraries total) as the breadth/completeness experiment, `Init+Std` for
full head-to-head compiled-vs-handwritten `IxVM` FFT ablations, K1–K5 / `BigNat`
/ `Groth16X86` for certified native execution, and `propId` / `Nat.add_comm` to
explain mechanics before scale. Follow [literature.md](literature.md) for the
claim-to-citation map and attribution guardrails.

---

## Page budget

Target **~21 main pages including title, abstract, figures, and tables** for the
public archival preprint in standard LaTeX `article` class (single column,
11-point text, centered 6-inch by 9-inch text block on US Letter paper;
references and Appendices A–D are outside this limit). Conference submissions
later derive cleanly by moving selected compiler passes, ablations, and
compression details to appendices. Keep the complete manuscript in
[paper.tex](paper.tex).

| Section | Pages | Organizing question |
|---|---:|---|
| 1. Introduction and contributions (incl. Abstract) | 2.00 | Why do whole-library, explosion-resistant ZK proofs of formal math require certified multi-target compilation, and what does Ix achieve? |
| 2. Comparison to previous work | 1.25 | How does Ix compare across ZK proof checkers, static RISC-V zkVMs, verified host kernels, and verified compilers? |
| 3. Certificate contract, threat model, Ixon, and `IxCK` | 2.00 | What does a verifier check, why must `False`/`absurd` explosion be ruled out, and how do Ixon and `IxCK` provide a canonical, model-backed foundation? |
| 4. `IxCC`: shared certified front-half & produce-and-recheck | 1.75 | How does `IxCC` compile Ixon to `Fir` with escape-free shapes, Tier-2 `guess` advice, and set-theoretic grounding into `IxCK`'s ZFC model? |
| 5. Certified ZK compilation: `IxCCAiur` and Formal Aiur | 2.50 | How does `IxCCAiur` compile pure Lean/Ixon to 3-field Formal Aiur STARK/PLONK circuits matching or beating hand-written circuits with zero per-circuit proofs? |
| 6. Compiled `IxVM`, 19-shape aggregation, and Dynamic Linking | 2.25 | How does compiling single-source `IxCK` beat hand-written `IxVM` while retiring ~487k LOC of manual refinement, and how does `ix_aggr` dynamically link circuits? |
| 7. Certified native x86-64 compilation and proof-carrying binaries | 2.25 | How does `IxCC` lower `Fir` to fast zero-libc x86-64 ELF binaries, and how do `verifySoundShipped` + `.ix.cert` mode `0x02` + `Groth16X86` close the native↔ZK loop? |
| 8. Zero-Go 3-endpoint compression, `CertiFRI`, and trust boundaries | 2.50 | How do pure-Lean verifiers, 0%-Go Rust/CUDA PLONK, `CertiFRI`, and 3 multi-model audits establish honest 128-bit classical assurance? |
| 9. Evaluation | 3.50 | Does compiled `IxVM` beat hand-written `IxVM`? Does Ix scale to Mathlib/FLT, 29 libraries, fast 3-endpoint verification, competitive K1–K5 native speed, and dynamic linking (`verifySoundShipped` + `ElabClaim`)? |
| 10. Limitations, companion `IxPL` roadmap, and conclusion | 1.00 | What TCB and scope boundaries remain, what belongs to the companion `IxPL` paper, and what is established? |
| **Total (main text)** | **21.00** | *(References + Appendices A–D outside limit)* |

---

## 1. Introduction and contributions — 2.00 pages

**Abstract (~220–250 words).** Problem (Fermat's 1637 margin challenge; Wiles
1994; Anthropic's 2026 13M-line Lean 4 FLT formalization; widening verification
asymmetry as AI accelerates formalization; the bind between slow
double-interpreted zkVMs and ~500k-LOC hand-verified custom circuits), approach
(Ix's unified certified triad: $\alpha$-invariant content-addressed **Ixon** +
Mathlib-free certified kernel **`IxCK`** + multi-target produce-and-recheck
certified compiler **`IxCC`** branching at `Fir` into **both** 3-field
**`IxCCAiur` → Formal Aiur** ZK circuits and zero-libc **x86-64 ELF** binaries;
compiling single-source `IxCK` directly into **`IxVM`**, beating our own
hand-written certified `IxVM` while retiring ~487k LOC of manual refinement;
19-shape `ix_aggr` Dynamic Circuit Linking for proof-carrying native binaries
and statement-only `ElabClaim`; and a **0%-Go** 128-bit classical 3-endpoint
compression stack over `CertiFRI`), and headline empirical/assurance results
(29-library safe completeness; whole-Mathlib and FLT GPU proving; compiled vs.
hand-written `IxVM` FFT win; transparent ~394–457 KB `v6`/`v6-zk` STARKs,
production EIP-2537 BLS12-381 universal-SRS PLONK 749 B / ~374k gas, legacy
BN254 PLONK 584–589 B / ~279–292k gas, and a 256-byte Groth16 Fermat margin
demo cross-verified on EVM and inside `IxCC`'s own 207 KB zero-libc x86-64
binary; competitive K1–K5 / `BigNat` native speed with zero C/libc/GMP/Go in the
TCB).

**1.1 The motivating asymmetry and AI formalization economics.**
Fermat / Wiles / Anthropic FLT (`diophantus1621arithmetica`,
`diophantus1670arithmetica`, `wiles1995flt`, `taylor1995hecke`,
`moura2021lean4`, `ullrich2023frontend`, `mathlib2020`, `imperialflt`,
`brasca2025regularflt`, `anthropic2026flt`, `anthropic2026fltrepo`) and 2026 AI
formalization case studies (`urban2026topology`, `zhang2026leanmarathon`,
`gloeckle2026textbook`), contrasting rapid proof generation against heavy
independent re-verification (`nanoda`, `comparator`: 30 min patched `nanoda` to
14h 46m `comparator` on FLT's 37.8-GB export; apply [literature.md](literature.md)
qualifiers).

**1.2 Breaking the zkVM trilemma via certified multi-target compilation.**
Frame the three-way tension clearly:
1. *Static universal RISC-V zkVMs* (`sp1Overview`, `zisk`) and double-interpreted
   Lisp circuits (`amin2023lurk`, `yatima`) pay $10^2\times$–$10^5\times$
   emulation overhead and freeze precompiles into the VM's verifying key.
2. *Hand-written custom ZK circuits* restore speed, but under private witnesses
   a single soundness bug admitting `False` enables silent `absurd` explosion on
   every public theorem — and manually proving consistency of a hand-written
   Lean 4 kernel circuit (`IxVMRefinement`) costs **~487k–721k LOC** of
   non-reusable proofs.
3. *Ix's resolution — one IR (`Ixon`), one certified kernel (`IxCK`), one
   certified multi-target compiler (`IxCC` → `{Formal Aiur, x86-64}`):* Build
   and verify the compiler **once**, then compile `IxCK` itself into a faster
   `IxVM`, compile compression verifiers directly from pure Lean, compile
   high-assurance zero-libc x86-64 binaries from the exact same `Fir`, and
   dynamically link compiled accelerators (`verifySoundShipped`, `ElabClaim`)
   without touching `IxVM`'s VK.

Include **Figure 1** (end-to-end unified Ix architecture: `Ixon` + `IxCK` →
`IxCC` branching at `Fir` into `IxCCAiur` [Compiled `IxVM`, Compiled
Compression Verifiers, Dynamic-Link Accelerators] and `IxCC → x86-64`
[zero-libc ELF + `.ix.cert` mode `0x02` + `Groth16X86`], feeding the 0%-Go
3-endpoint verification package).

**1.3 Summary of contributions.** Four crisp contributions mirroring the paper:
1. **Canonical Ixon (`(0, 5)` + §7 binary metadata) and Mathlib-free `IxCK`
   (§3, Appendix A):** $\alpha$-invariant content-addressed representation with
   `BinderBlock`/`PropWhen`, bijective `TagN`, certified 3-phase sharing,
   108-role schematic bindings, and ZFC/`VSet` model-backed checking ruling out
   `False`/`absurd` explosion.
2. **Unified multi-target certified compiler `IxCC` (`Ixon → Fir → {Formal Aiur,
   x86-64}`, §§4–5 & 7, Appendix B):** Produce-and-recheck front-half (`8,245+`
   axiom fences, `SrcShape` escape-free progress, Tier-2 `guess f c θ [θc]`,
   `IxCCGrounding` + Bridge V3); 3-field `IxCCAiur` ZK backend (`TypedLower`,
   `PolyShapeInfer`, `&D<d>` pointer boxing + `ptrEq`, `FuelErase`,
   `SplitFastpath`, `PartialEval`, `FieldLower`, `WitnessIO`, `Blake3KeyedSpec`);
   and zero-libc x86-64 backend (inline RC, `@borrowed`, dynamic/static FBIP,
   certified RC arrays `12/12`, validated LIR SSA `--opt`, Chaitin–Briggs IRC,
   bootstrap-compiled pure-Lean `BigNat`, `Ring0` SIPs, `verifySoundShipped` +
   `.ix.cert` mode `0x02`).
3. **Single-source compiled `IxVM` beating hand-written `IxVM` + Dynamic Circuit
   Linking (§6):** Compiling `IxCK` directly through `IxCCAiur` replaces ~25k
   LOC of hand-written `IxVM` and ~487k LOC of manual `IxVMRefinement` with
   ~759 LOC of wrapper composition while beating hand-written `IxVM`'s
   MultiSTARK FFT cost — paired with 19-shape `ix_aggr` Dynamic Circuit Linking
   for certified `Claim.eval`, proof-carrying native binaries, and
   statement-only `ElabClaim`.
4. **0%-Go 3-endpoint 128-bit classical certification & whole-library evaluation
   (§§8–9, Appendices C–D):** `CertiFRI` (unconditional `CurveListCA` Johnson,
   multi-arity FRI, formal `v6-zk` HVZK), `MonolithicRom`, pure-Lean compression
   verifiers + `EndToEndChain`, pure Rust/Ix-CUDA PLONK-SCS (`BN254` & EIP-2537
   `BLS12-381`) + 256-byte Groth16 EVM/`Groth16X86` demo, 29-library safe
   completeness, whole-Mathlib/FLT GPU proving, K1–K5/`BigNat` native
   benchmarks, and transparent multi-model audit validation.

---

## 2. Comparison to previous work — 1.25 pages

Keep **Table 1 (`tab:related-work`)** early to anchor all four communities in
one compact matrix (`Lurk/Yatima`, `zkPi/ZKSMT`, static RISC-V zkVMs `SP1/ZisK`,
verified host checkers `con-leche/con-ron/MetaCoq`, verified native compilers
`CompCert/CakeML/CertiCoq`, and **Ix**).

Five tight paragraphs:
1. **Lurk, Yatima, and Lair (`amin2023lurk`, `yatima`, `lair`):** Direct
   lineage; eliminating double interpretation and per-cell Poseidon hashing via
   direct certified AIR compilation and STARK recursion.
2. **ZK proofs for formal logics (`laufer2024zkpi`, `luo2022unsat`,
   `luick2024zksmt`):** Static derivation/refutation templates vs. full Lean 4
   dependent-type kernel uniting FPCC (`necula1997pcc`, `appel2001fpcc`) and
   PCD (`chiesa2010pcd`, `bitansky2013recursive`).
3. **Static universal RISC-V zkVMs vs. Ix's dynamic universal zkVM + certified
   circuit compiler (`sp1Overview`, `zisk`, `conron2026`):** Fixed hardcoded
   precompiles & fetch/decode emulation vs. compiling pure Lean directly to
   native AIRs (`IxCCAiur`) linked dynamically via `ix_aggr` with zero VK
   rotation and explicit trust isolation.
4. **Verified host checkers & verified native compilers (`carneiro2024lean4lean`,
   `conleche2026`, `conron2026`, `sozeau2020metacoq`, `leroy2009formal`,
   `kumar2014cakeml`, `carneiro2020mm0`, `reinking2021perceus`, `certifri2026`):**
   Prior verified compilers target only native ISAs (or require trusted C/GMP
   runtimes) and prior verified proof checkers run only on the host ($O(|E|)$
   consumer replay); Ix's single certified compiler targets *both* zero-libc
   x86-64 and Formal Aiur ZK circuits — compiling its own verified kernel into
   a faster-than-handwritten zkVM.
5. **Content-addressed code (`unisonBigIdea`, `maziarz2021hashing`,
   `schlesinger2026hashmath`):** Constant-level BLAKE3 + local sharing vs.
   global subterm shattering (`HashMath`, $27.1\times$ compressed gap); defer
   content-addressed VCS/frontend/store design to [outline_ixpl.md](outline_ixpl.md).

---

## 3. Certificate contract, threat model, Ixon, and `IxCK` — 2.00 pages

**3.1 Public claims, contexts, and the explosion-attack (`absurd`) threat model.**
- 256-bit BLAKE3 content addressing (`oconnor2020blake3`), canonical
  domain-separated Merkle roots $r$, claim context
  $\kappa = (\mathrm{spec}, \mathrm{binding}, \mathrm{axioms})$.
- Active claims: `Check`, `CheckEnv`, `Eval` (certified via `EvalSound` +
  Dynamic Linking), `Binding`, `Reveal`, `Contains`, `Catalog`, Dynamic Circuit
  Linking (`0xE8 0x0D`–`0x0F`), and `ElabClaim` (`0xE8 0x0B`; retired
  `Resource` `E8 01` refused).
- **Four-step consumer acceptance contract** (walked through on `propId`) and
  **the explosion-attack (`False.elim` / `absurd`) threat**: under private
  witnesses, pinning statement $T$ is insufficient if a circuit bug admits a
  hidden `False` (or private alias `def P : Prop := False`), which proves *any*
  $T$ without modifying $T$. Therefore the semantic contract mandates
  model-backed **circuit consistency**.
- **Privacy boundary:** Distinguish statement-level witness omission from
  cryptographic zero-knowledge — claimed specifically for (i) Endpoint 1
  `--stark-128-zk` (formal `v6-zk` HVZK), (ii) Endpoint 2/3 terminal PLONK and
  Groth16, and (iii) blinded `Reveal` commitments; raw multi-STARK shards,
  `--stark-128`, and KZG proofs are succinct, not ZK.

**3.2 Ixon: content-addressed wire format, `(0, 5)` versioning, and §7 circuit metadata.**
- Nameless de Bruijn indices (`debruijn1972nameless`), positional universe
  params, 5-tuple constant records $C = (I, S, R, U, B)$ with trailing
  `BinderBlock`s ($B$) storing decided `PropWhen` codomain-sort zero-ness
  (`never`, `zero`, `ifAllZero`, `share`, `undecided`) + compact `AllMode`
  bits (empirical Mathlib $\alpha$-alias collapse: $16.3\%$ overall, $19.8\%$
  on `Init+Std`).
- Bijective $\operatorname{TagN}(f)$ ($f \in \{0,2,4\}$; never call Elias delta,
  per [literature.md](literature.md) Guardrail #9), certified 3-phase sharing
  (`IxSharingVerify`, 276 audited roots, 0 `sorry`, $23.64\%$ smaller than
  heuristic, $4.79\times$ smaller than `.olean` under `zstd -19`), verbatim
  mutual/constructor order for clean 1-to-1 `CompileCorrect`, and checked
  **2-byte `(major: u8, minor: u8)` = `(0, 5)` wire version headers**.
- **Unhashed §7 binary circuit metadata (`TagN(4, 0xE, 24)` = `0xE8 0x10`,
  `Ix/Ixon/CircuitMeta.lean`):** Carries `Ix.Circuit` scheduling directives and
  Tier-2 `guess` specifications directly inside the unhashed `.ixe` trailer
  (eliminating external JSON sidecars) while **guaranteeing bit-for-bit
  invariance of all constant addresses and Merkle roots** (omitted completely
  when absent).

**3.3 `IxCK`: Mathlib-free certified Lean 4 kernel (`IxCK/Kernel/`, 668 files, 302.4k LOC) & `Ix.Cert`.**
- Self-contained, Mathlib-free kernel (`IxCK.Kernel.Admission.ClosureManifest`,
  7,100 constants, `leanchecker`-verified across 12 kernel + set-theory model
  roots) extending `con-leche` (`conleche2026`) with Géran's universe sublevel
  decision procedure (`geran`), 108-role schematic validation (tolerating the 5
  compiler-trust constants inertly in `installAnchors` while refusing any use),
  linear AST/decode depth bounds (`Depth.within`), and model existence in both
  pure-Lean Aczel `VSet` (`FiniteChain` + `OmegaUniverses`) and Mathlib `ZFSet`
  (`carneiro2019type`).
- `Ix.Cert` (`CompileCorrect`, `nominalPullback`): forward compiler correctness
  linking Lean 4 environments to $\alpha$-quotient Ixon environments.

---

## 4. `IxCC`: shared certified front-half and produce-and-recheck — 1.75 pages

*Scope note:* Present `IxCC`'s shared compiler architecture cleanly; mention
scoped `open scoped Ix.Modes` (`IxCK/Resource`) and `open scoped Ix.Circuit`
strictly as untrusted advisory annotations whose surface language, frontend,
VCS, and metatheory live in the companion `IxPL` paper
([outline_ixpl.md](outline_ixpl.md)).

**4.1 Produce-and-recheck (D17) and traced semantics (D-1).**
- Untrusted native producers (`Recheck.produce`) run aggressive heuristics and
  emit certificates; kernel-evaluable structural-recursion checkers
  (`Recheck.run`, `Recheck.RcReplay.runRaw`, zero `HashMap`/`Json`) verify
  every pass (Style P: proved for all choices; Style V: proved validator +
  checked fallback).
- Clocked traced semantics (`TLang`, `TSim`, `TRefines`) across every IR so
  pure passes lift cleanly (`TSim.ofPure`). Include **Figure 2** (full unified
  `IxCC` IR ladder: `Ixon → Src → SrcG → Lam → Anf → Fir`, branching at `Fir`
  to **Target 1: `IxCCAiur → Formal Aiur`** and **Target 2: `Own/FBIP → Cfg →
  Lir/Opt → Xv/IRC → x86-64 ELF`**).

**4.2 Front-half lowering (`Ixon → Src → Lam → Anf → Fir`) and escape-free shapes.**
- `Src.KernelFront` + `AutoHints` equation discovery (`ix/compile-equations/2`,
  sparse `casesOn` lazification eliminating $\Theta(n^2)$ blowups, `Src.admit`).
- Level-exact erasure (`Lam.Erase`, `Relevance.checkCanonical` closing all 12
  erased-position routes).
- ANF optimizations & **zero indirect calls** (D20): bounded literal folding,
  CSE, `Anf.Defun` closed-world defunctionalization, P9 0-CFA flow oracle +
  unconditionally sound dispatch narrowing (`Narrow.Proof.run_refines`, cutting
  BigNat dispatch `1,020 → 6`), and P5 dead/erased-parameter stripping.
- **Shared `Shape` vocabulary (`IxCC.SrcShape` + `IxCC.Fir.Shape`):**
  Escape-free source progress (`SrcShape.neverStuck_checked` eliminating the
  stuck-source escape on both targets!) plus checked `Fir.Shape` value facts
  (`irr`, `enum`, `natLt b`, `word w`, `data d`, `arr e len`) and polyvariant
  specialization (`PolyShape`) driving unboxed lowering on *both* x86-64 and
  Formal Aiur.

**4.3 Two-tier prover advice (`guess f c θ [θc]`) and set-theoretic grounding (`IxCCGrounding` + Bridge V3).**
- **Tier-2 `guess f c θ [θc]` (`SrcG`):** Ordinary computable Lean function `f`
  paired with a Boolean checker `c` and a **kernel-checked uniqueness theorem**
  $\theta : \forall xs\,y\,w,\, c\,xs\,y\,w = \mathtt{true} \to y = f\,xs$
  (plus `SrcShape` progress on `c`, preventing all 10 under-constraint classes
  `U1–U10`). On x86-64, `IxCC` compiles `f` directly; on Formal Aiur, the host
  runs `f` as untrusted advice and the circuit checks `c` in `O(1)` rows —
  zero TCB expansion!
- **`IxCCGrounding` (59 files, 31.7k LOC, 590+ fences) & Bridge V3
  (`readAligned` + `KeptExactX`):** Bridges `SrcEval` directly into
  `Ix.Kernel.Model V env` (`Adapt678.lawsNoCanon_of_model`, eliminating legacy
  `CtorCanon`), with `readAligned` reading `c.binders` `pw` directly
  (`731,244 / 731,244` exact corpus match, `245 / 277` `groundCheck` roots) and
  `KeptExactX` closing the end-to-end `IxVM` acceptance $\to$ `HasModel` $\to$
  `IxCC` compiled execution chain.

---

## 5. Certified ZK compilation: `IxCCAiur` and Formal Aiur — 2.50 pages

**5.1 Cubic Goldilocks ($\mathbb{F}_{p^3}$) multi-STARK, Vectorized ROM, sharding, and GPU pipeline.**
- Degree-3 multi-circuit AIRs over Goldilocks $\mathbb{F}_p$ ($p = 2^{64}-2^{32}+1$)
  with kernel-checked irreducible $\mathbb{F}_{p^3} = \mathbb{F}_p[X]/(X^3-X-1)$
  ($|\mathbb{F}_{p^3}| \ge 2^{191}$), multivariate LogUp (`haboeck2022lookups`),
  `FriBatching::Tensor`, 11 native BLAKE3 `derive_key` domains (5 non-ZK + 5
  hiding-PCS ZK + wrap), `vk_digest` binding, and multi-arity (2/4/8-ary)
  `CertiFRI` FRI (`capHeight = 0`).
- Verifier-enforced `MAX_BATCH_ROWS = 2^39` and `< 2^24` lookups/circuit
  preventing LogUp wrap-around ($2^{63} < p$).
- **Vectorized ROM (`RomLayout::Vectorized`, `C6`)** & `MEMSEG` telescoping
  ($K=8$ for $w \le 4$, $K=4$ for $5 \le w \le 12$, cutting `<ROM:3>` cells
  ~51% and `max_log` by 3; proved `vectorized_rom_widthROM_valid`).
- Streaming incremental trace generation, phase-based GPU trace population +
  compiled CUDA writers, pinned staging buffers, sliding-window Stage-1 LDEs,
  and 3-tier CUDA LDE spill (`MULTI_STARK_SPILL_DIR`, `spill_leftover = 0`).

**5.2 Formal Aiur (`Aiur/Aiur/`, 551 files, 139.5k LOC) and 3-field downstream backends.**
- Verified functional zkDSL compiler over **Goldilocks**, **BN254 `Fr`**, and
  **BLS12-381 `Fr`** (all 28 `Aiur/Plonk/*.lean` + `Aiur/Tiling/*.lean` files
  generalized over prime `p`, pure-Lean Lucas primality for BLS12-381, and
  **$O(n)$ `plonk_export`** achieving a **685–784×** speedup: BN254 `441s →
  0.56s`, BLS12-381 `309s → 0.45s`).
- **Call-depth acyclicity (`Aiur.Optimized.Depth`):** Solves LogUp cyclic-memo
  forgery via static SCC ranking, 24-bit gap range checks, and **depth-word
  omission on structurally/countdown-recursive functions** (`Depth.Structural`).
- Certified optimizer & target layouts: `DegreeBudget` (`C7b` quotient-aware
  per-chip layout), `Split` (`C3` fast/cold chip splitting), `Vectorize`
  (`K`-lane horizontal packing), `Grouping` (`GroupingSearch` + $O(K)$
  prefix-sum exclusion replacing $O(K^2)$ pairwise exclusion), `PtrEq` (opcode
  14), `Tiling.SingleCircuit` (`num_circuits == 1` + `VectorRom` `C6`),
  periodic narrow `W=8` tiling, `Plonk` SCS (`ix-aiur-scs-v1`), build-time
  native Rust executors (`aiur-codegen`) & CUDA trace writers (`aiur-tracegen`),
  and **`MultiStarkBridge` (`J-LOWER`, 4,221 LOC, 69 theorems)** formally
  connecting lowered AIR + LogUp + boolean chip enables + `MEMSEG` ROM to
  `Plan.checkMemo → Eval`.

**5.3 `IxCCAiur`: compiling pure Lean/Ixon to high-performance Formal Aiur (`IxCCAiur/`, ~155k LOC).**
Explain how `IxCCAiur` achieves **zero per-circuit refinement proofs** and
**beats hand-written Aiur** through six composable, backward-sound compiler
passes (full-closure `KernelReplay` verified over `3,716` modules / `363,328`
constants):
1. **Shape-directed unboxed lowering (`TypedRep`, `TypedLower`, `TypedBackward`,
   `PolyShapeInfer`):** Replaces monolithic `Obj` boxing with `irr` = 0 cols,
   `enum` = 1 col, `natLt b ≤ 2^56` = 1 `Field` (with interval-tracked lazy
   range checks & demand-driven table linking), unboxed `U8`/`U16`/`U32`/`U64`
   + `wDivmod` (`ixcc.divmod64`), `BigNatLower`, flat tuples/structs, and
   Steensgaard polyvariant container unboxing (`Option`/`List`/`Prod`/`Except`).
2. **Pointer-boxed recursive ADTs (`&D<d>`) & O(1) `ptrEq`:** Passes recursive
   or wide ADTs (`Expr`, `Level`, `FinalTrie`) as 1-column ROM pointers rather
   than multi-column by-value sums, matching hand-written pointer-heap width
   while unlocking O(1) `ptrEq` equality short-circuits.
3. **Certified `FuelErase` & `DeadFieldErase`:** Eliminates recursion-fuel
   parameters on structural/terminated kernel walks so Formal Aiur's global
   trace memoization hits across call sites, and strips unused struct fields
   automatically.
4. **Certified IR & circuit optimizations (`InlineFuse`, `PartialEval`,
   `FieldLower`, `SplitFastpath`):** Sharing-aware inlining & peepholes;
   heap-dereferencing partial evaluation collapsing static VK DAGs into
   straight-line arithmetic with 0 ROM rows (`KzgAlgebraPure`: `-85.5%` S1
   words, `3.5×` faster prove); 3-field ambient `FieldLower` downgrading
   pure-field circuits to `TableTier.none` (0 fixed rows); and hot/cold
   `SplitFastpath` outlining narrow hot paths from wide cold branches.
5. **Closed Tier-1 intrinsics & Tier-2 `GuessLower`:** `Blake3Spec` +
   `Blake3KeyedSpec` (all 11 v6/v6-zk domains), `WitnessIO` (`StarkIO`/
   `KzgIO`/`IxVMIO` with existential NP backward soundness),
   `CompressionIntrinsicsProof` (emulated Goldilocks no-wrap bounds over
   BN254/BLS12-381), and `GuessLower` rewriting `guess f c θ [θc]` into checked
   `"ixcc.guess.<fn>"` advice calls with universal zero-hardcoding advice
   packages (`--advice-out`).
6. **Self-contained compiled certificates (`CompiledCert.{TypedCert,
   AliasedTypedCert}` + `EvalAbi`):** Packages `(prepared, checkWorld,
   checkDepthPlan, aliasEntry_sound, PACKAGE.ixa.pin.json)` with custom ABI
   wrappers (`IxVM::verify_claim`, `CompressWrap::verify_root`, 18-word
   `ixonAddrPair`).

---

## 6. Compiled `IxVM`, 19-shape aggregation, and Dynamic Linking — 2.25 pages

**6.1 Anatomy of single-source compiled `IxVM` (`IxCK → IxCCAiur → IxVM::verify_claim`).**
Explain how the unmodified-semantics certified kernel `IxCK` compiles directly
into a unified, production-grade `IxVM::verify_claim` circuit (8 flat Goldilocks
`Field` public inputs `d0..d7`, unit `()` output; zero Ixon address mutation via
Ixon §7 binary circuit metadata):
- **Single-source kernel refinements (all Mathlib-free, `IxCK`-verified):**
  1. Pure immutable `KeyTrie`/`FinalTrie` environment (`visibleBelow`, turning
     $O(N^2)$ scans into $O(\log N)$ lookups and keeping one shared `FinalTrie`
     pointer across declarations to unlock cross-declaration Aiur memoization).
  2. `PropWhen` + `BinderMeta.written` certified $\beta$-reduction without
     subject reduction (validating authenticated `BinderBlock`s once in
     `Infer`, skipping redundant re-annotation on 100% of binders).
  3. Native derivation (`checkNativeFast`) + channel-7 `KernelModeled` advice
     for mutual/nested inductives and modeled `.proj`, first-order monomorphic
     wiring (`NativeFast`/`CoreFast` eliminating higher-order `CheckerOps`
     closures), pure `evidenceLocal` (eliminating `Std.HashSet` circuit bloat),
     `SilentM` (`Unit`-error erasure), and compositional assumption-frontier
     checking (`checkDeclsFrom` + interleaved shard ordering).
  4. Open-term `Rebase` (`rebaseFvars`/`unrebaseFvars` + closed-subterm
     `depth := 0`, 51 axiom pins in `RebaseAudit`) + `FuelErase`, restoring
     global $O(\text{DAG})$ Formal Aiur trace memoization across binder depths.
  5. Certified primitive accelerations (`Nat`, `Int`, `String`/`Char`, `BitVec`)
     + fused authenticated `WitnessIO` (`IxonWire`, flat 8-word `DigestWords`,
     bottom-up DAG-preserving sharing conversion).

**6.2 Why compiled `IxVM` beats hand-written `IxVM` while retiring ~487k LOC of manual refinement.**
Include **Figure 3** (head-to-head architecture & proof-burden comparison:
Hand-Written `IxVM` [25k LOC circuit + **486.7k LOC** manual `IxVMRefinement`,
721k pre-PR#697] vs. Single-Source Compiled `IxVM` [`IxCK` + `IxCCAiur` +
**759 LOC** `IxCCAiur/IxVM/Soundness.lean` = **>640× reduction in per-circuit
proof burden**]).
- Present the exact soundness composition (`IxCCAiur/IxVM/Soundness.lean`):
  `aliasedTypedCert_ixvm_general_sound`, `verifyCheckCircuit_sound`,
  `verifyCheckEnvPure_sound`, `verifyEvalPure_sound`, `verifyBindingPure_sound`
  composing `CompiledCert` directly with `Ix.Kernel.Cached.AcceptsRef.{strongModel,
  no_proof_of_False}` — strictly within `{propext, Classical.choice, Quot.sound}`,
  0 `sorry`, replayed by `leanchecker`.
- Explain the **three compiler advantages** that allow compiled `IxVM` to beat
  hand-written `IxVM`'s MultiSTARK v6 FFT cost once `&D<d>` pointer boxing +
  `FuelErase` + `Rebase` match representation/memoization: (1) automatic
  hot/cold `SplitFastpath` outlining (hand-written `whnf_core`/`defeq`/`infer`
  pay cold-arm width on 100% of rows), (2) profile-guided `InitStd` grouping +
  quotient-aware `DegreeBudget` minimizing exact MultiSTARK v6 FFT
  (`rows × W1 × log H`), and (3) `DeadFieldErase` + `SilentM` + 1-column
  `< 2^56` small-`Nat` vs. hand-written `List<UInt64>` limbs.
- Include the tight hashing architecture note (2-rounds/row BLAKE3 vs.
  per-node hash-consing / Poseidon2, zero-overhead `derive_key`).

**6.3 19-shape recursive aggregation (`ix_aggr`), 108-role multi-toolchain bindings, and Dynamic Circuit Linking.**
- Orthogonal logical DAG sharding ($M$ conditional `CheckEnv` shards, `A7`
  canonical axiom merging) + intra-claim `VectorProof` trace sharding, driven
  by `crates/aggregate-controller`.
- **108-role schematic bindings (`25` blocks + `33` anchors + `15` ops + `29`
  eqns + `6` axioms, 77-group schedule, 26 address-pinned prelude roles across
  Lean `v4.0.0–v4.36.0`, 13-role literal class)** — single canonical home
  (**Table 2**).
- **19-shape `ix_aggr` (`Shapes 0–18`, plus `Shape 19` `aggr_eval_accel`):**
  Core certification shapes (`0–16`), Dynamic Circuit Linking (`17–18`:
  uniform 128-bit `SecurityEnvelopeOk`, Mode 2 unconditional discharge vs.
  Mode 3a explicit `LinkedCircuitEntry` isolation under fail-closed
  `ClaimPolicy`), and **certified `Claim.eval`** (`EvalSound.lean` companion +
  `Shape 19` accelerating ordinary `Claim.eval` via `IxCCAiur`-compiled
  18-word `ixonAddrPair` circuits authenticated via `accel_root` /
  `CompiledVkSound`, closing `forgedNatZeroCert`).

---

## 7. Certified native x86-64 compilation and proof-carrying binaries — 2.25 pages

**7.1 Zero-libc x86-64 lowering (`Fir → Own → Cfg → Lir/Opt → Xv/IRC → ELF64`).**
Concise, high-signal tour of `IxCC`'s native target (`IxCC/IxCC/`, 1,340 files,
425.7k LOC, **8,245+ exact axiom assertions**, 0 `sorry`, zero C/libc/GMP in
TCB, full-closure `KernelReplay` across 1,840 modules / 156,773 constants):
- **Ownership, inline RC, `@borrowed`, & FBIP (`Own → Cfg`):** 71-size-class
  general cell runtime (`Rt.Rc.Gen`, iterative $O(1)$-stack pointer-reversal
  `Gen.dec`), proved `Own.Plain.checkOwned` + total liveness, verified inline
  RC fast paths, interprocedural `@borrowed` calling convention, dynamic &
  statically-unique (`resetU`/`reuseU`) FBIP with `ScalarTail`, and raw 64-bit
  word registers on the RC route (`--rc auto`).
- **Certified contiguous arrays, strings, & pure-Lean `BigNat` (`Rt.Rc.Array`,
  `BigNat`):** Unified 3-word `header|size|cap` layout for boxed `Array α`,
  packed `ByteArray`/`String`, and `BigNat` limbs, with **12/12 `Src.ArrOp`s**
  proved end-to-end into `X86.ObjectEval.call` (`arr_object_call_sound`); plus
  bootstrap-compiled pure-Lean `IxCC.BigNat` (Karatsuba + Stage-2 Toom-3, Knuth
  Algorithm D + Möller–Granlund 2-by-1 division, Lehmer GCD — validated by
  157,911 Lean + 100,049 native diff checks; transparently stating the v0.5
  `--bignat` certified-RC scope boundary).
- **Validated LIR SSA optimizer (`--opt`), Chaitin–Briggs IRC (`14` GPRs), &
  x86-64 emission (`Lir → Xv → X86`):** Symbolic translation validation
  (`Lir/Opt`, 11.3k LOC: GVN/CSE, LICM, Granlund–Montgomery `div-magic`,
  store-to-load/DSE, composed via `Recheck.OptReplay`), untrusted
  Chaitin–Briggs IRC checked by `Xv.Validate` + exact minimal `Xv.Stacking`
  (with `rbp` reclaimed for 14 allocatable GPRs), 274-row unprivileged
  direct-control `X86.Op.rows` (71,132 hardware/`llvm-mc` checks), linearized
  `StreamK` (`OffsetTree`+`KeyBST`, `20.4×` kernel speedup), certified `rel8`
  relaxation + 16-byte NOP alignment, guard-page + seccomp standalone static
  ELF64 (`plain_exe_sound`, `Rc.plain_exe_sound`), and **Ring-0 SIP software
  isolation** (`admittedRing0Sip_multi_sip_frame` enabled by D20 zero indirect
  calls).

**7.2 Closing the native $\leftrightarrow$ ZK loop: proof-carrying binaries (`verifySoundShipped`) and `Groth16X86`.**
- **Self-contained `.ix.cert` mode `0x02` trailered ELF64:** Separates inner
  `coreHash = BLAKE3(zeroShdr(core))` from outer `envelopeHash =
  BLAKE3(shipped_elf)` (pinning proof bytes and protocol: BN254 PLONK,
  BLS12-381 PLONK/Groth16, or `IXAGGR2`).
- **Modular 3-claim proof-carrying compilation (`VerifySoundShipped.lean`):**
  Proves `verifySoundShippedMode02_sound` (both `.zero` and `.plainRc` →
  `Admits ∧ Tier1 ∧ Tier2 Kept ∧ LayoutIs ∧ coreHashOf ∧ envelopeHashOf ∧
  MetricsMatch` via **Link B** `TrailerProof` over shipped ELF bytes!). Because
  `verifySoundShipped` is pure algebraic Lean (zero `String`/`Json`, using
  `RcReplay.runRaw`), it compiles through `IxCCAiur` and links into `IxVM` via
  `Claim.eval`, yielding **Soundness Certificates** (`CheckEnv` + `verifySound`)
  and **Reproducible Production Certificates** (`CheckEnv` + `compile_produce` +
  `verifySound`) — so untrusted clients verify `ix verify-exe ./foo && ./foo`
  in milliseconds!
- **Dogfooding `IxCC` on Fermat's margin (`Groth16X86.lean`):** A 1,898-line
  0-import pure Lean 4 BN254 Groth16 prover & verifier (`9 × 29-bit` CIOS
  Montgomery limbs, Optimal Ate pairing, exact `G2` subgroup check) compiled by
  certified `IxCC` (`ixcc verify-exe` VERIFIED, zero Rust/Go/C/libc) into a
  **207–219 KB static x86-64 ELF** that live cross-verifies our Rust/EVM
  256-byte Fermat Margin Note proof in `40–50 ms`!

---

## 8. Zero-Go 3-endpoint compression, `CertiFRI`, and honest trust boundaries — 2.50 pages

**8.1 100% Zero-Go three-endpoint compression portfolio (`GO_COUNT = 0`).**
All Go/CGo/`tools/gnark` dependencies are eliminated. Pure annotated Lean 4
compression verifiers (`CompressWrapPure`, `KzgPackedPure`, `PairingPure`,
`AggregatePure` — zero `MultiStark`/`Aiur`/`IxCC`/`Mathlib` imports) compile
through `IxCCAiur` into Formal Aiur + native Rust/Ix-CUDA `plonk::native`
(KZG+BSB22 over **both BN254 and BLS12-381**) and Solidity exporters
(`PlonkVerifier.sol`, Prague EIP-2537 `Bls12381PlonkVerifier.sol`, and
`IxL3PlonkVerifier.sol` with in-Solidity BLAKE3 statement derivation + M8
EIP-150 gas-starvation & `returndatasize()` hardening):
1. **Endpoint 1 — Transparent Hash-Based Native $\mathbb{F}_{p^3}$ STARK
   (`--stark-128` & `--stark-128-zk`):** Zero curves, zero SRS, **128-bit
   classical** on 32B BLAKE3 (~85.3b BHT QROM; 48B XOF / BLAKE2b-512 PQ-128
   proved in `CertiFRI` as future wire upgrade). 1-circuit Plonkish / tiled
   STARK: **~394–399 KB (~4.0 ms pure-CPU verify) non-ZK** and **~453–457 KB
   (~3.8 ms pure-CPU verify) cryptographically ZK** (`v6-zk` 2× odd-coset
   blinding, $W_R=4$ randomizers, 16B BLAKE3-CTR leaf salts, formal HVZK).
2. **Endpoint 2 — Production On-Chain 128-Bit Classical `BLS12-381` (EIP-2537,
   Universal SRS):** Single-source `KzgPackedPure` + `PairingPure` (5×80-bit
   $\mathbb{F}_q$, inversion-free Bowe $[x^2]P = -\psi(P)$ subgroup check +
   3-torsion rejection, zero-inversion residue-witnessed final exp) →
   `plonk::native` + Ix-CUDA under universal **Filecoin `challenge_19`** SRS
   (disclosing ~113.6b Cheon $q$-SDH bound): **749 B** native / **1,184 B**
   Solidity / **~374k tx gas** on Prague EIP-2537 — **our production on-chain
   verifier**.
3. **Endpoint 3 — Opt-In Legacy Pre-Pectra `BN254` (~100-bit classical) +
   256-Byte Fermat Margin Note Demo:** Universal **Aztec Ignition** PLONK
   (**584–589 B** native / **864 B** Solidity / **~279–292k gas**, `ix compress
   --aiur-stages` in `3m 30s`, `4.8–5.0×` faster); plus pure-Rust (+ Ix-CUDA)
   dev-CRS **BN254 Groth16** (**256 B** uncompressed EVM / **128 B** compressed
   $< 261/262$ B Fermat Latin note; **`195,418` raw / `199,785` facade gas**,
   `1,269 B` runtime, cross-verified by `Groth16X86` ELF; explicitly framed as
   margin-size demonstration only — no Phase-2 ceremony planned).
- **Productive reuse:** Certified `ix_aggr` Shapes 9 & 15 discharge previously
  proven libraries before compression ($<0.9\%$ daily Mathlib re-proving).

**8.2 Mechanized assurance architecture (`CertiFRI`, `EndToEndChain`, & multi-model audits).**
Present all assurance layers with **strict audit honesty** matching `STATUS.md`:
1. **Certified Kernel, Compiler, & Compiled `IxVM`:** `IxCK` (`checkBytes`,
   7,100-const manifest) + `Ix.Cert` (`CompileCorrect`) + `IxCC` (`8,245+`
   fences, `KernelReplay` 1,840 mods / 156,773 consts) + `IxCCAiur`
   (`KernelReplay` 3,716 mods / 363,328 consts) + `IxCCAiur/IxVM/Soundness.lean`
   (`aliasedTypedCert_ixvm_general_sound`, `verifyCheckCircuit_sound` →
   `no_proof_of_False` in ZFC/`VSet`), plus `VerifySoundShipped` (Link B
   shipped-ELF transfer) and `Bridge V3` (`KeptExactX`).
2. **`CertiFRI` (`origin/main` @ `e815d47`, 85.1k LOC `Proofs/`, 152 files,
   `187/187` `leanchecker`):** Unconditional unique decoding **and**
   unconditional Johnson list decoding (`CurveListCA` over $\mathbb{F}_{p^3}$,
   zero proximity conjectures), multi-arity (2/4/8-ary) FRI (`compact400KBBalanced`
   / `ultraCompact400KBZk`), `GoldilocksExt3.starkModel`, `Tensor2DMCA`,
   tightened `c=3/2` incremental sponge, `MonolithicRom` single-oracle
   aggregation, and **formal `v6-zk` HVZK** (`PolyBlinding`, `SaltedMerkle`,
   `V6ZkHvzk`).
3. **Unified Compiled Compression Soundness (`IxCCAiur/Compression/`):**
   `Blake3KeyedSpec` (11 domains), `CompressionIntrinsicsProof`,
   `MultiStarkBridge` (`J-LOWER`), `CompressWrapSpec` (9.5k LOC),
   `KzgPairingSpec` (8.6k LOC), `AggregateSpec` (7.3k LOC, 19-shape →
   `Ix.Kernel.Model`), non-vacuous `Ix/Cert/AiurCompression` (`Consistency.lean`,
   9,210-const manifest), and **`EndToEndChain`** (5.1k LOC:
   `l3_ixcc_compiled_chain_sound_{bn254,bls12381}` + constructive
   `l3_ixcc_compiled_chain_consistent`).
4. **Defense-in-depth CI & multi-model red-team audits:** Six pinned
   `ClosureManifest`s, full-closure `Scripts/KernelReplay.lean`, runtime
   `scanLogical`, `SourceHygiene`, `CheckCiFilters`, dual `leanchecker` +
   `IxCK` self-check, negative mutation controls, and our **three independent
   multi-model red-team audits** (Claude Fable 5.2 119-finding crypto audit,
   Gemini 4 Neon sabotage audit, and deep Wave-2 native PLONK/Solidity/L3
   audit — closing all Critical/High findings incl. C-1..C-5, H-1..H-11,
   IX-3, and N-1..N-15; plus final delta re-audit on frozen `v0.5.0-rc1`,
   explicitly noting AI red-team hardening $\ne$ third-party human audit).

**8.3 Explicit trust boundary and remaining assumptions (Table 3: `tab:assurance`).**
Unified 7-layer TCB table naming exact mechanized theorems vs. explicit
boundaries and irreducible assumptions (zero hiding):
- *Foundational:* Lean meta-kernel binary (cross-checked by `leanchecker` +
  `IxCK` self-check), `{propext, Classical.choice, Quot.sound}`,
  `VSet.OmegaUniverses` / `OmegaInaccessibles` (`carneiro2019type`).
- *Cryptographic:* BLAKE3 collision/preimage resistance (32B deployed = 127.71b
  classical BCS / ~85.3b BHT QROM), ROM for Fiat–Shamir, and (Endpoints 2–3
  only) KZG AGM/$q$-SDH on Filecoin `challenge_19` / Aztec Ignition SRS,
  EIP-2537 / EVM pairing semantics, and Groth16 dev-SRS demo scope.
- *Explicit formalization & engineering boundaries (per `STATUS.md`):*
  1. Exact scope of `CertiFRI` theorems vs. deployed Rust verifier: `DynamicRom`
     uses unique-decoding STARK bounds (~106.8b/round at `(2,128,0,20)`);
     unconditional `CurveListCA` Johnson size hypotheses are not yet enforced
     on largest `IxVM` shards (`~2^46` vs. `2^36`); `CertiFRI`'s
     `Stark.verifyTensor` models the v5 transcript framing (`vk_digest` /
     extension tags verified at Rust/Lean differential layer).
  2. Inter-stage bridges in `EndToEndChain` (`VerifyRootEvalSound`,
     `AdmissibleInnerKey` on `RecursionSourceSound`, `NoBlockAssumedRef` on
     sharded composition, and Rust/CUDA prover + Solidity execution parity
     pinned by Foundry tests, `formal-aiur.keys`, and `CompiledCert`).
  3. Native `IxCC` boundaries: x86-64 hardware/Linux syscall spec (Sail
     agreement deferred) and `--bignat` certified-RC integration scope.

---

## 9. Evaluation — 3.50 pages

All headline tables pinned to the single frozen `v0.5.0-rc1` release commit and
uniform hardware (1×/4× RTX PRO 6000 Blackwell + 64-core Xeon).

**9.1 Corpus scale, 29-library safe completeness, and `IxCK` self-checking (Table 4).**
- *Panel A:* `Init+Std`, `Init+Std+Lean`, `Mathlib`, `Anthropic FLT` (exact
  constants & `.ixe` raw/`zstd` sizes), and 27 TruthMines libraries (29 total):
  99.995% `Init+Std` (`99,514/99,519`), 99.999% `Mathlib` (`669,789/669,794`,
  declining only the 5 compiler-trust constants), 100% safe coverage across all
  27 TruthMines libraries (full breakdown in Appendix D).
- *Panel B:* Certified host `IxCK/Kernel` checking + `IxCK` bootstrapping
  self-check (100% acceptance across `IxCK.Kernel.Audit.Roots` and compiled
  `IxVM` soundness roots).

**9.2 Compiled `IxVM` (`IxCCAiur`) vs. Hand-Written `IxVM` & Compiled Compression Verifiers (Table 5).**
- **Headline head-to-head ablation:** MultiSTARK v6 Exact FFT, Stage 1/2/Quotient
  FFT, active/total chips, S1 width/words, prove time, verify time, proof size,
  and proof-LOC ratio (**~759 LOC vs. ~486.7k LOC**) across `Contains`,
  `Reveal`, `Eval`, `Nat.add_comm`, and **full 153-shard `Init+Std`** stepping
  through the compiler optimization ladder:
  - Pre-Wave-1 (`31.47×`) → Wave-1 (`14.67×`) → Wave-2 (`NativeFast` +
    `PolyShapeInfer` + `FuelErase`) → Wave-3 (`&D<d>` pointer boxing + `ptrEq`)
    → Wave-4 (`SplitFastpath` + `Rebase` + profile-guided grouping → **`< 1.0×`
    beating hand-written `IxVM`!**).
- **Compiled vs. hand-written compression primitives:** `Blake3Block` (0-annot
  pure Lean beating hand-written `Aiur.Library.Blake3`: 547 vs. 819 max cols,
  `1.48 MB` vs. `1.82 MB`), `KzgAlgebraPure` (`-85.5%` S1 words via
  `--partial-eval --field-lower`), `MultiStarkV6Pure` (`VectorRom` `C6`: `1.86×`
  faster prove, `-48.4%` cells; 1-circuit `434 KB` / `4.11 ms` verify), and
  `PairingPure` (BN254 & BLS12-381 `outputs = 0` live PLONK-SCS & Foundry EVM).

**9.3 Whole-library GPU proving, 0%-Go 3-endpoint compression, & incremental reuse (Tables 6–7).**
- **Table 6 (`tab:gpu-proving`):** Whole-library $\mathbb{F}_{p^3}$ GPU proving
  and 19-shape recursive aggregation of `Init+Std`, `Mathlib`, and **Anthropic
  FLT** (plus Tier-1 TruthMines flagships: Sphere Packing, Carleson, PFR, 4CT,
  PNT+) on Blackwell GPUs — recording shards, wall time, peak VRAM/RSS, dated
  cloud cost, and pure-CPU verification time.
- **Table 7 (`tab:compression`):** Complete **0%-Go 3-endpoint comparison** on
  frozen `v0.5` roots (GPU/CPU prove time, peak VRAM/RSS, pure-CPU verify time,
  proof/envelope/Solidity bytes, live Foundry/EVM gas, setup, security):
  - *Endpoint 1:* `--stark-128` (~394–399 KB, ~4.0 ms) & `--stark-128-zk`
    (~453–457 KB, ~3.8 ms, formal HVZK), 3-tier CUDA spill.
  - *Endpoint 2:* **EIP-2537 BLS12-381** zero-Go `plonk::native` CUDA PLONK
    (Filecoin `challenge_19`: 749 B native / 1,184 B Sol / ~374k gas).
  - *Endpoint 3:* **BN254** zero-Go `plonk::native` CUDA PLONK (Aztec Ignition:
    584–589 B native / 864 B Sol / ~279–292k gas, `3m 30s` via `--aiur-stages`)
    + **256-byte Groth16 Fermat demo** (`199,785` EVM gas, cross-verified by
    `Groth16X86` 207 KB zero-libc ELF in `40–50 ms`).
  - Plus per-query consumer package breakdown & 5-day incremental Mathlib reuse
    via `ix_aggr` Shapes 9 & 15 ($<0.9\%$ daily re-proving).

**9.4 Certified native `IxCC` evaluation: K1–K5 / `BigNat` / `verifySoundShipped` (Table 8).**
- Regenerated 7-compiler x86-64 benchmark ladder (`IxCC` plain + `@`-mode
  annotated, `--opt`, IRC 14-GPR `rbp`, certified RC arrays `12/12`, `--bignat`)
  vs. **verified peers** (`CompCert` `ccomp -O2`, `CakeML`), **production
  functional compilers** (`leanc -O3` / `lean-clang` on identical Lean source,
  `OCaml 5` `ocamlopt`, `OxCaml` with explicitly labeled `local_`/unboxed mode
  twins on K2–K3), and **optimizing C/C++ ceilings** (`gcc -O2`, `clang -O2`,
  plus `libgmp`/`Zarith` on K5) under matched `Entry`/`Lifecycle` protocol
  boundaries (`IxCC/docs/benchmark-plan.md`):
  - *K1 (9 scalar)*, *K2 (5 list/closure, incl. sparse `casesOn` `597.5s → 0.10s`)*,
    *K3 (5 tree/FBIP + full RC/FBIP/`--opt`/IRC ablation)*, *K4 (contiguous
    arrays/bytes: `blake3` 4 MiB, `array-qsort` $10^6$ `UInt32`s)*, *K5 (6
    bootstrap-compiled `BigNat` benchmarks: `big-fib`, `factorial`, `pi-digits`,
    `big-mul`, `big-div`, `big-gcd`)*, plus `Groth16X86` (`207–219 KB` static
    ELF, `40–50 ms` verify), compile/recheck/`ixcc verify-exe` times, and
    `Ring0` SIP verification overhead. Full 27-fixture per-compiler raw timings,
    RSS, and binary sizes go in **Appendix C**.

**9.5 Dynamic Linking showcase (`verifySoundShipped` & statement-only `ElabClaim`) + Prior systems (Table 9).**
- **Showcase 1 — Proof-carrying native binaries:** Live end-to-end
  `verifySoundShipped` + `.ix.cert` mode `0x02` (`CheckEnv` + accelerated
  `Claim.eval(verifySoundShipped ...)` → self-contained trailered ELF verified
  by `ix verify-exe` in milliseconds, plus `Groth16X86` live cross-verification).
- **Showcase 2 — Closing the statement TCB via statement-only direct-Aiur
  `ElabClaim` (`E8 0B`):** Compact, crisp demonstration (keeping full
  `Ix.Frontend` details for Paper 2!) contrasting `IxVM`-interpreted elaboration
  (199.5 s / OOM at 448 GiB on 319 B `FrontendPair.ix`) vs. direct-Aiur
  statement elaboration (`270.5 ms` exec / `758 ms` prove / `128 ms` verify —
  $10^3\times$–$10^5\times$ win) and demonstrating a **statement-only
  direct-Aiur `ElabClaim` (`E8 0B`) for Anthropic FLT's human-readable Lean
  statement** linked via `ix_aggr` Dynamic Linking with zero impact on `IxVM`'s
  VK (explicitly stating the bounded statement-only scope).
- **Prior-system comparison:** Matched rows vs. `zkPi`, `con-ron` & Ixon-Rust
  on `SP1` / `ZisK` (`Nat.add_comm`, `Vector.extract_append`, `List.mergeSort`,
  Mathlib), and `con-leche`.

---

## 10. Limitations, companion `IxPL` roadmap, and conclusion — 1.00 page

**10.1 Limitations (concise, honest v0.5 alpha scope).**
- Non-logical code (`partial`/`unsafe`, 5 compiler-trust constants) remains
  outside the model-backed tier.
- Remaining formal/engineering TCB edges (§8.3): closing `CertiFRI` v6
  transcript & Johnson size-bound enforcement on largest shards, inter-stage
  extraction bridges, `--bignat` certified-RC integration, x86-64 Sail
  agreement, optional 48B XOF / BLAKE2b-512 PQ-128 wire upgrade, and third-party
  human cryptographic audit (beyond our multi-model AI red-team audits).
- Server-grade multi-GPU proving for whole-library Mathlib/FLT (mitigated for
  smaller machines via streaming sharding, cgroup-aware defaults, and CUDA/disk
  spill).

**10.2 Future work and companion `IxPL` paper ([outline_ixpl.md](outline_ixpl.md)).**
- **Companion *Ix Programming Language (`IxPL`)* paper:** Pure total
  `Ix.Frontend` (elaborator, Tarjan SCC, in-elaborator canonicalization,
  deterministic tactics, `ArgumentFLT`), commutative type-contract-preserving
  `IxVCS` merges, 4-tier `IxStore` + Iroh P2P decentralized build caching, the
  `Lane` multi-agent theorem-proving workbench, full surface metatheory of
  `open scoped Ix.Modes` (`IxCK/Resource`) and `open scoped Ix.Circuit`
  (`@[interned]`/`@[memo]` dual-backend attributes), and `IxOS` SIP systems.
- **Applications enabled by v0.5:** Trustless declaration-granular Lean build
  caches, competitive trustless binary caches (`K_prod` / `K_sound` over
  `.ix.cert` mode `0x02`), and mempool-private on-chain theorem bounties
  (`Check` + `Reveal` + `ElabClaim` on EIP-2537 BLS12-381 PLONK).

**10.3 Conclusion.**
Three crisp sentences uniting certified multi-target compilation (`IxCK` +
`IxCC` → `{Formal Aiur, x86-64}`), single-source compiled `IxVM` beating
hand-written `IxVM` while retiring ~487k LOC of manual refinement, and
whole-library Mathlib/FLT certificates spanning 0%-Go ~394–457 KB transparent
STARKs, 749 B EIP-2537 BLS12-381 universal-SRS PLONK, and a 256-byte Fermat
margin demo cross-verified on EVM and inside `IxCC`'s own static x86-64 binary.

---

## Appendices (outside main page budget)

- **Appendix A: Ixon `(0, 5)` Wire Format, §7 Binary Circuit Metadata, Claims, and Worked Example**
- **Appendix B: Mechanized Correctness & Theorem Inventories** (`IxCK`, `Ix.Cert`, `IxCC` 8,245+ fences, `IxCCGrounding` & Bridge V3 `KeptExactX`, `IxCCAiur` + `Compiled IxVM` `Soundness.lean`, `CertiFRI` 85.1k LOC + `v6-zk` HVZK, `EndToEndChain`, `VerifySoundShipped`, and all 6 `ClosureManifest`s)
- **Appendix C: Compiled-vs-Handwritten `IxVM` & Native `IxCC` Optimization Ablations** (full Wave 1–4 `InitStd` FFT decompositions, `K1–K5` / `BigNat` / FBIP / IRC / `--opt` tables, `X86.Op` 274-row hardware validation)
- **Appendix D: 29-Library Completeness Tables, Multi-Model Audit Summary, and Reproduction Commands**

---

## Figures and tables plan

| Item | Placement | Content |
|---|---|---|
| Figure 1 | Section 1.2 | Unified Ix architecture: `Ixon` + `IxCK` → `IxCC` branching at `Fir` into `IxCCAiur` (Compiled `IxVM`, Compiled Compression Verifiers, Dynamic Linking) & `IxCC → x86-64` (zero-libc ELF + `.ix.cert` mode `0x02` + `Groth16X86`), feeding 0%-Go 3-endpoint verification |
| Figure 2 | Section 4.1 | `IxCC` produce-and-recheck IR ladder (`Ixon → Src → SrcG → Lam → Anf → Fir`) + dual lowering to Formal Aiur & x86-64 with `IxCCGrounding` / Bridge V3 |
| Figure 3 | Section 6.2 | Hand-written `IxVM` (25k LOC + 486.7k LOC `IxVMRefinement`) vs. Single-Source Compiled `IxVM` (`IxCK` + `IxCCAiur` + 759 LOC `Soundness.lean`), plus 19-shape `ix_aggr` & Dynamic Circuit Linking flow |
| Table 1 | Section 2 | System comparison (`Lurk/Yatima`, `zkPi`, `SP1/ZisK`, `con-leche/con-ron`, `CompCert/CakeML`, **Ix**) |
| Table 2 | Section 6.3 | Multi-toolchain 108-role schematic bindings (`26` pinned prelude, `13`-role literal class) under one fixed VK pair |
| Table 3 | Section 8.3 | End-to-end 7-layer trust architecture & audit-aligned boundaries (`STATUS.md` parity) |
| Table 4 | Section 9.1 | Two-panel table: (A) Corpus scale, Ixon compression, & 29-library safe completeness; (B) Certified host `IxCK` checking & self-check |
| Table 5 | Section 9.2 | Head-to-head **Compiled `IxVM` vs. Hand-Written `IxVM`** FFT/prove/size/proof-LOC ablations (`Contains`, `Reveal`, `Eval`, `Init+Std` Waves 1–4) + compiled vs. hand-written compression verifiers |
| Table 6 | Section 9.3 | Whole-library $\mathbb{F}_{p^3}$ GPU proving & 19-shape aggregation (`Init+Std`, `Mathlib`, `Anthropic FLT`, Tier-1 TruthMines) |
| Table 7 | Section 9.3 | 0%-Go 3-endpoint compression comparison (EP1 `--stark-128`/`-zk`, EP2 BLS12-381 EIP-2537 PLONK, EP3 BN254 PLONK + 256 B Groth16 EVM & `Groth16X86` ELF) + 5-day Mathlib reuse |
| Table 8 | Section 9.4 | Certified native `IxCC` K1–K5 / `BigNat` / `Groth16X86` / `verifySoundShipped` benchmark ladder vs. CompCert, CakeML, `leanc -O3`, OCaml 5, OxCaml, `gcc -O2`, `clang -O2` (+GMP on K5) |
| Table 9 | Section 9.5 | Dynamic Linking showcase (`verifySoundShipped` proof-carrying binaries + statement-only direct-Aiur FLT `ElabClaim` `E8 0B`) & matched prior-system comparison (`zkPi`, `SP1`/`ZisK` `con-ron`, `con-leche`) |

---

## Authoritative codebase map (inspected 2026-11-29)

| Topic | Authoritative source paths |
|---|---|
| Ixon `(0, 5)`, `TagN`, sharing, & §7 circuit metadata | `origin/jcb/ixcc` (`ff011e3e4`) & `jcb/ixcc-ixvm`: `IxCK/Ixon/{Types,Codec,Types/Modes}.lean`, `IxCK/Ixon/Verify/TagN.lean`, `IxSharingVerify/` (276 roots), `Ix/Ixon.lean`, `Ix/Ixon/CircuitMeta.lean` (`TagN(4, 0xE, 24)`), `crates/ixon/` |
| Certified host kernel `IxCK` & `Ix.Cert` | `ff011e3e4` & `jcb/ixcc-ixvm`: `IxCK/Kernel/` (668 files, 302.4k LOC; `MainTheorem`, `Denotes`, `LevelGeran`, `Roles`, `Admission/ClosureManifest`, `Checker/{CoreFast,NativeFast,TrieCheck,Rebase}`), `Models/SetTheory/`, `Ix/Cert/{CompileCorrectProof,ClosureManifest}.lean` |
| `IxCC` native compiler, `BigNat`, `IxCCGrounding`, & `VerifySoundShipped` | `ff011e3e4` & `jcb/ixcc-next` (`9f3395777` + Wave 3): `IxCC/IxCC/` (1,340 files, 425.7k LOC, `8,245` fences: `Src`, `Lam`, `Anf`, `Fir`, `Own`, `Cfg`, `Rt/Rc/Array`, `BigNat`, `Lir/Opt`, `Xv`, `X86`, `Exe`, `Recheck`, `Ring0`, `VerifySound`), `IxCC/IxCCGrounding/` (59 files, 31.7k LOC), `IxCC/IxCCCorrect/` (37 files, 13.0k LOC: `VerifySoundShipped`, `Trailer`), `IxCCArgument/AlignedRead.lean` (Bridge V3) |
| Formal Aiur & `IxCCAiur` (3-field ZK backend + Compiled `IxVM`) | `ff011e3e4` & `jcb/ixcc-ixvm`: `Aiur/Aiur/` (551 files, 139.5k LOC: `Depth`, `Grouping`, `DegreeBudget`, `Split`, `Vectorize`, `Tiling/*`, `Plonk/*`, `MultiStarkBridge`), `IxCCAiur/IxCCAiur/` (68 files, 154.7k LOC: `TypedLower`, `TypedBackward`, `PolyShapeInfer`, `FuelErase`, `DeadFieldErase`, `BigNatLower`, `InlineFuse`, `PartialEval`, `FieldLower`, `GuessLower`, `SplitFastpath`, `Blake3KeyedSpec`, `WitnessIO`, `CompressionIntrinsicsProof`, `CompiledCert`, `EvalAbi`, `IxVM/{Wire,IxonWire,ClaimVerify,Entry,Schedule,Soundness,Fixtures}`), `crates/aiur/`, `crates/aiur-codegen/`, `crates/aiur-tracegen/` |
| `CertiFRI` & 19-shape `ix_aggr` & Dynamic Linking | `argumentcomputer/CertiFRI` `origin/main` (`e815d47`, 85.1k LOC `Proofs/`, 152 files, `187/187` `leanchecker`); `ff011e3e4`: `MultiStark/`, `Ix/Cert/{MultiStark,MultiStarkRefinement,Aggr}/`, `Ix/DynamicLink/`, `IxVMRefinement/Endpoint/EvalSound.lean`, `crates/aggregate-controller/`, `crates/ix-prover/` |
| 0%-Go 3-Endpoint Compression & EVM verifiers | `ff011e3e4` (`GO_COUNT = 0`): `IxCCAiur/Compression/{StarkWire,CompressWrapPure,CompressWrapSpec,KzgWire,KzgPackedPure,PairingPure,KzgPairingSpec,AggregatePure,AggregateSpec,EndToEndChain,Groth16X86}.lean`, `Ix/Cert/{Compression,AiurCompression}/`, `crates/stark-shrinker/`, `crates/proof-compression/src/aiur_backend/{plonk/native,groth16,l3_verifier}`, `contracts/{plonk,groth16}/` |
| Statement-only `ElabClaim` | `origin/ap/frontend-aiur-benchmark` (`2a1f1b8b1`) + `jcb/ix-frontend` (`7e2f2e778`) ported at tag `0xE8 0x0B` (variant 19) |
| Audits & Supply-Chain Pins | `tools/formal-aiur.keys`, 6 `Tests/Fixtures/*-closure-manifest.txt`, `Scripts/{KernelReplay,SourceHygiene,CheckCiFilters,CheckFormal}.lean`, `ix-crypto-audit/recheck/STATUS.md`, `sabotage_audit_report.md`, `native_plonk_crypto_audit.md` |

---

## Pre-Release Implementation & Evidence Checklist (v0.5.0-alpha)

Drafting gates in [paper.tex](paper.tex) stay visible until their checklist
items pass on pinned `v0.5.0-alpha` artifacts.

### Workstream 1 — Land PR #694, Wave 3, & Compiled `IxVM` Beat-Handwritten Gate (`§§4–6`)
- [x] **Merged on `main` / `CertiFRI` `main`:** PR #691 (`b37269f17`), PR #697 (`5cb576130`), `CertiFRI` `e815d47` (absorbing `multi-stark` + CUDA spill, unconditional `CurveListCA` Johnson, multi-arity FRI, `Fp^3` `StarkModel`, formal `v6-zk` HVZK).
- [x] **Landed on `origin/jcb/ixcc` (`ff011e3e4`) & `jcb/ixcc-next` (`9f3395777`):** 0% Go `plonk::native` (BN254 & BLS12-381) + `groth16` + `Groth16X86`, all 11 formal tracks (`T1–T5.3`, `EndToEndChain`), `EvalSound`, `VerifySoundShipped` + `.ix.cert` mode `0x02` (`W3-B`), and 3 remediated multi-model audits.
- [ ] **Clear 3 failing CI checks on PR #694 (`ff011e3e4`) + finish & merge Wave 3 (`W3-A` `KeptExactX`, `W3-C` RC arrays 12/12, `W3-D` `--opt` replay + `rbp`, `W3-E` `PolyShape`/`RootCheckExt`) → merge PR #694 to `main`.**
- [ ] **[HARD FREEZE GATE] Compiled `IxVM` (`jcb/ixcc-ixvm`) beats hand-written `IxVM`:** Finish Wave 2 (`153/153` `InitStd` live FFT) → Wave 3 (`&D<d>` pointer boxing + O(1) `ptrEq`) → Wave 4 (`SplitFastpath` + `Rebase` + profile-guided grouping) to achieve **`< 1.0×` MultiSTARK v6 FFT vs. hand-written `IxVM`** across `Init+Std`, pass full Mathlib/29-library completeness, audit `IxCCAiur.IxVM` + `CoreFast`/`NativeFast`/`TrieCheck`, and land unhashed Ixon §7 binary circuit metadata (`TagN(4, 0xE, 24)`).
- [ ] **Land `ix_aggr` Shape 19 (`aggr_eval_accel` + `accel_root` fixing `forgedNatZeroCert`) & lift `.eval` CLI gate** so proof-carrying binaries (`verifySoundShipped`) and `ElabClaim` compose cleanly under ordinary `Claim.eval`.

### Workstream 2 — 2-Byte `(0, 5)` Versioning, Zero-Go VK Freeze, & External-User Readiness (`§§3, 8`)
- [ ] **Implement true 2-byte `(major: u8, minor: u8)` = `(0, 5)` wire versioning** across Ixon headers, `IxCK/Kernel/Roles.lean`, `IxVM`, and `ix_aggr`; reconcile `verifying-keys/0.5/` vs. `0.6/`, `Cargo.toml`, and `flake.nix`.
- [ ] **Upgrade Lean host toolchain to `v4.36.0` (LOCKED pre-freeze):** Bump `CertiFRI`, `LSpec`, `Blake3.lean`, `lean4-nix`, `lean4-cli`, `batteries`, `mathlib4`, and all `lean-toolchain` files to `v4.36.0`; make the 5 removed `v4.35+` compiler-trust roles optional in `PinGen.lean`/`AllBound`/`Regenerate.lean` while preserving rejection of spoofed axioms; promote `Decidable`-as-structure `decCases` into `Certs.lean`; and extend `Tests/AggrToolchains.lean` across `v4.29.0–v4.36.0`.
- [ ] **Freeze ALL `v0.5` verifying keys & Solidity contracts:** Regenerate and commit frozen `0.5` keys for Compiled `IxVM`, 19-shape `ix_aggr`, Endpoint 1 STARK, **EIP-2537 BLS12-381 universal-SRS PLONK** (`Bls12381PlonkVerifier.sol`), and **BN254 universal-SRS PLONK** (`PlonkVerifier.sol`, closing `M-5` & `IX-10`); wire Foundry CI for Rust-exported Solidity (`M-7`/`N-16`) and remove dead `cuda/plonk/plonk.cu`.
- [ ] **Fix remaining external-user showstoppers:** `Ix/Cli/FormalAiur.lean:71` `repoRoot` standalone crash; `crates/record-pool/src/host.rs:4` cgroup/MemAvailable OOM guardrails + `prover-resource-defaults` Steps 1–3; merge `scripts/` → `Scripts/` & delete stray `'rfl⟩\nnew6a = '`; add root `LICENSE-MIT`/`LICENSE-APACHE` to `argumentcomputer/CertiFRI`; scrub GPL/LGPL/UNLICENSED TruthMines entries; CLI cleanup & `SECURITY.md`/`CHANGELOG.md`/`NOTICE`.
- [ ] **Statement-only direct-Aiur FLT `ElabClaim` (`E8 0B`, variant 19):** Wire Ixon serialization + `(sourceAddr, a_T)` commitment and compose via Dynamic Linking for Table 9.

### Workstream 3 — Frozen `v0.5.0-rc1` Delta Audit, Production Benchmarks, & Paper Freeze (`§9`)
- [ ] **Tag `v0.5.0-rc1` & run targeted delta red-team audit** (covering post-`ebf6d4b39` Wave 3 + Compiled `IxVM` + Shape 19 + frozen VKs; 0 Critical / 0 High gate) and publish `audits/v0.5-alpha/`.
- [ ] **Run single frozen-RC benchmark sweep** populating Tables 4–9:
  1. 29-library completeness + `IxCK` self-check;
  2. Head-to-head Compiled `IxVM` vs. Hand-Written `IxVM` (`Contains`, `Reveal`, `Eval`, full `Init+Std` Wave 1–4 FFT trajectory) + compiled vs. hand-written compression verifiers;
  3. Whole-library GPU proving (**Mathlib**, **Anthropic FLT**, Tier-1 TruthMines) + 0%-Go 3-endpoint compression (EP1 STARK `v6`/`v6-zk`, EP2 **BLS12-381 EIP-2537 PLONK**, EP3 **BN254 PLONK** + 256 B Groth16 EVM & `Groth16X86` ELF) + 5-day Mathlib reuse;
  4. Regenerated 7-compiler x86-64 K1–K5 / `BigNat` suite (`IxCC` vs. `CompCert`, `CakeML`, `leanc -O3`, `OCaml 5`, `OxCaml`, `gcc -O2`, `clang -O2` + GMP) plus `verifySoundShipped` & `Groth16X86` (rung summary in Table 8, full 27-fixture breakdown & ablations in Appendix C);
  5. Dynamic Linking showcase (`verifySoundShipped` `.ix.cert` mode `0x02` + statement-only FLT `ElabClaim`) + matched `zkPi`/`SP1`/`ZisK`/`con-ron`/`con-leche` rows.
- [ ] **Draft & freeze [paper.tex](paper.tex), [references.bib](references.bib), and [literature.md](literature.md)** (Figures 1–3, Tables 1–9, strict audit-honesty scrub, zero remaining `[TODO]` gates).
- [ ] **Launch polish:** Replace stale Lurk `docs.argument.xyz`, GitHub Release `v0.5.0-alpha` (`SHA256SUMS`, SLSA, Linux + optional `darwin-arm64` verifier), Etherscan-verified EIP-2537 BLS12-381 PLONK FLT proof, blog post, and Bluesky `@argument.xyz` / HN / Lean Zulip / `ethresear.ch`.
