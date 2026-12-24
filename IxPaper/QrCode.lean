/-!
Pure-stdlib Lean 4.34.1 port of:
  - GF(256) arithmetic & Reed-Solomon error-correction remainder
  - ISO/IEC 18004 QR Code Model 2 (Error Correction Level L) encoder
  - Exact zlib 1.3.2 `deflate(level=9)` (`deflate_slow` + `trees.c` + Adler-32)
  - Deterministic single-page vector PDF emitter & LaTeX `\href` wrapper
Matches `scripts/gen_paper_assets.py` and generated QR PDF / `.tex` assets byte-for-byte.
-/

namespace IxPaper.QrCode

-- =============================================================================
-- ISO/IEC 18004 Tables & GF(256) / Reed-Solomon
-- =============================================================================

/-- ISO/IEC 18004 Table 9 for Error Correction Level L (`ec_format_bits = 0b01`).
    Index = version (1..40) -> `(ecCwPerBlock, g1Blocks, g1DataCw, g2Blocks, g2DataCw)`. -/
private def qrEccL : Array (Nat × Nat × Nat × Nat × Nat) := #[
  (0, 0, 0, 0, 0),       -- unused version 0
  (7,  1, 19,  0, 0),    (10, 1, 34,  0, 0),
  (15, 1, 55,  0, 0),    (20, 1, 80,  0, 0),
  (26, 1, 108, 0, 0),    (18, 2, 68,  0, 0),
  (20, 2, 78,  0, 0),    (24, 2, 97,  0, 0),
  (30, 2, 116, 0, 0),    (18, 2, 68,  2, 69),
  (20, 4, 81,  0, 0),    (24, 2, 92,  2, 93),
  (26, 4, 107, 0, 0),    (30, 3, 115, 1, 116),
  (22, 5, 87,  1, 88),   (24, 5, 98,  1, 99),
  (28, 1, 107, 5, 108),  (30, 5, 120, 1, 121),
  (28, 3, 113, 4, 114),  (28, 3, 107, 5, 108),
  (28, 4, 116, 4, 117),  (28, 2, 111, 7, 112),
  (30, 4, 121, 5, 122),  (30, 6, 117, 4, 118),
  (26, 8, 106, 4, 107),  (28, 10, 114, 2, 115),
  (30, 8, 122, 4, 123),  (30, 3, 117, 10, 118),
  (30, 7, 116, 7, 117),  (30, 5, 115, 10, 116),
  (30, 13, 115, 3, 116), (30, 17, 115, 0, 0),
  (30, 17, 115, 1, 116), (30, 13, 115, 6, 116),
  (30, 12, 121, 7, 122), (30, 6, 121, 14, 122),
  (30, 17, 122, 4, 123), (30, 4, 122, 18, 123),
  (30, 20, 117, 4, 118), (30, 19, 118, 6, 119)
]

private def qrAlign : Array (Array Nat) := #[
  #[], -- unused version 0
  #[], #[6, 18], #[6, 22], #[6, 26], #[6, 30], #[6, 34],
  #[6, 22, 38], #[6, 24, 42], #[6, 26, 46], #[6, 28, 50],
  #[6, 30, 54], #[6, 32, 58], #[6, 34, 62], #[6, 26, 46, 66],
  #[6, 26, 48, 70], #[6, 26, 50, 74], #[6, 30, 54, 78],
  #[6, 30, 56, 82], #[6, 30, 58, 86], #[6, 34, 62, 90],
  #[6, 28, 50, 72, 94], #[6, 26, 50, 74, 98], #[6, 30, 54, 78, 102],
  #[6, 28, 54, 80, 106], #[6, 32, 58, 84, 110], #[6, 30, 58, 86, 114],
  #[6, 34, 62, 90, 118], #[6, 26, 50, 74, 98, 122],
  #[6, 30, 54, 78, 102, 126], #[6, 26, 52, 78, 104, 130],
  #[6, 30, 56, 82, 108, 134], #[6, 34, 60, 86, 112, 138],
  #[6, 30, 58, 86, 114, 142], #[6, 34, 62, 90, 118, 146],
  #[6, 30, 54, 78, 102, 126, 150], #[6, 24, 50, 76, 102, 128, 154],
  #[6, 28, 54, 80, 106, 132, 158], #[6, 32, 58, 84, 110, 136, 162],
  #[6, 26, 54, 82, 110, 138, 166], #[6, 30, 58, 86, 114, 142, 170]
]

private def gfTables : Array Nat × Array Nat := Id.run do
  let mut exp := Array.replicate 512 0
  let mut log := Array.replicate 256 0
  let mut x := 1
  for i in [0:255] do
    exp := exp.set! i x
    log := log.set! x i
    x := x <<< 1
    if (x &&& 0x100) != 0 then
      x := x ^^^ 0x11D
  for i in [255:512] do
    exp := exp.set! i exp[i - 255]!
  return (exp, log)

private def gfExp : Array Nat := gfTables.1
private def gfLog : Array Nat := gfTables.2

/-- GF(256) multiplication with primitive polynomial `0x11D`. -/
def gfMul (a b : Nat) : Nat :=
  if a == 0 || b == 0 then 0 else gfExp[gfLog[a]! + gfLog[b]!]!

/-- Reed-Solomon error-correction remainder of length `ecLen` over GF(256). -/
def rsRemainder (data : Array Nat) (ecLen : Nat) : Array Nat := Id.run do
  let mut gen : Array Nat := #[1]
  for i in [0:ecLen] do
    let root := gfExp[i]!
    let mut nxt := Array.replicate (gen.size + 1) 0
    for j in [0:gen.size] do
      let c := gen[j]!
      nxt := nxt.set! j (nxt[j]! ^^^ c)
      nxt := nxt.set! (j + 1) (nxt[j + 1]! ^^^ gfMul c root)
    gen := nxt
  let mut rem := Array.replicate ecLen 0
  for byte in data do
    let factor := byte ^^^ rem[0]!
    let mut shifted := Array.mkEmpty ecLen
    for j in [1:ecLen] do
      shifted := shifted.push rem[j]!
    shifted := shifted.push 0
    if factor != 0 then
      for j in [0:ecLen] do
        shifted := shifted.set! j (shifted[j]! ^^^ gfMul gen[j + 1]! factor)
    rem := shifted
  return rem

private def alnumMap (c : Char) : Option Nat :=
  if '0' <= c && c <= '9' then some (c.toNat - '0'.toNat)
  else if 'A' <= c && c <= 'Z' then some (10 + c.toNat - 'A'.toNat)
  else match c with
    | ' ' => some 36
    | '$' => some 37
    | '%' => some 38
    | '*' => some 39
    | '+' => some 40
    | '-' => some 41
    | '.' => some 42
    | '/' => some 43
    | ':' => some 44
    | _   => none

private def pushBits (bits : Array Nat) (val nbits : Nat) : Array Nat := Id.run do
  let mut out := bits
  for k in [0:nbits] do
    let sh := nbits - 1 - k
    out := out.push ((val >>> sh) &&& 1)
  return out

