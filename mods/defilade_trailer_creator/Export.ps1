[CmdletBinding()]
param(
    [string]$TakeDir,
    [string]$Output,
    [string]$Ffmpeg,
    [ValidateSet('auto','nvenc','x264','openh264','mpeg4')][string]$Encoder = 'auto',
    [ValidateSet('source','720p','1080p','1440p','4k')][string]$Resolution = 'source',
    [int]$Fps = 0,
    [ValidateRange(0,51)][int]$Crf = 18,
    [string]$Music,
    [double]$MusicVolume = -1,
    [double]$MusicOffset = -1,
    [double]$FadeIn = -1,
    [double]$FadeOut = -1,
    [string]$Mailbox = (Join-Path $env:APPDATA 'Godot\app_userdata\Defilade\defilade_trailer_creator'),
    [switch]$Force,
    [string]$Language = 'auto'
)
$ErrorActionPreference = 'Stop'
$catalog = Get-Content -LiteralPath (Join-Path $PSScriptRoot 'locales.json') -Raw -Encoding UTF8 | ConvertFrom-Json
$locale = (Get-UICulture).TwoLetterISOLanguageName
if ($Language -in 'en','es') { $locale = $Language.ToLowerInvariant() }
if ($locale -ne 'es') { $locale = 'en' }
$words = $catalog.$locale
if ($Language -notin 'auto','en','es') { throw $words.cli_language }

function Resolve-FfmpegPath {
    param([string]$Explicit)
    if ($Explicit) {
        if (Test-Path -LiteralPath $Explicit -PathType Leaf) { return (Resolve-Path -LiteralPath $Explicit).Path }
        throw $words.cli_export_missing_ffmpeg
    }
    $cmd = Get-Command ffmpeg -ErrorAction SilentlyContinue
    if ($cmd) { return $cmd.Source }
    $fallbacks = @(
        (Join-Path $env:LOCALAPPDATA 'Microsoft\WinGet\Links\ffmpeg.exe'),
        (Join-Path $env:ProgramFiles 'FFmpeg\bin\ffmpeg.exe'),
        (Join-Path $env:ProgramFiles 'Krita (x64)\bin\ffmpeg.exe')
    )
    foreach ($candidate in $fallbacks) {
        if ($candidate -and (Test-Path -LiteralPath $candidate -PathType Leaf)) { return $candidate }
    }
    throw $words.cli_export_missing_ffmpeg
}

function Resolve-FfprobePath {
    param([string]$FfmpegBin)
    $beside = Join-Path (Split-Path $FfmpegBin -Parent) 'ffprobe.exe'
    if (Test-Path -LiteralPath $beside -PathType Leaf) { return $beside }
    $besideUnix = Join-Path (Split-Path $FfmpegBin -Parent) 'ffprobe'
    if (Test-Path -LiteralPath $besideUnix -PathType Leaf) { return $besideUnix }
    $cmd = Get-Command ffprobe -ErrorAction SilentlyContinue
    if ($cmd) { return $cmd.Source }
    return $null
}

function Get-AvailableEncoders {
    param([string]$FfmpegBin)
    $raw = & $FfmpegBin -hide_banner -encoders 2>&1 | Out-String
    $found = @()
    foreach ($name in @('libx264','h264_nvenc','libopenh264','mpeg4')) {
        if ($raw -match "\b$name\b") { $found += $name }
    }
    return $found
}

function Select-EncoderOrder {
    param([string]$Requested, [string[]]$Available)
    $map = @{
        'x264'     = @('libx264')
        'nvenc'    = @('h264_nvenc','libx264','libopenh264','mpeg4')
        'openh264' = @('libopenh264')
        'mpeg4'    = @('mpeg4')
        'auto'     = @('libx264','h264_nvenc','libopenh264','mpeg4')
    }
    $order = @()
    foreach ($cand in $map[$Requested]) {
        if ($Available -contains $cand) { $order += $cand }
    }
    if ($order.Count -eq 0) { throw $words.cli_export_failed }
    return $order
}

