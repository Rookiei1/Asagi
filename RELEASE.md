# 浅葱 · TestFlight

构建 2（1.0.0，提交 `ea6ddaf`）新增七天学习曲线和 51 个语言与地区版本。Apple 已处理完成，构建已加入 `Asagi Internal`，状态为 IN_BETA_TESTING。[上传记录](https://github.com/Rookiei1/C:/Users/86195/Documents/ChatGPT/电脑软件/Asagi/actions/runs/52846076864) · [源码验证](https://github.com/Rookiei1/C:/Users/86195/Documents/ChatGPT/电脑软件/Asagi/actions/runs/52845573588)

iPhone 应用 Asagi，版本 1.0.0，Bundle ID `com.rookiei1.asagi`，团队 `NGV55K28X8`。应用只在设备上记录学习时间，未使用自定义加密或额外签名能力。

[发布工作流](https://github.com/Rookiei1/Asagi/actions/workflows/testflight.yml)使用 main 分支的手动入口。先确认 Apple Developer 的 App ID 和 App Store Connect 应用记录，检查 GitHub Actions 账单状态。首次使用需要验证私有签名存储中的分发证书 WUS3HDT696 和配对私钥。

Asagi 的 Actions Secrets 使用 `ASC_KEY_ID`、`ASC_ISSUER_ID`、`ASC_PRIVATE_KEY`（完整 PEM）、`MATCH_PASSWORD_NEXT`（映射到 MATCH_PASSWORD）和 `ASAGI_SIGNING_READ_KEY`。签名资料保存在私有仓库 Rookiei1/RebootWatch 的 signing-asagi 分支。首次准备描述文件时使用临时写入密钥 `ASAGI_SIGNING_WRITE_KEY`。

1. diagnose 检查源码、注册信息和配置。
2. bootstrap 在已有签名资料上准备首次描述文件。使用此操作前先核对授权和证书。
3. release 只读安装签名资料，计算构建号，验证归档和 IPA，上传到 TestFlight，等待 Apple 处理。

首次发布使用提交 `c36d927`，版本 1.0.0，构建号 1。Apple 已完成处理，状态为 VALID，内部测试状态为 READY_FOR_BETA_TESTING。首次核验时还没有测试组，外部测试尚未提交审核。临时写入密钥已撤销。后续在 [TestFlight 工作流](https://github.com/Rookiei1/Asagi/actions/workflows/testflight.yml) 选择 Run workflow，分支 main，模式 release。

- [计时测试、编译与模拟器截图](https://github.com/Rookiei1/Asagi/actions/runs/52588419112)
- [证书与私钥检查](https://github.com/Rookiei1/Asagi/actions/runs/52588464678)
- [首次描述文件准备](https://github.com/Rookiei1/Asagi/actions/runs/52589131278)
- [上传记录](https://github.com/Rookiei1/Asagi/actions/runs/52717288965) · [Apple 处理和测试组状态](https://appstoreconnect.apple.com/apps/6853764265/testflight/ios)
