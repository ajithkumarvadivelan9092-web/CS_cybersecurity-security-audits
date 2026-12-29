<#
.SYNOPSIS
  OPTIONAL STRETCH — Local static configuration checker for Project 1 dummy configs.
.DESCRIPTION
  Reads a local KEY=VALUE config file and checks the 5 configuration-level findings
  (F-04 weak/hardcoded password, F-05 unencrypted backup, F-06 debug mode,
   F-07 cookie Secure flag, F-08 unversioned dependencies).
  Strictly local, read-only, no network, no external modules.
.PARAMETER ConfigPath
  Path to the dummy configuration file to inspect.
#>
param(
    [Parameter(Mandatory = $true)]
    [string]$ConfigPath
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

if (-not (Test-Path -LiteralPath $ConfigPath)) {
    Write-Error "Config file not found: $ConfigPath"
    exit 2
}

$lines = Get-Content -LiteralPath $ConfigPath
$kv = @{}
$lineNumbers = @{}
for ($i = 0; $i -lt $lines.Count; $i++) {
    $raw = $lines[$i].Trim()
    if ([string]::IsNullOrWhiteSpace($raw) -or $raw.StartsWith('#')) { continue }
    $idx = $raw.IndexOf('=')
    if ($idx -gt 0) {
        $k = $raw.Substring(0, $idx).Trim().ToUpperInvariant()
        $v = $raw.Substring($idx + 1).Trim()
        $kv[$k] = $v
        $lineNumbers[$k] = $i + 1
    }
}

$results = New-Object System.Collections.Generic.List[object]

function Add-CheckResult {
    param([string]$Id, [string]$Key, [string]$Status, [string]$Severity, [string]$LineRef, [string]$Detail)
    $results.Add([pscustomobject]@{
        FindingID = $Id
        Setting   = $Key
        Status    = $Status
        Severity  = $Severity
        Line      = $LineRef
        Detail    = $Detail
    })
}

# F-06: DEBUG mode
if ($kv.ContainsKey('DEBUG')) {
    if ($kv['DEBUG'].ToLowerInvariant() -eq 'true') {
        Add-CheckResult 'F-06' 'DEBUG' 'FAIL' 'Medium (4)' "L$($lineNumbers['DEBUG'])" 'DEBUG=true observed; set DEBUG=false for production.'
    } else {
        Add-CheckResult 'F-06' 'DEBUG' 'PASS' 'Medium (4)' "L$($lineNumbers['DEBUG'])" "DEBUG=$($kv['DEBUG']) (debug mode disabled)."
    }
} else {
    Add-CheckResult 'F-06' 'DEBUG' 'WARN' 'Medium (4)' 'N/A' 'DEBUG key missing from config; verify framework default is false.'
}

# F-04: Hardcoded/weak password (never echo literal secret values in reports)
if ($kv.ContainsKey('PASSWORD')) {
    $pwLen = $kv['PASSWORD'].Length
    Add-CheckResult 'F-04' 'PASSWORD' 'FAIL' 'High (6)' "L$($lineNumbers['PASSWORD'])" "Hardcoded PASSWORD key present in config (value redacted, length=$pwLen); move to secret manager/env reference."
} elseif ($kv.ContainsKey('PASSWORD_SOURCE') -and $kv['PASSWORD_SOURCE'].ToUpperInvariant().StartsWith('ENV:')) {
    Add-CheckResult 'F-04' 'PASSWORD_SOURCE' 'PASS' 'High (6)' "L$($lineNumbers['PASSWORD_SOURCE'])" "Externalised secret reference observed ($($kv['PASSWORD_SOURCE']))."
} else {
    Add-CheckResult 'F-04' 'PASSWORD' 'WARN' 'High (6)' 'N/A' 'No PASSWORD or PASSWORD_SOURCE key found; verify authentication secret storage.'
}

# F-07: COOKIE_SECURE
if ($kv.ContainsKey('COOKIE_SECURE')) {
    if ($kv['COOKIE_SECURE'].ToLowerInvariant() -eq 'true') {
        Add-CheckResult 'F-07' 'COOKIE_SECURE' 'PASS' 'Low (2)' "L$($lineNumbers['COOKIE_SECURE'])" 'COOKIE_SECURE=true observed.'
    } else {
        Add-CheckResult 'F-07' 'COOKIE_SECURE' 'FAIL' 'Low (2)' "L$($lineNumbers['COOKIE_SECURE'])" "COOKIE_SECURE=$($kv['COOKIE_SECURE']) observed; set COOKIE_SECURE=true."
    }
} else {
    Add-CheckResult 'F-07' 'COOKIE_SECURE' 'WARN' 'Low (2)' 'N/A' 'COOKIE_SECURE key missing from config.'
}

# F-05: BACKUP_ENCRYPTED
if ($kv.ContainsKey('BACKUP_ENCRYPTED')) {
    if ($kv['BACKUP_ENCRYPTED'].ToLowerInvariant() -eq 'true') {
        Add-CheckResult 'F-05' 'BACKUP_ENCRYPTED' 'PASS' 'Medium (3)' "L$($lineNumbers['BACKUP_ENCRYPTED'])" 'BACKUP_ENCRYPTED=true observed (still verify real encryption/key mgmt).'
    } else {
        Add-CheckResult 'F-05' 'BACKUP_ENCRYPTED' 'FAIL' 'Medium (3)' "L$($lineNumbers['BACKUP_ENCRYPTED'])" "BACKUP_ENCRYPTED=$($kv['BACKUP_ENCRYPTED']) observed; enable encryption at rest."
    }
} else {
    Add-CheckResult 'F-05' 'BACKUP_ENCRYPTED' 'WARN' 'Medium (3)' 'N/A' 'BACKUP_ENCRYPTED key missing from config.'
}

# F-08: DEPENDENCIES_VERSIONED
if ($kv.ContainsKey('DEPENDENCIES_VERSIONED')) {
    if ($kv['DEPENDENCIES_VERSIONED'].ToLowerInvariant() -eq 'true') {
        Add-CheckResult 'F-08' 'DEPENDENCIES_VERSIONED' 'PASS' 'Low (2)' "L$($lineNumbers['DEPENDENCIES_VERSIONED'])" 'DEPENDENCIES_VERSIONED=true observed (still maintain lockfile & hashes).'
    } else {
        Add-CheckResult 'F-08' 'DEPENDENCIES_VERSIONED' 'FAIL' 'Low (2)' "L$($lineNumbers['DEPENDENCIES_VERSIONED'])" "DEPENDENCIES_VERSIONED=$($kv['DEPENDENCIES_VERSIONED']) observed; pin exact versions."
    }
} else {
    Add-CheckResult 'F-08' 'DEPENDENCIES_VERSIONED' 'WARN' 'Low (2)' 'N/A' 'DEPENDENCIES_VERSIONED key missing from config.'
}

$resolved = (Resolve-Path -LiteralPath $ConfigPath).Path
$timestamp = Get-Date -Format 'yyyy-MM-dd HH:mm:ss K'
Write-Output "=== Static Config Audit Check (Local Read-Only) ==="
Write-Output "Timestamp : $timestamp"
Write-Output "Target    : $resolved"
Write-Output "Tool      : Build/config_audit_check.ps1 (PowerShell $($PSVersionTable.PSVersion))"
Write-Output "Note      : Checks config flags only; does NOT verify live runtime behaviour."
Write-Output ""
$results | Format-Table -AutoSize -Wrap | Out-String | Write-Output

$failCount = @($results | Where-Object { $_.Status -eq 'FAIL' }).Count
$warnCount = @($results | Where-Object { $_.Status -eq 'WARN' }).Count
$passCount = @($results | Where-Object { $_.Status -eq 'PASS' }).Count
Write-Output "Summary   : PASS=$passCount | FAIL=$failCount | WARN=$warnCount"

if ($failCount -gt 0) {
    exit 1
}
exit 0
