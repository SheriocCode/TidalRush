# Android 测试版发布

[TidalRush](https://github.com/SheriocCode/TidalRush) 维护源码、开发文档和宣传片。独立的 [TidalRush-Releases](https://github.com/SheriocCode/TidalRush-Releases/releases) 只接收 `TidalRush.apk` 和 `update.json`，供游戏检查更新。当前沿用原调试证书，适合测试分发。签名文件只在本机保管并单独备份。

## 发布前

1. 检查公开仓库的最新标签和 `update.json`。同步修改 `project.godot` 的 `config/version`、`config/build_code` 和 `export_presets.cfg` 的 `version/name`、`version/code`。版本名使用新标签对应的数字，构建号严格递增。保留包名 `games.tidalrush.coast` 和网络权限。
2. 将[版本记录](changelog.md)中的待发布内容整理到「已发布」顶部。按 `### 版本号 标题`、空行、单行纯文本摘要的格式填写（版本号不带 v）。发布脚本读取对应版本的摘要并追加构建号与 SHA256。摘要会公开，内部开发笔记请另放。
3. 运行 `./tests/publish.ps1` 离线模拟首次发布、升级与篡改拒绝。检查回归和实机表现后再发布。

## 发布步骤

在项目根目录使用 PowerShell 7。常规调试包可用 `./tools/check.ps1 -Android` 生成，需配置 Android SDK、JDK 和 Godot 导出模板。发布脚本使用 `-Android -LocalTemplate`，依赖 `.build/android_debug.apk`、`.build/signer.jar` 和 `.build/editor_data/keystores/debug.keystore`。联网发布时 GitHub CLI 账号须为 SheriocCode。

~~~powershell
# 本地打包与回归，不联网发布
./tools/release.ps1

# 重新构建并发布；首次运行会创建公开的二进制仓库
./tools/release.ps1 -Publish

# 如果仅上传失败，复核同版本清单、哈希和签名后重试
./tools/release.ps1 -Publish -ReuseBuild
~~~

产物位于 `dist/v<版本>/`。脚本校验签名指纹、包名和版本，上传后核对附件。发布失败时先检查 GitHub 草稿、标签和附件；已发布的标签不能复用。`-ReuseBuild` 只用于同一份已校验产物。源码提交与推送独立进行。

## 更新流程

- Android 启动后异步请求 https://github.com/SheriocCode/TidalRush-Releases/releases/latest/download/update.json 。桌面版只在手动点击时检查。离线可以继续游戏。
- 只在包名匹配、版本格式有效且 code 较大时提示下载。下载目标由固定仓库、已校验的版本标签和 TidalRush.apk 组成。清单里的 SHA256 供人工核对，客户端没有自动校验文件哈希。
- 点击后 Android 10 及以上优先调用 DownloadManager，将文件保存到下载目录。通知栏查看进度，点击下载结果确认安装。若系统下载器不可用或下载失败，可再次点击使用浏览器。系统可能要求允许该来源安装。应用不会自动安装。
- 真机从上一公开版本检查更新并覆盖安装，确认存档、首页和网络失败重试正常，安装后不再提示同一版本。CI 无法模拟 Android Java 桥和系统安装。
