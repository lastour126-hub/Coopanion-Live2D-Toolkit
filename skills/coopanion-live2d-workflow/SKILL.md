---
name: coopanion-live2d-workflow
description: Use when starting or coordinating a reusable AI-assisted Live2D desktop-pet project for Coopanion, or when a task spans character art, PSD2Live rigging, export and figure-pack integration.
---

# Coopanion Live2D production workflow

Use this as the entry point for a full character project. It coordinates the specialized skills and local scripts; it does not replace visual judgment or the selected model runtime.

## Choose the current stage

| User request / current files | Route |
|---|---|
| Character concept, rough sketch, incomplete design views or design approval | [Character design skill](../designing-coopanion-characters/SKILL.md) first; then route the selected canonical art to the asset skill with its provisional/approved status |
| Approved character art, ImageGen parts or PSD cleanup | [ImageGen asset skill](../imagegen-live2d-assets/SKILL.md) |
| Layer classification, binding, motion, physics or PSD2Live MCP | [PSD2Live iteration skill](../psd2live-agent-iteration/SKILL.md) |
| Figure manifest, runtime bridge, action mapping or import behavior | [Figure-pack bridge skill](../coopanion-figurepack-bridge/SKILL.md) |
| Release preflight, versioning, ZIP contents or packaging evidence | [Figure-pack packaging skill](../packaging-coopanion-figurepacks/SKILL.md) |
| Whole pipeline or change that crosses stages | Read this skill and only the stage skills touched |

## Start or resume a project

- If no project folder exists, run `scripts/New-CharacterProject.ps1` with a stable ASCII `-Id` and display `-Name`; the default folder is `characters/Coopanion-design-<name>`.
- Preserve the character brief, approved reference, layered PSD, `.psd2live` project, named exports and figure pack under the same character folder.
- Before part generation, route through the character-design skill when the user starts from a concept, rough sketch, or incomplete front/side/back production views. Existing approved art can pass through unchanged after its three-view role, proportion and transition anchors are checked.
- Plan independent part sets and PSD2Live source/export projects for front, side and back. Front gets highest detail priority; side and back remain complete motion-ready models and may simplify noncritical adornments.
- After approving the per-view part plan, use `scripts/New-PartFolders.ps1` to create one folder per individual part, with view-prefixed slugs such as `front-eye-left`, `side-arm-near`, and `back-hair`. Keep each image as an individual file named `<part-slug>-<sequence>.png` and record its view/state in that part folder's README.
- Keep one canonical approved design checkpoint. Do not let inferred hidden details, action-pose distortions, or generated alternate views silently redefine the character.
- For character art, keep the `brief/coopanion-action-plan.md` coverage matrix current. Plan body behaviors and facial expressions as equal axes, and confirm the Whale-equivalent baseline actions before scoping higher polish tiers.
- If the pack skeleton is needed, run `scripts/New-FigurePack.ps1 -ProjectRoot <character-folder>` after the project exists. This creates a placeholder SVG figure pack, not a Live2D model.
- For each reviewable revision, run `scripts/New-Iteration.ps1 -ProjectRoot <character-folder> -Layer <art|psd-layers|rig|runtime|coopanion-pack> -Change <short-description>` and keep before/after artifacts in its folder.
- For runtime/API decisions and import debugging, use the figure-pack bridge skill. For a release, use the packaging skill; it runs static validation, packages and inspects the final ZIP, and labels runtime/import evidence accurately.
- Project and pack creation stop when the destination exists. ZIP creation also stops on collision; only that script accepts `-Force` to replace an archive.

## Keep iteration reviewable

Record one observable change per iteration and identify which layer changed: art, PSD layers, rig/parameters, runtime/rendering, or Coopanion mapping. Keep the previous known-good checkpoint. When changing the model, hold the runtime and wrapper fixed; when changing the bridge, hold the model export fixed.

Use `brief/coopanion-action-plan.md` as the acceptance set: front idle/speech/expressions, side idle and walking both directions, back-facing states, each selected body word/state, each selected expression, all three directed view switches, and interrupted/reversed transitions. Then check resizing, drag/drop and interruption in the actual Coopanion desktop app. A PSD2Live preview or a standalone browser demo is evidence for that stage only, not end-to-end acceptance.

## Runtime decision

Coopanion's figure pack is a sandboxed JavaScript body. Choose and spike a renderer route inside that sandbox using three test models and a view controller before building a full character: PSD2Live `.p2lrt` with its browser runtime, or Cubism model files with a compatible runtime. Measure three-model resource cost and test whether the renderer supports crossfades; otherwise use a matched pose and discrete switch. Record versions and licensing. Do not equate successful model exports with a ready Coopanion pack.

## References

- Upstream references: [Coopanion](https://github.com/Pal-AI-Lab/Coopanion) and [PSD2Live](https://github.com/tsunehimatoi/psd2live). Local checkouts are optional; when available, use their docs and code for the exact target versions.
- Reusable inputs and acceptance log: `templates/character-brief.md`, `templates/iteration-log.md`.
- `README.md` at the toolkit root describes the architecture boundary and recommended work loop.
