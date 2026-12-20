namespace text_ac_core;
import std;

fn find_child(node: i64, ch: u8, e_from: i64[64], e_ch: u8[64], e_to: i64[64], e_cnt: i64) -> i64 {
    for i in e_cnt {
        if e_from[i] == node && e_ch[i] == ch {
            return e_to[i];
        }
    }
    return -1;
}

fn step_state(state: i64, ch: u8, fail: i64[64], e_from: i64[64], e_ch: u8[64], e_to: i64[64], e_cnt: i64) -> i64 {
    var cur = state;
    while cur != 0 {
        let nxt = find_child(cur, ch, e_from, e_ch, e_to, e_cnt);
        if nxt >= 0 { return nxt; }
        cur = fail[cur];
    }
    let from_root = find_child(0, ch, e_from, e_ch, e_to, e_cnt);
    return if from_root >= 0 { from_root } else { 0 };
}
