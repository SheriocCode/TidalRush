# 开发与发布

## 数据流

Main.tscn 的根节点挂载 game.gd。节点维护本局状态，接收输入并推进物理帧。riding.gd 处理漂移、平衡与特技，game.gd 负责切轨、落点、分支与得分。HUD 读取状态绘制按钮和提示，音频节点接收速度和接触状态。现有存档位置为 user://record.cfg，1.4 的最高分字段为 best14。

距离单位为米，内部速度单位为米每秒。线路编号 0 为环线，1 为跨海线，2 和 3 为空轨，4 为温泉出口。横向 lane 为 -1、0、1，side 为实际偏移米数。开放平台上 side 可以连续变化。修改线路时同时检查轨迹、换线判定、漂移点、练习范围和 HUD 提示。

## 地图资源

轨迹计算在 src/world/track.gd，几何生成在 src/world/coast.gd。assets/world/bay.res 是提交到工程的预烘焙网格，首项名称和 Track.CACHE_VERSION 一致时直接读取，版本不符时走程序生成路径。改动分块几何时更新版本标记。打包脚本在隔离目录重新烘焙，导出已通过测试的缓存。单独改车体、界面或音频不需要烘焙。修改轨迹或场景几何后，在 Godot 完成首次导入后运行以下命令。godot 表示本机的 Godot 4.6.1 控制台程序。

~~~sh
godot -- uncached
godot --headless -s tools/bake.gd
godot --headless -s tests/run_lap.gd --quit-after 4
~~~

第一条先预览程序生成的场景，关闭游戏后再执行后面两条。第二条覆盖工作区的 bay.res。确认 BAKE 0 后，再用 F5 检查缓存版。主线每段 48 米，共 45 段，MeshLibrary 的主线编号为 1 到 45，支线编号从 61 开始。

## 回归与回放

测试使用 tests/fixture.gd 派生的游戏节点，覆写 persist 防止写玩家成绩。tools 和 tests 目录带 .gdignore，按路径单独启动。主场景可用 F5 正常游玩。

~~~sh
godot --headless -s tests/run_lap.gd --quit-after 4
godot --headless -s tests/handling.gd --quit-after 4
godot --headless -s tests/multitouch.gd --quit-after 4
godot --fixed-fps 60 -s tools/replay.gd -- inspect
godot -s tools/run_gallery.gd -- gallery
~~~

回放会在本机生成关键帧，用于比较镜头、模型和界面。回放在 575 米跳转到 320 米以展示主线平台。旧版内置的 smoke 已迁到 tests/run_lap.gd，截图入口支持 gallery、shots、demo。命令行模拟不能替代安卓触控、振动、发热与帧率实测。

## 文件管理

- src、scenes、assets、tests、tools、docs 和根目录配置共同构成源码包。移动脚本时保留同名 .uid，移动贴图时保留 .import，在 Godot 内移动可减少引用失效。
- dist 放最新构建，下一次成功检查会更新同名文件。releases 按版本保留已交付的文件。历史版本只存放在开发工作区，源码包仅保留目录占位。
- 本机构建目录包含编辑器、缓存、旧工具和调试密钥，保留在本机，不随源码分发。请单独备份签名密钥。缺少原签名将不能覆盖安装已有包。
- 新增资源格式时同步更新 tools/check.ps1 的打包格式白名单。发布前确认 export_presets.cfg 中的版本名、递增的版本号、包名和签名，分发包需另行配置正式签名。

