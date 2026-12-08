# CertiFRI: Machine-Checked Classical and Post-Quantum Soundness for a Deployed Multi-Arity STARK Verifier
*Unconditional Johnson-Bound Byte-ROM, Standard-QRO Compressed Oracles, Hiding HVZK, and Constructive Negative Controls in Lean 4*

- **Authors:** J.C. Burnham, G.A. Barreto, A.L. Paulino, S.B. Burnham *(Argument Computer Corporation)*
- **Document Role:** Standalone cryptography and formal-verification companion paper to the flagship *Ix* systems paper (*Ix: But It Does Fit in the Margin!*).
- **Artifact Scale & Verification Hygiene:** `29,514+` kernel-checked theorems audited across the compiled `CertiFri`, `CertiFriP3`, and `CertiFriProofs` Lean 4 kernel environment (`1,089` Lean files, `561,502` LOC, `13,422` top-level `theorem`/`lemma` declarations). Zero `sorry`, zero custom axioms beyond Lean's three standard axioms `[propext, Classical.choice, Quot.sound]` (verified with a live canary axiom-dependency traversal), zero `native_decide`, zero `implemented_by`, and zero `maxHeartbeats` or `synthInstance.max*` overrides. Mathlib is strictly confined to `Proofs/`; the executable verifier (`CertiFri/`) depends only on core Lean 4.

---

## 1. Title & Subtitle

**Title:**
> **CertiFRI: Machine-Checked Classical and Post-Quantum Soundness for a Deployed Multi-Arity STARK Verifier**

**Subtitle:**
> *Unconditional Johnson-Bound Byte-ROM, Standard-QRO Compressed Oracles, Hiding HVZK, and Constructive Negative Controls in Lean 4*

---

## 2. arXiv-Ready Abstract

*(Pure ASCII, single-`$` MathJax only, zero internal milestones or codenames, exact length verified below `1,920` characters.)*

```text
Deployed STARK verifiers routinely claim 100-128-bit security and post-quantum
resilience while resting on unproven proximity conjectures beyond the Johnson
bound, unverified Fiat-Shamir transcripts, and informal security estimates.
Subtle bugs in batching, domain separation, or Merkle-opening serialization
can silently break soundness or zero-knowledge.

We present CertiFRI, a machine-checked Lean 4 verification (29,514+ theorems,
zero sorry, strictly on Lean's three standard axioms, zero heartbeat overrides)
of a deployed tensor-batched, multi-arity (2/4/8-ary) FRI and multivariate
LogUp multi-STARK verifier over cubic Goldilocks
$\mathbb{F}_{p^3} = \mathbb{F}_p[X]/(X^3-X-1)$ with 32-byte keyed BLAKE3.
Using unconditional Johnson-bound list decoding (zero proximity conjectures)
and mandatory Stage-1 trace pinning, CertiFRI proves 133-bit round-by-round IOP
soundness and lifts it to classical byte-ROM soundness up to the 127.71-bit
ideal-sponge ceiling.

CertiFRI delivers the first mechanized post-quantum standard-QRO soundness
proof for a deployed zkVM STARK verifier. Formalizing Zhandry's
compressed-oracle equivalence with a concrete finite sponge-database bridge, we
eliminate abstract oracle-bridge hypotheses and prove 64.0-bit concrete
($\approx$61.7-bit full-capacity) ideal-sponge QROM soundness across inner
batch proofs, pre-adversary honest classical keygen, and single-shard
transparent and hiding outer proofs. Separately, we prove algebraic and ROM
interactive HVZK for odd-coset hiding PCS. Finally, constructive negative
controls proved in Lean pin exact classical (127.71-bit) and quantum (84.0-bit
BHT, 83.0-bit CMS19, $<100$-bit $\mathbb{F}_{p^3}$) ceilings, mathematically
forcing next-generation Protocol v7 ($\mathbb{F}_{p^5} = \mathbb{F}_p[X]/(X^5-3)$
and 64-byte BLAKE2b-512) toward $\approx$256-bit ROM and $\approx$128-bit QROM.
```

- **Verified Abstract Metrics:** `1,873` characters (raw with line wraps / paragraph breaks; `1,871` single-line collapsed; `47` characters under the `1,920`-character arXiv cap), `0` non-ASCII bytes, `0` `$$` displays, `14` balanced single-`$` MathJax delimiters.

---

## 3. Target Venues & Positioning

### 3.1 Primary Target Venues

