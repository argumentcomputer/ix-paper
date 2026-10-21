# Ix literature and citation map

Status: working bibliography and positioning notes, 2026-10-21. Prefer the
published version of a result and cite a repository separately when a claim is
about code, coverage, configuration, or measurements. Pin every software and
corpus revision in the artifact appendix before release.

Citation keys marked **proposed** are reserved for later additions to
`references.bib`. The citation locations below are integration guidance;
listing a source here does not mean it is already cited in `paper.tex`.

## Positioning in one paragraph

Ix is the scalable successor to our prior work on Lurk and Yatima. Lurk
introduced a functional language and universal interpreter circuit for
recursive proofs; its published experience report also described Yatima's Lean
typechecker, zero-knowledge type certificates, and the Fermat-margin
application. Yatima instantiated that idea as a content-addressed Lean 4
compiler and kernel, but did not scale to large Lean developments. Ix should
claim the architecture and evidence that make the earlier vision scale:
Ixon, the multi-circuit STARK backend, Aiur and IxVM, sharded composition and
reuse, full-corpus results, and terminal compression. zkPi is the closest
independent system and the primary empirical comparison.

A suitable first-use paragraph is:

> In our prior work on Lurk and Yatima, we introduced zero-knowledge type
> certificates and instantiated them for content-addressed Lean programs
> [amin2023lurk, yatima]. Those systems established feasibility but did not
> scale to large Lean developments. Ix is a new end-to-end architecture aimed
> at that scale. Independently, zkPi constructed a zero-knowledge argument for
> Lean typechecking and evaluated it on subsets of Lean's standard library and
> Mathlib [laufer2024zkpi].

The final prose should replace “aimed at” with a measured claim only after the
release benchmarks are pinned.

## Must-cite work

| Topic | Citation keys | What the source supports | Where to cite |
|---|---|---|---|
| Direct predecessor | `amin2023lurk`, `yatima` | Functional recursive proving; content addressing; Lean zero-knowledge type certificates; the earlier margin example; Yatima artifact | Introduction at first statement of lineage; Aiur and Ixon sections; related work |
| Closest independent system | `laufer2024zkpi` | A zkSNARK for Lean typechecking and its published stdlib/Mathlib evaluation | Introduction, evaluation comparison, related work |
| SP1 zkVM | `sp1Architecture`, `hemo2025jagged` (**proposed**); `sp1Overview`, `sp1Precompiles`, `sp1Aggregation` | Architecture draft and Hypercube's Jagged PCS; implementation and API documentation | General-purpose zkVM comparison; cite the PCS paper only for the relevant component and match the evaluated release |
| ZisK zkVM | `ziskWhitepaper` (**proposed**); `zisk` | ISA, arithmetization, chip architecture, continuations, and recursive aggregation | General-purpose zkVM comparison; distinguish the whitepaper's version from the evaluated software |
| Lean 4 | `moura2021lean4` | Canonical system description of Lean 4 | First description of Lean and its kernel/programming-language role |
| Lean's intellectual lineage | `ullrich2023frontend` | Lean's type theory as a variant of Rocq/Coq's Calculus of Inductive Constructions; Lean 4 kernel rules | Introduction: thesis Section 1.3.2; IxVM: Section 3.2 |
| Formal verification effort | `klein2009sel4` (**proposed**) | Original seL4 verification, implementation size, and proof effort including supporting research and tools | Introduction's seL4 example |
| AI formalization economics | `urban2026topology`, `zhang2026leanmarathon`, `gloeckle2026textbook` | Reported formalization time, scale, and subscription or inference costs | Introduction; retain the cost basis and distinguish case studies from controlled human--AI comparisons |
| Mathlib | `mathlib2020` | Library architecture and community | Workload description; pair with an exact pinned Mathlib release in the artifact appendix |
| Alpha-invariance | `debruijn1972nameless` | Nameless bound variables using indices | Ixon representation, where de Bruijn indices are introduced |
| Content addressing | `unisonBigIdea` | Definitions identified by content hashes; names stored separately; caching and dependency consequences | Ixon design lineage |
| Compact lambda syntax | `tromp2006binary` | Binary encodings of lambda terms and compact parser-interpreters | Ixon binary grammar/encoding rationale |
| Integer encoding candidate | `elias1975universal` | Original universal integer-code construction that includes Elias delta coding | Ixon encoding discussion only if the intended design relationship is confirmed |
| Proof-carrying computation | `necula1997pcc`, `appel2001fpcc` | Consumer-side checking and the trusted-checker question | Certificate contract and related work |
| Zero-knowledge foundations | `goldwasser1989knowledge`, `groth2016size` | Witness privacy; succinct, non-interactive arguments of knowledge | Introduction bridge; distinguish privacy from succinct verification and state computational soundness assumptions |
| Composable certificates | `chiesa2010pcd`, `bitansky2013recursive`, `chiesa2015cluster` | PCD, recursive composition, and parallel/distributed proof generation | Dependency reuse, sharding, and aggregation |
| STARK/FRI layer | `bensasson2018stark`, `bensasson2018fri`, `plonky3`, `multistark` | Underlying transparent argument and proximity test; implemented libraries | First technical description of the backend; pin code revisions |
| Fiat--Shamir transformation | `fiat1987prove` (**proposed**) | Foundational attribution for deriving verifier challenges from a transcript | multi-STARK transcript description; state the actual construction's security assumptions separately |
| Cross-circuit lookups | `haboeck2022lookups` | Logarithmic-derivative lookup argument | Where the actual multi-STARK interaction argument is specified |
| Groth16 wrapper | `groth2016size` | Pairing-based constant-size terminal argument | Groth16 terminal path and assumptions |
| PLONK | `gabizon2019plonk` | Original PLONK construction with a universal, updatable structured reference string | Terminal certificate; explain FFLONK's relationship to PLONK |
| KZG polynomial commitments | `kate2010commitments` | Original constant-size polynomial commitment construction | Terminal certificate's KZG instantiation and setup assumptions |
| Alternate wrapper | `buenz2026flock`, `novakovic2025ligerito`, `kate2010commitments`, `gabizon2021fflonk` | Flock, its Ligerito polynomial commitment, KZG commitments, and FFLONK | Flock-to-KZG-FFLONK path; setup and security discussion |
| Ethereum platform | `buterin2014ethereum` (**proposed**) | Historical smart-contract platform design | First Ethereum mention in the terminal-certificate discussion |
| Ethereum verifier support | `eip196`, `eip197`, `eip1108` (**proposed**) | BN254 arithmetic and pairing-check precompiles; revised gas costs | Solidity verification in the terminal-certificate section; EIP-1108 when discussing gas costs |
| FLT proof | `wiles1995flt`, `taylor1995hecke` | The published Wiles and Taylor--Wiles proof | Historical introduction |
| Lean FLT lineage | `brasca2025regularflt`, `imperialflt`, `anthropic2026flt`, `anthropic2026fltrepo` | Earlier regular-prime formalization, ICL project, Anthropic announcement, and exact completed artifact | Introduction and benchmark corpus; distinguish project credit from artifact identity |
| Fermat source | `diophantus1670arithmetica` | Public-domain scan of the 1670 edition containing Fermat's observations | Historical note and the reproducible byte-count appendix |

