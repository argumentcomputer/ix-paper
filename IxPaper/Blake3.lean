/-!
Pure-stdlib Lean 4.34.1 port of:
  - Unkeyed 32-byte BLAKE3 (`blake3Hash`)
  - Ix.Merkle / Ix.Margin leaf/node hashing and inclusion-path verification
  - RFC 9285 Base45 encoding and QR-Alphanumeric-safe URI fragment escaping
  - Hex encoding/decoding helpers and deterministic RC demo Merkle proofs
Matches `scripts/gen_paper_assets.py` bit-for-bit.
-/

namespace IxPaper.Blake3

private def b3IV : Array UInt32 := #[
  0x6A09E667, 0xBB67AE85, 0x3C6EF372, 0xA54FF53A,
  0x510E527F, 0x9B05688C, 0x1F83D9AB, 0x5BE0CD19
]

private def b3Perm : Array Nat := #[
  2, 6, 3, 10, 7, 0, 4, 13, 1, 11, 12, 5, 9, 14, 15, 8
]

private def b3ChunkStart : UInt32 := 1
private def b3ChunkEnd   : UInt32 := 2
private def b3Parent     : UInt32 := 4
private def b3Root       : UInt32 := 8

@[inline]
private def rotr32 (x : UInt32) (n : UInt32) : UInt32 :=
  (x >>> n) ||| (x <<< (32 - n))

@[inline]
private def b3G (s : Array UInt32) (a b c d : Nat) (mx my : UInt32) : Array UInt32 := Id.run do
  let mut s := s
  let sa1 := s[a]! + s[b]! + mx
  s := s.set! a sa1
  let sd1 := rotr32 (s[d]! ^^^ sa1) 16
  s := s.set! d sd1
  let sc1 := s[c]! + sd1
  s := s.set! c sc1
  let sb1 := rotr32 (s[b]! ^^^ sc1) 12
  s := s.set! b sb1
  let sa2 := sa1 + sb1 + my
  s := s.set! a sa2
  let sd2 := rotr32 (sd1 ^^^ sa2) 8
  s := s.set! d sd2
  let sc2 := sc1 + sd2
  s := s.set! c sc2
  let sb2 := rotr32 (sb1 ^^^ sc2) 7
  s := s.set! b sb2
  return s

private def b3Compress (cv : Array UInt32) (blockWords : Array UInt32)
    (counter : UInt64) (blockLen : UInt32) (flags : UInt32) : Array UInt32 := Id.run do
  let mut s : Array UInt32 := #[
    cv[0]!, cv[1]!, cv[2]!, cv[3]!, cv[4]!, cv[5]!, cv[6]!, cv[7]!,
    b3IV[0]!, b3IV[1]!, b3IV[2]!, b3IV[3]!,
    counter.toUInt32, (counter >>> 32).toUInt32, blockLen, flags
  ]
  let mut m := blockWords
  for r in [0:7] do
    s := b3G s 0 4  8 12 m[0]!  m[1]!
    s := b3G s 1 5  9 13 m[2]!  m[3]!
    s := b3G s 2 6 10 14 m[4]!  m[5]!
    s := b3G s 3 7 11 15 m[6]!  m[7]!
    s := b3G s 0 5 10 15 m[8]!  m[9]!
    s := b3G s 1 6 11 12 m[10]! m[11]!
    s := b3G s 2 7  8 13 m[12]! m[13]!
    s := b3G s 3 4  9 14 m[14]! m[15]!
    if r < 6 then
      let mut mNext := Array.mkEmpty 16
      for i in [0:16] do
        mNext := mNext.push m[b3Perm[i]!]!
      m := mNext
  for i in [0:8] do
    let si := s[i]! ^^^ s[i + 8]!
    let si8 := s[i + 8]! ^^^ cv[i]!
    s := s.set! i si
    s := s.set! (i + 8) si8
  return s

private def unpackBlockLE (data : ByteArray) (offset len : Nat) : Array UInt32 := Id.run do
  let mut words := Array.mkEmpty 16
  for w in [0:16] do
    let base := w * 4
    let b0 : UInt32 := if base < len then (data.get! (offset + base)).toUInt32 else 0
    let b1 : UInt32 := if base + 1 < len then (data.get! (offset + base + 1)).toUInt32 else 0
    let b2 : UInt32 := if base + 2 < len then (data.get! (offset + base + 2)).toUInt32 else 0
    let b3 : UInt32 := if base + 3 < len then (data.get! (offset + base + 3)).toUInt32 else 0
    words := words.push (b0 ||| (b1 <<< 8) ||| (b2 <<< 16) ||| (b3 <<< 24))
  return words

