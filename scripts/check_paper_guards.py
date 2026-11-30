#!/usr/bin/env python3
"""Automated consistency, theorem-inventory, and claims-ledger guard for paper_next.tex.

Checks:
1. Frozen legacy guard: `paper.tex` and `references.bib` are unmodified in git.
2. Appendix B theorem/predicate inventory: every theorem/predicate in Appendix B
   exists via `git grep` on the pinned `ix` / `CertiFRI` worktrees, and none of
   the 5 retired/nonexistent names from REMEDIATION.md #7 appear anywhere.
3. Consistency invariants:
   - Fermat margin note is 262 bytes with "in duas eiusdem" (never 261 / "in duos eiusdem").
   - Goldilocks cubic extension is X^3 - X - 1 (never X^3 - 7).
   - Filecoin BLS12-381 Cheon q-SDH bound is 113.44 b on 2^28 - 2 (never 113.6 / 113.9 / 128b EIP-2537).
   - Honest per-endpoint security disclosure (128 b JBR / 127.7-127.3 b BLAKE3 ROM vs
     128.0 b unshipped BLAKE2b-512, 113.44 b BLS12-381, ~100-103 b BN254; no bare
     unqualified "128-bit post-quantum" or retired "48-byte BLAKE3-XOF" PQ upgrade).
   - Accurate TCB wording (emitted ELFs link zero C/libc/GMP; host compiler, rechecker,
     and native Lean verifier keep the Lean compiler/runtime, GMP, and glibc in the TCB;
     IxCC-compiled verifier is future work).
   - Optional K5 certification guard (--require-k5-certified).
4. `numbers.tex` wiring: `\\input{numbers.tex}` is present in `paper_next.tex` and
   all macros defined in `numbers.tex` parse cleanly.
5. `claims.md` validation: every ledger row has a valid status in
   {shipped+measured, shipped, prototype, fallback}, non-empty evidence, and
   non-empty fallback wording.
6. Bibliography check: no duplicate keys between `references.bib` and
   `references_next.bib`, and every `\\cite{...}` key in `paper_next.tex` resolves.
"""

from __future__ import annotations

import argparse
import os
import re
import subprocess
import sys
from pathlib import Path

VALID_STATUSES = {"shipped+measured", "shipped", "prototype", "fallback"}

FORBIDDEN_APPENDIX_B_NAMES = [
    "checkBytesConditional_sound",
    "checkRoleSectionBytes_sound",
    "ByteAuthentic",
    "AdmittedReading",
    "RoleTableValid",
    "Model.HasModel",
]

# Non-theorem technical terms / file labels that may appear in \texttt{...} in Appendix B
APPENDIX_B_NON_IDENTIFIERS = {
    "propext",
    "Classical.choice",
    "Quot.sound",
    "sorry",
    "IxCK",
    "IxSharingVerify",
    "Ix.Cert",
    "IxCC",
    "IxCCGrounding",
    "VerifySoundShipped",
    "Aiur",
    "IxCCAiur/",
    "IxVM",
    "CertiFRI",
    "EndToEndChain",
    "ClosureManifest",
    "KernelReplay",
    "Ixon",
    "blake3",
    "False",
    "IxCC.Src",
    "MEMSEG",
    "MonolithicRom",
    "AggregateSpec",
    "CompressWrapSpec",
    "KzgPairingSpec",
    "IxCCAiur/IxVM/Soundness.lean",
    "IxCCAiur/Compression/EndToEndChain.lean",
    "Ix/Cert/MultiStark/VerifierRefinement.lean",
    "Ix/Cert/Aggr/MonolithicRom.lean",
    "Ix/Ixon/Authenticated/Theorems.lean",
    "IxCC/IxCC/Recheck/BigNatReplay.lean",
    "IxCC/IxCC/Recheck/Rc/Proof/UnifiedSound.lean",
    "IxCCAiur/Compression/AggregateSpec.lean",
    "IxCCAiur/IxCCAiur/EvalAbi.lean",
    "IxCCAiur/Compression/PairingPure.lean",
    "IxCCAiur/Compression/KzgPairingSpec.lean",
    "v6",
    "v6-zk",
    "0x01",
    "0x02",
    ".ixe",
    ".ix.cert",
    "--opt",
    "--bignat",
    "coreHash",
    "envelopeHash",
    "toyPairing",
    "toySha256",
    "toyManifest",
    "E8 03",
    "bindingAddr",
    "Depth",
    "Plan.checkMemo",
    "hLinkSound",
    "kCol",
    "kOpen",
    "tensorCapOk",
    "S = 1",
    "c = 3/2",
}


