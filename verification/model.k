import std;
import text_ac from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var k: i64 = 0;
    for comp in 0..2 {
        for ti in 0..8 {
            var ac = text_ac::Automaton { .. };
            var pid: i64 = 0;
            let _ = text_ac::add_pattern(ac, "he", pid);
            let _ = text_ac::add_pattern(ac, "she", pid);
            let _ = text_ac::add_pattern(ac, "his", pid);
            let _ = text_ac::add_pattern(ac, "hers", pid);
            if comp == 1 { let _ = text_ac::compile(ac); }
            var text:     const u8[:] = "";
            var exp_hits: i64         = 0;
            if ti == 0 { text = ""; exp_hits = 0; }
            else if ti == 1 { text = "he"; exp_hits = 1; }
            else if ti == 2 { text = "she"; exp_hits = 2; }
            else if ti == 3 { text = "ushers"; exp_hits = 3; }
            else if ti == 4 { text = "his"; exp_hits = 1; }
            else if ti == 5 { text = "shis"; exp_hits = 1; }
            else if ti == 6 { text = "hehers"; exp_hits = 3; }
            else { text = "nope"; exp_hits = 0; }

            var hits: text_ac::AcHit[>..] = [];
            var tot:  i64                 = -1;
            let rc = text_ac::find_many(ac, text, hits, tot);
            let want = comp == 1;
            var ok = true;
            if want {
                if rc != 0 || tot != exp_hits || hits.len != exp_hits { ok = false; }
            } else {
                if rc == 0 || tot != 0 || hits.len != 0 { ok = false; }
            }
            law(k, want, rc == 0, ok);
            k += 1;
        }
    }
    var ac2 = text_ac::Automaton { .. };
    var p: i64 = 0;
    let _ = text_ac::add_pattern(ac2, "he", p);
    let _ = text_ac::add_pattern(ac2, "she", p);
    let _ = text_ac::compile(ac2);
    var first = text_ac::AcHit { .. };
    let rf = text_ac::find_first(ac2, "ushers", first);
    var cnt: i64 = 0;
    let rc2 = text_ac::count_matches(ac2, "ushers", cnt);
    law(k, true, rf == 0 && rc2 == 0, text_ac::contains_any(ac2, "ushers") && !text_ac::contains_any(ac2, "xyz") && first.end_pos == 4 && cnt == 2 && text_ac::pattern_count(ac2) == 2); k += 1;
    text_ac::reset_automaton(ac2);
    law(k, true, text_ac::pattern_count(ac2) == 0, !text_ac::contains_any(ac2, "ushers")); k += 1;
}
