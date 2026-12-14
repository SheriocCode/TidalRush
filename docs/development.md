# 开发指南

[仓库首页](../README.md) · [版本记录](changelog.md) · [发布手册](releases.md)

## 模块索引

[主场景](../scenes/Main.tscn) 的根节点运行 [game.gd](../src/gameplay/game.gd)。先从 `begin_stage()` 看一局如何初始化，再看 `_physics_process()` 如何处理驾驶与判定，最后看 `update_view()` 如何把状态投射到场景。距离用米，速度用米/秒；`lane` 为目标车道（−1、0、1），`side` 为实际横向偏移。

| 任务 | 主要文件（相对 `src/`） | 联动检查 |
| --- | --- | --- |
| 开局、暂停、重试、结算 | `gameplay/game.gd` | `State`、`persist()`、`tests/flow.gd` |
| 触控与驾驶 | `gameplay/game.gd`、`riding.gd`、`flight.gd`、`style_meter.gd` | `ui/hud.gd` 热区、双指、落地接跳 |
| 车型和车身 | `gameplay/fleet.gd`、`visuals/train.gd` | 技能触发、车库预览、音效 |
| 世界铁路、远征 | `gameplay/railway.gd`、`expedition.gd`、`contract.gd` | [站序、卡池与持久化](expedition.md)、换乘与重试 |
| 灾变 | `gameplay/disaster.gd`、`visuals/disaster_view.gd`、`world/falling_landmarks.gd` | 预警、接触判定、破坏位置、暂停和重置 |
| 镜头、天气、海面 | `visuals/chase.gd`、`weather.gd`、`sky.gd`；着色器在 `assets/shaders/` | 昼夜、减弱动效、省电模式和远景可读性 |
| 声音与更新 | `audio/train_audio.gd`、`services/updates.gd` | 静音与暂停、离线启动和更新重试 |

存档为 `user://record.cfg`。`best14`、`tour3`、`express_best` 和 `destinations` 分别记录环线、远征、灾变与到站印章。调整计分或站点 ID 时检查旧存档。测试用 [fixture.gd](../tests/fixture.gd) 覆写 `persist()`，避免改写玩家成绩。

## 改地图：先确定使用哪条生成路径

`game.gd` 的 `select_course(key)` 切换地图。[track.gd](../src/world/track.gd) 提供轨道采样；地图键 `key` 与支线编号 `route` 是两个不同概念，`route == 0` 表示当前地图的主线。

- **环线与分段练习（key = 0）**：[shio_bay.gd](../src/world/shio_bay.gd) 定义里程、弯道、平台和分岔；`coast.gd` 生成几何。全长 10,368 米，每段 48 米，共 216 段。`tools/bake.gd` 按 `GROUP_SIZE` 合批，编号取自 `Track.BRANCH_BASE` 和 `Track.WORLD_BASE`。
- **世界铁路（正键）与灾变（负键）**：[atlas.gd](../src/world/atlas.gd) 定义独立线形与支线，[station_course.gd](../src/world/station_course.gd) 运行时生成场景。改这里无需烘焙环线。内部沿用绝对里程，显示本站距离时减去 `departure()`。一起核对 `arrival()`、分岔提示、暂停图和重试出生点。
- **灾变时序**：判定和画面共用 `disaster.gd` 的时钟与触发记录。改变断桥等结构时同步检查实体位置、阴影和通行窗口。用不同速度通过同一位置，再检查暂停和重新发车。

### 环线烘焙

环线几何或缓存布局改变时更新 `Track.CACHE_VERSION`。缓存首项名称不匹配会回退到程序生成。先导入项目，再在根目录运行以下命令（`godot` 代表 4.6.1 控制台程序）：

```sh
godot -- uncached
godot --headless -s tools/bake.gd
godot --headless -s tests/run_lap.gd --quit-after 4
```

关闭第一条命令打开的游戏后再烘焙。确认 `BAKE 0`，按 F5 复查，并将更新后的 `assets/world/bay.res` 与几何修改一起提交。完整检查和 CI 会先核对已有缓存的版本标记，再烘焙隔离副本。`-AtlasOnly` 允许在改图期间跳过版本核对。

### 离线地图

`./tools/check.ps1 -AtlasOnly` 生成 `dist/TidalRush-Atlas.html`。`tools/atlas.gd` 是开发网页导出器，与游戏中的 `src/world/atlas.gd` 职责不同。用 Chrome 或 Edge 打开 `devtools/index.html`，双击定位，按 Shift 加速飞行。标注按浏览器和文件路径保存，移动前先导出 JSON。动态材质、独立站点实景与驾驶判定在游戏内验收。

## 验证与产物

PowerShell 7 下运行 `./tools/check.ps1`。可用 `-Godot <路径>` 指定引擎。脚本从工作区生成源码快照，在 `.build/check-<GUID>/` 导入，检查无缓存整圈、烘焙、地图、启动、缓存整圈、触控、流程和更新。成功后自动清理临时副本；失败或指定 `-KeepWork` 时保留目录，按阶段查看 `*.out`。

| 改动 | 快速验证 |
| --- | --- |
| 车站、卡牌、灾变、存档 | `godot --headless -s tests/flow.gd --quit-after 6` |
| 操控、双指 | 分别运行 `godot --headless -s tests/handling.gd --quit-after 4` 和 `godot --headless -s tests/multitouch.gd --quit-after 4` |
| 着色器与画面 | `godot --rendering-method gl_compatibility -s tests/render.gd --quit-after 90`，设置 `RUSH_FRAMES` 为已有截图目录 |
| 镜头回放 | `godot --fixed-fps 60 -s tools/replay.gd -- inspect` 或 `godot -s tools/run_gallery.gd -- gallery` |
| 更新与发布 | `godot --headless -s tests/updates.gd --quit-after 6`、`./tests/publish.ps1` |

[CI](../.github/workflows/check.yml) 另有浏览器地图检查与软件 OpenGL 截图。触控手感、振动、帧率、发热和覆盖安装需 Android 真机验收。

## 文件放置

- **随源码维护**：`src/`、`scenes/`、`assets/`、`tests/`、`tools/`、`devtools/`、`docs/` 及根配置。移动资源时保留配套 `.uid`、`.import`；工具与文档的 `.gdignore` 也要保留。新增文件类型或顶层目录时检查 [打包白名单](../tools/check.ps1) 和导出过滤器。
- **本地生成**：`.godot/` 为导入缓存，`dist/` 放地图、源码包、预览及 `v<版本>/` 分发文件。`releases/` 为早期本地归档。`zj_user_real_test/` 放真机反馈，不进源码包。
- **本机工具**：`.build/` 还存放引擎、Android 模板和原始签名密钥，不能整体清空。签名密钥单独备份。
