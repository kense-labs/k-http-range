import std;
import http_range from "..";
fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}
fn main() {
    var n = 0;
    for length in 8 { for lo in 9 { for hi in 11 {
        var spans: http_range::Span[>..] = []; spans.push(http_range::Span { 90, 91 });
        let raw = if hi == 9 { str("bytes=", lo, "-") } else { if hi == 10 { str("bytes=-", lo) } else { str("bytes=", lo, "-", hi) } };
        var first = 90; var end = 91;
        for i in length {
            let hit = if hi == 10 { i + lo >= length } else { i >= lo && i <= hi };
            if hit { if first == 90 { first = i; } end = i + 1; }
        }
        let rc = http_range::parse_range(raw, length, spans);
        law(n, first != 90, rc == 0, spans.len == 1 && spans[0].first == first && spans[0].end == end); n += 1;
    } } }
}
