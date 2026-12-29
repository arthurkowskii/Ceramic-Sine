param(
    [string]$Plugin,
    [switch]$Installed,
    [switch]$Speech
)
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
if (-not $Plugin) {
    if ($Installed) {
        $Plugin = Join-Path $env:LOCALAPPDATA 'Programs/Common/VST3/Ceramic Sine.vst3/Contents/x86_64-win/Ceramic Sine.vst3'
    } else {
        $Plugin = Join-Path $root 'build/CeramicSine_artefacts/Release/VST3/Ceramic Sine.vst3/Contents/x86_64-win/Ceramic Sine.vst3'
    }
}
$env:CERAMIC_SINE_PLUGIN = (Resolve-Path -LiteralPath $Plugin).Path
$extra = @()
if ($Speech) { $extra += '--speech' }
& python (Join-Path $PSScriptRoot 'smoke.py') @extra
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
