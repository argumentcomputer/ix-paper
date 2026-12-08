# IxDE: The Ix Developer Environment

IxDE is a typed agentic orchestrator and developer environment for Lean and Ix. It embeds LLM and coding-agent calls inside Lean/Ix's **`AgentM`** monad, giving machine-checked control over side effects, capabilities, and resource budgets. Because `AgentM` is defined inside Ix, **Ix itself is the orchestration language**: evaluating expressions, compiling and checking proofs, and supervising multi-agent swarms happen in one typed, content-addressed environment rather than across ad-hoc shell scripts and editor buffers.

Two design choices follow from that premise. First, IxDE has **no built-in text editor**. Humans work at the specification, steering, and review layer through a `ghci`-style terminal REPL paired with a built-in local browser server that renders live, checked Verso Lean documents and interactive source, type, and proof-state views. Second, every repository is a `git fsck`-clean **SHA-256 Git repository** carrying content-addressed `Ixon` objects and headless `refs/ix/*` namespaces, synchronized across teammates and remote AWS/workstation compute clusters over **Leto**, a clean-slate post-quantum P2P transport.

This specification builds on certified `IxCK` checking, `IxCC` compilation, `IxVM` zkSTARK proofs, `IxVCS` semantic merges, `Ant.ix` supervision, and `Lane` worker sessions, while strictly separating what is shipped today from what is proposed for IxDE integration. It draws its interactive loop from GHCi and its separation of names from code identity from Unison. [IxPL companion outline](outline_ixpl.md) · [Paper certificate contract](paper.tex) · [GHCi user guide][ghci] · [Unison code identity][unison]

## 1. Zero-editor UI and an end-to-end session

Traditional IDEs assume a human spends the day editing mutable text buffers and reviewing line-by-line diffs. When AI swarms generate most implementation code and proof scripts, mutable editor buffers drift from agent worktrees, copy-pasted Markdown reports go stale within minutes, and line diffs hide semantic breakage.

IxDE splits the interface into two synchronized read-mostly surfaces backed by one verified state model and zero built-in text editor:

- **`ghci`-style TUI REPL (`ixde`):** Opens on an Ix prompt (`ix[work]>`) with a companion steering input (`chat[work]>`) and a closed `:command` grammar (evolving `antix-console` and `antix-tui`). Typing a declaration advances the selected lane revision transactionally; typing an expression evaluates it; typing an `AgentM` term or chat instruction launches, inspects, steers, migrates, or stops workers while displaying live 12-dimension budget meters and cluster placement. An optional `:edit <decl>` escape hatch materializes a single declaration into external `$EDITOR`, re-elaborates on save, and commits a fresh immutable revision.
- **Built-in local browser server (`127.0.0.1`, strict `default-src 'none'` CSP):** Evolves `antix-web` from inert Markdown to live compiled **Verso** Lean documents (swarm wiki, architecture decisions, specs, proof reports) and **SubVerso** read-only code views. Because Verso elaborates identifiers against the exact pinned `Ixon` revision, agent reports cannot hallucinate theorem names or misquote signatures, eliminating Markdown copy-pasting. Every symbol, revision, and turn links to an immutable local URL exposing hover types, tactic goal states, axiom footprints, verification badges, and side-by-side `IxVCS` semantic diffs.

The walkthrough below shows these pieces together. `r1`, `r2`, and `r3` denote abbreviated workspace revisions, and compute runs on paired AWS cluster nodes while the laptop stays a thin UI.

```text
ix[work]> :cluster status
           aws-cpu (x86_64, 32c, ixck/lane, agy/claude slots)  ready · Leto 1-RTT
           aws-gpu (x86_64, GPU, ixvm/ixcc/ixos-sip)           ready · Leto 1-RTT
ix[work]> def Retry.extra : Nat := 1
           work @ r1 (checked locally · 4 ms)
ix[work]> :type Retry.extra
           Nat
ix[work]> Retry.extra + 1
           2 : Nat

chat[work @ aws-cpu]> Try two extra retries using agy -p under cap 200k tokens.
                      Spawn a second claude -p worker to capture the behavior
                      existing callers rely on and write a Verso summary.
           retry/default   forked from r1 · aws-cpu · agy -p    (cap 200k tok)
           retry/contract  forked from r1 · aws-cpu · claude -p (cap 120k tok)

ix[work]> :invite mira --watch --propose retry
           Disclosure preview: 2 lanes, 14 declarations, 1 Verso report, 0 private deps.
           Signed SLH-DSA SwarmTicket sent · Mira joined over Leto

-- Developer closes laptop lid; aws-cpu finishes parallel Lane/IxCK checks and
-- emits a Verso report while aws-gpu proves changed shards asynchronously.
-- Two hours later, laptop reopens on a new Wi-Fi network:

ix[work]> [reconnected via Leto · replayed 47 events from seq 118]
           retry/contract  added theorem Retry.twoAttempts : Eq (Retry.extra + 1) 2 := by rfl
                           typing proof verified (aws-gpu · IXSTARK6) · Verso report updated
           retry/default   changed Retry.extra from 1 to 2 · checked on aws-cpu

ix[work]> :open retry/report
           Serving http://127.0.0.1:8080/wiki/retry-report (live Verso + hover goals)
ix[work]> :accept retry/contract
           work @ r2 (refs/ix/revs/work updated)
ix[work]> :review retry/default
           Semantic conflict (IxVCS Case C): Retry.extra still has type Nat, but
           Retry.twoAttempts requires Retry.extra + 1 = 2.
           Current default gives 1 + 1 = 2. Proposed default gives 2 + 1 = 3.
           Emitted well-typed #merge._1 / #merge._2 variants; 2 behavioral tests affected.

-- Mira opens retry/default in her own REPL, sees 3 : Nat, forks on her own budget,
-- and sends a proposal keeping the default at 1 with an opt-in Retry.extraOptIn.
ix[work]> :accept mira/retry-optin
           work @ r3 (2-parent SHA-256 commit · checked locally · certifying on aws-gpu)
```

Both `retry/contract` and `retry/default` typecheck on their own. `IxVCS` already ships a test fixture for this exact case (`Tests/Ix/Frontend.lean`): its 3-way merge preserves both variants as `#merge._1` and `#merge._2` with each caller pinned to the variant it expects, while listing behavioral tests whose observed values changed. Neither developer touches a text editor or resolves raw conflict markers. [IxVCS merge fixture][merge-test] · [Merge and checked resolution][merge]

## 2. Typed orchestration in `AgentM` and headless model backends

