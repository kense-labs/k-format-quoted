namespace format_quoted;
import std;
fn quoted_diagnostic(rc: i64) -> const u8[:] { if rc == 0 { return "ok"; } if rc == 1 { return "invalid escape"; } if rc == 2 { return "invalid literal"; } if rc == 3 { return "line too long"; } return "trailing whitespace"; }
fn literal(c: u8) -> bool { return c >= 33 && c <= 126 && c != 61; }
// Preserve physical line endings in text mode. In binary mode encode all control bytes.
fn encode_printable(src: const u8[:], text: bool, out: u8[>..]&) {
    let hex = "0123456789ABCDEF"; var used = 0;
    for c in src {
        if text && (c == 10 || c == 13) { out.push(c); used = 0; continue; }
        let width = if literal(c) { 1 } else { 3 };
        if used + width > 75 { out.append("=\r\n"); used = 0; }
        if width == 1 { out.push(c); } else { out.push(61); out.push(hex[c >> 4]); out.push(hex[c & 15]); }
        used += width;
    }
}
fn decode_printable(src: const u8[:], strict: bool, out: u8[>..]&, line: i64&, col: i64&) -> i64 {
    line = 1; col = 1; var p = 0; var buf = str("");
    while p < src.len {
        let start = p; while p < src.len && src[p] != 10 && src[p] != 13 { p += 1; }
        let end = p;
        if strict && end - start > 76 { col = 77; return 3; }
        if p < src.len { let c = src[p]; p += 1; if c == 13 && p < src.len && src[p] == 10 { p += 1; } }
        var j = start; var soft = false;
        while j < end {
            col = j - start + 1; let c = src[j];
            if c == 61 {
                if j + 1 == end && p > end { soft = true; break; }
                if end - j < 3 { return 1; } let hi = ascii::hex_value(src[j + 1]); let lo = ascii::hex_value(src[j + 2]);
                if hi < 0 || lo < 0 { return 1; } buf.push((16 * hi + lo) as u8); j += 3;
            } else {
                if strict {
                    if c == 32 || c == 9 { if j + 1 == end { return 4; } }
                    else if !literal(c) { return 2; }
                }
                buf.push(c); j += 1;
            }
        }
        if !soft { buf.append(src[end..p]); }
        if p != end { line += 1; col = 1; } else { col = end - start + 1; }
    }
    out.append(buf); return 0;
}
