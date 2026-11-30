param([string]$SourceDirectory, [switch]$CheckOnly)
$ErrorActionPreference = 'Stop'
$productionRoot = 'C:\Ai Projects\AA\AA Codex\the-genius-song-production'
if ($SourceDirectory -and [IO.Path]::GetFullPath($SourceDirectory).TrimEnd('\') -ne $productionRoot) {
    throw 'Wrong repository. Use the reconciled affiliate-auto production checkout.'
}
$scriptPath = Join-Path $productionRoot 'tools\deploy-live.ps1'
if (-not (Test-Path -LiteralPath $scriptPath)) { throw 'The reconciled production checkout is missing. Do not create a Pages project.' }
Write-Host "Using verified production source: $productionRoot"
if ($CheckOnly) { & powershell -NoProfile -ExecutionPolicy Bypass -File $scriptPath -CheckOnly }
else { & powershell -NoProfile -ExecutionPolicy Bypass -File $scriptPath }
exit $LASTEXITCODE
