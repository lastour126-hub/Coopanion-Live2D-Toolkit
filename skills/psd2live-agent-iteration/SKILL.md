---
name: psd2live-agent-iteration
description: Use when turning a layered character PSD into a Live2D rig with PSD2Live, editing a PSD2Live project through its GUI or local MCP, or diagnosing iteration and export issues.
---

# PSD2Live rigging and iteration

## Core rule

Keep the `.psd2live` project as the source of truth. PSD2Live stores the source, generated rig and replayable edits; exported models are delivery artifacts. A fresh automatic generation is a starting point, not proof of a finished model.

## First import

Treat front, side and back as separate model projects. Create a view-specific source PSD or Layout manifest and `.psd2live` project for each view; do not import the three directions as pose layers in one rig. Check each against the shared canvas, proportions, ground line, scale, pivot and transition-neutral pose.

1. Read the PSD layer specification and inspect the source PSD. Confirm canvas, alpha, split parts and hidden coverage.
2. Import through PSD2Live's PSD workflow or a verified `psd2live-layout` manifest for discrete generated images. For either route, review layer order, labels, groups, left/right assignment and hidden coverage before choosing a preset and generating.
3. Save the editable project immediately. Reopen it once to confirm it is a usable checkpoint.
4. Inspect the default pose, head turns, blink, mouth open/close, body angle, hair/accessory physics and the intended idle motion. Fix source-layer errors before adding more rig complexity.

## Agent/MCP editing

1. Start the PSD2Live desktop app and load the correct project. Use its local MCP endpoint only after configuring the client from **Settings → MCP**; prefer Streamable HTTP and keep the local bearer token private.
2. Begin each editing session with `workspace_overview` or `workspace_inspect`. Read the current `project_id`, opaque `state`, object IDs and operation schemas. Treat `workspace_get_operation` as the authority for arguments; do not invent tool fields from memory.
3. For uncertain geometry, use `workspace_preview_edits` or the relevant preview operation first. Submit related edits atomically with `workspace_apply_edits` when supported. Re-read state after every committed edit batch.
4. Save named project/history checkpoints before regeneration or broad structural edits. If an edit worsens the model, inspect history and return to the last known-good checkpoint instead of layering further guesses.
5. Use the GUI for visual judgment and fine mesh/warp/physics work that is easier to assess on canvas. Let the Agent handle repeatable classification, parameter/motion setup, inspection and bounded edits.

## Coopanion-directed model setup

Treat body behavior and facial expression as equal control families. Use the project's `brief/coopanion-action-plan.md` to map idle, side walking, run/jump/sit/sleep, touch/pick-up responses and gestures alongside blink, talk, listening/thinking and the selected expression words. The Whale-equivalent baseline should provide a readable response to the common target-kit words; higher tiers refine timing and character-specific acting. Keep motion durations and parameter ranges simple enough to map to the figure-pack API. Physics should read well at small on-screen size and settle quickly after movement.

## Export gates

1. Export a small test model for each view. Review each PSD2Live export loss report and preserve its matching `.psd2live` project.
2. Decide the runtime path with the Coopanion bridge skill. Candidate outputs include Cubism model files (`.model3.json` family) or PSD2Live's `.p2lrt` runtime format; they are not interchangeable.
3. Check each exported view in its intended runtime, then load the set from a Coopanion pack sandbox. A successful editor preview alone does not validate integration. Use `brief/coopanion-action-plan.md` to test each model's assigned actions and expressions, both walking directions, and all three view transitions including interruption and recovery.
4. Save each accepted export under `psd2live/exports/<view>/` beside its matching source checkpoint and note format/version/runtime.

## Common failure points

- Whole-character flattened image: no independent deformable parts. Return to layer preparation.
- Gaps during within-view turns: paint hidden coverage in that view's PSD or adjust layer masks before adding more deformers. Gaps at front/side/back switches require correcting the matching anchors, silhouette, transition pose or view controller.
- Weird blink or speech: inspect separate lids/iris/mouth assets and the relevant parameter curves.
- Model looks good only in the editor: compare exported poses and inspect export loss/runtime behavior.
- Repeated regeneration overwrote hand tuning: restore the named history checkpoint and keep edits as replayable project changes.

Use the [PSD2Live README](https://github.com/tsunehimatoi/psd2live), [MCP authoring guide](https://github.com/tsunehimatoi/psd2live/blob/master/docs/zh/agent/MCP_AUTHORING.md) and [PSD layer specification](https://github.com/tsunehimatoi/psd2live/blob/master/docs/zh/spec/PSD_LAYER_SPEC.md) for current details. If a local PSD2Live checkout is available, read its current docs and compare the version to the running app.
