# Hitta sökvägen till input/security.log
$BaseDir = Split-Path -Parent $PSScriptRoot
$LogFile = Join-Path $BaseDir "input/security.log"

if (-not (Test-Path $LogFile -PathType Leaf)) {
    Write-Host "FEL: Loggfilen hittades inte: $LogFile" -ForegroundColor Red
    exit 1
}

Write-Host "Läser fil: $LogFile" -ForegroundColor Green
$LogLines = Get-Content $LogFile
Write-Host "Antal rader: $($LogLines.Count)" -ForegroundColor Green

Write-Host "
Analyserar loggrader..." -ForegroundColor Cyan
foreach ($line in $LogLines) {
    if ($line -match "Login failed") { Write-Host "WARNING: $line" -ForegroundColor Yellow }
    elseif ($line -match "Unauthorized access") { Write-Host "WARNING: $line" -ForegroundColor Yellow }
    elseif ($line -match "Permission denied") { Write-Host "WARNING: $line" -ForegroundColor Yellow }
    elseif ($line -match "Connection refused") { Write-Host "ERROR: $line" -ForegroundColor Red }
    elseif ($line -match "Login successful") { Write-Host "INFO: $line" -ForegroundColor Green }
}

Write-Host "
Räknar misslyckade inloggningar per IP..." -ForegroundColor Cyan
$failedLogins = @{}
$failedCount = 0
foreach ($line in $LogLines) {
    if ($line -match "Login failed.*ip=([0-9\.]+)") {
        $ip = $matches[1]
        $failedCount++
        if ($failedLogins.ContainsKey($ip)) { $failedLogins[$ip]++ }
        else { $failedLogins[$ip] = 1 }
    }
}
Write-Host "Totalt antal misslyckade inloggningar: $failedCount" -ForegroundColor Yellow
Write-Host "
Fördelning per IP-adress:" -ForegroundColor Cyan
$failedLogins.GetEnumerator() | Sort-Object Value -Descending | ForEach-Object {
    $status = if ($_.Value -ge 3) { "WARNING" } else { "INFO" }
    Write-Host "$($_.Key): $($_.Value) försök - Status: $status"
}

# --- EXPORT AV RESULTAT ---
$OutputDir = Join-Path $BaseDir "output"
if (-not (Test-Path $OutputDir)) { New-Item -ItemType Directory -Path $OutputDir | Out-Null }

# 1. Skapa analysis.log (körlogg)
$timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
Add-Content -Path "$OutputDir/analysis.log" -Value "$timestamp | INFO | Analys startad"
Add-Content -Path "$OutputDir/analysis.log" -Value "$timestamp | INFO | Antal rader: $($LogLines.Count)"
Add-Content -Path "$OutputDir/analysis.log" -Value "$timestamp | INFO | Misslyckade inloggningar: $failedCount"

# 2. Skapa failed_logins.log
$FailedLines = $LogLines | Where-Object { $_ -match "Login failed" }
if ($FailedLines) {
    Set-Content -Path "$OutputDir/failed_logins.log" -Value $FailedLines
}

# 3. Skapa security_report.csv
$csvData = @()
foreach ($entry in $failedLogins.GetEnumerator() | Sort-Object Value -Descending) {
    $status = if ($entry.Value -ge 3) { "WARNING" } else { "INFO" }
    $csvData += [PSCustomObject]@{
        IPAddress = $entry.Key
        FailedLogins = $entry.Value
        Status = $status
    }
}
$csvData | Export-Csv -Path "$OutputDir/security_report.csv" -NoTypeInformation -Encoding UTF8

Write-Host "
Rapporter har skapats i output/!" -ForegroundColor Green
