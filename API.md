# 多模式匹配接口草案

建议导入名为 `text_ac`。以下为讨论用伪签名，未承诺 K ABI。

```text
add_pattern(ac: Automaton&, pat: const u8[:], pat_id: i64&) -> i64
compile(ac: Automaton&) -> i64
find_many(ac: Automaton, haystack: const u8[:], hits: AcHit[>..]&, total: i64&) -> i64
contains_any(ac: const Automaton&, haystack: const u8[:]) -> bool
find_first(ac: const Automaton&, haystack: const u8[:], hit: AcHit&) -> i64
count_matches(ac: const Automaton&, haystack: const u8[:], total: i64&) -> i64
pattern_count(ac: const Automaton&) -> i64
reset_automaton(ac: Automaton&)
ac_diagnostic(rc: i64) -> const u8[:]
```

| 契约 | 含义 |
| --- | --- |
| 输入 | 文本与字符偏移，首个夹具使用「为多模式匹配构造最小有效文本与字符偏移，调用 find_many。对照组覆盖ASCII、汉字、组合音标与空串」 |
| 成功 | 返回文本结果与位置映射，可按[验收用例](ACCEPTANCE.md)复核 |
| 失败 | 保留错误分类和出错上下文。无效序列返回首个错误的字节位置 |
| 生命周期 | 调用方持有输入。跨调用保存的数据须显式复制或转移所有权 |
