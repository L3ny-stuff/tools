# Source organization

For direct integration, configure [Leny UI in Studio](QuickStart.md#use-leny-ui-directly) and keep application behavior in a LocalScript. For a [custom library](../AI-GUIDE.md), use the source map below to locate the implementation you want to change.

The generator copies [Framework](../Framework) into each project’s `src/` directory. Edit the generated source and run `node build.mjs` to rebuild the models. The shared ModuleScript provides one library for all client scripts.

| Area | Files relative to Framework |
| --- | --- |
| Visual styles, type, layout and fonts | `Modules/Appearance.luau`, `Modules/Variants.luau`, `Modules/LayoutPolicy.luau`, `Modules/LayoutPresets.luau`, `Modules/Fonts.luau` |
| Header, holder and dock dimensions | `Modules/Header.luau`, `Modules/PageTabs.luau`, `Views/SideToolbar.luau`, `Components/Dock.luau`, `Components/SubtabDrag.luau`, `Components/Resize.luau` |
| Control finishes and shadows | `Views/Finishes.luau` reuses each component’s drawing geometry. `Modules/SurfaceEffects.luau` owns per-window effect layers and shares cleanup with `Modules/Theme.luau`. |
| Spacing, picker blocks and motion | `Modules/Spacing.luau`, `Modules/PickerLayout.luau`, `Views/PickerPopup.luau`, `Modules/Effects.luau` |
| Interactive rows and plots | `Components/Interactive.luau`, `Views/Curve.luau`, `Views/Collections.luau`, `Components/BindTable.luau` |
| Window and runtime validation | `Library.luau`, `Modules/Validate.luau` |
| Tabs and section layout | `Modules/Builder.luau`, `Components/Navigation.luau`, `Components/TabGroup.luau`, `Components/Dock.luau`, `Components/Section.luau` |
| Window movement and docking | `Components/Window.luau`, `Dock.luau`, `Resize.luau`, `Search.luau`, `Modules/PageFilter.luau` |
| Page filtering | `Modules/PageFilter.luau` handles the inline field, type choices and temporary state. `Components/Section.luau` reflows visible rows. `Components/Navigation.luau` preserves scroll preferences. |
| Window defaults and geometry | `Modules/Design.luau` resolves a frozen configuration. `Layouts/` provides the five base policies used by Dock and Navigation |
| Numeric IDs | `Modules/Variants.luau` maps family IDs to labels. `Modules/Effects.luau` resolves per-row motion and bounded easing. |
| Layout extensions | `Modules/LayoutPolicy.luau` validates built-in, inline and registered policies. Navigation places cards and clamps split widths. |
| Design export | `Modules/DesignProfile.luau` captures declarative types, tokens, layout and motion. `SaveManager` optionally embeds that block. |
| Element rendering | `Views/Marks.luau`, `Skins.luau` and `ColorPicker.luau` draw marks, surfaces and color fields. |
| Shared views | `Views/Toggle.luau`, `Views/Slider.luau`, `Views/Dropdown.luau` create native instances and render values |
| Decimal steps | `Modules/SliderState.luau` provides the same snapping to both slider controllers |
| Additional controls | `Components/Input.luau`, `ListBox.luau` for lists and tables, `Progress.luau`, `Watermark.luau` |
| Tab and sort preferences | `Modules/ViewState.luau` reads validated entries and binds them when a page is created |
| Row behavior and remaining visuals | `Components/Toggle.luau`, `Slider.luau`, `RangeSlider.luau`, `Dropdown.luau`, `ColorPicker.luau`, `Buttons.luau`, `TextArea.luau`, `Label.luau`, `Divider.luau` |
| Shared menus | `Components/Addons.luau`, `Popup.luau`, `Confirmation.luau`, `Hint.luau` |
| Shortcuts and messages | `Components/Keybind.luau`, `KeybindPanel.luau`, `Notification.luau` |
| Motion and common view helpers | `Modules/Utility.luau`, `Motion.luau`, `Icons.luau`, `Components/Visibility.luau`, `PageMotion.luau` |
| Settings and color keys | `Components/Settings.luau`, `Modules/Theme.luau`, `Fonts.luau`, `Themes/Default.luau`, `Presets.luau` |
| Profiles | `Components/Profiles.luau`, `Modules/SaveManager.luau`, `Layout.luau`, `ProfileStore.luau`, `LenyStorage.server.luau` |

## Keeping large interfaces responsive

- Theme bindings for colors belong to their page. A change updates the visible page and shared UI immediately. Inactive pages track changed keys and resolve the latest palette before display. Keep popup layers independent. Unbind from the original bucket when a key changes or an instance is destroyed.
- Search keeps a row's normalized text and location until an input changes. The drawer and public search return fresh result tables. Profile entries and button groups are built from their current labels. Releasing a preview also releases its cached rows.
- Restore values through the usual setters. An unchanged checkbox, switch, segment, icon or bar selection can skip its visual update during restoration. Validation, callbacks, section visibility and chart data updates must still run.

- Build the initial dropdown list before parenting it. For more than 32 fixed-height choices, eight recycled buttons cover six visible rows and fractional scrolling. Keep selections keyed to the option string. Grouped chips still measure and wrap their own labels.
- Keep one compatible color picker panel per window. The cache key includes the owner, original color and transparency, depth, popup design, arrangement, geometry and active design. Reopening must reset unsaved text, preview state and the sample tray. Release the detached panel when its owner retires or the window closes.
- MainExample and Gallery keep their two most recent **Test motion** pages. An older comparison is rebuilt on demand. The lightweight index retains names, IDs and design numbers for search, spacing and exports. Value edits remain in the pending profile map. Grid and binding filters and chart previews are session state. The normal application builder still runs once after a successful visit.
- The internal `recycleMotion` flag is reserved for these self-contained comparisons. A retired row has no GUI or live `Flags` entry. Avoid retaining handles from a retired comparison. Do not opt application pages into this lifecycle. Keep the normal direct or deferred construction path for application callbacks, external connections and nested add-ons.
- Restore the layout in one batch so intermediate docking requests do not reflow the same page repeatedly. Preserve final fitting, stored navigation, tab locking and callback execution. Only settled curves with identical points can skip drawing. A resize or interrupted animation must repaint the graph.

Run the [performance checks](Checks.md#performance-and-recycling) after changes to these paths.

## From a declaration to a frame

A client calls `Library.new`. Design resolves the options before Window creates a ScreenGui, viewport, window Frame and UIScale. Utility constructs instances, applies the requested properties and parents them. Section registers a row handle by stable ID. The toggle controller asks its view to create the caption, hit areas and switch or checkbox. Pressing either presentation reaches the same confirmation and setter. The view paints the state, then the row commits the value and invokes the callback. Single and range sliders share a number field, track view and step calculation.

Native instances exist under PlayerGui while the client runs. Edit the Luau source and regenerate the model to keep a visual change. No test scripts ship inside the reusable client module.

## Control geometry and saved preferences

[Spacing](../Framework/Modules/Spacing.luau) keeps per-control padding separate from section and window spacing. It looks up stable IDs and clamps only the displayed horizontal insets when space is tight. Editing one control invalidates its owning section or add-on. The editor reuses five matching rows, including when the user opens additional deferred pages. The filter text and selected editor target are local to the session.

[Buttons](../Framework/Components/Buttons.luau) uses one section entry per group. The flat action list preserves search and callback indices. Each stack measures the visible actions and their individual insets, and the tallest visible stack determines the next row's position. Empty columns release their share of the width.

[Appearance](../Framework/Modules/Appearance.luau) resolves a preset into layout, header, spacing and style choices. Layout-only application preserves the current palette and typography. [Header](../Framework/Modules/Header.luau) reuses the shortcut controls when the separate title strip is hidden. [Dock](../Framework/Components/Dock.luau) computes the remaining page width before laying out the caption, filter and secondary navigation. A direct page retains the primary rail edge even when its configured dock describes the secondary list.

## Saved view preferences

Section tabs are keyed by section ID. Sort directions use a signed, one-based column index. A pending map retains the preferences of unopened pages. Each mounted view supplies a reader and an apply function. A snapshot merges current views over pending values. Cleanup removes a failed builder's registrations immediately, even if Roblox defers Destroying events. A missing tab or removed column falls back to the first tab or declaration order.

The lock switch is a window preference shared by all its controls. Resolve saved dock coordinates before restoring a player's lock. Skip placement changes when a script enforces the lock. A script-controlled screen with no switch ignores imported player locks. The watermark stores visibility and normalized coordinates. Its caption can come from a saved input or live application data.

## State and diagnostics

Section keeps the title inside its outlined surface. It positions the visible rows and calls their optional `fit(width)` method. Utility formats single-word headings only when drawing them. Fonts resolves role sizes independently from the saved overrides. Both slider constructors share the same track and editable fields. Dropdowns share selection validation for ordinary lists, pages and chips. Toggle and disclosure menus keep their child controls in Addons between opening and closing the overlay.

[Library.luau](../Framework/Library.luau) returns the library directly. [Validate.luau](../Framework/Modules/Validate.luau) checks options and values at runtime. Keep the handle returned by each constructor when you need to update that control. For a dynamic lookup, check that `Window.Flags[id]` or `toggle:getAddon(id)` returned a handle before calling its methods.

A setter paints the control and commits its value before calling the handler. Setting `silent` suppresses its callback and notification. The color setter takes transparency before the silent argument. An add-on retains its handle when closed. A button stores no profile value.

Duplicate IDs, invalid options and unrecognized selections raise errors. Dropdown membership and lowercase search terms are indexed once. Selection lookups use a set. Row search text is recomputed when a label changes. Theme updates visit only the properties bound to the changed key. Rebinding a tab removes its previous entry. On a callback failure, Output includes the control and traceback. Fix the callback before retrying. A callback that already ran can have side effects.

## Responsive layout

The shared window defaults live in [Resize](../Framework/Components/Resize.luau) for dimensions, [Default](../Framework/Themes/Default.luau) for shadow transparency and [SurfaceEffects](../Framework/Modules/SurfaceEffects.luau) for automatic geometry. Keep the [main example](../Examples/MainExample.client.luau) free of duplicate defaults. Run the [Classic regression](Checks.md#classic-window-defaults) after changing any of these modules.

`Resize.luau` stores the requested dimensions and drag preferences. It fits the window to the available viewport and only runs the smoothing loop while the window is moving. `Dock.luau` places the rail and tab list for the current screen. `SubtabDrag.luau` reserves a grip outside the scrolling area. It checks the release point against the rendered destination and commits a change through `setHeader`. `refreshDock` lays out the active page once per reflow. Keep temporary changes for small screens out of the saved layout. `Window.luau` binds the rail, tab list and page to separate theme properties so each surface can change color and transparency without rebuilding its children.

## Work on large pages

- `Navigation.luau` prepares a new page before switching the selection. `Builder.luau` records the rows, menus and shortcut views added by the attempt. After declarations succeed it restores the add-ons, then the page rows. Only a completed attempt consumes pending values. Otherwise it runs cleanup in reverse order, leaves the builder available and propagates the traceback. Add-ons declared outside a builder restore at registration.
- Keep builders focused on controls for their own page. Saving or loading while a page is under construction raises a page-specific error. Use callbacks that can run again after an interrupted restore. Effects outside the library remain the caller’s responsibility.
- `Dropdown.luau` tracks selection separately from the last browsed page. During restore, a saved page takes precedence and stays within the current page count. The setter still runs the normal callback. Older profiles without a page use the single selection for cross-page search.
- `Section.layoutPopup` positions all groups from the current paragraph heights. The menu owning the rows updates its canvas and open panel. `Fonts.apply` refreshes an open menu after a typography change. Persistent add-ons also measure on reopening. A transient menu recreates its rows but reuses a shortcut by ID.
- Navigation reuses the active list's button slots. It replaces the destinations on each tab switch, removes surplus buttons and refreshes the old and new selections. Group headings still own their own collapse state. Scroll offsets use rendered pixels.
- `Section.luau` remembers the last layout for each section. A different filter, width, scale, controls font, added row or label setter invalidates the result. A custom row that changes its height should clear `section.layoutHeight` before calling `Window:layout()`.
- `Dropdown.luau` creates choice rows as they appear in the open menu. Selection validation and cross-page search still use the entire data set. `Motion.luau` observes text and size changes during hover. `Fonts.luau` updates only roles whose resolved face or size changed.

## Storage

- **Session** works immediately in Studio. Stopping Play clears the in-memory profiles.
- **Roblox DataStore** uses the generated `<Name>Storage.rbxmx` in ServerScriptService, in a separate published test experience with the necessary API access. The server owns player-specific storage. A local Studio run does not prove cloud persistence.
- **Custom adapter** supplies `profileStore = { read = function() return serializedOrNil end, write = function(json) return true end }`. Persist the complete string before reporting success. A read failure disables saving to protect existing data. A write failure leaves the previous list active.
- **File adapter** can be supplied through `fileSystem` in hosts with the required file operations. This is separate from Studio’s APIs.

Known controls are validated before import and load. Keep IDs stable across releases. If an option is renamed, migrate saved selection strings too. Layout is filtered separately, so old profiles can omit newer fields. The shared JSON format remains `Leny/1`. Each generated project gets its own remote, folder and data store names.

The default Leny project uses `Leny/settings` for files, `LenyProfileStorage` for the remote and `LenyProfiles_v1` for server records. A single export is `Leny/1`. A full store uses `LenyStore/1` with `profiles` and optional `autoload`. Existing plain maps of Leny profiles also work. Only the configured folder or store is queried.

Before migrating older profiles, back up the store and export each profile from the installation that created it. Import compatible `Leny/1` exports into the updated library. Verify the controls, select the autoload profile again and keep client and server versions aligned.

## How examples are packaged

[Examples/Components](../Examples/Components) holds one independent LocalScript per topic. These use the public API and inherit the library’s defaults. The same file runs in the examples folder or with the library in ReplicatedStorage. Follow the [index](../Examples/README.md) for installation.

[Templates/build.mjs](../Templates/build.mjs) accepts `--examples` to package the samples as disabled siblings of one ModuleScript. [Tools/rebuild.mjs](../Tools/rebuild.mjs) uses this option for the DevKit folder. Edit the Luau sources, then rebuild all model files. Test modules remain in Tools.

### Comparison pages

[Examples/Comparisons](../Examples/Comparisons) keeps optional design lists, motion pages and replay controls separate from ordinary usage. Projects with multiple selections receive matching scripts in `Tests/Comparisons/`. A single-design project omits them.

In the main example and gallery, the same constructors populate the normal family pages and the seven **Test motion** pages. Static previews remain confined to the section and divider samples.

## Focused generation

[select.mjs](../Tools/select.mjs) reads the stable catalog and filters known branches for the standard single-design build and for `--only`. It preserves the order of the IDs in each family and writes the first into the generated module's frozen `projectDefaults` table. `UI.defaultTypes` exposes that table. Per-window overrides merge into a copy. The full library keeps the legacy defaults, and its main example explicitly sets every numbered family to 1. The generated focused example leaves the type out so it exercises inheritance. The generator expects the kit's own source structure. After modifying a numbered view, run [the generator checks](Checks.md) on full and selective builds. Keep the common controller, flag kind and profile schema shared across presentations.

## Source validation

[Source files and packaging](SourceDelivery.md) describes the project manifest, module references, source index and archive. The generator compares the framework with `Templates/FrameworkFiles.json` before creating a project. Register new framework files there when adding to the kit.

## Editing and layout ownership

[SectionDock](../Framework/Modules/SectionDock.luau) computes display order separately from the authored page columns. This preserves lazy build retries and lookup IDs. [ViewState](../Framework/Modules/ViewState.luau) binds validated placements by stable ID. Navigation computes the available width and scroll containers before layout. A floating section uses a scroll container and keeps its controls. Fixed and movable siblings share the same underlying declarations.

[Graph](../Framework/Components/Graph.luau) validates ordered points, stores each as a compact string in the existing profile format and owns the undo stacks. The [graph view](../Framework/Views/Graph.luau) pools line segments, handles the precision fields and converts pointer coordinates to the graph range. [LineChart](../Framework/Components/LineChart.luau) bounds sample history separately from the saved cursor. Its [view](../Framework/Views/LineChart.luau) redraws on data or size changes. Neither control needs a frame loop.

## View overrides

[Renderer](../Framework/Modules/Renderer.luau) resolves hooks locally. A partial view inherits the shared drawing functions without modifying the module. Controllers keep validation, saved IDs and callback semantics. Renderers for new rows use `createControl`, with the same registration and loading path as the other rows. See the [hook contracts](Components.md#custom-views-and-color-playback).

[ColorMotion](../Framework/Modules/ColorMotion.luau) validates, samples and serializes the keyframes. [The editor](../Framework/Views/ColorMotion.luau) owns the transient popup. One Heartbeat connection per playing window updates active swatches at up to 30 Hz. Removing or disabling the last player disconnects it. The base Color3 stays in the control, transparency in the layout and motion definitions in ViewState. Keep programmatic, deferred and restored states consistent.

## Display and editor modules

| Responsibility | Source |
| --- | --- |
| Native roles and optional glyph atlas | `Modules/Fonts.luau`, `Modules/Pixel.luau` |
| Shared edges, selection hit targets and panel strips | `Views/PanelTabs.luau`, `Modules/PageTabs.luau` |
| Compact menus and shortcut options | `Views/Menu.luau`, `Views/Keybind.luau` |
| Color editor tabs, palette and motion | `Views/PickerTabs.luau`, `Views/PickerPopup.luau` |
| Overlay preferences, title animation and adaptive caption | `Modules/OverlayOptions.luau`, `Views/TitleMotion.luau`, `Components/Watermark.luau` |

An independent binding owns its flag and callback. A recycled settings or comparison row reuses the binding by ID. The row releases only its own view on teardown. Presentation choices live in the design export. User selections and layout preferences travel with the value profile.
