[CmdletBinding()]
param([Parameter(Mandatory)][ValidateNotNullOrEmpty()][string]$PackPath)

$ErrorActionPreference = 'Stop'
$root = [IO.Path]::GetFullPath((Resolve-Path -LiteralPath $PackPath).Path).TrimEnd([IO.Path]::DirectorySeparatorChar) + [IO.Path]::DirectorySeparatorChar
$manifestPath = Join-Path $root 'figure.json'
if (-not (Test-Path -LiteralPath $manifestPath -PathType Leaf)) { throw "figure.json missing at pack root: $root" }
$figure = Get-Content -LiteralPath $manifestPath -Raw | ConvertFrom-Json
$errors = [Collections.Generic.List[string]]::new()

function Test-LanguageMap($value) {
    if (-not $value) { return $false }
    foreach ($property in $value.PSObject.Properties) {
        if ($property.Value -is [string] -and -not [string]::IsNullOrWhiteSpace($property.Value)) { return $true }
    }
    return $false
}
function Test-PackRelativePath([string]$value) {
    if ([string]::IsNullOrWhiteSpace($value) -or [IO.Path]::IsPathRooted($value)) { return $false }
    if ($value.StartsWith('/') -or $value -match '^[a-z]+:' -or $value -match '[<>"\x00-\x1f]') { return $false }
    if ($value -split '[\\/]' -contains '..') { return $false }
    return $true
}

if ($figure.manifest -isnot [ValueType] -or [double]$figure.manifest -ne 2) { $errors.Add('manifest must be integer 2') }
if ($figure.api -isnot [ValueType] -or [double]$figure.api -ne 2) { $errors.Add('api must be integer 2') }
if ([string]$figure.id -notmatch '^[a-z0-9][a-z0-9-]{0,31}$') { $errors.Add('id must use Coopanion lowercase id syntax (1–32 letters, digits or hyphens)') }
if ([string]$figure.id -in @('coo', 'whale', 'kitten')) { $errors.Add('id conflicts with a built-in Coopanion figure') }
if (-not (Test-LanguageMap $figure.name) -or -not (Test-LanguageMap $figure.about)) { $errors.Add('name and about must contain at least one non-empty localized string') }
if (-not (Test-PackRelativePath ([string]$figure.entry))) { $errors.Add('entry must be a safe relative path inside the pack') }
if ([string]::IsNullOrWhiteSpace([string]$figure.export)) { $errors.Add('export is required') }
if ($figure.vocab -isnot [array]) { $errors.Add('vocab must be an array, even when empty') }
if ($null -ne $figure.axes -and $figure.axes -isnot [array]) { $errors.Add('axes must be an array') }
if ($null -ne $figure.presets -and $figure.presets -isnot [array]) { $errors.Add('presets must be an array') }

$assetPaths = [Collections.Generic.List[string]]::new()
foreach ($field in @('entry', 'thumb', 'model')) {
    $value = $figure.$field
    if ($value -is [string] -and -not [string]::IsNullOrWhiteSpace($value)) {
        if (-not (Test-PackRelativePath $value)) { $errors.Add("$field must be a safe relative path inside the pack: $value") }
        $assetPaths.Add($value)
    }
}
$axisList = @()
if ($figure.axes -is [array]) { $axisList = $figure.axes }
foreach ($axis in $axisList) {
    if ([string]$axis.id -notmatch '^[a-z0-9][a-z0-9-]{0,31}$' -or -not (Test-LanguageMap $axis.name) -or $axis.options -isnot [array] -or $axis.options.Count -eq 0) {
        $errors.Add("invalid axis definition: $($axis.id)")
    }
    foreach ($option in @($axis.options)) {
        if ([string]$option.id -notmatch '^[a-z0-9]{1,24}$' -or -not (Test-LanguageMap $option.name)) { $errors.Add("invalid option in axis '$($axis.id)'") }
        if ($option.thumb) {
            if (-not (Test-PackRelativePath ([string]$option.thumb))) { $errors.Add("option thumb must be a safe relative path: $($option.thumb)") }
            $assetPaths.Add([string]$option.thumb)
        }
    }
}
if ($figure.sounds) {
    foreach ($sound in $figure.sounds.PSObject.Properties) {
        if ($sound.Value.file) { $assetPaths.Add([string]$sound.Value.file) }
    }
}

foreach ($relative in $assetPaths | Select-Object -Unique) {
    if (-not (Test-PackRelativePath $relative)) { $errors.Add("asset path must be a safe relative path inside the pack: $relative"); continue }
    $candidate = [IO.Path]::GetFullPath((Join-Path $root $relative))
    if (-not $candidate.StartsWith($root, [StringComparison]::OrdinalIgnoreCase)) {
        $errors.Add("asset path escapes the pack directory: $relative"); continue
    }
    if (-not (Test-Path -LiteralPath $candidate -PathType Leaf)) { $errors.Add("referenced asset does not exist: $relative") }
}

