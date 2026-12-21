namespace codec_ber;

import std;
import .internal.codec_ber_core;

struct BerFrame {
    tag:         u8   = 0,
    indefinite:  bool = false,
    content_off: i64  = 0,
    content_len: i64  = 0,
    consumed:    i64  = 0,
}

inline fn ber_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "truncated"; }
    if rc == 2 { return "primitive_cannot_be_indefinite"; }
    return "missing_eoc";
}

inline fn is_constructed_tag(tag: u8) -> bool {
    return (tag & 0x20) != 0;
}

inline fn tag_class(tag: u8) -> u8 {
    return (tag >> 6) & 0x03;
}

inline fn read_ber_at(buf: const u8[:], offset: i64, out: BerFrame&, next_off: i64&) -> i64 {
    out = BerFrame { .. };
    next_off = offset;
    if offset < 0 || offset + 2 > buf.len {
        return 1;
    }
    let tag = buf[offset];
    let constructed = (tag & 0x20) != 0;
    let l0 = buf[offset + 1] as i64;
    if l0 == 0x80 {
        if !constructed {
            return 2;
        }
        let eoc = codec_ber_core::find_eoc(buf, offset + 2);
        if eoc < 0 {
            return 3;
        }
        let consumed = (eoc + 2) - offset;
        out = BerFrame { tag: tag, indefinite: true, content_off: offset + 2, content_len: eoc - (offset + 2), consumed: consumed };
        next_off = eoc + 2;
        return 0;
    }
    var vlen: i64 = 0;
    var off:  i64 = offset + 2;
    if (l0 & 0x80) == 0 {
        vlen = l0;
    } else {
        let n = l0 & 0x7f;
        if n > 2 || offset + 2 + n > buf.len {
            return 1;
        }
        if n == 1 {
            vlen = buf[offset + 2];
        } else if n == 2 {
            vlen = ((buf[offset + 2] as i64) << 8) | buf[offset + 3];
        }
        off = offset + 2 + n;
    }
    if off + vlen > buf.len {
        return 1;
    }
    out = BerFrame { tag: tag, indefinite: false, content_off: off, content_len: vlen, consumed: (off + vlen) - offset };
    next_off = off + vlen;
    return 0;
}

inline fn read_ber(buf: const u8[:], out: BerFrame&) -> i64 {
    var next_off: i64 = 0;
    return read_ber_at(buf, 0, out, next_off);
}

inline fn write_ber_definite(tag: u8, val: const u8[:], out: u8[>..]&) -> bool {
    let vlen = val.len;
    if vlen < 0 || vlen > 65535 {
        return false;
    }
    out.push(tag);
    if vlen < 128 {
        out.push(vlen as u8);
    } else if vlen < 256 {
        out.push(0x81);
        out.push(vlen as u8);
    } else {
        out.push(0x82);
        out.push(((vlen >> 8) & 0xff) as u8);
        out.push((vlen & 0xff) as u8);
    }
    for i in vlen {
        out.push(val[i]);
    }
    return true;
}

inline fn write_ber_indefinite(tag: u8, val: const u8[:], out: u8[>..]&) -> bool {
    if (tag & 0x20) == 0 {
        return false;
    }
    out.push(tag);
    out.push(0x80);
    for i in val.len {
        out.push(val[i]);
    }
    out.push(0x00);
    out.push(0x00);
    return true;
}
