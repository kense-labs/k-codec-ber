# 有限域契约验证

- 实现提交 `258a529f8c668308e52feb23f57e17579dc28210`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为ASN.1 BER 基本编码解码器，同时支持定长编码与构造类型的不定长 0x80..0x00 0x00 (EOC) 编码，拒绝原始类型使用不定长。
- [独立判据及枚举](model.k) 生成 25 个观察值，期望为真的有 16 个，为假的有 9 个。
- 输入边界为覆盖构造/原始位、定长/不定长、EOC 终止符缺失与截断载荷共 32 组样本。
- 契约文件 SHA-256 为 `26d44d75126a27015e39f82d4cf0fbffc4ab2fd2c15563e1be3c1a15ef5953f8`。

## 结果

```text
states: 49 generated, 25 distinct, 0 left on queue, depth 2
actions (times enabled): Done=24 Evaluate=24
VERDICT: PASS
states: 51 generated, 26 distinct, 0 left on queue, depth 2
actions (times enabled): Done=25 Evaluate=25
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `if !constructed {` 改为 `if !constructed && false {` 后，第 9 号观察值出现反例。预期 0，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
