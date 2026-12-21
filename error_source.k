namespace error_source;
import std;
// A chain is stored root first. Cause points to an earlier frame or -1.
// Zero line and column mean that the source position is unavailable.
struct Frame { code: i64, message: u8[..255], file: u8[..127] = "", line: i64 = 0, column: i64 = 0, cause: i64 = -1 }
inline fn validate(frames: const Frame[:]) -> i64 {
    for i in frames.len { let f = frames[i];
        if f.code == 0 || f.message.len == 0 || f.line < 0 || f.column < 0 || (f.line == 0 && f.column != 0) { return 1; }
        if f.cause < -1 || f.cause >= i { return 2; }
    }
    return 0;
}
inline fn root_index(frames: const Frame[:], at: i64) -> i64 {
    var pos = at; if pos < 0 || pos >= frames.len { return -1; }
    while frames[pos].cause != -1 { let next = frames[pos].cause; if next < 0 || next >= pos { return -1; } pos = next; }
    return pos;
}
struct Excerpt { root: i64 = -1, frame: i64 = -1, start: i64 = 0, end: i64 = 0, caret: i64 = -1 }
inline fn source_diagnostic(rc: i64) -> const u8[:] { if rc == 0 { return "ok"; } if rc == 3 { return "unknown frame"; } if rc == 4 { return "source unavailable"; } if rc == 5 { return "invalid position"; } return "invalid chain"; }
inline fn has_caret(ex: Excerpt&) -> bool { return ex.caret >= 0; }
inline fn excerpt_text(src: const u8[:], ex: Excerpt&) -> const u8[:] {
    if ex.start < 0 || ex.end < ex.start || ex.end > src.len { return ""; }
    return src[ex.start..ex.end];
}
inline fn line_count(src: const u8[:]) -> i64 {
    var count: i64 = 1;
    var p: i64 = 0;
    while p < src.len {
        if src[p] == 10 || src[p] == 13 {
            count += 1;
            if src[p] == 13 && p + 1 < src.len && src[p + 1] == 10 { p += 1; }
        }
        p += 1;
    }
    return count;
}
// Resolve the nearest matching file. Columns are one-based byte offsets, zero means line only.
inline fn excerpt(frames: const Frame[:], at: i64, file: const u8[:], src: const u8[:], radius: i64, out: Excerpt&) -> i64 {
    let rc = validate(frames); if rc != 0 { return rc; }
    let root = root_index(frames, at); if root < 0 { return 3; }
    if radius < 0 || radius > 1000 { return 5; }
    var index = at;
    while index >= 0 && index < frames.len && (frames[index].line == 0 || frames[index].file[..] != file) { index = frames[index].cause; }
    if index < 0 || index >= frames.len { return 4; }
    let f = frames[index];
    if f.line < 1 { return 5; }
    let target = f.line - 1;
    let si = if target < radius { 0 } else { target - radius };
    let ei = target + radius;
    var cur_line: i64 = 0;
    var line_start: i64 = 0;
    var win_start: i64 = 0;
    var win_end: i64 = 0;
    var target_start: i64 = 0;
    var target_end: i64 = 0;
    var found_target = false;
    var p: i64 = 0;
    while p <= src.len {
        let is_end = p == src.len;
        let is_nl = !is_end && (src[p] == 10 || src[p] == 13);
        if is_end || is_nl {
            let line_end = p;
            if cur_line == si { win_start = line_start; }
            if cur_line == target { target_start = line_start; target_end = line_end; found_target = true; }
            if cur_line <= ei { win_end = line_end; }
            if is_end || cur_line >= ei { break; }
            if src[p] == 13 && p + 1 < src.len && src[p + 1] == 10 { p += 1; }
            line_start = p + 1;
            cur_line += 1;
        }
        p += 1;
    }
    if !found_target { return 5; }
    if f.column > target_end - target_start + 1 { return 5; }
    let marker = if f.column == 0 { -1 } else { target_start + f.column - 1 };
    if marker >= 0 && marker < target_end && marker < src.len && src[marker] >= 128 && src[marker] <= 191 { return 5; }
    out.root = root; out.frame = index; out.caret = marker;
    out.start = win_start; out.end = win_end;
    return 0;
}
