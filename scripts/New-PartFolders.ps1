[CmdletBinding()]
param(
    [Parameter(Mandatory)][ValidateNotNullOrEmpty()][string]$ProjectRoot,
    [Parameter(Mandatory)][ValidateNotNullOrEmpty()][string[]]$Part
)

$ErrorActionPreference = 'Stop'
$project = [IO.Path]::GetFullPath($ProjectRoot)
$partsRoot = Join-Path $project 'art\parts'
if (-not (Test-Path -LiteralPath $project -PathType Container)) {
    throw "Character project folder does not exist: $project"
}
if (-not (Test-Path -LiteralPath $partsRoot -PathType Container)) {
    throw "Parts root does not exist. Create the character project first: $partsRoot"
}

function ConvertTo-PartSlug([string]$Value) {
    $slug = [regex]::Replace($Value.Trim().ToLowerInvariant(), '[^\p{L}\p{Nd}]+', '-')
    $slug = $slug.Trim('-')
    if ([string]::IsNullOrWhiteSpace($slug)) { throw "Part name has no usable letters or digits: '$Value'" }
    return $slug
}

$partMap = foreach ($name in $Part) {
    $slug = ConvertTo-PartSlug $name
    [PSCustomObject]@{ Name = $name.Trim(); Slug = $slug }
}
$duplicates = @($partMap | Group-Object Slug | Where-Object Count -gt 1)
if ($duplicates.Count -gt 0) {
    $names = ($duplicates | ForEach-Object Name) -join ', '
    throw "Part names normalize to duplicate folders: $names"
}

$indexPath = Join-Path $partsRoot 'README.md'
if (-not (Test-Path -LiteralPath $indexPath -PathType Leaf)) {
    @'
# Part asset index

Create one subfolder per approved art part. Keep each transparent part/state as a separate image file; never combine distinct rig parts in one image.

Use `<part>-001.png`, `<part>-002.png`, and increment the number for each new state or iteration. Record what each number contains in that part folder's `README.md`; never overwrite an earlier image. Keep pose sheets and composite previews in `art/motion-references/` or `art/previews/`, not in a part folder.

## Parts
'@ | Set-Content -LiteralPath $indexPath -Encoding utf8
}
$index = Get-Content -LiteralPath $indexPath -Raw

foreach ($item in $partMap) {
    $folder = Join-Path $partsRoot $item.Slug
    New-Item -ItemType Directory -Path $folder -Force | Out-Null
    $readmePath = Join-Path $folder 'README.md'
    if (-not (Test-Path -LiteralPath $readmePath -PathType Leaf)) {
        $partReadme = @"
# $($item.Name)

- Folder / filename stem: ``$($item.Slug)``
- Part role and side:
- Approved design source:
- State/variant map:

| File | State / variant | Iteration | Review status |
|---|---|---:|---|
| ``$($item.Slug)-001.png`` |  | 1 | planned |

Keep every part image as its own file. Increment the sequence for each new state or revision; do not overwrite an earlier file.
"@
        $partReadme | Set-Content -LiteralPath $readmePath -Encoding utf8
    }
    $entry = "- [ ] ``$($item.Slug)/`` — ``$($item.Name)``"
    if ($index -notmatch [regex]::Escape($entry)) {
        Add-Content -LiteralPath $indexPath -Value $entry -Encoding utf8
        $index += "`n$entry"
    }
    Write-Output "Prepared part folder: $folder"
}
