# IxCC: Certified Multi-Target Compilation to Zero-libc x86-64 and Verified Zero-Knowledge Circuits

*Unifying Forward-Refined Native Execution and Backward-Sound Circuit Lowering from Dependent Type Theory*

**Authors:** J.C. Burnham, G.A. Barreto, A.L. Paulino, S.B. Burnham *(Argument Computer Corporation)*
**Document Role:** Standalone companion-paper outline to *Ix: But It Does Fit in the Margin!* (alongside companion outlines for `IxCK`/`IxON`, `CertiFRI`, and `IxPL`).
**Target Format:** ACM `acmart` / PACMPL (PLDI / POPL caliber; 18--22 pages main text, references outside page limit).

---

## 1. Title & Subtitle

- **Title:** `IxCC: Certified Multi-Target Compilation to Zero-libc x86-64 and Verified Zero-Knowledge Circuits`
- **Subtitle:** *Unifying Forward-Refined Native Execution and Backward-Sound Circuit Lowering from Dependent Type Theory*

**Why this title works at PLDI / POPL:**
- Establishes `IxCC` directly alongside landmark verified compilers (*CompCert*, *CakeML*, *CertiCoq*) while immediately naming its defining breakthrough: one certified compiler unifying **two opposite verification directions**—*forward behavioral refinement* for standalone zero-`libc` native x86-64 binaries and *backward trace soundness* for multi-field zero-knowledge arithmetic circuits—from a single set-theoretically grounded IR.
- Keeps the main title tight (12 words) and the subtitle crisp (12 words), carrying every major technical keyword without jargon overload.

---

## 2. arXiv-Ready Abstract

> **Verification metadata:** Pure ASCII (`0` non-ASCII characters) | Exact length: **`1,899` characters** with line breaks (**`1,897` characters** single-line collapsed), strictly `<= 1,920` | Single-`$` MathJax only (`$O(1)$`) | Zero internal milestones or codenames | Explicit host-vs-emitted TCB disclosure.

```text
Certified functional compilers target forward-refined native code, whereas
zero-knowledge systems rely on unverified zkDSLs or massive manual circuit
proofs. We present IxCC, a certified multi-target compiler verified in Lean 4
on standard axioms only, lowering dependent type theory from content-addressed
IxON environments to both standalone zero-libc, zero-GMP x86-64 binaries and
formally verified multi-field circuits from a single shared first-order IR
(Fir). Built on a produce-and-recheck architecture over uniform clocked traced
operational semantics, IxCC pairs untrusted optimizing producers with small
kernel-verified recheckers grounded directly in the set-theoretic model of the
certified Lean kernel IxCK. Its shared front end proves escape-free
progress---ruling out "source goes wrong" assumptions---supports kernel-checked
witness advice (guess) across both targets, erases proofs and types, and
defunctionalizes to Fir with zero indirect calls.

From Fir, a forward-refined x86-64 backend certifies Perceus-style inline
reference counting (RC), borrows, FBIP reuse, unboxed scalar arrays, pure-Lean
IxMP bignums, translation-validated SSA passes, 14-register coalescing, Ring-0
SIP confinement, and proof-carrying .ix.cert executables. Emitted
binaries---including our self-compiled balanced STARK verifier
(OuterCompiled)---link zero C, libc, or GMP, while the host compiler and
rechecker run on Lean's runtime.

From the same Fir, a backward-sound backend targets Aiur, a multi-field
verified zkDSL, via shape unboxing, pointer-boxed ADTs with $O(1)$ pointer
equality, fuel erasure, and call-depth acyclicity, compiling IxCK into the
IxVM zkVM with >640x less per-circuit proof effort. Across a 34-workload,
10-compiler suite, IxCC beats leanc, CompCert, CakeML, OCaml, and Koka on 28
RC workloads (1.03x--2.30x geometric mean) and runs 57.2x faster than CakeML
on pure bignums.
```

---

## 3. Target Venues & Positioning

