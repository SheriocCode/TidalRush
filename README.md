# 潮汐快线 · Tidal Rush

Godot 4.6.1 · Android ARM64 · 横屏 · 玩法基线 1.4

用 Godot 导入根目录的 `project.godot`，等待资源导入完成后按 F5。入口为 `scenes/Main.tscn`。开始练习可选「漂移接磨轨」。操作和调校依据见[驾驶指南](docs/handling.md)。

## 开发入口

| 要改什么 | 从这里开始 | 一起检查 |
| --- | --- | --- |
| 开局、练习、暂停、结算、存档 | [game.gd](src/gameplay/game.gd) | State 枚举、begin_stage、persist |
| 触摸和键盘 | [game.gd](src/gameplay/game.gd) 的 _input、press、release | HUD 热区、双指回归 |
| 漂移、重心、转体、滑行 | [riding.gd](src/gameplay/riding.gd) | 左右弯、连续磨轨、离轨后落地 |
| 路线、平台、坐标 | [track.gd](src/world/track.gd) | game.gd 的 junctions 和 route_hint、riding.gd 的 CORNERS |
| 桥梁、城市、轨道网格 | [coast.gd](src/world/coast.gd) | 重新烘焙 bay.res |
| 车体和轮组 | [train.gd](src/visuals/train.gd) | [网格构造工具](src/visuals/mesh_builder.gd) |
| HUD、标题、暂停页 | [hud.gd](src/ui/hud.gd) | assets/ui 下的贴图和图标 |
| 天空和海面 | [sky.gd](src/visuals/sky.gd)、[water.gdshader](assets/shaders/water.gdshader) | assets/world 下的全景图 |
| 音乐和驾驶音效 | [train_audio.gd](src/audio/train_audio.gd) | 暂停、恢复、静音 |

## 日常验证

在工程根目录打开 PowerShell 7。已有本机工具的工作区可直接运行第一条。新电脑使用第二条指定 Godot 控制台程序，也可以设置 GODOT 环境变量。

~~~powershell
./tools/check.ps1
./tools/check.ps1 -Godot 'E:\develop\Godot_v4.6.1\Godot_v4.6.1-stable_win64_console.exe'
~~~

脚本生成源码快照，在独立目录中导入、启动、跑整圈和双指测试，再重新烘焙并跑第二次整圈。全部通过后，源码包写入 `dist/TidalRush-Source.zip`。脚本不会替换工作区的地图缓存。日志保存在本次检查输出的目录中。

配置好 Android SDK、JDK、调试签名和 Godot 导出模板后，运行 `./tools/check.ps1 -Android`，额外生成 `dist/TidalRush-debug.apk`。当前开发机可用 `./tools/check.ps1 -Android -LocalTemplate`，依赖本机已有的调试模板和签名工具。该模式只修改临时副本里的导出预设。

更多内容见[开发与发布说明](docs/development.md)。
