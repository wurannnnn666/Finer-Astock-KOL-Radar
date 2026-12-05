param([int]$Port = 8053)

$ErrorActionPreference = "Stop"

$pidPath = Join-Path $env:LOCALAPPDATA "Finer-Astock-KOL-Radar\finance-rss.pid"

if (-not (Test-Path $pidPath)) {
    Write-Host "Finance RSS bridge is not running (no process record)."
    exit 0
}

$processId = [int](Get-Content -LiteralPath $pidPath -Raw)
$process = Get-CimInstance Win32_Process -Filter "ProcessId = $processId" -ErrorAction SilentlyContinue
$listener = Get-NetTCPConnection -LocalPort $Port -State Listen -ErrorAction SilentlyContinue |
    Where-Object { $_.OwningProcess -eq $processId }
if ($process -and $process.Name -match "^python(w)?\.exe$" -and $process.CommandLine -match "server\.py" -and $listener) {
    Stop-Process -Id $processId
    Write-Host "Stopped Finance RSS bridge (PID $processId)."
} elseif ($process) {
    throw "PID record does not belong to this RSS bridge; refusing to stop unrelated process."
} else {
    Write-Host "Finance RSS bridge process already exited."
}

Remove-Item -LiteralPath $pidPath -ErrorAction SilentlyContinue
