# 潮汐快线 · Tidal Rush

Godot 4.6.1 · Android ARM64 · 横屏 · 玩法基线 1.13

用 Godot 导入根目录的 `project.godot`，等待资源导入完成后按 F5。入口为 `scenes/Main.tscn`。开始练习可选「漂移接磨轨」。操作和调校依据见[驾驶指南](docs/handling.md)。

## 1.13 山脊蹬墙

环线 2880 米，温泉可提前结束。分段练习第六项从 2080 米开始。中线踩坡顶箭头起跳上粉轨，或沿第一段左墙、第二段右墙跳起按住漂移。上下拨动对准绿色区，命中后从漂移键上划蹬墙。详见[驾驶指南](docs/handling.md)。

## 1.12 高架段实体双轨

在「高架特技」练习的 1120–1304 米区间，青轨沿海侧延伸，粉轨架在右墙外侧上方。两条轨道和墙面全程不透明。左线轻跳上青轨，中线蓄力上粉轨，右线贴墙。落点提示指向实际轨面，横移距离不足时不会瞬移上轨。

## 1.10 海风商店街

沿海楼房加入阳台、檐影和分色遮阳篷，列车增加雨刷、门框和 01 方向牌。赛道几何与沿线装饰一起烘焙，触控与计分沿用 1.9。工作区的旧缓存若与 Track.CACHE_VERSION 不匹配，F5 会直接生成地图。发布脚本自动在独立目录烘焙。

## 1.9 夏日海岸

按住跳跃键，0.10、0.35、0.60 秒各触发一次逐渐加长的振动。底部三格与振动同步，满蓄后不重复。暂停菜单的减弱晃动同时关闭振动。天空使用方向向量生成太阳、云团和山脊，标题展示实际列车与海湾。材质分色见 assets/shaders/paint.gdshaderinc。

完美出弯、轨尾弹射、满蓄起跳及撞击会触发拟声字与边缘闪光。撞击时仅定格画面约 34 毫秒，物理、触控、计时继续。减弱晃动会关闭定格、闪光、弹跳和速度线。GitHub Actions 的 godot-previews 保存 7 天，包含主菜单、海湾、出弯和蓄力的引擎渲染图（Linux OpenGL）。

## 1.8 连贯手势

按住 DRIFT，出弯时向上划起跳。保持同一根手指接触屏幕，继续上划翻身或横划滚转。起跳后直接松手只会跳跃。

练习「漂移接磨轨」中，左线起跳后看车顶上方的倒计时。黄条变青后，在接轨前 0.20 秒内横划特技键，实际落到管道或悬线时开始转体。没有接上轨道时不会补跳。转体后反向轻推摇杆恢复平衡。

## 1.7 镜头与触控

高速时镜头沿线路看向更远的弯心。进入 1120–1304 米的高架段，车后遮挡视线的轨道局部裁去。左下角在固定摇杆外按下可临时定位摇杆，原摇杆边缘仍能点按切轨。右手滑动从落指点起算。按住漂移后上划起跳，磨轨时横划跳跃键转体，空中上划特技键翻身。

## 1.6 轨尾弹射

选择「漂移接磨轨」。首弯按住 DRIFT，指针进入青色中心后松开。轻拨左轨，在上轨提示出现时轻跳。平衡条的白针表示重心，空心菱形表示按当前惯性将偏向的位置。用左手轻推反方向，回中前收力。

磨轨时在跳跃键横划转体。前一次转体最后 0.13 秒可以预输入下一次。接近轨尾时留出至少 0.18 秒保持居中。最后 0.48 秒内看到 LAUNCH，轻点跳跃或松开已按住的跳跃键，可获得额外速度和腾空高度。离开轨尾 0.10 秒内仍可补按。空中上划翻身，落地接 Manual。练习延长至 390 米，结算出弯偏差为负数表示提前。

发布与重试见[发布说明](docs/releases.md)。拖尾使用固定长度的世界坐标历史，省电和减震模式下关闭。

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

脚本生成源码快照，在独立目录中导入、跑程序生成地图的整圈测试，再烘焙新地图，检查启动、整圈和双指操作。全部通过后，源码包写入 `dist/TidalRush-Source.zip`。脚本不会替换工作区的地图缓存。日志保存在本次检查输出的目录中。

配置好 Android SDK、JDK、调试签名和 Godot 导出模板后，运行 `./tools/check.ps1 -Android`，额外生成 `dist/TidalRush-debug.apk`。当前开发机可用 `./tools/check.ps1 -Android -LocalTemplate`，依赖本机已有的调试模板和签名工具。该模式只修改临时副本里的导出预设。

更多内容见[开发与发布说明](docs/development.md)。
