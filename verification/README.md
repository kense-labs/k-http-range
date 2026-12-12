# 有限域契约验证

- 实现提交 `b64f0262a1d069f047d09caff6eba4b534f8ee81`，工具 `k v0.4.1-65-gaa152f5 (runtime ad0b647c1a57)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为将 bytes 区间列表转换为半开区间，保留顺序，支持尾部、开放上界和裁剪。最多 16 段，数值限非负 i64，语法错误及全部不可满足时保持旧结果。支持受预算约束的 multipart/byteranges 正文，不自动合并重叠段或发送网络请求。
- [独立判据及枚举](model.k) 生成 792 个观察值，期望为真的有 280 个，为假的有 512 个。
- 输入边界为长度 0–7、起点或尾长 0–8、端点 0–8 加两种开放形式，按逐字节集合独立判断结果。另测空正文、多段、损坏尾段、控制字符、整数溢出及输出预算。
- 契约文件 SHA-256 为 `e1dd596cec9ce927c5422cfc5e8679c7c3d37beb50c466a0f7b31d42d8402c36`。

## 结果

```text
states: 1583 generated, 792 distinct, 0 left on queue, depth 2
actions (times enabled): Done=791 Evaluate=791
VERDICT: PASS
states: 1585 generated, 793 distinct, 0 left on queue, depth 2
actions (times enabled): Done=792 Evaluate=792
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `stop = last + 1` 改为 `stop = last` 后，第 99 号观察值出现反例。预期 1，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