function Invoke-FfmpegExport {
    param(
        [string]$FfmpegBin,
        [string]$ConcatPath,
        [string]$OutPath,
        [string]$Codec,
        [int]$TargetFps,
        [string]$ScaleFilter,
        [int]$QualityCrf,
        [double]$DurationSec,
        [hashtable]$AudioSpec
    )
    $inv = [System.Globalization.CultureInfo]::InvariantCulture
    $argList = New-Object 'System.Collections.Generic.List[string]'
    $argList.Add('-hide_banner')
    $argList.Add('-loglevel')
    $argList.Add('error')
    $argList.Add('-y')
    $argList.Add('-f')
    $argList.Add('concat')
    $argList.Add('-safe')
    $argList.Add('0')
    $argList.Add('-i')
    $argList.Add($ConcatPath)

    $audioInputs = @()
    if ($AudioSpec.Music -and (Test-Path -LiteralPath $AudioSpec.Music -PathType Leaf)) {
        $audioInputs += @{
            kind   = 'music'
            file   = (Resolve-Path -LiteralPath $AudioSpec.Music).Path
            volume = [double]$AudioSpec.MusicVolume
            offset = [double]$AudioSpec.MusicOffset
            fadeIn = [double]$AudioSpec.FadeIn
            fadeOut = [double]$AudioSpec.FadeOut
        }
    }
    foreach ($cue in $AudioSpec.Cues) {
        if ($cue.file -and (Test-Path -LiteralPath $cue.file -PathType Leaf)) {
            $audioInputs += @{
                kind   = 'cue'
                file   = (Resolve-Path -LiteralPath $cue.file).Path
                time   = [double]$cue.time
                volume = [double]$cue.volume
            }
        }
    }

    foreach ($ai in $audioInputs) {
        if ($ai.kind -eq 'music' -and $ai.offset -gt 0.0) {
            $argList.Add('-ss')
            $argList.Add($ai.offset.ToString('0.###', $inv))
        }
        $argList.Add('-i')
        $argList.Add($ai.file)
    }

    $argList.Add('-vf')
    $argList.Add($ScaleFilter)
    $argList.Add('-r')
    $argList.Add([string]$TargetFps)
    $argList.Add('-pix_fmt')
    $argList.Add('yuv420p')
    $argList.Add('-c:v')
    $argList.Add($Codec)

    if ($Codec -eq 'libx264') {
        $argList.Add('-preset')
        $argList.Add('medium')
        $argList.Add('-crf')
        $argList.Add([string]$QualityCrf)
    } elseif ($Codec -eq 'h264_nvenc') {
        $argList.Add('-preset')
        $argList.Add('p5')
        $argList.Add('-cq')
        $argList.Add([string]$QualityCrf)
    } elseif ($Codec -eq 'libopenh264') {
        $argList.Add('-b:v')
        $argList.Add('12M')
    } else {
        $argList.Add('-q:v')
        $argList.Add('3')
    }

    if ($audioInputs.Count -gt 0) {
        $chains = @()
        $labels = @()
        $durStr = ([Math]::Max(0.1, $DurationSec)).ToString('0.###', $inv)
        for ($idx = 0; $idx -lt $audioInputs.Count; $idx++) {
            $ai = $audioInputs[$idx]
            $inIdx = $idx + 1
            $lbl = "[a$idx]"
            $volStr = $ai.volume.ToString('0.###', $inv)
            if ($ai.kind -eq 'music') {
                $parts = @("volume=$volStr", "atrim=0:$durStr", "asetpts=PTS-STARTPTS")
                if ($ai.fadeIn -gt 0.0) {
                    $fiStr = $ai.fadeIn.ToString('0.###', $inv)
                    $parts += "afade=t=in:st=0:d=$fiStr"
                }
                if ($ai.fadeOut -gt 0.0 -and $DurationSec -gt 0.2) {
                    $fo = [Math]::Min($ai.fadeOut, $DurationSec)
                    $st = [Math]::Max(0.0, $DurationSec - $fo)
                    $parts += ("afade=t=out:st={0}:d={1}" -f $st.ToString('0.###', $inv), $fo.ToString('0.###', $inv))
                }
                $chains += ("[{0}:a]{1}{2}" -f $inIdx, ($parts -join ','), $lbl)
            } else {
                $delayMs = [int][Math]::Round($ai.time * 1000.0)
                $chains += ("[{0}:a]volume={1},adelay={2}|{2},apad=whole_dur={3},atrim=0:{3},asetpts=PTS-STARTPTS{4}" -f $inIdx, $volStr, $delayMs, $durStr, $lbl)
            }
            $labels += $lbl
        }
        if ($labels.Count -eq 1) {
            $filterComplex = $chains[0] + ";$($labels[0])anull[aout]"
        } else {
            $filterComplex = ($chains -join ';') + ";$($labels -join '')amix=inputs=$($labels.Count):duration=longest:normalize=0,atrim=0:$durStr[aout]"
        }
        $argList.Add('-filter_complex')
        $argList.Add($filterComplex)
        $argList.Add('-map')
        $argList.Add('0:v:0')
        $argList.Add('-map')
        $argList.Add('[aout]')
        $argList.Add('-c:a')
        $argList.Add('aac')
        $argList.Add('-b:a')
        $argList.Add('192k')
        $argList.Add('-shortest')
    } else {
        $argList.Add('-an')
    }

    $argList.Add('-movflags')
    $argList.Add('+faststart')
    $argList.Add($OutPath)

    $psi = New-Object System.Diagnostics.ProcessStartInfo
    $psi.FileName = $FfmpegBin
    $psi.UseShellExecute = $false
    $psi.CreateNoWindow = $true
    $psi.RedirectStandardOutput = $true
    $psi.RedirectStandardError = $true
    $quoted = $argList | ForEach-Object {
        if ($_ -match '[\s"]') { '"' + ($_ -replace '"','\"') + '"' } else { $_ }
    }
    $psi.Arguments = ($quoted -join ' ')
    $proc = [System.Diagnostics.Process]::Start($psi)
    $stderr = $proc.StandardError.ReadToEnd()
    $null = $proc.StandardOutput.ReadToEnd()
    $proc.WaitForExit()
    return @{ ExitCode = $proc.ExitCode; Stderr = $stderr }
}

