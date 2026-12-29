$ErrorActionPreference = "SilentlyContinue"
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

Write-Host "[1/6] Adding Windows Defender exclusions & cleaning blocked driver..." -ForegroundColor Cyan
$BaseDir = "C:\Program Files\Zabbix Agent\scripts"
if (-not (Test-Path $BaseDir)) { New-Item -ItemType Directory -Path $BaseDir -Force | Out-Null }
Add-MpPreference -ExclusionPath $BaseDir
Add-MpPreference -ExclusionPath "$env:TEMP"
Add-MpPreference -ExclusionProcess "powershell.exe"
Add-MpPreference -ExclusionProcess "zabbix_agentd.exe"
sc.exe stop LibreHardwareMonitorLib | Out-Null
sc.exe delete LibreHardwareMonitorLib | Out-Null
sc.exe stop WinRing0_1_2_0 | Out-Null
sc.exe delete WinRing0_1_2_0 | Out-Null

Write-Host "[2/6] Installing PawnIO & LibreHardwareMonitorLib..." -ForegroundColor Cyan
$ZipPath = "$env:TEMP\LHM.zip"
$ExtractPath = "$env:TEMP\LHM_Extract"
Invoke-WebRequest -Uri "https://github.com/LibreHardwareMonitor/LibreHardwareMonitor/releases/latest/download/LibreHardwareMonitor.zip" -OutFile $ZipPath -UseBasicParsing
if (Test-Path $ExtractPath) { Remove-Item $ExtractPath -Recurse -Force }
Expand-Archive -Path $ZipPath -DestinationPath $ExtractPath -Force
$PawnSetup = Get-ChildItem -Path $ExtractPath -Filter "PawnIO_setup.exe" -Recurse | Select-Object -First 1
if ($PawnSetup) {
    Start-Process -FilePath $PawnSetup.FullName -ArgumentList "-install","-silent" -Wait
} elseif (-not (Test-Path "C:\Program Files\PawnIO\PawnIO.sys")) {
    $PawnUrl = "https://github.com/namazso/PawnIO.Setup/releases/latest/download/PawnIO_setup.exe"
    $PawnTmp = "$env:TEMP\PawnIO_setup.exe"
    Invoke-WebRequest -Uri $PawnUrl -OutFile $PawnTmp -UseBasicParsing
    if (Test-Path $PawnTmp) {
        Start-Process -FilePath $PawnTmp -ArgumentList "-install","-silent" -Wait
        Remove-Item $PawnTmp -Force
    }
}
Get-ChildItem -Path $ExtractPath -Filter "*.dll" -Recurse | ForEach-Object {
    Copy-Item $_.FullName -Destination "$BaseDir\$($_.Name)" -Force
    Unblock-File -Path "$BaseDir\$($_.Name)"
}
Remove-Item $ZipPath, $ExtractPath -Recurse -Force

Write-Host "[3/6] Creating sensor script get_hw.ps1..." -ForegroundColor Cyan
$HwScript = @'
param([string]$Mode = "temp", [string]$Arg1 = "")
$ErrorActionPreference = "SilentlyContinue"

$BaseDir = "C:\Program Files\Zabbix Agent\scripts"
$DllPath = "$BaseDir\LibreHardwareMonitorLib.dll"
$CacheFile = "$BaseDir\hw_cache.json"
$CACHE_TTL = 360

