namespace http_range;
import std;
struct Span { first: i64, end: i64 }
inline fn range_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; } if rc == 1 { return "invalid byte range"; } if rc == 2 { return "range not satisfiable"; } if rc == 3 { return "too many ranges"; } return "invalid multipart options or budget";
}
inline fn decimal(s: const u8[:]) -> i64 {
    if s.len == 0 { return -1; } var n = 0;
    for c in s { if c < 48 || c > 57 { return -1; } let d = (c as i64) - 48; if n > (9223372036854775807 - d) / 10 { return -1; } n = n * 10 + d; } return n;
}
// Convert inclusive wire offsets to half-open intervals without overflowing.
fn parse_range(raw: const u8[:], size: i64, out: Span[>..]&) -> i64 {
    if raw.len > 4096 || size < 0 { return 1; }
    for c in raw { if (c < 32 && c != 9) || c == 127 { return 1; } }
    let s = trim(raw); if s.len < 7 || s[5] != 61 || ends_with(s, ",") { return 1; }
    for i in 5 { if (s[i] | 32) != "bytes"[i] { return 1; } }
    var pending: Span[>..] = []; var count = 0;
    for item in split(s[6..], 44) {
        count += 1; if count > 16 { return 3; }
        let left, right, has = split_once(trim(item), 45); if !has { return 1; }
        if left.len == 0 {
            let length = decimal(right); if length < 0 { return 1; }
            if length > 0 && size > 0 { pending.push(Span { if length >= size { 0 } else { size - length }, size }); }
        } else {
            let start = decimal(left); if start < 0 { return 1; }
            var stop = size;
            if right.len > 0 { let last = decimal(right); if last < start { return 1; } if last < size { stop = last + 1; } }
            if start < size { pending.push(Span { start, stop }); }
        }
    }
    if pending.len == 0 { return 2; } out.clear(); out.append(pending); return 0;
}
fn multipart(data: const u8[:], spans: const Span[:], boundary: const u8[:], limit: i64, out: u8[>..]&) -> i64 {
    if spans.len < 2 || spans.len > 16 || boundary.len == 0 || boundary.len > 70 || limit < out.len { return 4; }
    for c in boundary { if !ascii::is_alnum(c) && c != 45 && c != 95 { return 4; } }
    let marker = str("--", boundary); if find(data, marker) >= 0 { return 4; }
    var buf = str("");
    for s in spans {
        if s.first < 0 || s.end <= s.first || s.end > data.len { return 1; }
        let head = str(marker, "\r\nContent-Range: bytes ", s.first, "-", s.end - 1, "/", data.len, "\r\n\r\n");
        if s.end - s.first > limit - out.len - buf.len - head.len - 2 { return 4; }
        buf.append(head); buf.append(data[s.first..s.end]); buf.append("\r\n");
    }
    buf.append(marker); buf.append("--\r\n"); if buf.len > limit - out.len { return 4; }
    out.append(buf); return 0;
}
