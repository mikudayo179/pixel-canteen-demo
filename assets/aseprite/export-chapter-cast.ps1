[CmdletBinding()]
param([string]$Aseprite = 'E:\SteamLibrary\steamapps\common\Aseprite\Aseprite.exe')
$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest
if (-not (Test-Path -LiteralPath $Aseprite -PathType Leaf)) {
    $Aseprite = (Get-Command Aseprite.exe -CommandType Application).Source
}
$palette = 'han=7697af,wei=d97c3e,apprentice_tall=7d975f,apprentice_short=7182ad'
foreach ($pair in $palette.Split(',')) {
    $id = $pair.Split('=')[0]
    Write-Host $id
    & "$PSScriptRoot\export.ps1" -Character $id -Aseprite $Aseprite
}
[void][IO.Directory]::CreateDirectory("$PSScriptRoot\..\..\docs\chapter-cast")
Push-Location $PSScriptRoot
try {
    $log = (& $Aseprite --noinapp --batch --script-param "guests=$palette" `
        --script-param 'output=../../docs/chapter-cast/lineup.png' --script diners\lineup.lua | Out-String)
    if ($LASTEXITCODE -ne 0 -or $log -notmatch 'LINEUP 4') { throw $log }
    Write-Host $log.Trim()
} finally { Pop-Location }
