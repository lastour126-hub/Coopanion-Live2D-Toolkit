---
name: designing-coopanion-characters
description: Use when a Coopanion desktop-pet project starts from a character concept, rough sketch, or incomplete turnaround, or when an existing design needs a production-ready visual specification before asset creation.
---

# Designing Coopanion Characters

Create or complete the character's canonical production design before turning it into Live2D parts. Record whether the chosen reference is provisional or user-approved. This stage produces a stable design reference and handoff; it does not split layers, rig the model, or implement the figure pack.

## Choose the design route

| Starting material | Route |
|---|---|
| Approved character art with enough views and detail | Audit it, record the design anchors, and pass it through unchanged. |
| Approved art missing one or more model views or a motion-critical detail | Preserve the design and create only the missing companion view/detail. Mark anything that cannot be inferred for review. |
| Rough sketch or written concept, with a request to design | Develop a coherent visual direction and production reference set from the brief. |

Treat a supplied approved design as the identity source. Do not silently redesign it, change its proportions, outfit, palette, or signature details. When the user asks for a redesign, keep the previous design and requested delta explicit so the new direction remains reviewable.

## Build the production design

1. Read `../../templates/character-brief.md` and `../../templates/coopanion-action-plan.md`. Record role/personality, species or body type, intended screen size, proportion anchor, palette, outfit, signature features, required body actions, and art/runtime constraints. For a concept-only start, turn the user's description into this brief and label any decisions that are your recommendations.
2. Audit whether the reference supports all three production models: front-facing identity and facial detail, full-body right-facing side movement, and full-body back-facing structure/transition. Check silhouette, clothing/limb overlap, mirror-sensitive features, and body-part proportions. Use `../../templates/imagegen-prompts/11-planning-and-layout.md` for the audit if useful.
3. If the visual direction itself is unresolved, prepare a small set of distinct design directions and recommend one against the brief. Use `../../templates/imagegen-prompts/12-character-design.md` for text-only concepts and rough-sketch exploration; this route does not require an approved image or the shared identity-anchor block. Once a direction is selected, it becomes the canonical candidate, with status recorded as provisional or user-approved. If only production views are missing, keep the established direction and generate only those views. Do not turn every view or feature into a separate concept.
4. Establish three production views by role: front identity/detail model, full-body right-facing side movement model and full-body rear model for back-facing states and turn continuity. Reuse supplied approved art for any view that already meets the role; do not redesign it to force a new angle. Generate and approve one angle at a time; a three-panel image is only a planning sheet, not a model source. Keep expression sheets and action poses separate from the canonical neutral views.
5. Keep the recorded proportion anchor in every generation prompt. Compare all three models for total height/head-height ratio, head/torso/leg relationship, silhouette, costume, palette and character-left/right asymmetry. Record shared logical canvas, displayed scale, ground line, center/pivot and transition-neutral pose. Each view gets its own part set and PSD2Live project; front receives the highest detail budget, while side/back may simplify only noncritical detail. An explicitly requested action reference may use perspective foreshortening; label it reference-only, and never use projected proportions from that pose to redraw canonical model geometry.
6. Separate known design facts, recommended choices, and unresolved details. Do not invent hidden costume construction or asymmetrical details as settled facts. Ask one consolidated question only when an unresolved choice would materially change the character or the art/rig plan.
7. Present the design sheet and concise design specification as one reviewable checkpoint before dependent part generation. In a normal interactive design request, wait for the user to approve the direction before extensive part work. If the user requests autonomous end-to-end completion, do not block routine production on this checkpoint: make reasonable choices, record them as provisional, continue, and keep the design checkpoint available for correction during iteration. Pause only for a material decision that cannot be responsibly inferred or when the user asks to review before continuing. Never describe an unreviewed candidate as user-approved.

## Handoff

The default workspace folder is `Coopanion-design-<name>` (created by `scripts/New-CharacterProject.ps1`; the pack's ASCII id remains separate). Save each front, side and back reference under `art/reference/views/<view>/`, labeling view and approval status; save motion-only references in `art/motion-references/`. Record all three models, their separate source/export paths, shared anchors, switching plan, design status, proportion anchor, mirror exceptions and unresolved assumptions in `brief/character-brief.md` and `brief/coopanion-action-plan.md`. After the per-view part lists are approved, create folders with view-prefixed slugs such as `front-eye-left`, `side-eye-profile`, and `back-hair`; each folder represents one part and maps `<part>-001.png`, `<part>-002.png`, and later sequence numbers to states and revisions. Then route to [imagegen-live2d-assets](../imagegen-live2d-assets/SKILL.md). Preserve candidate/provisional/approved status; never upgrade a provisional design without the user's confirmation.

## Completion check

- The design brief and canonical identity reference agree, and the reference status is labeled.
- Front, right-facing side and back model references are present or explicitly listed as the next design tasks; none is reduced to optional structure reference.
- The model set records three independent PSD2Live project paths, shared canvas/ground/pivot anchors and a transition-neutral pose.
- Front has the highest detail priority; side/back retain enough parts for independent action and visual acceptance.
- Proportion, palette, silhouette, outfit and signature features remain consistent across canonical views.
- Action references are labeled separately from canonical design views; intentional foreshortening is not mistaken for a new body proportion.
- Unknown details and recommended assumptions are visible in the handoff.
- The user has one coherent design checkpoint to review before extensive part generation begins.

For complete production, continue with [coopanion-live2d-workflow](../coopanion-live2d-workflow/SKILL.md).
