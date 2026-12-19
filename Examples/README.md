# Leny UI examples

The [main example](LenyMainExample.rbxmx) and [window example](Components/Window.client.luau) inherit the library’s 840 × 660 Classic size and window shadow. Both fit smaller viewports. The main example opens on Components. The other tabs are Variants, Profiles and Settings. Choose **Settings → Appearance → Effects → Reset window effects** to restore the example’s shadow. Use **General → Window → Reset layout** to restore the starting size and position.

The main example starts with Classic, the **Default** palette and smooth dragging at 110 ms. Open **Effects → Section shadow** and check the 6 px blur, 2 px offset and zero spread. Try Light and Midnight, then return to Default. A custom blur should stay in place until you reset it. **Layout & style** offers ten presets and ten choices each for layout and style. Compare the palettes under **Settings → Appearance → Colors → Theme Preset**. Controls start at 16 px. Try changing their size in **Typography**, then reset the role.

Use the examples to test a control in Studio, integrate it into an experience or specify the appearance of a custom library.

- **Using Leny UI directly** — Start with the [main example](LenyMainExample.rbxmx) or [one component](#try-a-single-component). Copy the relevant declaration and callback into your existing window.
- **Building a library with AI** — Compare the [designs and motion settings](#compare-designs-and-motion), then give your assistant the selected IDs and expected behaviors. Follow the [AI development guide](../AI-GUIDE.md) to make the selected designs your project defaults.

[Complete interfaces](#explore-complete-interfaces) · [Component index](#component-index) · [Adapt an example](#adapt-an-example)

## Performance checks

Scroll a long dropdown to its last item, filter it, and select again. Open the same picker twice after canceling an edit. In MainExample or Gallery, edit the first **Test motion** page, visit two other motions and return. The original edits should still be present. Export a profile with and without design data, then compare the JSON. See [repeatable Studio checks](../Documentation/Checks.md#performance-and-recycling).

## Profile checks

Use the [fresh-window check](../Documentation/Checks.md#reopen-each-sample) for both the direct examples and the comparison scripts. **Appearance** opens Layout & style on first use and honors an autoloaded destination. **Console** creates Studio only for an empty store. Comparison selectors and replay commands stay temporary. Choose a design by copying the displayed snippet into your own control declaration.

## Mobile control tests

Run [StudioMobileControls](../Tools/StudioMobileControls.luau) for a touch page with a checkbox, toggle, slider, range, dropdown, color picker, text field, button and scrolling list. Follow the [mobile test steps](../Documentation/Checks.md#mobile-control-test) to verify input and reload a disposable profile.

## Custom views and animated colors

In the main example, open **Components → Custom views**. Click the badge to change its saved state. Open **Motion** beside Pulse to enable playback. Click any keyframe to change its tint and transparency, then apply or cancel. Reset the sequence with Reset. In Settings, use **Color preferences → Play animated colors** to pause the window. The Classic layout and ordinary static swatches remain the defaults.

## Direct and deferred controls

- **Direct** — [Slider](Components/Slider.client.luau) creates its section with `Tab:createSection(...)`, adds a slider and mounts the window. [TabsOnly](Components/TabsOnly.client.luau) shows multiple tabs without subtabs.
- **Deferred** — [Navigation](Components/Navigation.client.luau) creates General and Notes directly. Layout passes `build = function(page) ... end` to `Tab:createSubTab`. The first visit creates the slider. Later visits reuse it. Keep one mount call and keep profile operations outside the callback.

Try **Workspace → Layout**, change **Spacing**, visit **Notes** and return. Switch to **General** and save a named profile. In a fresh window with that profile available, load it before opening Layout. Check that Spacing restores when you first visit the page. See [direct declarations](../Documentation/Components.md#creating-controls-directly) and the [optional callback](../Documentation/Components.md#large-page-lists).

## Layout and picker examples

For a grouped rail, choose **Onyx** in **Settings → Appearance → Layout & style**. To keep the current preset, open **Appearance → Header → Grouped sidebar** and set **Tab labels** to **Grouped**. The additional Navigator preset is available through `Window:setLayoutPreset("Navigator")`. [Navigation](Components/Navigation.client.luau) shows how to provide the rail initials, subtitle, category labels and indented rows. [PageHolders](Components/PageHolders.client.luau) includes a dropdown selector and a holder that fits the visible labels. [ColorPicker](Components/ColorPicker.client.luau) shows a theme color and a reordered editor. [Compare picker designs](Comparisons/ColorPicker.client.luau) to explore all popup styles and animations.

## Personalize the main window

Studio examples of [header settings](../Documentation/Images/ReleaseHeader.jpg), [search](../Documentation/Images/ReleaseSearch.jpg) and [page filtering](../Documentation/Images/PageFilter.jpg).

Choose **Settings → General → Window → UI scale** or type `113%` into **Exact scale (%)**. Press Enter and try a profile reload. The [ScalePicker sample](Components/ScalePicker.client.luau) shows the dropdown and exact field. Use the [scale comparison](Comparisons/ScalePicker.client.luau) for slider designs. Hover a switch or checkbox caption and check that its outline clears when you leave the page.

Under **Settings → Appearance → Header → Subtab holder**, choose **Dot** and adjust **Indicator dot gap**. Turn on **Expand groups when they fit**. Expand the window until all Appearance pages fit in one row, then narrow it until the Appearance menu returns. Confirm the same page stays active. Compare General with Appearance. Both should use the same font. Open **Header → Icon spacing** to set the distance between icons and labels. In **General → Window**, turn **Lock tabs and subtabs** on and off. In **Appearance → Motion**, try Adaptive, Lift and Glide, then save and reload a profile.

Drag the **six-dot grip** above the subtab list into the page. Drag it from the right end of the page row back to the icon bar. Watch the target highlight and release there. Press **Esc** to cancel. In **Settings → Appearance → Header → Subtabs**, choose **Page** or **Dock** to make the same change. Leave **Align to sections** on and adjust **Spacing → Page margins** to move the holder and section edges together. Editing the side margins or width switches to manual sizing. Adjust top and bottom, radius, height, inner padding and button gap independently. Switch to Dock to test side width and top or bottom height. Toggle **Show config icon** to show or hide the folder button and check the title width. Use **Color picker** to move a block and click a sample swatch. Use **Motion** to compare feedback, popups, window and page transitions. Save in **Profiles**, change a preference, then reload it.

## Try a single component

Import [LenyExamples.rbxmx](LenyExamples.rbxmx) into **StarterPlayer → StarterPlayerScripts**. Expand **LenyExamples**. The folder contains the library and 66 disabled LocalScripts. Enable one script and press **Play**. Stop Play before changing scripts. Disable other examples to avoid overlapping windows and shortcuts.

To run a file directly, put [Leny.rbxmx](../Leny.rbxmx) in **ReplicatedStorage** and copy one script from [Components](Components) into a LocalScript in **StarterPlayerScripts**.

If you already have a window, copy the relevant control call into your section. For example, the [checkbox script](Components/Checkbox.client.luau) uses `Section:createCheckbox(...)`. Keep your existing mount call. The control inherits the library’s design and animation.

## Compare designs and motion

![Original checkbox designs in Studio](../Documentation/Images/CheckboxExample.jpg)

The 29 [comparison scripts](Comparisons) are optional. For example, run [Checkbox](Comparisons/Checkbox.client.luau) as a separate LocalScript with Leny in **ReplicatedStorage**. The **Usage** page gives context for the controls being tested. Choose **All types** to view the designs with type 1 first. Select **0 Instant**, **1 Ease**, **2 Spring**, **3 Pop**, **4 Bounce**, **5 Sweep** or **6 Turn** in the page list to test that motion on all available designs. Each comparison file declares its own test controls. The [combined animations comparison](Comparisons/Animations.client.luau) creates each large motion page on its first visit.

| What to test | How to test it |
| --- | --- |
| Checkboxes, switches, sliders, ranges and progress | Use **Replay all**. Dragging a slider tracks the pointer directly. Replay animates its value instead. |
| Color pickers and dropdowns | Open each swatch or menu. Apply a color or choose an item, then try another motion. |
| Inputs and buttons | Click into each field or press each button. |
| Sections and dividers | Use **Replay title** or **Replay all** on a motion page. These effects preview static artwork in the example only. |
| Luau options | On supported pages, choose a design under **Use in code**. The line below gives its settings. For example, checkbox 4 on Spring shows `type = 4, animation = 2`. |
| Saved values | Change an editable control and save a profile. Change it again, load the profile and revisit its page. Each page has independent IDs. Code pickers are temporary. |

The [short animation example](Components/Animations.client.luau) applies Spring to one toggle and Instant to one slider. For the complete set, open **Variants → Test motion** in the main example. The reduced motion preference can suppress feedback.

## Explore complete interfaces

| Studio model | Source | Try this |
| --- | --- | --- |
| [Main window](LenyMainExample.rbxmx) | [MainExample](MainExample.client.luau) | Start on **General** with type 1 defaults. Choose **Actions → Browse variants** to compare 356 designs and seven motion settings. Open **Settings → Appearance → Layout & style** for the ten preset buttons. |
| [Gallery](LenyGallery.rbxmx) | [Gallery](Gallery.client.luau) | Open every color editor, compare dropdowns and switch the layout without losing the current controls. |
| [Design showcase](LenyDesignShowcase.rbxmx) | [DesignShowcase](DesignShowcase.client.luau) | Try a playback mixer, grouped buttons, a sortable table and a live progress display. |

Each model above includes its own module. Import just one into **StarterPlayerScripts** and press **Play**.

The [Console window](LenyConsole.rbxmx) is a separate example with independent scrolling, a searchable material grid and a curve editor. Its [source](Components/Console.client.luau) uses a session store.

## Adding a feature

Add or update a runnable script in `Examples/Components/`, its entry in the [component index](#component-index) and the [component API](../Documentation/Components.md). Show what changes, which values survive a reload and which reset. Keep comparison loops, motion pages and replay controls in `Examples/Comparisons/`. Rebuild the example bundle and run the changed script in Studio. Follow the [feature checklist](../Documentation/Checks.md#when-a-feature-changes) for optimization and regression tests.

## Adapt an example

For direct integration, keep the application’s existing window, tab and mount call. Copy the control declaration into your section and adapt its callback. For a custom library, follow these steps to make the design reusable across windows.

1. Choose the [designs](../Documentation/Variants.md) the project needs. The [generator](../Documentation/QuickStart.md#select-a-reference-design) accepts a selection such as `--only "Checkbox=12;Dropdown=3"`.
2. Keep `type` out of ordinary declarations. The first selected number in each family becomes the project default. In this example, checkboxes use 12 and dropdowns use 3.
3. Use stable control IDs. Preview a change, save it in **Profiles**, change it again and reload. A saved action never replays. The [design profile sample](Components/DesignProfile.client.luau) demonstrates how to rebuild geometry before restoring values.
4. Rebuild a generated project's optional examples folder with `node build.mjs --examples`. The samples remain separate from the runtime module. Keep the gallery in the DevKit unless the application requires a browser.

See the [component API](../Documentation/Components.md), [test guide](../Documentation/Checks.md) and [Studio results](../Documentation/StudioResults.md).

## Compare navigation and effects

In the full kit, start with **PageHolders** for the 26 page styles, Left, Center and Right alignment, and the shared title row and **SurfaceEffects** to apply a shadow or glow to one control family. Try a theme change and reload a saved profile. **Appearance** exposes the same settings in the main window. The individual component scripts use the enabled IDs in the source library, so a focused project can keep its own defaults.

## Editing and docking

In [LenyMainExample](LenyMainExample.rbxmx), start on **Components → General**. The example opts in to movable sections. The six-dot handle in each section title moves the card. The navigation handle moves the subtab list.

1. Open **Section layout** in Actions or from the subtab list. Drag Mix above Playback. Move it across to the other column. Drop a grip outside the content to float the section. Right-click its grip to return it.
2. Use **Move a section** to select a card and try Left, Right, Float and Return. The two instruction and action cards stay docked. Lock and Unlock affect the whole window. Reset all restores section placement across pages. The same lock and reset are in **Settings → General → Window**.
3. From General, open **Curve editor**. Drag a point, edit X and Y, cycle the segment easing, add or remove a point and use Undo or Redo. The upper plus expands the graph. Choose **Plot curve** to resample nine points. **Add sample** appends an input and output pair to a rolling 24-sample chart. Drag the chart cursor to read the values.
4. Save a named profile. Change positions and graph values, then load the profile. Check card positions, lock, control values, curve points, easing and the chart cursor. The action target, undo history and sample buffer are temporary. Use **Plot curve** to regenerate the chart from the restored points.

## Panel and overlay examples

- Open **Variants → Explore → Panel tabs** in the main example. Select Motion, change the speed and reopen a saved profile. The four designs share tab hit targets and preserve the selected content. Under **Tab indicators** try Beveled cap and Side brackets on the page.
- Run [Keybind](Comparisons/Keybind.client.luau) for all four styles and seven motion choices. Bind a shortcut, open its options and turn off Show in list. The shortcut should still work.
- Run [Color picker](Comparisons/ColorPicker.client.luau) for swatch styles and editor layouts. Menus 12 and 13 include keyframe controls when motion is enabled.
- Run [Watermark](Components/Watermark.client.luau) to try the beveled overlay and title highlight. In the full example choose **Settings → General → Title and watermark** to change the live fields and the title effect. Classic starts with a stationary title.

## Component index

### Graphs and movable sections

For smaller examples, import the following scripts with the library.

| Example | Exercise |
| --- | --- |
| [Graph](Components/Graph.client.luau) | Drag, enter exact coordinates, change easing and undo. |
| [LineChart](Components/LineChart.client.luau) | Scrub the cursor and append paired samples. |
| [SectionDock](Components/SectionDock.client.luau) | Drag the grip, move between columns, float, lock in Settings and reset. |

### Design and behavior

| LocalScript | What to try |
| --- | --- |
| [VariantDefaults](Components/VariantDefaults.client.luau) | Inspect the active catalog and compare the inherited selection with an enabled row override. |
| [Animations](Components/Animations.client.luau) | Toggle playback to see Spring and drag the Instant slider. |
| [LayoutPolicy](Components/LayoutPolicy.client.luau) | Resize across the breakpoint. Wide windows use unequal columns and narrow windows stack the cards. |
| [Tokens](Components/Tokens.client.luau) | Edit the token table and restart. Geometry, theme colors and the saved slider value are independent. |
| [DesignProfile](Components/DesignProfile.client.luau) | Save a snapshot, change both fields and rebuild. The new window recovers its design and values. |
| [Profiles](Components/Profiles.client.luau) | Save a named profile, move the slider, then load it. Keep the slider ID stable when editing its label. |

### Numbered controls and sections

| LocalScript | What to try |
| --- | --- |
| [Checkbox](Components/Checkbox.client.luau) | Click the label or mark and read the boolean in Output. |
| [Switch](Components/Switch.client.luau) | Turn playback on or off and check Output. |
| [Dropdown](Components/Dropdown.client.luau) | Select Low, Medium or High and check Output. |
| [ColorPicker](Components/ColorPicker.client.luau) | Set an accent, reorder the editor and use Motion to edit the three-keyframe Pulse. |
| [Renderer](Components/Renderer.client.luau) | Toggle the status badge and try a custom button view with a standard callback. |
| [Button](Components/Button.client.luau) | Press Apply and check Output. |
| [Input](Components/Input.client.luau) | Commit a display name before saving. The length limit applies to the entered value. |
| [Slider](Components/Slider.client.luau) | Move Volume and check the value printed by its callback. |
| [RangeSlider](Components/RangeSlider.client.luau) | Drag a handle and read the two limits in Output. |
| [Progress](Components/Progress.client.luau) | Move Amount and watch the progress bar follow it. |
| [Divider](Components/Divider.client.luau) | Separate two labels with a divider. |
| [Section](Components/Section.client.luau) | Resize the window to compare two columns with a stack. Each section has its own presentation. |

### Choices and collections

| LocalScript | What to try |
| --- | --- |
| [Toggle](Components/Toggle.client.luau) | Change Highlight and try the color swatch. |
| [ToggleGroup](Components/ToggleGroup.client.luau) | Turn off Sound, then restore it. Branch visibility follows the parent while children keep their values. |
| [Addons](Components/Addons.client.luau) | Use the button rows and column to adjust Level inside Effects. The parent and each add-on need separate, stable flags. |
| [Popup](Components/Popup.client.luau) | Open the add-ons and move the slider. The nested control keeps its own value when the popup closes. |
| [Disclosure](Components/Disclosure.client.luau) | Change the angle and close the menu. Its child flag identifies the choice across loads. |
| [ChipDropdown](Components/ChipDropdown.client.luau) | Select chips from both groups. The callback receives one list of selected values. |
| [PagedDropdown](Components/PagedDropdown.client.luau) | Choose items on both pages. The callback receives all selections, including the hidden page. |
| [ListBox](Components/ListBox.client.luau) | Filter the destinations and select a row. |
| [DataTable](Components/DataTable.client.luau) | Sort the Stops column and select a route. Keep row keys stable when the display order changes. |
| [DecimalSlider](Components/DecimalSlider.client.luau) | Drag both handles. Each boundary snaps to the configured step independently. |
| [Buttons](Components/Buttons.client.luau) | Try rows, a vertical stack and unequal columns. Filter by one button, clear the filter and reload the saved slider value. |
| [Confirmation](Components/Confirmation.client.luau) | Cancel a change, then accept it. Only a confirmed user action should change the lock. |

### Navigation and window settings

| LocalScript | What to try |
| --- | --- |
| [Window](Components/Window.client.luau) | Start at 840 × 660. Add `sizeX = 720` in the constructor and verify the preferred height stays at 660. Hide the window and use its shortcut to reopen it. |
| [Settings](Components/Settings.client.luau) | Open General → Keybinds. Try Hide UI and Right Shift, then cancel and confirm Destroy UI. Set `builtIn = false` to try the custom confirmation button. |
| [Navigation](Components/Navigation.client.luau) | Compare direct calls on General with the optional `build` callback on Layout. Change Spacing, leave and return. |
| [SectionTabs](Components/SectionTabs.client.luau) | Switch between Sound and Display. Display opens first. |
| [Search](Components/Search.client.luau) | Click Filter, check Slider and Checkbox together and select Done. Clear with ×. Try Ctrl+F to find controls across pages. |
| [Tabs only](Components/TabsOnly.client.luau) | Declare sections on a main tab. Search for Outline to jump to another tab, then save a profile. |
| [Dock](Components/Dock.client.luau) | Float the navigation and change its position. Docking changes navigation placement within the layout. |
| [DockLock](Components/DockLock.client.luau) | Drag the window with the navigation locked. Unlock the grip to move navigation separately. |
| [Resize](Components/Resize.client.luau) | Choose **Compact layout** (560 × 450), save a profile, then choose **Reset layout** (840 × 660). Reload the compact profile. Compare Classic and Onyx and drag the title in each position. Hide the top bar, drag the bottom center grip and resize from the lower-right corner. Repeat with phone and tablet touch input, rotate and reload the saved position and size. |
| [ScalePicker](Components/ScalePicker.client.luau) | Choose a preset or enter an exact percentage. |
| [PageMotion](Components/PageMotion.client.luau) | Choose a transition, then open Preview. Page motion is independent of control animation numbers. |
| [Visibility](Components/Visibility.client.luau) | Try Zoom, Fade and a slide. Reverse a hide with Right Shift or tap Show UI on touch screens. |

### Text, theme and feedback

| LocalScript | What to try |
| --- | --- |
| [Label](Components/Label.client.luau) | Replace the text through the handle. Recompute status labels from application state after loading. |
| [Paragraph](Components/Paragraph.client.luau) | Expand the popup text and resize the window. The next row should remain below the wrapped paragraph. |
| [TextArea](Components/TextArea.client.luau) | Enter several lines and commit the note. |
| [ThemePicker](Components/ThemePicker.client.luau) | Choose a theme, then change one navigation color. |
| [FontPicker](Components/FontPicker.client.luau) | Choose a label role before editing its font. Reset the role to inherit the window font again. |
| [Notification](Components/Notification.client.luau) | Press the button twice to see how timed notifications stack and expire. |
| [NotificationPicker](Components/NotificationPicker.client.luau) | Change the message position, then move the window to compare the two coordinate spaces. |
| [Watermark](Components/Watermark.client.luau) | Edit the caption and drag the watermark. |
| [Keybind](Components/Keybind.client.luau) | Press K, then rebind it in the row. Keep global shortcuts available before opening deferred pages. |
| [KeybindPanel](Components/KeybindPanel.client.luau) | Minimize the shortcut list, then hide and show it. Visibility and minimization are separate preferences. |

## Interactive examples

| Sample | Try it |
| --- | --- |
| [Segments](Components/Segments.client.luau) | Select Near, Mid or Far and watch the active selection move. |
| [IconStrip](Components/IconStrip.client.luau) | Choose an icon or replay the selection movement. |
| [Curve](Components/Curve.client.luau) | Drag the handles, then replay a change to the whole curve. |
| [ItemGrid](Components/ItemGrid.client.luau) | Search finishes, change pages and replay a tile selection. |
| [BarChart](Components/BarChart.client.luau) | Select a bar, then replay a data update. Profiles store the selected ID. |
| [BindTable](Components/BindTable.client.luau) | Register two keys, then change an assignment in the shortcut table. |
| [Console](Components/Console.client.luau) | Try split scrolling, quick configurations, appearance controls and shortcuts. |
| [Onyx](Components/Onyx.client.luau) | Compare Onyx, Cobalt, Jade, Slate and Dusk. Under Header, hide the title icon and user row. Check that the list expands. Save a profile, restore the defaults and load the profile. Try the user icon and labels independently. |
| [Page holders](Components/PageHolders.client.luau) | Try all 26 styles. Compare Dot (9) beside the label with Center dot (15) below it. Use **Adjust size and padding** to switch automatic expansion off. Open Display or Audio from Preferences. Restore expansion and check both pages reappear in a wide row. Save and reload the dot gap and group choice. |
| [Surface effects](Components/SurfaceEffects.client.luau) | Open **Edit effects → Section shadow**. Change opacity, blur, offset and spread. Reset the section shadow and check that the window stays unchanged. Compare **Shorter shadow** (14 px blur) and **Automatic blur** (26 px in Classic). Save the shorter shadow and reload it after restoring the defaults. Check that control effects stay independent. |
| [Appearance](Components/Appearance.client.luau) | Keep Classic and apply the Onyx layout only. Hide the top bar and adjust one control in Spacing. Reload the profile and verify the same ID. |

## Navigation and color examples

In the main example, open **Variants → Explore → Tab indicators** to compare marks directly. Use the [page holder example](Components/PageHolders.client.luau) to try all 24 styles, placement and alignment options. The [theme example](Components/ThemePicker.client.luau) demonstrates Light, Midnight and a different random palette. In **Settings → Appearance → Header** you can also hide the sidebar badge or set an image asset ID.
