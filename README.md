# k-format-quoted

K0349 · 邮件可打印编码 · **实验性实现** · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

按 https://www.rfc-editor.org/rfc/rfc2045 的 Quoted-Printable 主体编码规则，支持软折行、十六进制转义和二进制模式。文本模式按原字节保留 CR、LF、CRLF。严格选项检查 76 列、尾随空白及非法字节，诊断一基行列。兼容小写十六进制，不处理 MIME 头部 Q 编码。

## 使用与验证

在消费项目运行 `k add kense-labs/k-format-quoted` 和 `k lock`，然后在源码中使用 `import format_quoted;`。

[实现](format_quoted.k) · [端到端示例](tests/e2e.k) · [验证记录与反例](verification/README.md)

~~~sh
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
~~~

七种原文和固定编码、三种行尾、软硬换行与五种后缀，检查规范结果、非法转义定位及失败保留。另测 UTF-8、空行、超长行、尾空格和全部 256 个字节的编码往返。

[设计](DESIGN.md)、[接口草案](API.md)和[验收规划](ACCEPTANCE.md)保留立项时的约定。已验证边界以当前证据为准。
