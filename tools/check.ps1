#Requires -Version 7.0
param([string]$Godot = $env:GODOT, [switch]$Android, [switch]$LocalTemplate, [switch]$AtlasOnly, [switch]$KeepWork)
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$build = Join-Path $root '.build'
if (!$Godot) {
    $Godot = Join-Path $build 'Godot_v4.6.1-stable_win64_console.exe'
    if (!(Test-Path -LiteralPath $Godot)) {
        $Godot = 'godot'
    }
}
$engine = (Get-Command $Godot -CommandType Application | Select-Object -First 1).Source
$work = Join-Path $build ('check-' + [guid]::NewGuid().ToString('N'))
$dist = Join-Path $root 'dist'
New-Item -ItemType Directory -Path $work -Force | Out-Null
foreach ($d in $dist,(Join-Path $root 'releases')) {
    New-Item -ItemType Directory -Path $d -Force | Out-Null
    $ignore = Join-Path $d '.gdignore'
    if (!(Test-Path -LiteralPath $ignore)) { New-Item -ItemType File -Path $ignore | Out-Null }
}
$zip = Join-Path $work 'TidalRush-Source.zip'
$stage = Join-Path $work 'project'
$archive = [IO.Compression.ZipFile]::Open($zip,'Create')
try {
    $files = foreach ($item in 'devtools/.gdignore','devtools/index.html','devtools/Refresh.cmd','src','scenes','assets','tests','tools','docs','README.md','project.godot','export_presets.cfg','.gitignore','.editorconfig','.gitattributes','dist/.gdignore','releases/.gdignore') {
        Get-ChildItem -LiteralPath (Join-Path $root $item) -File -Recurse -Force
    }
    foreach ($f in $files) {
        $name = [IO.Path]::GetRelativePath($root,$f.FullName).Replace('\','/')
        if ($name -notin 'devtools/Refresh.cmd','.gitattributes' -and $name -notmatch '(\.(gd|uid|tscn|tres|res|gdshader|gdshaderinc|png|svg|import|md|ps1|cfg|godot|gdignore|gitignore|html|editorconfig))$') {
            throw "Review new file type before packaging $name"
        }
        [void][IO.Compression.ZipFileExtensions]::CreateEntryFromFile($archive,$f.FullName,$name)
    }
} finally { $archive.Dispose() }
[IO.Compression.ZipFile]::ExtractToDirectory($zip,$stage)
function Invoke-RushCheck([string]$label,[string[]]$flags,[string]$marker) {
    $output = & $engine --headless --log-file "$label.log" @flags 2>&1
    $code = $LASTEXITCODE
    $body = $output -join [Environment]::NewLine
    $body | Set-Content -LiteralPath (Join-Path $work "$label.out") -Encoding utf8
    Write-Output "$label exit=$code"
    $output | Select-String 'ERROR:|FAILED|PASSED| PASS| OK|EXIT TEST'
    $errors = $output | Select-String 'ERROR:|Assertion failed|crash_handler|Parse Error' |
        Where-Object { $_.Line -notmatch 'Failed to read the root certificate store|Could not open .user://. directory' }
    if ($code -ne 0 -or $errors -or $body -notmatch $marker) { throw "Failed $label in $work" }
}
Write-Output $work
$passed = $false
Push-Location -LiteralPath $stage
try {
    Invoke-RushCheck 'import' @('--import') 'Godot Engine'
    if (!$AtlasOnly) { Invoke-RushCheck 'uncached' @('-s','tests/run_lap.gd','--quit-after','4','--','uncached') 'FINISH TEST OK' }
    $bakeArgs = @('-s','tools/bake.gd','--quit-after','4')
    if (!$AtlasOnly) { $bakeArgs += @('--','verify-existing') }
    Invoke-RushCheck 'bake' $bakeArgs 'BAKE 0'
    Invoke-RushCheck 'atlas' @('-s','tools/atlas.gd','--quit-after','4') 'ATLAS PASS'
    $atlas = Join-Path $dist 'TidalRush-Atlas.html'
    [IO.File]::Move((Join-Path $stage 'dist/TidalRush-Atlas.html'),$atlas,$true)
    if ($AtlasOnly) { Write-Output "Atlas ready: $atlas"; $passed = $true; return }
    Invoke-RushCheck 'boot' @('--quit-after','6') 'Godot Engine'
    Invoke-RushCheck 'lap' @('-s','tests/run_lap.gd','--quit-after','4') 'FINISH TEST OK'
    Invoke-RushCheck 'touch' @('-s','tests/handling.gd','--quit-after','4') 'PRACTICE PASS'
    Invoke-RushCheck 'input' @('-s','tests/multitouch.gd','--quit-after','4') 'MULTITOUCH TEST PASSED'
    Invoke-RushCheck 'flow' @('-s','tests/flow.gd','--quit-after','6') 'FLOW PASS'
    Invoke-RushCheck 'updates' @('-s','tests/updates.gd','--quit-after','6') 'UPDATES PASS'
    # Keep the freshly validated mesh in the isolated export directory.
    if ($Android) {
        $apk = Join-Path $stage 'dist/TidalRush-debug.apk'
        if ($LocalTemplate) {
            $template = (Resolve-Path -LiteralPath "$build/android_debug.apk").Path.Replace('\','/')
            $preset = (Get-Content -Raw export_presets.cfg).Replace('custom_template/debug=""','custom_template/debug="'+$template+'"').Replace('package/signed=true','package/signed=false')
            Set-Content export_presets.cfg $preset -Encoding utf8
        }
        Invoke-RushCheck 'export' @('--export-debug','Android',$apk) 'Godot Engine'
        if ($LocalTemplate) {
            & java -jar "$build/signer.jar" -a $apk --skipZipAlign --overwrite --ksDebug "$build/editor_data/keystores/debug.keystore"
            if ($LASTEXITCODE -ne 0) { throw 'Signing failed' }
        }
        $package = [IO.Compression.ZipFile]::OpenRead($apk)
        try {
            $paths = $package.Entries.FullName
            if ($paths -match '^assets/(tests|tools|devtools|docs|dist|releases|\.build)/|\.(keystore|ps1|zip|apk|mp4)$') { throw 'Unexpected development files in APK' }
            foreach ($entry in 'assets/world/bay.res','src/gameplay/game.gdc','src/audio/train_audio.gdc','src/visuals/train.gdc','src/world/track.gdc','src/services/updates.gdc') {
                if ("assets/$entry" -notin $paths) { throw "Missing $entry" }
            }
        } finally { $package.Dispose() }
        Copy-Item -LiteralPath $apk -Destination $dist
    }
    Copy-Item -LiteralPath $zip -Destination $dist
    $passed = $true
    Write-Output "Checks passed. Output in $dist"
} finally {
    Pop-Location
    if ($passed -and !$KeepWork) {
        Remove-Item -LiteralPath $work -Recurse -Force
    } else {
        Write-Output "Check workspace: $work"
    }
}
