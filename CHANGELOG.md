# Leny UI DevKit 1.10.0

## 1.10.0

- Added 24 numbered designs across ten families, including four keybind styles and four tabbed section treatments. Added two page caps and two color editor layouts. Type 1 and the Classic window keep their existing defaults.
- Added a shared panel strip, compact menus, right and middle mouse shortcuts, shortcut list visibility, RGBA input, editable title motion and adaptive watermark styles and fields.
- Added Pixel display rendering with a native fallback and the Jura family. The per-window atlas is released at teardown.
- Added scale, label, tab alignment, profile and watermark checks in Studio. Added command-line typography and sampled motion comparisons to the kit and generated projects.
- Updated the main example, gallery, comparison scripts and focused generator. Recycled motion pages reuse their bindings.

## 1.9.0

- Added window and per-control view overrides, independent custom rows, and profile validation for custom values.
- Added optional animated swatches with two to eight keyframes, per-key transparency, three playback modes, a global pause preference and one shared clock per window.
- Added viewport-aware comparison, fractional pixel sampling and aspect-ratio checks.
- Expanded direct examples, the main example, Studio input tests, benchmark coverage, generated projects and reference guidance.
- Updated the AI guide and generated projects with layout switching and first-return checks. Corrected the Settings paths, example inventory and benchmark instructions.

## 1.8.3

- Updated visible colors immediately and combined repeated color edits on inactive pages until they reopen.
- Reused searchable text for unchanged controls. Renamed rows and rebuilt previews refresh their entries. Results remain independent per query.
- Reduced redundant rendering during profile loads while preserving callbacks, changed selections, item grid paging and chart data updates.
- Added Studio checks for repeated edits, profile callbacks, search freshness and the cost of returning to a page after a palette change. See [measured results](Documentation/StudioResults.md).

## 1.8.2

- Reduced hide and show stalls after page changes. The window moves only the selected page. Long motion previews keep a small buffer of controls around the visible area.
- Slides move the window directly. Fade and Zoom use a fixed-size render surface and leave space for detached panels. Fast reversals cancel previous tweens and preserve the window position.
- Added client timing and interruption checks for all seven visibility styles. The [Studio results](Documentation/StudioResults.md) include the same workloads on 1.8.1 and 1.8.2.

## 1.8.1

- Enabled section dragging in the main example. The library keeps section docking opt-in for other projects.
- Added a Section layout page with four movable cards, column switching, floating, return, locking and reset controls.
- Preserved section order when motion previews unload and rebuild. Profiles omit unchanged section positions.
- Added shortcuts on General and connected the point editor to the signal chart. Plot the current curve or append individual samples.
- Extended the Studio benchmark with an optional main example factory, profile and recycling assertions, and occlusion checks for floating navigation.

## 1.8.0

- Added a PNG comparison utility with crop regions, masks, difference bounds, a visual overlay and a machine-readable report. Generated projects include the same tool and review workflow.
- Added opt-in section docking, floating, position locks, reset and saved placement while retaining the default Classic layout.
- Added the free-position graph editor, live multi-series line charts, direct examples and graph editing in the main example.
- Added Studio virtual input cases and benchmark checks for data validation, layout restoration, cleanup and performance.
- Replaced obsolete release measurements and duplicate benchmark notes with current Studio results. Kept the prior simulator evidence clearly labeled.

## 1.7.2

- Added a warning for users about first-pass accuracy and examples of how to request corrections using timestamps, annotated screenshots and additional references.

- Updated the reference workflow to require a full redesign wherever an existing variant differs. Generated projects now record the source, implementation and Studio retest for each distinct element and state.

- Required standalone usage examples and public API checks for new library features.
- Added alignment checks across all visible elements, including tab edges and divider joins. Added reference checks for UI backgrounds, tab seams, open dropdowns and nested pickers. Generated projects ignore outside backdrops and limit layout work to the requested design. Project benchmarks can measure just the shipped layouts.

- Refreshed all 60 theme palettes. Classic keeps its blue, rail and sidebar colors. Its automatic section shadow uses 6 px blur, 2 px offset and no spread. Existing names and saved color values are preserved.

