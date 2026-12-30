param(
    [Parameter(Mandatory)][string]$Godot,
    [string]$Background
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
$run=Start-Process -FilePath $exe -Environment @{APPDATA=$work;LOCALAPPDATA=$work} -WorkingDirectory $work -WindowStyle Hidden -ArgumentList "$flags --audio-driver Dummy --max-fps 60 --quit-after 2000" -RedirectStandardOutput "$work/qa.out" -RedirectStandardError "$work/qa.err" -PassThru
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
    if ($Background) {
        $preview = & $tool preview 2 -Mailbox $box | ConvertFrom-Json
        if (!$preview.allow_stills -or $preview.index -ne 2 -or !(Test-Path "$box/preview.jpg")) {throw 'No still'}
    } else {
        try { & $tool preview 1 -Mailbox $box; throw 'Unexpected access' }
        catch { if ($_.Exception.Message -notlike '*stills_disabled*') { throw } }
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
if ($run.ExitCode -ne 0 -or !(Select-String -Path "$work/qa.out" -SimpleMatch 'DTC PASS') -or (Select-String -Path "$work/qa.err" -Pattern 'ERROR')) { throw 'QA failed' }
if ($Background) {
    foreach ($image in 'manual.jpg','agent.jpg','manual_en.jpg','agent_en.jpg') {Copy-Item "$work/$image" -Destination "$root/docs/$image" -Force}
}
