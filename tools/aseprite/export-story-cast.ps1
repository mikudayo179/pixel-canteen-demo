[CmdletBinding()]
param([string]$Aseprite = 'E:\SteamLibrary\steamapps\common\Aseprite\Aseprite.exe', [switch]$Trio)
$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest
if (-not (Test-Path -LiteralPath $Aseprite -PathType Leaf)) {
    $Aseprite = (Get-Command Aseprite.exe -CommandType Application).Source
}
$palette = 'minato=448781,mei=ab4d58,qiu=cb8b48,ahe=f5b941,minato_child=71b6a8,luwen_child=638e86'
$folder = 'story-cast'
$poses = 'release:5,note:5,split:6,horn:7,signal:6,taro:4'
$mode = '--story'
$stools = 'auto'
if ($Trio) {
    $folder = 'trio'
    $palette = 'luoxiao=a6535e,jiyuan=429ab7,m08=85bba7'
    $poses = 'knuckle:5,checkplug:6,ticket:6'
    $mode = '--trio'
    $stools = 'all'
}
$guests = $palette.Split(',')
foreach ($pair in $guests) {
    $id = $pair.Split('=')[0]
    Write-Host $id
    & "$PSScriptRoot\export.ps1" -Character $id -Aseprite $Aseprite
}
[void][IO.Directory]::CreateDirectory("$PSScriptRoot\..\..\docs\$folder")
Push-Location $PSScriptRoot
try {
    $log = (& $Aseprite --noinapp --batch --script-param "guests=$palette" `
        --script-param "output=../../docs/$folder/lineup.png" --script-param "poses=$poses" `
        --script-param "stools=$stools" --script diners\lineup.lua | Out-String)
    if ($LASTEXITCODE -ne 0 -or $log -notmatch "LINEUP $($guests.Count)") { throw $log }
    Write-Host $log.Trim()
} finally { Pop-Location }
& python "$PSScriptRoot\..\preview_chapter_cast.py" $mode --refresh
if ($LASTEXITCODE -ne 0) { throw "Story preview failed" }
