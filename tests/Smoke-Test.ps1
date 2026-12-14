[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
$toolRoot = Split-Path -Parent $PSScriptRoot
$tempBase = [IO.Path]::GetFullPath((Join-Path ([IO.Path]::GetTempPath()) 'sr-coopanion-toolkit-smoke'))
$tempRoot = Join-Path $tempBase ([guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $tempRoot -Force | Out-Null

try {
    $workspace = Join-Path $tempRoot 'characters'
    & (Join-Path $toolRoot 'scripts\New-CharacterProject.ps1') -Name '测试桌宠' -Id 'smoke-test-pet' -WorkspaceRoot $workspace
    $project = Join-Path $workspace 'Coopanion-design-测试桌宠'
    if (-not (Test-Path -LiteralPath $project -PathType Container)) {
        throw 'Character design workspace must default to Coopanion-design-<name>.'
    }
    $projectMetadata = Get-Content -LiteralPath (Join-Path $project 'project.json') -Raw | ConvertFrom-Json
    foreach ($view in @('front', 'side', 'back')) {
        if ($projectMetadata.pipeline.psd2live.$view -ne 'not-started') {
            throw "Project metadata must track PSD2Live status separately for $view."
        }
    }
    if (-not (Test-Path -LiteralPath (Join-Path $project 'brief\imagegen-prompts.md'))) {
        throw 'ImageGen prompt cards were not copied into the character project.'
    }
    if (-not (Test-Path -LiteralPath (Join-Path $project 'brief\live2d-split-patterns.md'))) {
        throw 'Live2D split patterns were not copied into the character project.'
    }
    if (-not (Test-Path -LiteralPath (Join-Path $project 'brief\coopanion-action-plan.md'))) {
        throw 'Coopanion action planning matrix was not copied into the character project.'
    }
    foreach ($directory in @('art\reference', 'art\reference\views\front', 'art\reference\views\side', 'art\reference\views\back', 'art\motion-references', 'art\inbox', 'art\parts', 'art\previews', 'psd2live\source\front', 'psd2live\source\side', 'psd2live\source\back', 'psd2live\exports\front', 'psd2live\exports\side', 'psd2live\exports\back')) {
        if (-not (Test-Path -LiteralPath (Join-Path $project $directory) -PathType Container)) {
            throw "Character asset workspace directory was not created: $directory"
        }
    }
    $partFolderScript = Join-Path $toolRoot 'scripts\New-PartFolders.ps1'
    & $partFolderScript -ProjectRoot $project -Part @('front-eye-left', 'front-eye-right', 'side-arm-near')
    foreach ($part in @('front-eye-left', 'front-eye-right', 'side-arm-near')) {
        $partFolder = Join-Path $project "art\parts\$part"
        if (-not (Test-Path -LiteralPath $partFolder -PathType Container)) {
            throw "Part-specific folder was not scaffolded: $part"
        }
        $partReadme = Get-Content -LiteralPath (Join-Path $partFolder 'README.md') -Raw
        if ($partReadme -notmatch [regex]::Escape("$part-001.png")) {
            throw "Part folder must document the <part>-<sequence> filename pattern: $part"
        }
    }
    & $partFolderScript -ProjectRoot $project -Part @('front-eye-left', 'side-arm-near')
    if ((Get-Content -LiteralPath (Join-Path $project 'art\parts\front-eye-left\README.md') -Raw) -notmatch 'front-eye-left-001.png') {
        throw 'Re-running part folder scaffolding must preserve existing per-part records.'
    }
    $partPromptCards = Join-Path $project 'brief\imagegen-prompts'
    foreach ($card in @('00-common.md', '01-head-face.md', '02-eyes.md', '03-mouth.md', '04-hair.md', '05-body-and-clothes.md', '06-accessories.md', '07-expressions.md', '08-repair-and-qa.md', '09-coopanion-motion.md', '10-outfit-and-scheme-variants.md', '11-planning-and-layout.md', '12-character-design.md')) {
        if (-not (Test-Path -LiteralPath (Join-Path $partPromptCards $card))) {
            throw "ImageGen part prompt card was not copied: $card"
        }
    }
    $commonPrompt = Get-Content -LiteralPath (Join-Path $partPromptCards '00-common.md') -Raw
    $motionPrompt = Get-Content -LiteralPath (Join-Path $partPromptCards '09-coopanion-motion.md') -Raw
    $viewPrompt = Get-Content -LiteralPath (Join-Path $partPromptCards '12-character-design.md') -Raw
    $viewPlanPrompt = Get-Content -LiteralPath (Join-Path $partPromptCards '11-planning-and-layout.md') -Raw
    $viewQaPrompt = Get-Content -LiteralPath (Join-Path $partPromptCards '08-repair-and-qa.md') -Raw
    $actionPlan = Get-Content -LiteralPath (Join-Path $project 'brief\coopanion-action-plan.md') -Raw
    $characterBrief = Get-Content -LiteralPath (Join-Path $project 'brief\character-brief.md') -Raw
    $designSkill = Get-Content -LiteralPath (Join-Path $toolRoot 'skills\designing-coopanion-characters\SKILL.md') -Raw
    $assetSkill = Get-Content -LiteralPath (Join-Path $toolRoot 'skills\imagegen-live2d-assets\SKILL.md') -Raw
    $psdSkill = Get-Content -LiteralPath (Join-Path $toolRoot 'skills\psd2live-agent-iteration\SKILL.md') -Raw
    $bridgeSkill = Get-Content -LiteralPath (Join-Path $toolRoot 'skills\coopanion-figurepack-bridge\SKILL.md') -Raw
    if ($commonPrompt -notmatch '比例锚点' -or $commonPrompt -notmatch '全身高/头高比') {
        throw 'Shared ImageGen prompt must lock and verify the approved body proportion.'
    }
    if ($commonPrompt -match 'eye-iris_L_open_v001' -or $commonPrompt -notmatch 'art/parts/<part-slug>' -or $commonPrompt -notmatch '<part-slug>-001.png') {
        throw 'ImageGen filename and integration guidance must match the per-part folder contract.'
    }
    if ($motionPrompt -match '未指定时建议约.?2头身') {
        throw 'Motion master prompt must not impose a default two-head proportion.'
    }
    if ($motionPrompt -notmatch '自定义桌宠动作设计卡') {
        throw 'Motion prompt library must include a template for custom actions beyond the Coopanion baseline.'
    }
    foreach ($phrase in @('正面身份/细节模型', '右向侧面运动模型', '背面/转身模型')) {
        if ($viewPrompt -notmatch [regex]::Escape($phrase)) { throw "Character design prompts are missing the three-view role: $phrase" }
    }
    if ($viewPrompt -notmatch '逐次只生成' -or $viewPrompt -notmatch '背面中性模型基准') {
        throw 'Canonical view prompts must generate one angle per task and define a production back model.'
    }
    if ($viewPlanPrompt -notmatch '三套独立模型' -or $viewPlanPrompt -notmatch '独立 PSD2Live 工程') {
        throw 'Planning prompts must require three independent view models and projects.'
    }
    if ($viewQaPrompt -notmatch '三套模型一致性' -or $actionPlan -notmatch '三套独立 Live2D 模型') {
        throw 'Three-model consistency QA and action-plan view requirements are not connected.'
    }
    foreach ($field in @('Front identity reference', 'side movement master', 'back-facing model', 'Shared transition pose')) {
        if ($characterBrief -notmatch [regex]::Escape($field)) { throw "Character brief is missing view-set field: $field" }
    }
    foreach ($field in @('Front Live2D model', 'Side Live2D model', 'Back Live2D model', 'Shared transition pose')) {
        if ($characterBrief -notmatch [regex]::Escape($field)) { throw "Character brief is missing separate view-model field: $field" }
    }
    if ($commonPrompt -notmatch '独立 Live2D 模型/PSD2Live 项目' -or $commonPrompt -notmatch '正面是细节主模型' -or $commonPrompt -notmatch '侧面承接走跑' -or $commonPrompt -notmatch '侧/背模型可简化') {
        throw 'Shared prompts must specify separate view rigs and front-first detail priority.'
    }
    if ($psdSkill -notmatch 'separate model projects' -or $assetSkill -notmatch 'independent part set') {
        throw 'Art-to-PSD2Live workflow must keep view-specific models and part sets independent.'
    }
    if ($bridgeSkill -notmatch 'view-state controller that owns three independent model' -or $bridgeSkill -notmatch 'transition pose') {
        throw 'Coopanion bridge workflow must map turning to coordinated view-model switching.'
    }
    if ($designSkill -notmatch 'three production views' -or $designSkill -notmatch 'Each view gets its own part set and PSD2Live project') {
        throw 'Character design workflow must require three production models and independent projects.'
    }
    if ((Get-Content -LiteralPath (Join-Path $partPromptCards '12-character-design.md') -Raw) -notmatch '不附加.*身份锚点') {
        throw 'Text-only concept exploration must have a prompt route without an existing identity anchor.'
    }
    & (Join-Path $toolRoot 'scripts\New-Iteration.ps1') -ProjectRoot $project -Layer rig -Change 'mouth sync'
    if (-not (Test-Path -LiteralPath (Join-Path $project 'iterations\0001-mouth-sync\iteration.md'))) {
        throw 'Iteration record was not created in the expected numbered folder.'
    }
    $iteration = Get-Content -LiteralPath (Join-Path $project 'iterations\0001-mouth-sync\iteration.md') -Raw
    foreach ($gate in @('front idle', 'walk both directions', 'back-facing states', 'back↔front', 'selected body actions', 'selected expressions', 'resize', 'drag', 'interrupted or reversed transition', 'mark only the stages actually checked')) {
        if ($iteration -notmatch [regex]::Escape($gate)) { throw "Iteration record is missing acceptance gate: $gate" }
    }
    if ((Get-Content -LiteralPath (Join-Path $project 'iterations\iteration-log.md') -Raw) -notmatch '0001-mouth-sync') {
        throw 'Iteration summary index was not updated.'
    }
    & (Join-Path $toolRoot 'scripts\New-FigurePack.ps1') -ProjectRoot $project -Author 'Smoke Test'
    $pack = Join-Path $project 'coopanion\figure-pack'
    foreach ($view in @('front', 'side', 'back')) {
        if (-not (Test-Path -LiteralPath (Join-Path $pack "model\$view") -PathType Container)) {
            throw "Figure-pack scaffold is missing its $view model directory."
        }
    }
    $validator = Join-Path $toolRoot 'scripts\Test-FigurePack.ps1'
    $manifestPath = Join-Path $pack 'figure.json'
    $validManifestText = Get-Content -LiteralPath $manifestPath -Raw
    $manifest = $validManifestText | ConvertFrom-Json

    $manifest.vocab[0].names.en = @('neutral')
    $manifest | ConvertTo-Json -Depth 12 | Set-Content -LiteralPath $manifestPath -Encoding utf8
    $rejected = $false
    try { & $validator -PackPath $pack } catch { $rejected = $true }
    if (-not $rejected) { throw 'Validator must reject a vocab alias that duplicates its word id.' }

    $manifest = $validManifestText | ConvertFrom-Json
    $manifest | Add-Member -NotePropertyName thumb -NotePropertyValue '../outside.png' -Force
    $manifest | ConvertTo-Json -Depth 12 | Set-Content -LiteralPath $manifestPath -Encoding utf8
    $rejected = $false
    try { & $validator -PackPath $pack } catch { $rejected = $true }
    if (-not $rejected) { throw 'Validator must reject a manifest asset path that escapes the pack.' }

    Set-Content -LiteralPath $manifestPath -Value $validManifestText -Encoding utf8
    $probe = Join-Path $pack 'runtime-probe.js'
    "import './missing-runtime.js';" | Set-Content -LiteralPath $probe -Encoding utf8
    $rejected = $false
    try { & $validator -PackPath $pack } catch { $rejected = $true }
    if (-not $rejected) { throw 'Validator must reject a missing pack-relative JavaScript import.' }

    "fetch(asset('missing-model.bin'));" | Set-Content -LiteralPath $probe -Encoding utf8
    $rejected = $false
    try { & $validator -PackPath $pack } catch { $rejected = $true }
    Remove-Item -LiteralPath $probe -Force
    if (-not $rejected) { throw 'Validator must reject a missing asset() reference in a pack module.' }
    & $validator -PackPath $pack
    & (Join-Path $toolRoot 'scripts\New-FigurePackZip.ps1') -PackPath $pack
    $archive = Join-Path (Split-Path -Parent $pack) 'smoke-test-pet-0.1.0.zip'
    if (-not (Test-Path -LiteralPath $archive -PathType Leaf)) { throw 'ZIP output was not created.' }

    Add-Type -AssemblyName System.IO.Compression.FileSystem
    $zip = [IO.Compression.ZipFile]::OpenRead($archive)
    try {
        $entries = @($zip.Entries | ForEach-Object FullName)
        if ('figure.json' -notin $entries -or 'figure.js' -notin $entries) {
            throw 'ZIP must put figure.json and figure.js at the archive root.'
        }
    } finally {
        $zip.Dispose()
    }
    $archiveHash = (Get-FileHash -LiteralPath $archive -Algorithm SHA256).Hash
    $collisionRejected = $false
    try { & (Join-Path $toolRoot 'scripts\New-FigurePackZip.ps1') -PackPath $pack } catch { $collisionRejected = $true }
    if (-not $collisionRejected) { throw 'ZIP creation must refuse to overwrite an existing archive unless Force is explicitly supplied.' }
    if ((Get-FileHash -LiteralPath $archive -Algorithm SHA256).Hash -ne $archiveHash) {
        throw 'A rejected archive collision must leave the existing ZIP unchanged.'
    }
    $insidePackRejected = $false
    try { & (Join-Path $toolRoot 'scripts\New-FigurePackZip.ps1') -PackPath $pack -OutputPath (Join-Path $pack 'nested.zip') } catch { $insidePackRejected = $true }
    if (-not $insidePackRejected) { throw 'ZIP output must be outside the pack directory.' }
    Write-Output 'Toolkit smoke check passed: scaffold, manifest validation and root-level ZIP packaging.'
} finally {
    $resolved = [IO.Path]::GetFullPath($tempRoot)
    if (-not $resolved.StartsWith($tempBase + [IO.Path]::DirectorySeparatorChar, [StringComparison]::OrdinalIgnoreCase)) {
        throw "Refusing to remove a temp path outside the smoke-test directory: $resolved"
    }
    Remove-Item -LiteralPath $resolved -Recurse -Force
}
