[CmdletBinding()]
param(
    [Parameter(Mandatory)][ValidateNotNullOrEmpty()][string]$ProjectRoot,
    [string]$Id,
    [string]$DisplayName,
    [string]$Author = 'TODO'
)

$ErrorActionPreference = 'Stop'
$projectPath = (Resolve-Path -LiteralPath $ProjectRoot).Path
$metadataPath = Join-Path $projectPath 'project.json'
if (-not (Test-Path -LiteralPath $metadataPath)) { throw "project.json not found in $projectPath; create the character project first." }
$metadata = Get-Content -LiteralPath $metadataPath -Raw | ConvertFrom-Json
if ([string]::IsNullOrWhiteSpace($Id)) { $Id = [string]$metadata.id }
if ([string]::IsNullOrWhiteSpace($DisplayName)) { $DisplayName = [string]$metadata.displayName }
if ($Id -notmatch '^[a-z0-9]+(?:-[a-z0-9]+)*$') { throw 'Pack id must use lowercase ASCII letters, digits and single hyphens.' }
if ($Id -in @('coo', 'whale', 'kitten')) { throw "'$Id' is reserved by Coopanion. Choose another pack id." }

$packPath = Join-Path $projectPath 'coopanion\figure-pack'
if (Test-Path -LiteralPath $packPath) { throw "Pack folder already exists; refusing to overwrite: $packPath" }
$templateRoot = Join-Path (Split-Path -Parent $PSScriptRoot) 'templates\figure-pack-starter'
if (-not (Test-Path -LiteralPath $templateRoot)) { throw 'Figure-pack starter template is missing.' }
New-Item -ItemType Directory -Path $packPath -Force | Out-Null
Copy-Item -Path (Join-Path $templateRoot '*') -Destination $packPath -Recurse
foreach ($view in @('front', 'side', 'back')) {
    New-Item -ItemType Directory -Path (Join-Path $packPath "model\$view") -Force | Out-Null
}
New-Item -ItemType Directory -Path (Join-Path $packPath 'runtime') -Force | Out-Null

$nameJson = ConvertTo-Json -InputObject $DisplayName -Compress
$authorJson = ConvertTo-Json -InputObject $Author -Compress
$aboutZhJson = ConvertTo-Json -InputObject "$DisplayName 的 Coopanion 桌宠形象。此脚手架使用占位图，尚未接入 Live2D 运行时。" -Compress
$aboutEnJson = ConvertTo-Json -InputObject "Coopanion figure pack for $DisplayName. This scaffold uses placeholder art and has no Live2D runtime yet." -Compress
$manifestPath = Join-Path $packPath 'figure.json'
$manifest = Get-Content -LiteralPath $manifestPath -Raw
$manifest = $manifest.Replace('__PACK_ID__', $Id)
$manifest = $manifest.Replace('__DISPLAY_NAME_JSON__', $nameJson)
$manifest = $manifest.Replace('__AUTHOR_JSON__', $authorJson)
$manifest = $manifest.Replace('__ABOUT_ZH_JSON__', $aboutZhJson)
$manifest = $manifest.Replace('__ABOUT_EN_JSON__', $aboutEnJson)
$manifest | Set-Content -LiteralPath $manifestPath -Encoding utf8

$readmePath = Join-Path $packPath 'README.md'
$packReadme = Get-Content -LiteralPath $readmePath -Raw
$packReadme = $packReadme.Replace('__DISPLAY_NAME__', $DisplayName).Replace('__PACK_ID__', $Id)
$packReadme | Set-Content -LiteralPath $readmePath -Encoding utf8
Write-Output "Created Coopanion figure-pack scaffold: $packPath"
Write-Output 'It renders a placeholder body through Coopanion kit. Replace it only after selecting and testing the Live2D runtime bridge.'
