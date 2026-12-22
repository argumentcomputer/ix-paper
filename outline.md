# Ix: But It Does Fit in the Margin!
*Argument-Carrying Code with Certified zkSTARK Compilation*

## Abstract

Around 1637, Fermat wrote a note in the margin of Diophantus's *Arithmetica* claiming that (1) $a^n + b^n = c^n$ has no positive integer solutions for $n > 2$ and (2) he possessed a "marvelous proof" too large for that margin. Wiles proved (1) in 1994, and Anthropic PBC formalized it in Lean in 2026 using AI. As autoformalization makes proofs abundant, verification becomes a bottleneck. Succinct zero-knowledge arguments of Lean 4 typechecking refute (2), enabling efficient privacy-preserving deployment of formal proofs in resource-limited contexts and realizing a practical "argument-carrying code" instantiation of Necula and Lee's proof-carrying code paradigm.

We present Ix, an argument-carrying code system. Ix lowers Lean declarations to Ix Objective Notation (IxON), an $\alpha$-invariant, content-addressed format checked by the Ix Certified Kernel (IxCK), proven consistent relative to $\mathsf{ZFC}$ with countably many inaccessible cardinals, alongside certified elaboration binding a Lean syntax subset directly to IxON commitments. The Ix Certified Compiler (IxCC) compiles IxON to zero-`libc` x86-64 binaries and AIR circuits via Aiur, a multi-field verified zkDSL. Compiling IxCK through IxCC yields IxVM-C (paired with an independently verified hand-authored circuit twin, IxVM-A), a certified universal zkVM supporting recursive aggregation of dynamically linked circuits under a fixed verifying key. Over CertiFRI, a Lean-verified STARK protocol on Goldilocks $\mathbb{F}_{p^3}$, IxVM compresses Mathlib typechecking into a sub-500 KiB zkSTARK in 46 to 63 minutes on one Blackwell GPU, with 123–124-bit classical ROM and 61.5-bit post-quantum QROM security. Pairing-based zkSNARKs reach sub-kilobyte proofs via trusted setups but are quantum-insecure. Instead, Ix amortizes an aggregated zkSTARK via transparent Merkle inclusion: a 256-theorem table gives each a 257-byte path, while a practically unlimited $2^{64}$-theorem table gives a 2 KiB path. Fermat could have indeed fit evidence of his "marvelous proof" in his margin!

## Introduction

Propositions can be much smaller than their proofs. A simply stated theorem of one line can require hundreds of pages of justification. Yet despite this asymmetry between a proposition and its proof, in formal logic, proving and verifying are, over a concrete proof[^proof-search], *symmetric*: A typechecker must perform the same work on behalf of a proposer or a validator.

[^proof-search]: Constructing such a proof artifact may require a proposer to
    perform unbounded work, of course.

In 1670, Samuel de Fermat published the collected papers of his father, the mathematician Pierre de Fermat, including a curious note written in a copy of Bachet's 1621 edition of Diophantus's *Arithmetica*:

> It is impossible to separate a cube into two cubes, or a fourth power into two
fourth powers, or in general, any power higher than the second, into two like
powers. I have discovered a truly marvelous proof of this, which this margin is
too narrow to contain.

This note makes two claims, both intriguing. The first claim, which has since come to be known as "Fermat's Last Theorem", states that $a^n + b^n = c^n$ has no whole number solutions for $a, b, c$ all greater than $0$ and $n > 2$. This deceptively elementary statement puzzled mathematicians for centuries, until finally yielding to Andrew Wiles in 1994. Surprisingly, for such an elementary property of natural numbers, the proof of Fermat's Last Theorem required advanced modern mathematics, including theories of elliptic curves, well beyond the intellectual infrastructure of Fermat's time.

But it is the second claim which has truly driven mathematic's long fascination with Fermat's Last Theorem: His confident assertion of a "truly marvelous proof", the demure declination by appeal to the margin, and the mystery of what his proof could have been, and whether it was right! Given what we now know about the Wiles proof, it seems probable that Fermat was in error, but for centuries the mathematical eye could imagine, just out of frame, a scrap of paper (Fermat does not make it sound like the proof was all that *much* bigger than the margin) with something wonderful on it. Alas for the size of the margin!

Here, aptly to the tradition of the theorem, we examine Fermat's Marginal Claim using wildly anachronistic mathematical tools to show that, regardless of what Fermat's supposed "marvelous proof" was, his margin was in fact sufficient to contain strong cryptographic evidence of its correctness. Specifically, even if Fermat could not have fit the entire proof "in the clear" in his Diophantine margin, he could certainly have fit a succinct zero-knowledge proof of his proof's correctness[^merkle-inclusion].

To be clear, on the theoretical basis, this result is a trivial composition of a computationally universal zkSNARK construction (of which there have been many) applied to the typechecker of a theorem proving system. Our contribution is a *specific* construction of such a protocol, implemented in the Lean programming language and proof assistant, with both extensive certification of correctness and security and practically useful performance. Additionally, our work touches on many other systems in programming languages, including certified compilation, content-addressing.

[^merkle-inclusion]: Or a Merkle path proving inclusion in the root of a zkSTARK, which is only able to fit in the margin on an *amortized* basis but has the great advantages of transparency and post-quantum security.

While we hope the reader finds our *marginal* presentation amusing, there are
serious consequences to our construction, particularly in an era where
artificial intelligence is now capable of autonomously (or nearly autonomously)
producing formal proofs to many storied problems in mathematics. A practical
method of certifying formal properties succinctly and in zero-knowledge offers
new primitives as we explore scientific questions of publication priority and
human understanding and engineering questions around how to secure production
systems.

Section 0 traces the convergence of dependent type theory and succinct proofs
and shows why naive zero-knowledge typechecking fails on both soundness and
claim composition. Sections 1 and 2 introduce the `IxON` content-addressed wire
representation (with mechanized structural-collapse and written-artifact
soundness) and the set-theoretically grounded `IxCK` kernel. Sections 3 through
5 build the `Aiur` circuit language, the `CertiFRI` post-quantum Multi-STARK
verifier, and the direct `IxVM-A` circuit kernel. Sections 6 and 7 introduce
the dual-target `IxCC` compiler (emitting zero-`libc` x86-64 binaries and `Aiur`
circuits) and compile `IxCK` itself into `IxVM-C`. Section 8 unifies recursive
shard aggregation, dynamic circuit linking, four-hop outer compression, and
whole-library GPU proving across both virtual machines. Finally, Sections 9 and
10 synthesize argument-carrying code and return to Fermat's 262-byte margin.

**Release 0.5 scope and the path to Ix 1.0.** This working draft documents and
evaluates **Ix Release 0.5**, a reproducible pre-1.0 snapshot of the stack
(`ix@f3530f17a7`, `CertiFRI@64a17ec8`): the $\alpha$-invariant `IxON v5` wire
format, the set-theoretically grounded `IxCK` kernel with uniform checked
inductives, the dual-target `IxCC` compiler (already shipping certified
`1.3–31.5 KB` zero-`libc` static x86-64 userspace ELFs under `seccomp` mode 2
with Mode `0x03` grounded counted-cells `.ix.cert` trailers, grounded
arbitrary-precision `Nat` arithmetic, automatic count-free static reuse, leaf
drops, and a backend `@[no_rc]` gate), both the hand-authored `IxVM-A` and
compiled `IxVM-C` Multi-STARK virtual machines with dynamically linked circuits
and certified statement elaboration, and `CertiFRI` Protocol `v6`/`v6-zk` at
123 to 124 bits of classical random-oracle security and 61.5 bits of
ideal-sponge quantum-random-oracle security. We release this 0.5 draft
alongside the pinned verifier toolchain and Fermat margin proof artifacts so
that external contributors can audit and exercise the end-to-end construction
immediately, ahead of a revised archival **Ix 1.0** edition of this paper.
Between 0.6 and 1.0, that revision will incorporate four extensions detailed in
the text: streamlining the `IxON` wire and container representation (§1);
migrating the transcript hash and extension field to Protocol `v7` (64-byte
BLAKE2b-512 over quintic Goldilocks $\mathbb{F}_{p^5}$) for Ix 1.0's 128-bit
post-quantum soundness, retiring the uncertified Rust prover in favor of a
certified prover compiled directly through `IxCC`, and composing the outer
shrinker with the Module-SIS `Akita` commitment scheme for sub-100 KiB
standalone post-quantum proofs (§4.3, alongside succinct STARK `.ix.cert`
executable certificates in §6.2); extending `IxCC` to a bare-metal,
hard-real-time `no-rc` embedded profile with completed source-level
`@[no_rc]`/`@[unique]` mode checking, no-allocator static-region and stack-only
execution under certified stack and WCET bounds, MMIO/volatile semantics, and
ARM/RISC-V backends (§6.2, §6.4); and publishing the assembled multi-toolchain
`TruthLib` proved library catalog (§9.2).

## 0 Background and Motivation

Around the same time as Andrew Wiles was working on his proof of Fermat's Last
Theorem, a group of researchers at the *Institut national de recherche en
sciences et technologies du numérique* (INRIA) released an interactive theorem
proving system, now called Rocq [^rocq]. While there are earlier examples of
mechanized theorem proving, such as De Bruijn's work on Automath in the 1960s,
Rocq approached formalization as a task for general *programming languages*,
rather for specialized logic calculators. This extended the
theoretical notion of the Curry-Howard correspondence between formal logic and
type theory to the practical, blurring the line between a proof of an abstract
mathematical proposition, such as the proof of the Four Color
Theorem[^four-color], and a functional program whose types certified its
invariants, such as the CompCert certified C compiler[^comp-cert].

[^rocq]: First released in 1989 as Coq, after Thierry Coquand's work on the
    Calculus of Constructions, and renamed Rocq in 2025 after INRIA's
    Rocquencourt campus.

Over the subsequent years, this idea of a single unified dependently-typed
system where the programmer performs mathematics in their types, and
the mathematician programs in their proofs, went on to influence both
popular industrial languages like OCaml, Haskell and Rust, as well as the
subsequent theorem proving systems like Lean. While heavily steeped in the
tradition of Rocq, Lean differs from it by defining a more minimal trusted
kernel, but with additional support for features like quotient typing and
first-class metaprogramming (unifying the term and tactics languages), and
greater integration with a modern developments in functional runtime[^perceus]
systems and compilation[^lcnf].

In 2026 [exact date], building on the *mathlib* formal mathematics library in Lean, and the
formalization work of Kevin Buzzard, researchers at Anthropic used their Claude
artificial intelligence system to complete a Lean formalization of Fermat Last's
Theorem. The proof, although over 13 million lines long, took Anthropic only
11 days. Over the following weeks, a wave of AI-assisted formal proofs
shook mathematics, not just for solved but unformalized theorems, but
proofs of many of the hardest, most famous open problems, such as Navier-Stokes,
the Riemann Hypothesis, the abc conjecture, etc.[^ai-proofs]

