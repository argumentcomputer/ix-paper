import IxPaper.CheckGuards

/-!
CLI entrypoint for the pure Lean 4 Ix 0.5 paper guard suite (`lake exe check-paper-guards`).

Usage:
  lake exe check-paper-guards [--paper-dir <dir>] [--tex <path>]
                              [--repos <repo1> [<repo2> ...]] [--verbose] [--help]
-/

open IxPaper.CheckGuards

private structure CliArgs where
  paperDir : System.FilePath := "."
  texArg : String := "paper.tex"
  reposOpt : Option (List System.FilePath) := none
  verbose : Bool := false
  showHelp : Bool := false

private def usageText : String :=
  "Usage: check-paper-guards [OPTIONS]\n" ++
  "\n" ++
  "Verify Ix 0.5 manuscript invariants, Appendix C theorem & path grounding,\n" ++
  "privacy hygiene, manifest & numbers_v05.tex sync, claims.md ledger, BibTeX,\n" ++
  "and internal-codename hygiene.\n" ++
  "\n" ++
  "Options:\n" ++
  "  --paper-dir <dir>              Paper root directory (default: .)\n" ++
  "  --tex <path>                   Entry TeX file relative to --paper-dir or absolute (default: paper.tex)\n" ++
  "  --repos <repo1> [<repo2> ...]  Pinned git repositories for theorem/path grounding\n" ++
  "                                 (default: ../ix ../CertiFRI relative to --paper-dir)\n" ++
  "  --verbose                      Print per-symbol and per-path grounding matches\n" ++
  "  -h, --help                     Show this help message and exit\n"

private def parseCliArgs (args : List String) : Except String CliArgs := Id.run do
  let arr := args.toArray
  let mut acc : CliArgs := {}
  let mut i : Nat := 0
  while i < arr.size do
    let tok := arr[i]!
    if tok == "-h" || tok == "--help" then
      return .ok { acc with showHelp := true }
    else if tok == "--verbose" then
      acc := { acc with verbose := true }
      i := i + 1
    else if tok == "--paper-dir" then
      if i + 1 >= arr.size then
        return .error "Option `--paper-dir` requires a directory argument"
      acc := { acc with paperDir := arr[i + 1]! }
      i := i + 2
    else if tok == "--tex" then
      if i + 1 >= arr.size then
        return .error "Option `--tex` requires a file path argument"
      acc := { acc with texArg := arr[i + 1]! }
      i := i + 2
    else if tok == "--repos" then
      i := i + 1
      let mut rs : Array System.FilePath := #[]
      while i < arr.size && !(arr[i]!.startsWith "-") do
        rs := rs.push (arr[i]! : System.FilePath)
        i := i + 1
      acc := { acc with reposOpt := some rs.toList }
    else
      return .error s!"Unknown argument: `{tok}` (pass `--help` for usage)"
  return .ok acc

def main (args : List String) : IO UInt32 := do
  let parsed ←
    match parseCliArgs args with
    | .ok a => pure a
    | .error msg =>
      IO.eprintln s!"ERROR: {msg}"
      IO.eprintln usageText
      return 2

  if parsed.showHelp then
    IO.println usageText
    return 0

  if !(← parsed.paperDir.isDir) then
    IO.eprintln s!"ERROR: paper directory `{parsed.paperDir}` does not exist"
    return 2

  let paperDir ← IO.FS.realPath parsed.paperDir
  let texRaw : System.FilePath := parsed.texArg
  let texPath : System.FilePath :=
    if texRaw.isAbsolute then texRaw else paperDir / texRaw

  if !(← texPath.pathExists) then
    IO.eprintln s!"ERROR: {texPath} not found"
    return 2

  let repos ←
    match parsed.reposOpt with
    | some rs => pure rs
    | none => defaultRepos paperDir

  let cfg : GuardConfig := {
    paperDir := paperDir
    texPath := texPath
    repos := repos
    verbose := parsed.verbose
  }

  let report ← runAllChecks cfg
  IO.println (formatReport report parsed.verbose)
  return if report.errors.isEmpty then 0 else 1
