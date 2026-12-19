# Verify a library

Start with the [latest Studio results](StudioResults.md) and the [Classic baseline](StudioResults.md#classic-release). Run `node Tools/report.mjs` to verify the recorded measurements.

For a direct integration, run the [Studio example](QuickStart.md#use-leny-ui-directly) against the imported module and continue with the [regression checks](#studio-regression-checks). For a generated library, rebuild the project before testing its models. Record the devices, input methods and storage providers used for each test.

## Classic window defaults

Run [StudioSurfaceEffects](../Tools/StudioSurfaceEffects.luau) using the standalone Leny module. Verify the 840 × 660 Classic layout preference, 26 px blur, 4 px spread, 6 px downward offset and 64% opacity. Check the initial window and the return from Onyx. Test constructor overrides through reset and profile reload. On smaller viewports, check the fitted size separately from the stored preference. The main example must inherit the defaults without its own size or shadow overrides.

For a focused test, put `Leny` and `StudioSurfaceEffects` in ReplicatedStorage and run the following LocalScript during Play. The test uses disposable storage.

```luau
local storage = game:GetService("ReplicatedStorage")
local report = require(storage:WaitForChild("StudioSurfaceEffects"))(storage:WaitForChild("Leny"))
print(report.defaults)
```

| Case | Expected preference after layout reset |
| --- | --- |
| Inherited dimensions | 840 × 660 |
| Only `sizeX = 720` | 720 × 660 |
| Only `sizeY = 540` | 840 × 540 |
| Custom dimensions and effects | 775 × 590 with the configured shadow after profile reload and reset |

For both single-axis cases, keep the 14 px custom blur during layout reset. Restoring `windowShadowBlur = "Auto"` should return to 26 px in Classic. The [full benchmark](#studio-benchmark) returns these results under `effects.defaults`. Run `node Tools/report.mjs` to compare the stored standalone and full results. Run `node Tools/verify.mjs` to compare the editable scripts with the models after rebuilding.

## Closing a window

Run [StudioSettingsReview](../Tools/StudioSettingsReview.luau) with an isolated profile store. Verify that **Destroy UI** opens one dialog even on a repeated press, Cancel preserves the window, and a profile reload cannot trigger destruction. Check that cleanup removes only the selected instance.

Run the [Settings example](../Examples/Components/Settings.client.luau) with both values of `builtIn`. Try the main example with Appearance enabled as well. Save a profile, hide and restore the window, cancel the prompt, then confirm **Destroy UI**. Verify the window and its shortcuts are gone, another open window still works, and a fresh window with the same storage provider can load the last saved values. Check Output for errors and repeat with a queued autosave.

Confirm `Window:destroy()` is safe to call twice. Try a held shortcut, an open popup, a notification and a queued save. Check for orphaned controls, duplicate listeners, delayed writes and callbacks after closing. For the **Tab list** setting, check `Sidebar` and `SidebarTransparency` independently of the primary icon rail (`Rail`) and content (`Page`). Transparent indicators may reveal the underlying page.

## When a feature changes

### Make the feature reusable

Expose every new feature through the public library API. A developer must be able to use it from a fresh LocalScript without loading the demo, copying its UI tree or reading private flags. Follow the existing constructor or option pattern, return the usual control handle and document defaults, callbacks, setters and saved state where applicable.

- Build the behavior in the library. Have the demo, Settings and application code call the same public implementation. Reuse a control option for related behavior. Give a genuinely new control a constructor on the appropriate window, page or section.
- Add a short standalone example with a stable ID, a callback and a programmatic change where applicable. Import just the shipped ModuleScript. Test direct construction and the optional page builder when supported. Use two instances with different values and check isolation, invalid inputs, disabled states, profile restore and destruction.
- Extend the checks whenever a feature introduces a new element, state or interaction. Test its alignment and input targets alongside neighboring controls, including after resize, scale changes and profile restore. Cover any new popup or animation in both the visual review and the benchmark. Document the actual public call and record the standalone result.

### Regression coverage

1. Define a normal interaction, a boundary case and a failure case for each addition or change. Add a regression that asserts visible state, callbacks and cleanup. Record whether each value persists. Check save, reload, import, fresh-window autoload and a previous profile for saved values. Check that temporary state stays out of exports.
2. Extend [StudioBenchmark](../Tools/StudioBenchmark.luau) with a named workload that actually uses the new feature. Keep a comparable baseline. Add assertions to the relevant Studio suite and validate the new metrics and case counts in [report.mjs](../Tools/report.mjs). Include new modules in the source manifest.
3. Run the changed path and neighboring features in Studio Play. Compare typical and dense pages, compact and wide viewports, repeated actions and at least one unexpected action order. Check client and applicable server Output for errors and warnings. Record the smallest reproduction, fix the cause, add a regression and rerun the failing case and related tests.
4. Keep raw samples, environment, median and tail timings, instance counts, observed differences and any untested targets. Separate synchronous call duration from frame and animation time. Compare like workloads and investigate regressions. Update the example, API, changelog and [release evidence](StudioResults.md). Rebuild the models, run `node Tools/verify.mjs` and `node Tools/report.mjs`, then test the packaged build.
5. For a generated library, follow the equivalent workflow in `Tests/README.md`. Record each feature and its benchmark in `Tests/Results.md`. Report blocked or skipped checks as unverified. A green build or an older benchmark cannot establish a new feature’s behavior.

### Review Settings

- For each feature, list the option, its default, the person who changes it and whether it should survive a reload. Record the Settings path or why the choice stays in application code. Only expose options that fit the intended library.
- Use one control per preference in the relevant Settings page. Connect the control and public API to the same setter. Verify the effect immediately and check that the control follows presets, reset, a programmatic change and a profile loaded before or after opening Settings.
- Test with the feature enabled, disabled and unavailable. Hide or explain conditional controls, reclaim unused space, and check narrow windows and long text. Confirm that restoring a profile does not trigger an action.
- Save durable choices once. Keep button presses, focus, search text, open menus and temporary responsive changes local. Verify defaults with older profiles. Update the example, documentation, regression tests and benchmark for the paths changed.

### Update examples and documentation

For each new feature, create or revise a runnable script in `Examples/Components/`. Include a short exercise with the default, an alternate value and what the player should see after reloading. For a temporary action, demonstrate dismissal or reset. Update [Examples/README.md](../Examples/README.md), the [component API](Components.md), affected main examples, setup guides and the [changelog](../CHANGELOG.md). Explain options, defaults, callback timing, saved fields and compatibility. Rebuild with `node Tools/rebuild.mjs`, run the updated example in Studio and check the packaged script against its source.

### Save and load meaningful state

Classify each new field before implementing it. Save choices a player expects to find on return, such as a committed value, keybind, layout preference or user-defined order. Respect existing profile options and `save = false`. Use one stable key per value and keep that key independent of translated captions and row positions. Validate restored values and provide a safe default for missing fields in older profiles.

Keep hover, focus, open menus, search filters, in-progress drags, draft values and animations temporary. Never replay command buttons during load. For a layout picker, save the resulting layout and edits. Leave the open picker and its highlight out of the profile.

Exercise a nondefault value, save, change it again and load. Check the displayed value, underlying state and callback count. Repeat after export and import into a fresh window and after autoload. Cover unopened pages, missing fields, rejected values and write failures. Inspect the export for temporary data. If the feature has no persistent state, record why and test that an unrelated profile still restores correctly.

### Optimize and verify behavior

Run the same named workload before and after optimization with the same device, viewport, scale, control count and warm-up. For a new interaction, measure the first working implementation before tuning. Also check the previous release's shared paths for regressions.

Use profiling to find the expensive work. For example, reuse a bounded set of rows for long lists, update only affected controls, avoid repeated layout passes and disconnect listeners on teardown. Optimize the measured path and repeat the workload. Record median and p95 time, sample count and instance counts. Check repeated open, close and remount cycles for growth. Rerun interaction and profile tests after changes. If a proposed optimization has no measurable benefit, keep the simpler implementation and record the result.

## Before delivering a generated project

Use the [release checklist](../Templates/Checks.md) copied to `Tests/README.md`. Run [StudioCheck](../Templates/StudioCheck.luau) first with its portable workload and then with a workload that exercises the actual library. Use the [reference workflow](Reference.md#review-the-full-reference) for matching frames or the [original design guidance](Reference.md#research-an-original-direction) for an open-ended brief. Replace the [report template](../Templates/Results.md) in the generated project with observed results, screenshots, timings, fixes and any untested cases. Include the report in the final ZIP. A successful build only verifies the static checks.

## Build a custom library

Use Node.js 18 or later. Generate a new project in an empty destination. Run the build from the project folder after each source change.

```sh
node Tools/create.mjs MyUI --out Build
cd Build/MyUI
node build.mjs
```

Verify that the exported ModuleScript includes Components, Layouts, Modules, Themes and Views. Confirm that the optional server script remains separate. For generator changes, check all starter options, links in the generated guides and overwrite protection.

## Verify the two setup workflows

The DevKit verifier checks the module imports, the documented generation command, selected defaults and local Markdown links, including heading anchors. Run `node Tools/verify.mjs` from the DevKit root. Complete these interaction checks in Studio.

| Workflow | Exercise | Expected result |
| --- | --- | --- |
| [Use Leny UI](../README.md#use-leny-ui-directly) | Run the README script with `Leny.rbxmx`. Save a profile, toggle captions and reload. Open the header settings. | The callback prints the changed value, the saved checkbox state returns and the header editor opens. |
| [Build a library](QuickStart.md#install-your-custom-library) | Use the documented selection for MyUI. Run its main example, then test the quick start LocalScript separately. Save captions and text size, change both controls and reload. | The section, checkbox and dropdown inherit designs 1, 4 and 3 respectively. Both values return to their saved state. |

Session storage covers these exercises. Test cross-session persistence separately when deploying a storage provider.

## Verify the examples folder

1. Run `node Tools/rebuild.mjs` and `node Tools/verify.mjs` from the DevKit root. The checks compare embedded sources with the files, confirm that every component appears in the index and verify that every example starts disabled.
2. Import [LenyExamples.rbxmx](../Examples/LenyExamples.rbxmx) under StarterPlayerScripts. Enable just one LocalScript at a time. Follow the [test notes](../Examples/README.md) and check Output after each run.
3. For **DesignProfile**, save the current controls, edit both fields and rebuild. Confirm the level, toggle and meter return. Repeat with different values to exercise overwrite and fresh imports.
4. For **VariantDefaults**, check that all retained numbers are listed and the default follows selection order. Try a build that only includes switches. For **Animations**, check the spring toggle and instant slider. Replay motions 0–6 in the separate comparison script. For **LayoutPolicy**, resize above and below the breakpoint.
5. Generate a focused project and run `node build.mjs --examples`. Verify that samples resolve the generated module, unselected numbered rows stay out of the examples and the module remains free of LocalScripts.

### Exercise every design and motion

Run [StudioExamples.luau](../Tools/StudioExamples.luau) as a ModuleScript called `StudioExamples` under ReplicatedStorage. In a disposable copy of the [Checkbox comparison](../Examples/Comparisons/Checkbox.client.luau), append this code immediately after `Library:mount()`. Use an isolated profile store when testing save and load.

```luau
local check = require(game:GetService("ReplicatedStorage"):WaitForChild("StudioExamples"))
local Module = script.Parent:FindFirstChild("Leny") or game:GetService("ReplicatedStorage"):WaitForChild("Leny")
local result = check(Module, Library, {"Checkbox"})
assert(result.entries == #require(Module).types.Checkbox * 8)
print(result.pages, result.entries, result.replays)
```

To verify profiles in any component example, install [StudioExampleProfiles](../Tools/StudioExampleProfiles.luau) as a ModuleScript in ReplicatedStorage. Define a disposable adapter above the example's constructor and set `profileStore = adapter` in its options. Replace an existing adapter if the sample already supplies one.

```luau
local bytes
local adapter = {
    label = "Example test",
    read = function() return bytes end,
    write = function(value) bytes = value return true end,
}
```

After mounting and exercising the controls, run the check with the same adapter. It exports, imports and reloads the sample, checks stored values and verifies that temporary controls stayed out of the configuration.

```luau
local profiles = require(game:GetService("ReplicatedStorage"):WaitForChild("StudioExampleProfiles"))
local stats = profiles(Library, adapter)
print(stats.values, stats.temporary)
```

Test each direct script both from the examples model and on its own with the library in ReplicatedStorage. Check that the component works without any gallery. Run the optional scripts in [Comparisons](../Examples/Comparisons) separately. For Toggle pass `{"Checkbox", "Switch"}`, for DecimalSlider pass `{"Slider", "RangeSlider"}` and for grouped Buttons pass `{"Button"}, true`. Test builds with multiple IDs using their own module and matching `Tests/Comparisons/` scripts. Expect eight entries per retained type across the designs page and seven motion pages.

Manually click buttons and focus inputs to check real input feedback. Check sections and dividers on motion pages, then verify the artwork returns to its initial position. Try a different viewport width and reduced motion.

### Reopen each sample

Run [StudioSampleSweep](../Tools/StudioSampleSweep.luau) in a Play client with the full library. Use a disposable copy of each example. Keep the test code in a separate LocalScript. Move the sample setup into a factory, pass the supplied adapter to the constructor and return the mounted window. Replace any existing profile store and use a unique test window name. For Gallery, return the window from the initial call to `show`. Do not point a test at player data.

```luau
local storage = game:GetService("ReplicatedStorage")
local Leny = require(storage:WaitForChild("Leny"))
local sweep = require(storage:WaitForChild("StudioSampleSweep"))

local result = sweep(function(adapter)
    local Library = Leny.new({name = "TestCheckbox", profileStore = adapter, settingsTab = false})
    local tab = Library:createTab({text = "General"})
    local section = tab:createSection({text = "Playback"})
    section:createCheckbox({id = "captions.enabled", text = "Captions", state = true})
    Library:mount()
    return Library
end)
print(result.pages, result.values, result.edited, result.pending, result.reopened)
```

Visit every page before export. Check restored controls, add-ons, layout and theme data after a reset, JSON import, fresh autoload and a save made before opening deferred pages. Confirm the live values and design records survive. Revisit the saved page to compare scroll offsets at the saved scale. Investigate any difference between edited and saved counts. Adapt the candidate selections to the sample when adding new options.

For the combined Animations comparison, pass its interactive family names to StudioExamples. It checks Compare, seven motion pages, their replay buttons and popup animations. The other comparisons also check the design snippet for every retained type. Keep the direct scripts free of test helpers.

Run [StudioPersistence](../Tools/StudioPersistence.luau) with an isolated store to check failed writes, the import limit and autosave triggers. Keep earlier measurements labeled by version. Record fresh example, comparison and interface runs with their tested version, then update [the report checker](../Tools/report.mjs) and run the build checks.

## Check defaults and selected designs

1. Import the [main example](../Examples/LenyMainExample.rbxmx) into StarterPlayerScripts. Press Play. Check the opening page and type 1 defaults. Choose **Actions → Browse variants**. Try each family, replay all seven motion settings and switch layouts. Save a profile, change an editable value and the layout, then load the profile.
2. Generate a clean project with `--only "Checkbox=4;Dropdown=3"`. Check its default controls without a `type`, verify that checkbox 1 is rejected and restore both values from a profile. Confirm there are no comparison pages in its main example.
3. Repeat with `--only "Checkbox=12,1;ColorPicker=4;Section=2;Slider=1"`. Verify that 12 wins even though 1 is smaller, an explicit checkbox 1 still works and the RGB editor opens. Test the inherited section and slider.
4. In existing projects, keep the original numeric IDs when upgrading. Rebuild generated models with `node build.mjs`. A previously generated module does not acquire defaults by changing the selection file.

## Upgrading an existing project

Generate a clean project of the same name in a separate folder, for example `node Tools/create.mjs MyUI --out Upgrade`. Compare the complete `src/` tree, including Views, Modules and Layouts. Merge the relevant source and build changes while preserving application code, renderer customizations, control IDs, palette names, storage keys and server namespace. Existing `Leny/1` profiles keep their format. Back up the original project and test with a copy of an older profile.

Load an existing profile before saving over anything. Check a hidden child value, a fractional range, selected list and table keys, the active section tab, sorted column, watermark and dock lock. Load again after recreating the window. Also load a profile saved with a different dock while the author lock is in force.

Run `node build.mjs` in the merged project, update the models in a test place and run the [regression checks](#studio-regression-checks). For changes to the DevKit itself, use `node Tools/rebuild.mjs` and `node Tools/verify.mjs` from the kit root.

## Appearance and interaction checks

Place [StudioInteractive](../Tools/StudioInteractive.luau) and [StudioCoverage](../Tools/StudioCoverage.luau) beside the library as ModuleScripts. Run each with `require(test)(library)` in a client LocalScript. Check every visual style against every layout, both subtab placements, section alignment and manual margins, corner radius, holder dimensions, inner padding, button gaps, horizontal overflow arrows, both dock sizes, header orders, optional configuration icon in every position, individual transparency controls, status panel, motion overrides, all five picker arrangements, rejected values, a delayed write and a fresh profile load. The coverage pass records elapsed microseconds and counts per operation.

## Variant and visual checks

Use the same client ModuleScript setup as below for [StudioVariants](../Tools/StudioVariants.luau) and [StudioVisual](../Tools/StudioVisual.luau). Run these against the full kit.

```luau
local storage = game:GetService("ReplicatedStorage")
for _, name in ipairs({"StudioVariants","StudioVisual"}) do
    print(name, require(storage[name])(storage.Leny))
end
```

The variant suite builds 302 non-section designs and opens 42 editors. It rejects invalid declarations, checks opted-out fields and non-replayed actions, and recreates saved controls with a memory-backed JSON provider. The visual suite measures containment and overlap across twenty named layouts plus a custom policy, three simulated screen sizes and three scales. It checks all 30 sections and constrained type sizes, plus popup bounds on Sidebar. Its optional second argument is a list of layout names. Use a real client for interaction and appearance review. Geometry checks cannot detect every contrast or rendering problem.

## Playtest

Use the generated ModuleScript in ReplicatedStorage and a client LocalScript in StarterPlayerScripts. Verify each area against the library's configuration.

| Area | Acceptance criteria |
| --- | --- |
| Initialization | The window mounts once. Control IDs are unique and initial values match their declarations. |
| Input | Pointer, keyboard and touch edits commit the expected values. Silent updates suppress callbacks. Confirmations can be cancelled. |
| Layout | Controls, wrapped text and popup actions remain accessible at narrow and wide sizes. Both scroll axes expose the final item. |
| Dock | Locking cancels a pending drag and disables placement changes. Title-bar movement and resizing remain available. Unlocking restores placement controls. |
| Appearance | Theme and font changes update existing rows, popups and controls created later. Interrupted animations leave the latest visual state intact. |
| Profiles | Verify save, load, rename, export, import and autoload. Hidden controls and unvisited pages retain their values. Loading never replays actions. |
| Error handling | Invalid declarations and malformed profiles fail without replacing valid state. A failed builder can retry without duplicate registrations. |
| Storage | Test provider failures and recreation of the client. Identify the provider used when reporting results. |

See [runtime validation](Components.md#runtime-validation-and-diagnostics) for error reporting.

## Studio regression checks

In a blank place, put the reusable library ModuleScript in **ReplicatedStorage** as `Leny`. Paste [StudioRegression.luau](../Tools/StudioRegression.luau) into a second ModuleScript named `StudioRegression` there. Run this LocalScript from **StarterPlayerScripts** during Play. For a generated project, substitute the name of its library.

```luau
local storage = game:GetService("ReplicatedStorage")
local check = require(storage:WaitForChild("StudioRegression"))
local passed = check(storage:WaitForChild("Leny"))
print("Passed", #passed, table.concat(passed, ", "))
```

Expect six checks. Each uses a disposable window and an in-memory adapter. The deliberate errors are caught. An unexpected failure raises the check name and reason in Output. The checks cover a failed page and retry with a keybind and add-on, interruption during value restoration, immediate and deferred dropdowns, paragraph resizing in a grouped popup and reopening temporary menus. The regression and benchmark scripts stay outside the generated models.

### Design and persistence suites

Place [StudioDesignRegression](../Tools/StudioDesignRegression.luau) and [StudioPersistence](../Tools/StudioPersistence.luau) alongside StudioRegression as ModuleScripts. Run these in a client LocalScript during Play.

```luau
local storage = game:GetService("ReplicatedStorage")
local module = storage:WaitForChild("Leny")
for _, name in ipairs({"StudioRegression", "StudioDesignRegression", "StudioPersistence"}) do
    local result = require(storage:WaitForChild(name))(module)
    print(name, result)
end
```

Expect six classic checks, thirteen design checks and a restart result. The design suite resizes an in-game viewport for each layout at 65%, 100% and 150%. Test actual touch input separately on a device or simulator. The persistence suite creates five windows using one in-memory JSON provider. It rejects one write deliberately and checks that the old profile survives. Run a separate integration test for a production provider.

### Search, filtering and tabs

Run these three standalone suites separately from the full benchmark. Place each ModuleScript beside `Leny` in ReplicatedStorage and call `require(test)(library)` from a Play client, using the corresponding ModuleScript for `test` and the Leny ModuleScript for `library`.

- [StudioSearch](../Tools/StudioSearch.luau) checks global search, multiple element filters, list reuse, closing and reversing animations on Sidebar and Console.
- [StudioPageFilter](../Tools/StudioPageFilter.luau) exercises editable page filters on every layout, including independent scroll areas.
- [StudioTabs](../Tools/StudioTabs.luau) tests direct and nested pages, hidden subtab controls, invalid combinations and profile restoration.

## Performance and recycling

### Layout and theme switching

Run the [rapid switch and first return check](Motion.md#check-rapid-switches-and-first-return) on a disposable window. Check that a full preset applies its colors and typography and that **Layout only** preserves both. Confirm an existing control handle still works and its callback fires once per edit.

Use [StudioBenchmark](../Tools/StudioBenchmark.luau) for `layoutPreset` and `layoutOnly`. Each sample reports mean synchronous microseconds per call. The fixtures differ, so compare each workload with its own baseline. Use [StudioPerformance](../Tools/StudioPerformance.luau) with the main example for `FullAccent` and `firstReturnUs`. The latter measures one round trip after palette edits. Collect repeated first returns and frame intervals separately for a full preset change.

### Hide and show timing

Follow the [window animation guide](Motion.md#optimize-hide-and-show-animations) when implementing visibility or diagnosing stalls after navigation.

Place [StudioVisibility](../Tools/StudioVisibility.luau) beside StudioPerformance. With the main example factory, the performance suite automatically records `visibility` on General after the gallery tour and `visibilityMotion` on the first Ease page. Without the extra module the original performance suite still runs.

For a focused run on an isolated, mounted window, wait for page animations to finish, then call `require(storage.StudioVisibility)(window, 3)`. Each style runs three hide and show pairs, quick reversals, a style change mid-animation and a reduced-motion check. The tool requires a visible, settled window on the Play client. It changes preferences temporarily. Use a disposable profile store.

- On the same client, capture the opening page, repeat after visiting all pages and repeat on a long scrolling motion page. Match viewport, animation speed, scale and reduced-motion settings. Record descendant counts, synchronous call time (`cpu`), frame intervals (`frame`) and the observation interval including trailing frames (`elapsed`) in milliseconds. Compare medians and p95. Avoid a universal timing threshold across devices.
- Check that each show restores the original position, focus behavior and interaction. Interrupt a hide with Right Shift or Show UI. Switch styles, resize, change scale and destroy during a transition. Look for stale layers, displaced controls, stuck shortcuts or clipped floating sections.
- Scroll both columns quickly, filter, float and redock a section, then revisit a recycled page. Check empty spaces at each viewport edge, saved edits, search results and dragged or focused controls. Verify touch recovery on a phone before reporting mobile results.

### Menu and page recycling

Run [StudioPerformance](../Tools/StudioPerformance.luau) with `require(test)(Leny)` on a Play client. The full StudioBenchmark run includes this menu workload. To add the gallery tour, pass a second argument, a function accepting an isolated profile adapter and returning the mounted [MainExample](../Examples/MainExample.client.luau) window. See [the sample factory](#reopen-each-sample). Give the test window a unique name. Keep the full library available to the example.

1. Time 8, 80 and 240 options, a paged list, the theme menu and repeated picker openings. Record synchronous microseconds after two warm-ups. Compare medians on the same workload. Check the number of menu descendants separately from time.
2. Test scrolling at 65%, 100%, 125% and 150%. Check fractional offsets, the last item, no matches, search across pages and clearing the query. Click a recycled row with multiple items selected and try scrolling while pressing a row.
3. Test all 13 picker popups. Close without applying. Verify the same swatch can reuse a compatible panel, a changed swatch or order cannot, and destroying the window releases the detached panel.
4. Tour every main page three times. Allow the Profiles list to populate before comparing the last two tours. Check the two-page bound, search for an evicted element, adjust its padding and reopen it. Check independent edits, chart replay, grid filters and the saved value again in a fresh window.
5. Run the full example with StudioPerformance. Compare `FullLookup`, `FullAccent`, `FullNavigation` and `firstReturnUs`. The first three report synchronous microseconds for 21 samples following two warm-ups. The last records a single trip to Section layout and back after palette edits. Check active colors immediately, hidden colors on reveal, rebinding, renamed rows, profile callbacks for changed and unchanged selections, and chart refreshes. Run both versions in alternating order to expose startup and navigation tradeoffs.
6. Compare profile size, layout passes and save/load time before and after the tour. Export both with and without the design. Reopen a previously saved full profile, overwrite it in a lightweight window and confirm the design is still available. Run [the report checker](../Tools/report.mjs) against the results before packaging.

## Studio benchmark

Use the full [Leny module](../Leny.rbxmx) for the catalog benchmark. For a generated library with selected designs, use its own `Tests/StudioCheck.luau` and [project checklist](../Templates/Checks.md). In a blank place, put `Leny` and [StudioBenchmark](../Tools/StudioBenchmark.luau) in **ReplicatedStorage** as ModuleScripts. Run this LocalScript in **StarterPlayerScripts** during Play. Each run uses an isolated memory store.

```luau
local storage = game:GetService("ReplicatedStorage")
local run = require(storage:WaitForChild("StudioBenchmark"))
local library = storage:WaitForChild("Leny")
-- Library, tabs, pages, rows, samples, deferred, dock, scale, feature layout, records.
for _, onDemand in ipairs({false, true}) do
    local results = run(library, 2, 30, 16, 7, onDemand, nil, 100, "Sidebar", 100)
    print(onDemand and "First open" or "Immediate", results)
end
```

Use at least two tabs, two pages per tab, a positive sample count and a row count divisible by four, starting at four. An explicit dock and scale affect both the classic and feature windows. Pass `nil` for the dock to use each layout's initial edge.

| Argument | Effect |
| --- | --- |
| 9 · Layout | Defaults to `"Sidebar"`. Pass `false` to skip the feature window. |
| 10 · Records | Items per list. Use an integer of at least two. Defaults to 100. |
| 11 · Coverage | Omit for ordinary timings. Pass `true` for the variant, interactive and direct-tab windows, including `interactive.layoutOnly` and `layoutPreset`. Pass `"all"` to add the suites below. |
| 12 · Project layouts | Optional custom layout map for [window movement](#verify-window-dragging-in-every-layout) in the full run. |
| 13 · Main example | Optional [sample factory](#reopen-each-sample) for the full run. Add [StudioSampleSweep](../Tools/StudioSampleSweep.luau) for this path and [StudioVisibility](../Tools/StudioVisibility.luau) for hide and show timings. |

For `"all"`, put these ModuleScripts beside StudioBenchmark under their original names. Run the full suite once per batch and keep the client focused for input tests.

| Coverage | Required ModuleScripts |
| --- | --- |
| Navigation | [StudioSubtabDrag](../Tools/StudioSubtabDrag.luau), [StudioPageHolders](../Tools/StudioPageHolders.luau), [StudioInlineTabs](../Tools/StudioInlineTabs.luau), [StudioHeaderStyles](../Tools/StudioHeaderStyles.luau) |
| Appearance | [StudioSurfaceEffects](../Tools/StudioSurfaceEffects.luau), [StudioPresets](../Tools/StudioPresets.luau), [StudioPickerPopups](../Tools/StudioPickerPopups.luau), [StudioCustomization](../Tools/StudioCustomization.luau) |
| Interaction | [StudioControlInput](../Tools/StudioControlInput.luau), [StudioWindowDrag](../Tools/StudioWindowDrag.luau), [StudioMobileControls](../Tools/StudioMobileControls.luau), [StudioEditing](../Tools/StudioEditing.luau) |
| Rendering and checks | [StudioFidelity](../Tools/StudioFidelity.luau), [StudioRenderers](../Tools/StudioRenderers.luau), [StudioCoverage](../Tools/StudioCoverage.luau), [StudioSettingsReview](../Tools/StudioSettingsReview.luau), [StudioPerformance](../Tools/StudioPerformance.luau) |

To compare layouts at a fixed size, keep the first three local declarations above and replace the first loop with this one.

```luau
for _, layout in ipairs({"Sidebar", "Horizontal", "Floating", "Minimal", "Dashboard"}) do
    for _, deferred in ipairs({false, true}) do
        local r = run(library, 2, 30, 16, 5, deferred, nil, 100, layout, 100)
        assert(r.selectedRail and r.selectedPage and r.lastRail and r.lastPage and r.lastControl)
        assert(r.features.restorePassed)
        print(layout, deferred, r.features)
    end
end
```

The nested `features` results include the following measurements. Keep the same sample count, scale, layout and record count for comparisons.

| Feature field | Meaning |
| --- | --- |
| `mount`, `openBrowser`, `initialInstances`, `instances` | Initial construction and first list page open, with both instance counts |
| `branch`, `sectionTab`, `dockLock` | Nested row visibility, section navigation and locking the placement picker |
| `decimal`, `decimalRange`, `progress`, `input`, `watermark` | Meter and range updates, derived percentage, single-line input and caption visibility |
| `listFilter`, `tableFilter`, `tableSort`, `selection` | Search, numeric sort direction and stable key selection |
| `snapshot`, `load`, `profileBytes`, `restorePassed` | Snapshot and load times, encoded size and restore assertions. Each load starts from deliberately changed values outside the timer |

For [a focused search comparison](../Tools/StudioSearchComparison.luau), pass the previous and current library ModuleScripts to the same Play client. The test alternates versions and verifies matching counts for slider and label queries across 960 controls. Keep benchmark scripts out of production models.

| Result | Measurement |
| --- | --- |
| `mount`, `firstOpen` | Microseconds for construction through mount, then the first unopened page when using a builder |
| `initialInstances`, `instances`, `menuInstances` | UI descendants at mount, after visiting all pages, and inside the open theme menu |
| `tab`, `page`, `layout`, `filter` | Switching icons, switching subtabs, repeating layout, alternating between a filter and no filter |
| `slider`, `dropdown`, `theme`, `font` | Updating a slider, opening the theme dropdown, changing a color theme, changing Controls size |
| `snapshot`, `load` | Collecting profile values and restoring a profile with callbacks |
| `lastRail`, `lastPage`, `lastControl` | Can the last icon, page and row be reached by scrolling? |
| `selectedRail`, `selectedPage` | Did the selected icon and page scroll into view without manual scrolling? |

Repeat timings are comma-separated microseconds per operation. Use the median across runs. Warm up both versions, alternate order and keep the viewport and sample counts fixed. These timings measure synchronous client work. Rendering, tween completion and network latency are outside the timer.

## Verify reference animations

Complete the [motion review](Motion.md). Compare source and Studio timing separately from benchmark execution time. Record inferred transitions, interrupted states and remaining differences.

## In-depth review for every new library

Treat release review as part of creating the library, even when the request only mentions the design. Use the actual rebuilt project. Start with its shipped demo and defaults in a clean Studio client. Record the build, viewport, input method, storage mode and the changes under review.

1. **Trace each requirement to a test.** List visible, hidden, partial and inferred interactions. Include every shipped page, popup, custom control, layout and optional feature. For a close recreation, compare the design and motion against the reference. For inspiration, verify the requested details. For an original design, review the layout, controls and motion against the brief. Confirm that the assistant searched Dribbble for dashboards and admin panels before choosing a concept. Check the direct link to the primary shot, compare a Studio capture with the actual image and verify that both layout and control decisions reflect the chosen reference. Document any source restrictions, fallback or user opt-out. Look for risks specific to this design beyond the written checklist.
2. **Run a project benchmark.** Use a typical page and the densest realistic case. Add a builder for the actual project and a feature test for every new interaction. Verify the result after each measured operation. Warm up once, collect repeated samples and report count, median and p95. Measure creation, first and repeat visits, profile save and restore, important interactions and teardown. Track retained instances and connections across repeat cycles. Separate synchronous cost from visible animation duration. A generic sample is only a baseline.
3. **Try to break the interface.** Check empty, long, duplicate and invalid data. Interrupt transitions, dismiss nested popups, alternate tabs rapidly, lose focus, drag past an edge, resize at limits, filter and clear, hide, reopen and destroy during work. Test key and pointer conflicts. Verify touch on agreed devices when included. Confirm safe defaults when optional pages are absent.
4. **Review persistence and errors.** Use disposable profiles. Edit, save, change again, restore, recreate the window and verify startup. Check malformed data, failed writes and excluded temporary values. Inspect client and relevant server Output from startup to teardown. Investigate new warnings, exceptions and unexpected callbacks. Distinguish unrelated logs. Do not hide a failure to obtain a passing run.
5. **Fix and retest.** Record the reproduction, expected and actual behavior, root cause, fix and regression test. Rebuild, repeat the failed case, rerun the related suite and compare performance under the same conditions. Verify the packaged example with the documented installation steps. Mark each item passed, failed, out of scope or unverified. Include remaining risks and evidence in the delivery report. Never label a blocked or skipped check as passing.

## Review the design and spacing in Studio

For a close recreation, fully redesign each element to match the reference. Use a built-in variant unchanged only when it matches every observed state. If any visible difference remains, change the renderer or build a completely new design. A close resemblance alone does not pass review.

Compare every distinct element and state in Studio with its source frame. Record the implementation, visible differences, corrections and retest in the project report. Include open and nested controls. Classify missing evidence as unverified and label inferred states. A passing build or functional test cannot establish visual fidelity.

### Verify alignment across the interface

Check alignment for every visible element. Match tab edges to divider lines, including the first and last tab. Inspect all text baselines, icons, control centers, panel edges, gutters and open popups in Studio before and after interaction, resizing and scaling.

Run the [full alignment review](Reference.md#review-the-design-and-spacing-in-studio) on every shipped page and new feature. Compare rendered bounds, stroke endpoints and hit targets at normal, narrow and fractional sizes. Record mismatches and regression tests.

### Inspect UI backgrounds and open controls

Build only the layouts shown in the reference or explicitly requested. A single layout is a complete project. Keep responsive resizing, alternate tab states and color themes within that layout. Omit unrelated presets, layout selectors and comparison pages. When maintaining the full DevKit, keep its layout catalog and regression coverage.

Ignore external backdrops by default. Leave the Roblox world visible around the interface. Exclude desktop wallpaper, taskbars, video frames, scenery and recording overlays. Reproduce the UI's own backgrounds, including floating panels and popup surfaces. Add a full-screen backdrop only when the user explicitly requests one.

Compare the window, page, section, field and popup fills at matched sizes. Check gradients, opacity, inner and outer borders, shadows, spacing and the selected tab's join with the page. Open dropdown lists and nested color pickers. Compare hovered and selected rows, field width, arrow, swatches, slider positions and dismissal behavior. Test on a narrow window and near a viewport edge. Record the observed states, inferred details and retest results.

Review the rendered interface before delivery, including every page and its first and last visible controls. A successful build cannot verify layout. For a reference project, place a Studio capture beside the chosen design at the same scale. For an original project, compare against the selected visual direction.

1. **Measure the gaps.** Check the top bar, title, tab and subtab holders, filter, page edges, columns, cards, rows and popup interiors. Compare left and right insets and vertical spacing. Measure adjacent edges with `AbsolutePosition` and `AbsoluteSize`, then divide by the active scale when comparing logical pixels. A stroke or shadow needs visible clearance.
2. **Inspect alignment and borders.** Align the edges of headers, tabs, form fields, action buttons and section columns. Look for doubled separators, stray lines, square rules across round corners, clipped shadows, crowded headings and uneven text baselines. Use one owner for each shared border or gap.
3. **Exercise changing states.** Check standard and narrow widths, small and large text, different themes, open popups, long labels, empty lists and a fully scrolled page. Toggle the top bar, dividers, filter and sidebar. Switch between direct pages and pages with subtabs, then restore a profile. Hidden elements should release their space.
4. **Fix and verify.** Correct the shared layout calculation when multiple pages have the same fault. Repeat the failing steps and check adjacent layouts for regressions. Record viewport, scale, expected and measured gaps, changes and retest results. Mark missing visual checks as unverified.

### Check subtab indicators

Run [StudioPageHolders](../Tools/StudioPageHolders.luau) with the standalone module or inspect `holders.indicators` in the full benchmark. Choose **Variants → Explore → Tab indicators → Leading dot** and open Settings. Test both Page and Page header.

- Switch between General and Appearance. The default gap is six units before either label. Change **Indicator dot gap** to 0, 12 and 20. Verify the measured space after scaling and stretching the row. A tab with an icon preserves its icon-to-text spacing. Changing selection leaves the label at the same position.
- Widen the window until Appearance expands, then narrow it again. Try quick changes, save and reload the layout and return to the dock. Check that only the selected item carries a visible marker after the transition.
- For styles 14–24, compare the left, center and right anchors with the rendered text. Repeat at 65%, 100%, 125% and 150% scale after changing the font. Allow rounding to screen pixels. Watch for an old mark remaining on a reused row.

Check `settingsReview.feedback` for seven resize steps, rapid reversals, motion cancellation, exact input and a fresh profile load. On a desktop client, hover switch and checkbox labels with each state selected. Change pages while hovering, move the pointer away and return. Check that the outline disappears, including on a filtered row. A hollow checkbox should keep its original border.

In **Settings → General → Window**, choose 90%, type `113%` and press Enter. Reopen the scale menu and find 113%. Click away from a second valid entry and try invalid values including 64 and 151. The window should hold its size while typing. Save and reload. Compare the menu, exact field and any custom slider to `layout.uiScale`.

Inspect `holders.groups` in the full benchmark. Test two custom groups at wide and narrow widths on Page and Page header. Turn off **Expand groups when they fit**, choose a nondefault gap, save and reload. Start another window with that profile on autoload. Check the selected page and both controls before and after opening the Header editor. Reset the holder and test a profile saved before these preferences existed.

### Review navigation as a group

**Horizontal groups adapt to available space.** With `autoExpandGroups` enabled, show the individual pages of every group when the complete row fits. Measure their labels at the current font and scale. Account for icons, the dot and its gap, button padding, gaps and the grip. When space runs out, show the group menus again. Test both custom groups and Settings → Appearance. Preserve the selected page, close obsolete menus and recheck after resizing or changing fonts. Keep vertical groups collapsible and respect an explicit Dropdown style.

- Keep each icon with its label. Center the pair within the button. Set the icon gap separately from the gap between buttons and the holder padding. Check short and long names, text-only items, selected states, chevrons and stretched rows after changing the font or scale.
- Use the same font family, weight, size and baseline for a plain subtab and a dropdown trigger at the same level. Compare **General** and **Appearance** after rendering. Reserve width for the arrow. Keep the smaller category style for static headings.
- Match motion from a supplied reference. For missing transitions, start with **Adaptive**. Use **Glide** along a horizontal strip and **Lift** for a vertical list. Keep navigation stationary. Use Fade when it suits the design. Test forward, backward and interrupted transitions, reduced motion and profile restore.
- Offer a dock lock when placement is configurable. Verify both grips disappear, both placement controls are disabled and switching pages, dragging the window and resizing still work. Restore the saved placement and lock together. Respect author-pinned layouts.

## Verify window dragging in every layout

When a toolbar sits above the first section, check the gap between the divider and the top of the cards. Use the page padding as a guide. Keep 8–16 logical pixels clear on direct pages and pages with inline subtabs. Give a separate subtab row its own margins. Check the divider on and off, the hidden toolbar, narrow windows, filter results and a restored profile. Avoid doubled lines where a stroke meets a divider. Review `report.windowDrag.toolbarGaps` for the measured values.

Test [mobile dragging and resizing](#mobile-dragging-and-resizing) in every DevKit layout. For a new library, first confirm whether the user wants mobile compatibility and testing. Apply the mobile checks below only to the agreed scope. Desktop checks always apply.

Check that **Layout & style** shows ten choices per list. Include other supported names in the compatibility tests. When smooth dragging is enabled, check the final position after release with a bounded wait. Save with smoothing off, open a fresh window and verify that the saved choice overrides the default.

1. List every mode in `Library.layouts` and every preset in `Library.layoutPresets` separately. Add every registered or inline layout and any custom header arrangement used by the application. Keep the lists current when adding or removing layouts. A single default appearance still needs a drag test.
2. Run the automated sweep below. Compare the names in `report.windowDrag.byLayout`, `byPreset` and `byCustom` with your inventory. Check that each entry records a start surface, movement by the requested distance, release and a working compact grip. Record any missing name as unverified.
3. Use a pointer in Studio on **each** layout. Start away from viewport edges. Drag the window title in the top bar, move it to the tab holder and repeat with the top bar visible. Check the page title and empty toolbar space where available. Hide the top bar and test the bottom center grip. Confirm movement on both axes and verify that releasing stops the window. Test touch on supported devices.
4. Try search, filter, configuration buttons, subtab selectors, dock grips, sliders and resizing. Each action must leave the window position unchanged. Repeat after switching layouts, changing scale, enabling smooth dragging and loading a saved position. Include compact screens and tabs without subtabs.
5. Record the layout name, input, drag surface, expected and actual movement, and any failure or untested state. Fix failures and repeat the affected case and the complete sweep before delivery. The automated test invokes registered handlers. Only a pointer test can confirm that visible controls actually receive input through overlapping UI.

Run [StudioWindowDrag](../Tools/StudioWindowDrag.luau) on the Play client or pass `"all"` as argument 11 and the same map as argument 12 to [StudioBenchmark](../Tools/StudioBenchmark.luau). The standalone test returns the movement report directly. The full benchmark includes it in `report.windowDrag`. Ordinary timing runs omit the sweep.

Supply a named entry in `projectLayouts` for each application-specific case. A registered name must already exist on the tested ModuleScript. An inline policy can use a base layout. The optional `header` field applies the project's title, navigation and visibility choices. The runner cannot discover layouts stored in application scripts.

With the title in the tab holder, drag an empty area along the top with the top bar shown and hidden. Keep the title inside the primary tab rail. Check narrow left and right rails with long text and a separate subtab list. The title must leave the subtab holder clear and restore its normal font when more space is available.

### Mobile dragging and resizing

1. Match the names in `report.windowDrag.byLayout`, `byPreset` and `byCustom` to the delivery inventory. Each entry includes `mobile.phoneLandscape`, `phonePortrait`, `tabletLandscape` and `tabletPortrait`. Expect `report.windowDrag.mobile.cases` to equal four times the total number of layouts, presets and project cases. Check `restored` and `scaled` on that mobile report. These deterministic checks drive handlers at fixed safe-area sizes. They cannot prove that a finger reaches the visible target.
2. In Studio Play, select a phone and a tablet in the Device Simulator. Run every layout in portrait and landscape. Record the model, orientation, actual safe area, scale and input source. Confirm `InputObject.UserInputType == Enum.UserInputType.Touch` at gesture start. A resized desktop window alone cannot verify touch. Document any orientation the application locks.
3. Drag the title and release. Hide the top bar and drag the bottom center grip. Confirm motion on each axis with available space. Drag the lower-right resize handle inward, then outward. Verify the top left stays fixed, size follows the finger within limits, both gestures stop on release and controls remain reachable. At a minimum size, try the axis with room to shrink. Try a second finger, cancellation, a slider and scrolling. Check again after switching layouts and adjusting UI scale.
4. Save a moved and resized profile. Rotate, reload and rotate back. Confirm that constrained dimensions return on small screens, the larger window retains its preferred size on the constrained axis and the window remains inside the safe area. Reset and load an older profile without compact dimensions.
5. Record position and size changes by layout and orientation. Separate handler checks, simulator touch events and physical device tests. Record failures and missing coverage, fix the cause and repeat the affected cases and the full sweep. Keep physical hardware marked unverified until tested.

### Mobile control test

For free testing, place [MobileControlsTest](../Tools/MobileControlsTest.client.luau) as a LocalScript beside `Leny` and put [StudioMobileControls](../Tools/StudioMobileControls.luau) inside that script as a ModuleScript. Enable only this example and start Play. Stop Play to close the test. Use the session below for assertions and profile verification.

The full benchmark also checks eight controls at all four sizes in `report.mobileControls.views`. These are programmatic tests. Open a fresh live test window in Studio Play for each device and orientation. Use an isolated client with other test windows closed.

```luau
local rs = game:GetService("ReplicatedStorage")
local session = require(rs.StudioMobileControls)(rs.Leny, true)
-- Keep this LocalScript running. Reuse the session for the final checks below.
```

1. Tap the checkbox and toggle on. Drag Volume to about 72 and move **both** range handles to about 34 and 68.
2. Select **Night** from Mode. Open Color, drag saturation, brightness and hue, then tap **Apply Color**.
3. Focus Name with a tap, enter `Mobile` and commit the text. Press **Test button** once. Swipe upward on the scrolling list or its margin. Verify that the window remains stationary.
4. Call `session:read()` to inspect progress. After scrolling settles, call `session:verify()` for the recorded touch targets, values and a disposable profile round trip. The test fails on a missed target, unchanged control, stuck drag, displaced window, missing scroll, extra button press or lost saved value. Call `session:destroy()` after testing, including on failure.
5. Check each additional control and gesture the project ships, especially nested menus, scrolling lists, popups, text entry, subtab dragging and cancellation. Test the actual software keyboard on hardware when available. Record keyboard automation separately from touch focus.

To finish the test from the same LocalScript, use a short delay for manual interaction or call the following from a test action after completing the steps.

```luau
task.wait(90)
local ok, result = pcall(function() return session:verify() end)
session:destroy()
assert(ok, result)
print(game:GetService("HttpService"):JSONEncode(result))
```

### Run the movement checks


```luau
local rs = game:GetService("ReplicatedStorage")
local projectLayouts = {
    Reading = {layout = {base = "Sidebar", singleColumn = true}},
    Toolbar = {layout = "Horizontal", header = {titlePlacement = "Tab holder"}},
}
local report = require(rs.StudioBenchmark)(rs.Leny, 2, 2, 8, 2, true, nil, 100, "Crossbar", 24, "all", projectLayouts)
print(report.windowDrag.layouts, report.windowDrag.presets, report.windowDrag.custom)
```

## Layout profile tests

Run [StudioSubtabDrag](../Tools/StudioSubtabDrag.luau) with `require(test)(library)`. Check 20 layouts, 41 transfers between stores, 80 rejected drops, the original placement before any drag, older profiles without headers, a pinned dock and two autosaved moves across window rebuilds. The test uses the release handler with points on the rendered surfaces. For actual pointer input, drag the six dots to the page and back. Check the highlight, selected page and release outside the target. Repeat with the dock locked.

Run [StudioLayoutPersistence](../Tools/StudioLayoutPersistence.luau) as a client ModuleScript with `require(test)(library)`. It exports each layout from one window and imports it into a different window with its own store. Check automatic alignment after import and after changing page padding. The visual test compares rendered edges in 189 cases with up to one pixel of rounding tolerance. Check all 20 imports, ten shown and ten hidden configuration icons, deferred Settings controls, older preference names, missing dimensions and out-of-range fields. The profile should keep the saved layout, style, caption, dock size, header order, subtab holder, picker arrangement, slider, swatch and transparency.

### Test the Settings paths and button layouts

Run [StudioConstruction](../Tools/StudioConstruction.luau) with `require(test)(library)` on a Studio client. It compares a directly declared page with the same page created by `build`. The first page always has one toggle. The second has 24 sliders. The test alternates run order, discards one warm-up pair and records six pairs of startup, first-visit and repeat-visit timings. It checks initial flag availability, verifies that the builder runs once and confirms a changed value survives navigation. Compare the same page content when measuring changes. A deferred page can shift work to a later visit.

For sidebar visibility changes, try a title with and without a subtitle. Check that the divider, first tab and bottom controls move with the available space. Try icon-only and text-only footers, hide both parts and hide the complete row. Load a named profile into a fresh window before opening Settings. The rendered layout and the switches should agree. Check optional brand and account blocks on older vertical docks as well. The `sidebarIdentity` sample in StudioBenchmark alternates the title icon and footer together.

Run [StudioSettingsReview](../Tools/StudioSettingsReview.luau) with `require(test)(library)`. It checks a vertical button group, unequal columns, hidden items, stable callback indices, toggle add-ons and invalid definitions. Verify a filtered action still changes the correct slider. In **Layout & style**, change **Preset buttons** to **Column**. Switch to Onyx and adjust **Section titles**. In **Header**, switch off the badge and footer. In **Effects**, select **Both** and adjust only the window. Load the profile in a second window before opening Settings. Compare the rendered objects, values and displayed controls. Test a profile that omits the new fields.

Use the [Resize sample](../Examples/Components/Resize.client.luau) for an initial comparison of Classic and Onyx, then [verify every layout](#verify-window-dragging-in-every-layout).

Run [StudioCustomization](../Tools/StudioCustomization.luau) to compare two controls with identical labels, one padded column action and an add-on. Test the Classic style with a layout-only preset, sidebar width, header visibility and compact icon placement. Visit Profiles in every preset and check the primary rail edge before returning to the previous subtab. Use mouse input to verify that the drag grip targets the header, the two shortcut icons open their own menus and the window can still move.

For the five full-height layouts, use [StudioPresets](../Tools/StudioPresets.luau) and open the [Onyx example](../Examples/Components/Onyx.client.luau). Check the grouped rail, toolbar, footer, card headings and profile shortcut together. Verify that a short or narrow window can reach every tab. Confirm that the full layout returns when space is available.

## Reproduce the release benchmark

Run `node Tools/report.mjs` to validate the recorded results against the current constructors, design catalog, layouts, example profiles and comparison evidence. It prints the verified case counts. Record new measurements in Studio after changing the workloads. Rebuild the models, then run `node Tools/verify.mjs` to include the report check. The checker does not start Studio.

The [Studio benchmark](#studio-benchmark) includes a fixed workload for comparisons. For stress testing, run 960 controls per registered layout using the same ReplicatedStorage setup. Compare results with the matching version and workload in [Studio results](StudioResults.md).

```luau
local storage = game:GetService("ReplicatedStorage")
local run = require(storage:WaitForChild("StudioBenchmark"))
local library = storage:WaitForChild("Leny")

-- Tabs, pages per tab, rows per page, scale, records per list.
local standard = {2, 30, 16, 100, 100}
local workloads = {
    Horizontal = {2, 4, 120, 125, 100},
    Floating = {20, 3, 16, 80, 100},
    Minimal = {2, 30, 16, 125, 100},
    Dashboard = {2, 4, 120, 100, 250},
}

local UI = require(library)
local designs = 0
for _, family in pairs(UI.types) do designs += #family end

for _, layout in ipairs(UI.layouts) do
    local tabs, pages, rows, scale, records = table.unpack(workloads[layout] or standard)
    for _, deferred in ipairs({false, true}) do
        local result = run(library, tabs, pages, rows, 5, deferred, nil, scale, layout, records, true)
        assert(result.selectedRail and result.selectedPage, "Selection did not scroll into view")
        assert(result.lastRail and result.lastPage and result.lastControl, "Last item unreachable")
        assert(result.features.restorePassed, "Feature restore failed")
        assert(result.variants.restorePassed and result.variants.count==designs)
        assert(result.interactive.restorePassed)
        print(layout, deferred and "Deferred" or "Immediate", result)
    end
end
```

For the **36-case overflow check**, use the Sidebar, Horizontal and Floating workload shapes. Run both build modes with Left and Top docks at 80%, 100% and 125% scale. Pass `false` as argument nine to isolate the icon rail, page list and content scrolling.

## Source delivery checks

Run `node Tools/verify.mjs` from the DevKit root. The suite generates projects in temporary directories, verifies the source archive and models, and tests missing files, broken references, disconnected components, empty modules, new unregistered scripts and stale builds. Follow [Source files and packaging](SourceDelivery.md) before delivering a customized project. The Studio performance data records the version on which it was measured.

## Classic and generated libraries

- Check Classic at desktop and compact widths. Confirm that a fresh window and a full Classic reset use the original top bar, left icon rail, docked subtabs, breadcrumb and row dividers. Check 40 px minimum rows, Builder Sans and type 1 controls. Switch to page subtabs to check the extra indicator designs. Each toolbar action should appear once. On a long strip, verify each arrow advances the viewport, disappears at its endpoint and clears on a shorter page. Measure the first letter of an active label against the start of a left-aligned indicator at multiple font sizes. Check the preset grid in both orientations for 8 px spacing. Check blue focus and selected states against the charcoal cards, then repeat with Light. Confirm that cards clear the divider, the selected underline fits the label and changing layouts restores search, the title and profile controls.
- In `StudioSurfaceEffects`, cycle every named palette, check foreground contrast on the actual color keys, save each choice, switch away and verify the restored values. Confirm Classic’s automatic 6 px blur, 2 px offset and zero spread and check that explicit settings survive theme changes.
- In `StudioSurfaceEffects`, adjust section opacity, blur, offset and spread independently. Verify that the window shadow stays fixed, reset the section controls, toggle the master Shadows switch and reload overrides in a fresh window. Inspect `sectionShadow` for the live update sample.
- In the Studio benchmark, inspect `windowDrag.themes` for the number of distinct palette choices, random sample count, mean time in microseconds and profile restoration. Test Light and Midnight for readable buttons and toggle states. Load a retired Dark profile and verify the color values, font overrides and Default selection. Reload a style whose underlying palette is outside the visible list.
- Verify the standalone library handbook and AI guide. Open a fresh source ZIP and follow its installation and build steps. Check the supplied controls against both the API and the runnable examples. Include measured results and limitations in the project report.

## Automated control input

Use a focused, disposable Studio Play client. Place the library and the required test ModuleScripts in ReplicatedStorage. Keep other interfaces out of the way while input runs. The suite sends real Studio virtual mouse, key and touch events, changes keyboard focus and moves the pointer. The tests are separate from the player-facing models.

```luau
local storage = game:GetService("ReplicatedStorage")
local module = storage:WaitForChild("Leny")
local editor = require(storage.StudioEditing)(module)
local inputs = require(storage.StudioControlInput)(module)
print(editor.checks, inputs.count, inputs.events)
assert(not next(inputs.failures), game:GetService("HttpService"):JSONEncode(inputs.failures))
```

Pass an optional case map as the second argument, for example `{Graph=true, SectionDock=true, TouchGraph=true}`. The full run covers all public control families, grouped buttons, settings menus, drag targets, nested tabs and touch gestures. Passive labels, dividers, paragraphs and progress indicators receive geometry or driven-update assertions. Add a control-specific scenario whenever you introduce a new constructor. Keep the numeric design sweep separate. A pass for one design does not imply every animation and pointer path was exercised.

Run the full benchmark with all Studio modules in the same folder. The call `require(storage.StudioBenchmark)(module,3,3,12,3,true,"Left",100,"Sidebar",120,"all")` includes StudioEditing and StudioControlInput and fails on any recorded input failure. Use StudioSampleSweep with a fresh disposable store for each example. Check malformed data, duplicate IDs, stable order across mixed movable and fixed sections, desktop and touch cancellation, hidden pages and cleanup. Complete [frame comparison](VisualFidelity.md) separately. Record `editing`, `controlInput` and the sample results before packaging.

## Main example regression

Run [StudioSampleSweep](../Tools/StudioSampleSweep.luau) against a disposable copy of the full [main example](../Examples/MainExample.client.luau). Supply a factory that creates the window with `profileStore = adapter`, mounts it once and returns it. The tool visits all pages, edits values, exports and imports a profile and rebuilds the window. For a combined run, include StudioSampleSweep beside StudioBenchmark. Pass `"all", nil, factory` as arguments 11 through 13. The result includes `mainExample.workspaceRestored` and `performance.sectionRecycled`. The factory must create a new window for every call. Require `workspaceRestored == true` in the main result. [report.mjs](../Tools/report.mjs) enforces this during release verification.

Follow [the hands-on steps](../Examples/README.md#editing-and-docking) separately. Use the actual startup shortcuts, try mouse and touch dragging, verify the insertion marker and check that a floating card returns to its original column. Lock the layout and confirm grips disappear. Check reset and restored positions after visiting three motion pages. Ensure **Plot curve** reflects changed points and **Add sample** extends the chart. Save and load a profile, including a fresh autoload. Verify that the chart cursor survives and the sample buffer, undo history and action target start fresh.

For a floating navigation rail, verify that dropping over the rail cannot target the covered header. Check the exposed portion of the header or move the rail away before dropping there. Record the viewport and observed coverage. A successful call to a setter alone cannot verify hit testing.

## Custom controls and animated colors

The full benchmark calls StudioRenderers and records the time to sample a thousand phases, profile size and callback counts. StudioControlInput includes Renderer and ColorMotion. Run these in a disposable client with the window focused. Test a failed view constructor, invalid saved value, a window override with a local opt-out, silent paint, swatch and keyframe editing, interpolation, an unopened tab, copied state, shared clock cleanup and an excluded picker. Inspect real mouse activation, simulated touch, nested dismissal, reset and the small-screen footer. Compare the same frame with [viewport-aware sampling](VisualFidelity.md#viewport-coordinates-and-unequal-resolutions).

## Run the display checks

Run `require(StudioFidelity)(libraryModule)` on the Play client. Check the actual scales, maximum edge error, text fit, Pixel availability, Unicode fallback, watermark constraints and interruption results. Test a narrow viewport and the largest supported font as a separate visual pass. In the full catalog test both tabbed pickers and four section selectors. Exercise the options menu on each keybind design, the two compact dropdowns, numeric alpha and eight-digit hex input. Save while a secondary tab is selected and a shortcut is hidden, then load into a fresh window. Confirm the main example still works after evicting and rebuilding motion pages.

Run `node motion.test.mjs` in the folder containing the tools. Follow [Visual fidelity](VisualFidelity.md) for captured motion and typography comparisons. The source and generated projects must both pass their available interaction cases. Omit cases for unavailable design IDs in a focused build and explicitly check the chosen default.

The full benchmark with argument 11 set to `"all"` includes [StudioFidelity](../Tools/StudioFidelity.luau). Run [StudioControlInput](../Tools/StudioControlInput.luau) in a focused, unobstructed Play client. The standard variant timing pass measures listing changes and watermark styles as well as menu opening and value restoration. The command-line tools live under `Tools` in the kit and `Tests` in generated projects.
