# k-error-source

K0069 · 源码片段提示 · **实验性实现** · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

沿原因链选择最近的同名文件位置，返回上下文原文字节范围、光标与根因索引。支持 CR、LF、CRLF，一基字节列或零表示未知，半径 0–1000 行。拒绝落在 UTF-8 续字节上的光标。由调用者提供源码，不做文件访问、完整编码校验或终端列宽转换。

## 使用与验证

在消费项目运行 `k add kense-labs/k-error-source` 和 `k lock`，然后在源码中使用 `import error_source;`。

[实现](error_source.k) · [端到端示例](tests/e2e.k) · [验证记录与反例](verification/README.md)

~~~sh
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
~~~

四行固定文本含空行，行号和列号分别 0–5，半径 0–3，以手工行界和逐行筛选核对范围、光标及错误隔离。端到端另测三层链、汉字、混合换行、位置缺失和重放。

[设计](DESIGN.md)、[接口草案](API.md)和[验收规划](ACCEPTANCE.md)保留立项时的约定。已验证边界以当前证据为准。
