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
    print("E2E OK");
}
