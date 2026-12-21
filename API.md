# format_quoted API

Import as `format_quoted`.

```k
fn quoted_diagnostic(rc: i64) -> const u8[:]
fn encode_printable(src: const u8[:], text: bool, out: u8[>..]&)
fn decode_printable(src: const u8[:], strict: bool, out: u8[>..]&, line: i64&, col: i64&) -> i64
fn is_valid_printable(src: const u8[:], strict: bool) -> bool
fn encode_q_header(src: const u8[:], out: u8[>..]&)
fn decode_q_header(src: const u8[:], out: u8[>..]&) -> bool
```
