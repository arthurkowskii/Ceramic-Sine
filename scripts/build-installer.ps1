param([switch]$SkipBuild)
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
Push-Location $root
try {
    if (-not $SkipBuild) {
        cmake -S . -B build
        if ($LASTEXITCODE -ne 0) { throw "CMake configure failed" }
        cmake --build build --config Release --target CeramicSine_VST3 --parallel 10
        if ($LASTEXITCODE -ne 0) { throw "Build failed" }
    }
    $candidates = @(
        "${env:ProgramFiles(x86)}\Inno Setup 6\ISCC.exe",
        "$env:ProgramFiles\Inno Setup 6\ISCC.exe",
        "$env:LOCALAPPDATA\Programs\Inno Setup 6\ISCC.exe"
    )
    $iscc = $candidates | Where-Object { Test-Path $_ } | Select-Object -First 1
    if (-not $iscc) {
        $command = Get-Command ISCC.exe -ErrorAction SilentlyContinue
        if ($command) { $iscc = $command.Source }
    }
    if (-not $iscc) { throw "Inno Setup 6 not found. Install it from https://jrsoftware.org/isinfo.php" }
    New-Item -ItemType Directory -Force -Path (Join-Path $root 'dist') | Out-Null
    & $iscc (Join-Path $root 'installer\CeramicSine.iss')
    if ($LASTEXITCODE -ne 0) { throw "Installer compilation failed" }
    $setup = Join-Path $root 'dist\Ceramic-Sine-0.1.0-Windows-Setup.exe'
    if (-not (Test-Path $setup)) { throw "Expected installer not produced: $setup" }
    Get-FileHash $setup -Algorithm SHA256 | Format-List
} finally {
    Pop-Location
}
