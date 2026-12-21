namespace text_ac_core;
import std;

inline fn find_child(node: i64, ch: u8, e_from: const i64[64]&, e_ch: const u8[64]&, e_to: const i64[64]&, e_cnt: i64) -> i64 {
    let lim = if e_cnt < 0 { 0 } else if e_cnt > 64 { 64 } else { e_cnt };
    for i in 0..lim {
        if e_from[i] == node && e_ch[i] == ch {
            return e_to[i];
        }
    }
    return -1;
}

inline fn step_state(state: i64, ch: u8, fail: const i64[64]&, e_from: const i64[64]&, e_ch: const u8[64]&, e_to: const i64[64]&, e_cnt: i64) -> i64 {
    var cur = state;
    while cur != 0 {
        let nxt = find_child(cur, ch, e_from, e_ch, e_to, e_cnt);
        if nxt >= 0 { return nxt; }
        cur = fail[cur & 63];
    }
    let from_root = find_child(0, ch, e_from, e_ch, e_to, e_cnt);
    return if from_root >= 0 { from_root } else { 0 };
}