- Added section shadow controls for opacity, blur, vertical offset and spread. The section reset leaves window and control effects alone.
- Enabled smooth dragging by default at 110 ms. Settings now offers ten paired presets, layouts and styles. Older profiles can still restore other combinations.
- Removed the Dark preset and increased built-in font sizes by one pixel. Existing profiles retain their saved colors and explicit text sizes. New projects use Midnight as their bundled dark option.

- Recycle long dropdown lists, assemble detached rows before showing them and reuse one compatible color picker panel per window.
- Bound the main and gallery motion comparisons to two live pages. Retain edits, searchable controls, padding, design IDs and session filters.
- Skip redundant settled curve redraws, combine layout refreshes and separate ordinary saves from optional design export. Existing full profiles keep their design on overwrite.
- Add client timing, retirement, input and cleanup checks.

- Keep the saved Settings destination in Appearance and avoid creating a duplicate starter profile in Console.
- Support imports up to 512 KiB for fully explored galleries. Preserve deferred design records across early saves and queue autosave for layout, theme, panel and view changes.
- Extend Studio coverage to fresh-window profile restoration across the direct samples, optional comparisons and complete interfaces. Check the combined animation gallery and current Navigator split.

- Separate direct component examples from the optional comparison scripts. Keep generated examples concise and put tests for retained alternatives under `Tests/Comparisons/`.
- Clarify the AI workflow for reference matching, project setup, Studio verification and complete source delivery.

- Simplify setup, separate assistant instructions from user guides and group supporting images and benchmark data under Documentation.

- Replace the Settings scale slider with ten presets and a field for whole percentages from 65 to 150. Both controls share the saved layout scale. Existing standalone scale sliders retain their numeric API.
- Animate the switch between horizontal group menus and individual pages. Cancel in-flight movement when the layout changes direction or motion turns off.
- Outline switches and checkboxes when their labels are hovered. Restore the idle border when a page, row or window is hidden.

- Add a saved **Indicator dot gap** slider (0–20 px, default 6) and an **Expand groups when they fit** switch to the Header editor. Horizontal rows expand custom groups and Settings when the full row fits. Preserve explicit menus, selected pages and vertical folds.
- Keep the leading subtab dot beside the label or icon. Align compact marks with rendered text after font, scale, dropdown and layout changes. Add a Leading dot gallery action and regression checks for selection, spacing and profile reload.
- Document how standalone windows inherit Classic dimensions and effects. Explain single-axis sizing, viewport fitting and separate layout and effect resets in the quick start and AI guides.
- Add automatic blur and shorter shadow actions to the SurfaceEffects example. Update the Resize exercise and the index for all 24 page holder styles.
- Check partial size overrides and shadow restoration in Studio. Isolate keyboard focus during the search benchmark. Compare every bundled component example and feature audit row with its source or recorded result.
- Set the Classic library defaults to 840 × 660 with 64% shadow opacity, 26 px blur, 4 px spread and 6 px downward offset. The main example and 46 component examples now inherit the window size. Preserve explicit overrides and saved layouts.
- Build the release models from the full library and authored examples. Verify that Settings, Profiles and appearance shortcuts survive packaging.

- Set Classic’s icon rail to `#20252B` and the subtab holder background to `#1A1D21`. Keep its transparency independent of icon rail and page colors.
- Cancel waiting save and notification timers at shutdown, release held shortcuts and make repeated cleanup safe.
- Add **Destroy UI** below **Hide UI** in Settings → General → Keybinds. Require confirmation, preserve stored profiles and test cleanup across independent windows. Include an example for custom Settings tabs.

