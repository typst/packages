// Zero-dependency cryptographic checksum primitives in pure Typst (0.13+).

#let base58-alphabet = "123456789ABCDEFGHJKLMNPQRSTUVWXYZabcdefghijkmnopqrstuvwxyz"
#let xrp-alphabet = "rpshnaf39wBUDNEGHJKLM4PQRST7VWXYZ2bcdeCg65jkm8oFqi1tuvAxyz"
#let bech32-charset = "qpzry9x8gf2tvdw0s3jn54khce6mua7l"
#let base32-std = "ABCDEFGHIJKLMNOPQRSTUVWXYZ234567"
#let base64url-std = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-_"

#let _mask32(x) = x.bit-and(0xffffffff)

#let _rotr32(x, n) = {
  let u = _mask32(x)
  _mask32(u.bit-rshift(n).bit-or(_mask32(u.bit-lshift(32 - n))))
}

#let _sha256-k = (
  0x428a2f98, 0x71374491, 0xb5c0fbcf, 0xe9b5dba5, 0x3956c25b, 0x59f111f1, 0x923f82a4, 0xab1c5ed5,
  0xd807aa98, 0x12835b01, 0x243185be, 0x550c7dc3, 0x72be5d74, 0x80deb1fe, 0x9bdc06a7, 0xc19bf174,
  0xe49b69c1, 0xefbe4786, 0x0fc19dc6, 0x240ca1cc, 0x2de92c6f, 0x4a7484aa, 0x5cb0a9dc, 0x76f988da,
  0x983e5152, 0xa831c66d, 0xb00327c8, 0xbf597fc7, 0xc6e00bf3, 0xd5a79147, 0x06ca6351, 0x14292967,
  0x27b70a85, 0x2e1b2138, 0x4d2c6dfc, 0x53380d13, 0x650a7354, 0x766a0abb, 0x81c2c92e, 0x92722c85,
  0xa2bfe8a1, 0xa81a664b, 0xc24b8b70, 0xc76c51a3, 0xd192e819, 0xd6990624, 0xf40e3585, 0x106aa070,
  0x19a4c116, 0x1e376c08, 0x2748774c, 0x34b0bcb5, 0x391c0cb3, 0x4ed8aa4a, 0x5b9cca4f, 0x682e6ff3,
  0x748f82ee, 0x78a5636f, 0x84c87814, 0x8cc70208, 0x90befffa, 0xa4506ceb, 0xbef9a3f7, 0xc67178f2,
)

/// Computes SHA-256 digest over an array of byte integers (0..255).
#let sha256-bytes(msg) = {
  let bit-len = msg.len() * 8
  let padded = msg + (0x80,)
  while calc.rem(padded.len() + 8, 64) != 0 {
    padded.push(0)
  }
  for shift in (56, 48, 40, 32, 24, 16, 8, 0) {
    padded.push(bit-len.bit-rshift(shift).bit-and(0xff))
  }

  let h = (
    0x6a09e667, 0xbb67ae85, 0x3c6ef372, 0xa54ff53a,
    0x510e527f, 0x9b05688c, 0x1f83d9ab, 0x5be0cd19,
  )

  let blocks = int(padded.len() / 64)
  for bi in range(blocks) {
    let base = bi * 64
    let w = ()
    for i in range(16) {
      let off = base + i * 4
      let word = (
        padded.at(off).bit-lshift(24)
          .bit-or(padded.at(off + 1).bit-lshift(16))
          .bit-or(padded.at(off + 2).bit-lshift(8))
          .bit-or(padded.at(off + 3))
      )
      w.push(word)
    }
    for i in range(16, 64) {
      let w15 = w.at(i - 15)
      let w2 = w.at(i - 2)
      let s0 = _rotr32(w15, 7).bit-xor(_rotr32(w15, 18)).bit-xor(w15.bit-rshift(3))
      let s1 = _rotr32(w2, 17).bit-xor(_rotr32(w2, 19)).bit-xor(w2.bit-rshift(10))
      w.push(_mask32(w.at(i - 16) + s0 + w.at(i - 7) + s1))
    }

    let a = h.at(0)
    let b = h.at(1)
    let c = h.at(2)
    let d = h.at(3)
    let e = h.at(4)
    let f = h.at(5)
    let g = h.at(6)
    let hv = h.at(7)

    for i in range(64) {
      let s1 = _rotr32(e, 6).bit-xor(_rotr32(e, 11)).bit-xor(_rotr32(e, 25))
      let ch = e.bit-and(f).bit-xor(e.bit-xor(0xffffffff).bit-and(g))
      let t1 = _mask32(hv + s1 + ch + _sha256-k.at(i) + w.at(i))
      let s0 = _rotr32(a, 2).bit-xor(_rotr32(a, 13)).bit-xor(_rotr32(a, 22))
      let maj = a.bit-and(b).bit-xor(a.bit-and(c)).bit-xor(b.bit-and(c))
      let t2 = _mask32(s0 + maj)

      hv = g
      g = f
      f = e
      e = _mask32(d + t1)
      d = c
      c = b
      b = a
      a = _mask32(t1 + t2)
    }

    h = (
      _mask32(h.at(0) + a),
      _mask32(h.at(1) + b),
      _mask32(h.at(2) + c),
      _mask32(h.at(3) + d),
      _mask32(h.at(4) + e),
      _mask32(h.at(5) + f),
      _mask32(h.at(6) + g),
      _mask32(h.at(7) + hv),
    )
  }

  let out = ()
  for word in h {
    for shift in (24, 16, 8, 0) {
      out.push(word.bit-rshift(shift).bit-and(0xff))
    }
  }
  out
}

