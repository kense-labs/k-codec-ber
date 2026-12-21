namespace codec_ber_core;

import std;

inline fn find_eoc(buf: const u8[:], start: i64) -> i64 {
    var i = start;
    while i + 1 < buf.len {
        if buf[i] == 0 && buf[i + 1] == 0 {
            return i;
        }
        i += 1;
    }
    return -1;
}
