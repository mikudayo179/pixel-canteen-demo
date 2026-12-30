# Optional contact sheet in motion. Input is the unmodified 30 Hz Godot
# sequence from tests/diners.tscn -- --steps=... . No sprite generation here.
[CmdletBinding()]
param([Parameter(Mandatory)][string]$Frames)
Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
$root = (Resolve-Path -LiteralPath "$PSScriptRoot\..\..\..").Path
$ffmpeg = (Get-Command ffmpeg.exe -CommandType Application | Select-Object -First 1).Source
$book = Get-Content -LiteralPath "$root\assets\story\saeki.json" -Encoding UTF8 -Raw | ConvertFrom-Json
$guests = @($book.guests | Where-Object { $_.kind -eq 'ordinary' }) +
          @($book.guests | Where-Object { $_.kind -ne 'ordinary' })
function Get-FrameNames([string]$Id,[string]$Clip) {
    Get-ChildItem -LiteralPath $Frames -File -Filter "$Id-$Clip-???.png" |
        Sort-Object Name | ForEach-Object { $_.FullName.Replace('\','/') }
}
# Keep motion at the recorded speed. Fill different beat lengths with
# waiting frames or the last actual pose. Include a single doorway glance.
$rows = @()
$lengths = @{}
foreach ($guest in $guests) {
    $id = $guest.id
    $clips = [ordered]@{}
    foreach ($key in 'in','sit','wait','speak','meal','rated','exit') {
        $clip = @(Get-FrameNames $id $key)
        if ($clip.Count -eq 0) { throw "Missing $id $key. Use a fresh --steps directory." }
        if ($key -eq 'wait') {
            $glance = @(Get-FrameNames $id 'glance' | Select-Object -First 31)
            if ($glance.Count -gt 0) { $clip = $clip[0..19] + $glance + $clip[51..59] }
        }
        $clips[$key] = $clip
        $lengths[$key] = [Math]::Max([int]$lengths[$key],$clip.Count)
    }
    $rows += $clips
}
$paths = @()
$params = @('-hide_banner','-loglevel','error','-y')
$filters = @()
$labels = ''
try {
    for ($i=0; $i -lt $rows.Count; $i++) {
        $shots = $rows[$i]
        $lines = foreach ($key in $shots.Keys) {
            $clip = $shots[$key]
            for ($n=0; $n -lt $lengths[$key]; $n++) {
                $index = [Math]::Min($n,$clip.Count-1)
                $path = $clip[$index].Replace("'","'\''")
                "file '$path'"
            }
        }
        $path = [IO.Path]::GetTempFileName()
        $paths += $path
        [IO.File]::WriteAllLines($path,[string[]]$lines,[Text.UTF8Encoding]::new($false))
        $params += @('-f','concat','-safe','0','-i',$path)
        $filters += "[$i]select='not(mod(n\,2))',settb=1/15,setpts=N,pad=246:312:3:3:0x171724[c$i]"
        $labels += "[c$i]"
    }
    $filters += "$($labels)hstack=inputs=$($rows.Count),fps=15,split[src][p]"
    $filters += '[p]palettegen=stats_mode=full[pal]'
    $filters += '[src][pal]paletteuse=dither=none'
    $target = "$root\docs\diners\service.gif"
    [void][IO.Directory]::CreateDirectory((Split-Path -Parent $target))
    & $ffmpeg @params -filter_complex ($filters -join ';') -loop 0 $target
    if ($LASTEXITCODE -ne 0) { throw "Preview export failed: $LASTEXITCODE" }
    Write-Host $target
} finally {
    foreach ($path in $paths) { Remove-Item -LiteralPath $path -ErrorAction SilentlyContinue }
}
