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

Review the rendered interface before delivery, including every page and its first and last visible controls. A successful build cannot verify layout. For a reference project, place a Studio capture beside the chosen design at the same scale. For an original project, compare against the selected visual direction.

1. **Measure the gaps.** Check the top bar, title, tab and subtab holders, filter, page edges, columns, cards, rows and popup interiors. Compare left and right insets and vertical spacing. Measure adjacent edges with `AbsolutePosition` and `AbsoluteSize`, then divide by the active scale when comparing logical pixels. A stroke or shadow needs visible clearance.
2. **Inspect alignment and borders.** Align the edges of headers, tabs, form fields, action buttons and section columns. Look for doubled separators, stray lines, square rules across round corners, clipped shadows, crowded headings and uneven text baselines. Use one owner for each shared border or gap.
3. **Exercise changing states.** Check standard and narrow widths, small and large text, different themes, open popups, long labels, empty lists and a fully scrolled page. Toggle the top bar, dividers, filter and sidebar. Switch between direct pages and pages with subtabs, then restore a profile. Hidden elements should release their space.
4. **Fix and verify.** Correct the shared layout calculation when multiple pages have the same fault. Repeat the failing steps and check adjacent layouts for regressions. Record viewport, scale, expected and measured gaps, changes and retest results. Mark missing visual checks as unverified.

### Review navigation as a group

**Horizontal groups adapt to available space.** With `autoExpandGroups` enabled, show the individual pages of every group when the complete row fits. Measure their labels at the current font and scale. Account for icons, the dot and its gap, button padding, gaps and the grip. When space runs out, show the group menus again. Test both custom groups and Settings → Appearance. Preserve the selected page, close obsolete menus and recheck after resizing or changing fonts. Keep vertical groups collapsible and respect an explicit Dropdown style.

- Anchor selection marks to rendered text. Keep a leading dot beside the label or icon and reserve its space on inactive rows. Compare a plain tab with a dropdown at several widths and scales. Change fonts, switch quickly and reload the profile. Verify that one mark remains visible and the text stays in place.
- Keep each icon with its label. Center the pair within the button. Set the icon gap separately from the gap between buttons and the holder padding. Check short and long names, text-only items, selected states, chevrons and stretched rows after changing the font or scale.
- Use the same font family, weight, size and baseline for a plain subtab and a dropdown trigger at the same level. Compare **General** and **Appearance** after rendering. Reserve width for the arrow. Keep the smaller category style for static headings.
- Match motion from a supplied reference. For missing transitions, start with **Adaptive**. Use **Glide** along a horizontal strip and **Lift** for a vertical list. Keep navigation stationary. Use Fade when it suits the design. Test forward, backward and interrupted transitions, reduced motion and profile restore.
- Offer a dock lock when placement is configurable. Verify both grips disappear, both placement controls are disabled and switching pages, dragging the window and resizing still work. Restore the saved placement and lock together. Respect author-pinned layouts.

## Verify window dragging in every layout

When a toolbar sits above the first section, check the gap between the divider and the top of the cards. Use the page padding as a guide. Keep 8–16 logical pixels clear on direct pages and pages with inline subtabs. Give a separate subtab row its own margins. Check the divider on and off, the hidden toolbar, narrow windows, filter results and a restored profile. Avoid doubled lines where a stroke meets a divider. Review `report.windowDrag.toolbarGaps` for the measured values.

When mobile support is included, test [mobile dragging and resizing](#mobile-dragging-and-resizing) for every layout. Skip both mobile sections for desktop-only projects.

1. List every mode in `Library.layouts` and every preset in `Library.layoutPresets` separately. Add every registered or inline layout and any custom header arrangement used by the application. Keep the lists current when adding or removing layouts. A single default appearance still needs a drag test.
2. Run the automated sweep below. Compare the names in `report.windowDrag.byLayout`, `byPreset` and `byCustom` with your inventory. Check that each entry records a start surface, movement by the requested distance, release and a working compact grip. Record any missing name as unverified.
3. Use a pointer in Studio on **each** layout. Start away from viewport edges. Drag the window title in the top bar, move it to the tab holder and repeat with the top bar visible. Check the page title and empty toolbar space where available. Hide the top bar and test the bottom center grip. Confirm movement on both axes and verify that releasing stops the window. Test touch on supported devices.
4. Try search, filter, configuration buttons, subtab selectors, dock grips, sliders and resizing. Each action must leave the window position unchanged. Repeat after switching layouts, changing scale, enabling smooth dragging and loading a saved position. Include compact screens and tabs without subtabs.
5. Record the layout name, input, drag surface, expected and actual movement, and any failure or untested state. Fix failures and repeat the affected case and the complete sweep before delivery. The automated test invokes registered handlers. Only a pointer test can confirm that visible controls actually receive input through overlapping UI.

The [Studio runner](StudioCheck.luau) includes this check automatically. Pass a fourth argument with your project layouts. Record both automated and pointer results in [Results](Results.md#window-dragging-by-layout).

Supply a named entry in `projectLayouts` for each application-specific case. A registered name must already exist on the tested ModuleScript. An inline policy can use a base layout. The optional `header` field applies the project's title, navigation and visibility choices. The runner cannot discover layouts stored in application scripts.

With the title in the tab holder, drag an empty area along the top with the top bar shown and hidden. Keep the title inside the primary tab rail. Check narrow left and right rails with long text and a separate subtab list. The title must leave the subtab holder clear and restore its normal font when more space is available.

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

- In the Studio benchmark, inspect `windowDrag.themes` for the number of distinct palette choices, random sample count, mean time in microseconds and profile restoration. Test Light and Dark for readable buttons and toggle states. Reload a style whose underlying palette is outside the visible list.
- Verify the standalone library handbook and AI guide. Open a fresh source ZIP and follow its installation and build steps. Check the supplied controls against both the API and the runnable examples. Include measured results and limitations in the project report.