$moduleFiles = Get-ChildItem -LiteralPath $root -Filter '*.js' -File -Recurse
$codeAssetPaths = [Collections.Generic.List[string]]::new()
foreach ($moduleFile in $moduleFiles) {
    $moduleText = Get-Content -LiteralPath $moduleFile.FullName -Raw
    $moduleDir = Split-Path -Parent $moduleFile.FullName
    $moduleRefs = [Collections.Generic.List[string]]::new()
    $staticImportPattern = '(?m)\b(?:import|export)\s+(?:[^''";]*?\s+from\s*)?[''"](?<path>[^''"]+)[''"]'
    $dynamicImportPattern = '\bimport\(\s*[''"](?<path>[^''"]+)[''"]\s*\)'
    foreach ($pattern in @($staticImportPattern, $dynamicImportPattern)) {
        foreach ($match in [regex]::Matches($moduleText, $pattern)) { $moduleRefs.Add($match.Groups['path'].Value) }
    }
    foreach ($match in [regex]::Matches($moduleText, '\basset\(\s*[''"](?<path>[^''"]+)[''"]\s*\)')) {
        $codeAssetPaths.Add($match.Groups['path'].Value)
    }
    if ($moduleText -match '\bfetch\(\s*[''"]https?://') { $errors.Add("module makes a direct external fetch: $($moduleFile.Name)") }
    foreach ($reference in $moduleRefs | Select-Object -Unique) {
        if (-not $reference.StartsWith('.')) { $errors.Add("module import must be bundled or pack-relative, got '$reference' in $($moduleFile.Name)"); continue }
        $dependency = [IO.Path]::GetFullPath((Join-Path $moduleDir $reference))
        if (-not $dependency.StartsWith($root, [StringComparison]::OrdinalIgnoreCase)) { $errors.Add("module import escapes the pack: $reference in $($moduleFile.Name)"); continue }
        if (-not (Test-Path -LiteralPath $dependency -PathType Leaf)) { $errors.Add("module import file does not exist: $reference in $($moduleFile.Name)") }
    }
}
foreach ($relative in $codeAssetPaths | Select-Object -Unique) {
    if (-not (Test-PackRelativePath $relative)) { $errors.Add("code asset path must be relative to the pack: $relative"); continue }
    $candidate = [IO.Path]::GetFullPath((Join-Path $root $relative))
    if (-not $candidate.StartsWith($root, [StringComparison]::OrdinalIgnoreCase)) { $errors.Add("code asset path escapes the pack: $relative"); continue }
    if (-not (Test-Path -LiteralPath $candidate -PathType Leaf)) { $errors.Add("code references a missing pack asset: $relative") }
}

if ($figure.entry -and $figure.export) {
    $entryFile = [IO.Path]::GetFullPath((Join-Path $root ([string]$figure.entry)))
    if ($entryFile.StartsWith($root, [StringComparison]::OrdinalIgnoreCase) -and (Test-Path -LiteralPath $entryFile -PathType Leaf)) {
        $entryText = Get-Content -LiteralPath $entryFile -Raw
        $exportName = [regex]::Escape([string]$figure.export)
        $exportPattern = "(?m)\bexport\s+(?:(?:async\s+)?function|const|let|var)\s+$exportName\b|(?m)\bexport\s*\{[^}]*\b$exportName\b[^}]*\}"
        if ($entryText -notmatch $exportPattern) { $errors.Add("entry module does not visibly export '$($figure.export)'") }
    }
}

$takenWords = [Collections.Generic.HashSet[string]]::new([StringComparer]::Ordinal)
foreach ($word in @($figure.vocab)) {
    if ([string]::IsNullOrWhiteSpace([string]$word.id)) { $errors.Add('each vocab item needs an id'); continue }
    if ([string]$word.id -notmatch '^[a-z0-9][a-z0-9-]{0,31}$') { $errors.Add("invalid Coopanion vocab id: $($word.id)") }
    if ($word.kind -notin @('expression', 'motion')) { $errors.Add("invalid kind for vocab '$($word.id)'") }
    if (-not (Test-LanguageMap $word.about)) { $errors.Add("vocab '$($word.id)' needs a non-empty about language map") }
    if ($null -eq $word.seconds -or [double]::IsNaN([double]$word.seconds) -or [double]::IsInfinity([double]$word.seconds) -or [double]$word.seconds -le 0) { $errors.Add("vocab '$($word.id)' needs finite positive seconds") }

    if (-not $takenWords.Add([string]$word.id)) { $errors.Add("duplicate vocab id or name: $($word.id)") }
    if ($word.names) {
        foreach ($language in $word.names.PSObject.Properties) {
            if ($language.Value -isnot [array]) { $errors.Add("vocab '$($word.id)' names.$($language.Name) must be an array"); continue }
            foreach ($name in $language.Value) {
                if ($name -isnot [string] -or [string]::IsNullOrWhiteSpace($name) -or $name.Length -gt 32 -or $name -match '[,，、\s【】<>＜＞]') {
                    $errors.Add("invalid inline-action name in vocab '$($word.id)': $name"); continue
                }
                if (-not $takenWords.Add($name)) { $errors.Add("duplicate vocab id or name: $name") }
            }
        }
    }
}

if ($errors.Count -gt 0) { throw ("Figure-pack static check failed:`n - " + ($errors -join "`n - ")) }
Write-Output "Static figure-pack check passed: $($figure.id) v$($figure.version)"
Write-Output "Files checked: $(@($assetPaths | Select-Object -Unique).Count) declared asset paths; Coopanion runtime behavior is not tested by this script."
