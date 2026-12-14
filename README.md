# 潮汐快线 · Tidal Rush

在跨海桥上漂移，沿护栏磨轨，再从断桥上飞出去。潮汐快线是一款用 **Godot 4.6.1** 开发的横屏列车动作游戏，支持桌面键盘和 Android 双指触控。

[![同一座跨海桥的晴空、雨后、夕照和夜景](docs/media/four-skies.png)](https://github.com/SheriocCode/TidalRush/releases/tag/media-first-bend)

**[下载 Android ARM64 测试版](https://github.com/SheriocCode/TidalRush-Releases/releases/latest/download/TidalRush.apk)** · [实机宣传片（35 秒 / 30 秒）](https://github.com/SheriocCode/TidalRush/releases/tag/media-first-bend) · [驾驶指南](docs/handling.md) · [版本记录](docs/changelog.md)

第一次玩？选择「分段练习 → 漂移接磨轨」，在第一个弯道按住 DRIFT，指针进入青色区域时松开。桌面版用方向键控制横向、Shift 漂移、空格跳跃。

## 从哪里开始

| 想做什么 | 入口 |
| --- | --- |
| 体验完整路线 | 山海环线全长 10.368 公里，沿途可收集八枚旅印 |
| 直达九站或规划三站行程 | [世界铁路与特急远征](docs/expedition.md) |
| 挑战四张灾变地图 | 灾变列车 → 单站练习或最终特急；[逃生策略](docs/handling.md#动态灾变列车) |
| 改代码、地图或美术 | [模块索引、烘焙和测试](docs/development.md) |
| 打包、签名、发布或重试 | [Android 发布手册](docs/releases.md) |
| 查看宣传片、封面和实机截图 | [影音归档](docs/media/README.md) |

## 本地运行

用 Godot 4.6.1 导入根目录的 `project.godot`，等待导入完成后按 **F5**。主场景是 [scenes/Main.tscn](scenes/Main.tscn)。

在仓库根目录运行 PowerShell 7。若 `godot` 不在 PATH 中，可将 `$env:GODOT` 指向 Godot 控制台可执行文件。

```powershell
./tools/check.ps1             # 隔离回归，生成源码包和开发地图
./tools/check.ps1 -AtlasOnly  # 只刷新开发地图
./tests/publish.ps1           # 离线模拟发布
```

Windows 下也可双击 `devtools/Refresh.cmd` 刷新地图。打开 `devtools/index.html` 查看线路和资源，标注请定期导出为 JSON。

`main` 包含开发中的调整。已发布 APK 和应用内更新清单由独立的 [TidalRush-Releases](https://github.com/SheriocCode/TidalRush-Releases/releases) 分发。
