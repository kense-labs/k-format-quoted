namespace format_quoted;
import std;

let HEX_DIGITS: u8[16]  = [48, 49, 50, 51, 52, 53, 54, 55, 56, 57, 65, 66, 67, 68, 69, 70];
let HEX_LUT:    i8[256] = [-1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, -1, -1, -1, -1, -1, -1, -1, 10, 11, 12, 13, 14, 15, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, 10, 11, 12, 13, 14, 15, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1];

inline fn quoted_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "invalid escape"; }
    if rc == 2 { return "invalid literal"; }
    if rc == 3 { return "line too long"; }
    return "trailing whitespace";
}

inline fn literal(c: u8) -> bool { return c >= 33 && c <= 126 && c != 61; }

fn encode_printable(src: const u8[:], text: bool, out: u8[>..]&) {
    var used = 0;
    for c in src {
        if text && (c == 10 || c == 13) { out.push(c); used = 0; continue; }
        let width = if literal(c) { 1 } else { 3 };
        if used + width > 75 { out.append("=\r\n"); used = 0; }
        if width == 1 { out.push(c); }
        else {
            let t: u8[3] = [61, HEX_DIGITS[((c >> 4) & 15) as i64], HEX_DIGITS[(c & 15) as i64]];
            out.append(t[..]);
        }
        used += width;
    }
}

fn decode_printable(src: const u8[:], strict: bool, out: u8[>..]&, line: i64&, col: i64&) -> i64 {
    line = 1; col = 1; var p: i64 = 0; let slen = src.len;
    let saved = out.len;
    while p >= 0 && p < slen {
        let start = p; while p >= 0 && p < slen && src[p] != 10 && src[p] != 13 { p += 1; }
        let end = p;
        if strict && end - start > 76 { while out.len > saved { out.pop(); } col = 77; return 3; }
        if p >= 0 && p < slen { let c = src[p]; p += 1; if c == 13 && p < slen && src[p] == 10 { p += 1; } }
        var j = start; var soft = false;
        while j >= 0 && j < end {
            col = j - start + 1; let c = src[j];
            if c == 61 {
                if j + 1 == end && p > end { soft = true; break; }
                if end - j < 3 { while out.len > saved { out.pop(); } return 1; }
                let hi = HEX_LUT[src[j + 1] as i64] as i64;
                let lo = HEX_LUT[src[j + 2] as i64] as i64;
                if (hi | lo) < 0 { while out.len > saved { out.pop(); } return 1; }
                out.push(((hi << 4) | lo) as! u8); j += 3;
            } else {
                if strict {
                    if c == 32 || c == 9 { if j + 1 == end { while out.len > saved { out.pop(); } return 4; } }
                    else if !literal(c) { while out.len > saved { out.pop(); } return 2; }
                }
                out.push(c); j += 1;
            }
        }
        if !soft { out.append(src[end..p]); }
        if p != end { line += 1; col = 1; } else { col = end - start + 1; }
    }
    return 0;
}

fn is_valid_printable(src: const u8[:], strict: bool) -> bool {
    var tmp: u8[>..] = [];
    var line: i64 = 0;
    var col: i64 = 0;
    return decode_printable(src, strict, tmp, line, col) == 0;
}

fn encode_q_header(src: const u8[:], out: u8[>..]&) {
    for c in src {
        if c == 32 { out.push(95); }
        else if c >= 33 && c <= 126 && c != 61 && c != 63 && c != 95 { out.push(c); }
        else {
            let t: u8[3] = [61, HEX_DIGITS[((c >> 4) & 15) as i64], HEX_DIGITS[(c & 15) as i64]];
            out.append(t[..]);
        }
    }
}

fn decode_q_header(src: const u8[:], out: u8[>..]&) -> bool {
    let saved = out.len;
    var i: i64 = 0;
    let n = src.len;
    while i >= 0 && i < n {
        let c = src[i];
        if c == 95 { out.push(32); i += 1; }
        else if c == 61 {
            if n - i < 3 { while out.len > saved { out.pop(); } return false; }
            let hi = HEX_LUT[src[i + 1] as i64] as i64;
            let lo = HEX_LUT[src[i + 2] as i64] as i64;
            if (hi | lo) < 0 { while out.len > saved { out.pop(); } return false; }
            out.push(((hi << 4) | lo) as! u8);
            i += 3;
        } else {
            out.push(c);
            i += 1;
        }
    }
    return true;
}