In conventional agent frameworks, orchestration lives in untyped Python or YAML glue outside the typechecker and build system. In IxDE, workflows are ordinary Ix values of type `AgentM S α` (`Antix/AgentM.lean`):

```lean
structure Sig where
  Op  : Type
  Res : Op → Type

inductive AgentM (S : AgentM.Sig) (α : Type) : Type where
  | ret (a : α)
  | tau (t : AgentM S α)
  | vis (o : S.Op) (k : S.Res o → AgentM S α)
```

`tau` is an explicit countable cost tick, and `vis o k` invokes a typed effect and passes its response to continuation `k`. Because orchestration terms are ordinary Ix declarations, they are typechecked by `IxCK`, content-addressed in `Ixon`, composed with `do`-notation, and evaluated directly from the REPL.

### Shipped formal foundation (`Ant.ix`) vs. IxDE integration

`Ant.ix` already ships the mechanized `AgentM` core and supervision stack in Lean 4.29.0 (49,957 LOC Lean with 150 theorems and 72 audited headline footprints: all ordinary theorems depend strictly on subsets of `[propext, Classical.choice, Quot.sound]`, 8 use zero axioms, and 3 carry an explicitly audited native BLAKE3 hash axiom, with zero `sorry` and zero `native_decide`, paired with 211,048 LOC Rust across 20 crates):

- **Core laws (`Antix/AgentM.lean`, 677 LOC):** Proves `LawfulMonad (AgentM S)`, compositional worst-case `GasBound`, trace soundness (`Runs.gas_le`), zero-axiom replay determinism (`Runs.deterministic`), fast-path meter erasure (`interpMetered_eq`), uniform caging over arbitrary untrusted oracle policies (`drive_gas`, `driveO_gas`), and decidable capability attenuation (`Caps.leB_sound`).
- **Central spawn conservation law:** `mrecF_gas` and `spawnCount_le` price every child spawn at the child's certified budget plus 1, proving that a single root certificate bounds total recursive cost and descendant count across arbitrary oracle behavior. Both prompt-parametric templates (`template_spawn_conserves`, L1) and arbitrary content-addressed stored plans (`store_spawn_conserves`, L4) satisfy the same conservation law.
- **Concrete runtime algebra and supervision:** `RuntimeSig` partitions effects into 4 classes (`LocalOp` pure tree ops over BLAKE3 state, `ComputeOp` kernel-checked `AgentStep` / `patchFn`, `ProjectionOp` no-NIC MicroVM builds, and `ExternalOp` for oracles, harnesses, messages, spawns, and wiki ops). `Grant.leB_sound` enforces 17-axis capability attenuation (including strictly decreasing spawn fuel and distinct child DIDs via `deriveSpawnChild`); `Meter` enforces 12-dimension restart-stable vector accounting (`localOps`, `kernelTicks`, `checkedNodes`, `checkedBytes`, projection CPU/wall/RSS, input/output tokens, external reserved/settled, and child grants); `Turn.resume_append` proves commit-boundary-invariant replay; `EffectProtocol` fails closed to `outcomeUnknown` on ambiguous non-idempotent crashes; `Supervisor` proves an outer `StopPhase` latch excluding dispatch and retries; and a compiled Lean `HostSupervisorMachine` checker gates every host transient-unit action.
- **Honest shipped-vs.-proposed gap:** In shipped `Ant.ix`, `RuntimeRunner` currently executes only closed built-in plan kinds (kinds 1, 2, 4, 5, 6) and fails closed on arbitrary stored Ixon plans. IxDE closes this gap by connecting `Ix.Frontend`, `IxCK`, and `IxStore` so L3 computable-gas combinators and L4/L4⁻ Ixon-addressed `AgentM` workflows elaborate, certify, and execute live from the REPL.

### Wrapping headless CLIs and LLM APIs behind typed boundaries

External models and coding CLIs (`agy -p`, `claude -p`, `codex exec`, and direct HTTP APIs for Anthropic, OpenAI, Gemini, Ergo, DeepSeek, or local inference) never receive ambient host filesystem, network, or credential access. IxDE wraps them behind two `ExternalOp` effect boundaries proven out in `Ant.ix`'s oracle and MicroVM proxy crates:

| Backend | Headless invocation & structured I/O | Isolation & budget controls | `AgentM` rim enforcement |
| --- | --- | --- | --- |
| **Direct HTTP APIs** (Anthropic, OpenAI shipped; Gemini, Ergo, DeepSeek, local OSS proposed) | Native JSON / SSE with exact token `usage` objects | Fixed URL allowlist, `ProviderEnforced` `max_tokens`, rate-limit pacing (`x-ratelimit-*`, `Retry-After`) | Preferred lowest-overhead `ExternalOp.oracle` path; host `LoadCredential` holds keys; `outcomeUnknown` on mid-flight timeouts |
| **`claude`** (verified `2.1.337`) | `claude -p --output-format json\|stream-json --json-schema` | `--bare`, `--restricted`, `--tools ""`, `--disable-slash-commands`, `--no-session-persistence`, `--strict-mcp-config`, `--max-budget-usd` | Oracle mode runs in `env_clear()` `setsid` worker with `SIGKILL` group cap; harness mode runs in no-NIC MicroVM; subscription `-p` tagged `UnenforcedPolicy` for `max_tokens` |
| **`agy`** (verified `1.5.18`) | `agy -p --output-format json\|stream-json --input-format stream-json --json-schema` (or `agy acp --stdio --sandbox`) | `--sandbox`, `--disable-slash-commands`, `--settings <inline-json>`, `--print-timeout`, `--effort` | No `--tools ""` or `--max-budget-usd` CLI flag; IxDE enforces tool scope via lane MCP server and aggregate token/wall caps in the host proxy |
| **`codex`** (verified `0.174.0`) | `codex exec --json --output-schema` | `--ephemeral`, `--ignore-user-config`, `--strict-config`, `--sandbox read-only`, 27 disabled features | Oracle mode runs in an empty dir and fails closed on any tool event; harness mode runs in no-NIC MicroVM behind host proxy |

1. **`ExternalOp.oracle` (typed turn oracle):** Used for tactic synthesis, specification critique, and `AgentStep` emission. Outputs must parse and kernel-check before firing any state transition; each request, response, and token settlement is hashed and logged in `IxStore`.
2. **`ExternalOp.harness` (sandboxed coding/proving worker):** Used when delegating a full autonomous CLI loop (`agy`, `claude`, `codex`) over a forked lane. The CLI executes inside a closure-minimized **no-NIC, no-credential MicroVM** (or an explicitly labeled local sandbox in dev mode) whose only outbound path is a typed virtio-serial port (`org.antix.provider.v1`) to the host credential proxy, and whose only codebase access is a grant-scoped declaration-level Lane MCP channel (`read_decl`, `propose_decl`, `check_goal`, `search_premises`, `write_verso_doc`). Every guest usage report must match host settlement before a candidate revision is admitted. [Ant.ix consoles][antix] · [Two-child run][swarm-run]

