# Feature audit for 1.10.0

[Current verification records](Results/StudioFidelity.json) cover display rendering, dynamic captions, tab joins, animation lifecycle, nested color editing and scale checks. The prior [baseline](Results/StudioSourceChecks.json) is retained for historical comparisons.

[Studio results](StudioResults.md) · [Per-example records](Results/StudioFidelity.json) · [Example index](../Examples/README.md)

## Search, theme changes and profile loads

The [current performance checks](Results/StudioFidelity.json) exercise color changes on visible and hidden pages, search after a rename, independent results, repeated profile loads and chart updates. Hidden pages apply pending colors on their first return. Profiles store the palette and control preferences. Cached search text and pending updates stay in memory. See the [paired 1.8.3 benchmark](Results/StudioPerformance.json) for the original timing comparison.

## Visibility

The seven hide styles use the same preference and shortcuts. The animation choice survives a profile load. The open or hidden state, tween progress and temporary render surface are session-only. [Visibility measurements](Results/StudioVisibility.json) cover fresh, fully visited and long scrolling pages. The [current results](StudioResults.md) distinguish the latest checks from earlier timing comparisons.

## What survives a reload

| Area | Saved | Temporary |
| --- | --- | --- |
| Input controls | Toggle state, ranges, selected IDs, committed color and opacity, text | Menus, pointer capture, focus, uncommitted drafts |
| Editor | Point X and Y, easing per segment | Selection, expansion, undo and redo |
| Custom views and color motion | Validated custom values, keyframes, transparency, playback mode and pause preference | Renderer connections, current playback position and unsaved changes |
| Live chart | Normalized cursor | Streamed samples and labels |
| Section layout | Stable IDs, side, order, normalized floating position, locks and tab selection | Drag handles, insertion preview, in-progress drag |
| Navigation | Scale, dock, saved page state and supported appearance preferences | Filter queries, hover, transition progress |
| Shortcuts | Key, mode, enabled state, toggle state and list visibility | Capture and press feedback |
| Window decoration | Title motion, watermark fields, style, visibility and normalized position | Current FPS, time, ping, date, build and application label |
| Panel and picker tabs | Section selection by stable ID, design overrides on export | Open editor, active draft and transient picker tab |
| Actions and display | Underlying application preferences if explicitly bound | Button presses, announcements and read-only display content |

## Main example