[^ai-proofs]: The mood of many is perhaps best captured by the November 25th blog post by Scott Aaronson, Schlumberger Centennial Chair of Computer Science at the University of Texas at Austin, titled [HOLY SHIT HOLY SHIT HOLY SHIT HOLY SHIT](https://scottaaronson.blog/?p=10379). [cite riemann, abc, etc proofs (you're going to want to hedge, but trust me, if you look up the recent news, you don't need to)]

Yet this sudden super-abundance of formal proofs also mechanises the asymmetry
between proposition and verification. The formal statement of Fermat's Last
Theorem in Lean is compact [detail]:

> def FermatLastTheorem : Prop := ∀ n : ℕ, n > 2 → ∀ a b c : ℕ, a ≠ 0 → b ≠ 0 → c ≠ 0 → a ^ n + b ^ n ≠ c ^ n

However, Anthropic's thirteen-million-line proof takes over five hours to build from scratch on a 96-core server, and independently rechecking its 37.8 GB kernel export requires half an hour and 40 GB of RAM with a fast external checker (`nanoda`), or nearly fifteen hours and 230 GB of RAM with Lean's reference `comparator`. Every verifier must either repeat that linear replay over the entire proof corpus in the clear, or fall back on trusting someone else's machine.

Another idea from the late 1980s offers a solution: In 1985, Goldwasser, Micali and Rackoff introduced *zero-knowledge* proofs, where a prover can interactively convince a verifier of some computational claim *without* revealing anything other than the fact of that claim. In 1986, Fiat and Shamir removed the interactivity requirement using *random oracle* model (instantiated in practice by cryptographic hash function). A few years later Kilian (1992) and Micali (1994) extended this work with probabilistic checking and Merkle trees to achieve *succinctness*, showing that in, principle, it was possible to compress an arbitrary nondeterministic computation into a succinct argument, without revealing *any* information about that computation other than the result. For more than two decades, general-purpose succinct arguments remained a curiosity, with astronomical proving costs too large for real programs. This began to change in the late 2010s, as the growth of blockchain networks funneled large amounts of capital into applied cryptographic research, driving innovations in zkSNARKs based on elliptic curves with pairings, Fast Reed-Solomon Interactive (FRI) proofs of proximity, lookup arguments, recursion, and much more, that have made succinct proving increasingly practical.

One of the most popular abstractions to emerge from this blockchain-fueled cryptography wave has been the *zero knowledge virtual machine (zkVM)[^zkvm]. While zero-knowledge protocols require hard-coding a particular computation to be proven as an arithmetic circuit, they would not be useful without allowing the prover to pass *arbitrary* inputs to that circuit. A clever idea, then, is to achieve universal computation on a single circuit by hardcoding the execution function of a Turing-complete instruction set, and then passing dynamically chosen programs as data inputs. Influenced by stack machine models providing universal smart-contract programmability in distributed consensus protocols, particularly Ethereum, many zkVM projects began by directly encoding Ethereum Virtual Machine semantics in their cryptography. Later systems adapted this directly to hardware instruction-set architectures like RISC-V, which can be directly output by compilers of popular programming languages like C, Go and Rust.

However, this zkVM approach introduces several problems. First, achieving universality through proving ISA execution incurs substantial overhead to emulate in algebraic fields constructs optimized for hardware. Second, zkVMs implicitly include compilation in their trust model. So while in principle, one could use e.g. a RISC-V zkVM to prove the execution of compiled Lean kernel binary, the performance cost for doing so is large, and the results are dubious from a soundness perspective.

The principle of explosion states *ex falso quodlibet*, from a contradiction, you can prove anything. In Lean, this is mechanized as:

```lean
def False.elim {C : Sort u} (h : False) : C := nomatch h
def absurd {a b : Prop} (h₁ : a) (h₂ : ¬a) : b := False.rec _ (h₂ h₁)
```

The effect is to allow you bootstrap any soundness bug in your trusted codebase
into a proof of any theorem. This is why some Lean kernels like `con-leche` go
to elaborate lengths to ground their consistency (whether you can produce a
`False` contradiction) in more fundamental set theory models[^zfc]. Still,
when a formal proof is distributed in the clear, it's usally pretty easy to
detect this kind of *explosion-attack*.

[^zfc]: If `con-leche`'s model of ZFC + omega inaccessibles is found
    inconsistent, then we have a *way* bigger crises on our hands than whether
    a theorem prover works.

Not so in zero-knowledge. There a bug in your kernel *or* anywhere else in your
trusted codebase that enables inhabitation of `False` is invisible. This
conditions any zk-proof produced by a Lean kernel implemented in Rust and compiled
to a RISC-V zkVM to be conditional on the soundness of the kernel, the Rust
compiler and LLVM. Especially in the agentic AI era, this is not a reasonable
assumption [cite LLVM issues page on github, and other LLVM soundness bugs,
including https://argument.xyz/blog/riscv-good-bad/][^sp1-hypercube].

[^sp1-hypercube]: Recent efforts such as `SP1` Hypercube verify RISC-V chip constraints in Lean 4, closing ISA-level under-constraint bugs, but leave both the guest typechecker's logical soundness and the unverified Rust/LLVM compiler toolchain inside the end-to-end TCB (even when compiling a verified Rust checker such as `con-ron`, because `rustc`/LLVM remains unverified between the two uncomposed specifications).

One way avoid explosion-attack surface in the compiler, as well as ISA overhead,
is by implementing an interpreter directly for a Lean kernel in ZK[^zk-smt]. This was the
approach taken by our previous Yatima prototype kernel built on the Lurk
zero-knowledge Lisp dialect[^yatima] (which first noted the Fermat-margin
premise in Lurk §5.2), although this still included
double-interpretation overhead and the Lurk interpreter in the TCB. A more
direct instantiation is the `zkPi` project of Laufer, Ozdemir, and Boneh
(which independently framed zero-knowledge typechecking around Fermat's margin
and content addressing), encoding a subset of Lean 3's typing rules directly
into hand-written R1CS constraints. Yet
this arguably presents *more* vulnerability to explosion, or at least its
appearance, since tens of thousands of algebraic constraints are quite brittle.
In principle, a Lean kernel implemented as an algebraic circuit could be lifted
into Lean and formally verified, but such an approach would be quite
expensive[^kernel-circuit]. Additionally, `zkPi` covers 14.1% of a 1,000-theorem
Lean 3 benchmark (omitting quotient types, universe polymorphism, and
$\eta$-conversion while monolithically inlining dependencies per circuit),
exhausts memory on Mathlib for lack of sharded recursion,
and leaks inductive types outside of zero-knowledge.

[^kernel-circuit]: As we will detail later, our IxVM-A circuit, which is not hand-written, but implemented in our `Aiur` first-order declarative zkDSL, took nearly half a million lines of Lean to certify (not including substantial other infrastructure).

[^zk-smt]: In simpler propositional and SMT settings, prior work has verified resolution certificates in verified native checkers (`cake_lpr`) or proved UNSAT and SMT traces via interactive VOLE-based zero-knowledge protocols (`ZK-UNSAT`, `ZKSMT`), which require a designated online verifier rather than producing publicly verifiable, composable certificates; dependent type theory with universes, inductive families, and definitional conversion further requires a full kernel evaluator.

This last issue points to a deeper flaw in most previous schemes to typecheck
Lean, or any proof language, in zero-knowledge: What do the claims actually
mean? In the Lean kernel, declarations are keyed by, and refer to one another
using, `Name`, a list of dot separated string or natural number components. Many
soundness attacks on Lean kernels exploit this property, since if you can use a
bug to make a given `Name` (particularly for primitives like `Quot` or `Nat`)
point to your own definition you can often force contradiction. This means that the standard Lean kernel *must* trust declarations it has previously admitted to
its environment map. This, in turn, makes the natural unit of typechecking the
*entire* environment, rather than the particular theorem, as you might expect.

Concretely, this means that if you compile e.g. `nanoda` to RISC-V and try to
prove typechecking of a particular theorem, what your claim actually says
instead is "This hash of a leanexport object typechecks", and then separately
you must show that that hash contains the particular theorem you care about. Two
such proofs *cannot* compose naively, since their environments may contain
contradictory entries keyed by the same `Name`. This greatly restricts the
prover design space, particularly with respect to sharding and proof reuse,
and also generates a veritable arsenal of user foot-guns.

Our solution in Ix is to remove `Name` from the TCB completely and use
cryptographic hashes instead.

## 1 The Ix Objective Notation (IxON)

To do this, Ix defines a new binary representation for kernel and TCB objects
called the Ix Objective Notation, or IxON for short, focusing on three
properties: α-invariance, compactness and content-addressing

### 1.1 α-invariance: Nameless Structure

The Lean kernel is essentially a small dependently-typed lambda calculus (Expr)
stratified by predicative type universes (Level). Here is a simplified view:


```lean
Level := zero | succ Level | max Level Level | imax Level Level | param (u : Name)

Expr := bvar (i : Nat)
   | sort Level
   | app Expr Expr
   | lam (x : Name) Expr Expr
   | forall (x : Name) Expr Expr 
   | letE (x : Name) Expr Expr Expr
   | proj   (T : Name) (field : Nat) Expr
   | const  (c : Name) (us : List Level) 
```

These expressions are packaged in top-level declarations called `Constant`s,
covering definitions, axioms, theorems, and inductive data types. These
`Constant` exist in an `Environment`, which is logically a map of `Name` to
`Constant`.

Although expressions natively use De Bruijn indices for bound variables, `Name`
is still used in many places, both semantically and as non-computational
metadata[^metadata].

[^metadata]: Some uses of Name, such as `BinderInfo` or `Expr.meta`, etc. are elided here for simplicity of presentation. For a complete view, please refer to the Ix [documentation](link) and [source](link

1. **Universe polymorphism** (`Level.param u`): A universe polymorphic Lean constant lists named universe parameters such as id.{u} vs. id.{v}, making two identical definitions distinct kernel objects solely because "u" ≠ "v". IxON replaces the parameter list with a `lvls : Nat` and replaces `Level.param u` with a positional index `Univ.var i (0 ≤ i < lvls)`. 
2. **Global references and mutual recursion** (`Expr.const`): When a Lean constant references another Lean constant, it does so using the dependency's `Name`. Ix replaces this with a cryptographic hash digest derived from the constants nameless structure. Lean also has a special case `mutual` block declaration for constants that reference one another. Ix breaks this cycle by hashing the entire mutual block as a unit, then replacing references with positional indexes in a new `Expr.recur mutIdx us`. The positional ordering for mutual blocks and inductives are source defined for performance and soundness reasons[^ordering], but Ix also has its own minimal frontend (used for proofs of syntactic elaboration) which defines a deterministic universal mutual block order.
3. **Projections and inductive recursor rules** (`proj T field s`): Lean has a notion of a `structure`, an inductive with a single constructor, and for efficiency uses a projection expression (rather than a recursor) to access structure fields. These projections encode the structure's name and matches recursor computation (ι-reduction) rules by constructor Name. IxON indexes both positionally (prj typeRefIdx field s and constructor index cidx).
4. Built-in kernel primitives: Even after user names vanish, Lean's kernel assigns special typing and reduction rules to built-in constants, such ash quotient reduction `(Quot.lift f h (Quot.mk r a) ≡ f a)` and hardware-accelerated Nat and String literals. A standard kernel recognizes these by string-matching "Quot.mk" or "Nat.add", but, as previously noted, spoofing those names is a classic source of unsoundness. IxON eliminates magic names in favor of a dynamic role-binding table (~5.1 kB covering 108 schematic roles). A prelude's concrete constants are verified once against structural specifications (checking, for example, that the constant playing the Nat role genuinely has zero and succ constructors of the right shape), rather than trusted by name. A naive approach of simply hard-coding primitives by structural cryptographic hash would require changing that hard-coding on every new Lean toolchain version, which does not always preserve structure of all primitives. The role-binding table, by contrast, allows a single Ix protocol version to be compatible with any equiconsistent Lean toolchain.

Any two Lean declarations with the same mathematical structure serialize to
identical IxON constants, regardless of the naming of source-level variables,
universes, modules, or aliases. On our pinned Mathlib 4 snapshot (`v4.34.1`,
commit `d13f23b7`; 783,115 Lean declarations expanding to 790,175 named constant
entries), $\alpha$-invariance collapses 12.8% of the library (more than 100,900
aliased or duplicate lemmas) into 689,237 unique anonymous constants (`2,410.1 MB` / `2.24 GiB`
as a role-bound `.ixe` bundle, $2.57\times$ smaller than `lean4export`'s
`6,184.4 MB` / `5.76 GiB` NDJSON stream and $4.92\times$ smaller on its `1,256.2 MB` anonymous checking prefix), directly saving work in the kernel and zero-knowledge
proving protocol.

However, Ix does not discard name-relevant and other display metadata, but
serializes it separately within the container, allowing faithful restoration of
the original Lean environment when importing IxON back into Lean.

[^ordering]: Lean automatically generates many auxiliary definitions which
encode source position information which would be cumbersome to safely rewrite.

### 1.2: Compactness: Efficient Serialization

Serialization is, in many modern programming contexts, a fairly relaxed topic.
Wasting a few bytes here and there is often not worth stressing about against
cheap terabytes of disk and gigabits per second of bandwidth. In a
zero-knowledge typechecker, however, serialization is high-energy explosive:
Bytecount directly drives finite-field trace rows, and hashing rounds, making it
one of the largest performance drivers in the whole protocol. Furthermore,
redundant encodings (such as trailing zero bytes) are not only parser
annoyances, but can cause a kind of Merkle *de-lamination* where one instance
of hash-separation rolls all downstream hashes. This can cause many kinds of
malevolent nastiness which this section is too narrow to fully describe[^ixon].

[^ixon]: Though we encourage you to read our defensive certification in the source.

IxON therefore defines a *bijective* formally verified wire codec where every valid object has a unique canonical byte sequence, combined with aggressive byte compression.

#### The `TagN` bijective integer code

At the byte level, an expression tree consists almost entirely of small variant
tags (`Expr` uses 4-bit headers, `Univ` uses 2-bit headers, and bare counts use
0 tag bits) paired with small non-negative integers. Rather than spending one
byte on an opcode and additional LEB128 continuation bytes on the integer, IxON
encodes every header, count, and index with a six-rung bijective code, `TagN(f)`
for $f \in \{0, 2, 4\}$ (proved bijective in `IxCK/Ixon/Verify/TagN.lean`)[^tagn-csimp].

[^tagn-csimp]: Every codec theorem reasons over a single parametric `TagN(f)` specification, while `@[csimp]` lemmas (proved by `rfl` in `IxCK/Ixon/Codec.lean`) swap in constant-folded specializations at $f \in \{0, 2, 4\}$ during compilation so runtime serialization executes pure bit-shifts without bignum `Nat.pow` allocation.

A `TagN(f)` value opens with one header byte `[tag : f bits][payload : r = 8 - f bits]`
followed by $0, 1, 2, 3, 4,$ or $8$ little-endian bytes. Letting $L$ and $M$
denote the top two payload bits:

- **Rung 1 ($L = 0$, 1 byte):** The low $r - 1$ header bits store $n \in [0, R_1)$
  inline, with $R_1 = 2^{r-1}$.
- **Rung 2 ($L = 1, M = 0$, 2 bytes):** The low $r - 2$ header bits (high part)
  and one trailing byte (low part) store $n - R_1$ for $n \in [R_1, R_2)$, with
  $R_2 = R_1 + 2^{r+6}$.
- **Rungs 3–6 ($L = 1, M = 1$, 3/4/5/9 bytes):** The low $r - 2$ header bits
  form a selector $c \in \{0, 1, 2, 3\}$ choosing $2, 3, 4,$ or $8$ trailing
  little-endian bytes that store $n - R_k$ across disjoint windows of width
  $2^{16}, 2^{24}, 2^{32},$ and $2^{64}$ (decoders reject $c \ge 4$ when
  $f < 4$, as well as 9-byte sums $\ge 2^{64}$).

| Instance | Wire role | Header split | 1 B ($[0, R_1)$) | 2 B ($[R_1, R_2)$) | 3 / 4 / 5 / 9 B |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `TagN(4)` | `Expr`, `Constant`, claim headers | 4b tag + 4b payload | $0\text{..}7$ | $8\text{..}1{,}031$ | $1{,}032\text{..}2^{64}-1$ |
| `TagN(2)` | `Univ` terms (4 wire tags) | 2b tag + 6b payload | $0\text{..}31$ | $32\text{..}4{,}127$ | $4{,}128\text{..}2^{64}-1$ |
| `TagN(0)` | Counts, indices, raw `UInt64` | 0b tag + 8b payload | $0\text{..}127$ | $128\text{..}16{,}511$ | $16{,}512\text{..}2^{64}-1$ |

Because each rung encodes an offset above the previous rung's ceiling, no
integer can be written at two different widths: every
$(t, n) \in [0, 2^f) \times [0, 2^{64})$ admits a unique byte sequence.

#### Telescope flattening and five-tuple constant factoring

Tactic-generated Lean proofs routinely repeat large implicit type arguments
dozens of times within a single theorem. Naively deduplicating subterms by
replacing every subexpression above a small size threshold with a global
cryptographic hash (as in HashMath) scatters 32-byte pseudorandom digests
throughout expression trees, destroying compression locality and inflating
zstd-compressed Mathlib bodies by $27.1\times$.

IxON keeps hashes out of expression interiors altogether. First, nested curried
applications ($f\; a_1 \dots a_k$), $\lambda$-abstractions, and $\forall$-telescopes
are flattened on the wire into single counted headers, saving $k - 1$ tag bytes
per spine (just as `Univ` folds chained `.succ` constructors into a single
`TagN(2)` count). Second, each top-level constant serializes as a self-contained
five-tuple $C = (I, S, R, U, B)$:

1. **Deduplicated references ($R$) and universes ($U$):** Each distinct external
   dependency address appears once in $R$, and each distinct universe expression
   appears once in $U$; internal `Expr.ref` and `Expr.sort` nodes index into $R$
   and $U$ via compact `TagN` integers rather than repeating 32-byte hashes or
   level trees.
2. **Verified local DAG sharing ($S$) and payload ($I$):** Repeated
   subexpressions across a constant's type and body are factored into a
   topologically ordered sharing vector $S$ and referenced via `Expr.share idx`
   (opcode `0xB`). Here `TagN(4)` pays off a second time: slots `S[0..7]` fall
   in Rung 1 and compile to single-byte references (`0xB0`..`0xB7`), whereas
   slots $8\text{..}1{,}031$ cost two bytes. Because each entry `S[i]` may
   reference only earlier entries $j < i$, any subterm promoted into the 1-byte
   tier must pull its own shared dependencies into `S[0..7]` ahead of it, while
   tiny subterms in two-byte slots can cost *more* to reference than to inline.
   IxON solves both problems with a Lean-verified three-phase optimizer
   (`IxSharingVerify`)[^sharing-opt], cutting raw constant bytes by 23.6%
   relative to heuristic DAG sharing.
3. **Bit-packed binder metadata ($B$):** Each binder's propositional-codomain
   tag (used by the kernel for proof irrelevance) and 5-bit substructural
   resource mode (an opt-in compilation annotation unused by kernel typing)
   pack into a side table $B$, occupying a single byte in the common case[^binder-meta].

[^sharing-opt]: Phase 1 selects candidate shared subterms under uniform reference width; Phase 2 runs a verified branch-and-bound search (`firstTier_spec` in `IxSharingVerify/TieredTier.lean`) for the maximum-frequency dependency-closed subset of size $\le 8$ to occupy `S[0..7]` (proved optimal across all valid topological orders up to Rung 2's $1{,}032$-entry ceiling by `allocate_optimal` in `TieredGuard.lean`); and Phase 3 runs exact dynamic programming against the assigned `TagN` widths to re-inline any entry that fails to pay for its slot (`TieredPhase3.lean`).

[^binder-meta]: We call $B$ *metadata* even though the kernel consults its low 3 bits (`PropWhen`) during conversion: whether a binder's codomain lands in `Prop` is uniquely determined by the term's types, so `PropWhen` adds no logical degrees of freedom and serves only as a validated sort-inference cache (syntactic `BinderInfo` implicitness lives outside the hashed constant in the display suffix). The high 5 bits encode opt-in substructural resource modes (defaulting to `0`, ignored by kernel typing and the set-theoretic model, and checked separately for `IxCC`; §6.1, §6.4).

Together, `TagN` and local five-tuple sharing make anonymous `IxON` constant
bodies (`ixon-v4` Segment 1–3 baseline) $4.8\times$ smaller under `zstd -19`
than Lean's `.olean` files ($2.1\times$ smaller as complete compressed archives,
while raw role-bound `ixon-v5` `.ixe` bundles occupy $248.5\text{ MiB}$ on
`Init+Std` and $2.24\text{ GiB}$ on `Mathlib`; Appendix A).

### 1.3 Content-Addressing for Composable Cryptographic Claims

With nominal noise removed (§1.1) and every constant mapped bijectively to a
compact byte sequence (§1.2), content addressing follows immediately: the
permanent global `Address` of any constant $C$ is its 256-bit BLAKE3 digest
$a = H(\operatorname{encode}(C))$, and the entries of its reference table $R$
are the 32-byte addresses of its direct dependencies. Finite sets of constants,
such as an environment batch or an assumption set, are likewise named by a
canonical, domain-separated BLAKE3 Merkle root (`0x00 || a` at sorted,
deduplicated leaves and `0x01 || l || r` at internal nodes, zero-padded on odd
layers)[^ixon-streamline]. A constant's 32-byte address therefore commits *transitively* to its
entire dependency cone, down to the axioms and role-bound primitives at its
leaves: no mutable environment map remains in the trusted base, and two proofs
produced on different machines or years apart agree on an imported definition
if and only if they cite the same 32-byte digest.

[^ixon-streamline]: `IxON` uses standard 256-bit BLAKE3 rather than field-locked algebraic sponges such as Poseidon2 ($10\text{--}70\times$ slower on CPUs across multi-gigabyte libraries, younger cryptanalytic surface, and permanently tied to one prime field), and hashed `Constant` payloads omit format-version bytes so mathematical addresses survive container upgrades; on the 0.6–1.0 roadmap, 65-byte prefix-tagged Merkle joins (`0x01 || l || r`, spilling 1 byte into a second 64-byte BLAKE3 block) streamline into 64-byte single-block keyed-IV joins (128-byte single-block `BLAKE2b-512` joins in Protocol `v7`).

The metadata serialization noted in §1.1 is implemented in the `.ixe`
environment container by placing an authenticated checking prefix (Segments
1–3: literal blobs, constants, and the advisory reducibility hints discussed in
§1.2) ahead of an unhashed metadata suffix (Segments 4–7: hierarchical display
names, binder implicitness flags, commitment openings, and optional prover
circuit schedules). Anonymous checkers and zero-knowledge provers stop after
Segment 3, whereas tools importing `IxON` back into Lean reattach Segments 4–5
to restore original module paths, variable names, and implicit binders.
Renaming a theorem, reorganizing a directory tree, or retuning a circuit
schedule therefore modifies only the suffix, leaving every 32-byte constant
address and Merkle root intact.

#### The IxON claim formats

Content addressing also solves the claim-granularity problem from §0. Rather
than asserting only that an opaque monolithic export file exited zero in a
checker, IxON defines a small, bijectively serialized language of cryptographic
claims (`Ix/Claim.lean`, `Ix/Ixon/ElabClaim.lean`). Every claim $q$ (itself
addressed by $d = H(\operatorname{encode}(q))$) opens with a `TagN(4)` `0xE`
header (`E3`..`E7` in Rung 1; `E8 00`..`E8 0B` in Rung 2) followed by a
two-byte checked scope `04 <validator>` naming the semantic regime under which
it was checked; wrapping a claim in a proof envelope simply swaps the `0xE`
header for its matching `0xF` proof tag and appends the proof bytes.

Kernel typing claims share a typing context $\kappa = (\text{spec}, \text{binding}, \text{axioms})$
of 65 bytes (or 97 bytes with user axioms), pairing the 32-byte primitive
specification digest `spec` and 32-byte prelude role-table digest `binding`
with an optional Merkle root `axioms` of any postulates used beyond Lean's
standard three (`propext`, `Classical.choice`, and `Quot.sound`). IxON draws a
strict line between *axioms* in $\kappa$ and *assumptions* $\alpha$ on a claim:
axioms are foundational postulates that remain permanently visible in $\kappa$
so no extra axiom can hide inside a zero-knowledge proof, whereas assumptions
$\alpha$ name ordinary unchecked dependencies meant to be discharged by other
proofs until $\alpha = \bot$.

| Tag | Variant | Wire payload after `04 <val>` scope | Size (B) | Semantic statement |
| :--- | :--- | :--- | :--- | :--- |
| `E4` | `Check` | $\kappa$, constant $a$, $\operatorname{Option}(A)$ $\alpha$ | $101\text{--}165$ | Constant $a$ typechecks under $\kappa$ assuming $\alpha$ ($101\text{ B}$ when $\alpha = \bot$, standard axioms). |
| `E5` | `CheckEnv` | $\kappa$, env root $r$, $\operatorname{Option}(A)$ $\alpha$ | $101\text{--}165$ | Every constant in Merkle root $r$ typechecks under $\kappa$ assuming $\alpha$. |
| `E3` | `Eval` | $\kappa$, input $a_{\text{in}}$, output $a_{\text{out}}$, $\operatorname{Option}(A)$ $\alpha$ | $133\text{--}197$ | $a_{\text{in}}$ typechecks and normalizes to $a_{\text{out}}$'s body under $\kappa$ assuming $\alpha$. |
| `E8 02` | `Binding` | spec digest $s$, role-table digest $\beta$ | $68$ | Role-binding table $\beta$ satisfies every structural primitive specification in $s$. |
| `E8 00` | `Catalog` | member-claim Merkle root $m$ | $36$ | Conjunction of unconditional `CheckEnv` claims across a (possibly non-equiconsistent) multi-toolchain collection of environments. |
| `E7` | `Contains` | tree root $r$, constant $a$ | $67$ | Constant $a$ is a leaf of the canonical Merkle tree rooted at $r$. |
| `E6` | `Reveal` | commitment $c$, bitmask record $F$, opt. binder digest $b$ | $36 + |F| (+32)$ | Committed constant behind $c = H(\mathtt{E1} \Vert s \Vert a)$ has the selected fields in $F$. |
| `E8 0B` | `ElabClaim` | `kind:u8`, `flags:u8`, `src`:$A$, `out`:$A$, opt. roots | $70\text{--}166$ | UTF-8 Lean surface source `src` elaborates to `IxON` constant or environment `out`. |
| `E8 05` | `Compile` | `env`:$A$, opt. $\beta$, `target`:$A$, `policy`, `arity`, `elf`:$A$ | $103+$ | `target` in `env` compiles via `IxCC` under `policy` to x86-64 ELF64 binary `elf`. |

These nine claim types factor verification and deployment into four composable
mechanisms:

1. **Sharded proving and assumption discharge (`Check`, `CheckEnv`, `Eval`, `Contains`).**
   One shard can prove a slice $r_2$ of Mathlib via `CheckEnv(κ, r₂, α)`
   assuming imports $\alpha$, while earlier shards prove the members of
   $\alpha$ unconditionally ($\alpha = \bot$). Recursive aggregation (Sections 5
   and 7) uses `Contains` witnesses to discharge $\alpha$ leaf-by-leaf by pure
   32-byte digest equality, enabling massive horizontal parallelism across a
   million-constant library without re-checking shared imports.
2. **Amortized role validation and cross-toolchain catalogs (`Binding`, `Catalog`).**
   Rather than re-verifying all 108 prelude primitive roles inside every shard,
   individual `Check` and `CheckEnv` shards can assume their role table (marked
   in the validator byte) and let aggregation discharge that obligation once
   against a single 68-byte `Binding` proof[^literal-class]. At the library
   level, `Catalog` claims join unconditional `CheckEnv` claims compiled under
   *different* Lean toolchains into one Merkle root without merging their
   primitive bindings or user-axiom sets, allowing even non-equiconsistent
   environments to coexist cleanly in one verified collection.
3. **Zero-knowledge selective revelation (`Reveal`).** When a proof term or
   program implementation must remain private, a prover commits to constant $a$
   under a 32-byte random salt $s$ as $c = H(\mathtt{E1} \Vert s \Vert a)$ and
   publishes a `Reveal` claim exposing only a bitmask-selected subset of $a$'s
   fields (rejecting unused mask bits to preserve wire bijectivity). Revealing
   that a hidden constant is a `safe` definition, for instance, takes 39 bytes;
   revealing its public theorem statement `typ` while keeping its proof `value`
   private lets a verifier check what was proved without seeing how.
4. **End-to-end surface and binary binding (`ElabClaim`, `Compile`).** Finally,
   `ElabClaim` bridges human-readable UTF-8 Lean syntax directly to the
   nameless `IxON` address $a$ checked by the kernel, while `Compile` binds
   that same `IxON` address in environment `env` to the BLAKE3 digest of a
   compiled x86-64 ELF64 executable (Section 6), tying source specification,
   mathematical proof, and machine code together through shared content
   addresses.

[^literal-class]: Two Lean toolchains whose preludes differ only in library helpers referenced explicitly by address still typecheck the exact same `IxON` constants; only the subset of roles to which the kernel fabricates implicit references (literals and the three standard axioms) must match. Aggregation can therefore weaken $\kappa.\text{binding}$ to a *literal-compatibility class* digest (`E8 04`), allowing proofs to compose cleanly across minor Lean releases.

### 1.4 Structural Collapse, Display Metadata, and Written-Artifact Soundness

Collapsing named Lean declarations into nameless `IxON` objects raises a subtle
verification obligation: whenever two source constants `c₁ ≠ c₂` share identical
$\alpha$-erased structure, export identifies them under a single content address.
`Ix.Cert` (`Ix/Cert/CompileCorrectProof.lean`, `CompileCorrect.lean`,
`CompileWritten.lean`, `StrongCommutation.lean`, and
`Ix/LeanIngress/NominalQuotient.lean`) mechanizes forward Lean-to-`IxON`
compilation (`compileCorrect`, universe-`0` `compileCorrect_mutualBlockAligned`),
strong alias commutation (`CommutesStrong.alias`), display-metadata invariance
(`compileCorrect_withDisplayMetadata`), conditional finalization and Segment 7
`CircuitMeta` written-artifact transfer (`compileCorrect_finalizedChecked`,
`compileWritten_sound_checked`), and conditional nominal model pullbacks
(`CompileCorrect.nominalBridgeAt`, `CompileCorrect.nominalPullback`).

## 2 The Ix Certified Kernel (IxCK)

Lean's small-kernel architecture has fostered a diverse ecosystem of independent
typecheckers, ranging from standalone implementations in other host languages
(`trepplein`, `nanoda`) and environment replayers (`lean4checker`) to mechanized
developments such as Carneiro's `lean4lean`, the Lean FRO's `con-leche` (led by
Joachim Breitner), and `con-leche`'s Aeneas-verified Rust port `con-ron`. Among
these, `con-leche` fits our needs directly because it proves in pure Lean (with
zero dependency on Mathlib) that every accepted environment admits a
set-theoretic model in which `False` is empty. That semantic guarantee is the
natural antidote to §0's zero-knowledge explosion attack, and we build the **Ix
Certified Kernel (`IxCK`)** as a substantial fork and extension of `con-leche`
(modifying 402 of 445 inherited modules and adding over 220 new modules under
`IxCK/`).

### 2.1 Set-Theoretic Foundations from `con-leche`

From `con-leche`, `IxCK` inherits both its foundational consistency theorem and
its core two-phase checking architecture (`IxCK/Kernel/MainTheorem.lean`).
Rather than tying soundness to a particular operational reduction trace, `IxCK`
works polymorphically over any universe $V$ satisfying the axioms of
$\mathsf{ZFC}$ extended with a countable $\omega$-chain of Grothendieck
universes $U_0 \in U_1 \in \cdots$, instantiated in pure Lean by Aczel's `VSet`
construction (`VSet.OmegaUniverses`) and calibrated against Carneiro's
formalization of Lean's metatheory (`OmegaInaccessibles`, i.e., $\mathsf{ZFC}$
with countably many inaccessible cardinals)[^checker-bootstrap].

[^checker-bootstrap]: By Gödel's second incompleteness theorem, a full $\omega$-chain inside one Lean type (`VSet.OmegaUniverses`) must remain an explicit consistency-strength hypothesis (calibrated one-way via $U_n := V_{\lambda_n}$ from Carneiro's `OmegaInaccessibles` and metatheoretically via Gödel's $L$), whereas every finite $n$-universe truncation (`FiniteSetTheory n`) is unconditionally inhabited inside Lean's universe hierarchy. Because `IxCK`'s own soundness proof is checked by Lean, CI guards against single-checker circularity by replaying the entire proof closure (`propext`, `Classical.choice`, and `Quot.sound` only; zero custom axioms, `native_decide`/`bv_decide`, or `sorry`) through both Lean's independent `replayFromImports` kernel replayer and the standalone `ixck` binary itself.

`IxCK` also retains `con-leche`'s two-phase declaration fold (`checkDecls`):
because theorems in Lean are opaque to definitional unfolding (only their
statements ever participate in subsequent type comparisons), the checker
installs each theorem immediately by its *statement* and verifies its proof body
in a parallel second phase as a discardable realizability witness, while using
the validated `PropWhen` binder annotations from §1.2 to dispatch proof
irrelevance without re-inferring codomain sorts.

While `IxCK`'s logical consistency theorem requires only `con-leche`'s three
core typing laws, `IxON` claims (§1.3) and `IxCC` compilation (§6.1) also reason
about functional evaluation and erased operational values. We therefore extend
the semantic model with a fourteen-law value-denotation interface covering
$\delta$-, $\iota$-, and structure-projection reductions, structure and
unit-like $\eta$-laws, and `Nat` literal and arithmetic semantics, which
directly grounds Lean-to-`IxON` export pullback, `IxCC`'s source semantics, and
`EvalAbi` dynamic circuit linking (whereas standalone `Eval` claims in Release
0.5 certify kernel admission of their constants without yet wiring a mechanized
normalization-endpoint theorem; Appendix C). To keep massive tactic-generated terms tractable without
blowing out universe normalization or native call stacks, `IxCK` further adds
Yoan Géran's sublevel decision procedure for `(param, max)` universe
inequalities, DAG-memoized universe comparisons, and constant-stack tail-stepped
reduction and conversion loops swapped in via proved `@[csimp]` equivalences.

### 2.2 Byte-Level `IxON` Admission, Schematic Roles, and Tiered Safety

Upstream `con-leche` checks text-based `lean4export` NDJSON streams past an
external parser and relies on JSON pin lists for built-in `Nat` operations.
`IxCK` drops NDJSON altogether and pushes its verified boundary all the way out
to raw `IxON` bytes (`IxCK/Kernel/Admission/Theorems.lean`). Its public entry
point, `checkBytes`, ingests the serialized 108-role binding table (`E8 03`,
supporting Lean toolchains `v4.29` through `v4.36` via structural specifications
rather than hardcoded hashes) together with the constant and literal blob tables
from `.ixe` Segments 1–3:

> **Theorem 1 (`IxCK` byte-level soundness).** *Let $V$ be any universe
> satisfying $\mathsf{ZFC}$ with an $\omega$-chain of Grothendieck universes
> (such as `VSet` under `VSet.OmegaUniverses`). For any hash function $H$, if
> `checkBytes` accepts a role-binding section and `.ixe` Segment 1–3 record and
> blob tables decoding to an environment $E$, then: (i) every stored record,
> blob, and role binding is authentic under $H$, canonically encoded, and
> satisfies all 108 primitive structural specifications; (ii) $E$'s logical
> declarations admit a set-theoretic model $\mathcal{M} \in \mathsf{Model}_V(E)$;
> and (iii) when user axioms are disallowed (`allowUser = false`, admitting at
> most Lean's three standard axioms `propext`, `Classical.choice`, and
> `Quot.sound`), no logical constant in $E$ inhabits the `False` role
> (`checkBytes_has_model`, `checkBytes_no_proof_of_False`).*

Companion forward-export theorems (`Ix.Cert.ReaderStreamsTrace.compileCorrect`)
prove that lowering a nominal Lean 4 environment into `IxON` lands faithfully on
its $\alpha$-quotient and pulls the set-theoretic model $\mathcal{M}$ back to
the original named declarations. Notice also a subtle quantification in
Theorem 1: for a monolithic `.ixe` bundle, `checkBytes` enforces key uniqueness
(`UniqueKeys`) across the single in-memory table, making the decoded record map
functional so that model existence holds *for every function $H$*. When
verification is instead split across independent prover shards (§5.2), each
shard checks only its local table slice, so recursive `ix_aggr` composition
additionally relies on witness-local BLAKE3 binding and hash acyclicity
(`Blake3BindingOn` and `HashAcyclicity`) to prevent distinct shards from binding
incompatible or cyclic records to a shared 32-byte import address.

Real Lean libraries such as `Init`, `Std`, and `Mathlib` also mix pure
mathematics with operational code marked `partial` (unproved termination) or
`unsafe` (which grants access to raw pointer operations, non-positive
`unsafe inductive` types, and an internal compiler axiom
`lcProof : ∀ p : Prop, p` backing `unsafeCast`), alongside five compiler-trust
declarations (`Lean.trustCompiler`, `Lean.ofReduceBool`, `Lean.ofReduceNat`,
`Lean.reduceBool`, and `Lean.reduceNat`). Admitting or unfolding non-`safe`
definitions inside the logical kernel would inhabit `False` and collapse
soundness; stock `lean4export` avoids them by stripping all `partial` and
`unsafe` declarations from its NDJSON export (`721,845` safe-only declarations
on Mathlib `v4.36.0`). Because `.ixe` bundles package complete executable Lean
libraries for both proving and `IxCC` compilation, `IxCK` retains them and
partitions verification through *tiered admission* (`checkBytesTiered`):

1. **The logical (`safe`) tier** receives Theorem 1's set-theoretic model and
   zero-knowledge `IxVM` claim guarantees. It is strictly quarantined: `IxCK`
   tolerates Lean's five compiler-trust declarations (and unused `sorryAx`) only
   as inert entries that install nothing and decline on use, and refuses any
   `safe` declaration that references them or any `partial`/`unsafe` constant.
2. **The typing (`partial`/`unsafe`) tier** *does* typecheck operational
   `partial` and `unsafe` definitions, staging them along Lean's
   `safe < partial < unsafe` lattice while keeping tier bodies opaque against
   potentially diverging $\delta$-unfolding. Because non-`safe` constants admit
   no set-theoretic model, they carry syntactic typing guarantees (`TypedIn`)
   without semantic or cryptographic `CheckEnv` soundness guarantees, and the
   typing tier declines non-positive `unsafe inductive` blocks as well as
   `unsafe` definitions whose types rely on unfolding another `unsafe`
   definition.

On a dedicated CPU host (AWS `r8i.16xlarge`, Intel Xeon 6975P-C, 32 physical
cores) with no proving, networking, or GPU dependencies, direct-`.ixe` `ixck`
checks all 100,402 unique constants of Lean 4's `Init+Std` core libraries
(`248.5 MiB` / `260.6 MB` role-bound `.ixe`; 100% of safe declarations plus
922 typing-tier constants) in 45.9 seconds across 16 threads (`71.3 s` at 4t,
`4.10 GiB` RSS; `12.6 s` at 16t / `26.0 s` at 4t via `IxCC`-compiled
`ixck-native`). On our full `Mathlib` snapshot (`783,115` Lean declarations /
689,237 unique constants in a `2.24 GiB` `.ixe`), `ixck check --anon` checks
**100% (`778,669 / 778,669`) of `safe` declarations** plus `partial` and
`unsafe` typing-tier declarations (`682,679 / 682,884 = 99.970%` unique
constants, **zero rejections**) in **4 minutes 40 seconds** (`279.6 s`,
`23.5 GiB` RSS) at 32 threads (`9m 16s` / `25.9m` CPU at 4t), while
`ixck-native` (`IxCK.Kernel.Native`, `--isa modern --par-ind`) checks all
`624,970` safe declaration and parallel inductive tasks in **2 minutes 55
seconds** (`174.8 s`, `20.04 GiB` RSS) at 32 threads (`3m 32s` at 16t) and
**8.02 minutes** (`26.7m` CPU) in **`15.12 GiB` RSS** at the Lean Kernel
Arena's 4-thread, $\le 16$ GiB parity budget (`2.95x` W / `2.48x` C vs.
same-host `con-leche` `2.72m` W / `10.8m` C, and `1.26–1.55x` less CPU time
than official C++ `leanchecker` `33.7m` and `lean4lean` `40.1m`; Ix 1.0 targets
`con-ron`-class throughput via the SoA `DualArena` `con-ix` checker + streaming
`.ixe` ingress + Mode-`0x03` `ThreadShell`).

| Checker (Host) | Verified Boundary & Soundness Scope | Norm. Virt. CPU | Task CPU / Wall | Peak RSS |
| :--- | :--- | ---: | ---: | ---: |
| **`IxCK`** (`--anon`, Lean 4) | Raw `.ixe` BLAKE3 byte auth + 108-role spec + ZFC model + opaque typing tier (`783k` decls) | `~82 m` (`~88 m` w/ auth) | `55.1 m` / **`4.57 m` 32w** | `25.5 GiB` |
| `con-leche` (Lean 4) | ZFC set-theoretic model over unauthenticated NDJSON (`722k` safe-only decls) | `16.8 m` | `11.3 m` CPU (4t) | `4.9 GiB` |
| `con-ron` (Rust) | ZFC model via Aeneas refinement of `con-leche` (NDJSON, safe-only) | `9.53 m` | `6.4 m` CPU (4t) | `4.2 GiB` |
| `con-agua` (x86-64) | ZFC model via Kraken x86 refinement of `con-ron` (NDJSON, safe-only) | `10.9 m` | `7.8 m` CPU (4t) | `10.4 GiB` |
| `ind-models` (Lean/C++) | Inductive model re-derivation atop unverified C++ kernel (NDJSON, safe-only) | `36.0 m` | `19.8 m` CPU (1t) | `6.0 GiB` |
| `lean4lean` (Lean 4) | Partial metatheory in Lean 4 (7 Arena false rejects; NDJSON, safe-only) | `40.3 m` | `40.1 m` CPU (1t) | `9.9 GiB` |
| `leanchecker` (C++, *unver.*) | Reference Lean `v4.35` C++ kernel; no soundness proof (NDJSON, safe-only) | `33.5 m` | `39.3 m` CPU (1t) | `9.9 GiB` |
| `leck` / `lean-jl` (*unver.*) | Unverified Rust/Julia NbE checkers; no soundness proof (NDJSON, safe-only) | `0.81–1.18 m` | `0.40 m` wall (4t) | `1.6–11.4 GiB` |

Normalized to the Lean Kernel Arena's virtual CPU metric (`retired instructions / 6e9`, scaled on AWS KVM from `IxCK`'s `55.1 m` checking CPU via `con-leche`'s `16.8 / 11.3 = 1.49x` Lean ratio), `IxCK` expends `~4.9x` `con-leche`'s per-constant CPU cycles (`~1.4x` `lean4lean` and C++ `leanchecker`) to verify bijective `TagN` wire bounds, self-contained per-constant sharing tables ($S, R, U, B$ for sharded Merkle proving), 108 primitive specifications, 4,220 typing-tier definitions, and tail-stepped reduction structured for `IxCCAiur` circuit compilation, while completing checking in `4.57 m` across 32 cores (`8.93 m` with BLAKE3 byte authentication). Even so, local checking remains symmetric: every validator must replay the corpus for themselves. Breaking that symmetry requires expressing verification as an algebraic circuit and proving its execution with a succinct post-quantum argument, starting with the circuit language itself.

## 3 The Aiur Circuit Language

Existing approaches to programming zero-knowledge circuits force an unpleasant
choice when applied to a recursive symbolic algorithm like a typechecker.
Traditional circuit DSLs (such as Circom, Halo2, or Noir) avoid instruction-set
emulation by compiling expressions directly into polynomial wires, but require
all control flow and recursion to be statically unrolled to a fixed bound at
compile time, an impossibility for dependent type reduction whose recursion
depth depends entirely on the input term. General-purpose RISC-V zkVMs support
unbounded data-dependent recursion, but pay for it by proving a fetch-decode-ALU
cycle and byte-addressed RAM lookup on every machine instruction.

**`Aiur`** (evolving from our earlier Lurk and Lair systems) takes a middle
path: a formally verified, first-order functional circuit language, parametric
over prime fields $\mathbb{F}_p$ (supporting Goldilocks, BN254, and BLS12-381
scalars), with algebraic data types (`enum`), tuples, pattern matching,
immutable pointer allocation (`&T` and `*p`), and unbounded general recursion,
embedded directly in Lean 4:

```rust
enum List { Nil, Cons(Field, &List) }

fn sum(xs: List) -> Field {
  match xs {
    List::Nil => 0,
    List::Cons(x, tail) => x + sum(*tail),
  }
}
```

### 3.1 Functions as Chips, Calls as Lookups, and Hash-Free Memory

Rather than unrolling `sum` into one monolithic grid or stepping a program
counter through instructions, `Aiur` compiles each reachable function (or merged
group of small functions sharing a layout) into its own Algebraic Intermediate
Representation (AIR) table, or *chip*. Each active row of `sum`'s chip witnesses
one `(input, output)` evaluation of `sum`:

- **Selective branching without wasted work:** Inside a chip, mutually exclusive
  prefix-sum selector columns activate only the polynomial constraints of the
  `match` arm taken on that row. Untaken branches neither execute nor emit
  spurious recursive subcalls.
- **LogUp call bus and native memoization:** Function calls across or within
  chips are not wired horizontally; instead, caller rows *demand* `(fn_id, args,
  ret)` tuples and callee rows *provide* them on a shared logarithmic-derivative
  lookup bus (`LogUp`) evaluated over a field extension. Every callee row
  carries an integer multiplicity $m$: if a proof check evaluates the same
  subcall 500 times, the callee chip records a *single* row with $m = 500$,
  making function-level call memoization a zero-overhead algebraic primitive.
- **Hash-free pointer heap (`ROM`):** In our earlier Lurk/Yatima system,
  representing inductive trees via content-addressed pointers required running
  an in-circuit cryptographic hash on every `cons` allocation. `Aiur` eliminates
  in-circuit heap hashing entirely: `&v` allocates into an immutable,
  deduplicated read-only memory (`ROM`) table indexed by sequential field
  elements, `*p` is a single LogUp lookup on the `ROM` channel, and because
  equal structured values share one canonical address, structural equality on
  arbitrarily deep trees (`ptr_eq(p, q)`) collapses to $O(1)$ field equality on
  their pointers.

### 3.2 Preventing Self-Justifying Recursion Cycles

Replacing unrolled call stacks with a lookup bus introduces a subtle soundness
trap. Consider a non-terminating function:

```rust
fn loop(x: Field) -> Field { loop(x) }
```

In a naive lookup-bus architecture, a dishonest prover could place a single row
in `loop`'s table asserting `loop(7) = 42` with multiplicity $1$. That row
provides `loop(7) = 42` once on the call bus, its body demands `loop(7) = 42`
once on the call bus, the rational sum cancels to zero, every local constraint
holds, and a divergent call has just forged an arbitrary output out of thin air.
Even functions that diverge over the integers can cycle in $\mathbb{F}_p$ due to
modular wrap-around: in the Goldilocks field, for instance, $2$ has
multiplicative order $192$, so `f(x) = f(2 * x)` closes into a self-justifying
192-row ring (`Aiur/Examples/Depth.lean`).

`Aiur` closes this loophole statically and algebraically (`Aiur/Optimized/Depth/*`).
At compile time, `Aiur` decomposes the program's call graph into strongly
connected components (SCCs). Any SCC whose recursive calls decrease structurally
on an algebraic data type (such as `sum(*tail)` above, since immutable `ROM`
values are DAGs) cannot cycle and pays zero extra trace columns. Every
remaining recursive SCC receives a witness *call-depth* column constrained to
strictly decrease across intra-SCC calls via 24-bit limb range checks (sized so
that $N \cdot 2^{24} \le 2^{63} < p$ across a batch of $N$ rows, preventing
modular wrap-around). Because integers cannot strictly decrease around a cycle,
every accepted LogUp trace corresponds to a well-founded finite call tree.

### 3.3 Bidirectional Verification to Multi-STARK AIRs

In nearly all deployed zkDSLs, the compiler lowering high-level programs and
optimizations down to polynomial constraints sits unverified in the trusted
computing base. `Aiur` instead formalizes its entire semantics and lowering
pipeline in Lean 4 (`Aiur/`), covering typechecking, functional big-step
evaluation, canonical heap deduplication, function inlining, chip grouping,
call-depth acyclicity, and lowering to the concrete Multi-STARK AIR
representation (`MultiStarkSpec`, `MultiStarkBridge`, and
`MultiStarkBridgeForward`, including algebraic equivalence of LogUp lookup-group
repacking via `retune_batch_logup_equiv`).

Both directions are machine-checked (`propext`, `Classical.choice`, and
`Quot.sound` only; zero `sorry`):

1. **Backward soundness:** Any witness trace and LogUp bus balance satisfying
   the lowered Multi-STARK AIR constraints reconstructs a valid, terminating
   `Aiur` evaluation returning the claimed output (ruling out under-constrained
   circuit bugs).
2. **Forward completeness:** Every terminating `Aiur` evaluation within the
   $2^{39}$-row batch budget produces a satisfying Multi-STARK trace, including
   exact completeness for $O(1)$ `ptr_eq` over canonical heaps (ruling out
   over-constrained compiler passes that could wedge honest provers).

An `Aiur` program thus lowers with machine-checked fidelity to a family of
polynomial AIR tables coupled by LogUp rational sums. What remains is the
cryptographic proof system that convinces a succinct verifier those tables are
satisfied, under concrete classical and post-quantum security bounds.

## 4 The CertiFRI Protocol

An `Aiur` program lowers to a system of polynomial AIR tables coupled by LogUp
rational sums. To prove that a committed execution satisfies those equations
without trusting elliptic-curve pairings or a structured reference string, Ix
pairs `Aiur` with **`CertiFRI`**, a formally verified FRI polynomial commitment
and Multi-STARK verifier written in Lean 4 alongside an untrusted,
high-throughput Rust and CUDA prover (`multi-stark`, built atop Plonky3).

That division of labor exploits a basic asymmetry of cryptographic verification:
*soundness is purely a property of the verifier*. So long as the executable Lean
verifier accepts a byte string only when a valid witness satisfying every AIR
constraint and LogUp balance exists (up to a concrete error bound), the Rust and
CUDA prover can deploy aggressive systems optimizations completely outside the
soundness trusted computing base, including streaming GPU column panels,
on-device low-degree extension (LDE) regeneration to fit 96 GiB of VRAM,
reference-counted sharing of fixed preprocessed matrices, and three-tier
spilling across VRAM, host RAM, and disk.

Prior mechanized FRI developments (such as ArkLib, Garreta et al., and
Marmsoler) prove soundness for abstract mathematical Interactive Oracle Proofs
(IOPs). `CertiFRI` closes the gap from coding theory down to executable
byte-level Lean verifiers (`CertiFri/`, kept free of Mathlib dependencies so
downstream consumers need not import Mathlib, with all security proofs isolated
in `Proofs/`). Its theorems discharge 64-bit machine-word Goldilocks field
arithmetic ($p = 2^{64} - 2^{32} + 1$, with a kernel-evaluated Lucas primality
proof, two-adic primitive-root tables, and cubic extension
$\mathbb{F}_{p^3} = \mathbb{F}_p[X]/(X^3 - X - 1)$), Plonky3's pruned multi-batch
Merkle openings, fail-closed compact wire decoders, and 11-domain keyed BLAKE3
Fiat-Shamir transcripts.

### 4.1 Protocol `v6`: Cubic Goldilocks, Tensor FRI, and Stage-1 Pinning

Ix ships `CertiFRI`'s Multi-STARK Protocol `v6` (and its zero-knowledge sibling
`v6-zk`) over the cubic extension $\mathbb{F}_{p^3}$ ($|\mathbb{F}_{p^3}| \approx 2^{192}$).
Moving from Goldilocks's usual quadratic extension to the cubic extension is
forced by concrete security: because $p < 2^{64}$, $\mathbb{F}_{p^2}$ has
strictly fewer than $2^{128}$ elements, capping single-challenge Schwartz-Zippel
soundness below 128 bits (`negControl_fp2_below_128`). Over $\mathbb{F}_{p^3}$,
Protocol `v6` batches up to $2^{16} \times 2^{16} = 2^{32}$ column and point
openings using two-dimensional tensor weights (`FriBatching::Tensor`) across two
operating regimes:

- **High-throughput multi-shard batches:** Binary FRI folding at $4\times$
  blowup (`lb = 2`, 128 queries, 20-bit query grinding), tuned for fast parallel
  proving across hundreds of shards.
- **Compact sub-500 KiB single-shard proofs:** 8-ary FRI folding (`maxLogArity = 3`)
  at either $16\times$ blowup (`lb = 4`, 55 to 62 queries, 30- to 24-bit
  grinding across `compact`, `balanced`, and `fast` presets) or $32\times$
  blowup (`lb = 5`, 44 to 47 queries, 30- to 24-bit grinding), cutting Merkle
  opening bulk so an entire proof fits under half a megabyte.

At these query counts, verification operates beyond the unique-decoding radius
$\delta \le (1 - \rho)/2$, inside the *Johnson list-decoding regime*
($\rho < \theta^2$). `CertiFRI` proves correlated agreement in the Johnson
regime *unconditionally* over $\mathbb{F}_{p^3}$ (`curveListCA_fp3`), assuming
no unproved proximity-gap conjecture.

Operating in the Johnson regime across multiple `Aiur` chips and shards,
however, hits a real cryptographic obstacle on the LogUp bus. Within a single
chip, list decoding replaces a unique polynomial with a short list of at most
$L$ candidate codewords ($L \in [5, 18]$ across our presets), which merely
multiplies local constraint error by $L$. LogUp balance is different: the
verifier checks only that the *sum* of lookup accumulators across all $C$ active
circuits and $S$ shards equals zero. Because shards fork after the lookup
challenges $(\beta, \gamma)$ are drawn, an adversary can commit ambiguous
Stage-1 words agreeing equally well with two valid codewords and choose *per
shard* after seeing $(\beta, \gamma)$ to force an unbalanced batch to sum to
zero (a genuine attack below 128 bits across $\sim 256$ shards), while a naive
union bound over candidate choices loses $L^{C \cdot S}$ ($> 46$ bits even on 20
circuits in one shard).

Protocol `v6` eliminates this blowup without doubling FRI query counts through
*Stage-1 pinning* (`verifyBytesPinned`): immediately after absorbing the Stage-1
main-trace commitments, *before* sampling the LogUp challenges $(\beta, \gamma)$,
the transcript samples an out-of-domain pinning point $z_0 \in \mathbb{F}_{p^3}$
and requires every shard to open its Stage-1 columns at $z_0$. That single extra
opening pins each shard's candidate choice ahead of $(\beta, \gamma)$, restoring
full multi-circuit, multi-shard Johnson-regime integer lookup balance at
$(3/4)/2^{128}$ round-by-round error (tightened to $(3/4)/2^{133}$ under
trace-height guards; single-shard outer compact proofs share one FRI query set
and need no separate pinning point).

### 4.2 Classical, Post-Quantum, and Zero-Knowledge Bounds

Every theorem in `CertiFRI`'s security audit (`Audit128/` and `Audit05Qrom64.lean`)
is locked via `#guard_msgs` to Lean's three standard axioms (`propext`,
`Classical.choice`, and `Quot.sound`), with zero `sorry` and zero `native_decide`:

| Security Property | Proved Bound | Model | Scope in Protocol `v6` / `v6-zk` |
| :--- | :--- | :--- | :--- |
| IOP round-by-round (full-cap) | $128\text{ b}$ ($(3/4)\cdot 2^{-128}$) | Algebraic IOP, Johnson | Full-cap inner `v6` ($\le 2^{30}$ rows) and all six `lb = 4, 5` outer presets |
| IOP round-by-round (guarded) | $133\text{ b}$ ($(3/4)\cdot 2^{-133}$) | Algebraic IOP, Johnson | Height-guarded inner `v6` ($\le 2^{23}$ rows) and capped `lb = 4` outer presets |
| Byte-level classical soundness | $124\text{ b}$ ($123.7\text{ b}$ ZK; $123\text{ b}$ 2-run) | Classical byte-level ROM | Executable byte verifiers, charging keygen + adversary + verifier hashing work $T$ |
| Classical 32-byte sponge ceiling | $127.71\text{ b}$ | Classical byte-level ROM | Proved ceiling ($\frac{3}{2} N^2 / 2^{256} > 1$ at $N = 2^{128}$) for any 32-B digest |
| Post-quantum soundness (full-cap) | $61.5\text{ b}$ ($\le \frac{7}{8} M^2 / 2^{123}$) | Standard QRO (ideal sponge) | Full-cap inner `v6` ($\le 2^{30}$ rows) and all transparent & hiding `lb = 4, 5` outer presets |
| Post-quantum soundness (guarded) | $64.0\text{ b}$ ($\le (M / 2^{64})^2$) | Standard QRO (ideal sponge) | Direct inner batches ($\le 2^{23}$ rows, $\le 4{,}096$ shards) and capped `lb = 4` outer presets |
| Quantum hash & field ceilings | $84\text{ b}$ BHT / $83\text{ b}$ CMS19 / $<100\text{ b}$ $\mathbb{F}_{p^3}$ | QROM | Proved ceilings on 32-byte BLAKE3 collisions and $\mathbb{F}_{p^3}$ challenge entropy |

- **Classical byte-level ROM soundness:** Incremental sponge chaining bounds
  transcript collision probability by $\frac{3}{2} N^2 / 2^{256}$, independently
  of shard count and FRI round depth. Lifting the 128-bit and 133-bit IOP bounds
  through prefix-free byte-transcript encoding, exact field rejection sampling,
  and explicit fixed-trace key-generation query budgets (`BitsCorollaries.lean`)
  yields $T / 2^{124}$ single-run soundness for transparent byte verifiers
  ($123.7$ bits for hiding `v6-zk`, and $123$ bits across two-run/multi-run
  compositions), within four bits of the proved $127.71$-bit collision ceiling
  of a 32-byte digest.
- **Post-quantum standard-QRO soundness:** `CertiFRI` mechanizes Zhandry's
  compressed-oracle equivalence (`StdEquiv.lean`) directly against a concrete
  finite ideal-sponge and Merkle oracle under honest pre-adversary key
  generation (`StarkPinnedQrom.lean`, `GoldilocksExt3QromCompact.lean`). Against
  total quantum query budget $M = Q + N_v + 2N_T$, full-capacity inner batches
  and all `lb = 4` and `lb = 5` transparent and hiding outer presets achieve
  $61.5$-bit security (tightening to $64.0$ bits on height-guarded `lb = 2` and
  `lb = 4` shapes), requiring $\sim 2^{62}\text{--}2^{64}$ quantum queries on par
  with NIST Category 1 Grover search against AES-128. To our knowledge, no other
  deployed STARK verifier carries a machine-checked post-quantum QROM proof.