/-- Encode QR `"byte"` and `"alnum"` segments into a bitstream for the given `version`. -/
def qrEncodeSegments (segments : List (String × String)) (version : Nat) :
    Except String (Array Nat) := do
  let byteCb := if version <= 9 then 8 else 16
  let alnumCb := if version <= 9 then 9 else if version <= 26 then 11 else 13
  let mut bits : Array Nat := #[]
  for (mode, text) in segments do
    if mode == "byte" then
      let raw := text.toUTF8
      bits := pushBits bits 0b0100 4
      bits := pushBits bits raw.size byteCb
      for i in [0:raw.size] do
        bits := pushBits bits (raw.get! i).toNat 8
    else if mode == "alnum" then
      let cs := text.toList.toArray
      bits := pushBits bits 0b0010 4
      bits := pushBits bits cs.size alnumCb
      let mut i := 0
      let n := cs.size
      while i + 1 < n do
        let some v0 := alnumMap cs[i]!
          | throw s!"character not in QR Alphanumeric set: {cs[i]!}"
        let some v1 := alnumMap cs[i + 1]!
          | throw s!"character not in QR Alphanumeric set: {cs[i + 1]!}"
        bits := pushBits bits (v0 * 45 + v1) 11
        i := i + 2
      if i < n then
        let some v0 := alnumMap cs[i]!
          | throw s!"character not in QR Alphanumeric set: {cs[i]!}"
        bits := pushBits bits v0 6
    else
      throw s!"unsupported QR mode: {mode}"
  return bits

/-- BCH(15, 5) format information word masked with `0x5412`. -/
def qrBchFormat (ecBits mask : Nat) : Nat := Id.run do
  let data := (ecBits <<< 3) ||| mask
  let mut rem := data <<< 10
  for k in [0:5] do
    let sh := 4 - k
    if (rem &&& (1 <<< (sh + 10))) != 0 then
      rem := rem ^^^ (0x537 <<< sh)
  return ((data <<< 10) ||| rem) ^^^ 0x5412

/-- BCH(18, 6) version information word (for versions >= 7). -/
def qrBchVersion (version : Nat) : Nat := Id.run do
  let mut rem := version <<< 12
  for k in [0:6] do
    let sh := 5 - k
    if (rem &&& (1 <<< (sh + 12))) != 0 then
      rem := rem ^^^ (0x1F25 <<< sh)
  return (version <<< 12) ||| rem

/-- ISO/IEC 18004 mask pattern predicate for mask `0..7` at `(r, c)`. -/
def qrMaskCond (mask r c : Nat) : Bool :=
  match mask with
  | 0 => (r + c) % 2 == 0
  | 1 => r % 2 == 0
  | 2 => c % 3 == 0
  | 3 => (r + c) % 3 == 0
  | 4 => ((r / 2) + (c / 3)) % 2 == 0
  | 5 => ((r * c) % 2) + ((r * c) % 3) == 0
  | 6 => (((r * c) % 2) + ((r * c) % 3)) % 2 == 0
  | _ => (((r + c) % 2) + ((r * c) % 3)) % 2 == 0

private def pat1 : Array Nat := #[1, 0, 1, 1, 1, 0, 1, 0, 0, 0, 0]
private def pat2 : Array Nat := #[0, 0, 0, 0, 1, 0, 1, 1, 1, 0, 1]

private def matchPatRow (row : Array Nat) (start : Nat) (pat : Array Nat) : Bool := Id.run do
  for k in [0:11] do
    if row[start + k]! != pat[k]! then
      return false
  return true

private def matchPatCol (grid : Array (Array Nat)) (c start : Nat) (pat : Array Nat) : Bool := Id.run do
  for k in [0:11] do
    if grid[start + k]![c]! != pat[k]! then
      return false
  return true

/-- ISO/IEC 18004 four-rule mask penalty score. -/
def qrPenalty (grid : Array (Array Nat)) : Nat := Id.run do
  let n := grid.size
  let mut score := 0
  -- Rule 1: horizontal runs
  for r in [0:n] do
    let row := grid[r]!
    let mut run := 1
    for c in [1:n] do
      if row[c]! == row[c - 1]! then
        run := run + 1
      else
        if run >= 5 then
          score := score + (run - 2)
        run := 1
    if run >= 5 then
      score := score + (run - 2)
  -- Rule 1: vertical runs
  for c in [0:n] do
    let mut run := 1
    for r in [1:n] do
      if grid[r]![c]! == grid[r - 1]![c]! then
        run := run + 1
      else
        if run >= 5 then
          score := score + (run - 2)
        run := 1
    if run >= 5 then
      score := score + (run - 2)
  -- Rule 2: 2x2 uniform blocks
  for r in [0:n - 1] do
    let r0 := grid[r]!
    let r1 := grid[r + 1]!
    for c in [0:n - 1] do
      let v := r0[c]!
      if v == r0[c + 1]! && v == r1[c]! && v == r1[c + 1]! then
        score := score + 3
  -- Rule 3: finder-like 1:1:3:1:1 patterns (horizontal & vertical)
  if n >= 11 then
    for r in [0:n] do
      let row := grid[r]!
      for c in [0:n - 10] do
        if matchPatRow row c pat1 || matchPatRow row c pat2 then
          score := score + 40
    for c in [0:n] do
      for r in [0:n - 10] do
        if matchPatCol grid c r pat1 || matchPatCol grid c r pat2 then
          score := score + 40
  -- Rule 4: dark/light balance
  let mut dark := 0
  for r in [0:n] do
    let row := grid[r]!
    for c in [0:n] do
      dark := dark + row[c]!
  let total := n * n
  let a := dark * 20
  let b := total * 10
  let diff := if a >= b then a - b else b - a
  score := score + (diff / total) * 10
  return score

/-- Build an ISO/IEC 18004 QR Code Model 2 matrix at Error Correction Level L.
    Returns `(version, grid)` where `grid` is `n × n` of `0`/`1` modules. -/
