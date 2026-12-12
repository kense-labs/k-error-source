namespace error_source;
import std;
// A chain is stored root first. Cause points to an earlier frame or -1.
// Zero line and column mean that the source position is unavailable.
struct Frame { code: i64, message: u8[..255], file: u8[..127] = "", line: i64 = 0, column: i64 = 0, cause: i64 = -1 }
fn validate(frames: const Frame[:]) -> i64 {
    for i in frames.len { let f = frames[i];
        if f.code == 0 || f.message.len == 0 || f.line < 0 || f.column < 0 || (f.line == 0 && f.column != 0) { return 1; }
        if f.cause < -1 || f.cause >= i { return 2; }
    }
    return 0;
}
fn root_index(frames: const Frame[:], at: i64) -> i64 {
    var pos = at; if pos < 0 || pos >= frames.len { return -1; }
    while frames[pos].cause != -1 { let next = frames[pos].cause; if next < 0 || next >= pos { return -1; } pos = next; }
    return pos;
}
struct Excerpt { root: i64 = -1, frame: i64 = -1, start: i64 = 0, end: i64 = 0, caret: i64 = -1 }
fn source_diagnostic(rc: i64) -> const u8[:] { if rc == 0 { return "ok"; } if rc == 3 { return "unknown frame"; } if rc == 4 { return "source unavailable"; } if rc == 5 { return "invalid position"; } return "invalid chain"; }
// Resolve the nearest matching file. Columns are one-based byte offsets, zero means line only.
fn excerpt(frames: const Frame[:], at: i64, file: const u8[:], src: const u8[:], radius: i64, out: Excerpt&) -> i64 {
    let rc = validate(frames); if rc != 0 { return rc; }
    let root = root_index(frames, at); if root < 0 { return 3; }
    if radius < 0 || radius > 1000 { return 5; }
    var index = at;
    while index >= 0 && (frames[index].line == 0 || frames[index].file[..] != file) { index = frames[index].cause; }
    if index < 0 { return 4; }
    let f = frames[index]; var starts: i64[>..] = []; var ends: i64[>..] = []; starts.push(0);
    var p = 0; while p < src.len {
        if src[p] == 10 || src[p] == 13 { ends.push(p); if src[p] == 13 && p + 1 < src.len && src[p + 1] == 10 { p += 1; } starts.push(p + 1); }
        p += 1;
    }
    ends.push(src.len); if f.line > starts.len { return 5; } let i = f.line - 1;
    if f.column > ends[i] - starts[i] + 1 { return 5; }
    let marker = if f.column == 0 { -1 } else { starts[i] + f.column - 1 };
    if marker >= 0 && marker < ends[i] && src[marker] >= 128 && src[marker] <= 191 { return 5; }
    out.root = root; out.frame = index; out.caret = marker;
    out.start = starts[if i < radius { 0 } else { i - radius }];
    out.end = ends[if i + radius >= ends.len { ends.len - 1 } else { i + radius }]; return 0;
}
