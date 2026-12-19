# Use Leny UI or build a custom library with AI

Follow the stated goal. Keep the project name, scope, exclusions and any decisions the user has already made. If only a DevKit link or folder was shared, use the [opening question](AGENTS.md#choose-the-workflow). For a new project, review the brief and reference before asking about missing choices.

## Choose the scope

| Your goal | What to give the assistant | Expected result |
| --- | --- | --- |
| Add an interface using Leny UI | The [direct installation example](README.md#use-leny-ui-directly), [component API](Documentation/Components.md) and required interactions | A LocalScript that uses the existing `Leny` module |
| Create your own library | The complete DevKit, project name, design brief and any visual references | An independent source tree, named ModuleScript, demo and documentation |
| Extend a generated library | The existing project, its README and specific changes | Updated source and rebuilt Studio models with existing identifiers preserved |

For a direct integration, use the existing ModuleScript and the application's window. Reuse its mount call. Keep the DevKit unchanged. For a new library, work in the generated project and read its own `AGENTS.md`. Name controls by their function and keep unrelated product names and project history out of reusable code and guides.

## Write a design brief

> [!WARNING]
> **The first version may not match your reference exactly.** Point out the details that matter most with a timestamp or an annotated screenshot. If a menu or animation is hard to see, an extra reference can help. Say which details to take from each source and what to keep unchanged.

> “At 0:57, the dropdown lines up with the field above it. Mine is wider. Match that width and use the second screenshot for the selected row. Keep the current colors.”

Describe the intended users and the actions they need to perform. Include a screenshot, annotated mockup or video timestamps when a reference is available. Mark any effects or pages you want to omit. These two prompts illustrate the difference in scope.

### Use the existing module

> Use the Leny ModuleScript in ReplicatedStorage to build a preferences window. Create an Interface tab with a General page and an Accessibility section. Add a captions checkbox and text size dropdown. Connect both callbacks, provide named profiles and show how to test restoration in Studio. Keep the default Leny appearance.

### Create an independent library

> Create a Roblox UI library named MyUI with Leny UI DevKit. Use the attached reference for spacing, colors and typography. Place the navigation on the left and the subtabs on the page. Use classic sections, a radio-dot checkbox for captions and a pill dropdown for text size. Make each chosen design the library default. Save both preferences. Keep the desktop layout at the reference size. Adapt it for phone and tablet touch input in portrait and landscape. Show how to reach every action without a mouse and report which devices you tested. Include editable Luau source, a standalone ModuleScript, a separate demo and a short Studio test report.

For either workflow, specify the target screen sizes, input methods and storage requirements. Describe what each control should do. Identify actions that need application data or a server integration.

## Confirm navigation before generation

Read the brief and inspect the reference first. Resolve Settings, Profiles and mobile support independently. Ask only the unanswered questions together. Respect explicit choices and record them in the project. A reference that shows a dedicated Profiles page already answers that question. Include it automatically with `--profiles` unless the user excluded it. A toolbar, save icon, profile dropdown or account footer alone leaves that choice open.

- **Would you like a Settings tab for appearance, window behavior and shortcuts?** Pass `--settings` or `--no-settings`. Match the design and expose the relevant palette, backgrounds, typography, motion, spacing, layout and input preferences. Check live previews, reset and profile restore. Keep one editor per setting.
- **Would you like a separate Profiles tab for saving and loading configurations?** Pass `--profiles` or `--no-profiles`. When included, create one Profiles page before mounting. Verify create, overwrite, load, rename, delete, startup and error handling. When excluded, retain the save API and any requested menu. Remove links to absent pages.
- **Would you like a Components tab to review all the control styles together and decide what to keep or redesign?** Use `--components` or `--no-components`. When enabled, show each shipped element in context with the project's actual visual settings, sizes and animations. Include primary, alternate and nested states as appropriate. Keep the review separate from the opening page, isolate sample values from real profiles and let the user decide what to keep or redesign. Show only the styles used by this project. Add missing custom elements to the generated review.
- **Would you like 10 color themes, including the original design as the default?** Ask only for projects with Settings. Always include a **Theme** editor in Settings with live color changes, contrast checks, reset and profile restoration. With `--themes`, provide ten cohesive palettes including the reference default. With `--no-themes`, keep manual editing and reset. Changing colors must preserve layout, type and navigation.

If no answer is available, keep that choice pending. For a supplied library, preserve the existing choices when making unrelated changes.

If the user chooses ten theme presets, keep the authored design as Default, include Light and Midnight for light and dark modes, then sample seven distinct additional palettes without replacement when creating the project. Store the resulting list in source and document the actual names. Reopening, rebuilding and loading profiles must preserve the selection. A Random theme action can choose another visible palette on demand. Test all ten, a saved theme and the Default reset.

## Plan for mobile before building

When someone asks for a new library, including one based on a reference, check the brief for a device decision. If it is missing, ask once before choosing a layout or generating the project.

> Would you like me to add and test mobile compatibility for phones and tablets?

Use the answer already given in the brief or conversation. Record it in the test report. While waiting, review the reference and plan shared controls. Leave mobile scope pending until the person answers.

- **Yes** — Include responsive layouts and touch support. Test the agreed devices and orientations. Use `--mobile` when generating the project.
- **No** — Use `--desktop-only`. Keep desktop interaction, resizing, profile and performance checks. Skip mobile-specific work and mark it outside scope. Retain shared input handlers.
- **Limited support** — Record the exact devices and tests requested. Adapt the mobile checklist to that scope. Distinguish requested features, simulated input and verified results.

When mobile is included, follow the [mobile design guide](Documentation/RobloxUI.md#design-for-phones-and-tablets) before implementing the first page. Build a working phone layout early. Check safe areas, readable labels, touch targets, scrolling, drag and resize, popup placement and keyboard access. Test one real project page in both orientations before repeating the pattern. Keep the test harness and unused design variants out of the production UI.

## Design and motion

### Match the visible interface

For a close recreation, fully redesign each element to match the reference. Use a built-in variant unchanged only when it matches every observed state. If any visible difference remains, change the renderer or build a completely new design. A close resemblance alone does not pass review. Follow the [element review](Documentation/Reference.md#redesign-each-element-to-match-the-reference).

Build only the layouts shown in the reference or explicitly requested. A single layout is a complete project. Keep responsive resizing, alternate tab states and color themes within that layout. Omit unrelated presets, layout selectors and comparison pages. When maintaining the full DevKit, keep its layout catalog and regression coverage.

Check alignment for every visible element. Match tab edges to divider lines, including the first and last tab. Inspect all text baselines, icons, control centers, panel edges, gutters and open popups in Studio before and after interaction, resizing and scaling.

Ignore external backdrops by default. Leave the Roblox world visible around the interface. Exclude desktop wallpaper, taskbars, video frames, scenery and recording overlays. Reproduce the UI's own backgrounds, including floating panels and popup surfaces. Add a full-screen backdrop only when the user explicitly requests one.

Review open controls as carefully as closed controls. Check dropdown lists, nested color editors and the way the selected tab joins the page. Compare every UI background at matching timestamps. Record observations in the project report.

See the [reference checks](Documentation/Reference.md#inspect-ui-backgrounds-and-open-controls) for the full comparison.

References are optional. A screenshot, sketch, recording or link and a short brief are enough. Measure the interface yourself. Ask for clarification only where the intended use is unclear.

- **Inspiration.** Follow the [requested design cues](Documentation/Reference.md#use-a-design-reference) and adapt them to the project.
- **Close recreation.** Aim for a 1:1 match within the requested scope. Inspect every image and the [full requested timeline](Documentation/Reference.md#review-the-full-reference) before choosing controls. Respect source priorities and exclusions. Record timestamps, dimensions, spacing, fonts, states and transitions. Review the picker trigger, open menu, editor and block order separately. Compare Studio captures at the same scale, correct visible differences and recapture.
- **No reference.** Follow the [original design workflow](Documentation/Reference.md#original-designs-without-a-reference). Tell the user first, then search Dribbble dashboards and admin panels. Inspect actual designs, share the primary shot and identify the layout and control details you will use. Respect requests to skip browsing and disclose unavailable sources.

Expect the first pass to need review. Distinguish measured details, inferred choices and remaining differences.

## Review Roblox documentation before design work

For every new interface, reference recreation or change to a UI object, follow the [Creator Hub review](Documentation/RobloxUI.md#before-designing-or-editing-a-ui) **before implementation**. Open the current Roblox documentation for the classes and properties that control the design. Use it to choose the hierarchy, sizing, typography, clipping, input and animation behavior. Record the relevant URLs, design decisions and Studio measurements in the test report. Flag any unavailable sources or untested behavior.

## Complete partial references

Reuse Leny controllers where their behavior fits. Design unseen or obscured parts from nearby elements and interactions. Keep inferred details consistent with the finished design. Record measured and inferred choices separately. Use the [element coverage guide](Documentation/Motion.md#complete-missing-elements-and-states) and test every shipped interaction.

## Review animations against the reference

**Use Leny motion first for missing states.** Match any animation the reference actually shows, including deliberate instant responses. When motion is missing, try the corresponding Leny control’s default animation in the finished design. Reuse the closest existing Leny animation and tune its duration, easing or travel to fit the neighboring controls. Create a custom effect only if none fits. Record the source of each choice and verify it at normal speed, on interruption and with reduced motion.

Use the [motion review](Documentation/Motion.md). Inspect each transition in both directions, compare intermediate frames and timings in Studio, and test interruption and reduced motion. Add subtle matching animations for states the reference omits. Record inferred choices separately from measured behavior. Preserve intentionally instant changes.

## Optimize window animations

When building a library, keep inactive pages outside the animated window. Slide the root directly, bound the render surface for fades and zooms, and cancel interrupted tweens. Preserve the reference timing and test the result on the same page before and after a full navigation tour. Follow the [implementation steps](Documentation/Motion.md#optimize-hide-and-show-animations) and run the [hide and show benchmark](Documentation/Checks.md#hide-and-show-timing) on every supported style.

## Optimize layout and theme switching

Reuse the mounted controls when switching presets. Apply layout and style together, skip unchanged values and cancel interrupted tweens. Update visible colors immediately and apply pending colors to hidden pages once before they appear. Follow the [implementation steps](Documentation/Motion.md#optimize-layout-and-theme-switching) and [measure switching and the first return](Documentation/Checks.md#layout-and-theme-switching). Use only the layouts and themes the brief calls for.

## Direct and deferred controls

The `build` callback is optional. Start with direct declarations unless the project benefits from deferring work. Respect the requested structure when using the existing module or creating a library. If the user wants direct calls, every application page can use them. Keep existing direct declarations when extending a working interface.

| Requirement | Implementation |
| --- | --- |
| Ordinary page, startup shortcut or flag needed immediately | [Create controls directly](Documentation/Components.md#creating-controls-directly) with `Page:createSection(...)` and `Section:createSlider(...)` before mounting. A tab without subtabs uses `Tab:createSection(...)`. |
| Large page that may never open | Pass `build = function(page) ... end` to [`Tab:createSubTab`](Documentation/Components.md#large-page-lists) and create the controls on that `page`. Work moves to the first visit. A successful visit builds the controls once. |
| Both in one window | Follow [Navigation](Examples/Components/Navigation.client.luau). Declare General directly and defer Layout. Keep one ID per control and one `Library:mount()` per window. |

A deferred flag is unavailable until its page is built. Use `searchTerms` if the page needs to be discoverable by topic before its controls exist. Keep saves and loads outside the callback. Load a profile before visiting the page, verify the value on first open, change it and return. If performance matters, [measure startup and first visit separately](Documentation/StudioResults.md#direct-and-deferred-creation).

### Component example structure

Use [Checkbox](Examples/Components/Checkbox.client.luau) as a model. Give the reader one working declaration with clear names, a stable ID and an inline callback where useful. A simple control needs only a tab, a section and the control before mounting. Avoid local helpers, unrelated settings and loops over variants. Use `Examples/Comparisons/` only for optional tests. The control works independently of the comparison script.

## Implementation workflow

### 1. Define the interface

Map the brief to tabs, pages, sections and controls. Record the default, valid range, callback and persistence rule for each editable value. In a [reference-based project](Documentation/Reference.md), distinguish visible details from decisions needed to complete unseen states.

Use [the examples](Examples/README.md) to confirm control behavior. In the main example, **Actions → Browse variants** compares component designs and **Settings → Appearance** controls layout, typography, spacing and motion.

### 2. Choose the defaults

Leny UI starts with the classic window and type 1 for each family. For a custom library, select one [design](Documentation/Variants.md) per required component. Additional designs belong in the library only when the brief requires them. The comparison gallery is a development tool.

For direct use, omit `sizeX`, `sizeY` and window shadow overrides to inherit the [Classic window](Documentation/QuickStart.md#adjust-the-classic-window). Its preferred size is 840 × 660. Check a clean profile before comparing a screenshot. A saved layout or a smaller viewport can change the visible size.

For a reference project, measure the window body separately from the shadow. Choose dimensions, blur, spread, offset and opacity that fit the reference. Put the shared choices in the project library and verify them with a new window outside the demo. Use [the reset and profile checks](Documentation/Checks.md#classic-window-defaults) with the project's expected measurements. Keep intentional per-window differences in the calling script.

For the independent library above, run the following command from the DevKit root with Node.js 18 or later.

```sh
node Tools/create.mjs MyUI --only "Section=1;Checkbox=4;Dropdown=3" --out .
```

This command illustrates design selection. For unattended generation, insert the agreed [project flags](#confirm-navigation-before-generation) and device flag before `--out`. Omitted choices can remain pending. Ask about missing choices before finalizing the design.

The generator creates a new directory. The first ID in each family becomes its project default. Verify `Selection.json`, `UI.defaultTypes` and the generated main example. Omit `type` on ordinary declarations. If a project needs two checkbox designs, `Checkbox=12,1` makes 12 the default and reserves `type = 1` for the exception. Keep the original numeric IDs.

For an existing library, edit the project in place. To restore an excluded renderer, generate the revised selection in a fresh directory and merge the required changes. Follow the [upgrade checklist](Documentation/Checks.md#upgrading-an-existing-project) when updating framework code.

### 3. Implement the behavior

- Configure the [window options](Documentation/Components.md#design-settings) before editing layout or rendering code. The [source map](Documentation/Architecture.md) identifies the relevant modules.
- Keep reusable controls and themes in the library. Keep application pages, data and callbacks in a separate LocalScript. Start with the project’s own `Examples/` folder for declarations that use its selected designs.
- Start with `Library:createTab()`. Use `Tab:createSection()` for a single page, or `Tab:createSubTab()` and `Page:createSection()` when the design includes secondary navigation. Declare Profiles once if needed. Mount after declaring the interface.
- Assign stable IDs independent of display labels. Preserve public methods, callback signatures, storage names and profile keys. Persist user preferences and exclude temporary searches, draft edits and derived indicators.
- Keep subtabs optional. Check that [tabs without subtabs](Documentation/Components.md#tabs-without-subtabs) hide the secondary controls and reclaim their space. Keep the selected layout intact when opening Profiles. For a layout-only change, preserve the active palette, typography and control designs.
- Use repeated spacing at the window or section level. For [individual adjustments](Documentation/Components.md#individual-control-padding), target the stable control ID. Check equal labels, add-ons, narrow widths and profile reload.
- Register startup controls and global shortcuts before the first visit to [deferred pages](Documentation/Components.md#large-page-lists). Keep profile writes and loads outside page builders.

### 4. Validate and deliver

Follow the [in-depth project review](Documentation/Checks.md#in-depth-review-for-every-new-library) for new and revised libraries. A successful build only establishes that the static checks ran.

1. **Build and run.** Run `node build.mjs` in the generated project. Use `node build.mjs --examples` for the optional examples model. Run the rebuilt demo in Studio and check the inherited defaults in a fresh window outside the demo.
2. **Benchmark.** Follow the [project checklist](Documentation/Checks.md#before-delivering-a-generated-project) in `Tests/README.md`. Adapt `Tests/StudioCheck.luau` to the real controls. Run typical and dense pages, capture repeated measurements including median and p95, and check retained instances after teardown. Preserve existing tests.
3. **Exercise input.** Compare matching Studio views, spacing and motion with the brief or reference. Check [navigation and padding](Documentation/Checks.md#review-the-design-and-spacing-in-studio), popup bounds and reduced motion. [Test dragging and resizing](Documentation/Checks.md#verify-window-dragging-in-every-layout) in every layout, preset and custom layout with the automated sweep and a real pointer. Try both title positions, an empty top area, hidden bars, the fallback grip and a narrow rail. Keep the title clear of subtabs. When mobile is included, verify [touch and resize](Documentation/Checks.md#mobile-dragging-and-resizing) and [control input](Documentation/Checks.md#mobile-control-test) on phone and tablet in both orientations. Record simulator, physical-device and automated results separately.
4. **Check persistence and cleanup.** Save, change and reload a disposable profile. Verify fresh-window autoload, unopened pages, older data, malformed input, failed writes and temporary state. Visit every example and comparison page before exporting the largest profile. Import it, close the window, autoload and save again before opening deferred pages. Confirm that values, layout and design records survive. Check each autosave trigger independently, including controls that store their value in layout or theme data. Check [hide, confirmation and destruction](Documentation/Checks.md#closing-a-window) with a second window open. Commands must never replay on load.
5. **Fix and retest.** Inspect client and relevant server Output. [Explore edge cases beyond the checklist](Documentation/RobloxUI.md#look-for-cases-the-checklist-missed). Turn each confirmed bug into a regression test, fix the cause and rerun related cases. Record evidence, visual differences, timings, fixes and unverified devices or services in `Tests/Results.md` before packaging.

For responsive groups, test the change from menus to separate pages and back during a continuous resize. Check interrupted transitions, stationary hit areas and reduced motion. Hover both the caption and control for switches and checkboxes. Change pages and hide rows while hovering to catch stale outlines. For scale settings, use `Section:createScalePicker({style="Dropdown"})` for presets and exact entry. Test input before commit, invalid percentages, profile reload and the effective scale on small screens.

### 5. Package the editable project

Deliver the [complete source tree](Documentation/SourceDelivery.md) with a real `src/Components/<Control>.luau` implementation per control. Give each file its constructor and behavior, connect it through a local `require` and register it in `Project.json`. Include dependencies, client and storage scripts, Studio models, runnable examples, project handbook, API, AI guide, tests and measured results. Keep test code outside production models.

Run `node build.mjs --package` and `node build.mjs --check`. Inspect `Sources.md` and verify a clean extraction of the ZIP. Provide installation paths, rebuild and test steps, remaining differences and any unverified behavior.

## Before releasing a new feature

Expose every new feature through the public library API. A developer must be able to use it from a fresh LocalScript without loading the demo, copying its UI tree or reading private flags. Follow the existing constructor or option pattern, return the usual control handle and document defaults, callbacks, setters and saved state where applicable. Follow [the standalone test](Documentation/Checks.md#make-the-feature-reusable).

Follow the [feature checklist](Documentation/Checks.md#when-a-feature-changes) for every behavior change.

1. **Review Settings.** Expose relevant preferences once and synchronize them with code, presets, resets and profile loading.
2. **Update examples and API.** For the DevKit, update `Examples/Components/*.client.luau`, the [example index](Examples/README.md) and [component API](Documentation/Components.md). For a custom project, update its own equivalents.
3. **Implement save and load** for lasting preferences. Keep hover, animation, temporary filters, drafts and one-time commands out of profiles. Test older profiles and fresh windows.
4. **Optimize the feature.** Prefer value-only preference saves and offer a separate full design export. For large lists, test recycled rows at several scales and during search. Exercise repeated visits to expensive previews, memory cleanup, saved IDs and restoration after a page has been released. Keep application pages on the ordinary direct or deferred path. Measure the same workload before and after. Compare the first visit, a repeated action and the first visit after a change. Invalidate cached search text when labels change. Apply pending colors before a hidden page appears and keep profile callbacks independent of repainting. Preserve behavior, confirm cleanup and include the updated benchmark, guides and test results.

## Verify the recreation against the reference

Use the [frame comparison procedure](Documentation/VisualFidelity.md). Record an initial specification for geometry, type, colors, states and motion. Capture the same open, selected, scrolled and focused states in Studio. Mask the surrounding world and unrelated dynamic regions. Test the full crop and important regions separately. Inspect and correct every unexplained difference before recapturing. Include timing, screenshots, scope and remaining differences in the project report. Never interpret pixel agreement as a design score.

Use the [input harness](Documentation/Checks.md#automated-control-input) to exercise each relevant control. Test pointer and keyboard behavior, clipping, grouped controls and cancellation. When mobile support is enabled include touch and the phone and tablet checklist. For unfamiliar controls add a new scenario with measurable assertions. Use the [editor APIs](Documentation/Components.md#editing-graphs-and-sections) when the reference calls for movable groups, free points or line charts. Retain the visual language of the project. Exclude unrelated extras.

## Make new features easy to test

Every user-facing DevKit feature should have a working path from the main example and a short standalone example. Check both in Studio. For a custom library, include only the agreed controls and honor the user's choice about a Components page. Keep test harnesses out of player scripts.

- For movable sections, assign stable IDs and show how to drag, float, return, lock and reset. Preserve the default library behavior unless the project opts in. Test moving a card with mouse and touch, then revisiting it after its page unloads.
- For editors, test exact entry, dragging, validation, undo and redo, then exercise the actual data consumer. For example, plot edited points and append samples.
- Save meaningful preferences and control values. Verify export, import, fresh autoload, and reset before and after a deferred page opens. Keep transient input and live sample buffers out of profiles unless the user requests persistent content. Follow the [main example regression](Documentation/Checks.md#main-example-regression).

## Views, animated colors and capture scale

When a reference introduces a distinct look, keep the controller if its behavior fits. Replace its view hooks through `renderers` on the window or `renderer` on the row. Check the open menu, editing, keyboard and touch targets as well as the resting trigger. Use `Section:createControl` for a new boolean, number or string row. Return a handle, register cleanup and route edits through the same setter used for profile loading. Avoid a second hidden window to handle state.

Inspect animated swatches separately from ordinary transitions. Match keyframe colors, opacity, sequence, speed, looping and the editor itself. Add `motion` only where it fits. A static theme color should not repaint the entire window on every frame. Test pause, cancel, reset, hidden windows, reduced motion and fresh-profile loading. Save the motion definition and exclude the current playback phase.

Record the actual viewport and capture image dimensions. Compare matching UI crops at native resolution when possible. For different resolutions, declare both viewport mappings and compare on a shared grid. Keep a reference-grid result too. Record both changed pixels and mean color error, and inspect the difference images. Never choose a sampling mode or tolerance after the fact just to make a result pass.

## Check the details of a reference

1. Review the entire reference at its original scale. Make a table of visible, inferred and unavailable states. Record the timestamp, viewport, UI scale, text, theme and cursor position for every comparison. Ignore wallpaper and game scenery. Ask for a sharper crop when a critical feature cannot be distinguished.
2. Measure labels and value readouts separately. Compare capital height, lowercase height, baseline, spacing, punctuation, weight, and ambiguous forms such as `Il1`, `Oo0` and numerals. Try a native face first. If the reference has visibly pixel-drawn glyphs, check the bitmap option at the intended size and retain a readable native fallback for unsupported characters and unavailable image allocation.
3. Inspect the selected tab and adjacent empty space together. Use one border construction for main panels, keybind menus and picker tabs that share a treatment. Check endpoints, one-pixel joins, corner colors, clipping, indicator anchors and grip clearance at 65%, 85%, 100%, 115% and 150%. Record the effective scale after viewport fitting.
4. Open every popup. Check its body, options, selected and hovered rows, fold direction, mode selectors, secondary tabs, alpha handling, Apply, cancel and reopen. Match the whole interaction. Build a dedicated view whenever the nearest built-in variant leaves a visible difference. Keep new behaviors accessible through the public API and use a stable ID for user choices.
5. Measure the longest live watermark text before truncation. Check a short name, long name, Unicode, changing statistics, hiding, resizing, profile restore and teardown. Verify that a hidden shortcut can remain active. Test an interrupted transition, repeated rapid switches and reduced motion.
6. Trace start, intermediate frames, overshoot and settling against video timestamps. Compare both directions, inspect actual screenshots and report any untested states. Timings from synthetic fixtures test the tools. They cannot establish a visual match to missing footage. Recheck the finished project after generation, including an isolated fresh-window save, export, import and load.
