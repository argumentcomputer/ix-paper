import IxPaper.Schema
import IxPaper.Manifest
import IxPaper.GenAssets

/-!
CLI entrypoint for `lake exe gen-paper-assets`.

Validates `IxPaper.v05Manifest` (schema/domain invariants + fail-closed BLAKE3
Merkle proof & QR verification) and deterministically emits all 13 Ix 0.5 paper
assets (LaTeX macros, booktabs tables, synchronized Markdown, and vector QR
PDFs / `\href` wrappers).
-/

open IxPaper
open IxPaper.GenAssets

private structure CliConfig where
  checkOnly  : Bool := false
  hasCheck   : Bool := false
  outDirOpt  : Option System.FilePath := none
  showHelp   : Bool := false

private def usageText : String :=
  String.intercalate "\n" [
    "Usage: gen-paper-assets [OPTIONS]",
    "",
    "Validate IxPaper.v05Manifest and deterministically emit all 13 Ix 0.5 paper assets.",
    "",
    "Options:",
    "  --check             Validate domain invariants and Merkle/QR proofs (exits 0/1).",
    "                      If passed without --out-dir, validates without writing files.",
    "  --out-dir <dir>     Write all 13 generated assets into <dir> (creates directories).",
    "                      May be combined with --check in a single run.",
    "  -h, --help          Show this help message and exit."
  ]

private def parseArgs : List String → Except String CliConfig
  | args => go args {}
where
  go : List String → CliConfig → Except String CliConfig
    | [], cfg =>
      let checkOnly := cfg.hasCheck && cfg.outDirOpt.isNone
      .ok { cfg with checkOnly }
    | "-h" :: rest, cfg | "--help" :: rest, cfg =>
      go rest { cfg with showHelp := true }
    | "--check" :: rest, cfg =>
      go rest { cfg with hasCheck := true }
    | "--out-dir" :: dir :: rest, cfg =>
      go rest { cfg with outDirOpt := some (System.FilePath.mk dir) }
    | ["--out-dir"], _ =>
      .error "ERROR: --out-dir requires a directory path argument"
    | arg :: rest, cfg =>
      if arg.startsWith "--out-dir=" then
        let dir := String.ofList (arg.toList.drop 10)
        if dir.isEmpty then
          .error "ERROR: --out-dir= requires a non-empty directory path"
        else
          go rest { cfg with outDirOpt := some (System.FilePath.mk dir) }
      else
        .error s!"ERROR: unknown argument: {arg}"

def main (args : List String) : IO UInt32 := do
  let cfg ← match parseArgs args with
    | .ok c => pure c
    | .error msg =>
      IO.eprintln msg
      IO.eprintln usageText
      return 2

  if cfg.showHelp then
    IO.println usageText
    return 0

  let manifest := v05Manifest
  let mut errors := validateDomainInvariants manifest

  let bundleRes := generateAllAssets manifest
  let bundleOpt : Option GeneratedBundle ← match bundleRes with
    | .ok b => pure (some b)
    | .error err =>
      errors := errors.concat s!"margin_qr: {err}"
      pure none

  if !errors.isEmpty then
    IO.eprintln s!"Validation FAILED with {errors.length} error(s):"
    for err in errors do
      IO.eprintln s!"  - {err}"
    return 1

  let some bundle := bundleOpt
    | IO.eprintln "ERROR: internal failure assembling generated bundle"
      return 1

  let nMulti := manifest.provingMultihardware.rows.length
  let nFlag := manifest.provingFlagshipsG7e24.rows.length
  let nFx := manifest.ixccBenchmarks.fixtures.length
  let nFmt := manifest.ixonSerialization.formats.length
  IO.println (
    s!"Manifest OK: status={manifest.status}, proving_multihw={nMulti}, " ++
    s!"flagships={nFlag}, ixcc_fixtures={nFx}, ixon_formats={nFmt}, " ++
    s!"qr_margin=v{bundle.qr.v257}-L ({bundle.qr.n257}x{bundle.qr.n257}), " ++
    s!"qr_universal=v{bundle.qr.v2056}-L ({bundle.qr.n2056}x{bundle.qr.n2056})"
  )

  if cfg.checkOnly then
    return 0

  let outDir : System.FilePath := cfg.outDirOpt.getD (System.FilePath.mk "generated")
  IO.FS.createDirAll outDir

  for (name, content) in bundle.textOutputs do
    let dest := outDir / name
    let encoded := content.toUTF8
    IO.FS.writeBinFile dest encoded
    IO.println s!"  wrote {name} ({encoded.size} bytes)"

  for (name, raw) in bundle.binaryOutputs do
    let dest := outDir / name
    IO.FS.writeBinFile dest raw
    IO.println s!"  wrote {name} ({raw.size} bytes)"

  return 0
