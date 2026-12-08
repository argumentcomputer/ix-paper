#!/usr/bin/env python3
"""Automated Ix 0.5 consistency, theorem-inventory, privacy, manifest, and claims guard.

Checks:
1. Recursive TeX expansion: recursively inlines `\\input{generated/...}` and
   `\\input{figures/...}` referenced by `paper.tex` so invariants, macros,
   and citations are checked across the full assembled manuscript.
2. Appendix C theorem/predicate inventory (`\\label{app:ixvm-proofs}` /
   `\\section{IxVM Proofs...}`): every theorem/predicate in Appendix C theorem
   tables exists via `git grep` on the pinned `ix` / `CertiFRI` repos, and none
   of the 6 retired/nonexistent identifiers appear anywhere.
3. Ix 0.5 consistency invariants:
   - Fermat margin note is 262 bytes with "in duas eiusdem" (never 261 / "in duos eiusdem").
   - Goldilocks cubic extension is X^3 - X - 1 (never X^3 - 7).
   - 257-byte transparent BLAKE3 Merkle margin amortization (`Ix.Margin`) as sole
     production endpoint (no stale 3-endpoint Groth16 headline, no bare "classical
     ROM only / no PQ proof", no unqualified "128-bit post-quantum" for v0.5, no
     retired "48-byte BLAKE3-XOF" PQ upgrade, no stale 85.3b QROM BHT or 113.6/113.9b
     Cheon bounds, no Elias-delta misattribution for `TagN`).
   - Honest dual classical ROM (127.71b BLAKE3 ceiling) and standard-QRO (64.0b /
     ~61.5-61.7b) disclosure.
   - Accurate Ix 0.5 TCB wording: emitted binaries and the `OuterCompiled` STARK
     verifier link zero C/`libc`/GMP, while the host Lean 4 compiler/runtime, GMP,
     and glibc remain in the TCB for compilation, proving, and host verification
     (retiring the old "IxCC-compiled verifier is future work" claim).
4. Privacy & hygiene guard: rejects raw IPv4 addresses, S3 bucket URIs / private
   lake-cache bucket names, and local home-directory prefixes across
   `paper.tex`, `figures/*.tex`, `data/*.json`, `generated/*.tex`,
   `claims.md`, and `references.bib`.
5. Manifest & `generated/numbers_v05.tex` wiring: runs
   `scripts/gen_paper_assets.py --check`, confirms `\\input{generated/numbers_v05.tex}`
   is present in `paper.tex`, checks macro definitions/usage, and detects
   duplicate macro definitions.
6. `claims.md` validation: every ledger row has a valid status in
   `{shipped+measured, shipped, prototype, fallback}`, non-empty claim text,
   non-empty evidence, and non-empty fallback wording.
7. Bibliography check: zero duplicate BibTeX keys in `references.bib`, and every
   citation across the expanded TeX resolves.
8. Internal-codename / milestone hygiene guard: scans the expanded TeX
   (`paper.tex`, `generated/*.tex`, `figures/*.tex`) for leaked internal
   engineering milestones, roadmap tracks, model codenames, and repo-internal
   jargon while avoiding false positives on legitimate Lean identifiers or
   standard technical notation (`Mode 0x02`, `BLAKE2b`, `x86-64`, `SHA-256`,
   `EIP-2537`, `FIPS-197`).
"""

from __future__ import annotations

import argparse
import re
import subprocess
import sys
from pathlib import Path

PAPER_ROOT = Path(__file__).resolve().parent.parent
VALID_STATUSES = {"shipped+measured", "shipped", "prototype", "fallback"}

FORBIDDEN_RETIRED_NAMES = [
    "checkBytesConditional_sound",
    "checkRoleSectionBytes_sound",
    "ByteAuthentic",
    "AdmittedReading",
    "RoleTableValid",
    "Model.HasModel",
]

# Non-theorem technical terms, CLI flags, wire tags, or prose tokens that may appear
# inside \texttt{...} in Appendix C theorem-inventory tables.
APPENDIX_C_NON_IDENTIFIERS = {
    "propext",
    "Classical.choice",
    "Quot.sound",
    "sorry",
    "admit",
    "native_decide",
    "bv_decide",
    "IxCK",
    "IxSharingVerify",
    "Ix.Cert",
    "IxCC",
    "IxCCGrounding",
    "IxCCArgument",
    "VerifySoundShipped",
    "Aiur",
    "IxCCAiur",
    "IxCCAiur/",
    "IxVM",
    "IxVM-C",
    "IxVM-HW",
    "IxPL",
    "TruthLib",
    "ACAI",
    "lean4export",
    "ix-corpus-v4",
    "CertiFRI",
    "EndToEndChain",
    "ClosureManifest",
    "KernelReplay",
    "Ixon",
    "IxON",
    "blake3",
    "BLAKE3",
    "BLAKE3-256",
    "BLAKE2b-512",
    "False",
    "IxCC.Src",
    "MEMSEG",
    "MonolithicRom",
    "AggregateSpec",
    "CompressWrapSpec",
    "KzgPairingSpec",
    "v6",
    "v6-zk",
    "v7",
    "v7-zk",
    "v0.5.0",
    "0x01",
    "0x02",
    "0xE8",
    "0x03",
    "0x0D",
    "0x0E",
    "0x0F",
    "0x10",
    ".ixe",
    ".ixa",
    ".ixp",
    ".ixs",
    ".ix.cert",
    "--opt",
    "--bignat",
    "--stark",
    "--stark-zk",
    "--params-entry",
    "--entry-name",
    "--assert-ok",
    "--allow-legacy",
    "E8 03",
    "Depth",
    "Plan.checkMemo",
    "hLinkSound",
    "hRunTrans",
    "hRoot",
    "hGate",
    "hLow",
    "hDesc",
    "hDepth",
    "hbud",
    "hExtract",
    "H-2",
    "H-4",
    "S7-01",
    "S7-02",
    "S8-04",
    "C1",
    "C6",
    "K1",
    "K2",
    "K3",
    "K4",
    "K5",
    "IxMP",
    "ElabFLT",
    "ElabClaim",
    "AnthropicFLT",
    "MixedCompact",
    "SingleCircuit",
    "LeanTiling2V1",
    "OuterCompiled",
    "OuterTiling2Sound",
    "OuterZkSound",
    "Audit05Qrom64",
    "CompiledDriverBridge",
    "CompiledIxVM128",
    "HashAcyclicity",
    "RecursionPcdDepth",
    "EvalAbi",
    "V7TranscriptSound",
    "Check",
    "CheckEnv",
    "Catalog",
    "Eval",
    "Binding",
    "ix_aggr",
    "no-False",
    "friAware",
    "isZk",
    "rowCap",
    "ptrEq",
    "ptrEqFree",
    "safe",
    "partial",
    "unsafe",
    "balanced",
    "fast",
    "compact",
    "ultraZk",
    "S = 1",
    "c = 3/2",
}

