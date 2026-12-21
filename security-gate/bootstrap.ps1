<#
.SYNOPSIS
  Download and SHA-256 verify local binaries required by security-gate on Windows amd64.
#>
$ErrorActionPreference = "Stop"

$GateDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$VendorDir = Join-Path $GateDir "vendor"
New-Item -ItemType Directory -Force -Path $VendorDir | Out-Null

$ExpectedOsvHash = "ab2fb619a98d3288f99d275e4076054abf70d0acdc79b27a88c083533d2aed47"
$ExpectedCvssHash = "e342c6ad9c7eb69d2aebbbc2768a03cabd57eb947c806e145de5b936219833ea"
$OsvUrl = "https://github.com/google/osv-scanner/releases/download/v2.8.0/osv-scanner_windows_amd64.exe"
$OsvPath = Join-Path $VendorDir "osv-scanner-2.8.0.exe"
$CvssPath = Join-Path $VendorDir "cvss-3.6-py2.py3-none-any.whl"

function Test-Sha256([string]$Path, [string]$Expected) {
    if (-not (Test-Path -LiteralPath $Path)) { return $false }
    $actual = (Get-FileHash -LiteralPath $Path -Algorithm SHA256).Hash.ToLowerInvariant()
    return $actual -eq $Expected.ToLowerInvariant()
}

# 1. Verify bundled CVSS 4.0 wheel
if (-not (Test-Sha256 $CvssPath $ExpectedCvssHash)) {
    Write-Error "Missing or corrupted CVSS wheel: $CvssPath"
    exit 1
}
Write-Host "[OK] cvss-3.6 wheel verified (SHA-256 match)"

# 2. Verify or download OSV-Scanner 2.8.0
if (Test-Sha256 $OsvPath $ExpectedOsvHash) {
    Write-Host "[OK] osv-scanner-2.8.0.exe already present and verified (SHA-256 match)"
    exit 0
}

$TmpPath = "$OsvPath.download"
try {
    Write-Host "[INFO] Downloading OSV-Scanner v2.8.0 from Google GitHub Releases..."
    [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
    Invoke-WebRequest -Uri $OsvUrl -OutFile $TmpPath -UseBasicParsing
    if (-not (Test-Sha256 $TmpPath $ExpectedOsvHash)) {
        $actual = (Get-FileHash -LiteralPath $TmpPath -Algorithm SHA256).Hash.ToLowerInvariant()
        Remove-Item -LiteralPath $TmpPath -Force -ErrorAction SilentlyContinue
        Write-Error "SHA-256 mismatch! expected=$ExpectedOsvHash actual=$actual"
        exit 1
    }
    Move-Item -LiteralPath $TmpPath -Destination $OsvPath -Force
    Write-Host "[OK] osv-scanner-2.8.0.exe downloaded and verified at $OsvPath"
} catch {
    Remove-Item -LiteralPath $TmpPath -Force -ErrorAction SilentlyContinue
    throw
}