`CertiFRI` is designed as a landmark paper standing directly in the lineage of Ben-Sasson et al. (FRI / STARKs / Proximity Gaps, FOCS 2020), Ben-Sasson–Chiesa–Spooner (BCS, TCC 2016), Zhandry (Compressed Oracles, CRYPTO 2019), and Chiesa–Manohar–Spooner (CMS19 QROM Succinct Arguments, TCC 2019):

1. **CRYPTO / EUROCRYPT (Primary — Cryptographic Foundations & Provable Security):**
   - Delivers the first mechanized **standard-QRO** post-quantum soundness proof for a deployed zkVM STARK verifier—closing the gap between Zhandry's compressed-oracle framework and a concrete multi-arity, multi-circuit STARK protocol with pre-adversary honest classical keygen and hiding outer proofs.
   - Resolves the multi-shard Johnson-regime LogUp lookup-balance barrier unconditionally via mandatory Stage-1 trace pinning and proves both algebraic/ROM interactive HVZK and adaptive whole-proof ROM privacy for odd-coset hiding PCS.
   - Establishes a disciplined methodology of **constructive negative controls** inside the proof assistant to pin exact classical (`127.71`-bit) and quantum (`84.0`-bit BHT / `83.0`-bit CMS19 / `<100`-bit $\mathbb{F}_{p^3}$) ceilings, mathematically forcing Protocol `v7` ($\mathbb{F}_{p^5} = \mathbb{F}_p[X]/(X^5-3)$ + 64-byte RFC 7693 `BLAKE2b-512`).
2. **TCC (Primary — Theory of Cryptography & Formalized QROM/IOP Reductions):**
   - Directly mechanizes and extends the BCS (TCC 2016) and CMS19 (TCC 2019) Fiat–Shamir compilation chain in Lean 4: exact Zhandry Lemma 5 equivalence via global coordinate-wise decompression unitaries (`decompAll`), concrete finite `SpongeDbBridge` instantiation with automatic `CompInDomain` discharge (eliminating all abstract oracle-bridge axioms), and two-stage pre-adversary classical keygen QROM lifting.
3. **IEEE S&P / ACM CCS (Primary — Applied Cryptography, Formal Verification & Deployed Security):**
   - Closes the real-world gap between idealized IOP proofs and shipped verifier bytes: formalizes exact finite-field machine arithmetic (Goldilocks $\mathbb{F}_p$, $\mathbb{F}_{p^2}$, $\mathbb{F}_{p^3}$, $\mathbb{F}_{p^5}$, BabyBear $\mathbb{F}_{p^4}$, BN254 $\mathbb{F}_r$), keyed 11-domain BLAKE3 transcripts, pruned Merkle openings, tensor batching, multi-arity (2/4/8-ary) folding schedules, and compact byte decoders differentially validated against a deployed Rust/CUDA prover (`multi-stark` / Plonky3 lineage).
   - Demonstrates large-scale formal-verification engineering discipline (`29,514+` kernel-checked theorems, zero `sorry`, zero `native_decide`, zero `maxHeartbeats` overrides, zero-Mathlib executable verifier core).

### 3.2 Comparative Positioning Against Prior Work

