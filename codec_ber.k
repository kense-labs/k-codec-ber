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

inline fn read_ber(buf: const u8[:], out: BerFrame&) -> i64 {
    out = BerFrame { .. };
    if buf.len < 2 {
        return 1;
    }
    let tag = buf[0];
    let constructed = (tag & 0x20) != 0;
    let l0 = buf[1] as i64;
    if l0 == 0x80 {
        if !constructed {
            return 2;
        }
        let eoc = codec_ber_core::find_eoc(buf, 2);
        if eoc < 0 {
            return 3;
        }
        out = BerFrame { tag: tag, indefinite: true, content_off: 2, content_len: eoc - 2, consumed: eoc + 2 };
        return 0;
    }
    var vlen: i64 = 0;
    var off:  i64 = 2;
    if (l0 & 0x80) == 0 {
        vlen = l0;
    } else {
        let n = l0 & 0x7f;
        if n > 2 || 2 + n > buf.len {
            return 1;
        }
        for i in n {
            vlen = (vlen << 8) | (buf[2 + i]);
        }
        off = 2 + n;
    }
    if off + vlen > buf.len {
        return 1;
    }
    out = BerFrame { tag: tag, indefinite: false, content_off: off, content_len: vlen, consumed: off + vlen };
    return 0;
}
