# 浅葱 · Asagi

iPhone 番茄钟，使用 SwiftUI，支持 iOS 17 及以上版本。计时和专注记录保存在设备上，离线可用。

- 默认专注 25 分钟，短休息 5 分钟，每 4 轮长休息 15 分钟。点顶部阶段名称可以切换，点齿轮可以调整时长、间隔和每日目标。
- 开始后可暂停、继续、重置或跳过。仅完整结束的专注计入统计。添加标签后，记录会保存完成时的标签。
- 点左上角查看最近七天和历史记录。点柱形图筛选某天，再点一次恢复全部记录。左滑可以删除。
- 后台通知、自动开始休息、自动开始专注默认关闭。后台恢复时按截止时间校准，单次离开最多补记一个周期。需要后台提醒时，在设置中打开通知并授权。

## 运行

在 Mac 上安装 Xcode 和 XcodeGen，进入仓库目录，运行以下命令。打开工程后选择 iPhone 模拟器，按 ⌘R。真机运行需选择自己的开发团队并配置签名。

```sh
brew install xcodegen
xcodegen generate
open Asagi.xcodeproj
```

## 检查

```sh
swiftc App/TimerEngine.swift Tests/main.swift -o /tmp/asagi-tests
/tmp/asagi-tests
```

GitHub Actions 在 macOS 上执行计时测试、编译 iOS 应用并保存模拟器首页截图。
