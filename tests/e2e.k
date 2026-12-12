import std;
import http_range from "..";
fn main() {
    var spans: http_range::Span[>..] = [];
    assert(http_range::parse_range("Bytes=0-1, 42-, -2", 6, spans) == 0 && spans.len == 2);
    var body = str("");
    assert(http_range::multipart("abcdef", spans, "abc", 512, body) == 0);
    assert(body[..] == "--abc\r\nContent-Range: bytes 0-1/6\r\n\r\nab\r\n--abc\r\nContent-Range: bytes 4-5/6\r\n\r\nef\r\n--abc--\r\n");
    assert(http_range::multipart("abcdef", spans, "abc", body.len, body) == 4);
    assert(http_range::parse_range("bytes=0-1,2-x", 6, spans) == 1 && spans.len == 2);
    assert(http_range::parse_range("bytes=0-", 0, spans) == 2 && spans.len == 2);
    assert(http_range::parse_range("bytes=0-9223372036854775807", 9223372036854775807, spans) == 0 && spans.len == 1 && spans[0].end == 9223372036854775807);
    assert(http_range::parse_range("bytes=9223372036854775808-", 1, spans) == 1);
    assert(http_range::parse_range("bytes=0-1\r\n", 3, spans) == 1);
    print("E2E OK");
}
