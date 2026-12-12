# k-http-range

K0429 · 区间请求 · **实验性实现** · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

将 bytes 区间列表转换为半开区间，保留顺序，支持尾部、开放上界和裁剪。最多 16 段，数值限非负 i64，语法错误及全部不可满足时保持旧结果。支持受预算约束的 multipart/byteranges 正文，不自动合并重叠段或发送网络请求。

## 使用与验证

在消费项目运行 `k add kense-labs/k-http-range` 和 `k lock`，然后在源码中使用 `import http_range;`。

[实现](http_range.k) · [端到端示例](tests/e2e.k) · [验证记录与反例](verification/README.md)

~~~sh
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
~~~

长度 0–7、起点或尾长 0–8、端点 0–8 加两种开放形式，按逐字节集合独立判断结果。另测空正文、多段、损坏尾段、控制字符、整数溢出及输出预算。

[设计](DESIGN.md)、[接口草案](API.md)和[验收规划](ACCEPTANCE.md)保留立项时的约定。已验证边界以当前证据为准。
