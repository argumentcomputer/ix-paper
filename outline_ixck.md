# IxON and IxCK: Content-Addressed Proof Checking from Bytes
*An Alpha-Invariant Wire Format and Mathlib-Free Certified Kernel for Lean 4*

**Authors:** J.C. Burnham, G.A. Barreto, A.L. Paulino, S.B. Burnham *(Argument Computer Corporation)*

**Companion Paper Status:** Standalone ITP / CPP / POPL paper blueprint within the Ix publication suite, complementing the flagship paper *Ix: But It Does Fit in the Margin! Argument-Carrying Code with Certified zkSTARK Compilation* (`outline.md` / `paper.tex`) alongside companion papers on `IxCC` (`outline_ixcc.md`), `CertiFRI` (`outline_certifri.md`), and `IxPL` (`outline_ixpl.md`).

---

## 1. Title & Subtitle

- **Title:** `IxON and IxCK: Content-Addressed Proof Checking from Bytes`
- **Subtitle:** `An Alpha-Invariant Wire Format and Mathlib-Free Certified Kernel for Lean 4`

**Framing rationale:** Placing both artifacts (`IxON` and `IxCK`) in the main title follows the citation convention of landmark mechanized-kernel papers (*Lean4Lean*, *Coq Coq Correct!*, *CompCert*, *CakeML*), while *Content-Addressed Proof Checking from Bytes* immediately highlights the two foundational advances over prior verified checkers: canonical $\alpha$-invariant wire identity and end-to-end certified typechecking directly from authenticated byte streams rather than in-memory ASTs or unauthenticated text exports.

---

## 2. arXiv-Ready Abstract

```text
Independent, cross-toolchain verification of large Lean 4 libraries is
bottlenecked by how proofs are serialized and checked. Nominal heap dumps
(.olean) couple identity to names and one compiler release; unauthenticated
text streams (lean4export) rely on exporter-local IDs and lack content
integrity; and per-subterm hash shattering (HashMath) injects cryptographic
entropy into expression spines, inflating compressed Mathlib bodies by 27.1x.

We present Ix Objective Notation (IxON v5) and the Ix Certified Kernel (IxCK),
a co-designed wire format and certified byte-stream typechecker for Lean 4.
IxON v5 identifies declarations modulo $\alpha$-equivalence by 256-bit BLAKE3
digests, collapsing 16.3% of named Mathlib declarations into shared alias
fibers. Each 5-tuple constant combines bijective TagN integer coding, a
certified three-phase local sharing optimizer (4.79x smaller compressed
constant bodies than .olean), and binder-mode and PropWhen metadata, while
isolating names and optional Segment 7 compilation directives in unhashed
metadata segments.

IxCK is a Mathlib-free certified Lean 4 byte-stream kernel extending con-leche
over authenticated .ixe bytes with Geran's universe-sublevel decision procedure
and 108-role schematic bindings spanning Lean v4.29--v4.36 under one fixed
specification digest. We pair IxCK with verified Lean-to-IxON compilation
(CompileCorrect) and a minimal standalone ixck checker emitting canonical IXHC
replay receipts. Mechanized strictly within Lean's three standard axioms with
zero sorry, IxCK proves model existence and non-inhabitability of False in
pure-Lean Aczel sets with $\omega$ Grothendieck universes---rendering the
kernel sound relative to ZFC with countably many inaccessible cardinals---and
checks 100% of safe Mathlib in ~6 minutes on 32 cores while declining only
Lean's five compiler-trust sentinels.
```

**Verified arXiv compliance:**
- **Exact character count:** `1,871` / `1,920` characters (both wrapped and unwrapped-paragraph forms; verified via Python).
- **Encoding & math:** 100% pure 7-bit ASCII (zero non-ASCII characters); single-`$` MathJax only (`$\alpha$`, `$\omega$`).
- **Terminology precision:** Uses `Segment 7` for the optional unhashed trailer, describes `TagN` accurately as a custom bijective length-prefix integer code, states kernel soundness as *sound relative to ZFC with countably many inaccessible cardinals*, and contains zero internal milestones, codenames, or local paths.

---

## 3. Target Venues & Positioning

### 3.1 Target Venues