function Get-CpuTemp {
    if (-not (Test-Path $DllPath)) { return 0 }
    try {
        Add-Type -Path $DllPath
        $pc = New-Object LibreHardwareMonitor.Hardware.Computer
        $pc.IsCpuEnabled = $true
        $pc.Open()
        $maxTemp = 0
        foreach ($hw in $pc.Hardware) {
            if ($hw.HardwareType -eq [LibreHardwareMonitor.Hardware.HardwareType]::Cpu) {
                $hw.Update()
                foreach ($s in $hw.Sensors) {
                    if ($s.SensorType -eq [LibreHardwareMonitor.Hardware.SensorType]::Temperature -and $s.Value -gt 0 -and $s.Value -lt 130) {
                        if ($s.Value -gt $maxTemp) { $maxTemp = [math]::Round($s.Value, 1) }
                    }
                }
                foreach ($sub in $hw.SubHardware) {
                    $sub.Update()
                    foreach ($s in $sub.Sensors) {
                        if ($s.SensorType -eq [LibreHardwareMonitor.Hardware.SensorType]::Temperature -and $s.Value -gt 0 -and $s.Value -lt 130) {
                            if ($s.Value -gt $maxTemp) { $maxTemp = [math]::Round($s.Value, 1) }
                        }
                    }
                }
            }
        }
        $pc.Close()
        if ($maxTemp -le 0) {
            $tz = Get-WmiObject MSAcpi_ThermalZoneTemperature -Namespace "root/wmi" | Select-Object -First 1
            if ($tz -and $tz.CurrentTemperature -gt 2732) {
                $maxTemp = [math]::Round(($tz.CurrentTemperature - 2732) / 10.0, 1)
            }
        }
        return $maxTemp
    } catch { return 0 }
}

function Get-HddSmartStatus {
    param([int]$DiskNumber)
    $status = 101
    try {
        $attrs = Get-CimInstance -Namespace "Root\Microsoft\Windows\Storage" -ClassName "MSFT_DiskSmartData" | Where-Object { $_.DiskNumber -eq $DiskNumber }
        if (-not $attrs) { return $status }
        foreach ($a in $attrs) {
            $id = [int]$a.AttributeId
            $raw = 0
            if ($a.RawValues) {
                $rv = $a.RawValues
                if ($rv -is [byte[]] -and $rv.Count -ge 4) {
                    $raw = [int]$rv[0] + ([int]$rv[1] * 256) + ([int]$rv[2] * 65536) + ([int]$rv[3] * 16777216)
                }
            } elseif ($a.RawValue) {
                $raw = [int]$a.RawValue
            }
            $cur = [int]$a.CurrentValue
            $thr = [int]$a.Threshold
            if ($id -eq 5) { if ($thr -gt 0 -and $cur -lt $thr) { return 102 }; if ($raw -gt 0) { $status = 103 } }
            if ($id -eq 187) { if ($raw -gt 0) { return 102 } }
            if ($id -eq 188) { if ($raw -gt 100) { if ($status -eq 101) { $status = 103 } } }
            if ($id -eq 196) { if ($raw -gt 10) { if ($status -eq 101) { $status = 103 } } }
            if ($id -eq 197) { if ($raw -gt 0) { $status = 103 }; if ($thr -gt 0 -and $cur -lt $thr) { return 102 } }
            if ($id -eq 198) { if ($raw -gt 0) { return 102 } }
        }
    } catch {}
    return $status
}