# Generic regex-based privacy/hygiene rules (no literal secrets/IPs/home paths).
PRIVACY_PATTERNS: list[tuple[re.Pattern[str], str]] = [
    (
        re.compile(r"(?:/" + r"home|/" + r"Users)/[A-Za-z0-9_.-]+"),
        "local home-directory path",
    ),
    (
        re.compile(
            r"\b(?:(?:25[0-5]|2[0-4]\d|1\d\d|[1-9]?\d)\.){3}"
            r"(?:25[0-5]|2[0-4]\d|1\d\d|[1-9]?\d)\b"
        ),
        "raw IPv4 address",
    ),
    (
        re.compile(r"s3://[A-Za-z0-9_.-]+", re.IGNORECASE),
        "S3 bucket URI",
    ),
    (
        re.compile(r"\b[a-z0-9][a-z0-9-]*-lake-cache\b", re.IGNORECASE),
        "private lake-cache bucket name",
    ),
]


def strip_tex_comment(line: str) -> str:
    """Strip unescaped TeX `%` comments from a single line."""
    return re.split(r"(?<!\\)%", line, maxsplit=1)[0]


def strip_tex_formatting(raw: str) -> str:
    s = re.sub(r"\\allowbreak\s*", "", raw)
    s = re.sub(r"\\-", "", s)
    s = s.replace(r"\_", "_")
    s = s.replace(r"\{", "{").replace(r"\}", "}")
    s = s.replace("~", " ")
    return s.strip()


def expand_brace_names(token: str) -> list[str]:
    """Expand `foo_{a,b}` into [`foo_a`, `foo_b`]."""
    m = re.match(r"^(.*)\{([^{}]+)\}(.*)$", token)
    if not m:
        return [token]
    pre, body, post = m.group(1), m.group(2), m.group(3)
    return [f"{pre}{part.strip()}{post}" for part in body.split(",") if part.strip()]


def expand_tex_inputs(
    paper_dir: Path,
    entry_path: Path,
    stack: tuple[Path, ...] = (),
) -> tuple[list[tuple[str, int, str]], list[str], set[str]]:
    """Recursively expand `\\input{...}` calls in `entry_path`.

    Returns `(lines, errors, included_relpaths)` where each line is
    `(relpath, line_no, comment_stripped_code)`.
    """
    lines: list[tuple[str, int, str]] = []
    errors: list[str] = []
    included: set[str] = set()

    resolved = entry_path.resolve()
    try:
        rel = str(resolved.relative_to(paper_dir.resolve()))
    except ValueError:
        rel = entry_path.name

    if resolved in stack:
        errors.append(f"Cyclic \\input detected involving `{rel}`")
        return lines, errors, included
    if not resolved.is_file():
        errors.append(f"Missing TeX input file `{rel}`")
        return lines, errors, included

    raw_lines = resolved.read_text(encoding="utf-8").splitlines()
    input_re = re.compile(r"\\input\{([^}]+)\}")

    for idx, raw in enumerate(raw_lines, 1):
        code = strip_tex_comment(raw)
        lines.append((rel, idx, code))
        for m in input_re.finditer(code):
            target_raw = m.group(1).strip()
            if not target_raw:
                continue
            cand = paper_dir / target_raw
            if not cand.is_file() and not target_raw.endswith(".tex"):
                cand_tex = paper_dir / f"{target_raw}.tex"
                if cand_tex.is_file():
                    cand = cand_tex
            if not cand.is_file():
                errors.append(f"{rel}:{idx}: missing \\input target `{target_raw}`")
                continue
            cand_rel = str(cand.resolve().relative_to(paper_dir.resolve()))
            included.add(cand_rel)
            # Inline generated/* and figures/* (and any local .tex fragments except
            # macro-only numbers files when checking prose, though we still track them).
            sub_lines, sub_errs, sub_inc = expand_tex_inputs(
                paper_dir, cand, stack + (resolved,)
            )
            lines.extend(sub_lines)
            errors.extend(sub_errs)
            included.update(sub_inc)

    return lines, errors, included


def git_grep_symbol(repos: list[Path], sym: str) -> str | None:
    """Return `repo:file` if `sym` appears in tracked Lean (or Rust) files in `repos`."""
    is_rust = "::" in sym
    candidates = [sym]
    if "." in sym and not is_rust:
        candidates.append(sym.split(".")[-1])
    elif is_rust:
        candidates.append(sym.split("::")[-1])

    globs = ["*.rs", "*.lean"] if is_rust else ["*.lean"]

    for repo in repos:
        if not (repo / ".git").exists():
            continue
        for cand in candidates:
            if not cand or cand.startswith("-"):
                continue
            res = subprocess.run(
                [
                    "git",
                    "-C",
                    str(repo),
                    "grep",
                    "-l",
                    "-F",
                    "-e",
                    cand,
                    "--",
                    *globs,
                ],
                capture_output=True,
                text=True,
            )
            if res.returncode == 0 and res.stdout.strip():
                first = res.stdout.strip().splitlines()[0]
                return f"{repo.name}:{first}"
    return None


