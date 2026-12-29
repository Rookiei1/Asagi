# 浅葱 · 学习记录

iPhone 学习计时器，支持 iOS 17 及以上版本。点击「开始学习」从零计时，再点同一个按钮「结束并保存」。历史记录按日期排列，显示结束时间、学习时长和当天合计。

计时起点和记录保存在设备上。切换应用或锁屏后，计时继续。再次开始时从零计时。

在 Mac 上用 Xcode 16 或更新版本打开 `Asagi.xcodeproj`，选择 iPhone 模拟器，按 ⌘R。

```sh
swiftc App/TimerEngine.swift Tests/main.swift -o /tmp/asagi-tests
/tmp/asagi-tests
```