| System / Paper | Artifact Scope & Executable Binding | Proximity-Gap Basis | Byte-Level Fiat–Shamir & Transcripts | Multi-Circuit LogUp & Multi-Arity FRI | Post-Quantum Standard-QRO | Hiding Zero-Knowledge (HVZK / Privacy) | Constructive Negative Controls |
|---|---|---|---|---|---|---|---|
| **ArkLib** (Verified-zkEVM, Lean 4) | Modular Lean 4 framework for abstract IOP & oracle-reduction specs (not bound to a deployed GPU zkVM verifier) | Abstract IOP/FRI proximity frameworks (developing unconditional & parameterized components) | Abstract Fiat–Shamir / oracle-reduction interfaces; no deployed byte-level verifier | Modular IOP building blocks; no deployed multi-arity tensor-batched LogUp multi-STARK | Classical ROM / IOP focus; no deployed standard-QRO compressed-oracle STARK proof | Abstract ZK interfaces; no deployed odd-coset hiding STARK HVZK | None |
| **Garreta et al.** (ePrint 2025/1993, Lean 4) | Formalization of abstract FRI round-by-round (RBR) soundness in Lean 4 | Formalizes FRI proximity-gap / RBR analysis in Lean 4 | Interactive IOP RBR level; no Fiat–Shamir byte-level STARK verifier or Merkle serialization | FRI protocol only; no multi-circuit multivariate LogUp or multi-arity outer STARK | Classical IOP RBR only (no QROM / compressed oracle) | None (non-hiding FRI) | None |
| **Marmsoler** (Isabelle/HOL, arXiv:2608.01965) | Abstract STARK soundness specification in Isabelle/HOL | Abstract Reed–Solomon / FRI soundness assumptions | Abstract classical model; not bound to a deployed binary/byte verifier | Single abstract STARK model; no deployed multi-arity (2/4/8-ary) tensor-batched LogUp | Classical only (no QROM) | None | None |
| **`soundcalc`** (Ethereum Foundation) | Interactive Python security calculator for FRI/STARK parameter exploration (unverified numerical tool) | Evaluates both Johnson-bound and conjectured beyond-Johnson formulas | Models transcript parameters numerically; no link to executable verifier code | Parameterizes common STARK/FRI configurations numerically | Heuristic classical/PQ parameter formulas; no mechanized QROM reduction | None | Parameter alerts only (no machine-checked impossibility proofs) |
| **Unverified STARK Stacks** (Plonky3, Stone/Stwo, Winterfell, RISC Zero, SP1 / ZisK) | Deployed high-throughput provers & verifiers (e.g., SP1 Hypercube verifies RISC-V ISA chips in Lean 4, not the FRI/STARK protocol) | Typically rely on unproven beyond-Johnson proximity conjectures for 100–128-bit claims | Unverified Rust/C++ transcripts, domain tags, and Merkle codecs (historical bug surface) | Production multi-arity / LogUp implementations without end-to-end mechanized soundness | Informal hash-based PQ claims; no mechanized QROM soundness proof | Ad-hoc polynomial blinding / leaf salting without mechanized HVZK proofs | None |
| **`CertiFRI` (This Paper, Lean 4)** | **Deployed executable Lean 4 verifier** (`CertiFri/` zero-Mathlib core, differentially tested vs. Rust/CUDA `multi-stark` / Plonky3) | **100% unconditional Johnson-bound** `CurveListCA` + Tier-2 tensor/multi-arity CA (zero proximity conjectures) | **Keyed classical byte-ROM** verifier soundness (11 BLAKE3 domains, pruned Merkle paths, compact byte decoders, `c=3/2` sponge) | **Tensor-batched, 2/4/8-ary FRI + Stage-1 pinned multivariate LogUp** multi-circuit STARKs (`133`-bit RBR / `127.71`-bit ROM) | **First mechanized standard-QRO** via Zhandry Lemma 5 + concrete finite `SpongeDbBridge` (`64.0`-bit concrete / `~61.7`-bit full-cap, incl. keygen & hiding outer) | **Mechanized algebraic & ROM interactive HVZK** + adaptive whole-proof ROM privacy (odd-coset $7\cdot H$, $W_R=4$, salted Merkle) | **Proved in Lean:** `127.71`-bit classical, `84.0`-bit BHT / `83.0`-bit CMS19, `<100`-bit $\mathbb{F}_{p^3}$ -> forces Protocol `v7` ($\mathbb{F}_{p^5}$ + BLAKE2b-512) |

### 3.3 Key Differentiators to Emphasize to Referees

1. **Zero Proximity Conjectures — Everywhere:** Unlike production STARK deployments (and many theoretical analyses) that rely on unproven correlated-agreement conjectures up to the capacity bound $1 - \rho$, every classical and quantum theorem in `CertiFRI` is proved unconditionally inside the Johnson bound ($1 - \sqrt{\rho}$), clearing `133`-bit RBR without a single Reed–Solomon axiom.
2. **Concrete Standard-QRO Without Abstract Bridge Axioms:** Formalizing Zhandry's compressed-oracle equivalence is only half the battle for a real STARK verifier. `CertiFRI` constructs the concrete finite query domain (`BoundedSpongeQuery`), answer space (`ConcreteSpongeAns`), reversible XOR/additive quantum-oracle permutation (`concreteOpY`), and automatic `CompInDomain` discharge—plus a two-stage pre-adversary honest classical keygen reduction—removing every abstract oracle-bridge hypothesis from the final theorems.
3. **Executable Byte-Level Verifier, Not Just an IOP Diagram:** `CertiFRI` proves soundness for the actual executable Lean 4 verifier over proved machine-word field arithmetic ($\mathbb{F}_p$, $\mathbb{F}_{p^3}$, $\mathbb{F}_{p^5}$), pruned Merkle authentication paths, tensor-batched openings, variable multi-arity folding schedules, and serialized byte inputs—with zero Mathlib in the verifier TCB.
4. **Honest Boundaries & Constructive Negative Controls:** Rather than advertising an unsubstantiated "128-bit post-quantum" label on a 32-byte hash and 192-bit extension field, `CertiFRI` proves negative-control theorems inside Lean pinpointing the exact classical (`127.71`-bit) and quantum (`84.0`-bit BHT, `83.0`-bit CMS19, `<100`-bit $\mathbb{F}_{p^3}$) ceilings, while cleanly disclosing its ideal-sponge QRO and Lean-model HVZK boundaries and presenting the mechanized foundations of Protocol `v7` ($\mathbb{F}_{p^5} = \mathbb{F}_p[X]/(X^5-3)$ + 64-byte `BLAKE2b-512`).

