import std;
import format_quoted from "..";
fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}
fn main() {
    var k = 0;
    let encoded = ["", "abc", "=20", "=09", "=00=3D", "=E8=8C=B6", "x=7Cy"];
    let raw = ["", "abc", " ", "\t", "\x00=", "茶", "x|y"];
    for i in encoded.len { for eol in ["\n", "\r", "\r\n"] { for soft in [true, false] { for suffix in ["=3D", "X", "=", "=0", "=xz"] {
        var src = str(encoded[i]); if soft { src.push(61); } src.append(eol); src.append(suffix);
        var out = str("!"); var row = 0; var col = 0; let rc = format_quoted::decode_printable(src, true, out, row, col);
        let valid = suffix == "=3D" || suffix == "X"; var want = str("!"); want.append(raw[i]); if !soft { want.append(eol); } want.append(if suffix == "X" { "X" } else { "=" });
        let ok = if valid { out[..] == want[..] } else { out.len == 1 && row == 2 && col == 1 && rc == 1 };
        law(k, valid, rc == 0, ok); k += 1;
    } } } }
    var qe: u8[>..] = []; format_quoted::encode_q_header("hi_? =", qe);
    var qd: u8[>..] = []; let qok = format_quoted::decode_q_header(qe[..], qd);
    law(k, true, qok, qd[..] == "hi_? =" && format_quoted::is_valid_printable("abc=3D1", true));
}