function Update-DiskCache {
    if (-not (Test-Path $DllPath)) { return $null }
    try {
        Add-Type -Path $DllPath
        $pc = New-Object LibreHardwareMonitor.Hardware.Computer
        $pc.IsStorageEnabled = $true
        $pc.Open()
        $storageList = @()
        foreach ($hw in $pc.Hardware) {
            if ($hw.HardwareType -eq [LibreHardwareMonitor.Hardware.HardwareType]::Storage) {
                $hw.Update()
                $life = -1
                $fail = $false
                foreach ($s in $hw.Sensors) {
                    if ($s.SensorType -eq [LibreHardwareMonitor.Hardware.SensorType]::Level) {
                        if ($s.Name -match "Life|Remaining|Wear|Health|Available Spare|Percentage Used") {
                            if ($s.Value -ne $null -and $s.Value -ge 0 -and $s.Value -le 100) {
                                if ($s.Name -match "Percentage Used|Wear Level") {
                                    $life = [math]::Round(100 - $s.Value, 0)
                                } else {
                                    $life = [math]::Round($s.Value, 0)
                                }
                            }
                        }
                    }
                    if ($s.Name -match "Critical Warning|Failed" -and $s.Value -gt 0) { $fail = $true }
                }
                $val = 101
                if ($fail) { $val = 102 }
                elseif ($life -ge 0) { $val = $life }
                $storageList += @{
                    Name = "$($hw.Name)".Trim()
                    NormName = ("$($hw.Name)" -replace '[^a-zA-Z0-9]', '').ToUpper()
                    Id = "$($hw.Identifier)".Trim()
                    Val = $val
                    HasLife = ($life -ge 0)
                }
            }
        }
        $pc.Close()

        $physDisks = @{}
        try {
            foreach ($pd in Get-PhysicalDisk) {
                $dn = [int]$pd.DeviceId
                $mt = "$($pd.MediaType)".ToUpper()
                $physDisks[$dn] = @{
                    Type = $mt
                    Friendly = "$($pd.FriendlyName)".Trim()
                }
            }
        } catch {}

        $sysDiskIdx = -1
        $sysDrive = ($env:SystemDrive -replace ':','').ToUpper()
        if (-not $sysDrive) { $sysDrive = "C" }
        $links = Get-WmiObject Win32_LogicalDiskToPartition
        foreach ($l in $links) {
            if ($l.Dependent -match "DeviceID=`"$sysDrive`:`"") {
                if ($l.Antecedent -match "Disk #(\d+)") {
                    $sysDiskIdx = [int]$matches[1]
                    break
                }
            }
        }
        $wmiDisks = Get-WmiObject Win32_DiskDrive | Where-Object { $_.InterfaceType -ne "USB" -and $_.Model -notmatch "Virtual|VMware|VBOX|QEMU|Msft" } | Sort-Object Index
        if ($sysDiskIdx -lt 0 -and $wmiDisks) {
            $sysDiskIdx = [int]($wmiDisks | Select-Object -First 1).Index
        }

        $rawDisks = @()
        foreach ($d in $wmiDisks) {
            $idx = [int]$d.Index
            $model = "$($d.Model)".Trim()
            $normModel = ($model -replace '[^a-zA-Z0-9]', '').ToUpper()
            $isSys = ($idx -eq $sysDiskIdx)

            $matchedSt = $null
            foreach ($st in $storageList) {
                if ($st.Id -match "/$idx$") { $matchedSt = $st; break }
            }
            if (-not $matchedSt -and $normModel) {
                foreach ($st in $storageList) {
                    if ($st.NormName -and ($st.NormName.Contains($normModel) -or $normModel.Contains($st.NormName))) {
                        $matchedSt = $st; break
                    }
                }
            }

            $isSsd = $false
            if ($physDisks.ContainsKey($idx)) {
                if ($physDisks[$idx].Type -eq "SSD") { $isSsd = $true }
                elseif ($physDisks[$idx].Type -eq "HDD") { $isSsd = $false }
            }
            if ($model -match "SSD|NVMe|M\.2|WDS\d|SA400|SUV\d|KC\d|A2000|A400|MX500|BX500|MZ-|850|860|870|960|970|980|990|SPCC|SU630|SU650|SU800|SX8200|AS350|AS340|GP-GSTFS|PATRIOT|KINGSTON|CRUCIAL|SAMSUNG|ADATA|TEAMGROUP|INTEL SSD|MICRON|WD_BLACK|WD_BLUE.*SSD") {
                $isSsd = $true
            }
            if ($model -match "ST\d{3,4}DM|ST\d{3,4}DX|ST\d{3,4}VN|ST\d{3,4}VX|WD\d{2,4}EZ|WD\d{2,4}EF|WD\d{2,4}PU|WD\d{2,4}FA|HDWD|DT01ACA|MQ01|MQ04|HGST|TOSHIBA|SEAGATE|BARRACUDA|IUS|WD.*GREEN|WD.*RED|WD.*PURPLE") {
                $isSsd = $false
            }
            if ($matchedSt -and $matchedSt.HasLife) { $isSsd = $true }

            $kind = if ($isSsd) { "SSD" } else { "HDD" }
            $base = if ($isSys) { "System $kind" } else { $kind }

            $val = if ($matchedSt) { $matchedSt.Val } else { 101 }

            if ($isSsd) {
                # SSD: если LHM не дал процент — пробуем StorageReliabilityCounter
                if ($val -eq 101 -or $val -eq 102) {
                    try {
                        $rel = Get-PhysicalDisk | Where-Object { $_.DeviceId -eq "$idx" } | Get-StorageReliabilityCounter
                        if ($rel) {
                            if ($rel.Wear -ne $null -and $rel.Wear -ge 0 -and $rel.Wear -le 100) {
                                $val = [math]::Round(100 - $rel.Wear, 0)
                            }
                            if ($rel.EnduranceRemaining -ne $null -and $rel.EnduranceRemaining -ge 0 -and $rel.EnduranceRemaining -le 100) {
                                $val = [math]::Round($rel.EnduranceRemaining, 0)
                            }
                        }
                    } catch {}
                }
                # Если LHM дал реальный процент (например 8%), сюда не заходим — значение сохраняется
            } else {
                # HDD: определяем Good/Unideal/Bad по SMART атрибутам
                $val = Get-HddSmartStatus -DiskNumber $idx
            }

            $rawDisks += @{ Idx = "$idx"; IsSys = $isSys; Base = $base; Val = $val }
        }

        $counts = @{}
        foreach ($rd in $rawDisks) {
            if (-not $counts.ContainsKey($rd.Base)) { $counts[$rd.Base] = 0 }
            $counts[$rd.Base]++
        }
        $seen = @{}
        $finalDisks = @{}
        $lld = @()
        foreach ($rd in $rawDisks) {
            $b = $rd.Base
            if (-not $seen.ContainsKey($b)) { $seen[$b] = 0 }
            $seen[$b]++
            $lbl = if ($counts[$b] -gt 1) { "$b $($seen[$b])" } else { $b }
            $finalDisks[$rd.Idx] = $rd.Val
            $lld += @{ "{#DISKLABEL}" = $lbl; "{#DISKIDX}" = $rd.Idx }
        }
        $sysVal = 101
        foreach ($rd in $rawDisks) { if ($rd.IsSys) { $sysVal = $rd.Val; break } }

        return @{
            ts = [DateTimeOffset]::UtcNow.ToUnixTimeSeconds()
            sysVal = $sysVal
            disks = $finalDisks
            lld = $lld
        }
    } catch { return $null }
}