[Section layout and Curve editor](../Examples/README.md#editing-and-docking) are accessible from General. The [sample sweep](../Tools/StudioSampleSweep.luau) checks the actual shortcuts, card actions, plot and append buttons, an unloaded motion page and saved settings in an independently mounted copy. Removing sections from memory must preserve their saved placement. Leaving the card picker, graph undo stack and chart sample buffer out of saved data keeps transient actions separate from preferences.

## Settings coverage

The [Settings tests](../Tools/StudioSettingsReview.luau) cover grouped actions, layout choices, title and footer space, window effects, cleanup and fresh restore. [Editing tests](../Tools/StudioEditing.luau) add section locks, restoring positions, invalid graph data, chart updates and undo history. The [profile suite](../Tools/StudioPersistence.luau) checks failed writes and deferred controls with disposable memory stores. Published storage requires a separate test experience.

## Navigation and color picker coverage

The [movement suite](../Tools/StudioWindowDrag.luau) exercises both title positions, toolbar exclusions, navigation and window bounds. [Picker popups](../Tools/StudioPickerPopups.luau) covers editor, popup and order combinations. [Control input](../Tools/StudioControlInput.luau) checks real Studio events separately from the layout assertions. See the [input checklist](Checks.md#automated-control-input).

## Per-example results

[StudioExampleProfiles](../Tools/StudioExampleProfiles.luau) exercised 66 direct examples. The independent export and import checks recorded 142 stored entries, 108 deliberate value changes and 227 temporary controls. [StudioSampleSweep](../Tools/StudioSampleSweep.luau) separately changed values and reopened each [example and comparison](StudioResults.md#example-and-comparison-checks) in a fresh window. See [Studio results](StudioResults.md) for the tests repeated in each version. Zero saved entries is expected for display or command examples. Layout preferences are tracked outside the control-value totals.

| Example | Saved entries | Changed | Temporary |
| --- | ---: | ---: | ---: |
| [Addons](../Examples/Components/Addons.client.luau) | 2 | 1 | 9 |
| [Animations](../Examples/Components/Animations.client.luau) | 2 | 2 | 0 |
| [Appearance](../Examples/Components/Appearance.client.luau) | 0 | 0 | 50 |
| [BarChart](../Examples/Components/BarChart.client.luau) | 1 | 0 | 0 |
| [BindTable](../Examples/Components/BindTable.client.luau) | 0 | 0 | 3 |
| [Button](../Examples/Components/Button.client.luau) | 0 | 0 | 1 |
| [Buttons](../Examples/Components/Buttons.client.luau) | 1 | 1 | 16 |
| [Checkbox](../Examples/Components/Checkbox.client.luau) | 1 | 1 | 0 |
| [ChipDropdown](../Examples/Components/ChipDropdown.client.luau) | 1 | 0 | 0 |
| [ColorPicker](../Examples/Components/ColorPicker.client.luau) | 2 | 2 | 0 |
| [Confirmation](../Examples/Components/Confirmation.client.luau) | 1 | 1 | 0 |
| [Console](../Examples/Components/Console.client.luau) | 2 | 0 | 7 |
| [Curve](../Examples/Components/Curve.client.luau) | 2 | 1 | 0 |
| [DataTable](../Examples/Components/DataTable.client.luau) | 1 | 0 | 0 |
| [DecimalSlider](../Examples/Components/DecimalSlider.client.luau) | 3 | 3 | 0 |
| [DesignProfile](../Examples/Components/DesignProfile.client.luau) | 2 | 2 | 4 |
| [Disclosure](../Examples/Components/Disclosure.client.luau) | 2 | 0 | 1 |
| [Divider](../Examples/Components/Divider.client.luau) | 0 | 0 | 3 |
| [Dock](../Examples/Components/Dock.client.luau) | 0 | 0 | 4 |
| [DockLock](../Examples/Components/DockLock.client.luau) | 0 | 0 | 4 |
| [Dropdown](../Examples/Components/Dropdown.client.luau) | 1 | 0 | 0 |
| [FontPicker](../Examples/Components/FontPicker.client.luau) | 0 | 0 | 5 |
| [Graph](../Examples/Components/Graph.client.luau) | 1 | 1 | 1 |
| [IconStrip](../Examples/Components/IconStrip.client.luau) | 1 | 0 | 0 |
| [Input](../Examples/Components/Input.client.luau) | 1 | 1 | 0 |
| [ItemGrid](../Examples/Components/ItemGrid.client.luau) | 1 | 0 | 0 |
| [Keybind](../Examples/Components/Keybind.client.luau) | 0 | 0 | 2 |
| [KeybindPanel](../Examples/Components/KeybindPanel.client.luau) | 0 | 0 | 2 |
| [Label](../Examples/Components/Label.client.luau) | 0 | 0 | 1 |
| [LayoutPolicy](../Examples/Components/LayoutPolicy.client.luau) | 3 | 2 | 0 |
| [LineChart](../Examples/Components/LineChart.client.luau) | 1 | 1 | 1 |
| [ListBox](../Examples/Components/ListBox.client.luau) | 1 | 0 | 0 |
| [Navigation](../Examples/Components/Navigation.client.luau) | 2 | 2 | 3 |
| [Notification](../Examples/Components/Notification.client.luau) | 0 | 0 | 2 |
| [NotificationPicker](../Examples/Components/NotificationPicker.client.luau) | 0 | 0 | 2 |
| [Onyx](../Examples/Components/Onyx.client.luau) | 41 | 28 | 4 |
| [PageHolders](../Examples/Components/PageHolders.client.luau) | 2 | 2 | 32 |
| [PageMotion](../Examples/Components/PageMotion.client.luau) | 0 | 0 | 3 |
| [PagedDropdown](../Examples/Components/PagedDropdown.client.luau) | 1 | 0 | 0 |
| [Paragraph](../Examples/Components/Paragraph.client.luau) | 0 | 0 | 4 |
| [Popup](../Examples/Components/Popup.client.luau) | 3 | 1 | 0 |
| [Profiles](../Examples/Components/Profiles.client.luau) | 1 | 1 | 1 |
| [Progress](../Examples/Components/Progress.client.luau) | 1 | 1 | 1 |
| [RangeSlider](../Examples/Components/RangeSlider.client.luau) | 1 | 1 | 0 |
| [Resize](../Examples/Components/Resize.client.luau) | 0 | 0 | 6 |
| [ScalePicker](../Examples/Components/ScalePicker.client.luau) | 0 | 0 | 2 |
| [Search](../Examples/Components/Search.client.luau) | 7 | 7 | 2 |
| [Renderer](../Examples/Components/Renderer.client.luau) | 1 | 1 | 1 |
| [Section](../Examples/Components/Section.client.luau) | 0 | 0 | 2 |
| [SectionDock](../Examples/Components/SectionDock.client.luau) | 1 | 1 | 4 |
| [SectionTabs](../Examples/Components/SectionTabs.client.luau) | 2 | 2 | 0 |
| [Segments](../Examples/Components/Segments.client.luau) | 1 | 0 | 0 |
| [Settings](../Examples/Components/Settings.client.luau) | 1 | 1 | 2 |
| [Slider](../Examples/Components/Slider.client.luau) | 1 | 1 | 0 |
| [SurfaceEffects](../Examples/Components/SurfaceEffects.client.luau) | 6 | 5 | 8 |
| [Switch](../Examples/Components/Switch.client.luau) | 1 | 1 | 0 |
| [TabsOnly](../Examples/Components/TabsOnly.client.luau) | 3 | 3 | 1 |
| [TextArea](../Examples/Components/TextArea.client.luau) | 1 | 0 | 1 |
| [ThemePicker](../Examples/Components/ThemePicker.client.luau) | 0 | 0 | 5 |
| [Toggle](../Examples/Components/Toggle.client.luau) | 2 | 1 | 0 |
| [ToggleGroup](../Examples/Components/ToggleGroup.client.luau) | 3 | 3 | 0 |
| [Tokens](../Examples/Components/Tokens.client.luau) | 2 | 2 | 1 |
| [VariantDefaults](../Examples/Components/VariantDefaults.client.luau) | 24 | 24 | 22 |
| [Visibility](../Examples/Components/Visibility.client.luau) | 0 | 0 | 2 |
| [Watermark](../Examples/Components/Watermark.client.luau) | 1 | 1 | 1 |
| [Window](../Examples/Components/Window.client.luau) | 0 | 0 | 1 |
