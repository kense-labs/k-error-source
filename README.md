# k-error-source

K0069 · 源码片段提示 · **v0.2.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

沿原因链选择最近的同名文件位置，返回上下文原文字节范围、光标与根因索引。支持 CR、LF、CRLF，一基字节列或零表示未知，半径 0–1000 行。拒绝落在 UTF-8 续字节上的光标。由调用者提供源码，不做文件访问、完整编码校验或终端列宽转换。

## 架构与安装

公开接口与实现位于 [`error_source.k`](error_source.k)。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import error_source;`：

```sh
k add kense-labs/k-error-source --version "^0.2.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](error_source.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：四行固定文本含空行，行号和列号分别 0–5，半径 0–3，以手工行界和逐行筛选核对范围、光标及错误隔离。端到端另测三层链、汉字、混合换行、位置缺失和重放。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