private def packWords8LE (words : Array UInt32) : ByteArray := Id.run do
  let mut out := ByteArray.emptyWithCapacity 32
  for i in [0:8] do
    let w := words[i]!
    out := out.push (w &&& 0xFF).toUInt8
    out := out.push ((w >>> 8) &&& 0xFF).toUInt8
    out := out.push ((w >>> 16) &&& 0xFF).toUInt8
    out := out.push ((w >>> 24) &&& 0xFF).toUInt8
  return out

/-- Standard unkeyed 32-byte BLAKE3 digest (parity with `Ix.Address.blake3`). -/
def blake3Hash (data : ByteArray) : ByteArray := Id.run do
  let total := data.size
  if total == 0 then
    let out := b3Compress b3IV (Array.replicate 16 0) 0 0
      (b3ChunkStart ||| b3ChunkEnd ||| b3Root)
    return packWords8LE out
  let mut cvStack : Array (Array UInt32) := #[]
  let mut chunkCounter : UInt64 := 0
  let numChunks := (total + 1023) / 1024
  for ci in [0:numChunks] do
    let pos := ci * 1024
    let chunkLen := min 1024 (total - pos)
    let isLast := pos + chunkLen >= total
    let mut cv := b3IV
    let nblk := (chunkLen + 63) / 64
    for bi in [0:nblk] do
      let blkOff := pos + bi * 64
      let blkLen := min 64 (chunkLen - bi * 64)
      let mut flags : UInt32 := 0
      if bi == 0 then
        flags := flags ||| b3ChunkStart
      if bi == nblk - 1 then
        flags := flags ||| b3ChunkEnd
      let isRoot := isLast && bi == nblk - 1 && cvStack.isEmpty
      if isRoot then
        flags := flags ||| b3Root
      let out := b3Compress cv (unpackBlockLE data blkOff blkLen) chunkCounter blkLen.toUInt32 flags
      if isRoot then
        return packWords8LE out
      cv := out.extract 0 8
    chunkCounter := chunkCounter + 1
    if isLast then
      while cvStack.size > 1 do
        let left := cvStack.back!
        cvStack := cvStack.pop
        let out := b3Compress b3IV (left ++ cv) 0 64 b3Parent
        cv := out.extract 0 8
      let left := cvStack.back!
      cvStack := cvStack.pop
      let out := b3Compress b3IV (left ++ cv) 0 64 (b3Parent ||| b3Root)
      return packWords8LE out
    let mut totalChunks := chunkCounter
    while (totalChunks &&& 1) == 0 do
      let left := cvStack.back!
      cvStack := cvStack.pop
      let out := b3Compress b3IV (left ++ cv) 0 64 b3Parent
      cv := out.extract 0 8
      totalChunks := totalChunks >>> 1
    cvStack := cvStack.push cv
  return ByteArray.empty

