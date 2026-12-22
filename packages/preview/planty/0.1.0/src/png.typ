// The resolution of a PNG: PlantUML writes none, and Typst then reads a
// pixel as a point. A pHYs chunk, right after IHDR, gives it.

// CRC-32 of the PNG chunks (ISO 3309), bit by bit: a chunk here is 13 bytes.
#let _crc32(data) = {
  let crc = 0xFFFFFFFF
  for b in data {
    crc = crc.bit-xor(b)
    for _ in range(8) {
      crc = if crc.bit-and(1) == 1 { crc.bit-rshift(1).bit-xor(0xEDB88320) } else { crc.bit-rshift(1) }
    }
  }
  crc.bit-xor(0xFFFFFFFF)
}

#let _u32(n) = n.to-bytes(endian: "big", size: 4)

// The width of a PNG, in pixels, from its IHDR chunk.
#let width(png) = int.from-bytes(png.slice(16, 20), endian: "big", signed: false)

// The PNG with a pHYs chunk of `ppi` pixels per inch.
#let with-resolution(png, ppi) = {
  let ppm = int(calc.round(ppi / 0.0254))
  let body = bytes("pHYs") + _u32(ppm) + _u32(ppm) + bytes((1,))
  // The signature (8 bytes) and IHDR (25 bytes) come first.
  png.slice(0, 33) + _u32(9) + body + _u32(_crc32(body)) + png.slice(33)
}
