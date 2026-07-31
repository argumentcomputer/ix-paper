# Ix paper: detailed 12-page outline

Status: proposal, 2026-09-05. The title, author list, 12-page main-paper
limit, single-column article format, and preprint priority follow the
founder's direction. Section budgets and the detailed outline below are
editorial proposals. Results and correctness claims must be established
by the release artifacts.

**Title:** Ix: But It Does Fit in the Margin! Practical zkSNARKs of Formal Proofs

**Authors:** G.A. Barreto, J.C. Burnham, S.B. Burnham, A.L. Paulino

Typeset the title on two lines, with a line break before “Practical.”
The exclamation mark makes the first line a playful reply to Fermat;
the second line states the technical contribution.

## The paper's argument

Ix makes large formal developments practical to certify by combining a
stable representation of mathematical content, a kernel expressed for
efficient proving, and composable certificates. A consumer verifies the
chosen statement without processing its proof tree; a subsequent producer
can build on certified dependencies. The paper must establish both uses.

Use FLT as the running example and a pinned Mathlib corpus as the breadth
experiment. A small example, such as `Nat.add_comm`, explains the mechanics
before showing their behavior at scale. Present Ix first as the scalable
successor to our prior work on [Lurk](https://eprint.iacr.org/2023/369) and
[Yatima](https://github.com/argumentcomputer/yatima). That work already
described content-addressed Lean objects, zero-knowledge type certificates,
and the Fermat-margin application, but Yatima did not scale to large Lean
developments. Then position Ix against
[zkPi](https://eprint.iacr.org/2024/267), the closest independent system:
succinct zero-knowledge arguments for Lean proofs are established prior work.
Ix's contributions must be the specific representation, proving, and
composition choices and the measured capabilities they enable. Use
[literature.md](literature.md) for the claim-to-citation map and attribution
guardrails.

This document is the authoritative drafting guide for the main paper.
The local, ignored book archive remains optional supporting source
material.

## Page budget

These are **12 main pages including the title, abstract, figures, and
tables**, in the standard LaTeX `article` class: single column, 11-point
text, and a centered 6-inch by 9-inch text block on US Letter paper.
References and technical appendices are additional. The allocations below
are drafting targets in this layout; validate them against the actual
prose, figures, and tables rather than treating them as a conversion from
the earlier two-column budget.

The outline is more expansive than the prose it prescribes: each section
should answer its organizing question, with implementation detail selected
to support that answer. Prepare venue-specific versions after selecting
a conference, adapting its template, limits, and presentation needs from
this preprint. Keep the complete manuscript in `paper.tex`.

| Section | Pages | Organizing question |
|---|---:|---|
| 1. Introduction and contributions, including abstract | 1.25 | Why does certifying a large formal proof matter, and what does Ix add? |
| 2. The certificate contract | 0.75 | What precisely does a verifier learn? |
| 3. Ixon and compilation from Lean | 1.50 | How does the mathematical claim acquire a stable, meaningful identity? |
| 4. Aiur and the certified kernel | 2.00 | How is checking that claim turned into an efficient proving workload? |
| 5. Aggregation, wrapping, and dependency reuse | 1.50 | How do many conditional checks become a reusable certificate? |
| 6. Security and implementation assurance | 1.00 | Under which assumptions does acceptance establish the claimed result? |
| 7. Evaluation | 3.00 | Does the implementation deliver the claimed scale, costs, and reuse? |
| 8. Related work | 0.75 | Which advances belong to Ix, and which are inherited? |
| 9. Limitations and conclusion | 0.25 | What has been established, and what remains outside it? |
| **Total** | **12.00** | |

## 1. Introduction and contributions — 1.25 pages

**Abstract.** In roughly 150–180 words: problem, approach, headline
results, and the capability enabled by certified reuse. The current
abstract states the intended final claims directly; its adjacent drafting
note marks their technical details as provisional. Validate the
full-Mathlib scope, sub-24-hour runtime, sub-$100 compute cost, machine
configuration, 256-byte Groth16 certificate, 1-kB Flock-to-KZG-FFLONK
certificate and setup claim, verification cost, ASCII margin-note baseline,
and reuse claims against pinned artifacts before removing that note. Identify
the construction as using established STARK and SNARK technology.

**1.1 The motivating asymmetry.** FLT has a compact mathematical statement
and a large formal derivation. Explain three different tasks: constructing
the Lean proof, producing its Ix certificate, and verifying that
certificate. The [Anthropic formalization](https://www.anthropic.com/research/formalizing-fermats-last-theorem)
provides a concrete workload, not evidence that Ix has already certified
it. Credit its Mathlib foundation and its reuse of work from the Imperial
College London FLT project led by Kevin Buzzard. Introduce the next step:
using the certified theorem in a new result.

**1.2 The obstacles and the design response.** Identify the actual
bottlenecks: representing and binding a large environment, proving a
dependent-type checker economically, and composing checks without leaving
unjustified dependencies. Introduce Ixon, Aiur/IxVM, and aggregation as
responses to these obstacles. Include one overview figure showing the
consumer's much smaller input beside the producer's pipeline.

Make the continuity explicit here: Lurk and Yatima (`amin2023lurk`, `yatima`)
established the functional, content-addressed zero-knowledge type-certificate
idea, while Ix replaces the unscalable predecessor with a multi-circuit STARK
architecture designed and evaluated for whole-library workloads.

**1.3 Contributions.** Make three claims, each tied to a later result:
the system design; certificates for FLT and the declared Mathlib corpus;
and productive reuse with measured avoided work. Give the most informative
numbers on the first page. Revise any contribution that the evidence does
not support before publication.

## 2. The certificate contract — 0.75 pages

**2.1 Public claim and witness.** Define a schematic relation
$R_\theta(x,w)$, where $\theta$ identifies the checker and proof-system
configuration. The public input binds the statement, its interpretation
environment, and the permitted foundations or remaining obligations.
The witness supplies the relevant Ixon objects, checking execution, and,
where applicable, dependency certificates. Map this notation to actual
serialized claims; it is not a proposed replacement wire format.

Explain the logical goal using $A \vdash p : T$: a proof term of the
specified type relative to explicitly accepted axioms $A$. Distinguish
knowledge of the witness for the implemented relation from a stronger
claim to extract a complete underlying Lean proof after arbitrary
certificate reuse. State the stronger claim only with its composition
argument.

**2.2 What the consumer checks.** Give a short acceptance procedure:
select the checker/version and axiom policy; determine the intended type
and referenced definitions; bind them to the certified declaration;
verify the certificate and any required membership evidence; reject
unresolved obligations outside policy. Explain which checks are already
inside an aggregate proof and which remain at the client.

The small FLT specification is the useful contrast with the large proof
tree. Hashing that specification supplies its identity; acceptance also
needs the cryptographic verification and the binding to the right
definitions. A well-typed declaration alone could be an axiom, so the
contract must establish the allowed declaration kind and proof obligation.

**2.3 Threat model.** Producers, witness generators, caches, and transport
may be untrusted. The verifier chooses its acceptance policy and trusted
configuration. Define what is public and what is hidden, including the
status of proof bodies, library identities, and execution sizes.

## 3. Ixon and compilation from Lean — 1.50 pages

**3.1 The representation.** Introduce Ixon as the content-addressed
representation of elaborated Lean kernel objects. Cover universe levels,
expressions, declarations, and references with a small syntax fragment.
Explain the anonymous mathematical representation and the metadata needed
for names, diagnostics, and reconstruction. State which information
affects the claim and which only affects presentation or performance.

Use a compact worked example to show a Lean declaration, its type and
proof body in Ixon, and its content address. Distinguish the address of the
whole declaration from the commitment to its type. Expression encodings
use reference tables: the statement binding must account for their
interpretation, not just a byte string containing local indices.

**3.2 Compilation from Lean.** Show the actual pipeline from a pinned,
elaborated environment: canonicalize objects; build the dependency graph;
condense strongly connected components into mutual blocks; compile the
resulting graph; encode sharing and metadata; emit the environment or
catalog. Explain why mutually defined inductives and generated recursors
need canonical ordering and corresponding call-site transformations.
The main text needs one illustrative case, not every transformation.

Describe name-to-address resolution, de Bruijn indices, universe
canonicalization, sharing, and compact serialization in terms of the
invariants they provide. Explain how the conservative Lean translation
uses Ixon v2's binder modes; wider substructural expressiveness can remain
outside this paper's scope. Credit de Bruijn's nameless representation
(`debruijn1972nameless`), Unison's content-addressed definitions and separate
names (`unisonBigIdea`), Tromp's binary lambda calculus (`tromp2006binary`),
and Yatima's direct content-addressed Lean predecessor (`amin2023lurk`,
`yatima`) at their first technical use rather than only in related work. Cite
Elias's universal integer codes (`elias1975universal`) only if the intended
connection to Ixon is documented: the current `Tag0`/`Tag2`/`Tag4` encodings
are custom length-prefix encodings, and delta-coded index differences are not
the same thing as Elias delta coding.

**3.3 Identity and preservation.** State the precise equivalence relation
under which addresses are invariant, including renaming and the supported
declaration-order changes. Separate canonical representation from general
definitional equality. Give the round-trip or preservation property that
connects the source Lean statement with its Ixon interpretation, and label
its proof or validation status accurately. In-circuit typechecking of
translated data does not by itself establish faithfulness to the intended
source statement.

**3.4 Packaging for certification.** Briefly explain `.ixe` environments,
`.ixc` catalogs, Merkle roots, and selective revelation. Show how these
objects support stable proof-cache keys and statement lookup. State format
and semantic version compatibility conditions for reuse. Leave byte tags,
complete grammars, and exhaustive encoding examples to the appendix.

## 4. Aiur and the certified kernel — 2.00 pages

**4.1 The checker being certified.** In roughly half a page, define the
Ix kernel's relevant judgment and Lean coverage: dependent typing,
universe constraints, definitional equality, inductives and recursors,
quotients, and accepted primitives. Explain the current substitution and
weak-head reduction design, its relationship to Lean4Lean, and anonymous
versus metadata-aware checking. IxVM is the kernel expressed in Aiur.
Describe the correspondence among Lean, Rust, and Aiur implementations
without treating implementation agreement as a proof of equivalence.

**4.2 Aiur's programming model and compilation.** Introduce the zkDSL
embedded in Lean: typed functions, field and byte operations, structured
data, memory, and external advice. Show one short routine from the actual
kernel and the constraint obligations it generates. Explain the compiler
stages at the level needed to follow the correctness argument: source
checking and simplification, concretization, lowering to bytecode, and
deduplication. Separate execution semantics from the constraint relation.

Describe Aiur as inspired by our Lurk work (`amin2023lurk`) and say what
changed: Aiur targets a multi-circuit STARK rather than running programs as
data in Lurk's universal recursive interpreter circuit. Nova and SuperNova
(`kothapalli2021nova`, `kothapalli2022supernova`) are useful context for the
recursive and non-uniform-circuit design space, but not substitutes for this
direct lineage statement.

**4.3 From execution to a multi-STARK.** Explain the division into function
circuits, memory circuits, and shared byte gadgets; the lookup/channel
relations that connect them; and degree management where it matters to
cost. Show how execution records become traces and how native generated
code accelerates witness production. Unconstrained advice can propose
values, but every fact on which acceptance depends must be constrained.
Use a small circuit-topology inset rather than a general STARK tutorial.

**4.4 Binding execution to the claim.** Trace bytes through address
verification, deserialization, environment lookup, kernel checking, and
the public claim digest. Bind the entrypoint and its verification key so
that a proof about another program cannot stand in for the Ix checker.
Introduce the deployed field, transcript, lookup, and FRI choices with
citations to the actual backend and its underlying security results.
Explain why the design should lower proving cost; section 7 tests this.

## 5. Aggregation, wrapping, and dependency reuse — 1.50 pages

**5.1 Sharded checking.** Explain the profile-based partition of a large
environment, the subject set owned by each shard, and its external
dependency obligations. Distinguish the mathematical dependency graph
from the recursive proof tree. A useful shard certificate is conditional
until its obligations have been discharged or accepted by policy.

**5.2 Recursive aggregation.** Present the composition rules for checking
claims, environment or catalog claims, and membership evidence. Map the
rules to `Check`, `CheckEnv`, `Contains`, `Reveal`, and `Catalog` as used by
the release. State what the aggregator authenticates about child claims,
allowed verifier keys, and entrypoints. Explain closure, set membership,
duplicate handling, and how circular justification is excluded. An empty
dependency frontier does not independently establish an acceptable axiom
policy: both must be enforced.

**5.3 Terminal certificate.** Describe the measured paths from the Aiur
aggregate to the final succinct artifact: Groth16, and the alternative
path through Flock to KZG-FFLONK. The paper must name and pin the constructions
actually released. Explain how each path preserves the public claim and
which setup and verifier parameters it adds, including the precise sense in
which the KZG-FFLONK path requires no new circuit-specific trusted setup.
Report intermediate and terminal sizes separately; treat unfinished stages
as unfinished.

**5.4 Productive reuse.** Work through the logical pattern
$A \vdash T$ and $A,T \vdash U$, composing to obtain $A \vdash U$.
Show exactly what the next producer retrieves: the certified interface,
certificate, inclusion or revelation evidence, and definitions needed for
elaboration or definitional equality. Identify the frontend mechanism
that carries the dependency obligation until composition discharges it.
A stock Lean kernel does not automatically consume an Ix certificate.

Use a new theorem depending on FLT or a substantial Mathlib result to
connect the construction to the evaluation. Its prior proof bodies must
be absent from the new checking workload. Retaining definitions needed
for computation is compatible with this objective; specify the interface
boundary. Cache hits still require valid, compatible evidence. A short
paragraph can identify Cybernet.ix as a consumer of this interface;
network coordination and economics belong in its whitepaper.

## 6. Security and implementation assurance — 1.00 page

**6.1 End-to-end assurance claim.** State a theorem with explicit
premises: binding encodings and hashes; correctness of the relevant
checker and compiler relations; security of the underlying proof systems;
and valid composition and wrapping. Give the main proof argument from
accepted final proof back to the certified judgment and its intended
statement. References and appendices may carry the full reductions, but
the main paper must identify every boundary crossed.

Separate argument soundness, knowledge soundness for the stated witness,
zero knowledge, and non-interactivity. State the recursive setting to
which each result applies and how the full system's security parameters
are derived. Reusing cryptographic machinery does not remove the need to
justify its use with these public inputs and composition rules.

**6.2 Zero knowledge and public information.** Specify the allowed
leakage and the mechanism that hides the remaining witness. Check trace
masking, commitments, recursion, and the final wrapper as actually used.
A deterministic content address provides binding, not hiding; private
objects need the appropriate blinded commitment. FLT is a public workload
demonstrating scale, so its benchmark alone does not establish privacy.

**6.3 The implemented trust boundary.** Include a compact assurance table:
Lean-to-Ixon correspondence, kernel semantics, Aiur compilation and
constraints, aggregation, and the terminal verifier. For each, identify
mechanized theorems, tested correspondence, or a remaining assumption.
Pin the audited revision and theorem dependencies, including admitted
lemmas. Treat setup material and verifier-key derivation explicitly.
Selected malformed-input and wrong-policy tests support the engineering
claim; they do not replace the cryptographic argument.

## 7. Evaluation — 3.00 pages

Organize the section around questions and conclusions, with the main
numbers in a shared results table. Every run records corpus and software
revisions, claim scope, hardware, parallelism, parameters, and failures.
Use matched security settings where possible and explain differences.

**7.1 Can Ix certify the claimed developments?** Evaluate the actual FLT
statement and a fully specified Mathlib corpus. Distinguish the FLT
dependency closure from every generated artifact in its source repository.
Report source declarations, unique Ixon declarations, exclusions,
environment/catalog roots, axiom policies, and completion status. Break
cost into Lean build/export, Ixon compilation, checking/witness generation,
shard proving, aggregation, and terminal wrapping. Report wall time,
aggregate compute, peak memory, and cost with a dated pricing basis.

**7.2 What does independent verification cost?** Measure a fresh consumer
verifying FLT and individual Mathlib statements. Count the complete
per-query package: certificate, statement/interface, necessary definitions
or bindings, and membership or revelation evidence. Report reusable
parameters and initial downloads separately from warm verification time
and bytes. Compare with building or independently checking the native
development for the consumer's task. Do not use native build time as the
denominator of a cryptographic-prover speedup.

**7.3 What improves on zkPi and other backends?** Reproduce a compatible
set of theorem workloads with the [zkPi implementation](https://github.com/emlaufer/zkpi).
Compare proof relations, Lean feature support, setup and security
assumptions, success rates, proving cost, and verification cost. Keep the
matched per-theorem comparison separate from the whole-library result.
Published zkPi figures remain dated results for their stated workloads
and budgets, not universal coverage limits.

Where available, compare Aiur with the Rust kernel on SP1 or Zisk for the
same checking claim. Record timeouts, memory exhaustion, and unsupported
cases explicitly. Use the backends and configurations that can actually
be reproduced; an unreproduced baseline is a stated evaluation limitation.

**7.4 Which design choices account for the result?** Prioritize three
controlled comparisons: representation/sharing and deduplication; Aiur's
execution and proving path; and sharding/aggregation choices. Measure
trace or constraint volume, proving time, and peak memory where relevant.
Use a representative tractable subset when a full-corpus ablation is
prohibitive, and state that scope. Report GPU or native-witness speedups
only on comparable runs. Keep additional tuning sweeps in the appendix.

**7.5 Does reuse enable new work?** Certify a new theorem using an existing
FLT or Mathlib certificate, then independently verify the composed result.
Measure new work and compare it with recertifying the combined dependency
closure from scratch. Record certificate verification and retrieval costs,
the retained interfaces/definitions, and the eliminated proof-body reads
and checks. Include a changed dependency and an incompatible policy or
version to show the boundary of valid reuse. Passing this experiment is
the evidence for building further proofs without new trusted axioms.

## 8. Related work — 0.75 pages

Lead with our own Lurk/Yatima lineage and state plainly that Yatima was not
scalable. Follow immediately with zkPi as the closest independent system and
state the technical and empirical differences. Then group only the
comparisons that clarify a contribution: conventional
proof-carrying code and foundational proof-carrying code; Lean4Lean and
verified proof checkers; general-purpose zkVMs versus dedicated proving
languages; content-addressed formal artifacts; and recursive or
incremental arguments. Cite the actual STARK/SNARK components in the
construction. Credit inherited techniques at their first use as well.

Keep certified compilation and agent applications brief. Compilatr.ix and
Ant.ix motivate the shared interface but require their own results to
support application claims. The paper's title covers formal proofs;
generality to other assistants or languages should match demonstrated
frontends.

## 9. Limitations and conclusion — 0.25 pages

State the material limits that remain after the results: supported Lean
versions/features, formalization gaps, setup requirements, proving
resources, and boundaries of reuse. Summarize the demonstrated advance in
two or three sentences. Let the measured terminal artifact carry the
margin joke; avoid a claim about fitting the entire verification package
into a margin unless the accounting supports it.

## Figures, tables, and supporting material

Aim for two principal figures and three principal tables, all charged to
their sections' page budgets:

| Item | Placement | Content |
|---|---|---|
| Figure 1 | Sections 1–3 | Producer pipeline and consumer inputs, with a compact Lean-to-Ixon example showing statement/body separation |
| Figure 2 | Sections 4–5 | Aiur function/memory/gadget inset and shard/aggregation flow; distinguish logical obligations from recursive verification |
| Table 1 | Section 6 | Assurance boundary and actual proof/validation status |
| Table 2 | Section 7 | Corpus scope, stage costs, final artifacts, and cold/warm consumer costs |
| Table 3 | Section 7 | Matched comparisons, selected ablations, and reuse costs; split into small panels if necessary |

Keep the relation, acceptance procedure, composition rule, and main
security argument in the body. Appendices can hold the complete Ixon
schema and examples; compiler invariants and detailed preservation
proofs; Aiur semantics and constraint derivations; full security
reductions; and expanded benchmark results. Publish executable
reproduction instructions, manifests, raw measurements, certificates,
and verifier releases alongside the preprint.

Do not import the book's standalone Lean and cryptography tutorials,
exhaustive kernel walkthrough, speculative applications, or network
economics into these 12 pages. If space is tight, cut explanatory breadth
before removing the evidence for a contribution.

## Drafting sources and open evidence

The following is a source map, not a declaration that every proof or
integration is complete. Local Ix files were inspected at checkout
`680ebbf8e6f6f770747ff43cca406704cf985fec` (September 1, 2026 commit).
Pin and inspect the release revision when drafting, especially for
aggregation and terminal wrapping.

| Topic | Starting sources in `~/projects/ix` unless noted |
|---|---|
| Ixon and canonical compilation | `docs/Ixon.md`, `docs/ix_canonicity.md`, `Ix/CompileM.lean`, `Ix/Compile/`, `crates/compile/` |
| Claims and statement binding | `Ix/Claim.lean`, `Ix/Commit.lean`, `Ix/AssumptionTree.lean`, `Ix/IxVM/ClaimHarness.lean`, `Ix/IxVM/Kernel/Claim.lean` |
| Kernel semantics and correspondence | `Ix/Tc/`, `crates/kernel/`, `Ix/Tc/Verify/`, `Ix/IxVM/Kernel/`, sibling `~/projects/lean4lean` |
| Aiur language and backend | `Ix/Aiur/Compiler.lean`, `Ix/Aiur/Stages/`, `Ix/Aiur/Semantics/`, `Ix/Aiur/Protocol.lean`, `crates/aiur/`, `crates/ixvm-codegen/` |
| Recursion and terminal wrapping | `Ix/MultiStark/`, `flock-stage3/`, `flock-stage4/`, and `sp1-compress/`; pin and inspect the aggregation, Groth16, Flock, and KZG-FFLONK sources at the release revision before describing implemented behavior |
| Existing exposition | Local archived book outline, if available; useful topic inventory, with superseded architecture and format choices to replace |
| FLT workload | [Source repository](https://github.com/anthropics/fermats-last-theorem), especially its final statement/axiom checks |
| Comparison with prior work | [zkPi paper](https://eprint.iacr.org/2024/267) and [artifact](https://github.com/emlaufer/zkpi), pinned to the versions actually compared |

Before filling headline numbers, resolve the exact statement-binding
construction, frontend mechanism for certified imports, end-to-end
zero-knowledge configuration, completed terminal wrapper, and the
mechanized correctness frontier. Establish these claims from pinned
release artifacts, measurements, and explicit security arguments.