### 3.1 Venue Fit

- **Primary Venue — PLDI (ACM SIGPLAN Conference on Programming Language Design and Implementation):**
  `IxCC` is a quintessential PLDI landmark compiler paper. It demonstrates that a fully certified, produce-and-recheck compiler for dependent type theory can achieve production-competitive native performance—beating unverified `leanc -O3`, OCaml, and Koka as well as verified CompCert and CakeML across 28 reference-counted workloads, beating every evaluated compiler (including Rust, Clang, and GCC) on linked-list/FBIP reuse, running `57.2x` faster than CakeML on verified pure bignums, and self-compiling a standalone zero-`libc` STARK verifier (`OuterCompiled`)—while simultaneously compiling a verified Lean 4 kernel into a multi-field zero-knowledge VM (`IxVM`) with `>640x` less per-circuit proof effort.
- **Co-Primary Venue — POPL (ACM SIGPLAN Symposium on Principles of Programming Languages):**
  `IxCC` makes deep foundational PL contributions directly matching POPL's core agenda: (1) unifying *forward behavioral refinement* and *backward circuit soundness* from a single shared first-order IR (`Fir`) over uniform clocked traced operational semantics (`TLang`/`TSim`/`TRefines`); (2) grounding operational compilation directly in a set-theoretic model of dependent type theory (`Ix.Kernel.Model`) and discharging "source goes wrong" loopholes via static escape-free shape progress (`SrcShape`); (3) formalizing kernel-checked witness advice (`guess`) whose uniqueness theorem bridges deterministic native execution and $O(1)$-row non-deterministic circuit checks; and (4) proving call-depth acyclicity (ruling out cyclic LogUp memoization forgery) and exact $O(1)$ pointer-equality completeness for recursive arithmetic circuits.
- **Secondary Fit:** ICFP (functional compilation from dependent types) or OOPSLA (practical certified compiler architecture, proof-carrying binaries, and Ring-0 SIP confinement), though PLDI/POPL is the natural peer tier alongside CompCert and CakeML.

### 3.2 Comparative Positioning Against Landmark Compilers

| Dimension | **CompCert** | **CakeML** | **CertiCoq** | **Perceus / Koka** | **Lean 4 (`leanc`)** | **`IxCC` (This Paper)** |
|---|---|---|---|---|---|---|
| **Source Language** | C99 (subset) | Standard ML | Rocq / Gallina | Koka (algebraic effects) | Lean 4 (DTT) | Lean 4 / IxON (DTT) |
| **Targets** | Native ISAs (x86-64, ARM, RISC-V, PowerPC) | Native ISAs (x86-64, ARM, RISC-V, MIPS) | CompCert Clight / C, WebAssembly | C (via Clang / GCC) | C (via Clang / GCC) | **Zero-`libc` x86-64 ELF64 + Multi-Field `Aiur` ZK Circuits** |
| **Formal Assurance** | Machine-checked forward simulation (Rocq) | Machine-checked forward simulation + self-hosted bootstrap (HOL4) | Machine-checked front/mid-end to Clight (Rocq) | Pen-and-paper $\lambda$-calculus RC/FBIP metatheory | Unverified compiler & C runtime | **Lean 4 (standard axioms, 0 `sorry`): set-theoretic grounding, forward x86-64 refinement, backward `Aiur` soundness + completeness** |
| **Source Stuckness / UB** | Assumes source C has no UB ("source goes wrong") | Sound ML type system | Syntactic weak-CBV Gallina model | Type-safe source | Unverified | **Escape-free `SrcShape` progress rules out "source goes wrong" directly in `IxCK`'s ZFC model** |
| **Memory Management & Bignums** | Manual C memory; links `libc` / `libgmp` | Verified copying/gen. GC; verified pure bignums | C runtime + copying GC; links `libc` | Unverified Perceus RC + FBIP via C runtime | Unverified RC + FBIP; links `libleanshared`, `libgmp`, `glibc` | **Verified Perceus RC, `@borrowed`, FBIP, $O(1)$-stack pointer-reversal deallocator, unboxed scalar arrays, pure-Lean `IxMP` bignums (zero `libc`/GMP in emitted ELFs)** |
| **Optimization Architecture** | Verified passes + selective translation validation | Verified passes (BVI/data/word/stack) | Verified $\lambda$-ANF / closure conversion; relies on CompCert/C | Unverified C backend | Relies on `leanc` + Clang/GCC `-O3` | **Produce-and-recheck: validated SSA (GVN, LICM, BCE, forwarding, `cmov`), 14-GPR IRC, and certified circuit optimizers** |
| **Isolation & Proof-Carrying Output** | None | None | None | None | None | **Zero indirect calls -> Ring-0 SIP confinement; `.ix.cert` mode `0x02` trailers; self-compiled `OuterCompiled` STARK verifier** |
| **Relative Native Speed (`IxCC` baseline)** | `IxCC` **`1.03x` faster** on 28 RC workloads (`1.25x` lists, `1.52x` trees) | `IxCC` **`2.30x` faster** on 28 RC; **`57.2x` faster** on pure bignums | Targets CompCert Clight + GC | `IxCC` **`1.15x` faster** on 28 RC (`1.19x` lists/FBIP) | `IxCC` **`1.62x` faster** on 28 RC (`2.49x` scalar, `2.24x` lists) | **Baseline (`100%` verified by `verify-exe`/`check-cert`); #1 overall on list/FBIP reuse** |

