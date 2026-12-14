---
name: coopanion-figurepack-bridge
description: Use when implementing or debugging a custom Coopanion desktop-pet figure pack, mapping Live2D controls to Coopanion actions, or choosing a model runtime for Coopanion.
---

# Coopanion Live2D figure-pack bridge

## Architecture

Coopanion imports a directory or ZIP containing `figure.json`, an ES module and its assets. The module factory runs in a sandboxed iframe and returns a body implementing the figure API. The pack owns drawing and its model state; Coopanion forwards body commands and reads layout/events. The built-in whale demonstrates Coopanion's custom rig/WebGL approach; it is not a native Cubism model loader.

The current kit frame includes `mode`, `modeT`, `facing`, `gesture`, `face`, `talk`, and other body state. `facing` is the horizontal left/right direction; it is not a front/side/back yaw signal. A pack must define and verify how a real `turn`/`spin` action or an explicit custom gesture drives the three-view controller. `figure.drawsPose` can let a figure draw its own pose when supported, but it does not load or transition multiple Live2D runtimes for the pack. Keep one wrapper figure responsible for the three model instances; do not call `kit.setFigure()` for every view change because replacing a figure disposes the previous renderer.

## Spike before full integration

Build the smallest possible pack around three tiny view exports and a switch controller; verify one view at a time, then test the set. Answer these in order:

1. Can the package frame fetch the chosen model/runtime files through `asset(...)` on the user's Coopanion version?
2. Can the runtime render each view at the required scale inside the sandbox, with acceptable startup and frame time? What are the memory and frame-time costs of keeping three models loaded versus loading on demand?
3. Can the wrapper drive one blink and one mouth-open/talk control?
4. Can one Coopanion motion/expression word invoke a model motion, and do state rules select front/side/back predictably?
5. Can the controller switch front→side→back→front without jumps in canvas scale, footline, pivot or expression/physics state? Is crossfade available in this renderer, or is a matched pose/cut safer?
6. Do resize, drag/drop, walking and interrupted/reversed transitions behave correctly with the body implementation?

Only after those pass should the pack grow. Test a PSD2Live `.p2lrt` plus its browser/WASM runtime as one candidate; test Cubism output only with a compatible Cubism runtime and its required Core/licensing arrangement. Record the chosen runtime, export format, versions and any restrictions. Do not claim that `.moc3` alone is a ready-to-import Coopanion figure.

## Pack implementation

1. Start from the checked-out Coopanion whale example and figure-pack README. Create a unique lowercase pack `id`, `manifest: 2`, `api: 2`, `entry`, `export`, name/about, author/license/credits, thumbnail, vocab and any scheme axes in `figure.json`.
2. Implement the factory signature `factory(base, { model, scheme, kit, loadImage, asset, host })`. Load model files only from the pack using `asset(relativePath)`; use `fetch` for binary/large JSON where supported. Keep the pack self-contained and offline-capable.
3. Prefer reusing `kit.createBody` for standard walking, drag/drop, touch and desktop-pet behaviors if the runtime renderer can be safely mounted in that body. Otherwise implement the full body contract (`step`, `layout`, `do`, plus interaction methods) and explicitly handle pointer, placement and disposal. Choose based on a spike, not assumption.
4. Map the model's available controls to Coopanion's body signals: idle/pose, face/expression, motion word, talking/mouth amplitude, listening/thinking cues, scheme change and disposal. Keep a clear lookup from manifest vocabulary IDs to runtime parameter/expression/motion IDs.
5. Implement a view-state controller that owns three independent model instances/resources inside one figure. Map verified actions to the current and target view, define transition pose and duration, clear or transfer face/physics/talk state, handle reversed/interrupted transitions, and dispose all resources. Use only frame signals supported by the target Coopanion API; do not treat `facing` as depth orientation. Crossfade is a renderer feature to implement and test, not an assumed kit feature.
6. Keep model initialization asynchronous and bounded. Measure all three models' memory/startup costs and define loading/prewarm policy. Fail clearly so Coopanion can fall back to its default body; do not swallow runtime or asset-loading errors.
7. Import the pack through Coopanion's Dress up page. Recheck manifest warnings and test in the actual desktop pet, not just the web demo.

For final versioning, ZIP creation, archive-content review and evidence labeling, continue with [packaging-coopanion-figurepacks](../packaging-coopanion-figurepacks/SKILL.md).

## Acceptance checklist

- Pack imports, loads and reports only vocabulary words the body implements.
- Every declared Coopanion word triggers its mapped visual behavior. Use the project's `brief/coopanion-action-plan.md` to check body actions and facial expressions independently; for a Whale-equivalent baseline, test the target kit's standard motion and expression words, including walking in both directions and pickup/release states.
- Front, side and back are three separately exported models selected by the view-state controller; transitions preserve scale, footline, pivot and identity.
- Test all three directed transitions, interrupted/reversed switches, expression/talk state cleanup and resource disposal. Mark crossfade tested only if the selected renderer implements it.
- Body stays within its declared extent; hit areas and bubble/head anchors are sensible.
- Resize, drag, drop, touch and interrupted movement remain usable.
- Pack contains all runtime/model assets and makes no external network requests.
- Repeated load/unload does not leak canvases, workers, WebGL resources or timers.
- The exported model, editable PSD2Live project and pack version are linked in the iteration log.

## Iteration discipline

Change one layer of the bridge at a time: (A) art, (B) rig/parameters, (C) runtime/rendering, or (D) Coopanion mapping. Keep known-good exports for all three views and a pack checkpoint before changing runtime or manifest contracts. When changing a model, compare its assigned poses and shared anchors; when changing the wrapper, keep all three model exports fixed and rerun the transition suite.

For current API and sandbox rules, consult the [Coopanion figure-pack README](https://github.com/Pal-AI-Lab/Coopanion/blob/main/packages/cortico-world-desktop-pet/README.md), [`figure-frame.js`](https://github.com/Pal-AI-Lab/Coopanion/blob/main/packages/cortico-world-desktop-pet/web/figure-frame.js), and [whale example](https://github.com/Pal-AI-Lab/Coopanion/tree/main/packages/cortico-world-desktop-pet/examples/whale). If a local Coopanion checkout is available, compare it with the target app version before relying on these APIs.
