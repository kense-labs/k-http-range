# k-http-range

K0429 · 区间请求 · **v0.2.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

将 bytes 区间列表转换为半开区间，保留顺序，支持尾部、开放上界和裁剪。最多 16 段，数值限非负 i64，语法错误及全部不可满足时保持旧结果。支持受预算约束的 multipart/byteranges 正文，不自动合并重叠段或发送网络请求。

## 架构与安装

公开接口与实现位于 [`http_range.k`](http_range.k)。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import http_range;`：

```sh
k add kense-labs/k-http-range --version "^0.2.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](http_range.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：长度 0–7、起点或尾长 0–8、端点 0–8 加两种开放形式，按逐字节集合独立判断结果。另测空正文、多段、损坏尾段、控制字符、整数溢出及输出预算。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
