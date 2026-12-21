import std;
import text_ac from "..";

fn main() {
    var ac = text_ac::Automaton { .. };
    var p0: i64 = 0; var p1: i64 = 0; var p2: i64 = 0; var p3: i64 = 0;
    assert(text_ac::add_pattern(ac, "he", p0) == 0);
    assert(text_ac::add_pattern(ac, "she", p1) == 0);
    assert(text_ac::add_pattern(ac, "his", p2) == 0);
    assert(text_ac::add_pattern(ac, "hers", p3) == 0);
    // 02: uncompiled check before compile
    var hits: text_ac::AcHit[>..] = [];
    var tot:  i64                 = 0;
    let rc_un = text_ac::find_many(ac, "ushers", hits, tot);
    assert(rc_un == 2 && text_ac::ac_diagnostic(rc_un) == "automaton not compiled");

    // 01: compiled multi-pattern overlapping search ("she", "he", "hers" in "ushers")
    assert(text_ac::compile(ac) == 0);
    assert(text_ac::find_many(ac, "ushers", hits, tot) == 0 && tot == 3);
    assert(hits[0].pattern_id == p1 && hits[1].pattern_id == p0 && hits[2].pattern_id == p3);

    // 03: no match returns 0 hits
    var hits2: text_ac::AcHit[>..] = [];
    assert(text_ac::find_many(ac, "xyz", hits2, tot) == 0 && tot == 0);

    // 04: empty pattern rejected & diagnostics
    var pid: i64 = 0;
    let rc_empty = text_ac::add_pattern(ac, "", pid);
    assert(rc_empty == 1 && pid == -1 && text_ac::ac_diagnostic(rc_empty) == "empty pattern or capacity exceeded");
    assert(text_ac::ac_diagnostic(0) == "ok");
    assert(text_ac::pattern_count(ac) == 4);
    assert(text_ac::contains_any(ac, "ushers") && !text_ac::contains_any(ac, "xyz"));
    var first = text_ac::AcHit { .. };
    assert(text_ac::find_first(ac, "ushers", first) == 0 && first.pattern_id == p1 && first.end_pos == 4);
    assert(text_ac::find_first(ac, "xyz", first) == 1);
    var cnt: i64 = 0;
    assert(text_ac::count_matches(ac, "ushers", cnt) == 0 && cnt == 3);
    text_ac::reset_automaton(ac);
    assert(text_ac::pattern_count(ac) == 0 && !text_ac::contains_any(ac, "ushers"));
    print("E2E OK");
}