---

## 4. Scope Boundary vs. Flagship `Ix` Paper

To keep both manuscripts self-contained, sharp, and non-overlapping, **`CertiFRI`** owns the complete cryptographic protocol, coding theory, ROM/QROM reductions, hiding zero-knowledge proofs, constructive negative controls, and verifier formalization in full mathematical depth, whereas the flagship **`Ix`** paper (*Ix: But It Does Fit in the Margin!*) consumes `CertiFRI`'s audited headline theorems as a black-box cryptographic foundation for argument-carrying code and zkVM compilation. (Programming-language ergonomics—`Ix.Frontend`, `IxVCS`, `IxStore`, `Lane`, and `Ix.Modes`—reside separately in the `IxPL` companion paper.)

| Dimension | Owned in Full Depth by `CertiFRI` (This Paper) | Summarized & Cited by Flagship `Ix` Paper | Owned Exclusively by Flagship `Ix` Paper |
|---|---|---|---|
| **Reed–Solomon & FRI Coding Theory** | Full unconditional Johnson-bound `CurveListCA` proofs over $\mathbb{F}_{p^3}$ and $\mathbb{F}_{p^5}$, Tier-2 batched-line & tensor-2D correlated agreement, iterated binary-to-$2^a$-ary folding equivalence (`2/4/8`-ary schedules), and sharp `133`-bit RBR bounds (`261`-bit for Protocol `v7`). | Cites `CertiFRI`'s `133`-bit RBR and unconditional Johnson guarantee in the proving-stack overview and security budget table. | — |
| **Multi-Circuit STARK & LogUp** | Stage-1 trace pinning eliminating multi-shard Johnson blowup, multivariate LogUp integer balance (`IntBalancedBy`), vectorized read-only memory validity, `MEMSEG` trace sharding semantics, and pruned Merkle opening refinement. | Summarizes how `IxVM` instantiates multi-circuit AIRs, vectorized ROM, and sharded traces over `CertiFRI`. | `Aiur` zkDSL semantics, `Depth` call-graph acyclicity, row-level `Aiur -> MultiStark` lowering bridge, and `IxVM` circuit architecture. |
| **Classical Byte-ROM Soundness** | Executable-to-model verifier refinement, incremental sponge chaining (`c = 3/2`), keyed 11-domain BLAKE3 transcript injectivity, compact single-shard byte-level decoders, fixed-key binding, and `127.71`-bit classical byte-ROM ceiling theorems. | Composes `CertiFRI`'s keyed byte-ROM theorems into `CompiledIxVM` (`123–124`-bit `VSet` `no-False`) and `OuterCompiled` (`124`-bit). | `IxCK` $\mathsf{ZFC}$ + $\omega$-inaccessible set model (`VSet`), `IxCC` grounding (`KeptExactX`), and `CompiledDriverBridge`. |
| **Post-Quantum Standard-QRO Soundness** | Complete Lean 4 formalization of Zhandry Lemma 5 (`stdQro_eq_compressedOracle_advProb_co`, `decompAll`), concrete finite `SpongeDbBridge` & `CompInDomain` discharge, two-stage pre-adversary honest classical keygen reduction, and `64.0`-bit concrete / `~61.7`-bit full-capacity theorems across inner batch and single-shard transparent & hiding outer proofs. | Summarizes `64.0`-bit / `~61.7`-bit standard-QRO security in the security budget and cites `CertiFRI` for the compressed-oracle proof architecture. | Downstream integration into the flagship `Ix` end-to-end security audit and release manifest. |
| **Zero-Knowledge (Hiding PCS & HVZK)** | Odd-coset ($7 \cdot H$) $2\times$ polynomial blinding, $W_R=4$ tensor randomizer span bounds, masked LogUp accumulators, telescoping quotient slicing, salted Merkle leaf ROM indistinguishability, exact zero-TV algebraic HVZK, ROM interactive HVZK, and whole-proof adaptive ROM privacy after fixed-trace keygen. | States the privacy boundary between succinct non-ZK shards and hiding `--stark-zk` outer proofs, citing `CertiFRI`'s HVZK theorems. | `Ix` claim-level witness omission, blinded `Reveal` commitments, and consumer acceptance policy. |
| **Constructive Negative Controls & Protocol `v7`** | Proved Lean negative controls (`127.71`-bit classical, `84.0`-bit BHT, `83.0`-bit CMS19, `<100`-bit $\mathbb{F}_{p^3}$), positive headroom at 64b (`2^{-57}`), RFC 7693 `BLAKE2b-512` 15-domain separation, canonical 40-byte $\mathbb{F}_{p^5} = \mathbb{F}_p[X]/(X^5-3)$ serialization, transcript injectivity, and $\mathbb{F}_{p^5}$ Johnson RBR + QROM bridge toward `~256`-bit ROM / `~128`-bit QROM. | Summarizes the ceilings and cites Protocol `v7` in Future Work alongside Akita lattice PCS for next-generation `<100 kB` proofs. | Akita Module-SIS lattice PCS integration and long-term `Ix` roadmap. |
| **Executable Verifier, Prover & Systems Stack** | Zero-Mathlib Lean 4 executable verifier (`CertiFri/`), proved field arithmetic ($\mathbb{F}_p, \mathbb{F}_{p^2}, \mathbb{F}_{p^3}, \mathbb{F}_{p^5}$, BabyBear $\mathbb{F}_{p^4}$, BN254), differential Plonky3 / `multi-stark` test vectors, verifier microbenchmarks, and CI axiom/option enforcement (`CheckAxioms.lean`, `check-options.sh`). | Evaluates `CertiFRI` inside full `IxVM` whole-library proving (`Mathlib`, `AnthropicFLT`, etc.) and compiles the outer verifier via `IxCC` into zero-`libc` `OuterCompiled`. | `IxON` wire format & certified sharing, `IxCK`, `IxCC` x86-64 compiler & `OuterCompiled` ELF64, 19-shape `ix_aggr` & dynamic linking (`ElabClaim`), 4-hop shrinker, `Ix.Margin` 257-byte Merkle amortization, and AWS EC2 whole-library benchmarks. |

