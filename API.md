# 基本编码接口草案

建议导入名为 `codec_ber`。以下为讨论用伪签名，未承诺 K ABI。

```text
read_ber(buf: const u8[:], out: BerFrame&) -> i64
read_ber_at(buf: const u8[:], offset: i64, out: BerFrame&, next_off: i64&) -> i64
write_ber_definite(tag: u8, val: const u8[:], out: u8[>..]&) -> bool
write_ber_indefinite(tag: u8, val: const u8[:], out: u8[>..]&) -> bool
is_constructed_tag(tag: u8) -> bool
tag_class(tag: u8) -> u8
ber_diagnostic(rc: i64) -> const u8[:]
```

| 契约 | 含义 |
| --- | --- |
| 输入 | 模式与二进制片段，首个夹具使用「为基本编码构造最小有效模式与二进制片段，调用 read_ber。对照组覆盖空记录、未知字段和多字节整数」 |
| 成功 | 返回类型值与偏移，可按[验收用例](ACCEPTANCE.md)复核 |
| 失败 | 保留错误分类和出错上下文。截断输入不得越界读取 |
| 生命周期 | 调用方持有输入。跨调用保存的数据须显式复制或转移所有权 |
