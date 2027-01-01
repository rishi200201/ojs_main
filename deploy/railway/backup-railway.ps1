<#
.SYNOPSIS
  Creates a timestamped MariaDB SQL backup from a Railway MariaDB service.
.DESCRIPTION
  Prompts interactively for temporary Railway TCP proxy connection details
  (no credentials are stored in this repository) and writes a compressed dump
  into .runtime\backups\.
  Remember to disable the Railway TCP proxy after taking the backup so the
  database stays on the private network only.
#>
[CmdletBinding()]
param(
    [string]$HostName,
    [int]$Port,
    [string]$Database = "railway",
    [string]$User = "root",
    [string]$OutputDir = (Join-Path $PSScriptRoot "..\..\.runtime\backups")
)

$ErrorActionPreference = "Stop"

# Resolve mariadb-dump from portable runtime first, then PATH
$dumpCandidates = @(
    (Join-Path $PSScriptRoot "..\..\.runtime\mariadb\bin\mariadb-dump.exe"),
    (Join-Path $PSScriptRoot "..\..\.runtime\mariadb\bin\mysqldump.exe")
)
$dumpExe = $dumpCandidates | Where-Object { Test-Path $_ } | Select-Object -First 1
if (-not $dumpExe) {
    $cmd = Get-Command mariadb-dump, mysqldump -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($cmd) { $dumpExe = $cmd.Source }
}
if (-not $dumpExe) {
    throw "Could not find mariadb-dump or mysqldump. Install MariaDB client or place portable runtime in .runtime\mariadb."
}

if ([string]::IsNullOrWhiteSpace($HostName)) {
    $HostName = Read-Host "Railway MariaDB public proxy host (e.g. roundhouse.proxy.rlwy.net)"
}
if ($Port -le 0) {
    $portRaw = Read-Host "Railway MariaDB public proxy port"
    $Port = [int]$portRaw
}

$securePwd = Read-Host "MariaDB password (input hidden)" -AsSecureString
$bstr = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($securePwd)
try {
    $plainPwd = [Runtime.InteropServices.Marshal]::PtrToStringAuto($bstr)
    New-Item -ItemType Directory -Force -Path $OutputDir | Out-Null
    $timestamp = Get-Date -Format "yyyyMMdd-HHmmss"
    $outFile = Join-Path $OutputDir "bjisa-railway-$timestamp.sql"

    Write-Host "Backing up '$Database' from ${HostName}:${Port} to $outFile ..."
    $env:MYSQL_PWD = $plainPwd
    & $dumpExe `
        --host="$HostName" `
        --port=$Port `
        --user="$User" `
        --single-transaction `
        --quick `
        --routines `
        --triggers `
        --default-character-set=utf8mb4 `
        --result-file="$outFile" `
        "$Database"
    if ($LASTEXITCODE -ne 0) {
        throw "mariadb-dump failed with exit code $LASTEXITCODE"
    }
    $sizeMB = [Math]::Round((Get-Item $outFile).Length / 1MB, 2)
    Write-Host "Backup complete: $outFile ($sizeMB MB)" -ForegroundColor Green
    Write-Host "Reminder: delete the temporary Railway TCP proxy after backup so MariaDB stays private." -ForegroundColor Yellow
} finally {
    Remove-Item Env:MYSQL_PWD -ErrorAction SilentlyContinue
    if ($bstr -ne [IntPtr]::Zero) {
        [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($bstr)
    }
    $plainPwd = $null
}
