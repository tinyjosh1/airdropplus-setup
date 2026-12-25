# Install and configure AirDropPlus (https://github.com/yeyt97/AirDropPlus) on Windows.
# iPhone -> PC photo/file transfer through an iOS Shortcut, over the local network.
#
#   powershell -NoProfile -ExecutionPolicy Bypass -File install.ps1 [options]
#
#   -SavePath <dir>     Where received files go. Default: Pictures\iPhone
#   -Key <digits>       6-12 digits, not starting with 0. Default: keep the current key, else a random 8-digit key
#   -Port <n>           Default: 53843
#   -Language en|zh|ru  App language. Default: the Windows display language, else English
#   -KeepAlive          Add a scheduled task that reopens the app within 5 minutes if it exits
#   -Latest             Install the newest upstream release instead of the pinned, checksum-verified one
#   -NoStartup          Do not start with Windows
#   -NoLaunch           Install only
#
# Prints one JSON line: { ok: true, savePath, key, port, ips, httpStatus, ... } or { ok: false, error }.
# This file is ASCII-only on purpose: Windows PowerShell 5.1 misreads UTF-8 without a BOM.
param(
    [string]$InstallDir = (Join-Path $env:LOCALAPPDATA 'Programs\AirDropPlus'),
    [string]$SavePath = (Join-Path ([Environment]::GetFolderPath('MyPictures')) 'iPhone'),
    [ValidatePattern('^[1-9][0-9]{5,11}$')][string]$Key,
    [ValidateRange(1024, 65535)][int]$Port = 53843,
    [ValidateSet('en', 'zh', 'ru')][string]$Language,
    [switch]$KeepAlive,
    [switch]$Latest,
    [switch]$NoStartup,
    [switch]$NoLaunch
)
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

$Repo = 'yeyt97/AirDropPlus'
$PinnedTag = 'v1.5.2'
$PinnedSha256 = '6589839A6CC41ED320D689DB331AB5A5B907079F07DC7644ABD45B6AA5446F1C'
$TaskName = 'AirDropPlus keepalive'

function Out-Result($obj) { $obj | ConvertTo-Json -Compress -Depth 5 }

function Get-IniValue([string]$Path, [string]$Name) {
    if (-not (Test-Path -LiteralPath $Path)) { return $null }
    $m = [regex]::Match([IO.File]::ReadAllText($Path), "(?m)^$Name[ \t]*=[ \t]*([^\r\n]*)")
    if ($m.Success) { return $m.Groups[1].Value.Trim() }
}

function Set-IniValue([string]$Text, [string]$Name, [string]$Value) {
    # A script block, not a replacement string, so "$" in a folder name stays literal.
    $line = "$Name = $Value"
    return [regex]::Replace($Text, "(?m)^$Name[ \t]*=[^\r\n]*", [Text.RegularExpressions.MatchEvaluator] { param($m) $line })
}

function New-RandomKey {
    # Eight digits. The first is 1-9 so nothing can strip a leading zero.
    $bytes = New-Object byte[] 4
    $rng = [Security.Cryptography.RandomNumberGenerator]::Create()
    $rng.GetBytes($bytes)
    $rng.Dispose()
    return [string](10000000 + ([BitConverter]::ToUInt32($bytes, 0) % 90000000))
}

function Test-PortInUse([int]$Number) {
    $client = New-Object Net.Sockets.TcpClient
    try { $client.Connect('127.0.0.1', $Number); return $true } catch { return $false } finally { $client.Close() }
}

