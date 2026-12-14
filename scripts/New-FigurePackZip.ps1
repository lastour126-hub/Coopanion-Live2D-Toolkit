[CmdletBinding()]
param(
    [Parameter(Mandatory)][ValidateNotNullOrEmpty()][string]$PackPath,
    [string]$OutputPath,
    [switch]$Force
)

$ErrorActionPreference = 'Stop'
$pack = [IO.Path]::GetFullPath((Resolve-Path -LiteralPath $PackPath).Path)
$validator = Join-Path $PSScriptRoot 'Test-FigurePack.ps1'
& $validator -PackPath $pack
$figure = Get-Content -LiteralPath (Join-Path $pack 'figure.json') -Raw | ConvertFrom-Json
$parent = Split-Path -Parent $pack
if ([string]::IsNullOrWhiteSpace($OutputPath)) { $OutputPath = Join-Path $parent "$($figure.id)-$($figure.version).zip" }
$output = [IO.Path]::GetFullPath($OutputPath)
if ($output.StartsWith($pack.TrimEnd([IO.Path]::DirectorySeparatorChar) + [IO.Path]::DirectorySeparatorChar, [StringComparison]::OrdinalIgnoreCase)) {
    throw 'ZIP output must be outside the pack directory.'
}
if ((Test-Path -LiteralPath $output) -and -not $Force) { throw "Output already exists. Pass -Force to replace it: $output" }
Compress-Archive -Path (Join-Path $pack '*') -DestinationPath $output -CompressionLevel Optimal -Force:$Force
Write-Output "Created Coopanion import ZIP: $output"
