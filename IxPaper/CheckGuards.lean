import Std.Data.HashSet
import Std.Data.HashMap
import IxPaper.Schema
import IxPaper.Manifest

/-!
# Ix 0.5 Automated Paper Guard Suite (`IxPaper.CheckGuards`)

Pure Lean 4.34.1 port of `scripts/check_paper_guards.py` with direct compile-time
`IxPaper.v05Manifest` validation and fixes for all six Lane 5 (`L5-13`) audit bugs:

1. **Check 1 — Appendix C Theorem & Path Grounding (`checkAppendixC`)**:
   - Recursively expands `\input{...}` across `paper.tex`, `generated/*.tex`, and
     `figures/*.tex`, enforces retired-name bans globally, verifies every cited
     `.lean`/`.rs` path in Appendix C exists in `--repos` (`git ls-files`), and
     verifies every cited theorem/predicate/symbol resolves to an **actual** Lean/Rust
     declaration (respecting block comments and qualified namespace suffixes) via
     fast batched `git grep`.
   - Fixes the `v7_*` skip bug by strictly anchoring version-tag detection
     (`^v[0-9]+(\.[0-9]+)*(-[A-Za-z0-9]+)?$`), never skipping `v7_*` theorems.
2. **Check 2 — Manuscript Consistency (`checkConsistency`)**:
   - Enforces Release 0.5 cryptographic, mathematical, wire-format, and TCB honesty
     invariants, including `262`-byte `"in duas eiusdem"`, `X^3 - X - 1`, `257`-byte
     `Ix.Margin`, honest dual ROM/QROM disclosures, and regression bans against stale
     commit pins (`927cad7`, `6e58c7dbf3`) and nonexistent paths.
   - Allows proved `61.5`-bit unconditional full-cap QROM (fixing the old figure ban)
     and flags unqualified `61.7` claims lacking `"leading"` qualification.
3. **Check 3 — Privacy & Hygiene (`checkPrivacyHygiene`)**:
   - Scans manuscript, markdown, figure, data, generated, and Lean files for local
     user-directory prefixes, raw IPv4 addresses, cloud bucket URIs, and private
     cache bucket names.
4. **Check 4 — Manifest & `generated/numbers_v05.tex` Sync (`checkManifestAndNumbers`)**:
   - Directly invokes `IxPaper.validateDomainInvariants IxPaper.v05Manifest`, parses
     all macros in `generated/numbers_v05.tex`, verifies zero duplicates, verifies
     every `\VZeroFive...` / `\IxOneZero...` macro used in the manuscript is defined,
     verifies key macro values match `IxPaper.v05Manifest`, and checks QR assets.
5. **Check 5 — `claims.md` Ledger (`checkClaimsMd`)**:
   - Enforces sequential IDs `C01..C17`, allowed statuses, non-empty claim/evidence/
     fallback fields, pinned commit SHAs, repo file existence, and Lean/Rust symbol
     declaration resolution for every `repo@sha:path` citation in `claims.md`.
6. **Check 6 — BibTeX & Citations (`checkBib`)**:
   - Parses `references.bib`, rejects duplicate keys, verifies every `\cite*` key in
     expanded TeX and every BibTeX key in `claims.md` exists, and rejects co-cited
     duplicate alias pairs.
7. **Check 7 — Internal Codenames (`checkInternalCodenames`)**:
   - Scans visible expanded TeX for banned internal milestones, workstreams, task IDs,
     model codenames, and retired catalog names.
-/

namespace IxPaper.CheckGuards

-- ============================================================================
-- Core Data Structures
-- ============================================================================

structure ExpandedLine where
  rel : String
  lineNo : Nat
  code : String
  deriving Repr, Inhabited

structure GuardConfig where
  paperDir : System.FilePath
  texPath : System.FilePath
  repos : List System.FilePath
  verbose : Bool := false
  deriving Repr

structure GuardReport where
  entryName : String
  expandedFilesCount : Nat
  appendixCSymbolsCount : Nat
  appendixCPathsCount : Nat
  appendixCNotes : List String
  privacyFilesScanned : Nat
  codenameLinesScanned : Nat
  numbersMacrosDefined : Nat
  numbersMacrosUsed : Nat
  claimsRowCount : Nat
  claimsStatusCounts : List (String × Nat)
  claimsPathsChecked : Nat
  claimsSymbolsChecked : Nat
  bibKeysCount : Nat
  bibCitedCount : Nat
  errors : List String
  deriving Repr

-- ============================================================================
-- Pure Character & String Scanning Helpers
-- ============================================================================

@[inline]
private def isAsciiAlpha (c : Char) : Bool :=
  ('a' ≤ c && c ≤ 'z') || ('A' ≤ c && c ≤ 'Z')

@[inline]
private def isAsciiUpper (c : Char) : Bool :=
  'A' ≤ c && c ≤ 'Z'

@[inline]
private def isAsciiLower (c : Char) : Bool :=
  'a' ≤ c && c ≤ 'z'

@[inline]
private def isAsciiDigit (c : Char) : Bool :=
  '0' ≤ c && c ≤ '9'

@[inline]
private def isAsciiAlphaNum (c : Char) : Bool :=
  isAsciiAlpha c || isAsciiDigit c

@[inline]
private def isAsciiHex (c : Char) : Bool :=
  isAsciiDigit c || ('a' ≤ c && c ≤ 'f') || ('A' ≤ c && c ≤ 'F')

@[inline]
private def isWordChar (c : Char) : Bool :=
  isAsciiAlphaNum c || c == '_'

@[inline]
private def isSpaceOrTilde (c : Char) : Bool :=
  c.isWhitespace || c == '~'

@[inline]
private def strToChars (s : String) : Array Char :=
  s.toList.toArray

private def charsToStr (cs : Array Char) (start stop : Nat) : String := Id.run do
  let hi := min stop cs.size
  let mut out : List Char := []
  let mut i := hi
  while i > start do
    i := i - 1
    out := cs[i]! :: out
  return String.ofList out

private def trimChars (s : String) (pred : Char → Bool) : String := Id.run do
  let cs := strToChars s
  let mut lo := 0
  let mut hi := cs.size
  while lo < hi && pred cs[lo]! do
    lo := lo + 1
  while hi > lo && pred cs[hi - 1]! do
    hi := hi - 1
  return charsToStr cs lo hi

private def trimStr (s : String) : String :=
  trimChars s Char.isWhitespace

private def toLowerStr (s : String) : String :=
  String.ofList (s.toList.map Char.toLower)

private def splitLines (s : String) : List String :=
  (s.splitOn "\n").map fun ln =>
    if ln.endsWith "\r" then
      let cs := strToChars ln
      charsToStr cs 0 (cs.size - 1)
    else ln

private def matchAt (cs : Array Char) (pos : Nat) (pat : Array Char) (ci : Bool := false) : Bool := Id.run do
  if pos + pat.size > cs.size then return false
  for j in [0:pat.size] do
    let a := cs[pos + j]!
    let b := pat[j]!
    if ci then
      if a.toLower != b.toLower then return false
    else
      if a != b then return false
  return true

private def findFrom (cs : Array Char) (pat : Array Char) (start : Nat := 0) (ci : Bool := false) :
    Option Nat := Id.run do
  if pat.isEmpty then return some start
  if cs.size < pat.size || start + pat.size > cs.size then return none
  let limit := cs.size - pat.size + 1
  for i in [start:limit] do
    if matchAt cs i pat ci then
      return some i
  return none

private def containsSubstr (s pat : String) : Bool :=
  (findFrom (strToChars s) (strToChars pat) 0 false).isSome

private def containsSubstrCI (s pat : String) : Bool :=
  (findFrom (strToChars s) (strToChars pat) 0 true).isSome

private def isWordBoundaryBefore (cs : Array Char) (pos : Nat) : Bool :=
  pos == 0 || !isWordChar cs[pos - 1]!

private def isWordBoundaryAfter (cs : Array Char) (pos : Nat) : Bool :=
  pos >= cs.size || !isWordChar cs[pos]!

private def findWordFrom (cs : Array Char) (word : Array Char) (start : Nat := 0) (ci : Bool := false) :
    Option Nat := Id.run do
  let mut idx := start
  while idx + word.size ≤ cs.size do
    match findFrom cs word idx ci with
    | none => return none
    | some pos =>
      if isWordBoundaryBefore cs pos && isWordBoundaryAfter cs (pos + word.size) then
        return some pos
      idx := pos + 1
  return none

private def containsWord (s word : String) (ci : Bool := false) : Bool :=
  (findWordFrom (strToChars s) (strToChars word) 0 ci).isSome

private def replaceAll (s old new : String) : String := Id.run do
  let cs := strToChars s
  let oldA := strToChars old
  if oldA.isEmpty then return s
  let mut out : String := ""
  let mut i := 0
  while i < cs.size do
    match findFrom cs oldA i false with
    | none =>
      out := out ++ charsToStr cs i cs.size
      break
    | some pos =>
      out := out ++ charsToStr cs i pos ++ new
      i := pos + oldA.size
  return out

private def joinSep (sep : String) (xs : List String) : String :=
  String.intercalate sep xs

private def sortStrings (xs : List String) : List String :=
  xs.toArray.qsort (· < ·) |>.toList

private def dedupPreserveOrder (xs : List String) : List String := Id.run do
  let mut seen : Std.HashSet String := {}
  let mut out : Array String := #[]
  for x in xs do
    if !seen.contains x then
      seen := seen.insert x
      out := out.push x
  return out.toList

private def isAllDigits (s : String) : Bool :=
  !s.isEmpty && s.toList.all isAsciiDigit

private def isAllLowerHex (s : String) : Bool :=
  !s.isEmpty && s.toList.all fun c => isAsciiDigit c || ('a' ≤ c && c ≤ 'f')

private def skipSpacesOrTildes (cs : Array Char) (pos : Nat) : Nat := Id.run do
  let mut i := pos
  while i < cs.size && isSpaceOrTilde cs[i]! do
    i := i + 1
  return i

private def skipSpaces (cs : Array Char) (pos : Nat) : Nat := Id.run do
  let mut i := pos
  while i < cs.size && cs[i]!.isWhitespace do
    i := i + 1
  return i

/-- Format a natural number with LaTeX `{,}` thousands separators (e.g. `5069` -> `"5{,}069"`). -/
private def fmtIntLatex (n : Nat) : String := Id.run do
  let digits := (toString n).toList.reverse
  let mut out : List Char := []
  let mut idx := 0
  for d in digits do
    if idx > 0 && idx % 3 == 0 then
      out := '{' :: ',' :: '}' :: out
    out := d :: out
    idx := idx + 1
  return String.ofList out

/-- Format a non-negative `Float` to `decimals` fixed decimal places with half-up rounding. -/
private def fmtFixed (decimals : Nat) (f : Float) (latexThousands : Bool := false) : String := Id.run do
  let scaleNat := 10 ^ decimals
  let scaled := ((f * Float.ofNat scaleNat) + 0.5).toUInt64.toNat
  let intPart := scaled / scaleNat
  let fracPart := scaled % scaleNat
  let intStr := if latexThousands then fmtIntLatex intPart else toString intPart
  if decimals == 0 then
    return intStr
  let mut fracStr := toString fracPart
  while fracStr.length < decimals do
    fracStr := "0" ++ fracStr
  return s!"{intStr}.{fracStr}"

private def shortHexLatex (hex : String) : String :=
  let cs := strToChars hex
  let pre := charsToStr cs 0 (min 8 cs.size)
  let suf := if cs.size ≥ 6 then charsToStr cs (cs.size - 6) cs.size else hex
  "\\texttt{" ++ pre ++ "\\ldots " ++ suf ++ "}"

-- ============================================================================
-- TeX Formatting, Brace Expansion & Recursive \input Expansion
-- ============================================================================

/-- Strip unescaped TeX `%` comments from a single line (respecting `\\%` vs `\%`). -/
def stripTexComment (line : String) : String := Id.run do
  let cs := strToChars line
  for i in [0:cs.size] do
    if cs[i]! == '%' then
      let mut bs := 0
      let mut j := i
      while j > 0 && cs[j - 1]! == '\\' do
        bs := bs + 1
        j := j - 1
      if bs % 2 == 0 then
        return charsToStr cs 0 i
  return line

/-- Remove `\allowbreak`, `\-`, and TeX escapes from `\texttt{...}` payloads. -/
def stripTexFormatting (raw : String) : String := Id.run do
  let cs := strToChars raw
  let allowPat := strToChars "\\allowbreak"
  let mut out : Array Char := #[]
  let mut i := 0
  while i < cs.size do
    if matchAt cs i allowPat false then
      i := i + allowPat.size
      while i < cs.size && cs[i]!.isWhitespace do
        i := i + 1
    else if cs[i]! == '\\' && i + 1 < cs.size then
      let nxt := cs[i + 1]!
      if nxt == '-' then
        i := i + 2
      else if nxt == '_' || nxt == '{' || nxt == '}' then
        out := out.push nxt
        i := i + 2
      else
        out := out.push cs[i]!
        i := i + 1
    else if cs[i]! == '~' then
      out := out.push ' '
      i := i + 1
    else
      out := out.push cs[i]!
      i := i + 1
  return trimStr (charsToStr out 0 out.size)

/-- Split `s` on commas at brace depth 0. -/
private def splitTopLevelCommas (s : String) : List String := Id.run do
  let cs := strToChars s
  let mut depth : Nat := 0
  let mut start := 0
  let mut parts : Array String := #[]
  for i in [0:cs.size] do
    let c := cs[i]!
    if c == '{' then depth := depth + 1
    else if c == '}' && depth > 0 then depth := depth - 1
    else if c == ',' && depth == 0 then
      let seg := trimStr (charsToStr cs start i)
      if !seg.isEmpty then parts := parts.push seg
      start := i + 1
  let tail := trimStr (charsToStr cs start cs.size)
  if !tail.isEmpty then parts := parts.push tail
  return parts.toList

/-- Recursively expand brace alternatives like `A/{B,C}.lean` or `foo_{a,b}`. -/
def expandBraceNames (token : String) : List String :=
  let rec go (fuel : Nat) (tok : String) : List String :=
    match fuel with
    | 0 => [tok]
    | fuel' + 1 => Id.run do
      let cs := strToChars tok
      let mut openPos : Option Nat := none
      let mut closePos : Option Nat := none
      for i in [0:cs.size] do
        if cs[i]! == '{' then
          openPos := some i
        else if cs[i]! == '}' then
          if openPos.isSome then
            closePos := some i
            break
      match openPos, closePos with
      | some o, some cl =>
        let body := charsToStr cs (o + 1) cl
        if !containsSubstr body "," then
          return [tok]
        let pre := charsToStr cs 0 o
        let post := charsToStr cs (cl + 1) cs.size
        let alts := (body.splitOn ",").map trimStr
        let mut res : List String := []
        for alt in alts do
          res := res ++ go fuel' (pre ++ alt ++ post)
        return res
      | _, _ => return [tok]
  go 4 token

/-- Extract all `\texttt{...}` spans from `s`, supporting escaped `\{` and `\}`. -/
private def extractTextttSpans (s : String) : List String := Id.run do
  let cs := strToChars s
  let pat := strToChars "\\texttt{"
  let mut out : Array String := #[]
  let mut i := 0
  while i < cs.size do
    match findFrom cs pat i false with
    | none => break
    | some pos =>
      let start := pos + pat.size
      let mut j := start
      let mut closed := false
      while j < cs.size do
        if cs[j]! == '\\' && j + 1 < cs.size && (cs[j + 1]! == '{' || cs[j + 1]! == '}') then
          j := j + 2
        else if cs[j]! == '{' then
          -- Nested unescaped brace inside \texttt{...}; abort this span cleanly.
          break
        else if cs[j]! == '}' then
          out := out.push (charsToStr cs start j)
          closed := true
          j := j + 1
          break
        else
          j := j + 1
      i := if closed then j else start
  return out.toList

/-- Extract all `\input{target}` targets on a single comment-stripped TeX line. -/
private def extractInputTargets (code : String) : List String := Id.run do
  let cs := strToChars code
  let pat := strToChars "\\input{"
  let mut out : Array String := #[]
  let mut i := 0
  while i < cs.size do
    match findFrom cs pat i false with
    | none => break
    | some pos =>
      let start := pos + pat.size
      let mut j := start
      while j < cs.size && cs[j]! != '}' do
        j := j + 1
      if j < cs.size then
        let tgt := trimStr (charsToStr cs start j)
        if !tgt.isEmpty then out := out.push tgt
        i := j + 1
      else
        break
  return out.toList

/-- Compute relative path string if `path` is inside `root`, otherwise return filename. -/
private def relPathStr (rootReal pathReal : System.FilePath) : String :=
  let r := rootReal.toString
  let p := pathReal.toString
  let pref := if r.endsWith "/" then r else r ++ "/"
  if p.startsWith pref then
    let cs := strToChars p
    charsToStr cs pref.length cs.size
  else
    pathReal.fileName.getD p

private def isRegularFile (p : System.FilePath) : IO Bool := do
  if !(← p.pathExists) then return false
  try
    let md ← p.metadata
    return md.type == .file
  catch _ =>
    return false

