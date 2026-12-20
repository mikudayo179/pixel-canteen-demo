[CmdletBinding()]
param(
    [Parameter(Mandatory)][ValidatePattern('^[a-z][a-z0-9_]*$')][string]$Character,
    [string]$Aseprite = 'E:\SteamLibrary\steamapps\common\Aseprite\Aseprite.exe',
    [switch]$RebuildSource
)
$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest
if (-not (Test-Path -LiteralPath $Aseprite -PathType Leaf)) {
    $Aseprite = (Get-Command Aseprite.exe -CommandType Application).Source
}
function Invoke-PixelBatch([string[]]$Options) {
    $log = (& $Aseprite --noinapp --batch @Options | Out-String).Trim()
    if ($LASTEXITCODE -ne 0) { throw "Aseprite $LASTEXITCODE $log" }
    return $log
}
$root = (Resolve-Path "$PSScriptRoot\..\..").Path
$art = "$PSScriptRoot\$Character"
$runtime = "$root\assets\characters\$Character"
$preview = "$root\docs\$Character"
$config = Get-Content -LiteralPath "$art\config.json" -Encoding UTF8 -Raw | ConvertFrom-Json
# A story ID may already name a narrative file (saeki.json). Refuse before
# generating any masters, textures or previews if the target is not an atlas.
$target = "$root\restaurant\$Character.json"
if (Test-Path -LiteralPath $target) {
    $previous = Get-Content -LiteralPath $target -Encoding UTF8 -Raw | ConvertFrom-Json
    foreach ($view in $previous.PSObject.Properties) {
        if (-not $config.PSObject.Properties[$view.Name] -or
            -not $view.Value.PSObject.Properties['clips'] -or
            -not $view.Value.PSObject.Properties['events'] -or
            -not $view.Value.PSObject.Properties['cell']) {
            throw "Refusing to replace non-atlas data in $target. Use a separate art directory."
        }
    }
}
foreach ($path in $runtime,$preview) { [void][IO.Directory]::CreateDirectory($path) }
$maps = [ordered]@{}
Push-Location -LiteralPath $PSScriptRoot
try {
    foreach ($item in $config.PSObject.Properties) {
        $v=$item.Name
        $spec=$item.Value
        $src="$art\$v.aseprite"
        $params=@('--script-param',"character=$Character",'--script-param',"view=$v")
        if ($RebuildSource) { Invoke-PixelBatch ($params+@('--script','generate.lua')) }
        if (-not (Test-Path -LiteralPath $src -PathType Leaf)) { throw "No source $src" }
        $span=if ($spec.order -eq 'columns') { '--sheet-rows' } else { '--sheet-columns' }
        $grid=@('--sheet-type',$spec.order,$span,[string]$spec.span)
        $json="$art\$v.json"
        Invoke-PixelBatch (@('--list-tags','--list-layers',$src)+$grid+@('--sheet',"$runtime\$v.png",'--format','json-array','--data',$json)) | Out-Null
        if ($spec.PSObject.Properties['front']) {
            foreach ($part in 'front','back') {
                $filter=if ($part -eq 'front') { '--layer' } else { '--ignore-layer' }
                $layers=@()
                foreach ($name in $spec.front) { $layers+=@($filter,$name) }
                Invoke-PixelBatch ($layers+@($src)+$grid+@('--sheet',"$runtime\$v-$part.png")) | Out-Null
            }
        }
        $result=Invoke-PixelBatch (@($src)+$params+@('--script','verify.lua'))
        if (-not $result.StartsWith('MAP ')) { throw $result }
        $maps[$v]=$result.Substring(4) | ConvertFrom-Json
        if ($maps[$v].origin.Count -ne 2 -or $maps[$v].foot.Count -ne 2) { throw "Missing anchors $v" }
        Write-Host "Verified $v $($maps[$v].count) frames, $($maps[$v].clips.PSObject.Properties.Name.Count) clips"
        Write-Host (Invoke-PixelBatch (@($src)+$params+@('--script','preview.lua')))
    }
    $map = $maps | ConvertTo-Json -Depth 16 -Compress
    [IO.File]::WriteAllText($target,$map + [Environment]::NewLine,[Text.UTF8Encoding]::new($false))
} finally {
    Pop-Location
}
