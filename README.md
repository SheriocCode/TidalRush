# 潮汐快线 · Tidal Rush

在跨海桥上漂移，沿护栏磨轨，再从断桥上飞出去。潮汐快线是一款用 **Godot 4.6.1** 开发的横屏列车动作游戏，支持桌面键盘和 Android 双指触控。

[![同一座跨海桥的晴空、雨后、夕照和夜景](docs/media/four-skies.png)](https://github.com/SheriocCode/TidalRush/releases/tag/media-first-bend)

**[下载 Android ARM64 测试版](https://github.com/SheriocCode/TidalRush-Releases/releases/latest/download/TidalRush.apk)** · [实机宣传片（35 秒 / 30 秒）](https://github.com/SheriocCode/TidalRush/releases/tag/media-first-bend) · [驾驶指南](docs/handling.md) · [版本记录](docs/changelog.md)

## 第一弯：把电车当滑板开

![带触控界面的实机回放：海湾漂移、护栏磨轨、空中穿环和断桥起跳](docs/media/gameplay.png)

**漂移出弯 → 跳上护栏 → 弹射穿环。** 在护栏上稳住平衡针，卡准轨尾松开跳跃，就能借力飞出去。腾空后从 JUMP 向左上划做后翻，向右上划让车尾朝前，再接一次就能转回来。

第一次玩？选「分段练习 → 漂移接磨轨」。进弯按住 DRIFT，指针进入青色区域时松开。桌面版用方向键控制横向、Shift 漂移、空格跳跃。

## 环绕看车：夕照下的跨海桥

![同一辆红黄电车在吊桥上的四个环绕视角：前斜、侧上方、正后方和另一侧](docs/media/orbit.png)

这组图用展示相机绕着同一时刻的列车拍摄。页首则是同一座桥的四种天色：晴空、雨后、夕照和霓虹夜景。选择「环线流转」，沿途就能从白天开到夜里，再迎着晨光回站。

**10.368 公里的山海环线藏着多条支路。** 在风车岭，贴着右轨起跳能钻进风切空廊；到了货港，登上左侧高架，完成空中特技并落稳，再向右跳就能转入极光线。想换一片风景，也可以从[世界铁路的九张独立地图](docs/expedition.md)里选三站，串成一趟特急。

## 灾变列车：同一座桥，晚几秒就得换条路

![灾变实机场景，左上起依次为风暴中的跨海桥、熔岩峡谷、雪崩和午夜追逐](docs/media/disasters.png)

- **海上风暴** · 抢上高架避浪，或留在海面线飞越断口。高架也会塌，只是稍晚几秒。
- **熔岩列车** · 岩层抬升，熔岩横断三轨。起跳既能跨过裂口，也能给列车散热。
- **雪崩逃亡** · 雪流从身后追来，陷入深雪会掉速。穿旗、飞越断桥能拉开距离。
- **午夜追逐** · 街灯逐段熄灭，电塔倒向街道。绕过塔尖，或从右轨抢上高架。

接近现场后，灾变就开始计时。早到几秒还能走的路，晚到时可能已经被浪淹没。[查看四关逃生策略 →](docs/handling.md#动态灾变列车)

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
