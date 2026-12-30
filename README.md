# 浅葱 · 学习记录

iPhone 学习计时器，支持 iOS 17 及以上版本。点击「开始学习」从零计时，再点同一个按钮「结束并保存」。历史记录按日期排列，显示结束时间、学习时长和当天合计。

计时起点和记录保存在设备上。切换应用或锁屏后，计时继续。再次开始时从零计时。

曲线显示最近七个自然日的学习总时长，点按或滑动查看每一天。每条记录按结束日期归入当天，未记录的日期为零。界面支持 51 个语言与地区版本。

在 Mac 上用 Xcode 16 或更新版本打开 `Asagi.xcodeproj`，选择 iPhone 模拟器，按 ⌘R。

```sh
swiftc App/TimerEngine.swift Tests/main.swift -o /tmp/asagi-tests
/tmp/asagi-tests
```