if (-not $TakeDir) {
    $takesRoot = Join-Path $Mailbox 'takes'
    if (Test-Path -LiteralPath $takesRoot -PathType Container) {
        $newest = Get-ChildItem -LiteralPath $takesRoot -Directory -Filter 'take_*' | Sort-Object LastWriteTimeUtc -Descending | Select-Object -First 1
        if ($newest) { $TakeDir = $newest.FullName }
    }
}
if (-not $TakeDir -or -not (Test-Path -LiteralPath $TakeDir -PathType Container)) {
    throw $words.cli_export_no_take
}
$TakeDir = (Resolve-Path -LiteralPath $TakeDir).Path
$manifestPath = Join-Path $TakeDir 'take.json'
$concatPath = Join-Path $TakeDir 'frames.ffconcat'
if (-not (Test-Path -LiteralPath $manifestPath -PathType Leaf) -or -not (Test-Path -LiteralPath $concatPath -PathType Leaf)) {
    throw $words.cli_export_no_take
}
$manifest = Get-Content -LiteralPath $manifestPath -Raw -Encoding UTF8 | ConvertFrom-Json
if (-not $Output) {
    $Output = Join-Path $TakeDir ("$($manifest.take_id).mp4")
}
$outDir = Split-Path $Output -Parent
if ($outDir -and -not (Test-Path -LiteralPath $outDir)) {
    New-Item -ItemType Directory -Path $outDir -Force | Out-Null
}
if ((Test-Path -LiteralPath $Output -PathType Leaf) -and -not $Force) {
    throw $words.cli_export_exists
}

$ffmpegBin = Resolve-FfmpegPath -Explicit $Ffmpeg
$ffprobeBin = Resolve-FfprobePath -FfmpegBin $ffmpegBin
$available = Get-AvailableEncoders -FfmpegBin $ffmpegBin
$encoderOrder = Select-EncoderOrder -Requested $Encoder -Available $available

$targetFps = if ($Fps -gt 0) { $Fps } elseif ($manifest.fps) { [int]$manifest.fps } else { 30 }
$scaleFilter = switch ($Resolution) {
    '720p'   { 'scale=-2:720,scale=trunc(iw/2)*2:trunc(ih/2)*2' }
    '1080p'  { 'scale=-2:1080,scale=trunc(iw/2)*2:trunc(ih/2)*2' }
    '1440p'  { 'scale=-2:1440,scale=trunc(iw/2)*2:trunc(ih/2)*2' }
    '4k'     { 'scale=-2:2160,scale=trunc(iw/2)*2:trunc(ih/2)*2' }
    default  { 'scale=trunc(iw/2)*2:trunc(ih/2)*2' }
}