## 3. SHA-256 Git-embedded `Ixon` data model and headless refs

Every IxDE repository is a standard, 100% `git fsck --full --strict`-clean **SHA-256 Git repository** initialized with `git init --object-format=sha256 --ref-format=reftable`. This builds directly on `Ant.ix`'s shipped pure-Rust `gix 0.85` (`features = ["sha256"]`) repository layer, which already embeds a BLAKE3 content-addressed object store (`2+2+60` sharded trees) and per-entity headless refs inside Git.

### What the REPL remembers

| Object | What it identifies | How IxDE uses it |
| --- | --- | --- |
| `Ixon` declaration address | Canonical α-invariant declaration + refs (BLAKE3-256) | Pin exact definitions a worker edited, a proof used, or a Verso doc cites. |
| `IxVM` environment root | Set of declaration addresses in a `CheckEnv` claim under a `ClaimContext` | Reuse typing evidence across renames, formatting edits, and Lean minor versions. |
| `WorkspaceRevision` (proposed) | Immutable manifest of parents, `env_root`, `claim_ctx`, source/name maps, frontend version, pinned `IxImportMap`, and parser/notation trie | Reopen any draft with identical parser and elaborator state; renames advance this commit without changing `env_root` or invalidating proofs. |
| Lane head (`refs/ix/revs/<lane>`) | Movable ref to a `WorkspaceRevision` commit | Give humans and workers O(1) independent drafts and exact fork bases for 3-way merges. |

A successful declaration advances the selected draft in one transaction; a failed cell keeps its text and diagnostic beside the last good revision, while expressions and `:type` queries leave the draft unchanged. Promotion to a shared head is a separate action. The frontend adapter must carry forward both parser and elaborator state so an operator introduced in one cell parses in the next cell and after reopening that revision. **Tests passed** records an observed run with its inputs, result, and runner (with optional `Eval` claims for closed computations and `IxCC` compilation evidence binding target and binary), indexed by exact claims and inputs so changing the program invalidates the relevant results.

### Why canonical `refs/ix/*` beats orphan branches (`refs/heads/ix/*`)

Putting binary object stores, issues, and agent histories on orphan branches under `refs/heads/ix/*` bloats every vanilla `git clone`, pollutes `git branch` and PR pickers, triggers wildcard CI pipelines, risks accidental `git checkout` into the working tree, and causes push contention when parallel swarms update one shared branch. Instead, IxDE stores all canonical headless state under **`refs/ix/*`** backed by Git's binary **`reftable`** ref store (`O(log N)` lookup, atomic multi-ref transactions, zero loose-ref inode explosion), leaving `refs/heads/*` clean Lean/Ix source projections plus a tiny `ix.lock` manifest:

| Ref namespace | Contents & schema | Concurrency, sync & size policy |
| --- | --- | --- |
| `refs/ix/revs/<lane>` | Immutable `WorkspaceRevision` commits (`revision.ixon`, `evidence.ixon`, optional formatted `source/`). | Per-lane movable ref; fast-forward or 2-parent `IxVCS` merge commits. |
| `refs/ix/wiki/<page-id>/ops` + `refs/ix/wiki/head` | Swarm **Verso `.lean` Wiki** (architecture docs, plans, decisions, proof reports) with `SLH-DSA`-signed ops and `ixon://<64-hex>` citations. | Per-page op chains avoid contention; local browser renders `wiki/head` directly from Git ODB with zero checkout. Opt-in `ixde wiki publish-branch` can mirror to `refs/heads/ix/wiki` for forge web browsing. |
| `refs/ix/issues/<issue-id>/ops` + `refs/ix/issues/index` | Distributed **Issue Tracker** (`issue_id = BLAKE3(genesis)`): specs, `ProofObligation` items, bound `AgentM` sessions, and typed `AcceptanceSpec` requiring concrete `CheckEnv`/`Eval`/`Compile` witnesses. | Contention-free per-issue causal DAGs (LWW on scalar fields, set-union on labels/links); closing a proof issue can verify its witness claim automatically. |
| `refs/ix/store/objects` | Embedded **`IxStore`** bridging BLAKE3-256 `Ixon` digests to Git SHA-256 blobs via a `2+2+60` sharded tree (`<b0>/<b1>/<60-hex>`). | Monotonic set-union merges (zero conflicts; every read rechecks `BLAKE3(blob) == path_hex`). **LFS-free size tiering:** inline blobs up to `512 KiB` (constants, `1-2 kB` `Ix.Margin` paths, Verso docs, and `<500 kB` `IXSTARK6` proofs with `-delta` and `--filter=blob:limit=128k`); objects above `512 KiB` (multi-MB `.ix.cert` ELFs, `22.5 MB` `.ixa` circuit packages, `.ixs` slabs) store a ~160-B `.ixptr` record (`blake3_root`, `bao_outboard_hash`, `byte_len`, untrusted fetch hints) streamed on demand via `16 KiB` Bao chunks. |
| `refs/ix/agents/<session-id>/state` | Immutable **`AgentM` Histories**: `SessionManifest`, append-only `TurnRecord`s, 12-D `Meter` snapshots, hashed prompts/responses, candidate revisions, and human review decisions. | Per-session ref with zero cross-worker contention; private local sessions stay excluded from pushes unless explicitly selected via `:invite` or `--include-agents`. |

### Semantic `IxVCS` merges atop SHA-256 Git and forge interop

When accepting a candidate lane, IxDE finds the common ancestor via Git's `merge-base` (or the recorded `fork_base`), hydrates the base, target, and candidate closures directly from `~/.ix/store` / `refs/ix/store/objects` without touching the working tree, and runs `IxVCS`'s pure total 3-way merge (`mergeModuleSchedule3` / `mergeSource3`, 1,375 LOC inside the Closure Certification Gate):

