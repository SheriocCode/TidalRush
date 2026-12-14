#Requires -Version 7.0
# Runs against a private temp copy with no network or real keys.
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$box = New-Item -ItemType Directory -Path (Join-Path ([IO.Path]::GetTempPath()) ([guid]::NewGuid().ToString('N')))
try {
    New-Item -ItemType Directory -Path "$box/tools","$box/dist","$box/docs" | Out-Null
    Copy-Item "$root/docs/changelog.md" "$box/docs/"
    Copy-Item "$root/tools/release.ps1" "$box/tools/"
    Copy-Item "$root/project.godot","$root/export_presets.cfg" "$box/"
    Set-Content "$box/tools/check.ps1" 'Set-Content -LiteralPath dist/TidalRush-debug.apk -Value test -NoNewline'
    $state = @{created=0; exists=$false; latest=$false}
    function java {
        $global:LASTEXITCODE=0
        return 'c5b8fad9765a2d93eebb278e067fa1d8aa1992fee73165bea11dbb9b6c4fd3db'
    }
    function gh {
        $global:LASTEXITCODE=0
        switch ("$($args[0]) $($args[1])") {
            'api user' { return 'SheriocCode' }
            'repo view' {
                if (!$state.exists) { $global:LASTEXITCODE=1; return }
                if ('nameWithOwner,visibility' -notin $args) { throw 'Split repo JSON field list' }
                return '{"nameWithOwner":"SheriocCode/TidalRush-Releases","visibility":"PUBLIC"}'
            }
            'repo create' { $state.exists=$true; return }
            'release list' {
                if ('tagName,isLatest' -notin $args) { throw 'Split release JSON field list' }
                if ($state.latest) { return '[{"tagName":"v1.5","isLatest":true}]' }
                return '[]'
            }
            'release download' {
                Set-Content -LiteralPath $args[($args.IndexOf('--output')+1)] -Value '{"package":"games.tidalrush.coast","code":6}'
                return
            }
            'release create' {
                $notes = $args[$args.IndexOf('--notes')+1]
                if ($notes -notmatch '^.+ Android ARM64 test build · \d+ · SHA256 [a-f0-9]{64}$') { throw 'Missing release summary or digest' }
                if ($args[3] -notlike '*TidalRush.apk' -or $args[4] -notlike '*update.json' -or '--latest' -notin $args) { throw 'Wrong assets' }
                $state.created++
                return
            }
            'release view' { return '{"assets":[{"name":"TidalRush.apk","size":4},{"name":"update.json"}]}' }
            default { throw "Unexpected invocation $args" }
        }
    }
    & "$box/tools/release.ps1" -Publish
    $state.latest=$true
    & "$box/tools/release.ps1" -Publish -ReuseBuild
    if ($state.created -ne 2) { throw 'Expected both simulated uploads' }
    $apk = Get-ChildItem "$box/dist/*/TidalRush.apk"
    Add-Content -LiteralPath $apk.FullName -Value changed
    try {
        & "$box/tools/release.ps1" -Publish -ReuseBuild
        throw 'Tampered build accepted'
    } catch {
        if ($_.Exception.Message -notlike 'Existing build does not match*') { throw }
    }
    Write-Output 'Release simulation passed'
} finally {
    Remove-Item -LiteralPath $box.FullName -Force -Recurse
}