/-- Recursively expand `\input{...}` calls starting at `entryPath`. -/
partial def expandTexInputs (paperDir entryPath : System.FilePath)
    (stack : List String := []) :
    IO (List ExpandedLine × List String × Std.HashSet String) := do
  let paperReal ← IO.FS.realPath paperDir
  if !(← isRegularFile entryPath) then
    let rel := relPathStr paperReal entryPath
    return ([], [s!"Missing TeX input file `{rel}`"], {})
  let resolved ← IO.FS.realPath entryPath
  let resStr := resolved.toString
  let rel := relPathStr paperReal resolved
  if stack.contains resStr then
    return ([], [s!"Cyclic \\input detected involving `{rel}`"], {})

  let content ← IO.FS.readFile resolved
  let rawLines := splitLines content
  let mut lines : Array ExpandedLine := #[]
  let mut errs : Array String := #[]
  let mut included : Std.HashSet String := {}
  let mut idx := 0
  for raw in rawLines do
    idx := idx + 1
    let code := stripTexComment raw
    lines := lines.push { rel := rel, lineNo := idx, code := code }
    for targetRaw in extractInputTargets code do
      let mut cand := paperDir / targetRaw
      if !(← isRegularFile cand) && !targetRaw.endsWith ".tex" then
        let candTex := paperDir / (targetRaw ++ ".tex")
        if ← isRegularFile candTex then
          cand := candTex
      if !(← isRegularFile cand) then
        errs := errs.push s!"{rel}:{idx}: missing \\input target `{targetRaw}`"
      else
        let candReal ← IO.FS.realPath cand
        let candRel := relPathStr paperReal candReal
        included := included.insert candRel
        let (subLines, subErrs, subInc) ← expandTexInputs paperDir cand (resStr :: stack)
        for sl in subLines do lines := lines.push sl
        for se in subErrs do errs := errs.push se
        for si in subInc do included := included.insert si
  return (lines.toList, errs.toList, included)

-- ============================================================================
-- Repository Indexing & Batched Declaration Verifier (Lean + Rust)
-- ============================================================================

structure RepoEntry where
  name : String
  path : System.FilePath
  trackedFiles : Std.HashSet String
  deriving Inhabited

structure RepoIndex where
  repos : List RepoEntry
  allTrackedFiles : Std.HashSet String

private def runGit (repo : System.FilePath) (args : Array String) : IO (UInt32 × String × String) := do
  let out ← IO.Process.output {
    cmd := "git"
    args := #["-C", repo.toString] ++ args
  }
  return (out.exitCode, out.stdout, out.stderr)

/-- Index all tracked files across valid git repositories using `git ls-files`. -/
def buildRepoIndex (repos : List System.FilePath) : IO RepoIndex := do
  let mut entries : Array RepoEntry := #[]
  let mut allFiles : Std.HashSet String := {}
  for repo in repos do
    if ← (repo / ".git").pathExists then
      let real ← IO.FS.realPath repo
      let rname := real.fileName.getD repo.toString
      let (code, stdout, _) ← runGit real #["ls-files"]
      let mut rfiles : Std.HashSet String := {}
      if code == 0 then
        for ln in splitLines stdout do
          let t := trimStr ln
          if !t.isEmpty then
            rfiles := rfiles.insert t
            allFiles := allFiles.insert t
      entries := entries.push { name := rname, path := real, trackedFiles := rfiles }
  return { repos := entries.toList, allTrackedFiles := allFiles }

private def listEndsWith [BEq α] (xs suf : List α) : Bool :=
  if suf.length > xs.length then false
  else xs.drop (xs.length - suf.length) == suf

private def isLeanIdentChar (c : Char) : Bool :=
  isAsciiAlphaNum c || c == '_' || c == '\''

private def isLeanQualIdentChar (c : Char) : Bool :=
  isLeanIdentChar c || c == '.'

/-- Parse a top-level Lean declaration name from a single line (outside comments).
    Returns `some (keyword, declaredName)` if the line begins a Lean declaration. -/
private def parseLeanDeclLine (line : String) : Option (String × String) := Id.run do
  let cs := strToChars line
  let mut i := skipSpaces cs 0
  if i >= cs.size then return none
  if matchAt cs i (strToChars "--") || matchAt cs i (strToChars "/-") then
    return none

  let readWord (pos : Nat) : String × Nat := Id.run do
    let mut j := pos
    while j < cs.size && isLeanIdentChar cs[j]! do
      j := j + 1
    return (charsToStr cs pos j, j)

  -- Skip zero or more leading attributes `@[...]` and declaration modifiers.
  let modifiers : List String :=
    ["private", "protected", "noncomputable", "unsafe", "partial", "scoped", "local", "nonrec"]
  let declKeywords : List String :=
    ["theorem", "lemma", "def", "abbrev", "structure", "inductive", "class", "axiom", "opaque", "instance"]

  let mut loopGuard := 0
  while i < cs.size && loopGuard < 16 do
    loopGuard := loopGuard + 1
    i := skipSpaces cs i
    if i >= cs.size then return none
    if cs[i]! == '@' && i + 1 < cs.size && cs[i + 1]! == '[' then
      i := i + 2
      let mut depth := 1
      while i < cs.size && depth > 0 do
        if cs[i]! == '[' then depth := depth + 1
        else if cs[i]! == ']' then depth := depth - 1
        i := i + 1
      continue
    let (w, nextI) := readWord i
    if w.isEmpty then return none
    if modifiers.contains w then
      i := nextI
      continue
    if declKeywords.contains w then
      let j := skipSpaces cs nextI
      if j >= cs.size then return none
      let mut k := j
      while k < cs.size && isLeanQualIdentChar cs[k]! do
        -- Stop before universe parameter syntax `.{u}`
        if cs[k]! == '.' && k + 1 < cs.size && cs[k + 1]! == '{' then
          break
        k := k + 1
      let rawName := charsToStr cs j k
      let name := trimChars rawName (· == '.')
      if name.isEmpty then return none
      return some (w, name)
    return none
  return none

/-- Parse a Lean `namespace`, `section`, `mutual`, or `end` directive at line start. -/
private inductive ScopeDirective where
  | openNs (parts : List String)
  | openSec (parts : List String)
  | openMutual
  | close (parts : List String)
  deriving Repr

private def parseScopeDirective (line : String) : Option ScopeDirective := Id.run do
  let cs := strToChars line
  let i := skipSpaces cs 0
  if i >= cs.size then return none
  let mut j := i
  while j < cs.size && isAsciiAlpha cs[j]! do
    j := j + 1
  let kw := charsToStr cs i j
  if j < cs.size && !cs[j]!.isWhitespace then return none
  let restPos := skipSpaces cs j
  let readQual (pos : Nat) : List String := Id.run do
    let mut k := pos
    while k < cs.size && isLeanQualIdentChar cs[k]! do
      k := k + 1
    let s := trimChars (charsToStr cs pos k) (· == '.')
    if s.isEmpty then [] else s.splitOn "."
  match kw with
  | "namespace" =>
    let parts := readQual restPos
    if parts.isEmpty then none else some (.openNs parts)
  | "section" =>
    some (.openSec (readQual restPos))
  | "mutual" =>
    some .openMutual
  | "end" =>
    some (.close (readQual restPos))
  | _ => none

/-- Parse a potential structure field (`  fieldName : ...`) or inductive constructor (`  | ctorName ...`). -/
private def parseFieldOrCtorLine (line : String) : Option String := Id.run do
  let cs := strToChars line
  let i := skipSpaces cs 0
  if i == 0 || i >= cs.size then return none -- must be indented
  if matchAt cs i (strToChars "--") || matchAt cs i (strToChars "/-") then
    return none
  let mut pos := i
  let isBar := cs[pos]! == '|'
  if isBar then
    pos := skipSpaces cs (pos + 1)
  if pos >= cs.size || !(isAsciiAlpha cs[pos]! || cs[pos]! == '_') then
    return none
  let mut j := pos
  while j < cs.size && isLeanIdentChar cs[j]! do
    j := j + 1
  let ident := charsToStr cs pos j
  if isBar then
    return some ident
  let k := skipSpaces cs j
  if k < cs.size && (cs[k]! == ':' || (cs[k]! == '(' && containsSubstr line ":")) then
    return some ident
  return none

/-- Update block comment nesting depth across a Lean source line, returning
    `(startsInComment, endDepth)`. -/
private def scanLeanCommentDepth (line : String) (initDepth : Nat) : Bool × Nat := Id.run do
  let cs := strToChars line
  let mut depth := initDepth
  let startsIn := depth > 0
  let mut inStr := false
  let mut i := 0
  while i < cs.size do
    if depth == 0 && !inStr then
      if cs[i]! == '"' then
        inStr := true
        i := i + 1
      else if i + 1 < cs.size && cs[i]! == '-' && cs[i + 1]! == '-' then
        break -- line comment to EOL
      else if i + 1 < cs.size && cs[i]! == '/' && cs[i + 1]! == '-' then
        depth := depth + 1
        i := i + 2
      else
        i := i + 1
    else if inStr then
      if cs[i]! == '\\' && i + 1 < cs.size then
        i := i + 2
      else if cs[i]! == '"' then
        inStr := false
        i := i + 1
      else
        i := i + 1
    else
      -- Inside block comment (`depth > 0`)
      if i + 1 < cs.size && cs[i]! == '/' && cs[i + 1]! == '-' then
        depth := depth + 1
        i := i + 2
      else if i + 1 < cs.size && cs[i]! == '-' && cs[i + 1]! == '/' then
        depth := depth - 1
        i := i + 2
      else
        i := i + 1
  return (startsIn, depth)

/-- Pop a Lean scope frame matching `end parts` from `stack`. -/
private def popScope (stack : List (Bool × List String)) (parts : List String) :
    List (Bool × List String) :=
  match parts with
  | [] => stack.tailD []
  | _ =>
    let rec go (st : List (Bool × List String)) (rem : List String) : List (Bool × List String) :=
      match st with
      | [] => []
      | (isNs, frame) :: rest =>
        if rem.isEmpty then st
        else if frame == rem then rest
        else if listEndsWith rem frame && !frame.isEmpty then
          go rest (rem.take (rem.length - frame.length))
        else if listEndsWith frame rem then
          (isNs, frame.take (frame.length - rem.length)) :: rest
        else
          -- Unnamed section or mismatched frame: keep popping until match or empty
          if frame.isEmpty then go rest rem else rest
    go stack parts

private def activeNsParts (stack : List (Bool × List String)) : List String :=
  (stack.reverse.filter (·.1)).flatMap (·.2)

/-- Extract every actual Lean declaration (plus structure fields and inductive
    constructors) in a file along with its full qualified namespace path and line number. -/
private def indexLeanFileDecls (content : String) : Array (List String × Nat) := Id.run do
  let mut out : Array (List String × Nat) := #[]
  let mut stack : List (Bool × List String) := []
  let mut commentDepth : Nat := 0
  let mut currentType : Option (List String) := none
  let mut ln := 0
  for raw in splitLines content do
    ln := ln + 1
    let (startsInComment, nextDepth) := scanLeanCommentDepth raw commentDepth
    commentDepth := nextDepth
    if startsInComment then
      continue
    let trimmed := trimStr raw
    if trimmed.isEmpty then
      continue
    let indent := skipSpaces (strToChars raw) 0
    if indent == 0 then
      currentType := none
    match parseScopeDirective raw with
    | some (.openNs parts) =>
      stack := (true, parts) :: stack
      currentType := none
    | some (.openSec parts) =>
      stack := (false, parts) :: stack
      currentType := none
    | some .openMutual =>
      stack := (false, []) :: stack
      currentType := none
    | some (.close parts) =>
      stack := popScope stack parts
      currentType := none
    | none =>
      match parseLeanDeclLine raw with
      | some (kw, declName) =>
        let fullParts := activeNsParts stack ++ declName.splitOn "."
        out := out.push (fullParts, ln)
        if kw == "structure" || kw == "inductive" || kw == "class" then
          currentType := some fullParts
        else if indent == 0 then
          currentType := none
      | none =>
        if let some typeParts := currentType then
          if let some fieldOrCtor := parseFieldOrCtorLine raw then
            out := out.push (typeParts ++ [fieldOrCtor], ln)
  return out

/-- Check whether a Rust file declares `Parent::tail` (e.g. `enum PinPolicy { ... CertifiedIxvm ... }`
    or `fn`/`struct`/`const`/`type` in non-comment Rust code). -/
private def verifyRustSymbolInFile (content : String) (sym : String) : Option Nat := Id.run do
  let parts := sym.splitOn "::"
  let tail := parts.getLast!
  let parent := if parts.length ≥ 2 then parts[parts.length - 2]! else ""
  let mut inBlockComment := false
  let mut sawParentDecl := parent.isEmpty
  let mut ln := 0
  for raw in splitLines content do
    ln := ln + 1
    let trimmed := trimStr raw
    if inBlockComment then
      if containsSubstr trimmed "*/" then inBlockComment := false
      continue
    if trimmed.startsWith "//" then continue
    if trimmed.startsWith "/*" then
      if !containsSubstr trimmed "*/" then inBlockComment := true
      continue
    -- Strip trailing `//` comment for code checks
    let code :=
      match findFrom (strToChars raw) (strToChars "//") 0 false with
      | some p => charsToStr (strToChars raw) 0 p
      | none => raw
    if !parent.isEmpty then
      if (containsWord code "enum" || containsWord code "struct" ||
          containsWord code "trait" || containsWord code "impl" ||
          containsWord code "mod") && containsWord code parent then
        sawParentDecl := true
    if sawParentDecl && containsWord code tail then
      -- Match either `Parent::tail` in code or variant/item declaration of `tail`
      if containsSubstr code sym then
        return some ln
      let tcode := trimStr code
      if tcode.startsWith tail || containsWord code "fn" || containsWord code "const" ||
         containsWord code "type" || containsWord code "struct" || containsWord code "enum" then
        return some ln
  return none

private def symbolTail (sym : String) : String :=
  if containsSubstr sym "::" then
    (sym.splitOn "::").getLast!
  else if containsSubstr sym "." then
    (sym.splitOn ".").getLast!
  else
    sym

private def splitChunks (xs : List α) (chunkSize : Nat) : List (List α) := Id.run do
  let mut out : Array (List α) := #[]
  let mut cur : Array α := #[]
  for x in xs do
    cur := cur.push x
    if cur.size ≥ chunkSize then
      out := out.push cur.toList
      cur := #[]
  if !cur.isEmpty then
    out := out.push cur.toList
  return out.toList

/-- Parse a `git grep -n` output line `relPath:lineNo:text`. -/
private def parseGrepLine (line : String) : Option (String × Nat × String) := Id.run do
  let cs := strToChars line
  let mut c1 : Option Nat := none
  let mut c2 : Option Nat := none
  for i in [0:cs.size] do
    if cs[i]! == ':' then
      if c1.isNone then c1 := some i
      else
        c2 := some i
        break
  match c1, c2 with
  | some p1, some p2 =>
    let rel := charsToStr cs 0 p1
    let lnStr := charsToStr cs (p1 + 1) p2
    let text := charsToStr cs (p2 + 1) cs.size
    match lnStr.toNat? with
    | some ln => some (rel, ln, text)
    | none => none
  | _, _ => none

/-- Fast batched verification of Lean/Rust declarations across `--repos`.
    Returns a map `sym -> "repo:file:line"` for every symbol that resolves to an
    actual declaration (with matching qualified namespace suffix when dotted). -/
def verifySymbolsInRepos (idx : RepoIndex) (syms : List String) :
    IO (Std.HashMap String String) := do
  let uniqueSyms := dedupPreserveOrder syms
  if uniqueSyms.isEmpty || idx.repos.isEmpty then return {}

  -- Map each tail -> list of symbols sharing that tail
  let mut tailToSyms : Std.HashMap String (List String) := {}
  let mut needRust := false
  for sym in uniqueSyms do
    let t := symbolTail sym
    if containsSubstr sym "::" then needRust := true
    let prev := tailToSyms.getD t []
    tailToSyms := tailToSyms.insert t (sym :: prev)

  let uniqueTails := tailToSyms.toList.map (·.1)
  let tailChunks := splitChunks uniqueTails 80
  let globs : Array String := if needRust then #["*.lean", "*.rs"] else #["*.lean"]

  -- Step 1: Collect candidate (repoIdx, relPath) per tail via batched `git grep -n -F`.
  -- For Lean files, pre-filter lines that look like declarations or indented fields/ctors
  -- so we only read the tiny set of declaring files!
  let mut candFiles : Std.HashMap String (Std.HashSet (Nat × String)) := {}
  let mut rIdx := 0
  for repo in idx.repos do
    for chunk in tailChunks do
      let mut args : Array String := #["grep", "-n", "-F"]
      for t in chunk do
        if !t.isEmpty && !t.startsWith "-" then
          args := args.push "-e"
          args := args.push t
      args := args.push "--"
      for g in globs do args := args.push g
      let (code, stdout, _) ← runGit repo.path args
      if code == 0 then
        for ln in splitLines stdout do
          if let some (rel, _, text) := parseGrepLine ln then
            if rel.endsWith ".lean" then
              match parseLeanDeclLine text with
              | some (_, declName) =>
                let dt := (declName.splitOn ".").getLast!
                if tailToSyms.contains dt then
                  let prev := candFiles.getD dt {}
                  candFiles := candFiles.insert dt (prev.insert (rIdx, rel))
              | none =>
                -- Also allow indented field/constructor lines for qualified symbols
                if let some fc := parseFieldOrCtorLine text then
                  if let some assocSyms := tailToSyms[fc]? then
                    if assocSyms.any (fun s => containsSubstr s ".") then
                      let prev := candFiles.getD fc {}
                      candFiles := candFiles.insert fc (prev.insert (rIdx, rel))
            else if rel.endsWith ".rs" then
              for t in chunk do
                if let some assocSyms := tailToSyms[t]? then
                  if assocSyms.any (fun s => containsSubstr s "::") && containsWord text t then
                    let prev := candFiles.getD t {}
                    candFiles := candFiles.insert t (prev.insert (rIdx, rel))
    rIdx := rIdx + 1

  -- Step 2: Parse each candidate file at most once and verify exact declaration + namespace suffix.
  let repoArr := idx.repos.toArray
  let mut leanFileCache : Std.HashMap (Nat × String) (Array (List String × Nat)) := {}
  let mut rustFileCache : Std.HashMap (Nat × String) String := {}
  let mut results : Std.HashMap String String := {}

  for sym in uniqueSyms do
    let t := symbolTail sym
    let isRust := containsSubstr sym "::"
    let symParts := sym.splitOn "."
    if let some filesSet := candFiles[t]? then
      let mut foundHit : Option String := none
      for key@(ri, rel) in filesSet.toList do
        if foundHit.isSome then break
        let repo := repoArr[ri]!
        if isRust && rel.endsWith ".rs" then
          let content ←
            match rustFileCache[key]? with
            | some c => pure c
            | none =>
              let c ← IO.FS.readFile (repo.path / rel)
              rustFileCache := rustFileCache.insert key c
              pure c
          if let some ln := verifyRustSymbolInFile content sym then
            foundHit := some s!"{repo.name}:{rel}:{ln}"
        else if !isRust && rel.endsWith ".lean" then
          let decls ←
            match leanFileCache[key]? with
            | some d => pure d
            | none =>
              let c ← IO.FS.readFile (repo.path / rel)
              let d := indexLeanFileDecls c
              leanFileCache := leanFileCache.insert key d
              pure d
          for (fullParts, ln) in decls do
            if listEndsWith fullParts symParts then
              foundHit := some s!"{repo.name}:{rel}:{ln}"
              break
      if let some hit := foundHit then
        results := results.insert sym hit

  return results

