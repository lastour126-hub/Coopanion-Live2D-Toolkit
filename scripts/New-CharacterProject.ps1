[CmdletBinding()]
param(
    [Parameter(Mandatory)][ValidateNotNullOrEmpty()][string]$Name,
    [string]$Id,
    [string]$WorkspaceRoot = (Join-Path (Split-Path -Parent (Split-Path -Parent $PSScriptRoot)) 'characters')
)

$ErrorActionPreference = 'Stop'
if ([string]::IsNullOrWhiteSpace($Id)) {
    $Id = [regex]::Replace($Name.ToLowerInvariant(), '[^a-z0-9]+', '-').Trim('-')
}
if ($Id -notmatch '^[a-z0-9]+(?:-[a-z0-9]+)*$') {
    throw "Id must use lowercase ASCII letters, digits and single hyphens. For a non-Latin name, pass an explicit -Id."
}

$root = [IO.Path]::GetFullPath($WorkspaceRoot)
$folderLabel = $Name.Trim()
foreach ($invalidChar in [IO.Path]::GetInvalidFileNameChars()) {
    $folderLabel = $folderLabel.Replace([string]$invalidChar, '-')
}
$folderLabel = [regex]::Replace($folderLabel, '\s+', '-').Trim([char[]]@(' ', '.', '-'))
if ([string]::IsNullOrWhiteSpace($folderLabel)) { $folderLabel = $Id }
$projectFolderName = "Coopanion-design-$folderLabel"
$project = Join-Path $root $projectFolderName
if (Test-Path -LiteralPath $project) { throw "Project already exists; refusing to overwrite: $project" }
$briefTemplate = Join-Path (Split-Path -Parent $PSScriptRoot) 'templates\character-brief.md'
$promptTemplate = Join-Path (Split-Path -Parent $PSScriptRoot) 'templates\imagegen-prompts.md'
$promptCardsTemplate = Join-Path (Split-Path -Parent $PSScriptRoot) 'templates\imagegen-prompts'
$splitTemplate = Join-Path (Split-Path -Parent $PSScriptRoot) 'templates\live2d-split-patterns.md'
$actionPlanTemplate = Join-Path (Split-Path -Parent $PSScriptRoot) 'templates\coopanion-action-plan.md'
$logTemplate = Join-Path (Split-Path -Parent $PSScriptRoot) 'templates\iteration-log.md'
if (-not (Test-Path -LiteralPath $briefTemplate) -or -not (Test-Path -LiteralPath $promptTemplate) -or -not (Test-Path -LiteralPath $promptCardsTemplate -PathType Container) -or -not (Test-Path -LiteralPath $splitTemplate) -or -not (Test-Path -LiteralPath $actionPlanTemplate) -or -not (Test-Path -LiteralPath $logTemplate)) {
    throw 'One or more toolkit templates are missing. Restore the character brief, action plan, ImageGen prompt cards, split patterns and iteration log.'
}

$directories = @(
    'brief', 'art\reference\views\front', 'art\reference\views\side', 'art\reference\views\back', 'art\motion-references', 'art\inbox', 'art\parts', 'art\previews', 'psd2live\source\front', 'psd2live\source\side', 'psd2live\source\back', 'psd2live\exports\front', 'psd2live\exports\side', 'psd2live\exports\back',
    'coopanion', 'iterations', 'reviews'
)
New-Item -ItemType Directory -Path $root -Force | Out-Null
foreach ($relative in $directories) {
    New-Item -ItemType Directory -Path (Join-Path $project $relative) -Force | Out-Null
}
Copy-Item -LiteralPath $briefTemplate -Destination (Join-Path $project 'brief\character-brief.md')
Copy-Item -LiteralPath $promptTemplate -Destination (Join-Path $project 'brief\imagegen-prompts.md')
Copy-Item -LiteralPath $promptCardsTemplate -Destination (Join-Path $project 'brief\imagegen-prompts') -Recurse
Copy-Item -LiteralPath $splitTemplate -Destination (Join-Path $project 'brief\live2d-split-patterns.md')
Copy-Item -LiteralPath $actionPlanTemplate -Destination (Join-Path $project 'brief\coopanion-action-plan.md')
Copy-Item -LiteralPath $logTemplate -Destination (Join-Path $project 'iterations\iteration-log.md')

$metadata = [ordered]@{
    schemaVersion = 1
    id = $Id
    displayName = $Name
    createdAt = [DateTime]::Now.ToString('o')
    pipeline = [ordered]@{
        art = 'not-started'
        psd2live = [ordered]@{
            front = 'not-started'
            side = 'not-started'
            back = 'not-started'
        }
        runtimeSpike = 'not-started'
        coopanionPack = 'not-started'
    }
}
$metadata | ConvertTo-Json -Depth 6 | Set-Content -LiteralPath (Join-Path $project 'project.json') -Encoding utf8
$readme = @"
# $Name

Project id: ``$Id``
Workspace: ``$projectFolderName``

Fill in ``brief/character-brief.md`` and ``brief/coopanion-action-plan.md`` before generating assets. Record the character's head/body proportion anchor and custom actions, choose behavior and expression tiers separately, and plan three independent Live2D models: front detail model, right-facing side movement model, and back/turn-transition model. Select only the prompt cards needed for this character under ``brief/imagegen-prompts/``. Coopanion's vocabulary is a compatibility baseline, not a limit on character actions. Keep approved views in ``art/reference/views/front|side|back/``, action sheets in ``art/motion-references/``, unreviewed parallel generation outputs in task-specific ``art/inbox/<task-id>/`` folders, composite checks in ``art/previews/``, and create one ``art/parts/<view>-<part>/`` folder per approved part with ``New-PartFolders.ps1``. The primary agent reviews and integrates each final layer as a separate file named ``<part>-001.png``, ``<part>-002.png``, and so on; map view, side, state and revision in that folder's README. Save a separate editable PSD2Live project plus its PSD or Layout manifest/images in ``psd2live/source/front|side|back/``; put matching exports in ``psd2live/exports/front|side|back/``. Build the Coopanion pack under ``coopanion/figure-pack/`` with the toolkit scripts and include all three exports in its model controller.

Use ``iterations/iteration-log.md`` to record one visible change at a time. Do not treat an editor preview as proof that the model runs in Coopanion.
"@
$readme | Set-Content -LiteralPath (Join-Path $project 'README.md') -Encoding utf8
Write-Output "Created character project: $project"
