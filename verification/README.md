# 有限域契约验证

- 实现提交 `76763fdd2cca7087fd98b4228b962fc40d16ec0e`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为Aho-Corasick 多模式自动机，构造 Trie、BFS 失败指针与输出链，一次线性扫描报告所有重叠命中位置与模式编号。
- [独立判据及枚举](model.k) 生成 18 个观察值，期望为真的有 10 个，为假的有 8 个。
- 输入边界为在编译态与未编译态上运行多模式 {"he","she","his","hers"} 与多种输入串，校验编译前置守卫与全部重叠命中数。
- 契约文件 SHA-256 为 `dd4fe58914e387dbaf2efccee57d363acd3a1b7e407f0a84acfaf761089e8168`。

## 结果

```text
states: 35 generated, 18 distinct, 0 left on queue, depth 2
actions (times enabled): Done=17 Evaluate=17
VERDICT: PASS
states: 37 generated, 19 distinct, 0 left on queue, depth 2
actions (times enabled): Done=18 Evaluate=18
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `inline fn find_many(ac: Automaton, haystack: const u8[:], hits: AcHit[>..]&, total: i64&) -> i64 {
    total = 0;
    if !ac.compiled { return 2; }
    var st: i64 = 0;
    for i in haystack.len {` 改为 `inline fn find_many(ac: Automaton, haystack: const u8[:], hits: AcHit[>..]&, total: i64&) -> i64 {
    total = 0;
    if ac.compiled { return 2; }
    var st: i64 = 0;
    for i in haystack.len {` 后，第 0 号观察值出现反例。预期 0，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
