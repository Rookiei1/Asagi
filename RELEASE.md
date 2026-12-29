# 浅葱 · TestFlight

iPhone 应用 Asagi，版本 1.0.0，Bundle ID `com.rookiei1.asagi`，团队 `NGV55K28X8`。应用只在设备上记录学习时间，未使用自定义加密或额外签名能力。

[发布工作流](https://github.com/Rookiei1/Asagi/actions/workflows/testflight.yml)使用 main 分支的手动入口。先确认 Apple Developer 的 App ID 和 App Store Connect 应用记录，检查 GitHub Actions 账单状态。首次使用需要验证私有签名存储中的分发证书 WUS3HDT696 和配对私钥。

Asagi 的 Actions Secrets 使用 `ASC_KEY_ID`、`ASC_ISSUER_ID`、`ASC_PRIVATE_KEY`（完整 PEM）、`MATCH_PASSWORD_NEXT`（映射到 MATCH_PASSWORD）和 `ASAGI_SIGNING_READ_KEY`。签名资料保存在私有仓库 Rookiei1/RebootWatch 的 signing-asagi 分支。首次准备描述文件时使用临时写入密钥 `ASAGI_SIGNING_WRITE_KEY`。

1. diagnose 检查源码、注册信息和配置。
2. bootstrap 在已有签名资料上准备首次描述文件。使用此操作前先核对授权和证书。
3. release 只读安装签名资料，计算构建号，验证归档和 IPA，上传到 TestFlight，等待 Apple 处理。

[公开仓库的源码构建](https://github.com/Rookiei1/Asagi/actions/runs/52586114318)。