---

## 5. Proposed Paper Structure & Explicit Modeling Boundaries

Target length: **18–20 pages LNCS** (CRYPTO / TCC) or **13–15 pages IEEE/ACM two-column** (IEEE S&P / CCS), with complete theorem-name indices and proof-hygiene audits in appendices.

| Section | Focus & Core Technical Deliverables |
|---|---|
| **§1. Introduction** | The STARK verification gap (conjectured proximity gaps, unverified Fiat–Shamir transcripts, informal PQ claims); `CertiFRI` overview, headline classical/QRO/HVZK/negative-control results, and artifact hygiene (`29,514+` kernel-checked theorems, zero `sorry`, zero heartbeat overrides). |
| **§2. Preliminaries & Deployed Protocol Architecture** | Goldilocks $\mathbb{F}_p$ and irreducible $\mathbb{F}_{p^3} = \mathbb{F}_p[X]/(X^3-X-1)$; tensor-batched multi-arity (2/4/8-ary) FRI; multi-circuit AIR + multivariate LogUp with mandatory Stage-1 trace pinning; vectorized ROM & multi-shard execution; 11-domain keyed BLAKE3 & pruned Merkle openings; zero-Mathlib `CertiFri/` verifier architecture. |
| **§3. Unconditional Johnson-Regime Proximity Gaps & `133`-Bit RBR** | Mechanized `CurveListCA` without proximity conjectures; Tier-2 batched-line and tensor-2D correlated agreement; iterated binary-to-multi-arity folding equivalence; Stage-1 pinned integer LogUp balance; concrete `133`-bit RBR theorems for inner binary and outer 8-ary profiles (transparent and hiding). |
| **§4. Keyed Classical Byte-ROM Soundness (`127.71`-Bit Ceiling)** | Executable-to-model refinement over proved machine-word field arithmetic; incremental sponge chaining (`c = 3/2`, shard-count independent); compact single-shard byte decoders; pre-adversary fixed-trace binding; `127.71`-bit classical ideal-sponge ceiling. |
| **§5. Post-Quantum Standard-QRO Soundness via Compressed Oracles** | Lean 4 formalization of Zhandry's Lemma 5 (`decompAll`, exact standard-QRO $\leftrightarrow$ compressed-oracle verifier equivalence); concrete finite `SpongeDbBridge` (`BoundedSpongeQuery`, `ConcreteSpongeAns`, reversible `concreteOpY`) and automatic `CompInDomain` discharge; two-stage pre-adversary honest classical keygen reduction; `64.0`-bit concrete and `~61.7`-bit unconditional full-capacity theorems across inner batch and single-shard transparent/hiding outer proofs. |
| **§6. Hiding Zero-Knowledge for Odd-Coset PCS** | Disjoint odd-coset ($7 \cdot H$) polynomial blinding; $W_R = 4$ base-field tensor randomizer span bound; masked LogUp and telescoping quotient slicing; salted Merkle leaf ROM hiding; exact zero-TV algebraic HVZK, ROM interactive HVZK ($\le N_{\mathrm{RO}} \cdot L_{\mathrm{unopened}}/|\mathrm{Salt}|$), and whole-proof adaptive ROM privacy after fixed-trace keygen. |
| **§7. Constructive Negative Controls & Protocol `v7` Foundations** | Machine-checked impossibility proofs pinning `127.71`-bit classical BLAKE3, `84.0`-bit BHT / `83.0`-bit CMS19 quantum collision ceilings, `<100`-bit $\mathbb{F}_{p^3}$ QROM ceiling, and `+19`-bit headroom at 64b; RFC 7693 `BLAKE2b-512` 15-domain separation, canonical 40-byte $\mathbb{F}_{p^5} = \mathbb{F}_p[X]/(X^5-3)$ serialization, transcript injectivity, and `261`-bit Johnson RBR + compressed-oracle QROM bridge toward `~256`-bit ROM / `~128`-bit QROM. |
| **§8. Implementation, Proof Engineering & Differential Evaluation** | Zero-Mathlib verifier TCB vs. `Proofs/` separation; live-canary `CheckAxioms.lean` and zero-exemption `check-options.sh`; Plonky3 / `multi-stark` differential test vectors (accept + tamper rejection); verifier latency benchmarks vs. Rust Plonky3. |
| **§9. Explicit Trust Boundaries, Related Work & Conclusion** | Candid disclosure of modeling boundaries (below); comparison against ArkLib, Garreta et al., Marmsoler, `soundcalc`, and unverified STARK stacks; conclusion. |

