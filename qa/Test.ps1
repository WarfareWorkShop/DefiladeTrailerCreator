param(
    [Parameter(Mandatory)][string]$Godot,
    [string]$Background,
    [string]$Ffmpeg,
    [switch]$NoCopyDocs
)
$ErrorActionPreference='Stop'
$root = Split-Path $PSScriptRoot -Parent
$work = Join-Path $env:TEMP ('dtc-qa-' + [Guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $work | Out-Null
Write-Host $work
New-Item -ItemType Directory -Path "$work/.godot" | Out-Null
Set-Content "$work/.godot/global_script_class_cache.cfg" 'list=[]' -Encoding ascii
$exe=Join-Path $work 'verify.exe'
Copy-Item -LiteralPath $Godot -Destination $exe
foreach ($name in 'project.godot','inspect.tscn','inspect.gd') {
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot $name) -Destination $work
}
Copy-Item -LiteralPath "$root/mods/defilade_trailer_creator" -Destination "$work/mod" -Recurse
$flags='--headless'
if ($Background) {
    Copy-Item -LiteralPath $Background -Destination "$work/back.jpg"
    $flags='--rendering-method gl_compatibility --resolution 1600x900 --position -6500,-6500'
}
$origAppData = $env:APPDATA
$origLocalAppData = $env:LOCALAPPDATA
try {
    $env:APPDATA = $work
    $env:LOCALAPPDATA = $work
    $run = Start-Process -FilePath $exe -WorkingDirectory $work -WindowStyle Hidden -ArgumentList "$flags --audio-driver Dummy --max-fps 60 --quit-after 2000" -RedirectStandardOutput "$work/qa.out" -RedirectStandardError "$work/qa.err" -PassThru
    $null = $run.Handle
} finally {
    $env:APPDATA = $origAppData
    $env:LOCALAPPDATA = $origLocalAppData
}
try {
    for ($i=0; $i -lt 300 -and !$run.HasExited -and !(Test-Path "$work/mailbox.txt"); $i++) {
        Start-Sleep -Milliseconds 100
        if ((Get-Item "$work/qa.err").Length -gt 300) {break}
    }
    $box = Get-Content -LiteralPath "$work/mailbox.txt" -Raw
    $tool = "$work/mod/Director.ps1"
    $catalog = Get-Content "$work/mod/locales.json" -Raw -Encoding utf8 | ConvertFrom-Json
    if (Compare-Object $catalog.en.PSObject.Properties.Name $catalog.es.PSObject.Properties.Name) {throw 'Unequal keys'}
    foreach ($lang in 'en','es') {
        $words = $catalog.$lang
        if (($words.PSObject.Properties | Where-Object { !$_.Value }) -or (& $tool help -Language $lang -Mailbox $box) -ne $words.cli_help) {throw 'Incomplete translation'}
        try { & $tool preview 13 -Language $lang -Mailbox $box; throw 'Unexpected index' }
        catch { if ($_.Exception.Message -ne $words.cli_preview) { throw } }
        '{"shots":[{"kind":"air","frame":"wide","seconds":44}]}' | Set-Content "$work/bad.json" -Encoding utf8
        try { & $tool plan "$work/bad.json" -Language $lang -Mailbox $box; throw 'Unexpected load' }
        catch { if ($_.Exception.Message -ne "$($words.invalid_duration) [invalid_duration]") { throw } }
    }
    $override = & $tool status -Language en -Mailbox $box | ConvertFrom-Json
    if ($override.message -ne $catalog.en.op_status) { throw 'EN override' }
    $state = & $tool status -Mailbox $box | ConvertFrom-Json
    if ($state.language -ne "es" -or $state.message -ne $catalog.es.op_status) {throw "ES session"}
    if ($state.units.Count -ne 4 -or !$state.brief.Contains('Leopard')) {throw 'Bad inventory or brief'}
    '{"shots":[{"kind":"vehicle","frame":"action","motion":"orbit","seconds":1},{"kind":"air","frame":"wide","motion":"push","seconds":1}]}' | Set-Content "$work/plan.json" -Encoding utf8
    $loaded = & $tool plan "$work/plan.json" -Mailbox $box | ConvertFrom-Json
    if ($loaded.shots.Count -ne 2) {throw 'Bad plan'}
    '{"shots":[{"kind":"vehicle","frame":"action","motion":"pull","seconds":2,"fov":40,"fov_end":26,"easing":"ease_out"}]}' | Set-Content "$work/plan prueba áéíóú.json" -Encoding utf8
    $oneShot = & $tool plan "$work/plan prueba áéíóú.json" -Mailbox $box | ConvertFrom-Json
    if ($oneShot.shots.Count -ne 1 -or $oneShot.shots[0].motion -ne 'pull' -or $oneShot.shots[0].fov_end -ne 26 -or $oneShot.shots[0].easing -ne 'ease_out') {throw 'Bad 1-shot unicode/extended plan'}
    '{"shots":[{"kind":"vehicle","frame":"action","motion":"hold","seconds":2}],"audio":{"music":"theme.wav","music_volume":0.8,"fade_in":0.2,"fade_out":0.4,"cues":[{"time":0.5,"label":"Contact","volume":1.0}]}}' | Set-Content "$work/audio-plan.json" -Encoding utf8
    $audioLoaded = & $tool plan "$work/audio-plan.json" -Mailbox $box | ConvertFrom-Json
    if (!$audioLoaded.has_audio) {throw 'Audio plan not registered'}
    '{"shots":[{"kind":"free","frame":"wide","motion":"path","spline":"catmull_rom","seconds":3,"keyframes":[{"eye":[0,4,10],"focus":[0,1,0],"fov":45,"speed":1},{"eye":[6,5,2],"focus":[2,1,0],"fov":34,"speed":0.5},{"eye":[2,3,-10],"focus":[0,1,0],"fov":28,"speed":0.25}]}]}' | Set-Content "$work/path-plan.json" -Encoding utf8
    $pathLoaded = & $tool plan "$work/path-plan.json" -Mailbox $box | ConvertFrom-Json
    if ($pathLoaded.shots[0].motion -ne 'path' -or $pathLoaded.shots[0].spline -ne 'catmull_rom' -or $pathLoaded.shots[0].keyframes.Count -ne 3) {throw 'Bad 0.4 spline path plan'}
    '{"shots":[{"kind":"vehicle","frame":"action","motion":"hold","seconds":4},{"kind":"air","frame":"wide","motion":"orbit","seconds":4,"trigger":"flyover"}],"events":{"enabled":true,"min_hold":2.0,"types":["firing","destruction","flyover"]}}' | Set-Content "$work/events-plan.json" -Encoding utf8
    $evLoaded = & $tool plan "$work/events-plan.json" -Mailbox $box | ConvertFrom-Json
    if (!$evLoaded.has_events -or $evLoaded.shots[1].trigger -ne 'flyover') {throw 'Bad 0.5 events plan'}
    $loaded = & $tool plan "$work/plan.json" -Mailbox $box | ConvertFrom-Json
    if ($loaded.shots.Count -ne 2) {throw 'Bad plan restore'}
    '{"shots":{"kind":"free","frame":"wide"}}' | Set-Content "$work/nonarray.json" -Encoding utf8
    try { & $tool plan "$work/nonarray.json" -Language en -Mailbox $box; throw 'Unexpected non-array' }
    catch { if ($_.Exception.Message -ne $catalog.en.expected_1_to_12_shots) { throw } }
    $thirteen = @{shots=@(1..13 | ForEach-Object { @{kind='free';frame='wide';seconds=1} })} | ConvertTo-Json -Compress -Depth 5
    Set-Content "$work/thirteen.json" $thirteen -Encoding utf8
    try { & $tool plan "$work/thirteen.json" -Language en -Mailbox $box; throw 'Unexpected 13 shots' }
    catch { if ($_.Exception.Message -ne $catalog.en.expected_1_to_12_shots) { throw } }
    $staleReq = Join-Path $box 'request.json'
    Set-Content $staleReq '{"stale":true}' -Encoding utf8
    (Get-Item -LiteralPath $staleReq).LastWriteTimeUtc = [DateTime]::UtcNow.AddSeconds(-20)
    $afterStale = & $tool status -Mailbox $box | ConvertFrom-Json
    if ($afterStale.result -ne 'ok') { throw 'Stale request not recovered' }
    try { & $tool status -Language en -Mailbox (Join-Path $work 'missing-mailbox'); throw 'Unexpected missing session' }
    catch { if ($_.Exception.Message -ne $catalog.en.cli_start) { throw } }
    if ($Background) {
        $preview = & $tool preview 2 -Mailbox $box | ConvertFrom-Json
        if (!$preview.allow_stills -or $preview.index -ne 2 -or !(Test-Path "$box/preview.jpg")) {throw 'No still'}
    } else {
        try { & $tool preview 1 -Mailbox $box; throw 'Unexpected access' }
        catch { if ($_.Exception.Message -notlike '*stills_disabled*') { throw } }
        try { & $tool record -Mailbox $box; throw 'Unexpected headless record' }
        catch { if ($_.Exception.Message -notlike '*no_renderer*') { throw } }
    }
    $playing = & $tool play -Mailbox $box | ConvertFrom-Json
    if (!$playing.playing) {throw 'Did not play'}
    $stopped = & $tool stop -Mailbox $box | ConvertFrom-Json
    if ($stopped.playing) {throw 'Did not stop'}
    Set-Content "$work/done.flag" 'ok'
    if (!$run.WaitForExit(12000)) {throw 'Timeout'}
} finally {
    if (!$run.HasExited) { $run.Kill(); $run.WaitForExit() }
    Get-Content "$work/qa.out","$work/qa.err" -TotalCount 40
    if ($run.HasExited) {Remove-Item -LiteralPath $exe}
}
$exitCode = $run.ExitCode
if ($null -eq $exitCode) { $run.Refresh(); $exitCode = $run.ExitCode }
if ($exitCode -ne 0 -or !(Select-String -Path "$work/qa.out" -SimpleMatch 'DTC PASS') -or (Select-String -Path "$work/qa.err" -Pattern 'ERROR')) { throw "QA failed (exit=$exitCode)" }
if ($Background -and $Ffmpeg) {
    $takeDirFile = Join-Path $work 'take_dir.txt'
    if (!(Test-Path -LiteralPath $takeDirFile)) { throw 'Missing recorded take_dir.txt' }
    $takeDir = (Get-Content -LiteralPath $takeDirFile -Raw).Trim()
    $exportTool = Join-Path $work 'mod\Export.ps1'
    $musicWav = Join-Path $work 'music.wav'
    $cueWav = Join-Path $work 'cue.wav'
    & $Ffmpeg -hide_banner -loglevel error -y -f lavfi -i 'sine=frequency=220:duration=2' -c:a pcm_s16le $musicWav
    & $Ffmpeg -hide_banner -loglevel error -y -f lavfi -i 'sine=frequency=660:duration=0.4' -c:a pcm_s16le $cueWav
    $manifestFile = Join-Path $takeDir 'take.json'
    $manifestObj = Get-Content -LiteralPath $manifestFile -Raw -Encoding UTF8 | ConvertFrom-Json
    $manifestObj.audio = @{
        music = $musicWav
        music_volume = 0.6
        fade_in = 0.1
        fade_out = 0.2
        cues = @(@{ time = 0.1; label = 'Radio'; file = $cueWav; volume = 0.9 })
    }
    [IO.File]::WriteAllText($manifestFile, ($manifestObj | ConvertTo-Json -Depth 10), [Text.UTF8Encoding]::new($false))
    $outMp4 = Join-Path $work 'tráiler español prueba.mp4'
    $exportedJson = & $exportTool -TakeDir $takeDir -Output $outMp4 -Ffmpeg $Ffmpeg -Resolution 720p -Language es
    $exported = $exportedJson | ConvertFrom-Json
    Write-Host "EXPORT_E2E: $exportedJson"
    if (!$exported.ok -or !$exported.has_audio -or !$exported.video_codec -or !$exported.audio_codec -or !(Test-Path -LiteralPath $outMp4)) {
        throw 'Export E2E validation failed'
    }
    try { & $exportTool -TakeDir $takeDir -Output $outMp4 -Ffmpeg $Ffmpeg -Language en; throw 'Unexpected overwrite' }
    catch { if ($_.Exception.Message -ne $catalog.en.cli_export_exists) { throw } }
    try { & $exportTool -TakeDir $takeDir -Output (Join-Path $work 'no.mp4') -Ffmpeg (Join-Path $work 'missing_ffmpeg.exe') -Language en; throw 'Unexpected missing ffmpeg' }
    catch { if ($_.Exception.Message -ne $catalog.en.cli_export_missing_ffmpeg) { throw } }
    Write-Host 'EXPORT_QA=PASS'
}
if ($Background -and !$NoCopyDocs) {
    foreach ($image in 'manual.jpg','agent.jpg','manual_en.jpg','agent_en.jpg') {Copy-Item "$work/$image" -Destination "$root/docs/$image" -Force}
}
