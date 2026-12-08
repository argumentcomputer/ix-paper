# The Ix Programming Language (`IxPL`): companion paper outline (Post-v0.5)

Status: refocused companion-paper outline, **2026-11-29**. Following the
consolidation of **`IxCK`**, **`IxVM`**, and **`IxCC` / `IxCCAiur`** into our
flagship v0.5 paper *"Ix: But It Does Fit in the Margin! zkSNARKs of Formal
Proofs with Certified Compilation"* ([outline.md](outline.md)), this
second paper is **deferred past the v0.5 alpha launch** and focuses cleanly on
Ix as a **standalone, Lean-4-compatible, content-addressed programming language
and collaborative/agentic theorem-proving environment**.

**Clean Division of Labor with Paper 1 ([outline.md](outline.md)):**
- **Paper 1 (v0.5 alpha) owns:** Ixon wire format (`(0, 5)` + §7 binary circuit
  metadata), Mathlib-free `IxCK`, `IxCC` core produce-and-recheck compiler
  (`Ixon → Fir → {Formal Aiur, x86-64}`), single-source compiled `IxVM`,
  19-shape `ix_aggr` & Dynamic Circuit Linking (`verifySoundShipped` +
  statement-only `ElabClaim`), `CertiFRI`, and 0%-Go 3-endpoint compression.
- **Paper 2 (this outline, post-v0.5) owns:**
  1. The **100% pure, total, deterministic frontend (`Ix.Frontend`)** with
     order-free Tarjan SCC scheduling, elaboration-time canonicalization,
     surgery-free auxiliary synthesis, declarative macros, deterministic
     reflective tactics, and whole-library `ArgumentFLT` migration;
  2. **Content-addressed & agentic software engineering:** pure commutative
     type-contract-preserving merges (**`IxVCS`**), 4-tier content-addressed
     caching + Iroh P2P (**`IxStore`**), and the **`Lane`** multi-agent
     parallel theorem-proving workbench unified over `IxVCS` + `IxStore`;
  3. **Surface resource & circuit language design and metatheory:**
     zero-lexer-pollution scoped **`open scoped Ix.Modes`** backed by the
     64.2k-LOC certified source mode checker (**`IxCK/Resource`**), ergonomic
     **`open scoped Ix.Circuit`** (`checked def`, `@[interned]` / `@[memo]`
     dual-backend attributes retiring `IxCK/Kernel/Cached/`), and two-layer
     trust separation; and
  4. **Self-hosting & systems flagships:** compiling `IxCK` itself through
     `IxCC`, full Mathlib-scale `IxCCAiur`-compiled `ElabClaim`, a Ring-0 SIP
     monitor (**`IxOS`**), and full-scale `ArgumentFLT` benchmarks.

**Working Title:** The Ix Programming Language
**Working Subtitle:** Content-Addressed, Resource-Disciplined, and Agent-Native
Software Engineering over Dependent Types

**Authors:** J.C. Burnham, G.A. Barreto, A.L. Paulino, S.B. Burnham

---

## The paper's core argument

Dependent-type proof assistants like Lean 4 excel at formal specification and
proof, yet remain difficult to scale for multi-developer and multi-agent
software engineering because of three structural friction points:

1. **Nominal build cascades and fragile text merges:** File- and name-based
   compilation triggers global `.olean` rebuild cascades across patch releases,
   while text-based VCS creates false merge conflicts across irrelevant proof
   rewrites and silently breaks downstream proofs when upstream definitions
   drift.
2. **Imperative, uncertifiable elaboration:** Large C++/metaprogramming
   elaborators prevent pure deterministic replay, declaration-granular caching,
   and certified in-circuit statement elaboration at Mathlib scale.
3. **Lack of non-invasive resource and dual-target programming ergonomics:**
   Existing dependent-type systems either lack substructural ownership/memory
   contracts or break source compatibility with mainstream proof ecosystems
   (Lean 4 / Mathlib).

**IxPL resolves all three directly on top of Paper 1's certified Ixon/`IxCK`/`IxCC` core:**
- **Pure, order-free, content-addressed frontend (`Ix.Frontend`):** Zero
  `partial`/`unsafe`/`IO`/`@[extern]` (Closure Certification Gate: 6,615
  constants, `bad = 0`), 3-pass Tarjan SCC scheduling (no `mutual` blocks),
  elaboration-time mutual/constructor canonicalization eliminating ~80k LOC of
  post-elaboration surgery (`AuxLayout`), content-addressed `#<64-hex>` syntax
  & programmable `IxImportMap`s, pure formatter round-trip, and axiom-free
  reflective decision tactics (`norm_num`, `ring`, `omega`).
