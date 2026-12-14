---
name: packaging-coopanion-figurepacks
description: Use when preparing, validating, versioning, or releasing an importable Coopanion figure-pack folder or ZIP, especially after a Live2D runtime has been integrated.
---

# Package and release a Coopanion figure pack

Prepare a self-contained Coopanion import package from a completed `coopanion/figure-pack/`. Packaging is a release gate, separate from choosing or implementing the renderer. For runtime integration, action mapping, or import failures, use `coopanion-figurepack-bridge` first.

## Release workflow

1. Read the pack's `figure.json`, pack README, and the project's iteration record. Confirm the intended `id`, release `version`, display name, author, license, credits, entry/export, declared vocabulary and runtime route. Do not release the toolkit's placeholder SVG scaffold as a Live2D pet.
2. Review the pack directory before running the ZIP script. The script compresses the entire supplied directory, including unreferenced files, so make a clean release-candidate copy outside the working `figure-pack/` and prune only that copy. Preserve the working pack and all source art; never delete or move originals just to make a ZIP. Exclude the editable PSD2Live project, source PSD/art, previews, logs, temporary builds, secrets, and unrelated debug files from the candidate copy.
3. Confirm all renderer/model/runtime assets needed at runtime are inside the pack, use pack-relative paths, and have compatible redistribution terms. Do not leave required assets at machine-local paths or depend on a network download. Keep required license and attribution notices with the package.
   For this workflow, confirm the pack includes the separately exported front, side and back models referenced by its view controller. Keep source `.psd2live` projects and editable source art out of the release candidate.
4. Run `scripts/Test-FigurePack.ps1 -PackPath <figure-pack>`. Treat this as a static check of the manifest, local imports, declared assets, vocabulary syntax and visible exports only. It does not execute the renderer, inspect visual motion, check licensing, or test Coopanion import.
5. Create a uniquely named archive outside both the working pack and release-candidate directories with `scripts/New-FigurePackZip.ps1 -PackPath <release-candidate-pack> -OutputPath <release-path>`. Do not overwrite an existing archive by default. Use `-Force` only when the user explicitly requested replacement of that exact archive.
6. Extract the finished ZIP into an isolated temporary directory. Run `scripts/Test-FigurePack.ps1` against the extracted root and inspect the entries. Confirm `figure.json` and the configured entry module are at the archive root; verify every referenced model/runtime asset is present; confirm no source project, debug output, secret or unrelated file was swept in. The archive itself, not just its source folder, must pass static validation.
7. Test the extracted archive in the selected renderer/runtime and import it in the target Coopanion desktop version. Check startup/rendering, a representative face and body action, walk direction(s) when supported, resize, drag/drop and a clean unload. Use the project action matrix for the complete selected acceptance set. Record failures and fixes, then rebuild and re-inspect the archive.
8. Record the release evidence beside the project: pack id/version, ZIP path and hash, Coopanion/runtime versions, static validation result, archive-content review, runtime smoke result, actual import result, selected action-matrix result, license/credits review, and known limitations.

## Evidence labels

Report the furthest stage actually verified:

- **Static-valid candidate** — toolkit validator passed; runtime and Coopanion behavior may remain untested.
- **Runtime-smoke-tested candidate** — extracted package rendered and passed a limited runtime check; Coopanion import may remain untested.
- **Coopanion-import-tested release** — the exact archive imported and the selected acceptance set passed in the stated Coopanion version.

Never call a static-valid candidate “working in Coopanion” or “release verified.” If the user needs an archive before runtime/import testing is possible, deliver it as a candidate and list the remaining checks explicitly.

## Release checks

- [ ] Pack id and version are unique and match the archive filename.
- [ ] No placeholder renderer, placeholder art, TODO metadata, or unimplemented vocabulary remains.
- [ ] Every declared word maps to implemented behavior; the project action matrix has an evidence/status entry for every selected motion and expression.
- [ ] Runtime/model files are complete, local, license-compatible, and included in the archive.
- [ ] Front, side and back exports are present, individually loadable, and referenced by the view controller.
- [ ] The selected/fallback view is defined; switching and interruption evidence is recorded against the exact archive.
- [ ] `Test-FigurePack.ps1` passed on the final source pack.
- [ ] ZIP contents were inspected after creation and contain only intended import assets.
- [ ] Runtime and Coopanion test claims match the exact archive and versions tested.
- [ ] Release notes include archive hash, evidence level, credits/license and known limitations.

Consult `../coopanion-figurepack-bridge/SKILL.md` for runtime integration and `../../scripts/Test-FigurePack.ps1` / `../../scripts/New-FigurePackZip.ps1` for the toolkit's current static and packaging behavior.
