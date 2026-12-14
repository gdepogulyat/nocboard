$ErrorActionPreference = 'Stop'

$isAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $isAdmin) {
    Write-Host "[ERROR] Run as Administrator!" -ForegroundColor Red
    Read-Host "Press Enter to exit"
    exit 1
}

if (Test-Path "C:\Program Files\Zabbix Agent 2\zabbix_agent2.conf") {
    $ZabbixDir = "C:\Program Files\Zabbix Agent 2"
    $ConfFile  = "$ZabbixDir\zabbix_agent2.conf"
    $SvcName   = "Zabbix Agent 2"
} elseif (Test-Path "C:\Program Files\Zabbix Agent\zabbix_agentd.conf") {
    $ZabbixDir = "C:\Program Files\Zabbix Agent"
    $ConfFile  = "$ZabbixDir\zabbix_agentd.conf"
    $SvcName   = "Zabbix Agent"
} else {
    Write-Host "[ERROR] Zabbix Agent not found in Program Files!" -ForegroundColor Red
    Read-Host "Press Enter to exit"
    exit 1
}

$BinDir = "$ZabbixDir\scripts"
$LhmDir = "$BinDir\LHM"

if (-not (Test-Path "$LhmDir\LibreHardwareMonitorLib.dll")) {
    New-Item -ItemType Directory -Path $LhmDir -Force | Out-Null
    Write-Host "[1/5] Downloading LibreHardwareMonitorLib 0.9.3..." -ForegroundColor Cyan
    [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
    $TmpDir = Join-Path $env:TEMP "lhm_pkg"
    if (Test-Path $TmpDir) { Remove-Item $TmpDir -Recurse -Force }
    New-Item -ItemType Directory -Path $TmpDir | Out-Null

    $Url = "https://" + "www.nuget.org" + "/api/v2/package/LibreHardwareMonitorLib/0.9.3"
    $ZipPath = Join-Path $TmpDir "lhm.zip"

    curl.exe -L -s -S $Url -o $ZipPath
    tar.exe -xf $ZipPath -C $TmpDir

    $Dll = Get-ChildItem -Path $TmpDir -Recurse -Filter "LibreHardwareMonitorLib.dll" | Where-Object { $_.FullName -like "*\lib\net472*" } | Select-Object -First 1
    if (-not $Dll) {
        $Dll = Get-ChildItem -Path $TmpDir -Recurse -Filter "LibreHardwareMonitorLib.dll" | Where-Object { $_.FullName -like "*\lib\*" } | Select-Object -First 1
    }

    if (-not $Dll) {
        Write-Host "[ERROR] Runtime LibreHardwareMonitorLib.dll not found!" -ForegroundColor Red
        Read-Host "Press Enter to exit"
        exit 1
    }

    Copy-Item -Path "$($Dll.DirectoryName)\*" -Destination $LhmDir -Force
    Remove-Item $TmpDir -Recurse -Force
} else {
    Write-Host "[1/5] LibreHardwareMonitorLib already installed, updating scripts..." -ForegroundColor Cyan
}

Write-Host "[2/5] Creating resilient sensor script get_hw.ps1..." -ForegroundColor Cyan
$SensorScript = @"
param([string]`$Metric)
`$ErrorActionPreference = 'SilentlyContinue'

`$sysSerial = `$null
`$sysTokens = @()
`$winHealth = `$null
`$diskObj = `$null

if (`$Metric -eq 'disk') {
    try {
        `$part = Get-Partition -DriveLetter C -ErrorAction Stop
        `$diskObj = Get-Disk -Number `$part.DiskNumber -ErrorAction Stop
        `$winHealth = `$diskObj.HealthStatus
        if (`$diskObj.SerialNumber) { `$sysSerial = `$diskObj.SerialNumber.Trim() }
        `$sysTokens = (`$diskObj.FriendlyName -replace 'NVMe|SCSI|Disk|Device|ATA', '' -split '\s+') | Where-Object { `$_.Length -ge 3 }
    } catch {}
}

function Get-HealthFromHw(`$hwItem) {
    `$hwItem.Update()
    `$sp = `$null
    foreach (`$s in `$hwItem.Sensors) {
        if (`$s.SensorType -eq 'Level') {
            if (`$s.Name -eq 'Percentage Used' -and `$s.Value -ge 0) { return [math]::Round(100 - `$s.Value, 0) }
            if (`$s.Name -match 'Remaining Life|Health|Wear' -and `$s.Value -ge 0) { return [math]::Round(`$s.Value, 0) }
            if (`$s.Name -eq 'Available Spare' -and `$s.Value -ge 0 -and `$sp -eq `$null) { `$sp = [math]::Round(`$s.Value, 0) }
        }
    }
    return `$sp
}

`$val = `$null
`$fallbackTemp = `$null
`$fallbackDisk = `$null

# 1. Primary method: LibreHardwareMonitorLib
try {
    Add-Type -Path "$LhmDir\LibreHardwareMonitorLib.dll" -ErrorAction Stop
    `$comp = New-Object LibreHardwareMonitor.Hardware.Computer
    if (`$Metric -eq 'disk') { `$comp.IsStorageEnabled = `$true }
    if (`$Metric -eq 'temp') { `$comp.IsCpuEnabled = `$true; `$comp.IsMotherboardEnabled = `$true }
    `$comp.Open()

    foreach (`$hw in `$comp.Hardware) {
        if (`$Metric -eq 'temp') {
            `$hw.Update()
            foreach (`$sub in `$hw.SubHardware) { `$sub.Update() }
            `$all = @(`$hw.Sensors) + @(`$hw.SubHardware | ForEach-Object { `$_.Sensors })
            foreach (`$s in `$all) {
                if (`$s.SensorType -eq 'Temperature' -and `$s.Value -gt 0 -and `$s.Value -lt 130) {
                    if (`$s.Name -match 'Package|Tctl|Tdie|Core Average|CPU') { `$val = [math]::Round(`$s.Value, 1); break }
                    if (`$fallbackTemp -eq `$null) { `$fallbackTemp = [math]::Round(`$s.Value, 1) }
                }
            }
            if (`$val -ne `$null) { break }
        }

        if (`$Metric -eq 'disk') {
            `$hVal = Get-HealthFromHw `$hw
            if (`$hVal -ne `$null) {
                if (`$fallbackDisk -eq `$null) { `$fallbackDisk = `$hVal }
                `$isMatch = `$false
                if (`$sysSerial -and (`$hw.Identifier.ToString() -match [regex]::Escape(`$sysSerial) -or (`$hw | Get-Member -Name SerialNumber -ErrorAction SilentlyContinue) -and `$hw.SerialNumber -like "*`$sysSerial*")) {
                    `$isMatch = `$true
                }
                if (-not `$isMatch -and `$sysTokens.Count -gt 0) {
                    `$matchedCount = (`$sysTokens | Where-Object { `$hw.Name -like "*`$_*" }).Count
                    if (`$matchedCount -ge 1) { `$isMatch = `$true }
                }
                if (`$isMatch) { `$val = `$hVal; break }
            }
        }
    }
    `$comp.Close()
} catch {}

# 2. Fallback for CPU Temp: WMI ACPI Thermal Zones
if (`$val -eq `$null -and `$Metric -eq 'temp') { `$val = `$fallbackTemp }
if (`$val -eq `$null -and `$Metric -eq 'temp') {
    try {
        `$wmiTemps = Get-CimInstance -Namespace root/WMI -ClassName MSAcpi_ThermalZoneTemperature -ErrorAction Stop |
            ForEach-Object { [math]::Round((`$_.CurrentTemperature - 2732) / 10, 1) } |
            Where-Object { `$_ -gt 20 -and `$_ -lt 125 }
        if (`$wmiTemps) {
            `$val = (`$wmiTemps | Measure-Object -Maximum).Maximum
        }
    } catch {}
}

