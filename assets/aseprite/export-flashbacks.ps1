[CmdletBinding()]
param([string]$Aseprite = 'E:\SteamLibrary\steamapps\common\Aseprite\Aseprite.exe', [switch]$RebuildSource)
$ErrorActionPreference = 'Stop'
if (-not (Test-Path -LiteralPath $Aseprite -PathType Leaf)) {
    $Aseprite = (Get-Command Aseprite.exe -CommandType Application).Source
}
Push-Location $PSScriptRoot
try {
    [void][IO.Directory]::CreateDirectory("$PSScriptRoot/../../docs/flashbacks")
    if ($RebuildSource) {
        foreach ($id in @('luwen','shuichi','minato','mei','han')) {
            $log = & $Aseprite --noinapp --batch --script-param "character=$id" --script-param view=side --script-param past=1 --script generate.lua | Out-String
            $log
            if ($LASTEXITCODE -or -not ($log -match "DRAWN side")) { throw "Failed to draw $id" }
        }
    }
    $log = & $Aseprite --noinapp --batch --script past/export.lua | Out-String
    $log
    if ($LASTEXITCODE -or -not ($log -match "PAST_EXPORT_PASS")) { throw 'Flashback export failed' }
} finally { Pop-Location }