def _is_skippable_token(tok: str) -> bool:
    if (
        not tok
        or tok in APPENDIX_C_NON_IDENTIFIERS
        or " " in tok
        or "/" in tok
        or tok.startswith("-")
        or tok.startswith(".")
        or tok.startswith("0x")
        or tok.isdigit()
    ):
        return True
    lower = tok.lower()
    for ext in (".lean", ".rs", ".ixe", ".ixa", ".ixp", ".ixs", ".cert", ".json", ".tex", ".md", ".pdf"):
        if lower.endswith(ext):
            return True
    # Version tags (e.g. v4.34.1, v0.5.0) or EC2 instance types (e.g. g7e.24xlarge)
    if re.match(r"^v\d+(?:\.\d+)*", tok):
        return True
    if re.match(r"^[a-z]\d+[a-z]*\.\d*x?large$", tok):
        return True
    return False


def _locate_appendix_c(full_tex: str) -> str | None:
    """Extract Appendix C (`\\label{app:ixvm-proofs}` or `\\section{IxVM Proofs...}`)."""
    m = re.search(r"\\section(?:\[[^\]]*\])?\{IxVM\s+Proofs[^}]*\}", full_tex)
    if not m:
        m_lbl = re.search(r"\\label\{app:ixvm-proofs\}", full_tex)
        if not m_lbl:
            return None
        # Back up to the preceding \section
        prev = list(re.finditer(r"\\section(?:\[[^\]]*\])?\{", full_tex[: m_lbl.start()]))
        start = prev[-1].start() if prev else m_lbl.start()
    else:
        start = m.start()

    rest = full_tex[start:]
    m_end = re.search(
        r"\n(?:\\section(?:\[[^\]]*\])?\{|\\printbibliography\b|\\end\{document\})",
        rest[10:],
    )
    return rest[: m_end.start() + 10] if m_end else rest


def check_appendix_c(
    expanded_lines: list[tuple[str, int, str]],
    repos: list[Path],
) -> tuple[list[str], list[str], int]:
    """Verify retired-name ban globally and Appendix C theorem inventories via git grep."""
    errs: list[str] = []
    notes: list[str] = []

    full_tex = "\n".join(code for _, _, code in expanded_lines)
    tex_clean = re.sub(r"\\allowbreak\s*", "", full_tex).replace(r"\_", "_")

    # 1. Global ban on the 6 retired/nonexistent names across the full expanded paper.
    for bad in FORBIDDEN_RETIRED_NAMES:
        if bad in tex_clean:
            errs.append(f"Nonexistent/retired identifier `{bad}` found in manuscript")

    # 2. Locate Appendix C
    app_c = _locate_appendix_c(full_tex)
    if app_c is None:
        errs.append(
            "Could not locate Appendix C (`\\label{app:ixvm-proofs}` / "
            "`\\section{IxVM Proofs...}`)"
        )
        return errs, notes, 0

    checked_symbols: list[str] = []
    seen: set[str] = set()

    table_re = re.compile(
        r"\\begin\{(tabular|longtable)\}.*?\\end\{\1\}",
        flags=re.S,
    )
    theorem_table_count = 0

    for m_tab in table_re.finditer(app_c):
        tab = m_tab.group(0)
        rows = [r for r in tab.split(r"\\") if "&" in r]
        if not rows:
            continue
        # Only inspect theorem-inventory tables (header column 1 mentions Theorem/Predicate/Symbol).
        header_first_col = rows[0].split("&", 1)[0]
        if not re.search(
            r"\b(?:Theorems?|Predicates?|Symbols?|Declarations?|Identifiers?)\b",
            header_first_col,
            re.I,
        ):
            continue
        theorem_table_count += 1

        for row in rows[1:]:
            cols = row.split("&")
            if len(cols) < 2:
                continue
            first_col = cols[0]
            summary_col = cols[-1]

            # Extract all \texttt{...} identifiers from column 1 (allowing nested \{ \}).
            for raw_tt in re.findall(r"\\texttt\{((?:\\\{|\\\}|[^{}])+)\}", first_col):
                cleaned = strip_tex_formatting(raw_tt)
                # Split comma-separated lists if multiple identifiers share one \texttt{...}
                parts = (
                    [cleaned]
                    if "{" in cleaned and "}" in cleaned
                    else [p.strip() for p in cleaned.split(",")]
                )
                for part in parts:
                    for expanded in expand_brace_names(part):
                        expanded = expanded.strip().strip(".,;:")
                        if _is_skippable_token(expanded):
                            continue
                        if expanded not in seen:
                            seen.add(expanded)
                            checked_symbols.append(expanded)

            # Also verify qualified Lean predicates in the summary column (e.g. Admission.Authentic).
            for raw_tt in re.findall(r"\\texttt\{((?:\\\{|\\\}|[^{}])+)\}", summary_col):
                cleaned = strip_tex_formatting(raw_tt).strip(".,;:")
                if (
                    ("." in cleaned or "::" in cleaned)
                    and not _is_skippable_token(cleaned)
                    and re.match(r"^[A-Za-z_][A-Za-z0-9_.:]*$", cleaned)
                ):
                    if cleaned not in seen:
                        seen.add(cleaned)
                        checked_symbols.append(cleaned)

    if theorem_table_count == 0 or not checked_symbols:
        errs.append(
            "Appendix C contains 0 recognized theorem-inventory tables or 0 theorem symbols"
        )
        return errs, notes, 0

    available_repos = [r for r in repos if (r / ".git").exists()]
    if not available_repos:
        errs.append(
            f"None of the configured Lean repos exist for git grep: {[str(r) for r in repos]}"
        )
        return errs, notes, len(checked_symbols)

    for sym in checked_symbols:
        hit = git_grep_symbol(available_repos, sym)
        if hit is None:
            errs.append(
                f"Appendix C theorem/symbol `{sym}` not found in pinned ix/CertiFRI repos"
            )
        else:
            notes.append(f"  OK  {sym} -> {hit}")

    return errs, notes, len(checked_symbols)


