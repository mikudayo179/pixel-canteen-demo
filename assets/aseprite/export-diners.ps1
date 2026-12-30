[CmdletBinding()]
param([string]$Aseprite = 'E:\SteamLibrary\steamapps\common\Aseprite\Aseprite.exe')
$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest
if (-not (Test-Path -LiteralPath $Aseprite -PathType Leaf)) {
    $Aseprite = (Get-Command Aseprite.exe -CommandType Application).Source
}
$root = (Resolve-Path "$PSScriptRoot\..\..").Path
$book = Get-Content -LiteralPath "$root\assets\story\saeki.json" -Encoding UTF8 -Raw | ConvertFrom-Json
# Group the existing guests without changing roster order or editing narrative data.
$guests = @($book.guests | Where-Object { $_.kind -eq 'ordinary' }) +
          @($book.guests | Where-Object { $_.kind -ne 'ordinary' })
$palette = @()
foreach ($guest in $guests) {
    $id = $guest.id
    if ($id -notmatch '^[a-z][a-z0-9_]*$' -or $guest.coat -notmatch '^[0-9a-f]{6}$') {
        throw "Unknown guest ID or coat: $id"
    }
    $spec = Get-Content -LiteralPath "$PSScriptRoot\$id\config.json" -Encoding UTF8 -Raw | ConvertFrom-Json
    if (-not $spec.side.diner -or -not (Test-Path -LiteralPath "$PSScriptRoot\$id\side.aseprite")) {
        throw "Provide a diner side master before exporting: $id"
    }
    $palette += "$id=$($guest.coat)"
}
foreach ($guest in $guests) {
    Write-Host $guest.id
    & "$PSScriptRoot\export.ps1" -Character $guest.id -Aseprite $Aseprite
}
[void][IO.Directory]::CreateDirectory("$root\docs\diners")
Push-Location $PSScriptRoot
try {
    $log = (& $Aseprite --noinapp --batch --script-param "guests=$($palette -join ',')" --script diners\lineup.lua | Out-String)
    if ($LASTEXITCODE -ne 0) { throw $log }
    Write-Host $log.Trim()
} finally { Pop-Location }
