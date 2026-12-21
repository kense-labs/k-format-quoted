import std;
import format_quoted from "..";
fn main() {
    var out = str(""); var row = 0; var col = 0;
    assert(format_quoted::decode_printable("Fran=C3=A7ais=20=\r\ncaf=c3=a9\r\nX=3D1\nY\r", true, out, row, col) == 0 && out[..] == "Français café\r\nX=1\nY\r");
    let size = out.len;
    assert(format_quoted::quoted_diagnostic(format_quoted::decode_printable("\r\nx=Z0", true, out, row, col)) == "invalid escape" && row == 2 && col == 2);
    assert(format_quoted::decode_printable("abc \r", true, out, row, col) == 4 && col == 4 && out.len == size);
    let raw: u8[77] = [65; 77]; assert(format_quoted::decode_printable(raw, true, out, row, col) == 3 && col == 77);
    assert(format_quoted::is_valid_printable("abc=20def", true) && !format_quoted::is_valid_printable("abc=Z0", true));
    var qe: u8[>..] = []; format_quoted::encode_q_header("a b_?=c", qe);
    assert(qe[..] == "a_b=5F=3F=3Dc");
    var qd: u8[>..] = []; assert(format_quoted::decode_q_header(qe[..], qd) && qd[..] == "a b_?=c");
    assert(!format_quoted::decode_q_header("a=Z", qd) && qd[..] == "a b_?=c");
    var encoded = str(""); var src = str(",\r\n\n|\t\x00"); for i in 256 { src.push(i as u8); }
    format_quoted::encode_printable(src, false, encoded); var back = str(""); assert(format_quoted::decode_printable(encoded, true, back, row, col) == 0 && src[..] == back[..]);
    print("E2E OK");
}