def check_consistency(
    expanded_lines: list[tuple[str, int, str]],
    numbers_included: bool,
) -> list[str]:
    """Enforce Release 0.5 technical, cryptographic, and TCB honesty invariants."""
    errs: list[str] = []
    # Exclude macro-definition lines when scanning prose assertions.
    prose_lines = [
        (rel, ln, code)
        for rel, ln, code in expanded_lines
        if not rel.endswith("numbers_v05.tex") and not rel.endswith("numbers.tex")
    ]
    full = "\n".join(code for _, _, code in prose_lines)

    # 1. Fermat margin note: 262 bytes, "in duas eiusdem" (never 261 / "in duos eiusdem")
    for rel, ln, code in prose_lines:
        if re.search(r"\b261[-\s]*(?:ASCII\s+)?bytes?\b|\b261\s*(?:\\,)?B\b", code, re.I):
            errs.append(f"{rel}:{ln}: Fermat margin byte count says 261 instead of 262")
        if "in duos eiusdem" in code:
            errs.append(
                f"{rel}:{ln}: Fermat Latin text has typo 'in duos eiusdem' (must be 'in duas eiusdem')"
            )
    if "in duas eiusdem" not in full:
        errs.append("Manuscript missing verified Fermat Latin phrase 'in duas eiusdem'")
    if "262" not in full and r"\MarginNoteBytes" not in full and r"\VZeroFiveMarginNoteBytes" not in full:
        errs.append("Manuscript does not state 262-byte Fermat margin note length")

    # 2. Goldilocks cubic extension polynomial: X^3 - X - 1 (never X^3 - 7)
    for rel, ln, code in prose_lines:
        if re.search(r"X\^\{?3\}?\s*-\s*7\b", code):
            errs.append(
                f"{rel}:{ln}: wrong Goldilocks cubic extension `X^3 - 7` (must be `X^3 - X - 1`)"
            )
    if not re.search(r"X\^\{?3\}?\s*-\s*X\s*-\s*1\b", full):
        errs.append("Manuscript missing verified Goldilocks cubic extension `X^3 - X - 1`")

    # 3. 257-byte transparent Merkle margin amortization (sole production endpoint)
    if not (
        re.search(r"\b257\b", full)
        or r"\MarginProofBytes" in full
        or r"\VZeroFiveMarginProofBytes" in full
    ):
        errs.append("Manuscript missing 257-byte transparent Merkle margin amortization")
    if "Ix.Margin" not in full and "MarginProof" not in full:
        errs.append("Manuscript missing `Ix.Margin` / `MarginProof` reference")

    # 4. Stale Nov-2026 headline / cryptographic / TagN / TCB claims
    competitor_tokens = (
        "sp1", "zisk", "arklib", "garreta", "marmsoler", "lurk", "zkpi",
        "con-leche", "con-ron", "lean4lean", "compcert", "cakeml", "certicoq",
    )
    for idx, (rel, ln, code) in enumerate(prose_lines):
        low = code.lower()
        recent_low = " ".join(
            c.lower() for _, _, c in prose_lines[max(0, idx - 6) : idx + 1]
        )

        # Stale Filecoin BLS12-381 bounds (if mentioned in legacy comparison)
        if re.search(r"113\.6|113\.9", code):
            errs.append(
                f"{rel}:{ln}: stale Cheon bound (113.6/113.9); must be 113.44 b on Filecoin 2^28 - 2"
            )
        if re.search(r"128\s*(?:\\,)?b\s*\(EIP-2537", code):
            errs.append(
                f"{rel}:{ln}: BLS12-381 labeled 128b (EIP-2537); must disclose 113.44b Cheon q-SDH"
            )

        # Stale 85.3b QROM BHT (must be 84.0b BHT / 83.0b CMS19)
        if re.search(r"85(?:\.3)?\s*(?:\\,)?b\s*(?:PQ|QROM|BHT)", code):
            errs.append(
                f"{rel}:{ln}: stale 85/85.3b QROM BHT bound (exact BLAKE3-256 QROM BHT ceiling is 84.0b / 83.0b CMS19)"
            )

        # Retired 48-byte BLAKE3-XOF PQ upgrade
        if re.search(
            r"48[- ]byte\s+BLAKE3-XOF.*(?:post[- ]quantum|PQ)", code, re.I
        ):
            errs.append(f"{rel}:{ln}: cites retired 48-byte BLAKE3-XOF as a post-quantum upgrade")

        # Stale "classical ROM only / no PQ proof" limitation (excluding competitor table rows)
        if re.search(
            r"classical\s+ROM\s+only|no\s+(?:post[- ]quantum|QROM)(?:\s+security)?\s+proof",
            code,
            re.I,
        ):
            is_historical = any(
                w in low for w in ("prior", "former", "retired", "previously", "unlike", "before", "beyond")
            )
            is_competitor_row = (
                any(comp in recent_low for comp in competitor_tokens)
                and not re.search(r"\b(?:ix|ixvm|certifri)\b", low)
            )
            if not is_historical and not is_competitor_row:
                errs.append(
                    f"{rel}:{ln}: stale 'classical ROM only / no PQ proof' claim (Ix 0.5 ships formal standard-QRO proofs in CertiFRI)"
                )

        # Unqualified "128-bit post-quantum" for v0.5 (allowed only for negations or Ix 1.0 / v7 roadmap)
        if re.search(r"128[- ]bit\s+post[- ]quantum", code, re.I):
            safe_ctx = (
                "not", "no ", "without", "non-", "cannot", "fails", "below",
                "1.0", "v7", "future", "roadmap", "2027", "blake2b", "akita", "f_{p^5}", "fp^5",
            )
            if not any(tok in low for tok in safe_ctx):
                errs.append(
                    f"{rel}:{ln}: unqualified '128-bit post-quantum' claim (v0.5 is ~64b QROM; ~128b QROM is Ix 1.0 Future Work)"
                )

        # Stale three-endpoint pairing/Groth16 headline
        if re.search(r"three[- ]endpoint|three\s+proof\s+endpoints", code, re.I) and not any(
            w in low for w in ("prior", "former", "retired", "legacy", "demoted", "replaces")
        ):
            errs.append(
                f"{rel}:{ln}: stale three-endpoint headline (transparent zkSTARK is sole Ix 0.5 production endpoint)"
            )

        # Retired "IxCC-compiled verifier is future work" claim
        if re.search(
            r"(?:IxCC[- ]compiled|compiled\s+STARK)\s+verifier\s+(?:is|remains)\s+future\s+work",
            code,
            re.I,
        ):
            errs.append(
                f"{rel}:{ln}: stale claim that compiled STARK verifier is future work (`OuterCompiled` ships in Ix 0.5)"
            )

        # Elias delta misattribution for TagN
        if re.search(r"TagN.*Elias|Elias.*TagN", code, re.I) and not any(
            w in low for w in ("not", "never", "unlike", "rather than", "distinct from", "no ")
        ):
            errs.append(
                f"{rel}:{ln}: misattributes `TagN` to Elias delta coding (TagN is bijective prefix-length coding)"
            )

        # Invalid Rust compiler flag `rustc -O3` (rustc uses `-C opt-level=3` or `-O`)
        if re.search(
            r"\brustc(?:\s|~|\}|\\texttt\{)+(?:-[A-Za-z0-9=-]+(?:\s+[A-Za-z0-9_=.-]+)?\s+)*-O3\b",
            code,
        ):
            errs.append(
                f"{rel}:{ln}: invalid Rust compiler flag `rustc -O3` (use `rustc -C opt-level=3` or `-O`)"
            )

        # IxON "Section 7" collision with manuscript Section 7 (must say "Segment 7")
        if re.search(
            r"(?:IxON|unhashed)[^\n]{0,45}(?:Section[\s~]*7\b|\\S\s*7\b)"
            r"|(?:Section[\s~]*7\b|\\S\s*7\b)\s+circuit[- ]metadata",
            code,
            re.I,
        ):
            errs.append(
                f"{rel}:{ln}: refers to IxON metadata trailer as 'Section 7' (use 'Segment 7')"
            )

        # Figure-specific hygiene (macro-routed QROM bound, no stale SpongeDbBridge, no Target 1/2:)
        if rel.startswith("figures/"):
            if "SpongeDbBridge" in code:
                errs.append(
                    f"{rel}:{ln}: stale `SpongeDbBridge` identifier in figure (use ideal-sponge QRO wording)"
                )
            if re.search(r"\b61\.5\b", code):
                errs.append(
                    f"{rel}:{ln}: hard-coded `61.5` QROM bound in figure (use `\\VZeroFiveQromFullCapBits{{}}`)"
                )
            if re.search(r"\bTarget[\s~]+[12]\s*:", code):
                errs.append(
                    f"{rel}:{ln}: arbitrary `Target 1/2:` prefix in figure header"
                )

        # Overclaiming zero C/libc/GMP in overall TCB
        if re.search(
            r"zero\s+C/\s*(?:\\texttt\{)?libc(?:\})?/GMP\s+in\s+(?:its\s+)?TCB",
            code,
            re.I,
        ):
            errs.append(
                f"{rel}:{ln}: overstates 'zero C/libc/GMP in TCB' (must restrict to emitted ELFs + OuterCompiled; host compiler/prover retain Lean runtime/GMP/glibc)"
            )
        if re.search(
            r"zero\s+C,\s*(?:\\texttt\{)?libc(?:\})?,\s*or\s+GMP\s+in\s+its\s+trusted",
            code,
            re.I,
        ):
            errs.append(
                f"{rel}:{ln}: overstates 'zero C, libc, or GMP in its trusted computing base'"
            )

    # 5. Required honest dual ROM / QROM disclosures
    if not re.search(r"127\.7|RomThirtyTwo|RomBlakeThree|VZeroFiveRomCeilingBits", full):
        errs.append("Missing honest 127.7/127.71-bit BLAKE3 classical ROM ceiling disclosure")
    if not (
        re.search(r"\bQROM?\b", full)
        and re.search(
            r"\b(?:64(?:\.0)?|61\.[57])\b|VZeroFiveQrom(?:Concrete|FullCap)Bits",
            full,
        )
    ):
        errs.append("Missing honest ~64b / ~61.5-61.7b standard-QRO security disclosure")

    # 6. Required 0.5 TCB disclosures: OuterCompiled verifier + host Lean runtime/GMP/glibc
    if "OuterCompiled" not in full:
        errs.append("Missing `OuterCompiled` certified compiled STARK verifier disclosure")
    if not re.search(
        r"Lean(?:'s|(?:\s|~)4(?:'s)?)?\s+(?:compiler(?:\s+and\s+|/))?runtime.*GMP.*glibc"
        r"|Lean(?:\s|~)4?\s+compiler.*runtime",
        full,
        flags=re.S | re.I,
    ):
        errs.append(
            "Missing explicit disclosure that host Lean 4 compiler/runtime, GMP, and glibc remain in host TCB"
        )

    # 7. numbers_v05.tex wiring
    if not numbers_included:
        errs.append(
            "paper.tex does not include `\\input{generated/numbers_v05.tex}`"
        )

    return errs


