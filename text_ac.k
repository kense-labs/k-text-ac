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

inline fn ac_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "empty pattern or capacity exceeded"; }
    return "automaton not compiled";
}

inline fn add_pattern(ac: Automaton&, pat: const u8[:], pat_id: i64&) -> i64 {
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
            let ec = ac.edge_count & 63;
            ac.e_from[ec] = cur;
            ac.e_ch[ec] = pat[i];
            ac.e_to[ec] = nxt;
            ac.edge_count += 1;
        }
        cur = nxt;
    }
    let id = ac.pat_count;
    ac.pat_count += 1;
    ac.out_pat[cur & 63] = id;
    ac.compiled = false;
    pat_id = id;
    return 0;
}

inline fn compile(ac: Automaton&) -> i64 {
    var q:  i64[64] = [0; 64];
    var qh: i64     = 0;
    var qt: i64     = 0;
    let ec = ac.edge_count;
    let elim = if ec < 0 { 0 } else if ec > 64 { 64 } else { ec };
    for i in 0..elim {
        if ac.e_from[i] == 0 {
            let child = ac.e_to[i] & 63;
            ac.fail[child] = 0;
            ac.out_link[child] = 0;
            q[qt & 63] = child;
            qt += 1;
        }
    }
    while qh < qt {
        let u = q[qh & 63] & 63;
        qh += 1;
        for i in 0..elim {
            if ac.e_from[i] == u {
                let v = ac.e_to[i] & 63;
                let ch = ac.e_ch[i];
                let f = text_ac_core::step_state(ac.fail[u], ch, ac.fail, ac.e_from, ac.e_ch, ac.e_to, elim) & 63;
                ac.fail[v] = f;
                ac.out_link[v] = if ac.out_pat[f] >= 0 { f } else { ac.out_link[f] };
                q[qt & 63] = v;
                qt += 1;
            }
        }
    }
    ac.compiled = true;
    return 0;
}

inline fn find_many(ac: Automaton, haystack: const u8[:], hits: AcHit[>..]&, total: i64&) -> i64 {
    total = 0;
    if !ac.compiled { return 2; }
    var st: i64 = 0;
    for i in haystack.len {
        st = text_ac_core::step_state(st, haystack[i], ac.fail, ac.e_from, ac.e_ch, ac.e_to, ac.edge_count);
        var walk = st;
        while walk != 0 {
            let w = walk & 63;
            let pid = ac.out_pat[w];
            if pid >= 0 {
                hits.push(AcHit { end_pos: i + 1, pattern_id: pid });
                total += 1;
            }
            walk = ac.out_link[w];
        }
    }
    return 0;
}

inline fn pattern_count(ac: const Automaton&) -> i64 {
    return ac.pat_count;
}

inline fn reset_automaton(ac: Automaton&) {
    var i = 0;
    while i < ac.node_count && i < 64 {
        ac.fail[i] = 0;
        ac.out_pat[i] = -1;
        ac.out_link[i] = 0;
        i += 1;
    }
    ac.node_count = 1;
    ac.edge_count = 0;
    ac.pat_count = 0;
    ac.compiled = false;
}

inline fn contains_any(ac: const Automaton&, haystack: const u8[:]) -> bool {
    if !ac.compiled { return false; }
    var st: i64 = 0;
    for i in haystack.len {
        st = text_ac_core::step_state(st, haystack[i], ac.fail, ac.e_from, ac.e_ch, ac.e_to, ac.edge_count);
        var walk = st;
        while walk != 0 {
            let w = walk & 63;
            if ac.out_pat[w] >= 0 { return true; }
            walk = ac.out_link[w];
        }
    }
    return false;
}

inline fn find_first(ac: const Automaton&, haystack: const u8[:], hit: AcHit&) -> i64 {
    hit = AcHit { .. };
    if !ac.compiled { return 2; }
    var st: i64 = 0;
    for i in haystack.len {
        st = text_ac_core::step_state(st, haystack[i], ac.fail, ac.e_from, ac.e_ch, ac.e_to, ac.edge_count);
        var walk = st;
        while walk != 0 {
            let w = walk & 63;
            let pid = ac.out_pat[w];
            if pid >= 0 {
                hit = AcHit { end_pos: i + 1, pattern_id: pid };
                return 0;
            }
            walk = ac.out_link[w];
        }
    }
    return 1;
}

inline fn count_matches(ac: const Automaton&, haystack: const u8[:], total: i64&) -> i64 {
    total = 0;
    if !ac.compiled { return 2; }
    var st: i64 = 0;
    for i in haystack.len {
        st = text_ac_core::step_state(st, haystack[i], ac.fail, ac.e_from, ac.e_ch, ac.e_to, ac.edge_count);
        var walk = st;
        while walk != 0 {
            let w = walk & 63;
            if ac.out_pat[w] >= 0 { total += 1; }
            walk = ac.out_link[w];
        }
    }
    return 0;
}