$tmp = $null
$failed = $false
try {
    # 1. Download into a new, empty temp folder and verify the checksum.
    $tag = $PinnedTag
    $zipUrl = "https://github.com/$Repo/releases/download/$PinnedTag/$PinnedTag.zip"
    if ($Latest) {
        $rel = Invoke-RestMethod "https://api.github.com/repos/$Repo/releases/latest" -Headers @{ 'User-Agent' = 'airdropplus-setup' }
        $asset = @($rel.assets | Where-Object { $_.name -like '*.zip' })[0]
        if (-not $asset) { throw "The latest release ($($rel.tag_name)) has no zip file" }
        $tag = $rel.tag_name
        $zipUrl = $asset.browser_download_url
    }
    $tmp = Join-Path ([IO.Path]::GetTempPath()) ('adp-' + [guid]::NewGuid().ToString('N').Substring(0, 8))
    New-Item -ItemType Directory $tmp | Out-Null
    $zip = Join-Path $tmp 'release.zip'
    Invoke-WebRequest $zipUrl -OutFile $zip -UseBasicParsing
    $sha256 = (Get-FileHash $zip -Algorithm SHA256).Hash
    $verified = $sha256 -eq $PinnedSha256
    if (-not $Latest -and -not $verified) { throw "Checksum mismatch for $zipUrl (got $sha256). Nothing was installed." }

    # 2. Unpack in the temp folder, so nothing reaches the install folder before the scan.
    $unpacked = Join-Path $tmp 'x'
    Expand-Archive $zip -DestinationPath $unpacked -Force
    $newExe = Get-ChildItem $unpacked -Recurse -Filter 'AirDropPlus.exe' | Select-Object -First 1
    if (-not $newExe) { throw "AirDropPlus.exe not found in $zipUrl" }
    $newIni = Get-ChildItem $newExe.DirectoryName -Recurse -Filter 'config.ini' | Select-Object -First 1
    if (-not $newIni) { throw "config.ini not found in $zipUrl" }

    # 3. Scan with Microsoft Defender when it is the active antivirus.
    $scan = 'skipped (Microsoft Defender is not active)'
    $defenderOn = $false
    try { $defenderOn = [bool](Get-MpComputerStatus).AntivirusEnabled } catch { }
    $mp = Join-Path $env:ProgramFiles 'Windows Defender\MpCmdRun.exe'
    if ($defenderOn -and (Test-Path -LiteralPath $mp)) {
        $out = & $mp -Scan -ScanType 3 -File $newExe.DirectoryName -DisableRemediation | Out-String
        if ($LASTEXITCODE -ne 0) { throw "The Defender scan did not come back clean. Nothing was installed. $out" }
        $scan = 'no threats'
    }

    # 4. Stop a running copy, remember its key, then copy the new files in.
    $appDir = Join-Path $InstallDir 'app'
    $exe = Join-Path $appDir 'AirDropPlus.exe'
    $ini = Join-Path $appDir $newIni.FullName.Substring($newExe.DirectoryName.Length + 1)
    if (Get-ScheduledTask -TaskName $TaskName -ErrorAction SilentlyContinue) { Disable-ScheduledTask -TaskName $TaskName | Out-Null }
    Get-Process AirDropPlus -ErrorAction SilentlyContinue | Stop-Process -Force
    Start-Sleep -Milliseconds 800
    if (Test-PortInUse $Port) { throw "Port $Port is used by another program. Run again with -Port <number>." }

    $keySource = 'given'
    if (-not $Key) {
        $oldKey = Get-IniValue $ini 'key'
        if ($oldKey -match '^[1-9][0-9]{5,11}$' -and $oldKey -ne '123456') { $Key = $oldKey; $keySource = 'kept' }
        else { $Key = New-RandomKey; $keySource = 'new' }
    }
    New-Item -ItemType Directory -Force $appDir | Out-Null
    Get-ChildItem -LiteralPath $newExe.DirectoryName | Copy-Item -Destination $appDir -Recurse -Force

    # 5. Configure. Written as UTF-8 WITHOUT a BOM: Python's configparser cannot read the file otherwise.
    if (-not $Language) {
        $Language = (Get-UICulture).TwoLetterISOLanguageName
        if ($Language -notin 'en', 'zh', 'ru') { $Language = 'en' }
    }
    New-Item -ItemType Directory -Force $SavePath | Out-Null
    $SavePath = (Resolve-Path -LiteralPath $SavePath).ProviderPath
    $text = [IO.File]::ReadAllText($ini)
    $text = Set-IniValue $text 'key' $Key
    $text = Set-IniValue $text 'save_path' $SavePath.Replace('%', '%%')   # configparser treats "%" as special
    $text = Set-IniValue $text 'port' $Port
    $text = Set-IniValue $text 'language' $Language
    [IO.File]::WriteAllText($ini, $text, (New-Object Text.UTF8Encoding $false))

    # 6. Start with Windows (per-user Startup folder, no admin rights).
    $startup = 'skipped'
    if (-not $NoStartup) {
        $startup = Join-Path ([Environment]::GetFolderPath('Startup')) 'AirDropPlus.lnk'
        $lnk = (New-Object -ComObject WScript.Shell).CreateShortcut($startup)
        $lnk.TargetPath = $exe
        $lnk.WorkingDirectory = $appDir
        $lnk.Save()
    }

    # 7. Launch and wait for the local server to answer.
    $http = 'not launched'
    if (-not $NoLaunch) {
        Start-Process $exe -WorkingDirectory $appDir
        $http = 'no answer'
        for ($i = 0; $i -lt 20; $i++) {
            Start-Sleep -Seconds 1
            try { $http = (Invoke-WebRequest "http://127.0.0.1:$Port/" -UseBasicParsing -TimeoutSec 3).StatusCode; break } catch { }
        }
    }

    # 8. Optional watchdog: every 5 minutes, reopen the app if it is not running.
    $watchdog = 'off'
    if ($KeepAlive) {
        $vbs = Join-Path $appDir 'keepalive.vbs'
        Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'keepalive.vbs') -Destination $vbs -Force
        $action = New-ScheduledTaskAction -Execute (Join-Path $env:SystemRoot 'System32\wscript.exe') -Argument "//B //Nologo `"$vbs`""
        $trigger = New-ScheduledTaskTrigger -Once -At (Get-Date).AddMinutes(5) -RepetitionInterval (New-TimeSpan -Minutes 5)
        $settings = New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries -StartWhenAvailable
        Register-ScheduledTask -TaskName $TaskName -Action $action -Trigger $trigger -Settings $settings -Force | Out-Null
        $watchdog = $TaskName
    } elseif (Get-ScheduledTask -TaskName $TaskName -ErrorAction SilentlyContinue) {
        Unregister-ScheduledTask -TaskName $TaskName -Confirm:$false
    }

    # 9. LAN addresses the iPhone can use (no loopback, link-local or virtual adapters).
    $ips = @(Get-NetIPAddress -AddressFamily IPv4 -ErrorAction SilentlyContinue |
        Where-Object { $_.IPAddress -notlike '127.*' -and $_.IPAddress -notlike '169.254.*' -and $_.InterfaceAlias -notmatch 'vEthernet|VirtualBox|VMware|Loopback|Tailscale|ZeroTier' } |
        ForEach-Object { [ordered]@{ adapter = $_.InterfaceAlias; ip = $_.IPAddress } })
    $profiles = @(Get-NetConnectionProfile -ErrorAction SilentlyContinue | ForEach-Object { "$($_.InterfaceAlias)=$($_.NetworkCategory)" })

    Out-Result ([ordered]@{
        ok = $true; version = $tag; sha256 = $sha256; checksumVerified = $verified; defender = $scan
        exe = $exe; config = $ini; savePath = $SavePath; key = $Key; keySource = $keySource; port = $Port; language = $Language
        ips = $ips; networkProfiles = $profiles; startup = $startup; keepAlive = $watchdog; httpStatus = $http
    })
} catch {
    $failed = $true
    Out-Result ([ordered]@{ ok = $false; error = $_.Exception.Message })
} finally {
    if ($tmp) { Remove-Item -LiteralPath $tmp -Recurse -Force -ErrorAction SilentlyContinue }
}
if ($failed) { exit 1 }
