# Ix literature and citation map

Status: working bibliography and positioning notes, 2026-09-05. Prefer the
published version of a result and cite a repository separately when a claim is
about code, coverage, configuration, or measurements. Pin every software and
corpus revision in the artifact appendix before release.

## Positioning in one paragraph

Ix is the scalable successor to our prior work on Lurk and Yatima. The 2023
Lurk experience report described a functional language and universal
interpreter circuit for recursive proofs, together with Yatima's Lean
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
| Aiur's DSL predecessor | `lair` | Lair, the zkDSL used to implement Lurk's Lisp evaluator | Aiur's programming model |
| Closest independent system | `laufer2024zkpi` | A zkSNARK for Lean typechecking and its published stdlib/Mathlib evaluation | Introduction, evaluation comparison, related work |
| Lean 4 | `moura2021lean4` | Canonical system description of Lean 4 | First description of Lean and its kernel/programming-language role |
| Lean's intellectual lineage | `ullrich2023frontend` | Lean's type theory as a variant of Rocq/Coq's Calculus of Inductive Constructions | Introduction; thesis Section 1.3.2 |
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
| Cross-circuit lookups | `haboeck2022lookups` | Logarithmic-derivative lookup argument | Where the actual multi-STARK interaction argument is specified |
| Groth16 wrapper | `groth2016size` | Pairing-based constant-size terminal argument | Groth16 terminal path and assumptions |
| Alternate wrapper | `buenz2026flock`, `novakovic2025ligerito`, `kate2010commitments`, `gabizon2021fflonk` | Flock, its Ligerito polynomial commitment, KZG commitments, and FFLONK | Flock-to-KZG-FFLONK path; setup and security discussion |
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
  non-uniform/multi-circuit execution. Relevant to early Lurk versions and
  broader recursive-proof comparisons. The final Lurk implementation used
  Lair with Plonky3 primitives as its backend, linking recursive calls through
  lookups without implementing recursive verification of generated proofs.
- `carneiro2024lean4lean`: an external Lean 4 checker written in Lean and the
  mechanized checker-correctness frontier. This is central to IxVM assurance,
  not a performance competitor.
- `gabizon2019plonk`: cite when explaining FFLONK's relationship to PLONK, not
  merely because its name appears in the pipeline.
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
3. Identify Lair as Aiur's predecessor. The final Lurk implementation used
   Lair to implement its Lisp evaluator, with Plonky3 primitives as the
   backend; Aiur is used to implement IxVM. Early Lurk used proof recursion
   for small-step evaluation. The final version supported recursive calls
   through lookups but did not implement recursive proof verification.
   The system-level advance
   is that Ix compiles the kernel into circuits, whereas Yatima ran its
   kernel as a Lurk program. Attribute that choice to the system architecture.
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
- Lair: <https://github.com/lurk-lab/lurk/tree/main/src/lair>. The zkDSL used
  to implement the final Lurk evaluator, using Plonky3 primitives as its
  backend, and the predecessor of Aiur. Its recursive calls were linked by
  lookups, independently of proof recursion.
- zkPi: <https://eprint.iacr.org/2024/267> (CCS 2024, DOI
  `10.1145/3658644.3670322`). Reproduce a matched workload rather than comparing
  its published per-theorem budget directly with Ix's whole-library result.
- Lean 4: <https://lean-lang.org/papers/lean4.pdf>.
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