def makeQrMatrix (segments : List (String × String)) :
    Except String (Nat × Array (Array Nat)) := do
  let mut version := 0
  for v in [1:41] do
    let (_, g1b, g1d, g2b, g2d) := qrEccL[v]!
    let bits ← qrEncodeSegments segments v
    if bits.size <= (g1b * g1d + g2b * g2d) * 8 then
      version := v
      break
  if version == 0 then
    throw "QR payload exceeds Version 40-L capacity"

  let (ecCw, g1b, g1d, g2b, g2d) := qrEccL[version]!
  let totalDataCw := g1b * g1d + g2b * g2d
  let capBits := totalDataCw * 8
  let mut bits ← qrEncodeSegments segments version
  let termLen := min 4 (capBits - bits.size)
  for _ in [0:termLen] do
    bits := bits.push 0
  while bits.size % 8 != 0 do
    bits := bits.push 0
  let mut dataCw : Array Nat := Array.mkEmpty totalDataCw
  for i in [0:bits.size / 8] do
    let mut cw := 0
    for b in [0:8] do
      cw := cw ||| (bits[i * 8 + b]! <<< (7 - b))
    dataCw := dataCw.push cw
  let mut padIdx := 0
  while dataCw.size < totalDataCw do
    dataCw := dataCw.push (if padIdx % 2 == 0 then 0xEC else 0x11)
    padIdx := padIdx + 1

  let mut blocks : Array (Array Nat) := #[]
  let mut ecBlocks : Array (Array Nat) := #[]
  let mut idx := 0
  for (count, length) in #[(g1b, g1d), (g2b, g2d)] do
    for _ in [0:count] do
      let blk := dataCw.extract idx (idx + length)
      idx := idx + length
      blocks := blocks.push blk
      ecBlocks := ecBlocks.push (rsRemainder blk ecCw)

  let mut maxBlkLen := 0
  for blk in blocks do
    if blk.size > maxBlkLen then
      maxBlkLen := blk.size
  let mut stream : Array Nat := #[]
  for i in [0:maxBlkLen] do
    for blk in blocks do
      if i < blk.size then
        stream := stream.push blk[i]!
  for i in [0:ecCw] do
    for eblk in ecBlocks do
      stream := stream.push eblk[i]!

  let mut bitstream : Array Nat := Array.mkEmpty (stream.size * 8)
  for cw in stream do
    for k in [0:8] do
      bitstream := bitstream.push ((cw >>> (7 - k)) &&& 1)

  let n := 17 + 4 * version
  let mut grid : Array (Array Nat) := Array.replicate n (Array.replicate n 0)
  let mut isFunc : Array (Array Bool) := Array.replicate n (Array.replicate n false)

  let setFunc (g : Array (Array Nat)) (f : Array (Array Bool)) (r c val : Nat) :
      Array (Array Nat) × Array (Array Bool) :=
    if r < n && c < n then
      (g.set! r (g[r]!.set! c val), f.set! r (f[r]!.set! c true))
    else
      (g, f)

  -- Finder patterns + separators
  for (fr, fc) in #[(0, 0), (0, n - 7), (n - 7, 0)] do
    for drOff in [0:9] do
      let dr : Int := (drOff : Int) - 1
      for dcOff in [0:9] do
        let dc : Int := (dcOff : Int) - 1
        let rr : Int := (fr : Int) + dr
        let cc : Int := (fc : Int) + dc
        if 0 <= rr && rr < n && 0 <= cc && cc < n then
          let val :=
            if 0 <= dr && dr <= 6 && 0 <= dc && dc <= 6 then
              let dark := dr == 0 || dr == 6 || dc == 0 || dc == 6 ||
                (2 <= dr && dr <= 4 && 2 <= dc && dc <= 4)
              if dark then 1 else 0
            else 0
          let (g', f') := setFunc grid isFunc rr.toNat cc.toNat val
          grid := g'
          isFunc := f'

  -- Timing patterns + dark module
  for i in [8:n - 8] do
    let bit := if i % 2 == 0 then 1 else 0
    let (g1, f1) := setFunc grid isFunc 6 i bit
    let (g2, f2) := setFunc g1 f1 i 6 bit
    grid := g2
    isFunc := f2
  let (gd, fd) := setFunc grid isFunc (n - 8) 8 1
  grid := gd
  isFunc := fd

  -- Alignment patterns
  let coords := qrAlign[version]!
  if coords.size > 0 then
    let lastCoord := coords[coords.size - 1]!
    for ar in coords do
      for ac in coords do
        if (ar == 6 && ac == 6) || (ar == 6 && ac == lastCoord) || (ar == lastCoord && ac == 6) then
          continue
        for drOff in [0:5] do
          let dr : Int := (drOff : Int) - 2
          for dcOff in [0:5] do
            let dc : Int := (dcOff : Int) - 2
            let m := max dr.natAbs dc.natAbs
            let val := if m == 0 || m == 2 then 1 else 0
            let rr : Int := (ar : Int) + dr
            let cc : Int := (ac : Int) + dc
            let (g', f') := setFunc grid isFunc rr.toNat cc.toNat val
            grid := g'
            isFunc := f'

  -- Reserve format information areas
  for i in [0:9] do
    if i != 6 then
      isFunc := isFunc.set! 8 (isFunc[8]!.set! i true)
      isFunc := isFunc.set! i (isFunc[i]!.set! 8 true)
  for i in [0:8] do
    isFunc := isFunc.set! 8 (isFunc[8]!.set! (n - 1 - i) true)
  for i in [0:7] do
    isFunc := isFunc.set! (n - 1 - i) (isFunc[n - 1 - i]!.set! 8 true)

  -- Version information (version >= 7)
  if version >= 7 then
    let vbits := qrBchVersion version
    for i in [0:18] do
      let bit := (vbits >>> i) &&& 1
      let r := i / 3
      let c := n - 11 + (i % 3)
      let (g1, f1) := setFunc grid isFunc r c bit
      let (g2, f2) := setFunc g1 f1 c r bit
      grid := g2
      isFunc := f2

  -- Zig-zag data placement
  let mut bi := 0
  let mut upward := true
  let mut col : Int := (n : Int) - 1
  while col > 0 do
    if col == 6 then
      col := col - 1
    for step in [0:n] do
      let r := if upward then n - 1 - step else step
      for dc in #[0, 1] do
        let cc := col.toNat - dc
        if !isFunc[r]![cc]! then
          let bit := if bi < bitstream.size then bitstream[bi]! else 0
          grid := grid.set! r (grid[r]!.set! cc bit)
          bi := bi + 1
    upward := !upward
    col := col - 2

  let coords1 : Array (Nat × Nat) := #[
    (8, 0), (8, 1), (8, 2), (8, 3), (8, 4), (8, 5), (8, 7), (8, 8),
    (7, 8), (5, 8), (4, 8), (3, 8), (2, 8), (1, 8), (0, 8)
  ]
  let coords2 : Array (Nat × Nat) := #[
    (n - 1, 8), (n - 2, 8), (n - 3, 8), (n - 4, 8), (n - 5, 8), (n - 6, 8), (n - 7, 8),
    (8, n - 8), (8, n - 7), (8, n - 6), (8, n - 5), (8, n - 4), (8, n - 3), (8, n - 2), (8, n - 1)
  ]

  -- Evaluate all 8 masks and select lowest penalty (ties broken by lower mask ID)
  let mut bestScore : Nat := 1000000000000000000
  let mut bestGrid : Array (Array Nat) := grid
  for mask in [0:8] do
    let mut cand : Array (Array Nat) := Array.mkEmpty n
    for r in [0:n] do
      let grow := grid[r]!
      let frow := isFunc[r]!
      let mut crow : Array Nat := Array.mkEmpty n
      for c in [0:n] do
        let flip := if !frow[c]! && qrMaskCond mask r c then 1 else 0
        crow := crow.push (grow[c]! ^^^ flip)
      cand := cand.push crow
    let fbits := qrBchFormat 0b01 mask
    for i in [0:15] do
      let bit := (fbits >>> (14 - i)) &&& 1
      let (r1, c1) := coords1[i]!
      let (r2, c2) := coords2[i]!
      cand := cand.set! r1 (cand[r1]!.set! c1 bit)
      cand := cand.set! r2 (cand[r2]!.set! c2 bit)
    let sc := qrPenalty cand
    if sc < bestScore then
      bestScore := sc
      bestGrid := cand

  return (version, bestGrid)

