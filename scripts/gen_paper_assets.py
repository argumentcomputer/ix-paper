#!/usr/bin/env python3
"""Validate data/v05_manifest.json and deterministically emit Ix 0.5 paper assets.

Stdlib-only Python 3 script. Emits generated LaTeX macros, tables, and vector QR
assets into `--out-dir generated` without editing `paper.tex` in place.

Emits (all 6-inch-width booktabs LaTeX fragments + synchronized Markdown):
  - numbers_v05.tex            LaTeX numeric/commit macros (`\\gate{...}` for placeholders)
  - tab_proving_multi_hw.tex   Table 4 (`tab:proving-multi-hw`): Multi-HW AWS EC2 proving
  - tab_proving_flagships.tex  Table 5 (`tab:proving-flagships`): g7e.24xlarge flagships
  - tab_compiler_headline.tex  Table 6 (`tab:compiler-headline`): 34-fixture ladder + OuterCompiled
  - tab_serialization_prior.tex Table 7 (`tab:serialization-prior`): IxON + prior systems
  - tab_app_a_formats.tex      Appendix A (`tab:format-comparison`): Deep format comparison
  - tab_app_b_compiler_full.tex Appendix B (`tab:app-b-compiler`, `tab:app-b-k4-ablation`)
  - tab_app_c_truthlib.tex     Appendix C (`tab:app-c-truthlib`, `tab:app-c-ec2`)
  - qr_margin_257.pdf          Vector QR code (257-byte d=8 Fermat-margin proof)
  - qr_universal_2056.pdf      Vector QR code (2,056-byte d=64 universal proof)
  - qr_margin_257_href.tex     Clickable `\\href` wrapper for Page 1 margin QR
  - qr_universal_2056_href.tex Clickable `\\href` wrapper for Section 5.4 depth-64 QR
  - tables_v05.md              Synchronized Markdown tables for review
"""

from __future__ import annotations

import argparse
import json
import re
import struct
import sys
import zlib
from pathlib import Path
from typing import Any

REPO_ROOT = Path(__file__).resolve().parent.parent

FORBIDDEN_PATTERNS = [
    (re.compile(r"/" + r"home/[A-Za-z0-9_.-]+"), "local home-directory path"),
    (re.compile(r"\b\d{1,3}(?:\.\d{1,3}){3}\b"), "raw IPv4 address"),
    (re.compile(r"s3://[A-Za-z0-9_.-]+", re.I), "S3 bucket URI"),
    (re.compile(r"\b[a-z0-9-]+-lake-cache\b", re.I), "private lake-cache bucket name"),
]

EXPECTED_SUITE_COUNTS = {
    "scalars": 9,
    "lists": 5,
    "trees": 8,
    "arrays_crypto": 6,
    "bignums": 6,
}
EXPECTED_FLAGSHIP_IDS = [
    "AnthropicFLT",
    "ElabFLT",
    "NavierStokesAndEuler",
    "AlpogeRiemannFull",
    "MinifiedGRH",
]
EXPECTED_FORMAT_IDS = [
    "ixon_v5",
    "olean",
    "lean4export_ndjson31",
    "hashmath_mode_a",
    "hashmath_mode_b",
]


def resolve_ref(schema: dict[str, Any], ref: str) -> dict[str, Any]:
    if not ref.startswith("#/"):
        raise ValueError(f"Unsupported $ref: {ref}")
    node: Any = schema
    for part in ref[2:].split("/"):
        node = node[part]
    return node


def check_json_type(val: Any, expected: str | list[str]) -> bool:
    types = [expected] if isinstance(expected, str) else expected
    for t in types:
        if t == "null" and val is None:
            return True
        if t == "boolean" and isinstance(val, bool):
            return True
        if t == "integer" and isinstance(val, int) and not isinstance(val, bool):
            return True
        if t == "number" and isinstance(val, (int, float)) and not isinstance(val, bool):
            return True
        if t == "string" and isinstance(val, str):
            return True
        if t == "array" and isinstance(val, list):
            return True
        if t == "object" and isinstance(val, dict):
            return True
    return False


def validate_against_schema(
    val: Any,
    subschema: dict[str, Any],
    root_schema: dict[str, Any],
    path: str,
    errors: list[str],
) -> None:
    if "$ref" in subschema:
        subschema = resolve_ref(root_schema, subschema["$ref"])

    if "type" in subschema and not check_json_type(val, subschema["type"]):
        errors.append(
            f"{path}: expected type {subschema['type']}, got {type(val).__name__}"
        )
        return

    if "const" in subschema and val != subschema["const"]:
        errors.append(f"{path}: expected const {subschema['const']!r}, got {val!r}")

    if "enum" in subschema and val not in subschema["enum"]:
        errors.append(f"{path}: value {val!r} not in enum {subschema['enum']}")

    if isinstance(val, (int, float)) and not isinstance(val, bool):
        if "minimum" in subschema and val < subschema["minimum"]:
            errors.append(f"{path}: {val} < minimum {subschema['minimum']}")
        if "exclusiveMinimum" in subschema and val <= subschema["exclusiveMinimum"]:
            errors.append(
                f"{path}: {val} <= exclusiveMinimum {subschema['exclusiveMinimum']}"
            )

    if isinstance(val, list):
        if "minItems" in subschema and len(val) < subschema["minItems"]:
            errors.append(f"{path}: array len {len(val)} < minItems {subschema['minItems']}")
        if "maxItems" in subschema and len(val) > subschema["maxItems"]:
            errors.append(f"{path}: array len {len(val)} > maxItems {subschema['maxItems']}")
        if "items" in subschema:
            for idx, item in enumerate(val):
                validate_against_schema(
                    item, subschema["items"], root_schema, f"{path}[{idx}]", errors
                )

    if isinstance(val, dict):
        for req in subschema.get("required", []):
            if req not in val:
                errors.append(f"{path}: missing required key {req!r}")
        props = subschema.get("properties", {})
        addl = subschema.get("additionalProperties", True)
        for k, v in val.items():
            if k in props:
                validate_against_schema(v, props[k], root_schema, f"{path}.{k}", errors)
            elif addl is False:
                errors.append(f"{path}: unexpected additional key {k!r}")
            elif isinstance(addl, dict):
                validate_against_schema(v, addl, root_schema, f"{path}.{k}", errors)


def validate_domain_invariants(
    manifest: dict[str, Any], raw_texts: dict[str, str]
) -> list[str]:
    errs: list[str] = []

    for label, text in raw_texts.items():
        for pat, desc in FORBIDDEN_PATTERNS:
            m = pat.search(text)
            if m:
                errs.append(f"{label}: forbidden {desc} matched ({m.group(0)!r})")

    fixtures = manifest["ixcc_benchmarks"]["fixtures"]
    seen_ids: set[str] = set()
    suite_counts: dict[str, int] = {k: 0 for k in EXPECTED_SUITE_COUNTS}
    for fx in fixtures:
        fid = fx["id"]
        if fid in seen_ids:
            errs.append(f"ixcc_benchmarks.fixtures: duplicate fixture id {fid!r}")
        seen_ids.add(fid)
        suite_counts[fx["suite"]] = suite_counts.get(fx["suite"], 0) + 1
    if suite_counts != EXPECTED_SUITE_COUNTS:
        errs.append(
            f"ixcc_benchmarks.fixtures: suite counts {suite_counts} != expected {EXPECTED_SUITE_COUNTS}"
        )

    arr_ids = {fx["id"] for fx in fixtures if fx["suite"] == "arrays_crypto"}
    abl_ids = {row["id"] for row in manifest["ixcc_benchmarks"]["unboxed_array_ablation"]}
    if arr_ids != abl_ids:
        errs.append(
            f"ixcc_benchmarks.unboxed_array_ablation ids {sorted(abl_ids)} != arrays_crypto fixtures {sorted(arr_ids)}"
        )

    flagship_ids = [r["id"] for r in manifest["proving_flagships_g7e24"]["rows"]]
    if flagship_ids != EXPECTED_FLAGSHIP_IDS:
        errs.append(
            f"proving_flagships_g7e24 ids {flagship_ids} != expected {EXPECTED_FLAGSHIP_IDS}"
        )

    fmt_ids = [f["id"] for f in manifest["ixon_serialization"]["formats"]]
    if fmt_ids != EXPECTED_FORMAT_IDS:
        errs.append(
            f"ixon_serialization.formats ids {fmt_ids} != expected {EXPECTED_FORMAT_IDS}"
        )

    tm = manifest["truthlib_completeness"]
    tier_sum = sum(t["count"] for t in tm["tiers"])
    if tier_sum != tm["paper_cohort_count"]:
        errs.append(
            f"truthlib_completeness: tier sum {tier_sum} != paper_cohort_count {tm['paper_cohort_count']}"
        )
    for t in tm["tiers"]:
        if len(t["libraries"]) != t["count"]:
            errs.append(
                f"truthlib_completeness tier {t['tier']!r}: len(libraries)={len(t['libraries'])} != count={t['count']}"
            )

    known_ec2 = {hw["instance_type"] for hw in manifest["ec2_hardware"]}
    for row in manifest["proving_multihardware"]["rows"]:
        if row["instance_type"] not in known_ec2:
            errs.append(
                f"proving_multihardware: unknown instance_type {row['instance_type']!r}"
            )

    try:
        resolve_margin_qr_artifacts(manifest)
    except ValueError as exc:
        errs.append(f"margin_qr: {exc}")

    return errs


# =============================================================================
# Pure-Python BLAKE3, RFC 9285 Base45, Ix.Merkle/Ix.Margin, & ISO/IEC 18004 QR
# =============================================================================

_B3_IV = (
    0x6A09E667, 0xBB67AE85, 0x3C6EF372, 0xA54FF53A,
    0x510E527F, 0x9B05688C, 0x1F83D9AB, 0x5BE0CD19,
)
_B3_PERM = (2, 6, 3, 10, 7, 0, 4, 13, 1, 11, 12, 5, 9, 14, 15, 8)
_B3_CHUNK_START = 1 << 0
_B3_CHUNK_END = 1 << 1
_B3_PARENT = 1 << 2
_B3_ROOT = 1 << 3
_B3_MASK32 = 0xFFFFFFFF


def _b3_rotr32(x: int, n: int) -> int:
    return ((x >> n) | ((x << (32 - n)) & _B3_MASK32)) & _B3_MASK32


def _b3_g(s: list[int], a: int, b: int, c: int, d: int, mx: int, my: int) -> None:
    s[a] = (s[a] + s[b] + mx) & _B3_MASK32
    s[d] = _b3_rotr32(s[d] ^ s[a], 16)
    s[c] = (s[c] + s[d]) & _B3_MASK32
    s[b] = _b3_rotr32(s[b] ^ s[c], 12)
    s[a] = (s[a] + s[b] + my) & _B3_MASK32
    s[d] = _b3_rotr32(s[d] ^ s[a], 8)
    s[c] = (s[c] + s[d]) & _B3_MASK32
    s[b] = _b3_rotr32(s[b] ^ s[c], 7)


def _b3_compress(
    cv: tuple[int, ...], block_words: list[int], counter: int, block_len: int, flags: int
) -> list[int]:
    s = [
        cv[0], cv[1], cv[2], cv[3], cv[4], cv[5], cv[6], cv[7],
        _B3_IV[0], _B3_IV[1], _B3_IV[2], _B3_IV[3],
        counter & _B3_MASK32, (counter >> 32) & _B3_MASK32, block_len, flags,
    ]
    m = list(block_words)
    for r in range(7):
        _b3_g(s, 0, 4, 8, 12, m[0], m[1])
        _b3_g(s, 1, 5, 9, 13, m[2], m[3])
        _b3_g(s, 2, 6, 10, 14, m[4], m[5])
        _b3_g(s, 3, 7, 11, 15, m[6], m[7])
        _b3_g(s, 0, 5, 10, 15, m[8], m[9])
        _b3_g(s, 1, 6, 11, 12, m[10], m[11])
        _b3_g(s, 2, 7, 8, 13, m[12], m[13])
        _b3_g(s, 3, 4, 9, 14, m[14], m[15])
        if r < 6:
            m = [m[i] for i in _B3_PERM]
    for i in range(8):
        s[i] ^= s[i + 8]
        s[i + 8] ^= cv[i]
    return s