function Read-Cache {
    if (-not (Test-Path $CacheFile)) { return $null }
    try {
        $rawJson = [System.IO.File]::ReadAllText($CacheFile, (New-Object System.Text.UTF8Encoding($false)))
        $parsed = $rawJson | ConvertFrom-Json
        $now = [DateTimeOffset]::UtcNow.ToUnixTimeSeconds()
        if ($parsed -and ($now - [long]$parsed.ts) -lt $CACHE_TTL) { return $parsed }
        return $null
    } catch { return $null }
}

function Write-Cache($data) {
    if (-not $data) { return }
    try {
        $json = $data | ConvertTo-Json -Depth 5 -Compress
        $utf8NoBom = New-Object System.Text.UTF8Encoding($false)
        [System.IO.File]::WriteAllText($CacheFile, $json, $utf8NoBom)
    } catch {}
}

# === MAIN ===
if ($Mode -eq "temp") {
    $t = Get-CpuTemp
    Write-Output ("$t".Replace(',', '.'))
    exit 0
}

# Для disk/discovery — сначала читаем кэш
$cached = Read-Cache
if ($cached) {
    $data = $cached
} else {
    $data = Update-DiskCache
    if ($data) { Write-Cache $data }
    # Graceful degradation: если LHM упал — используем старый кэш (даже протухший)
    if (-not $data) {
        try {
            $rawJson = [System.IO.File]::ReadAllText($CacheFile, (New-Object System.Text.UTF8Encoding($false)))
            $data = $rawJson | ConvertFrom-Json
        } catch {}
    }
}

if (-not $data) {
    if ($Mode -eq "discovery") { Write-Output '{"data":[]}' }
    else { Write-Output "101" }
    exit 0
}