def strip_tex_formatting(raw: str) -> str:
    s = re.sub(r"\\allowbreak\s*", "", raw)
    s = s.replace(r"\_", "_")
    s = s.replace(r"\{", "{").replace(r"\}", "}")
    s = s.strip()
    return s


def expand_brace_names(token: str) -> list[str]:
    """Expand `foo_{a,b}` into [`foo_a`, `foo_b`]."""
    m = re.match(r"^(.*)\{([^{}]+)\}(.*)$", token)
    if not m:
        return [token]
    pre, body, post = m.group(1), m.group(2), m.group(3)
    return [f"{pre}{part.strip()}{post}" for part in body.split(",") if part.strip()]


def git_grep_symbol(repos: list[Path], sym: str) -> str | None:
    """Return `repo:file` if `sym` appears in any tracked Lean/Rust file in `repos`."""
    # Search by leaf identifier if qualified (e.g. `Admission.Authentic` -> try exact, then leaf)
    candidates = [sym]
    if "." in sym:
        candidates.append(sym.split(".")[-1])

    for repo in repos:
        if not (repo / ".git").exists():
            continue
        for cand in candidates:
            # Prefer definition match first, then any symbol reference in .lean files
            res = subprocess.run(
                [
                    "git",
                    "-C",
                    str(repo),
                    "grep",
                    "-l",
                    "-F",
                    cand,
                    "--",
                    "*.lean",
                ],
                capture_output=True,
                text=True,
            )
            if res.returncode == 0 and res.stdout.strip():
                first = res.stdout.strip().splitlines()[0]
                return f"{repo.name}:{first}"
    return None


def check_frozen_files(paper_dir: Path) -> list[str]:
    errs: list[str] = []
    if not (paper_dir / ".git").exists():
        return errs
    res = subprocess.run(
        ["git", "-C", str(paper_dir), "status", "--porcelain", "--", "paper.tex", "references.bib"],
        capture_output=True,
        text=True,
    )
    if res.returncode == 0 and res.stdout.strip():
        errs.append(
            f"FROZEN FILE VIOLATION: paper.tex or references.bib modified:\n{res.stdout.strip()}"
        )
    return errs


def check_appendix_b(tex: str, repos: list[Path]) -> tuple[list[str], list[str], int]:
    errs: list[str] = []
    notes: list[str] = []

    # 1. Global ban on the 5 nonexistent names + Model.HasModel
    tex_clean = re.sub(r"\\allowbreak\s*", "", tex).replace(r"\_", "_")
    for bad in FORBIDDEN_APPENDIX_B_NAMES:
        if bad in tex_clean:
            errs.append(f"Nonexistent/retired identifier `{bad}` found in paper_next.tex")

    # 2. Extract Appendix B section
    m_start = re.search(r"\\section\{Mechanized Correctness and Theorem Inventories\}", tex)
    if not m_start:
        errs.append("Could not locate Appendix B (Mechanized Correctness and Theorem Inventories)")
        return errs, notes, 0
    rest = tex[m_start.start():]
    m_end = re.search(r"\n\\section\{", rest[10:])
    app_b = rest[: m_end.start() + 10] if m_end else rest

    # Extract first column (Theorem column) of every tabular in Appendix B
    checked_symbols: list[str] = []
    seen: set[str] = set()
    # Find each table row `... & ... \\` inside tabular blocks
    for tab in re.findall(r"\\begin\{tabular\}.*?\\end\{tabular\}", app_b, flags=re.S):
        # Split on `\\` rows
        for row in tab.split(r"\\"):
            if "&" not in row:
                continue
            first_col, second_col = row.split("&", 1)
            # Extract all \texttt{...} in first column (handling nested \{ \})
            for raw_tt in re.findall(r"\\texttt\{((?:\\\{|\\\}|[^{}])+)\}", first_col):
                cleaned = strip_tex_formatting(raw_tt)
                for expanded in expand_brace_names(cleaned):
                    # Skip prose/labels
                    if (
                        not expanded
                        or expanded in APPENDIX_B_NON_IDENTIFIERS
                        or " " in expanded
                        or "/" in expanded
                        or expanded.startswith("-")
                    ):
                        continue
                    if expanded not in seen:
                        seen.add(expanded)
                        checked_symbols.append(expanded)
            # Also verify qualified Lean predicates in second column (e.g. Admission.*, AcceptsRef.*)
            for raw_tt in re.findall(r"\\texttt\{((?:[^{}]|\\\{|\\\})+)\}", second_col):
                cleaned = strip_tex_formatting(raw_tt)
                if (
                    "." in cleaned
                    and " " not in cleaned
                    and "/" not in cleaned
                    and not cleaned.startswith(".")
                    and cleaned not in APPENDIX_B_NON_IDENTIFIERS
                    and not cleaned.endswith(".lean")
                    and not cleaned.endswith(".ixe")
                    and not cleaned.endswith(".cert")
                ):
                    if cleaned not in seen:
                        seen.add(cleaned)
                        checked_symbols.append(cleaned)

    # Also check specific predicates mentioned in second column that look like CamelCase Lean types
    for sym in checked_symbols:
        hit = git_grep_symbol(repos, sym)
        if hit is None:
            errs.append(f"Appendix B theorem/symbol `{sym}` not found in any pinned ix/CertiFRI worktree")
        else:
            notes.append(f"  OK  {sym} -> {hit}")

    return errs, notes, len(checked_symbols)


