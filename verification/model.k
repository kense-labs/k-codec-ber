import std;
import codec_ber from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    for cons in 2 {
        for indef in 2 {
            for has_eoc in 2 {
                for plen in 0..3 {
                    var buf: u8[>..] = [];
                    buf.push(if cons == 1 { 0x30 } else { 0x04 });
                    if indef == 1 {
                        buf.push(0x80);
                        for j in plen { buf.push(0x11); }
                        if has_eoc == 1 {
                            buf.push(0x00);
                            buf.push(0x00);
                        }
                    } else {
                        buf.push(plen as! u8);
                        for j in plen { buf.push(0x11); }
                    }
                    let expected = if indef == 1 { cons == 1 && has_eoc == 1 } else { true };
                    var fr = codec_ber::BerFrame { .. };
                    let rc = codec_ber::read_ber(buf[..], fr);
                    let actual = rc == 0;
                    let post = if expected {
                        fr.content_len == plen && fr.indefinite == (indef == 1)
                    } else {
                        fr.consumed == 0 && rc != 0
                    };
                    law(idx, expected, actual, post);
                    idx += 1;
                }
            }
        }
    }
}
