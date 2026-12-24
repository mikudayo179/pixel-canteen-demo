[CmdletBinding()]
param([Parameter(Mandatory)][string]$Frames)
$ErrorActionPreference = 'Stop'
$tool = (Get-Command ffmpeg.exe -CommandType Application | Select-Object -First 1).Source
$target = Join-Path $PSScriptRoot '..\..\..\docs\street-people'
[void][IO.Directory]::CreateDirectory($target)
$inputs = @()
foreach ($part in 'greet','pack','wave','receive') {
    $pattern = Join-Path $Frames "$part-%03d.png"
    if (-not (Test-Path -LiteralPath ($pattern.Replace('%03d','000')))) { throw "Missing $part capture" }
    $inputs += @('-framerate','30','-i',$pattern)
}
# Native Godot frames, left and right are separate visits. Hold the seller's
# resting pose between clips so both handoffs can be compared at normal speed.
$hold = @(Get-ChildItem -LiteralPath $Frames -Filter 'wave-*.png').Count - @(Get-ChildItem -LiteralPath $Frames -Filter 'greet-*.png').Count
if ($hold -lt 0) { throw 'Unexpected greeting length' }
$compose = @"
[0:v]tpad=stop=${hold}:stop_mode=clone[rest];
[rest][1:v]concat=n=2:v=1:a=0,crop=112:64:16:40,pad=114:64:0:0:color=0x121727[shop];
[2:v][3:v]concat=n=2:v=1:a=0,crop=112:64:24:31[street];
[shop][street]hstack=shortest=1,scale=iw*4:ih*4:flags=neighbor,split[a][b];
[a]palettegen=stats_mode=full[p];[b][p]paletteuse=dither=none[out]
"@
& $tool -y -loglevel error @inputs -filter_complex $compose -map '[out]' -loop 0 (Join-Path $target 'exchange.gif')
if ($LASTEXITCODE) { throw 'Could not assemble the game captures' }
