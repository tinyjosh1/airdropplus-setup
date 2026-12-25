# End-to-end test on real Windows: install, send a file the way the iPhone Shortcut does,
# reinstall, watchdog, uninstall. Uses the real Startup folder and scheduled task, so run it
# on a throwaway machine (CI), not on a PC that already uses AirDropPlus.
$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot
$work = Join-Path $env:TEMP ('adp-test-' + [guid]::NewGuid().ToString('N').Substring(0, 8))
$inst = Join-Path $work 'inst'
$save = Join-Path $work ('100% $1 photos ' + [char]0x7167 + [char]0x7247)   # "%", "$1", spaces and Chinese
$task = 'AirDropPlus keepalive'

function Assert($cond, $what) { if (-not $cond) { throw "FAILED: $what" }; Write-Host "ok - $what" }
function Send($Key, $File) {
    # curl.exe, because Windows PowerShell 5.1 has no multipart upload
    & curl.exe -s -H "Authorization: $Key" -H 'ShortcutVersion: 1.5.2' -F "file=@$File" 'http://127.0.0.1:53843/file' | ConvertFrom-Json
}

$r = & "$root\scripts\install.ps1" -InstallDir $inst -SavePath $save -KeepAlive | ConvertFrom-Json
$r | Select-Object * -ExcludeProperty key | Format-List | Out-String | Write-Host
Assert $r.ok "install: $($r.error)"
Assert $r.checksumVerified 'checksum verified'
Assert ($r.httpStatus -eq 200) 'server answers'
Assert ($r.key -match '^[1-9][0-9]{7}$') 'random 8-digit key'
Assert ([IO.File]::ReadAllBytes($r.config)[0] -eq [byte][char]'[') 'config has no BOM'
Assert (Test-Path -LiteralPath $r.startup) 'startup shortcut exists'

$src = Join-Path $work 'sample.pdf'
[IO.File]::WriteAllBytes($src, (New-Object byte[] 500000))
Assert (Send $r.key $src).success 'upload accepted'
$got = Join-Path $save 'sample.pdf'
Assert ((Get-FileHash -LiteralPath $got).Hash -eq (Get-FileHash $src).Hash) 'received file is identical'
Assert (-not (Send '11111111' $src).success) 'wrong key rejected'

Get-Process AirDropPlus | Stop-Process -Force
Start-Sleep 2
Start-ScheduledTask -TaskName $task
for ($i = 0; $i -lt 20 -and -not (Get-Process AirDropPlus -ErrorAction SilentlyContinue); $i++) { Start-Sleep 1 }
Assert (Get-Process AirDropPlus -ErrorAction SilentlyContinue) 'watchdog reopens the app'

$r2 = & "$root\scripts\install.ps1" -InstallDir $inst -SavePath $save | ConvertFrom-Json
Assert ($r2.ok -and $r2.key -eq $r.key) 'reinstall keeps the key'
Assert (-not (Get-ScheduledTask -TaskName $task -ErrorAction SilentlyContinue)) 'reinstall without -KeepAlive removes the task'

$u = & "$root\scripts\uninstall.ps1" -InstallDir $inst | ConvertFrom-Json
Assert $u.ok "uninstall: $($u.error)"
Assert (-not (Test-Path -LiteralPath $r.exe)) 'app removed'
Assert (-not (Test-Path -LiteralPath $r.startup)) 'startup shortcut removed'
Assert (Test-Path -LiteralPath $got) 'received files kept'
Remove-Item -LiteralPath $work -Recurse -Force
Write-Host 'All checks passed.'