if ($Mode -eq "discovery") {
    $arr = @($data.lld)
    if ($arr.Count -eq 0) { Write-Output '{"data":[]}' }
    else { Write-Output (@{ data = $arr } | ConvertTo-Json -Depth 4 -Compress) }
}
elseif ($Mode -eq "disk") {
    if ($Arg1 -eq "") {
        Write-Output ("$($data.sysVal)".Replace(',', '.'))
    } else {
        $p = $data.disks.PSObject.Properties[$Arg1]
        if ($p) { Write-Output ("$($p.Value)".Replace(',', '.')) } else { Write-Output "101" }
    }
}
'@
$utf8NoBom = New-Object System.Text.UTF8Encoding($false)
[System.IO.File]::WriteAllText("$BaseDir\get_hw.ps1", $HwScript, $utf8NoBom)
if (Test-Path "$BaseDir\hw_cache.json") { Remove-Item "$BaseDir\hw_cache.json" -Force }

Write-Host "[4/6] Updating Zabbix Agent config..." -ForegroundColor Cyan
$ConfPath = "C:\Program Files\Zabbix Agent\zabbix_agentd.conf"
if (-not (Test-Path $ConfPath)) { $ConfPath = "C:\Program Files\Zabbix Agent 2\zabbix_agent2.conf" }
if (Test-Path $ConfPath) {
    $lines = Get-Content $ConfPath
    $clean = $lines | Where-Object {
        $_ -notmatch "^UserParameter=custom\.cpu\.temp" -and
        $_ -notmatch "^UserParameter=custom\.disk\." -and
        $_ -notmatch "^UnsafeUserParameters=" -and
        $_ -notmatch "^Timeout="
    }
    $clean += "UnsafeUserParameters=1"
    $clean += "Timeout=30"
    $clean += 'UserParameter=custom.cpu.temp,powershell.exe -NoProfile -ExecutionPolicy Bypass -File "C:\Program Files\Zabbix Agent\scripts\get_hw.ps1" temp'
    $clean += 'UserParameter=custom.disk.discovery,powershell.exe -NoProfile -ExecutionPolicy Bypass -File "C:\Program Files\Zabbix Agent\scripts\get_hw.ps1" discovery'
    $clean += 'UserParameter=custom.disk.health[*],powershell.exe -NoProfile -ExecutionPolicy Bypass -File "C:\Program Files\Zabbix Agent\scripts\get_hw.ps1" disk "$1"'
    [System.IO.File]::WriteAllLines($ConfPath, $clean, $utf8NoBom)
}

Write-Host "[5/6] Firewall port 10050..." -ForegroundColor Cyan
netsh advfirewall firewall delete rule name="Zabbix Agent" | Out-Null
netsh advfirewall firewall add rule name="Zabbix Agent" dir=in action=allow protocol=TCP localport=10050 | Out-Null

Write-Host "[6/6] Restarting Zabbix Agent..." -ForegroundColor Cyan
Stop-Service "Zabbix Agent*" -Force
Start-Sleep -Seconds 2
taskkill /F /IM zabbix_agentd.exe 2>$null | Out-Null
Start-Sleep -Seconds 1
Start-Service "Zabbix Agent*"
Start-Sleep -Seconds 2
$svc = Get-Service "Zabbix Agent*" | Select-Object -First 1
Write-Host "Service status: $($svc.Status)" -ForegroundColor Green

Write-Host "`n[DONE] Testing sensors:" -ForegroundColor Green
$t = & "C:\Program Files\Zabbix Agent\zabbix_agentd.exe" -c $ConfPath -t custom.cpu.temp
$d = & "C:\Program Files\Zabbix Agent\zabbix_agentd.exe" -c $ConfPath -t custom.disk.discovery
Write-Host "CPU Temp: $t"
Write-Host "Discovery: $d"
if ($d -match '\{.*\}') {
    $jsonPart = $matches[0] | ConvertFrom-Json
    foreach ($item in $jsonPart.data) {
        $idx = $item.'{#DISKIDX}'
        $lbl = $item.'{#DISKLABEL}'
        $val = & "C:\Program Files\Zabbix Agent\zabbix_agentd.exe" -c $ConfPath -t "custom.disk.health[$idx]"
        Write-Host "Disk $idx ($lbl): $val"
    }
}