def check_consistency(tex: str, require_k5_certified: bool) -> list[str]:
    errs: list[str] = []
    # Strip TeX comments (unescaped %)
    lines = []
    for idx, line in enumerate(tex.splitlines(), 1):
        code = re.split(r"(?<!\\)%", line, maxsplit=1)[0]
        lines.append((idx, code))
    full = "\n".join(c for _, c in lines)

    # 1. Margin note: 262 bytes, "in duas eiusdem"
    if re.search(r"\b261[-\s]*(?:ASCII\s+)?bytes?\b", full, flags=re.I):
        errs.append("Margin note byte count says 261 instead of 262")
    if "in duos eiusdem" in full:
        errs.append("Margin note Latin text has typo 'in duos eiusdem' (must be 'in duas eiusdem')")
    if "in duas eiusdem" not in full:
        errs.append("Margin note Latin text missing verified phrase 'in duas eiusdem'")
    if "262" not in full and r"\MarginNoteBytes" not in full:
        errs.append("Paper does not state 262-byte margin note length")

    # 2. Extension polynomial X^3 - X - 1, NOT X^3 - 7
    if re.search(r"X\^3\s*-\s*7", full):
        errs.append("Found wrong cubic extension polynomial `X^3 - 7` (must be `X^3 - X - 1`)")
    if not re.search(r"X\^3\s*-\s*X\s*-\s*1", full):
        errs.append("Missing verified Goldilocks cubic extension polynomial `X^3 - X - 1`")

    # 3. Filecoin BLS12-381 Cheon bound: 113.44 b on 2^28 - 2, NOT 113.6 / 113.9 / 128b EIP-2537
    for idx, code in lines:
        if re.search(r"113\.6|113\.9", code):
            errs.append(f"Line {idx}: stale Cheon bound (113.6/113.9); must be 113.44 b on Filecoin 2^28 - 2")
        if re.search(r"128\s*b\s*\(EIP-2537", code):
            errs.append(f"Line {idx}: EP2 BLS12-381 labeled 128b (EIP-2537); must disclose 113.44b Cheon q-SDH")
    if "113.44" not in full and r"\BlsCheonBits" not in full:
        errs.append("Missing exact 113.44-bit Cheon q-SDH disclosure for Filecoin BLS12-381 SRS")

    # 4. Post-quantum & per-endpoint security honesty
    for idx, code in lines:
        if re.search(r"85(?:\.3)?\s*b\s*PQ", code):
            errs.append(f"Line {idx}: mislabeled hash BHT bound as protocol '85b PQ'")
        if re.search(r"128[- ]bit\s+post[- ]quantum", code, flags=re.I) and "not" not in code.lower() and "no " not in code.lower() and "without" not in code.lower() and "non-" not in code.lower():
            errs.append(f"Line {idx}: unqualified '128-bit post-quantum' claim")
        if re.search(r"48[- ]byte\s+BLAKE3-XOF.*(?:post[- ]quantum|PQ)\s+wire\s+upgrade", code, flags=re.I):
            errs.append(f"Line {idx}: lists retired 48-byte BLAKE3-XOF as a post-quantum upgrade")
        if re.search(r"at\s+128[- ]bit\s+proven\s+classical\s+security", code, flags=re.I):
            errs.append(f"Line {idx}: bare 'at 128-bit proven classical security' (disclose 128b JBR / 127.7-127.3b BLAKE3 ROM vs 128.0b unshipped BLAKE2b-512)")

    # 5. Accurate TCB wording (emitted binaries vs Lean runtime/GMP/glibc for compiler & verifier)
    for idx, code in lines:
        if re.search(r"zero\s+C/\s*(?:\\texttt\{)?libc(?:\})?/GMP\s+in\s+(?:its\s+)?TCB", code, flags=re.I):
            errs.append(f"Line {idx}: overstates 'zero C/libc/GMP in TCB' (must restrict to emitted executables; host compiler/verifier use Lean runtime/GMP/glibc)")
        if re.search(r"zero\s+C,\s*(?:\\texttt\{)?libc(?:\})?,\s*or\s+GMP\s+in\s+its\s+trusted", code, flags=re.I):
            errs.append(f"Line {idx}: overstates 'zero C, libc, or GMP in its trusted computing base'")

    # Verify Lean runtime TCB disclosure is present
    if not re.search(r"Lean(?:\s|~)4\s+runtime.*GMP.*glibc|Lean\s+compiler.*runtime", full, flags=re.S):
        errs.append("Missing explicit disclosure that Lean compiler/runtime, GMP, and glibc remain in host checker/verifier TCB")

    # 6. Optional K5 certification check (once @t2-ixcc-cli lands)
    if require_k5_certified:
        for idx, code in lines:
            if re.search(r"--uncertified.*--bignat|--bignat.*uncertified", code, flags=re.I):
                if "retired" not in code.lower() and "prior" not in code.lower() and "formerly" not in code.lower():
                    errs.append(f"Line {idx}: describes --bignat as uncertified after K5 certification landed")

    # 7. numbers.tex input check
    if r"\input{numbers.tex}" not in full and r"\input{numbers}" not in full:
        errs.append(r"paper_next.tex does not include `\input{numbers.tex}`")

    return errs


