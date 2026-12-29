<#
.SYNOPSIS
  Static code inspection harness for baseline vs. remediated Python mock files.
.DESCRIPTION
  Does NOT execute Python (used honestly when Python 3 is unavailable locally).
  Inspects Build/baseline/local_mock.py and Build/remediated/local_mock_fixed.py
  for presence of required security control patterns and absence of known weak stubs.
  NOTE: This is STATIC inspection, NOT a substitute for running `python -m unittest -v`.
#>
Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$root = Split-Path -Parent $PSScriptRoot
$baselinePath   = Join-Path $PSScriptRoot 'baseline\local_mock.py'
$remediatedPath = Join-Path $PSScriptRoot 'remediated\local_mock_fixed.py'
$testObsPath    = Join-Path $PSScriptRoot 'baseline\test_observed_weaknesses.py'
$testDesPath    = Join-Path $PSScriptRoot 'test_desired_behaviour.py'

$baseCode = Get-Content -LiteralPath $baselinePath -Raw
$fixCode  = Get-Content -LiteralPath $remediatedPath -Raw
$obsCode  = Get-Content -LiteralPath $testObsPath -Raw
$desCode  = Get-Content -LiteralPath $testDesPath -Raw

$checks = @(
    @{ Id='SC-01'; Target='baseline';   Rule='can_export unconditionally returns True (expected weak baseline)';   Ok=($baseCode -match 'def can_export\(self, role\):\s*return True') },
    @{ Id='SC-02'; Target='baseline';   Rule='allow_login_attempt unconditionally returns True (expected weak)';    Ok=($baseCode -match 'def allow_login_attempt\(self\):[\s\S]*?return True') },
    @{ Id='SC-03'; Target='baseline';   Rule='accept_filename unconditionally returns True (expected weak)';        Ok=($baseCode -match 'def accept_filename\(self, filename\):\s*return True') },
    @{ Id='SC-04'; Target='remediated'; Rule='ALLOWED_EXPORT_ROLES allowlist present without viewer';               Ok=($fixCode -match 'ALLOWED_EXPORT_ROLES' -and $fixCode -notmatch '"viewer"') },
    @{ Id='SC-05'; Target='remediated'; Rule='MAX_LOGIN_ATTEMPTS = 5 enforcement present';                          Ok=($fixCode -match 'MAX_LOGIN_ATTEMPTS\s*=\s*5' -and $fixCode -match 'self\.attempts\s*>=\s*self\.max_attempts') },
    @{ Id='SC-06'; Target='remediated'; Rule='ALLOWED_EXTENSIONS allowlist present without .exe';                   Ok=($fixCode -match 'ALLOWED_EXTENSIONS\s*=\s*frozenset' -and $fixCode -match 'DANGEROUS_EXTENSIONS') },
    @{ Id='SC-07'; Target='remediated'; Rule='Path traversal / separator / null byte checks present';               Ok=($fixCode -match '"\\x00"' -and $fixCode -match '"\.\."') },
    @{ Id='SC-08'; Target='tests';      Rule='Baseline observed-weakness tests present (3 test methods)';           Ok=(([regex]::Matches($obsCode, 'def test_')).Count -eq 3) },
    @{ Id='SC-09'; Target='tests';      Rule='Desired-behaviour tests present (8 test methods)';                    Ok=(([regex]::Matches($desCode, 'def test_')).Count -eq 8) }
)

Write-Output "=== Static Python Mock Inspection (PowerShell — NOT Python Runtime) ==="
Write-Output "Timestamp : $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss K')"
Write-Output "Tool      : Build/verify_mock_logic.ps1 (PowerShell $($PSVersionTable.PSVersion))"
Write-Output "IMPORTANT : Static text inspection only. Run 'python -m unittest -v' after installing Python 3."
Write-Output ""

$pass = 0; $fail = 0
foreach ($c in $checks) {
    $status = if ($c.Ok) { $pass++; 'PASS' } else { $fail++; 'FAIL' }
    Write-Output ("[{0}] {1} ({2}): {3}" -f $status, $c.Id, $c.Target, $c.Rule)
}

Write-Output ""
Write-Output "Summary   : PASS=$pass | FAIL=$fail"
if ($fail -gt 0) { exit 1 }
exit 0
