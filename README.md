# Creat1ne

Creat1ne 是仅面向 iOS 的 Flutter 实用工具项目，首要目标是为旧款设备提供系统识别、兼容性判断和只读诊断能力。

## 项目基线

- Flutter：3.24.5
- Dart：3.5.4
- 平台：仅 iOS
- 最低系统：iOS 12.0
- 重点验证版本：iOS 12、14、15、16.7
- 界面规范：Material Design 3
- 原生代码：Swift
- 原生通信：Flutter MethodChannel / EventChannel

## 开发原则

- 默认只读，修改系统状态的功能必须单独设计确认、验证和回滚流程。
- 公开漏洞按编号、设备芯片、系统构建版本和前置条件精确适配；禁止模糊匹配或宣称全设备可用。
- 使用协议要求设备归用户所有或已有明确书面授权；协议确认不能替代所有权或授权证明。
- 当前已登记 `palera1n`、`physpuppet`、`landa`、`smith`、`ClearSword`、`DarkSword`：`palera1n` 仅路由到外部主机；前三个 KFD 方法根据各自 CVE 修复边界路由，但执行仍受偏移和真机验证门禁；DarkSword 系根据 Apple 公告的修复分支判断，并在社区实现完成许可证确认、代码审计与真机复现前保持不可执行。
- Flutter 负责 Material Design 界面和通用业务逻辑，系统能力由 Swift 原生模块提供。
- 新依赖必须核对最低 iOS 版本、真机架构和越狱环境兼容性。
- 不生成 Android、Web 或桌面端实现。

## 常用检查

```bash
./tool/flutterw pub get
./tool/flutterw analyze
./tool/flutterw test
```

iOS 编译、签名与真机安装必须在装有 Xcode 的 macOS 环境中完成。

## 自动构建

GitHub Actions 会在 macOS 环境执行依赖安装、静态分析、测试和 `flutter build ios --release --no-codesign`，随后把 `Runner.app` 封装为未签名的 `Creat1ne-unsigned.ipa`，并同时生成 SHA-256 校验文件。未签名 IPA 仍需使用合法签名方式处理后才能安装到普通设备。
