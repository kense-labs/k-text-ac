# k-text-ac

K0037 · 多模式匹配 · **v0.1.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

Aho-Corasick 多模式自动机，构造 Trie、BFS 失败指针与输出链，一次线性扫描报告所有重叠命中位置与模式编号。

## 架构与安装

根门面 [`text_ac.k`](text_ac.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import text_ac;`：

```sh
k add kense-labs/k-text-ac --version "^0.1.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](text_ac.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：在编译态与未编译态上运行多模式 {"he","she","his","hers"} 与多种输入串，校验编译前置守卫与全部重叠命中数。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