$metaAudio = if ($manifest.audio) { $manifest.audio } else { $null }
$audioSpec = @{
    Music       = if ($Music) { $Music } elseif ($metaAudio -and $metaAudio.music) { [string]$metaAudio.music } else { '' }
    MusicVolume = if ($MusicVolume -ge 0) { $MusicVolume } elseif ($metaAudio -and $null -ne $metaAudio.music_volume) { [double]$metaAudio.music_volume } else { 1.0 }
    MusicOffset = if ($MusicOffset -ge 0) { $MusicOffset } elseif ($metaAudio -and $null -ne $metaAudio.music_offset) { [double]$metaAudio.music_offset } else { 0.0 }
    FadeIn      = if ($FadeIn -ge 0) { $FadeIn } elseif ($metaAudio -and $null -ne $metaAudio.fade_in) { [double]$metaAudio.fade_in } else { 0.0 }
    FadeOut     = if ($FadeOut -ge 0) { $FadeOut } elseif ($metaAudio -and $null -ne $metaAudio.fade_out) { [double]$metaAudio.fade_out } else { 0.0 }
    Cues        = if ($metaAudio -and $metaAudio.cues) { @($metaAudio.cues) } else { @() }
}

$durationSec = if ($manifest.duration) { [double]$manifest.duration } else { 1.0 }
$usedCodec = ''
$lastErr = ''
foreach ($codec in $encoderOrder) {
    if (Test-Path -LiteralPath $Output -PathType Leaf) { Remove-Item -LiteralPath $Output -Force -ErrorAction SilentlyContinue }
    $res = Invoke-FfmpegExport -FfmpegBin $ffmpegBin -ConcatPath $concatPath -OutPath $Output -Codec $codec -TargetFps $targetFps -ScaleFilter $scaleFilter -QualityCrf $Crf -DurationSec $durationSec -AudioSpec $audioSpec
    if ($res.ExitCode -eq 0 -and (Test-Path -LiteralPath $Output -PathType Leaf) -and (Get-Item -LiteralPath $Output).Length -gt 0) {
        $usedCodec = $codec
        break
    }
    $lastErr = $res.Stderr
    if (Test-Path -LiteralPath $Output -PathType Leaf) { Remove-Item -LiteralPath $Output -Force -ErrorAction SilentlyContinue }
}
if (-not $usedCodec) {
    throw "$($words.cli_export_failed) $lastErr"
}

$fileInfo = Get-Item -LiteralPath $Output
$summary = [ordered]@{
    ok          = $true
    take_id     = [string]$manifest.take_id
    output      = $fileInfo.FullName
    size_bytes  = [int64]$fileInfo.Length
    encoder     = $usedCodec
    fps         = $targetFps
    duration    = $durationSec
    width       = $null
    height      = $null
    video_codec = $null
    audio_codec = $null
    has_audio   = $false
}

if ($ffprobeBin) {
    $probeJson = & $ffprobeBin -v error -show_entries 'stream=codec_type,codec_name,width,height:format=duration' -of json $fileInfo.FullName 2>$null
    if ($LASTEXITCODE -eq 0 -and $probeJson) {
        $probe = $probeJson | ConvertFrom-Json
        foreach ($st in @($probe.streams)) {
            if ($st.codec_type -eq 'video' -and -not $summary.video_codec) {
                $summary.video_codec = $st.codec_name
                $summary.width = [int]$st.width
                $summary.height = [int]$st.height
            } elseif ($st.codec_type -eq 'audio' -and -not $summary.audio_codec) {
                $summary.audio_codec = $st.codec_name
                $summary.has_audio = $true
            }
        }
        if ($probe.format -and $probe.format.duration) {
            $summary.duration = [Math]::Round([double]::Parse($probe.format.duration, [System.Globalization.CultureInfo]::InvariantCulture), 3)
        }
    }
}

return ($summary | ConvertTo-Json -Compress)
