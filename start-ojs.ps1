$ErrorActionPreference = 'Stop'
$baseDir = $PSScriptRoot
$runtimeDir = Join-Path $baseDir '.runtime'
$mdbBin = Join-Path $runtimeDir 'mariadb\bin\mariadbd.exe'
$myIni = Join-Path $runtimeDir 'my.ini'
$phpExe = Join-Path $runtimeDir 'php\php.exe'
$phpIni = Join-Path $runtimeDir 'php\php.ini'
$ojsDir = Join-Path $baseDir 'ojs-3.5.0-7'
$pidDir = Join-Path $runtimeDir 'pids'
$logDir = Join-Path $runtimeDir 'logs'

New-Item -ItemType Directory -Force -Path $pidDir, $logDir | Out-Null

function Test-PortOpen {
    param([string]$HostName, [int]$Port)
    try {
        $client = New-Object System.Net.Sockets.TcpClient
        $iar = $client.BeginConnect($HostName, $Port, $null, $null)
        $connected = $iar.AsyncWaitHandle.WaitOne(500, $false)
        if ($connected -and $client.Connected) {
            $client.EndConnect($iar)
            $client.Close()
            return $true
        }
        $client.Close()
        return $false
    } catch {
        return $false
    }
}

# 1. Start MariaDB if not already listening on 3307
if (Test-PortOpen '127.0.0.1' 3306) {
    Write-Host 'MariaDB is already running on 127.0.0.1:3306.'
} else {
    Write-Host 'Starting MariaDB on 127.0.0.1:3306...'
    $mdbProc = Start-Process -FilePath $mdbBin `
        -ArgumentList "--defaults-file=`"$myIni`"" `
        -WindowStyle Hidden `
        -PassThru
    $mdbProc.Id | Set-Content -Path (Join-Path $pidDir 'mariadb_launcher.pid') -Encoding ASCII
    $ready = $false
    for ($i = 0; $i -lt 40; $i++) {
        Start-Sleep -Milliseconds 500
        if (Test-PortOpen '127.0.0.1' 3306) {
            $ready = $true
            break
        }
    }
    if (-not $ready) {
        throw "MariaDB failed to start. Check $logDir\mariadb_error.log"
    }
    Write-Host 'MariaDB is ready.'
}

# 2. Start PHP built-in web server if not already listening on 8000
if (Test-PortOpen '127.0.0.1' 8000) {
    Write-Host 'OJS PHP server is already running on http://127.0.0.1:8000.'
} else {
    Write-Host 'Starting OJS PHP server on http://127.0.0.1:8000...'
    $phpOut = Join-Path $logDir 'php_server_out.log'
    $phpErr = Join-Path $logDir 'php_server_err.log'
    $phpProc = Start-Process -FilePath $phpExe `
        -ArgumentList "-c `"$phpIni`" -S 127.0.0.1:8000 -t `"$ojsDir`"" `
        -WorkingDirectory $ojsDir `
        -RedirectStandardOutput $phpOut `
        -RedirectStandardError $phpErr `
        -WindowStyle Hidden `
        -PassThru
    $phpProc.Id | Set-Content -Path (Join-Path $pidDir 'php.pid') -Encoding ASCII
    $ready = $false
    for ($i = 0; $i -lt 30; $i++) {
        Start-Sleep -Milliseconds 300
        if (Test-PortOpen '127.0.0.1' 8000) {
            $ready = $true
            break
        }
    }
    if (-not $ready) {
        throw "PHP server failed to start. Check $phpErr"
    }
    Write-Host 'OJS PHP server is ready.'
}

Write-Host ''
Write-Host 'BJISA is running at: http://127.0.0.1:8000/index.php/bjisa'
Write-Host 'Database: MariaDB 11.4 on 127.0.0.1:3306 (credentials stored in .runtime\secrets.env)'
Write-Host 'To stop: run .\stop-ojs.ps1'
