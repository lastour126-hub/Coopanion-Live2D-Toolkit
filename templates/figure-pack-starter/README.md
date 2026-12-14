# __DISPLAY_NAME__ figure pack

Pack id: `__PACK_ID__`

This is an importable Coopanion body scaffold. The current figure is a simple SVG placeholder so the manifest, ES-module entry and kit body contract can be checked independently from Live2D. It does **not** load a PSD2Live or Cubism model.

## Add the three view models and runtime

1. Keep all approved `.psd2live` source projects outside this import pack. Put only the three view exports under `model/front/`, `model/side/`, and `model/back/`; put compatible renderer/runtime files under `runtime/`.
2. Select a route after a sandbox spike: PSD2Live `.p2lrt` plus its browser runtime, or Cubism files plus a compatible runtime and license. Coopanion does not natively turn a `.moc3` into a complete figure pack.
3. Replace the placeholder drawing in `figure.js` with a renderer adapter and a view-state controller. The controller owns the three independent models, selects the active view from verified Coopanion frame signals, handles transition/interruption/state cleanup, and disposes all render resources. Keep the `createFigureBody(base, { model, scheme, kit, loadImage, asset, host })` contract and map only vocabulary that the body really supports.
4. Match the three models' logical canvas, displayed scale, ground line, center/pivot and transition-neutral pose. Front is the detail-priority model; side/back may simplify noncritical adornments while remaining complete models.
5. From the toolkit folder, run `scripts/Test-FigurePack.ps1 -PackPath <this-pack>` and create an import archive with `scripts/New-FigurePackZip.ps1 -PackPath <this-pack>`. Then import the ZIP in Coopanion and test each model, all directed transitions, interruption and disposal in the actual desktop window.

Supported starter words use Coopanion kit IDs: `neutral`, `happy`, `wink`, `thinking`, `nod`, `wave`, `sit`, and `jump`. Remove any word you do not implement before publishing.

See the toolkit's `skills/coopanion-figurepack-bridge/SKILL.md` and the checked-out Coopanion figure-pack README before changing the factory or manifest.
