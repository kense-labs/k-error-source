import std;
import error_source from "..";
fn main() {
    let s = "one\r\n中x\nthree\rfour"; var a = [error_source::Frame { code: 3, message: "missing", .. }, error_source::Frame { code: 7, message: "parse", file: "s.k", line: 2, column: 4, cause: 0, .. }, error_source::Frame { code: 8, message: "load", cause: 1, .. }];
    var out = error_source::Excerpt { .. };
    assert(error_source::excerpt(a[..], 2, "s.k", s, 1, out) == 0 && s[out.start..out.end] == "one\r\n中x\nthree" && s[out.caret] == 120 && a[out.root].message[..] == "missing");
    assert(error_source::source_diagnostic(error_source::excerpt(a[..], 0, "s.k", s, 1, out)) == "source unavailable" && out.frame == 1 && a[0].code == 3);
    a[1].column = 2; assert(error_source::excerpt(a[..], 2, "s.k", s, 1, out) == 5 && out.caret == 8);
    a[1].column = 4; var b = error_source::Excerpt { .. }; assert(error_source::excerpt(a[..], 2, "s.k", s, 0, b) == 0 && b.caret == out.caret && error_source::excerpt_text(s, b) == "中x");
    assert(error_source::has_caret(b) && error_source::line_count(s) == 4);
    print("E2E OK");
}
