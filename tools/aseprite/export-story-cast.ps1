[CmdletBinding()]
param([string]$Aseprite = 'E:\SteamLibrary\steamapps\common\Aseprite\Aseprite.exe')
$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest
if (-not (Test-Path -LiteralPath $Aseprite -PathType Leaf)) {
    $Aseprite = (Get-Command Aseprite.exe -CommandType Application).Source
}
$palette = 'minato=448781,mei=ab4d58,qiu=cb8b48,ahe=f5b941,minato_child=71b6a8,luwen_child=638e86'
foreach ($pair in $palette.Split(',')) {
    $id = $pair.Split('=')[0]
    Write-Host $id
    & "$PSScriptRoot\export.ps1" -Character $id -Aseprite $Aseprite
}
[void][IO.Directory]::CreateDirectory("$PSScriptRoot\..\..\docs\story-cast")
Push-Location $PSScriptRoot
try {
    $log = (& $Aseprite --noinapp --batch --script-param "guests=$palette" `
        --script-param 'output=../../docs/story-cast/lineup.png' --script-param 'poses=release:5,note:5,split:6,horn:7,signal:6,taro:4' --script diners\lineup.lua | Out-String)
    if ($LASTEXITCODE -ne 0 -or $log -notmatch 'LINEUP 6') { throw $log }
    Write-Host $log.Trim()
} finally { Pop-Location }
& python "$PSScriptRoot\..\preview_chapter_cast.py" --story --refresh
if ($LASTEXITCODE -ne 0) { throw "Story preview failed" }