### 3.3 Crisp Contrast Highlights

1. **vs. CompCert:** CompCert established realistic certified compilation for imperative C, conditioning its simulation theorem on the absence of source undefined behavior and relying on `libc` and external libraries. `IxCC` compiles pure dependent type theory with no undefined behavior—discharging source progress statically via escape-free `SrcShape` grounded in `IxCK`'s set-theoretic model—emits standalone zero-`libc`, zero-GMP x86-64 binaries, outperforms CompCert across 28 RC workloads (`1.03x` overall; `1.36x` scalar, `1.25x` lists, `1.52x` trees), and reuses its grounded front end to emit verified zero-knowledge circuits.
2. **vs. CakeML:** CakeML proved that a verified ML compiler with garbage collection and pure arbitrary-precision integers can be bootstrapped end-to-end inside HOL4. `IxCC` replaces tracing GC with verified Perceus-style inline reference counting, `@borrowed` parameters, FBIP reuse, monomorphic unboxed scalar arrays, and certified Karatsuba/Toom-3/Knuth-D/Lehmer `IxMP` bignums—running `2.30x` faster on 28 RC workloads (winning 33 of 34 fixtures after unboxed scalar-array lowering) and **`57.2x` faster** (up to `358x`) on pure verified bignums—while adding a verified multi-field circuit backend. Conversely, we explicitly note that CakeML achieves full compiler self-hosting inside HOL4, whereas `IxCC`'s host compiler and rechecker currently execute on Lean's runtime and native self-compilation is demonstrated on the standalone balanced STARK verifier `OuterCompiled`.
3. **vs. CertiCoq:** CertiCoq compiles dependently typed Gallina to CompCert Clight (or WebAssembly) atop a C runtime and copying garbage collector. `IxCC` eliminates the C/Clight intermediate layer, `libc`, and GC entirely—emitting self-contained x86-64 ELF64 executables with proof-carrying `.ix.cert` trailers and Ring-0 SIP memory confinement—and pairs native compilation with backward-sound ZK circuit lowering from the same first-order IR.
4. **vs. Perceus / Koka:** Perceus introduced garbage-free reference counting with drop specialization and FBIP reuse, formalized on a paper $\lambda$-calculus while lowering through an unverified C backend. `IxCC` is the first compiler to **mechanize end-to-end x86-64 machine-code soundness** for Perceus-style inline RC, interprocedural borrows, and dynamic/static FBIP reuse alongside an $O(1)$-stack pointer-reversal deallocator, outperforming Koka by `1.15x` overall (`1.19x` on list/FBIP workloads).
5. **vs. Lean 4's C Backend (`leanc`):** Lean 4's production compiler lowers IR to C linked against `libleanshared`, `libgmp`, and `glibc`, trusting both codegen and the downstream C compiler. `IxCC` compiles Lean 4 / IxON directly to verified zero-`libc`, zero-GMP machine code—outperforming `leanc -O3` by **`1.62x` geometric mean** across 28 RC workloads (`2.49x` on scalar loops, `2.24x` on lists, winning 23 of 28 non-GMP workloads after unboxed scalar-array lowering, and even beating `leanc` + GMP by `1.26x` on `pi-digits 5000`)—while adding a formally verified multi-field circuit target.

