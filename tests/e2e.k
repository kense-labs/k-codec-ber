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
    print("E2E OK");
}