def check_privacy_hygiene(paper_dir: Path, tex_path: Path) -> tuple[list[str], int]:
    """Reject IPv4 addresses, private S3 buckets, and local home paths across repo artifacts."""
    errs: list[str] = []
    targets: list[Path] = [
        tex_path,
        paper_dir / "claims.md",
        paper_dir / "references.bib",
    ]
    for folder, pattern in (
        ("figures", "*.tex"),
        ("figures", "*.md"),
        ("data", "*.json"),
        ("generated", "*.tex"),
    ):
        d = paper_dir / folder
        if d.is_dir():
            targets.extend(sorted(d.glob(pattern)))

    scanned = 0
    for p in targets:
        if not p.is_file():
            continue
        scanned += 1
        try:
            rel = str(p.resolve().relative_to(paper_dir.resolve()))
        except ValueError:
            rel = p.name
        for ln, line in enumerate(p.read_text(encoding="utf-8").splitlines(), 1):
            for pat, desc in PRIVACY_PATTERNS:
                m = pat.search(line)
                if m:
                    errs.append(f"PRIVACY LEAK {rel}:{ln}: {desc} (`{m.group(0)}`)")
    return errs, scanned


def check_manifest_and_numbers(
    paper_dir: Path,
    expanded_lines: list[tuple[str, int, str]],
) -> tuple[list[str], int]:
    """Run `scripts/gen_paper_assets.py --check` and validate `generated/numbers_v05.tex`."""
    errs: list[str] = []

    gen_script = paper_dir / "scripts" / "gen_paper_assets.py"
    if not gen_script.is_file():
        errs.append(f"Missing manifest asset generator `{gen_script}`")
    else:
        res = subprocess.run(
            [sys.executable, str(gen_script), "--check"],
            capture_output=True,
            text=True,
        )
        if res.returncode != 0:
            detail = (res.stderr or res.stdout).strip()
            errs.append(f"`scripts/gen_paper_assets.py --check` failed (exit {res.returncode}): {detail}")

    num_path = paper_dir / "generated" / "numbers_v05.tex"
    if not num_path.is_file():
        errs.append(f"Missing `{num_path.relative_to(paper_dir)}` (run `scripts/gen_paper_assets.py --out-dir generated`)")
        return errs, 0

    content = num_path.read_text(encoding="utf-8")
    macros = re.findall(r"\\(?:new|provide|renew)command\{\\([A-Za-z]+)\}", content)
    if not macros:
        errs.append("generated/numbers_v05.tex defines 0 macros")
        return errs, 0

    dups = sorted({m for m in macros if macros.count(m) > 1})
    if dups:
        errs.append(f"Duplicate macro definitions in generated/numbers_v05.tex: {dups}")

    prose_body = "\n".join(
        code
        for rel, _, code in expanded_lines
        if not rel.endswith("numbers_v05.tex") and not rel.endswith("numbers.tex")
    )
    used = [m for m in set(macros) if re.search(rf"\\{m}(?![A-Za-z])", prose_body)]
    if not used:
        errs.append(
            "No macros from generated/numbers_v05.tex are referenced in paper.tex or generated tables"
        )

    # Verify generated vector QR PDFs and clickable \href wrappers exist and are wired in.
    for qr_rel in (
        "generated/qr_margin_257.pdf",
        "generated/qr_universal_2056.pdf",
        "generated/qr_margin_257_href.tex",
        "generated/qr_universal_2056_href.tex",
    ):
        qr_path = paper_dir / qr_rel
        if not qr_path.is_file() or qr_path.stat().st_size == 0:
            errs.append(
                f"Missing or empty QR asset `{qr_rel}` (run `scripts/gen_paper_assets.py --out-dir generated`)"
            )
    included_files = {rel for rel, _, _ in expanded_lines}
    for href_rel in ("generated/qr_margin_257_href.tex", "generated/qr_universal_2056_href.tex"):
        if href_rel not in included_files:
            errs.append(f"paper.tex does not include `\\input{{{href_rel}}}`")

    return errs, len(set(macros))


