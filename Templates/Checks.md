# Release checks for __NAME__

**Component review** __REVIEW_SCOPE__

**Theme presets** __THEMES_SCOPE__

**Settings tab** __SETTINGS_SCOPE__

**Profiles tab** __PROFILES_SCOPE__

**Use Leny motion first for missing states.** Match any animation the reference actually shows, including deliberate instant responses. When motion is missing, try the corresponding Leny control’s default animation in the finished design. Reuse the closest existing Leny animation and tune its duration, easing or travel to fit the neighboring controls. Create a custom effect only if none fits. Record the source of each choice and verify it at normal speed, on interruption and with reduced motion.

Check the requested tabs, their navigation links and persistence. Follow the [motion review](Motion.md) before signing off on each transition.

**Mobile scope** __MOBILE_SCOPE__

Run the desktop checks for every project. If mobile is pending, ask **“Would you like me to add and test mobile compatibility for phones and tablets?”** before starting that work. After a decision changes, update `mobileScope` near the end of `StudioCheck.luau` to `"included"` or `"excluded"`, and record the change in the project notes and report. The optional fifth argument to the runner overrides inclusion for one run. Only run the touch session below when mobile is included.

Run this checklist for every new UI library and after material changes. Record the build, test environment, inputs, actual results, failures, fixes and retests in `Tests/Results.md`. A missing test is unverified. Never infer a pass from a successful build.

1. **Source and build** — Check that each constructor resolves to an editable component. Run `node build.mjs --package` and `node build.mjs --check`. Check the source index, demo, main example and optional storage model in a clean place.
2. **Reference** — Review the full requested interval and each image. List timestamps, views, interactions and measurements. Capture corresponding Studio frames at the same scale. Compare bounds, type, colors, spacing, icons, states and motion. Correct discrepancies and recapture. Record assumptions and remaining differences. For an original design, compare with the agreed brief.
3. **Interaction** — Exercise each tab, subtab and control. Check focus, hover, keyboard, pointer, touch where supported, range boundaries, empty and long values, scrolling, layering, resizing, interrupted motion, reduced motion, repeated openings, dismissal and cleanup. Test normal and small viewports. Check Output for new warnings and errors.
4. **Persistence** — Use disposable data. Change every saved family, save, alter it again and load. Assert values, callbacks, layout, theme, binds and unopened pages. Confirm transient queries, draft inputs and command actions stay excluded. Cover overwrite, export/import, invalid data, write failure, autoload on a new window and deletion. Report which providers were tested. A memory test establishes no cloud persistence guarantee.
5. **Benchmark** — Run the Studio test below and add a representative project workload. Compare at least two page densities or supported layouts, including the heaviest interactions. Record device, viewport, control and instance counts, startup time, navigation, save and load medians and p95. State sample count and units. Compare with a comparable prior run if available. Investigate regressions, repeated-mount growth and input lag. Keep raw results. Do not invent platform-independent timing targets.
6. **Release** — Fix issues and rerun affected checks. Rebuild with the report, verify the final ZIP, then report what passed, what differed and what could not be tested. Keep test scripts outside production models.

## Window cleanup and tab list colors

- The **Tab list** picker edits `Sidebar`, the background of the subtab holder. Check `SidebarTransparency` separately. The primary icons use `Rail` and the content area uses `Page`. Preserve the other surfaces when changing one. Transparent indicator styles can intentionally show the underlying page.
- Keep Hide UI reversible. Require confirmation for a user-facing Destroy UI action. Reuse `Window:destroy()` and scope cleanup to the owning window. Do not save actions or replay them when loading a profile.
- In two disposable windows, cancel once, then confirm. Test a held shortcut, an open popup, a queued autosave and a notification. Check for orphaned controls, duplicate input listeners, delayed writes and callbacks after closing. Destroy twice and reopen with the same test store. Confirm the other window still works and the last saved values load.