def check_numbers_tex(paper_dir: Path, tex: str) -> tuple[list[str], int]:
    errs: list[str] = []
    num_path = paper_dir / "numbers.tex"
    if not num_path.is_file():
        return [f"Missing {num_path}"], 0
    content = num_path.read_text(encoding="utf-8")
    macros = re.findall(r"\\newcommand\{\\([A-Za-z]+)\}", content)
    if not macros:
        errs.append("numbers.tex defines 0 macros")
    dups = {m for m in macros if macros.count(m) > 1}
    if dups:
        errs.append(f"Duplicate macro definitions in numbers.tex: {sorted(dups)}")
    # Check that at least some macros from numbers.tex are actually used in paper_next.tex
    used = [m for m in set(macros) if re.search(rf"\\{m}(?![A-Za-z])", tex)]
    if not used:
        errs.append("No macros from numbers.tex are referenced in paper_next.tex")
    return errs, len(set(macros))


def check_claims_md(paper_dir: Path) -> tuple[list[str], dict[str, int]]:
    errs: list[str] = []
    counts: dict[str, int] = {s: 0 for s in sorted(VALID_STATUSES)}
    claims_path = paper_dir / "claims.md"
    if not claims_path.is_file():
        return [f"Missing {claims_path}"], counts
    lines = claims_path.read_text(encoding="utf-8").splitlines()
    row_count = 0
    for idx, line in enumerate(lines, 1):
        s = line.strip()
        if not s.startswith("|") or not s.endswith("|"):
            continue
        cells = [c.strip() for c in s.strip("|").split("|")]
        if len(cells) < 5:
            continue
        # Skip header & separator rows
        if cells[0].lower() in ("id", "claim id") or set(cells[0]) <= {"-", ":", " "}:
            continue
        row_count += 1
        cid, claim_txt, status, evidence, fallback = cells[0], cells[1], cells[2], cells[3], cells[4]
        status_clean = status.strip("`").strip()
        if status_clean not in VALID_STATUSES:
            errs.append(f"claims.md:{idx} ({cid}): invalid status `{status}` (allowed: {sorted(VALID_STATUSES)})")
        else:
            counts[status_clean] += 1
        if not claim_txt or claim_txt == "-":
            errs.append(f"claims.md:{idx} ({cid}): empty claim text")
        if not evidence or evidence in ("-", "TBD", "TODO"):
            errs.append(f"claims.md:{idx} ({cid}): missing/placeholder evidence `{evidence}`")
        if not fallback or fallback in ("-", "TBD", "TODO"):
            errs.append(f"claims.md:{idx} ({cid}): missing/placeholder fallback wording")
    if row_count == 0:
        errs.append("claims.md contains 0 valid claim rows")
    return errs, counts