---

## 4. Scope Boundary vs. Flagship `Ix` Paper

`IxCC` is the compilation engine beneath the broader Ix ecosystem. The table below draws a sharp, non-overlapping boundary between what this standalone **`IxCC`** paper owns in full technical depth and what the flagship **`Ix`** paper (*Ix: But It Does Fit in the Margin!*) summarizes and cites `IxCC` for.

| Technical Area | Owned in Full Depth by **`IxCC`** (This Paper) | Summarized & Cited by Flagship **`Ix`** Paper |
|---|---|---|
| **Produce-and-Recheck Architecture & Semantics** | Full clocked traced operational semantics (`TLang`/`TSim`/`TRefines`), unconditional vs. translation-validated rechecker patterns, structural-recursion kernel checkers (zero `HashMap`/JSON), and linear pass composition. | High-level 1-paragraph overview and IR ladder diagram in the compiler section. |
| **Set-Theoretic Grounding & Escape-Free Progress** | Complete `IxCCGrounding` and aligned exact-retention semantic bridge connecting `Src` to `Ix.Kernel.Model`, static `SrcShape` escape-freedom proofs eliminating "source goes wrong", and `guess` witness-advice uniqueness/soundness metatheory. | Top-level grounding theorem statement (Theorem 2) pointing to `IxCC` for proofs. |
| **Shared Front-Half Lowering (`IxON -> Src -> SrcG -> Lam -> Anf -> Fir`)** | Lazy sparse `casesOn` lowering, level-exact `PropWhen` erasure, ANF normalization, partial-application specialization, 0-CFA defunctionalization eliminating indirect calls, and checked `Fir` value shapes. | Brief 3-stage pipeline summary. |
| **Native x86-64 Backend, Memory Management, & Bignums** | 71-size-class cell allocator, $O(1)$-stack pointer-reversal deallocator, verified Perceus inline RC / `@borrowed` / FBIP reuse, unified 3-word boxed & unboxed scalar arrays (`.w8`--`.w64`), pure-Lean `IxMP` bignums (Karatsuba/Toom-3, Knuth Algorithm D + Moller--Granlund 2-by-1 division, Lehmer GCD), validated SSA optimizer (`GVN`, `LICM`, `BCE`, forwarding, `IfConv`), 14-GPR Chaitin--Briggs IRC, 288-row x86-64 ISA model, Ring-0 SIP confinement, and `.ix.cert` mode `0x02` trailers. | Concise 4-bullet architecture overview plus dynamic linking of `verifySoundShipped` inside `IxVM`. |
| **Self-Compiled STARK Verifier (`OuterCompiled`)** | Full compilation case study: two-limb `2xUInt32` Goldilocks field representation avoiding 63-bit tagged overflow, defunctionalized pure-`UInt32` BLAKE3, bounded-fuel inversion/loops, single-`ByteArray` framing, semantic equivalence proof, and verification-time TCB elimination. | Cited as Ix's standalone zero-`libc` outer STARK verifier binary in end-to-end verification and TCB evaluation. |
| **Formal `Aiur` Multi-Field Circuit Backend** | Multi-field AIR semantics (Goldilocks, BN254, BLS12-381), shape-directed unboxing, Steensgaard polyvariant containers, `&D<d>` pointer-boxed ADTs + $O(1)$ `ptrEq` soundness and exact forward completeness, `FuelErase`, `Depth` call-graph acyclicity (SCC ranking, 24-bit gap range checks, depth omission), `SplitFastpath`, prefix-sum chip grouping, $K$-lane horizontal vectorization, degree-3 AIR lowering, verified keyed BLAKE3 / witness I/O intrinsics, and `EvalAbi` packaging. | Summarized in 1 subsection; used as the compiler generating `IxVM`, `ix_aggr`, `ElabClaim`, and `verifySoundShipped`. |
| **Compiler Benchmarks & Circuit Ablations** | Complete 34-workload $\times$ 10-compiler methodology (`Entry` vs. `Lifecycle`, pure-vs-GMP bignum stratification, portable scalar baseline), per-fixture runtimes, peak RSS, `.text` sizes, compile/recheck times, unboxed-array pass ablations (`1.71x` speedup, `-43%` `.text`), and compiled-vs-hand-written circuit FFT & proof-LOC ablations (`>640x` reduction, compiled BLAKE3 & vectorized ROM gains). | Single condensed headline table in Evaluation citing `IxCC` for full per-fixture data and ablations. |
| **Out of Scope for `IxCC` (Owned by Flagship `Ix` & Sibling Companions)** | *Explicitly cited rather than re-proved:* **Flagship `Ix`** owns the argument-carrying code paradigm, Fermat's 262-byte margin narrative, whole-library GPU proving (`Init+Std`, Mathlib, 2026 frontier formalizations), 19-shape recursive aggregation (`ix_aggr`), 4-hop outer shrinker, 257-byte Merkle margin amortization, and dynamic circuit linking (`ElabFLT`). **`IxCK`/`IxON`** owns the full wire grammar, 3-phase sharing optimality, 108-role multi-toolchain bindings, and pure-Lean Aczel `VSet` consistency proof. **`CertiFRI`** owns Johnson-bound classical byte-ROM, standard-QRO post-quantum soundness, interactive HVZK, and constructive negative controls. **`IxPL`** owns the pure surface frontend (`Ix.Frontend`), `IxVCS`, `IxStore`, `Lane`, and surface `Ix.Modes` ergonomics. | Owned directly by Flagship `Ix` and its respective companion papers. |

