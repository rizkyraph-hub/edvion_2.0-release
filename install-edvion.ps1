$ErrorActionPreference = "Stop"
$ProgressPreference = "SilentlyContinue"

$releaseBase = "https://rizkyraph-hub.github.io/edvion_2.0-release"
$cerUrl = "$releaseBase/EdvionLocalTest.cer"
$appInstallerUrl = "$releaseBase/Edvion.appinstaller"
$scriptPath = $PSCommandPath
$tempRoot = Join-Path $env:TEMP ("EdvionInstall-" + [guid]::NewGuid().ToString("N"))
$tempCer = Join-Path $tempRoot "EdvionLocalTest.cer"
$trustedStore = "Cert:\LocalMachine\TrustedPeople"

function Test-IsAdministrator {
    $identity = [Security.Principal.WindowsIdentity]::GetCurrent()
    $principal = New-Object Security.Principal.WindowsPrincipal($identity)
    return $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
}

# Re-run elevated so the user does not need to manually open Administrator PowerShell.
if (-not (Test-IsAdministrator)) {
    Start-Process powershell.exe -Verb RunAs -ArgumentList @(
        "-NoProfile",
        "-ExecutionPolicy", "Bypass",
        "-File", "`"$scriptPath`""
    )
    exit
}

try {
    New-Item -ItemType Directory -Path $tempRoot -Force | Out-Null
    Invoke-WebRequest -Uri $cerUrl -OutFile $tempCer -UseBasicParsing

    $certificate = New-Object System.Security.Cryptography.X509Certificates.X509Certificate2($tempCer)
    $existing = Get-ChildItem $trustedStore -ErrorAction SilentlyContinue |
        Where-Object Thumbprint -eq $certificate.Thumbprint

    if (-not $existing) {
        Import-Certificate -FilePath $tempCer -CertStoreLocation $trustedStore | Out-Null
    }

    Start-Process $appInstallerUrl
    Write-Host "Sertifikat Edvion dipercaya dan App Installer sedang dibuka."
    Write-Host "Setelah instalasi selesai, file installer ini akan dihapus otomatis."
}
finally {
    if (Test-Path -LiteralPath $tempRoot) {
        Remove-Item -LiteralPath $tempRoot -Recurse -Force -ErrorAction SilentlyContinue
    }

    # Jadwalkan penghapusan script setelah proses PowerShell selesai.
    if ($scriptPath -and (Test-Path -LiteralPath $scriptPath)) {
        $cleanupCommand = 'timeout /t 3 /nobreak >nul & del /f /q "' + $scriptPath + '"'
        Start-Process -FilePath "cmd.exe" -WindowStyle Hidden -ArgumentList "/c", $cleanupCommand
    }
}