## AI formalization evidence

- `urban2026topology`: published ITP 2026 short paper; approximately 130,000
  lines of topology in Megalodon over two weeks for roughly $100 in subscription
  charges. This is not Lean and does not measure the provider's compute cost or
  the complete project budget.
- `zhang2026leanmarathon`: version 1, Tables 2, 3, and 5; the successful
  Erdős--Graham run produced 8,513 Lean lines in approximately three days, with
  $257.17 in API-equivalent usage. Do not substitute the shorter agent critical
  path for elapsed time; earlier unsuccessful harness development is separate.
- `gloeckle2026textbook`: version 1, Sections 3.3--3.5; 340 target definitions
  and theorems, 130,000 Lean lines, one week. The approximately $100,000 inference
  estimate assumes prompt caching; uncached list-price equivalent is $430,000.
  The human-labor comparison is an estimate, not a controlled baseline.
- `anthropic2026flt` also reports formalizing Vinogradov's Three Primes Theorem
  in three days using three personal Claude Max subscriptions. Keep this as an
  additional affordability example; the report gives no dollar total for it.

These examples motivate increased formal-proof production, not a measured
speedup for Ix or a universal ratio between AI and human productivity. Human
setup, source-statement fidelity, and review remain distinct accounting and
assurance questions.

## FLT verification baseline

