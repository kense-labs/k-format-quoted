# 有限域契约验证

- 实现提交 `0709bd99e36355a65cef4ca62fe02430897bc135`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为按 https://www.rfc-editor.org/rfc/rfc2045 的 Quoted-Printable 主体编码规则，支持软折行、十六进制转义和二进制模式。文本模式按原字节保留 CR、LF、CRLF。严格选项检查 76 列、尾随空白及非法字节，诊断一基行列。兼容小写十六进制，不处理 MIME 头部 Q 编码。
- [独立判据及枚举](model.k) 生成 211 个观察值，期望为真的有 85 个，为假的有 126 个。
- 输入边界为七种原文和固定编码、三种行尾、软硬换行与五种后缀，检查规范结果、非法转义定位及失败保留。另测 UTF-8、空行、超长行、尾空格和全部 256 个字节的编码往返。
- 契约文件 SHA-256 为 `fe7550a13466534acb00cbc6d66423bf2c954544f12c62f5e0a31df1726ed93f`。

## 结果

```text
states: 421 generated, 211 distinct, 0 left on queue, depth 2
actions (times enabled): Done=210 Evaluate=210
VERDICT: PASS
states: 423 generated, 212 distinct, 0 left on queue, depth 2
actions (times enabled): Done=211 Evaluate=211
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `if !soft { out.append(src[end..p]); }` 改为 `if soft { out.append(src[end..p]); }` 后，第 0 号观察值出现反例。预期 1，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
