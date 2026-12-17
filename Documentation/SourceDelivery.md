# Source files and packaging

A library project includes its editable Luau source, examples, Studio models, build tools and a linked source index. A developer can rebuild the project with Node.js 18 or later, independently of the DevKit directory.

Generated projects include a test runner, release checklist and report template under `Tests/`. Complete the [Studio checks and reference comparison](Checks.md#before-delivering-a-generated-project) before final packaging. Keep tests and measurements separate from the production modules.

## Create and verify

From the DevKit root, choose the component designs that match the brief. The first ID for each family becomes its default. Use type 1 where the design calls for the standard appearance. A new library only needs the requested designs.

```sh
node Tools/create.mjs MyUI --only "Section=1;Checkbox=4;Dropdown=3" --out .
cd MyUI
node build.mjs --check
```

Open `Sources.md` in the generated folder. Follow the component link to its implementation and the script table to the modules it requires. A checkbox and switch, for example, each have their own entry module and share state handling in `Toggle.luau`. The generator creates `MyUI-Source.zip` alongside the models.

## Project files

| Path | Purpose |
| --- | --- |
| `src/Library.luau` | Root ModuleScript and public API |
| `src/Components/*.luau` | Named control implementations and shared behavior |
| `src/Modules/`, `src/Layouts/`, `src/Views/`, `src/Themes/` | Dependencies used by the library |
| `src/Demo.client.luau`, `src/MainExample.client.luau` | Application and usage example. The full comparison starter omits the separate demo. |
| `src/MyUIStorage.server.luau` | Source for the optional server storage model |
| `Examples/` | Standalone component examples, separate from runtime code |
| `Project.json` | Editable list of required scripts and component names |
| `Selection.json` | Selected design IDs in a focused build |
| `Sources.md`, `Sources.json` | Generated links, Studio paths, direct dependencies and source checksums |
| `build.mjs`, `sources.mjs`, `package.mjs` | Local build, validation and packaging tools |

## Implement a custom control

1. Give the control a dedicated file such as `src/Components/Rating.luau`. Put its constructor and control-specific behavior there. Use separate view files for rendering that multiple controls share.
2. Connect it from `Section.luau` with a direct call such as `require(script.Parent.Rating).create(self.window, self, options)`. Register the source path in `Project.json` under `inputs` and `Rating` under `components`. Register any additional dependencies under `inputs` too.
3. Add or revise a runnable `Examples/Rating.client.luau` script and register any new file in `Project.json` under `inputs`. Update `Examples/README.md`, `Components.md` and the relevant demo. Keep public methods, saved IDs and storage namespaces stable. Follow the [feature checklist](Checks.md#when-a-feature-changes) to implement profile restoration, test temporary state and optimize the measured workload.
4. Run `node build.mjs --examples --package` to include the optional examples model, or `node build.mjs --package` for the standard release. An ordinary rebuild refreshes an existing archive. The packager compares each entry with its source bytes.
5. Run `node build.mjs --check` to compare the current source with the generated models and indexes. Import the rebuilt demo in Studio and exercise callbacks, popups and profile restoration. Distribute the complete ZIP.

## Validation and migration

The builder checks for missing, unregistered and empty scripts, missing component files, unresolved module references, disconnected modules and stale outputs. The reference check supports explicit local ModuleScript paths and literal child names. Use direct references in lists such as `{require(script.Components.Slider), require(script.Components.Dropdown)}`. Computed module paths cannot be verified. Static checks cannot determine the behavior of a callback or the appearance of a rendered control. Use the [Studio checks](Checks.md) for those.

For an older project, generate a fresh copy in a different directory with the same library name. Merge the previous implementation and its selected designs into the new tree. Move root client scripts into `src/`, rename Luau scripts to `.luau`, and separate controls that previously shared a single file. Update the manifest as part of each intentional addition or removal. Rebuild, compare the index with the controls in the application and load an existing profile before replacing a release.

## Deliver a documented library

Every generated library should be usable independently of this kit. Ship a linked `Documentation/README.md` with a quick start, control guide, appearance and motion settings, profiles, architecture and release checks. Include project-specific examples, the complete API and source index, an AI guide and measured Studio results. Keep the folder and source ZIP in sync. When adding controls or changing defaults, edit the examples, API, guide, benchmark and tests in the same change. Run the documented install and rebuild steps from a fresh extraction, and check links and module paths. Identify any untested behavior.

If the user chooses ten theme presets, keep the authored design as Default, include Light and Midnight for light and dark modes, then sample seven distinct additional palettes without replacement when creating the project. Store the resulting list in source and document the actual names. Reopening, rebuilding and loading profiles must preserve the selection. A Random theme action can choose another visible palette on demand. Test all ten, a saved theme and the Default reset.