`anthropic2026fltrepo`, README
[Check it yourself](https://github.com/anthropics/fermats-last-theorem#check-it-yourself)
(accessed 2026-09-05): separate the reported source build, export, comparator
replay, and patched-nanoda check. The nanoda check excludes export and prior
setup. These are author-reported timings, not our measurements or a priced
compute total; pin the artifact and hardware when reproducing them.

## Additional comparison set

Use these only where they sharpen a concrete distinction; the main paper has
little room for a general cryptography survey.

- `kothapalli2021nova` and `kothapalli2022supernova`: recursive folding and
  non-uniform/multi-circuit execution. They are especially relevant when
  explaining the Lurk-to-Aiur design evolution.
- `carneiro2024lean4lean`: an external Lean 4 checker written in Lean and the
  mechanized checker-correctness frontier. This is central to IxVM assurance,
  not a performance competitor.
- `oconnor2020blake3`: cite only for the deployed hash choice, alongside an
  exact suite/configuration statement.
- `coquand1988coc` and `abel2013nbe`: type-theoretic background only where an
  argument depends on them; do not spend related-work space on a Lean tutorial.
- `leroy2009compcert` and `kumar2014cakeml`: brief assurance comparison if the
  paper discusses verified compilation. `ho2022aeneas` is relevant only if the
  Rust-to-functional translation comparison survives into the final text.

## Novelty and attribution guardrails

1. Do not claim that Ix originates zero-knowledge certification of Lean,
   content-addressed Lean objects, or the Fermat-margin application. Lurk and
   Yatima are our prior work on all three; zkPi independently implements a
   zkSNARK for Lean and also invokes the margin comparison.
2. State Yatima's limitation plainly: it demonstrated the construction but was
   not scalable. The paper's central empirical claim is that Ix crosses that
   scalability boundary, with the exact scope and cost established by released
   measurements.
3. Say precisely what Aiur inherits from Lurk: a functional way to express
   proof-producing computation and an emphasis on content-addressed data. Then
   identify the architectural change: Aiur compiles programs into a
   multi-circuit STARK rather than evaluating them inside Lurk's universal
   recursive interpreter circuit.
4. Treat “proof” and “certificate” carefully. The output is a computationally
   sound argument under enumerated cryptographic assumptions; it is not the
   Lean proof term and does not remove the trusted statement-binding and
   checker-correctness obligations.
5. The current multi-STARK documentation says that its unblinded trace
   commitments are not zero-knowledge. “Zero-knowledge” is therefore a release
   gate: document and evaluate the deployed blinding/privacy construction, or
   narrow the paper's claim to succinct certification.
6. Flock is a 2026 preprint. Cite it as such and pin the implementation
   used by Ix. Do not infer the setup properties of the complete terminal path
   from Flock alone; account separately for the KZG SRS and FFLONK.
7. The 1670 edition is the surviving source cited here for Fermat's printed
   observations. The claim about his annotated copy of Bachet's 1621 edition
   needs a reliable historical source in addition to that scan.
8. A 256-byte comparison depends on an exact transcription and encoding. Put
   the byte string, normalization rules, character encoding, byte-count command,
   and certificate file/hash in the artifact appendix.
9. The current Ixon specification uses custom `Tag0`, `Tag2`, and `Tag4`
   length-prefix encodings; it also delta-codes some ordered indices. That is
   not, by itself, Elias delta coding. Keep `elias1975universal` as a candidate
   provenance citation, but do not say the deployed format uses Elias delta
   unless the implementation or its designers establish that relationship.

## Source notes

- Lurk: <https://eprint.iacr.org/2023/369> (published as PACMPL 7, ICFP,
  Article 197, DOI `10.1145/3607839`). Section 5.2 is the decisive prior-art
  passage for Yatima, Lean type certificates, and the margin example.
- Yatima: <https://github.com/argumentcomputer/yatima>. Cite the paper for the
  scientific idea and the repository for implementation-specific claims.
- zkPi: <https://eprint.iacr.org/2024/267> (CCS 2024, DOI
  `10.1145/3658644.3670322`). Reproduce a matched workload rather than comparing
  its published per-theorem budget directly with Ix's whole-library result.