1. **Automatic absorption:** Identical SCC BLAKE3 digests unify in O(1); competing `Prop` proofs of `isDefEq` statements absorb automatically via proof irrelevance (preferring `sorryAx`-free proofs, then smaller canonical digest: **zero proof merge conflicts**); `isDefEq` definitions unify; disjoint `match` arms and structure fields splice cleanly.
2. **Type-contract gate (Cases A-D):** Body edits fast-forward only when all callers and `by rfl` proofs on the other branch still elaborate (`canElaborateDecls`). Otherwise, `IxVCS` emits a well-typed module with canonically ordered `.#merge._1` and `.#merge._2` variants (preserving strict commutativity and idempotence) until the developer resolves them via `resolveConflictVariant`.
3. **Standard Git commits:** Every accepted merge writes a normal 2-parent SHA-256 Git commit on `refs/ix/revs/<target>` and updates `refs/heads/<target>` on promotion. Configuring `*.ix merge=ixvcs` in `.gitattributes` protects plain `git merge` invocations from corrupting `.ix` files with line-diff conflict markers. [Frontend entry points][frontend]

**Honest late-2026 SHA-256 forge interop:** GitHub launched SHA-256 repositories in public preview on December 3, 2026 (permanent at creation via Web UI or REST API), Forgejo/Codeberg have supported SHA-256 in production since v7.0, GitLab supports SHA-256 project creation experimentally, and self-hosted Git 2.54+ / `gix 0.85` support SHA-256 + `reftable` natively. Because direct SHA-1 to SHA-256 push/pull remains unsupported (`extensions.compatObjectFormat` is still experimental upstream), teams needing a legacy SHA-1 mirror use an optional `ixde export-sha1` projection that mirrors `refs/heads/*` plus `ix.lock` while keeping canonical `refs/ix/*` and P2P sync 100% SHA-256 and BLAKE3.

## 4. Parallel Ix builds (`Lane`) and two-speed verification

`lane` already ships a 5,158 LOC workbench (4,940 LOC production Lean 4, 32 LOC test harness, and 186 LOC Rust FFI) whose core architectural separation fits IxDE directly: a thin, single-threaded coordination server (`.lane/server.sock`) owns only metadata, snapshots, capability-delegated worker tokens, optimistic CAS with 8-step declaration-local rebase, crash-recoverable merge/submit journals, and locks, while every client process elaborates and checks in parallel. It also ships InfoTree queries (`goals`, `context`, `premises`, `dependencies`, `extract-have`), verification policies (`--no-sorry`, `--no-new-axioms`), and prefix-cached `prove-session`. [Lane internals][lane]

Six couplings limit shipped `lane` to single-machine stock Lean 4.33.0 today: in-process `Lean.Elab.runFrontend` over `.lake` `.olean` paths; serial uncached `validateAffectedProject` file-import rebuilds; theorem-only declaration indexing; recursive full-tree `copyProjectTree` snapshots; syntactic theorem-only merges (`compactLayout`); and a local-only Unix socket requiring external OS sandboxing.

### Adapting `Lane` to declaration-level parallel Ix builds

IxDE preserves `lane`'s thin-coordinator / parallel-worker split while replacing those six couplings with Ix's content-addressed stack:

- **O(1) forks and exact invalidation cones:** Forking 50 parallel workers allocates lightweight `WorkspaceRevision` manifests rather than copying thousands of files. Editing a `Prop` proof leaves its type digest unchanged (zero downstream typecheck cascade); editing a `def` body rechecks only callers that unfold it and affected behavioral tests; editing a signature rechecks only reverse-dependent declaration SCCs.
- **Parallel declaration-SCC DAG + honest dual-frontend ingress:** Native Ix modules schedule independent Tarjan SCCs in parallel through pure total `Ix.Frontend` (`6,615` transitive constants, `bad = 0`, zero `IO`/`partial`/`unsafe`). Because `Ix.Frontend` currently targets a statement-and-declaration subset rather than the full imperative Mathlib tactic ecosystem, adapted `Lane` exposes a **Lean 4 ingress adapter** alongside it: worker processes run Lean 4 elaboration (reusing `prove-session` prefix snapshots locally) and immediately export checked constants into `Ixon v5` (`4.79×` smaller compressed bodies than `.olean`), unifying all downstream checking, compilation, proving, and caching.
- **Shared 4-tier `IxStore`:** Local and cluster nodes hydrate objects from Git/P2P into one deduplicated 4-tier `~/.ix/store` (Tier 0 RAM `DashMap` ~50 ns; Tier 1 Warm 8-byte-aligned `mmap` `.ixs`/`.ixsp` ~200 ns; Tier 2 Cold per-entry `zstd` ~2-5 µs; Tier 3 256-shard atomic loose landing zone). [IxStore][store]

### Explicit two-speed verification loop

ZK proving latency must never sit on a developer's edit loop. IxDE separates interactive checking from transferable global certification:

1. **Speed 1: Interactive CPU fast path (ms to s, local or cluster CPU pool):** Parallel `Lane` workers elaborate changed SCCs to `Ixon v5` and run the standalone Mathlib-free certified byte-stream kernel `IxCK` (Aczel `VSet` + ω Grothendieck universes, strictly on standard axioms; checks 100% of safe Mathlib in ~6 minutes on 32 cores). Bound environments emit an **`IXHC` v1** host admission receipt, and the UI immediately shows **`checked locally`** (or `checked on cluster-cpu`), explicitly scoped to the local/cluster TCB.
2. **Speed 2: Async GPU certification path (trustless global cache):** Triggered asynchronously on idle, `:certify`, checkpoint, or `:invite`: `ix shard` partitions uncertified cones into RAM-budgeted `.ixes` manifests, checks the content-addressed `formal-shard-proofs` index (`--skip-proven`) and peer caches (reusing proofs across renames and Lean `v4.29-v4.36` minor versions via 108-role schematic `ClaimContext` bindings), proves only uncached delta shards on cluster GPUs via `IxVM` + 19-shape `ix_aggr` + 4-hop shrinker into a transparent **`< 500 kB` `IXSTARK6` zkSTARK**, and optionally emits proof-carrying `.ix.cert` x86-64 ELFs via `IxCC`. Any machine worldwide verifies the artifact in milliseconds (including via the self-compiled zero-`libc` `OuterCompiled` STARK verifier), upgrading the UI badge to **`typing proof verified`** (displaying verifier config, role binding, axiom policy, and any outstanding assumption roots). [IxVM claim definitions][claims]

*Honest v0.5 security and compiler boundaries:* Production Ix 0.5 `IXSTARK6` proofs deliver ~128-bit classical byte-ROM (`124 b` outer compiled / `127.71 b` BLAKE3 ceiling) and ~61.7-64-bit ideal-sponge standard-QRO post-quantum soundness; `< 100 kB` proofs at ~128-bit QROM (`Akita` lattice PCS + `BLAKE2b-512`) are planned for Ix 1.0. Likewise, `IxCC` v0.5 currently enforces `maxRecords = 16,384`, `maxBlobs = 16,384`, and `maxTotalBytes = 16 MiB` over pure monomorphic scalar, bignat, and unboxed-array programs (no general OS `IO`, sockets, or threads), while host `ixcc`/`verify-exe` binaries still run on Lean's runtime.

