[CmdletBinding()]
param(
    [Parameter(Position=0)][string]$Action = 'help',
    [Parameter(Position=1)][string]$Plan,
    [string]$Mailbox = (Join-Path $env:APPDATA 'Godot\app_userdata\Defilade\defilade_trailer_creator'),
    [string]$Language = 'auto'
)
$ErrorActionPreference = 'Stop'
$catalog = Get-Content -LiteralPath (Join-Path $PSScriptRoot 'locales.json') -Raw -Encoding UTF8 | ConvertFrom-Json
$sessionFile = Join-Path $Mailbox 'session.json'
$meta = $null
if (Test-Path -LiteralPath $sessionFile) {
    try { $meta = Get-Content -LiteralPath $sessionFile -Raw -Encoding UTF8 | ConvertFrom-Json }
    catch { $meta = $null }
}
$locale = (Get-UICulture).TwoLetterISOLanguageName
if ($meta -and $meta.language -in 'en','es') { $locale = $meta.language }
if ($Language -in 'en','es') { $locale = $Language.ToLowerInvariant() }
if ($locale -ne 'es') { $locale = 'en' }
$words = $catalog.$locale
if ($Language -notin 'auto','en','es') { throw $words.cli_language }
if ($Action -eq 'help') { return $words.cli_help }
if ($Action -notin 'status','plan','play','record','stop','preview','export') { throw "$($words.unknown_command). $($words.cli_help)" }
if ($Action -eq 'export') {
    $exportScript = Join-Path $PSScriptRoot 'Export.ps1'
    $exportArgs = @{ Mailbox = $Mailbox; Language = $Language }
    if ($Plan) { $exportArgs.TakeDir = $Plan }
    return (& $exportScript @exportArgs)
}
if (!(Test-Path -LiteralPath $sessionFile)) { throw $words.cli_start }
$session = $meta.session
if ($session -notmatch '^[0-9a-f]{24}$') { throw $words.cli_session }
$request = @{session=$session; id=[Guid]::NewGuid().ToString('N'); op=$Action.ToLowerInvariant()}
if ($Action -eq 'preview') {
    if ($Plan -notmatch '^([1-9]|1[0-2])$') { throw $words.cli_preview }
    $request.index = [int]$Plan
}
if ($Action -eq 'plan') {
    try {
        $file = Get-Item -LiteralPath $Plan
        if ($file.PSIsContainer -or $file.Length -gt 32768) { throw $words.cli_plan }
        $data = Get-Content -LiteralPath $Plan -Raw -Encoding UTF8 | ConvertFrom-Json
    } catch { throw $words.cli_plan }
    if ($null -eq $data -or $null -eq $data.shots -or $data.shots -isnot [array]) { throw $words.expected_1_to_12_shots }
    [object[]]$shotsArray = @($data.shots)
    if ($shotsArray.Count -lt 1 -or $shotsArray.Count -gt 12) { throw $words.expected_1_to_12_shots }
    $request.shots = [object[]]$shotsArray
    if ($null -ne $data.audio) { $request.audio = $data.audio }
    if ($null -ne $data.events) { $request.events = $data.events }
}
$encoding = [Text.UTF8Encoding]::new($false)
$payload = $request | ConvertTo-Json -Compress -Depth 10
if ($encoding.GetByteCount($payload) -gt 32768) { throw $words.cli_limit }
$temp = Join-Path $Mailbox ($request.id + '.tmp')
$target = Join-Path $Mailbox 'request.json'
$response = Join-Path $Mailbox 'response.json'
try {
    [IO.File]::WriteAllText($temp, $payload, $encoding)
    if (Test-Path -LiteralPath $target) {
        $existing = Get-Item -LiteralPath $target -ErrorAction Stop
        if (([DateTime]::UtcNow - $existing.LastWriteTimeUtc).TotalSeconds -gt 10) {
            Remove-Item -LiteralPath $target -Force -ErrorAction Stop
        } else {
            throw $words.cli_wait
        }
    }
    [IO.File]::Move($temp,$target)
} catch { throw $words.cli_wait }
finally { if (Test-Path -LiteralPath $temp) { Remove-Item -LiteralPath $temp } }
$until = [DateTime]::UtcNow.AddSeconds(6)
do {
    Start-Sleep -Milliseconds 80
    if (!(Test-Path -LiteralPath $sessionFile)) { throw $words.cli_disconnect }
    if (!(Test-Path -LiteralPath $response)) { continue }
    try { $json = [IO.File]::ReadAllText($response,$encoding); $reply = $json | ConvertFrom-Json }
    catch { continue }
    if ($reply.id -eq $request.id -and $reply.session -eq $session) {
        if ($reply.result -ne 'ok') {
            $code = $reply.result
            $message = $words.$code
            if (!$message) { $message = $words.unknown_command }
            throw "$message [$code]"
        }
        if ($Language -ne 'auto') {
            $key = 'op_' + $request.op
            $reply.message = $words.$key
            return ($reply | ConvertTo-Json -Compress -Depth 10)
        }
        return $json
    }
} while ([DateTime]::UtcNow -lt $until)
throw $words.cli_timeout
