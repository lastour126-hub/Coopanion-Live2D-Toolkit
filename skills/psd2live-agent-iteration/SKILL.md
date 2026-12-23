---
name: psd2live-agent-iteration
description: Use when turning a layered character PSD into a Live2D rig with PSD2Live, using its headless CLI, editing a PSD2Live project through the GUI or local MCP, or diagnosing iteration and export issues.
---

# PSD2Live rigging and iteration

## Choose a PSD2Live run mode

PSD2Live now publishes a standalone headless CLI bundle as well as the desktop package. Choose the run mode per task; all three views still need separate source files, projects and exports.

- **Quick PSD-to-Cubism baseline:** use the standalone command-line entrypoint for an unattended first pass or repeatable export. On Windows, point `$p2l` at the bundle's `bin\psd2live-headless.bat` (or the installed desktop CLI executable); check `& $p2l --help` before using flags. Run one PSD at a time, for example:

  ```powershell
  $p2l = 'D:\Tools\PSD2Live\bin\psd2live-headless.bat'
  & $p2l --lang zh --input '.\psd2live\source\front\front.psd' --output '.\psd2live\exports\front\cli-baseline'
  ```

  Repeat with the side and back PSDs and their matching output directories. This direct import pipeline produces Cubism-oriented outputs (such as `.cmo3` / `.moc3` and a JSON diagnostic, depending on flags/version); it is an export pipeline, not the editable `.psd2live` project checkpoint. Keep the PSD and original part sources. Inspect the emitted files and report before choosing a result for the figure pack.
- **Editable Agent-driven iteration without the editor window:** use the headless bundle's CLI server and `call` commands. Start it with `psd2live server start --daemon --output json`, then open a saved `.psd2live` project using `psd2live call project_open --path <absolute-project-path>`. Read `workspace_overview`, inspect layers, use preview/dry-run operations, render PNG checks with `--out-dir`, and export after inspection. Use the installed version's `--help` and offline `help` catalog for exact options and schemas.
- **Visual co-editing:** use the desktop app plus its local MCP endpoint when canvas judgment or hands-on mesh/physics editing is needed.

Use the direct CLI for a quick baseline, batchable PSD-to-model conversion or a repeatable export. Use headless `server`/`call` or desktop MCP when the task needs editable project history, inspection, visual iteration or bounded changes. Do not equate CLI process success with a reviewed or Coopanion-ready model.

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