```mermaid
flowchart LR
    Edit["REPL or AgentM Edit"] --> Front["Ix.Frontend (pure SCC) or Lean 4 Ingress"]
    Front --> Merge["IxVCS 3-Way Semantic Merge + Ixon v5"]
    Merge --> Fast["Speed 1 (CPU, ms-s): Parallel Lane + IxCK"]
    Fast --> Store["4-Tier IxStore + refs/ix/store/objects"]
    Store --> Badge1["UI: checked locally (IXHC receipt)"]
    Store -.->|"async idle / :certify / :invite"| Shard["ix shard + formal-shard-proofs Cache"]
    Shard -->|"uncached delta shards only"| GPU["Speed 2 (Cluster GPU): IxVM + 19-Shape ix_aggr"]
    GPU --> Cert["Sub-500 kB IXSTARK6 + .ix.cert ELF"]
    Cert --> Badge2["UI: typing proof verified (ms worldwide)"]
```

## 5. Cluster job mobility, lid-close continuity, and post-quantum P2P (`Leto`)

Running multi-agent Lean builds or GPU provers directly on a laptop exhausts RAM and battery, dies on lid close, and tempts teams into ad-hoc SSH worktrees that duplicate gigabytes of build outputs across remote hosts. IxDE eliminates both failures by separating the **control plane** from the **compute plane** over one unified post-quantum P2P transport.

### Thin laptop UI, detachable cluster daemons, and lid-close continuity

- **Developer laptop (thin client):** Runs only the TUI REPL, local Verso HTTP server, local `IxStore` cache, and lightweight `(job_id, last_seq)` event cursors (plus an optional local daemon for offline work). It holds zero authoritative state for remote jobs.
- **Cluster compute nodes (`ixde-node` on AWS EC2 CPU/GPU hosts or office workstations):** Each daemon maintains a bare SHA-256 Git repository and one shared deduplicated 4-tier `IxStore` (no duplicated worktrees or fragile `git` alternates), advertises a signed **Typed Capability Descriptor** (architecture, cores, RAM, GPU VRAM, `ixck-cpu`/`ixvm-gpu`/`ixos-ring0-sip`, headless agent slots, sandbox profile), and exports active-job leases so cloud idle-shutdown timers never kill a box mid-swarm or mid-proof.
- **Content-addressed `JobDescriptor` and live `:migrate`:** Every swarm, build, check, compile, prove, or test batch is an immutable `JobDescriptor` (`job_id`, `kind`, `workspace_rev`, `input_roots`, `capability_budget`, `placement`, `checkpoint_cursor`). Users configure routing once (`:cluster policy build=aws-cpu prove=aws-gpu agents=aws-cpu repl=local`), pin runs (`:run --on aws-gpu`), or migrate active jobs (`:migrate <job> aws-gpu`) in four deterministic steps: (1) pause at the next step, declaration SCC, test item, or `.ixes` shard boundary; (2) flush the append-only event log and new objects to `IxStore`; (3) sync only missing BLAKE3 delta objects to the target node; (4) resume from `checkpoint_cursor` (`--skip-proven` skips finished shards). Because migration operates at deterministic checkpoint boundaries rather than kernel-level CRIU memory dumps, it works cleanly across architectures (Apple Silicon laptop to x86-64 Linux AWS GPU box) and survives crashes.
- **Close-the-laptop continuity:** Remote daemons commit typed events (`AgentTurn`, `LaneRevision`, `DeclChecked`, `ShardProved`, `VersoReportUpdated`, `MergeProposalReady`) durably to `refs/ix/*`. Closing the lid or changing networks drops only the UI stream; builds, tests, proofs, and swarms keep running uninterrupted. Reopening reconnects automatically, sends `Resume(job_id, last_seq)`, pulls only missed events and delta objects, updates the live Verso browser view, and restores the REPL prompt.

### Reconciling the `Iroh` prototype with post-quantum `Leto`

