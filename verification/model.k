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
}