- Refresh the 19 optional layout presets with coordinated navigation, spacing, color choices and typography. Use uniform 8 px spacing in the preset chooser.
- Keep Classic’s original layout, Builder Sans typography, 40 px minimum rows, dividers and type 1 controls. Update the Default palette with charcoal surfaces and a soft blue accent.
- Add eleven compact animated page marks with independent Left, Center and Right placement and live examples in Variants. Hide the Classic monogram by default and support optional sidebar image IDs in Settings and profiles.
- Replace the long horizontal subtab scrollbar with edge arrows that follow available content. Keep scrolling and selection reveal.
- Add Light, Dark and random selection to the theme example. Pick seven additional palettes once per generated project. Check palette restoration and timing in Studio.
- Include an independent documentation folder, project AI guide and link checks in generated projects and their source archives.

- Show individual Appearance pages when the Settings row fits, and restore the dropdown when space runs out. Keep the selected page across both states.

- Keep icons and labels grouped, with independent tab and subtab spacing settings. Match the font of subtab menus to neighboring tabs.
- Add Adaptive, Glide and Lift page transitions, cancellation checks and reduced-motion tests.
- Expose Lock tabs and subtabs in Settings when navigation is movable. Lock both grips and both placement pickers. Preserve author-pinned layouts.

- Keep the first card clear of the toolbar divider on direct pages and inline subtab layouts. Match the divider ends to the content edges and measure the gap in Studio checks.

- Start open-ended library designs with Dribbble dashboard and admin panel searches. Select and link a visual reference before choosing a concept. Compare the finished Studio interface with the selected shot and record the result in the release report.

- Announce and research visual inspiration for original libraries using design galleries such as Dribbble, popular dashboards, admin interfaces and Roblox UI examples. Record the sources used.

- Add an iteration guide with a concrete follow-up request for manual edits, AI-assisted fixes and redesigns after the first prompt.

- Explain the extra uncertainty in an open-ended design request and how to develop and evaluate an original direction when no reference is supplied.

- Add short example prompts for using references as inspiration or requesting a close recreation. A screenshot, sketch, video or link is enough to start.

- When only a DevKit link or folder is shared, ask whether to create a library or learn how to use Leny UI. Follow explicit requests directly.

- Prefer an existing Leny motion effect for missing reference states. Compare, adapt and test it before introducing custom motion.

- Require an in-depth review and project benchmark for every new library. Identify baseline workloads, check restore results every round and track bugs through retest.

- Offer a project-specific component review and an optional set of ten color themes. Keep a theme editor in Settings. Check the complete timeline, inferred elements and motion quality before release.

- Ask separately about Settings and Profiles when generating libraries. Include Profiles automatically when a reference shows its own page. Review reference animation timing and add matching transitions for missing states.

- Ask whether to add and test mobile compatibility when creating a library. The generator accepts `--mobile` and `--desktop-only`. Generated guides and tests follow the answer. The DevKit benchmark retains its full mobile checks.
- Keep docked titles within the primary tab rail, including small windows with a separate subtab holder. Allow dragging from unused space along the top when the top bar is hidden.
- Keep the resize corner usable in narrow portrait and short landscape windows. Save dimensions for constrained axes separately from desktop preferences.
- Add an interactive mobile controls test to the DevKit and generated libraries. Check touch targets, list scrolling, profile restore and window stability.
- Check phone and tablet dragging, resizing, limits, UI scaling, rotation and profile restore in the full benchmark and generated test runner. Verify simulator touch events by layout and orientation.

- Check every layout mode and preset separately for window movement. The Studio benchmark accepts custom layouts and checks the compact grip. Generated projects run the same checks and include a per-layout results table. The release report validates handler and mouse coverage by name.

- Restore window dragging from the title when it moves to the tab holder while the top bar remains visible. Allow dragging from the page title and from unused space beside the compact page selector.
- Check the visible bounds of header controls on both axes so search, configuration, filter and subtab actions keep their input.
- Add Classic, Onyx and top bar controls to the Resize example and a window drag regression test to the Studio benchmark.

## 1.7.1

- Moved comparison pages into 28 standalone example scripts. Each numbered example starts with Usage, lists its own types and motions, and works with just the library. Generated projects keep only requested alternatives.