| Venue | Fit & Core Appeal | Expected Format |
|---|---|---|
| **ITP** *(Primary — Interactive Theorem Proving)* | Flagship venue for verified proof-assistant kernels and foundational set-theoretic models. Directly spotlights Mathlib-free Aczel `VSet` + $\omega$ Grothendieck universes, Géran universe-sublevel mechanization, 108-role cross-toolchain Lean 4 admission across `v4.29`--`v4.36`, `CompileCorrect`, and whole-Mathlib replay. | 16 pp LIPIcs (excl. refs) |
| **CPP** *(Primary — Certified Programs and Proofs)* | Ideal venue for verified systems artifacts with tight trusted computing bases. Spotlights byte-stage admission (`preflight`, `uniqueKeys`, `authenticate`, canonical `decodeRecords`), bijective `TagN(0/2/4)` proofs, certified three-phase local sharing (`IxSharingVerify`, 276 audited root theorems), `ClosureManifest` definitional pinning, and minimal-TCB `ixck` + `IXHC` v1 receipts. | 12--14 pp ACM `acmart` |
| **POPL** *(Stretch / Broad PL)* | Strong fit framed around the metatheory and co-design of $\alpha$-quotient content addressing (`IxON v5`, `BinderBlock`/`PropWhen`, decoupled Segments 4--7) with quotient-to-nominal semantic pullback (`CompileCorrect.nominalPullback`) and set-theoretic model soundness for production dependent type theory. | 25 pp PACMPL |

### 3.2 Crisp Contrast Against Prior Work

| System | Representation / Input | Content-Addressed & $\alpha$-Invariant | Verified Codec & Sharing | Kernel Soundness & Model Foundation | Toolchain Scope & Mathlib Scale |
|---|---|---|---|---|---|
| **Lean 4 `.olean`** | Relocated C++ heap dumps | No (nominal, module-locked) | No / Heap pointer graph | Unverified C++ kernel | Single exact Lean build; `929.8 MB` `zstd -19` on Mathlib (`4.79x` larger than IxON bodies) |
| **`lean4export`** (NDJSON 3.1) | Unauthenticated text stream with sequential exporter IDs | No (exporter-order IDs; lossy `Expr.eqv` binder names) | No / Exporter `ie` table | External unverified exporter; drops `isInternal` roots by default | Single-release export; `6,342.7 MB` raw / `675.0 MB` `zstd -19` on Mathlib; `18.1%` of `con-leche` runtime spent parsing NDJSON |
| **`Lean4Lean`** (Carneiro 2024/2025) | In-memory Lean 4 ASTs (`Lean.Environment` / `.olean`) | No | No | Mechanized Lean 4 metatheory & typing preservation in Lean 4 | Tied to host Lean AST decoding; no authenticated byte-stream or cross-toolchain wire contract |
| **`Coq Coq Correct!` / `MetaCoq`** (POPL 2020) | In-memory Rocq/Gallina ASTs (extracted to OCaml) | No | No | Mechanized soundness & completeness of PCUIC typechecking and erasure in Rocq | Single Rocq AST representation; no content-addressed wire format, no byte-stream admission, no set-theoretic model |
| **`con-leche`** (and Rust sibling `con-ron`) | Unauthenticated `lean4export` NDJSON text / `.olean` | No | Text parser only / No | Verified Lean 4 kernel with ZFC model (instantiated via Mathlib `ZFSet`) | Single toolchain; `100%` exported Mathlib in `17m 48s` (1 CPU); unauthenticated input, no replay receipts |
| **`HashMath`** (Schlesinger 2026) | Binary LEB128 + inline 32-byte SHA-256 DHT shatter | Yes (SHA-256 on inductive fragment) | No / Global DHT shatter (`> 33 B`) | No verified kernel; permanently discards nominal metadata | Unmodified covers `64.9%` `Init+Std` / `67.8%` `Mathlib` (omits literals, opacity, mutual defs, quotients, recursors); patched Mode A shatters Mathlib to `101.1M` entries (`27.1x` larger compressed bodies than IxON v5); Mode B DAG shatter is `4.5x` larger than full anon `.ixe` |
| **`Unison` & `Hashing Modulo Alpha-Equivalence`** (PLDI 2021) | Functional ASTs hashed modulo $\alpha$-equivalence | Yes (functional PL / lambda terms) | Unverified / No dependent-type local sharing | No mechanized dependent-type kernel or set-theoretic soundness | Non-dependent functional languages; does not cover Lean 4 universes, mutual inductives, recursors, quotients, or literal bindings |
| **`IxON v5` & `IxCK`** *(this paper)* | Authenticated `.ixe` v5 binary byte streams (5-tuple constants + unhashed Segments 4--7) | **Yes** (constant-level BLAKE3-256; `16.3%` Mathlib / `19.8%` `Init+Std` alias collapse; lossless metadata in Segments 4--6) | **Yes** (bijective `TagN(0/2/4)` + certified 3-phase local sharing `IxSharingVerify`, `23.64%` smaller than heuristic DAG sharing) | **Yes** (Mathlib-free pure-Lean Aczel `VSet` + $\omega$ Grothendieck universes, strictly on `[propext, Classical.choice, Quot.sound]`, 0 `sorry`; `CompileCorrect` + `ClosureManifest`) | **Lean `v4.29`--`v4.36`** via 108-role schematic bindings; `100%` safe Mathlib in `~6m` on 32 cores (`4.79x` smaller compressed bodies / `2.10x` smaller full anon `.ixe` vs. `.olean`); standalone `ixck` + `IXHC` v1 receipts |

