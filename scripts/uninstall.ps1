# Remove everything install.ps1 added: the scheduled task, the Startup shortcut and the app.
# Received files are never touched. Prints one JSON line.
param([string]$InstallDir = (Join-Path $env:LOCALAPPDATA 'Programs\AirDropPlus'))
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
$TaskName = 'AirDropPlus keepalive'
$removed = @()
try {
    if (Get-ScheduledTask -TaskName $TaskName -ErrorAction SilentlyContinue) {
        Unregister-ScheduledTask -TaskName $TaskName -Confirm:$false
        $removed += 'scheduled task'
    }
    Get-Process AirDropPlus -ErrorAction SilentlyContinue | Stop-Process -Force
    Start-Sleep -Milliseconds 800
    $startupDir = [Environment]::GetFolderPath('Startup')
    if ($startupDir) {
        $lnk = Join-Path $startupDir 'AirDropPlus.lnk'
        if (Test-Path -LiteralPath $lnk) { Remove-Item -LiteralPath $lnk -Force; $removed += 'startup shortcut' }
    }
    # Only the "app" folder the installer created is deleted, in case -InstallDir points somewhere shared.
    $appDir = Join-Path $InstallDir 'app'
    if (Test-Path -LiteralPath (Join-Path $appDir 'AirDropPlus.exe')) {
        Remove-Item -LiteralPath $appDir -Recurse -Force
        $removed += 'app'
    }
    [ordered]@{ ok = $true; removed = $removed } | ConvertTo-Json -Compress
} catch {
    [ordered]@{ ok = $false; removed = $removed; error = $_.Exception.Message } | ConvertTo-Json -Compress
    exit 1
}
