import std;
import error_source from "..";
fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}
fn main() {
    let starts = [0, 3, 7, 8]; let stops = [2, 6, 7, 9]; var k = 0;
    for line in 6 { for col in 6 { for radius in 4 {
        let frames = [error_source::Frame { code: 7, message: "root", line: line, column: col, .. }]; var x = error_source::Excerpt { .. };
        let rc = error_source::excerpt(frames[..], 0, "", "ab\ncde\n\nf", radius, x);
        let i = line - 1; let want = line >= 1 && line <= 4 && col <= stops[i] - starts[i] + 1;
        var ok = x.root == -1 && x.frame == -1 && x.caret == -1;
        if want {
            var first = 9; var last = 0;
            for j in 4 { if j + radius >= i && j <= i + radius { if starts[j] < first { first = starts[j]; } last = stops[j]; } }
            ok = x.start == first && x.end == last && x.root == 0 && x.caret == (if col == 0 { -1 } else { starts[i] + col - 1 }) && error_source::has_caret(x) == (col != 0);
        }
        law(k, want, rc == 0, ok && frames[0].code == 7); k += 1;
    } } }
    law(k, true, error_source::line_count("ab\ncde\n\nf") == 4, true);
}