**Key narrative differentiators for reviewers:**
1. **Against `Lean4Lean` and `Coq Coq Correct!`:** `IxCK` shifts the verification boundary all the way down to raw authenticated bytes (`checkBytes`: resource preflight, key uniqueness, cryptographic hash authentication, canonical decoding, role-table admission, and kernel checking) while decoupling the verified checker completely from Mathlib and from any single Lean compiler build.
2. **Against `con-leche`:** We credit `con-leche` directly as `IxCK`'s verified kernel lineage and clearly isolate our six substantive extensions: (i) raw authenticated `.ixe` byte-stream admission replacing unauthenticated `lean4export` NDJSON, (ii) Mathlib-free pure-Lean Aczel `VSet` model instantiation (`FiniteSetTheory` + `VSet.OmegaUniverses`), (iii) Géran's canonical universe-sublevel decision procedure with saturating budget bounds, (iv) 108-role schematic bindings spanning Lean `v4.29`--`v4.36` with inert tolerance of Lean's five compiler-trust sentinels (`Lean.trustCompiler`, `Lean.ofReduceBool`, `Lean.ofReduceNat`, `Lean.reduceBool`, `Lean.reduceNat`) plus tiered separation of `partial`/`unsafe` declarations, (v) mechanized forward compilation soundness (`Ix.Cert.CompileCorrect` + `nominalPullback`), and (vi) parallelized 32-core Mathlib checking (`~6m`) packaged in the minimal-TCB standalone `ixck` executable emitting canonical `IXHC` v1 replay receipts.
3. **Against `HashMath`, `Unison`, and `Hashing Modulo Alpha-Equivalence`:** Content addressing at the *declaration* granularity (with per-constant reference tables and certified three-phase local DAG sharing down to 2-byte subterms) solves the fundamental compression collapse of per-subterm hash shattering (`HashMath`'s `27.1x` body blowup), retains full lossless source-name and binder-metadata round-tripping in unhashed trailing segments, and supports 100% of safe Mathlib including native literals, mutual inductives, recursors, and quotients.

---

## 4. Scope Boundary vs. Flagship `Ix` Paper

The flagship paper (*Ix: But It Does Fit in the Margin! Argument-Carrying Code with Certified zkSTARK Compilation*) presents the full end-to-end argument-carrying code stack and necessarily condenses `IxON` and `IxCK` into a single two-page section plus a wire-format reference appendix. This companion paper gives `IxON v5` and `IxCK` full ITP/CPP/POPL depth with **zero dependency on zero-knowledge cryptography, GPU provers, or native code generation**:

| Technical Area | Owned in Full Depth by `IxON` & `IxCK` *(This Paper)* | Summarized & Cited by Flagship `Ix` Paper *(and Other Companions)* |
|---|---|---|
| **Wire format & bijective coding** | Complete `IxON v5` formal specification: custom bijective six-rung `TagN(0/2/4)` length-prefix coding (`Ixon.Verify.TagN` bijection proofs), canonical universes, maximal telescopes, 5-tuple constants $C = (I, S, R, U, B)$, verbatim mutual-block/constructor layout, `BinderBlock` + `PropWhen` codomain-sort zero-ness, and `.ixe` Segments 1--7 (anonymous prefix, lossless Segments 4--6 metadata arenas, optional unhashed Segment 7 compilation directives). | Flagship kernel overview & Appendix A summarize the wire grammar, `propId` hex walkthrough, and 257-byte Merkle margin framing (`Ix.Margin`), citing this paper for codec bijection and sharing proofs. |
| **Certified local sharing** | Full algorithm and mechanized optimality proofs of `canonicalSharingTiered` (`IxSharingVerify`, 276 audited root theorems, 0 `sorry`): exact/greedy uniform-width selection (`optimizeUniform_minimum`), tiered 1-byte `Share(0..7)` topological slot allocation (`allocate_optimal`), and DP rematerialization; compression ablations vs. heuristic DAG sharing (`-23.64%`), `.olean` (`4.79x` bodies / `2.10x` full anon), `lean4export` (`1.52x`), and `HashMath` Mode A (`27.1x` bodies) / Mode B (`4.5x`). | Flagship overview, evaluation, and Appendix A cite headline compression numbers and the `HashMath`/`.olean`/`lean4export` comparison table. |
| **Byte-stage admission & TCB boundary** | Full `Ix.Kernel.Admission.checkBytes` pipeline (`preflight`, `uniqueKeys`, `authenticate`, canonical `decodeRecords`, `maxDepth`, `levelBudget`, `checkBytes_resources`), parametric hash interface instantiated at BLAKE3-256, `ClosureManifest` SHA-256 definitional pinning, standalone minimal-TCB `ixck` CLI (`ixck check`, `ixck verify-host`), and canonical `IXHC` v1 host admission receipts. | Flagship kernel overview & trust ledger cite `checkBytes` and `ixck` as Layer 1 of the seven-layer assurance stack; `IxPL` covers self-hosting `IxCK` via `IxCC`. |
| **Kernel rules, Géran sublevels & 108-role bindings** | Complete certified typechecker architecture extending `con-leche`: Géran's canonical universe-sublevel decision procedure, 108-role schematic specifications (25 inductive blocks, 33 anchors, 15 primitive operations, 29 definitional/certificate equations, 6 axiom slots across 77 dependency groups; 13-role literal compatibility class $K(B)$), cross-toolchain evolution across Lean `v4.29`--`v4.36`, `PropWhen` validation at the model boundary (`AxiomPin`), tiered fencing of `partial`/`unsafe` (`checkBytesTiered`), and inert tolerance / use-site rejection of Lean's five compiler-trust sentinels (`Lean.trustCompiler`, `Lean.ofReduceBool`, `Lean.ofReduceNat`, `Lean.reduceBool`, `Lean.reduceNat`) plus `sorryAx`. | Flagship overview & recursive-aggregation section summarize 108-role bindings and cross-toolchain `ix_aggr` discharge (`Shapes 13--16`) under one fixed verifying key. |
| **Set-theoretic model soundness** | Full Mathlib-free axiomatic set theory (`Ix.Kernel.SetTheory`: six $\mathsf{ZF}^-$ axioms + $\omega$-chain of Grothendieck universes, choice derived from Lean's `Classical.choice`, equiconsistency of $\mathsf{ZF}$ and $\mathsf{ZFC}$ with $\omega$ inaccessibles via Gödel's $L$), pure-Lean Aczel `PSet`/`VSet` construction (`FiniteSetTheory` unconditionally inhabited for every finite $n$, plus `VSet.OmegaUniverses`), and end-to-end `checkBytes_has_model` / `checkBytes_no_proof_of_False` proofs strictly on `[propext, Classical.choice, Quot.sound]`. | Flagship Theorem 1 & Appendix C summarize the top-level theorem statements and connect them into `IxCC` grounding and `IxVM` `no-False`. |
| **Verified Lean-to-IxON compilation** | Complete formalization of `Ix.Cert.CompileCorrect` (`compileReport`, `SourceAcceptsQ`, `IxonAcceptsRef`, injective `RenamesSource`, `ReadingCovers`, `CommutesStrong`, `CompileCorrect.nominalPullback`), verbatim mutual-block alignment, and explicit disclosure of boundaries (`finalize` additions and display metadata). | Flagship kernel overview & Appendix C cite `CompileCorrect` as the forward export bridge from Lean 4 to `IxON`. |
| **Out of scope here (owned elsewhere)** | **Zero ZK circuits, STARKs, native codegen, or IDE/VCS tooling:** `IxCC` native x86-64 / `Aiur` compilation and `OuterCompiled` belong to the flagship paper and `outline_ixcc.md`; `CertiFRI` classical ROM / post-quantum QROM STARK soundness and HVZK belong to `outline_certifri.md`; compiled `IxVM`, 19-shape `ix_aggr`, dynamic linking (`ElabClaim`), and 257-byte `Ix.Margin` belong to the flagship paper; `Ix.Frontend`, `IxVCS`, `IxStore`, `Lane`, and surface `Ix.Modes` (`IxCK/Resource`) belong to `outline_ixpl.md`. | Owned in full by flagship `Ix` and the respective companion papers (`IxCC`, `CertiFRI`, `IxPL`). |

---

## 5. Compact Companion-Paper Structure (14-Page Target Outline)

| Section | Budget | Core Technical Content |
|---|---:|---|
| **1. Introduction** | 1.50 pp | Verification & serialization bottleneck across `.olean`, `lean4export`, and `HashMath`; why proof checking must start from authenticated content-addressed bytes; summary of `IxON v5` and `IxCK` contributions. |
| **2. IxON v5: Alpha-Invariant Wire Format & Certified Sharing** | 2.50 pp | Bijective `TagN(0/2/4)` coding and codec bijection proofs; 5-tuple constants $(I, S, R, U, B)$, verbatim mutual blocks, and `BinderBlock`/`PropWhen`; certified three-phase local sharing optimizer (`IxSharingVerify`); `.ixe` Segments 1--7 decoupling anonymous payloads, lossless nominal metadata, and unhashed Segment 7 compilation directives. |
| **3. Byte-Stream Admission & Standalone `ixck`** | 1.50 pp | `checkBytes` pipeline (`preflight`, `uniqueKeys`, `authenticate`, canonical `decodeRecords`, depth/level budgets, `checkBytes_resources`); parametric hash interface instantiated at BLAKE3-256; `ClosureManifest` definitional pinning; minimal-TCB `ixck` executable and canonical `IXHC` v1 replay receipts. |
| **4. Certified Kernel Architecture & Cross-Toolchain Roles** | 2.25 pp | Extensions over `con-leche`: Géran universe-sublevel decision procedure, 108-role schematic bindings (`v4.29`--`v4.36`), 13-role literal class $K(B)$, tiered `partial`/`unsafe` fencing (`checkBytesTiered`), and inert tolerance / use-site rejection of Lean's five compiler-trust sentinels. |
| **5. Mathlib-Free Model Soundness in Pure-Lean Aczel Sets** | 2.25 pp | `Ix.Kernel.SetTheory` ($\mathsf{ZF}^-$ + $\omega$ Grothendieck universes, derived choice, Gödel-$L$ calibration to $\mathsf{ZFC}$ + $\omega$ inaccessibles); pure-Lean `PSet`/`VSet` model (`FiniteSetTheory`, `VSet.OmegaUniverses`); `PropWhen` annotation validation across pinned axioms (`AxiomPin`); top-level `checkBytes_has_model` and `checkBytes_no_proof_of_False` strictly on Lean's three standard axioms. |
| **6. Verified Lean-to-IxON Compilation (`CompileCorrect`)** | 1.50 pp | Quotient Source vs. authenticated IxON front ends; `compileReport`, `RenamesSource`, `CommutesStrong`, and `nominalPullback`; explicit certification boundaries (`finalize` and nominal metadata). |
| **7. Evaluation** | 1.75 pp | Serialization & compression across `Init+Std` and `Mathlib` (vs. `.olean`, `lean4export`, `HashMath` Mode A/B; `16.3%` alias collapse; `4.79x` compressed body reduction; `-23.64%` sharing ablation); `IxCK` 1-core and 32-core (`~6m`) replay vs. `con-leche`; cross-toolchain `v4.29`--`v4.36` and ecosystem completeness. |
| **8. Related Work, Trust Boundaries & Conclusion** | 0.75 pp | Concise comparison against `Lean4Lean`, `Coq Coq Correct!`, `con-leche`/`con-ron`, `HashMath`, `Unison`, `Hashing Modulo Alpha-Equivalence`, `.mmb`, and `lean2dk`; explicit host-runtime TCB disclosure (`lean4checker` + `IxCK` self-check); conclusion. |
| **Total (Main Text)** | **14.00 pp** | *(References and reproducible artifact appendix outside page limit)* |