def check_claims_md(paper_dir: Path) -> tuple[list[str], dict[str, int]]:
    """Validate `claims.md` ledger rows and allowed statuses."""
    errs: list[str] = []
    counts: dict[str, int] = {s: 0 for s in sorted(VALID_STATUSES)}
    claims_path = paper_dir / "claims.md"
    if not claims_path.is_file():
        return [f"Missing {claims_path}"], counts

    lines = claims_path.read_text(encoding="utf-8").splitlines()
    row_count = 0
    for idx, line in enumerate(lines, 1):
        if re.search(r"TruthMines", line, re.IGNORECASE):
            errs.append(
                f"claims.md:{idx}: retired internal codename `TruthMines` found (use `TruthLib`)"
            )
        s = line.strip()
        if not s.startswith("|") or not s.endswith("|"):
            continue
        cells = [c.strip() for c in s.strip("|").split("|")]
        if len(cells) < 5:
            continue
        if cells[0].lower() in ("id", "claim id") or set(cells[0]) <= {"-", ":", " "}:
            continue
        row_count += 1
        cid, claim_txt, status, evidence, fallback = (
            cells[0],
            cells[1],
            cells[2],
            cells[3],
            cells[4],
        )
        status_clean = status.strip("`").strip()
        if status_clean not in VALID_STATUSES:
            errs.append(
                f"claims.md:{idx} ({cid}): invalid status `{status}` "
                f"(allowed: {sorted(VALID_STATUSES)})"
            )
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


BIB_ALIAS_PAIRS: tuple[tuple[str, str], ...] = (
    ("comparator", "comparator_fro"),
    ("carneiro2024lean4lean", "carneiro2025lean4lean"),
)


