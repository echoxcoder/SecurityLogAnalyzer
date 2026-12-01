# ==========================================
# Security Log Analyzer - Komplett version
# ==========================================

# 1. Hitta sökvägar
$BaseDir = Split-Path -Parent $PSScriptRoot
$LogFile = Join-Path $BaseDir "input/security.log"
$OutputDir = Join-Path $BaseDir "output"

# Skapa output-mappen om den inte finns
if (-not (Test-Path $OutputDir)) { 
    New-Item -ItemType Directory -Path $OutputDir | Out-Null 
}

# 2. Återanvändbar loggningsfunktion (Krav: minst en funktion)
function Write-Log {
    param([string]$Level, [string]$Message)
    $timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    $logEntry = "$timestamp | $Level | $Message"
    
    # Skriv ut i terminalen med färg
    if ($Level -eq "ERROR") { Write-Host $logEntry -ForegroundColor Red }
    elseif ($Level -eq "WARNING") { Write-Host $logEntry -ForegroundColor Yellow }
    else { Write-Host $logEntry -ForegroundColor Green }
    
    # Spara till analysis.log
    Add-Content -Path "$OutputDir/analysis.log" -Value $logEntry
}

# 3. Kontrollera att filen finns (Felhantering)
if (-not (Test-Path $LogFile -PathType Leaf)) {
    Write-Log -Level "ERROR" -Message "Loggfilen hittades inte: $LogFile"
    exit 1
}

# 4. Läs filen
Write-Log -Level "INFO" -Message "Analys startad. Läser fil: $LogFile"
$LogLines = Get-Content $LogFile
Write-Log -Level "INFO" -Message "Antal rader: $($LogLines.Count)"

# 5. Analysera raderna (Loopar och Villkor)
Write-Host "`nAnalyserar loggrader..." -ForegroundColor Cyan
$failedLogins = @{}
$failedCount = 0
$failedLines = @()

foreach ($line in $LogLines) {
    if ($line -match "Login failed") {
        Write-Log -Level "WARNING" -Message $line
        # Extrahera IP med regex
        if ($line -match "ip=([0-9\.]+)") {
            $ip = $matches[1]
            $failedCount++
            $failedLines += $line
            if ($failedLogins.ContainsKey($ip)) { $failedLogins[$ip]++ }
            else { $failedLogins[$ip] = 1 }
        }
    }
    elseif ($line -match "Unauthorized access" -or $line -match "Permission denied") {
        Write-Log -Level "WARNING" -Message $line
    }
    elseif ($line -match "Connection refused") {
        Write-Log -Level "ERROR" -Message $line
    }
    elseif ($line -match "Login successful") {
        Write-Log -Level "INFO" -Message $line
    }
}

# 6. Exportera failed_logins.log (Endast misslyckade inloggningar)
if ($failedLines) {
    Set-Content -Path "$OutputDir/failed_logins.log" -Value $failedLines
    Write-Log -Level "INFO" -Message "Fil skapad: failed_logins.log"
}

# 7. Skapa CSV-rapport (Sorterad på flest försök)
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

Write-Log -Level "INFO" -Message "Analys avslutad. Totalt misslyckade inloggningar: $failedCount"