- Compact the sidebar title when the icon is hidden. Move the divider and dock controls with the visible content and recover the space above and below the tabs.
- Apply the same visibility options to optional brand and account blocks on vertical docks. Hide the complete footer when its icon and labels are both off.
- Check named profiles in a fresh window, including saved false values and controls opened after loading. Measure sidebar changes in the interaction benchmark.
- Document direct control creation and add a matched Studio timing test for direct and deferred pages.
- Show both approaches in the quick start and Navigation example. Include guidance for AI assistants in the DevKit and generated libraries. Verify that generated projects retain both examples and their API links.

## 1.7.0

- Added vertical button groups and independent columns to sections, toggle add-ons and declarative controls. Filtering preserves action IDs and compacts empty space.
- Added four full-height sidebar presets with distinct navigation, column policies, typography, spacing and colors. Classic and type 1 remain the defaults.
- Added layout-only presets, a full-height sidebar option, adjustable rail width and independent visibility of the title icon, footer icon and user labels. Hiding the top bar moves its shortcuts beside Filter.
- Added a searchable four-sided padding editor for individual controls, actions and add-ons. Profiles and exported designs use stable control IDs.
- Fixed a navigation jump on direct pages such as Profiles. The primary rail keeps its original edge while unused subtab controls are hidden.
- Added Settings controls for grouped sidebar details, profile shortcuts, section title placement, the preset button layout and window-specific effects. Saved preferences restore before the editor opens.
- Updated the examples, Studio regression tests and benchmarks. The DevKit and generated projects now include a Settings review for every feature change. The guides distinguish direct use of Leny UI from creating a custom library.

## 1.6.0

- Added a wider shadow and subtle, adjustable glow behind the Classic window. Inactive tabs allocate no glow layers.
- Added independent color picker menu designs, per-picker overrides and a focused build flag, `--picker-popup`. The full library includes eleven menus.
- Added the Dropdown and Fit labels page styles. Subtabs can share the title and Filter row. Configure page alignment, drag between placements or switch in Settings.
- Added a grouped sidebar with custom initials, a subtitle, categories and indented tabs. Move the title to the tab holder and switch four divider groups independently.
- Updated the layout presets and added Onyx, Navigator, Toolbar, Palette and Shelf. Added seven visual styles. Classic and type 1 remain the defaults.
- Added an Onyx example with a full-height rail, a profile chip, a page dropdown and four settings cards. The active profile caption follows saves, renames, loads and deletion.
- Kept decorative header bands explicit. A diamond heading uses its top rule only on square cards. Corrected light-theme picker colors and selector cleanup when redocking.
- Extended the component examples, focused build checks, benchmark and profile tests.

## 1.5.0

- Added ten choices to each of the seventeen numbered families. Existing type IDs and Classic defaults are unchanged. The expanded catalog contains 332 choices.
- Added eleven page subtab designs, adaptive tab labels and plain section headings. Revised the eleven preset layouts and preserved the previous Compact and Split calls.
- Added independent control, navigation and window effects with accent tracking, custom glow color, shadow offset and per-group overrides. Slider updates reuse the existing layers.
- Updated the main gallery, the component examples, focused source selection and the guidance for matching a reference. Added Studio checks for effects, holder placement, profile restoration and the enlarged catalog.
- Fixed out-of-range preview hues and slider examples. Added an [example audit](Documentation/FeatureAudit.md).

## 1.4.0

