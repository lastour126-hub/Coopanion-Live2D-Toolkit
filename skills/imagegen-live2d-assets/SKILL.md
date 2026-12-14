---
name: imagegen-live2d-assets
description: Use when generating or revising character art for a Live2D model, preparing layered PSD assets, or fixing gaps and occlusion in PSD layers before rigging.
---

# ImageGen to Live2D assets

## Goal

Turn an existing approved character design image into a planned, editable set of Live2D layers. ImageGen can help inspect and extend parts, but it does not guarantee exact registration, clean alpha edges, hidden pixels or a correctly layered PSD.

## Workflow

1. Start from `templates/character-brief.md`. Treat the supplied/approved character design image as the identity source. Record the canvas, angle, silhouette, palette, outfit, desktop-pet scale and requested motions; do not start by regenerating a reference unless the user asks for redesign.
2. Plan body behavior and facial expression as equal, separate axes using `templates/coopanion-action-plan.md`. Let the user choose a behavior-fidelity tier and a face-fidelity tier (they may differ). Tier 1 on both axes is Whale-equivalent functional coverage of the common Coopanion kit motions and expressions; higher tiers polish transitions, add character-specific acting and expand visual detail rather than removing the baseline. Recommend both tiers and wait for the user's choice when scope is unclear. The prompt library is an optional implementation menu, not a checklist. If the user has already specified scope or asked the agent to choose, record the choice and proceed without asking again.
3. Audit reference coverage for three production models: front-facing identity/detail, full-body right-facing side movement, and full-body back/turn continuity. Preserve any supplied approved view that already meets its role; make missing views one at a time and never treat a three-panel sheet as a registered part source. Record shared canvas, proportions, baseline, pivot and transition-neutral pose. Each view has an independent part set, source PSD/Layout and PSD2Live project/export. Front gets the highest detail priority; side and back remain complete production models and may simplify only noncritical adornment. Use `templates/live2d-split-patterns.md` and `templates/imagegen-prompts.md` to choose only relevant view, motion and part cards.
4. Confirm every selected behavior and face state against its implementation: what is triggered, which body/face channels react, what can reuse existing layers/rig parameters, what needs an action reference or replacement part, what covers it, and what hidden pixels must be added. Keep left/right from the character's perspective. Ask about meaningful visual ambiguity rather than inventing hidden design details.
5. Finalize separate approved part lists for front, side and back, then run `scripts/New-PartFolders.ps1 -ProjectRoot <character-folder> -Part <view-part-slug>...` to create one folder per individual part under `art/parts/`. Use view-prefixed descriptive slugs such as `front-eye-left`, `side-arm-near`, and `back-hair-tie`; a combined task group may share an agent but every part still gets its own folder. Each final standalone part/state image is named `<part-slug>-001.png`, `<part-slug>-002.png`, and incremented without overwriting earlier files. Record view, side, state, reference source and revision mapping in that part folder's README.
6. After the user approves the behavior/face coverage matrix and part plan, default to subagents for parallel ImageGen work when multiple independent tasks remain. Split work by coherent group (for example, locomotion/posture references, face features, hair physics, body/clothes), not one agent per tiny layer. Give every subagent the canonical identity reference plus only task-relevant view references, each reference's status and role, common prompt block, selected behavior and face tiers, exact actions and part-card links, naming rules and a unique staging folder under `art/inbox/<task-id>/`. Never ask an agent to combine front/side/back references into a production layer. Keep coupled tasks together; sequence any geometry-dependent work. The primary agent owns shared design decisions, resolves conflicts, reviews motion continuity and facial consistency, then integrates each accepted final layer into its own `art/parts/<part-slug>/` folder and updates its README. If subagents are unavailable, stage serial outputs the same way and continue with the approved plan.
7. Generate or repair the selected layers against the same canonical design reference. Preserve full-canvas coordinates, scale, orientation and anchor. If ImageGen cannot keep alignment or transparency reliable, treat its result as paint to extract/align manually rather than replacing the PSD layer wholesale.
8. Choose an intake route independently for each view: assemble three view-specific layered PSDs, or import discrete PNGs through one `psd2live-layout` manifest per view. Verify each image's actual pixel dimensions, canvas placement, layer order and tags against that view's approved part plan; never guess a crop offset. Extend hidden art for the actions assigned to that view. Keep each source set, import-ready artifact and editable PSD2Live project/checkpoint distinct.
9. Name layers with clear English or Chinese part labels recognized by PSD2Live. Check RGB/bit depth and rasterize effects that will not survive import. Keep the original reference, per-part folders, individual files and iteration notes alongside the PSD.
10. Inspect the composite at rest and at the selected motion extremes: hide occluders to inspect hidden coverage, then offset/rotate parts to reveal seams, gaps, wrong overlap and left/right mistakes before rig tuning.