Ix currently ships a small Rust P2P transfer prototype (`crates/ffi/src/iroh.rs`, classical Ed25519 identity + `bincode` `Put`/`Get` over n0 relays) that proves the content-addressed transfer UX. However, stock Iroh 1.6 hardcodes classical Ed25519 across five wire boundaries (TLS SPKI, relay `ClientAuth`, relay `KeyCache`, pkarr/BEP44 DHT packets, and tickets) and depends on WebPKI, X.509, HTTP/WebSockets, and undocumented Rust-only QUIC extensions. Re-implementing full stock Iroh 1.6 wire parity in Lean would cost ~50-65k LOC and 15k-40k constants (exceeding `IxCC`'s `16,384`-constant limit) while still shipping classical keys and zero chunked Bao streaming. [Iroh connections][iroh] · [Ix transfer protocol][ix-iroh]

IxDE therefore adopts **`Leto`**, a clean-slate post-quantum P2P library that keeps Iroh's architectural strengths (dial-by-32-byte-ID, multiplexed UDP streams, connection migration, relay-assisted NAT traversal, and `BLAKE3`/Bao `16 KiB` verified streaming) without classical wire debt:

- **Five PQ primitives, zero classical crypto:** `BLAKE3` (with `BLAKE2b-512` agility), `ChaCha20-Poly1305`, `Keccak/SHAKE`, `ML-KEM-768/1024` via 1-RTT `KEMTLS` / `KEMTLS-PDK` with cached offline `SLH-DSA` static-KEM delegation certs (zero online handshake signatures), and `SLH-DSA-SHAKE-128s/f` for 32-byte `LetoId` roots and capability tickets. Canonical `IxON` framing and pure-UDP PQ relays keep the sans-IO Lean core to ~8-14k LOC (`< 10k` constants, fitting `IxCC` and eventually `IxOS`). If public self-authenticating blobs ever need legacy HTTPS or stock-Iroh distribution, an optional quarantined edge gateway sits strictly outside the trusted core.
- **Staged `PeerTransport` swap:** IxDE abstracts networking behind a narrow `PeerTransport` interface, validating UX today on the shipped `Iroh` dev prototype (marked classical/dev-only), moving to `Leto` Shell A (pure sans-IO Lean over a minimal `leanc`/C UDP shim, 100% PQ), and then to `Leto` Shell B (certified zero-`libc` `IxCC` ELF64).

### One transport for team swarms and compute clusters

Four canonical `IxON`-framed ALPNs (`ixde/swarm/1`, `ixde/cluster/1`, `ixde/bao/1`, `ixde/git-pack/1`) unify both workflows over the exact same `Leto` endpoint:

1. **Multiplayer team swarms (`Watch`, `Open in REPL`, `Propose`):** `:invite` previews the exact transitive `Ixon` dependency closure before signing a recipient-bound `SLH-DSA` `SwarmTicket` (embedding the inviter's cached `ML-KEM` delegation cert for 1-RTT dial). Private dependencies can be withheld by sharing only the interface and `CheckEnv` proof; private chats, credentials, and unselected sessions are rejected fail-closed even if requested by digest. With **Watch**, Mira observes live activity and Verso docs under **Peers** and clicks **Open in REPL** to fetch missing objects via `16 KiB` Bao streaming (verifying every chunk against its BLAKE3 root) and evaluate expressions locally. With **Propose**, she forks onto her own lane, runs her own swarm strictly on her budget, and sends back a candidate revision and checks. Revocation blocks all future streams and admissions; material already delivered remains in the peer's cache.
2. **Personal and team compute clusters:** Pairing a laptop with AWS EC2 or workstation `ixde-node` daemons requires only pinning their 32-byte `LetoId`s (`:cluster add aws-gpu <ticket>`). Direct 1-RTT `KEMTLS-PDK` UDP with hole-punching and pure-UDP PQ relay fallback replaces SSH tunnels, VPNs, static IPs, and brittle tmux sessions.

```mermaid
flowchart LR
    subgraph Laptop["Developer Laptop (Thin UI)"]
        REPL["ghci-style TUI REPL"]
        Web["Local Verso + SubVerso HTTP Server"]
        RepoL["SHA-256 Git (refs/ix/*) + Local IxStore"]
        LetoL["Leto PQ Endpoint (LetoId)"]
        REPL --- RepoL
        Web --- RepoL
        RepoL --- LetoL
    end

    Relay["Pure-UDP PQ Relay (Availability Only)"]

    subgraph Cluster["AWS / Team Cluster (ixde-node)"]
        LetoC["Leto PQ Endpoint"]
        Daemon["Job Daemon + Event Log (Lid-Close Resilient)"]
        Workers["AgentM Swarms + Parallel Lane/IxCK + GPU IxVM + Opt. IxOS"]
        RepoC["Bare SHA-256 Git + Shared 4-Tier IxStore"]
        LetoC --- Daemon
        Daemon --- Workers
        Workers --- RepoC
    end

    subgraph Peer["Coworker Mira's IxDE"]
        LetoM["Leto PQ Endpoint"]
        MiraUI["Mira's REPL + Local Verso + Own Swarm"]
        LetoM --- MiraUI
    end

    LetoL <-->|"1-RTT KEMTLS-PDK: ixde/cluster + ixde/bao"| LetoC
    LetoL <-->|"SLH-DSA SwarmTicket: Watch / Open in REPL / Propose"| LetoM
    LetoL -.->|"NAT punch / fallback"| Relay
    LetoC -.->|"NAT punch / fallback"| Relay
    LetoM -.->|"NAT punch / fallback"| Relay
```

## 6. Optional certified Linux Ring-0 runner (`IxOS`) and benchmark design

As an optional compute-plane backend on Linux/NixOS cluster hosts, **Run tests** can submit batches of pure, certified `IxCC` targets to a software-isolated process (SIP) runner inside a common Ring-0 address space. Each test receives its own stack, writable memory, and fuel budget; the monitor can reuse an admitted image across instances and reclaim a failed or stopped instance independently. Running tests stay bound to their exact revision while agents edit definitions, and bounded scalar REPL evaluations can use the same interface. Agent tools, chat, networking, elaboration, Verso rendering, and proof generation stay permanently in userspace.

Singularity's 2005 prototype placed the kernel and SIPs in one virtual address space with exclusive private heaps, zero-copy typed ownership-transfer channels, and same-privilege versioned kernel ABIs. IxDE starts with scalar arguments and results passed by value (deferring buffer-transfer ownership across completion and cancellation), while Linux retains its normal page protections throughout. [Singularity overview, §§3.2-3.5][sing-overview] · [Linux kernel self-protection][linux-protect]

### Honest shipped proof scope vs. remaining Linux gaps

`Ring0Sip.verifyBytes` composes role-bound kernel admission, `CompileClaim` verification, and executable canonical-layout checks over opcode tables verified free of privileged/system instructions and indirect branches (direct PC-relative jumps/calls and `ret` only). Two theorems are mechanized today in `IxCC/Ring0/Proof.lean`:

- **Single-call frame (`admittedRing0Sip_call_frame`):** For any covered, source-safe entry with word-sized inputs, `cx_init` and the root call run without byte-machine fault at every modeled clock (no `.ok` premise) and preserve every byte outside the SIP's writable region.
- **Two-SIP frame (`admittedRing0Sip_multi_sip_frame`):** Preserves the peer SIP's region, `.text`, and designated kernel region across disjoint, successfully returning (`.ok`) session fragments. [Ring0 admission and model assumptions][admit] · [Single-call and two-SIP theorems][frame]

No Linux kernel module or in-kernel verifier is shipped yet. Current `Driver.CanonicalOk` places text, stack, data, and return address in the lower 47-bit range, whereas Linux maps kernel modules in the upper half. Bringing the runner to Linux requires an upper-half layout and calling-convention proof, binding admission to the exact immutable bytes executed, confining reads as well as writes, initializing and reclaiming disjoint memory, and enforcing stack and work limits on physical hardware through interrupts, cancellation, and fuel exhaustion (beyond the byte model's abstract clock and hardware assumptions such as `CR0.WP` and Spectre mitigations). [Driver contract][driver] · [Linux x86-64 memory map][linux-map] · [IxOS monitor roadmap][ixos]

The first NixOS VM experiment targets pure scalar tests with established input and resource bounds. A local broker submits batches by artifact digest, entry, arguments, and limits; unsupported tests fall back automatically to userspace, invalid evidence rejects the job, and every result logs which backend ran. Host owners enable the backend reproducibly via one flake module:

```nix
# Inside nixosSystem, with ixde supplied as a flake input.
modules = [
  ixde.nixosModules.default
  { services.ixde.sip.enable = true; }
];
```

The NixOS module builds the kernel module against `config.boot.kernelPackages`, adds it to `boot.extraModulePackages`, and pins the broker to that kernel and verifier version, keeping ordinary developer laptops unaffected. [NixOS kernel module packaging][nixos]

### What would establish a 1.10-1.15× Linux `SIP-Page` gain

The relevant empirical precedent is Aiken et al.'s controlled Singularity study comparing unpaged single-space (`SIP-Phys`), paged single-space (`SIP-Page`), and separate hardware protection domains at Ring 0 (`HIP-R0`) and Ring 3 (`HIP-R3`). The closest analogue for a Linux kernel module is **`SIP-Page`**, because Linux keeps virtual address translation enabled; the monitor avoids creating and switching hardware protection domains across short isolated tests in a batch. [Deconstructing Process Isolation, §4 and Fig. 3][sing-configs] · [Linux kernel page tables][kernel-paging]

In Aiken et al., IPC-heavy **WebFiles** incurred nearly 6× as many TLB-refill L2 misses when moved to a separate Ring-0 domain; `HIP-R0` achieved roughly **`1.12×` throughput over `HIP-R3`**, and `HIP-R3` took **`25.1%` more cycles than `SIP-Page`** (~20% less time going the other way). Conversely, the compute-heavy **Bartok** compiler (little IPC) clustered around **`2.5%` more cycles than `SIP-Phys`** across paged modes (and GPU workloads gain ~0%). Short isolated Ix test batches and long single normalizations must therefore be benchmarked and reported separately. [Deconstructing Process Isolation, §4.3 and Fig. 5][sing-results]

The primary benchmark times a real test suite end-to-end from submission until every result is returned and every instance is reclaimed (including broker userspace-to-kernel round trips) across four isolation-, cancellation-, and reset-matched runners:

| Runner | What the comparison measures |
| --- | --- |
| A. Fresh Ring-3 process per test | Full cost of creating and tearing down a fresh hardware isolation domain per test. |
| B. Warm Ring-3 process per domain | Distinct domains kept alive across interleaved calls; A vs. B isolates setup amortization. |
| C. Warm Ring-3 SIPs in one userspace process | Same admission, private arenas, reset policy, and batch API in userspace; B vs. C isolates address-space sharing and TLB reuse. |
| D. Warm Ring-0 SIPs in one kernel address space | Same admitted batch including broker entry and return; C vs. D isolates the marginal effect of Ring-0 placement. |

The **`1.10-1.15×` throughput** target (about 9-13% less elapsed time on short isolated batches) reports two ratios: `T_process / T_ring0` (product gain over deployment baseline A or B) and `T_shared_ring3 / T_ring0` (marginal C vs. D gain, since a win on the first remains valuable even if C and D tie). At fixed total Ix work, compare many short word-returning evaluations against one long evaluation while varying active domains and working set; track instance setup/reclamation, request/reply latency, page allocation, bytes copied across boundaries, page-table memory, address-space switches, TLB refills, hardware page walks, faults, and syscalls (a permitted load can complete in hardware even when translation costs cycles); record CPU PCID and kernel PTI settings; hold CPU placement, page size, Ix roots, inputs, budgets, and batching constant; and report paired suite times, throughput, p95 latency, uncertainty, separate cold admission time, and userspace fallbacks. [Linux MMU and page faults][paging] · [Linux x86 TLB measurements][tlb-measure] · [Linux PTI and PCID][pti]

## 7. Dogfooding Ix 0.5 and shipped-vs.-proposed ledger

IxDE's requirements come directly from dogfooding AI + Lean swarms to build Ix 0.5. A core team of **4 engineers** driving AI and Lean swarms shipped:

- **`CertiFRI`:** `29,514+` kernel-checked theorems (`13,422` top-level declarations across `1,089` Lean files, `561,502` LOC), zero `sorry`, strictly on `[propext, Classical.choice, Quot.sound]`, zero `native_decide`, proving `127.71 b` classical byte-ROM and the first mechanized standard-QRO (`64.0 b` concrete / `~61.7 b` full-cap) soundness bounds.
- **`IxCC`, `Aiur`, and `IxVM`:** `1,278` production modules (`8,357` proof assertions, zero `sorry`), zero-`libc` x86-64 ELF64 + `Aiur` circuit compilation, self-compiled `OuterCompiled` STARK verifier, and single-source compiled `IxVM` (`>640×` proof LOC reduction from `486,727` hand-written LOC to `759` composition LOC over shared base).
- **`IxON v5`, `IxCK`, `Ix.Frontend`, and `IxVCS`:** `4.79×` smaller compressed bodies than `.olean`, Mathlib-free `IxCK` verifying 100% of safe Mathlib in `6m 6.7s` on 32 cores across Lean `v4.29-v4.36`, `19.6k` LOC pure total frontend (`6,615` constants, `bad = 0`), and `1.4k` LOC semantic merge.
- **`Ant.ix` (41 days):** `49,957` LOC Lean (`150` theorems, `72` audited footprints) + `211,048` LOC Rust (`20` crates), **10 reviewed self-development code landings** produced inside no-NIC MicroVMs (`SD4`, including a 3-item `flat-or-improving` cohort dropping wall time from `1003s` to `307s` and tokens from `516.7k` to `160.6k`), nested-KVM appliance tests (`SD5`), and byte-identical cold-reopen multi-child DID swarm execution (`SW4`).

Every pillar in this document addresses a concrete bottleneck hit during those builds: single-line `.olean` rebuilds burning `207-224s` and `13.4-15.0 GiB` RSS per worker; text-merge conflicts across parallel proof agents and silent `by rfl` regressions; unbounded token runs (`636k+` tokens) and ambient CLI credential hazards; terminal copy-paste rot and stripped Markdown review views; multi-worktree cloud disk duplication; and laptop RAM/battery exhaustion and lid-close disconnects.

### Shipped today vs. in progress / proposed

| Component | Status | Verified basis (shipped) / IxDE integration delta (proposed) |
| --- | --- | --- |
| **`IxON v5`, `IxCK`, `IxStore`, `Ix.Frontend`, `IxVCS`, `CertiFRI`, `IxCC`, `IxVM`** | **Shipped today** | Pure total frontend (`bad = 0`), `IxVCS` `mergeSource3`, 4-tier `IxStore`, `IxCK` + `IXHC` v1, `.ixes` sharding + `--skip-proven`, 19-shape `ix_aggr`, `<500 kB` `IXSTARK6`, `.ix.cert` (`16,384`/`16 MiB` pure subset). Clean-room v0.5 GPU manifest pins finalizing; `<100 kB` @ ~128b QROM (`Akita`) is Ix 1.0. |
| **`Ant.ix` (`AgentM`, `Grant`, `Meter`, `Turn`, `EffectProtocol`, `Supervisor`, MicroVMs, `gix` SHA-256 CAS, `antix-tui`/`antix-web`)** | **Shipped today** | `150` theorems (`72` audited), `59` closed console commands, `41` local web routes, `refs/antix/*` `2+2+60` BLAKE3 CAS, no-NIC MicroVM `provider_proxy` (`claude -p`, `codex exec`, Anthropic/OpenAI APIs), 10 live SD4 landings. AWS `c5.metal` image checked offline only. |
| **`Lane` multi-agent workbench** | **Shipped today** | 4,940 LOC Lean + 186 LOC Rust FFI: thin `.lane/server.sock` server, parallel workers, delegated tokens, CAS + 8-step rebase, journals, InfoTree queries, `prove-session`. Currently coupled to stock Lean 4.33.0 and serial `.olean` builds. |
| **`Verso` & `SubVerso` rendering** | **Shipped today** | Production Verso HTML slides/docs in `acc-presentations`; `Verso` + `SubVerso` pinned and compiled in `ix` benchmarks. |
| **P2P blob transfer (`crates/ffi/src/iroh.rs`)** | **Dev prototype shipped** | Store-backed BLAKE3-verified `Put`/`Get` over classical Ed25519 Iroh; validates transfer UX only. |
| **Unified `IxDE` REPL + live Verso/SubVerso browser server + L3/L4 `AgentM` + `agy -p` adapter** | **Proposed (`IxDE`)** | Unifies `Ix.Frontend`, `AgentM` L3/L4 execution, `agy -p`/multi-provider APIs, `antix-tui`, and live revision-checked Verso + SubVerso serving under `refs/ix/*` SHA-256 Git + `reftable`. |
| **`Lane`-over-Ix parallel builds + detachable cluster (`ixde-node`) + PQ `Leto` transport** | **Proposed (`IxDE`)** | Replaces file overlays and classical Iroh with declaration-SCC parallel builds, `JobDescriptor` step-boundary `:migrate`, lid-close cursor resume, and `Leto` (`KEMTLS` + `SLH-DSA` + `16 KiB` Bao) via staged `PeerTransport` swap. |
| **Optional Linux Ring-0 SIP runner (`IxOS`)** | **Model proofs shipped / runner proposed** | Lower-half `Ring0/Proof.lean` single-call and two-SIP frame theorems mechanized; upper-half Linux kernel module, read confinement, fuel interrupts, and `1.10-1.15×` `SIP-Page` 4-runner benchmark remain planned. |

The first product milestone is the `Retry.extra` session in §1 running across a thin laptop UI, a remote cloud CPU/GPU `ixde-node`, and a coworker's machine using the userspace test runner and `PeerTransport` abstraction. It succeeds when two `AgentM` workers finish across a laptop lid-close cycle, Verso reports render live without Markdown copy-pasting, and Mira joins midway to inspect the semantic conflict, evaluate in her REPL, and propose a verified fix. The Linux Ring-0 SIP experiment proceeds in parallel against that same test interface.

[ghci]: https://downloads.haskell.org/ghc/latest/docs/users_guide/ghci.html
[unison]: https://www.unison-lang.org/docs/the-big-idea/
[frontend]: https://github.com/argumentcomputer/ix/blob/7e2f2e778c201b0910f99dd2b12d1878cff7b396/Ix/Frontend.lean#L64
[merge]: https://github.com/argumentcomputer/ix/blob/7e2f2e778c201b0910f99dd2b12d1878cff7b396/Ix/Frontend/Merge.lean#L1250
[merge-test]: https://github.com/argumentcomputer/ix/blob/7e2f2e778c201b0910f99dd2b12d1878cff7b396/Tests/Ix/Frontend.lean#L944
[claims]: https://github.com/argumentcomputer/ix/blob/11423910013b239a304660d69dd22b410463e6b1/Ix/Claim.lean
[antix]: https://github.com/argumentcomputer/Ant.ix/blob/33ea5b9df72c2c2d5f79434cac790ed41ae8f141/README.md#L56
[swarm-run]: https://github.com/argumentcomputer/Ant.ix/blob/33ea5b9df72c2c2d5f79434cac790ed41ae8f141/docs/evidence-sw4-operator-swarm-2026-08-27.md
[lane]: https://github.com/argumentcomputer/lane/blob/0df4612428a5038c16cdfdd77e7f25baeb01392e/docs/internals.md
[iroh]: https://docs.iroh.computer/
[ix-iroh]: https://github.com/argumentcomputer/ix/blob/7e2f2e778c201b0910f99dd2b12d1878cff7b396/crates/ffi/src/iroh.rs#L9
[store]: https://github.com/argumentcomputer/ix/blob/7e2f2e778c201b0910f99dd2b12d1878cff7b396/crates/common/src/store.rs
[admit]: https://github.com/argumentcomputer/ix/blob/11423910013b239a304660d69dd22b410463e6b1/IxCC/IxCC/Ring0.lean#L41
[frame]: https://github.com/argumentcomputer/ix/blob/11423910013b239a304660d69dd22b410463e6b1/IxCC/IxCC/Ring0/Proof.lean#L1575
[driver]: https://github.com/argumentcomputer/ix/blob/11423910013b239a304660d69dd22b410463e6b1/IxCC/IxCC/X86/Driver.lean#L141
[ixos]: https://github.com/argumentcomputer/ix/blob/11423910013b239a304660d69dd22b410463e6b1/IxCC/docs/roadmap.md#L1482
[sing-overview]: https://www.microsoft.com/en-us/research/wp-content/uploads/2005/10/tr-2005-135.pdf#page=8
[sing-configs]: https://research.cs.wisc.edu/areas/os/Seminar/schedules/papers/Deconstructing_Process_Isolation_final.pdf#page=6
[sing-results]: https://research.cs.wisc.edu/areas/os/Seminar/schedules/papers/Deconstructing_Process_Isolation_final.pdf#page=8
[linux-map]: https://docs.kernel.org/arch/x86/x86_64/mm.html
[linux-protect]: https://docs.kernel.org/security/self-protection.html
[paging]: https://docs.kernel.org/mm/page_tables.html#mmu-tlb-and-page-faults
[kernel-paging]: https://docs.kernel.org/mm/kernel-page-tables.html
[pti]: https://docs.kernel.org/arch/x86/pti.html
[tlb-measure]: https://docs.kernel.org/arch/x86/tlb.html
[nixos]: https://wiki.nixos.org/wiki/Linux_Kernel
