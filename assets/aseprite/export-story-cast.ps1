[CmdletBinding()]
param([string]$Aseprite = 'E:\SteamLibrary\steamapps\common\Aseprite\Aseprite.exe', [switch]$Trio, [switch]$Night, [switch]$Supper, [switch]$Ledger, [switch]$Window)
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
if (@(@($Trio,$Night,$Supper,$Ledger,$Window) | Where-Object { $_.IsPresent }).Count -gt 1) { throw 'Select a single cast' }
if ($Window) {
    $folder = 'window-cast'
    $palette = 'east_fish=50888a,time_buyer=b95544,fish_carrier=56b1ae,port_guide=b67581,ticket_clerk=d2676d'
    $poses = 'pitch:10,tapcash:7,setbags:4,doubletap:4,flipboard:4'
    $mode = '--window'
    $stools = 'mixed'
}
if ($Ledger) {
    $folder = 'ledger-cast'
    $palette = 'reader_clerk=478ece,bookkeeper=bb7646,claimant=4e9980,advance_guest=c6788c,courier=ed9948'
    $poses = 'stow:7,unframe:14,appeal:8,waterline:12,pans:7'
    $mode = '--ledger'
    $stools = 'mixed'
}
if ($Supper) {
    $folder = 'supper-cast'
    $palette = 'open_collar=ce6042,meal_runner=438c7f,guarantee_chief=867c9b,frozen_vendor=6898ae,last_rider=e6a35b'
    $poses = 'me:6,collect:11,adjust:7,measure:19,watchbus:7'
    $mode = '--supper'
    $stools = 'mixed'
}
if ($Night) {
    $folder = 'night-cast'
    $palette = 'fan_four=42a3a0,fan_box=c86a3d,fan_roll=a4a54b,fan_cap=d67878,wei_partner=de9954'
    $poses = 'chewstick:7,upstairs:6,hush:6,wavehigh:7,spoon:8'
    $mode = '--night'
    $stools = 'all'
}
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
& python "$PSScriptRoot\..\..\tools\preview_chapter_cast.py" $mode --refresh
if ($LASTEXITCODE -ne 0) { throw "Story preview failed" }
