[CmdletBinding()]
param(
    [Parameter(Mandatory)][ValidateNotNullOrEmpty()][string]$ProjectRoot,
    [Parameter(Mandatory)][ValidateNotNullOrEmpty()][string]$Change,
    [Parameter(Mandatory)][ValidateSet('art', 'psd-layers', 'rig', 'runtime', 'coopanion-pack')][string]$Layer
)

$ErrorActionPreference = 'Stop'
$project = (Resolve-Path -LiteralPath $ProjectRoot).Path
$iterations = Join-Path $project 'iterations'
if (-not (Test-Path -LiteralPath $iterations -PathType Container)) { throw "iterations/ not found in $project" }
$existing = Get-ChildItem -LiteralPath $iterations -Directory | Where-Object Name -Match '^\d{4}-'
$last = 0
foreach ($folder in $existing) {
    $number = 0
    if ([int]::TryParse($folder.Name.Substring(0, 4), [ref]$number) -and $number -gt $last) { $last = $number }
}
$next = $last + 1
$slug = [regex]::Replace($Change.ToLowerInvariant(), '[^a-z0-9]+', '-').Trim('-')
if ([string]::IsNullOrWhiteSpace($slug)) { $slug = $Layer }
$name = '{0:D4}-{1}' -f $next, $slug
$folderPath = Join-Path $iterations $name
if (Test-Path -LiteralPath $folderPath) { throw "Iteration already exists: $folderPath" }
New-Item -ItemType Directory -Path (Join-Path $folderPath 'before') -Force | Out-Null
New-Item -ItemType Directory -Path (Join-Path $folderPath 'after') -Force | Out-Null
$escapedChange = $Change.Replace('|', '\|')
$content = @"
# Iteration $next — $escapedChange

- Created: $([DateTime]::Now.ToString('yyyy-MM-dd HH:mm:ss'))
- Goal: $escapedChange
- Layer changed: $Layer
- Baseline checkpoint: copy the last known-good PSD2Live project/export/pack into ``before/`` as relevant.
- Result checkpoint: put the candidate artifacts in ``after/``; keep the source `.psd2live` project editable.
- Same acceptance poses: front idle / speech / selected expressions / side idle / walk both directions / back-facing states / front↔side / side↔back / back↔front / selected body actions / resize / drag-drop / touch / interrupted or reversed transition / mirroring (mark only the stages and behaviors actually checked; mark unchecked items N/A with reason)
- Checks: source PSD/composite / PSD2Live preview / exported runtime / Coopanion import and desktop (mark only the stages actually checked; preview is not runtime proof)
- Result and evidence:
- Regressions:
- Keep or revert:
- Next smallest change:
"@
$content | Set-Content -LiteralPath (Join-Path $folderPath 'iteration.md') -Encoding utf8
$indexPath = Join-Path $iterations 'iteration-log.md'
if (-not (Test-Path -LiteralPath $indexPath -PathType Leaf)) {
    '# Iteration log' | Set-Content -LiteralPath $indexPath -Encoding utf8
}
Add-Content -LiteralPath $indexPath -Value "`n- [$name]($name/iteration.md) — $Layer — $escapedChange" -Encoding utf8
Write-Output "Created iteration record: $folderPath"