---

## 5. Honest Trust Model & Paper Organization Sketch

### 5.1 Explicit TCB & Scope Disclosures

To uphold PLDI/POPL verification standards, the paper states four trust boundaries explicitly upfront:
1. **Emitted binaries vs. host compiler/rechecker:** Every *emitted* `IxCC` x86-64 executable—including the self-compiled balanced STARK verifier `OuterCompiled`—links **zero C runtime, zero `libc`, and zero GMP** (communicating with Linux via raw `mmap`/`write`/`exit` syscalls). Running the *host* `ixcc` compiler, the `verify-exe` translation-validation rechecker, or Lean's meta-kernel retains Lean 4's runtime, GMP, and `glibc` in the host TCB (mitigated for proofs by independent replay in `lean4checker` and `IxCK`, and for STARK verification by `OuterCompiled`).
2. **Axiom discipline:** The entire `IxCC` and `Aiur` proof development (`1,278` production modules; `8,357` proof, `609` grounding, and `289` target axiom assertions) depends strictly on Lean 4's three standard axioms (`propext`, `Classical.choice`, `Quot.sound`), with zero `sorry`, zero custom axioms, zero `native_decide`/`bv_decide`, and zero trusted native cryptographic externs.
3. **ISA & OS semantics boundary:** `IxCC`'s 288-row unprivileged direct-control x86-64 and Linux ELF/syscall model is cross-validated against physical hardware and `llvm-mc` rather than linked to a formal Sail x86-64 ISA specification; hardware, OS kernel, and ELF loader execution lie outside the formal model, and Sail correspondence plus full compiler self-hosting are left to future work.
4. **Benchmarking fairness:** All peer compilers are evaluated on portable scalar x86-64 (zero AVX2/AVX-512/AES-NI; noting baseline SSE2 differences where C/Rust vectorize `aes`), separating pure in-process scalar timing (`Entry`) from full-process allocation/teardown (`Lifecycle`) and stratifying pure verified bignums (`IxMP` vs. CakeML) from assembly-accelerated `libgmp` peers. Directional paired-block Ryzen 9 7900 measurements are explicitly distinguished from dedicated clean-room hardware pins.

