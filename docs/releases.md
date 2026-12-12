# Android 测试版发布

源码保留在私有的 SheriocCode/TidalRush。公开仓库 SheriocCode/TidalRush-Releases 只接收 APK 和版本清单。应用不会读取 GitHub 凭据。1.4 无更新入口，需手动装一次 1.5。当前使用原调试证书，适合测试分发。不要将签名文件上传到仓库。

## 发布步骤

在原开发机的 PowerShell 7 中从项目根目录执行。先确认本地有 Godot、Android 模板、本地调试签名工具和 1.4 的原始密钥。GitHub CLI 账号须为 SheriocCode。

~~~powershell
# 本地打包与回归，不联网发布
./tools/release.ps1

# 重新构建并发布；首次运行会创建公开的二进制仓库
./tools/release.ps1 -Publish

# 如果仅上传失败，复核同版本清单、哈希和签名后重试
./tools/release.ps1 -Publish -ReuseBuild
~~~

发布时以 project.godot 中的 config/version 和 config/build_code 为准，并检查 export_presets.cfg 的 version/name、version/code、包名和网络权限。下次发布例如 1.7 时将两处版本改为 1.7，两个版本号改为 8。不要复用已发布的标签。使用 gh release create 前会核对签名指纹。构建脚本不推送源码。发布失败时先检查 GitHub 的草稿和附件，避免重复发布。

## 更新流程

- Android 启动后异步请求 https://github.com/SheriocCode/TidalRush-Releases/releases/latest/download/update.json 。桌面版只在手动点击时检查。离线可以继续游戏。
- 只在包名匹配、版本格式有效且 code 较大时提示下载。下载目标由固定仓库、已校验的版本标签和 TidalRush.apk 组成。清单里的 SHA256 供人工核对，客户端没有自动校验文件哈希。
- 点击后 Android 10 及以上优先调用 DownloadManager，将文件保存到下载目录。通知栏查看进度，点击下载结果确认安装。若系统下载器不可用或下载失败，可再次点击使用浏览器。系统可能要求允许该来源安装。应用不会自动安装。
- 验证时先用 1.4 覆盖安装 1.5，检查存档、首页和网络失败重试。下次发布后用旧版点击下载，确认安装后进入首页不再提示同一版本。CI 无法模拟 Android Java 桥和系统安装。
