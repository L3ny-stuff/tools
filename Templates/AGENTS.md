# Developing __NAME__

## Original designs without a reference

A request for a random library leaves more room for interpretation. Without a reference, predicting the user's preferred style and judging visual fidelity is harder. A screenshot or even a short description can make the result more predictable. References are optional.

### Research an original direction

When someone asks for a random UI library or gives no design reference, tell them before starting that you will search Dribbble for dashboards and admin panels. Do this before choosing a concept, naming the project or generating code. Respect any supplied reference, purpose, source preference or request to skip browsing.

> I’ll look through dashboards and admin panels on Dribbble, choose a visual reference and show you which details I’m using for the library.

1. **Start with Dribbble.** Search both [dashboards](https://dribbble.com/search/dashboard) and [admin panels](https://dribbble.com/search/admin-panel). Try [settings pages](https://dribbble.com/search/settings-page), [UI kits](https://dribbble.com/search/ui-kit), SaaS workspaces, control panels and design systems for additional states. Add the user's requirements to the searches. For an open brief, favor a reusable interface with navigation, sections, forms and controls. Keep domain-specific demos optional.
2. **Inspect the actual designs.** Open individual shots and examine the visuals at a readable size. Compare a few candidates for navigation, grouping, type hierarchy, spacing and visible controls. Search snippets, tags and titles alone cannot establish the design. Prioritize layouts that can support the requested pages and real Roblox input.
3. **Choose one primary Dribbble shot.** Share a direct link to the shot and briefly describe what will carry over before building. Map at least one layout detail and one control detail to the project. For example, a narrow icon rail with a secondary text column can become tabs and subtabs, and compact labeled fields can become inline dropdowns. Use the selected visual as the reference throughout implementation. Preserve the user's scope and use original assets.
4. **Fill specific gaps.** Consult [Behance](https://www.behance.net/), [shadcn/ui dashboards](https://ui.shadcn.com/blocks/dashboard), [Tabler](https://docs.tabler.io/ui) and Roblox UI libraries for missing controls and interactions. Verify Roblox behavior in Creator Hub. Distinguish visible details from inferred motion, focus, loading and error states.
5. **Check the result against the selected shot.** Compare a representative Studio capture with the reference at normal and narrow widths. Check navigation proportions, section spacing, type, control alignment, selected states and contrast. Correct unintended differences and retest. Record direct links, observations, deliberate changes and remaining differences in the release report. Follow the full review and benchmark checklist.

If Dribbble images are inaccessible, disclose the limitation and use a viewable alternative such as Behance or a working dashboard. If browsing is unavailable or excluded, use local examples and say which design decisions you inferred. Never claim to have seen a design from its description alone.

## Visual review for every project

### Redesign each element to match the reference

For a close recreation, fully redesign each element to match the reference. Use a built-in variant unchanged only when it matches every observed state. If any visible difference remains, change the renderer or build a completely new design. A close resemblance alone does not pass review.

1. **Inventory the parts.** Work through every requested page, container, control and overlay. For each distinct design, collect the source frame and interaction for each visible state. Include labels, icons, separators, borders, handles and nested controls. Respect explicit omissions and changes.
2. **Build from the observed design.** Match the structure, dimensions, typography, spacing, surfaces, artwork and motion. A different structure may require replacing the entire view, including the arrangement of Roblox UI objects. Reuse compatible input handling, validation, callbacks and profile IDs. If the behavior also differs, implement it in a reusable component with a public API, editable source, an example and tests. Make the finished design the library default for that control.
3. **Review the entire interaction.** For a dropdown, verify the field, arrow, open list, row treatment, selection, scrolling and dismissal. For a color picker, verify the swatch, popup layout, editor tabs, color area, hue and opacity controls, values and nested menus. Apply the same review to every other element, including hover, press, focus, disabled states and transitions where shown.
4. **Compare and correct.** Capture each state in Studio at the same scale as the source. Fix visible mismatches, repeat the interaction and capture it again. A palette change alone cannot resolve differences in shape or behavior. Record each remaining limitation and mark unseen details as inferred. Claim a match only for states the comparison supports.

For inspiration requests, apply this process to the details the user wants to preserve. Use the agreed creative direction for the rest.

### Inspect UI backgrounds and open controls

Build only the layouts shown in the reference or explicitly requested. A single layout is a complete project. Keep responsive resizing, alternate tab states and color themes within that layout. Omit unrelated presets, layout selectors and comparison pages.

Ignore external backdrops by default. Leave the Roblox world visible around the interface. Exclude desktop wallpaper, taskbars, video frames, scenery and recording overlays. Reproduce the UI's own backgrounds, including floating panels and popup surfaces. Add a full-screen backdrop only when the user explicitly requests one.

Use matching timestamps and equivalent window sizes. Capture the same states in Studio before signing off.

- **Backgrounds.** Compare the window frame, title and footer, navigation strip, page, sections, fields and open menus separately. Sample clear interior pixels and edges across several frames. Check fill, transparency, gradients, inset highlights, borders, corner treatment, shadows and the gaps between layers. Verify transparency against a changing scene.
- **Tabs.** Check idle, hover and selected states. Compare label weight, spacing, accent placement and the edge where the selected tab meets the page. Look for doubled borders or an unwanted line across that join.
- **Dropdowns.** Check the closed field and expanded list. Compare their widths, gap, arrow direction, row height, text inset, selection color, hover fill and any checkmarks. Test long labels, multi-select, scrolling, dismissal and flipping near screen edges when applicable.
- **Color pickers.** Open the swatch and each visible editor tab. Compare the saturation and value area, hue rail, opacity track, cursor, value field, nested menus and animation endpoints. Edit a value, reopen the picker and check profile restoration. Preserve the parent menu when dismissing a nested editor.

Record the reference timestamp, Studio observation and any remaining difference. Mark unshown states as inferred and retest adjusted controls at normal and narrow widths.

### Review the design and spacing in Studio

Check alignment for every visible element. Match tab edges to divider lines, including the first and last tab. Inspect all text baselines, icons, control centers, panel edges, gutters and open popups in Studio before and after interaction, resizing and scaling.

1. Identify the shared edges, centerlines, baselines and gaps in the reference. Compare against a Studio capture at the same size. Use rendered `AbsolutePosition`, `AbsoluteSize` and `TextBounds` alongside a close visual inspection. Include the visible extent of strokes, insets and clipping. A correct frame size can still leave a one-pixel offset.
2. **Tabs and divider lines.** Follow the line from the first tab to the last, across gaps, around the active tab and down both page edges. Align each endpoint with its adjoining border. Check that selection marks follow their labels or tab bounds as designed. Reject stray pixels, gaps, overhangs, doubled strokes and a line crossing an intentionally open selected tab. Repeat for subtabs, grouped controls and tabs inside popups.
3. **Containers and text.** Check title bars, toolbars, search fields, columns, cards, section headings, separators, footers, scrollbars and resize grips. Verify matching insets and gutters. Align text with its intended column and compare icon centers, text baselines, label spacing, wrapping and truncation. Preserve intentional differences in height or indentation.
4. **Controls and overlays.** Check every row type present, including buttons, toggles, checkboxes, slider tracks, handles, values, shortcuts, text inputs and arrows. Line dropdown lists up with their fields. Verify swatches, color tracks, values, popups, tooltips and notifications against their anchors and viewport edges. Check hit targets as well as painted bounds.
5. Test idle, hover, focus, press, selection, disabled and open states where available. Move the pointer away and let animations settle. Repeat with long labels, scrolling, narrow and wide windows, fractional scale and restored profiles. Check for shifts after reflow. For repeated geometry, add assertions for the intended joins, gaps and centers to the project benchmark. Record the measured difference, fix and retest in the report.

Inspect the first and last controls on every page. Divide rendered measurements by the active scale to compare logical pixels. Give each border one owner and allow room for rounded corners, shadows and strokes. Check empty lists, theme changes, text size and hidden regions. Hidden controls should release their space. Fix shared calculations at the source and record the viewport, scale and retest. Mark unverified states explicitly.

### Review navigation as a group

**Horizontal groups adapt to available space.** With `autoExpandGroups` enabled, show the individual pages of every group when the complete row fits. Measure their labels at the current font and scale. Account for icons, the dot and its gap, button padding, gaps and the grip. When space runs out, show the group menus again. Test both custom groups and Settings → Appearance. Preserve the selected page, close obsolete menus and recheck after resizing or changing fonts. Keep vertical groups collapsible and respect an explicit Dropdown style.

- Anchor selection marks to rendered text. Keep a leading dot beside the label or icon and reserve its space on inactive rows. Compare a plain tab with a dropdown at several widths and scales. Change fonts, switch quickly and reload the profile. Verify that one mark remains visible and the text stays in place.
- Keep each icon with its label. Center the pair within the button. Set the icon gap separately from the gap between buttons and the holder padding. Check short and long names, text-only items, selected states, chevrons and stretched rows after changing the font or scale.
- Use the same font family, weight, size and baseline for a plain subtab and a dropdown trigger at the same level. Compare **General** and **Appearance** after rendering. Reserve width for the arrow. Keep the smaller category style for static headings.
- Match motion from a supplied reference. For missing transitions, start with **Adaptive**. Use **Glide** along a horizontal strip and **Lift** for a vertical list. Keep navigation stationary. Use Fade when it suits the design. Test forward, backward and interrupted transitions, reduced motion and profile restore.
- Offer a dock lock when placement is configurable. Verify both grips disappear, both placement controls are disabled and switching pages, dragging the window and resizing still work. Restore the saved placement and lock together. Respect author-pinned layouts.

### Check toolbar spacing

When a toolbar sits above the first section, check the gap between the divider and the top of the cards. Use the page padding as a guide. Keep 8–16 logical pixels clear on direct pages and pages with inline subtabs. Give a separate subtab row its own margins. Check the divider on and off, the hidden toolbar, narrow windows, filter results and a restored profile. Avoid doubled lines where a stroke meets a divider.

## Refine the first version

When a user asks for a reference recreation, tell them once at the start that the first version may need refinement. Invite them to point out priorities with a timestamp or an annotated screenshot and to share an extra reference for unclear details. Keep these suggestions optional and continue with the available material. Check and correct visible differences yourself before delivery.

> “At 0:57, the dropdown lines up with the field above it. Mine is wider. Match that width and use the second screenshot for the selected row. Keep the current colors.”

Rebuild and retest the changed behavior, including saved preferences.

## Use a design reference

Make it easy to use screenshots, sketches, videos, links or an existing interface as inspiration or for a close recreation. Accept the reference and a short brief. Do not require the user to measure dimensions or know component names. For inspiration, borrow the requested design cues and adapt them to the project. For a close recreation, measure and reproduce the visible design, interaction states and motion as faithfully as practical. Respect requested time ranges, omissions and source priorities. Infer missing details consistently, then verify the result in Studio.

**Component review** __REVIEW_SCOPE__

**Theme presets** __THEMES_SCOPE__

**Settings tab** __SETTINGS_SCOPE__

**Profiles tab** __PROFILES_SCOPE__

## Required review for every library

Include an [in-depth review and project benchmark](Tests/README.md#in-depth-review-for-every-new-library) in every new library task. Run the real application and a dense workload, inspect Studio Output for bugs and errors, exercise normal and failure paths, test saved state across a fresh mount and repeat after fixes. Update the examples, benchmark and report as the design evolves. List verified results, unresolved differences and untested cases before handoff.

## Confirm navigation before generation

Read the brief and inspect the reference first. Resolve Settings, Profiles and mobile support independently. Ask only the unanswered questions together. Respect explicit choices and record them in the project. A reference that shows a dedicated Profiles page already answers that question. Include it automatically with `--profiles` unless the user excluded it. A toolbar, save icon, profile dropdown or account footer alone leaves that choice open.

- **Would you like a Settings tab for appearance, window behavior and shortcuts?** Pass `--settings` or `--no-settings`. Match the design and expose the relevant palette, backgrounds, typography, motion, spacing, layout and input preferences. Check live previews, reset and profile restore. Keep one editor per setting.
- **Would you like a separate Profiles tab for saving and loading configurations?** Pass `--profiles` or `--no-profiles`. When included, create one Profiles page before mounting. Verify create, overwrite, load, rename, delete, startup and error handling. When excluded, retain the save API and any requested menu. Remove links to absent pages.
- **Would you like a Components tab to review all the control styles together and decide what to keep or redesign?** Use `--components` or `--no-components`. When enabled, show each shipped element in context with the project's actual visual settings, sizes and animations. Include primary, alternate and nested states as appropriate. Keep the review separate from the opening page, isolate sample values from real profiles and let the user decide what to keep or redesign. Show only the styles used by this project. Add missing custom elements to the generated review.
- **Would you like 10 color themes, including the original design as the default?** Ask only for projects with Settings. Always include a **Theme** editor in Settings with live color changes, contrast checks, reset and profile restoration. With `--themes`, provide ten cohesive palettes including the reference default. With `--no-themes`, keep manual editing and reset. Changing colors must preserve layout, type and navigation.

If no answer is available, keep that choice pending. For a supplied library, preserve the existing choices when making unrelated changes.

## Complete partial references

Reuse Leny controllers where their behavior fits. Design unseen or obscured parts from nearby elements and interactions. Keep inferred details consistent with the finished design. Record measured and inferred choices separately. Use the [element coverage guide](Tests/Motion.md#complete-missing-elements-and-states) and test every shipped interaction.

## Review animations against the reference

**Use Leny motion first for missing states.** Match any animation the reference actually shows, including deliberate instant responses. When motion is missing, try the corresponding Leny control’s default animation in the finished design. Reuse the closest existing Leny animation and tune its duration, easing or travel to fit the neighboring controls. Create a custom effect only if none fits. Record the source of each choice and verify it at normal speed, on interruption and with reduced motion.

Take time to review the complete requested video. A quick scan or a few keyframes cannot establish fidelity. Start with a timeline of every screen, layout, popup and transition, then revisit each interaction at higher temporal resolution. Recheck the beginning and end, cursor paths, intermediate and settled positions, repeated actions and reverse transitions. Compare actual measurements and normal-speed playback before declaring a match. State any gaps in the footage or review.

Choose a consistent tempo by watching related controls in the reference. Use small, purposeful changes in emphasis. Coordinate the thumb, track, icon and text so they feel like a single action. Try at least two timings for a new motion pattern at normal speed. Keep the one that feels immediate, settles cleanly and lets the next interaction begin without a wait. Reverse from the current visual state. Avoid bounce on routine actions, large travel, flashing surfaces, delayed input and unrelated movement. Keep decorative animation away from reading and editing. Check the completed sequence in context, including close, cancel, rapid repetition and reduced motion.

Follow the [window animation guide](Tests/Motion.md#optimize-hide-and-show-animations). Keep inactive pages outside the moving window. Run the [visibility benchmark](Tests/README.md#hide-and-show-timing) before and after visiting every page.

For live appearance changes, [optimize layout and theme switching](Tests/Motion.md#optimize-layout-and-theme-switching) and [check rapid switches and the first return](Tests/README.md#layout-and-theme-switching). Keep the same controls and connections. Test only the choices this project exposes.

Use the [motion review](Tests/Motion.md). Inspect each transition in both directions, compare intermediate frames and timings in Studio, and test interruption and reduced motion. Add subtle matching animations for states the reference omits. Record inferred choices separately from measured behavior. Preserve intentionally instant changes.

## Plan for mobile before building

**Mobile scope** __MOBILE_SCOPE__

When someone asks for a new library, including one based on a reference, check the brief for a device decision. If it is missing, ask once before choosing a layout or generating the project.

> Would you like me to add and test mobile compatibility for phones and tablets?

Use the answer already given in the brief or conversation. Record it in the test report. While waiting, review the reference and plan shared controls. Leave mobile scope pending until the person answers.

- **Yes** — Include responsive layouts and touch support. Test the agreed devices and orientations. Use `--mobile` when generating the project.
- **No** — Use `--desktop-only`. Keep desktop interaction, resizing, profile and performance checks. Skip mobile-specific work and mark it outside scope. Retain shared input handlers.
- **Limited support** — Record the exact devices and tests requested. Adapt the mobile checklist to that scope. Distinguish requested features, simulated input and verified results.

When mobile is included, follow the [mobile design guide](Tests/RobloxUI.md#design-for-phones-and-tablets) before implementing the first page. Build a working phone layout early. Check safe areas, readable labels, touch targets, scrolling, drag and resize, popup placement and keyboard access. Test one real project page in both orientations before repeating the pattern. Keep the test harness and unused design variants out of the production UI.

## Review Roblox documentation before design work

For every new interface, reference recreation or change to a UI object, follow the [Creator Hub review](Tests/RobloxUI.md#before-designing-or-editing-a-ui) **before implementation**. Open the current Roblox documentation for the classes and properties that control the design. Use it to choose the hierarchy, sizing, typography, clipping, input and animation behavior. Record the relevant URLs, design decisions and Studio measurements in [Tests/Results.md](Tests/Results.md). Flag any unavailable sources or untested behavior.

Read the [project README](README.md), [component API](Components.md) and [available designs](Variants.md). Work in this project directory. Preserve its public API, default appearance and existing application data unless the brief calls for a change.

## Match a visual reference

Aim for a 1:1 match in appearance and interaction within the requested scope. Follow explicit changes and exclusions first.

1. Review every supplied image and the entire requested video interval, including its ending. Without a time range, cover the whole video. Revisit rapid actions at slow speed or frame by frame. Record timestamps for each distinct page, overlay, control state and transition. If any part is unavailable, describe the gap and request only what is missing.
2. Measure a clear resting frame at a known viewport. Record window bounds, column widths, baselines, padding, gaps, font sizes and weights, colors, opacity, borders, radii, shadows and icons. Distinguish scaled video pixels from UI units. Compare repeated controls across pages.
3. Trace the input and outcome for each interaction. Check hover, selection, focus, dragging, scrolling, popups, dismissal, keyboard actions and motion timing. Separate observed behavior from inferred defaults. Follow the [element review](#redesign-each-element-to-match-the-reference) for every distinct design.
4. Run the rebuilt demo in Studio. Compare screenshots in the same state at the same scale against the recorded frames. Align on the window bounds and inspect the overall layout and individual controls side by side or as an overlay. Fix visible differences, repeat the comparison and test the transitions. Record remaining differences, assumptions and untested states. Only claim an exact match when the comparison supports it.

## Review the whole design

For a new design, a close recreation or an interpretation, decide which visual features belong together before choosing controls. Compare the title, section outline, navigation, field corners, typography, selected state and elevation at the actual target size. Use the verified design as the project default. Include additional treatments only where the reference or brief requires them. Keep comparison galleries and unused alternatives in the DevKit.

A square title bar or block marker can collide with the curved edge of a rounded card. Prefer an inset label and one quiet divider on rounded surfaces. If the reference clearly shows a band, measure its inset and match the upper corners or clip it to a matching inner surface. Keep a visible reason for every extra accent. Check a plain heading, a tabbed section and a long label side by side in both narrow and wide windows.

Use glow to communicate emphasis or selection. Check that an unchecked control is easy to distinguish and that a shadow does not obscure the next row. Compare effects on and off, light and dark backgrounds, open menus, keyboard focus, fast changes of selection and the last visible row of a scroll area. Confirm that turning motion off leaves every indicator in its final state. Record the trade-offs and any visual differences in the test report.

## Verify every library before delivery

Follow [the release checklist](Tests/README.md) and run [the Studio check](Tests/StudioCheck.luau). Add a project-specific workload with nondefault values. Benchmark representative and dense pages. Test configuration changes, reload, remount, exclusions, damaged data and cleanup. Compare the same Studio views and interactions with the supplied reference. Check Output, fix failures and retest. Write measured results, remaining differences and untested cases to `Tests/Results.md`. Rebuild and verify the package after the report is included.

## Application integration

- Reuse the existing ModuleScript for changes to pages, controls and callbacks. Keep application code in a LocalScript.
- Start with `Library:createTab()` and place callbacks with their controls.
- Preserve control IDs, storage names and callback signatures. Keep profile operations outside [deferred page builders](Components.md#large-page-lists).

## Direct and deferred controls

Follow the user's preference and the existing code style. The `build` callback is optional. When no preference is given, start with [direct declarations](Components.md#creating-controls-directly). All application controls can be created this way.

- **Direct** — Call `Page:createSection(...)` and then `Section:createSlider(...)` or another control method before `Library:mount()`. For a tab without subtabs, use `Tab:createSection(...)`. Declare startup flags and global shortcuts directly.
- **Deferred** — For a large or infrequently opened page, pass `build = function(page) ... end` to [`Tab:createSubTab`](Components.md#large-page-lists). Create sections on the supplied `page`. The first visit creates the controls and subsequent visits reuse them. The initial page can open during mounting.
- **Mixed** — See [Navigation](Examples/Navigation.client.luau). Choose per page, declare each control once and mount the window once. Keep stable IDs and run profile operations outside the callback. Test loading a saved value before the first visit and editing it across repeat visits.

## Library changes

- Configure [window options](Components.md#design-settings) before editing `src/Layouts/` or `src/Views/`. Keep behavior in `src/Components/` and shared state in `src/Modules/`.
- Let each control inherit its project default. If the project includes `Selection.json`, the first ID in each populated family is the default. Use explicit overrides only for required alternatives already in the selection.
- Keep every [example](Examples/README.md) self-contained. Show the direct control declaration with a clear name and an inline callback. Keep comparisons separate in `Tests/Comparisons/` when alternatives are present. Only use retained IDs in project order. Exclude temporary comparison state from profiles.

## Verify window dragging in every layout

Before delivery, [test window dragging](Tests/README.md#verify-window-dragging-in-every-layout) in each layout the project actually exposes. A single reference layout needs only its own checks. Include the design taken from the reference. Run the automated sweep and use a real pointer in Studio on each layout. Test each available title position and the fallback grip if the project supports a hidden top bar. Confirm that controls and navigation grips keep their own input. If the title can move into the tab holder, drag the top edge in each supported header state. Keep the title inside the primary tab rail. Check narrow left and right rails with long text and a separate subtab list. The title must leave the subtab holder clear and restore its normal font when more space is available. Record results by name, fix failures and repeat the failed cases and the full sweep. Mark any untested input or layout as unverified.

When mobile is included, run [mobile drag and resize checks](Tests/README.md#mobile-dragging-and-resizing) for **every layout** on a phone and a tablet in portrait and landscape. Use the Studio Device Simulator and confirm Roblox receives `Touch`. Drag the title and the hidden-header grip, resize from the lower-right corner and verify release, safe bounds, rotation and profile restore. Record simulator, physical device and automated handler results separately. Leave untested devices unverified. Run the [mobile control test](Tests/README.md#mobile-control-test) too. Verify touch targets, input focus, nested popups, range handles, list scrolling, action counts and profile restore. Extend the fixture when adding controls.

## Check navigation and individual spacing

Distinguish the navigation layout from the visual style. Preserve the active colors, fonts and control designs when the brief calls for a layout change alone. If the top strip is hidden, check that the remaining tools still fit beside the page title, filter and subtab holder. Check movement, resizing, both sidebar identity areas and a direct page such as Profiles. Hiding unused secondary controls should keep the main navigation on the same edge. Return to a previously selected subtab and verify its design.

Use window and section spacing for repeated structure. For an individual adjustment, choose a stable element ID and set only the needed sides. Compare equal labels with different IDs, compact sizes, grouped actions, add-ons and a profile reload. Include user-facing editors only where they serve the requested workflow.

## Before releasing a new feature

Expose every new feature through the public library API. A developer must be able to use it from a fresh LocalScript without loading the demo, copying its UI tree or reading private flags. Follow the existing constructor or option pattern, return the usual control handle and document defaults, callbacks, setters and saved state where applicable. Follow [the standalone test](Tests/README.md#make-the-feature-reusable).

**Review Settings for every new or changed feature.** Decide which choices a person should be able to change while using this interface. Put each lasting preference in one appropriate Settings section, reuse its public setter and keep the displayed value synchronized with presets, code, reset and profile load. Record the Settings path and default or explain why the option belongs only in source. Keep one-time actions and temporary interaction state out of saved preferences. Test the controls themselves in Studio, including compact layouts, disabled features and older profiles.

Keep Settings scoped to this project. Only add an editor for a design choice when the brief or user workflow calls for one.

For **every feature addition or behavior change**, complete the [feature checklist](Tests/README.md#when-a-feature-changes) in the same change.

1. **Update the Examples folder and documentation.** Add or revise a runnable `Examples/*.client.luau` script, [the examples index](Examples/README.md) and [the API reference](Components.md). Show the default, how to use the feature and the expected result. Update affected demos, setup instructions and release notes. Rebuild and run the example.
2. **Implement save and load.** Give committed user preferences stable IDs or profile keys. Restore values, visible state and behavior in a fresh window. Keep temporary state and one-time actions out of profiles. Test older profiles, defaults and exclusions.
3. **Optimize the feature.** Benchmark the changed path, remove measured overhead and compare the same workload before and after. Preserve functionality, callback behavior and saved data. Compare the first visit, a repeated action and the first visit after a change. Invalidate cached search text when labels change. Apply pending colors before a hidden page appears and keep profile callbacks independent of repainting. Record the measurements and explain any remaining tradeoffs.
4. **Test and report.** Extend regression coverage, inspect Studio Output, fix bugs and rerun the affected tests. Record the results in [Tests/Results.md](Tests/Results.md) and identify unverified cases.

## Match the whole interaction

For a reference, review every supplied image and the entire requested video interval at native scale. Record open, closed, selected and disabled states and the transitions between them. Compare the picker trigger, open editor, popup menu, block order and motion separately. Use the smallest set of designs that matches the reference. Make each selected design the default and keep the complete editable module tree.

Measure where the first and last subtab sit relative to the page, title, filter and sections. Check two short labels, one long translated label, overflow, a group chevron and no subtabs. Repeat after a font change and after reloading a profile. Keep a plain heading on a rounded card unless the reference calls for a decoration. Inspect each corner at the target scale. Avoid a full-width square rule crossing a curved edge or a tinted heading that resembles a button. Verify title visibility and divider placement when the navigation moves.

## Verification

Run `node build.mjs` after editing the library. Rebuild the optional examples folder with `node build.mjs --examples` and keep its LocalScripts disabled on import. Test the inherited defaults in a fresh Studio window. Check responsive layout, popup bounds, keyboard and pointer input, callbacks, profile imports and a save and reload cycle. Report the devices and storage providers tested and identify any remaining gaps.

## Investigate new edge cases

Read [the Roblox UI engineering notes](Tests/RobloxUI.md) before changing navigation, rendering or input. Verify uncertain API behavior against current Creator Hub documentation and reproduce it in Studio. The written checks are a starting point. For each changed feature, identify assumptions, test interactions beyond the listed cases and vary scale, content, device, saved state and action order. Turn confirmed failures into focused regression tests. Fix the cause, rerun related scenarios and document new findings with their scope, evidence and remaining uncertainty.

Subtabs are optional. Use `Tab:createSection(...)` directly on single-page tabs and `Tab:createSubTab(...)` only for tabs that need another level. Different tabs can use different structures. For a window with only top-level navigation, use `settingsTab = false` and declare any custom settings directly on a tab.

## Complete source for custom libraries

For each new library, including a design based on a reference, ship the complete editable project. Start with the generator and retain its build tools. Keep the library entry point, client scripts, storage script and all supporting modules under `src/`. Each control needs a named `src/Components/<Control>.luau` implementation. Keep the constructor and control-specific behavior there. Shared state, layout and rendering can live in linked modules. A combined control dispatcher must call the component files. Empty files and unused copies do not count.

Register added files in `Project.json`, connect each module with an explicit local `require`, then run `node build.mjs --package` and `node build.mjs --check` in the project. Inspect [the source index](Sources.md) and test the rebuilt demo in Studio. Deliver the complete source ZIP with the Studio models. Keep the chosen design as the default and include additional designs only when requested.

## Deliver a documented library

Keep project-wide window dimensions and shadow settings in the library. A clean window created without demo options should reproduce the project's intended defaults. Test each dimension separately, check that the shadow clears the viewport edges and confirm that reset and profile reload preserve the expected choices. Document any intentional differences in the demo.

Keep this project self-contained. Ship a linked `Documentation/README.md` with a quick start, control guide, appearance and motion settings, profiles, architecture and release checks. Include project-specific examples, the complete API and source index, an AI guide and measured Studio results. Keep the folder and source ZIP in sync. When adding controls or changing defaults, edit the examples, API, guide, benchmark and tests in the same change. Run the documented install and rebuild steps from a fresh extraction, and check links and module paths. Identify any untested behavior.

If the user chooses ten theme presets, keep the authored design as Default, include Light and Midnight for light and dark modes, then sample seven distinct additional palettes without replacement when creating the project. Store the resulting list in source and document the actual names. Reopening, rebuilding and loading profiles must preserve the selection. A Random theme action can choose another visible palette on demand. Test all ten, a saved theme and the Default reset.

## Reference and input checks

Use [visual verification](Tests/VisualFidelity.md) to compare matching captures for each important reference state. Inspect overlays, correct the responsible component and repeat. Record discrepancies and timing separately. Use Tests/StudioControlInput.luau in a focused Studio client for all supported input paths. Adapt targets when redesigning controls. Add cases for new families, retain negative tests and profile checks, and mark any unsupported case explicitly.

Demonstrate each requested feature in the delivered example and provide a small direct usage example. Honor the agreed scope for optional pages. Exercise real inputs, verification after page recycling, reset, and a fresh profile restore. Keep testing tools separate from the shipped UI.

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