## Detail tiers

### Behavior fidelity

| Tier | Choose this for | Typical scope |
|---|---|---|
| 1. Whale-equivalent baseline | All common Coopanion body signals have a readable response | Full-body side master; idle/talk, side-walk both directions, run/jump/hop, turn/look, sit/sleep, pickup/drag/release, gestures and core kit actions. Reuse the rig where possible; create only essential state parts. |
| 2. Polished movement | Natural weight, timing and transitions | Refine start/stop, jump/land, sit/stand, carried/released; add timing/pose references where movement looks mechanical. |
| 3. Character acting | Touch, conversation and action words feel personal | Character-specific poke/pat reactions, listen/thinking poses, wave/nod/bow, shiver or species actions with secondary motion. |
| 4. Complete action set | High finish and broad variants | Supported custom dance/spin/flap/roll, directional artwork, outfit variants and bespoke action chains. |

### Facial-expression fidelity

| Tier | Choose this for | Typical scope |
|---|---|---|
| 1. Whale-equivalent baseline | All common kit expressions are visually mapped | Neutral, blink/talk, happy, surprised, angry, sad, sleepy, thinking and other target-version expression words; reuse parts/parameters where possible. |
| 2. Polished expressions | Core states read clearly and transition well | Refine selected brow, eyelid, mouth and lip shapes; improve the talk range. |
| 3. Characterized expressions | Face and body behavior combine coherently | Asymmetric expressions, richer emotional states and defined combinations with touch, sleep and gestures. |
| 4. Complete face | Full custom expression language | All selected kit and custom words, detailed mouth shapes, Blend Shapes and outfit/direction adaptations where needed. |

These are starting points, not fixed layer counts. Tier 1 means Whale-equivalent behavior/expression coverage, not a static bust; it does not mean creating a separate pose sheet for every motion. Keep both axes visible in the recommendation, e.g. behavior 2 + face 1. Use existing parts and rig/kit controls when they provide a readable response; generate new references/parts only for missing poses, transitions or character-specific effects. An explicit “minimum viable Coopanion pet” request selects Tier 1 on both axes; an explicit request for all supported detail selects Tier 4.

## Subagent work packets

Each packet states: approved reference path; selected behavior and expression tiers; exact actions and layer labels; whether the task is a pose reference or final art layer; prompt-card paths; known occluders and hidden-paint needs; canvas/anchor conventions; output folder and filenames; and acceptance poses. Subagents do not revise the approved reference or split plan. The primary agent integrates only after each packet returns its images and notes, then checks the complete composite across packet boundaries. Do not parallelize a dependent or tightly coupled pair until their shared geometry is agreed.

## Revision contract

Each art revision records the requested visual delta and the parts that may change. Preserve the approved reference and canvas geometry. Change one part or one tightly coupled set per iteration; update the split plan if boundaries or motion goals change. Rebuild the import PSD only after reviewing the source layers and neighboring occlusion.

## Hand-off checklist

- The split profile and intended motions are recorded.
- Front identity, right-facing side movement and back/turn-continuity model references are present or explicitly listed as pending production tasks.
- Three independent PSD2Live source projects and exports exist, one for each view; the action plan maps transitions and gives each model its movement responsibilities.
- Each model uses the shared proportion, canvas, ground-line, pivot and neutral-transition anchors. Front has the highest detail priority; side/back remain independently usable models.
- View-specific source/reference images and either the matching editable PSD or verified Layout manifest plus its source images are saved with each `.psd2live` project.
- Every part has its own view-prefixed `art/parts/<view>-<part-slug>/` folder, every part/state is an individual image named `<part-slug>-<sequence>.png`, and each folder maps view/side/state/revision. Unreviewed generated files remain in unique `art/inbox/<task-id>/` folders until integration.
- Moving parts are separate; overlaps contain enough hidden paint.
- Eyes, eyelids and mouth have the coverage needed for their intended movement.
- Both screen directions are checked; any non-mirrorable art has an approved alternate.
- Layer names and side labels are unambiguous.
- The approved reference and target pose/size are recorded.
- A flattened preview matches the approved design.

For split profiles and sample study notes, consult `../../templates/live2d-split-patterns.md`; for prompt cards, consult `../../templates/imagegen-prompts.md`. For classifier names and art boundaries, consult the [PSD2Live README](https://github.com/tsunehimatoi/psd2live) and [PSD layer specification](https://github.com/tsunehimatoi/psd2live/blob/master/docs/zh/spec/PSD_LAYER_SPEC.md), checking against the version in use.