- Expanded the [feature checklist](Documentation/Checks.md#when-a-feature-changes) for the DevKit and generated libraries. Each change includes a runnable example, documentation, profile decisions, optimization measurements and regression results.
- Added multiple element selections to the inline page filter and search drawer. Both support animated dismissal, rapid reopening and reduced motion.
- Added [eight layout presets](Documentation/Components.md#layout-style-and-spacing) with Classic as the default. Profiles save the resolved settings. Layout and style remain independently editable.
- Added a [Creator Hub review](Documentation/RobloxUI.md) before UI design work and a [feature release checklist](Documentation/Checks.md#when-a-feature-changes). Generated projects include both workflows and a runner for named feature benchmarks.
- Added combined search, page filter and preset workloads. Tested separate-window imports and interrupted close animations. Fixed a transition that could hide a reopened filter when motion was switched off.

## 1.3.2

- Added live [page filtering](Documentation/Components.md#filter-a-page). Nonmatching rows and empty sections collapse as you type. Matching controls stay interactive. Grouped buttons share the available width.
- Added exact element choices to search. Checkboxes, switches, sliders and range sliders can each be selected independently.
- Added Studio checks for restoration, hidden branches, grouped buttons and query changes. Updated the search example and benchmarks.

## 1.3.1

- [Search](Documentation/Components.md#built-in-search) opens along the right edge of the window. Results show a location, type badge and tinted selection. The header shows the current match count.
- Added All, Controls, Pages and Profiles filters. Switching filters preserves the query and reuses the same index. Reopening starts on All.
- Added Studio checks for filter coverage, selection, keyboard paging and row reuse. The [benchmark](Documentation/Checks.md#studio-benchmark) measures filter changes separately from indexing.

## 1.3.0

- Added [global search](Documentation/Components.md#built-in-search) with counts, contextual labels, keyboard navigation, scroll-to-control and reusable result rows. Ctrl+F is enabled by default.
- Added [tabs without subtabs](Documentation/Components.md#tabs-without-subtabs). Direct sections and profile views hide the secondary holder and collapse control. The move handle reclaims the vacant slot.
- Fixed queued viewport updates during teardown. Added Studio regressions, workload measurements and [Roblox UI engineering notes](Documentation/RobloxUI.md).
- The project instructions now call for identifying additional edge cases and recording new findings.

## 1.2.1

- New projects include a [release checklist](Templates/Checks.md) and [Studio runner](Templates/StudioCheck.luau) for navigation timings, configuration round trips, fresh-window autoload and cleanup.

- Added a [reference review workflow](Documentation/Reference.md#review-the-full-reference) for video, screenshots and mockups. It covers timing, measurements, interaction states and a repeatable Studio comparison.
- Updated the instructions for AI assistants in the DevKit and newly generated projects. The Leny UI runtime remains at 1.2.0.

## 1.2.0

- Generated projects include named component files, client scripts, storage code and supporting Luau modules under `src/`.
- Added a checked project manifest, a linked source index and automatic creation of a complete source ZIP.
- Added build tests for missing and disconnected components, invalid dependencies and stale Studio models. See [Source files and packaging](Documentation/SourceDelivery.md).
- Existing type IDs, saved profile formats and the type 1 defaults are unchanged. The recorded Studio benchmarks remain labeled with the tested version.

## 1.1.0

- The [quick start](Documentation/QuickStart.md) now covers direct use in Studio and independent library development with an AI assistant. New projects include installation instructions, customization guidance and verification steps for their own module.
- Move the subtab holder between the dock and the page with its six-dot grip. Keep the active page, section alignment and manual dimensions. Save the placement in a profile. Lock docking to hide the grip.
- Use direct library and component methods in all 58 examples. Share comparison pages through the optional Studio examples folder. Single-design builds omit the comparison module.
- Restore the original dock even when the first configuration was saved before moving the subtabs. Respect author-enforced locks and retain support for older profiles without header data. Check autosave and autoload across fresh windows.
- Remove duplicate active-page layout work during header and appearance updates. Check drop targets and profile transfers in the full Studio benchmark.
- Generate ordinary libraries with one default design per element. Use `--only` to select the designs for an original library or a reference match. The complete comparison catalog stays in the Leny examples.
- Start with the Classic style and Sidebar layout. The catalog now has 162 numbered choices across 17 families. Type 1 uses a stacked circular slider and a chevron dropdown. Type 11 retains the plain fill and grid icon.
- Select from 14 independent layouts and 24 visual styles with their own typography. Show or hide the folder icon for configuration profiles. Find the live editors under Settings. Adjust header order, page captions, rounded page subtabs, outer margins, holder dimensions, inner padding, button gaps and a 2 px horizontal scrollbar. Adjust transparency, typography, motion, density and spacing.
- Balance short subtab rows across the page. Match both outside section edges automatically. Page tabs use 28 px buttons in a 40 px holder, with 5 px inner padding. Custom side margins and width switch to manual mode. Preserve horizontal scrolling for long rows.
- Add curves, icon strips, segmented selectors, filterable grids, bar charts, shortcut tables, ten color editors with movable blocks, quick profile actions, optional autosave, live watermark and status panel.
- Keep profile values and design snapshots separate. Restore custom titles and spacing by stable IDs. Fix grid paging on profile load, swatch updates and icon alignment.
- Update the [examples](Examples/README.md), [reference guide](Documentation/Reference.md) and [Studio measurements](Documentation/StudioResults.md).


## 1.0.3

- All 11 numbered families and ten related component examples now open with the default type first. [Compare every included design](Examples/README.md#compare-designs-and-motion) under its usual motion or select one of seven motion settings.
- The main example, gallery and [Animations](Examples/Components/Animations.client.luau) each expose 532 interactive design and motion combinations. Sections and dividers have separate artwork previews in their own examples.
- Motion pages build on demand. Editable controls retain distinct profile IDs. The code selector displays the correct Luau options and stays out of saved profiles.
- The [client check](Tools/StudioExamples.luau) verifies ordering, enabled IDs, animation selection, popup settings, preview controls and displayed code.

## 1.0.2

- The [examples folder](Examples/README.md) now has 50 annotated LocalScripts, including dedicated checkboxes, switches, project defaults, interaction animations, layout policies, design tokens and design profiles.
- The [Studio component folder](Examples/LenyExamples.rbxmx) bundles one shared module and 50 disabled scripts. Build a project-specific folder with `node build.mjs --examples`.
- Each numbered family has a type 1 example and a deliberate alternate in the full kit. Focused scripts inherit their project defaults and omit unavailable overrides.
- Added checks for startup state, package contents, selected IDs and links to every example. See the [Studio report](Documentation/StudioResults.md) for test coverage.

## 1.0.1

- The [main example](Examples/LenyMainExample.rbxmx) starts with type 1 defaults. **Actions → Browse variants** opens all 98 choices, animation previews and layout switching in the same window.
- A [focused build](Documentation/QuickStart.md#select-a-reference-design) inherits the first selected ID for each family. The generated example shows the requested controls. It omits the comparison browser. `UI.defaultTypes` and the generated README list the defaults.
- New checks cover selection order, unavailable IDs, focused examples and inherited defaults. The [Studio report](Documentation/StudioResults.md) includes 16 new benchmark runs.

## 1.0.0

- The classic Leny window and section remain the default. [Browse the numbered designs](Documentation/Variants.md) or import [the standalone gallery](Examples/LenyGallery.rbxmx) into StarterPlayerScripts. There are 98 indexed choices in 11 families, including the shared single and range track styles.
- Use `type = 1` on a checkbox for the inset drawn tick. Each family uses independent numbers. For sections, type 1 is Classic and type 2 adds the diamond and accent line.
- Select an independent animation from 0 through 6. Use shared spacing, dimensions, corner radii and typography tokens. Choose from eight named layouts or register a custom policy.
- Save editable values and preferences with the existing profiles. Export design data for fresh windows and optionally embed it with `saveDesign=true`. Keep stable IDs and the original storage namespace.
- Generate focused projects with `--only`. Existing unnumbered controls remain available. Selection.json records enabled numbers. Use `--gallery` separately for exploration.
- Run `node Tools/rebuild.mjs` to refresh the three example models, library and storage script. Run `node Tools/verify.mjs` after rebuilding. Studio test modules remain separate from production models.

## Examples

[Main example and variant browser](Examples/LenyMainExample.rbxmx) · [Numbered gallery](Examples/LenyGallery.rbxmx) · [Design showcase](Examples/LenyDesignShowcase.rbxmx)

## Compatibility

Generated projects are independent. Follow [the upgrade checklist](Documentation/Checks.md#upgrading-an-existing-project) when updating an existing project. The design block is optional and the saved value format remains Leny/1. The optional storage model belongs in ServerScriptService. For test coverage see [Studio results](Documentation/StudioResults.md).
