$ErrorActionPreference = 'Continue'
$baseDir = $PSScriptRoot
$runtimeDir = Join-Path $baseDir '.runtime'
$pidDir = Join-Path $runtimeDir 'pids'
$mdbAdmin = Join-Path $runtimeDir 'mariadb\bin\mariadb-admin.exe'
$secretsFile = Join-Path $runtimeDir 'secrets.env'

# Load local DB root password from .runtime/secrets.env if present
$rootPass = ''
if (Test-Path $secretsFile) {
    foreach ($line in (Get-Content $secretsFile)) {
        if ($line -match '^DB_ROOT_PASSWORD=(.*)$') {
            $rootPass = $Matches[1].Trim()
        }
    }
}

# 1. Stop PHP built-in server
$phpPidFile = Join-Path $pidDir 'php.pid'
if (Test-Path $phpPidFile) {
    $phpPid = (Get-Content $phpPidFile -ErrorAction SilentlyContinue | Select-Object -First 1)
    if ($phpPid -and (Get-Process -Id ([int]$phpPid) -ErrorAction SilentlyContinue)) {
        Stop-Process -Id ([int]$phpPid) -Force -ErrorAction SilentlyContinue
        Write-Host "Stopped PHP server (PID $phpPid)."
    }
    Remove-Item -Force $phpPidFile -ErrorAction SilentlyContinue
}

# 2. Gracefully stop MariaDB
if (Test-Path $mdbAdmin) {
    if ($rootPass) {
        & $mdbAdmin --host=127.0.0.1 --port=3306 --user=root "--password=$rootPass" --connect-timeout=3 shutdown 2>$null
    } else {
        & $mdbAdmin --host=127.0.0.1 --port=3306 --user=root --connect-timeout=3 shutdown 2>$null
    }
    if ($LASTEXITCODE -eq 0) {
        Write-Host 'MariaDB shutdown signal sent.'
        Start-Sleep -Seconds 1
    }
}

foreach ($pf in @('mariadb.pid','mariadb_launcher.pid')) {
    $path = Join-Path $pidDir $pf
    if (Test-Path $path) {
        $mpid = (Get-Content $path -ErrorAction SilentlyContinue | Select-Object -First 1)
        if ($mpid -and (Get-Process -Id ([int]$mpid) -ErrorAction SilentlyContinue)) {
            Stop-Process -Id ([int]$mpid) -Force -ErrorAction SilentlyContinue
            Write-Host "Stopped MariaDB process (PID $mpid)."
        }
        Remove-Item -Force $path -ErrorAction SilentlyContinue
    }
}

Write-Host 'OJS local services stopped.'