def check_bib(
    paper_dir: Path,
    expanded_lines: list[tuple[str, int, str]],
) -> list[str]:
    """Verify zero duplicate BibTeX keys and that every citation across expanded TeX resolves."""
    errs: list[str] = []
    keys_by_file: dict[str, set[str]] = {}
    for bib_name in ("references.bib",):
        p = paper_dir / bib_name
        if not p.is_file():
            errs.append(f"Missing bibliography file {p}")
            continue
        content = p.read_text(encoding="utf-8")
        raw_keys = re.findall(r"@(?!comment\b|preamble\b|string\b)\w+\s*\{\s*([^,\s]+)\s*,", content, re.I)
        intra_dups = sorted({k for k in raw_keys if raw_keys.count(k) > 1})
        if intra_dups:
            errs.append(f"Duplicate BibTeX keys inside {bib_name}: {intra_dups}")
        keys_by_file[bib_name] = set(raw_keys)

    all_keys = set().union(*keys_by_file.values()) if keys_by_file else set()
    full_code = "\n".join(code for _, _, code in expanded_lines)
    cited: set[str] = set()
    cite_re = re.compile(
        r"\\(?:cite|citep|citet|parencite|textcite|autocite|footcite|Cite)\*?"
        r"(?:\[[^\]]*\])*\{([^}]+)\}"
    )
    for grp in cite_re.findall(full_code):
        for k in grp.split(","):
            k = k.strip()
            if k:
                cited.add(k)

    missing = sorted(cited - all_keys)
    if missing:
        errs.append(f"Undefined citation key(s) in expanded paper.tex: {missing}")

    for legacy_key, canonical_key in BIB_ALIAS_PAIRS:
        if legacy_key in cited and canonical_key in cited:
            errs.append(
                f"Co-cited duplicate BibTeX alias pair (`{legacy_key}`, `{canonical_key}`); "
                f"standardize on `{canonical_key}` so Biber does not emit duplicate bibliography entries"
            )
    return errs


# Internal engineering milestones, roadmap tracks, model codenames, and repo-internal
# jargon that must never appear in publication prose, tables, or figures.
# All patterns preserve legitimate Lean identifiers (e.g., `verifyEp1BalancedCompiled_eq`,
# `RecursionMirrorH2`, `Sq5BoundHookBelow`, `certifiedCutover`) and valid technical
# notation (`Mode 0x02`, `BLAKE2b`, `x86-64`, `SHA-256`, `EIP-2537`, `FIPS-197`).
INTERNAL_CODENAME_PATTERNS: list[tuple[re.Pattern[str], str]] = [
    (re.compile(r"\bWave[\s~]+[0-9]+\b"), "internal milestone 'Wave N'"),
    (re.compile(r"\bPillars?[\s~]+[0-9]\b"), "internal milestone 'Pillar(s) N'"),
    (re.compile(r"\bTrack[\s~]+(?:C[0-9]|6[A-D]|[12])\b"), "internal workstream 'Track ...'"),
    (re.compile(r"\bGate[\s~]*\\?#[0-9]+\b"), "internal release gate 'Gate #N'"),
    (re.compile(r"\bPath[\s~]+1A\b"), "internal implementation codename 'Path 1A'"),
    (re.compile(r"\bStyle[\s~]+[PV]\b"), "internal convention label 'Style P/V'"),
    (re.compile(r"\bBridge[\s~]+V3\b"), "internal codename 'Bridge V3'"),
    (re.compile(r"\bJ-LOWER\b"), "internal codename 'J-LOWER'"),
    (re.compile(r"\bS[78]-[0-9]{2}\b"), "internal task ID 'S7/S8-NN'"),
    (re.compile(r"(?<![A-Za-z0-9_-])H-[124]\b"), "internal hypothesis ID 'H-1/H-2/H-4'"),
    (re.compile(r"(?<![A-Za-z0-9_-])[AC]-2\b"), "internal hypothesis ID 'A-2/C-2'"),
    (re.compile(r"(?<![A-Fa-f0-9_-])D(?:17|20)\b"), "internal design-note ID 'D17/D20'"),
    (
        re.compile(r"\bSquares?[\s~]+[1-8](?:[\s~]*[–-]{1,2}[\s~]*[1-8])?\b"),
        "internal milestone 'Square(s) 1-8'",
    ),
    (re.compile(r"\bPR[\s~]*\\?#[0-9]+\b"), "internal pull-request reference 'PR #N'"),
    (re.compile(r"\bREMEDIATION\.md\b"), "internal repository file 'REMEDIATION.md'"),
    (re.compile(r"\bSTATUS\.md\b"), "internal repository file 'STATUS.md'"),
    (re.compile(r"\bEP[123]\b"), "internal endpoint codename 'EP1/EP2/EP3'"),
    (re.compile(r"\bdogfood(?:ing|ed)?\b", re.IGNORECASE), "informal jargon 'dogfood(ed/ing)'"),
    (re.compile(r"\bcutover\b", re.IGNORECASE), "internal rollout jargon 'cutover'"),
    (re.compile(r"\bClaude[\s~]+Fable\b"), "internal model codename"),
    (re.compile(r"\bGemini[\s~]+4[\s~]+Neon\b"), "internal model codename"),
    (re.compile(r"\bbench-k45\b"), "internal benchmark codename 'bench-k45'"),
    (re.compile(r"\bixcc-bench-final\b"), "internal benchmark codename 'ixcc-bench-final'"),
    (re.compile(r"\bix-remediation\b"), "internal worktree codename 'ix-remediation'"),
    (re.compile(r"\bOption[\s~]+[BC]\b"), "internal design label 'Option B/C'"),
    (re.compile(r"\bMode[\s~]+3a\b"), "internal discharge label 'Mode 3a'"),
    (re.compile(r"\bP0\.[1-9]\b"), "internal task priority ID 'P0.N'"),
    (re.compile(r"\bv0\.5\.0-(?:rc[0-9]+|alpha)\b"), "internal pre-release tag 'v0.5.0-rc/alpha'"),
    (
        re.compile(r"\bTruthMines(?:Spec)?\b", re.IGNORECASE),
        "retired internal catalog codename 'TruthMines' (use 'TruthLib')",
    ),
]

