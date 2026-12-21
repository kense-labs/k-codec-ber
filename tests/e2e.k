import std;
import codec_ber from "..";

fn main() {
    var fr = codec_ber::BerFrame { .. };
    // Constructed indefinite length SEQUENCE with 2 payload bytes + EOC 00 00
    let indef: u8[6] = [0x30, 0x80, 0x05, 0x01, 0x00, 0x00];
    assert(codec_ber::read_ber(indef, fr) == 0 && fr.indefinite && fr.content_len == 2 && fr.consumed == 6);

    // Primitive tag with indefinite length MUST be rejected
    let bad_prim: u8[5] = [0x04, 0x80, 0xaa, 0x00, 0x00];
    let rc_p = codec_ber::read_ber(bad_prim, fr);
    assert(rc_p == 2 && codec_ber::ber_diagnostic(rc_p) == "primitive_cannot_be_indefinite");

    // Missing EOC rejected
    let no_eoc: u8[4] = [0x30, 0x80, 0x05, 0x01];
    assert(codec_ber::read_ber(no_eoc, fr) == 3);

    // Truncated, short definite, long definite, invalid definite & diagnostic
    let s1: u8[1] = [0x04];
    assert(codec_ber::read_ber(s1, fr) == 1);
    let def_short: u8[4] = [0x04, 0x02, 0xaa, 0xbb];
    assert(codec_ber::read_ber(def_short, fr) == 0 && !fr.indefinite && fr.content_len == 2);
    let def_badn: u8[3] = [0x04, 0x83, 0x01];
    assert(codec_ber::read_ber(def_badn, fr) == 1);
    let def_long: u8[5] = [0x04, 0x81, 0x02, 0xaa, 0xbb];
    assert(codec_ber::read_ber(def_long, fr) == 0 && fr.content_off == 3 && fr.content_len == 2);
    let def_trunc: u8[3] = [0x04, 0x05, 0xaa];
    assert(codec_ber::read_ber(def_trunc, fr) == 1);
    assert(codec_ber::ber_diagnostic(3) == "missing_eoc");

    // New APIs: is_constructed_tag, tag_class, write_ber_definite, write_ber_indefinite, read_ber_at
    assert(codec_ber::is_constructed_tag(0x30) && !codec_ber::is_constructed_tag(0x04));
    assert(codec_ber::tag_class(0x04) == 0 && codec_ber::tag_class(0xa0) == 2);
    var stream: u8[>..] = [];
    let p1: u8[2] = [0x11, 0x22];
    let p2: u8[3] = [0x33, 0x44, 0x55];
    assert(codec_ber::write_ber_definite(0x04, p1, stream));
    assert(codec_ber::write_ber_indefinite(0x30, p2, stream));
    assert(!codec_ber::write_ber_indefinite(0x04, p2, stream));
    var next_off: i64 = 0;
    assert(codec_ber::read_ber_at(stream[..], 0, fr, next_off) == 0 && !fr.indefinite && fr.content_len == 2 && next_off == 4);
    assert(codec_ber::read_ber_at(stream[..], next_off, fr, next_off) == 0 && fr.indefinite && fr.content_len == 3 && next_off == 11);
    print("E2E OK");
}
