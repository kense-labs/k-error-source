# 有限域契约验证

- 实现提交 `6a85f9b111dfb94d5c26afda5b5b9a664d3e7332`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为沿原因链选择最近的同名文件位置，返回上下文原文字节范围、光标与根因索引。支持 CR、LF、CRLF，一基字节列或零表示未知，半径 0–1000 行。拒绝落在 UTF-8 续字节上的光标。由调用者提供源码，不做文件访问、完整编码校验或终端列宽转换。
- [独立判据及枚举](model.k) 生成 145 个观察值，期望为真的有 57 个，为假的有 88 个。
- 输入边界为四行固定文本含空行，行号和列号分别 0–5，半径 0–3，以手工行界和逐行筛选核对范围、光标及错误隔离。端到端另测三层链、汉字、混合换行、位置缺失和重放。
- 契约文件 SHA-256 为 `3814b79e4b4f69a1e61e4dc9716d98f830380137d286ebf21debc84f93bbb715`。

## 结果

```text
states: 289 generated, 145 distinct, 0 left on queue, depth 2
actions (times enabled): Done=144 Evaluate=144
VERDICT: PASS
states: 291 generated, 146 distinct, 0 left on queue, depth 2
actions (times enabled): Done=145 Evaluate=145
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `if f.column > target_end - target_start + 1 { return 5; }` 改为 `if f.column >= target_end - target_start + 1 { return 5; }` 后，第 36 号观察值出现反例。预期 1，实际 0，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