/-- `Ix.Merkle.leafHash`: `blake3(0x00 || addr)`. -/
def ixLeafHash (addr : ByteArray) : ByteArray :=
  blake3Hash (ByteArray.mk #[0x00] ++ addr)

/-- `Ix.Merkle.nodeHash`: `blake3(0x01 || left || right)`. -/
def ixNodeHash (left right : ByteArray) : ByteArray :=
  blake3Hash (ByteArray.mk #[0x01] ++ left ++ right)

/-- Exact parity with `Ix.Merkle.verifyMerkleProof` / `Ix.Margin.MarginProof.verify`. -/
def ixVerifyMerklePath (root leaf : ByteArray) (index : Nat) (siblings : Array ByteArray) : Bool := Id.run do
  let depth := siblings.size
  if index >= (1 <<< depth) then
    return false
  let mut cur := ixLeafHash leaf
  for lvl in [0:depth] do
    let sib := siblings[lvl]!
    let isLeft := ((index >>> lvl) &&& 1) == 1
    cur := if isLeft then ixNodeHash sib cur else ixNodeHash cur sib
  return cur == root

/-- Fold a canonical `Ix.Merkle` path from `leaf` at `index`, returning `none` if `index >= 2^depth`. -/
def ixFoldMerklePath (leaf : ByteArray) (index : Nat) (siblings : Array ByteArray) : Option ByteArray := Id.run do
  let depth := siblings.size
  if depth < 64 && index >= (1 <<< depth) then
    return none
  let mut cur := ixLeafHash leaf
  for lvl in [0:depth] do
    let sib := siblings[lvl]!
    let isLeft := ((index >>> lvl) &&& 1) == 1
    cur := if isLeft then ixNodeHash sib cur else ixNodeHash cur sib
  return some cur

/-- `Ix.Claim.commit` of `Claim.checkEnv ctx envRoot none` (`0xE5 || 0x04 || validator || spec || binding || optAddr(axioms) || envRoot || 0x00`). -/
def ixCheckEnvClaimCommit (validator : UInt8) (spec binding : ByteArray)
    (axioms? : Option ByteArray) (envRoot : ByteArray) : ByteArray :=
  let axBytes :=
    match axioms? with
    | none => ByteArray.mk #[0x00]
    | some ax => ByteArray.mk #[0x01] ++ ax
  blake3Hash (ByteArray.mk #[0xE5, 0x04, validator] ++ spec ++ binding ++ axBytes ++ envRoot ++ ByteArray.mk #[0x00])

/-- Verified two-stage `CatalogPath64` (`2,032 B`) bridge intermediates. -/
structure VerifiedCatalogPath64 where
  validator   : UInt8
  hasAxioms   : Bool
  constDepth  : Nat
  catDepth    : Nat
  catIndex    : Nat
  constIndex  : UInt64
  spec        : ByteArray
  binding     : ByteArray
  axioms?     : Option ByteArray
  envRoot     : ByteArray
  claimCommit : ByteArray
  membersRoot : ByteArray
  deriving BEq

/-- RFC 9285 Base45 alphabet (identical to ISO/IEC 18004 QR Alphanumeric character set). -/
def base45Alphabet : String :=
  "0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ $%*+-./:"

private def base45Chars : Array Char :=
  base45Alphabet.toList.toArray

/-- RFC 9285 Base45 encoder. -/
def b45Encode (data : ByteArray) : String := Id.run do
  let n := data.size
  let mut chars : Array Char := Array.mkEmpty ((n * 3 + 1) / 2)
  let mut i := 0
  while i + 1 < n do
    let v := (data.get! i).toNat * 256 + (data.get! (i + 1)).toNat
    let c := v % 45
    let v1 := v / 45
    let d := v1 % 45
    let e := v1 / 45
    chars := chars.push base45Chars[c]!
    chars := chars.push base45Chars[d]!
    chars := chars.push base45Chars[e]!
    i := i + 2
  if i < n then
    let v := (data.get! i).toNat
    chars := chars.push base45Chars[v % 45]!
    chars := chars.push base45Chars[v / 45]!
  return String.ofList chars.toList

/-- Escape only `'%'` and `' '` so fragment is both RFC 3986 URI-safe and 100% QR Alphanumeric. -/
def uriEscapeBase45 (b45 : String) : String :=
  (b45.replace "%" "%25").replace " " "%20"

private def hexDigits : Array Char :=
  #['0', '1', '2', '3', '4', '5', '6', '7', '8', '9', 'a', 'b', 'c', 'd', 'e', 'f']

/-- Lowercase hex encoding of a `ByteArray`. -/
def bytesToHex (bs : ByteArray) : String := Id.run do
  let mut chars := Array.mkEmpty (bs.size * 2)
  for i in [0:bs.size] do
    let b := (bs.get! i).toNat
    chars := chars.push hexDigits[b >>> 4]!
    chars := chars.push hexDigits[b &&& 0x0F]!
  return String.ofList chars.toList

private def hexNibble (c : Char) : Option Nat :=
  if '0' <= c && c <= '9' then some (c.toNat - '0'.toNat)
  else if 'a' <= c && c <= 'f' then some (10 + c.toNat - 'a'.toNat)
  else none

/-- Parse an even-length lowercase `[0-9a-f]` hex string into bytes. -/
def hexToBytes (val : String) : Except String ByteArray := do
  let cs := val.toList.toArray
  if cs.size % 2 != 0 then
    throw "hex string must have even length"
  let mut out := ByteArray.emptyWithCapacity (cs.size / 2)
  for i in [0:cs.size / 2] do
    let some hi := hexNibble cs[2 * i]!
      | throw "hex string must contain only lowercase [0-9a-f] chars"
    let some lo := hexNibble cs[2 * i + 1]!
      | throw "hex string must contain only lowercase [0-9a-f] chars"
    out := out.push ((hi <<< 4) ||| lo).toUInt8
  return out

/-- Parse a 64-character lowercase hex digest into a 32-byte `ByteArray`. -/
def parseHex32 (val : String) (label : String) : Except String ByteArray := do
  let cs := val.toList.toArray
  if cs.size != 64 then
    throw s!"{label} must be 64 lowercase hex chars"
  let mut out := ByteArray.emptyWithCapacity 32
  for i in [0:32] do
    let some hi := hexNibble cs[2 * i]!
      | throw s!"{label} must be 64 lowercase hex chars"
    let some lo := hexNibble cs[2 * i + 1]!
      | throw s!"{label} must be 64 lowercase hex chars"
    out := out.push ((hi <<< 4) ||| lo).toUInt8
  return out

/-- Parse a 16-character lowercase hex string into a `UInt64`. -/
def parseHexU64 (val : String) (label : String) : Except String UInt64 := do
  let cs := val.toList.toArray
  if cs.size != 16 then
    throw s!"{label} must be 16 lowercase hex chars"
  let mut acc : UInt64 := 0
  for i in [0:16] do
    let some nib := hexNibble cs[i]!
      | throw s!"{label} must be 16 lowercase hex chars"
    acc := (acc <<< 4) ||| nib.toUInt64
  return acc

/-- Format a `UInt64` as 16 lowercase hex characters (zero-padded). -/
def u64ToHex16 (x : UInt64) : String := Id.run do
  let mut chars := Array.mkEmpty 16
  for i in [0:16] do
    let sh : UInt64 := ((15 - i) * 4).toUInt64
    let nib := ((x >>> sh) &&& 0xF).toNat
    chars := chars.push hexDigits[nib]!
  return String.ofList chars.toList

/-- Encode a `UInt64` as 8 little-endian bytes. -/
def u64ToBytesLE (x : UInt64) : ByteArray := Id.run do
  let mut out := ByteArray.emptyWithCapacity 8
  for i in [0:8] do
    out := out.push ((x >>> (i * 8).toUInt64) &&& 0xFF).toUInt8
  return out

/-- Decode 2 little-endian bytes from `bs` starting at `offset` into a `Nat`. -/
def bytesToU16LE (bs : ByteArray) (offset : Nat := 0) : Nat :=
  (bs.get! offset).toNat ||| ((bs.get! (offset + 1)).toNat <<< 8)

/-- Decode 8 little-endian bytes from `bs` starting at `offset` into a `UInt64`. -/
def bytesToU64LE (bs : ByteArray) (offset : Nat := 0) : UInt64 := Id.run do
  let mut acc : UInt64 := 0
  for i in [0:8] do
    acc := acc ||| ((bs.get! (offset + i)).toUInt64 <<< (i * 8).toUInt64)
  return acc

/-- Fail-closed verification of a 2,032-byte (`CatalogPath64`) two-stage `TruthLib` `Catalog`
    Merkle inclusion proof (`constant leaf -> CheckEnv envRoot -> Claim.commit -> Catalog.membersRoot`),
    matching `wasm-verifier/src/margin.rs` byte-for-byte. -/
def ixVerifyCatalogPath64 (expectedMembersRoot leaf : ByteArray) (proof : ByteArray) :
    Except String VerifiedCatalogPath64 := do
  if proof.size != 2032 then
    throw s!"CatalogPath64 proof length {proof.size} != 2032"
  if proof.get! 0 != 0xE8 || proof.get! 1 != 0x00 then
    throw "CatalogPath64 missing 0xE8 0x00 magic header"
  let validator := proof.get! 2
  if validator != 0x03 && validator != 0x05 then
    throw s!"CatalogPath64 unsupported CheckEnv validator 0x{bytesToHex (ByteArray.mk #[validator])}"
  let flags := proof.get! 3
  if (flags &&& 0xFC) != 0 then
    throw "CatalogPath64 sets reserved flag bits"
  if (flags &&& 0x02) == 0 then
    throw "CatalogPath64 missing padded_64 flag bit 0x02"
  let hasAxioms := (flags &&& 0x01) != 0
  let axSlots := if hasAxioms then 1 else 0
  let dConst := (proof.get! 4).toNat
  let dCat := (proof.get! 5).toNat
  if axSlots + dConst + dCat > 61 then
    throw s!"CatalogPath64 combined depth {axSlots + dConst + dCat} > 61"
  let catIndex := bytesToU16LE proof 6
  if dCat < 64 && catIndex >= (1 <<< dCat) then
    throw s!"CatalogPath64 catIndex {catIndex} out of range for d_cat={dCat}"
  let constIndex := bytesToU64LE proof 8
  if dConst < 64 && constIndex.toNat >= (1 <<< dConst) then
    throw s!"CatalogPath64 constIndex {constIndex} out of range for d_const={dConst}"
  let slots : Array ByteArray := Id.run do
    let mut arr := Array.mkEmpty 63
    for i in [0:63] do
      arr := arr.push (proof.extract (16 + 32 * i) (16 + 32 * (i + 1)))
    return arr
  let usedSlots := 2 + axSlots + dConst + dCat
  for sIdx in [usedSlots:63] do
    let sl := slots[sIdx]!
    for bIdx in [0:32] do
      if sl.get! bIdx != 0 then
        throw s!"CatalogPath64 has non-zero padding in unused slot {sIdx}"
  let spec := slots[0]!
  let binding := slots[1]!
  let (axioms?, sibStart) :=
    if hasAxioms then (some slots[2]!, 3) else (none, 2)
  let constSibs := slots.extract sibStart (sibStart + dConst)
  let catSibs := slots.extract (sibStart + dConst) (sibStart + dConst + dCat)
  let some envRoot := ixFoldMerklePath leaf constIndex.toNat constSibs
    | throw "CatalogPath64 Stage-1 CheckEnv Merkle fold failed"
  let claimCommit := ixCheckEnvClaimCommit validator spec binding axioms? envRoot
  let some membersRoot := ixFoldMerklePath claimCommit catIndex catSibs
    | throw "CatalogPath64 Stage-2 Catalog Merkle fold failed"
  if membersRoot != expectedMembersRoot then
    throw s!"CatalogPath64 root mismatch: computed {bytesToHex membersRoot} != expected {bytesToHex expectedMembersRoot}"
  return {
    validator
    hasAxioms
    constDepth := dConst
    catDepth := dCat
    catIndex
    constIndex
    spec
    binding
    axioms?
    envRoot
    claimCommit
    membersRoot
  }

/-- Shortened hex digest with LaTeX ellipsis (`h[:8]\ldots h[-6:]`). -/
def shortHex (h : String) : String :=
  let cs := h.toList.toArray
  let pref := String.ofList (cs.extract 0 (min 8 cs.size)).toList
  let suffStart := if cs.size >= 6 then cs.size - 6 else 0
  let suff := String.ofList (cs.extract suffStart cs.size).toList
  s!"{pref}\\ldots {suff}"

private def byteArrayLt (a b : ByteArray) : Bool := Id.run do
  let n := min a.size b.size
  for i in [0:n] do
    let ai := a.get! i
    let bi := b.get! i
    if ai != bi then
      return ai < bi
  return a.size < b.size

private def padZero (n width : Nat) : String :=
  let s := toString n
  if s.length >= width then s
  else String.ofList (List.replicate (width - s.length) '0') ++ s

private def stripTrailingSlashes (s : String) : String := Id.run do
  let cs := s.toList.toArray
  let mut stop := cs.size
  while stop > 0 && cs[stop - 1]! == '/' do
    stop := stop - 1
  return String.ofList (cs.extract 0 stop).toList

/-- Deterministic RC/demo depth-8 (257 B) and depth-64 (2,056 B) Merkle inclusion proofs. -/
structure RcDemoProofs where
  leaf      : ByteArray
  idx8      : Nat
  root8     : ByteArray
  proof257  : ByteArray
  idx64     : UInt64
  root64    : ByteArray
  proof2056 : ByteArray
  frag257   : String
  frag2056  : String
  deriving BEq

/-- Verifier URL for the 257-byte depth-8 margin proof. -/
def RcDemoProofs.url257 (p : RcDemoProofs)
    (verifierBaseUrl : String := "https://argument.xyz/blog/ix-0-5") : String :=
  s!"{stripTrailingSlashes verifierBaseUrl}#{p.frag257}"

/-- Verifier URL for the 2,056-byte depth-64 universal proof. -/
def RcDemoProofs.url2056 (p : RcDemoProofs)
    (verifierBaseUrl : String := "https://argument.xyz/blog/ix-0-5") : String :=
  s!"{stripTrailingSlashes verifierBaseUrl}#{p.frag2056}"

/-- Deterministic RC/demo 256-entry depth-8 tree and depth-64 global extension. -/
def buildRcDemoProofs (stmtUtf8 : ByteArray) : RcDemoProofs := Id.run do
  let leafFlt := blake3Hash stmtUtf8
  let mut entries : Array (ByteArray × String) := Array.mkEmpty 256
  entries := entries.push (leafFlt, "ElabFLT")
  entries := entries.push (blake3Hash "ix-0.5-rc-demo:AnthropicFLT".toUTF8, "AnthropicFLT")
  entries := entries.push (blake3Hash "ix-0.5-rc-demo:NavierStokesAndEuler".toUTF8, "NavierStokesAndEuler")
  entries := entries.push (blake3Hash "ix-0.5-rc-demo:AlpogeRiemannFull".toUTF8, "AlpogeRiemannFull")
  entries := entries.push (blake3Hash "ix-0.5-rc-demo:MinifiedGRH".toUTF8, "MinifiedGRH")
  entries := entries.push (blake3Hash "ix-0.5-rc-demo:Init+Std".toUTF8, "Init+Std")
  entries := entries.push (blake3Hash "ix-0.5-rc-demo:Mathlib".toUTF8, "Mathlib")
  for i in [7:256] do
    let tag := s!"cohort:{padZero i 3}"
    entries := entries.push (blake3Hash s!"ix-0.5-rc-demo:{tag}".toUTF8, tag)
  entries := entries.qsort (fun a b => byteArrayLt a.1 b.1)
  let mut idx8 := 0
  for i in [0:entries.size] do
    if entries[i]!.1 == leafFlt then
      idx8 := i
      break
  let mut level : Array ByteArray := entries.map (fun e => ixLeafHash e.1)
  let mut pos := idx8
  let mut sibs8 : Array ByteArray := Array.mkEmpty 8
  while level.size > 1 do
    sibs8 := sibs8.push level[pos ^^^ 1]!
    let mut nextLevel : Array ByteArray := Array.mkEmpty (level.size / 2)
    for i in [0:level.size / 2] do
      nextLevel := nextLevel.push (ixNodeHash level[2 * i]! level[2 * i + 1]!)
    level := nextLevel
    pos := pos / 2
  let root8 := level[0]!
  let mut proof257 := ByteArray.emptyWithCapacity 257
  proof257 := proof257.push idx8.toUInt8
  for s in sibs8 do
    proof257 := proof257 ++ s

  let idx64 : UInt64 := (0x4958303500000000 : UInt64) ||| idx8.toUInt64
  let mut sibs64 : Array ByteArray := Array.mkEmpty 64
  for s in sibs8 do
    sibs64 := sibs64.push s
  for k in [8:64] do
    sibs64 := sibs64.push (blake3Hash s!"ix-0.5-rc-demo:global-d64:sibling:{padZero k 2}".toUTF8)
  let mut cur := ixLeafHash leafFlt
  for lvl in [0:64] do
    let sib := sibs64[lvl]!
    let isLeft := ((idx64 >>> lvl.toUInt64) &&& 1) != 0
    cur := if isLeft then ixNodeHash sib cur else ixNodeHash cur sib
  let root64 := cur
  let mut proof2056 := ByteArray.emptyWithCapacity 2056
  proof2056 := proof2056 ++ u64ToBytesLE idx64
  for s in sibs64 do
    proof2056 := proof2056 ++ s

  let frag257 := uriEscapeBase45 (b45Encode proof257)
  let frag2056 := uriEscapeBase45 (b45Encode proof2056)
  return {
    leaf := leafFlt
    idx8
    root8
    proof257
    idx64
    root64
    proof2056
    frag257
    frag2056
  }

end IxPaper.Blake3