## When a feature changes

### Make the feature reusable

Expose every new feature through the public library API. A developer must be able to use it from a fresh LocalScript without loading the demo, copying its UI tree or reading private flags. Follow the existing constructor or option pattern, return the usual control handle and document defaults, callbacks, setters and saved state where applicable.

- Build the behavior in the library. Have the demo, Settings and application code call the same public implementation. Reuse a control option for related behavior. Give a genuinely new control a constructor on the appropriate window, page or section.
- Add a short standalone example with a stable ID, a callback and a programmatic change where applicable. Import just the shipped ModuleScript. Test direct construction and the optional page builder when supported. Use two instances with different values and check isolation, invalid inputs, disabled states, profile restore and destruction.
- Extend the checks whenever a feature introduces a new element, state or interaction. Test its alignment and input targets alongside neighboring controls, including after resize, scale changes and profile restore. Cover any new popup or animation in both the visual review and the benchmark. Document the actual public call and record the standalone result.

### Regression coverage

For each new feature or behavior change, update the benchmark and regression tests in the same change. Give the feature its own named operation in the project fixture. Test normal use, invalid input, rapid repetition, resizing, cleanup and interaction with a neighboring feature. Assert what should persist after loading a profile and what must stay temporary. Include older profiles where applicable.

Check Studio Output for client and applicable server errors and warnings. Save the smallest reproduction for each bug, fix it, add a failing-case regression and rerun both the affected path and related tests. Compare equivalent baseline and current workloads, including instance counts. Record samples, regressions, fixes and unverified targets in [Results](Results.md). Update the examples, API and package after testing.

### Review Settings

- For each feature, list the option, its default, the person who changes it and whether it should survive a reload. Record the Settings path or why the choice stays in application code. Only expose options that fit the intended library.
- Use one control per preference in the relevant Settings page. Connect the control and public API to the same setter. Verify the effect immediately and check that the control follows presets, reset, a programmatic change and a profile loaded before or after opening Settings.
- Test with the feature enabled, disabled and unavailable. Hide or explain conditional controls, reclaim unused space, and check narrow windows and long text. Confirm that restoring a profile does not trigger an action.
- Save durable choices once. Keep button presses, focus, search text, open menus and temporary responsive changes local. Verify defaults with older profiles. Update the example, documentation, regression tests and benchmark for the paths changed.

### Update examples and documentation

Add or revise a runnable `Examples/*.client.luau` script for each feature. Register new files in `Project.json` under `inputs`. Update the [examples index](../Examples/README.md), [component API](../Documentation/Components.md) and affected demo, setup and release notes. Show the inherited default, a change and the expected result after reloading or clearing temporary state. Explain options, callback timing, saved fields and compatibility. Rebuild with `node build.mjs --examples`, run the updated example in Studio and check that it ships in the final package.

### Save and load meaningful state

Classify each new field before implementing it. Save choices a player expects to find on return, such as a committed value, keybind, layout preference or user-defined order. Respect existing profile options and `save = false`. Use one stable key per value and keep that key independent of translated captions and row positions. Validate restored values and provide a safe default for missing fields in older profiles.

Keep hover, focus, open menus, search filters, in-progress drags, draft values and animations temporary. Never replay command buttons during load. For a layout picker, save the resulting layout and edits. Leave the open picker and its highlight out of the profile.

Exercise a nondefault value, save, change it again and load. Check the displayed value, underlying state and callback count. Repeat after export and import into a fresh window and after autoload. Cover unopened pages, missing fields, rejected values and write failures. Inspect the export for temporary data. If the feature has no persistent state, record why and test that an unrelated profile still restores correctly.

### Optimize and verify behavior

Run the same named workload before and after optimization with the same device, viewport, scale, control count and warm-up. For a new interaction, measure the first working implementation before tuning. Also check the previous release's shared paths for regressions.