# 3. Fallback for Disk Health: Windows Storage Reliability Counter & HealthStatus
if (`$val -eq `$null -and `$Metric -eq 'disk') { `$val = `$fallbackDisk }
if (`$val -eq `$null -and `$Metric -eq 'disk' -and `$diskObj) {
    try {
        `$rel = `$diskObj | Get-StorageReliabilityCounter -ErrorAction Stop
        if (`$rel.Wear -ne `$null -and `$rel.Wear -ge 0 -and `$rel.Wear -le 100) {
            `$val = [math]::Round(100 - `$rel.Wear, 0)
        }
    } catch {}
}
if (`$val -eq `$null -and `$Metric -eq 'disk' -and `$winHealth) {
    if (`$winHealth -eq 'Healthy') { `$val = 101 } else { `$val = 102 }
}

if (`$val -ne `$null) { `$val.ToString([System.Globalization.CultureInfo]::InvariantCulture) } else { "-1" }
"@
Set-Content -Path "$BinDir\get_hw.ps1" -Value $SensorScript -Encoding ASCII

Write-Host "[3/5] Updating Zabbix config safely..." -ForegroundColor Cyan
$Lines = Get-Content -Path $ConfFile | Where-Object {
    $_ -notmatch '^Timeout=' -and
    $_ -notmatch '^UserParameter=custom\.cpu\.temp' -and
    $_ -notmatch '^UserParameter=custom\.disk\.health'
}
$NewLines = $Lines + @(
    "Timeout=20",
    "UserParameter=custom.cpu.temp,powershell.exe -NoProfile -ExecutionPolicy Bypass -File `"$BinDir\get_hw.ps1`" temp",
    "UserParameter=custom.disk.health,powershell.exe -NoProfile -ExecutionPolicy Bypass -File `"$BinDir\get_hw.ps1`" disk"
)
Set-Content -Path $ConfFile -Value $NewLines -Encoding ASCII

Write-Host "[4/5] Opening Firewall port 10050..." -ForegroundColor Cyan
netsh advfirewall firewall delete rule name="Zabbix Agent 10050" >$null 2>&1
netsh advfirewall firewall add rule name="Zabbix Agent 10050" dir=in action=allow protocol=TCP localport=10050 | Out-Null

Write-Host "[5/5] Restarting service $SvcName..." -ForegroundColor Cyan
Restart-Service -Name $SvcName -Force

Write-Host "`n[DONE] Testing sensors (OS Disk C:):" -ForegroundColor Green
Write-Host -NoNewline "CPU Temp (C): "
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$BinDir\get_hw.ps1" temp
Write-Host -NoNewline "OS Disk Health (101=OK, 102=FAIL): "
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$BinDir\get_hw.ps1" disk

Read-Host "`nPress Enter to exit"
