#Requires -Version 7.0
[CmdletBinding()]
param([switch]$Publish, [switch]$ReuseBuild)
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$channel = 'SheriocCode/TidalRush-Releases'
$certificate = 'c5b8fad9765a2d93eebb278e067fa1d8aa1992fee73165bea11dbb9b6c4fd3db'
function Invoke-ReleaseGh {
    $result = & gh @args
    if ($LASTEXITCODE -ne 0) { throw "gh $($args[0]) $($args[1]) failed (exit $LASTEXITCODE)." }
    return $result
}
Push-Location -LiteralPath $root
try {
    if ($Publish -and (Invoke-ReleaseGh api user --jq .login) -ne 'SheriocCode') {
        throw 'Select the SheriocCode account in gh before publishing.'
    }
    $config = Get-Content -Raw -LiteralPath project.godot
    $preset = Get-Content -Raw -LiteralPath export_presets.cfg
    if ($config -notmatch '(?m)^config/version="([0-9]+\.[0-9]+(?:\.[0-9]+)?)"\r?$') { throw 'Invalid version' }
    $version = $Matches[1]
    if ($config -notmatch '(?m)^config/build_code=([1-9][0-9]*)\r?$') { throw 'Invalid version code' }
    $code = [int]$Matches[1]
    $package = 'games.tidalrush.coast'
    $lines = $preset -split '\r?\n'
    foreach ($setting in "version/code=$code",('version/name="{0}"' -f $version),('package/unique_name="{0}"' -f $package),'permissions/internet=true') {
        if ($setting -notin $lines) { throw "Android preset mismatch: $setting" }
    }
    $tag = "v$version"
    $out = Join-Path $root "dist/$tag"
    $apk = Join-Path $out 'TidalRush.apk'
    $manifest = Join-Path $out 'update.json'
    if ($ReuseBuild) {
        $file = Get-Item -LiteralPath $apk
        $saved = Get-Content -Raw -LiteralPath $manifest | ConvertFrom-Json
        if ($saved.package -ne $package -or $saved.version -ne $version -or $saved.code -ne $code -or
            $saved.bytes -ne $file.Length -or $saved.sha256 -ne (Get-FileHash -LiteralPath $apk -Algorithm SHA256).Hash) {
            throw 'Existing build does not match its manifest. Rebuild without -ReuseBuild.'
        }
    } else {
        & ./tools/check.ps1 -Android -LocalTemplate
        if (!$?) { throw 'Build failed' }
        $file = Get-Item -LiteralPath dist/TidalRush-debug.apk
    }
    $proof = & java -jar .build/signer.jar -a $file.FullName -y --skipZipAlign 2>&1
    if ($LASTEXITCODE -ne 0 -or ($proof -join ' ') -notmatch $certificate) {
        throw 'Expected original Tidal Rush Android signing certificate.'
    }
    if (!$ReuseBuild) {
        New-Item -Path $out -ItemType Directory -Force | Out-Null
        Copy-Item -LiteralPath $file.FullName -Destination $apk
    }
    $digest = (Get-FileHash -LiteralPath $apk -Algorithm SHA256).Hash.ToLowerInvariant()
    [ordered]@{ package=$package; version=$version; code=$code; bytes=$file.Length; sha256=$digest } |
        ConvertTo-Json | Set-Content -Encoding utf8NoBOM -LiteralPath $manifest
    if (!$Publish) { Write-Output "Prepared $out. No upload."; return }

    # Never push a source tree to this public repository.
    $repo = & gh repo view $channel --json 'nameWithOwner,visibility' 2>$null
    if ($LASTEXITCODE -ne 0) {
        Invoke-ReleaseGh repo create $channel --public --add-readme --description 'Tidal Rush Android test builds'
        $repo = Invoke-ReleaseGh repo view $channel --json 'nameWithOwner,visibility'
    }
    $meta = $repo | ConvertFrom-Json
    if ($meta.nameWithOwner -ne $channel -or $meta.visibility -ne 'PUBLIC') { throw 'Unexpected release repository' }
    $published = Invoke-ReleaseGh release list -R $channel --limit 100 --json 'tagName,isLatest'
    $rows = @($published | ConvertFrom-Json)
    if ($tag -in $rows.tagName) { throw "Release $tag already exists. Increment both version fields." }
    if ($rows.isLatest -contains $true) {
        $previous = Join-Path $out 'previous.json'
        Invoke-ReleaseGh release download -R $channel --pattern 'update.json' --output $previous --clobber
        $old = Get-Content -Raw -LiteralPath $previous | ConvertFrom-Json
        if ($old.package -ne $package -or [int]$old.code -ge $code) { throw 'Refusing a downgrade or package mismatch' }
    }
    $notes = "Android ARM64 test build · $code · SHA256 $digest"
    if ($version -eq '1.36') { $notes = "灾变列车，新增雪崩逃亡、海上风暴、熔岩列车、午夜追逐与四站最终特急。 $notes" }
    if ($version -eq '1.35') { $notes = "世界铁路开放九站直达、动态换乘、地区票和永久到站印章。 $notes" }
    if ($version -eq '1.34') { $notes = "车辆基地开放，四种车体、专属驾驶技能及提示音。 $notes" }
    if ($version -eq '1.33') { $notes = "特急远征新增稳行救援、区间挑战、三张稀有票与四种卡牌联动。 $notes" }
    if ($version -eq '1.32') { $notes = "特急远征，三站选线、局内车票组合、超频与独立纪录。 $notes" }
    if ($version -eq '1.31') { $notes = "环线旅记，八站集章，新增千灯回廊、飞瀑栈道与冰川断桥。 $notes" }
    if ($version -eq '1.30') { $notes = "山海过渡、赤枫砸印、雨林弹射、雪岭蓄速、旧都三响与双塔光轨。 $notes" }
    if ($version -eq '1.29') { $notes = "温泉重回主线，新增山隧、丛林、雪岭、旧都与新城，环线延长至 10.368 公里。 $notes" }
    if ($version -eq '1.28') { $notes = "更新主菜单、八段练习、驾驶仪表和结算界面。 $notes" }
    if ($version -eq '1.27') { $notes = "新增车顶蓄力灯、轨面火花、漂移拖尾与沿线鸟群互动。 $notes" }
    if ($version -eq '1.26') { $notes = "新增风车岭风切空廊和三面风旗挑战。 $notes" }
    if ($version -eq '1.25') { $notes = "空中转向连招、踏点蹬墙接轨和轨尾极限弹射。 $notes" }
    if ($version -eq '1.24') { $notes = "弯道负荷、空中微调、分岔预览与磨轨触感更新。 $notes" }
    if ($version -eq '1.23') { $notes = "新增随里程变化的天气和时间，可固定晴空、雨后、夕照或夜景。 $notes" }
    if ($version -eq '1.22') { $notes = "新增海面白浪、海上通勤列车、风机与港口吊装动画，暂停时同步冻结环境。 $notes" }
    if ($version -eq '1.21') { $notes = "双端驾驶室、线路数字牌、车顶风扇与轨面投影，调整隧道光影和远景色彩。 $notes" }
    if ($version -eq '1.20') { $notes = "沿途地标、动态分岔指引和穿廊三门预告，调整进出隧道的障碍间距。 $notes" }
    if ($version -eq '1.19') { $notes = "优化追车镜头、空中换向、落地悬挂与高速拖尾。 $notes" }
    if ($version -eq '1.18') { $notes = "新增落地接跳和双层轨预选，优化空中反向切轨与平衡操作。 $notes" }
    if ($version -eq '1.17') { $notes = "新增连招评级、换向与后翻、青粉轨互跳、隧道切轨挑战、分层音乐与动态车灯。 $notes" }
    if ($version -eq '1.16') { $notes = "环线延长至 5.184 km，新增港城三层立交、极光跳环、崖岸隧道和跨海大桥。 $notes" }
    if ($version -eq '1.15') { $notes = "反打出弯、空中控距、精准落地、墙面反弹和跨轨连击，优化高速运镜。 $notes" }
    if ($version -eq '1.14') { $notes = "全环线轨道、可用分支、建筑主体和地标常驻，扩展山脊及空轨远景。 $notes" }
    if ($version -eq '1.13') { $notes = "海风环线扩至 2.88 km，新增山脊练习、坡顶飞跃、左右墙控高、蹬墙接轨和两组绕行空轨。 $notes" }
    if ($version -eq '1.12') { $notes = "高架段改用固定实体双轨，取消轨道裁切与渐隐，落点提示对准实体轨面。 $notes" }
    if ($version -eq '1.11') { $notes = "修复高架段空轨断裂、右墙缺失和转体穿墙。 $notes" }
    if ($version -eq '1.10') { $notes = "沿海商店街、折面樱花、车窗雨刷与 01 方向牌，保留 1.9 操控参数。 $notes" }
    if ($version -eq '1.9') { $notes = "三段蓄力振动、程序化夏日天空、赛璐璐描线与实景主菜单。 $notes" }
    if ($version -eq '1.8') { $notes = "漂移上划起跳后可继续滑动做特技，新增接轨倒计时、转体预输入与落轨镜头过渡。 $notes" }
    if ($version -eq '1.7') { $notes = "弯道预览、贴指手势、高架轨遮挡优化和电车外观更新。 $notes" }
    if ($version -eq '1.6') { $notes = "轨尾弹射、磨轨连续转体、出弯时机提示和延长练习。 $notes" }
    Invoke-ReleaseGh release create $tag $apk $manifest -R $channel --latest --title "潮汐快线 $tag" --notes $notes
    $live = Invoke-ReleaseGh release view $tag -R $channel --json assets | ConvertFrom-Json
    $asset = $live.assets | Where-Object name -eq 'TidalRush.apk'
    if ($asset.size -ne $file.Length -or 'update.json' -notin $live.assets.name) { throw 'Verify release assets on GitHub' }
    Write-Output "https://github.com/$channel/releases/download/$tag/TidalRush.apk"
} finally { Pop-Location }