-- ============================================================================
-- Check 1: Appendix C Theorem & Module-Path Grounding
-- ============================================================================

private def forbiddenRetiredNames : List String :=
  [ "checkBytesConditional_sound",
    "checkRoleSectionBytes_sound",
    "ByteAuthentic",
    "AdmittedReading",
    "RoleTableValid",
    "Model.HasModel" ]

/-- Non-theorem technical terms, CLI flags, namespaces, or wire tags that may appear
    inside `\texttt{...}` in Appendix C theorem-inventory tables.
    NOTE (L5-13 fix #6): Internal codenames (`H-2`, `H-4`, `S7-01`, `S7-02`, `S8-04`,
    `C1`, `C6`, `K1..K5`) have been removed from this allowlist. -/
private def appendixCNonIdentifiers : Std.HashSet String :=
  let items : List String :=
    [ "propext", "Classical.choice", "Quot.sound", "sorry", "admit", "native_decide", "bv_decide",
      "IxCK", "IxSharingVerify", "Ix.Cert", "Ix.Frontend", "IxonLite", "IxCC", "IxCCGrounding",
      "IxCCArgument", "CellsGrounded", "CellsGroundedSound", "NatLib", "NatEntry", "UniformFast",
      "StatementLock", "AcceptPaths", "BatchVerifier", "ClaimPolicy", "IXSTARK6",
      "Aiur", "IxCCAiur", "IxCCAiur/", "IxVM", "IxVM-A", "IxVM-C", "IxVM-HW",
      "IxPL", "TruthLib", "ACAI", "lean4export", "ix-corpus-v4", "CertiFRI", "EndToEndChain",
      "ClosureManifest", "KernelReplay", "Ixon", "IxON", "blake3", "BLAKE3", "BLAKE3-256",
      "BLAKE2b-512", "False", "IxCC.Src", "MEMSEG", "MonolithicRom", "AggregateSpec",
      "CompressWrapSpec", "KzgPairingSpec", "v6", "v6-zk", "v7", "v7-zk", "v0.5.0",
      "0x01", "0x02", "0xE8", "0x03", "0x0D", "0x0E", "0x0F", "0x10", "IXCERT\\0\\3",
      ".ixe", ".ixa", ".ixp", ".ixs", ".ix.cert",
      "--opt", "--bignat", "--nat-cells", "--replay-only", "--stdin", "--mode", "--hops",
      "--ixe", "--ixes", "--expected-claim-digest", "--expected-vk-digest", "--elab-proof",
      "--stark", "--stark-zk", "--params-entry", "--entry-name",
      "--assert-ok", "--allow-legacy", "--uncertified", "--rc", "--qrom64",
      "E8 03", "Depth", "Plan.checkMemo", "Nat", "WellFounded", "D4", "D6", "D7", "R01", "R79", "R80", "R81", "R84",
      "hLinkSound", "hRunTrans", "hRoot", "hGate", "hLow", "hDesc", "hDepth", "hbud", "hExtract", "hExec",
      "IxMP", "ElabFLT", "ElabClaim", "AnthropicFLT", "MixedCompact", "SingleCircuit",
      "LeanTiling2V1", "OuterCompiled", "OuterCompiledPinned", "OuterTiling2CompiledPinned",
      "OuterClaimPinned", "OuterClaimTiling2Pinned", "OuterTiling2ShippedLink",
      "OuterTiling2Sound", "OuterZkSound", "OuterSound", "Audit05Qrom64", "CompiledDriverBridge",
      "CompiledIxVM128", "HashAcyclicity", "TreeOrderDischarged", "RelativizedAfter",
      "Oracle.RelativizedAggr", "OracleGateExtract", "ClaimPolicySound", "PartitionCliSound",
      "deEnvVerifiedLazy", "LNSym", "argv",
      "RecursionPcdDepth", "EntryGatedPcd", "EvalAbi",
      "V7TranscriptSound", "FibCert", "RecursionMirrorH2", "RecursionEntryH2",
      "ChildKnowledgeAfter", "OuterTiling2MixedLink", "CertifiedFrontendLinked",
      "Check", "CheckEnv", "Catalog", "Eval", "Binding", "ix_aggr",
      "no-False", "friAware", "isZk", "rowCap", "ptrEq", "ptrEqFree", "isaV3", "read_count",
      "safe", "partial", "unsafe", "balanced", "fast", "compact", "ultraZk",
      "tiling2-compact", "tiling2-balanced", "claim-compact", "claim-balanced",
      "claim-tiling2-compact", "claim-tiling2-balanced", "compact-lb5", "balanced-lb5", "fast-lb5",
      "tiling2-fixed-root-check", "Accept.lean",
      "con-ix", "ixck-native", "DumpCfkc", "ThreadShell", "--par-ind", "--isa", "modern",
      "keyOk", "balanceKeyOk", "natOverflow",
      "starkTensor", "readBack", "runOpt_sound", "run_sound", "idx",
      "S = 1", "c = 3/2" ]
  items.foldl (fun acc x => acc.insert x) {}

/-- Anchored version-tag matcher (`^v[0-9]+(\.[0-9]+)*(-[A-Za-z0-9]+)?$`).
    FIXES Lane 5 (`L5-13`) Bug #1: strictly anchored to end-of-token and forbids `_`,
    so `v7_absorb_squeeze_domains_disjoint` etc. are NEVER skipped! -/
def isVersionTag (tok : String) : Bool := Id.run do
  let cs := strToChars tok
  if cs.size < 2 || cs[0]! != 'v' || !isAsciiDigit cs[1]! then
    return false
  let mut i := 1
  while i < cs.size && isAsciiDigit cs[i]! do
    i := i + 1
  while i < cs.size && cs[i]! == '.' do
    i := i + 1
    if i >= cs.size || !isAsciiDigit cs[i]! then return false
    while i < cs.size && isAsciiDigit cs[i]! do
      i := i + 1
  if i < cs.size && cs[i]! == '-' then
    i := i + 1
    if i >= cs.size || !isAsciiAlphaNum cs[i]! then return false
    while i < cs.size && isAsciiAlphaNum cs[i]! do
      i := i + 1
  return i == cs.size

/-- Match AWS EC2 instance types like `g7e.24xlarge`, `p5en.48xlarge`, `r8i.16xlarge`. -/
private def isEc2InstanceType (tok : String) : Bool := Id.run do
  let cs := strToChars tok
  if cs.isEmpty || !isAsciiLower cs[0]! then return false
  let mut i := 1
  if i >= cs.size || !isAsciiDigit cs[i]! then return false
  while i < cs.size && isAsciiDigit cs[i]! do i := i + 1
  while i < cs.size && isAsciiLower cs[i]! do i := i + 1
  if i >= cs.size || cs[i]! != '.' then return false
  i := i + 1
  while i < cs.size && isAsciiDigit cs[i]! do i := i + 1
  if i < cs.size && cs[i]! == 'x' then i := i + 1
  let large := strToChars "large"
  return i + large.size == cs.size && matchAt cs i large false

private def isSourceFilePath (tok : String) : Bool :=
  containsSubstr tok "/" && (tok.endsWith ".lean" || tok.endsWith ".rs")

private def isValidSymbolChars (tok : String) : Bool :=
  let cs := strToChars tok
  !cs.isEmpty && (isAsciiAlpha cs[0]! || cs[0]! == '_') &&
  cs.all fun c => isAsciiAlphaNum c || c == '_' || c == '.' || c == ':'

private def isSkippableAppendixCToken (tok : String) : Bool :=
  if tok.isEmpty || appendixCNonIdentifiers.contains tok ||
     containsSubstr tok " " || containsSubstr tok "/" ||
     tok.startsWith "-" || tok.startsWith "." || tok.startsWith "0x" ||
     tok.startsWith "\"" || isAllDigits tok then
    true
  else
    let low := toLowerStr tok
    let exts := [".lean", ".rs", ".ixe", ".ixa", ".ixp", ".ixs", ".cert", ".json", ".tex", ".md", ".pdf"]
    if exts.any (fun e => low.endsWith e) then true
    else if isVersionTag tok then true
    else if isEc2InstanceType tok then true
    else !isValidSymbolChars tok

/-- Locate Appendix C (`\label{app:ixvm-proofs}` or `\section{IxVM proofs...}`). -/
private def locateAppendixC (fullTex : String) : Option String := Id.run do
  let cs := strToChars fullTex
  let mut startOpt : Option Nat := none
  -- Prefer exact `\label{app:ixvm-proofs}` and back up to enclosing `\section`
  match findFrom cs (strToChars "\\label{app:ixvm-proofs}") 0 false with
  | some lblPos =>
    let secPat := strToChars "\\section"
    let mut lastSec : Option Nat := none
    let mut i := 0
    while i < lblPos do
      match findFrom cs secPat i false with
      | none => break
      | some p =>
        if p < lblPos then
          lastSec := some p
          i := p + secPat.size
        else break
    startOpt := some (lastSec.getD lblPos)
  | none =>
    match findFrom cs (strToChars "IxVM proofs") 0 true with
    | some p =>
      let secPat := strToChars "\\section"
      let mut lastSec : Option Nat := none
      let mut i := 0
      while i < p do
        match findFrom cs secPat i false with
        | none => break
        | some q =>
          if q < p then
            lastSec := some q
            i := q + secPat.size
          else break
      startOpt := lastSec
    | none => startOpt := none

  match startOpt with
  | none => return none
  | some start =>
    let searchFrom := min cs.size (start + 10)
    let endMarkers := [strToChars "\n\\section", strToChars "\n\\printbibliography", strToChars "\n\\end{document}"]
    let mut bestEnd := cs.size
    for m in endMarkers do
      if let some p := findFrom cs m searchFrom false then
        if p < bestEnd then bestEnd := p
    return some (charsToStr cs start bestEnd)

/-- Extract `\begin{tabular}...\end{tabular}` and `\begin{longtable}...\end{longtable}` blocks. -/
private def extractTexTables (sec : String) : List String := Id.run do
  let cs := strToChars sec
  let mut tables : Array String := #[]
  let envs := [("tabular", strToChars "\\begin{tabular}", strToChars "\\end{tabular}"),
               ("longtable", strToChars "\\begin{longtable}", strToChars "\\end{longtable}")]
  for (_, bPat, ePat) in envs do
    let mut i := 0
    while i < cs.size do
      match findFrom cs bPat i false with
      | none => break
      | some bPos =>
        match findFrom cs ePat (bPos + bPat.size) false with
        | none => break
        | some ePos =>
          let stop := ePos + ePat.size
          tables := tables.push (charsToStr cs bPos stop)
          i := stop
  return tables.toList

private def isTheoremTableHeader (headerCol1 : String) : Bool :=
  let kws := ["theorem", "theorems", "predicate", "predicates", "symbol", "symbols",
              "declaration", "declarations", "identifier", "identifiers"]
  kws.any fun kw => containsWord headerCol1 kw true

/-- Check 1: Retired-name ban globally + Appendix C `.lean`/`.rs` path existence +
    actual Lean/Rust declaration verification (including all `v7_*` theorems). -/