- **Zero-knowledge (`v6-zk`) and constructive ceilings:** Single-shard hiding
  proofs blind witness columns by $(X^N - 1)b(X)$, slice telescoping quotients,
  mask cross-circuit LogUp boundary accumulators ($A'_p = A_p + \mu_p$), add
  four FRI randomizer columns, and salt Merkle leaves with 32 random bytes.
  `CertiFRI` proves exact zero-total-variation algebraic HVZK outside a
  closed-form bad-challenge set of probability $3/p^2 + k_{\text{open}}/p^3 \approx 2^{-126.4}$
  across multi-height circuits and multi-arity FRI roll-ins
  (`hiding_hvzk_heights_fri`), classical-ROM salted-leaf HVZK, and an adaptive
  programmable-ROM privacy game after fixed-trace key generation
  (`WholeProofPer.Generated.privacy`, bounding query-dependent salt and digest
  leakage by $(Q_1 + Q_2)/2^{185}$)[^zk-sweep]. Two production boundaries remain
  outside that mechanized simulator: the Rust prover's deterministic keyed
  BLAKE3-CTR salt derivation, and public active-circuit masks and trace heights
  (which may reveal coarse witness size).
- **Constructive security ceilings:** `CertiFRI` also proves constructive
  negative controls establishing Protocol `v6`'s exact upper bounds: 127.71 bits
  for any 32-byte classical sponge, 84.0/83.0 bits (BHT/CMS19) for quantum
  collision search against 32-byte BLAKE3 digests, and $<100$ bits in the QROM
  for cubic Goldilocks $\mathbb{F}_{p^3}$ challenge entropy.

[^zk-sweep]: Formalizing the multi-height hiding game also surfaced subtle parameter boundary conditions via proved *unsatisfiability* lemmas (`Audit128/ZeroKnowledge.lean`): across a key's full 18 allowable trace heights ($\log_2 N \in [9, 26]$), the boundary-mask degree budget requires $18q + 4 \le 1024$, which holds for `compact-lb4` ($q = 55$, giving $994 \le 1024$) and all `lb = 5` presets ($q \in \{44, 45, 47\}$), while failing at $q = 58$ ($1048$) and $q = 62$ ($1120$).

### 4.3 Protocol `v7`, `Akita` Compression, and the Ix 1.0 Roadmap

Protocol `v6`'s proved ceilings isolate the two exact parameter bottlenecks
standing between Release 0.5's 61.5–64.0-bit post-quantum bound and full
128-bit post-quantum soundness: 32-byte digest width and 192-bit
$\mathbb{F}_{p^3}$ challenge entropy. Our Ix 1.0 architecture pairs an upgraded
128-bit post-quantum STARK layer (**Protocol `v7`**, already prototyped and
machine-checked in `CertiFRI` under Lean's three standard axioms; Appendix C)
with a lattice-based outer polynomial commitment step:

1. **128-bit post-quantum STARKs (Protocol `v7` / `v7-zk`):** Replaces 32-byte
   BLAKE3 with 64-byte RFC 7693 BLAKE2b-512 across 15 personalization domains,
   lifts challenges and Stage-1 pinning to 320-bit quintic Goldilocks
   $\mathbb{F}_{p^5} = \mathbb{F}_p[X]/(X^5 - 3)$ (irreducibility certified via
   Kummer's criterion), and raises FRI query budgets (`lb = 3, q = 174` inner;
   `lb = 4, q = 130` outer, `qpow = 28`), achieving $\le ((Q + N_v) / 2^{128})^2$
   quantum forgery probability under Zhandry's compressed-oracle BCS lift.
2. **Sub-100 KiB post-quantum compression via `Akita`:** Adapts `Akita`
   (Module-SIS lattice PCS) as the final outer compression step in place of a
   terminal FRI hop, committing and opening the outer `CertiFRI` verifier trace
   with succinct lattice arguments rather than wide 64-byte Merkle-FRI paths.
   Although Akita itself is not zero-knowledge, compressing a hiding `v6-zk` or
   `v7-zk` outer zkSTARK with Akita *preserves zero-knowledge over the
   underlying `IxON` claim*, because the Akita witness consists solely of the
   already-simulatable public byte transcript and deterministic verifier trace
   of the hiding zkSTARK.

With an expressive verified circuit language (`Aiur`) and a mechanized
post-quantum Multi-STARK verifier (`CertiFRI`), we have the cryptographic
machinery needed to build a certified zero-knowledge virtual machine for `IxON`.

## 5 The Ix Virtual Machine in Aiur (IxVM-A)

With `IxON` (§1), `IxCK` (§2), `Aiur` (§3), and `CertiFRI` (§4) in place, the
most direct way to build a certified zero-knowledge typechecker is to write an
`IxON` kernel directly in `Aiur` and prove in Lean 4 that every execution
accepted by the circuit implies `IxCK`'s set-theoretic consistency guarantee.
That direct construction is **`IxVM-A`** (`IxVM_A/`, spanning 63,725 lines of
`Aiur` across 150 modules, lowered to 243 Multi-STARK circuits), paired with the
pure-`Aiur` recursive aggregation and compression stack (§8) that scales
single-claim checking to million-constant libraries under a single fixed
verifying key.

`IxVM-A` implements `IxON` wire decoding, 108-role structural specification
checking (`Binding`), universe algebra, weak-head reduction, conversion,
checked four-pass inductive positivity and recursor generation, and selective
commitment opening (`Reveal`) directly as first-order `Aiur` functions over
Goldilocks field elements and in-circuit 11-domain BLAKE3 chips.

To rule out §0's explosion attack without trusting those 63,725 lines of circuit
code, `IxVM_A_Refinement/` (440,101 lines of Lean 4 across 669 modules) proves
an unconditional, zero-hypothesis refinement theorem
(`IxVM.Refinement.Endpoint.circuitComposed` in `Endpoint/ComposedResidual.lean`,
locked by `ConsistencyAudit.lean` to `propext`, `Classical.choice`, and
`Quot.sound` with zero `sorry`). Given an accepted `Aiur` derivation of a
`Binding` claim for role table $\beta$ and an accepted derivation of an
unconditional `Check` or `CheckEnv` claim citing $\beta$, `circuitComposed`
establishes a constructive dichotomy: *either* the finite set of BLAKE3 calls
observed across the two traces exhibits an explicit hash collision, *or* the
role table is well-formed and the claimed environment admits a set-theoretic
model $\mathcal{M} \in \mathsf{Model}_V(E)$ (`EnvModelNU`) in any Theorem 1
universe $V$, ruling out any proof of `False`.

## 6 The Ix Certified Compiler (IxCC)

By the goal we set out in the Introduction, it might look as though our work is
already finished. On a single Blackwell GPU, `IxVM-A` and its pinned aggregator
(`aggregation-a`) prove and aggregate all of Mathlib across 31 shards in 40
minutes 48 seconds (`2,447.8 s`), and four-hop outer compression brings the
total end-to-end run to **45 minutes 44 seconds** for a `402.4 KiB` transparent
STARK (or 47 minutes 52 seconds for a `464.5 KiB` hiding zkSTARK), backed by a
machine-checked circuit-refinement proof to `IxCK`'s set-theoretic model. If our
sole ambition were fitting pure mathematical theorems into Fermat's margin, we
could stop at `IxVM-A`.

Yet recall §0's Curry-Howard premise: Lean is not only a vehicle for abstract
theorems, it is a functional programming language whose types can specify the
behavior of real software. That observation connects our zero-knowledge stack to
a third idea from the 1990s. In 1997, George Necula and Peter Lee introduced
*proof-carrying code* (PCC), proposing that untrusted native binaries ship
alongside formal proofs that they obey a host's safety or correctness policy,
checked locally before execution so verified machine code can run at full
hardware speed without sandboxing overhead. Despite its elegance, classical PCC
largely stalled in practice on two obstacles: proofs of rich program properties
were large and had to be transmitted and rechecked in the clear, and proving
that *optimized native machine code* refined a high-level functional program
without pulling a C runtime, `libgmp`, and a garbage collector into the trusted
base was formidably hard. `IxVM-A` removes the first obstacle by compressing
`IxCK` proofs into succinct zero-knowledge arguments, yet leaves a gap between a
verified `IxON` definition and the machine code that actually executes on
silicon.

Attacking that second obstacle had begun as an independent side-project by one
of the authors: extending an `IxON` and `IxCK` variant with substructural
ownership and usage annotations (building on our earlier Quantitative Type
Theory implementation in `yatima-lang-alpha`[^qtt]) and pairing verified
compiler passes with Necula-style translation validation to emit standalone,
zero-`libc` x86-64 binaries carrying their own checkable compilation
certificates. Meanwhile, `IxVM-A` had hit a software-engineering wall of its
own: certifying 64,742 lines of hand-authored `Aiur` circuits against `IxCK`
required **487,940 lines of Lean refinement proofs across 810 modules**,
breaking thousands of lines of bespoke invariants on every circuit optimization
and offering no scalable path to certify new dynamically linked circuits (Shapes
17–18) or standalone native STARK verifiers. Because our native compiler already
lowered `IxON` to a clean, model-grounded first-order intermediate
representation (`Fir`), the two efforts converged on a natural experiment: could
a second backend lowering `Fir` to `Aiur` match the proving speed of
hand-written `IxVM-A`?

[^qtt]: Following McBride (2016) and Atkey (2018) on Quantitative Type Theory; see our earlier prototype at `https://github.com/argumentcomputer/yatima-lang-alpha`.

The result of that convergence is the **Ix Certified Compiler (`IxCC`)**, a
formally verified dual-target compiler written in Lean 4. Starting from
authenticated `IxON` declarations checked by `IxCK`, `IxCC` lowers pure Lean
programs through a shared four-stage front end (`IxON -> Src -> Lam -> Anf -> Fir`)
into typed first-order procedures with explicit value layouts and no indirect
calls (§6.1), before branching into two backends with complementary proof
obligations: *forward refinement* to standalone, zero-`libc` Linux x86-64 ELF64
executables (§6.2), and *backward soundness* (with forward completeness) to
`Aiur` Multi-STARK circuits (§6.3).

### 6.1 Substructural Modes, Produce-and-Recheck, and Set-Theoretic Grounding

To compile pure functional programs without a tracing garbage collector or C
runtime, `IxCC` cashes in the opt-in 5-bit substructural annotations packed into
`IxON`'s binder and constructor tables (§1.2). While `IxCK`'s logical
typechecker ignores those bits, the companion certified checker `IxCK.Resource`
verifies usage (`many`, `once`, `erased`), uniqueness, and lexical borrowing
modes against a four-monitor operational reference semantics, statically ruling
out reads of erased data, use-after-consume, escaping borrows, and re-entry of
`once` closures (with unannotated Lean 4 code defaulting to unrestricted `many`,
where the native backend infers Perceus reference counting and re-checks mode
annotations via `RcReplay` with two-layer distrust so `IxCK.Resource` stays
outside the machine-code TCB).

Rather than proving complex heuristic optimization algorithms correct directly,
`IxCC` structures compilation around a *produce-and-recheck* architecture that
blends CompCert-style universal pass verification ($\forall p$) with
Necula-style per-program translation validation: untrusted native *producers*
compute inlining, defunctionalization, static single assignment (SSA), register
coalescing, and circuit-grouping decisions alongside compact witnesses, while
small structurally recursive *recheckers* verified in Lean's kernel validate
each transformation (falling back to a simpler certified lowering if a witness
is rejected). Across the shared front end:

1. **Escape freedom and checked advice (`IxON -> Src`):** Static shape checking
   (`SrcShape`) proves that erased proofs, types, and universe levels never
   reach runtime values and that well-shaped programs never get stuck. Over the
   same syntax, a relational overlay (`SrcG`) supports kernel-checked witness
   advice (`guess f c θ`, carrying a proof
   $\theta : \forall xs\, y,\; c\, xs\, y = \mathrm{true} \to y = f\, xs$):
   native builds evaluate $f$ directly, whereas circuit builds can supply
   untrusted advice verified by $c$ without widening the TCB.
2. **Erasure and defunctionalization (`Src -> Lam -> Anf -> Fir`):** Guided by
   §1.2's `PropWhen` tags, `IxCC` erases propositions and universe parameters,
   flattens recursors and quotient lifters into pattern matches, applies
   A-normalization, partial-application specialization, and closed-world 0-CFA
   defunctionalization, and emits first-order `Fir` procedures with explicit
   value layouts and zero indirect calls.

Most verified functional compilers stop at an operational semantics for their
surface AST. `IxCCGrounding` (`rootSound_noCanon`) goes one step deeper,
connecting `Src` evaluation directly to Theorem 1's set-theoretic models
$\mathcal{M} \in \mathsf{Model}_V(E)$ without extra canonicity axioms:

> **Theorem 2 (`IxCC` dual-target soundness).** *Let $E$ be an `IxON`
> environment admitting a model $\mathcal{M} \in \mathsf{Model}_V(E)$, let $e$
> be a closed target term at a supported ground ABI (scalar or byte-stream
> inputs and ground output), and let $P$ be its lowered `Fir` program.*
>
> *(a) Native x86-64 forward refinement:* Under `IxCC`'s formal x86-64, static
> ELF64 loader, and five-syscall Linux models on the certified path, if the
> grounded executable verifier accepts binary $\mathcal{B}$ for $e$, every
> modeled execution trace $\tau$ of $\mathcal{B}$ stays confined to its static
> memory segments, invokes only modeled syscalls, never enters an unspecified
> state, and any output value $v$ denotes $[\![v]\!]_{\mathcal{M}} = [\![e]\!]_{\mathcal{M}}$
> in every set model $\mathcal{M}$.
>
> *(b) `Aiur` circuit backward soundness:* Under the certified Goldilocks
> pipeline's call-depth acyclicity, fuel-erasure floor ($\ge 2^{55}$), row-cap
> bound ($N \cdot 2^{24} < p$), and checked driver invariants, if $C$ is the
> `Aiur` circuit compiled from $P$, then for every valid memory table
> $\mathit{rom}$ and decoded inputs $x$ and outputs $y$, satisfying $C$'s
> Multi-STARK constraints implies a terminating evaluation $P(x) \Downarrow y$.

Notice why the two halves point in opposite directions: x86-64 hardware executes
deterministically on given inputs, so forward refinement suffices, whereas in
zero-knowledge an untrusted prover supplies the witness trace, requiring
backward soundness from satisfied polynomial constraints back to source
evaluation.

### 6.2 Zero-`libc` Native x86-64 Compilation and Self-Certifying Binaries

From `Fir`, the native backend lowers through ownership and Perceus
functional-but-in-place (FBIP) reference counting (`Own`, over a verified
71-size-class allocator, an iterative $O(1)$-stack pointer-reversal deallocator,
borrowed parameters, automatic count-free static reuse and leaf drops, a backend
`@[no_rc]` gate, and unboxed 8- to 64-bit scalar arrays), control-flow graphs (`Cfg`, including pure-Lean `IxMP` multi-precision
arithmetic removing `libgmp`), translation-validated SSA optimizations on `Lir`
(global value numbering, loop-invariant code motion, Granlund–Montgomery strength reduction,
store-to-load forwarding, bounds-check elimination, and verified conditional
moves), and iterated register coalescing across 13–14 general-purpose registers
targeting 288 unprivileged x86-64 instructions (`Xv -> X86 ELF64`).

Every emitted executable is a statically linked Linux ELF64 binary with fixed
`PT_LOAD` stack, heap, and guard-page segments, zero indirect jumps, zero `libc`
or `libgmp` dependencies, and at most five modeled syscalls (`prctl`, `seccomp`,
`read`, `write`, and `exit`, with no runtime `mmap`), differential-tested across
`80,408 / 80,408` live silicon instruction checks on Xeon 6975P-C hardware and
running as a `seccomp`-confined Linux user-mode process whose machine-checked
frame-isolation theorem (`admittedRing0Sip_multi_sip_frame`) also supports
Singularity-style Ring-0 software-isolated process (SIP) deployment. By default,
binaries embed a `.ix.cert` translation-validation trailer (`mode 0x01`)
independently rechecked by `ixcc verify-exe` (hashing the section-header-zeroed
ELF core to avoid self-referential cycles, and covering both `--rc on` plain and
`--rc on --opt` optimized routes under Mode `0x03`). On a dedicated AWS
`r8i.16xlarge` host (pinned Xeon 6975P-C core, 0 disturbed attempts, `6,470`
valid samples) across the complete 34/34 unified Mode-`0x03` (`--rc on --opt`,
`--nat-cells` default) benchmark suite against 9 peer compilers all run at full
`-O3` optimization (Appendix B)[^bignat-mode], `28/28` non-GMP paired
geometric-mean normalized execution times `IxCC / peer` ($<1.00\times$ favors
`IxCC`, lower is better) reach $0.46\times$ CakeML (27/28), $0.66\times$ Lean
4's `leanc -O3` (22/28), $0.82\times$ OCaml 5.4 (17/28), $0.96\times$ OxCaml
(16/28), $1.06\times$ CompCert (15/26), $1.09\times$ Koka on K2–K3 ($0.95\times$
across all 9/9 `process`), $1.37\times$ `Rust` at `opt-level=3` (beating `Rust`
on K3 symbolic trees at $0.84\times$; `#1` overall on `deriv` `18.09 ms` and
`foldl` `2.077 s`), $1.52\times$ `clang -O3` (beating `clang -O3` on K1 scalars
at $0.99\times$), and $1.63\times$ `gcc -O3`, while all `6/6` grounded `NatLib`
bignum benchmarks run at $0.07\times$ CakeML ($14.7\times$ faster across 4/6
completed within 600 s), yielding $0.36\times$ CakeML and an exact $1.00\times$
tie with Lean 4 across all `34/34` benchmarks combined. Across all six grounded
multi-core `ThreadShell` benchmarks (`7.9–31.5 KB` static ELFs), 24-core
self-speedups $T_1 / T_{24}$ reach $22.7\text{--}23.8\times$ on 5/6 kernels
(`#1` overall on `mt_nqueens`), beating OCaml ($0.72\times$ 5-bench /
$0.81\times$ 6-bench) and Lean 4 ($0.85\times$ / $0.83\times$) at 24 threads.

[^bignat-mode]: Six large tree/array fixtures currently exceed the 900 s compile budget under `--rc on --opt`. Explicit `Array UInt64` `BigNat`/`IxMP` limb operations are grounded end-to-end (`bigNat_binop_src_sound`) and pass `8,200 / 8,200` differential checks across `16–10,000` limbs (running in $0.08\text{--}0.42\times$ of Lean 4's runtime and within $1.69\text{--}1.76\times$ of GMP 6.3.0 assembly on `10,000`-limb predecessor and comparison operations), while six implicit-`Nat` ($\ge 2^{63}$) fixtures run on the `--replay-only --nat-cells` staging route at $0.02\times$ CakeML and $4.55\text{--}6.67\times$ `libgmp`-backed peers pending certified leaf-cell refinement in Ix 1.0 (Appendix B).

As an immediate payoff for Ix's own verification TCB, `IxCC` compiles four
monomorphized two-limb (`2xUInt32` Goldilocks, zero-extern BLAKE3) key-pinning
twins of `CertiFRI`'s transparent outer verifiers (`OuterCompiled`: two 1-hop
`lb = 4` and two 4-hop `lb = 5` tiled profiles, $\approx 32.3$ MB each with
their embedded `.ix.cert` trailers). Each standalone ELF64 pins its outer
verifying-key digest in code, carries an end-to-end 124-bit byte-ROM soundness
theorem (`Ep1Bridge.verify_sound`), and verifies a transparent outer STARK in a
few seconds on a CPU without linking the Lean runtime, `libgmp`, or `glibc`.

### 6.3 Certified Compilation to `Aiur` Circuits (`IxCCAiur`)

From the same `Fir` representation, `IxCCAiur` compiles pure Lean programs into
cryptographically sealed Multi-STARK `Aiur` packages (`.ixa`) across three
backward-sound (and forward-complete) phases, requiring zero hand-written
per-program circuit proofs:

1. **Unboxing, pointer boxing, and fuel erasure:** Unboxes scalars and flat
   tuples, boxes recursive algebraic data behind `&D<d>` heap pointers to unlock
   `Aiur`'s $O(1)$ structural `ptr_eq` (§3.1), and erases structural recursion
   fuel columns (`FuelErase`, above a $\ge 2^{55}$ floor) once `Aiur`'s
   call-depth acyclicity (§3.2) holds. Fuel erasure is critical for circuit
   memoization: without it, two identical calls `f(x)` made at remaining fuel
   $10{,}000$ and $9{,}999$ carry distinct argument tuples and miss §3.1's LogUp
   memo table.
2. **Certified chip optimizations:** Applies hot/cold fastpath splitting
   (`SplitFastpath`), inline fusion, stream and dead-field elimination,
   verified 11-domain keyed BLAKE3 and `WitnessIO` intrinsics, chip grouping, up
   to 16-lane horizontal vectorization ($w_{\mathrm{lane}} \le 16$ with
   certified lane-weighted row accounting), and quotient-aware degree budgeting
   (raising AIR constraint degree up to $2^{\mathrm{lb}} + 1$ where LogUp groups
   already pay for that quotient degree).
3. **Multi-STARK lowering, `EvalAbi` linking, and `VerifyParams` frontends:**
   Lowers through §3.3's bidirectional `MultiStarkSpec` bridge into a pinned
   `.ixa` package. Pure-Lean domain accelerators compiled behind the 18-word
   depth-free `EvalAbi` interface (exercised end to end on our `FibCert`
   witness) plug directly into `ix_aggr` Shapes 17–18 (§5.2) under a fixed
   verifying key, while our pure-Lean `Ix.Frontend` statement elaborator
   compiles across four certified `VerifyParams`-ABI circuits to prove
   `ElabClaim`s (§6.4, §7.3).

### 6.4 Source Annotations, Circuit Pragmas, and Certified Elaboration

Unannotated Lean 4 programs compile out of the box through both `IxCC` backends.
When low-level systems code or tight cryptographic circuits require stronger
static guarantees, authors attach opt-in ownership modes, circuit scheduling
pragmas, and verified witness hints directly in Lean source via two scoped
namespaces (`Ix.Modes` and `Ix.Circuit`, implemented with `nonReservedSymbol`
parsers adding zero global keywords to Lean's `TokenTable`), paired with a
pure-Lean surface elaborator (`Ix.Frontend`):

1. **Substructural usage modes and definition assertions (`open scoped Ix.Modes`):**
   Composable prefixes on binders (`@[unique]`, `@[borrowed]`, `@[once]`,
   `@[erased]`), return types (`: @[unique] T`), and `let @[borrow]` bindings
   elaborate into `IxON`'s 5-bit `AllMode` table (§1.2) and are checked by
   `IxCK.Resource` and `Own` RC replay, while definition-level assertions
   (`@[no_rc]`, `@[no_alloc]`, `@[bounded_stack]`, `@[in_place]`, `@[unboxed]`)
   act as fail-closed compilation contracts (`checkFunAsserts`).
2. **Address-preserving circuit pragmas and verified witness hints (`open scoped Ix.Circuit`):**
   Attributes (`@[circuit_inline]`, `@[circuit_noinline]`, `@[circuit_group]`,
   `@[circuit_lanes]`, `@[circuit_split_fastpath]`, `@[circuit_fuel]`,
   `@[circuit_nofuel]`, `@[circuit_repr]`, `@[circuit_intrinsic]`,
   `@[circuit_budget]`) and `checked def ... := hint ... where check ... by ...`
   write exclusively to `.ixe`'s unhashed **Segment 7** (`0xE8 0x10`, §1.3),
   never mutating `ConstantInfo` or 32-byte `IxON` content addresses.
3. **Deterministic pure-Lean surface elaboration (`Ix.Frontend`):** Because
   Lean's 100k+ LOC stateful `MetaM` elaborator cannot be compiled into an
   `Aiur` circuit, Ix includes `Ix.Frontend` (6,615 pure-Lean constants, zero
   `IO`/`partial`/`unsafe`): a total, fuel-bounded parser and elaborator
   supporting core Lean commands, `Ix.Modes` annotations, Tarjan-SCC order-free
   mutual recursion with deterministic constructor tie-breaking, and
   content-addressed imports (`import #<64-hex>`, `map Name := #<64-hex>`),
   compiled via `IxCCAiur` into four certified `VerifyParams` circuits (§7.3).

With `IxCC`'s surface language, shared front end, and dual native and `Aiur`
backends in place, we can now return to the experiment that motivated its
circuit backend in the first place: compiling `IxCK` itself.

## 7 The Ix Virtual Machine Compiled (IxVM-C)

When we first pointed `IxCC`'s `Aiur` backend at `IxCK`, the answer to §6's
experiment was a sobering *no*: under an exact FFT cost model on `Init+Std`, an
unoptimized compile of `IxCK` incurred **$31.47\times$** the proving cost of
hand-authored `IxVM-A`. Functional typecheckers written strictly for CPUs lean
on idioms that are cheap in silicon and ruinous in algebraic tables, while a
naive lowering scatters hot paths across hundreds of tiny, wide chips.

Closing that $31.5\times$ gap to within $1.32\times\text{--}1.35\times$ of
64,742 lines of hand-authored `Aiur` on Mathlib (while cutting VM-specific proof
volume by $4.4\times$) required co-designing `IxCK`'s internal data structures
with `IxCCAiur`'s optimizer passes so that a single pure-Lean kernel codebase
runs fast as a native CPU binary (`ixck`, §2.2) and compiles into a compact
Multi-STARK virtual machine, **`IxVM-C`**.

### 7.1 Co-Designing a Pure-Lean Kernel for Circuit Compilation

Five kernel-verified representations inside `IxCK` account for most of that
convergence:

1. **Persistent hash-free tries for environments:** Hash-mapped environments are
   fast in RAM, but in zero-knowledge they force an in-circuit cryptographic
   hash on every constant lookup (a primary bottleneck of our earlier
   Yatima-on-Lurk prototype). `IxCK` indexes active environments with purely
   functional, hash-free prefix tries, turning lookups into cheap pointer
   traversals over `Aiur`'s `ROM` heap (§3.1).
2. **Reduction-stable `PropWhen` annotations (§1.2):** Propagates
   propositional-codomain predicates algebraically across $\beta$-reduction and
   universe instantiation without re-entering type inference inside the circuit.
3. **Order-preserving locally-nameless rebasing:** While bound de Bruijn indices
   (`bvar`) count outward from their innermost binder, opening binders during
   typechecking allocates locally-nameless free variables (`.fvar d ty`) tagged
   by the ambient binder depth $d$. Left unnormalized, identical subterms checked
   at different ambient depths carry distinct free-variable levels, defeating
   both `ROM` pointer deduplication and §3.1's LogUp call memoization. Before
   memoized `whnf`, `inferType`, and `isDefEq` calls, `rebaseFvars` compacts
   referenced free-variable levels order-preservingly (running closed subterms
   at depth $0$ with zero allocation and mapping sparse open levels such as
   $\{3, 7\}$ at depth $8$ onto $\{0, 1\}$ at depth $2$), keeping shared
   subterms identical across binder depths.
4. **First-order monomorphic control flow with checked advice:** Avoids
   higher-order closure dispatch on hot conversion paths and reads untrusted
   byte-stream witnesses (`VerifyParams.advice`), checked in-kernel, to
   accelerate structural positivity and subterm checks over nested inductives.
5. **Certified primitive evaluators and unhashed Segment 7 schedules:** Checks
   `Nat`, `Int`, `String`, and `BitVec` operations against their prelude role
   specifications, while profile-guided chip-grouping, inlining, and vectorization
   schedules ride in `IxON`'s unhashed Segment 7 trailer (§1.3). Profile-guided
   grouping alone cut `Init+Std` FFT overhead from $31.47\times$ down to
   $14.67\times$; pointer boxing (`ptr_eq`), fuel erasure, and hot/cold fastpath
   splitting closed the rest without altering a single cryptographic content
   address.

### 7.2 Eight-Stage End-to-End Soundness and TCB Disjointness

Compiling `IxCK` through `IxCCAiur` produces the pinned **`IxVM-C`** package
(20.9 MB `.ixa`, 560 circuits, 31 allowlisted bindings, $\text{maxDegree} = 4$,
$2^{62} - 1$ fuel-erasure floor, and $2^{39}$ lane-weighted row cap), which
drops directly into §5.2's recursive aggregator (via its fixed-key
specialization `aggregation-c`) and four-hop `lean-tiling2-v1` shrinker.

Instead of `IxVM-A`'s 487,940 lines of bespoke circuit-refinement proofs across
810 modules, `IxVM-C` requires a **111,292-line driver and ABI verification
layer across 25 modules** (`IxCCAiur/IxVM/`) atop the reusable `IxCCAiur`
compiler proof, a **$4.4\times$ reduction in VM-specific proof code** that
decouples kernel improvements from manual proof repair. An eight-stage
refinement chain composes Theorem 1 (`IxCK`), Theorem 2(b) (`IxCCAiur`), and
`CertiFRI` (§4.2) end to end: *Stages 1–5* lower set-grounded `IxCK` through
`Src`, `Fir`, `BigNat`, `InlineFuse`/`StreamElim`, and all 31 allowlisted
bindings into `Aiur`; *Stage 6* verifies canonical pointer-heap memoization and
exact $O(1)$ `ptr_eq` completeness; *Stage 7* establishes 24-bit `Depth`
call-graph acyclicity, chip grouping, and lane-weighted Stage-2 Multi-STARK
LogUp balance $\sum_i H_i\, w_{\mathrm{lane},i} \le 2^{39}$; and *Stage 8*
closes the `--params-entry` driver and witness-translator seam under fail-closed
verifying-key pinning.

> **Theorem 3 (Compiled `IxVM-C` soundness in the byte-level ROM).** *Let $V$
> satisfy Theorem 1's set theory, and let the compiled `IxVM-C` package pass
> the certified compilation, driver, translator, linking, row-cap ($\le 2^{39}$),
> and key-pinning checks. For any classical byte-level ROM adversary with total
> hashing work $T = (N_T + Q) + (N_T + N) + W$ (counting $Q$ adversary queries,
> $N$ verifier queries, $2N_T$ fixed-trace keygen queries, and transcript block
> load $W$), the probability of producing an accepted single-run proof of a
> `Check` or `CheckEnv` claim whose environment has no model in $V$ is at most
> $T / 2^{124}$ ($\le 2^{-64}$ for $T \le 2^{60}$; and $T_2 / 2^{123}$ for
> two-run binding-plus-typing compositions). In `VSet` under
> `VSet.OmegaUniverses`, no accepted self-contained claim can inhabit `False`.*

Even after `IxVM-C` became Ix's default prover, we kept `IxVM-A` (§5) alive as a
non-circular, compiler-independent TCB backstop: CI enforces static import-graph
disjointness (`Scripts/CheckTcbDisjointness.lean`) forbidding any direct or
transitive import edge between `IxVM_A` / `IxVM_A_Refinement` and `IxCC` /
`IxCCAiur`, so an auditor who distrusts the compiler altogether can cross-check
claims under an independent circuit TCB.

## 8 Recursive Aggregation, Dynamic Linking, and Whole-Library Proving

A single `IxVM-A` or `IxVM-C` invocation suffices for self-contained
declarations, but full mathematical libraries exceed the memory of a single
prover run. Ix scales both virtual machines to arbitrary library sizes through a
shared pure-`Aiur` recursive aggregation, dynamic linking, and outer compression
stack:

### 8.1 Two-Axis Sharding and 19-Shape Recursive Aggregation (`ix_aggr`)

Proving decomposes along two orthogonal axes: *environment sharding* partitions
the declaration DAG into $m$ `CheckEnv` shards ($S_1 \sqcup \cdots \sqcup S_m = E$),
each assuming its external imports $\alpha_i$, while *trace sharding* splits an
individual heavy declaration check into contiguous execution segments linked by
telescoping read-only memory (`MEMSEG`) boundaries and zero-sum
$\mathbb{F}_{p^3}$ LogUp residuals. Both fold inside `ix_aggr` across 19
exhaustive shapes (`aggregation-a` and `aggregation-c`) under unidirectional
left-to-right cut elimination
$S_{\mathrm{out}} = S_L \cup S_R,\; A_{\mathrm{out}} = A_L \cup (A_R \setminus S_L)$,
with deterministic positional tree-order acyclicity (`TreeOrderDischarged` in
`Ix/Cert/Aggr/HashAcyclicity.lean`, zero `WellFounded` or ROM-cycle assumption)
and 123-bit depth-$d$ PCD soundness (`RecursionPcdDepth`, alongside post-setup
`RelativizedAfter` eliminating `ChildKnowledgeAfter` for oracle-gated generic
`ix_aggr`).

### 8.2 Dynamically Linked Circuits: Certified Precompiles without Key Rotation

In conventional zkVMs, accelerating a bottleneck operation (a hash function,
signature scheme, or domain parser) means hand-writing a custom "precompile"
chip in raw constraints, expanding the soundness TCB and rotating the system's
verifying key. Combining `IxCCAiur` (§6.3) with `ix_aggr` Shapes 17–18 (§8.1)
turns custom accelerators into ordinary, compiler-certified Lean functions
linked dynamically at proving time under a *fixed* verifying key
(`Ix/DynamicLink/Spec.lean`):

1. **In-circuit key verification and bridge binding (Tier 1, Shape 17).** Given
   an external `CertiFRI` circuit $C$, Shape 17 ingests $C$'s verifying key
   $\mathit{vk}_C$ as witness data, checks in-circuit that its FRI parameters
   clear uniform security floors, verifies $C$'s proof over public input/output
   words, and emits a `DynamicLinkStatement` (`0xE8 0x0D`) pinned to
   $h_C = H(\mathit{vk}_C)$. An optional `BridgeBinding` attaches an
   `IxVM`-verified soundness theorem $T_C$ tying $C$'s word-level relation to a
   specific `IxON` constant $f$ under $(\text{spec}, \text{binding}, \text{codec})$
   (`CircuitRefinesCert`, `ClosedKeyLinkCert`).
2. **Assumed evaluations and domain-separated discharge (Tier 2, Shape 18).**
   Rather than stepping a heavy closed computation $f(x) = y$ inside `IxVM-C`'s
   general reducer, `IxVM-C` can record an `EvalAssumption` leaf (`0xE8 0x0E`,
   isolated under internal validator bytes `10`/`11`). Shape 18 discharges that
   obligation via closed equality reflection (`Red.eqProof`, `DefEq.eqProof`),
   either from a direct `@Eq` kernel proof (validators `14`/`15`) or from a
   Tier 1 linked circuit (validators `12`/`13`). In the linked case, Shape 18
   commits a 210-byte `LinkedCircuitEntry` (`0xE8 0x0F`, recording $h_C$, target
   constant, bridge certificate, type, and role context) into a canonical
   `linkedCircuits` Merkle root. Because validators `12`/`13` are strictly
   disjoint from pure kernel validators `03`/`04`, an external circuit can never
   silently masquerade as an unlinked kernel proof; downstream verifiers inspect
   `linkedCircuits` against an explicit default-deny allowlist.
3. **Automatic linking soundness via `EvalAbi`.** When the external circuit is
   itself a pure Lean 4 function compiled through `IxCCAiur` behind the
   depth-free 18-word `EvalAbi` interface, `IxCC`'s compiler theorem
   (`evalAbi_discharges_hLinkSound`) discharges its `EvalSound` obligation
   automatically, with zero hand-written circuit proofs. We exercise this path
   both on domain accelerators (such as our `FibCert` witness) and on
   `Ix.Frontend` (`IxonLite`), a pure, total Lean statement elaborator compiled
   to four `VerifyParams`-ABI `Aiur` circuits (`ix dev verify --elab-proof`) to
   prove `ElabClaim`s (§1.3) at a cost proportional only to the theorem
   *signature* rather than its multi-million-line proof body.

### 8.3 Four-Hop Outer Compression (`lean-tiling2-v1`)

An aggregated `ix_aggr` root is a multi-megabyte `lb = 2` batch proof tuned for
fast recursive throughput. When a compact standalone certificate is needed, Ix
runs the root through a four-hop pure-`Aiur` shrinker ladder (`lean-tiling2-v1`),
stepping active verifier chips down across `129 -> 64 -> 14 -> 4` tiled chips
(packing `129`, `317`, `309`, and `316` source circuits across Hops 1–4; Hops
1–3 at 8-ary `lb = 4` using fixed-width `FixedHop` tiles of width
$W \in \{12, 20\}$, rotating on Hop 4 to 8-ary `lb = 5` blowup-32 FRI) to
compress the entire library proof below 500 KiB as either a transparent STARK
or a salted-hiding `v6-zk` STARK (alongside a fast 1-hop `compiled-trace-v1`
`lb = 4` option yielding $\sim 5\text{--}7.4$ MiB proofs).

### 8.4 Whole-Library Proving on a Single Blackwell GPU

Measured on a single NVIDIA RTX PRO 6000 Blackwell GPU (96 GiB VRAM,
`g7e.8xlarge`-equivalent) on a single pinned repository commit using byte-equal
formal verifying keys (zero `--dev-keys`), both hand-authored `IxVM-A`
(`aggregation-a`) and compiled `IxVM-C` (`aggregation-c`) prove Lean 4's core
`Init+Std` libraries in 14 to 22 minutes and the entire Mathlib 4 repository
across 31 shards (zero shard bisections) in 46 to 62 minutes:

| Corpus (`v4.34.1`) & Engine | Claimable / Unique | Shards | Leaf + Aggr | 4-Hop E2E (TR / ZK) | Outer Proof (TR / ZK) | Verify (Rust / Static ELF) |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `Init+Std` (`IxVM-A`, hand-authored) | $99{,}465$ / $100{,}402$ | $3$ | $7\text{m }59\text{s}$ ($478.8\text{ s}$) | $13\text{m }42\text{s}$ / $15\text{m }52\text{s}$ | $407.7\text{ KiB}$ / $461.4\text{ KiB}$ | $2.9\text{--}3.1\text{ ms}$ / $40\text{ ms}$ |
| `Init+Std` (`IxVM-C`, compiled) | $99{,}465$ / $100{,}402$ | $3$ | $14\text{m }19\text{s}$ ($859.1\text{ s}$) | $19\text{m }35\text{s}$ / $21\text{m }47\text{s}$ | $406.8\text{ KiB}$ / $468.3\text{ KiB}$ | $3.0\text{--}3.1\text{ ms}$ / $40\text{ ms}$ |
| `Mathlib` (`IxVM-A`, hand-authored) | $684{,}691$ / $689{,}237$ | $31$ | **$39\text{m }28\text{s}$** ($2{,}367.8\text{ s}$) | **$45\text{m }44\text{s}$** / **$47\text{m }54\text{s}$** | $402.4\text{ KiB}$ / $463.4\text{ KiB}$ | $2.9\text{--}3.1\text{ ms}$ / $40\text{ ms}$ |
| `Mathlib` (`IxVM-C`, compiled) | $684{,}691$ / $689{,}237$ | $31$ | $53\text{m }12\text{s}$ ($3{,}191.6\text{ s}$) | $60\text{m }15\text{s}$ / $62\text{m }24\text{s}$ | **$401.8\text{ KiB}$** / $466.4\text{ KiB}$ | $3.0\text{--}3.1\text{ ms}$ / $40\text{--}50\text{ ms}$ |

On identical 31-shard schedules, compiled `IxVM-C` comes within $1.35\times$ of
hand-authored `IxVM-A` in Mathlib leaf-and-aggregation throughput (`53m 12s`
vs. `39m 28s`, down from the initial $31.47\times$ unoptimized FFT gap),
peaking at `95.0 GiB` VRAM and `173.9 GiB` host RSS (`175.7 GiB` RSS on
`IxVM-A`; host `.olean`-to-`.ixe` export adds `44.4 s` on `Init+Std` and
`411.4 s` on `Mathlib`). Pure four-hop `compact-lb5` outer compression takes
`5m 09s–5m 11s` transparent (`7m 19s–7m 21s` hiding `v6-zk`), compressing all
684,691 claimable Mathlib constants into a `401.8–402.4 KiB` transparent STARK
or a `463.4–466.4 KiB` hiding zkSTARK (`419.4 KiB` TR and `474.4 KiB` ZK under
`balanced-lb5`; 1-hop `lb = 4` `compiled-trace-v1` finishes in `2m 55s` at
`7.08 MiB`).

| System | Soundness TCB | Lean 4 Coverage | Mathlib Check / Prove | Proof & PQ Security |
| :--- | :--- | :--- | :--- | :--- |
| `zkPi` | Hand-written R1CS + BN254 SRS ceremony | `14.1%` Lean 3 sample (no quotients: `20.5%`) | `242 s`/thm; `62.6%` OOM/timeout | `~256 B` Groth16; `0 b` PQ, leaks inductives |
| RISC-V zkVM (`SP1`/`ZisK` + Rust `IxON`) | Rust checker + `rustc`/LLVM + RISC-V AIR | Core `IxON` subset (no $\mathsf{ZFC}$ proof) | `97k–162k` cyc/hb; `23.5m` `mergeSort` (`147 GiB`); `>143 GiB` OOM | STARK / BN254 wrap; unverified QROM |
| `con-leche` / `IxCK` (clear CPU) | Lean 4 $\mathsf{ZFC}+\omega$ model (`IxCK`: raw bytes) | Safe Mathlib (`99.972%` on `IxCK`, 0 rejects) | `16.8m` virt Arena (`5.9 GiB` JSON) / `8m 56s` `ixck` (`2.24 GiB`) | Clear replay only (`2.24–5.9 GiB`, no ZK) |
| **Ix 0.5** (`IxVM-A` / `IxVM-C` + `CertiFRI`) | Mechanized $\mathsf{ZFC}+\omega$ + `Aiur`/`IxCC` + `CertiFRI` | **`99.972%` Mathlib** (`684,691` claimable) | **`45m 54s–62m 42s`** on `1x` Blackwell GPU | **`404–474 KiB`** (`257 B–2 KiB` path); **`61.5 b` QROM** |

Verification flips the symmetry we began with in the Introduction: replaying
Mathlib in the clear takes minutes to hours and gigabytes of RAM, whereas
checking an outer sub-500 KiB STARK takes **3.40 to 3.73 milliseconds** in the
native Rust verifier or 3.51 to 4.40 seconds in the strict dual Rust-and-Lean
CLI (of which `~3.44 s` is one-time 714-circuit registry startup, leaving
**50–180 ms transparent and 0.90–1.01 s hiding** for in-process Lean
`outerAcceptsStrict` checking; full `--ixe`-bound verification takes
`13.3–14.4 s` on `Init+Std` and `4m 46s–4m 48s` at `19.5 GiB` RSS on `Mathlib`),
or a few seconds inside §6.2's standalone zero-`libc` `OuterCompiled` x86-64
verifier binary.

## 9 Argument-Carrying Code

Taken individually, `IxON`, `IxCK`, `Aiur`, `CertiFRI`, `IxCC`, and `IxVM-C`
solve specialized problems in serialization, typechecking, compilation, and
proof systems. Taken together, they instantiate what we call
***argument-carrying code* (ACC)**: Necula and Lee's proof-carrying code (1997)
in which explicit, linear deductions are replaced by recursive proof-carrying
data (Chiesa and Tromer, 2010) over content-addressed mathematical and
computational claims.

### 9.1 Scale-Free Verification and the Consumer Acceptance Contract

Under classical PCC, verification remained symmetric with proof size: the more
sophisticated a program's safety or functional invariant, the larger the proof
object a consumer had to download and replay in the clear. ACC breaks that
scaling law while adding optional zero-knowledge privacy. Whether an `IxON`
theorem or compiled executable required ten lines of hand-written tactics or ten
million lines of autonomous AI proof search across a GPU cluster, a verifier on
an ordinary laptop checks the resulting guarantee at the same millisecond-to-second
cost. In an era of agentic code synthesis, ACC shifts software engineering toward
*specification engineering*: untrusted models or third parties bear the
unbounded search cost of filling types and generating proofs, while consumers
pin compact specifications and verify compliance at constant cost.

Concretely, a consumer configured with local policy $\theta$ (pinned verifying
keys for `IxVM-C`, `aggregation-c`, and the outer shrinker, a pinned primitive
specification digest $s_\theta$, an allowed axiom policy $\mathcal{P}_\theta$,
and a default-deny allowlist $\mathcal{L}_\theta$ of dynamically linked circuit
keys) accepts a target statement or artifact $T$ accompanied by claim $q$ and
cryptographic argument $\pi$ if and only if four local checks pass:

$$\mathrm{Accept}_\theta(T, \pi) \;:\Longleftrightarrow\; \bigl(\kappa.\mathrm{spec} = s_\theta \wedge \kappa.\mathrm{axioms} \in \mathcal{P}_\theta \wedge \mathrm{links}(q) \subseteq \mathcal{L}_\theta\bigr) \;\wedge\; \mathrm{Bind}(T, a) \;\wedge\; \mathrm{Verify}_\theta(q, \pi) \;\wedge\; (\alpha = \bot).$$

The first clause enforces foundational hygiene: $\mathcal{P}_\theta$ typically
accepts only $\kappa.\mathrm{axioms} = \mathrm{none}$ (restricting the entire
transitive dependency cone to Lean's three standard axioms), while
$\mathcal{L}_\theta$ ensures no unapproved external circuit (§7.3) participated.
The second clause binds the human-audited specification or binary $T$ to its
32-byte `IxON` address $a$. The third verifies $\pi$ (via the Rust verifier,
Lean verifier, standalone zero-`libc` `OuterCompiled` ELF, or an amortized
Merkle path against a pre-verified root; §9). The fourth requires $\alpha = \bot$,
confirming that every intermediate shard and role-binding assumption has been
discharged.

Notice two design properties built into $\mathrm{Accept}_\theta$. First,
acceptance certifies semantic `no-False` model existence (§2.1) rather than
operational reduction-trace equivalence with Lean's C++ kernel, permitting
circuit-oriented rules such as closed equality reflection without weakening
logical consistency. Second, ACC distinguishes *statement-level witness
omission* (every claim exposes only 32-byte digests, decoupling `0xE` claim
identity from `0xF` proof envelopes so proof covers can upgrade asynchronously)
from *cryptographic zero-knowledge* (provided when sensitive definitions or
witnesses are blinded behind salted `Reveal` commitments and hiding `v6-zk`
outer proofs).

### 9.2 Systems Primitives Substantiated by ACC

Because Lean unifies mathematical propositions, functional programs, and
system specifications in one calculus, and §1.3's nine `IxON` claim formats bind
all of them to shared 32-byte addresses, $\mathrm{Accept}_\theta$ unlocks four
concrete infrastructure primitives (developed further across our companion
`IxPL`/`IxDE`, `TruthLib`, `Valus`, and `ACAI` architectures):

1. **Trustless certified build caches, over-the-air updates, and Ring-0 isolation (`Compile`).**
   Conventional package repositories and reproducible-build caches (such as Nix
   binary caches or OS package mirrors) spare users from recompiling the world
   only by asking them to trust a build farm's signing keys and opaque C/LLVM
   build environments, turning package registries and CI runners into prime
   supply-chain targets. Pairing `IxCC`'s `Compile` claims (`E8 05`) and
   `.ix.cert` certificates (§6.2) with `Check` claims turns a binary cache into
   an untrusted byte transport: any client can fetch a precompiled zero-`libc`
   x86-64 ELF64 binary from a peer-to-peer mirror (`IxStore`) and verify locally
   that its machine code refines the exact `IxON` constant whose safety or
   functional specification was proved in `IxVM-C`. The same mechanism enables
   *trustless over-the-air updates*: deployed devices or services can accept hot
   patches and performance upgrades automatically whenever a candidate binary
   carries a valid argument against the user's already-pinned type specification,
   requiring no manual audit or vendor-key authority while keeping safety
   progress monotonic. Combined with `IxCC`'s static memory and five-syscall
   confinement guarantees, verified ACC binaries can safely execute as
   Singularity-style Ring-0 software-isolated processes (`IxOS`, contrasting
   with hardware-page-table-enforced verified microkernels such as `seL4`), avoiding the
   25–33% cycle overhead of hardware page-table and syscall isolation on
   I/O-intensive workloads (Aiken et al., 2006). When partnered with `Reveal`
   (`E6`) and `v6-zk` hiding (§4.2), a vendor can even push a proprietary binary
   or update with an open mathematical proof of compliance without disclosing its
   source implementation.
2. **Proofs of elaboration and Pollack's specification gap (`ElabClaim`).**
   Once kernel and compiler soundness are machine-checked, adversarial and
   reinforcement-learning optimization pressure migrates to what Robert Pollack
   (1998) called *"how to believe a machine-checked proof"* (and Freek Wiedijk
   termed *Pollack-inconsistency*): making surface text appear to state one
   theorem while the kernel checks another, via custom notation, homoglyphs,
   transitive definition smuggling, or vacuous premises. Content-addressed
   `IxON` DAGs block silent redefinition automatically, because altering any
   upstream definition changes its 32-byte digest and rolls every downstream
   address. To close the syntax-to-kernel translation gap, `ElabClaim` (`E8 0B`)
   runs our pure, total Lean statement frontend (`Ix.Frontend`: 6,615 transitive
   constants with zero `IO`, `partial`, or `unsafe` dependencies) as a
   dynamically linked `EvalAbi` circuit (§7.3), proving that raw UTF-8 Lean
   source text elaborates to the exact `IxON` address $a$ certified by `IxVM-C`
   at a proving cost proportional only to the theorem *signature*. Our companion
   `IxPL`/`IxDE` and `TruthLib` systems extend this foundation with certified
   round-trip pretty-printing (`PrintClaim`), proof-irrelevant three-way
   semantic merges (`IxVCS`, shipped in pure Lean in Release 0.5 to absorb
   parallel `Prop` proof edits without merge conflicts), capability-metered
   agentic orchestration (`AgentM`), and minimal-core dependency factoring
   $\Delta(T) = \mathrm{Closure}(T) \setminus \mathcal{A}$ (subtracting pinned
   canonical library anchors $\mathcal{A}$ from an AI submission's
   content-addressed dependency cone to isolate novel definitions for human
   review) with non-vacuity witnesses.
3. **Cross-toolchain omnilibs, root consensus, and data availability (`TruthLib`).**
   In §5.2, Shapes 15–16 of `ix_aggr` compose libraries compiled across
   different Lean releases (`v4.29` through `v4.36`) into a single `Catalog`
   root (`E8 00`). Aggregating formal mathematics (`Mathlib`, `AnthropicFLT`,
   and frontier formalizations) alongside verified software specifications into
   one recursively proved cross-toolchain omnilib, **`TruthLib`** (prototyped in
   Release 0.5 across a 120-package ecosystem catalog with 77 native drivers;
   Appendix C), replaces per-theorem sub-500 KiB STARKs with **1–2 kB
   (`1,028–2,056 B`) post-quantum BLAKE3 Merkle inclusion paths** over
   $2^{32}\text{--}2^{64}$ declarations (§9). Unlike a standalone STARK, which
   needs no external state beyond $\theta$, an amortized Merkle path is
   actionable only when verifiers share *consensus* on the canonical omnilib
   root $R$ and have reliable *data availability* over the Merkle tree (sibling
   paths and statement closures), responsibilities addressed directly by the
   `TruthLib` infrastructure.
4. **Post-quantum blockchains and verifiable state machines (`Eval`, `Reveal`, `Contains`).**
   First-generation smart-contract blockchains required every validator to
   re-execute every transaction in the clear; RISC-V zkVMs compressed execution
   at the cost of putting unverified C/Rust/LLVM toolchains inside the soundness
   TCB, while pairing-based L1 verifiers (such as BN254 Groth16) remain
   vulnerable to quantum attacks. Under ACC, a ledger or microchain state is
   simply a 32-byte `IxON` Merkle root (for public registries such as `TruthLib`
   epochs or a trustless `IxCC` binary cache) or a salted `E1` commitment
   $c_t = H(\mathtt{E1} \Vert s_t \Vert a_t)$ (for private balances and
   contracts). State transitions are pure-Lean functions certified by hiding
   `Eval` (`E3`) or `EvalAbi` proofs; cross-chain and library reads are
   67-byte `Contains` (`E7`) Merkle proofs; selective disclosures (such as
   proving compliance with a formalized statutory safe harbor without exposing
   private financial records) are `Reveal` (`E6`) claims; and the node software
   itself compiles via `IxCC` into a zero-`libc` ACC executable. This model
   interoperates naturally with permissionless hash-based post-quantum L1
   consensus (notably Ethereum's Lean-4-verified `leanEthereum/leanVM`
   initiative) and underpins our companion **`Valus`** ledger architecture.

### 9.3 The Gödelization Barrier and Explicit Trust Boundaries

Because `IxCK` and `IxCC` are pure Lean programs and `IxVM-C` certifies pure
Lean computations, it is tempting to ask whether `IxVM-C` can authenticate its
own verifying key $\mathit{vk}_{\mathrm{IxVM}}$ in-circuit by Gödelizing the
compiler and key generator, producing a proof that attests to the honest
derivation of the key that checks it. No sound proof system can close that loop
internally. By a direct cryptographic analogue of Gödel's second incompleteness
theorem, if a consumer accepted any pair $(\mathit{vk}', \pi)$ in which $\pi$
(verified under $\mathit{vk}'$) certified that $\mathit{vk}'$ was compiled from
`IxCK`, an adversary could pick $\mathit{vk}'$ to be the verifying key of a
trivial constraint system that accepts *every* public claim, including the false
claim of its own honest compilation.

Deriving $\mathit{vk}_{\mathrm{IxVM}}$ and the shrinker's fixed-trace roots is
therefore irreducibly an out-of-circuit step. Unlike a pairing SNARK's trusted
setup, however, Ix's compilation and key-generation pipeline is deterministic
and transparent: zero secret randomness is sampled and no toxic waste exists, so
any auditor can reproduce the 32-byte key digests directly from source.

Across Release 0.5's ten SHA-256-pinned definitional closure manifests (including
466 roots and 61,429 constants under SHA-256 prefix `7f092388e653` in the
compiled `IxVM-C` manifest; Appendix C), every mechanized theorem across Layers
0–6 compiles with zero `sorry`, zero compiler-trust axioms (`trustCompiler`,
`ofReduceBool`), and only Lean's three standard axioms, and an executable CLI
accept-surface ledger (`AcceptPaths` in Appendix C) maps every shipping
acceptance route to its theorem or remaining link/CI track. Moreover, the
*entire Rust and CUDA proving stack sits outside the soundness TCB*: a prover
bug can prevent a valid proof from verifying, but cannot make an invalid claim
pass the Lean verifier or a standalone `OuterCompiled` / `OuterClaim` ELF. What
remains in the TCB or carries explicit hypotheses is sharply bounded:

- **Foundations and out-of-circuit keys:** Standard set-theoretic consistency of
  $\mathsf{ZFC}$ with $\omega$ inaccessible cardinals, out-of-circuit deterministic
  key derivation, and Lean 4's meta-kernel when checking our proofs (mitigated
  by independent replay through `replayFromImports`, self-replay in `ixck`, and
  the compiler-disjoint `IxVM-A` circuit TCB of §5).
- **Multi-hop recursive composition:** Single-run `IxVM-C` proofs (Theorem 3)
  and terminal single-call outer STARK verifiers are unconditional in their
  oracle models, whereas multi-hop tree composition across `ix_aggr` and the
  four-hop shrinker is parameterized in the frozen manifest by per-hop recursive
  knowledge extraction (`ChildKnowledgeAfter`), with `Oracle.RelativizedAggr`
  eliminating `ChildKnowledgeAfter` for oracle-gated generic `ix_aggr` at
  123-bit depth-$d$ PCD soundness (conditional on concrete 3-gate `v6`
  extraction, fixed-key `hExec`, leaf discharge, `4 + 2` decoding/`read_count`/arity
  guards, and offline `OuterTiling2ShippedLink` / Hop-4 `tiling2-fixed-root-check`
  evaluation; Appendix C).
- **Cryptographic oracle and hiding boundaries:** Post-quantum QROM bounds model
  11-domain BLAKE3-256 as a finite ideal sponge under honest pre-adversary key
  generation (`61.5b` full-cap across Endpoint 1 and inner `v6` with
  unconstrained inner grouped fixed columns; `64.0b` with fixed-trace binding
  enforced strictly on direct `IxVM-C` batches via `ix verify --qrom64`), while
  `v6-zk` hiding is proved for `CertiFRI`'s fixed-challenge Lean protocol model
  ($2^{-109} + \varepsilon_L + (Q_1+Q_2)/2^{185}$ whole-proof loss); the shipped
  Rust prover is designed to implement that HVZK model, is not formally
  certified to do so in Release 0.5 (`BatchVerifier.zkInProgressNotice`), and
  will be retired by Ix 1.0 in favor of a certified `IxCC`-compiled prover
  (§4.2).
- **Native machine model and certificate trailers:** Standalone `OuterCompiled`
  and `OuterClaim` verifiers (8 Mode `0x03` ELFs wrapped fail-closed by
  `Scripts/Ep1/Accept.lean`) eliminate the Lean runtime, `libgmp`, and `glibc`
  for transparent outer proofs (partial correctness upon exit `0` + `#1`),
  relying on `IxCC`'s 345-row x86-64 (288 community-Sail/`LNSym` mapped, 57
  unmapped; 80,408 hardware tests) and five-syscall Linux model plus hardware
  and OS integrity; native binaries carry Mode `0x03` grounded counted-cells
  replay trailers pending succinct STARK compilation trailers in Ix 1.0
  (Appendix C).

## 10 Fermat's Marginal Proof

We can now return to the note Samuel de Fermat printed in 1670 from the margin
of his father's copy of Bachet's *Diophantus*. In Fermat's original Latin:

> *Cubum autem in duos cubos, aut quadratoquadratum in duos quadratoquadratos &
> generaliter nullam in infinitum ultra quadratum potestatem in duas eiusdem
> nominis fas est dividere cuius rei demonstrationem mirabilem sane detexi. Hanc
> marginis exiguitas non caperet.*

Counted in standard ASCII, that Latin note occupies **262 bytes**: an empirical
lower bound on the storage capacity of Fermat's margin, established by Fermat
himself. By contrast, Anthropic's 2026 Lean 4 formalization of Fermat's Last
Theorem (`AnthropicFLT`, Lean `v4.33.1`) spans over 13 million lines across
60,474 modules (49.7 GB of `.olean` files and a 37.8 GB kernel export), even
though its surface Lean statement (`ElabFLT`) is only 252 UTF-8 bytes
(elaborating to a 232-byte `IxON` constant)[^frontier-corpora].

[^frontier-corpora]: Alongside `Init+Std` and `Mathlib` (`v4.34.1`, §8.4), our multi-toolchain evaluation exercises `AnthropicFLT` (`v4.33.1`), OpenAI's `NavierStokesAndEuler` (`v4.34.0-rc2`, 2,659 files / 58,510 LOC), and Alpoge's `grh-lean` Riemann formalization (`v4.35.0`, 1,601 files / 590,005 LOC, plus an extracted minimal GRH closure) under a single fixed verifying key `[TODO: insert 4x Blackwell g7e.24xlarge timings]`. For the unrefereed 2026 research repositories, Ix certifies kernel typechecking of their stated formal definitions rather than mathematical peer review of their informal claims, illustrating why §9.2 separates kernel soundness from statement auditing.

### 10.1 Two Kilobytes for All of Mathematics (and 257 Bytes in the Margin)

At 404 to 474 KiB (§8.4), a standalone outer `CertiFRI` STARK already compresses
tens of gigabytes of whole-library typechecking by five orders of magnitude,
requiring no external state beyond deterministic source-derived verifying keys.
Once that outer STARK certifies a canonical `CheckEnv` constant-set root or
`TruthLib` `Catalog` claim-set root $R$ (`Ix/Margin.lean`), however, individual
theorems need not carry their own STARK at all: against an agreed 32-byte epoch
root $R$, each member carries a zero-framing logarithmic BLAKE3 inclusion path
of $w + 32d$ bytes (a $w$-byte little-endian leaf index followed by $d$ 32-byte
sibling digests). That logarithmic scaling yields two regimes: the practically
significant kilobyte regime for unbounded mathematical libraries, and a
tongue-in-cheek historical specialization sized for Fermat's copy of
*Diophantus*:

- **The universal regime ($2^{32}\text{--}2^{64}$ theorems in 1–2 KiB):** This
  is the substantively important construction. At depth $d = 32$
  ($4.29 \times 10^9$ declarations, $w = 4\text{ B}$), a post-quantum inclusion
  proof occupies $4 + 32 \times 32 = \mathbf{1{,}028\text{ B}}$
  ($\approx 1\text{ KiB}$; million-theorem corpora at $d = 20$ need only
  $644\text{ B}$). At depth $d = 64$ ($2^{64} \approx 1.84 \times 10^{19}$
  declarations, an effectively inexhaustible namespace for human and
  machine-generated mathematics, $w = 8\text{ B}$), it occupies
  $$8 + 64 \times 32 = \mathbf{2{,}056\text{ bytes}} \approx 2\text{ KiB},$$
  $200\text{--}450\times$ smaller than a standalone STARK, verifiable in
  microseconds with 64 BLAKE3 compressions, and compact enough to render as a
  single scannable RFC 9285 Base45 QR code (Figure 7).
- **Fermat's 262-byte margin ($256$ theorems in 257 bytes):** Pushing the same
  amortization trick to a tongue-in-cheek extreme, if we restrict a curated
  `CheckEnv` or `Catalog` table to at most $2^8 = 256$ selected headline
  theorems ($d = 8$, $w = 1\text{ B}$; Figure 8), `Ix.Margin` emits a canonical
  `MarginProof` of
  $$1 + 8 \times 32 = \mathbf{257\text{ bytes}} \le 262\text{ bytes}$$
  (or, in `MarginEmbeddedProof` mode across up to $128$ theorems at $d = 7$,
  embeds the 32-byte leaf digest inline in
  $1 + 32 + 7 \times 32 = \mathbf{257\text{ bytes}}$ as well), checked in at
  most eight BLAKE3 compressions and printed as a $61 \times 61$-module QR code
  in the Page-1 margin of this paper. Nobody would seriously partition all of
  mathematics into 256-theorem registries merely to shave a certificate from two
  kilobytes down to 257 bytes, of course, though we could not resist answering
  Fermat's complaint on its literal byte count. Direct whole-environment STARK
  root checking (`ix margin export --proof`) applies when the target environment
  itself contains at most $256$ declarations; for a curated $256$-theorem margin
  table drawn from a million-constant library, the 257-byte path verifies either
  against an agreed table root (`--root`) or against a 256-claim `Catalog`
  STARK.

### 10.2 Why Not a Pairing SNARK?

Readers familiar with succinct arguments may reasonably ask why we amortize a
404 to 474 KiB transparent STARK root via Merkle paths rather than wrapping each
proof directly in an elliptic-curve pairing SNARK such as BN254 Groth16
(128–256 bytes, as in `zkPi`) or BLS12-381 PLONK. Indeed, Ix includes a working
BLS12-381 PLONK/KZG final SNARK compression stage over the universal Filecoin
Powers-of-Tau setup (alongside BN254 PLONK/KZG and a standalone toy Groth16
Fermat-margin demonstration, shipped under `ix legacy` for academic comparison
and reproducibility). Why not recommend that wrapper for production deployment?

First, pairing SNARKs require a trusted-setup ceremony: universal-setup schemes
such as PLONK (${\sim}400\text{--}800$ B proof size) rely on a global
Powers-of-Tau ceremony, while Groth16 ($128\text{--}256$ B) additionally
requires a circuit-specific Phase-2 ceremony whenever the VM circuit changes. In
both cases, verification relies on idealized Algebraic Group Model assumptions
and is *not* checkable from first principles without trusting a multi-megabyte
to multi-gigabyte structured reference string (SRS) and ceremony transcript
under an uncheckable 1-of-$N$ assumption that no ceremony coalition retained the
secret trapdoor $\tau$. Additionally, we believe the difference between sub-kilobyte proof artifacts and
recursively aggregable sub-megabyte proof artifacts should not be material in
most practical use cases, even on blockchains
such as Ethereum, which are now exploring in-mempool recursive STARK aggregation
proposals such as EIP-8288 (`https://eips.ethereum.org/EIPS/eip-8288`).

Second, the public reference string produced by that ceremony exposes secret
trapdoor powers on elliptic-curve pairing groups whose discrete-logarithm
problem is broken in polynomial time by Shor's algorithm, giving pairing SNARKs
**zero bits** of post-quantum security. Even their *classical* margins on
deployed curves have eroded sharply under algebraic and AI-accelerated
cryptanalysis: extended and special tower number field sieve (STNFS) attacks in
$\mathbb{F}_{p^{12}}^*$ lowered BN254 from 128 to ${\sim}100\text{--}103$ bits
(Barbulescu–Duquesne 2019) and, in fully costed instruction-level ledgers
(Botrel 2026, `ePrint 2026/2831`), to ${\approx}2^{95.4}$ scalar ARM
instructions ($<80$ bits normalized) on BN254 and ${\approx}2^{120.4}$ scalar
instructions on BLS12-381, while Cheon's $q$-SDH attack lowers discrete-log
recovery of the published $2^{28}-2$ Filecoin BLS12-381 setup trapdoor $\tau$
directly to $113.44$ bits. Following the December 2026 ONCD/NSA/CISA and
Anthropic/OpenAI disclosures of withheld AI-discovered classical mathematical
weaknesses in deployed pre-quantum cryptography (reported to target
elliptic-curve primitives), the Ethereum Foundation formally advised on December
6, 2026 that BN254 "should now be treated as insecure, including against
classical, non-quantum attackers." Given recent developments, we do not feel
comfortable recommending pairing endpoints for production use, gating them under
`ix legacy` and keeping transparent `CertiFRI` STARKs as our sole production
proof format.

Finally, for *closed mathematical theorems* (and pinned archival releases), we
believe that §9.1's compact Merkle inclusion proofs into a transparent STARK
root are nearly morally equivalent to small per-claim pairing SNARK artifacts
pinned to a large trusted-setup reference string, under strictly stronger
post-quantum assumptions:

| Certificate Regime | Per-Claim Size | Setup & Key Provenance | Security (Post-Quantum / Classical) | Inputs, Verification & Coordination |
| :--- | :--- | :--- | :--- | :--- |
| Pairing SNARK (Groth16 / BLS12-381 PLONK) | $128\text{--}256\text{ B}$ (G16) / ${\sim}400\text{--}800\text{ B}$ | Multi-MB to multi-GB SRS ceremony; 1-of-$N$ toxic waste | $0\text{ b}$ PQ / $95.4\text{--}113.44\text{ b}$ classical | Dynamic inputs; ms pairings; global SRS trust (`ix legacy`) |
| Standalone Ix zkSTARK (`CertiFRI` `v6` / `v6-zk`) | $402\text{--}474\text{ KiB}$ ($<100\text{ KiB}$ 1.0) | Deterministic from source (0 ceremony, 0 toxic waste) | $61.5\text{ b}$ QROM / $123.7\text{--}124\text{ b}$ ROM | Dynamic inputs; $2.9\text{--}3.1\text{ ms}$ Rust; zero shared state |
| Coordinated STARK root + Merkle path (`Ix.Margin`) | **$257\text{ B}$** ($256$ thms) / **$2{,}056\text{ B}$** ($2^{64}$ thms) | Deterministic STARK VK + public 32-B root $R$ | Post-quantum BLAKE3 + outer STARK QROM | **Static batch**; $\mu$s ($8\text{--}64$ B3 hashes); shared root $R$ & DA |

The two mechanisms are *not* equivalent for general stateful or interactive
computation: once a pairing SNARK's trusted-setup ceremony finishes, any prover
can generate succinct proofs for *new, dynamically chosen inputs* against the
fixed SRS, whereas a STARK-certified Merkle root $R$ is *static* once published,
committing only to the fixed finite batch of claims aggregated in that epoch
(proving a computation on fresh inputs requires a new standalone
$402\text{--}474$ KiB zkSTARK today, or $<100$ KiB under Ix 1.0's `Akita`
lattice compression; §4.3). Mathematical theorems, however, have no dynamic
runtime inputs: once proved inside an epoch catalog, a theorem's statement and
truth value are fixed permanently. Where a pairing verifier agrees out of band
on a ceremony-derived verifying key, an archival theorem verifier agrees out of
band on a single **32-byte BLAKE3 Merkle root $R$** per library epoch, whose
validity anyone can audit once from first principles against a transparent
post-quantum STARK.

Across Ix 0.5, content-addressed `IxON` representations, the set-theoretically
grounded `IxCK` kernel, dual-target `IxCC` compilation to zero-`libc` x86-64
executables and `Aiur` circuits, and `CertiFRI`'s mechanized post-quantum STARK
verifier turn that asymmetry between proving and verifying into working
infrastructure. Whole mathematical libraries and software specifications
compress on a single GPU into sub-500 KiB arguments verifiable in milliseconds,
and from there into kilobyte- or byte-scale Merkle inclusion paths. Fermat was
almost certainly mistaken that he possessed a seventeenth-century proof of his
theorem. On the narrower question of layout, however, he underestimated his
margin by at least five bytes.
 

## Appendix A: IxON Wire Format and Benchmarks

### A.1 Scope, Versioning, and Wire Notation

This appendix gives the normative wire specification for `ixon-v5`
(`Ixon.wireFormatId = "ixon-v5"`), implemented by the certified Lean 4 codec in
`IxCK/Ixon/Codec.lean` and mirrored in `Ix/Ixon.lean`, `Ix/Claim.lean`,
`Ix/Margin.lean`, and the Rust codec (`crates/ixon/src/serialize.rs`,
`proof.rs`, `metadata.rs`). Claims, proof envelopes, and `.ixc` v3 catalog
manifests open after their `TagN(4)` tag with the two-byte scope header
`04 <validator>` (`OBJECT_FORMAT = 0x04` followed by a validator byte), whereas
`E8 03` role-table preimages begin with `E8 03 <specVersion:u8> <count:u8>`
(with no validator byte; the default 108-role table occupies `5,069 B`).
Environment bundles (`.ixe`) begin with `0xE4` (unbound) or `0xE5` (role-bound)
and contain six mandatory numbered binary segments plus an optional unhashed
Segment 7 circuit-metadata trailer (`E8 10`). Individual constants carry no
version byte inside their hashed payload, so content-addressed mathematical
identities remain invariant across wrapper, claim, and catalog revisions.

Throughout this appendix, $H$ denotes the 32-byte BLAKE3-256 digest, $A$ a
32-byte content address, $T_f(t, n)$ a `TagN(f)` header ($f \in \{0, 2, 4\}$)
with any little-endian continuation bytes, $N(n) = T_0(0, n)$ a `TagN(0)`
unsigned 64-bit integer, $\Vert$ byte concatenation, `u8` a single byte,
`Vec(X)` a `TagN(0)` count $N(k)$ followed by $k$ serialized `X` values, `Bytes`
a `TagN(0)` byte count followed by raw bytes, and `Option(X)` either `00`
(absent) or `01` followed by `X` (present). All indices are zero-based; spaces
in hexadecimal byte sequences are visual separators omitted on the wire.

### A.2 Complete `TagN` Six-Rung Boundaries and Test Vectors

As introduced for `TagN(4)` in §1.2, every tag, scalar, count, and table index
in `IxON` uses one of three specializations $f \in \{0, 2, 4\}$ of the
six-rung length-prefix family `TagN(f)` (`IxCK/Ixon/Codec.lean`, proved
bijective over $[0, 2^f - 1] \times [0, 2^{64} - 1]$ in
`IxCK/Ixon/Verify/TagN.lean`). Writing $r = 8 - f$ for the remaining payload
bits of the leading byte $[t : f][L : 1][M : 1][v : r - 2]$ (MSB first):

- **Rung 1 ($L = 0$, 1 byte):** the low $r - 1$ bits directly encode
  $n \in [0, R_1(f))$ with $R_1(f) = 2^{r - 1}$.
- **Rung 2 ($L = 1, M = 0$, 2 bytes):** the low $r - 2$ bits (high part)
  concatenated with one trailing byte (low part) encode $n - R_1(f)$ for
  $n \in [R_1(f), R_2(f))$, where $R_2(f) = R_1(f) + 2^{r + 6}$.
- **Rungs 3–6 ($L = 1, M = 1$, 3, 4, 5, or 9 bytes):** the low $r - 2$ bits form
  a width selector $c \in \{0, 1, 2, 3\}$ choosing $2, 3, 4,$ or $8$
  little-endian continuation bytes that encode $n - R_2(f)$, $n - R_3(f)$,
  $n - R_4(f)$, or $n - R_5(f)$ across consecutive disjoint intervals
  $[R_2, R_3)$, $[R_3, R_4)$, $[R_4, R_5)$, and $[R_5, 2^{64})$, where
  $R_3 = R_2 + 2^{16}$, $R_4 = R_3 + 2^{24}$, and $R_5 = R_4 + 2^{32}$. Decoders
  reject selectors $c \ge 4$ (when $r - 2 > 2$) as well as 9-byte payloads whose
  offset sum reaches $2^{64}$.

| Code | Header layout | Rung 1 ($[0, R_1)$, 1 B) | $R_2$ (2 B end) | $R_3$ (3 B end) | $R_4$ (4 B end) | $R_5$ (5 B end) | Rung 6 (9 B) |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `TagN(4)` ($T_4$) | $[t:4][L:1][M:1][v:2]$ | $0\text{--}7$ ($R_1 = 8$) | $1{,}032$ | $66{,}568$ | $16{,}843{,}784$ | $4{,}311{,}811{,}080$ | $[R_5, 2^{64})$ |
| `TagN(2)` ($T_2$) | $[t:2][L:1][M:1][v:4]$ | $0\text{--}31$ ($R_1 = 32$) | $4{,}128$ | $69{,}664$ | $16{,}846{,}880$ | $4{,}311{,}814{,}176$ | $[R_5, 2^{64})$ |
| `TagN(0)` ($N$) | $[L:1][M:1][v:6]$ | $0\text{--}127$ ($R_1 = 128$) | $16{,}512$ | $82{,}048$ | $16{,}859{,}264$ | $4{,}311{,}826{,}560$ | $[R_5, 2^{64})$ |

Representative test vectors verified against `putTagN`:
$T_4(1, 5) = \mathtt{15}$,
$T_4(1, 8) = \mathtt{18\;00}$,
$T_4(1, 256) = \mathtt{18\;F8}$ ($256 - 8 = 248$),
$T_4(1, 1032) = \mathtt{1C\;00\;00}$ ($c = 0$, $1032 - 1032 = 0$),
$T_4(\mathtt{E}, 24) = \mathtt{E8\;10}$ (Segment 7 `CircuitMeta` framing tag),
$T_2(3, 5) = \mathtt{C5}$,
$T_2(3, 100) = \mathtt{E0\;44}$ ($100 - 32 = 68$), and
$N(1000) = \mathtt{83\;68}$ ($1000 - 128 = 3 \times 256 + 104$).

### A.3 Universe and Expression Wire Grammars

Universe levels ($\operatorname{Sort}(0) = \operatorname{Prop}$,
$\texttt{Type} = \operatorname{Sort}(\operatorname{succ}(0))$) use `TagN(2)`:
$T_2(0, 0)$ encodes level $0$; $T_2(0, n)$ for $n > 0$ applies $n$ collapsed
successors to one following base universe (so $\operatorname{succ}^3(0)$ is the
two-byte sequence $\mathtt{03\;00}$); $T_2(1, 0)$ and $T_2(2, 0)$ encode
$\max(u, v)$ and $\operatorname{imax}(u, v)$ followed by two child universes;
and $T_2(3, i)$ references positional universe parameter $i$. Entries in a
constant's primary universe table $U$ are algebraically normalized by
`canonUniv` and sorted by serialized byte key, while any unnormalized surface
spellings live outside the hashed constant in `metaUnivs`/`univPatches`.

Expressions $E$ use `TagN(4)` flags `0` through `B` over the enclosing
constant's tables $(S, R, U, B)$:

| Tag | Scalar $n$ / Constructor | Following wire fields and interpretation |
| :--- | :--- | :--- |
| `0` | Univ. index / `Sort` | None; universe $U[n]$. |
| `1` | Var. index / `Var` | None; de Bruijn index ($0 =$ innermost binder). |
| `2` | Univ. arity / `Ref` | $N(i)$ followed by $n$ universe indices $N(u_k)$; external reference $R[i]$ instantiated at $U[u_k]$ (e.g., $\operatorname{Ref}(0, [0, 1]) = \mathtt{22\;00\;00\;01}$). |
| `3` | Univ. arity / `Rec` | $N(i)$ followed by $n$ universe indices; mutual-block sibling $i$. |
| `4` | Field index / `Prj` | $N(i)$ followed by struct expression $E$; projects field $n$ of structure $R[i]$. |
| `5`, `6` | Blob index / `Str`, `Nat` | None; $R[n]$ addresses a raw UTF-8 string (`5`) or minimal little-endian `Nat` (`6`) blob in Segment 1. |
| `7` | Run length / `App` | Function $E$ followed by $n \ge 1$ arguments $E$ in application order ($((f\,a)\,b)\,c = \mathtt{73}\;f\;a\;b\;c$). |
| `8` | Binder count / `Lam` | $n \ge 1$ domain expressions $E$ (outermost first) followed by body $E$; no inline contract bytes. |
| `9` | Binder count / `All` | $n \ge 1$ domain expressions $E$ (outermost first) followed by codomain $E$; binder modes live in $B$. |
| `A` | Packed flags / `Let` | Type $E$, value $E$, body $E$; scalar packs $\mathrm{nonDep} \mathbin{|} (\texttt{LetMode.toCode} \ll 1) < 16$ across all 8 legal `LetMode` codes (`0..6` for `BinderMode`: `many`, `borrowed`, `unique`, `uniqueBorrowed`, `once`, `onceBorrowed`, `erased`; `7` for `borrow`). |
| `B` | Share index / `Share` | None; expands to shared subterm $S[n]$ transparently with respect to de Bruijn shifting. |

Decoders reject empty telescopes ($n = 0$ on `App`, `Lam`, or `All`) as well as
non-maximal telescopes whose head (`App`) or body (`Lam`, `All`) repeats the
outer constructor, preserving a unique canonical AST for every valid byte slice.

### A.4 Five-Tuple Constants, Mutual Blocks, Binder Tables, and Three-Phase Sharing

An `ixon-v5` constant is a five-tuple $C = (I, S, R, U, B)$ serialized as
$$\operatorname{encode}(I) \Vert \operatorname{Vec}(E) \Vert \operatorname{Vec}(A) \Vert \operatorname{Vec}(\mathrm{Univ}) \Vert \operatorname{Vec}(\mathrm{BinderBlock})$$
and addressed by $a = H(\operatorname{encode}(C))$, with every record's
universe-parameter count bounded strictly below `Ixon.maxLevelCount` ($2^{32}$).
Singleton declarations open with $T_4(\mathtt{D}, v)$, whereas mutual blocks
open with $T_4(\mathtt{C}, m)$ followed by $m$ tagged member payloads (`00`
definition, `01` inductive, `02` recursor) sharing the block's $(S, R, U, B)$
tables:

| Byte | Variant | Payload after tag, in wire order (counts in `TagN(0)`; Booleans `00`/`01`) |
| :--- | :--- | :--- |
| `D0` | Definition | Packed byte $((\mathrm{kind} \ll 2) \mathbin{|} \mathrm{safety}) \mathbin{|} (\mathrm{asserts} \ll 4)$ ($\mathrm{kind} \in \{\text{defn } 0, \text{opaque } 1, \text{thm } 2\}$, $\mathrm{safety} \in \{\text{unsafe } 0, \text{safe } 1, \text{partial } 2\}$, high-nibble `DefAsserts` over 6 codes combining $\mathrm{alloc} \in \{\text{unrestricted } 0, \text{noRc } 1, \text{noAlloc } 2\}$ with bit 2 `boundedStack`, zero on theorems); univ count; type $E$; value $E$. |
| `D1` | Recursor | Flags (bit $0 =$ K-like, bit $1 =$ unsafe); univ, param, index, motive, and minor counts; type $E$; `Vec(Rule)`. |
| `D2` | Axiom | Unsafe Boolean; univ count; type $E$. |
| `D3` | Quotient | Quotient kind ($0..3$: `Quot`, `Quot.mk`, `Quot.lift`, `Quot.ind`); univ count; type $E$. |
| `D4` | Ctor projection | Mutual-member index; constructor index; mutual-block address $A$ (empty $S, R, U, B$). |
| `D5`–`D7` | Rec / Ind / Def proj. | Mutual-member index; mutual-block address $A$ (`D5` recursor, `D6` inductive, `D7` definition; empty $S, R, U, B$). |

Nested mutual components omit derived properties (recursiveness, reflexivity,
and nested inductive depth are recomputed by `IxCK`) and pair with the constant's
strictly sorted binder-mode table $B$ (`IxCK/Ixon/Codec.lean`, `Types/Modes.lean`):

```text
Inductive   = flags:u8(bit0=unsafe) lvls:N params:N indices:N typ:E ctors:Vec(Constructor)
Constructor = flags:u8(bit0=unsafe,bit1=fieldModes) lvls:N cidx:N params:N fields:N
              [if bit1: FieldMode[fields]] typ:E   |   Rule = fields:N rhs:E

BinderBlock = shared:u8(0=root,1=sharing) index:N variant:N Vec(BinderNode)
BinderNode  = (tag | (mode << 3)):u8                      [tag in {0:never, 1:zero, 4:undecided}]
            | (2   | (mode << 3)):u8  Vec(N)              [tag = 2: ifAllZero ascending params]
            | 0x03  variant:N                             [tag = 3: share variant; mode bits = 0]
```

In `Constructor`, `flags > 3` is rejected; when bit 1 is set, `fields` bytes of
`FieldMode` (`00` `inherited`, `01` `shared`, requiring at least one `shared`
entry for canonicality) precede `typ:E`. In `BinderNode`, bits `0..2` pack the
3-bit universe-polymorphic `PropWhen` predicate (§1.2) and bits `3..7` pack the
5-bit `AllMode` contract
$\texttt{AllMode.toCode}(m) = m.\mathrm{input} \mathbin{|} (m.\mathrm{result} \ll 3)$
over $\mathrm{input} \in \{0..6\}$ (§A.3) and $\mathrm{result} \in \{0..3\}$
(`0 = shared`, `1 = borrowed`, `2 = unique`, `3 = uniqueBorrowed`), spanning
the 28 legal codes $\{0, \dots, 31\} \setminus \{7, 15, 23, 31\}$ (`0x00` for
unannotated Lean 4 binders). `IxCK/Ixon/WireCheck.lean` enforces local ordering
and canonical parameter bounds (`bindersCanonical`) together with one-to-one
structural correspondence across all root and shared expressions
(`bindersComplete`).

The constant-local sharing DAG $S$ (in which $S[i]$ may reference only $S[j]$
with $j < i$) is constructed by `canonicalSharingTiered`: Phase 1 selects
repeated subtrees under uniform index-width assumptions (`sharing-k16-greedy-v1`:
exact subset search on connected components of size $\le 16$ and deterministic
greedy chaining above $16$, certified in `IxSharingVerify/CanonicalProduction.lean`
and `Family*.lean`, alongside the exact branch-and-bound reference proof in
`UniformOptimality.lean`); Phase 2 assigns the eight single-byte Rung 1 slots
`S[0..7]` (`0xB0..0xB7`) in topological Kahn order (`TieredGuard.lean`); and
Phase 3 performs dynamic-programming rematerialization of entries whose multi-byte
`TagN(4)` index fails to pay for itself (`TieredPhase3.lean`). Literal blobs in
Segment 1 store raw UTF-8 string bytes or minimal little-endian `Nat` bytes
($0 = \mathtt{00}$, $256 = \mathtt{00\;01}$) at address $H(\mathrm{bytes})$.

### A.5 Merkle Trees, Claim Registry, Commitments, Margin Layouts, and Containers

Environment and assumption sets commit to domain-separated BLAKE3 Merkle trees
with leaf hash $L(a) = H(\mathtt{00} \Vert a)$ and internal hash
$J(l, r) = H(\mathtt{01} \Vert l \Vert r)$. Canonical tree construction sorts
and deduplicates 32-byte addresses, hashes leaves via $L$, and pairs adjacent
digests bottom-up, padding odd layers with the 32-byte all-zero sentinel $Z$
(empty root $= Z$; singleton root $= L(a)$). Wire `AssumptionTree` witnesses open
with `E2` followed by a prefix-coded tree (`00 A` leaf, `01` zero-padding
sentinel $Z$, `02 Tree Tree` internal join).

Top-level claims $q$ (digest $d = H(\operatorname{encode}(q))$) and proof
envelopes carry the two-byte scope `04 <validator>` after their `TagN(4)` tag.
Active top-level validator bytes are `00` (`structural-v1`), `03`
(`erased-lean-v2`), `04` (`erased-lean-v2-assumed`), `05`
(`erased-lean-v2-class`), and `07` (`compile-v2`); retired codes (`01`, `02`,
`06`) and reserved codes (`08`, `09`) are rejected (`Ix/Claim.lean`). Recursive
intermediate states inside `ix_aggr` (`Ix/DynamicLink/Codec.lean`,
`Ix/Aggr/Verification.lean`) use disjoint internal validator bytes rejected by
top-level decoders: `10`/`11` for evaluation-assumed states, `12`/`13` for
dynamically linked external circuits, `14`/`15` for Shape-18 Mode-2 (`@Eq`)
unlinked discharged outputs, and `16`/`17` for partially discharged Mode-2
states, paired with companion wire records `E8 0D` (`DynamicLinkStatement`,
$51+$ B; 315 B for an 8-word-in/8-word-out bridged instance), `E8 0E`
(`EvalAssumption`), `E8 0F` (`LinkedCircuitEntry`, 210 B), and `F8 01`
(`DynamicLinkProof`). Writing $c \in \{65, 97\}$ for the byte length of
`ClaimContext` $\kappa = \mathrm{spec}{:}A \Vert \mathrm{binding}{:}A \Vert \mathrm{axioms}{:}\operatorname{Option}(A)$
and $o \in \{1, 33\}$ for an optional trailing `Option(A)`:

| Claim tag | Proof tag | Validator | Variant | Payload after `04 <val>` scope, in wire order | Claim size (B) |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `E3` | `F0` | `03` | `Eval` | $\kappa$, input $A$, output $A$, `Option(A)` assumptions | $67 + c + o$ |
| `E4` | `F1` | `03`/`04` | `Check` | $\kappa$, constant $A$, `Option(A)` assumptions | $35 + c + o$ |
| `E5` | `F2` | `03`–`05` | `CheckEnv` | $\kappa$, constant-set root $A$, `Option(A)` assumptions | $35 + c + o$ |
| `E6` | `F3` | `00` | `Reveal` | Commitment $A$, selective-field record $F$, `Option(A)` `binders` | $35 + |F| + o$ |
| `E7` | `F4` | `00` | `Contains` | Tree root $A$, constant $A$ | $67$ |
| `E8 00` | `F5` | `03` | `Catalog` | Member-claim Merkle root $A$ | $36$ |
| `E8 01` | `F6` | `02` | *(retired)* | Retired resource claim (rejected by v5 decoders) | -- |
| `E8 02` | `F7` | `03` | `Binding` | Specification digest $A$, role-table binding digest $A$ | $68$ |
| `E8 05` | `F8 00` | `07` | `Compile` | `env`:$A$, `Option(A)` `roleTable`, `target`:$A$, `policy:u8`, `abiArity`:$N$, `elfHash`:$A$ | $103+$ |
| `E8 0B` | `F8 02` | `03` | `ElabClaim` | `kind:u8`, `flags:u8`, `sourceAddr`:$A$, `outputAddr`:$A$, opt. `imports`/`syntax`/`exports` ($A$) | $70\text{--}166$ |

- **Blinded commitments and `Reveal` bitmasks:** A salted commitment over 32-byte
  randomness $s$ and constant address $a$ has digest
  $c = H(\mathtt{E1} \Vert s \Vert a)$ and 65-byte opening $\mathtt{E1} \Vert s \Vert a$.
  In `Reveal` (`E6`), $F$ opens with a 1-byte constant variant (`0..8`) and a
  `TagN(0)` presence bitmask followed by the selected fields in ascending bit
  order, while the trailing `Option(A)` optionally commits to the binder-table
  digest $H(\operatorname{putBinders}(B))$; revealing only that a definition is
  `safe` with `binders = none` occupies 39 bytes
  ($\mathtt{E6\;04\;00} \Vert c \Vert \mathtt{00\;02\;01\;00}$).
- **Zero-framing Merkle margin paths (`Ix/Margin.lean`):** Given a batch or
  `TruthLib` root $R_{\mathrm{batch}}$, a general depth-$d$ inclusion path with
  a $w$-byte little-endian leaf index occupies $w + 32d$ bytes ($1{,}028\text{ B}$
  at $d = 32, w = 4$; $2{,}056\text{ B}$ at $d = 64, w = 8$). For tables of up
  to $2^8 = 256$ theorems ($w = 1$), `Ix.Margin` defines two 257-byte
  specializations (§9.1): path-only `MarginProof`
  ($\texttt{[index:u8]} \Vert \texttt{sib}_0 \Vert \cdots \Vert \texttt{sib}_{d-1}$,
  $1 + 32d\text{ B} = 257\text{ B}$ at $d = 8$, checked by folding
  $h_0 = L(\mathrm{leaf})$ through $J$ along the bits of `index`) and
  inline-digest `MarginEmbeddedProof`
  ($\texttt{[index:u8]} \Vert \texttt{[leaf:32B]} \Vert \texttt{sib}_0 \Vert \cdots \Vert \texttt{sib}_{d-1}$,
  $33 + 32d\text{ B} = 257\text{ B}$ at $d = 7$ across $\le 128$ theorems).
- **Environment bundles (`.ixe`) and catalogs (`.ixc`):** An `.ixe` file pairs
  an `E4` (unbound) or `E5` (role-bound, embedding the 5,069-byte `E8 03`
  role-table preimage and its digest) header with six `TagN(0)`-counted segments
  and an optional unhashed Segment 7 trailer (`Ix/Ixon/CircuitMeta.lean`):

```text
Header (unbound) = E4 root:A main:Option(A) assumptions:Vec(A)
Header (bound)   = E5 root:A main:Option(A) assumptions:Vec(A) binding-addr:A binding:Bytes
1. Blobs      = Vec(A Bytes)            4. Names       = Vec(A NameComponent)
2. Constants  = Vec(A Bytes)            5. Named       = Vec(name:N const:N hint:N Bytes)
3. Anon hints = Vec(delta:N hint:N)     6. Commitments = Vec(commit:A secret:A payload:A)
7. CircuitMeta (opt.) = E8 10 payloadLen:N <01 flags:u8 inlineMaxNodes:N aiurConfig budget
                        Vec(A FnSchedule) Vec(N FnSchedule) Vec(Str Vec(Str)) Vec(CircuitGuessMeta)>
```

  Segments 1 and 2 are sorted in ascending 32-byte address order; anonymous
  kernel checking reads only Segments 1–3, while Segments 4–5 carry lossless
  nominal and syntax arenas (`ConstantMeta`) and Segment 7 carries `IxCCAiur`
  inlining, grouping, lane-width, fuel, and `checked def` guess schedules
  without perturbing Segment-2 hashes. A `.ixc` catalog (`Ix/Catalog.lean`)
  pairs member `.ixe` files with a version-3 binary manifest (magic
  `49 58 43 00 00 00 00 00`, scope `04 03`, canonical `members` and `content`
  Merkle roots, and fixed-width little-endian `Member` descriptors).

### A.6 Worked Hexadecimal Example: `propId`

Consider `theorem propId (P : Prop) (h : P) : P := h`. Lowered through the
certified exporter with empty sharing and reference tables ($S = [], R = []$),
universe table $U = [0]$, type
$T = \operatorname{All}(2, [\operatorname{Sort}(0), \operatorname{Var}(0)], \operatorname{Var}(1))$,
proof term
$p = \operatorname{Lam}(2, [\operatorname{Sort}(0), \operatorname{Var}(0)], \operatorname{Var}(0))$,
and canonical binder table $B$, `propId` serializes to a **28-byte** `ixon-v5`
constant, a **101-byte** unconditional `Check` claim (under specification digest
$s$ and toolchain role-binding digest $\beta$), and a **167-byte** minimal
unbound `.ixe` bundle (`483 B` when full Segment 4–5 display names and syntax
metadata are attached):

```text
Constant (28 B): D0 09 00 | 92 00 10 11 | 82 00 10 10 | 00 | 00 | 01 00
                 | 02 00 00 00 02 01 01 00 01 00 02 01 01
a = H(constant) = abc414fda6c86538a26afae4d7e30343093f105d45fd6ebf09adc8ac20b8d7f3
r = H(00 || a)  = db9f60c054ef86eb1d514eb6473957d1955cfbace59eff745f9c6fcf8359ae0c
d = H(E4 || 04 03 || s || beta || 00 || a || 00)             [101-byte Check claim]
Bundle (167 B):  E4 [r:32] 01 [a:32] 00 | 00 | 01 [a:32] 1C [const:28]
                 | 00 | 01 [H(00):32] 00 | 00 | 00
```

In the 28-byte constant, `D0 09 00` encodes a `safe` theorem (`kind = 2`,
`safety = 1` $\Rightarrow (2 \ll 2) \mathbin{|} 1 = \mathtt{09}$) with `00`
universe parameters; `92 00 10 11` and `82 00 10 10` are the flattened two-binder
`All` and `Lam` telescopes; `00`, `00`, and `01 00` encode $S = []$, $R = []$,
and $U = [0]$; and the trailing 13 bytes encode the two root `BinderBlock`s
(`00 00 00` for the type and `00 01 00` for the value, each holding two `01`
bytes packing `PropWhen.zero` with default `AllMode` `0x00`). Renaming `propId`,
`P`, or `h` modifies only Segments 4–5, leaving $a$, $r$, and $d$ bit-for-bit
identical.

### A.7 Serialization and Content-Addressing Benchmark Comparison

The table below compares `ixon-v5` across `Init+Std` and `Mathlib` against Lean
4's native `.olean` region dumps, `lean4export` NDJSON 3.1 (used by
`nanoda_lib`, `Comparator`, and `con-leche`), and `HashMath` (Schlesinger,
2026) in both full-shattering (Mode A) and shared-DAG-only (Mode B) regimes.
Measured `v0.5` serialization footprints on Lean `v4.34.1` at `f3530f17a7`
(`bytes / 1e6`; `IxON` v5 reports full role-bound `.ixe` containers across
Segments 0–7 alongside anonymous Segment 0–3 checking prefix sizes in
parentheses)[^format-notes]:

| Dimension | `.olean` | `lean4export` | `HashMath` Mode A | `HashMath` Mode B | `IxON` v5 |
| :--- | :--- | :--- | :--- | :--- | :--- |
| Wire format | C++ heap dump | NDJSON 3.1 | Canonical binary | Canonical binary | **Binary `TagN` v5** |
| $\alpha$-invariant ID | No (nominal) | No (seq. IDs) | Yes (SHA-256) | Yes (SHA-256) | **Yes (BLAKE3)** |
| Subterm sharing | Heap pointers | Exporter `ie` | Global DHT ($>33$ B) | DAG DHT ($>33$ B) | **Certified 3-phase** |
| Verified codec | No | No | No | No | **Yes (`IxCK`)** |
| `Init+Std` raw (MB) | 677.9 | 596.7 | 942.8 | 443.1 | **260.6** (129.6 anon) |
| `Init+Std` `zstd -3` (MB) | 201.2 | 102.2 | 889.0 | 224.6 | **146.0** (56.4 anon) |
| `Init+Std` `zstd -19` (MB) | 167.1 | 66.4 | 820.6 | 178.3 | **111.8** (39.6 anon) |
| `Mathlib` raw (MB) | 5,624.7 | 6,184.4 | 9,232.5 | 4,283.2 | **2,410.1** (1,256.2 anon) |
| `Mathlib` `zstd -3` (MB) | 1,718.1 | 1,014.5 | 9,022.0 | 2,429.7 | **1,465.5** (636.6 anon) |
| `Mathlib` `zstd -19` (MB) | 1,437.1 | 655.9 | 8,427.6 | 2,075.9 | **1,160.1** (456.0 anon) |
| `Mathlib` bodies raw (MB) | -- | -- | 5,880.6 | -- | **1,204.0** (480.7 hash-free) |
| `Mathlib` bodies `zstd -19` (MB) | -- | -- | 5,249.6 | -- | **415.5** (259.5 hash-free) |
| Round-trip fidelity | Exact (Lean) | Lossy `ie` | Partial | Partial | **Exact (Segments 4–5)** |

[^format-notes]: Stock `lean4export` omits `isInternal` roots (`13,630` declarations in `Init+Std` and `64,538` in `Mathlib`) and keys its `ie` sharing table on `Expr.eqv`, overwriting binder names across $\alpha$-equivalent subterms. Unmodified `HashMath` covers `64.9%`/`67.8%` of `Init+Std`/`Mathlib`, and an unshattered-tree bug in its `Subterm.lean` inflates unpatched output to `4.09 TB` / `46.58 PB`; the table reports patched `HashMath`, where Mode A shatters every node $>33$ B into a global hash table (`10.24M` / `101.57M` entries) and Mode B shatters only per-declaration shared DAG nodes $>33$ B (`1.36M` / `12.90M` entries).

Three architectural differences drive the compression and verification gaps
above:

1. **Local three-phase sharing vs. global 32-byte digest shattering.** Inline
   cryptographic hash pointers (`HashMath`'s 33-byte `href` nodes) cannot
   profitably share any subterm of 33 bytes or less and inject high-entropy
   32-byte digests directly into expression spines, defeating downstream LZ/entropy
   coding (`2,075.9 MB` even after `zstd -19` in Mode B, and `5,249.6 MB` on Mode A bodies). Isolating 32-byte
   digests into per-constant `refs` tables (`638.5 MB` raw compressing `6.5×` to `97.9 MB` under `zstd -19`) while sharing subterms down to 2 bytes
   via 1–2 byte `TagN(4)` `Share` indices yields a $1.79\times$ smaller
   `zstd -19` footprint than `HashMath` Mode B and $1.24\times$ smaller than
   compressed `.olean` files even with `1,153.9 MB` of display metadata included, and $4.55\times$ and $3.15\times$ smaller (`456.0 MB`) on the anonymous checking prefix.
2. **$\alpha$-quotienting without metadata loss or text-parsing overhead.**
   Collapsing $\alpha$-equivalent proof terms into a single Segment-2 entry
   deduplicates boilerplate proofs while preserving exact source binder names
   and syntax in Segments 4–5, whereas NDJSON text parsing alone accounted for
   $1.85 \times 10^{12}$ instructions ($18.1\%$ of total checking time) in
   `con-leche`'s profiling of `Mathlib`.
3. **Field-independent BLAKE3-256 vs. algebraic sponges.** Algebraic hashes such
   as Poseidon2 reduce raw multiplication counts for in-circuit hashing, but run
   orders of magnitude slower on CPUs across multi-gigabyte libraries, carry a
   shorter cryptanalytic track record, and tie every mathematical content
   address permanently to a single prime field. `IxON` commits all identities
   with standard BLAKE3-256 (multi-GB/s host throughput, field-independent
   256-bit addresses, 127.71-bit classical sponge ceiling, and 84/83-bit
   BHT/CMS19 quantum collision bounds) while `IxVM` and `CertiFRI` amortize
   in-circuit BLAKE3 verification through lookup-accelerated `UInt8`/`UInt32`
   chips and horizontal SIMD-lane vectorization.

## Appendix B: IxCC Intermediate Representations and Benchmarks

### B.1 Shared Front-Half IR Ladder and Set-Theoretic Grounding

`IxCC` lowers authenticated `ixon-v5` declarations through a four-stage shared
front half (`IxON -> Src -> Lam -> Anf -> Fir`, rechecked end-to-end by
`IxCC.Recheck.runFir`; §6.1) structured around produce-and-recheck translation
validation (`TLang`, `TSim`, `TRefines`), in which untrusted optimization passes
emit candidate lowered programs together with compact replay witnesses checked
by small proved validators:

1. **`IxON -> Src` (+ `SrcG` relational overlay) and set-theoretic grounding.**
   `IxCC.Argument.readAligned` ingests authenticated `.ixe` bytes
   (`readAligned_closed`), extracts executable `IxCC.Src` definitions, and
   grounds their operational evaluation directly inside `IxCK`'s set-theoretic
   model $\mathcal{M}$ (`Ix.Kernel.Model V env`) via `IxCC.Grounding`
   (`rootSound`, `rootSound_noCanon`, `rootSound_678`) and the aligned-reading
   bridge (`KeptExactX`, `aligned_bridge_of_keptExact_readAligned`). `SrcShape`
   certifies escape-free value shapes and progress
   (`plain_exe_sound_of_neverWrong`). Over the same `Src.Program` AST, `SrcG`
   (`IxCC/IxCC/Src/EvalG.lean`) defines a thin relational semantics for
   `checked def` / `@[circuit_guess]` hints (`guess f c θ` carrying a proof
   $\theta : \forall xs\,y,\ c\,xs\,y = \mathrm{true} \to y = f\,xs$, validated
   by `IxCC.Src.Table.Guess.checkGuess`); native compilation retains pure
   functional semantics while `IxCCAiur`'s `GuessLower` rewrites verified hints
   into nondeterministic circuit advice plus Boolean checks.
2. **`Src -> Lam` (level-exact erasure).** Erases proof terms, type indices, and
   universe parameters using `ixon-v5`'s verified `PropWhen` binder annotations
   (`IxCC.Src.Relevance.Proof.ModeEq.check_modeEq`), lowering structural
   recursors and quotient eliminators into flat constructor pattern matches.
3. **`Lam -> Anf` (A-normalization, specialization, and 0-CFA).** Performs
   A-normalization, bounded shrinking, dead-code pruning, and size-guarded
   inlining (`IxCC/IxCC/Anf/Pipeline.lean`), partial-application specialization
   (`Anf.Specialize.Def.pap`), and whole-program 0-CFA defunctionalization,
   eliminating all indirect higher-order calls.
4. **`Anf -> Fir` (typed first-order IR).** Emits typed first-order procedures
   with explicit constructor layouts and value shapes (`IxCC.Fir.Program`,
   rechecked by `IxCC.Recheck.runFir`), forming the shared branch point between
   the native x86-64 backend and the `Aiur` circuit backend.

### B.2 Native x86-64 ELF64 and Formal Aiur Backends

- **Native x86-64 ELF64 backend (`Fir -> Own -> Cfg -> Lir/Opt -> Xv -> X86 ELF64`):**
  - `Own`: borrow inference, Perceus functional-but-in-place (FBIP) reference
    counting, Kosaraju-guarded `SmallInline`, and `PreLoopAlias`.
  - `Cfg`: algebraic data-type layout, closure records, unified 12/12 RC array
    lowering (`arr_object_call_sound`, byte-level replay `RcReplay.runUnified`),
    monomorphic `.w8`–`.w64` unboxed scalar arrays, and pure `IxMP`/`BigNat`
    arbitrary-precision limb arithmetic (Karatsuba multiplication, Knuth
    Algorithm D / Möller–Granlund division, and Lehmer GCD proved functionally
    correct in Lean 4 with zero `libgmp` dependency). Under `--bignat`,
    `BigNatReplay.run_sound` and `verifyExeBytes_bignat_sound` verify
    `Src -> Fir` refinement, library-pinned (`"ixcc/bignat-cert/1"`)
    zero-`natOverflow` limb arithmetic, and `Lir -> ELF64` machine-code
    simulation, while `Fir/Cfg -> Lir` semantic refinement across
    `Rt.BigNat.lowerRepBig` remains open in Release 0.5
    (`provenanceCovered = false`, failing closed unless `--rc off --uncertified`
    is passed).
  - `Lir/Opt`: SSA global value numbering (GVN), loop-invariant code motion
    (LICM), store-to-load forwarding, and bounds-check elimination (BCE)
    validated per build by `Lir.Opt.validateCert` (`OptReplay.runOpt_sound`),
    paired with directly verified `IfConv` conditional-move lowering
    (`IxCC.Lir.Proof.Opt.IfConv`).
  - `Xv -> X86 ELF64`: up to 14-GPR iterated register coalescing (`14` with
    `allowRbp`, `13` when reserving a frame pointer), Ring-0 software-isolated
    process (SIP) memory confinement, and zero-`libc` Linux x86-64 ELF64
    emission over static `PT_LOAD` segments (`LayoutIs`) and five modeled Linux
    syscalls (`prctl`, `seccomp`, `read`, `write`, `exit`). Default
    `--embed-cert` appends a mode-`0x01` replay `.ix.cert` trailer checked
    offline by `ixcc verify-exe` (`correctGroundedShipped_of_verifyExeBytesGroundedBytes`;
    mode `0x02` reserves the envelope layout for succinct STARK trailers).
- **Formal `Aiur` zkDSL backend (`IxCCAiur`):**
  - *Unboxing, pointer boxing, and fuel erasure:* `TypedLower`, `Peephole`, and
    `TypedWorld` unbox scalars and flat records; `&D<d>` pointer boxing enables
    $O(1)$ `ptrEq` shortcuts (with exact forward completeness proved in
    `Aiur/Aiur/Optimized/ExactCompleteness.lean` and
    `IxCCAiur/IxCCAiur/OptimizedForwardBridge.lean`); and `FuelErase` removes
    structural recursion fuel columns once `Depth` call-graph acyclicity holds.
  - *Fail-closed `--certified-build` chip optimizers:* Admits `TypedLower`,
    `PtrEqReflect`, `FuelErase`, `DeadFieldErase`, `SplitFastpath`,
    `InlineFuse` + `StreamElim` (under `--params-entry`),
    `CompressionIntrinsics` (`WitnessIO` streams and 11-domain BLAKE3),
    `Grouping`, quotient-aware `DegreeBudget` (raising AIR constraint degree up
    to $2^{\mathrm{log\_blowup}} + 1$ when LogUp columns already pay for that
    quotient degree; `chosen_max_degree = 4` on pinned `IxVM-C`), and horizontal
    `Vectorize` ($w_{\mathrm{lane}} \le 16$ with certified multi-lane row
    weighting). Passes with standalone backward proofs not yet wired into
    `--certified-build` (`GuessLower`, `PartialEval`, `FieldLower`) fail closed
    unless `--uncertified` is specified explicitly.
  - *Multi-STARK lowering:* `lowerFullSystemWithPolicy`
    (`Aiur/Aiur/MultiStarkSpec.lean`, proved bidirectionally in
    `MultiStarkBridge` and `MultiStarkBridgeForward`) lowers grouped chips to
    `CertiFRI` AIR specifications, and `CompiledCert` (`AliasedTypedCert`) binds
    the serialized `.ixa` package bytes.

### B.3 Certified Key- and Claim-Pinning Compiled STARK Verifiers (`OuterCompiled` / `OuterClaim`)

To remove the Lean 4 runtime, `libgmp`, and `glibc` from transparent outer proof
verification (§6.2), `IxCC` compiles eight verifiers built atop
`Ix/Cert/MultiStark/OuterCompiled.lean` and `Ix/Cert/MultiStark/Ep1Claim.lean`
into standalone zero-`libc` x86-64 ELF64 executables carrying Mode `0x03`
`.ix.cert` grounded counted-cells trailers (`95.50–98.03 MB` / `91.08–93.49 MiB`
each, trailer included, with 13 seeded `NatEntry` primitives). Every Goldilocks
element $x < 2^{64} - 2^{32} + 1$ is represented as two unboxed `UInt32` limbs
(`2xUInt32`) for exact $\mathbb{F}_p$ and $\mathbb{F}_{p^3}$ arithmetic without
128-bit widening or heap allocation, and transcript hashing runs pure-`UInt32`
BLAKE3 (`b3HashTranscriptSingle` / `B3Src`) over unboxed `.w32` arrays with zero
external cryptographic FFI calls.

Each shipped binary hard-codes its outer verifying-key digest
(`blake3KeyDigest32`) and enforces `rejectInactivePreprocessed := true`, while
the four `claim-*` binaries additionally deserialize and check `Ix.Claim` bytes
in-ELF (`Scripts/Ep1/elf-digests.txt` on commit `f3530f17a7`):

| Profile | Lowering (`hops`, `lb`, region) | ELF size (B) | Pinned VK BLAKE3 prefix | ELF BLAKE3 prefix | Entry & 124-bit Route D soundness theorem |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `compact` | 1-hop `compiled-trace-v1` (`1`, `lb=4`, `1 GiB`) | `95,507,960` | `e7b0eade7a4b...` | `f160f706037a...` | `verifyEp1CompactPinned_sound_bits_124_ep1` |
| `balanced` | 1-hop `compiled-trace-v1` (`1`, `lb=4`, `1 GiB`) | `95,504,424` | `9f47247711ec...` | `16dc1059a9b7...` | `verifyEp1BalancedPinned_sound_bits_124_ep1` |
| `claim-compact` | 1-hop `compiled-trace-v1` (`1`, `lb=4`, `1 GiB`) | `97,029,256` | `e7b0eade7a4b...` | `c56f4e25c3af...` | `verifyEp1ClaimCompactPinned_sound_bits_124_ep1` |
| `claim-balanced` | 1-hop `compiled-trace-v1` (`1`, `lb=4`, `1 GiB`) | `97,025,680` | `9f47247711ec...` | `82c4cb8d2fc1...` | `verifyEp1ClaimBalancedPinned_sound_bits_124_ep1` |
| `tiling2-compact` | 4-hop `lean-tiling2-v1` (`4`, `lb=5`, `64 MiB`) | `95,504,752` | `4b44be687083...` | `364440ff7661...` | `verifyEp1Tiling2CompactPinned_sound_bits_124_ep1` |
| `tiling2-balanced` | 4-hop `lean-tiling2-v1` (`4`, `lb=5`, `64 MiB`) | `95,508,304` | `f75a0f221838...` | `4e3e625eeb95...` | `verifyEp1Tiling2BalancedPinned_sound_bits_124_ep1` |
| `claim-tiling2-compact` | 4-hop `lean-tiling2-v1` (`4`, `lb=5`, `64 MiB`) | `98,028,488` | `4b44be687083...` | `1f98547b7f48...` | `verifyEp1ClaimTiling2CompactPinned_sound_bits_124_ep1` |
| `claim-tiling2-balanced` | 4-hop `lean-tiling2-v1` (`4`, `lb=5`, `64 MiB`) | `98,032,088` | `f75a0f221838...` | `3992213c4ce0...` | `verifyEp1ClaimTiling2BalancedPinned_sound_bits_124_ep1` |

At runtime, each ELF reads three length-prefixed byte slices from `stdin`
(`[u32 vkLen][vk]`, `[u32 midLen][mid]`, `[u32 compactLen][compact]`) and prints
`#1` on accept or `#0` on reject; because raw ELFs exit `0` in both cases,
callers invoke them through `Scripts/Ep1/Accept.lean`
(`--expected-claim-digest`, fail-closed by default). `Scripts/VerifyEp1Elf.lean`
audits all eight binaries end-to-end via Route D
(`IxCC.Correct.Ep1Bridge.Cells.verify_sound` in
`IxCC/IxCCCorrect/Ep1Bridge/CellsShipped.lean`), composing machine-code
refinement with 124-bit single-call classical byte-ROM soundness
(`ep1-pinned-keys` and `ep1-tiling2-pinned-keys` run in CI/nightly CI and
`tiling2-fixed-root-check` evaluates transparent Hop-4 `fixedRoot` offline in
`16m 12s` and `27.2 GiB` RSS across 32 CPU threads;
hiding `--stark-zk` outer proofs are checked by the Lean and Rust verifiers at
123.7-bit ROM rather than a compiled ELF in Release 0.5). Raw Mode-`0x03` static
ELFs verify a 4-hop outer proof in `40–50 ms` and `23.0–24.0 MiB` RSS
(`0.55–0.57 s` via `Scripts/Ep1/Accept.lean` vs. `2.94–3.09 ms` in the
unverified native Rust checker).

### B.4 Full 34-Fixture $\times$ 10-Compiler Benchmark Suite and Unboxed-Array Ablation

`IxCC` is evaluated across 34 benchmark fixtures partitioned into five suites
(`Scalars`: 9, `Lists`: 5, `Trees`: 8, `Arrays`: 6, `Bignums`: 6) against nine
peer compilers (`IxCC/benchmarks/comparisons/toolchains.json`): Lean 4 (`leanc -O3`),
CompCert 3.16, CakeML v3479, OCaml 5.4+flambda, Koka 3.2.2, mode-annotated
OxCaml (joining the clean-room `v0.5` run), Rust (`rustc -C opt-level=3`),
Clang (`-O3`), and GCC (`-O3`). Scalar loops run under the in-process `Entry`
timing harness to isolate tight loops from process spawn latency; the four
heap-allocating suites run under the full-process `Lifecycle` (`Process`)
harness across 5 warm iterations after 1 warmup (`getrusage` wall time and peak
RSS). Static audit of `IxCC` on `f3530f17a7` (`IxCC/nix/ci-coverage.json`,
`IxCC/IxCC/Tools/BuildGraph.lean`) records `1,340` production modules in
`closure ["IxCC"]`, `2,329` CI-covered modules (`2,175` proof + `89` grounding +
`65` target), `9,220` proof + `655` grounding + `349` target axiom assertions,
and `0` trusted native BLAKE3 externs.

In the full 34-fixture matrix below, `[TBD]` marks the clean-room `v0.5` EC2
`r8i.16xlarge` rerun slot alongside paired directional reference medians; `--`
denotes excluded or unsupported peer cells (`sum-loop` on Rust/Clang, where LLVM
folds the closed-form summation to $O(1)$ `0 ns`; Koka on non-list/tree suites;
CompCert on `rbmap_checkpoint`/`binarytrees` twin harnesses; and `Bignums` run
under `IxCC --bignat` partial-replay mode):

| Suite | Fixture | `IxCC` v0.5 | `IxCC` Ref. | Lean 4 | CompCert | CakeML | OCaml | Koka | Rust | Clang | GCC |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| Scalars | `fib` | `[TBD]` | 236.3 ms | 404.1 ms | 423.5 ms | 553.3 ms | 373.0 ms | -- | 183.4 ms | 173.6 ms | 84.22 ms |
| Scalars | `sum-loop` | `[TBD]` | 20.81 ms | 93.35 ms | 21.36 ms | 132.7 ms | 41.90 ms | -- | -- | -- | 20.80 ms |
| Scalars | `ackermann` | `[TBD]` | 28.95 ms | 36.01 ms | 41.64 ms | 52.98 ms | 32.21 ms | -- | 24.43 ms | 28.46 ms | 13.38 ms |
| Scalars | `tak` | `[TBD]` | 3.12 ms | 4.52 ms | 4.37 ms | 5.74 ms | 3.16 ms | -- | 2.81 ms | 2.76 ms | 1.70 ms |
| Scalars | `gcd` | `[TBD]` | 230 ns | 226 ns | 158 ns | 267 ns | 212 ns | -- | 163 ns | 167 ns | 160 ns |
| Scalars | `collatz` | `[TBD]` | 100.3 ms | 260.1 ms | 144.1 ms | 564.7 ms | 228.2 ms | -- | 82.04 ms | 83.24 ms | 112.1 ms |
| Scalars | `prime-count` | `[TBD]` | 234.5 ms | 375.4 ms | 258.2 ms | 622.0 ms | 254.0 ms | -- | 224.0 ms | 219.6 ms | 259.4 ms |
| Scalars | `even-odd` | `[TBD]` | 40.4 $\mu$s | 951.6 $\mu$s | 60.8 $\mu$s | 147.9 $\mu$s | 80.6 $\mu$s | -- | 41.4 $\mu$s | 41.0 $\mu$s | 80.3 $\mu$s |
| Scalars | `sfib` | `[TBD]` | 43.63 ms | 130.3 ms | 119.9 ms | 265.3 ms | 59.98 ms | -- | 30.23 ms | 29.32 ms | 30.66 ms |
| Lists | `nqueens` | `[TBD]` | 505.8 ms | 956.0 ms | 762.5 ms | 1,316 ms | 746.4 ms | 507.9 ms | 694.7 ms | 702.1 ms | 718.7 ms |
| Lists | `queue` | `[TBD]` | 113.1 ms | 202.1 ms | 196.6 ms | 486.1 ms | 435.5 ms | 271.3 ms | 276.7 ms | 167.2 ms | 167.4 ms |
| Lists | `reverse` | `[TBD]` | 2,143 ms | 2,358 ms | 1,931 ms | 2,675 ms | 26,722 ms | 1,152 ms | 1,335 ms | 1,684 ms | 1,576 ms |
| Lists | `foldl` | `[TBD]` | 1,471 ms | 6,451 ms | 1,914 ms | 4,409 ms | 1,380 ms | 2,837 ms | 1,592 ms | 1,576 ms | 1,454 ms |
| Lists | `list-qsort` | `[TBD]` | 170.4 ms | 900.3 ms | 160.0 ms | 930.8 ms | 2,660 ms | -- | 183.3 ms | 159.7 ms | 142.4 ms |
| Trees | `rbmap` | `[TBD]` | 516.2 ms | 515.3 ms | 585.3 ms | 922.6 ms | 329.0 ms | -- | 680.3 ms | 326.4 ms | 278.2 ms |
| Trees | `rbmap_fbip` | `[TBD]` | 301.4 ms | 494.9 ms | 609.9 ms | 1,024 ms | 288.0 ms | -- | 767.8 ms | 354.4 ms | 296.0 ms |
| Trees | `rbmap_checkpoint` | `[TBD]` | 4,744 ms | 5,104 ms | -- | 2,377 ms | 3,531 ms | -- | 3,543 ms | 4,216 ms | 4,093 ms |
| Trees | `const_fold` | `[TBD]` | 1,129 ms | 2,435 ms | 2,638 ms | 2,271 ms | 6,809 ms | 1,405 ms | 3,286 ms | 2,667 ms | 2,374 ms |
| Trees | `binarytrees` | `[TBD]` | 3,957 ms | 4,237 ms | -- | 7,029 ms | 4,223 ms | 4,687 ms | 9,898 ms | 2,601 ms | 1,354 ms |
| Trees | `deriv` | `[TBD]` | 27.14 ms | 22.01 ms | 59.31 ms | 36.46 ms | 26.86 ms | 15.96 ms | 55.22 ms | 45.75 ms | 43.33 ms |
| Trees | `knuth-bendix` | `[TBD]` | 474.5 ms | 582.7 ms | 343.2 ms | 745.1 ms | 279.9 ms | -- | 346.6 ms | 335.4 ms | 277.8 ms |
| Trees | `boyer` | `[TBD]` | 452.1 ms | 509.4 ms | 557.0 ms | 900.2 ms | 375.6 ms | -- | 442.0 ms | 551.1 ms | 488.0 ms |
| Arrays | `fannkuch` | `[TBD]` | 950.5 ms | 1,159 ms | 146.7 ms | 497.7 ms | 159.3 ms | -- | 164.3 ms | 156.0 ms | 160.7 ms |
| Arrays | `nsieve` | `[TBD]` | 119.0 ms | 142.3 ms | 40.88 ms | 137.1 ms | 62.84 ms | -- | 35.39 ms | 38.00 ms | 35.62 ms |
| Arrays | `array-qsort` | `[TBD]` | 139.2 ms | 116.1 ms | 57.81 ms | 139.4 ms | 89.99 ms | -- | 55.82 ms | 55.31 ms | 55.93 ms |
| Arrays | `aes` | `[TBD]` | 1,684 ms | 390.6 ms | 569.0 ms | 3,660 ms | 1,066 ms | -- | 65.53 ms | 61.29 ms | 78.44 ms |
| Arrays | `blake3` | `[TBD]` | 107.0 ms | 49.40 ms | 21.61 ms | 756.8 ms | 31.85 ms | -- | 11.41 ms | 9.85 ms | 11.29 ms |
| Arrays | `stark-key-validate` | `[TBD]` | 558.3 ms | 332.8 ms | 175.1 ms | 2,649 ms | 184.6 ms | -- | 38.14 ms | 45.30 ms | 55.36 ms |
| Bignums | `big-fib` | `[TBD]` | 325.7 ms | 27.79 ms | 21.25 ms | 70,204 ms | 21.49 ms | -- | 20.19 ms | 19.62 ms | 19.50 ms |
| Bignums | `factorial` | `[TBD]` | 465.2 ms | 68.14 ms | 52.36 ms | 166,463 ms | 49.35 ms | -- | 47.79 ms | 46.96 ms | 49.65 ms |
| Bignums | `pi-digits` | `[TBD]` | 232.6 ms | 292.1 ms | 105.1 ms | 2,973 ms | 253.5 ms | -- | 97.45 ms | 93.65 ms | 100.5 ms |
| Bignums | `big-mul` | `[TBD]` | 486.1 ms | 68.31 ms | 60.28 ms | 30,630 ms | 64.89 ms | -- | 62.27 ms | 62.21 ms | 60.24 ms |
| Bignums | `big-div` | `[TBD]` | 580.7 ms | 73.00 ms | 73.69 ms | 3,715 ms | 93.40 ms | -- | 69.99 ms | 69.05 ms | 73.14 ms |
| Bignums | `big-gcd` | `[TBD]` | 106.3 ms | 37.32 ms | 38.58 ms | 10,504 ms | 36.83 ms | -- | 34.79 ms | 34.88 ms | 33.53 ms |

Isolating monomorphic `.w8`–`.w64` unboxed scalar arrays, hoisted uniqueness
checks, certified LICM/BCE, and bit-operation fusion on the six array and
cryptographic workloads shrinks `.text` code size by `29%–56%` while yielding
`1.30–2.74x` speedups over boxed arrays:

| Array / Crypto Fixture (Input) | `v0.5` Pin | Boxed Baseline | Lean Ref. | Unboxed + Opt | Speedup | `.text` Code Size |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `aes` (`200000`) | `[TBD]` | 1,577 ms | 1,575 ms | 575.0 ms | **2.74$\times$** | `112.7 -> 65.9 KiB` (`-42%`) |
| `stark-key-validate` (`4000`) | `[TBD]` | 534.3 ms | 481.3 ms | 295.0 ms | **1.81$\times$** | `249.5 -> 176.7 KiB` (`-29%`) |
| `blake3` (`4194304`) | `[TBD]` | 98.71 ms | 91.48 ms | 55.00 ms | **1.79$\times$** | `51.0 -> 22.8 KiB` (`-55%`) |
| `fannkuch` (`10`) | `[TBD]` | 774.3 ms | 703.8 ms | 451.5 ms | **1.71$\times$** | `21.6 -> 13.7 KiB` (`-37%`) |
| `array-qsort` (`1000000`) | `[TBD]` | 131.0 ms | 125.0 ms | 93.00 ms | **1.41$\times$** | `20.1 -> 8.8 KiB` (`-56%`) |
| `nsieve` (`10`) | `[TBD]` | 119.0 ms | 118.5 ms | 91.50 ms | **1.30$\times$** | `8.7 -> 4.9 KiB` (`-44%`) |

### B.5 Hand-Authored `IxVM-A` vs. Compiled `IxVM-C` Ablation

Compiling `IxCK` through `IxCCAiur` into the pinned `21.16 MB` `IxVM-C` `.ixa`
package (`315` circuits, `31` allowlisted bindings, $2^{39}$ row cap,
$2^{62} - 1$ fuel-erasure minimum, `chosen_max_degree = 4`, package BLAKE3
`1bce568f5a16...`) cuts VM-specific refinement proof volume by $3.9\times$ while
closing the initial $31.47\times$ unoptimized FFT gap to within
$1.35\times$ in leaf-and-aggregation proving ($1.30\text{--}1.32\times$ 4-hop E2E) of hand-authored `IxVM-A` on identical
single-SHA 31-shard schedules on a single NVIDIA RTX PRO 6000 Blackwell (96 GiB
VRAM):

| Ablation Dimension | Hand-Authored `IxVM-A` (`aggregation-a`) | Compiled `IxVM-C` (`IxCCAiur` + `aggregation-c`) | Delta / Ratio |
| :--- | :--- | :--- | :--- |
| VM source & refinement proofs (`f3530f17a7`) | `IxVM_A` `63,725` LOC (`150` mods) + `IxVM_A_Refinement` **`440,101` LOC** (`669` mods) | `IxCCAiur/IxVM/` **`112,596` LOC** (`26` mods) atop reusable `IxCCAiur` (`1,191,847` LOC, `844` mods) | **$3.9\times$ less** VM-specific proof |
| `Reveal` / `Contains` Exact FFT *(pre-freeze)* | `1.00`$\times$ | `1.08`$\times$ / `1.09`$\times$ (pre-pointer-boxing) | Near-parity |
| `Init+Std` unoptimized $\to$ + hot grouping *(pre-freeze)* | `1.00`$\times$ | `31.47`$\times \to$ `14.67`$\times$ (Exact FFT before `ptrEq` + `InlineFuse` + `DegreeBudget`) | `-53%` from grouping alone |
| `Init+Std` GPU prove (`3` shards, `1x` RTX PRO 6000) | **`7m 59s`** (`478.8 s` leaf+aggr; `13m 42s` TR `407.7 KiB` / `15m 52s` ZK `461.4 KiB`) | `14m 19s` (`859.1 s` leaf+aggr, auto-bind; `19m 35s` TR `406.8 KiB` / `21m 47s` ZK `468.3 KiB`) | `1.79`$\times$ leaf+aggr; `1.37–1.43`$\times$ E2E |
| `Mathlib` GPU prove (`31` shards, `1x` RTX PRO 6000) | **`39m 28s`** (`2,367.8 s` leaf+aggr; **`45m 44s` TR** `402.4 KiB` / **`47m 54s` ZK** `463.4 KiB`) | `53m 12s` (`3,191.6 s` leaf+aggr; `60m 15s` TR `401.8 KiB` / `62m 24s` ZK `466.4 KiB`) | `1.35`$\times$ leaf+aggr; `1.30–1.32`$\times$ E2E |
| Standalone `Blake3` chip *(pre-freeze ablation)* | `819` cols / `1.82 MB`; 1-lane ROM | **`547` cols / `1.48 MB`**; **`1.86`$\times$ faster**, `-48.4%` cells (4-lane ROM) | Smaller & faster |

## Appendix C: Mechanized Proofs, Assurance Ledger, and Reproducibility

### C.1 Axiom Hygiene, Kernel Replay, and Definitional Closure Manifests

Every theorem, definition, and audit predicate listed in this appendix is
checked directly against the Release 0.5 `ix` (`f3530f17a7a6baadac639eac3e01c5d884bc6245`)
and `CertiFRI` (`64a17ec8d298f210850c74394c3092d85d00b8f4`) Lean 4
source trees. Continuous integration enforces three orthogonal checks across all
mechanized proofs:

1. **Proof-body axiom fences.** Every endpoint theorem carries
   `#guard_msgs (whitespace := lax) in #print axioms` and `#guard_module_axioms`
   assertions fencing transitive proof bodies strictly inside Lean's three
   standard axioms (`[propext, Classical.choice, Quot.sound]`), with zero
   `sorry`, zero `Lean.ofReduceBool` or `Lean.trustCompiler`, and zero custom
   postulates.
2. **Independent kernel replay.** `Scripts/KernelReplay.lean` replays imported
   `.olean` environments from scratch through Lean 4's `replayFromImports`
   checker so elaborator or serialization bugs cannot bypass kernel checking.
3. **SHA-256 definitional closure manifests.** Ten committed manifests in
   `Tests/Fixtures/*-closure-manifest.txt` hash the transitive type closures of
   `1,465` root declarations (`CompiledIxVMClosureManifest` pins `466` roots and
   `61,429` transitive constants under SHA-256 prefix `7f092388e653`), failing
   CI if any upstream statement or specification definition drifts by a bit.

Throughout the tables below, $\kappa$ denotes the 65-byte (or 97-byte with user
axioms) `ClaimContext`, $\varepsilon_{\mathrm{hop}}$ the per-hop recursive
knowledge-extraction error budget, $Q$ adversary oracle queries, $T$ and $T_2$
single-run and two-run classical byte-ROM hashing work
($(N_T + Q) + (N_T + N) + W$), $M = Q + N_v + 2N_T$ total standard-QRO queries,
$\mathcal{M}$ a set-theoretic model in `Ix.Kernel.SetTheory V`, and $K(\beta)$
the 13-role literal compatibility class of toolchain role binding $\beta$.

### C.2 Mechanized Theorem Inventories

#### Kernel, Sharing, and Lean-to-IxON Export (`IxCK`, `IxSharingVerify`, `Ix.Cert`)

| Verified Theorems & Predicates | Repository Modules | Statement Summary |
| :--- | :--- | :--- |
| `Ix.Kernel.model_exists`, `model_exists_cfg`, `model_exists_of_no_user_axioms`, `carneiro_implies_setTheory`, `carneiro_implies_vset_omegaUniverses` | `IxCK/Kernel/MainTheorem.lean`, `Models/SetTheory/IxSetTheoryModel/Carneiro.lean` | Every certified kernel environment admits a set-theoretic model $\mathcal{M}$ in any `Ix.Kernel.SetTheory V` (instantiated by Aczel's `VSet` under `VSet.OmegaUniverses`, derived one-way from Carneiro's `OmegaInaccessibles`). |
| `checkBytes_has_model`, `checkBytes_no_proof_of_False`, `checkBytesTiered_has_model`, `checkBytesTiered_typed`, `checkBytesProjection_has_model` | `IxCK/Kernel/Admission/{Theorems,TierTheorems}.lean`, `Ix/Ixon/Authenticated/Theorems.lean` | Acceptance of authenticated constant/blob bytes and 108-role binding by `checkBytes` under `Address.blake3Pure` yields `Nonempty (Ix.Kernel.Model V env)` and rules out any inhabitant of the bound `False` role. |
| `checkBytes_authentic`, `checkBytes_reading`, `checkBytes_binding` | `IxCK/Kernel/Admission/Theorems.lean`, `Ix/Ixon/Authenticated/Theorems.lean` | Byte-level acceptance implies `Admission.Authentic`, `Admission.RecordsRead`, and `Admission.BindingAdmitted` over the `E8 03` 108-role specification. |
| `canonicalSharingTiered_family_least`, `optimizeUniform_minimum`, `allocate_optimal` | `IxSharingVerify/{CanonicalProduction,UniformOptimality,TieredGuard}.lean` | Phase-1 family minimality (`sharing-k16-greedy-v1`), exact branch-and-bound reference optimality, and tiered `TagN(4)` slot-allocation optimality across 276 audited roots. |
| `Ix.Cert.ReaderStreamsTrace.compileCorrect`, `CompileCorrect.nominalPullback`, `IxonCommutesCovering.nominalPullback` | `Ix/Cert/CompileCorrectProof.lean`, `Ix/Cert/CompileCorrect.lean` | Forward Lean-to-`IxON` export soundness (`IxonAcceptsRef`, injective `RenamesSource`, strengthened 14-law value models) and set-model pullback. |

#### Native Compiler, Grounding, and Self-Certifying ELFs (`IxCC`)

| Verified Theorems & Predicates | Repository Modules | Statement Summary |
| :--- | :--- | :--- |
| `IxCC.Grounding.rootSound`, `rootSound_noCanon`, `rootSound_678`, `lawsNoCanon_of_model` | `IxCC/IxCCGrounding/{Root,Adapt678,Fence}.lean` | Grounds `IxCC.Src` big-step operational evaluation inside `Ix.Kernel.Model V env` without canonicity axioms. |
| `IxCC.Argument.readAligned`, `readAligned_closed`, `KeptExactX`, `aligned_bridge_of_keptExact_readAligned` | `IxCCArgument/IxCCArgument/{AlignedRead,AlignedFence}.lean` | Proves unconditional `ReadClosed` closure for aligned `IxON` readings and bridges `IxCK`/`IxVM` environments to `IxCC.Src`. |
| `arr_object_call_sound`, `RcReplay.runUnified`, `soundUnified`, `soundUnified_bytes_at` | `IxCC/IxCC/Cfg/Rc/Proof/Array/Sound.lean`, `IxCC/IxCC/Recheck/Rc/{Replay,Proof/UnifiedSound,Proof/ByteSound}.lean` | Certified unified 12/12 Perceus reference-counted array lowering and byte-level object replay. |
| `Lir.Opt.validateCert`, `OptReplay.runOpt_sound`, `BigNatReplay.run_sound`, `verifyExeBytes_bignat_sound` | `IxCC/IxCC/Lir/Opt/Driver.lean`, `IxCC/IxCC/Recheck/{OptReplay,BigNatReplay}.lean`, `IxCC/IxCC/Exe/Cert/Proof.lean` | Validated SSA `--opt` replay (`runOpt_sound`) and `"ixcc/bignat-cert/1"` replay proving zero `natOverflow` (`Rt.BigNat.lowerRepBig` refinement open in 0.5). |
| `plain_exe_sound`, `plain_exe_soundT`, `plain_exe_sound_of_neverWrong`, `admittedRing0Sip_multi_sip_frame` | `IxCC/IxCC/Exe/Plain/{Exe,Trap}.lean`, `IxCC/IxCC/Shape/Progress.lean`, `IxCC/IxCC/Ring0/Proof.lean` | End-to-end zero-`libc` x86-64 ELF64 machine-code refinement (static `PT_LOAD` + 5 modeled Linux syscalls) and multi-process Ring-0 SIP memory isolation. |
| `verifySoundShipped_sound`, `verifySoundShippedMode02_sound`, `correctGroundedShipped_of_verifyExeBytesGroundedBytes`, `IxCC.Correct.Ep1Bridge.verify_sound` | `IxCC/IxCCCorrect/VerifySoundShipped.lean`, `IxCC/IxCCCorrect/Ep1Bridge/Shipped.lean` | Acceptance of a trailered ELF64 by `ixcc verify-exe` (mode `0x01` or replay-backed mode `0x02`) or Route D (`Ep1Bridge.verify_sound`) implies digest integrity and grounded machine-code refinement. |

#### Circuit Language and Virtual Machines (`Aiur`, `IxCCAiur`, `IxVM-C`, `IxVM-A`)

| Verified Theorems & Predicates | Repository Modules | Statement Summary |
| :--- | :--- | :--- |
| `Aiur.Generic.Specialized.evalCall_iff`, `Specialized.native_evalCall_iff`, `compiler_heap_sound` | `Aiur/Aiur/Generic/{Correctness,NativeSoundness}.lean`, `Aiur/Aiur/MemoryCorrectness.lean` | Bidirectional surface-to-compiled soundness and completeness for `Aiur` chips and hash-free `ROM` heap pointers. |
| `Generic.Compiled.checkMemo_acyclic_sound`, `Optimized.ModulesArtifact.checkMemo_acyclic_sound`, `Optimized.Physical.Prepared.grouped_native_heap_sound` | `Aiur/Aiur/Generic/NativeCircuit.lean`, `Aiur/Aiur/Optimized/{NativeCorrectness,Grouping/Plan}.lean` | 24-bit `Depth` call-graph acyclicity (ruling out self-justifying LogUp cycles), prefix-sum selector exclusion, and grouped chip soundness. |
| `lowerFullSystemWithPolicy`, `lowerFullSystem_satisfied_implies_checkMemo`, `lowerFullSystem_forward_of_checkMemo` | `Aiur/Aiur/{MultiStarkSpec,MultiStarkBridge,MultiStarkBridgeForward}.lean` | Bidirectional Multi-STARK AIR lowering bridge covering quotient-aware degree budgets, Stage-2 LogUp lookups, `MEMSEG` ROM, and `friAware`/`isZk` policies. |
| `typed_circuit_sound_goldilocks`, `AliasedTypedCert.evalFn_alias_of_checkMemo`, `ValidDomainFlags`, `validDomainFlags_keyed` | `IxCCAiur/IxCCAiur/{TypedBackward,CompressionIntrinsics,Blake3KeyedSpec}.lean` | `IxCC -> Aiur` backward soundness over Goldilocks, entry ABI certification, and 11-domain `derive_key` BLAKE3 specifications. |
| `CertifiedBuildBridges.typed_circuit_sound_big_firChain_inlineFuse_of_check_goldilocks`, `BoundHookBelow.ixvmC_sound_of_certifiedBindings23`, `SourceForward.ix_to_aiur_forward_sq1_to_sq5` | `IxCCAiur/IxCCAiur/{CertifiedBuildBridges,BoundHookBelow,SourceForward,Audit}.lean` | Certified `BigNat` circuit lowering, `InlineFuse` + `StreamElim`, allowlisted binding hooks, and forward completeness from `IxCC` to `Aiur`. |
| `sq6_ptrEq_physical_complete_nonvacuous`, `MultiStarkForwardBridge.ix_to_aiur_forward_sq1_to_sq7_multistark_VSet`, `ixvmC_sound_of_stage2_segmented_goldilocks` | `Aiur/Aiur/Optimized/ExactCompleteness.lean`, `IxCCAiur/IxCCAiur/{OptimizedForwardBridge,MultiStarkForwardBridge}.lean` | Exact `ptrEq` forward completeness, non-vacuous Goldilocks witnesses, and segmented Stage-2 Multi-STARK soundness with $w_{\mathrm{lane}} \le 16$ lane weighting. |
| `CertifiedBuild.RowCapPin.admitsLogicalRows_discharges_groupedClockBound`, `CompiledCert.AliasedTypedCert.artifactBytes_eq_package` | `IxCCAiur/IxCCAiur/{CertifiedBuild,CompiledCert,Audit}.lean` | Pins `IxVM-C` row capacity ($2^{39}$ rows, $2^{62} - 1$ fuel, 31 bindings, 20.9 MB `.ixa`) to `PinPolicy::CertifiedIxvm` (`crates/ixvm/src/pin.rs`). |
| `compiled_ixvm_driver_single_run_soundness_strict`, `compiled_ixvm_driver_two_run_no_False_prob_strict`, `shipped_ixvm_driver_rowCap_2p39_hfuel_2p61_ok`, `shipped_ixvm_c_driver_fused_ok` | `IxCCAiur/IxCCAiur/IxVM/CompiledDriverBridge.lean` | Closes the 8-field `--params-entry` driver-to-`CertiFRI` seam with zero open `hGate`/`hLow`/`hDesc`/`hDepth`/`hbud` hypotheses given frontend/translator checks `hRunTrans`. |
| `compiled_ixvm_certified_single_run_bits_124`, `compiled_ixvm_certified_two_run_bits_123`, `compiled_ixvm_driver_certified_check_no_False_VSet_bits_124`, `shipped_link_gate_single_run`, `cli_direct_accept_headline_event`, `IxVM.Refinement.Endpoint.circuitComposed` | `IxCCAiur/IxCCAiur/Compression/Refine/EndToEnd/{CompiledIxVM128,ShippedLinkGateSound,CliAcceptanceEvent}.lean`, `IxVM_A_Refinement/Endpoint/ComposedResidual.lean` | Concrete 124-bit single-run ($T / 2^{124}$) and 123-bit two-run ($T_2 / 2^{123}$) classical byte-ROM `VSet.{u}` `no-False` theorems (singletons and mutual definition projections `< 128`), CLI/link-gate bridges, and compiler-disjoint `IxVM-A` endpoint soundness. |

#### Multi-STARK Protocol, QROM, HVZK, Negative Controls, and Protocol `v7` Foundations (`CertiFRI`)

| Verified Theorems & Predicates | Repository Modules | Statement Summary |
| :--- | :--- | :--- |
| `curveListCA_fp3`, `batchedLineListCA_of_curveListCA`, `rbrSound_pcsTensor_johnson` | `Proofs/CertiFriProofs/{Exec/SoundnessSponge,Theory/ProximityGap/TensorMCA,P3/GoldilocksExt3Soundness}.lean` | Unconditional Johnson list decoding over $\mathbb{F}_{p^3} = \mathbb{F}_p[X]/(X^3 - X - 1)$, batched line correlated agreement, and tensor PCS round-by-round (RBR) soundness. |
| `innerV6_keyOk_classical_rom_569`, `rbrSound_sdoomedPinned_v6_553_133`, `verifyBytesPinned_soundness_v6_553_keyed_133`, `compiledIxVM_guarded_withCap_133`, `verifyCompactSingleBytes_soundness_lb5_imported_plain_field_baseWith` | `Proofs/CertiFriProofs/P3/{GoldilocksExt3JohnsonPinned133,VerifyBytesPinnedMultiKeyed,CompactSingleLb5}.lean`, `Ix/Cert/Security/{SecurityAudit,GuardedField}.lean` | Full-cap 128-bit Johnson RBR ($\frac{3}{4} \cdot 2^{-128}$ across inner `v6` $\theta = 569/1024$ and all six `lb=4`/`lb=5` outer presets) and height-guarded 133-bit RBR ($\le 2^{23}$ inner and capped `lb=4` outer), lifted to 124-bit byte-ROM soundness. |
| `stdQro_eq_compressedOracle_advProb_co`, `stdQro_verifier_eq_compressedOracle`, `forgePinned_implies_flip_or_collision`, `compressed_oracle_sponge_bad_bound` | `Proofs/CertiFriProofs/Qrom/{StdEquiv,StarkPinnedQrom}.lean`, `Proofs/CertiFriProofs/Audit05Qrom64.lean` | Zhandry Lemma 5 equivalence between standard quantum random oracles and compressed oracles, plus finite ideal-sponge QROM lifting. |
| `innerV6_keyOk_stdQro61_5`, `ixVmC2p23_4096sh_logDeg23_keyedFieldPlainBase_stdQro64_uncond`, `stdQroFull_verifyCompactSingle_lb5_imported_checked`, `stdQro64_verifySingleMultiZk_compact400KBBalanced_fixedKeygen_uncond` | `Proofs/CertiFriProofs/P3/{GoldilocksExt3QromFull,GoldilocksExt3QromCompact}.lean`, `Proofs/CertiFriProofs/Audit05Qrom64.lean`, `Ix/Cert/MultiStark/BatchLogDeg23.lean` | Unconditional 61.5-bit full-cap standard-QRO ($\frac{7}{8} M^2 / 2^{123}$) across inner and all `lb=4`/`lb=5` outer (`--stark` and `--stark-zk`) verifiers, plus 64.0-bit QRO on direct `IxVM-C` ($\le 2^{23}$ rows, $\le 4096$ shards via `ix verify --qrom64`) and height-capped `lb=4` outer presets. |
| `goldilocksExt3_v6Zk_hvzk`, `goldilocksExt3_v6Zk_hvzk_salt32` | `Proofs/CertiFriProofs/Exec/Zk/V6ZkHvzk.lean` | Single-circuit `v6-zk` interactive HVZK with 32-byte leaf salts ($\le N_{\mathrm{RO}} \cdot L_{\mathrm{unopened}} / 2^{256}$) and multi-height adaptive programmable-ROM privacy for `CertiFRI`'s Lean model. |
| `negControl_blake3_256_below_128_classical`, `negControl_blake3_256_below_128_qrom`, `negControl_fp3_below_100_qrom`, `posControl_blake3_256_headroom_at_64` | `Proofs/CertiFriProofs/Audit05Qrom64.lean`, `Ix/Cert/Security/SecurityAudit.lean` | Constructive negative controls proving exact ceilings for 32-byte BLAKE3-256 ($< 128.0$ b classical, 84 b BHT / 83 b CMS19 QROM) and $\mathbb{F}_{p^3}$ ($< 100$ b QROM), plus 19 b CMS19 headroom at 64 b. |
| `blake2bDomain_initState_injective`, `v7_absorb_squeeze_domains_disjoint`, `rbrSound_pcsTensor_johnson_v7_inner_full`, `ep1V7Hop4_qrom_128_of_model` | `Proofs/CertiFriProofs/P3/{V7TranscriptSound,GoldilocksExt5JohnsonPinned}.lean`, `Ix/Cert/Security/Security128PqAudit.lean` | Mechanized Ix 1.0 Protocol `v7` / `v7-zk` foundations: 15-domain RFC 7693 BLAKE2b-512 separation, quintic $\mathbb{F}_{p^5} = \mathbb{F}_p[X]/(X^5 - 3)$ Johnson RBR, and model-level 128-bit QROM audits (paired on the 1.0 roadmap with transparent Module-SIS lattice PCS compression). |

#### Recursive Aggregation, Dynamic Linking, Shrinker, and Compiled Verifiers

| Verified Theorems & Predicates | Repository Modules | Statement Summary |
| :--- | :--- | :--- |
| `shard_shapeOk`, `shard_verifyClaimsFromTensor`, `verifyBatchTensorCapped_refines_verifyBatchTensor` | `Ix/Cert/MultiStark/VerifierRefinement/{Shape,Pcs,Batch}.lean` | Zero-residual refinement from Ix's executable batch verifier to `CertiFRI`'s abstract Multi-STARK verifier. |
| `aggregated_root_sound_fixed_ixvm`, `ix_aggregation_consumer_sound_pcd_tight`, `deployed_entry_parametric_pcd_depth_bits_123`, `compiled_recursive_to_pinnedWeak_bits_124`, `fixed_aggr_vset_of_treeClosed_of_checkLinked_rooted` | `Ix/Cert/Aggr/{FixedIxvmKey,RecursionPcdDepth,RecursionPcdIxTight,EntryGatedPcd}.lean`, `IxCCAiur/IxCCAiur/Compression/Refine/EndToEnd/{CompiledE2E128,StreamDriverFixedRootedE2E}.lean` | 19-shape deterministic claim composition (`Shapes 0–18`), non-vacuous rooted tree closure, and depth-$d$ probabilistic PCD composition at 123–124 bits parameterized by `ChildKnowledgeAfter` and $\varepsilon_{\mathrm{hop}}$. |
| `monolithic_multiNode_rom_sound`, `monolithic_goldilocksExt3_blake3_256_classical_rate_127`, `monolithic_goldilocksExt3_blake2b512_rate_128`, `not_inCircuitHashesAreOracleQueries` | `Ix/Cert/Aggr/{MonolithicRom,Recursion}.lean` | Single-oracle multi-node ROM schema conditional on `hExtract` (127.27 b crossover for BLAKE3-256, 128 b for BLAKE2b-512), paired with a constructive proof that `hExtract` fails for keyed in-circuit BLAKE3 so deployed trees use `RecursionPcdDepth` at 123 bits. |
| `Blake3BindingOn`, `blake3BindingOn_of_bool`, `canonicalAggrDecodersOn_commitments`, `demoTwoLeafTable_binding` | `IxCCAiur/IxCCAiur/Compression/Refine/AggrTreePinned.lean` | Witness-local decidable finite-domain BLAKE3 collision-freeness (requiring zero global hash-injectivity axiom), non-vacuously inhabited on `Address.blake3Pure`. |
| `wellFounded_logDep_of_not_hasBad`, `prob_aggrDerivation19_checkEnv_unsound_le`, `closedShardPartition_of_acyclic_shards` | `Ix/Cert/Aggr/HashAcyclicity.lean` | Discharges conditional-shard `WellFounded Dep` and `ClosedShardPartition.dagClosed` acyclicity under a 256-bit ROM with error $\le R Q(Q + 1) / 2^{257}$. |
| `recursionMirrorH2_lenient`, `recursionMirrorH2_of_retainedOkB`, `outerSource_recursionEntry_strict64_knownClaims` | `IxCCAiur/IxCCAiur/Compression/Refine/Outer/EntryH2.lean` | Unconditionally closes outer-to-inner recursion-mirror consistency (`RecursionMirrorH2` / `RecursionEntryH2`) between shrinker entry points and inner recursion mirrors. |
| `evalAbi_discharges_hLinkSound_concrete`, `acceptedAggrTree_linked_evalAbi_sound`, `fibDlc_evalSound`, `fibCheckMemoAccepted_iff_bidirectional` | `IxCCAiur/IxCCAiur/Compression/AggregateSpec.lean`, `IxCCAiur/IxCCAiur/Compression/Refine/EndToEnd/CompiledIxVMDlcWitness.lean`, `IxCCAiur/IxCCAiur/Frontend/CompiledEndToEnd.lean` | Discharges dynamic-circuit linking (`hLinkSound` on Shapes 17–18) under a fixed VK, inhabited end-to-end by `FibCert` and paired with pure statement elaboration in `Ix.Frontend`. |
| `outerVerify_sound`, `outerVerify_zk_sound_bits_123_7`, `outerVerify_tiling2Mixed_sound_of_outerCompactStrict`, `starkShrinkNarrow_fixedHop_evalFn_of_single` | `Ix/Cert/MultiStark/{OuterSound,OuterZkSound}.lean`, `Ix/Cert/ProgramBridge/OuterTiling2Sound.lean` | Terminal outer STARK soundness (124 b TR / 123.7 b ZK ROM, 61.5 b QRO across `lb=4`/`lb=5`) and conditional 4-hop `LeanTiling2V1` shrinker soundness (segmented wide Hop-1 `OuterTiling2MixedLink` and Hop-4 `FixedKeygen.fixedRoot` evaluation remain open hypotheses). |
| `verifyEp1CompactPinned_eq`, `verifyEp1CompactPinned_sound_bits_124_ep1`, `verifyEp1BalancedPinned_sound_bits_124_ep1`, `verifyEp1Tiling2CompactPinned_sound_bits_124_ep1`, `verifyEp1Tiling2BalancedPinned_sound_bits_124_ep1`, `verifyEp1Tiling2ZkCompactPinnedSpec_sound_bits_123_7_ep1` | `Ix/Cert/MultiStark/{OuterCompiled,OuterCompiledPinned,OuterCompiledPinnedSound,OuterTiling2CompiledPinned,OuterTiling2CompiledPinnedSound}.lean` | Two-limb `2xUInt32` Goldilocks equivalence and 124-bit Route D byte-ROM soundness for all four shipped zero-`libc` key-pinning transparent ELFs, plus the 123.7-bit Lean reference specification for hiding `--stark-zk`. |

### C.3 Seven-Layer Assurance Ledger and Multi-Toolchain Role Bindings

The ledger below summarizes the foundational assumptions, mechanized Lean 4
theorems, and remaining TCB boundaries across all seven layers of the Ix stack
(**Layers 0–6**):

| Stack Layer | Foundational & Model Assumptions | Mechanized in Lean 4 | Explicit Remaining TCB & Open Boundaries |
| :--- | :--- | :--- | :--- |
| **Layer 0: Set Foundations** (`VSet.OmegaUniverses`) | Lean's 3 standard axioms; Aczel set theory with $\omega$ Grothendieck universes ($\mathsf{ZFC} + \omega$ inaccessibles). | `Ix.Kernel.SetTheory V`, `VSet.setTheoryOfOmegaUniverses`, and one-way `carneiro_implies_setTheory` (`Models/SetTheory`). | Lean 4 meta-kernel when checking proof developments (mitigated by `replayFromImports` and self-replay in `ixck`). |
| **Layer 1: Kernel & Wire** (`IxON` v5, `IxCK`, `BLAKE3`) | 7-round 32-byte BLAKE3 (127.71 b ROM; 84 b BHT / 83 b CMS19 QROM); declared $\kappa.\mathrm{axioms}$. | `TagN(0/2/4)` bijection; 3-phase sharing phase-wise minimality; `checkBytes` authenticity, 108-role binding, set model $\mathcal{M}$ & `no-False`; export pullback; pure-Lean BLAKE3; `IxCK.Resource.checkSound`. | Host Lean runtime, `libgmp`, and `glibc` during host checking; intentional conversion extensions over stock Lean 4.34.1 (closed equality reflection, proof irrelevance); unauthenticated Segments 4–5 display names; Rust codec mirror. |
| **Layer 2: Compiler & `IxVM`** (`IxCC`, `Aiur`, `IxCCAiur`) | Finite-domain BLAKE3 binding at circuit I/O boundary; driver/translator checks (`hRunTrans`, `checkLinked`). | Set grounding; `Aiur` acyclicity, grouping & Multi-STARK lowering; `CompiledDriverBridge`, `CompiledIxVM128` (123–124 b `VSet` `no-False` on singletons + mutual def members `< 128`); compiler-disjoint `IxVM-A` `circuitComposed`. | Host `ixcc` runtime; standalone `ix verify` omits offline compiler replay; mutual inductive projections deferred; Rust/CUDA prover affects completeness only; out-of-circuit `ixvm_vk` derivation (§8.3). |
| **Layer 3: STARK Protocol** (`CertiFRI` PR #10) | Classical byte-ROM / finite ideal-sponge + Merkle QRO; $\mathbb{F}_{p^3} = \mathbb{F}_p[X]/(X^3 - X - 1)$; honest pre-adversary keygen. | Unconditional Johnson CA; 128 b full-cap (incl. `lb=5`) & 133 b guarded RBR; 61.5 b full-cap & 64.0 b direct `IxVM-C` (`--qrom64`, $\le 2^{23}$) QRO; Lean-model 32-B-salt HVZK; constructive negative controls; early `v7` foundations. | Ideal-sponge QRO (multi-block byte-level BLAKE3 QROM deferred); 64.0 b QRO applies to direct `IxVM-C` / capped `lb=4` (zero `stdQro64` at `lb=5`); Rust prover salt-CTR and outer height-bitmap hiding unproved. |
| **Layer 4: Aggregation & Linking** (`ix_aggr`, `EvalAbi`) | `ChildKnowledgeAfter` + per-hop $\varepsilon_{\mathrm{hop}}$; consumer VK allowlist. | 19-shape composition, `MonolithicRom` (127 b schema + constructive `hExtract` refutation for keyed BLAKE3), `Blake3BindingOn`, 256 b ROM `HashAcyclicity`, `RecursionPcdDepth`, `EntryGatedPcd`, `EvalAbi` (`FibCert`, `Ix.Frontend`). | `ChildKnowledgeAfter` + $\varepsilon_{\mathrm{hop}}$ on recursive hops; stage-isolated tree witnesses; full driver bridge for `Ix.Frontend` statement elaboration landing on `jcb/rel05-frontend-cert`. |
| **Layer 5: Shrinker & Margin** (`LeanTiling2V1`, `Ix.Margin`) | Out-of-circuit `ixvm_vk` & `FixedKeygen.fixedRoot`; `ChildKnowledgeAfter` + $\varepsilon_{\mathrm{hop}}$; `OuterTiling2MixedLink`. | Terminal outer soundness (124 b TR / 123.7 b ZK ROM, 61.5 b QRO across `lb=4`/`lb=5`); conditional `OuterTiling2Sound`; `AssumptionTree` canonical Merkle root. | Instantiating `OuterTiling2MixedLink` over segmented wide Hop 1 (`MEMSEG`) and evaluating Hop-4 `fixedRoot` in CI; textbook BLAKE3 Merkle inclusion (`257 B` at $d=8$; `1,028–2,056 B` at $d=32..64$ with root consensus/DA in `TruthLib`). |
| **Layer 6: Compiled Verifier ELF** (`OuterCompiled`, x86-64) | Linux/x86-64 ABI, OS kernel (5 syscalls + static `PT_LOAD`), hardware; caller binds public claims. | Four key-pinning transparent ELFs (`OuterCompiledPinned`, `OuterTiling2CompiledPinned`, 124 b Route D `Ep1Bridge.verify_sound`, mode `0x01`); RC/SSA/IRC replay, Ring-0 SIP, `verifySoundShipped`; `IxMP` zero-`natOverflow`. | Zero C/`libc`/`libgmp` in emitted ELFs (host `verify-exe` retains Lean/`libgmp`/`glibc`); transparent-only (no `--stark-zk` ELF); `--bignat` partial replay (`Rt.BigNat.lowerRepBig` open); 288-row x86-64 model (Sail ISA alignment future work). |

Across Lean releases `v4.29.0` through `v4.36.0`, a single fixed `IxVM-C` and
`ix_aggr` verifying key checks and composes environments via 108-role `E8 03`
binding proofs and 13-role literal compatibility classes $K(\beta)$ (§1.3, §5.2):

| Lean Toolchain | Upstream `Init` Changes Affecting Role Closures | Bind Time | Class $K(\beta)$ | Composition in `ix_aggr` |
| :--- | :--- | :--- | :--- | :--- |
| `v4.29.0` | Structural `Nat` recursion and `Nat`/`String`/`Char` prelude shifts | `[TBD: v0.5]` | Distinct | Binding discharge (Shape 14); catalog root (Shape 16) |
| `v4.33.1` (`AnthropicFLT`) | `Bool.and` and decidable-`if` shifts; 13 literal roles pinned (`57.9 s` 1-GPU bind) | `57.9 s` | Shared with `v4.34.1` | Cross-toolchain class join (Shape 15) |
| `v4.34.0-rc2` (`NavierStokesAndEuler`) | Frontier-corpus `Init` prelude validated via `ix prove-binding` | `[TBD: v0.5]` | `[TBD: v0.5]` | Binding discharge (Shape 14); class join or catalog (Shapes 15–16) |
| `v4.34.1` (`Init+Std`, `Mathlib`) | Intermediate `Init` prelude prior to `Decidable` structure refactor | `57.9 s` | Shared with `v4.33.1` | Joined directly with `v4.33.1` into class scope (Shape 15) |
| `v4.35.0` / `v4.36.0` (`grh-lean` / host) | `Decidable` refactored to a structure; `v4.36.0` drops the 5 compiler-trust sentinel roles | `[TBD: v0.5]` | Distinct | Host baseline; binding discharge & catalog (Shapes 14, 16) |

### C.4 `TruthLib` Ecosystem Cohort, Prover Memory Ceilings, and AWS EC2 Hardware Tiers

To evaluate safe kernel and prover completeness across diverse Lean 4 packages
beyond `Init+Std` and `Mathlib`, Ix maintains the pinned `ix-corpus-v4`
prototype `TruthLib` catalog (`120` active git packages, `4` excluded, and `78`
native member fidelity drivers on `leanprover/lean4:v4.34.1`):

| Cohort Tier ($N$) | Pinned Representative Libraries (29 Total) | Manifest Metrics (`IxPaper/Manifest.lean`) |
| :--- | :--- | :--- |
| **Core Spine** (`2`) | `Init+Std`, `Mathlib` | `100%` safe coverage (`99.995%` / `99.999%` non-internal, excluding the 5 `ofReduceBool`/`trustCompiler` sentinels); full `IxCK` + `IxVM-C` benchmarks (§7.4). |
| **Mathlib Spine & Tactic Infrastructure** (`7`) | `Batteries`, `Aesop`, `Qq`, `Plausible`, `ImportGraph`, `ProofWidgets`, `Cli` | Zero blocked safe theorems, 108-role binding parity, lossless Segment 4–5 round-trip fidelity. |
| **Frontier Mathematics** (`10`) | `FLT`, `Carleson`, `PrimeNumberTheoremAnd`, `PrimeGapsLib`, `Toric`, `Apportionmentlib`, `GibbsMeasure`, `Statlib`, `LeanCert`, `LeanMachineLearning` | Upstream `sorry` postulates tracked explicitly in $\kappa.\mathrm{axioms}$ separately from `IxCK` acceptance. |
| **CS, Verification, Crypto & Standalone** (`10`) | `LeanSha256`, `Quantum4Lean`, `Pacioli`, `Parser`, `MD4Lean`, `LSpec`, `LeanSearchClient`, `YulSemantics`, `VerilLean`, `SQLite` | Zero-`Mathlib` packages, FFI wrappers, and `ix-corpus-v4` native fidelity drivers. |

Default GPU proving enforces deterministic device and host memory ceilings:
`AIUR_TRACE_SHARD_MAX_CELLS=1500000000` on $\le 128$ GiB GPUs (`2000000000` on
$\ge 140$ GiB H200 GPUs), observing `94.1 GiB` peak VRAM and `173.5 GiB` peak
host RSS during `Mathlib` leaf and aggregation proving (`94.7 GiB` VRAM and
`186.8 GiB` RSS during 4-hop `lb = 5` `--stark-zk` compression on a 96 GiB
Blackwell card); `AIUR_GPU_TRACE=compiled-or-cpu`; record ceiling
`AIUR_RECORD_MAX_BYTES=137438953472` (`128 GiB`); and `--max-ram` capped at 80%
of the minimum of physical RAM and active `cgroup` limits. Multi-hardware wall
times and dollar costs normalize across four AWS EC2 `us-east-1` instance tiers
(`wall_hours * hourly_rate`, scaled by $k / 8$ for $k$-GPU `p5en.48xlarge`
slices):

| Instance Type | Accelerator / VRAM | vCPU / Host RAM | US-East Rate | Benchmark Role |
| :--- | :--- | :--- | :--- | :--- |
| `g7e.8xlarge` | `1x` NVIDIA RTX PRO 6000 Blackwell (`96 GB` GDDR7) | `32` / `256 GiB` | `[TBD: v0.5]` | Single-GPU Blackwell reference prover (`Init+Std` `12m 44s` TR, `Mathlib` `59m 38s` TR) |
| `g7e.24xlarge` | `4x` NVIDIA RTX PRO 6000 Blackwell (`384 GB` GDDR7) | `96` / `1,024 GiB` | `[TBD: v0.5]` | Four-GPU Blackwell prover (`Init+Std`, `Mathlib`, and multi-toolchain frontier corpora) |
| `p5en.48xlarge` | `8x` NVIDIA H200 (`141 GB` HBM3e each, `1.13 TB` total) | `192` / `2,048 GiB` | `[TBD: v0.5]` | Data-center HBM3e scaling (`1/8`, `4/8`, and `8/8` GPU slices) |
| `r8i.16xlarge` | CPU-only (Intel Xeon 6975P-C, `32` physical cores) | `64` / `512 GiB` | `[TBD: v0.5]` | CPU baseline for `ixck`, `OuterCompiled` ELFs, and 34-fixture `IxCC` compiler suite |

### C.5 Reproducible Build and Verification Pipeline

All numeric macros, tables, BLAKE3 test vectors, and Base45 QR codes in the
paper repository are generated deterministically from a pure Lean 4 manifest
(`IxPaper/Manifest.lean`, type-checked against `IxPaper/Schema.lean` with zero
Python or JSON scripts). Dynamic circuit linking enforces a default-deny host
allowlist (`--allow-dynamic-circuit` / `--allow-linked-circuit` paired with
`--dynamic-vk` on `ix verify`), and legacy elliptic-curve pairing wrappers are
isolated behind `ix legacy --allow-legacy`. Manifest checks, paper builds,
nested Lake builds, static TCB gates, kernel replay, sharded proving, 4-hop
`lb = 5` compression, Merkle margin proofs, and Route D compiled-verifier checks
reproduce via the commands below:

```bash
# 1. Type-check pure Lean 4 paper manifest + invariants and emit generated/ assets
lake exe gen-paper-assets --check
lake exe gen-paper-assets --out-dir generated
lake exe check-paper-guards --repos <path-to-ix> <path-to-certifri> --verbose
nix build .#paper

# 2. Build Ix 0.5 packages, run static TCB / key-pinning gates, and replay via Lean kernel
lake -d IxCK build --wfail && lake -d IxCC build ixcc && lake -d IxCCAiur build && lake build ixck ix
lake -d IxCC exe check-build-graph && lake -d IxCC exe check-trusted-externs
lake run check-ci-filters && lake exe ep1-pinned-keys
lake -d IxCCAiur exe check-ixvm-child-keys && lake -d IxCCAiur exe check-tiling2-links
lake exe check-tiling2-sem && lake exe tiling2-fixed-root-check
lake -d IxCCAiur env lean --run Scripts/KernelReplay.lean --jobs 8 --tree IxCCAiur/IxCCAiur:IxCCAiur

# 3. Kernel check, sharded proving, 4-hop lb=5 shrink, dual verify, margin proof, and Route D ELF
ixck check <env.ixe>                                               # standalone CPU kernel check
ix shard <env.ixe> --out <shards.ixes>                             # budget-sized shard manifest
ix prove --aggregate --ixe <env.ixe> --ixes <shards.ixes>          # prints aggregate <root-addr>
ix compress --stark --multihop --tiling2-bundle <dir> <root-addr>  # 4-hop lb=5 (--stark-zk: hiding)
ix verify --aggregate <outer-addr>                                 # dual Lean/Rust verify (--qrom64: direct)
ix margin export --ixe <env.ixe> --proof <root-addr> --out <table.json>
ix margin prove --table <table.json> --out <proof.bin> <theorem>
ix margin verify --table <table.json> --const <theorem> <proof.bin>
Scripts/VerifyEp1Elf.sh --profile tiling2-compact --check-digest   # Route D mode-0x01 ELF check
lake -d IxCC exe ixcc verify-exe .lake/ep1/ep1-tiling2-compact.elf
.lake/ep1/ep1-tiling2-compact.elf < <framed_proof.bin>             # zero-libc verifier on stdin
```