Use profiling to find the expensive work. For example, reuse a bounded set of rows for long lists, update only affected controls, avoid repeated layout passes and disconnect listeners on teardown. Optimize the measured path and repeat the workload. Record median and p95 time, sample count and instance counts. Check repeated open, close and remount cycles for growth. Rerun interaction and profile tests after changes. If a proposed optimization has no measurable benefit, keep the simpler implementation and record the result.

### Layout and theme switching

For live appearance changes, follow the [rapid switch and first return check](Motion.md#check-rapid-switches-and-first-return). Use two supported presets, two theme colors or two responsive sizes. Skip unsupported changes. If there is only one page, test interruption on that page and mark the return check inapplicable.

Add a [feature benchmark](#benchmark-a-feature) using the real setter. Prepare a different starting value outside the timed call. Verify the final style, saved values and callback count after the switch. Capture the first return and frame intervals separately in Studio. Record [results](Results.md#layout-and-theme-switching) for the actual window.

### Hide and show timing

For a window with visibility controls, import [StudioVisibility](StudioVisibility.luau) as a test ModuleScript and run it from a Play client with a disposable, visible window and isolated profile storage. Wait for the page to settle. Run `require(storage.StudioVisibility)(window, 3)` for three hide and show cycles per style. For a project with fewer styles, pass the supported names as the third argument, such as `{"Fade", "Instant"}`. Adapt the test if the project changed the visibility API. Keep it outside production models.

Repeat on the first page after visiting every page, then on the busiest scrolling page. Follow the [animation optimization guide](Motion.md#optimize-hide-and-show-animations). Compare `cpu` (synchronous call) and `frame` (client frame interval) in milliseconds. Verify rapid reversals, style changes, reduced motion, resizing and cleanup. Confirm the window reopens where it was dragged and no detached panels are clipped. Record results and any untested cases in [the report](Results.md#performance).

### Benchmark a feature

The fixture can return a `features` array alongside `navigate`, `change` and `verify`. Each entry needs a unique name, a timed `run(i)` and an untimed `verify(i)` assertion. An optional `setup(i)` runs before each sample. Iteration zero is warm-up. For example, a fixture with a slider and a checkbox on the active page can include this entry.

```luau
features = {{
    name = "Combined filter",
    setup = function() window:clearPageFilter() end,
    run = function() window:filterPage("", {"Checkbox", "Slider"}) end,
    verify = function()
        assert(checkbox.root.Visible and slider.root.Visible and not otherRow.root.Visible)
        window:clearPageFilter()
    end,
}},
```

Use the project's real handles. The returned `timings["feature/Combined filter"]` includes raw samples, median and p95 in milliseconds. Measure asynchronous completion separately.

## Visual consistency

Check section headings against the actual card radius. Look for square corners outside the card, clipped accent bars, duplicated selection marks and inconsistent typography. Review every interactive state on the chosen surface. Verify contrast at the edges of scrollers and the first and last rows. Compare the layout at the target size before and after profile restoration. Include a measurement for any new glow or shadow update and check repeated toggles for retained instances.

## Extend the coverage

Before implementation, follow the [Creator Hub review](../Documentation/RobloxUI.md#before-designing-or-editing-a-ui). Record the specific pages you opened, design decisions and Studio evidence in [Results](Results.md). Identify at least one interaction specific to the new design and test it beyond these examples. Document any new failure mode and add a regression that would have caught it.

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

Run the [full alignment review](../AGENTS.md#review-the-design-and-spacing-in-studio) on every shipped page and new feature. Compare rendered bounds, stroke endpoints and hit targets at normal, narrow and fractional sizes. Record mismatches and regression tests.

### Inspect UI backgrounds and open controls

Build only the layouts shown in the reference or explicitly requested. A single layout is a complete project. Keep responsive resizing, alternate tab states and color themes within that layout. Omit unrelated presets, layout selectors and comparison pages.

Ignore external backdrops by default. Leave the Roblox world visible around the interface. Exclude desktop wallpaper, taskbars, video frames, scenery and recording overlays. Reproduce the UI's own backgrounds, including floating panels and popup surfaces. Add a full-screen backdrop only when the user explicitly requests one.

Compare the window, page, section, field and popup fills at matched sizes. Check gradients, opacity, inner and outer borders, shadows, spacing and the selected tab's join with the page. Open dropdown lists and nested color pickers. Compare hovered and selected rows, field width, arrow, swatches, slider positions and dismissal behavior. Test on a narrow window and near a viewport edge. Record the observed states, inferred details and retest results.

Inspect the first and last controls on every page. Divide rendered measurements by the active scale to compare logical pixels. Give each border one owner and allow room for rounded corners, shadows and strokes. Check empty lists, theme changes, text size and hidden regions. Hidden controls should release their space. Fix shared calculations at the source and record the viewport, scale and retest. Mark unverified states explicitly.

### Review navigation as a group

**Horizontal groups adapt to available space.** With `autoExpandGroups` enabled, show the individual pages of every group when the complete row fits. Measure their labels at the current font and scale. Account for icons, the dot and its gap, button padding, gaps and the grip. When space runs out, show the group menus again. Test both custom groups and Settings → Appearance. Preserve the selected page, close obsolete menus and recheck after resizing or changing fonts. Keep vertical groups collapsible and respect an explicit Dropdown style.

- Anchor selection marks to rendered text. Keep a leading dot beside the label or icon and reserve its space on inactive rows. Compare a plain tab with a dropdown at several widths and scales. Change fonts, switch quickly and reload the profile. Verify that one mark remains visible and the text stays in place.
- Keep each icon with its label. Center the pair within the button. Set the icon gap separately from the gap between buttons and the holder padding. Check short and long names, text-only items, selected states, chevrons and stretched rows after changing the font or scale.
- Use the same font family, weight, size and baseline for a plain subtab and a dropdown trigger at the same level. Compare **General** and **Appearance** after rendering. Reserve width for the arrow. Keep the smaller category style for static headings.
- Match motion from a supplied reference. For missing transitions, start with **Adaptive**. Use **Glide** along a horizontal strip and **Lift** for a vertical list. Keep navigation stationary. Use Fade when it suits the design. Test forward, backward and interrupted transitions, reduced motion and profile restore.
- Offer a dock lock when placement is configurable. Verify both grips disappear, both placement controls are disabled and switching pages, dragging the window and resizing still work. Restore the saved placement and lock together. Respect author-pinned layouts.

## Verify window dragging in every layout

When a toolbar sits above the first section, check the gap between the divider and the top of the cards. Use the page padding as a guide. Use the reference gap for a recreation. For the default design allow 8–16 logical pixels on direct pages and pages with inline subtabs. Give a separate subtab row its own margins. Check the divider on and off, the hidden toolbar, narrow windows, filter results and a restored profile. Avoid doubled lines where a stroke meets a divider. Record measurements in the project report. The full sweep uses `report.windowDrag.toolbarGaps`.

When mobile support is included, test [mobile dragging and resizing](#mobile-dragging-and-resizing) for every layout. Skip both mobile sections for desktop-only projects.

1. List each layout and header arrangement the project actually exposes. A project with one reference layout needs one entry. Reserve the complete `Library.layouts` and `Library.layoutPresets` sweep for the full catalog.
2. For a focused build, return a `verifyWindowDrag(module, includeMobile)` function from its benchmark builder. Exercise the shipped window handlers and return a report with results keyed by name under `byCustom`, `byLayout` or `byPreset`. Without this function the runner uses the full catalog sweep below. Compare the names in `report.windowDrag.byLayout`, `byPreset` and `byCustom` with your inventory. Check that each entry records a start surface, movement by the requested distance, release and any available fallback grip. Record any missing name as unverified.
3. Use a pointer in Studio on **each** layout. Start away from viewport edges. Drag the visible title and any supported drag areas. Test title relocation, hidden bars and fallback grips only when the application provides them. Confirm movement on both axes and verify that releasing stops the window. Test touch on supported devices.
4. Try search, filter, configuration buttons, subtab selectors, dock grips, sliders and resizing. Each action must leave the window position unchanged. Repeat after switching layouts, changing scale, enabling smooth dragging and loading a saved position. Include compact screens and tabs without subtabs.
5. Record the layout name, input, drag surface, expected and actual movement, and any failure or untested state. Fix failures and repeat the affected case and the complete sweep before delivery. The automated test invokes registered handlers. Only a pointer test can confirm that visible controls actually receive input through overlapping UI.

The [Studio runner](StudioCheck.luau) calls the project’s `verifyWindowDrag` when supplied. Only the full catalog sweep uses a fourth argument with extra layouts. Record both automated and pointer results in [Results](Results.md#window-dragging-by-layout).

For that full sweep, supply a named entry in `projectLayouts` for each application-specific case. A registered name must already exist on the tested ModuleScript. An inline policy can use a base layout. The optional `header` field applies the project's title, navigation and visibility choices. The runner cannot discover layouts stored in application scripts.

If the title can move into the tab holder, drag the top edge in each supported header state. Keep the title inside the primary tab rail. Check narrow left and right rails with long text and a separate subtab list. The title must leave the subtab holder clear and restore its normal font when more space is available.

### Mobile dragging and resizing

1. Match the names in `report.windowDrag.byLayout`, `byPreset` and `byCustom` to the delivery inventory. Each entry includes `mobile.phoneLandscape`, `phonePortrait`, `tabletLandscape` and `tabletPortrait`. Expect `report.windowDrag.mobile.cases` to equal four times the total number of layouts, presets and project cases. Check `restored` and `scaled` on that mobile report. These deterministic checks drive handlers at fixed safe-area sizes. They cannot prove that a finger reaches the visible target.
2. In Studio Play, select a phone and a tablet in the Device Simulator. Run every layout in portrait and landscape. Record the model, orientation, actual safe area, scale and input source. Confirm `InputObject.UserInputType == Enum.UserInputType.Touch` at gesture start. A resized desktop window alone cannot verify touch. Document any orientation the application locks.
3. Drag the title and release. Hide the top bar and drag the bottom center grip. Confirm motion on each axis with available space. Drag the lower-right resize handle inward, then outward. Verify the top left stays fixed, size follows the finger within limits, both gestures stop on release and controls remain reachable. At a minimum size, try the axis with room to shrink. Try a second finger, cancellation, a slider and scrolling. Check again after switching layouts and adjusting UI scale.
4. Save a moved and resized profile. Rotate, reload and rotate back. Confirm that constrained dimensions return on small screens, the larger window retains its preferred size on the constrained axis and the window remains inside the safe area. Reset and load an older profile without compact dimensions.
5. Record position and size changes by layout and orientation. Separate handler checks, simulator touch events and physical device tests. Record failures and missing coverage, fix the cause and repeat the affected cases and the full sweep. Keep physical hardware marked unverified until tested.

### Mobile control test

The full benchmark also checks eight controls at all four sizes in `report.mobileControls.views`. These are programmatic tests. Open a fresh live test window in Studio Play for each device and orientation. Use an isolated client with other test windows closed.

```luau
local rs = game:GetService("ReplicatedStorage")
local session = require(rs.StudioCheck)(rs.__NAME__, "Mobile")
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
local report = require(rs.StudioCheck)(rs.__NAME__, nil, 10, projectLayouts)
print(report.windowDrag.layouts, report.windowDrag.presets, report.windowDrag.custom)
```

## Run the Studio check

Import the library in ReplicatedStorage. In a disposable place, copy `Tests/StudioCheck.luau` into a ModuleScript named `StudioCheck` beside the library. Run this from the client command bar during Play.

```luau
local rs = game:GetService("ReplicatedStorage")
local report = require(rs.StudioCheck)(rs.__NAME__, nil, 10)
```

The default fixture uses two pages, 24 labels, and a saved palette value so it works with focused selections. The runner excludes one warm-up per timed operation and reports synchronous call times in milliseconds. It checks actual changes, JSON round trips, invalid input, remount, autoload, deletion and cleanup. Run with the ordinary demo disabled.

For a project benchmark pass a builder instead of `nil`. It receives a fresh window before mount. Declare representative pages and controls. Return a table with `navigate(iteration)`, `change()` and `verify()` functions. Optionally set nondefault values in `prepare()` before saving. The verifier must assert the intended saved state even on a second window. The runner checks that it fails after mutation. Add tests for project-specific workflows. Keep visual comparisons and device tests separate from these timings.

## Window defaults

Create a fresh window with no demo overrides. Record its preferred dimensions, fitted bounds, scale and visible shadow. Compare against the project design. Test a width-only and a height-only override. Check layout reset separately from effect reset. Save a different size and shadow, change them, then load the profile in a fresh window. Confirm the saved settings return and another new window still uses the project defaults.

## Classic and generated libraries

- In the Studio benchmark, inspect `windowDrag.themes` for the number of distinct palette choices, random sample count, mean time in microseconds and profile restoration. Test Light and Midnight for readable buttons and toggle states. Reload a style whose underlying palette is outside the visible list.
- Verify the standalone library handbook and AI guide. Open a fresh source ZIP and follow its installation and build steps. Check the supplied controls against both the API and the runnable examples. Include measured results and limitations in the project report.

## Matched frames and automated input

Follow [visual verification](VisualFidelity.md). Run `node Tests/compare.test.mjs`, then compare matching PNG frames with `node Tests/compare.mjs reference.png studio.png Tests/ReferenceSpec.json review`. Store outputs with the test evidence and document masks. Use StudioControlInput and StudioEditing as test-only ModuleScripts in a disposable Studio client. Pass the project ModuleScript to each. Inspect failures and run the relevant cases after a redesign. Use a case map for deliberately omitted components. Require an automated interaction for every control you ship. Test save and restore in a fresh window.

### Main example and saved layout

Check the path to every requested feature in the delivered example. Exercise the actual controls, gestures, reversal and reset. If cards move, test same-column and cross-column drops, floating, return and locks. Save while a previously moved page is unloaded. Reopen the profile in a fresh window and check stable positions and values. If a graph drives a chart, compare the changed points and sampled output after replotting. Separate transient actions from persistent preferences.

## Custom views and animated colors

Run `require(storage.StudioRenderers)(module)` on a disposable Play client. Use StudioControlInput with Renderer and ColorMotion to exercise mouse and touch. Record profile bytes, playback samples and cleanup. Repeat the comparison on a shared grid when the viewport differs from the saved image, then review raw dimensions and edge detail.

## Run the display checks

Run `require(StudioFidelity)(libraryModule)` on the Play client. Check the actual scales, maximum edge error, text fit, Pixel availability, Unicode fallback, watermark constraints and interruption results. Test a narrow viewport and the largest supported font as a separate visual pass. In the full catalog test both tabbed pickers and four section selectors. Exercise the options menu on each keybind design, the two compact dropdowns, numeric alpha and eight-digit hex input. Save while a secondary tab is selected and a shortcut is hidden, then load into a fresh window. Confirm the main example still works after evicting and rebuilding motion pages.

Run `node motion.test.mjs` in the folder containing the tools. Follow [Visual fidelity](VisualFidelity.md) for captured motion and typography comparisons. The source and generated projects must both pass their available interaction cases. Omit cases for unavailable design IDs in a focused build and explicitly check the chosen default.