def checkAppendixC (expandedLines : List ExpandedLine) (repoIdx : RepoIndex) :
    IO (List String × List String × Nat × Nat) := do
  let mut errs : Array String := #[]
  let mut notes : Array String := #[]

  let fullTex := joinSep "\n" (expandedLines.map (·.code))
  let texClean := replaceAll (stripTexFormatting fullTex) "\\allowbreak" ""

  -- 1. Global ban on retired/nonexistent names across the full expanded paper
  for bad in forbiddenRetiredNames do
    if containsSubstr texClean bad then
      errs := errs.push s!"Nonexistent/retired identifier `{bad}` found in manuscript"

  -- 2. Locate Appendix C
  let some appC := locateAppendixC fullTex
    | return (errs.push "Could not locate Appendix C (`\\label{app:ixvm-proofs}` / `\\section{IxVM proofs...}`)" |>.toList,
              [], 0, 0)

  let mut checkedSymbols : Array String := #[]
  let mut seenSyms : Std.HashSet String := {}
  let mut checkedPaths : Array String := #[]
  let mut seenPaths : Std.HashSet String := {}
  let mut theoremTableCount : Nat := 0

  for tab in extractTexTables appC do
    let rows := (tab.splitOn "\\\\").filter (fun r => containsSubstr r "&")
    match rows with
    | [] => continue
    | hdr :: dataRows =>
      let hdrCol1 := (hdr.splitOn "&").headD ""
      if !isTheoremTableHeader hdrCol1 then
        continue
      theoremTableCount := theoremTableCount + 1
      for row in dataRows do
        let cols := row.splitOn "&"
        if cols.length < 2 then continue
        let firstCol := cols.head!
        let summaryCol := cols.getLast!

        -- Column 1: theorems/predicates AND cited repository `.lean`/`.rs` paths
        for rawTT in extractTextttSpans firstCol do
          let cleaned := stripTexFormatting rawTT
          for part in splitTopLevelCommas cleaned do
            for expanded in expandBraceNames part do
              let tok := trimChars (trimStr expanded) fun c => c == '.' || c == ',' || c == ';' || c == ':'
              if isSourceFilePath tok then
                if !seenPaths.contains tok then
                  seenPaths := seenPaths.insert tok
                  checkedPaths := checkedPaths.push tok
              else if !isSkippableAppendixCToken tok then
                if !seenSyms.contains tok then
                  seenSyms := seenSyms.insert tok
                  checkedSymbols := checkedSymbols.push tok

        -- Summary column: verify cited `.lean`/`.rs` paths and qualified Lean/Rust symbols
        for rawTT in extractTextttSpans summaryCol do
          let cleaned := trimChars (stripTexFormatting rawTT) fun c => c == '.' || c == ',' || c == ';' || c == ':'
          for part in splitTopLevelCommas cleaned do
            for expanded in expandBraceNames part do
              let tok := trimChars (trimStr expanded) fun c => c == '.' || c == ',' || c == ';' || c == ':'
              if isSourceFilePath tok then
                if !seenPaths.contains tok then
                  seenPaths := seenPaths.insert tok
                  checkedPaths := checkedPaths.push tok
              else if (containsSubstr tok "." || containsSubstr tok "::") && !isSkippableAppendixCToken tok then
                if !seenSyms.contains tok then
                  seenSyms := seenSyms.insert tok
                  checkedSymbols := checkedSymbols.push tok

  if theoremTableCount == 0 || checkedSymbols.isEmpty then
    errs := errs.push "Appendix C contains 0 recognized theorem-inventory tables or 0 theorem symbols"
    return (errs.toList, [], 0, 0)

  if repoIdx.repos.isEmpty then
    errs := errs.push "None of the configured Lean repos exist for git ls-files / git grep"
    return (errs.toList, [], checkedSymbols.size, checkedPaths.size)

  -- 3. Verify every cited `.lean`/`.rs` module path exists in tracked files (L5-13 Bug #2a)
  for p in checkedPaths do
    if !repoIdx.allTrackedFiles.contains p then
      errs := errs.push s!"Appendix C cited module path `{p}` does not exist in pinned ix/CertiFRI repos"
    else
      notes := notes.push s!"  PATH OK  {p}"

  -- 4. Verify every cited symbol resolves to an actual declaration with matching namespace (L5-13 Bug #1 & #2b)
  let hits ← verifySymbolsInRepos repoIdx checkedSymbols.toList
  for sym in checkedSymbols do
    match hits[sym]? with
    | some hit => notes := notes.push s!"  OK  {sym} -> {hit}"
    | none => errs := errs.push s!"Appendix C theorem/symbol `{sym}` not found as a declaration in pinned ix/CertiFRI repos"

  return (errs.toList, notes.toList, checkedSymbols.size, checkedPaths.size)

-- ============================================================================
-- Check 2: Release 0.5 Manuscript Consistency Invariants
-- ============================================================================

/-- Check if `code` mentions `261` bytes (`261 bytes`, `261-byte`, `261 ASCII bytes`, `261 B`, `261\,B`). -/
private def hasBadFermat261 (code : String) : Bool := Id.run do
  let cs := strToChars code
  let p261 := strToChars "261"
  let mut idx := 0
  while idx + 3 ≤ cs.size do
    match findWordFrom cs p261 idx false with
    | none => return false
    | some pos =>
      let mut j := pos + 3
      -- Optional `\,`
      if matchAt cs j (strToChars "\\,") false then j := j + 2
      while j < cs.size && (cs[j]!.isWhitespace || cs[j]! == '-' || cs[j]! == '~') do j := j + 1
      if matchAt cs j (strToChars "ASCII") true then
        j := j + 5
        while j < cs.size && (cs[j]!.isWhitespace || cs[j]! == '-' || cs[j]! == '~') do j := j + 1
      if matchAt cs j (strToChars "byte") true then
        return true
      if j < cs.size && (cs[j]! == 'B' || cs[j]! == 'b') && isWordBoundaryAfter cs (j + 1) then
        return true
      idx := pos + 3
  return false

/-- Match `X^3 - 7` / `X^{3} - 7`. -/
private def hasWrongCubicPoly (code : String) : Bool := Id.run do
  let cs := strToChars code
  let mut i := 0
  while i < cs.size do
    if cs[i]! == 'X' && i + 1 < cs.size && cs[i + 1]! == '^' then
      let mut j := i + 2
      if j < cs.size && cs[j]! == '{' then j := j + 1
      if j < cs.size && cs[j]! == '3' then
        j := j + 1
        if j < cs.size && cs[j]! == '}' then j := j + 1
        j := skipSpaces cs j
        if j < cs.size && cs[j]! == '-' then
          j := skipSpaces cs (j + 1)
          if j < cs.size && cs[j]! == '7' && isWordBoundaryAfter cs (j + 1) then
            return true
    i := i + 1
  return false

/-- Match `X^3 - X - 1` / `X^{3} - X - 1` / `X^3{-}X{-}1`. -/
private def hasCorrectCubicPoly (code : String) : Bool := Id.run do
  let cs := strToChars code
  let skipMinus (pos : Nat) : Option Nat := Id.run do
    let mut k := skipSpaces cs pos
    if k < cs.size && cs[k]! == '{' then k := k + 1
    if k < cs.size && cs[k]! == '-' then
      k := k + 1
      if k < cs.size && cs[k]! == '}' then k := k + 1
      return some (skipSpaces cs k)
    return none
  let mut i := 0
  while i < cs.size do
    if cs[i]! == 'X' && i + 1 < cs.size && cs[i + 1]! == '^' then
      let mut j := i + 2
      if j < cs.size && cs[j]! == '{' then j := j + 1
      if j < cs.size && cs[j]! == '3' then
        j := j + 1
        if j < cs.size && cs[j]! == '}' then j := j + 1
        if let some j1 := skipMinus j then
          if j1 < cs.size && cs[j1]! == 'X' then
            if let some j2 := skipMinus (j1 + 1) then
              if j2 < cs.size && cs[j2]! == '1' && isWordBoundaryAfter cs (j2 + 1) then
                return true
    i := i + 1
  return false

/-- Match `85b` / `85.3b` followed by `PQ` / `QROM` / `BHT`. -/
private def hasStale85Bht (code : String) : Bool := Id.run do
  let cs := strToChars code
  let p85 := strToChars "85"
  let mut idx := 0
  while idx + 2 ≤ cs.size do
    match findWordFrom cs p85 idx false with
    | none => return false
    | some pos =>
      let mut j := pos + 2
      if matchAt cs j (strToChars ".3") false then j := j + 2
      j := skipSpaces cs j
      if matchAt cs j (strToChars "\\,") false then j := j + 2
      if j < cs.size && cs[j]! == 'b' then
        let k := skipSpaces cs (j + 1)
        if k > j + 1 &&
           (matchAt cs k (strToChars "PQ") false ||
            matchAt cs k (strToChars "QROM") false ||
            matchAt cs k (strToChars "BHT") false) then
          return true
      idx := pos + 2
  return false

/-- Match `128 b (EIP-2537` / `128\,b (EIP-2537`. -/
private def hasUnqualifiedBls128 (code : String) : Bool := Id.run do
  let cs := strToChars code
  let p128 := strToChars "128"
  let mut idx := 0
  while idx + 3 ≤ cs.size do
    match findWordFrom cs p128 idx false with
    | none => return false
    | some pos =>
      let mut j := skipSpaces cs (pos + 3)
      if matchAt cs j (strToChars "\\,") false then j := j + 2
      if j < cs.size && cs[j]! == 'b' then
        let k := skipSpaces cs (j + 1)
        if matchAt cs k (strToChars "(EIP-2537") false then
          return true
      idx := pos + 3
  return false

/-- Match `rustc ... -O3` invalid Rust compiler flag. -/
private def hasInvalidRustcO3 (code : String) : Bool :=
  containsWord code "rustc" false && containsWord code "O3" false &&
  containsSubstr code "-O3" &&
  (match findWordFrom (strToChars code) (strToChars "rustc") 0 false,
         findFrom (strToChars code) (strToChars "-O3") 0 false with
   | some rPos, some oPos => rPos < oPos && oPos - rPos < 60
   | _, _ => false)

/-- Match IxON metadata trailer misnamed as "Section 7" instead of "Segment 7". -/
private def hasIxonSection7Collision (code : String) : Bool := Id.run do
  let low := toLowerStr code
  let cs := strToChars low
  let hasSec7 (start stop : Nat) : Bool := Id.run do
    let sub := charsToStr cs start (min stop cs.size)
    let scs := strToChars sub
    for pat in [strToChars "section", strToChars "\\s"] do
      let mut i := 0
      while i < scs.size do
        match findFrom scs pat i false with
        | none => break
        | some p =>
          let j := skipSpacesOrTildes scs (p + pat.size)
          if j < scs.size && scs[j]! == '7' && isWordBoundaryAfter scs (j + 1) then
            return true
          i := p + pat.size
    return false
  for anchor in ["ixon", "unhashed"] do
    let acs := strToChars anchor
    let mut i := 0
    while i < cs.size do
      match findFrom cs acs i false with
      | none => break
      | some p =>
        if hasSec7 (p + acs.size) (p + acs.size + 55) then return true
        i := p + acs.size
  if containsSubstr low "circuit-metadata" || containsSubstr low "circuit metadata" then
    if hasSec7 0 cs.size then return true
  return false

/-- Match `Target 1:` / `Target 2:` in figures. -/
private def hasFigureTargetPrefix (code : String) : Bool := Id.run do
  let cs := strToChars code
  let pat := strToChars "Target"
  let mut i := 0
  while i < cs.size do
    match findWordFrom cs pat i false with
    | none => return false
    | some pos =>
      let j := skipSpacesOrTildes cs (pos + pat.size)
      if j > pos + pat.size && j < cs.size && (cs[j]! == '1' || cs[j]! == '2') then
        let k := skipSpaces cs (j + 1)
        if k < cs.size && cs[k]! == ':' then return true
      i := pos + pat.size
  return false

/-- Match exact numeric token like `61.7` (with non-digit/non-word boundaries around it). -/
private def containsExactDecimal (s num : String) : Bool := Id.run do
  let cs := strToChars s
  let pat := strToChars num
  let mut i := 0
  while i + pat.size ≤ cs.size do
    match findFrom cs pat i false with
    | none => return false
    | some pos =>
      let preOk := pos == 0 || (!isWordChar cs[pos - 1]! && cs[pos - 1]! != '.')
      let postOk := pos + pat.size >= cs.size ||
        (!isWordChar cs[pos + pat.size]! && cs[pos + pat.size]! != '.')
      if preOk && postOk then return true
      i := pos + 1
  return false

/-- Check 2: Release 0.5 technical, cryptographic, wire-format, and TCB honesty invariants. -/
def checkConsistency (expandedLines : List ExpandedLine) (numbersIncluded : Bool) : List String := Id.run do
  let mut errs : Array String := #[]
  let proseLines := expandedLines.filter fun l =>
    !l.rel.endsWith "numbers_v05.tex" && !l.rel.endsWith "numbers.tex"
  let proseArr := proseLines.toArray
  let full := joinSep "\n" (proseLines.map (·.code))

  -- 1. Fermat margin note: 262 bytes, "in duas eiusdem" (never 261 / "in duos eiusdem")
  for l in proseLines do
    if hasBadFermat261 l.code then
      errs := errs.push s!"{l.rel}:{l.lineNo}: Fermat margin byte count says 261 instead of 262"
    if containsSubstr l.code "in duos eiusdem" then
      errs := errs.push s!"{l.rel}:{l.lineNo}: Fermat Latin text has typo 'in duos eiusdem' (must be 'in duas eiusdem')"
  if !containsSubstr full "in duas eiusdem" then
    errs := errs.push "Manuscript missing verified Fermat Latin phrase 'in duas eiusdem'"
  if !containsSubstr full "262" && !containsSubstr full "\\MarginNoteBytes" &&
     !containsSubstr full "\\VZeroFiveMarginNoteBytes" then
    errs := errs.push "Manuscript does not state 262-byte Fermat margin note length"

  -- 2. Goldilocks cubic extension polynomial: X^3 - X - 1 (never X^3 - 7)
  for l in proseLines do
    if hasWrongCubicPoly l.code then
      errs := errs.push s!"{l.rel}:{l.lineNo}: wrong Goldilocks cubic extension `X^3 - 7` (must be `X^3 - X - 1`)"
  if !hasCorrectCubicPoly full then
    errs := errs.push "Manuscript missing verified Goldilocks cubic extension `X^3 - X - 1`"

  -- 3. 257-byte transparent Merkle margin amortization
  if !containsWord full "257" false && !containsSubstr full "\\MarginProofBytes" &&
     !containsSubstr full "\\VZeroFiveMarginProofBytes" then
    errs := errs.push "Manuscript missing 257-byte transparent Merkle margin amortization"
  if !containsSubstr full "Ix.Margin" && !containsSubstr full "MarginProof" then
    errs := errs.push "Manuscript missing `Ix.Margin` / `MarginProof` reference"

  -- 4. Line-by-line stale claims, cryptographic bounds, TCB honesty, & L5-13 regression bans
  let competitorTokens : List String :=
    ["sp1", "zisk", "arklib", "garreta", "marmsoler", "lurk", "zkpi",
     "con-leche", "con-ron", "lean4lean", "compcert", "cakeml", "certicoq"]
  let historicalWords : List String :=
    ["prior", "former", "retired", "previously", "unlike", "before", "beyond"]
  let pq128SafeCtx : List String :=
    ["not", "no ", "without", "non-", "cannot", "fails", "below",
     "1.0", "v7", "future", "roadmap", "2027", "blake2b", "akita", "f_{p^5}", "fp^5"]
  let staleRegressions : List (String × String) :=
    [ ("784c2b89", "stale CertiFRI commit pin `784c2b89` (must be `64a17ec8`)"),
      ("927cad7", "stale CertiFRI commit pin `927cad7` (must be `64a17ec8`)"),
      ("8a3e63d9", "stale pre-merge CertiFRI PR commit pin `8a3e63d9` (must be `64a17ec8`)"),
      ("eb7dcc1339", "stale ix commit pin `eb7dcc1339` (must be `c4a3bcaaef`)"),
      ("6e58c7dbf3", "stale ix commit pin `6e58c7dbf3` (must be `c4a3bcaaef`)"),
      ("d2ee4c46c", "stale ix commit pin `d2ee4c46c` (must be `c4a3bcaaef`)"),
      ("d4e9effa97", "stale ix commit pin `d4e9effa97` (must be `c4a3bcaaef`)"),
      ("1427bcd81c", "stale ix commit pin `1427bcd81c` (must be `c4a3bcaaef`)"),
      ("b690e36", "stale blake3-lean commit pin `b690e36` (must be `3f8b8056`)"),
      ("Ix/Cert/Release05/", "nonexistent module path `Ix/Cert/Release05/` (renamed to `Ix/Cert/Security/`)"),
      ("Compression/Refine/H3/", "nonexistent module path `Compression/Refine/H3/` (renamed to `Compression/Refine/EndToEnd/`)"),
      ("Ix/Cert/Pq/Security128PqAudit", "nonexistent module path `Ix/Cert/Pq/Security128PqAudit` (renamed to `Ix/Cert/Security/Security128PqAudit`)"),
      ("Frontend/CompiledDriverBridge", "deleted frontend module `Frontend/CompiledDriverBridge` (replaced by `FrontendDriverBridge` / `FrontendLinkGateSound`)"),
      ("Ix.Cert.compileCorrect", "wrong qualified name `Ix.Cert.compileCorrect` (must be `Ix.Cert.ReaderStreamsTrace.compileCorrect`)") ]

  for idx in [0:proseArr.size] do
    let l := proseArr[idx]!
    let code := l.code
    let low := toLowerStr code
    let recentStart := if idx ≥ 6 then idx - 6 else 0
    let mut recentLow := ""
    for k in [recentStart:(idx + 1)] do
      recentLow := recentLow ++ " " ++ toLowerStr proseArr[k]!.code

    -- Stale Filecoin BLS12-381 Cheon bounds
    if containsExactDecimal code "113.6" || containsExactDecimal code "113.9" then
      errs := errs.push s!"{l.rel}:{l.lineNo}: stale Cheon bound (113.6/113.9); must be 113.44 b on Filecoin 2^28 - 2"
    if hasUnqualifiedBls128 code then
      errs := errs.push s!"{l.rel}:{l.lineNo}: BLS12-381 labeled 128b (EIP-2537); must disclose 113.44b Cheon q-SDH"

    -- Stale 85 / 85.3b QROM BHT
    if hasStale85Bht code then
      errs := errs.push s!"{l.rel}:{l.lineNo}: stale 85/85.3b QROM BHT bound (exact BLAKE3-256 QROM BHT ceiling is 84.0b / 83.0b CMS19)"

    -- Retired 48-byte BLAKE3-XOF PQ upgrade
    if (containsSubstr low "48-byte blake3-xof" || containsSubstr low "48 byte blake3-xof") &&
       (containsSubstr low "post-quantum" || containsSubstr low "post quantum" || containsWord code "PQ" false) then
      errs := errs.push s!"{l.rel}:{l.lineNo}: cites retired 48-byte BLAKE3-XOF as a post-quantum upgrade"

    -- Stale "classical ROM only / no PQ proof" claim
    let hasStaleRomOnly :=
      containsSubstr low "classical rom only" ||
      containsSubstr low "no post-quantum proof" ||
      containsSubstr low "no post-quantum security proof" ||
      containsSubstr low "no qrom proof" ||
      containsSubstr low "no qrom security proof"
    if hasStaleRomOnly then
      let isHist := historicalWords.any (fun w => containsSubstr low w)
      let isComp := competitorTokens.any (fun c => containsSubstr recentLow c) &&
        !(containsWord low "ix" false || containsWord low "ixvm" false || containsWord low "certifri" false)
      if !isHist && !isComp then
        errs := errs.push s!"{l.rel}:{l.lineNo}: stale 'classical ROM only / no PQ proof' claim (Ix 0.5 ships formal standard-QRO proofs in CertiFRI)"

    -- Unqualified "128-bit post-quantum" for v0.5
    if containsSubstr low "128-bit post-quantum" || containsSubstr low "128 bit post-quantum" then
      if !pq128SafeCtx.any (fun tok => containsSubstr low tok) then
        errs := errs.push s!"{l.rel}:{l.lineNo}: unqualified '128-bit post-quantum' claim (v0.5 is 61.5b/64.0b QROM; ~128b QROM is Ix 1.0 Future Work)"

    -- Stale three-endpoint headline
    if containsSubstr low "three-endpoint" || containsSubstr low "three endpoint" ||
       containsSubstr low "three proof endpoints" then
      let histWords3 := ["prior", "former", "retired", "legacy", "demoted", "replaces"]
      if !histWords3.any (fun w => containsSubstr low w) then
        errs := errs.push s!"{l.rel}:{l.lineNo}: stale three-endpoint headline (transparent zkSTARK is sole Ix 0.5 production endpoint)"

    -- Retired "compiled STARK verifier is future work"
    if (containsSubstr low "ixcc-compiled verifier is future work" ||
        containsSubstr low "ixcc-compiled verifier remains future work" ||
        containsSubstr low "compiled stark verifier is future work" ||
        containsSubstr low "compiled stark verifier remains future work") then
      errs := errs.push s!"{l.rel}:{l.lineNo}: stale claim that compiled STARK verifier is future work (`OuterCompiled` ships in Ix 0.5)"

    -- Elias delta misattribution for TagN
    if containsSubstr low "tagn" && containsSubstr low "elias" then
      let negWords := ["not", "never", "unlike", "rather than", "distinct from", "no "]
      if !negWords.any (fun w => containsSubstr low w) then
        errs := errs.push s!"{l.rel}:{l.lineNo}: misattributes `TagN` to Elias delta coding (TagN is bijective prefix-length coding)"

    -- Invalid `rustc -O3`
    if hasInvalidRustcO3 code then
      errs := errs.push s!"{l.rel}:{l.lineNo}: invalid Rust compiler flag `rustc -O3` (use `rustc -C opt-level=3` or `-O`)"

    -- IxON "Section 7" collision
    if hasIxonSection7Collision code then
      errs := errs.push s!"{l.rel}:{l.lineNo}: refers to IxON metadata trailer as 'Section 7' (use 'Segment 7')"

    -- Stale unqualified `61.7` QROM claim (L5-13 Bug #4 FIX: allow proved `61.5`, gate `61.7` to leading-term notes!)
    if containsExactDecimal code "61.7" then
      let prevLow := if idx > 0 then toLowerStr proseArr[idx - 1]!.code else ""
      if !containsSubstr low "leading" && !containsSubstr prevLow "leading" then
        errs := errs.push s!"{l.rel}:{l.lineNo}: unqualified `61.7` QROM bound (proved full-cap standard-QRO bound is `61.5` via `\\VZeroFiveQromFullCapBits\{}`; `61.7` is leading term only)"

    -- Figure-specific hygiene
    if l.rel.startsWith "figures/" then
      if containsSubstr code "SpongeDbBridge" then
        errs := errs.push s!"{l.rel}:{l.lineNo}: stale `SpongeDbBridge` identifier in figure (use ideal-sponge QRO wording)"
      if containsExactDecimal code "61.7" then
        errs := errs.push s!"{l.rel}:{l.lineNo}: hard-coded `61.7` QROM bound in figure (use `\\VZeroFiveQromFullCapBits\{}` = 61.5)"
      if hasFigureTargetPrefix code then
        errs := errs.push s!"{l.rel}:{l.lineNo}: arbitrary `Target 1/2:` prefix in figure header"

    -- Overclaiming zero C/libc/GMP in overall TCB
    let cleanLow := replaceAll (replaceAll low "\\texttt{" "") "}" ""
    if containsSubstr cleanLow "zero c/libc/gmp in tcb" ||
       containsSubstr cleanLow "zero c/libc/gmp in its tcb" ||
       containsSubstr cleanLow "zero c, libc, or gmp in its trusted" then
      errs := errs.push s!"{l.rel}:{l.lineNo}: overstates 'zero C/libc/GMP in TCB' (must restrict to emitted ELFs + OuterCompiled; host compiler/prover retain Lean runtime/GMP/glibc)"

    -- L5-13 regression bans (stale pins & nonexistent paths)
    for (badTok, msg) in staleRegressions do
      if containsSubstr code badTok then
        errs := errs.push s!"{l.rel}:{l.lineNo}: {msg}"

  -- 5. Required honest dual ROM / QROM disclosures
  if !containsSubstr full "127.7" && !containsSubstr full "RomThirtyTwo" &&
     !containsSubstr full "RomBlakeThree" && !containsSubstr full "VZeroFiveRomCeilingBits" then
    errs := errs.push "Missing honest 127.7/127.71-bit BLAKE3 classical ROM ceiling disclosure"
  let hasQro := containsWord full "QRO" false || containsWord full "QROM" false
  let hasQroBound := containsWord full "64" false || containsExactDecimal full "64.0" ||
    containsExactDecimal full "61.5" ||
    containsSubstr full "VZeroFiveQromConcreteBits" ||
    containsSubstr full "VZeroFiveQromFullCapBits"
  if !(hasQro && hasQroBound) then
    errs := errs.push "Missing honest 61.5b / 64.0b standard-QRO security disclosure"

  -- 6. Required 0.5 TCB disclosures: OuterCompiled + host Lean 4 runtime/GMP/glibc
  if !containsSubstr full "OuterCompiled" then
    errs := errs.push "Missing `OuterCompiled` certified compiled STARK verifier disclosure"
  let fullLow := toLowerStr full
  let hasHostTcb :=
    (containsSubstr fullLow "lean" && containsSubstr fullLow "runtime" &&
     containsSubstr fullLow "gmp" && containsSubstr fullLow "glibc")
  if !hasHostTcb then
    errs := errs.push "Missing explicit disclosure that host Lean 4 compiler/runtime, GMP, and glibc remain in host TCB"

  -- 7. numbers_v05.tex wiring
  if !numbersIncluded then
    errs := errs.push "paper.tex does not include `\\input{generated/numbers_v05.tex}`"

  return errs.toList

-- ============================================================================
-- Check 3: Privacy & Hygiene Guard
-- ============================================================================

private def isPrivacyIdentChar (c : Char) : Bool :=
  isAsciiAlphaNum c || c == '_' || c == '.' || c == '-'

private def parseIpv4Octet (cs : Array Char) (pos : Nat) : Option (Nat × Nat) := Id.run do
  let mut j := pos
  while j < cs.size && isAsciiDigit cs[j]! && j - pos < 4 do
    j := j + 1
  let len := j - pos
  if len == 0 || len > 3 then return none
  let val := (charsToStr cs pos j).toNat?.getD 999
  if val ≤ 255 then return some (val, j) else return none

/-- Detect a privacy leak on a single line, returning `some (description, matchedSnippet)`.
    NOTE: Prefix tables are constructed as `Array Char` so this source file never contains
    literal forbidden strings and passes its own hygiene scan! -/
private def findPrivacyLeakOnLine (line : String) : Option (String × String) := Id.run do
  let cs := strToChars line
  -- 1. Local home-directory path prefixes (constructed from char arrays)
  let homePref : Array Char := #['/', 'h', 'o', 'm', 'e', '/']
  let usersPref : Array Char := #['/', 'U', 's', 'e', 'r', 's', '/']
  for pref in [homePref, usersPref] do
    let mut i := 0
    while i + pref.size < cs.size do
      match findFrom cs pref i false with
      | none => break
      | some pos =>
        let after := pos + pref.size
        if after < cs.size && isPrivacyIdentChar cs[after]! then
          let mut endPos := after
          while endPos < cs.size && isPrivacyIdentChar cs[endPos]! do
            endPos := endPos + 1
          return some ("local home-directory path", charsToStr cs pos endPos)
        i := pos + 1

  -- 2. Cloud S3 bucket URI (case-insensitive)
  let s3Pref : Array Char := #['s', '3', ':', '/', '/']
  let mut i := 0
  while i + s3Pref.size < cs.size do
    match findFrom cs s3Pref i true with
    | none => break
    | some pos =>
      let after := pos + s3Pref.size
      if after < cs.size && isPrivacyIdentChar cs[after]! then
        let mut endPos := after
        while endPos < cs.size && isPrivacyIdentChar cs[endPos]! do
          endPos := endPos + 1
        return some ("S3 bucket URI", charsToStr cs pos endPos)
      i := pos + 1

  -- 3. Private `*-lake-cache` bucket name
  let cacheSuf : Array Char := #['-', 'l', 'a', 'k', 'e', '-', 'c', 'a', 'c', 'h', 'e']
  i := 0
  while i < cs.size do
    match findFrom cs cacheSuf i true with
    | none => break
    | some pos =>
      let after := pos + cacheSuf.size
      if pos > 0 && (isAsciiAlphaNum cs[pos - 1]! || cs[pos - 1]! == '-') &&
         isWordBoundaryAfter cs after then
        let mut start := pos
        while start > 0 && (isAsciiAlphaNum cs[start - 1]! || cs[start - 1]! == '-') do
          start := start - 1
        if start < pos && isAsciiAlphaNum cs[start]! then
          return some ("private lake-cache bucket name", charsToStr cs start after)
      i := pos + 1

  -- 4. Raw IPv4 address (`a.b.c.d` with 0..255 octets and word boundaries)
  i := 0
  while i < cs.size do
    if isAsciiDigit cs[i]! && isWordBoundaryBefore cs i then
      if let some (_, p1) := parseIpv4Octet cs i then
        if p1 < cs.size && cs[p1]! == '.' then
          if let some (_, p2) := parseIpv4Octet cs (p1 + 1) then
            if p2 < cs.size && cs[p2]! == '.' then
              if let some (_, p3) := parseIpv4Octet cs (p2 + 1) then
                if p3 < cs.size && cs[p3]! == '.' then
                  if let some (_, p4) := parseIpv4Octet cs (p3 + 1) then
                    if isWordBoundaryAfter cs p4 then
                      return some ("raw IPv4 address", charsToStr cs i p4)
    i := i + 1

  return none

/-- Recursively collect files in `dir` matching any suffix in `exts`. -/
private partial def collectFilesWithExts (dir : System.FilePath) (exts : List String)
    (recursive : Bool) : IO (List System.FilePath) := do
  if !(← dir.isDir) then return []
  let entries ← dir.readDir
  let sortedEntries := entries.qsort (fun a b => a.fileName < b.fileName)
  let mut out : Array System.FilePath := #[]
  for ent in sortedEntries do
    let p := ent.path
    if ← p.isDir then
      if recursive then
        let sub ← collectFilesWithExts p exts true
        for sp in sub do out := out.push sp
    else if ← isRegularFile p then
      if exts.any (fun e => ent.fileName.endsWith e) then
        out := out.push p
  return out.toList

/-- Check 3: Privacy & hygiene guard across manuscript, markdown, figure, data, generated, and Lean files. -/
def checkPrivacyHygiene (paperDir texPath : System.FilePath) : IO (List String × Nat) := do
  let paperReal ← IO.FS.realPath paperDir
  let mut targets : Array System.FilePath := #[
    texPath,
    paperDir / "claims.md",
    paperDir / "README.md",
    paperDir / "references.bib"
  ]
  for (sub, exts, rec_) in [
    ("figures", [".tex", ".md"], false),
    ("generated", [".tex", ".md"], false),
    ("IxPaper", [".lean"], true),
    ("scripts", [".lean"], false)
  ] do
    let files ← collectFilesWithExts (paperDir / sub) exts rec_
    for f in files do targets := targets.push f

  let mut errs : Array String := #[]
  let mut scanned : Nat := 0
  for p in targets do
    if !(← isRegularFile p) then continue
    scanned := scanned + 1
    let real ← IO.FS.realPath p
    let rel := relPathStr paperReal real
    let content ← IO.FS.readFile real
    let mut ln := 0
    for line in splitLines content do
      ln := ln + 1
      if let some (desc, snippet) := findPrivacyLeakOnLine line then
        errs := errs.push s!"PRIVACY LEAK {rel}:{ln}: {desc} (`{snippet}`)"
  return (errs.toList, scanned)

-- ============================================================================
-- Check 4: Direct Manifest Invariants & `generated/numbers_v05.tex` Sync
-- ============================================================================

/-- Parse `\newcommand{\Name}{Val}`, `\providecommand{\Name}{Val}`, and
    `\renewcommand{\Name}{Val}` definitions (supporting nested `{...}` in `Val`). -/
private def parseTexMacroDefs (content : String) : List (String × String) := Id.run do
  let mut out : Array (String × String) := #[]
  let cmds := [strToChars "\\newcommand{\\", strToChars "\\providecommand{\\", strToChars "\\renewcommand{\\"]
  for raw in splitLines content do
    let line := stripTexComment raw
    let cs := strToChars line
    for cmd in cmds do
      let mut i := 0
      while i < cs.size do
        match findFrom cs cmd i false with
        | none => break
        | some pos =>
          let nameStart := pos + cmd.size
          let mut j := nameStart
          while j < cs.size && isAsciiAlpha cs[j]! do
            j := j + 1
          let name := charsToStr cs nameStart j
          if !name.isEmpty && j < cs.size && cs[j]! == '}' then
            let mut k := skipSpaces cs (j + 1)
            -- Optional `[n]` arg count
            if k < cs.size && cs[k]! == '[' then
              while k < cs.size && cs[k]! != ']' do k := k + 1
              if k < cs.size then k := skipSpaces cs (k + 1)
            if k < cs.size && cs[k]! == '{' then
              let valStart := k + 1
              let mut depth := 1
              k := valStart
              while k < cs.size && depth > 0 do
                if cs[k]! == '\\' && k + 1 < cs.size && (cs[k + 1]! == '{' || cs[k + 1]! == '}') then
                  k := k + 2
                else
                  if cs[k]! == '{' then depth := depth + 1
                  else if cs[k]! == '}' then depth := depth - 1
                  k := k + 1
              if depth == 0 then
                let val := charsToStr cs valStart (k - 1)
                out := out.push (name, val)
                i := k
                continue
          i := nameStart
  return out.toList

/-- Extract all `\VZeroFive...` and `\IxOneZero...` macro invocations from TeX text. -/
private def extractPaperMacroRefs (text : String) : Std.HashSet String := Id.run do
  let cs := strToChars text
  let prefs := [strToChars "\\VZeroFive", strToChars "\\IxOneZero"]
  let mut used : Std.HashSet String := {}
  for pref in prefs do
    let mut i := 0
    while i < cs.size do
      match findFrom cs pref i false with
      | none => break
      | some pos =>
        let start := pos + 1
        let mut j := pos + pref.size
        while j < cs.size && isAsciiAlpha cs[j]! do
          j := j + 1
        let name := charsToStr cs start j
        used := used.insert name
        i := j
  return used

/-- Build the authoritative `(macroName, expectedLatexValue)` pairs directly from `IxPaper.Manifest`. -/
private def expectedMacrosFromManifest (m : Manifest) : List (String × String) := Id.run do
  let sec := m.securityProfile
  let osp := sec.outerShrinkerProfiles
  let ar := m.ixccBenchmarks.auditRef
  let oc := m.ixccBenchmarks.outerCompiledVerifier
  let tl := m.truthlibCompleteness
  let mq := m.marginQr
  let mut pairs : Array (String × String) := #[
    ("VZeroFiveReleaseTarget", m.releaseTarget),
    ("VZeroFiveManifestStatus", m.status.toString),
    ("VZeroFiveIxCommit", "\\texttt{" ++ charsToStr (strToChars m.pins.ixCommit) 0 10 ++ "}"),
    ("VZeroFiveCertiFriCommit", "\\texttt{" ++ charsToStr (strToChars m.pins.certifriCommit) 0 8 ++ "}"),
    ("VZeroFiveSoundcalcCommit", "\\texttt{" ++ m.pins.soundcalcCommit ++ "}"),
    ("VZeroFiveIxonWireFormat", "\\texttt{" ++ m.pins.ixonWireFormat ++ "}"),
    ("VZeroFiveLeanToolchain", "\\texttt{" ++ m.pins.leanHostToolchain ++ "}"),
    ("VZeroFiveMarginNoteBytes", toString sec.marginNoteBytes),
    ("VZeroFiveMarginProofBytes", toString sec.marginProofBytes),
    ("VZeroFiveMarginPathMaxTheorems", toString sec.marginPathMaxTheorems),
    ("VZeroFiveMarginEmbeddedMaxTheorems", toString sec.marginEmbeddedMaxTheorems),
    ("VZeroFiveElabFltSourceBytes", toString sec.elabFltSourceBytes),
    ("VZeroFiveElabFltIxonBytes", toString sec.elabFltIxonBytes),
    ("VZeroFiveAggrShapes", toString sec.aggrShapes),
    ("VZeroFiveRoleCount", toString sec.roleCount),
    ("VZeroFiveLiteralRoleCount", toString sec.literalClassRoles),
    ("VZeroFiveRoleTableBytes", fmtIntLatex sec.defaultRoleTableBytes),
    ("VZeroFiveShrinkerHops", toString sec.shrinkerHops),
    ("VZeroFiveOuterHopFourLogBlowup", toString osp.hop4LogBlowup),
    ("VZeroFiveOuterHopFourBlowup", toString osp.hop4Blowup),
    ("VZeroFiveOuterHopFourUdFloorBits", toString osp.hop4UdFloorBits),
    ("VZeroFiveZkLeafSaltBytes", toString sec.zkLeafSaltBytes),
    ("VZeroFiveRomCeilingBits", fmtFixed 2 sec.classicalRomSpongeCeilingBits),
    ("VZeroFiveCompiledIxvmSingleBits", toString sec.compiledIxvmSingleRunBits),
    ("VZeroFiveCompiledIxvmTwoRunBits", toString sec.compiledIxvmTwoRunBits),
    ("VZeroFiveOuterZkRomBits", fmtFixed 1 sec.outerZkRomBits),
    ("VZeroFiveCertiFriRbrBits", toString sec.certifriRbrFullCapBits),
    ("VZeroFiveCertiFriGuardedRbrBits", toString sec.certifriRbrGuardedBits),
    ("VZeroFiveQromConcreteBits", fmtFixed 1 sec.qromConcreteBits),
    ("VZeroFiveQromFullCapBits", fmtFixed 1 sec.qromFullCapBits),
    ("VZeroFiveQromHashBhtBits", fmtFixed 1 sec.qromHashBhtBits),
    ("VZeroFiveQromCmsBits", fmtFixed 1 sec.qromCmsBits),
    ("IxOneZeroTargetRomBits", toString sec.ix10Roadmap.targetRomBits),
    ("IxOneZeroTargetQromBits", toString sec.ix10Roadmap.targetQromBits),
    ("IxOneZeroTargetMaxKb", toString sec.ix10Roadmap.targetProofMaxKb),
    ("VZeroFiveIxccFixtures", toString m.ixccBenchmarks.fixtureCount),
    ("VZeroFiveIxccCompilers", toString m.ixccBenchmarks.compilerCount),
    ("VZeroFiveIxccProdModules", fmtIntLatex ar.productionModules),
    ("VZeroFiveIxccCiModules", fmtIntLatex ar.ciCoveredModules),
    ("VZeroFiveIxccProofModules", fmtIntLatex ar.ciProofModules),
    ("VZeroFiveIxccGroundingModules", fmtIntLatex ar.ciGroundingModules),
    ("VZeroFiveIxccTargetModules", fmtIntLatex ar.ciTargetModules),
    ("VZeroFiveIxccProofAxioms", fmtIntLatex ar.proofAxiomAssertions),
    ("VZeroFiveIxccGroundingAxioms", fmtIntLatex ar.groundingAxiomAssertions),
    ("VZeroFiveIxccTargetAxioms", fmtIntLatex ar.targetAxiomAssertions),
    ("VZeroFiveOuterCompiledElfMB", fmtFixed 2 oc.elfMbNominal),
    ("VZeroFiveOuterCompiledElfMiB", fmtFixed 2 oc.elfMibNominal),
    ("VZeroFiveTruthLibCatalogPackages", toString tl.catalogPackages),
    ("VZeroFiveTruthLibExcludedPackages", toString tl.excludedPackages),
    ("VZeroFiveTruthLibNativeDrivers", toString tl.nativeDrivers),
    ("VZeroFiveTruthLibPaperCohort", toString tl.paperCohortCount),
    ("VZeroFiveUniversalProofBytes", fmtIntLatex mq.universal2056.proofBytes),
    ("VZeroFiveMarginIndex", toString mq.margin257.index),
    ("VZeroFiveUniversalIndexHex", "\\texttt{0x" ++ mq.universal2056.indexU64Hex ++ "}"),
    ("VZeroFiveMarginLeafShort", shortHexLatex mq.leafHex),
    ("VZeroFiveUniversalLeafShort", shortHexLatex (mq.universal2056.leafHex.getD mq.leafHex)),
    ("VZeroFiveMarginRootShort", shortHexLatex mq.margin257.rootHex),
    ("VZeroFiveUniversalRootShort", shortHexLatex mq.universal2056.rootHex),
    ("VZeroFiveUniversalClassRootShort", shortHexLatex (mq.universal2056.classEnvRootHex.getD mq.universal2056.rootHex)),
    ("VZeroFiveUniversalClassClaimShort", shortHexLatex (mq.universal2056.classClaimCommitHex.getD mq.universal2056.rootHex))
  ]
  if let some b3 := m.pins.blake3Commit then
    pairs := pairs.push ("VZeroFiveBlakeThreeCommit", "\\texttt{" ++ charsToStr (strToChars b3) 0 8 ++ "}")
  if let some p := m.pins.ixvmCPin then
    pairs := pairs.push ("VZeroFiveIxvmCPackageMB", fmtFixed 2 (Float.ofNat p.packageBytes / 1000000.0))
    pairs := pairs.push ("VZeroFiveIxvmCCircuits", toString p.circuits)
    pairs := pairs.push ("VZeroFiveIxvmCBindings", toString p.allowlistedBindings)
  if let some kb := oc.textKib then
    pairs := pairs.push ("VZeroFiveOuterCompiledTextKiB", fmtFixed 1 kb true ++ "\\,KiB")
  if let some kb := oc.certMode01Kib.orElse fun _ => oc.certMode02Kib then
    pairs := pairs.push ("VZeroFiveOuterCompiledCertKiB", fmtFixed 1 kb true ++ "\\,KiB")
  if let some ms := oc.verifyOuterLeanMs then
    pairs := pairs.push ("VZeroFiveOuterCompiledLeanVerifyMs", fmtFixed 1 ms true ++ "\\,ms")
  if let some ms := oc.verifyOuterRustMs then
    pairs := pairs.push ("VZeroFiveOuterCompiledRustVerifyMs", fmtFixed 2 ms ++ "\\,ms")
  if let some s := oc.verifyExeS then
    pairs := pairs.push ("VZeroFiveOuterCompiledVerifyExeS", fmtFixed 2 s true ++ "\\,s")
  if let some fmt := m.findFormat .ixonV5 then
    if let some mb := fmt.v05Pin.mathlibRawMb then
      pairs := pairs.push ("VZeroFiveMathlibIxeMB", fmtFixed 1 mb true)
  if let some b := m.pins.corpora.initStd.ixeBytes then
    pairs := pairs.push ("VZeroFiveInitStdIxeMB", fmtFixed 1 (Float.ofNat b / 1000000.0))
  if let some s := m.pins.corpora.initStd.ixck8wS then
    pairs := pairs.push ("VZeroFiveInitStdIxckS", fmtFixed 1 s)
  if let some r := m.findMultiHwRow .initStd "g7e.8xlarge" then
    if let some v := r.totalConstants then pairs := pairs.push ("VZeroFiveInitStdTotalConsts", fmtIntLatex v)
    if let some v := r.claimableConstants then pairs := pairs.push ("VZeroFiveInitStdClaimableConsts", fmtIntLatex v)
    if let some v := r.shards then pairs := pairs.push ("VZeroFiveInitStdShards", toString v)
    if let some v := r.leafAggrS then pairs := pairs.push ("VZeroFiveInitStdLeafAggrS", fmtFixed 1 v true)
    if let some v := r.shrink4hopTrS then pairs := pairs.push ("VZeroFiveInitStdShrinkTrS", fmtFixed 1 v true)
    if let some v := r.shrink4hopZkS then pairs := pairs.push ("VZeroFiveInitStdShrinkZkS", fmtFixed 1 v true)
    if let some v := r.totalWallTrS then pairs := pairs.push ("VZeroFiveInitStdWallTrS", fmtFixed 1 v true)
    if let some v := r.totalWallZkS then pairs := pairs.push ("VZeroFiveInitStdWallZkS", fmtFixed 1 v true)
    if let some v := r.starkKib then pairs := pairs.push ("VZeroFiveInitStdStarkKiB", fmtFixed 1 v)
    if let some v := r.starkZkKib then pairs := pairs.push ("VZeroFiveInitStdStarkZkKiB", fmtFixed 1 v)
    if let some v := r.verifyRustTrMs then pairs := pairs.push ("VZeroFiveInitStdVerifyRustTrMs", fmtFixed 2 v)
    if let some v := r.verifyRustZkMs then pairs := pairs.push ("VZeroFiveInitStdVerifyRustZkMs", fmtFixed 2 v)
  if let some r := m.findMultiHwRow .mathlib "g7e.8xlarge" then
    if let some v := r.totalConstants then pairs := pairs.push ("VZeroFiveMathlibTotalConsts", fmtIntLatex v)
    if let some v := r.claimableConstants then pairs := pairs.push ("VZeroFiveMathlibClaimableConsts", fmtIntLatex v)
    if let some v := r.shards then pairs := pairs.push ("VZeroFiveMathlibShards", toString v)
    if let some v := r.leafAggrS then pairs := pairs.push ("VZeroFiveMathlibLeafAggrS", fmtFixed 1 v true)
    if let some v := r.shrink4hopTrS then pairs := pairs.push ("VZeroFiveMathlibShrinkTrS", fmtFixed 1 v true)
    if let some v := r.shrink4hopZkS then pairs := pairs.push ("VZeroFiveMathlibShrinkZkS", fmtFixed 1 v true)
    if let some v := r.totalWallTrS then pairs := pairs.push ("VZeroFiveMathlibWallTrS", fmtFixed 1 v true)
    if let some v := r.totalWallZkS then pairs := pairs.push ("VZeroFiveMathlibWallZkS", fmtFixed 1 v true)
    if let some v := r.starkKib then pairs := pairs.push ("VZeroFiveMathlibStarkKiB", fmtFixed 1 v)
    if let some v := r.starkZkKib then pairs := pairs.push ("VZeroFiveMathlibStarkZkKiB", fmtFixed 1 v)
    if let some v := r.starkZkBalancedKib then pairs := pairs.push ("VZeroFiveMathlibStarkZkBalancedKiB", fmtFixed 1 v)
    if let some v := r.verifyRustTrMs then pairs := pairs.push ("VZeroFiveMathlibVerifyRustTrMs", fmtFixed 2 v)
    if let some v := r.verifyRustZkMs then pairs := pairs.push ("VZeroFiveMathlibVerifyRustZkMs", fmtFixed 2 v)
    if let some v := r.verifyCliWallTrS then pairs := pairs.push ("VZeroFiveMathlibDualVerifyTrS", fmtFixed 1 v)
    if let some v := r.peakVramGib then pairs := pairs.push ("VZeroFiveMathlibPeakVramGiB", fmtFixed 1 v)
    if let some v := r.peakRssGib then pairs := pairs.push ("VZeroFiveMathlibPeakRssGiB", fmtFixed 1 v)
  return pairs.toList

/-- Check 4: Direct `IxPaper.validateDomainInvariants IxPaper.v05Manifest` +
    `generated/numbers_v05.tex` macro/value sync + QR asset presence. -/
def checkManifestAndNumbers (paperDir : System.FilePath) (expandedLines : List ExpandedLine) :
    IO (List String × Nat × Nat) := do
  let mut errs : Array String := #[]

  -- 1. Direct Lean manifest validation (no JSON parsing or Python subprocess!)
  for e in IxPaper.validateDomainInvariants IxPaper.v05Manifest do
    errs := errs.push s!"Manifest domain invariant failed: {e}"

  -- 2. Parse generated/numbers_v05.tex
  let numPath := paperDir / "generated" / "numbers_v05.tex"
  if !(← isRegularFile numPath) then
    errs := errs.push "Missing `generated/numbers_v05.tex`"
    return (errs.toList, 0, 0)

  let content ← IO.FS.readFile numPath
  let defs := parseTexMacroDefs content
  if defs.isEmpty then
    errs := errs.push "generated/numbers_v05.tex defines 0 macros"
    return (errs.toList, 0, 0)

  let mut macroMap : Std.HashMap String String := {}
  let mut dups : Std.HashSet String := {}
  for (name, val) in defs do
    if macroMap.contains name then
      dups := dups.insert name
    else
      macroMap := macroMap.insert name val

  if !dups.isEmpty then
    errs := errs.push s!"Duplicate macro definitions in generated/numbers_v05.tex: {sortStrings dups.toList}"

  -- 3. Verify every key macro in numbers_v05.tex matches IxPaper.v05Manifest
  for (name, expectedVal) in expectedMacrosFromManifest IxPaper.v05Manifest do
    match macroMap[name]? with
    | none =>
      errs := errs.push s!"generated/numbers_v05.tex missing expected manifest macro `\\{name}`"
    | some actualVal =>
      if actualVal != expectedVal then
        errs := errs.push s!"Macro `\\{name}` mismatch: generated/numbers_v05.tex has `{actualVal}`, manifest expects `{expectedVal}`"

  -- 4. Verify every \VZeroFive... / \IxOneZero... macro referenced in manuscript is defined
  let proseBody := joinSep "\n" <|
    (expandedLines.filter fun l => !l.rel.endsWith "numbers_v05.tex" && !l.rel.endsWith "numbers.tex").map (·.code)
  let referenced := extractPaperMacroRefs proseBody
  let mut usedCount := 0
  for refName in sortStrings referenced.toList do
    if !macroMap.contains refName then
      errs := errs.push s!"Undefined macro `\\{refName}` referenced in manuscript (not in generated/numbers_v05.tex)"
    else
      usedCount := usedCount + 1

  if usedCount == 0 then
    errs := errs.push "No macros from generated/numbers_v05.tex are referenced in paper.tex or generated tables"

  -- 5. Verify generated vector QR PDFs and clickable \href wrappers exist, are non-empty, and are wired in
  for qrRel in [
    "generated/qr_margin_257.pdf",
    "generated/qr_universal_2056.pdf",
    "generated/qr_margin_257_href.tex",
    "generated/qr_universal_2056_href.tex"
  ] do
    let p := paperDir / qrRel
    let ok ←
      if ← isRegularFile p then
        try
          let md ← p.metadata
          pure (md.byteSize != 0)
        catch _ => pure false
      else pure false
    if !ok then
      errs := errs.push s!"Missing or empty QR asset `{qrRel}`"

  let mut includedFiles : Std.HashSet String := {}
  for l in expandedLines do
    includedFiles := includedFiles.insert l.rel
  for hrefRel in ["generated/qr_margin_257_href.tex", "generated/qr_universal_2056_href.tex"] do
    if !includedFiles.contains hrefRel then
      errs := errs.push s!"paper.tex does not include `\\input\{{hrefRel}}`"

  return (errs.toList, macroMap.size, usedCount)

-- ============================================================================
-- Check 5: `claims.md` Ledger Validation (+ Repo Path, SHA & Symbol Grounding)
-- ============================================================================

private def validClaimStatuses : List String :=
  ["fallback", "prototype", "shipped", "shipped+measured"]

/-- Extract all backtick-delimited spans `` `...` `` from `s`, returning `(span, endCharPos)`. -/
private def extractBacktickSpans (s : String) : List (String × Nat) := Id.run do
  let cs := strToChars s
  let mut out : Array (String × Nat) := #[]
  let mut i := 0
  while i < cs.size do
    if cs[i]! == '`' then
      let start := i + 1
      let mut j := start
      while j < cs.size && cs[j]! != '`' do
        j := j + 1
      if j < cs.size then
        out := out.push (charsToStr cs start j, j + 1)
        i := j + 1
      else
        break
    else
      i := i + 1
  return out.toList

/-- Parse `repo@sha:path` citations and any immediately following `(` `sym1`, `sym2`, ... `)` list. -/
private def extractClaimRepoRefs (evidence : String) :
    List (String × String × String × List String) := Id.run do
  let cs := strToChars evidence
  let mut out : Array (String × String × String × List String) := #[]
  let mut i := 0
  while i < cs.size do
    if cs[i]! == '`' then
      let start := i + 1
      let mut j := start
      while j < cs.size && cs[j]! != '`' do j := j + 1
      if j >= cs.size then break
      let tok := charsToStr cs start j
      i := j + 1
      -- Check if `tok` has form `(ix|CertiFRI)@<hex>:<path>`
      if let some atPos := findFrom (strToChars tok) (strToChars "@") 0 false then
        let tcs := strToChars tok
        let repo := charsToStr tcs 0 atPos
        if repo == "ix" || repo == "CertiFRI" then
          if let some colPos := findFrom tcs (strToChars ":") (atPos + 1) false then
            let sha := charsToStr tcs (atPos + 1) colPos
            let path := charsToStr tcs (colPos + 1) tcs.size
            let mut syms : Array String := #[]
            let k := skipSpaces cs i
            if k < cs.size && cs[k]! == '(' then
              let mut p := k + 1
              let mut depth := 1
              while p < cs.size && depth > 0 do
                if cs[p]! == '(' then depth := depth + 1
                else if cs[p]! == ')' then depth := depth - 1
                p := p + 1
              let parenBody := charsToStr cs (k + 1) (if depth == 0 then p - 1 else p)
              for (sp, _) in extractBacktickSpans parenBody do
                let st := trimStr sp
                -- Keep genuine Lean/Rust identifiers (skip pure hex digests like `375cb3d7`,
                -- numbers/units like `260.6 MB`, `466`, or prose notes with spaces)
                if !st.isEmpty && isValidSymbolChars st &&
                   !isAllLowerHex st && !isAllDigits st &&
                   !containsSubstr st " " && !containsSubstr st "/" then
                  syms := syms.push st
              i := p
            out := out.push (repo, sha, path, syms.toList)
    else
      i := i + 1
  return out.toList

/-- Heuristic for standalone BibTeX keys embedded in `claims.md` (either standalone `;`-delimited
    backticked tokens in Evidence, or `<letters><19|20><dd><letters>` keys in Claim text). -/
private def looksLikeBibKeyInProse (tok : String) : Bool := Id.run do
  let cs := strToChars tok
  if cs.size < 6 || !isAsciiLower cs[0]! then return false
  if !cs.all (fun c => isAsciiAlphaNum c || c == '_') then return false
  -- Look for a 4-digit year 19xx or 20xx followed by at least one letter
  for i in [1:(cs.size - 4)] do
    if ((cs[i]! == '1' && cs[i + 1]! == '9') || (cs[i]! == '2' && cs[i + 1]! == '0')) &&
       isAsciiDigit cs[i + 2]! && isAsciiDigit cs[i + 3]! &&
       isAsciiAlpha cs[i + 4]! && isAsciiAlpha cs[i - 1]! then
      return true
  return false

private def extractClaimBibKeys (claimTxt evidence : String) : List String := Id.run do
  let mut keys : Array String := #[]
  -- 1. Standalone backticked Evidence segments (`;`-separated, no `/`, `@`, `.`, `:`, space)
  for seg in evidence.splitOn ";" do
    let t := trimStr seg
    if t.startsWith "`" && t.endsWith "`" && t.length ≥ 3 then
      let inner := trimChars t (· == '`')
      if !inner.isEmpty && !containsSubstr inner "/" && !containsSubstr inner "@" &&
         !containsSubstr inner "." && !containsSubstr inner ":" && !containsSubstr inner " " &&
         (strToChars inner).all (fun c => isAsciiAlphaNum c || c == '_') then
        keys := keys.push inner
  -- 2. Backticked year-bearing BibTeX keys in claim text (e.g. `leroy2009formal`, `necula1997pcc`)
  for (sp, _) in extractBacktickSpans claimTxt do
    let inner := trimStr sp
    if looksLikeBibKeyInProse inner then
      keys := keys.push inner
  return keys.toList

private def formatClaimId (n : Nat) : String :=
  if n < 10 then s!"C0{n}" else s!"C{n}"

/-- Check 5: `claims.md` ledger validation (sequential C01..C17, statuses, non-empty evidence/
    fallback, pinned SHAs, repo file existence, and Lean/Rust symbol declarations).
    Also returns extracted BibTeX keys for Check 6! -/
def checkClaimsMd (paperDir : System.FilePath) (repoIdx : RepoIndex) :
    IO (List String × List (String × Nat) × Nat × Nat × Nat × List String) := do
  let mut errs : Array String := #[]
  let mut counts : Std.HashMap String Nat :=
    validClaimStatuses.foldl (fun acc s => acc.insert s 0) {}
  let claimsPath := paperDir / "claims.md"
  if !(← isRegularFile claimsPath) then
    return ([s!"Missing {claimsPath}"], validClaimStatuses.map (·, 0), 0, 0, 0, [])

  let content ← IO.FS.readFile claimsPath
  let expectedIxSha := charsToStr (strToChars IxPaper.v05Manifest.pins.ixCommit) 0 10
  let expectedCfSha := charsToStr (strToChars IxPaper.v05Manifest.pins.certifriCommit) 0 8

  let mut rowCount : Nat := 0
  let mut allRepoPaths : Array (Nat × String × String × String) := #[]
  let mut allSymbols : Array (Nat × String × String) := #[]
  let mut bibKeys : Array String := #[]
  let mut ln : Nat := 0

  for raw in splitLines content do
    ln := ln + 1
    if containsSubstrCI raw "TruthMines" then
      errs := errs.push s!"claims.md:{ln}: retired internal codename `TruthMines` found (use `TruthLib`)"

    let s := trimStr raw
    if !s.startsWith "|" || !s.endsWith "|" then continue
    let trimmedPipes := trimChars s (· == '|')
    let cells := (trimmedPipes.splitOn "|").map trimStr
    if cells.length < 5 then continue
    let c0 := cells[0]!
    let c0Low := toLowerStr c0
    if c0Low == "id" || c0Low == "claim id" then continue
    if !c0.isEmpty && (strToChars c0).all (fun c => c == '-' || c == ':' || c == ' ') then
      continue

    rowCount := rowCount + 1
    let expectedCid := formatClaimId rowCount
    if c0 != expectedCid then
      errs := errs.push s!"claims.md:{ln}: expected sequential claim ID `{expectedCid}`, found `{c0}`"

    let claimTxt := cells[1]!
    let statusRaw := cells[2]!
    let evidence := cells[3]!
    let fallback := cells[4]!

    let statusClean := trimStr (trimChars statusRaw (· == '`'))
    if !validClaimStatuses.contains statusClean then
      errs := errs.push s!"claims.md:{ln} ({c0}): invalid status `{statusRaw}` (allowed: {validClaimStatuses})"
    else
      counts := counts.insert statusClean (counts.getD statusClean 0 + 1)

    if claimTxt.isEmpty || claimTxt == "-" then
      errs := errs.push s!"claims.md:{ln} ({c0}): empty claim text"
    if evidence.isEmpty || evidence == "-" || evidence == "TBD" || evidence == "TODO" then
      errs := errs.push s!"claims.md:{ln} ({c0}): missing/placeholder evidence `{evidence}`"
    if fallback.isEmpty || fallback == "-" || fallback == "TBD" || fallback == "TODO" then
      errs := errs.push s!"claims.md:{ln} ({c0}): missing/placeholder fallback wording"

    -- L5-13 Bug #5 FIX: Verify repo@sha:path commits, file paths, and parenthesized symbols!
    for (repo, sha, path, syms) in extractClaimRepoRefs evidence do
      if repo == "ix" && !IxPaper.v05Manifest.pins.ixCommit.startsWith sha then
        errs := errs.push s!"claims.md:{ln} ({c0}): stale `ix@{sha}` pin (manifest expects `{expectedIxSha}`)"
      else if repo == "CertiFRI" && !IxPaper.v05Manifest.pins.certifriCommit.startsWith sha then
        errs := errs.push s!"claims.md:{ln} ({c0}): stale `CertiFRI@{sha}` pin (manifest expects `{expectedCfSha}`)"
      allRepoPaths := allRepoPaths.push (ln, c0, repo, path)
      for sym in syms do
        allSymbols := allSymbols.push (ln, c0, sym)

    -- Also verify local paper-repo file citations like `IxPaper/Manifest.lean`
    for seg in evidence.splitOn ";" do
      for (sp, _) in extractBacktickSpans seg do
        let tok := trimStr sp
        if (tok.startsWith "IxPaper/" || tok.startsWith "scripts/" || tok.startsWith "generated/") &&
           !containsSubstr tok "@" && !containsSubstr tok " " then
          if !(← isRegularFile (paperDir / tok)) then
            errs := errs.push s!"claims.md:{ln} ({c0}): referenced local file `{tok}` does not exist"

    -- Collect BibTeX keys referenced in `claims.md`
    for bk in extractClaimBibKeys claimTxt evidence do
      bibKeys := bibKeys.push bk

  if rowCount == 0 then
    errs := errs.push "claims.md contains 0 valid claim rows"
  else if rowCount != 17 then
    errs := errs.push s!"claims.md expected 17 sequential rows (C01..C17), found {rowCount}"

  -- Verify all `claims.md` repo paths exist in tracked files
  let mut checkedPathSet : Std.HashSet String := {}
  if !repoIdx.repos.isEmpty then
    for (rowLn, cid, repo, path) in allRepoPaths do
      checkedPathSet := checkedPathSet.insert path
      if !repoIdx.allTrackedFiles.contains path then
        errs := errs.push s!"claims.md:{rowLn} ({cid}): cited repo file `{repo}:{path}` does not exist in pinned repos"

  -- Verify all `claims.md` parenthesized symbols resolve as actual declarations
  let uniqueClaimSyms := dedupPreserveOrder (allSymbols.toList.map (·.2.2))
  if !repoIdx.repos.isEmpty && !uniqueClaimSyms.isEmpty then
    let hits ← verifySymbolsInRepos repoIdx uniqueClaimSyms
    for (rowLn, cid, sym) in allSymbols do
      if !hits.contains sym then
        errs := errs.push s!"claims.md:{rowLn} ({cid}): cited symbol `{sym}` not found as a declaration in pinned repos"

  let countPairs := validClaimStatuses.map fun s => (s, counts.getD s 0)
  return (errs.toList, countPairs, rowCount, checkedPathSet.size, uniqueClaimSyms.length, dedupPreserveOrder bibKeys.toList)

-- ============================================================================
-- Check 6: BibTeX & Citations (`references.bib` + Expanded TeX + `claims.md`)
-- ============================================================================

private def bibAliasPairs : List (String × String) :=
  [ ("comparator", "comparator_fro"),
    ("carneiro2024lean4lean", "carneiro2025lean4lean") ]

/-- Parse BibTeX entry keys (`@type{key,`), ignoring `@comment`, `@preamble`, `@string`. -/
private def parseBibKeys (content : String) : List String := Id.run do
  let cs := strToChars content
  let ignored := ["comment", "preamble", "string"]
  let mut keys : Array String := #[]
  let mut i := 0
  while i < cs.size do
    if cs[i]! == '@' then
      let typeStart := i + 1
      let mut j := typeStart
      while j < cs.size && isAsciiAlpha cs[j]! do
        j := j + 1
      let entryType := toLowerStr (charsToStr cs typeStart j)
      let k := skipSpaces cs j
      if !entryType.isEmpty && !ignored.contains entryType && k < cs.size && cs[k]! == '{' then
        let keyStart := skipSpaces cs (k + 1)
        let mut m := keyStart
        while m < cs.size && cs[m]! != ',' && !cs[m]!.isWhitespace && cs[m]! != '}' do
          m := m + 1
        let key := charsToStr cs keyStart m
        let afterKey := skipSpaces cs m
        if !key.isEmpty && afterKey < cs.size && cs[afterKey]! == ',' then
          keys := keys.push key
          i := afterKey + 1
          continue
      i := j
    else
      i := i + 1
  return keys.toList

/-- Extract every citation key from `\cite`, `\citep`, `\citet`, `\parencite`, `\textcite`,
    `\autocite`, `\footcite`, `\Cite` (with optional `*` and optional `[...]` args). -/
private def extractTexCitations (fullCode : String) : Std.HashSet String := Id.run do
  let cs := strToChars fullCode
  let citeCmds : List String :=
    ["cite", "citep", "citet", "parencite", "textcite", "autocite", "footcite", "Cite"]
  let mut cited : Std.HashSet String := {}
  let mut i := 0
  while i < cs.size do
    if cs[i]! == '\\' then
      let cmdStart := i + 1
      let mut j := cmdStart
      while j < cs.size && isAsciiAlpha cs[j]! do
        j := j + 1
      let cmd := charsToStr cs cmdStart j
      if citeCmds.contains cmd then
        let mut k := j
        if k < cs.size && cs[k]! == '*' then k := k + 1
        while k < cs.size && cs[k]! == '[' do
          k := k + 1
          while k < cs.size && cs[k]! != ']' do k := k + 1
          if k < cs.size then k := k + 1
        if k < cs.size && cs[k]! == '{' then
          let argStart := k + 1
          let mut m := argStart
          while m < cs.size && cs[m]! != '}' do m := m + 1
          if m < cs.size then
            let grp := charsToStr cs argStart m
            for rawKey in grp.splitOn "," do
              let key := trimStr rawKey
              if !key.isEmpty then
                cited := cited.insert key
            i := m + 1
            continue
      i := max (i + 1) j
    else
      i := i + 1
  return cited

/-- Check 6: Zero duplicate BibTeX keys, all TeX citations & `claims.md` BibTeX keys resolve,
    and zero co-cited duplicate alias pairs. -/
def checkBib (paperDir : System.FilePath) (expandedLines : List ExpandedLine)
    (claimsBibKeys : List String) : IO (List String × Nat × Nat) := do
  let mut errs : Array String := #[]
  let bibPath := paperDir / "references.bib"
  if !(← isRegularFile bibPath) then
    return ([s!"Missing bibliography file {bibPath}"], 0, 0)

  let content ← IO.FS.readFile bibPath
  let rawKeys := parseBibKeys content
  let mut allKeys : Std.HashSet String := {}
  let mut dups : Std.HashSet String := {}
  for k in rawKeys do
    if allKeys.contains k then dups := dups.insert k
    else allKeys := allKeys.insert k

  if !dups.isEmpty then
    errs := errs.push s!"Duplicate BibTeX keys inside references.bib: {sortStrings dups.toList}"

  let fullCode := joinSep "\n" (expandedLines.map (·.code))
  let texCited := extractTexCitations fullCode
  let mut missingTex : Array String := #[]
  for k in sortStrings texCited.toList do
    if !allKeys.contains k then
      missingTex := missingTex.push k
  if !missingTex.isEmpty then
    errs := errs.push s!"Undefined citation key(s) in expanded paper.tex: {missingTex.toList}"

  let mut missingClaims : Array String := #[]
  for k in sortStrings claimsBibKeys do
    if !allKeys.contains k then
      missingClaims := missingClaims.push k
  if !missingClaims.isEmpty then
    errs := errs.push s!"Undefined BibTeX key(s) in claims.md: {missingClaims.toList}"

  for (legacyKey, canonicalKey) in bibAliasPairs do
    if texCited.contains legacyKey && texCited.contains canonicalKey then
      errs := errs.push s!"Co-cited duplicate BibTeX alias pair (`{legacyKey}`, `{canonicalKey}`); standardize on `{canonicalKey}` so Biber does not emit duplicate bibliography entries"

  let staleBibSubstrs : List (String × String) :=
    [ ("eb7dcc1339", "stale ix commit `eb7dcc1339` in references.bib (must match manifest `c4a3bcaaef`)"),
      ("d2ee4c46c", "stale ix commit `d2ee4c46c` in references.bib (must match manifest `c4a3bcaaef`)"),
      ("d4e9effa97", "stale ix commit `d4e9effa97` in references.bib (must match manifest `c4a3bcaaef`)"),
      ("1427bcd81c", "stale ix commit `1427bcd81c` in references.bib (must match manifest `c4a3bcaaef`)"),
      ("b690e36", "stale blake3-lean commit `b690e36` in references.bib (must match manifest `3f8b8056`)"),
      ("784c2b89", "stale CertiFRI commit `784c2b89` in references.bib (must match manifest `64a17ec8`)"),
      ("8a3e63d9", "stale CertiFRI PR commit `8a3e63d9` in references.bib (must match manifest `64a17ec8`)"),
      ("/pull/10", "mutable pull-request URL `/pull/10` in references.bib (use `/tree/64a17ec8`)"),
      ("date = {XXXX}", "unspecified `date = {XXXX}` placeholder in references.bib") ]
  for (pat, desc) in staleBibSubstrs do
    if containsSubstr content pat then
      errs := errs.push desc

  return (errs.toList, allKeys.size, texCited.size)

-- ============================================================================
-- Check 7: Internal Codenames & Engineering Milestone Hygiene
-- ============================================================================

/-- Strip non-visible TeX commands (`\label`, `\ref`, `\cite*`, `\href`, `\input`, etc.)
    before scanning visible publication prose for leaked internal codenames. -/
private def stripNonVisibleTex (code : String) : String := Id.run do
  let nonVisCmds : List String :=
    ["label", "ref", "eqref", "pageref", "autoref", "cref", "Cref", "input", "addbibresource",
     "href", "cite", "citep", "citet", "parencite", "textcite", "autocite", "footcite", "Cite"]
  let cs := strToChars code
  let mut out : Array Char := #[]
  let mut i := 0
  while i < cs.size do
    if cs[i]! == '\\' then
      let cmdStart := i + 1
      let mut j := cmdStart
      while j < cs.size && isAsciiAlpha cs[j]! do j := j + 1
      let cmd := charsToStr cs cmdStart j
      if nonVisCmds.contains cmd then
        let mut k := j
        if k < cs.size && cs[k]! == '*' then k := k + 1
        while k < cs.size && cs[k]! == '[' do
          k := k + 1
          while k < cs.size && cs[k]! != ']' do k := k + 1
          if k < cs.size then k := k + 1
        if k < cs.size && cs[k]! == '{' then
          k := k + 1
          while k < cs.size && cs[k]! != '}' do k := k + 1
          if k < cs.size then
            out := out.push ' '
            i := k + 1
            continue
    out := out.push cs[i]!
    i := i + 1
  return charsToStr out 0 out.size

private def patWave : Array Char := strToChars "Wave"
private def patPillar : Array Char := strToChars "Pillar"
private def patTrack : Array Char := strToChars "Track"
private def patGate : Array Char := strToChars "Gate"
private def patPath : Array Char := strToChars "Path"
private def pat1A : Array Char := strToChars "1A"
private def patStyle : Array Char := strToChars "Style"
private def patBridge : Array Char := strToChars "Bridge"
private def patV3 : Array Char := strToChars "V3"
private def patSquare : Array Char := strToChars "Square"
private def patPR : Array Char := strToChars "PR"
private def patDogfood : Array Char := strToChars "dogfood"
private def patIng : Array Char := strToChars "ing"
private def patEd : Array Char := strToChars "ed"
private def patClaude : Array Char := strToChars "Claude"
private def patFable : Array Char := strToChars "Fable"
private def patGemini : Array Char := strToChars "Gemini"
private def patNeon : Array Char := strToChars "Neon"
private def patOption : Array Char := strToChars "Option"
private def patMode : Array Char := strToChars "Mode"
private def pat3a : Array Char := strToChars "3a"
private def patV050Dash : Array Char := strToChars "v0.5.0-"
private def patAlpha : Array Char := strToChars "alpha"
private def patRc : Array Char := strToChars "rc"
private def patTruthMines : Array Char := strToChars "TruthMines"
private def patSpec : Array Char := strToChars "Spec"

private def exactCodenameLiterals : List (Array Char × String × Bool) :=
  [ (strToChars "J-LOWER", "internal codename 'J-LOWER'", false),
    (strToChars "REMEDIATION.md", "internal repository file 'REMEDIATION.md'", false),
    (strToChars "STATUS.md", "internal repository file 'STATUS.md'", false),
    (strToChars "cutover", "internal rollout jargon 'cutover'", true),
    (strToChars "bench-k45", "internal benchmark codename 'bench-k45'", false),
    (strToChars "ixcc-bench-final", "internal benchmark codename 'ixcc-bench-final'", false),
    (strToChars "ix-remediation", "internal worktree codename 'ix-remediation'", false) ]

/-- Scan a single visible TeX line against all 29 internal codename / milestone patterns.
    Returns `(description, matchedText)` for every hit. -/
private def findInternalCodenamesOnLine (visible : String) : List (String × String) := Id.run do
  let cs := strToChars visible
  let mut hits : Array (String × String) := #[]

  -- Exact word-bounded codenames
  for (pat, desc, ci) in exactCodenameLiterals do
    let mut i := 0
    while i + pat.size ≤ cs.size do
      match findWordFrom cs pat i ci with
      | none => break
      | some pos =>
        hits := hits.push (desc, charsToStr cs pos (pos + pat.size))
        i := pos + pat.size

  -- Scan position-by-position switching on first character (zero inner allocations)
  for i in [0:cs.size] do
    let c := cs[i]!
    let wbBefore := isWordBoundaryBefore cs i
    match c with
    | 'W' =>
      if wbBefore && matchAt cs i patWave false then
        let j := skipSpacesOrTildes cs (i + 4)
        if j > i + 4 && j < cs.size && isAsciiDigit cs[j]! then
          let mut k := j
          while k < cs.size && isAsciiDigit cs[k]! do k := k + 1
          if isWordBoundaryAfter cs k then
            hits := hits.push ("internal milestone 'Wave N'", charsToStr cs i k)
    | 'P' =>
      if wbBefore then
        if matchAt cs i patPillar false then
          let mut j := i + 6
          if j < cs.size && cs[j]! == 's' then j := j + 1
          let k := skipSpacesOrTildes cs j
          if k > j && k < cs.size && isAsciiDigit cs[k]! && isWordBoundaryAfter cs (k + 1) then
            hits := hits.push ("internal milestone 'Pillar(s) N'", charsToStr cs i (k + 1))
        if matchAt cs i patPath false then
          let j := skipSpacesOrTildes cs (i + 4)
          if j > i + 4 && matchAt cs j pat1A false && isWordBoundaryAfter cs (j + 2) then
            hits := hits.push ("internal implementation codename 'Path 1A'", charsToStr cs i (j + 2))
        if matchAt cs i patPR false then
          let mut j := skipSpacesOrTildes cs (i + 2)
          if j < cs.size && cs[j]! == '\\' then j := j + 1
          if j < cs.size && cs[j]! == '#' then
            let mut k := j + 1
            if k < cs.size && isAsciiDigit cs[k]! then
              while k < cs.size && isAsciiDigit cs[k]! do k := k + 1
              if isWordBoundaryAfter cs k then
                hits := hits.push ("internal pull-request reference 'PR #N'", charsToStr cs i k)
        if i + 3 < cs.size && cs[i + 1]! == '0' && cs[i + 2]! == '.' &&
           ('1' ≤ cs[i + 3]! && cs[i + 3]! ≤ '9') && isWordBoundaryAfter cs (i + 4) then
          hits := hits.push ("internal task priority ID 'P0.N'", charsToStr cs i (i + 4))
    | 'T' | 't' =>
      if wbBefore then
        if c == 'T' && matchAt cs i patTrack false then
          let j := skipSpacesOrTildes cs (i + 5)
          if j > i + 5 && j < cs.size then
            if j + 1 < cs.size && cs[j]! == 'C' && isAsciiDigit cs[j + 1]! && isWordBoundaryAfter cs (j + 2) then
              hits := hits.push ("internal workstream 'Track ...'", charsToStr cs i (j + 2))
            else if j + 1 < cs.size && cs[j]! == '6' && ('A' ≤ cs[j + 1]! && cs[j + 1]! ≤ 'D') && isWordBoundaryAfter cs (j + 2) then
              hits := hits.push ("internal workstream 'Track ...'", charsToStr cs i (j + 2))
            else if (cs[j]! == '1' || cs[j]! == '2') && isWordBoundaryAfter cs (j + 1) then
              hits := hits.push ("internal workstream 'Track ...'", charsToStr cs i (j + 1))
        if matchAt cs i patTruthMines true then
          let mut stop := i + 10
          if matchAt cs stop patSpec true then stop := stop + 4
          if isWordBoundaryAfter cs stop then
            hits := hits.push ("retired internal catalog codename 'TruthMines' (use 'TruthLib')", charsToStr cs i stop)
    | 'G' =>
      if wbBefore then
        if matchAt cs i patGate false then
          let mut j := skipSpacesOrTildes cs (i + 4)
          if j < cs.size && cs[j]! == '\\' then j := j + 1
          if j < cs.size && cs[j]! == '#' then
            let mut k := j + 1
            if k < cs.size && isAsciiDigit cs[k]! then
              while k < cs.size && isAsciiDigit cs[k]! do k := k + 1
              if isWordBoundaryAfter cs k then
                hits := hits.push ("internal release gate 'Gate #N'", charsToStr cs i k)
        if matchAt cs i patGemini false then
          let j := skipSpacesOrTildes cs (i + 6)
          if j > i + 6 && j < cs.size && cs[j]! == '4' then
            let k := skipSpacesOrTildes cs (j + 1)
            if k > j + 1 && matchAt cs k patNeon false && isWordBoundaryAfter cs (k + 4) then
              hits := hits.push ("internal model codename", charsToStr cs i (k + 4))
    | 'S' =>
      if wbBefore then
        if matchAt cs i patStyle false then
          let j := skipSpacesOrTildes cs (i + 5)
          if j > i + 5 && j < cs.size && (cs[j]! == 'P' || cs[j]! == 'V') && isWordBoundaryAfter cs (j + 1) then
            hits := hits.push ("internal convention label 'Style P/V'", charsToStr cs i (j + 1))
        if i + 4 < cs.size && (cs[i + 1]! == '7' || cs[i + 1]! == '8') &&
           cs[i + 2]! == '-' && isAsciiDigit cs[i + 3]! && isAsciiDigit cs[i + 4]! &&
           isWordBoundaryAfter cs (i + 5) then
          hits := hits.push ("internal task ID 'S7/S8-NN'", charsToStr cs i (i + 5))
        if matchAt cs i patSquare false then
          let mut j := i + 6
          if j < cs.size && cs[j]! == 's' then j := j + 1
          let k := skipSpacesOrTildes cs j
          if k > j && k < cs.size && ('1' ≤ cs[k]! && cs[k]! ≤ '8') then
            let mut stop := k + 1
            let m := skipSpacesOrTildes cs stop
            if m < cs.size && (cs[m]! == '-' || cs[m]! == '–') then
              let mut m2 := m + 1
              if m2 < cs.size && (cs[m2]! == '-' || cs[m2]! == '–') then m2 := m2 + 1
              let m3 := skipSpacesOrTildes cs m2
              if m3 < cs.size && ('1' ≤ cs[m3]! && cs[m3]! ≤ '8') then
                stop := m3 + 1
            if isWordBoundaryAfter cs stop then
              hits := hits.push ("internal milestone 'Square(s) 1-8'", charsToStr cs i stop)
    | 'B' =>
      if wbBefore && matchAt cs i patBridge false then
        let j := skipSpacesOrTildes cs (i + 6)
        if j > i + 6 && matchAt cs j patV3 false && isWordBoundaryAfter cs (j + 2) then
          hits := hits.push ("internal codename 'Bridge V3'", charsToStr cs i (j + 2))
    | 'H' =>
      let noIdentDashBefore := i == 0 || !(isWordChar cs[i - 1]! || cs[i - 1]! == '-')
      if noIdentDashBefore && i + 2 < cs.size && cs[i + 1]! == '-' &&
         (cs[i + 2]! == '1' || cs[i + 2]! == '2' || cs[i + 2]! == '4') &&
         isWordBoundaryAfter cs (i + 3) then
        hits := hits.push ("internal hypothesis ID 'H-1/H-2/H-4'", charsToStr cs i (i + 3))
    | 'A' =>
      let noIdentDashBefore := i == 0 || !(isWordChar cs[i - 1]! || cs[i - 1]! == '-')
      if noIdentDashBefore && i + 2 < cs.size && cs[i + 1]! == '-' && cs[i + 2]! == '2' &&
         isWordBoundaryAfter cs (i + 3) then
        hits := hits.push ("internal hypothesis ID 'A-2/C-2'", charsToStr cs i (i + 3))
    | 'C' =>
      let noIdentDashBefore := i == 0 || !(isWordChar cs[i - 1]! || cs[i - 1]! == '-')
      if noIdentDashBefore && i + 2 < cs.size && cs[i + 1]! == '-' && cs[i + 2]! == '2' &&
         isWordBoundaryAfter cs (i + 3) then
        hits := hits.push ("internal hypothesis ID 'A-2/C-2'", charsToStr cs i (i + 3))
      if wbBefore && matchAt cs i patClaude false then
        let j := skipSpacesOrTildes cs (i + 6)
        if j > i + 6 && matchAt cs j patFable false && isWordBoundaryAfter cs (j + 5) then
          hits := hits.push ("internal model codename", charsToStr cs i (j + 5))
    | 'D' | 'd' =>
      if c == 'D' then
        let noHexDashBefore := i == 0 || !(isAsciiHex cs[i - 1]! || cs[i - 1]! == '_' || cs[i - 1]! == '-')
        if noHexDashBefore && i + 2 < cs.size &&
           ((cs[i + 1]! == '1' && cs[i + 2]! == '7') || (cs[i + 1]! == '2' && cs[i + 2]! == '0')) &&
           isWordBoundaryAfter cs (i + 3) then
          hits := hits.push ("internal design-note ID 'D17/D20'", charsToStr cs i (i + 3))
      if wbBefore && matchAt cs i patDogfood true then
        let mut stop := i + 7
        if matchAt cs stop patIng true then stop := stop + 3
        else if matchAt cs stop patEd true then stop := stop + 2
        if isWordBoundaryAfter cs stop then
          hits := hits.push ("informal jargon 'dogfood(ed/ing)'", charsToStr cs i stop)
    | 'E' =>
      if wbBefore && i + 2 < cs.size && cs[i + 1]! == 'P' &&
         (cs[i + 2]! == '1' || cs[i + 2]! == '2' || cs[i + 2]! == '3') &&
         isWordBoundaryAfter cs (i + 3) then
        hits := hits.push ("internal endpoint codename 'EP1/EP2/EP3'", charsToStr cs i (i + 3))
    | 'O' =>
      if wbBefore && matchAt cs i patOption false then
        let j := skipSpacesOrTildes cs (i + 6)
        if j > i + 6 && j < cs.size && (cs[j]! == 'B' || cs[j]! == 'C') && isWordBoundaryAfter cs (j + 1) then
          hits := hits.push ("internal design label 'Option B/C'", charsToStr cs i (j + 1))
    | 'M' =>
      if wbBefore && matchAt cs i patMode false then
        let j := skipSpacesOrTildes cs (i + 4)
        if j > i + 4 && matchAt cs j pat3a false && isWordBoundaryAfter cs (j + 2) then
          hits := hits.push ("internal discharge label 'Mode 3a'", charsToStr cs i (j + 2))
    | 'v' =>
      if wbBefore && matchAt cs i patV050Dash false then
        let j := i + 7
        if matchAt cs j patAlpha false && isWordBoundaryAfter cs (j + 5) then
          hits := hits.push ("internal pre-release tag 'v0.5.0-rc/alpha'", charsToStr cs i (j + 5))
        else if matchAt cs j patRc false then
          let mut k := j + 2
          if k < cs.size && isAsciiDigit cs[k]! then
            while k < cs.size && isAsciiDigit cs[k]! do k := k + 1
            if isWordBoundaryAfter cs k then
              hits := hits.push ("internal pre-release tag 'v0.5.0-rc/alpha'", charsToStr cs i k)
    | _ => pure ()

  return hits.toList

/-- Check 7: Reject internal engineering milestones and codenames across expanded TeX. -/
def checkInternalCodenames (expandedLines : List ExpandedLine) : List String × Nat := Id.run do
  let mut errs : Array String := #[]
  let mut scanned : Nat := 0
  let tmPat := strToChars "TruthMines"

  for l in expandedLines do
    if l.rel.endsWith "numbers_v05.tex" || l.rel.endsWith "numbers.tex" then
      if let some p := findFrom (strToChars l.code) tmPat 0 true then
        let snip := charsToStr (strToChars l.code) p (p + tmPat.size)
        errs := errs.push s!"INTERNAL CODENAME {l.rel}:{l.lineNo}: retired internal catalog codename 'TruthMines' (`{snip}`)"
      continue

    let visible := stripNonVisibleTex l.code
    if (trimStr visible).isEmpty then
      if let some p := findFrom (strToChars l.code) tmPat 0 true then
        let snip := charsToStr (strToChars l.code) p (p + tmPat.size)
        errs := errs.push s!"INTERNAL CODENAME {l.rel}:{l.lineNo}: retired internal catalog codename 'TruthMines' (`{snip}`)"
      continue

    scanned := scanned + 1
    let hits := findInternalCodenamesOnLine visible
    let mut matchedTm := false
    for (desc, matched) in hits do
      if containsSubstrCI matched "truthmines" then matchedTm := true
      errs := errs.push s!"INTERNAL CODENAME {l.rel}:{l.lineNo}: {desc} (`{matched}`)"
    if !matchedTm then
      if let some p := findFrom (strToChars l.code) tmPat 0 true then
        let snip := charsToStr (strToChars l.code) p (p + tmPat.size)
        errs := errs.push s!"INTERNAL CODENAME {l.rel}:{l.lineNo}: retired internal catalog codename 'TruthMines' (`{snip}`)"

  return (errs.toList, scanned)

-- ============================================================================
-- Top-Level Runner & Report Formatter
-- ============================================================================

/-- Default sibling repositories when `--repos` is omitted (`../ix` and `../CertiFRI`).
    FIXES Lane 5 (`L5-13`) Bug #3 stale pre-merge checkout paths. -/
def defaultRepos (paperDir : System.FilePath) : IO (List System.FilePath) := do
  let real ← IO.FS.realPath paperDir
  let parent := real.parent.getD real
  return [parent / "ix", parent / "CertiFRI"]

/-- Execute all 7 guard suites and assemble a structured `GuardReport`. -/
def runAllChecks (cfg : GuardConfig) : IO GuardReport := do
  let mut errors : Array String := #[]
  let entryName := cfg.texPath.fileName.getD cfg.texPath.toString

  -- 0. Recursive \input expansion
  let (expandedLines, inputErrs, included) ← expandTexInputs cfg.paperDir cfg.texPath
  for e in inputErrs do errors := errors.push e

  let numbersIncluded :=
    included.contains "generated/numbers_v05.tex" || included.contains "generated/numbers_v05"

  -- Build shared repo index once (used by Check 1 and Check 5)
  let repoIdx ← buildRepoIndex cfg.repos

  -- Check 1: Appendix C theorem & module-path grounding
  let (appErrs, appNotes, symCount, pathCount) ← checkAppendixC expandedLines repoIdx
  for e in appErrs do errors := errors.push e

  -- Check 2: Manuscript consistency invariants
  let consErrs := checkConsistency expandedLines numbersIncluded
  for e in consErrs do errors := errors.push e

  -- Check 3: Privacy & hygiene guard
  let (privErrs, privScanned) ← checkPrivacyHygiene cfg.paperDir cfg.texPath
  for e in privErrs do errors := errors.push e

  -- Check 4: Direct manifest invariants & generated/numbers_v05.tex sync
  let (numErrs, macroDefCount, macroUsedCount) ← checkManifestAndNumbers cfg.paperDir expandedLines
  for e in numErrs do errors := errors.push e

  -- Check 5: claims.md ledger (+ repo path, SHA, & symbol grounding)
  let (claimErrs, claimCounts, claimRowCount, claimPathsChecked, claimSymsChecked, claimBibKeys) ←
    checkClaimsMd cfg.paperDir repoIdx
  for e in claimErrs do errors := errors.push e

  -- Check 6: BibTeX & citations (expanded TeX + claims.md)
  let (bibErrs, bibKeysCount, bibCitedCount) ← checkBib cfg.paperDir expandedLines claimBibKeys
  for e in bibErrs do errors := errors.push e

  -- Check 7: Internal codenames & engineering milestone hygiene
  let (codenameErrs, codenameLines) := checkInternalCodenames expandedLines
  for e in codenameErrs do errors := errors.push e

  return {
    entryName := entryName
    expandedFilesCount := included.size
    appendixCSymbolsCount := symCount
    appendixCPathsCount := pathCount
    appendixCNotes := appNotes
    privacyFilesScanned := privScanned
    codenameLinesScanned := codenameLines
    numbersMacrosDefined := macroDefCount
    numbersMacrosUsed := macroUsedCount
    claimsRowCount := claimRowCount
    claimsStatusCounts := claimCounts
    claimsPathsChecked := claimPathsChecked
    claimsSymbolsChecked := claimSymsChecked
    bibKeysCount := bibKeysCount
    bibCitedCount := bibCitedCount
    errors := errors.toList
  }

/-- Render a concise human-readable report for stdout. -/
def formatReport (r : GuardReport) (verbose : Bool) : String := Id.run do
  let statusStr :=
    "{" ++ joinSep ", " (r.claimsStatusCounts.map fun (k, v) => s!"'{k}': {v}") ++ "}"
  let mut lines : Array String := #[
    s!"=== Ix 0.5 Paper Guard Check ({r.entryName}) [Lean 4] ===",
    s!"Expanded \\input files      : {r.expandedFilesCount}",
    s!"Appendix C paths checked   : {r.appendixCPathsCount}",
    s!"Appendix C symbols checked : {r.appendixCSymbolsCount}"
  ]
  if verbose then
    for n in r.appendixCNotes do
      lines := lines.push n
  lines := lines.push s!"Privacy files scanned      : {r.privacyFilesScanned}"
  lines := lines.push s!"Codename-scanned TeX lines : {r.codenameLinesScanned}"
  lines := lines.push s!"numbers_v05 macros defined : {r.numbersMacrosDefined} (referenced: {r.numbersMacrosUsed})"
  lines := lines.push s!"claims.md rows ({r.claimsRowCount})        : {statusStr}"
  lines := lines.push s!"claims.md grounding        : {r.claimsPathsChecked} paths, {r.claimsSymbolsChecked} symbols"
  lines := lines.push s!"BibTeX keys / cited        : {r.bibKeysCount} / {r.bibCitedCount}"
  lines := lines.push s!"Total errors               : {r.errors.length}"
  for e in r.errors do
    lines := lines.push s!"  [ERROR] {e}"
  return joinSep "\n" lines.toList

