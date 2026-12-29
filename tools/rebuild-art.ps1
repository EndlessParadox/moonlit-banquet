#requires -Version 7.0
[CmdletBinding()]
param(
    [string]$Godot = (Join-Path $PSScriptRoot '../Godot/Godot_v4.8-stable_win64_console.exe'),
    [switch]$RebuildModels,
    [switch]$Offscreen,
    [switch]$SkipTurntables,
    [switch]$SkipActions,
    [switch]$WithFilm,
    [string]$FFmpeg = 'ffmpeg'
)
$ErrorActionPreference = 'Stop'
$engine = (Resolve-Path -LiteralPath $Godot).Path
function Invoke-AssetStep {
    param([string]$ToolPath, [string[]]$Options)
    & $ToolPath @Options
    if ($LASTEXITCODE -ne 0) { throw "Asset build failed $ToolPath $Options ($LASTEXITCODE)" }
}
Push-Location -LiteralPath (Join-Path $PSScriptRoot '..')
try {
    $node = (Get-Command -Name node -CommandType Application).Source
    $base = @('--path', 'game')
    $headless = $base + @('--headless')
    $graphics = $base + @('--audio-driver', 'Dummy', '--disable-vsync', '--resolution', '640x360')
    if ($Offscreen) { $graphics += @('--position','-3500,-3500') }
    New-Item -ItemType Directory -Path 'archive','previews' -Force | Out-Null
    if ($RebuildModels) {
        Invoke-AssetStep $node @('tools/witches.mjs','paint')
        Invoke-AssetStep $engine ($headless + @('--script','res://tools/face_textures.gd'))
        Invoke-AssetStep $node @('tools/witches.mjs')
    }
    Invoke-AssetStep $node @('tools/motion_audit.mjs','all')
    Invoke-AssetStep $engine ($headless + @('--editor','--import'))
    Invoke-AssetStep $engine ($headless + @('--script','res://tests/rig.gd'))
    foreach ($tool in @('archive','heads','portraits','closeups','expressions','roster_assets')) {
        Invoke-AssetStep $engine ($graphics + @('--script',"res://tools/$tool.gd"))
    }
    Invoke-AssetStep $engine ($headless + @('--editor','--import'))
    Invoke-AssetStep $engine ($graphics + @('--script','res://tools/face_review.gd','--','archived'))
    if (-not $SkipTurntables) {
        Invoke-AssetStep $engine ($graphics + @('--script','res://tools/turntable.gd'))
    }
    if (-not $SkipActions) {
        Invoke-AssetStep $engine ($graphics + @('--fixed-fps','30','--script','res://tools/actions.gd'))
    }
    if ($WithFilm) {
        & (Join-Path $PSScriptRoot 'film.ps1') -Godot $engine -FFmpeg $FFmpeg
    }
    Invoke-AssetStep $node @('tools/catalog.mjs')
    Invoke-AssetStep $node @('tools/verify.mjs')
    Invoke-AssetStep $engine ($headless + @('--script','res://tools/audit.gd'))
    Copy-Item -LiteralPath 'source/art/阅读说明.txt' -Destination 'archive/阅读说明.txt'
    Write-Output 'Finished. Open archive/index.html.'
} finally {
    Pop-Location
}
