namespace text_ac;
import std;
import .internal.text_ac_core;

struct AcHit {
    end_pos:    i64 = 0,
    pattern_id: i64 = 0,
}

struct Automaton {
    node_count: i64     = 1,
    edge_count: i64     = 0,
    pat_count:  i64     = 0,
    compiled:   bool    = false,
    e_from:     i64[64] = [0; 64],
    e_ch:       u8[64]  = [0; 64],
    e_to:       i64[64] = [0; 64],
    fail:       i64[64] = [0; 64],
    out_pat:    i64[64] = [-1; 64],
    out_link:   i64[64] = [0; 64],
}

fn ac_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "empty pattern or capacity exceeded"; }
    return "automaton not compiled";
}

fn add_pattern(ac: Automaton&, pat: const u8[:], pat_id: i64&) -> i64 {
    pat_id = -1;
    if pat.len == 0 || ac.node_count + pat.len > 64 || ac.edge_count + pat.len > 64 {
        return 1;
    }
    var cur: i64 = 0;
    for i in pat.len {
        var nxt = text_ac_core::find_child(cur, pat[i], ac.e_from, ac.e_ch, ac.e_to, ac.edge_count);
        if nxt < 0 {
            nxt = ac.node_count;
            ac.node_count += 1;
            ac.e_from[ac.edge_count] = cur;
            ac.e_ch[ac.edge_count] = pat[i];
            ac.e_to[ac.edge_count] = nxt;
            ac.edge_count += 1;
        }
        cur = nxt;
    }
    let id = ac.pat_count;
    ac.pat_count += 1;
    ac.out_pat[cur] = id;
    ac.compiled = false;
    pat_id = id;
    return 0;
}

fn compile(ac: Automaton&) -> i64 {
    var q:  i64[64] = [0; 64];
    var qh: i64     = 0;
    var qt: i64     = 0;
    for i in ac.edge_count {
        if ac.e_from[i] == 0 {
            let child = ac.e_to[i];
            ac.fail[child] = 0;
            ac.out_link[child] = 0;
            q[qt] = child;
            qt += 1;
        }
    }
    while qh < qt {
        let u = q[qh];
        qh += 1;
        for i in ac.edge_count {
            if ac.e_from[i] == u {
                let v = ac.e_to[i];
                let ch = ac.e_ch[i];
                let f = text_ac_core::step_state(ac.fail[u], ch, ac.fail, ac.e_from, ac.e_ch, ac.e_to, ac.edge_count);
                ac.fail[v] = f;
                ac.out_link[v] = if ac.out_pat[f] >= 0 { f } else { ac.out_link[f] };
                q[qt] = v;
                qt += 1;
            }
        }
    }
    ac.compiled = true;
    return 0;
}

fn find_many(ac: Automaton, haystack: const u8[:], hits: AcHit[>..]&, total: i64&) -> i64 {
    total = 0;
    if !ac.compiled { return 2; }
    var st: i64 = 0;
    for i in haystack.len {
        st = text_ac_core::step_state(st, haystack[i], ac.fail, ac.e_from, ac.e_ch, ac.e_to, ac.edge_count);
        var walk = st;
        while walk != 0 {
            if ac.out_pat[walk] >= 0 {
                hits.push(AcHit { end_pos: i + 1, pattern_id: ac.out_pat[walk] });
                total += 1;
            }
            walk = ac.out_link[walk];
        }
    }
    return 0;
}