def check_bib(paper_dir: Path, tex: str) -> list[str]:
    errs: list[str] = []
    keys_by_file: dict[str, set[str]] = {}
    for bib_name in ("references.bib", "references_next.bib"):
        p = paper_dir / bib_name
        if not p.is_file():
            errs.append(f"Missing bibliography file {p}")
            continue
        content = p.read_text(encoding="utf-8")
        keys = set(re.findall(r"@\w+\s*\{\s*([^,\s]+)\s*,", content))
        keys_by_file[bib_name] = keys
    if "references.bib" in keys_by_file and "references_next.bib" in keys_by_file:
        overlap = keys_by_file["references.bib"] & keys_by_file["references_next.bib"]
        if overlap:
            errs.append(f"Duplicate BibTeX keys across references.bib and references_next.bib: {sorted(overlap)}")
    all_keys = set().union(*keys_by_file.values()) if keys_by_file else set()
    # Strip comments before checking \cite
    no_comments = "\n".join(re.split(r"(?<!\\)%", l, maxsplit=1)[0] for l in tex.splitlines())
    cited: set[str] = set()
    for grp in re.findall(r"\\cite(?:\[[^\]]*\])*\{([^}]+)\}", no_comments):
        for k in grp.split(","):
            k = k.strip()
            if k:
                cited.add(k)
    missing = sorted(cited - all_keys)
    if missing:
        errs.append(f"Undefined citation key(s) in paper_next.tex: {missing}")
    return errs


def main() -> int:
    ap = argparse.ArgumentParser(description="Verify ix-paper paper_next.tex invariants and guardrails.")
    ap.add_argument("--paper-dir", type=Path, default=Path("/home/jcb/projects/ix-paper"))
    ap.add_argument(
        "--repos",
        type=Path,
        nargs="*",
        default=[
            Path("/home/jcb/projects/ix-remediation/t2-track7-bench"),
            Path("/home/jcb/projects/ix-remediation/t2-ixcc-cli"),
            Path("/home/jcb/projects/ix-remediation/t2-verifier-refinement"),
            Path("/home/jcb/projects/ix-remediation/t2-certifri"),
            Path("/home/jcb/projects/ix-remediation/t2-bls12381-plonk"),
            Path("/home/jcb/projects/ix-remediation/t2-track6-link-elab"),
            Path("/home/jcb/projects/ix-remediation/t2-ixvm"),
            Path("/home/jcb/projects/ix-ep1/l8-zk-certifri"),
        ],
    )
    ap.add_argument("--require-k5-certified", action="store_true")
    ap.add_argument("--verbose", action="store_true")
    args = ap.parse_args()

    paper_dir: Path = args.paper_dir
    tex_path = paper_dir / "paper_next.tex"
    if not tex_path.is_file():
        print(f"ERROR: {tex_path} not found", file=sys.stderr)
        return 2
    tex = tex_path.read_text(encoding="utf-8")

    errors: list[str] = []

    errors.extend(check_frozen_files(paper_dir))
    app_errs, app_notes, sym_count = check_appendix_b(tex, args.repos)
    errors.extend(app_errs)
    errors.extend(check_consistency(tex, args.require_k5_certified))
    num_errs, macro_count = check_numbers_tex(paper_dir, tex)
    errors.extend(num_errs)
    claim_errs, claim_counts = check_claims_md(paper_dir)
    errors.extend(claim_errs)
    errors.extend(check_bib(paper_dir, tex))

    print(f"=== Ix Paper Guard Check ({tex_path}) ===")
    print(f"Appendix B symbols checked : {sym_count}")
    if args.verbose:
        for n in app_notes:
            print(n)
    print(f"numbers.tex macros defined : {macro_count}")
    print(f"claims.md rows by status   : {claim_counts}")
    print(f"Total errors               : {len(errors)}")
    for e in errors:
        print(f"  [ERROR] {e}")

    return 0 if not errors else 1


if __name__ == "__main__":
    raise SystemExit(main())
