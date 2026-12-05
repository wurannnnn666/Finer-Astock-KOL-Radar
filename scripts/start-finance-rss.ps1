param(
    [int]$Port = 8053,
    [int]$CacheTtl = 300
)

$ErrorActionPreference = "Stop"
$repoRoot = Split-Path -Parent $PSScriptRoot
$bridgeRoot = Join-Path $repoRoot "modules\china-finance-rss"
$serverPath = Join-Path $bridgeRoot "server.py"
$stateRoot = Join-Path $env:LOCALAPPDATA "Finer-Astock-KOL-Radar"
$pidPath = Join-Path $stateRoot "finance-rss.pid"
$stdoutPath = Join-Path $stateRoot "finance-rss.stdout.log"
$stderrPath = Join-Path $stateRoot "finance-rss.stderr.log"

if (-not (Test-Path $serverPath)) {
    throw "Missing RSS bridge submodule. Run: git submodule update --init --recursive"
}

New-Item -ItemType Directory -Force -Path $stateRoot | Out-Null
$existing = Get-NetTCPConnection -LocalPort $Port -State Listen -ErrorAction SilentlyContinue
if ($existing) {
    try {
        $existingProcess = Get-CimInstance Win32_Process -Filter "ProcessId = $($existing[0].OwningProcess)"
        if ($existingProcess.CommandLine -like "*$serverPath*") {
            Write-Host "Finance RSS bridge already running at http://127.0.0.1:$Port/"
            exit 0
        }
    } catch {}
    throw "Port $Port is already in use by another process. Choose another port or stop that process."
}

$env:PORT = "$Port"
$env:CACHE_TTL = "$CacheTtl"
$process = Start-Process -FilePath "python" -ArgumentList @("server.py") -WorkingDirectory $bridgeRoot -WindowStyle Hidden -PassThru -RedirectStandardOutput $stdoutPath -RedirectStandardError $stderrPath
Set-Content -LiteralPath $pidPath -Value $process.Id -NoNewline

for ($attempt = 0; $attempt -lt 20; $attempt++) {
    Start-Sleep -Milliseconds 500
    try {
        $health = Invoke-RestMethod -Uri "http://127.0.0.1:$Port/healthz" -TimeoutSec 2
        if ($health.status -eq "ok") {
            Write-Host "Finance RSS bridge ready at http://127.0.0.1:$Port/"
            Write-Host "Upstream check: http://127.0.0.1:$Port/healthz?check=1"
            exit 0
        }
    } catch {}
    if ($process.HasExited) { break }
}

if (-not $process.HasExited) { Stop-Process -Id $process.Id -Force }
Remove-Item -LiteralPath $pidPath -ErrorAction SilentlyContinue
throw "Finance RSS bridge failed to start. See $stderrPath"