### 5.2 Proposed Section Plan (20 Pages ACM `acmart`)

| Section | Budget | Core Technical Content |
|---|---:|---|
| **1. Introduction & Overview** | 2.0 pp | Forward native refinement vs. backward ZK soundness; produce-and-recheck thesis; dual-target IR ladder; contributions & TCB summary. |
| **2. Clocked Traced Semantics & Set-Theoretic Grounding** | 2.5 pp | `TLang`/`TSim`/`TRefines`; `IxCCGrounding` & aligned exact-retention bridge into `Ix.Kernel.Model`; escape-free `SrcShape` progress; `guess` witness advice across both targets. |
| **3. Shared Front End (`IxON -> Src -> SrcG -> Lam -> Anf -> Fir`)** | 2.5 pp | Produce-and-recheck pass discipline; `PropWhen` level-exact erasure; ANF, partial-application specialization, 0-CFA defunctionalization (zero indirect calls), and checked `Fir` shapes. |
| **4. Forward-Refined Native x86-64 Backend** | 3.5 pp | Perceus inline RC, `@borrowed`, dynamic/static FBIP, 71-size-class allocator & $O(1)$-stack pointer-reversal deallocator; monomorphic unboxed scalar arrays (`.w8`--`.w64`); pure-Lean `IxMP` bignums; translation-validated SSA (`GVN`, `LICM`, `BCE`, forwarding, `IfConv`); 14-GPR IRC; Ring-0 SIP confinement & `.ix.cert` mode `0x02`. |
| **5. Self-Compiling a Zero-`libc` STARK Verifier (`OuterCompiled`)** | 1.5 pp | Two-limb `2xUInt32` Goldilocks arithmetic, defunctionalized pure-`UInt32` BLAKE3, bounded structural recursion, framed `ByteArray` ABI, semantic equivalence theorem, and verification-time TCB elimination. |
| **6. Backward-Sound Multi-Field `Aiur` Circuit Backend** | 3.5 pp | Multi-field AIR + LogUp semantics; call-depth acyclicity (`Depth`, SCC ranking, 24-bit gaps, depth omission); shape unboxing & Steensgaard containers; `&D<d>` pointer-boxed ADTs + $O(1)$ `ptrEq` soundness & exact completeness; `FuelErase`, `SplitFastpath`, prefix-sum chip grouping, $K$-lane vectorization, degree-3 lowering, and compiling `IxCK` into `IxVM`. |
| **7. Evaluation** | 3.0 pp | 34-workload $\times$ 10-compiler native benchmark suite (5 workload classes, pure-vs-GMP bignum stratification, unboxed-array pass ablations, compile/recheck overhead & `.text` sizes), `OuterCompiled` latency/size, and `IxVM` compiled-vs-hand-written proof-LOC (`>640x`) & FFT/crypto circuit ablations. |
| **8. Related Work, Limitations, & Conclusion** | 1.5 pp | Detailed contrast with CompCert, CakeML, CertiCoq, Perceus/Koka, `leanc`, Sail/Vellvm, and zkDSL compilers (CirC, Noir, Cairo, Lurk/Lair); explicit limitations and conclusion. |
| **Total Main Text** | **20.0 pp** | *(References outside page limit)* |
