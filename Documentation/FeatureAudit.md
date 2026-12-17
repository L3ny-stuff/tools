# Feature audit for 1.7.2

[Studio results](StudioResults.md#classic-release) · [Recorded client data](Results/StudioSourceChecks.json) · [Example index](../Examples/README.md)

The [performance review](StudioResults.md#performance-and-recycling) measures menu construction, picker reuse, profile saves and reloads. Three complete gallery tours check that rebuilding retired motion pages preserves the settings and keeps the number of mounted objects bounded.

The [fresh-window run](StudioResults.md#example-and-comparison-checks) visits every page in the direct examples, comparisons and complete interfaces. All 9,452 edited values survived reload, including 4,772 values saved before their controls were rebuilt. The table below retains the original startup measurements for comparison.

All 62 direct component examples were run in Studio Play with disposable profile stores. Each script mounted without its comparison pages. The profile test exported, imported, changed and restored the available values. It recorded 134 stored entries, 100 deliberate value changes and 229 temporary controls. See [the measurements](Results/StudioSourceChecks.json) under `tests.Examples`. The earlier two-path measurements under `tests.ExampleInstallations` predate the split.

[Mobile coverage](Results/StudioMobileChecks.json) includes four simulator views with 42 named layout cases each. Each gesture records the input type, release, position delta and size delta. The [control fixture](Checks.md#mobile-control-test) verifies eight controls, scroll gestures, stable bounds and a disposable profile round trip in each view. Independent tests exercise the phone size limits, rotation, profile restore and narrow tab rails. The [mobile checklist](Checks.md#mobile-dragging-and-resizing) separates simulator and physical device results.

[Classic window checks](Checks.md#classic-window-defaults) verify that each dimension can be set independently. A layout reset preserves a custom shadow. Returning the blur to automatic restores the current style's value. The [surface effects test](../Tools/StudioSurfaceEffects.luau) also checks saved sizes and custom shadows.

The [page holder checks](../Tools/StudioPageHolders.luau) save the indicator dot gap and the automatic expansion switch through the header. A fresh window loads the preferences before opening Settings. The current width determines whether a group fits. A profile never forces the expanded row into a smaller viewport.

## What survives a reload

| Feature area | Retain | Keep local to the current interaction | Verification |
| --- | --- | --- | --- |
| Controls | Values, ranges, committed colors and transparency, lists and stable selections | Unapplied drafts, hover, active pointer, focus and open menus | [Variants](../Tools/StudioVariants.luau) |
| Actions and display | The source setting behind a computed display | Buttons, labels, progress readouts, toasts, confirmations and transient feedback | [Example profiles](../Tools/StudioExampleProfiles.luau) |
| Presentation | Layout, spacing, heading preference, title placement, separator switches, dock placement, page alignment and style, picker menu, font choices and effects | Temporary drag previews and compact fallbacks | [Presets](../Tools/StudioPresets.luau), [holders](../Tools/StudioPageHolders.luau), [effects](../Tools/StudioSurfaceEffects.luau) |
| Navigation | Selected pages where enabled, dock dimensions and permitted positions | Search queries, open overlays and scroll gestures | [Direct tabs](../Tools/StudioTabs.luau), [subtab drag](../Tools/StudioSubtabDrag.luau), [search](../Tools/StudioSearch.luau) |
| Shortcuts and panels | Bound keys, modes and supported panel preferences | Capture sessions and held keys | [Coverage](../Tools/StudioCoverage.luau) |
| Reconstructed UI | Matching stable IDs, selected types and motions with design export enabled | Callbacks and inline hooks remain in source | [Design regression](../Tools/StudioDesignRegression.luau), [persistence](../Tools/StudioPersistence.luau) |

## Settings coverage

The [Settings interaction test](Results/StudioSourceChecks.json) records its results under `tests.InteractionReview.feedback`. It compares the percentage menu, exact input and numeric slider against a single layout field through save and reload. It also interrupts a group transition and verifies animation cleanup when motion turns off.

[Construction timing](../Tools/StudioConstruction.luau) compares direct and deferred page declarations, checks that the second page builds once, and verifies value retention on return. [Settings review](../Tools/StudioSettingsReview.luau) checks recovered title and footer space, a fresh load with both switches off and four vertical docks with optional brand and account blocks.

[Settings review](../Tools/StudioSettingsReview.luau) exercises column filtering and callbacks, section titles, preset arrangement, six sidebar switches, footer labels and six window effect overrides. A fresh window restores the saved profile before its Settings pages open. [Customization](../Tools/StudioCustomization.luau) checks individual insets, layout-only application, moving the shortcuts to the page row, visiting Profiles and returning to the original subtab. Control padding is keyed by stable ID. The title badge, footer row, footer icon and labels are saved independently. Hiding both footer details removes the row from the rendered layout. The selected editor result, search text and grouped action presses are temporary. Presets supply starting geometry and typography. Changes to the resulting preferences remain editable.

## Navigation and color picker coverage

[Window movement](../Tools/StudioWindowDrag.luau) checks both title positions, the compact grip, page titles, toolbar exclusions and position restoration. The Studio pointer sweep covered all 20 layout modes, all 20 presets, a registered layout and an inline layout. The [release checklist](Checks.md#verify-window-dragging-in-every-layout) requires named results for each.

[Header styles](../Tools/StudioHeaderStyles.luau) checks category headings, monogram, title parent, separator switches and rounded section treatments. [Inline tabs](../Tools/StudioInlineTabs.luau) checks filter takeover, drag targets, overflow and three alignments across both page positions. [Picker popups](../Tools/StudioPickerPopups.luau) checks 1,100 menu, editor and order combinations, plus 33 constrained openings. The color picker motion sample opened 88 additional menus independently of the design counts below.

## Per-example results

The first three result columns cover the direct examples. The last column shows separate design and motion coverage from the unchanged [comparison scripts](../Examples/Comparisons). [StudioExamples](../Tools/StudioExamples.luau) exercised the 27 family tests. The combined Animations script was measured separately. A dash marks a topic without a comparison. Read-only controls and layout preferences can report zero editable values.

| Example | Saved entries | Changed | Temporary | Design instances |
| --- | ---: | ---: | ---: | ---: |
| [Addons](../Examples/Components/Addons.client.luau) | 2 | 1 | 9 | – |
| [Animations](../Examples/Components/Animations.client.luau) | 2 | 2 | 0 | 2002 |
| [Appearance](../Examples/Components/Appearance.client.luau) | 0 | 0 | 61 | – |
| [BarChart](../Examples/Components/BarChart.client.luau) | 1 | 0 | 0 | 128 |
| [BindTable](../Examples/Components/BindTable.client.luau) | 0 | 0 | 3 | 128 |
| [Button](../Examples/Components/Button.client.luau) | 0 | 0 | 1 | 176 |
| [Buttons](../Examples/Components/Buttons.client.luau) | 1 | 1 | 16 | 176 |
| [Checkbox](../Examples/Components/Checkbox.client.luau) | 1 | 1 | 0 | 176 |
| [ChipDropdown](../Examples/Components/ChipDropdown.client.luau) | 1 | 0 | 0 | 176 |
| [ColorPicker](../Examples/Components/ColorPicker.client.luau) | 1 | 1 | 0 | 160 |
| [Confirmation](../Examples/Components/Confirmation.client.luau) | 1 | 1 | 0 | – |
| [Console](../Examples/Components/Console.client.luau) | 2 | 0 | 7 | – |
| [Curve](../Examples/Components/Curve.client.luau) | 1 | 0 | 0 | 128 |
| [DataTable](../Examples/Components/DataTable.client.luau) | 1 | 0 | 0 | – |
| [DecimalSlider](../Examples/Components/DecimalSlider.client.luau) | 3 | 3 | 0 | 352 |
| [DesignProfile](../Examples/Components/DesignProfile.client.luau) | 2 | 2 | 4 | – |
| [Disclosure](../Examples/Components/Disclosure.client.luau) | 2 | 0 | 1 | – |
| [Divider](../Examples/Components/Divider.client.luau) | 0 | 0 | 3 | 128 |
| [Dock](../Examples/Components/Dock.client.luau) | 0 | 0 | 4 | – |
| [DockLock](../Examples/Components/DockLock.client.luau) | 0 | 0 | 4 | – |
| [Dropdown](../Examples/Components/Dropdown.client.luau) | 1 | 0 | 0 | 176 |
| [FontPicker](../Examples/Components/FontPicker.client.luau) | 0 | 0 | 5 | 352 |
| [IconStrip](../Examples/Components/IconStrip.client.luau) | 1 | 0 | 0 | 128 |
| [Input](../Examples/Components/Input.client.luau) | 1 | 1 | 0 | 176 |
| [ItemGrid](../Examples/Components/ItemGrid.client.luau) | 1 | 0 | 0 | 128 |
| [Keybind](../Examples/Components/Keybind.client.luau) | 0 | 0 | 2 | – |
| [KeybindPanel](../Examples/Components/KeybindPanel.client.luau) | 0 | 0 | 2 | – |
| [Label](../Examples/Components/Label.client.luau) | 0 | 0 | 1 | – |
| [LayoutPolicy](../Examples/Components/LayoutPolicy.client.luau) | 3 | 2 | 0 | – |
| [ListBox](../Examples/Components/ListBox.client.luau) | 1 | 0 | 0 | – |
| [Navigation](../Examples/Components/Navigation.client.luau) | 2 | 2 | 3 | – |
| [Notification](../Examples/Components/Notification.client.luau) | 0 | 0 | 2 | – |
| [NotificationPicker](../Examples/Components/NotificationPicker.client.luau) | 0 | 0 | 2 | – |
| [Onyx](../Examples/Components/Onyx.client.luau) | 41 | 28 | 4 | – |
| [PagedDropdown](../Examples/Components/PagedDropdown.client.luau) | 1 | 0 | 0 | 176 |
| [PageHolders](../Examples/Components/PageHolders.client.luau) | 2 | 2 | 30 | – |
| [PageMotion](../Examples/Components/PageMotion.client.luau) | 0 | 0 | 3 | – |
| [Paragraph](../Examples/Components/Paragraph.client.luau) | 0 | 0 | 4 | – |
| [Popup](../Examples/Components/Popup.client.luau) | 3 | 1 | 0 | – |
| [Profiles](../Examples/Components/Profiles.client.luau) | 1 | 1 | 1 | – |
| [Progress](../Examples/Components/Progress.client.luau) | 1 | 1 | 1 | 144 |
| [RangeSlider](../Examples/Components/RangeSlider.client.luau) | 1 | 1 | 0 | 176 |
| [Resize](../Examples/Components/Resize.client.luau) | 0 | 0 | 6 | – |
| [ScalePicker](../Examples/Components/ScalePicker.client.luau) | 0 | 0 | 2 | 176 |
| [Search](../Examples/Components/Search.client.luau) | 7 | 7 | 2 | – |
| [Section](../Examples/Components/Section.client.luau) | 0 | 0 | 2 | 240 |
| [SectionTabs](../Examples/Components/SectionTabs.client.luau) | 2 | 2 | 0 | 240 |
| [Segments](../Examples/Components/Segments.client.luau) | 1 | 0 | 0 | 128 |
| [Settings](../Examples/Components/Settings.client.luau) | 1 | 1 | 2 | – |
| [Slider](../Examples/Components/Slider.client.luau) | 1 | 1 | 0 | 176 |
| [SurfaceEffects](../Examples/Components/SurfaceEffects.client.luau) | 6 | 5 | 8 | – |
| [Switch](../Examples/Components/Switch.client.luau) | 1 | 1 | 0 | 160 |
| [TabsOnly](../Examples/Components/TabsOnly.client.luau) | 3 | 3 | 1 | – |
| [TextArea](../Examples/Components/TextArea.client.luau) | 1 | 0 | 1 | – |
| [ThemePicker](../Examples/Components/ThemePicker.client.luau) | 0 | 0 | 5 | 336 |
| [Toggle](../Examples/Components/Toggle.client.luau) | 2 | 1 | 0 | 336 |
| [ToggleGroup](../Examples/Components/ToggleGroup.client.luau) | 3 | 3 | 0 | 336 |
| [Tokens](../Examples/Components/Tokens.client.luau) | 2 | 2 | 1 | – |
| [VariantDefaults](../Examples/Components/VariantDefaults.client.luau) | 22 | 22 | 22 | – |
| [Visibility](../Examples/Components/Visibility.client.luau) | 0 | 0 | 2 | – |
| [Watermark](../Examples/Components/Watermark.client.luau) | 1 | 1 | 1 | – |
| [Window](../Examples/Components/Window.client.luau) | 0 | 0 | 1 | – |

The test harness exercised the Studio client with simulated viewport sizes and disposable local adapters. Real-device touch, gamepad navigation and published DataStore access require separate integration runs. A passing geometry check does not establish that every color, contrast or subjective design decision is correct.