- Lean 4 (`moura2021lean4`): Leonardo de Moura and Sebastian Ullrich,
  *The Lean 4 Theorem Prover and Programming Language*, CADE 2021,
  pp. 625--635, DOI
  [10.1007/978-3-030-79876-5_37](https://doi.org/10.1007/978-3-030-79876-5_37);
  [open paper](https://lean-lang.org/papers/lean4.pdf). The introduction
  identifies Lean as based on CIC and cites Coquand--Huet's *The Calculus of
  Constructions* (1988). For the brief CIC lineage statement, the system paper
  or the existing `ullrich2023frontend`, Section 1.3.2, suffices; a separate
  historical CIC citation is optional. Ullrich's
  [thesis](https://lean-lang.org/papers/thesis-sebastian.pdf), Section 3.2,
  extends Carneiro's 2019 account of Lean 3 to Lean 4. Retain
  `carneiro2024lean4lean` for the checker formalization used by IxVM.
- PLONK (`gabizon2019plonk`): Ariel Gabizon, Zachary J. Williamson, and Oana
  Ciobotaru, *PLONK: Permutations over Lagrange-bases for Oecumenical
  Noninteractive arguments of Knowledge*, Cryptology ePrint 2019/953:
  <https://eprint.iacr.org/2019/953>. This is the original PLONK paper.
  Cite `gabizon2021fflonk` as well when describing the FFLONK variant actually
  used. Resolve the abstract's PLONK terminology against the terminal section's
  KZG-FFLONK path. A universal, updatable SRS avoids a new circuit-specific
  ceremony but still has trusted-setup assumptions.
- KZG (`kate2010commitments`): Aniket Kate, Gregory M. Zaverucha, and Ian
  Goldberg, *Constant-Size Commitments to Polynomials and Their Applications*,
  ASIACRYPT 2010, LNCS 6477, pp. 177--194, DOI
  [10.1007/978-3-642-17373-8_11](https://doi.org/10.1007/978-3-642-17373-8_11).
  The [Waterloo report titled *Polynomial Commitments*](https://cacr.uwaterloo.ca/techreports/2010/cacr2010-10.pdf)
  is its extended version. It introduces both the general abstraction and
  the concrete constructions underlying KZG. Prefer the published entry
  already in `references.bib`; use the extended version for technical details.
- Proof-carrying code (`necula1997pcc`): George C. Necula, *Proof-Carrying
  Code*, POPL 1997, pp. 106--119, DOI
  [10.1145/263699.263712](https://doi.org/10.1145/263699.263712).
  This is the canonical reference. Necula's
  [publication notes](https://people.eecs.berkeley.edu/~necula/papers.html)
  identify the earlier Necula--Lee OSDI 1996 paper, *Safe Kernel Extensions
  Without Run-Time Checking*, as the first PCC paper. In the certificate
  contract, credit the untrusted producer, consumer-selected policy, and
  consumer-side proof checking. Explain that Ix supplies a cryptographic
  argument about checker acceptance; classical PCC does not require
  cryptographic soundness assumptions.
- STARKs (`bensasson2018stark`): Eli Ben-Sasson, Iddo Bentov, Yinon Horesh,
  and Michael Riabzev, *Scalable, Transparent, and Post-Quantum Secure
  Computational Integrity*, Cryptology ePrint 2018/046:
  <https://eprint.iacr.org/2018/046>. This is the foundational STARK paper.
  Cite it at the first technical STARK description, retaining the separate
  `bensasson2018fri` citation for FRI and the pinned software references for
  Plonky3 and multi-STARK. Its transparency and post-quantum claims do not
  automatically extend to the terminal pairing-based wrapper.
- Fiat--Shamir (`fiat1987prove`, **proposed**): Amos Fiat and Adi Shamir,
  *How To Prove Yourself: Practical Solutions to Identification and Signature
  Problems*, CRYPTO '86 proceedings, LNCS 263, pp. 186--194, published **1987**,
  DOI [10.1007/3-540-47721-7_12](https://doi.org/10.1007/3-540-47721-7_12).
  Cite for the transformation's provenance where the multi-STARK transcript
  derives challenges. The conference year is 1986; the bibliography year
  should be 1987. This citation alone does not establish soundness of Ix's
  particular transcript or recursive composition.
- SP1 architecture (`sp1Architecture`, **proposed**): Succinct Labs,
  *SP1 zkVM Architecture*, technical draft, source revision
  `80fe297ea3ab6a79ca14526aa36303ad2c99eb59` (2026-04-30):
  [pinned source](https://github.com/succinctlabs/sp1-ef-whitepaper/blob/80fe297ea3ab6a79ca14526aa36303ad2c99eb59/vanillaVM-W1/w1-vanilla.tex).
  Describes RV64IM execution, chips, shard interactions, the Hypercube proof
  system, and recursive aggregation. Cite as a draft, not as a refereed
  publication; its source uses a build-time date. Retain `sp1Overview`,
  `sp1Precompiles`, and `sp1Aggregation` for API claims and pin the evaluated
  software separately. Earlier SP1 releases use a different proving
  architecture, so match architectural claims to the benchmark version.
- SP1's Jagged PCS (`hemo2025jagged`, **proposed**): Tamir Hemo, Kevin Jue,
  Eugene Rabinovich, Gyumin Roh, and Ron D. Rothblum, *Jagged Polynomial
  Commitments (or: How to Stack Multilinears)*, May 20, 2025:
  [paper](https://github.com/succinctlabs/hypercube-verifier/blob/main/jagged-polynomial-commitments.pdf).
  This is a component paper underlying Hypercube, not a specification of the
  entire SP1 zkVM. Cite when discussing its commitment architecture;
  [Succinct's Hypercube announcement](https://blog.succinct.xyz/sp1-hypercube/)
  explains its role and the transition from earlier SP1 versions.
- ZisK (`ziskWhitepaper`, **proposed**): ZisK Core Team, *ZisK Whitepaper*,
  2026, describing v0.16.1 at commit `48cf7cc`:
  [paper at the inspected repository revision](https://github.com/0xPolygonHermez/zisk/blob/1e22630bb7e143c30705a1603ed87cfd3da8c6ec/documents/papers/whitepaper.pdf).
  The 41-page document covers the ISA, arithmetization, chips, continuations,
  and recursive aggregation. Its version footnote prints the date as
  `2026-20-03`; use the year and version rather than silently interpreting that
  date. Section 2 explains that RISC-V binaries are transpiled into ZisK's
  own ISA and includes the off-chain transpiler in the trusted computing
  base. Describe ZisK as supporting RISC-V toolchains, and retain `zisk` for
  the separately pinned evaluated implementation.
- Ethereum (`buterin2014ethereum`, **proposed**): Vitalik Buterin,
  *Ethereum: A Next-Generation Smart Contract and Decentralized Application
  Platform*, 2014:
  [official whitepaper PDF](https://ethereum.org/content/whitepaper/whitepaper-pdf/Ethereum_Whitepaper_-_Buterin_2014.pdf).
  Cite for the platform and smart-contract context. It predates the relevant
  SNARK verification precompiles and does not substantiate Solidity verifier
  correctness or cost.
- Ethereum verification specifications (`eip196`, `eip197`, `eip1108`,
  **proposed**): [EIP-196](https://eips.ethereum.org/EIPS/eip-196), Christian
  Reitwiessner, 2017, specifies BN254 (`alt_bn128`) addition and scalar
  multiplication; [EIP-197](https://eips.ethereum.org/EIPS/eip-197), Vitalik
  Buterin and Christian Reitwiessner, 2017, specifies the pairing check.
  [EIP-1108](https://eips.ethereum.org/EIPS/eip-1108), Antonio Salazar Cardozo
  and Zachary Williamson, created 2018, specifies revised gas costs. For a
  BN254 terminal wrapper, cite the first two for EVM support, the appropriate
  Groth16 or PLONK/FFLONK paper for the cryptographic verifier, and the pinned
  contract for implementation claims. Cite EIP-1108 when discussing gas, with
  the evaluated network fork specified.
- seL4 (`klein2009sel4`, **proposed**): Gerwin Klein et al., *seL4: Formal
  Verification of an OS Kernel*, SOSP 2009, pp. 207--220, DOI
  [10.1145/1629575.1629596](https://doi.org/10.1145/1629575.1629596);
  [authors' paper](https://trustworthy.systems/publications/nicta_full_text/1852.pdf).
  The implementation comprises 8,700 lines of C and 600 lines of assembly.
  Section 6.1 reports about 20 person-years of proof effort, including roughly
  nine person-years of supporting research, frameworks, and tools; the
  seL4-specific proof accounts for 11 person-years. Preserve that cost basis
  in the introduction's formalization-effort comparison, and write the
  project's name as `seL4`.
- Zero knowledge: Goldwasser--Micali--Rackoff,
  <https://epubs.siam.org/doi/10.1137/0218012> (SIAM Journal on Computing 18(1),
  1989). Pair this with `groth2016size` for succinct non-interactive arguments;
  zero knowledge alone does not imply small certificates or fast verification.
- Unison: <https://www.unison-lang.org/docs/the-big-idea/>. This is official
  project documentation rather than a refereed paper; describe it as design
  inspiration, not as a theorem.
- Binary Lambda Calculus: <https://doi.org/10.4230/DagSemProc.06051.4>.
- Elias coding: <https://doi.org/10.1109/TIT.1975.1055349>.
- de Bruijn indices: <https://doi.org/10.1016/1385-7258(72)90034-0>.
- Flock: <https://eprint.iacr.org/2026/1329>; Ligerito:
  <https://eprint.iacr.org/2025/1187>; FFLONK:
  <https://eprint.iacr.org/2021/1167>; KZG:
  <https://doi.org/10.1007/978-3-642-17373-8_11>.
- Anthropic FLT artifact:
  <https://github.com/anthropics/fermats-last-theorem>; announcement:
  <https://www.anthropic.com/research/formalizing-fermats-last-theorem>;
  ICL project: <https://github.com/ImperialCollegeLondon/FLT>.
- Fermat source scan: <https://doi.org/10.3931/e-rara-9423>.
