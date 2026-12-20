# k-format-quoted

K0349 · 邮件可打印编码 · **v0.2.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

按 https://www.rfc-editor.org/rfc/rfc2045 的 Quoted-Printable 主体编码规则，支持软折行、十六进制转义和二进制模式。文本模式按原字节保留 CR、LF、CRLF。严格选项检查 76 列、尾随空白及非法字节，诊断一基行列。兼容小写十六进制，不处理 MIME 头部 Q 编码。

## 架构与安装

公开接口与实现位于 [`format_quoted.k`](format_quoted.k)。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import format_quoted;`：

```sh
k add kense-labs/k-format-quoted --version "^0.2.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](format_quoted.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：七种原文和固定编码、三种行尾、软硬换行与五种后缀，检查规范结果、非法转义定位及失败保留。另测 UTF-8、空行、超长行、尾空格和全部 256 个字节的编码往返。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