-- =============================================================================
-- Exact Pure-Lean zlib 1.3.2 `deflate(level=9)` (`deflate_slow` + `trees.c`)
-- =============================================================================

private def zExtraLBits : Array Nat := #[
  0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 2, 2, 2, 2,
  3, 3, 3, 3, 4, 4, 4, 4, 5, 5, 5, 5, 0
]

private def zExtraDBits : Array Nat := #[
  0, 0, 0, 0, 1, 1, 2, 2, 3, 3, 4, 4, 5, 5, 6, 6,
  7, 7, 8, 8, 9, 9, 10, 10, 11, 11, 12, 12, 13, 13
]

private def zExtraBlBits : Array Nat := #[
  0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2, 3, 7
]

private def zBlOrder : Array Nat := #[
  16, 17, 18, 0, 8, 7, 9, 6, 10, 5, 11, 4, 12, 3, 13, 2, 14, 1, 15
]

private def zBiReverse (code0 len0 : Nat) : Nat := Id.run do
  let mut code := code0
  let mut res := 0
  for _ in [0:len0] do
    res := (res ||| (code &&& 1)) <<< 1
    code := code >>> 1
  return res >>> 1

private def zGenCodes (treeLen : Array Nat) (maxCode : Nat) (blCount : Array Nat) : Array Nat := Id.run do
  let mut nextCode := Array.replicate 16 0
  let mut code := 0
  for bits in [1:16] do
    code := (code + blCount[bits - 1]!) <<< 1
    nextCode := nextCode.set! bits code
  let mut treeCode := Array.replicate treeLen.size 0
  for n in [0:maxCode + 1] do
    let l := treeLen[n]!
    if l != 0 then
      let nc := nextCode[l]!
      treeCode := treeCode.set! n (zBiReverse nc l)
      nextCode := nextCode.set! l (nc + 1)
  return treeCode

private structure ZStaticTables where
  lengthCode  : Array Nat
  baseLength  : Array Nat
  distCode    : Array Nat
  baseDist    : Array Nat
  staticLCode : Array Nat
  staticLLen  : Array Nat
  staticDCode : Array Nat
  staticDLen  : Array Nat

private def zStatic : ZStaticTables := Id.run do
  let mut lengthCode := Array.replicate 256 0
  let mut baseLength := Array.replicate 29 0
  let mut length := 0
  for code in [0:28] do
    baseLength := baseLength.set! code length
    for _ in [0:(1 <<< zExtraLBits[code]!)] do
      lengthCode := lengthCode.set! length code
      length := length + 1
  lengthCode := lengthCode.set! (length - 1) 28
  baseLength := baseLength.set! 28 255

  let mut distCode := Array.replicate 512 0
  let mut baseDist := Array.replicate 30 0
  let mut dist := 0
  for code in [0:16] do
    baseDist := baseDist.set! code dist
    for _ in [0:(1 <<< zExtraDBits[code]!)] do
      distCode := distCode.set! dist code
      dist := dist + 1
  dist := dist >>> 7
  for code in [16:30] do
    baseDist := baseDist.set! code (dist <<< 7)
    for _ in [0:(1 <<< (zExtraDBits[code]! - 7))] do
      distCode := distCode.set! (256 + dist) code
      dist := dist + 1

  let mut blCount := Array.replicate 16 0
  let mut staticLLen := Array.replicate 288 0
  for n in [0:288] do
    let l := if n <= 143 then 8 else if n <= 255 then 9 else if n <= 279 then 7 else 8
    staticLLen := staticLLen.set! n l
    blCount := blCount.set! l (blCount[l]! + 1)
  let staticLCode := zGenCodes staticLLen 287 blCount

  let staticDLen := Array.replicate 30 5
  let mut staticDCode := Array.mkEmpty 30
  for n in [0:30] do
    staticDCode := staticDCode.push (zBiReverse n 5)

  return {
    lengthCode, baseLength, distCode, baseDist,
    staticLCode, staticLLen, staticDCode, staticDLen
  }

@[inline]
private def zDCode (distM1 : Nat) : Nat :=
  if distM1 < 256 then zStatic.distCode[distM1]! else zStatic.distCode[256 + (distM1 >>> 7)]!

private def zWSize        : Nat := 32768
private def zWMask        : Nat := 32767
private def zHashSize     : Nat := 32768
private def zHashMask     : Nat := 32767
private def zHashShift    : Nat := 5
private def zMinMatch     : Nat := 3
private def zMaxMatch     : Nat := 258
private def zMinLookahead : Nat := 262
private def zMaxDist      : Nat := zWSize - zMinLookahead
private def zTooFar       : Nat := 4096
private def zGoodLen      : Nat := 32
private def zMaxLazy      : Nat := 258
private def zNiceLen      : Nat := 258
private def zMaxChain     : Nat := 4096
private def zSymEnd       : Nat := 16383
private def zHeapSize     : Nat := 573
private def zEndBlock     : Nat := 256

private def zAdler32 (data : ByteArray) : UInt32 := Id.run do
  let mut s1 : UInt32 := 1
  let mut s2 : UInt32 := 0
  for i in [0:data.size] do
    s1 := (s1 + (data.get! i).toUInt32) % 65521
    s2 := (s2 + s1) % 65521
  return (s2 <<< 16) ||| s1

/-- Exact pure-Lean port of C zlib 1.3.2 `zlib.compress(data, level=9)`
    (`windowBits=15`, `memLevel=8`, `Z_DEFAULT_STRATEGY`). -/
