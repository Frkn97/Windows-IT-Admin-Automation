param (
    [string]$ReportPath = "C:\IT-Automation\SystemHealthReport.html",
    [int]$DiskThreshold = 85
)

$ComputerName = $env:COMPUTERNAME
$Date = Get-Date -Format "yyyy-MM-dd HH:mm:ss"

$CpuLoad = (Get-CimInstance Win32_Processor | Measure-Object -Property LoadPercentage -Average).Average
$OS = Get-CimInstance Win32_OperatingSystem
$TotalRamGB = [math]::Round($OS.TotalVisibleMemorySize / 1MB, 2)
$FreeRamGB = [math]::Round($OS.FreePhysicalMemory / 1MB, 2)
$UsedRamPercent = [math]::Round((($TotalRamGB - $FreeRamGB) / $TotalRamGB) * 100, 1)

$Disks = Get-CimInstance Win32_LogicalDisk -Filter "DriveType=3" | ForEach-Object {
    $TotalGB = [math]::Round($_.Size / 1GB, 2)
    $FreeGB = [math]::Round($_.FreeSpace / 1GB, 2)
    $UsedPercent = [math]::Round((($TotalGB - $FreeGB) / $TotalGB) * 100, 1)
    $Status = if ($UsedPercent -ge $DiskThreshold) { "CRITICAL (>%$DiskThreshold)" } else { "HEALTHY" }
    [PSCustomObject]@{ Drive = $_.DeviceID; TotalGB = $TotalGB; FreeGB = $FreeGB; UsedPercent = "$UsedPercent%"; Status = $Status }
}

$Services = foreach ($SvcName in @("NTDS", "DNS", "DHCPServer", "Netlogon", "Spooler")) {
    $Svc = Get-Service -Name $SvcName -ErrorAction SilentlyContinue
    if ($Svc) { [PSCustomObject]@{ ServiceName = $Svc.Name; DisplayName = $Svc.DisplayName; Status = $Svc.Status } }
}

$HtmlHeader = "<!DOCTYPE html><html><head><meta charset='UTF-8'><style>body{font-family:'Segoe UI',Arial,sans-serif;margin:20px;background:#f4f6f9;color:#333}h1{color:#1b365d;border-bottom:2px solid #1b365d;padding-bottom:8px}h2{color:#2c5282;margin-top:25px}table{border-collapse:collapse;width:100%;background:#fff;box-shadow:0 1px 3px rgba(0,0,0,0.1)}th,td{border:1px solid #ddd;padding:10px;text-align:left}th{background:#1b365d;color:#fff}.ok{color:#155724;font-weight:bold}.warn{color:#721c24;font-weight:bold}</style></head><body><h1>Sistem Sagligi Denetim Raporu - $ComputerName</h1><p><strong>Rapor Tarihi:</strong> $Date</p><h2>1. Kaynak Kullanimi</h2><table><tr><th>Metrik</th><th>Deger</th></tr><tr><td>CPU Kullanimi</td><td>%$CpuLoad</td></tr><tr><td>RAM Kullanimi</td><td>%$UsedRamPercent ($FreeRamGB GB Bos / $TotalRamGB GB Toplam)</td></tr></table><h2>2. Disk Doluluk Durumu (Esik: %$DiskThreshold)</h2><table><tr><th>Surucu</th><th>Toplam (GB)</th><th>Bos (GB)</th><th>Doluluk</th><th>Durum</th></tr>"
$DiskRows = foreach ($d in $Disks) { $c = if ($d.Status -like "CRITICAL*"){"warn"}else{"ok"}; "<tr><td>$($d.Drive)</td><td>$($d.TotalGB)</td><td>$($d.FreeGB)</td><td>$($d.UsedPercent)</td><td class='$c'>$($d.Status)</td></tr>" }
$SvcHeader = "</table><h2>3. Kritik Windows Servisleri</h2><table><tr><th>Servis</th><th>Aciklama</th><th>Durum</th></tr>"
$SvcRows = foreach ($s in $Services) { $c = if ($s.Status -eq "Running"){"ok"}else{"warn"}; "<tr><td>$($s.ServiceName)</td><td>$($s.DisplayName)</td><td class='$c'>$($s.Status)</td></tr>" }
$HtmlFooter = "</table></body></html>"

($HtmlHeader + ($DiskRows -join "`n") + $SvcHeader + ($SvcRows -join "`n") + $HtmlFooter) | Out-File -FilePath $ReportPath -Encoding UTF8
Write-Host "[BASARILI] Sistem sagligi raporu olusturuldu: $ReportPath" -ForegroundColor Green