### Explicit Modeling & Formalization Boundaries (Candid Disclosure)

1. **Ideal-Sponge QRO vs. Byte-Level BLAKE3 Compression:** Standard-QRO soundness (`64.0`-bit concrete / `~61.7`-bit full-capacity) is proved in the concrete finite ideal-sponge + Merkle standard QRO (matching domain-separated BLAKE3-256 outputs); lifting byte-level multi-block BLAKE3 compression indifferentiability into the QROM is explicitly left for future work.
2. **Pre-Adversary Honest Classical Keygen:** Fixed-trace binding theorems assume preprocessed fixed-table Merkle roots are computed honestly before adversary query `0`, matching deployed offline pinned verifying keys.
3. **Zero-Knowledge Model Scope:** Interactive HVZK and adaptive whole-proof ROM privacy are mechanized in the classical ROM over `CertiFRI`'s Lean prover model (differentially aligned with the Rust prover's blinding structure), rather than extracted from the Rust/CUDA prover implementation.
4. **Prover-Verifier Separation:** Only the verifier (`CertiFri/`) is certified in Lean 4; the high-throughput Rust/CUDA prover is untrusted for soundness and differentially tested for completeness and byte compatibility.
5. **Recursive Composition Boundary:** `CertiFRI` proves single-proof and batched-verifier soundness in the ROM/QROM; recursive proof-carrying-data composition (where an inner STARK circuit executes concrete BLAKE3 over a child proof) belongs to downstream systems (`Ix`) under an explicit knowledge-extraction assumption.