- **Semantic VCS, 4-tier store, and multi-agent proving (`IxVCS`, `IxStore`, `Lane`):**
  Commutative, idempotent, type-contract-preserving 2/3-way merges (`IxVCS`,
  absorbing `Prop` proof conflicts automatically via proof irrelevance and
  splitting unsafe body changes into well-typed `#merge` expressions); 4-tier
  RAM/Warm-`mmap`/Cold-`zstd` `.ixs`/`.ixsp` storage + BLAKE3-verified Iroh
  P2P (`IxStore`); and the `Lane` multi-agent parallel theorem-proving
  workbench (logical lane overlays, capability-delegated workers, prefix-cached
  `prove-session`, unified over `IxVCS` + `IxStore`).
- **Zero-lexer-pollution substructural & circuit surface (`Ix.Modes`, `IxCK/Resource`, `Ix.Circuit`):**
  Opt-in `@borrowed`, `@unique`, `@once`, `@erased`, `@shared`, `let @borrow`,
  `@[no_rc]`, `@[no_alloc]`, `@[bounded_stack]` adding zero tokens to Lean's
  global `TokenTable`, backed by the 64.2k-LOC certified operational mode
  checker (`IxCK/Resource`: `checkSound : accept -> ModeSafe`, closing the
  Idris-2 result-contract relabelling hole) while remaining untrusted hints to
  `IxCC`; paired with ergonomic `open scoped Ix.Circuit` (`checked def` over
  Paper 1's `guess`, plus `@[interned]` / `@[memo]` dual-backend attributes).

---

## Page budget

Target **12–14 pages ACM `acmart`** (PLDI / ICFP / POPL / OOPSLA ready, or ~16
pages single-column archival preprint).

| Section | Pages | Organizing question |
|---|---:|---|
| 1. Introduction and design philosophy (incl. Abstract) | 1.50 | Why build a content-addressed, Lean-compatible, agent-native language on top of Paper 1's certified core? |
| 2. Pure total frontend & Lean 4 compatibility (`Ix.Frontend`) | 2.50 | How does a 100% pure, total frontend parse, schedule, canonicalize, and elaborate Lean-compatible code without `IO` or post-elaboration surgery? |
| 3. Semantic VCS, 4-tier storage, & agentic proving (`IxVCS`, `IxStore`, `Lane`) | 2.50 | How do content addressing, dependent types, and logical lanes enable commutative type-contract-preserving merges, declaration-granular caching, and parallel agentic proving? |
| 4. Non-invasive substructural & dual-target surface (`Ix.Modes`, `IxCK/Resource`, `Ix.Circuit`) | 2.50 | How do `@`-modes, verified operational mode checking, `checked def`, and `@[interned]`/`@[memo]` coexist with Lean 4 without lexer pollution or TCB bloat? |
| 5. Self-hosting & systems flagships (`ArgumentFLT`, `IxCK`, `IxOS`, full `ElabClaim`) | 1.75 | How do IxPL's frontend, modes, and Paper 1's `IxCC`/`IxCCAiur` compose on real large-scale systems? |
| 6. Evaluation (`Ix.Frontend`, `IxVCS`, `IxStore`, `Lane`, `ArgumentFLT`, `IxCK`/`IxOS`) | 2.50 | What throughput, cache hit rates, merge conflict reductions, and systems performance does IxPL deliver in practice? |
| 7. Related work, limitations, & conclusion | 1.25 | How does IxPL compare to Lean 4, Unison, Idris 2/QTT, Koka/Perceus, Pijul, Pantograph/LeanDojo, and Singularity SIPs? |
| **Total (main text)** | **14.50** | *(References + Appendices outside limit)* |

---

## Section-by-section sketch (retaining verified technical detail)

### 1. Introduction and design philosophy — 1.50 pages
- Three principles: content-addressed from the elaborator down, Lean-compatible
  by default with opt-in resource/circuit discipline, and agent-native
  collaboration backed by Paper 1's certified `IxCK`/`IxCC`/`IxVM` triad.
- Brief architectural summary pointing to [outline.md](outline.md) for Ixon's
  wire format, `IxCK`'s ZFC model, `IxCC`'s backend passes, and `IxVM`'s ZK
  proving stack.

### 2. Pure total frontend & Lean 4 compatibility (`Ix.Frontend`) — 2.50 pages
- **Purity by construction (18 modules, 19.6k LOC):** Closure Certification
  Gate (`6,615` transitive constants, `bad = 0`, zero `partial`/`unsafe`/`IO`/
  `@[extern]`); strictly-spine-evaluated Red-Black `NameMap`/`NameSet`,
  balanced `CharSegTree` ($O(\log N)$ char indexing without proof terms),
  reverse-list `SyntaxStack`, numeric `SyntaxKind` (`1..141`), single-pass
  De Bruijn ops, explicit WHNF forcing.
- **Freestanding parser & declarative macros:** Pure `IxParserEnv` (`Trie`
  maximal-munch), dynamic `infixl`/`notation`/`syntax`/`macro`/`macro_rules`,
  first-class `#<64-hex>` references, `import Mod @ #<64-hex>`, and
  programmable `IxImportMap`.
- **Order-free Tarjan SCC scheduler & surgery-free `AuxGen`:** 3-pass
  `ScopeSnapshot` + `sigRefs`/`bodyRefs`/`carrierRefs` + cycle-safe typeclass
  instance edges (`addInstanceSchedulingEdges`); in-elaborator structural
  constructor sorting & mutual-block partition refinement before recursor
  synthesis (eliminating ~80k LOC `AuxLayout`).
- **Bidirectional elaboration & deterministic reflective tactics:** `IxElabM`,
  `DelayedMVarAssign`, higher-order pattern & universe unification,
  `synthInstance?`, `where`/`let rec` lowering, `deriving`, diamond `extends` +
  `Coe`, $O(1)$ pure snapshot tactic engine (`Tactic.lean`), and axiom-free
  reflective `norm_num`/`ring`/`omega` (replacing `_Ix.decideCert`).
- **Lean 4 fidelity:** Bit-for-bit 32-byte Ixon address parity with Lean 4 on
  `flt_pinned` and `FermatLastTheorem` (`@Eq.refl Bool true`) + pure formatter
  round-trip.

### 3. Semantic VCS, 4-tier storage, & agentic proving (`IxVCS`, `IxStore`, `Lane`) — 2.50 pages
- **`IxVCS` (`Merge.lean`, 1.4k LOC):** Pure 3-level merge calculus inside the
  Closure Certification Gate: (1) declaration-level pushout with canonical
  32-byte Merkle ordering (`orig.#merge._1`/`._2` + `#merge` syntax) proving
  strict commutativity & idempotence; (2) `Prop` proof-irrelevance absorption
  (zero proof conflicts!), `isDefEq` absorption, and typechecked keyed 3-way
  AST splice for `match`/structures; (3) 3-way type-contract-preserving merge
  (`mergeSource3`, Cases A–D: fast-forwarding body changes *only* when all
  callers and `by rfl` proofs on the other branch still typecheck).
- **`IxStore` 4-tier storage & Iroh P2P:** Tier 0 RAM `DashMap` (~50 ns),
  Tier 1 Warm 8-byte-aligned `.ixs`+`.ixsp` `mmap` (~200 ns, 256-bucket fanout,
  zero syscalls), Tier 2 Cold per-entry `zstd` `.ixs`+`.ixsp` (3–5× smaller,
  ~2–5 µs), Tier 3 atomic loose landing zone; zero-duplication `.ixe` hardlink
  ingest; BLAKE3-verified QUIC/NAT-traversing Iroh P2P.
- **`Lane` multi-agent theorem-proving workbench (`lane`, 5.1k LOC Lean + 186
  LOC Rust FFI):** Decentralized client compilation + centralized repository-local
  logical lane overlays (`.lane/server.sock`), capability-isolated delegated
  worker sessions (`lane delegate`), semantic proof queries (`goals`, `context`,
  `premises`, `extract-goal`), prefix-cached `lane prove-session`, journaled
  merges, and unification of `Lane` directly over `Ix.Frontend` + `IxVCS` +
  `IxStore` (replacing file-level merge rejection & `.olean` caching with
  declaration-level semantic merges & content-addressed caching).

The [IxDE product sketch](ixde.md) follows two developers using these primitives to evaluate a proposed change and review their agents' work.

### 4. Non-invasive substructural & dual-target surface (`Ix.Modes`, `IxCK/Resource`, `Ix.Circuit`) — 2.50 pages
- **Zero-`TokenTable` scoped `@`-modes (`open scoped Ix.Modes`):**
  `atomic ("@" >> checkNoWsBefore ... >> nonReservedSymbol w)` adding zero
  global tokens; bijective wire algebra (`28` `AllMode`s in `BinderNode` high
  5 bits, `8` `LetMode`s in `Expr.let`, `FieldMode`, `DefAsserts`); clean
  erasure to Lean's kernel.
- **Certified source mode checker (`IxCK/Resource/`, 25 files, 64.2k LOC):**
  Operational CBV reference semantics `runR` (`irr`, `imm`, `leaf`, `val`),
  4 runtime violations (`erasedRead`, `revokedUse`, `borrowEscape`,
  `onceReentry`), closing the Idris-2 result-contract relabelling hole,
  3 audited theorems (`defaultOk`, `readsRespectErasure`, `checkSound` strictly
  on standard axioms), and D16 two-layer distrust (`IxCC` treats modes strictly
  as untrusted hints verified by `Own.Plain.checkOwned`).
- **Ergonomic `open scoped Ix.Circuit` & dual-backend attributes:** Sugar
  (`checked def ... witness ... satisfying ... unique by ...`) over Paper 1's
  `guess f c θ [θc]` + unhashed Ixon §7 binary circuit metadata, plus
  **`@[interned]`** (inductive arena hash-consing on x86-64 ↔ `WidthROM` on
  Aiur) and **`@[memo]`** (compiler-generated call cache on x86-64 ↔
  `QueryTable` on Aiur) retiring `IxCK/Kernel/Cached/` + `Verify/Cached/` so
  pure Lean programs compile performantly to *both* x86-64 and Formal Aiur from
  one source.

### 5. Self-hosting & systems flagships (`ArgumentFLT`, `IxCK`, `IxOS`, full `ElabClaim`) — 1.75 pages
- **`ArgumentFLT`:** Multi-module migration of AnthropicFLT inside
  `Ix.Frontend` + `IxStore` + `IxVCS` + `Lane`, demonstrating declaration-granular
  build caching and proof-irrelevance merge conflict elimination at scale.
- **Self-hosting `IxCK` (`IxCK-1..3`) & full Mathlib-scale `ElabClaim`:**
  Compiling `IxCK` itself natively via `IxCC` (`checkDeclsPure`) and compiling
  full `Ix.Frontend` statement elaboration via `IxCCAiur` (scaling Paper 1's
  statement-only `ElabClaim` to Mathlib hierarchies).
- **`IxOS` Ring-0 SIP Monitor (`IxOS-1..3`):** Fuel-metered, zero-MMU-dependent
  multi-SIP software isolation built on Paper 1's zero-indirect-call `Ring0`
  theorems (`admittedRing0Sip_multi_sip_frame`) and `@[no_alloc]`/`@[bounded_stack]`.

### 6. Evaluation — 2.50 pages
- `Ix.Frontend` throughput, bit-for-bit Lean 4 parity, and `ArgumentFLT`
  incremental rebuild/caching benchmarks.
- `IxVCS` semantic merge evaluation (commutativity, idempotence, proof-conflict
  elimination rate, type-contract safety catch rate) and `IxStore` 4-tier
  latency/compression + Iroh P2P transfer.
- `Lane` multi-agent parallel proving speedup (`prove-session` prefix caching,
  concurrent worker scaling, unified `Lane`-over-`IxVCS` merge rates).
- `Ix.Modes` / `@[interned]` / `@[memo]` usability & annotation overhead +
  `IxCK` self-hosting & `IxOS` SIP performance.

### 7. Related work, limitations, & conclusion — 1.25 pages
- Comparison table across Lean 4, Idris 2/QTT, Unison, HashMath, Koka/Perceus,
  Rust, Linear Haskell, Pijul/Darcs, Pantograph/LeanDojo, and Singularity SIPs.
- Honest limitations (general `IO`/monadic effects, full Mathlib tactic
  ecosystem parity, Sail x86-64 agreement) and conclusion.

---

## Post-v0.5 Execution Checklist (Paper 2 — Deferred Past v0.5 Alpha)

- [ ] Unify `Ix.Frontend` legacy sigils onto `open scoped Ix.Modes` + `IxCK.Resource.check` and 2-byte `(0, 5)` wire version headers.
- [ ] Replace `@_Ix.decideCert` with axiom-free reflective `norm_num` / `ring` / `omega` checkers.
- [ ] Unify `Lane` (currently standalone Lean 4.33.0 over stock `Lean.Elab.runFrontend`) directly over `Ix.Frontend` + `IxVCS` + `IxStore`.
- [ ] Mechanize `IxVCS` commutativity/idempotence/type-contract metatheory in Lean 4.
- [ ] Implement `@[interned]` and `@[memo]` in `IxCC`'s x86-64 backend (retiring `IxCK/Kernel/Cached/`).
- [ ] Complete flagship scale evaluations: `ArgumentFLT`, self-hosted `IxCK` (`checkDeclsPure`), `IxOS-1..3` SIP monitor, and Mathlib-scale `IxCCAiur` `ElabClaim`.
- [ ] Pin uniform hardware benchmarks across `Ix.Frontend`, `IxVCS`, `IxStore`, `Lane`, and flagships, then draft `paper_ixpl.tex`.