def zlibCompressLevel9 (data : ByteArray) : ByteArray := runST fun σ => do
  let mkRef {α : Type} (a : α) : ST σ (ST.Ref σ α) := ST.mkRef a
  let outRef ← mkRef (ByteArray.mk #[0x78, 0xDA])
  let biBufRef ← mkRef (0 : Nat)
  let biValidRef ← mkRef (0 : Nat)

  let sendBits (val len : Nat) : ST σ Unit := do
    let biValid ← biValidRef.get
    let biBuf ← biBufRef.get
    if biValid > 16 - len then
      let merged := (biBuf ||| (val <<< biValid)) &&& 0xFFFF
      outRef.modify fun o =>
        (o.push (merged &&& 0xFF).toUInt8).push ((merged >>> 8) &&& 0xFF).toUInt8
      biBufRef.set (val >>> (16 - biValid))
      biValidRef.set (biValid + len - 16)
    else
      biBufRef.set (biBuf ||| (val <<< biValid))
      biValidRef.set (biValid + len)

  let biWindup : ST σ Unit := do
    let biValid ← biValidRef.get
    let biBuf ← biBufRef.get
    if biValid > 8 then
      outRef.modify fun o =>
        (o.push (biBuf &&& 0xFF).toUInt8).push ((biBuf >>> 8) &&& 0xFF).toUInt8
    else if biValid > 0 then
      outRef.modify fun o => o.push (biBuf &&& 0xFF).toUInt8
    biBufRef.set 0
    biValidRef.set 0

  -- Dynamic Huffman tree state
  let dynLfreqRef ← mkRef (Array.replicate zHeapSize 0)
  let dynLdadRef  ← mkRef (Array.replicate zHeapSize 0)
  let dynLcodeRef ← mkRef (Array.replicate zHeapSize 0)
  let dynLlenRef  ← mkRef (Array.replicate zHeapSize 0)

  let dynDfreqRef ← mkRef (Array.replicate 61 0)
  let dynDdadRef  ← mkRef (Array.replicate 61 0)
  let dynDcodeRef ← mkRef (Array.replicate 61 0)
  let dynDlenRef  ← mkRef (Array.replicate 61 0)

  let blFreqRef ← mkRef (Array.replicate 39 0)
  let blDadRef  ← mkRef (Array.replicate 39 0)
  let blCodeRef ← mkRef (Array.replicate 39 0)
  let blLenRef  ← mkRef (Array.replicate 39 0)

  let blCountRef ← mkRef (Array.replicate 16 0)
  let heapRef    ← mkRef (Array.replicate (zHeapSize + 1) 0)
  let depthRef   ← mkRef (Array.replicate zHeapSize 0)
  let heapLenRef ← mkRef (0 : Nat)
  let heapMaxRef ← mkRef zHeapSize
  let optLenRef  ← mkRef (0 : Int)
  let statLenRef ← mkRef (0 : Int)

  let symDistRef ← mkRef (Array.mkEmpty zSymEnd)
  let symLcRef   ← mkRef (Array.mkEmpty zSymEnd)

  let initBlock : ST σ Unit := do
    dynLfreqRef.modify fun a => Id.run do
      let mut arr := a
      for i in [0:286] do arr := arr.set! i 0
      arr := arr.set! zEndBlock 1
      return arr
    dynDfreqRef.modify fun a => Id.run do
      let mut arr := a
      for i in [0:30] do arr := arr.set! i 0
      return arr
    blFreqRef.modify fun a => Id.run do
      let mut arr := a
      for i in [0:19] do arr := arr.set! i 0
      return arr
    optLenRef.set 0
    statLenRef.set 0
    symDistRef.set (Array.mkEmpty zSymEnd)
    symLcRef.set (Array.mkEmpty zSymEnd)

  let pqDownHeap (freq : Array Nat) (k0 : Nat) : ST σ Unit := do
    let heapLen ← heapLenRef.get
    let depth ← depthRef.get
    heapRef.modify fun heap0 => Id.run do
      let mut heap := heap0
      let v := heap[k0]!
      let mut k := k0
      let mut j := k <<< 1
      while j <= heapLen do
        if j < heapLen then
          let n := heap[j + 1]!
          let m := heap[j]!
          if freq[n]! < freq[m]! || (freq[n]! == freq[m]! && depth[n]! <= depth[m]!) then
            j := j + 1
        let m := heap[j]!
        if freq[v]! < freq[m]! || (freq[v]! == freq[m]! && depth[v]! <= depth[m]!) then
          break
        heap := heap.set! k m
        k := j
        j := j <<< 1
      return heap.set! k v

  let buildTree (freqRef dadRef tcodeRef tlenRef : ST.Ref σ (Array Nat))
      (elems : Nat) (streeLen : Option (Array Nat)) (extra : Array Nat)
      (extraBase maxLength : Nat) : ST σ Nat := do
    let mut heapLen := 0
    let mut heapMax := zHeapSize
    let mut maxCode : Int := -1
    let mut freq ← freqRef.get
    let mut tlen ← tlenRef.get
    let mut heap ← heapRef.get
    let mut depth ← depthRef.get
    let mut optLen ← optLenRef.get
    let mut statLen ← statLenRef.get

    for n in [0:elems] do
      if freq[n]! != 0 then
        heapLen := heapLen + 1
        maxCode := n
        heap := heap.set! heapLen n
        depth := depth.set! n 0
      else
        tlen := tlen.set! n 0

    while heapLen < 2 do
      let mut node : Nat := 0
      if maxCode < 2 then
        maxCode := maxCode + 1
        node := maxCode.toNat
      heapLen := heapLen + 1
      heap := heap.set! heapLen node
      freq := freq.set! node 1
      depth := depth.set! node 0
      optLen := optLen - 1
      if let some sl := streeLen then
        statLen := statLen - (sl[node]! : Int)

    let maxCodeNat := maxCode.toNat
    freqRef.set freq
    tlenRef.set tlen
    heapRef.set heap
    depthRef.set depth
    heapLenRef.set heapLen
    heapMaxRef.set heapMax
    optLenRef.set optLen
    statLenRef.set statLen

    let half := heapLen / 2
    for step in [0:half] do
      let n := half - step
      let fNow ← freqRef.get
      pqDownHeap fNow n

    let mut node := elems
    while true do
      let h1 ← heapRef.get
      let hl ← heapLenRef.get
      let n := h1[1]!
      let last := h1[hl]!
      heapRef.set (h1.set! 1 last)
      heapLenRef.set (hl - 1)
      let fNow ← freqRef.get
      pqDownHeap fNow 1
      let h2 ← heapRef.get
      let m := h2[1]!
      let hm ← heapMaxRef.get
      let hm1 := hm - 1
      let hm2 := hm - 2
      heapMaxRef.set hm2
      let h3 := (h2.set! hm1 n).set! hm2 m
      let fn := fNow[n]!
      let fm := fNow[m]!
      freqRef.modify fun f => f.set! node (fn + fm)
      depthRef.modify fun d =>
        let dn := d[n]!
        let dm := d[m]!
        d.set! node ((if dn >= dm then dn else dm) + 1)
      dadRef.modify fun dad => (dad.set! n node).set! m node
      heapRef.set (h3.set! 1 node)
      node := node + 1
      let fNow2 ← freqRef.get
      pqDownHeap fNow2 1
      let hlNow ← heapLenRef.get
      if hlNow < 2 then
        break

    let hFinal ← heapRef.get
    let hmFinal := (← heapMaxRef.get) - 1
    heapMaxRef.set hmFinal
    heapRef.set (hFinal.set! hmFinal hFinal[1]!)

    -- gen_bitlen
    let heapArr ← heapRef.get
    let dadArr ← dadRef.get
    let freqArr ← freqRef.get
    let mut blCount := Array.replicate 16 0
    let mut tlen2 ← tlenRef.get
    let mut optLen2 ← optLenRef.get
    let mut statLen2 ← statLenRef.get
    tlen2 := tlen2.set! heapArr[hmFinal]! 0
    let mut overflow : Int := 0
    for h in [hmFinal + 1:zHeapSize] do
      let n := heapArr[h]!
      let mut bits := tlen2[dadArr[n]!]! + 1
      if bits > maxLength then
        bits := maxLength
        overflow := overflow + 1
      tlen2 := tlen2.set! n bits
      if n > maxCodeNat then
        continue
      blCount := blCount.set! bits (blCount[bits]! + 1)
      let xbits := if n >= extraBase then extra[n - extraBase]! else 0
      let f : Int := freqArr[n]!
      optLen2 := optLen2 + f * ((bits + xbits : Nat) : Int)
      if let some sl := streeLen then
        statLen2 := statLen2 + f * ((sl[n]! + xbits : Nat) : Int)

    if overflow != 0 then
      while true do
        let mut bits := maxLength - 1
        while blCount[bits]! == 0 do
          bits := bits - 1
        blCount := blCount.set! bits (blCount[bits]! - 1)
        blCount := blCount.set! (bits + 1) (blCount[bits + 1]! + 2)
        blCount := blCount.set! maxLength (blCount[maxLength]! - 1)
        overflow := overflow - 2
        if overflow <= 0 then
          break
      let mut h := zHeapSize
      for step in [0:maxLength] do
        let bits := maxLength - step
        let mut cnt := blCount[bits]!
        while cnt != 0 do
          h := h - 1
          let m := heapArr[h]!
          if m > maxCodeNat then
            continue
          if tlen2[m]! != bits then
            optLen2 := optLen2 + ((bits : Int) - (tlen2[m]! : Int)) * (freqArr[m]! : Int)
            tlen2 := tlen2.set! m bits
          cnt := cnt - 1

    blCountRef.set blCount
    tlenRef.set tlen2
    optLenRef.set optLen2
    statLenRef.set statLen2
    tcodeRef.set (zGenCodes tlen2 maxCodeNat blCount)
    return maxCodeNat

  let scanTree (tlenRef : ST.Ref σ (Array Nat)) (maxCode : Nat) : ST σ Unit := do
    tlenRef.modify fun a => a.set! (maxCode + 1) 0xFFFF
    let tlen ← tlenRef.get
    blFreqRef.modify fun blFreq0 => Id.run do
      let mut blFreq := blFreq0
      let mut prevlen : Int := -1
      let mut nextlen := tlen[0]!
      let mut count := 0
      let mut maxCount := if nextlen == 0 then 138 else 7
      let mut minCount := if nextlen == 0 then 3 else 4
      for n in [0:maxCode + 1] do
        let curlen := nextlen
        nextlen := tlen[n + 1]!
        count := count + 1
        if count < maxCount && curlen == nextlen then
          continue
        else if count < minCount then
          blFreq := blFreq.set! curlen (blFreq[curlen]! + count)
        else if curlen != 0 then
          if (curlen : Int) != prevlen then
            blFreq := blFreq.set! curlen (blFreq[curlen]! + 1)
          blFreq := blFreq.set! 16 (blFreq[16]! + 1)
        else if count <= 10 then
          blFreq := blFreq.set! 17 (blFreq[17]! + 1)
        else
          blFreq := blFreq.set! 18 (blFreq[18]! + 1)
        count := 0
        prevlen := curlen
        if nextlen == 0 then
          maxCount := 138
          minCount := 3
        else if curlen == nextlen then
          maxCount := 6
          minCount := 3
        else
          maxCount := 7
          minCount := 4
      return blFreq

  let sendTree (tlen : Array Nat) (maxCode : Nat) : ST σ Unit := do
    let blCode ← blCodeRef.get
    let blLen ← blLenRef.get
    let mut prevlen : Int := -1
    let mut nextlen := tlen[0]!
    let mut count := 0
    let mut maxCount := if nextlen == 0 then 138 else 7
    let mut minCount := if nextlen == 0 then 3 else 4
    for n in [0:maxCode + 1] do
      let curlen := nextlen
      nextlen := tlen[n + 1]!
      count := count + 1
      if count < maxCount && curlen == nextlen then
        continue
      else if count < minCount then
        while count > 0 do
          sendBits blCode[curlen]! blLen[curlen]!
          count := count - 1
      else if curlen != 0 then
        if (curlen : Int) != prevlen then
          sendBits blCode[curlen]! blLen[curlen]!
          count := count - 1
        sendBits blCode[16]! blLen[16]!
        sendBits (count - 3) 2
      else if count <= 10 then
        sendBits blCode[17]! blLen[17]!
        sendBits (count - 3) 3
      else
        sendBits blCode[18]! blLen[18]!
        sendBits (count - 11) 7
      count := 0
      prevlen := curlen
      if nextlen == 0 then
        maxCount := 138
        minCount := 3
      else if curlen == nextlen then
        maxCount := 6
        minCount := 3
      else
        maxCount := 7
        minCount := 4

  let compressBlock (lcode llen dcode dlen : Array Nat) : ST σ Unit := do
    let symDist ← symDistRef.get
    let symLc ← symLcRef.get
    for i in [0:symDist.size] do
      let dist := symDist[i]!
      let lc := symLc[i]!
      if dist == 0 then
        sendBits lcode[lc]! llen[lc]!
      else
        let lCode := zStatic.lengthCode[lc]!
        sendBits lcode[lCode + 257]! llen[lCode + 257]!
        let extraL := zExtraLBits[lCode]!
        if extraL != 0 then
          sendBits (lc - zStatic.baseLength[lCode]!) extraL
        let d := dist - 1
        let dCode := zDCode d
        sendBits dcode[dCode]! dlen[dCode]!
        let extraD := zExtraDBits[dCode]!
        if extraD != 0 then
          sendBits (d - zStatic.baseDist[dCode]!) extraD
    sendBits lcode[zEndBlock]! llen[zEndBlock]!

  -- Sliding window & hash state
  let windowRef ← mkRef (ByteArray.mk (Array.replicate (2 * zWSize + zMaxMatch + 4) 0))
  let prevRef   ← mkRef (Array.replicate zWSize 0)
  let headRef   ← mkRef (Array.replicate zHashSize 0)

  let inLen := data.size
  let inPosRef      ← mkRef (0 : Nat)
  let strstartRef   ← mkRef (0 : Nat)
  let blockStartRef ← mkRef (0 : Int)
  let lookaheadRef  ← mkRef (0 : Nat)
  let insHRef       ← mkRef (0 : Nat)
  let insertRef     ← mkRef (0 : Nat)
  let matchStartRef ← mkRef (0 : Nat)
  let prevLenRef    ← mkRef (zMinMatch - 1)
  let matchLenRef   ← mkRef (zMinMatch - 1)
  let matchAvailRef ← mkRef false

  let flushBlock (last : Bool) : ST σ Unit := do
    let strstart ← strstartRef.get
    let blockStart ← blockStartRef.get
    let storedLen : Int := (strstart : Int) - blockStart

    let lMax ← buildTree dynLfreqRef dynLdadRef dynLcodeRef dynLlenRef
      286 (some zStatic.staticLLen) zExtraLBits 257 15
    let dMax ← buildTree dynDfreqRef dynDdadRef dynDcodeRef dynDlenRef
      30 (some zStatic.staticDLen) zExtraDBits 0 15
    scanTree dynLlenRef lMax
    scanTree dynDlenRef dMax
    let _ ← buildTree blFreqRef blDadRef blCodeRef blLenRef
      19 none zExtraBlBits 0 7
    let blLen ← blLenRef.get
    let mut maxBlIdx := 18
    while maxBlIdx >= 3 && blLen[zBlOrder[maxBlIdx]!]! == 0 do
      maxBlIdx := maxBlIdx - 1
    optLenRef.modify fun o => o + ((3 * (maxBlIdx + 1) + 14 : Nat) : Int)

    let optLen ← optLenRef.get
    let statLen ← statLenRef.get
    let mut optLenb : Int := (optLen + 3 + 7) / 8
    let staticLenb : Int := (statLen + 3 + 7) / 8
    if staticLenb <= optLenb then
      optLenb := staticLenb

    let lastBit := if last then 1 else 0
    if storedLen + 4 <= optLenb && blockStart >= 0 then
      sendBits ((0 <<< 1) + lastBit) 3
      biWindup
      let slen := storedLen.toNat
      let bstart := blockStart.toNat
      let inv := slen ^^^ 0xFFFF
      let win ← windowRef.get
      outRef.modify fun o => Id.run do
        let mut out := o
        out := out.push (slen &&& 0xFF).toUInt8
        out := out.push ((slen >>> 8) &&& 0xFF).toUInt8
        out := out.push (inv &&& 0xFF).toUInt8
        out := out.push ((inv >>> 8) &&& 0xFF).toUInt8
        for k in [0:slen] do
          out := out.push (win.get! (bstart + k))
        return out
    else if staticLenb == optLenb then
      sendBits ((1 <<< 1) + lastBit) 3
      compressBlock zStatic.staticLCode zStatic.staticLLen zStatic.staticDCode zStatic.staticDLen
    else
      sendBits ((2 <<< 1) + lastBit) 3
      sendBits (lMax + 1 - 257) 5
      sendBits (dMax + 1 - 1) 5
      sendBits (maxBlIdx + 1 - 4) 4
      for rank in [0:maxBlIdx + 1] do
        sendBits blLen[zBlOrder[rank]!]! 3
      let dynLlen ← dynLlenRef.get
      let dynDlen ← dynDlenRef.get
      sendTree dynLlen lMax
      sendTree dynDlen dMax
      let dynLcode ← dynLcodeRef.get
      let dynDcode ← dynDcodeRef.get
      compressBlock dynLcode dynLlen dynDcode dynDlen

    initBlock
    if last then
      biWindup
    blockStartRef.set (strstart : Int)

  let tallyLit (c : Nat) : ST σ Bool := do
    symDistRef.modify (·.push 0)
    symLcRef.modify (·.push c)
    dynLfreqRef.modify fun f => f.set! c (f[c]! + 1)
    let sz := (← symDistRef.get).size
    return sz == zSymEnd

  let tallyDist (dist lengthM3 : Nat) : ST σ Bool := do
    symDistRef.modify (·.push dist)
    symLcRef.modify (·.push lengthM3)
    let lc := zStatic.lengthCode[lengthM3]! + 257
    dynLfreqRef.modify fun f => f.set! lc (f[lc]! + 1)
    let dc := zDCode (dist - 1)
    dynDfreqRef.modify fun f => f.set! dc (f[dc]! + 1)
    let sz := (← symDistRef.get).size
    return sz == zSymEnd

  let fillWindow : ST σ Unit := do
    while true do
      let mut strstart ← strstartRef.get
      let mut lookahead ← lookaheadRef.get
      let mut more := 2 * zWSize - lookahead - strstart
      if strstart >= zWSize + zMaxDist then
        windowRef.modify fun w => Id.run do
          let mut win := w
          for i in [0:zWSize] do
            win := win.set! i (win.get! (i + zWSize))
          return win
        matchStartRef.modify fun ms => if ms >= zWSize then ms - zWSize else 0
        strstart := strstart - zWSize
        strstartRef.set strstart
        blockStartRef.modify fun bs => bs - (zWSize : Int)
        insertRef.modify fun ins => if ins > strstart then strstart else ins
        headRef.modify fun h => Id.run do
          let mut arr := h
          for i in [0:zHashSize] do
            let m := arr[i]!
            arr := arr.set! i (if m >= zWSize then m - zWSize else 0)
          return arr
        prevRef.modify fun p => Id.run do
          let mut arr := p
          for i in [0:zWSize] do
            let m := arr[i]!
            arr := arr.set! i (if m >= zWSize then m - zWSize else 0)
          return arr
        more := more + zWSize
      let inPos ← inPosRef.get
      if inPos >= inLen then
        break
      let n := min more (inLen - inPos)
      let dstOff := strstart + lookahead
      windowRef.modify fun w => Id.run do
        let mut win := w
        for k in [0:n] do
          win := win.set! (dstOff + k) (data.get! (inPos + k))
        return win
      inPosRef.set (inPos + n)
      lookahead := lookahead + n
      lookaheadRef.set lookahead
      let mut ins ← insertRef.get
      if lookahead + ins >= zMinMatch then
        let win ← windowRef.get
        let mut sIdx := strstart - ins
        let mut h := (win.get! sIdx).toNat
        h := ((h <<< zHashShift) ^^^ (win.get! (sIdx + 1)).toNat) &&& zHashMask
        while ins > 0 do
          h := ((h <<< zHashShift) ^^^ (win.get! (sIdx + zMinMatch - 1)).toNat) &&& zHashMask
          let headArr ← headRef.get
          let mh := headArr[h]!
          prevRef.modify fun p => p.set! (sIdx &&& zWMask) mh
          headRef.modify fun ha => ha.set! h sIdx
          sIdx := sIdx + 1
          ins := ins - 1
          if lookahead + ins < zMinMatch then
            break
        insHRef.set h
        insertRef.set ins
      if lookahead >= zMinLookahead || (← inPosRef.get) >= inLen then
        break
    -- Zero MIN_MATCH guard bytes past lookahead
    let endPos := (← strstartRef.get) + (← lookaheadRef.get)
    let zEnd := min (2 * zWSize) (endPos + zMinMatch)
    windowRef.modify fun w => Id.run do
      let mut win := w
      for i in [endPos:zEnd] do
        win := win.set! i 0
      return win

  let insertString (sIdx : Nat) : ST σ Nat := do
    let b := ((← windowRef.get).get! (sIdx + zMinMatch - 1)).toNat
    let h := (((← insHRef.get) <<< zHashShift) ^^^ b) &&& zHashMask
    insHRef.set h
    let mh := (← headRef.get)[h]!
    prevRef.modify fun p => p.set! (sIdx &&& zWMask) mh
    headRef.modify fun ha => ha.set! h sIdx
    return mh

  let longestMatch (curMatch0 : Nat) : ST σ Nat := do
    let win ← windowRef.get
    let prev ← prevRef.get
    let strstart ← strstartRef.get
    let lookahead ← lookaheadRef.get
    let prevLen ← prevLenRef.get
    let mut chainLen := if prevLen >= zGoodLen then zMaxChain >>> 2 else zMaxChain
    let mut bestLen := prevLen
    let niceMatch := min zNiceLen lookahead
    let limit := if strstart > zMaxDist then strstart - zMaxDist else 0
    let mut scanEnd1 := win.get! (strstart + bestLen - 1)
    let mut scanEnd  := win.get! (strstart + bestLen)
    let s0 := win.get! strstart
    let s1 := win.get! (strstart + 1)
    let mut curMatch := curMatch0
    let mut bestStart ← matchStartRef.get
    while true do
      if win.get! (curMatch + bestLen) == scanEnd &&
         win.get! (curMatch + bestLen - 1) == scanEnd1 &&
         win.get! curMatch == s0 &&
         win.get! (curMatch + 1) == s1 then
        let mut l := 2
        while l < zMaxMatch && win.get! (strstart + l) == win.get! (curMatch + l) do
          l := l + 1
        if l > bestLen then
          bestStart := curMatch
          bestLen := l
          if l >= niceMatch then
            break
          scanEnd1 := win.get! (strstart + bestLen - 1)
          scanEnd  := win.get! (strstart + bestLen)
      curMatch := prev[curMatch &&& zWMask]!
      chainLen := chainLen - 1
      if curMatch <= limit || chainLen == 0 then
        break
    matchStartRef.set bestStart
    return min bestLen lookahead

  initBlock

  -- Main `deflate_slow(Z_FINISH)` loop
  while true do
    if (← lookaheadRef.get) < zMinLookahead then
      fillWindow
      if (← lookaheadRef.get) == 0 then
        break
    let strstart ← strstartRef.get
    let lookahead ← lookaheadRef.get
    let mut hashHead := 0
    if lookahead >= zMinMatch then
      hashHead ← insertString strstart
    let prevLen ← matchLenRef.get
    let prevMatch ← matchStartRef.get
    prevLenRef.set prevLen
    let mut matchLen := zMinMatch - 1
    if hashHead != 0 && prevLen < zMaxLazy && strstart - hashHead <= zMaxDist then
      matchLen ← longestMatch hashHead
      let ms ← matchStartRef.get
      if matchLen <= 5 && matchLen == zMinMatch && strstart - ms > zTooFar then
        matchLen := zMinMatch - 1
    matchLenRef.set matchLen

    if prevLen >= zMinMatch && matchLen <= prevLen then
      let maxInsert := strstart + lookahead - zMinMatch
      let bflush ← tallyDist (strstart - 1 - prevMatch) (prevLen - zMinMatch)
      lookaheadRef.set (lookahead - (prevLen - 1))
      let mut rem := prevLen - 2
      let mut sCur := strstart
      while rem > 0 do
        sCur := sCur + 1
        if sCur <= maxInsert then
          let _ ← insertString sCur
        rem := rem - 1
      matchAvailRef.set false
      matchLenRef.set (zMinMatch - 1)
      strstartRef.set (sCur + 1)
      if bflush then
        flushBlock false
    else if (← matchAvailRef.get) then
      let b := ((← windowRef.get).get! (strstart - 1)).toNat
      let bflush ← tallyLit b
      if bflush then
        flushBlock false
      strstartRef.set (strstart + 1)
      lookaheadRef.set (lookahead - 1)
    else
      matchAvailRef.set true
      strstartRef.set (strstart + 1)
      lookaheadRef.set (lookahead - 1)

  if (← matchAvailRef.get) then
    let strstart ← strstartRef.get
    let b := ((← windowRef.get).get! (strstart - 1)).toNat
    let _ ← tallyLit b
    matchAvailRef.set false
  flushBlock true

  let adler := zAdler32 data
  outRef.modify fun o =>
    (((o.push ((adler >>> 24) &&& 0xFF).toUInt8).push
      ((adler >>> 16) &&& 0xFF).toUInt8).push
      ((adler >>> 8) &&& 0xFF).toUInt8).push
      (adler &&& 0xFF).toUInt8
  outRef.get

-- =============================================================================
-- Vector PDF Writer & Clickable LaTeX `\href` Wrapper
-- =============================================================================

private def padZero10 (n : Nat) : String :=
  let s := toString n
  if s.length >= 10 then s
  else String.ofList (List.replicate (10 - s.length) '0') ++ s

/-- Emit a deterministic single-page vector PDF with merged horizontal dark module runs
    and zlib level-9 `FlateDecode` stream compression (byte-identical to `gen_paper_assets.py`). -/
def renderQrVectorPdfBytes (grid : Array (Array Nat)) (quiet : Nat := 4) : ByteArray := Id.run do
  let n := grid.size
  let size := n + 2 * quiet
  let mut ops : Array String := #[s!"1 g 0 0 {size} {size} re f", "0 g"]
  for r in [0:n] do
    let row := grid[r]!
    let y := size - quiet - 1 - r
    let mut c := 0
    while c < n do
      if row[c]! != 0 then
        let start := c
        while c < n && row[c]! != 0 do
          c := c + 1
        ops := ops.push s!"{quiet + start} {y} {c - start} 1 re f"
      else
        c := c + 1
  let rawStream := (String.intercalate "\n" ops.toList ++ "\n").toUTF8
  let streamZ := zlibCompressLevel9 rawStream

  let obj1 := "1 0 obj\n<< /Type /Catalog /Pages 2 0 R >>\nendobj\n".toUTF8
  let obj2 := "2 0 obj\n<< /Type /Pages /Kids [3 0 R] /Count 1 >>\nendobj\n".toUTF8
  let obj3 :=
    (s!"3 0 obj\n<< /Type /Page /Parent 2 0 R /MediaBox [0 0 {size} {size}] " ++
     "/Contents 4 0 R /Resources << >> >>\nendobj\n").toUTF8
  let obj4 :=
    (s!"4 0 obj\n<< /Length {streamZ.size} /Filter /FlateDecode >>\nstream\n").toUTF8 ++
    streamZ ++
    "\nendstream\nendobj\n".toUTF8
  let objs : Array ByteArray := #[obj1, obj2, obj3, obj4]

  let mut buf : ByteArray := "%PDF-1.4\n%".toUTF8 ++ ByteArray.mk #[0xe2, 0xe3, 0xcf, 0xd3, 0x0a]
  let mut offsets : Array Nat := #[0]
  for obj in objs do
    offsets := offsets.push buf.size
    buf := buf ++ obj
  let xrefPos := buf.size
  buf := buf ++ s!"xref\n0 {objs.size + 1}\n0000000000 65535 f \n".toUTF8
  for i in [1:offsets.size] do
    buf := buf ++ s!"{padZero10 offsets[i]!} 00000 n \n".toUTF8
  buf := buf ++
    s!"trailer\n<< /Size {objs.size + 1} /Root 1 0 R >>\nstartxref\n{xrefPos}\n%%EOF\n".toUTF8
  return buf

/-- Emit a standalone clickable `\href` wrapper around a generated vector QR PDF. -/
def emitQrHrefTex (url pdfRelpath widthMacro : String) : String :=
  let urlTex := (url.replace "%" "\\%").replace "#" "\\#"
  "% AUTO-GENERATED by lake exe gen-paper-assets from IxPaper/Manifest.lean\n" ++
  "\\href{" ++ urlTex ++ "}{\\includegraphics[width=" ++ widthMacro ++ "]{" ++ pdfRelpath ++ "}}%\n"

end IxPaper.QrCode