_NON_VISIBLE_TEX_RE = re.compile(
    r"\\(?:label|ref|eqref|pageref|autoref|cref|Cref|input|addbibresource|href|"
    r"cite|citep|citet|parencite|textcite|autocite|footcite|Cite)\*?"
    r"(?:\[[^\]]*\])*\{[^}]*\}"
)


def check_internal_codenames(
    expanded_lines: list[tuple[str, int, str]],
) -> tuple[list[str], int]:
    """Reject internal engineering milestones and codenames in visible expanded TeX."""
    errs: list[str] = []
    scanned = 0
    for rel, ln, code in expanded_lines:
        if rel.endswith("numbers_v05.tex") or rel.endswith("numbers.tex"):
            m_tm = re.search(r"TruthMines", code, re.IGNORECASE)
            if m_tm:
                errs.append(
                    f"INTERNAL CODENAME {rel}:{ln}: retired internal catalog codename 'TruthMines' (`{m_tm.group(0)}`)"
                )
            continue
        visible = _NON_VISIBLE_TEX_RE.sub(" ", code)
        if not visible.strip():
            m_tm = re.search(r"TruthMines", code, re.IGNORECASE)
            if m_tm:
                errs.append(
                    f"INTERNAL CODENAME {rel}:{ln}: retired internal catalog codename 'TruthMines' (`{m_tm.group(0)}`)"
                )
            continue
        scanned += 1
        matched_tm = False
        for pat, desc in INTERNAL_CODENAME_PATTERNS:
            for m in pat.finditer(visible):
                if "truthmines" in m.group(0).lower():
                    matched_tm = True
                errs.append(
                    f"INTERNAL CODENAME {rel}:{ln}: {desc} (`{m.group(0)}`)"
                )
        if not matched_tm:
            m_tm = re.search(r"TruthMines", code, re.IGNORECASE)
            if m_tm:
                errs.append(
                    f"INTERNAL CODENAME {rel}:{ln}: retired internal catalog codename 'TruthMines' (`{m_tm.group(0)}`)"
                )
    return errs, scanned


def default_repos(paper_dir: Path) -> list[Path]:
    """Resolve sibling Release 0.5 `ix` / `CertiFRI` repositories without hardcoded user paths."""
    parent = paper_dir.resolve().parent
    return [
        parent / "ix-rel05" / "integ-w2",
        parent / "ix-rel05" / "certifri",
    ]


def main() -> int:
    ap = argparse.ArgumentParser(
        description="Verify Ix 0.5 paper.tex invariants, Appendix C theorems, privacy, and manifest."
    )
    ap.add_argument("--paper-dir", type=Path, default=PAPER_ROOT)
    ap.add_argument("--tex", type=str, default="paper.tex")
    ap.add_argument("--repos", type=Path, nargs="*", default=None)
    ap.add_argument("--verbose", action="store_true")
    args = ap.parse_args()

    paper_dir: Path = args.paper_dir.resolve()
    repos: list[Path] = args.repos if args.repos is not None else default_repos(paper_dir)
    tex_arg = Path(args.tex)
    tex_path = tex_arg.resolve() if tex_arg.is_absolute() else (paper_dir / tex_arg).resolve()
    if not tex_path.is_file():
        print(f"ERROR: {tex_path} not found", file=sys.stderr)
        return 2
    try:
        entry_rel = str(tex_path.relative_to(paper_dir))
    except ValueError:
        entry_rel = tex_path.name

    errors: list[str] = []

    # 1. Recursive \input expansion
    expanded_lines, input_errs, included = expand_tex_inputs(paper_dir, tex_path)
    errors.extend(input_errs)
    numbers_included = any(
        rel in ("generated/numbers_v05.tex", "generated/numbers_v05")
        for rel in included
    ) or bool(
        re.search(
            r"\\input\{generated/numbers_v05(?:\.tex)?\}",
            "\n".join(c for rel, _, c in expanded_lines if rel == entry_rel),
        )
    )

    # 3. Appendix C theorem inventory & retired-name ban
    app_errs, app_notes, sym_count = check_appendix_c(expanded_lines, repos)
    errors.extend(app_errs)

    # 4. Ix 0.5 consistency invariants
    errors.extend(check_consistency(expanded_lines, numbers_included))

    # 5. Privacy & hygiene guard
    priv_errs, priv_scanned = check_privacy_hygiene(paper_dir, tex_path)
    errors.extend(priv_errs)

    # 6. Manifest check & generated/numbers_v05.tex macros
    num_errs, macro_count = check_manifest_and_numbers(paper_dir, expanded_lines)
    errors.extend(num_errs)

    # 7. Claims ledger
    claim_errs, claim_counts = check_claims_md(paper_dir)
    errors.extend(claim_errs)

    # 8. Bibliography
    errors.extend(check_bib(paper_dir, expanded_lines))

    # 9. Internal-codename / milestone hygiene guard
    codename_errs, codename_lines = check_internal_codenames(expanded_lines)
    errors.extend(codename_errs)

    print(f"=== Ix 0.5 Paper Guard Check ({tex_path.name}) ===")
    print(f"Expanded \\input files      : {len(included)}")
    print(f"Appendix C symbols checked : {sym_count}")
    if args.verbose:
        for n in app_notes:
            print(n)
    print(f"Privacy files scanned      : {priv_scanned}")
    print(f"Codename-scanned TeX lines : {codename_lines}")
    print(f"numbers_v05 macros defined : {macro_count}")
    print(f"claims.md rows by status   : {claim_counts}")
    print(f"Total errors               : {len(errors)}")
    for e in errors:
        print(f"  [ERROR] {e}")

    return 0 if not errors else 1


if __name__ == "__main__":
    raise SystemExit(main())