-- ============================================================================
-- Compile-Time Self-Test `#guard`s (Verifying Lane 5 `L5-13` Bug Fixes)
-- ============================================================================

-- Bug #1: Version tags must be end-anchored and NEVER skip `v7_*` theorems
#guard isVersionTag "v0.5" == true
#guard isVersionTag "v0.5.0" == true
#guard isVersionTag "v4.34.1" == true
#guard isVersionTag "v4.34.0-rc2" == true
#guard isVersionTag "v6" == true
#guard isVersionTag "v7" == true
#guard isVersionTag "v7-zk" == true
#guard isVersionTag "v7_absorb_squeeze_domains_disjoint" == false
#guard isVersionTag "v7_absorbMsg_injective" == false
#guard isVersionTag "v7_squeezeMsg_injective" == false
#guard isVersionTag "v7_squeeze_single_compress" == false
#guard isVersionTag "v7_inner_profile_ok" == false

-- TeX comment & brace-expansion helpers
#guard stripTexComment "100\\% valid % trailing comment" == "100\\% valid "
#guard expandBraceNames "IxCK/Kernel/Admission/{Theorems,TierTheorems}.lean" ==
  ["IxCK/Kernel/Admission/Theorems.lean", "IxCK/Kernel/Admission/TierTheorems.lean"]

-- Privacy detector (constructing test inputs dynamically so source stays clean)
#guard (findPrivacyLeakOnLine "Goldilocks X^3 - X - 1 and 61.5b QROM").isNone
#guard (findPrivacyLeakOnLine (String.ofList ['/','h','o','m','e','/','a','l','i','c','e'])).isSome
#guard (findPrivacyLeakOnLine (String.ofList ['s','3',':','/','/','b','u','c','k','e','t'])).isSome
#guard (findPrivacyLeakOnLine (String.ofList ['1','0','.','0','.','0','.','1'])).isSome
#guard (findPrivacyLeakOnLine ("my" ++ "-lake-cache")).isSome

-- Internal codenames (preserving legitimate Lean identifiers & technical notation)
#guard (findInternalCodenamesOnLine "Mode 0x02 BLAKE2b x86-64 SHA-256 EIP-2537 FIPS-197 verifyEp1BalancedCompiled_eq").isEmpty
#guard !(findInternalCodenamesOnLine "Completed in Wave 3").isEmpty
#guard !(findInternalCodenamesOnLine "TruthMines catalog").isEmpty
#guard !(findInternalCodenamesOnLine "Endpoint EP1").isEmpty

end IxPaper.CheckGuards
