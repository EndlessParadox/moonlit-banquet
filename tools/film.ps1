#requires -Version 7.0
[CmdletBinding()]
param(
    [string]$Godot = (Join-Path $PSScriptRoot '../Godot/Godot_v4.8-stable_win64_console.exe'),
    [string]$FFmpeg = 'ffmpeg',
    [switch]$ReuseCapture,
    [switch]$KeepCapture
)
# Render four 12 s chapters in-engine. The intermediate stream needs 11.13 GiB.
$ErrorActionPreference = 'Stop'
$engine = (Resolve-Path -LiteralPath $Godot).Path
$encoder = (Get-Command -Name $FFmpeg -CommandType Application | Select-Object -First 1).Source
Push-Location -LiteralPath (Join-Path $PSScriptRoot '..')
try {
    New-Item -ItemType Directory -Path 'archive','previews','build-tools/encode','build-tools/logs' -Force | Out-Null
    $raw = Join-Path (Get-Location) 'build-tools/encode/cast.rgba'
    $output = Join-Path (Get-Location) 'archive/全员动作展示.mp4'
    $video = Join-Path (Get-Location) 'build-tools/encode/sequence.mp4'
    if (-not $ReuseCapture) {
        $log = Join-Path (Get-Location) 'build-tools/logs/sequence.log'
        & $engine --path game --audio-driver Dummy --position '-3500,-3500' --disable-vsync --log-file $log --resolution 640x360 --fixed-fps 30 --script res://tools/actions.gd -- film
        if ($LASTEXITCODE -ne 0) { throw 'Godot could not finish the capture.' }
    }
    if ((Get-Item -LiteralPath $raw).Length -ne 11943936000L) { throw 'Incomplete video. Expected 1440 RGBA frames at 1920x1080.' }
    & $encoder -hide_banner -loglevel warning -y -filter_threads 4 -f rawvideo -pixel_format rgba -video_size 1920x1080 -framerate 30 -i $raw -f ffmetadata -i 'source/art/chapters.ffmeta' -map 0:v:0 -map_metadata 1 -map_chapters 1 -an -c:v libx264 -pix_fmt yuv420p -preset medium -crf 15 -threads 6 -movflags '+faststart' $video
    if ($LASTEXITCODE -ne 0) { throw 'Video encoding failed.' }
    $checks = & $encoder -v error -xerror -progress pipe:1 -nostats -i $video -map 0:v:0 -f null -
    if ($LASTEXITCODE -ne 0 -or $checks -notcontains 'frame=1440' -or $checks -notcontains 'progress=end') { throw 'The film failed decoding checks.' }
    & $encoder -loglevel error -y -ss 19.1 -i $video -frames:v 1 -update 1 'previews/film_check.png'
    if ($LASTEXITCODE -ne 0) { throw 'Could not extract preview frame.' }
    Copy-Item -LiteralPath $video -Destination $output -Force
    if ((Get-FileHash -LiteralPath $output).Hash -ne (Get-FileHash -LiteralPath $video).Hash) { throw 'Film output mismatch.' }
    if (-not $KeepCapture -and -not $ReuseCapture) { Remove-Item -LiteralPath $raw }
    Remove-Item -LiteralPath $video
    Write-Output "Decoded 1440 frames / 48 s / 30 fps. $output"
} finally {
    Pop-Location
}