def blake3_hash(data: bytes) -> bytes:
    """Standard unkeyed 32-byte BLAKE3 digest (parity with Ix.Address.blake3)."""
    if not data:
        out = _b3_compress(_B3_IV, [0] * 16, 0, 0, _B3_CHUNK_START | _B3_CHUNK_END | _B3_ROOT)
        return struct.pack("<8I", *out[:8])
    cv_stack: list[tuple[int, ...]] = []
    chunk_counter = 0
    pos = 0
    total = len(data)
    while True:
        chunk = data[pos : pos + 1024]
        pos += len(chunk)
        is_last = pos >= total
        cv = _B3_IV
        nblk = (len(chunk) + 63) // 64
        for bi in range(nblk):
            blk = chunk[bi * 64 : (bi + 1) * 64]
            flags = 0
            if bi == 0:
                flags |= _B3_CHUNK_START
            if bi == nblk - 1:
                flags |= _B3_CHUNK_END
            is_root = is_last and bi == nblk - 1 and not cv_stack
            if is_root:
                flags |= _B3_ROOT
            padded = blk + b"\x00" * (64 - len(blk))
            out = _b3_compress(cv, list(struct.unpack("<16I", padded)), chunk_counter, len(blk), flags)
            if is_root:
                return struct.pack("<8I", *out[:8])
            cv = tuple(out[:8])
        chunk_counter += 1
        if is_last:
            while len(cv_stack) > 1:
                left = cv_stack.pop()
                out = _b3_compress(_B3_IV, list(left) + list(cv), 0, 64, _B3_PARENT)
                cv = tuple(out[:8])
            left = cv_stack.pop()
            out = _b3_compress(_B3_IV, list(left) + list(cv), 0, 64, _B3_PARENT | _B3_ROOT)
            return struct.pack("<8I", *out[:8])
        total_chunks = chunk_counter
        while (total_chunks & 1) == 0:
            left = cv_stack.pop()
            out = _b3_compress(_B3_IV, list(left) + list(cv), 0, 64, _B3_PARENT)
            cv = tuple(out[:8])
            total_chunks >>= 1
        cv_stack.append(cv)


def ix_leaf_hash(addr: bytes) -> bytes:
    """Ix.Merkle.leafHash: blake3(0x00 || addr)."""
    return blake3_hash(b"\x00" + addr)


def ix_node_hash(left: bytes, right: bytes) -> bytes:
    """Ix.Merkle.nodeHash: blake3(0x01 || left || right)."""
    return blake3_hash(b"\x01" + left + right)


def ix_verify_merkle_path(root: bytes, leaf: bytes, index: int, siblings: list[bytes]) -> bool:
    """Exact parity with Ix.Merkle.verifyMerkleProof / Ix.Margin.MarginProof.verify."""
    depth = len(siblings)
    if index < 0 or index >= (1 << depth):
        return False
    cur = ix_leaf_hash(leaf)
    for lvl, sib in enumerate(siblings):
        is_left = ((index >> lvl) & 1) == 1
        cur = ix_node_hash(sib, cur) if is_left else ix_node_hash(cur, sib)
    return cur == root


_BASE45_ALPHABET = "0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ $%*+-./:"
_ALNUM_MAP = {c: i for i, c in enumerate(_BASE45_ALPHABET)}