/// Verifies a Base58Check address using double SHA-256 over the specified 58-character alphabet.
#let verify-base58check(address, alphabet: base58-alphabet) = {
  let chars = address.clusters()
  if chars.len() == 0 { return false }

  let rev-bytes = (0,)
  for ch in chars {
    let idx = alphabet.position(ch)
    if idx == none { return false }
    let carry = idx
    let next = ()
    for b in rev-bytes {
      let val = b * 58 + carry
      next.push(val.bit-and(0xff))
      carry = val.bit-rshift(8)
    }
    while carry > 0 {
      next.push(carry.bit-and(0xff))
      carry = carry.bit-rshift(8)
    }
    rev-bytes = next
  }

  let zero-char = alphabet.first()
  for ch in chars {
    if ch == zero-char {
      rev-bytes.push(0)
    } else {
      break
    }
  }

  let decoded = rev-bytes.rev()
  if decoded.len() < 5 { return false }
  let payload = decoded.slice(0, decoded.len() - 4)
  let checksum = decoded.slice(decoded.len() - 4)
  let digest = sha256-bytes(sha256-bytes(payload))
  digest.slice(0, 4) == checksum
}

#let _bech32-polymod(values) = {
  let gen = (0x3b6a57b2, 0x26508e6d, 0x1ea119fa, 0x3d4233dd, 0x2a1462b3)
  let chk = 1
  for v in values {
    let b = chk.bit-rshift(25)
    chk = chk.bit-and(0x1ffffff).bit-lshift(5).bit-xor(v)
    for i in range(5) {
      if b.bit-rshift(i).bit-and(1) != 0 {
        chk = chk.bit-xor(gen.at(i))
      }
    }
  }
  chk
}

/// Verifies Bech32 (witness v0 or non-witness) and Bech32m (witness v1..16) checksums.
#let verify-bech32(address, expected-hrp: "", has-witness-ver: true) = {
  let lower = lower(address)
  let upper = upper(address)
  if address != lower and address != upper { return false }

  let clusters = lower.clusters()
  let len = clusters.len()
  let pos = none
  for i in range(len) {
    if clusters.at(i) == "1" { pos = i }
  }
  if pos == none or pos < 1 or pos + 7 > len or len > 90 { return false }

  let hrp = clusters.slice(0, pos).join("")
  if expected-hrp != "" and hrp != expected-hrp { return false }

  let values = ()
  for ch in clusters.slice(0, pos) {
    values.push(str.to-unicode(ch).bit-rshift(5))
  }
  values.push(0)
  for ch in clusters.slice(0, pos) {
    values.push(str.to-unicode(ch).bit-and(31))
  }

  let data = ()
  for ch in clusters.slice(pos + 1) {
    let idx = bech32-charset.position(ch)
    if idx == none { return false }
    data.push(idx)
    values.push(idx)
  }

  let polymod = _bech32-polymod(values)
  if not has-witness-ver { return polymod == 1 }
  let witness-ver = data.at(0)
  if witness-ver == 0 { return polymod == 1 }
  if witness-ver >= 1 and witness-ver <= 16 { return polymod == 0x2bc830a3 }
  false
}

/// Computes CRC16-XModem checksum over an array of byte integers.
#let crc16-xmodem(raw-bytes) = {
  let crc = 0x0000
  for b in raw-bytes {
    crc = crc.bit-xor(b.bit-lshift(8))
    for _ in range(8) {
      if crc.bit-and(0x8000) != 0 {
        crc = crc.bit-lshift(1).bit-xor(0x1021).bit-and(0xffff)
      } else {
        crc = crc.bit-lshift(1).bit-and(0xffff)
      }
    }
  }
  crc
}

/// Verifies a Stellar StrKey G... public account address using CRC16-XModem.
#let verify-stellar-strkey(address) = {
  let chars = address.clusters()
  if chars.len() != 56 or chars.at(0) != "G" { return false }

  let raw = ()
  let bits = 0
  let val = 0
  for ch in chars {
    let idx = base32-std.position(ch)
    if idx == none { return false }
    val = val.bit-lshift(5).bit-or(idx)
    bits += 5
    if bits >= 8 {
      raw.push(val.bit-rshift(bits - 8).bit-and(0xff))
      bits -= 8
    }
  }
  if raw.len() != 35 { return false }
  let expected = raw.at(33).bit-or(raw.at(34).bit-lshift(8))
  crc16-xmodem(raw.slice(0, 33)) == expected
}

/// Verifies a TON user-friendly EQ.../UQ... Base64url address using CRC16-XModem.
#let verify-ton-friendly(address) = {
  let chars = address.clusters()
  if chars.len() != 48 { return false }

  let raw = ()
  let acc = 0
  let bits = 0
  for ch in chars {
    let idx = base64url-std.position(ch)
    if idx == none { return false }
    acc = acc.bit-lshift(6).bit-or(idx)
    bits += 6
    if bits >= 8 {
      raw.push(acc.bit-rshift(bits - 8).bit-and(0xff))
      bits -= 8
    }
  }
  if raw.len() != 36 { return false }
  let expected = raw.at(34).bit-lshift(8).bit-or(raw.at(35))
  crc16-xmodem(raw.slice(0, 34)) == expected
}
