# 浅葱 · TestFlight

iPhone 应用 Asagi，版本 1.0.0，Bundle ID `com.rookiei1.asagi`，团队 `NGV55K28X8`。应用只在设备上记录学习时间，未使用自定义加密或额外签名能力。

[发布工作流](https://github.com/Rookiei1/Asagi/actions/workflows/testflight.yml)使用 main 分支的手动入口。先确认 Apple Developer 的 App ID 和 App Store Connect 应用记录，检查 GitHub Actions 账单状态。首次使用需要验证私有签名存储中的分发证书 WUS3HDT696 和配对私钥。

在 Asagi 的 Actions Secrets 设置 `ASC_KEY_ID`、`ASC_ISSUER_ID`、`ASC_PRIVATE_KEY`（完整 PEM）、`MATCH_PASSWORD_NEXT`（映射到 MATCH_PASSWORD）和 `MATCH_GIT_BASIC_AUTHORIZATION`（授权给签名仓库的 Basic 认证值）。在 Actions Variables 配置 `MATCH_GIT_URL` 和 `MATCH_GIT_BRANCH`，指向已授权的私有签名仓库与签名分支。签名分支须先存在。

1. diagnose 检查源码、注册信息和配置。
2. bootstrap 在已有签名资料上准备首次描述文件。使用此操作前先核对授权和证书。
3. release 只读安装签名资料，计算构建号，验证归档和 IPA，上传到 TestFlight，等待 Apple 处理。

[最近的源码构建](https://github.com/Rookiei1/Asagi/actions/runs/52562305390)因 GitHub 账单限制未启动。上传和测试组状态待验证。