def b45_encode(data: bytes) -> str:
    """RFC 9285 Base45 encoder."""
    out: list[str] = []
    n = len(data)
    i = 0
    while i + 1 < n:
        v = (data[i] << 8) | data[i + 1]
        c = v % 45
        v //= 45
        d = v % 45
        e = v // 45
        out.append(_BASE45_ALPHABET[c])
        out.append(_BASE45_ALPHABET[d])
        out.append(_BASE45_ALPHABET[e])
        i += 2
    if i < n:
        v = data[i]
        out.append(_BASE45_ALPHABET[v % 45])
        out.append(_BASE45_ALPHABET[v // 45])
    return "".join(out)


def uri_escape_base45(b45: str) -> str:
    """Escape only '%' and ' ' so fragment is both RFC 3986 URI-safe and 100% QR Alphanumeric."""
    return b45.replace("%", "%25").replace(" ", "%20")


def _build_rc_demo_proofs(stmt_utf8: bytes) -> dict[str, Any]:
    """Deterministic RC/demo 256-entry depth-8 tree and depth-64 global extension."""
    leaf_flt = blake3_hash(stmt_utf8)
    entries: list[tuple[bytes, str]] = [
        (leaf_flt, "ElabFLT"),
        (blake3_hash(b"ix-0.5-rc-demo:AnthropicFLT"), "AnthropicFLT"),
        (blake3_hash(b"ix-0.5-rc-demo:NavierStokesAndEuler"), "NavierStokesAndEuler"),
        (blake3_hash(b"ix-0.5-rc-demo:AlpogeRiemannFull"), "AlpogeRiemannFull"),
        (blake3_hash(b"ix-0.5-rc-demo:MinifiedGRH"), "MinifiedGRH"),
        (blake3_hash(b"ix-0.5-rc-demo:Init+Std"), "Init+Std"),
        (blake3_hash(b"ix-0.5-rc-demo:Mathlib"), "Mathlib"),
    ]
    for i in range(7, 256):
        entries.append(
            (blake3_hash(f"ix-0.5-rc-demo:cohort:{i:03d}".encode("ascii")), f"cohort:{i:03d}")
        )
    entries.sort(key=lambda x: x[0])
    idx_8 = next(i for i, (addr, _) in enumerate(entries) if addr == leaf_flt)
    level = [ix_leaf_hash(addr) for addr, _ in entries]
    pos = idx_8
    sibs_8: list[bytes] = []
    while len(level) > 1:
        sibs_8.append(level[pos ^ 1])
        level = [ix_node_hash(level[i], level[i + 1]) for i in range(0, len(level), 2)]
        pos //= 2
    root_8 = level[0]
    proof_257 = bytes([idx_8]) + b"".join(sibs_8)

    idx_64 = (0x4958_3035_0000_00 << 8) | idx_8
    sibs_64 = list(sibs_8) + [
        blake3_hash(f"ix-0.5-rc-demo:global-d64:sibling:{k:02d}".encode("ascii"))
        for k in range(8, 64)
    ]
    cur = ix_leaf_hash(leaf_flt)
    for lvl, sib in enumerate(sibs_64):
        cur = ix_node_hash(sib, cur) if ((idx_64 >> lvl) & 1) else ix_node_hash(cur, sib)
        if lvl == 7 and cur != root_8:
            raise ValueError("internal error: depth-64 proof step 8 did not match R_8")
    root_64 = cur
    proof_2056 = idx_64.to_bytes(8, "little") + b"".join(sibs_64)
    return {
        "leaf": leaf_flt,
        "idx_8": idx_8,
        "root_8": root_8,
        "proof_257": proof_257,
        "idx_64": idx_64,
        "root_64": root_64,
        "proof_2056": proof_2056,
    }


def _parse_hex32(val: str, label: str) -> bytes:
    if not re.fullmatch(r"[0-9a-f]{64}", val):
        raise ValueError(f"{label} must be 64 lowercase hex chars")
    return bytes.fromhex(val)


def resolve_margin_qr_artifacts(manifest: dict[str, Any]) -> dict[str, Any]:
    """Validate margin_qr manifest entries and return verified proofs + URLs."""
    mq = manifest["margin_qr"]
    stmt_bytes = mq["statement_utf8"].encode("utf-8")
    if len(stmt_bytes) != manifest["security_profile"]["elab_flt_source_bytes"]:
        raise ValueError(
            f"statement_utf8 length {len(stmt_bytes)} != elab_flt_source_bytes "
            f"{manifest['security_profile']['elab_flt_source_bytes']}"
        )
    leaf = _parse_hex32(mq["leaf_hex"], "leaf_hex")

    m257 = mq["margin_257"]
    u2056 = mq["universal_2056"]
    root_8 = _parse_hex32(m257["root_hex"], "margin_257.root_hex")
    root_64 = _parse_hex32(u2056["root_hex"], "universal_2056.root_hex")
    b3_257_exp = _parse_hex32(m257["proof_blake3_hex"], "margin_257.proof_blake3_hex")
    b3_2056_exp = _parse_hex32(u2056["proof_blake3_hex"], "universal_2056.proof_blake3_hex")

    if not re.fullmatch(r"[0-9a-f]{16}", u2056["index_u64_hex"]):
        raise ValueError("universal_2056.index_u64_hex must be 16 lowercase hex chars")
    idx_64_exp = int(u2056["index_u64_hex"], 16)

    if mq["provenance"] == "deterministic-rc-demo" and (
        m257["proof_hex"] is None or u2056["proof_hex"] is None
    ):
        demo = _build_rc_demo_proofs(stmt_bytes)
        if demo["leaf"] != leaf:
            raise ValueError(f"leaf_hex {leaf.hex()} != computed {demo['leaf'].hex()}")
        proof_257 = bytes.fromhex(m257["proof_hex"]) if m257["proof_hex"] else demo["proof_257"]
        proof_2056 = bytes.fromhex(u2056["proof_hex"]) if u2056["proof_hex"] else demo["proof_2056"]
    else:
        if not m257["proof_hex"] or not u2056["proof_hex"]:
            raise ValueError("frozen-v0.5.0 margin_qr requires explicit proof_hex for both proofs")
        proof_257 = bytes.fromhex(m257["proof_hex"])
        proof_2056 = bytes.fromhex(u2056["proof_hex"])

    # Fail-closed verification of 257-byte MarginProof (depth 8)
    if len(proof_257) != 257:
        raise ValueError(f"margin_257 proof length {len(proof_257)} != 257")
    idx_8 = proof_257[0]
    if idx_8 != m257["index"]:
        raise ValueError(f"margin_257 index {idx_8} != declared {m257['index']}")
    sibs_8 = [proof_257[1 + 32 * i : 1 + 32 * (i + 1)] for i in range(8)]
    if not ix_verify_merkle_path(root_8, leaf, idx_8, sibs_8):
        raise ValueError("margin_257 proof failed Ix.Margin Merkle verification")
    if blake3_hash(proof_257) != b3_257_exp:
        raise ValueError("margin_257 proof_blake3_hex mismatch")

    # Fail-closed verification of 2,056-byte UniversalPath64 (depth 64)
    if len(proof_2056) != 2056:
        raise ValueError(f"universal_2056 proof length {len(proof_2056)} != 2056")
    idx_64 = int.from_bytes(proof_2056[:8], "little")
    if idx_64 != idx_64_exp:
        raise ValueError(f"universal_2056 index 0x{idx_64:016x} != declared 0x{idx_64_exp:016x}")
    sibs_64 = [proof_2056[8 + 32 * i : 8 + 32 * (i + 1)] for i in range(64)]
    if not ix_verify_merkle_path(root_64, leaf, idx_64, sibs_64):
        raise ValueError("universal_2056 proof failed depth-64 Merkle verification")
    if blake3_hash(proof_2056) != b3_2056_exp:
        raise ValueError("universal_2056 proof_blake3_hex mismatch")

    base_url = mq["verifier_base_url"].rstrip("/")
    prefix = f"{base_url}#"
    frag_257 = uri_escape_base45(b45_encode(proof_257))
    frag_2056 = uri_escape_base45(b45_encode(proof_2056))
    return {
        "provenance": mq["provenance"],
        "target_name": mq["target_name"],
        "leaf_hex": leaf.hex(),
        "root_8_hex": root_8.hex(),
        "root_64_hex": root_64.hex(),
        "idx_8": idx_8,
        "idx_64_hex": f"{idx_64:016x}",
        "prefix": prefix,
        "frag_257": frag_257,
        "frag_2056": frag_2056,
        "url_257": prefix + frag_257,
        "url_2056": prefix + frag_2056,
        "proof_257": proof_257,
        "proof_2056": proof_2056,
    }


# ISO/IEC 18004 Table 9 for Error Correction Level L (ec_format_bits = 0b01)
# version -> (ec_cw_per_block, g1_blocks, g1_data_cw, g2_blocks, g2_data_cw)
_QR_ECC_L: dict[int, tuple[int, int, int, int, int]] = {
    1:  (7,  1, 19,  0, 0),    2:  (10, 1, 34,  0, 0),
    3:  (15, 1, 55,  0, 0),    4:  (20, 1, 80,  0, 0),
    5:  (26, 1, 108, 0, 0),    6:  (18, 2, 68,  0, 0),
    7:  (20, 2, 78,  0, 0),    8:  (24, 2, 97,  0, 0),
    9:  (30, 2, 116, 0, 0),    10: (18, 2, 68,  2, 69),
    11: (20, 4, 81,  0, 0),    12: (24, 2, 92,  2, 93),
    13: (26, 4, 107, 0, 0),    14: (30, 3, 115, 1, 116),
    15: (22, 5, 87,  1, 88),   16: (24, 5, 98,  1, 99),
    17: (28, 1, 107, 5, 108),  18: (30, 5, 120, 1, 121),
    19: (28, 3, 113, 4, 114),  20: (28, 3, 107, 5, 108),
    21: (28, 4, 116, 4, 117),  22: (28, 2, 111, 7, 112),
    23: (30, 4, 121, 5, 122),  24: (30, 6, 117, 4, 118),
    25: (26, 8, 106, 4, 107),  26: (28, 10, 114, 2, 115),
    27: (30, 8, 122, 4, 123),  28: (30, 3, 117, 10, 118),
    29: (30, 7, 116, 7, 117),  30: (30, 5, 115, 10, 116),
    31: (30, 13, 115, 3, 116), 32: (30, 17, 115, 0, 0),
    33: (30, 17, 115, 1, 116), 34: (30, 13, 115, 6, 116),
    35: (30, 12, 121, 7, 122), 36: (30, 6, 121, 14, 122),
    37: (30, 17, 122, 4, 123), 38: (30, 4, 122, 18, 123),
    39: (30, 20, 117, 4, 118), 40: (30, 19, 118, 6, 119),
}

_QR_ALIGN: dict[int, tuple[int, ...]] = {
    1: (), 2: (6, 18), 3: (6, 22), 4: (6, 26), 5: (6, 30), 6: (6, 34),
    7: (6, 22, 38), 8: (6, 24, 42), 9: (6, 26, 46), 10: (6, 28, 50),
    11: (6, 30, 54), 12: (6, 32, 58), 13: (6, 34, 62), 14: (6, 26, 46, 66),
    15: (6, 26, 48, 70), 16: (6, 26, 50, 74), 17: (6, 30, 54, 78),
    18: (6, 30, 56, 82), 19: (6, 30, 58, 86), 20: (6, 34, 62, 90),
    21: (6, 28, 50, 72, 94), 22: (6, 26, 50, 74, 98), 23: (6, 30, 54, 78, 102),
    24: (6, 28, 54, 80, 106), 25: (6, 32, 58, 84, 110), 26: (6, 30, 58, 86, 114),
    27: (6, 34, 62, 90, 118), 28: (6, 26, 50, 74, 98, 122),
    29: (6, 30, 54, 78, 102, 126), 30: (6, 26, 52, 78, 104, 130),
    31: (6, 30, 56, 82, 108, 134), 32: (6, 34, 60, 86, 112, 138),
    33: (6, 30, 58, 86, 114, 142), 34: (6, 34, 62, 90, 118, 146),
    35: (6, 30, 54, 78, 102, 126, 150), 36: (6, 24, 50, 76, 102, 128, 154),
    37: (6, 28, 54, 80, 106, 132, 158), 38: (6, 32, 58, 84, 110, 136, 162),
    39: (6, 26, 54, 82, 110, 138, 166), 40: (6, 30, 58, 86, 114, 142, 170),
}

_GF_EXP = [0] * 512
_GF_LOG = [0] * 256
_gfx = 1
for _gfi in range(255):
    _GF_EXP[_gfi] = _gfx
    _GF_LOG[_gfx] = _gfi
    _gfx <<= 1
    if _gfx & 0x100:
        _gfx ^= 0x11D
for _gfi in range(255, 512):
    _GF_EXP[_gfi] = _GF_EXP[_gfi - 255]


def _gf_mul(a: int, b: int) -> int:
    return 0 if (a == 0 or b == 0) else _GF_EXP[_GF_LOG[a] + _GF_LOG[b]]


def _rs_remainder(data: list[int], ec_len: int) -> list[int]:
    gen = [1]
    for i in range(ec_len):
        root = _GF_EXP[i]
        nxt = [0] * (len(gen) + 1)
        for j, c in enumerate(gen):
            nxt[j] ^= c
            nxt[j + 1] ^= _gf_mul(c, root)
        gen = nxt
    rem = [0] * ec_len
    for byte in data:
        factor = byte ^ rem[0]
        rem = rem[1:] + [0]
        if factor:
            for j in range(ec_len):
                rem[j] ^= _gf_mul(gen[j + 1], factor)
    return rem


def _qr_encode_segments(segments: list[tuple[str, str]], version: int) -> list[int]:
    bits: list[int] = []
    byte_cb = 8 if version <= 9 else 16
    alnum_cb = 9 if version <= 9 else (11 if version <= 26 else 13)

    def push(val: int, nbits: int) -> None:
        for sh in range(nbits - 1, -1, -1):
            bits.append((val >> sh) & 1)

    for mode, text in segments:
        if mode == "byte":
            raw = text.encode("utf-8")
            push(0b0100, 4)
            push(len(raw), byte_cb)
            for b in raw:
                push(b, 8)
        elif mode == "alnum":
            push(0b0010, 4)
            push(len(text), alnum_cb)
            i = 0
            n = len(text)
            while i + 1 < n:
                push(_ALNUM_MAP[text[i]] * 45 + _ALNUM_MAP[text[i + 1]], 11)
                i += 2
            if i < n:
                push(_ALNUM_MAP[text[i]], 6)
        else:
            raise ValueError(f"unsupported QR mode: {mode}")
    return bits


def _qr_bch_format(ec_bits: int, mask: int) -> int:
    data = (ec_bits << 3) | mask
    rem = data << 10
    for sh in range(4, -1, -1):
        if rem & (1 << (sh + 10)):
            rem ^= 0x537 << sh
    return ((data << 10) | rem) ^ 0x5412


def _qr_bch_version(version: int) -> int:
    rem = version << 12
    for sh in range(5, -1, -1):
        if rem & (1 << (sh + 12)):
            rem ^= 0x1F25 << sh
    return (version << 12) | rem


def _qr_mask_cond(mask: int, r: int, c: int) -> bool:
    if mask == 0:
        return (r + c) % 2 == 0
    if mask == 1:
        return r % 2 == 0
    if mask == 2:
        return c % 3 == 0
    if mask == 3:
        return (r + c) % 3 == 0
    if mask == 4:
        return ((r // 2) + (c // 3)) % 2 == 0
    if mask == 5:
        return ((r * c) % 2) + ((r * c) % 3) == 0
    if mask == 6:
        return (((r * c) % 2) + ((r * c) % 3)) % 2 == 0
    return (((r + c) % 2) + ((r * c) % 3)) % 2 == 0


def _qr_penalty(grid: list[list[int]]) -> int:
    n = len(grid)
    score = 0
    for r in range(n):
        run = 1
        row = grid[r]
        for c in range(1, n):
            if row[c] == row[c - 1]:
                run += 1
            else:
                if run >= 5:
                    score += run - 2
                run = 1
        if run >= 5:
            score += run - 2
    for c in range(n):
        run = 1
        for r in range(1, n):
            if grid[r][c] == grid[r - 1][c]:
                run += 1
            else:
                if run >= 5:
                    score += run - 2
                run = 1
        if run >= 5:
            score += run - 2
    for r in range(n - 1):
        r0, r1 = grid[r], grid[r + 1]
        for c in range(n - 1):
            v = r0[c]
            if v == r0[c + 1] == r1[c] == r1[c + 1]:
                score += 3
    pat1 = [1, 0, 1, 1, 1, 0, 1, 0, 0, 0, 0]
    pat2 = [0, 0, 0, 0, 1, 0, 1, 1, 1, 0, 1]
    for r in range(n):
        row = grid[r]
        for c in range(n - 10):
            sl = row[c : c + 11]
            if sl == pat1 or sl == pat2:
                score += 40
    for c in range(n):
        col = [grid[r][c] for r in range(n)]
        for r in range(n - 10):
            sl = col[r : r + 11]
            if sl == pat1 or sl == pat2:
                score += 40
    dark = sum(sum(row) for row in grid)
    total = n * n
    score += (abs(dark * 20 - total * 10) // total) * 10
    return score


def make_qr_matrix(segments: list[tuple[str, str]]) -> tuple[int, list[list[int]]]:
    """Build ISO/IEC 18004 QR Code Model 2 matrix at Error Correction Level L."""
    version = 0
    for v in range(1, 41):
        _, g1b, g1d, g2b, g2d = _QR_ECC_L[v]
        if len(_qr_encode_segments(segments, v)) <= (g1b * g1d + g2b * g2d) * 8:
            version = v
            break
    if version == 0:
        raise ValueError("QR payload exceeds Version 40-L capacity")

    ec_cw, g1b, g1d, g2b, g2d = _QR_ECC_L[version]
    total_data_cw = g1b * g1d + g2b * g2d
    cap_bits = total_data_cw * 8
    bits = _qr_encode_segments(segments, version)
    bits.extend([0] * min(4, cap_bits - len(bits)))
    while len(bits) % 8 != 0:
        bits.append(0)
    data_cw = [
        sum(bits[i * 8 + b] << (7 - b) for b in range(8))
        for i in range(len(bits) // 8)
    ]
    pad_idx = 0
    while len(data_cw) < total_data_cw:
        data_cw.append(0xEC if pad_idx % 2 == 0 else 0x11)
        pad_idx += 1

    blocks: list[list[int]] = []
    ec_blocks: list[list[int]] = []
    idx = 0
    for count, length in ((g1b, g1d), (g2b, g2d)):
        for _ in range(count):
            blk = data_cw[idx : idx + length]
            idx += length
            blocks.append(blk)
            ec_blocks.append(_rs_remainder(blk, ec_cw))

    stream: list[int] = []
    for i in range(max(len(b) for b in blocks)):
        for blk in blocks:
            if i < len(blk):
                stream.append(blk[i])
    for i in range(ec_cw):
        for eblk in ec_blocks:
            stream.append(eblk[i])

    bitstream = [(cw >> sh) & 1 for cw in stream for sh in range(7, -1, -1)]
    n = 17 + 4 * version
    grid = [[0] * n for _ in range(n)]
    is_func = [[False] * n for _ in range(n)]

    def set_func(r: int, c: int, val: int) -> None:
        if 0 <= r < n and 0 <= c < n:
            grid[r][c] = val
            is_func[r][c] = True

    for fr, fc in ((0, 0), (0, n - 7), (n - 7, 0)):
        for dr in range(-1, 8):
            for dc in range(-1, 8):
                rr, cc = fr + dr, fc + dc
                if 0 <= rr < n and 0 <= cc < n:
                    if 0 <= dr <= 6 and 0 <= dc <= 6:
                        dark = dr in (0, 6) or dc in (0, 6) or (2 <= dr <= 4 and 2 <= dc <= 4)
                        set_func(rr, cc, 1 if dark else 0)
                    else:
                        set_func(rr, cc, 0)

    for i in range(8, n - 8):
        bit = 1 if i % 2 == 0 else 0
        set_func(6, i, bit)
        set_func(i, 6, bit)
    set_func(n - 8, 8, 1)

    coords = _QR_ALIGN[version]
    for ar in coords:
        for ac in coords:
            if (ar == 6 and ac == 6) or (ar == 6 and ac == coords[-1]) or (ar == coords[-1] and ac == 6):
                continue
            for dr in range(-2, 3):
                for dc in range(-2, 3):
                    set_func(ar + dr, ac + dc, 1 if max(abs(dr), abs(dc)) in (0, 2) else 0)

    for i in range(9):
        if i != 6:
            is_func[8][i] = True
            is_func[i][8] = True
    for i in range(8):
        is_func[8][n - 1 - i] = True
    for i in range(7):
        is_func[n - 1 - i][8] = True

    if version >= 7:
        vbits = _qr_bch_version(version)
        for i in range(18):
            bit = (vbits >> i) & 1
            r = i // 3
            c = n - 11 + (i % 3)
            set_func(r, c, bit)
            set_func(c, r, bit)

    bi = 0
    upward = True
    c = n - 1
    while c > 0:
        if c == 6:
            c -= 1
        rows = range(n - 1, -1, -1) if upward else range(n)
        for r in rows:
            for dc in (0, -1):
                cc = c + dc
                if not is_func[r][cc]:
                    grid[r][cc] = bitstream[bi] if bi < len(bitstream) else 0
                    bi += 1
        upward = not upward
        c -= 2

    coords1 = [
        (8, 0), (8, 1), (8, 2), (8, 3), (8, 4), (8, 5), (8, 7), (8, 8),
        (7, 8), (5, 8), (4, 8), (3, 8), (2, 8), (1, 8), (0, 8),
    ]
    coords2 = [
        (n - 1, 8), (n - 2, 8), (n - 3, 8), (n - 4, 8), (n - 5, 8), (n - 6, 8), (n - 7, 8),
        (8, n - 8), (8, n - 7), (8, n - 6), (8, n - 5), (8, n - 4), (8, n - 3), (8, n - 2), (8, n - 1),
    ]

    best_score = 10**18
    best_grid: list[list[int]] | None = None
    for mask in range(8):
        cand = [
            [
                grid[r][c] ^ (1 if (not is_func[r][c] and _qr_mask_cond(mask, r, c)) else 0)
                for c in range(n)
            ]
            for r in range(n)
        ]
        fbits = _qr_bch_format(0b01, mask)
        for i in range(15):
            bit = (fbits >> (14 - i)) & 1
            r1, c1 = coords1[i]
            r2, c2 = coords2[i]
            cand[r1][c1] = bit
            cand[r2][c2] = bit
        sc = _qr_penalty(cand)
        if sc < best_score:
            best_score = sc
            best_grid = cand

    assert best_grid is not None
    return version, best_grid


def render_qr_vector_pdf_bytes(grid: list[list[int]], quiet: int = 4) -> bytes:
    """Emit deterministic single-page vector PDF with merged horizontal dark module runs."""
    n = len(grid)
    size = n + 2 * quiet
    ops: list[str] = [f"1 g 0 0 {size} {size} re f", "0 g"]
    for r, row in enumerate(grid):
        y = size - quiet - 1 - r
        c = 0
        while c < n:
            if row[c]:
                start = c
                while c < n and row[c]:
                    c += 1
                ops.append(f"{quiet + start} {y} {c - start} 1 re f")
            else:
                c += 1
    stream_z = zlib.compress(("\n".join(ops) + "\n").encode("ascii"), level=9)
    objs = [
        b"1 0 obj\n<< /Type /Catalog /Pages 2 0 R >>\nendobj\n",
        b"2 0 obj\n<< /Type /Pages /Kids [3 0 R] /Count 1 >>\nendobj\n",
        (
            f"3 0 obj\n<< /Type /Page /Parent 2 0 R /MediaBox [0 0 {size} {size}] "
            f"/Contents 4 0 R /Resources << >> >>\nendobj\n"
        ).encode("ascii"),
        (
            f"4 0 obj\n<< /Length {len(stream_z)} /Filter /FlateDecode >>\nstream\n".encode("ascii")
            + stream_z
            + b"\nendstream\nendobj\n"
        ),
    ]
    buf = bytearray(b"%PDF-1.4\n%\xe2\xe3\xcf\xd3\n")
    offsets = [0]
    for obj in objs:
        offsets.append(len(buf))
        buf.extend(obj)
    xref_pos = len(buf)
    buf.extend(f"xref\n0 {len(objs) + 1}\n0000000000 65535 f \n".encode("ascii"))
    for off in offsets[1:]:
        buf.extend(f"{off:010d} 00000 n \n".encode("ascii"))
    buf.extend(
        f"trailer\n<< /Size {len(objs) + 1} /Root 1 0 R >>\nstartxref\n{xref_pos}\n%%EOF\n".encode("ascii")
    )
    return bytes(buf)


def emit_qr_href_tex(url: str, pdf_relpath: str, width_macro: str) -> str:
    """Emit a standalone clickable \\href wrapper around a generated vector QR PDF.

    Uses hyperref's top-level \\href (not nested inside \\newcommand) so '$' and
    special characters are parsed verbatim while '%' and '#' are safely escaped.
    """
    url_tex = url.replace("%", r"\%").replace("#", r"\#")
    return (
        "% AUTO-GENERATED by scripts/gen_paper_assets.py from data/v05_manifest.json\n"
        rf"\href{{{url_tex}}}{{\includegraphics[width={width_macro}]{{{pdf_relpath}}}}}%"
        "\n"
    )


def tex_escape(s: str) -> str:
    return (
        s.replace("\\", r"\textbackslash{}")
        .replace("&", r"\&")
        .replace("%", r"\%")
        .replace("$", r"\$")
        .replace("#", r"\#")
        .replace("_", r"\_")
        .replace("{", r"\{")
        .replace("}", r"\}")
        .replace(">", "$>$")
        .replace("<", "$<$")
    )


def fmt_int_tex(n: int) -> str:
    return f"{n:,}".replace(",", "{,}")


def fmt_val_tex(
    val: Any, unit: str = "", decimals: int = 1, placeholder: str = "TBD"
) -> str:
    if val is None:
        return rf"\gate{{{placeholder}}}"
    if isinstance(val, bool):
        return "Yes" if val else "No"
    if isinstance(val, int):
        s = fmt_int_tex(val)
    elif isinstance(val, float):
        s = f"{val:,.{decimals}f}".replace(",", "{,}")
    else:
        s = tex_escape(str(val))
    return f"{s}\\,{unit}" if unit else s


def fmt_val_md(
    val: Any, unit: str = "", decimals: int = 1, placeholder: str = "[TBD: v0.5 pin]"
) -> str:
    if val is None:
        return placeholder
    if isinstance(val, bool):
        return "Yes" if val else "No"
    if isinstance(val, int):
        s = f"{val:,}"
    elif isinstance(val, float):
        s = f"{val:,.{decimals}f}"
    else:
        s = str(val)
    return f"{s} {unit}".strip()


def fmt_ms_smart_tex(val: float | None) -> str:
    if val is None:
        return "---"
    if val < 0.001:
        return f"{val * 1_000_000:.0f}\\,ns"
    if val < 1.0:
        return f"{val * 1_000:.1f}\\,$\\mu$s"
    if val >= 1000.0:
        num = f"{val:,.0f}".replace(",", "{,}")
        return f"{num}\\,ms"
    if val >= 100.0:
        return f"{val:.1f}\\,ms"
    return f"{val:.2f}\\,ms"


def fmt_mb_pair_tex(v: float | None, r: float | None) -> str:
    if v is not None:
        vs = f"{v:,.1f}".replace(",", "{,}")
        return rf"{vs}\,MB"
    if r is not None:
        rs = f"{r:,.1f}".replace(",", "{,}")
        return rf"\gate{{TBD}} ({rs})"
    return r"\gate{TBD} (---)"


def shorten_gpu_slice_tex(raw: str) -> str:
    repl = [
        ("1x RTX PRO 6000 Blackwell (96 GB)", r"1$\times$ RTX 6000, 96\,GB"),
        ("4x RTX PRO 6000 Blackwell (384 GB)", r"4$\times$ RTX 6000, 384\,GB"),
        ("1x H200 (141 GB, 1/8 p5en.48xlarge)", r"1$\times$ H200, 1/8 node"),
        ("4x H200 (564 GB, 4/8 p5en.48xlarge)", r"4$\times$ H200, 4/8 node"),
        ("8x H200 (1.13 TB, full p5en.48xlarge)", r"8$\times$ H200, full node"),
        ("CPU-only (64 vCPU)", r"64-vCPU Xeon"),
    ]
    for a, b in repl:
        if raw == a:
            return b
    return tex_escape(raw)


def emit_numbers_tex(
    m: dict[str, Any],
    qr_meta: dict[str, Any] | None = None,
) -> str:
    sec = m["security_profile"]
    pins = m["pins"]
    audit = m["ixcc_benchmarks"]["audit_ref"]
    tm = m["truthlib_completeness"]
    oc = m["ixcc_benchmarks"]["outer_compiled_verifier"]
    ix10 = sec["ix10_roadmap"]
    if qr_meta is None:
        qr_art = resolve_margin_qr_artifacts(m)
        v257, g257 = make_qr_matrix([("byte", qr_art["prefix"]), ("alnum", qr_art["frag_257"])])
        v2056, g2056 = make_qr_matrix([("byte", qr_art["prefix"]), ("alnum", qr_art["frag_2056"])])
        qr_meta = {
            **qr_art,
            "v257": v257,
            "n257": len(g257),
            "v2056": v2056,
            "n2056": len(g2056),
        }

    def short_hex(h: str) -> str:
        return f"{h[:8]}\\ldots {h[-6:]}"

    prov_label = (
        "pre-freeze demo table"
        if qr_meta["provenance"] == "deterministic-rc-demo"
        else "frozen v0.5.0 release table"
    )

    def pin_macro(val: str) -> str:
        if val.startswith("TBD"):
            return r"\gate{v0.5 pin}"
        return rf"\texttt{{{tex_escape(val)}}}"

    lines = [
        "% AUTO-GENERATED by scripts/gen_paper_assets.py from data/v05_manifest.json",
        "% Do not edit by hand; regenerate via `python3 scripts/gen_paper_assets.py --out-dir generated`.",
        "",
        "% --- Release 0.5 pins & manifest status ---",
        rf"\newcommand{{\VZeroFiveReleaseTarget}}{{{tex_escape(m['release_target'])}}}",
        rf"\newcommand{{\VZeroFiveManifestStatus}}{{{tex_escape(m['status'])}}}",
        rf"\newcommand{{\VZeroFiveIxCommit}}{{{pin_macro(pins['ix_commit'])}}}",
        rf"\newcommand{{\VZeroFiveCertiFriCommit}}{{{pin_macro(pins['certifri_commit'])}}}",
        rf"\newcommand{{\VZeroFiveSoundcalcCommit}}{{{pin_macro(pins['soundcalc_commit'])}}}",
        rf"\newcommand{{\VZeroFiveIxonWireFormat}}{{\texttt{{{tex_escape(pins['ixon_wire_format'])}}}}}",
        rf"\newcommand{{\VZeroFiveLeanToolchain}}{{\texttt{{{tex_escape(pins['lean_host_toolchain'])}}}}}",
        "",
        "% --- Cryptographic, aggregation, & margin invariants ---",
        rf"\newcommand{{\VZeroFiveMarginNoteBytes}}{{{sec['margin_note_bytes']}}}",
        rf"\newcommand{{\VZeroFiveMarginProofBytes}}{{{sec['margin_proof_bytes']}}}",
        rf"\newcommand{{\VZeroFiveMarginPathMaxTheorems}}{{{sec['margin_path_max_theorems']}}}",
        rf"\newcommand{{\VZeroFiveMarginEmbeddedMaxTheorems}}{{{sec['margin_embedded_max_theorems']}}}",
        rf"\newcommand{{\VZeroFiveElabFltSourceBytes}}{{{sec['elab_flt_source_bytes']}}}",
        rf"\newcommand{{\VZeroFiveElabFltIxonBytes}}{{{sec['elab_flt_ixon_bytes']}}}",
        rf"\newcommand{{\VZeroFiveAggrShapes}}{{19}}",
        rf"\newcommand{{\VZeroFiveRoleCount}}{{108}}",
        rf"\newcommand{{\VZeroFiveShrinkerHops}}{{4}}",
        rf"\newcommand{{\VZeroFiveRomCeilingBits}}{{{sec['classical_rom_sponge_ceiling_bits']:.2f}}}",
        rf"\newcommand{{\VZeroFiveCompiledIxvmSingleBits}}{{{sec['compiled_ixvm_single_run_bits']}}}",
        rf"\newcommand{{\VZeroFiveCompiledIxvmTwoRunBits}}{{{sec['compiled_ixvm_two_run_bits']}}}",
        rf"\newcommand{{\VZeroFiveCertiFriRbrBits}}{{{sec['certifri_rbr_tight_bits']}}}",
        rf"\newcommand{{\VZeroFiveQromConcreteBits}}{{{sec['qrom_concrete_bits']:.1f}}}",
        rf"\newcommand{{\VZeroFiveQromFullCapBits}}{{{sec['qrom_full_cap_bits']:.1f}}}",
        rf"\newcommand{{\VZeroFiveQromHashBhtBits}}{{{sec['qrom_hash_bht_bits']:.1f}}}",
        rf"\newcommand{{\VZeroFiveQromCmsBits}}{{83.0}}",
        rf"\newcommand{{\IxOneZeroTargetRomBits}}{{{ix10['target_rom_bits']}}}",
        rf"\newcommand{{\IxOneZeroTargetQromBits}}{{{ix10['target_qrom_bits']}}}",
        rf"\newcommand{{\IxOneZeroTargetMaxKb}}{{{ix10['target_proof_max_kb']}}}",
        "",
        "% --- IxCC audit & OuterCompiled verifier ---",
        rf"\newcommand{{\VZeroFiveIxccFixtures}}{{{m['ixcc_benchmarks']['fixture_count']}}}",
        rf"\newcommand{{\VZeroFiveIxccCompilers}}{{{m['ixcc_benchmarks']['compiler_count']}}}",
        rf"\newcommand{{\VZeroFiveIxccProdModules}}{{{fmt_int_tex(audit['production_modules'])}}}",
        rf"\newcommand{{\VZeroFiveIxccProofAxioms}}{{{fmt_int_tex(audit['proof_axiom_assertions'])}}}",
        rf"\newcommand{{\VZeroFiveIxccGroundingAxioms}}{{{fmt_int_tex(audit['grounding_axiom_assertions'])}}}",
        rf"\newcommand{{\VZeroFiveIxccTargetAxioms}}{{{fmt_int_tex(audit['target_axiom_assertions'])}}}",
        rf"\newcommand{{\VZeroFiveOuterCompiledTextKiB}}{{{fmt_val_tex(oc['text_kib'], 'KiB', 1, 'TBD: v0.5')}}}",
        rf"\newcommand{{\VZeroFiveOuterCompiledCertKiB}}{{{fmt_val_tex(oc['cert_mode02_kib'], 'KiB', 1, 'TBD: v0.5')}}}",
        rf"\newcommand{{\VZeroFiveOuterCompiledCompileS}}{{{fmt_val_tex(oc['compile_s'], 's', 1, 'TBD: v0.5')}}}",
        rf"\newcommand{{\VZeroFiveOuterCompiledVerifyMs}}{{{fmt_val_tex(oc['verify_outer_elf_ms'], 'ms', 1, 'TBD: v0.5')}}}",
        rf"\newcommand{{\VZeroFiveOuterCompiledLeanVerifyMs}}{{{fmt_val_tex(oc['verify_outer_lean_ms'], 'ms', 1, 'TBD: v0.5')}}}",
        rf"\newcommand{{\VZeroFiveOuterCompiledVerifyExeS}}{{{fmt_val_tex(oc['verify_exe_s'], 's', 2, 'TBD: v0.5')}}}",
        "",
        "% --- TruthLib prototype ecosystem catalog ---",
        rf"\newcommand{{\VZeroFiveTruthLibCatalogPackages}}{{{tm['catalog_packages']}}}",
        rf"\newcommand{{\VZeroFiveTruthLibExcludedPackages}}{{{tm['excluded_packages']}}}",
        rf"\newcommand{{\VZeroFiveTruthLibNativeDrivers}}{{{tm['native_drivers']}}}",
        rf"\newcommand{{\VZeroFiveTruthLibPaperCohort}}{{{tm['paper_cohort_count']}}}",
        "",
        "% --- Live Merkle inclusion QR proof metadata (257 B d=8 & 2,056 B d=64) ---",
        rf"\newcommand{{\VZeroFiveUniversalProofBytes}}{{2{{,}}056}}",
        rf"\newcommand{{\VZeroFiveMarginIndex}}{{{qr_meta['idx_8']}}}",
        rf"\newcommand{{\VZeroFiveUniversalIndexHex}}{{\texttt{{0x{qr_meta['idx_64_hex']}}}}}",
        rf"\newcommand{{\VZeroFiveMarginLeafShort}}{{\texttt{{{short_hex(qr_meta['leaf_hex'])}}}}}",
        rf"\newcommand{{\VZeroFiveMarginRootShort}}{{\texttt{{{short_hex(qr_meta['root_8_hex'])}}}}}",
        rf"\newcommand{{\VZeroFiveUniversalRootShort}}{{\texttt{{{short_hex(qr_meta['root_64_hex'])}}}}}",
        rf"\newcommand{{\VZeroFiveMarginQrVersion}}{{{qr_meta['v257']}-L}}",
        rf"\newcommand{{\VZeroFiveMarginQrModules}}{{{qr_meta['n257']}}}",
        rf"\newcommand{{\VZeroFiveUniversalQrVersion}}{{{qr_meta['v2056']}-L}}",
        rf"\newcommand{{\VZeroFiveUniversalQrModules}}{{{qr_meta['n2056']}}}",
        rf"\newcommand{{\VZeroFiveMarginQrProvenance}}{{{prov_label}}}",
        "",
    ]
    return "\n".join(lines)


def emit_tab_proving_multi_hw_tex(m: dict[str, Any]) -> str:
    rows_tex = []
    prev_corpus: str | None = None
    for r in m["proving_multihardware"]["rows"]:
        if prev_corpus is not None and r["corpus"] != prev_corpus:
            rows_tex.append(r"\midrule")
        prev_corpus = r["corpus"]
        inst = rf"\texttt{{{tex_escape(r['instance_type'])}}}"
        gpu = shorten_gpu_slice_tex(r["gpu_slice"])
        proof_sz = (
            r"\gate{TBD}"
            if r["stark_kb"] is None and r["stark_zk_kb"] is None
            else f"{fmt_val_tex(r['stark_kb'], 'kB')} / {fmt_val_tex(r['stark_zk_kb'], 'kB')}"
        )
        ver_ms = (
            r"\gate{TBD}"
            if r["verify_lean_ms"] is None and r["verify_outer_compiled_ms"] is None
            else f"{fmt_val_tex(r['verify_lean_ms'], 'ms')} / {fmt_val_tex(r['verify_outer_compiled_ms'], 'ms')}"
        )
        rows_tex.append(
            " & ".join(
                [
                    tex_escape(r["corpus"]),
                    f"{inst} ({gpu})",
                    fmt_val_tex(r["shards"]),
                    fmt_val_tex(r["leaf_aggr_s"], "s"),
                    fmt_val_tex(r["shrink_4hop_s"], "s"),
                    fmt_val_tex(r["total_wall_s"], "s"),
                    proof_sz,
                    ver_ms,
                    fmt_val_tex(r["ec2_cost_usd"], "", 2),
                ]
            )
            + r" \\"
        )
    body = "\n".join(rows_tex)
    return "\n".join(
        [
            "% AUTO-GENERATED by scripts/gen_paper_assets.py from data/v05_manifest.json",
            r"\begin{table}[tbp]",
            r"\centering",
            r"\scriptsize",
            r"\setlength{\tabcolsep}{2.0pt}",
            r"\caption{Multi-hardware AWS EC2-normalized whole-library proving for \texttt{Init+Std} and \texttt{Mathlib} using compiled \texttt{IxVM} (RTX 6000 = NVIDIA RTX PRO 6000 Blackwell; H200 slices normalized by $k/8$ of \texttt{p5en.48xlarge}; wall times in seconds; proof sizes in kB; verification times in ms for Lean host / \texttt{OuterCompiled} ELF).}",
            r"\label{tab:proving-multi-hw}",
            r"\begin{tabular}{@{}llrrrrrrr@{}}",
            r"\toprule",
            r"\textbf{Corpus} & \textbf{EC2 Instance (Slice)} & \textbf{Shards} & \textbf{Leaf+Aggr} & \textbf{4-Hop} & \textbf{Wall} & \textbf{STARK/ZK} & \textbf{Verify (Lean/ELF)} & \textbf{Cost (\$)} \\",
            r"\midrule",
            body,
            r"\bottomrule",
            r"\end{tabular}",
            r"\end{table}",
            "",
        ]
    )


def emit_tab_proving_flagships_tex(m: dict[str, Any]) -> str:
    short_names = {
        "AnthropicFLT": r"Anthropic FLT (\texttt{v4.33.1})",
        "ElabFLT": r"ElabFLT Stmt.\ (\texttt{v4.33.1})",
        "NavierStokesAndEuler": r"NavierStokes$^*$ (\texttt{v4.34-rc2})",
        "AlpogeRiemannFull": r"Alpoge Riemann$^*$ (\texttt{v4.35.0})",
        "MinifiedGRH": r"Minified GRH$^*$ (\texttt{v4.35.0})",
    }
    short_scales = {
        "AnthropicFLT": r"60{,}474 mods / 49.7\,GB",
        "ElabFLT": r"\textbf{\VZeroFiveElabFltSourceBytes{}\,B $\to$ \VZeroFiveElabFltIxonBytes{}\,B IxON}",
        "NavierStokesAndEuler": r"2{,}659 files / 58.5k LOC",
        "AlpogeRiemannFull": r"1{,}601 files / 590k LOC",
        "MinifiedGRH": r"\gate{TBD: v0.5}",
    }
    rows_tex = []
    for r in m["proving_flagships_g7e24"]["rows"]:
        proof_sz = (
            r"\gate{TBD}"
            if r["stark_kb"] is None and r["stark_zk_kb"] is None
            else f"{fmt_val_tex(r['stark_kb'], 'kB')} / {fmt_val_tex(r['stark_zk_kb'], 'kB')}"
        )
        wl_tex = short_names.get(r["id"], tex_escape(r["workload"]))
        sc_tex = short_scales.get(r["id"], tex_escape(r["source_scale"]))
        rows_tex.append(
            " & ".join(
                [
                    wl_tex,
                    sc_tex,
                    fmt_val_tex(r["ixon_consts"]),
                    fmt_val_tex(r["ixck_32cpu_s"], "s"),
                    fmt_val_tex(r["ixvm_leaf_aggr_s"], "s"),
                    fmt_val_tex(r["shrink_4hop_s"], "s"),
                    proof_sz,
                    fmt_val_tex(r["verify_outer_compiled_ms"], "ms"),
                    f"{r['margin_proof_bytes']}\\,B",
                ]
            )
            + r" \\"
        )
    body = "\n".join(rows_tex)
    return "\n".join(
        [
            "% AUTO-GENERATED by scripts/gen_paper_assets.py from data/v05_manifest.json",
            r"\begin{table}[tbp]",
            r"\centering",
            r"\scriptsize",
            r"\setlength{\tabcolsep}{2.2pt}",
            r"\caption{Flagship frontier proofs on AWS \texttt{g7e.24xlarge} (4$\times$ RTX PRO 6000 Blackwell). \texttt{IxCK}, \texttt{Prove}, \texttt{4-Hop}, and \texttt{ELF} report wall time; \texttt{STARK/ZK} reports standalone outer proof size; \texttt{Margin} reports the depth-8 demonstration Merkle path ($d{=}8$, \VZeroFiveMarginPathMaxTheorems{}-theorem table, $\le \VZeroFiveMarginNoteBytes{}$\,B Fermat budget; practical paths are $1$--$2$\,kB at depth $32$--$64$ over unlimited environments). $^*$Unrefereed 2026 research formalizations proved as scale stress tests.}",
            r"\label{tab:proving-flagships}",
            r"\begin{tabular}{@{} >{\raggedright\arraybackslash}p{1.32in} >{\raggedright\arraybackslash}p{1.08in} rrrrrrr @{}}",
            r"\toprule",
            r"\textbf{Workload (Toolchain)} & \textbf{Source Scale} & \textbf{Consts} & \textbf{IxCK} & \textbf{Prove} & \textbf{4-Hop} & \textbf{STARK/ZK} & \textbf{ELF} & \textbf{Margin} \\",
            r"\midrule",
            body,
            r"\bottomrule",
            r"\end{tabular}",
            r"\end{table}",
            "",
        ]
    )


def emit_tab_compiler_headline_tex(m: dict[str, Any]) -> str:
    peers = ["lean4", "compcert", "cakeml", "ocaml", "koka", "rust", "clang", "gcc"]
    short_labels = {
        "scalars": r"Scalar loops \& recursion",
        "lists": r"Linked lists \& FBIP reuse",
        "trees": r"Trees \& symbolic rewriting",
        "arrays_crypto": r"Unboxed arrays \& crypto",
        "rc_all": r"\textbf{All 28 certified RC}",
        "bignums_pure": r"Pure bignums vs.\ CakeML",
        "bignums_gmp": r"Pure bignums vs.\ GMP",
    }
    rows_tex = []
    for r in m["ixcc_benchmarks"]["summary_suites"]:
        if r["id"] == "rc_all" or r["id"] == "bignums_pure":
            rows_tex.append(r"\midrule")
        lbl = short_labels.get(r["id"], tex_escape(r["label"]))
        has_v05 = any(r["v05_cleanroom_ratios"].get(p) is not None for p in peers)
        status_cell = r"\texttt{v0.5}" if has_v05 else r"\gate{TBD}"
        cells = [lbl, str(r["fixtures"]), status_cell]
        for p in peers:
            v = r["v05_cleanroom_ratios"].get(p)
            ref = r["directional_ref_ratios"].get(p)
            if v is not None:
                cells.append(f"{v:.2f}$\\times$")
            elif ref is not None:
                cells.append(f"{ref:.2f}$\\times$")
            else:
                cells.append("---")
        rows_tex.append(" & ".join(cells) + r" \\")

    oc = m["ixcc_benchmarks"]["outer_compiled_verifier"]
    oc_summary = (
        rf"\textbf{{\texttt{{OuterCompiled}} Balanced STARK Verifier ELF:}} "
        rf"\texttt{{.text}} {fmt_val_tex(oc['text_kib'], 'KiB')}, "
        rf"mode-\texttt{{0x02}} \texttt{{.ix.cert}} {fmt_val_tex(oc['cert_mode02_kib'], 'KiB')}, "
        rf"\texttt{{verify-exe}} {fmt_val_tex(oc['verify_exe_s'], 's', 2)}, "
        rf"ELF verify {fmt_val_tex(oc['verify_outer_elf_ms'], 'ms')} "
        rf"(vs.\ Lean {fmt_val_tex(oc['verify_outer_lean_ms'], 'ms')}, Rust {fmt_val_tex(oc['verify_outer_rust_ms'], 'ms')})."
    )
    body = "\n".join(rows_tex)
    return "\n".join(
        [
            "% AUTO-GENERATED by scripts/gen_paper_assets.py from data/v05_manifest.json",
            r"\begin{table}[tbp]",
            r"\centering",
            r"\scriptsize",
            r"\setlength{\tabcolsep}{2.2pt}",
            r"\caption{Headline \texttt{IxCC} native x86-64 compiler performance across 34 fixtures grouped into five workload suites. Column~3 reserves clean-room \texttt{IxCC v0.5} suite geometric-mean runtimes (ms); the eight peer columns show paired geometric means \texttt{peer/IxCC} ($>1\times$ favors \texttt{IxCC}; prior directional baselines shown until \texttt{v0.5} freeze refreshes all columns). Certified \texttt{IxCC} plus 8 paired baseline peers are shown (\texttt{rustc -C opt-level=3}, Clang/GCC \texttt{-O3}); mode-annotated OxCaml twins join the clean-room \texttt{v0.5} run (Appendix~\ref{app:ixcc}).}",
            r"\label{tab:compiler-headline}",
            r"\begin{tabular}{@{}lrrrrrrrrrr@{}}",
            r"\toprule",
            r" & & \textbf{IxCC v0.5} & \multicolumn{8}{c}{\textbf{Paired Geomean Speedup (\texttt{peer / IxCC}; refreshes at \texttt{v0.5} freeze)}} \\",
            r"\cmidrule(l){4-11}",
            r"\textbf{Workload Suite} & \textbf{N} & \textbf{Geomean (ms)} & \textbf{Lean~4} & \textbf{CompC.} & \textbf{CakeML} & \textbf{OCaml} & \textbf{Koka} & \textbf{Rust} & \textbf{Clang} & \textbf{GCC} \\",
            r"\midrule",
            body,
            r"\midrule",
            rf"\multicolumn{{11}}{{@{{}} >{{\raggedright\arraybackslash}}p{{5.85in}} @{{}}}}{{{oc_summary}}} \\",
            r"\bottomrule",
            r"\end{tabular}",
            r"\end{table}",
            "",
        ]
    )


def fmt_prior_cell_tex(s: str, bold: bool = False) -> str:
    if s.startswith("[TBD] "):
        inner = r"\gate{TBD} " + tex_escape(s[len("[TBD] "):])
    else:
        inner = tex_escape(s)
    inner = re.sub(r"(\d)\s+(s|m|GiB)\b", r"\1\\,\2", inner)
    return rf"\textbf{{{inner}}}" if bold else inner


def emit_tab_serialization_prior_tex(m: dict[str, Any]) -> str:
    fmt_rows = []
    short_fmt = {
        "ixon_v5": r"\textbf{IxON (\texttt{.ixe} v5)}",
        "olean": r"Lean~4 \texttt{.olean}",
        "lean4export_ndjson31": r"\texttt{lean4export} (NDJSON 3.1)",
        "hashmath_mode_a": r"\texttt{HashMath} A (Full $>$33\,B)",
        "hashmath_mode_b": r"\texttt{HashMath} B (DAG $>$33\,B)",
    }
    for fmt in m["ixon_serialization"]["formats"]:
        pin = fmt["v05_pin"]
        ref = fmt["prior_reference"]
        fmt_rows.append(
            " & ".join(
                [
                    short_fmt.get(fmt["id"], tex_escape(fmt["name"])),
                    "Yes" if fmt["alpha_invariant"] else "No",
                    "Yes" if fmt["verified_codec"] else "No",
                    fmt_mb_pair_tex(pin["init_std_raw_mb"], ref["init_std_raw_mb"]),
                    fmt_mb_pair_tex(pin["init_std_zstd19_mb"], ref["init_std_zstd19_mb"]),
                    fmt_mb_pair_tex(pin["mathlib_raw_mb"], ref["mathlib_raw_mb"]),
                    fmt_mb_pair_tex(pin["mathlib_zstd19_mb"], ref["mathlib_zstd19_mb"]),
                ]
            )
            + r" \\"
        )

    prior_rows = []
    for ps in m["ixon_serialization"]["prior_systems"]:
        is_ix = ps["system"].startswith("Ix 0.5")
        sys_cell = (
            rf"\textbf{{{tex_escape(ps['system'])}}}"
            if is_ix
            else tex_escape(ps["system"])
        )
        prior_rows.append(
            " & ".join(
                [
                    sys_cell,
                    r"\textbf{Yes}" if (is_ix and ps["alpha_invariant"]) else ("Yes" if ps["alpha_invariant"] else "No"),
                    r"\textbf{Yes}" if (is_ix and ps["zk_argument"]) else ("Yes" if ps["zk_argument"] else "No"),
                    fmt_prior_cell_tex(ps["unit_or_init_std"]),
                    fmt_prior_cell_tex(ps["mathlib_scope"], bold=is_ix),
                    fmt_prior_cell_tex(ps["runtime_ref"]),
                    fmt_prior_cell_tex(ps["peak_ram_ref"]),
                ]
            )
            + r" \\"
        )

    return "\n".join(
        [
            "% AUTO-GENERATED by scripts/gen_paper_assets.py from data/v05_manifest.json",
            r"\begin{table}[tbp]",
            r"\centering",
            r"\scriptsize",
            r"\setlength{\tabcolsep}{2.6pt}",
            r"\caption{Upper block: serialization footprint in MB across \texttt{Init+Std} and \texttt{Mathlib} (pinned \texttt{v0.5} slots with prior reference sizes in parentheses; \texttt{zstd -3} and body-only splits in Table~\ref{tab:format-comparison}). Lower block: comparison against prior proof-checking and zkVM baselines (Appendix~\ref{app:ixon}).}",
            r"\label{tab:serialization-prior}",
            r"\begin{tabular}{@{}lccrrrr@{}}",
            r"\toprule",
            r"\textbf{Serialization Format} & \textbf{$\alpha$-Inv.} & \textbf{Verif.} & \textbf{Init+Std Raw} & \textbf{Init+Std z19} & \textbf{Mathlib Raw} & \textbf{Mathlib z19} \\",
            r"\midrule",
            "\n".join(fmt_rows),
            r"\midrule",
            r"\textbf{Verification System} & \textbf{$\alpha$-Inv.} & \textbf{ZK} & \textbf{Init+Std / Unit} & \textbf{Mathlib Scope} & \textbf{Host / Prove} & \textbf{Peak Memory} \\",
            r"\midrule",
            "\n".join(prior_rows),
            r"\bottomrule",
            r"\end{tabular}",
            r"\end{table}",
            "",
        ]
    )


def emit_tab_app_a_formats_tex(m: dict[str, Any]) -> str:
    fmts = {f["id"]: f for f in m["ixon_serialization"]["formats"]}

    def cell(fid: str, key: str, suffix: str = "") -> str:
        pin = fmts[fid]["v05_pin"].get(key)
        ref = fmts[fid]["prior_reference"].get(key)
        if pin is not None:
            s = f"{pin:,.1f}".replace(",", "{,}")
            return rf"{s}\,MB{suffix}"
        if ref is not None:
            s = f"{ref:,.1f}".replace(",", "{,}")
            return rf"\gate{{TBD}} ({s}){suffix}"
        return r"\gate{TBD} (---)"

    def body_cell(fid: str, key: str) -> str:
        ref = fmts[fid]["prior_reference"].get(key)
        if ref is not None:
            s = f"{ref:,.1f}".replace(",", "{,}")
            return rf"\gate{{TBD}} ({s})"
        return "---"

    rows = [
        ("Wire format", r"C++ heap dump", r"NDJSON 3.1$^a$", r"Canonical bin.$^{b,c}$", r"Canonical bin.$^{b,c}$", r"\textbf{Binary \texttt{TagN} v5}"),
        (r"$\alpha$-invariant ID", r"No (nominal)", r"No (seq.\ IDs)", r"Yes (SHA-256)", r"Yes (SHA-256)", r"\textbf{Yes (BLAKE3)}"),
        ("Subterm sharing", r"Heap ptrs", r"Exporter \texttt{ie}", r"DHT all $>$33\,B", r"DHT DAG $>$33\,B", r"\textbf{Cert.\ 3-phase}"),
        ("Verified codec", r"No", r"No", r"No", r"No", r"\textbf{Yes (\texttt{IxCK})}"),
        ("Init+Std raw (MB)", r"---", cell("lean4export_ndjson31", "init_std_raw_mb"), cell("hashmath_mode_a", "init_std_raw_mb"), cell("hashmath_mode_b", "init_std_raw_mb"), cell("ixon_v5", "init_std_raw_mb")),
        ("Init+Std zstd-3", r"---", cell("lean4export_ndjson31", "init_std_zstd3_mb"), cell("hashmath_mode_a", "init_std_zstd3_mb"), cell("hashmath_mode_b", "init_std_zstd3_mb"), cell("ixon_v5", "init_std_zstd3_mb")),
        ("Init+Std zstd-19", cell("olean", "init_std_zstd19_mb"), cell("lean4export_ndjson31", "init_std_zstd19_mb"), cell("hashmath_mode_a", "init_std_zstd19_mb"), cell("hashmath_mode_b", "init_std_zstd19_mb"), cell("ixon_v5", "init_std_zstd19_mb")),
        ("Mathlib raw (MB)", r"---", cell("lean4export_ndjson31", "mathlib_raw_mb"), cell("hashmath_mode_a", "mathlib_raw_mb"), cell("hashmath_mode_b", "mathlib_raw_mb"), cell("ixon_v5", "mathlib_raw_mb")),
        ("Mathlib zstd-3", cell("olean", "mathlib_zstd3_mb"), cell("lean4export_ndjson31", "mathlib_zstd3_mb"), cell("hashmath_mode_a", "mathlib_zstd3_mb"), cell("hashmath_mode_b", "mathlib_zstd3_mb"), cell("ixon_v5", "mathlib_zstd3_mb")),
        ("Mathlib zstd-19", cell("olean", "mathlib_zstd19_mb"), cell("lean4export_ndjson31", "mathlib_zstd19_mb"), cell("hashmath_mode_a", "mathlib_zstd19_mb"), cell("hashmath_mode_b", "mathlib_zstd19_mb"), cell("ixon_v5", "mathlib_zstd19_mb")),
        ("Mathlib bodies raw", r"---", r"---", body_cell("hashmath_mode_a", "mathlib_body_raw_mb"), r"---", body_cell("ixon_v5", "mathlib_body_raw_mb")),
        ("Mathlib bodies z19", r"---", r"---", body_cell("hashmath_mode_a", "mathlib_body_zstd19_mb"), r"---", body_cell("ixon_v5", "mathlib_body_zstd19_mb")),
        ("Round-trip fidelity", r"Exact (Lean)", r"Lossy \texttt{ie}$^a$", r"Partial$^{b}$", r"Partial$^{b}$", r"\textbf{Exact (meta)}"),
    ]
    body = "\n".join(" & ".join(r) + r" \\" for r in rows)
    return "\n".join(
        [
            "% AUTO-GENERATED by scripts/gen_paper_assets.py from data/v05_manifest.json",
            r"\begin{table}[tbp]",
            r"\centering",
            r"\scriptsize",
            r"\setlength{\tabcolsep}{2.6pt}",
            r"\caption{Deep serialization and content-addressing comparison across \texttt{Init+Std} and \texttt{Mathlib} (all sizes in MB; pinned \texttt{v0.5} slots with prior reference sizes in parentheses). $^a$Stock \texttt{lean4export} drops \texttt{isInternal} roots (13{,}630 \texttt{Init+Std} / 64{,}538 \texttt{Mathlib} decls) and overwrites binder names across $\alpha$-equivalent \texttt{ie} entries. $^b$Unmodified \texttt{HashMath} covers 64.9\%/67.8\% of \texttt{Init+Std}/\texttt{Mathlib} and a bug in its \texttt{Subterm.lean} explodes unshattered trees to 4.09\,TB/46.58\,PB. $^c$Patched \texttt{HashMath}: Mode~A shatters all nodes $>33$\,B (10.26M/101.11M entries); Mode~B shatters shared DAG nodes $>33$\,B only (1.11M/11.03M entries).}",
            r"\label{tab:format-comparison}",
            r"\begin{tabular}{@{}llllll@{}}",
            r"\toprule",
            r"\textbf{Dimension} & \textbf{\texttt{.olean}} & \textbf{\texttt{lean4export}} & \textbf{\texttt{HashMath} A} & \textbf{\texttt{HashMath} B} & \textbf{\texttt{IxON} v5} \\",
            r"\midrule",
            body,
            r"\bottomrule",
            r"\end{tabular}",
            r"\end{table}",
            "",
        ]
    )


def emit_tab_app_b_compiler_full_tex(m: dict[str, Any]) -> str:
    suite_short = {
        "scalars": "Scalars",
        "lists": "Lists",
        "trees": "Trees",
        "arrays_crypto": "Arrays",
        "bignums": "Bignums",
    }
    fx_rows = []
    prev_suite: str | None = None
    for fx in m["ixcc_benchmarks"]["fixtures"]:
        if prev_suite is not None and fx["suite"] != prev_suite:
            fx_rows.append(r"\midrule")
        prev_suite = fx["suite"]
        ref = fx["directional_ref"]
        p = ref["peers"]
        v05 = fx["v05_cleanroom"]
        v05_cell = fmt_val_tex(v05["ixcc_ms"], "ms", 1, "TBD")
        fx_rows.append(
            " & ".join(
                [
                    suite_short.get(fx["suite"], tex_escape(fx["suite"])),
                    rf"\texttt{{{tex_escape(fx['id'])}}}",
                    v05_cell,
                    fmt_ms_smart_tex(ref["ixcc_ms"]),
                    fmt_ms_smart_tex(p["lean4_ms"]),
                    fmt_ms_smart_tex(p["compcert_ms"]),
                    fmt_ms_smart_tex(p["cakeml_ms"]),
                    fmt_ms_smart_tex(p["ocaml_ms"]),
                    fmt_ms_smart_tex(p["koka_ms"]),
                    fmt_ms_smart_tex(p["rust_ms"]),
                    fmt_ms_smart_tex(p["clang_ms"]),
                    fmt_ms_smart_tex(p["gcc_ms"]),
                ]
            )
            + r" \\"
        )

    abl_rows = []
    for row in m["ixcc_benchmarks"]["unboxed_array_ablation"]:
        speedup = row["boxed_baseline_ms"] / row["unboxed_opt_ms"]
        delta_pct = (row["text_unboxed_kib"] - row["text_boxed_kib"]) / row["text_boxed_kib"] * 100.0
        abl_rows.append(
            " & ".join(
                [
                    rf"\texttt{{{tex_escape(row['id'])}}} ({tex_escape(row['input'])})",
                    fmt_val_tex(row["v05_cleanroom_ms"], "ms", 1, "TBD: v0.5"),
                    fmt_ms_smart_tex(row["boxed_baseline_ms"]),
                    fmt_ms_smart_tex(row["lean_ref_ms"]),
                    fmt_ms_smart_tex(row["unboxed_opt_ms"]),
                    rf"\textbf{{{speedup:.2f}$\times$}}",
                    f"{row['text_boxed_kib']:.1f} $\\to$ {row['text_unboxed_kib']:.1f}\\,KiB ({delta_pct:+.0f}\\%)",
                ]
            )
            + r" \\"
        )

    return "\n".join(
        [
            "% AUTO-GENERATED by scripts/gen_paper_assets.py from data/v05_manifest.json",
            r"\begin{table}[tbp]",
            r"\centering",
            r"\tiny",
            r"\setlength{\tabcolsep}{1.5pt}",
            r"\caption{Full 34-fixture native \texttt{IxCC} benchmark suite across five workload categories (\texttt{IxCC v0.5} clean-room runtime slot alongside prior directional paired medians across certified \texttt{IxCC} and 8 paired baseline peers; Rust compiled with \texttt{rustc -C opt-level=3}, Clang/GCC with \texttt{-O3}; mode-annotated OxCaml twins join the clean-room \texttt{v0.5} run). Scalar loops use the in-process \texttt{Entry} profile; all remaining suites use the full-process \texttt{Lifecycle} profile. Dashes (\texttt{---}) denote excluded or unsupported cells (\texttt{sum-loop} on Rust/Clang: LLVM closed-form $O(1)$ folding to 0\,ns excluded from ratios; \texttt{rbmap\_checkpoint}/\texttt{binarytrees}/\texttt{list-qsort}: unsupported feature or twin build on that peer).}",
            r"\label{tab:app-b-compiler}",
            r"\begin{tabular}{@{}llrrrrrrrrrr@{}}",
            r"\toprule",
            r"\textbf{Suite} & \textbf{Fixture} & \textbf{IxCC v0.5} & \textbf{IxCC Ref.} & \textbf{Lean~4} & \textbf{CompC.} & \textbf{CakeML} & \textbf{OCaml} & \textbf{Koka} & \textbf{Rust} & \textbf{Clang} & \textbf{GCC} \\",
            r"\midrule",
            "\n".join(fx_rows),
            r"\bottomrule",
            r"\end{tabular}",
            r"\end{table}",
            "",
            r"\begin{table}[tbp]",
            r"\centering",
            r"\scriptsize",
            r"\setlength{\tabcolsep}{2.4pt}",
            r"\caption{Unboxed scalar-array and loop-optimization ablation (boxed baseline vs.\ monomorphic \texttt{.w8}--\texttt{.w64} unboxed scalar lanes, hoisted uniqueness, certified loop-invariant code motion, and bit-op fusion; prior directional paired medians alongside \texttt{v0.5} clean-room slots).}",
            r"\label{tab:app-b-k4-ablation}",
            r"\begin{tabular}{@{}lrrrrrr@{}}",
            r"\toprule",
            r"\textbf{Array / Crypto Fixture (Input)} & \textbf{v0.5 Pin} & \textbf{Boxed Base} & \textbf{Lean Ref.} & \textbf{Unboxed+Opt} & \textbf{Speedup} & \textbf{\texttt{.text} Code Size} \\",
            r"\midrule",
            "\n".join(abl_rows),
            r"\bottomrule",
            r"\end{tabular}",
            r"\end{table}",
            "",
        ]
    )


def emit_tab_app_c_truthlib_tex(m: dict[str, Any]) -> str:
    tm = m["truthlib_completeness"]
    tm_rows = []
    tier_notes = {
        "Core Spine": r"\texttt{100\%} safe coverage (\texttt{99.995\%}/\texttt{99.999\%} non-internal, excl.\ 5 sentinels); full \texttt{IxCK} + \texttt{IxVM} slots",
        "Mathlib Spine & Tactic Infrastructure": r"Zero blocked safe theorems, 108-role binding hash, round-trip parity",
        "Frontier Mathematics": r"Upstream \texttt{sorry} counts tracked separately from \texttt{IxCK} acceptance",
        "CS, Verification, Crypto & Standalone": r"Zero-Mathlib packages, FFI wrappers, and 3 additional \texttt{ix-corpus-v4} native drivers pinned at freeze",
    }
    for t in tm["tiers"]:
        libs_clean = [
            r"\gate{3 pinned drivers}" if lib.startswith("TBD_") else rf"\texttt{{{tex_escape(lib)}}}"
            for lib in t["libraries"]
        ]
        dedup_libs: list[str] = []
        for item in libs_clean:
            if item.startswith(r"\gate{") and item in dedup_libs:
                continue
            dedup_libs.append(item)
        tm_rows.append(
            " & ".join(
                [
                    rf"\textbf{{{tex_escape(t['tier'])}}} ({t['count']})",
                    ", ".join(dedup_libs),
                    tier_notes.get(t["tier"], r"\gate{TBD: v0.5}"),
                ]
            )
            + r" \\"
        )

    ec2_rows = []
    role_map = {
        "g7e.8xlarge": r"Table~\ref{tab:proving-multi-hw} (1-GPU Blackwell)",
        "g7e.24xlarge": r"Tables~\ref{tab:proving-multi-hw}--\ref{tab:proving-flagships} (4-GPU + Flagships)",
        "p5en.48xlarge": r"Table~\ref{tab:proving-multi-hw} (1/8, 4/8, 8/8 H200)",
        "r8i.16xlarge": r"Tables~\ref{tab:proving-multi-hw}, \ref{tab:compiler-headline}, CPU \texttt{IxCK}",
    }
    accel_short = {
        "g7e.8xlarge": r"1$\times$ RTX PRO 6000, 96\,GB",
        "g7e.24xlarge": r"4$\times$ RTX PRO 6000, 384\,GB",
        "p5en.48xlarge": r"8$\times$ H200, 1.13\,TB HBM3e",
        "r8i.16xlarge": r"CPU-only, Xeon 6975P-C",
    }
    for hw in m["ec2_hardware"]:
        it = hw["instance_type"]
        ec2_rows.append(
            " & ".join(
                [
                    rf"\texttt{{{tex_escape(it)}}}",
                    accel_short.get(it, tex_escape(hw["accelerator"])),
                    f"{hw['vcpu']} / {fmt_int_tex(hw['ram_gib'])}\\,GiB",
                    fmt_val_tex(hw["on_demand_usd_per_hr"], "/hr", 2, "TBD: v0.5"),
                    role_map.get(it, tex_escape(hw["notes"])),
                ]
            )
            + r" \\"
        )

    return "\n".join(
        [
            "% AUTO-GENERATED by scripts/gen_paper_assets.py from data/v05_manifest.json",
            r"\begin{table}[tbp]",
            r"\centering",
            r"\scriptsize",
            r"\setlength{\tabcolsep}{3.0pt}",
            rf"\caption{{Prototype \texttt{{TruthLib}} 29-library ecosystem completeness cohort drawn from the pinned \texttt{{{tex_escape(tm['catalog_revision'])}}} catalog ({tm['catalog_packages']} candidate git packages, {tm['excluded_packages']} excluded, {tm['native_drivers']} native member fidelity drivers on \VZeroFiveLeanToolchain{{}}). A companion \texttt{{TruthLib}} paper develops cross-toolchain single-zkSTARK omnilibs, Merkle root consensus and data availability, and Pollack-gap defenses; per-library metrics populate from \texttt{{data/v05\_manifest.json}} at release freeze.}}",
            r"\label{tab:app-c-truthlib}",
            r"\begin{tabular}{@{} >{\raggedright\arraybackslash}p{1.25in} >{\raggedright\arraybackslash}p{2.45in} >{\raggedright\arraybackslash}p{2.05in} @{}}",
            r"\toprule",
            r"\textbf{Cohort Tier (N)} & \textbf{Pinned Representative Libraries (29 Total)} & \textbf{Manifest Metrics (\gate{TBD: v0.5})} \\",
            r"\midrule",
            "\n".join(tm_rows),
            r"\bottomrule",
            r"\end{tabular}",
            r"\end{table}",
            "",
            r"\begin{table}[tbp]",
            r"\centering",
            r"\scriptsize",
            r"\setlength{\tabcolsep}{3.0pt}",
            r"\caption{AWS EC2 hardware tiers and On-Demand US-East cost normalization (\texttt{wall\_hours} $\times$ hourly rate, scaled by $k/8$ for $k$-GPU \texttt{p5en.48xlarge} slices).}",
            r"\label{tab:app-c-ec2}",
            r"\begin{tabular}{@{}llrrl@{}}",
            r"\toprule",
            r"\textbf{Instance Type} & \textbf{Accelerator / VRAM} & \textbf{vCPU / RAM} & \textbf{Rate (\$)} & \textbf{Paper Tables} \\",
            r"\midrule",
            "\n".join(ec2_rows),
            r"\bottomrule",
            r"\end{tabular}",
            r"\end{table}",
            "",
        ]
    )


def emit_tables_md(m: dict[str, Any]) -> str:
    out: list[str] = [
        "# Generated Ix 0.5 Paper Tables (`data/v05_manifest.json`)",
        "",
        f"- **Release Target:** `{m['release_target']}`",
        f"- **Manifest Status:** `{m['status']}`",
        f"- **Security Profile:** `{m['security_profile']['protocol_version']}`, "
        f"`{m['security_profile']['extension_polynomial']}`, "
        f"{m['security_profile']['compiled_ixvm_single_run_bits']}b/{m['security_profile']['compiled_ixvm_two_run_bits']}b ROM, "
        f"{m['security_profile']['qrom_concrete_bits']}b/{m['security_profile']['qrom_full_cap_bits']}b QROM "
        f"({m['security_profile']['qrom_hash_bht_bits']}b BHT), "
        f"{m['security_profile']['margin_proof_bytes']} B margin <= {m['security_profile']['margin_note_bytes']} B",
        "",
        "## Table 4: Multi-Hardware AWS EC2 Proving (`Init+Std` & `Mathlib`)",
        "",
        "| Corpus | EC2 Instance | GPU Slice | Shards | Leaf+Aggr | 4-Hop Shrink | Total Wall | STARK / ZK | Verify (Lean / ELF) | Cost ($) |",
        "|---|---|---|---:|---:|---:|---:|---|---|---:|",
    ]
    for r in m["proving_multihardware"]["rows"]:
        out.append(
            f"| {r['corpus']} | `{r['instance_type']}` | {r['gpu_slice']} | "
            f"{fmt_val_md(r['shards'])} | {fmt_val_md(r['leaf_aggr_s'], 's')} | "
            f"{fmt_val_md(r['shrink_4hop_s'], 's')} | {fmt_val_md(r['total_wall_s'], 's')} | "
            f"{fmt_val_md(r['stark_kb'], 'kB')} / {fmt_val_md(r['stark_zk_kb'], 'kB')} | "
            f"{fmt_val_md(r['verify_lean_ms'], 'ms')} / {fmt_val_md(r['verify_outer_compiled_ms'], 'ms')} | "
            f"{fmt_val_md(r['ec2_cost_usd'], '', 2)} |"
        )

    out += [
        "",
        "## Table 5: Flagship Frontier Proofs (`g7e.24xlarge` Only)",
        "",
        "_`Margin` shows the depth-8 demonstration path (`257 B`, 256-theorem table `<= 262 B`); practical Merkle paths over unlimited environments (`d=32..64`) are `1--2 kB`._",
        "",
        "| Workload | Toolchain | Source Scale | IxON Consts | IxCK 32c | Leaf+Aggr | 4-Hop | STARK / ZK | ELF Verify | Margin |",
        "|---|---|---|---:|---:|---:|---:|---|---:|---:|",
    ]
    for r in m["proving_flagships_g7e24"]["rows"]:
        out.append(
            f"| {r['workload']} | {r['toolchain']} | {r['source_scale']} | "
            f"{fmt_val_md(r['ixon_consts'])} | {fmt_val_md(r['ixck_32cpu_s'], 's')} | "
            f"{fmt_val_md(r['ixvm_leaf_aggr_s'], 's')} | {fmt_val_md(r['shrink_4hop_s'], 's')} | "
            f"{fmt_val_md(r['stark_kb'], 'kB')} / {fmt_val_md(r['stark_zk_kb'], 'kB')} | "
            f"{fmt_val_md(r['verify_outer_compiled_ms'], 'ms')} | {r['margin_proof_bytes']} B |"
        )

    out += [
        "",
        "## Table 6: Headline `IxCC` Compiler Performance (34 Fixtures) & `OuterCompiled`",
        "",
        "| Workload Suite | Fixtures | IxCC v0.5 (ms) | Ref Lean 4 | Ref CompCert | Ref CakeML | Ref OCaml | Ref Koka | Ref Rust | Ref Clang | Ref GCC |",
        "|---|---:|---|---:|---:|---:|---:|---:|---:|---:|---:|",
    ]
    for r in m["ixcc_benchmarks"]["summary_suites"]:
        d = r["directional_ref_ratios"]
        def ratio(k: str) -> str:
            return f"{d[k]:.2f}x" if d.get(k) is not None else "—"
        out.append(
            f"| {r['label']} | {r['fixtures']} | `{r['status']}` | "
            f"{ratio('lean4')} | {ratio('compcert')} | {ratio('cakeml')} | {ratio('ocaml')} | "
            f"{ratio('koka')} | {ratio('rust')} | {ratio('clang')} | {ratio('gcc')} |"
        )

    out += [
        "",
        "## Table 7 / Appendix A: IxON Serialization & Hashing Formats",
        "",
        "| Format | Alpha-Inv | Verified | Init+Std Raw (v0.5 / ref) | Init+Std zstd-19 (v0.5 / ref) | Mathlib Raw (v0.5 / ref) | Mathlib zstd-19 (v0.5 / ref) |",
        "|---|:-:|:-:|---|---|---|---|",
    ]
    for fmt in m["ixon_serialization"]["formats"]:
        pin = fmt["v05_pin"]
        ref = fmt["prior_reference"]
        def mcell(v: float | None, r: float | None) -> str:
            vs = f"{v:,.1f} MB" if v is not None else "[TBD]"
            rs = f"{r:,.1f} MB" if r is not None else "—"
            return f"{vs} (ref: {rs})"
        out.append(
            f"| {fmt['name']} | {'Yes' if fmt['alpha_invariant'] else 'No'} | "
            f"{'Yes' if fmt['verified_codec'] else 'No'} | "
            f"{mcell(pin['init_std_raw_mb'], ref['init_std_raw_mb'])} | "
            f"{mcell(pin['init_std_zstd19_mb'], ref['init_std_zstd19_mb'])} | "
            f"{mcell(pin['mathlib_raw_mb'], ref['mathlib_raw_mb'])} | "
            f"{mcell(pin['mathlib_zstd19_mb'], ref['mathlib_zstd19_mb'])} |"
        )

    out.append("")
    return "\n".join(out)


def main() -> int:
    ap = argparse.ArgumentParser(
        description="Validate data/v05_manifest.json and emit Ix 0.5 paper macros and tables."
    )
    ap.add_argument(
        "--manifest",
        type=Path,
        default=REPO_ROOT / "data" / "v05_manifest.json",
        help="Path to v05_manifest.json",
    )
    ap.add_argument(
        "--schema",
        type=Path,
        default=REPO_ROOT / "data" / "v05_manifest.schema.json",
        help="Path to v05_manifest.schema.json",
    )
    ap.add_argument(
        "--out-dir",
        type=Path,
        default=REPO_ROOT / "generated",
        help="Output directory for generated assets (default: generated/)",
    )
    ap.add_argument(
        "--check",
        action="store_true",
        help="Validate manifest against schema and invariants without writing files",
    )
    args = ap.parse_args()

    if not args.manifest.is_file():
        print(f"ERROR: manifest not found: {args.manifest}", file=sys.stderr)
        return 2
    if not args.schema.is_file():
        print(f"ERROR: schema not found: {args.schema}", file=sys.stderr)
        return 2

    manifest_raw = args.manifest.read_text(encoding="utf-8")
    schema_raw = args.schema.read_text(encoding="utf-8")
    try:
        manifest = json.loads(manifest_raw)
        schema = json.loads(schema_raw)
    except json.JSONDecodeError as exc:
        print(f"ERROR: invalid JSON: {exc}", file=sys.stderr)
        return 2

    errors: list[str] = []
    validate_against_schema(manifest, schema, schema, "$", errors)
    if not errors:
        errors.extend(
            validate_domain_invariants(
                manifest,
                {"manifest": manifest_raw, "schema": schema_raw},
            )
        )

    if errors:
        print(f"Validation FAILED with {len(errors)} error(s):", file=sys.stderr)
        for err in errors:
            print(f"  - {err}", file=sys.stderr)
        return 1

    n_multi = len(manifest["proving_multihardware"]["rows"])
    n_flag = len(manifest["proving_flagships_g7e24"]["rows"])
    n_fx = len(manifest["ixcc_benchmarks"]["fixtures"])
    n_fmt = len(manifest["ixon_serialization"]["formats"])
    print(
        f"Manifest OK: status={manifest['status']}, proving_multihw={n_multi}, "
        f"flagships={n_flag}, ixcc_fixtures={n_fx}, ixon_formats={n_fmt}"
    )

    if args.check:
        return 0

    args.out_dir.mkdir(parents=True, exist_ok=True)
    qr_art = resolve_margin_qr_artifacts(manifest)
    v257, g257 = make_qr_matrix([("byte", qr_art["prefix"]), ("alnum", qr_art["frag_257"])])
    v2056, g2056 = make_qr_matrix([("byte", qr_art["prefix"]), ("alnum", qr_art["frag_2056"])])
    qr_meta = {
        **qr_art,
        "v257": v257,
        "n257": len(g257),
        "v2056": v2056,
        "n2056": len(g2056),
    }

    outputs = {
        "numbers_v05.tex": emit_numbers_tex(manifest, qr_meta),
        "tab_proving_multi_hw.tex": emit_tab_proving_multi_hw_tex(manifest),
        "tab_proving_flagships.tex": emit_tab_proving_flagships_tex(manifest),
        "tab_compiler_headline.tex": emit_tab_compiler_headline_tex(manifest),
        "tab_serialization_prior.tex": emit_tab_serialization_prior_tex(manifest),
        "tab_app_a_formats.tex": emit_tab_app_a_formats_tex(manifest),
        "tab_app_b_compiler_full.tex": emit_tab_app_b_compiler_full_tex(manifest),
        "tab_app_c_truthlib.tex": emit_tab_app_c_truthlib_tex(manifest),
        "qr_margin_257_href.tex": emit_qr_href_tex(
            qr_art["url_257"], "generated/qr_margin_257.pdf", r"\IxMarginQrWidth"
        ),
        "qr_universal_2056_href.tex": emit_qr_href_tex(
            qr_art["url_2056"], "generated/qr_universal_2056.pdf", r"\IxUniversalQrWidth"
        ),
        "tables_v05.md": emit_tables_md(manifest),
    }
    for name, content in outputs.items():
        for pat, desc in FORBIDDEN_PATTERNS:
            m = pat.search(content)
            if m:
                print(
                    f"ERROR: generated {name} matched forbidden {desc} ({m.group(0)!r})",
                    file=sys.stderr,
                )
                return 1
        dest = args.out_dir / name
        encoded = content.encode("utf-8")
        dest.write_bytes(encoded)
        print(f"  wrote {dest.name} ({len(encoded)} bytes)")

    binary_outputs = {
        "qr_margin_257.pdf": render_qr_vector_pdf_bytes(g257, quiet=4),
        "qr_universal_2056.pdf": render_qr_vector_pdf_bytes(g2056, quiet=4),
    }
    for name, raw in binary_outputs.items():
        dest = args.out_dir / name
        dest.write_bytes(raw)
        print(f"  wrote {dest.name} ({len(raw)} bytes)")

    return 0


if __name__ == "__main__":
    raise SystemExit(main())
