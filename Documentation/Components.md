# Component API

[Component index](#component-index) · [Design settings](#design-settings) · [Dock lock](#dock-lock) · [Profiles](#what-a-profile-restores) · [Library source](../Framework/Library.luau) · [Runtime flow](Flow.md)

## Start in Roblox Studio

Use the same API for an application built directly with Leny UI and for an independent library created with the DevKit. Each library supplies its own module name and design defaults. In the examples below, `UI` refers to the required module and `window` to the result of `UI.new()`.

Import **Leny.rbxmx** into **ReplicatedStorage**. Require the module from a LocalScript in **StarterPlayer → StarterPlayerScripts**. Declare all initial tabs, sections and controls before calling `mount()`. Control constructors return handles for subsequent updates.

```luau
local UI = require(game:GetService("ReplicatedStorage"):WaitForChild("Leny"))
local window = UI.new({title = "User Interface"})
local page = window:createTab({text = "Components"}):createSubTab({text = "General"})
local group = page:createSection({text = "Controls"})
local slider = group:createSlider({
    text = "Slider", id = "buttons.slider", default = 40,
    callback = function(level) print(level) end,
})
window:mount()
slider:set(75)
```

## Runtime validation and diagnostics

[Validate.luau](../Framework/Modules/Validate.luau) checks options and values at runtime. A slider accepts a finite number. A range slider accepts a pair of finite numbers. Errors include the operation and control ID when available. A failed callback retains its traceback. Check the first matching error in Output.

Run one LocalScript at a time. For a single page, create a tab, call `Tab:createSection(...)`, then add the control. The sample ends with `Library:mount()`. If you already have a window and a section, copy only the relevant declaration and callback. The examples use the library beside the script or in ReplicatedStorage.

## Editing graphs and sections

### Movable sections

Set `sectionDocking = true` on a window or `dockable = true` on a single page section. Both are opt-in. Set `dockable = false` for fixed cards. Use unique section IDs across pages. For a deferred opt-in section, use `showSectionLock = true` on the window to expose Settings controls before opening its page.

- Drag the grip between columns or into a different position. The insertion marker previews the drop. Drag outside the content to float. Right-click the grip to return to the declared position.
- `section:dock("Right", 1)` inserts at a one-based index. Omit the index to append. Logical left and right columns share one rendered column on narrow screens.
- `section:float(.8, .2)` uses fractions of the available viewport travel. `section:placement()` returns side, order and optional x and y. Call `section:resetDock()` for a single card.
- `Library:setSectionsLocked(true)` hides the grip. Programmatic changes remain available. `Library:resetSectionLayout()` restores the declared order. Profiles store placement, visibility of the grips and order. Use `save = false` on a section to omit its own placement. The controls retain their independent save options.

Unchanged positions use the declaration order and take no per-card space in a profile. Moved cards retain their positions when a motion preview unloads. A global reset clears pending placements for unopened pages as well. Assign stable IDs to sections whose labels may change. Use `dockable = false` on instructions or actions that must stay docked.

### Graphs

`Section:createGraph(options)` and `Section:createCurve({advanced = true, ...})` share the editable graph. The original curve still accepts a numeric list and supports the existing fixed horizontal positions. In the editor, provide 2 to 16 records in `points`, each with x, y and an optional outgoing style. Or provide an evenly spaced numeric `default`. Use normalized ascending X from 0 to 1 with fixed horizontal endpoints. Y uses min, max and an optional positive step. The defaults span 0 to 1.

Drag a point to move it, click the style to cycle easing, or type X and Y. The last point controls the preceding segment's easing selector. The upper plus expands the plot. The lower plus adds a midpoint and the minus removes an interior point. Undo and redo retain 32 edits in memory. A drag creates one history entry.

`graph:getPoints()` returns an independent list. `setPoints(points)`, `setPoint(i,x,y)`, `addPoint(x,y)`, `removePoint(i)` and `setEasing(i,style)` accept an optional final silent flag. Use `sample(x)`, `setExpanded(boolean)`, `undo()` and `redo()` for playback and editing. Styles are Linear, Sine, Quad, Cubic, Quart, Quint, Back, Bounce, Circular, Elastic, Exponential and Step. Callbacks receive a copy and the control. Positions and easing survive a profile reload. Expansion, selection and undo history are transient.

`Section:createLineChart({text = "History", series = ...})` accepts one to four lines with a name, optional Color3 and equal-length numeric values. Set limit from 2 to 256, default 64. `chart:append(values)` appends one sample per line and expires the oldest. `chart:setSeries(data)` replaces the dataset. Drag the cursor or call `chart:set(x)` with a normalized position. `chart:sample(x)` interpolates each line. Profiles restore the cursor. The application owns the sample history.

## Component index

| API | Reference script | Implementation |
| --- | --- | --- |
| [Numbered designs](#numbered-designs) | [Checkbox.client.luau](../Examples/Components/Checkbox.client.luau) | [Toggle.luau](../Framework/Components/Toggle.luau) |
| [Numbered designs](#numbered-designs) | [Switch.client.luau](../Examples/Components/Switch.client.luau) | [Toggle.luau](../Framework/Components/Toggle.luau) |
| [Numbered designs](#numbered-designs) | [VariantDefaults.client.luau](../Examples/Components/VariantDefaults.client.luau) | [Variants.luau](../Framework/Modules/Variants.luau) |
| [Numbered designs](#numbered-designs) | [Animations.client.luau](../Examples/Components/Animations.client.luau) | [Effects.luau](../Framework/Modules/Effects.luau) |
| [Design settings](#design-settings) | [Tokens.client.luau](../Examples/Components/Tokens.client.luau) | [Design.luau](../Framework/Modules/Design.luau) |
| [Design settings](#design-settings) | [LayoutPolicy.client.luau](../Examples/Components/LayoutPolicy.client.luau) | [LayoutPolicy.luau](../Framework/Modules/LayoutPolicy.luau) |
| [What a profile restores](#what-a-profile-restores) | [DesignProfile.client.luau](../Examples/Components/DesignProfile.client.luau) | [DesignProfile.luau](../Framework/Modules/DesignProfile.luau) |
| [Dock lock](#dock-lock) | [DockLock.client.luau](../Examples/Components/DockLock.client.luau) | [Dock.luau](../Framework/Components/Dock.luau) |
| [Groups and section tabs](#groups-and-section-tabs) | [SectionTabs.client.luau](../Examples/Components/SectionTabs.client.luau) | [Section.luau](../Framework/Components/Section.luau) |
| [Groups and section tabs](#groups-and-section-tabs) | [ToggleGroup.client.luau](../Examples/Components/ToggleGroup.client.luau) | [Toggle.luau](../Framework/Components/Toggle.luau) |
| [Lists and tables](#lists-and-tables) | [ListBox.client.luau](../Examples/Components/ListBox.client.luau) | [ListBox.luau](../Framework/Components/ListBox.luau) |
| [Lists and tables](#lists-and-tables) | [DataTable.client.luau](../Examples/Components/DataTable.client.luau) | [ListBox.luau](../Framework/Components/ListBox.luau) |
| [Inputs and readouts](#inputs-and-readouts) | [Input.client.luau](../Examples/Components/Input.client.luau) | [Input.luau](../Framework/Components/Input.luau) |
| [Inputs and readouts](#inputs-and-readouts) | [Progress.client.luau](../Examples/Components/Progress.client.luau) | [Progress.luau](../Framework/Components/Progress.luau) |
| [Inputs and readouts](#inputs-and-readouts) | [Watermark.client.luau](../Examples/Components/Watermark.client.luau) | [Watermark.luau](../Framework/Components/Watermark.luau) |
| [Editable sliders](#editable-sliders) | [DecimalSlider.client.luau](../Examples/Components/DecimalSlider.client.luau) | [Slider.luau](../Framework/Components/Slider.luau) |
| [Window and visibility](#window-and-visibility) | [Window.client.luau](../Examples/Components/Window.client.luau) | [Window.luau](../Framework/Components/Window.luau) |
| [Default settings](#default-settings) | [Settings.client.luau](../Examples/Components/Settings.client.luau) | [Settings.luau](../Framework/Components/Settings.luau) |
| [Tabs and collapsible groups](#tabs-and-collapsible-groups) | [Navigation.client.luau](../Examples/Components/Navigation.client.luau) | [Navigation.luau](../Framework/Components/Navigation.luau) |
| [Sections](#sections) | [Section.client.luau](../Examples/Components/Section.client.luau) | [Section.luau](../Framework/Components/Section.luau) |
| [Toggle switches](#toggle-switches) | [Toggle.client.luau](../Examples/Components/Toggle.client.luau) | [Toggle.luau](../Framework/Components/Toggle.luau) |
| [Add-on popups](#add-on-popups) | [Popup.client.luau](../Examples/Components/Popup.client.luau) | [Popup.luau](../Framework/Components/Popup.luau) |
| [Add-on flags](#add-on-flags) | [Addons.client.luau](../Examples/Components/Addons.client.luau) | [Addons.luau](../Framework/Components/Addons.luau) |
| [Editable sliders](#editable-sliders) | [Slider.client.luau](../Examples/Components/Slider.client.luau) | [Slider.luau](../Framework/Components/Slider.luau) |
| [Two-handle ranges](#two-handle-ranges) | [RangeSlider.client.luau](../Examples/Components/RangeSlider.client.luau) | [RangeSlider.luau](../Framework/Components/RangeSlider.luau) |
| [Single-selection dropdowns](#single-selection-dropdowns) | [Dropdown.client.luau](../Examples/Components/Dropdown.client.luau) | [Dropdown.luau](../Framework/Components/Dropdown.luau) |
| [Paged multi-select](#paged-multi-select) | [PagedDropdown.client.luau](../Examples/Components/PagedDropdown.client.luau) | [Dropdown.luau](../Framework/Components/Dropdown.luau) |
| [Grouped chips](#grouped-chips) | [ChipDropdown.client.luau](../Examples/Components/ChipDropdown.client.luau) | [Dropdown.luau](../Framework/Components/Dropdown.luau) |
| [Nested menus](#nested-menus) | [Disclosure.client.luau](../Examples/Components/Disclosure.client.luau) | [Section.luau](../Framework/Components/Section.luau) |
| [Buttons](#buttons) | [Button.client.luau](../Examples/Components/Button.client.luau) | [Section.luau](../Framework/Components/Section.luau) |
| [Multiple button rows](#multiple-button-rows) | [Buttons.client.luau](../Examples/Components/Buttons.client.luau) | [Buttons.luau](../Framework/Components/Buttons.luau) |
| [Confirm important actions](#confirm-important-actions) | [Confirmation.client.luau](../Examples/Components/Confirmation.client.luau) | [Confirmation.luau](../Framework/Components/Confirmation.luau) |
| [Color pickers](#color-pickers) | [ColorPicker.client.luau](../Examples/Components/ColorPicker.client.luau) | [ColorPicker.luau](../Framework/Components/ColorPicker.luau) |
| [Page holders](#page-holders) | [PageHolders.client.luau](../Examples/Components/PageHolders.client.luau) | [PageTabs.luau](../Framework/Modules/PageTabs.luau) |
| [Surface effects](#surface-effects) | [SurfaceEffects.client.luau](../Examples/Components/SurfaceEffects.client.luau) | [SurfaceEffects.luau](../Framework/Modules/SurfaceEffects.luau) |
| [Theme presets and custom keys](#theme-presets-and-custom-keys) | [ThemePicker.client.luau](../Examples/Components/ThemePicker.client.luau) | [Section.luau](../Framework/Components/Section.luau) |
| [Typography by label type](#typography-by-label-type) | [FontPicker.client.luau](../Examples/Components/FontPicker.client.luau) | [Section.luau](../Framework/Components/Section.luau) |
| [Single-line labels](#single-line-labels) | [Label.client.luau](../Examples/Components/Label.client.luau) | [Label.luau](../Framework/Components/Label.luau) |
| [Paragraphs](#paragraphs) | [Paragraph.client.luau](../Examples/Components/Paragraph.client.luau) | [Label.luau](../Framework/Components/Label.luau) |
| [Dividers](#dividers) | [Divider.client.luau](../Examples/Components/Divider.client.luau) | [Divider.luau](../Framework/Components/Divider.luau) |
| [Multiline text areas](#multiline-text-areas) | [TextArea.client.luau](../Examples/Components/TextArea.client.luau) | [TextArea.luau](../Framework/Components/TextArea.luau) |
| [Built-in search](#built-in-search) | [Search.client.luau](../Examples/Components/Search.client.luau) | [Search.luau](../Framework/Components/Search.luau) |
| [Tabs only](#tabs-without-subtabs) | [TabsOnly.client.luau](../Examples/Components/TabsOnly.client.luau) | [Builder.luau](../Framework/Modules/Builder.luau) |
| [Docking and detached tabs](#docking-and-detached-tabs) | [Dock.client.luau](../Examples/Components/Dock.client.luau) | [Dock.luau](../Framework/Components/Dock.luau) |
| [Window size and position](#window-size-and-position) | [Resize.client.luau](../Examples/Components/Resize.client.luau) | [Resize.luau](../Framework/Components/Resize.luau) |
| [UI scale](#ui-scale) | [ScalePicker.client.luau](../Examples/Components/ScalePicker.client.luau) | [Section.luau](../Framework/Components/Section.luau) |
| [Keybind list and minimize button](#keybind-list-and-minimize-button) | [KeybindPanel.client.luau](../Examples/Components/KeybindPanel.client.luau) | [KeybindPanel.luau](../Framework/Components/KeybindPanel.luau) |
| [Shortcuts and modes](#shortcuts-and-modes) | [Keybind.client.luau](../Examples/Components/Keybind.client.luau) | [Keybind.luau](../Framework/Components/Keybind.luau) |
| [Notification location](#notification-location) | [NotificationPicker.client.luau](../Examples/Components/NotificationPicker.client.luau) | [Section.luau](../Framework/Components/Section.luau) |
| [Stacked notifications](#stacked-notifications) | [Notification.client.luau](../Examples/Components/Notification.client.luau) | [Notification.luau](../Framework/Components/Notification.luau) |
| [Page animation](#page-animation) | [PageMotion.client.luau](../Examples/Components/PageMotion.client.luau) | [PageMotion.luau](../Framework/Components/PageMotion.luau) |
| [Hide and show animations](#hide-and-show-animations) | [Visibility.client.luau](../Examples/Components/Visibility.client.luau) | [Visibility.luau](../Framework/Components/Visibility.luau) |
| [Saving and loading profiles](#saving-and-loading-profiles) | [Profiles.client.luau](../Examples/Components/Profiles.client.luau) | [Profiles.luau](../Framework/Components/Profiles.luau) |

## Numbered designs

See the [design catalog](Variants.md) for available types, tokens and animations. A change in appearance preserves control behavior and profile handling.

```luau
-- Keep the original card, with individual numbered controls.
local section = page:createSection({text="Controls",type=1})
local mode = section:createCheckbox({id="on",text="Enabled",type=1,animation=2})
section:createSwitch({id="live",text="Preview",type=4})
section:createColorPicker({id="accent",text="Accent",type=4,key="PrimaryColor"})
section:createDropdown({id="quality",text="Quality",type=3,list={"High","Low"}})
```

A `type` selects a numbered design. `animation` can be 0–6. The full main example sets type 1 for every family. Slider type 1 uses the stacked circle design. Dropdown type 1 uses a chevron. In a focused project, omit the type to inherit the first selected ID for that family. Check `UI.defaultTypes` for project defaults. Specify a different enabled type only where required. Use `UI.types` and `UI.animations` to inspect the active library. The window accepts `tokens`, `types`, `animation`, `saveDesign`, `designProfile` and a registered name or inline table in `layout`. Use `UI.registerLayout(name, policy)` and `window:exportDesign()` as shown in the [layout](Variants.md#layouts) and [persistence](Variants.md#save-load-and-recreate) examples.

## Design settings

Omit `sizeX` and `sizeY` to inherit the Classic dimensions. Each axis can be overridden independently. Leny starts with an 840 × 660 window with a left-hand icon rail, a 141-unit tab holder, Builder Sans, rounded cards and the charcoal Default palette. Screen fitting can reduce these dimensions. Settings and Profiles continue to use the same controls as your pages.

```luau
local Leny = require(game:GetService("ReplicatedStorage"):WaitForChild("Leny"))
local Window = Leny.new({
    title = "Project",
    layout = "Horizontal",
    design = {
        SectionPadding = 14, RowHeight = 44, ComponentSpacing = 2,
        ToggleStyle = "Checkbox", SliderStyle = "Meter",
    },
    showDockLock = true,
})
local page = Window:createTab({text = "Tools"}):createSubTab({text = "General"})
local section = page:createSection({text = "Playback"})
section:createToggle({text = "Output", id = "audio.enabled", style = "Switch"})
section:createSlider({text = "Gain", id = "audio.gain", min = 0, max = 1, step = 0.05})
Window:createProfiles()
Window:mount()
```

The [design resolver](../Framework/Modules/Design.luau) checks names and bounds before the window appears. Each window receives a frozen copy. Pass integer measurements in unscaled UI units. An explicit control `style` takes precedence over the matching window default.

| Option | Original behavior | Accepted values |
| --- | --- | --- |
| `CornerRadius` | Use each surface's own radius | 0–16 on rounded surfaces. Icons and slider handles keep their shape |
| `SectionPadding` | 12 | 6–20 horizontally inside page sections |
| `RowHeight` | 40 | 24–64 minimum. Tall and wrapped controls reserve the space they need |
| `ComponentSpacing` | 0 extra | 0–20 between visible rows |
| `BorderThickness` | 1 | 0–3 on outlines |
| `FontSize` | Sizes by role | 10–17 as a fallback. Label and player overrides win |
| `ToggleStyle` | Switch | Switch, Checkbox |
| `SliderStyle` | Stacked | Inline, Stacked, Classic, Meter |
| `RangeSliderStyle` | Stacked | Same four styles |
| `DropdownStyle` | Inline | Inline, Stacked |
| `NavigationStyle` | Sidebar | Use a name from `Leny.layouts` or a registered layout. Settings lists the subset in `Leny.appearanceChoices.layouts`. |

Choose a [built-in layout](Variants.md#layouts) or register a [layout policy](../Framework/Layouts). `layout` overrides `design.NavigationStyle`. An explicit `dock` chooses the starting edge. Sidebar preserves the authored columns. Horizontal places navigation at the top. Floating starts outside the window and fits back inside when space is tight. Minimal uses one column, omits the breadcrumb and suppresses redundant navigation on single-page tabs. Dashboard starts at the bottom and places the next section in the shorter column.

## Dock lock

Use `UI.new({dock = "Left", dockLocked = true})` to pin navigation. Windows start unlocked. Settings shows **Lock tabs and subtabs** by default. Pass `showDockLock = false` to hide the switch. Starting with `dockLocked = true` also hides it unless `showDockLock = true` is explicit. If you enable both, the dock starts locked and players can unlock it in Settings. The grip disappears, placement pickers display the locked side and `Window:setDock("Top")` returns false. A pending drag is cancelled. Dragging the title bar, resizing the window, adjusting the splitter and collapsing the sidebar remain available. Small viewports can temporarily change the rendered edge to fit.

- For an author-controlled lock, omit the player switches. Call `Window:setDockLocked(true)` to pin the current placement or `Window:setDockLocked(false)` to unlock. A profile cannot release an enforced lock.
- For player control, use **Settings → General → Window → Lock tabs and subtabs**, or use `section:createDockLock({id = "preferences.lock"})` on a custom page. Switches and placement pickers stay in sync. A profile restores the player's edge and detached coordinates before applying the player's lock. Declare the custom switch at startup if using autoload.
- Each switch represents one window preference. A player lock saves with the profile. On load, the holder moves to the saved position before the lock takes effect. For a permanent script-controlled lock, leave out both the built-in switch and custom switches. Unlock before changing the side through code. See the [complete example](../Examples/Components/DockLock.client.luau).

## Groups and section tabs

```luau
local display = page:createSection({id = "display", text = "Display", tabs = {"General", "Labels"}})
local general = display:tab("General")
local enabled = general:createToggle({id = "overlay", text = "Overlay", state = true})
local overlay = general:branch(enabled)
local details = overlay:createToggle({id = "details", text = "Details", state = true})
overlay:branch(details):createSlider({id = "opacity", text = "Opacity", default = 80})
display:tab("Labels"):createInput({id = "caption", text = "Caption", maxLength = 80})
display:selectTab("General")
```

Supply two to four distinct tab captions. Keep the section ID and captions stable. Rows placed directly on the section appear on every tab. Call `branch` on the same section or scope that created the toggle. Declare children immediately after their parent. A child is visible only when all its parent toggles are on. Hiding a row preserves its handle and value. `save = false` on the section skips the tab preference. Give individual rows their own `save = false` to omit their values.

## Lists and tables

```luau
local routes = section:createDataTable({
    id = "routes", text = "Routes", columns = {"Route", "Stops"},
    values = {{"Lake", "2"}, {"Park", "10"}, {"Bridge", "5"}},
    default = "Lake", rows = 3,
})
routes:sortBy(2, true)
local matches = routes:filter("park")
routes:set("Park")
routes:filter("")
```

`createListBox` accepts a list of nonempty strings. A table needs two to four column names and the same number of strings in every row. The first cell is a unique key. The selected key is stable across sorting and filtering. Set `""` to clear a selection. `rows` is 2–14, default 4. Use `search = false` to omit the search field. `filter(query)` searches all cells literally without regard to ASCII case and returns the match count.

Click a table header twice to reverse the order. `sortBy(column, descending)` uses a one-based column index and defaults to ascending. Fully numeric columns sort by number. Others sort by lowercase text. Equal items retain source order. `clearSort()` restores source order. Neither filtering nor sorting invokes a selection callback. Saved sort preferences use column position, so keep the column order stable across releases.

## Panel tabs and display options

The Classic defaults are unchanged. Use the full library to compare designs. In a focused library choose only the IDs needed by the reference and omit explicit type numbers where the selected default already applies.

```luau
local Library = Leny.new({
    title = "Playback", titleEffect = "Glimmer",
    watermark = true, watermarkStyle = 2,
    watermarkFields = {"FPS", "Time"},
})
local Page = Library:createTab({text = "Playback"})
local Panel = Page:createSection({
    id = "preview", text = "Preview", type = 31, tabs = {"Color", "Keys"},
})
Panel:tab("Color"):createPicker({
    id = "accent", text = "Accent", type = 21, popupType = 12, motion = true,
})
local Shortcut = Panel:tab("Keys"):createKeybind({
    id = "pause", text = "Pause", type = 3, default = "K", mode = "Toggle",
    callback = function(active) print("Paused", active) end,
})
Shortcut:setListed(false)
Library:mount()
```

- **Section tabs** use 31 Joined, 32 Inset, 33 Capped or 34 Bracket. Call `Panel:selectTab("Keys")` to change pages from code. The section ID stores the selection. The section owns its content and drag grip.
- **Custom panels** can call `Library:createTabStrip(parent, {tabs={"Edit","Review"}, type=1, default="Edit", animation=1, callback=function(name, strip) print(name) end})`. The four strip types follow the section order above. Supply one to eight unique labels and optional `name`, `x`, `y` and `width`. The strip is 27 units tall. Use `strip:select(name, quiet)` to switch and `strip.selected` to read it. A custom strip owns no page state. Supply your own content and persistence, or use a tabbed section.
- **Keybinds** support keyboard input, MouseButton2 and MouseButton3. Keep the left button free for UI activation. Types 2–4 add an options menu with Show in list and Press, Hold, Toggle or Release. `listed=false` hides the HUD entry while leaving activation intact. Use `binding:set(key, false)` to disable it. The list preference, key, activation mode and enabled state are stored separately. Reuse `binding=existing` if a recycled page presents the same shortcut twice.
- **Dropdowns** 23 and 24 use a compact opening list for up to seven unfiltered options. Longer lists, search, paging and chip displays retain their specialized menu behavior.
- **Title** accepts `titleEffect` or `Library:setTitleEffect(name)` with Still, Wave, Glimmer or Wave + glimmer. Reduced motion and wrapped rail titles suspend decoration. Still releases the frame listener.
- **Watermark** accepts `watermarkStyle` 1 Classic, 2 Bevel or 3 Capsule and an ordered `watermarkFields` array of unique FPS, Ping, Time, Date and Build fields. Call `Library:setWatermarkFields({})` to keep just the caption or `Library:setWatermarkStyle(3)` to change the frame. The legacy `liveWatermark=true` selects FPS and Time when no field list is supplied. The layout stores field names, style, title effect, visibility and normalized position. Live samples and application captions are transient.
- **Fonts** accept Jura and Pixel through `Library:setFont("Pixel", "Regular")` or a label override such as `Library:setLabelFont("Controls", {font="Pixel",size=12})`. Pixel supports regular, medium and bold Latin display text. It uses a shared 512 × 512 image per window. Unsupported text, input, rich text, italic, unavailable image allocation and small or overflowing labels use native rendering. Clear a role override with `Library:setLabelFont("Controls", nil)`.

## Inputs and readouts

- `createInput({text = "Name", default = "", placeholder = "Enter a name", maxLength = 128})` accepts 1–4096 Unicode code points. The single-line field replaces line breaks with spaces. Changes call the callback as you type. Use `getValue()` and `set(text, silent)` for code-driven edits.
- `createProgress({text = "Completion", default = 50})` shows a percentage with up to two decimal places. `set(n)` clamps to 0–100. `style(height, opacity, color, showValue)` accepts height 8–24, opacity 0–1, an optional Color3 and a visibility boolean. Pass nil as the color to return to the theme. Restore the bar from a saved slider or other source in its callback.
- `watermark = true` and `watermarkText = "Preview"` add a draggable caption. `Window:setWatermark(true, "Editing")` changes it and `Window:setWatermark(false)` hides it. The position and visibility are layout preferences. Save editable captions through an input. Live status text belongs to application code.
- For controls with a numeric `step`, choose at least 0.000001 and at most the range width. Steps start at `min`. The upper endpoint remains reachable when the interval is uneven. Without a step, integer rounding is unchanged. A single Meter has a centered value, a step field that edits the current value on focus, and minus and plus buttons. Range meters edit the two endpoints separately.

## Callback and save conventions

- Give each saved control a stable, unique `id` or `flag`. Otherwise its path and text become its identity. Access a row by ID through `Window.Flags["demo.slider"]`. Use `save = false` to omit a normal value from profiles.
- A value callback usually receives `(value, control)`. Button callbacks run on activation. Shortcut callbacks receive `(active, binding)`. Visibility and minimize events are separate. Use `onKeybindsMinimized` on the window for a listener available before opening Settings. An `onMinimize` handler on the keybind list takes its place when that list is created.
- Changing a picker applies its built-in behavior before invoking your callback. Internal synchronization is silent. Loading a saved value can invoke an ordinary control callback to apply the restored value. Avoid one-time actions inside those callbacks. Confirmation applies to user activation and `:press()`.
- Profiles remember control values, add-ons, color transparency, dropdown pages, the active typography category and its overrides, the key list's position and minimized state, bindings, layout and the animation style. **Include theme** controls the palette. Transient inputs, dialogs and open menus are excluded.
- Use `Window:showKeys(false)` to hide the whole panel or `Window:setKeysMinimized(true)` to leave its header reachable. Suppress either event by passing true as a second argument. Hiding the main window suspends shortcut actions until it is shown again.

## Window and visibility

Use a LocalScript. Pass a title, optional size, a unique storage folder and initial preferences to `new`. The default size is 840 × 660 before viewport fitting. Reset layout restores the constructor dimensions. Loading a saved layout restores its own dimensions. Drag the title bar to move the window. Right Shift shows or hides it. Touch users can tap **Show UI** to reopen it. Use `Window:getShowHint()` for a device-specific prompt, `Window:setVisible(false)` to hide the window and `Window:destroy()` to disconnect and remove it permanently.

```luau
local Leny = require(script:FindFirstChild("Leny")
	or game:GetService("ReplicatedStorage"):WaitForChild("Leny"))

local Window = Leny.new({
	name = "Preferences",
	title = "User Interface",
	folderName = "Preferences",
	-- Classic supplies the size and shadow. Override only the values you need.
	tabSizeX = 141,
	showKeybinds = true,
	keysMinimized = false,
	livePreview = true,
})
```

For a one-off window, pass only the fields you want to change. The following options can be added inside the constructor above.

```luau
sizeX = 720, -- Inherit the default height.
theme = {ShadowTransparency = 0.51}, -- 49% opacity
surfaceEffects = {windowShadowBlur = 14}, -- Inherit the spread and offset.
```

`Window:getLayout()` reports the preferred width and height. Compare those values with the fitted window when testing small viewports. `Window:resetLayout()` restores the initial rectangle and leaves current effects in place. Use `Window:setSurfaceEffects({windowShadowBlur = "Auto"})` to follow the current style for that field. `Window:setSurfaceEffects(nil)` resets every surface group to its constructor settings.

[Complete LocalScript](../Examples/Components/Window.client.luau) · [Back to index](#component-index)

## Default settings

The last gear appears automatically at mount. Your first tab stays first. With no custom tabs you can use a settings-only window.

```luau
local Window = Leny.new({title = "Preferences"})
Window:mount()
```

| Page | Controls |
| --- | --- |
| General | Keybinds, Hide UI, Destroy UI, notifications, UI scale, dock, smooth dragging, page and visibility animations, opacity, shadows, layout reset and typography |
| Colors | Theme Preset, Previous, Next, Default, surfaces, details, custom Color3 theme entries, Live preview and color reset |

**Settings → General → Keybinds** offers two ways to close a window.

- **Hide UI** keeps the window and unsaved edits available. Use Right Shift or the touch **Show UI** button to restore it.
- **Destroy UI** asks for confirmation. Cancel or press Escape to return to the same window. Confirming calls `Window:destroy()` on that instance, disconnects its input bindings and cancels queued autosaves. To reopen, run the setup code again and mount a new window.

Save any changes you want to keep first. Destroying a window leaves stored profiles untouched. Data held only in that window’s memory is lost. Profiles never replay the action. A custom Settings tab can follow the [Settings example](../Examples/Components/Settings.client.luau) and use `important = true` for the prompt. Calling `Window:destroy()` directly skips confirmation. Repeat calls are safe. Cleanup cancels pending saves and notification timers, ends held shortcuts and disconnects window listeners. Release references to handles you keep in your own scripts. An in-progress storage write may still complete.

Save, load, autoload, import, export, rename and delete live in the separate [Profiles tab](#saving-and-loading-profiles).

To replace Settings, pass `settingsTab = false` and create your pages before mounting. A developer tab already named Settings takes precedence automatically. This is a per-window design choice. Loading a player profile never changes which tabs a developer supplied.

```luau
local Window = Leny.new({settingsTab = false})
local Preferences = Window:createTab({text = "Preferences", icon = "settings"})
local Page = Preferences:createSubTab({text = "Display"})
local Display = Page:createSection({text = "Appearance"})
Display:createThemePicker()
Display:createScalePicker({style = "Dropdown"})
Window:createProfiles()
Window:mount()
```

Use either example independently after requiring the library. Registered keybinds appear automatically. Changing a shared setting updates its other controls silently. A custom color defined in `theme` gets a swatch on the Colors page. Use `Window:setLivePreview(true)` to enable live edits. Access the manager through `Window.SaveManager` even without a dedicated Profiles icon.

## Tabs and collapsible groups

### Tabs without subtabs

Declare sections directly on the main tab. The secondary list, collapse button, divider and subtab grip disappear. The main dock handle moves down on a vertical rail or right on a horizontal rail. The content reclaims the remaining space. Profiles also opens without a secondary list. Switching back to a grouped tab restores its last page and configured holder placement.

```luau
local Tab = Library:createTab({text = "Display", icon = "grid"})
local Section = Tab:createSection({text = "Preview"})
Section:createToggle({text = "Show grid", id = "display.grid"})
```

Use direct sections or subtabs within each tab. Different tabs can choose different structures. For top-level tabs throughout use `settingsTab=false` and declare any custom settings directly on a tab. The direct page key is the tab name. Keep explicit IDs when moving a control between structures.

[Tabs only example](../Examples/Components/TabsOnly.client.luau)

### Optional subtab groups

Create each tab once. A subtab without a group shows a short breadcrumb. Reuse a group name to collect siblings under one collapsible label. Use distinct subtab names within each tab. Built-in tab icons include `grid`, `settings`, `eye` and `database`. After mounting, `Window:selectTab(2)` selects the second icon.

Side docks expand or collapse grouped pages inline. Horizontal docks display individual pages when they fit. A narrower row shows each group as a menu with its active page marked. Lists scroll after seven rows. A detached tab holder follows its orientation. Moving back to a side restores each group’s previous expansion state.

Group headings default to 14 pixels. Change **Tab groups** in **Settings → General → Typography** to adjust them independently of page names. See [TabGroup.luau](../Framework/Components/TabGroup.luau) to customize the menu.

```luau
local Tab = Window:createTab({text = "Components", icon = "grid"})
local Page = Tab:createSubTab({text = "General"})
local Notes = Tab:createSubTab({text = "Notes", group = "Workspace"})
local Layout = Tab:createSubTab({text = "Layout", group = "Workspace"})
```

### Custom views and color playback

[Renderer example](../Examples/Components/Renderer.client.luau) · [Color picker example](../Examples/Components/ColorPicker.client.luau)

Use a view override when the data model already fits. Set `renderers = {Button = {button = draw}}` on a window to change every button. Set `renderer = {button = draw}` on one button for a local override. Use `renderer = false` for the original view. Each override contains only the hooks it replaces. Hooks return the same objects as their counterparts under Views. A local hook takes precedence. No renderer is saved with a profile.

| Family | Hooks and responsibilities |
| --- | --- |
| Button | `button(ui, row, options, index)` returns a GuiButton. The library connects activation, confirmation and callback. |
| Toggle, Checkbox, Switch | `mount(window, row, options, style)` returns the Toggle view with paint and connect. Implement reserve, more, swatch and branch for those features. A family override takes precedence over Toggle. |
| Slider, RangeSlider | Replace `track` or `field` from Views/Slider. Keep numeric bounds, snapping and input in the controller. |
| Dropdown | Replace `mount` for the trigger or `open(context)` for the menu. Context supplies window, control, anchor, arrow, depth, options, values, multi and popup. Use `context.control:set(selection)` for validated edits. |
| ColorPicker | Override `swatch`, `height`, `create` or `open(context)`. The latter receives window, control, anchor, depth, options and popup. Use `control:set(color, transparency)` to commit. |

For a new value type in the UI, call `Section:createControl({text, id, default, height, render, validate, callback, save})`. The default must be a boolean, finite number or string. Height defaults to 24. A validator returns true for allowed values. The view factory receives root, window, control, options, ui and theme. Return a table with `view:paint(value, silent)` and optionally `:fit(width)` and `:destroy()`. Call `context:set(value)` on input. Bind external signals through `context:connect(signal, fn)` for cleanup. A normal handle exposes `:getValue()`, `:set(value, silent)` and `.value`. The callback receives the committed value and handle. Use a stable ID and set `save=false` for ephemeral controls.

### Animated color picker

```luau
local Pulse = Section:createColorPicker({
    id = "highlight", text = "Highlight",
    default = Color3.fromHex("87ABFF"),
    motion = {
        enabled = true, mode = "Oscillation", speed = 0.5,
        keyframes = {
            Color3.fromHex("87ABFF"),
            {color = Color3.fromHex("D894FF"), transparency = 0.25},
        },
    },
    onFrame = function(color, transparency, picker)
        -- Paint an external object here. Keep this callback short and non-yielding.
    end,
})
```

Omit `motion` for a static picker. Use `motion=true` to expose Motion with playback initially off. Motion uses two to eight evenly spaced keyframes. Each entry is a Color3 or a table with color and transparency from 0 to 1. Speed is 0.1 to 3 cycles per second. Linear restarts at the beginning. Oscillation eases forward and back. Rainbow follows the hue wheel with keyframe opacity. Theme-bound pickers use a static palette to avoid repainting a window every frame.

- `Pulse:getColor()` and `:getTransparency()` return stored values. `:getCurrentColor()` returns the current color and transparency. `:sampleColor(phase)` samples a normalized phase between 0 and 1.
- `:getMotion()` returns a copy. `:setMotion({speed = 1.2})` updates selected properties. `:setKeyframe(index, color, transparency)`, `:resetMotion()` and `:openMotion()` edit or open the sequence.
- `Window:setColorPlayback(false)` pauses playback for the window. The construction option `colorPlayback` defaults to true. Hidden windows and reduced motion suspend playback. The ordinary color callback runs for committed edits. Playback frames do not trigger autosave.
- Profiles keep the base color, per-key transparency, ordered frames, speed, mode, enabled state and window playback preference. The current phase, popup and selected key are temporary. Use `save=false` to exclude an individual picker.

## Creating controls directly

The `build` callback is optional. Create all your sections and controls directly before `Window:mount()` or mix direct declarations with deferred pages. See [Slider](../Examples/Components/Slider.client.luau) for direct calls and [Navigation](../Examples/Components/Navigation.client.luau) for both approaches in one window. The [main example](../Examples/MainExample.client.luau) shows how to declare controls directly.

```luau
local Page = Tab:createSubTab({text = "Audio"})
local Section = Page:createSection({text = "Mixer"})
Section:createSlider({id = "audio.volume", text = "Volume", default = 60})
```

Direct declarations do the work up front. Their flags, callbacks and search entries are available immediately. Deferring rarely visited pages can reduce startup time and the number of live instances at startup. Both approaches reuse controls on later visits.

### Large page lists

To defer just one page, add the following declaration to the same `Tab` as Audio before mounting. `build` is an optional field on `Tab:createSubTab`, so there is no separate method to call. Create the sections on the `page` argument inside the callback. After the first successful visit, later visits reuse the same controls. The selected icon and page scroll into view. A collapsed group stays collapsed.

```luau
Tab:createSubTab({
    text = "Spacing", group = "Workspace",
    build = function(page)
        local section = page:createSection({text = "Layout"})
        section:createSlider({id = "layout.gap", text = "Spacing", default = 12})
    end,
})
```

Mount the window once after declaring both pages. With Audio selected initially, `Window.Flags["audio.volume"]` is available before Spacing opens. Keep controls you need at startup, especially global shortcuts, in ordinary declarations. `Window.Flags["layout.gap"]` exists only after the first visit. When a profile loads first, saved values wait for the controls. Saving again preserves those unopened values. Use stable, unique IDs across all pages. A first visit still pays the cost of creating the rows, so split unusually long pages into related groups.

**If a page fails to build**, check Output for the page name and traceback. The previous page stays visible when switching. Leny removes the failed attempt’s registrations and keeps pending profile values. Selecting the destination again retries the builder. If the error is in the source, fix it and restart the test. A failure on the initial page has no previous page to show.

Use the builder to declare controls. Keep profile saves and loads outside it, including in callbacks triggered by the first restore. Leny rejects a snapshot or a load during construction. A retry can invoke a callback again, so make its effects safe to repeat. Leny cannot undo writes or other external effects in your code.

[Complete LocalScript](../Examples/Components/Navigation.client.luau) · [Back to index](#component-index)

## Sections

Call `createSection` on a subtab. Position defaults to Left. Columns stack when the page gets narrow. Each section arranges its own rows. For repeatable saves, assign explicit control IDs when labels may change.

Section and popup titles share a text style. A one-word title such as `CONTROLS` displays as **Controls**. Multiword titles keep the spelling you supply. Group names, saved IDs and selection values are unchanged. Rows have inset separators. Consecutive button rows share a gap without an extra line. Use `tip = "Useful detail"` on a page control for a hover hint.

```luau
local Section = Page:createSection({text = "Controls", position = "Left"})
local Options = Page:createSection({text = "Actions", position = "Right"})
```

[Complete LocalScript](../Examples/Components/Section.client.luau) · [Back to index](#component-index)

## Toggle switches

A switch starts off unless you set `state`. The callback gets a boolean and the control. Read with `Toggle:getState()`, assign with `Toggle:set(false)`, or update silently with `Toggle:set(true, true)`. Use `Toggle:press()` to take the same path as a click, including any confirmation.

```luau
local Toggle = Section:createToggle({
	id = "demo.toggle",
	text = "Toggle",
	state = true,
	notify = true,
	callback = function(enabled, control)
		print(control.id, enabled)
	end,
})
```

[Complete LocalScript](../Examples/Components/Toggle.client.luau) · [Back to index](#component-index)

Add one swatch to the switch with `Toggle:createPicker({flag = "demo.tint", text = "Tint", inline = true, default = Color3.fromRGB(134, 172, 255)})`. The swatch and the **Edit** button in the add-on popup share the same picker, callback, color and transparency.

## Add-on popups

The first add-on puts an ellipsis beside its parent toggle. Press it to open only that parent's options. Options include toggles, sliders, range sliders, dropdowns, color pickers, text areas, keybinds, buttons and multiple rows of buttons. The add-on constructor returns its parent toggle. Use the callback for the nested value. Escape closes one layer.

```luau
local Effects = Section:createToggle({
	id = "demo.addons", text = "Toggle with add-ons", state = true,
})
Effects:createSlider({
	id = "intensity", text = "Intensity", style = "Stacked", default = 45, suffix = "%",
	callback = function(value) print("Effect intensity", value) end,
})
Effects:createDropdown({
	id = "choice", text = "Dropdown", values = {"Option 1", "Option 2", "Option 3"},
	default = "Option 1", callback = function(value) print("Dropdown", value) end,
})
```

[Complete LocalScript](../Examples/Components/Popup.client.luau) · [Back to index](#component-index)

## Add-on flags

Add-ons are created with the toggle. Open or closed, use `Toggle:getAddon(id, groupIndex)` with the local ID or label. Groups start at 1. A nested `id` is scoped to its parent and group. A nested `flag` gives the control a globally unique name in `Window.Flags`. Choose one naming method. Use `save = false` for temporary values. Button presses and open menus do not replay on load.

```luau
local Effects = Section:createToggle({text = "Effects", id = "fx", state = true})
Effects:createSlider({
	flag = "fx.level", text = "Level", default = 40,
	callback = function(value, control) print(control.id, value) end,
})
local Level = Effects:getAddon("fx.level")
assert(Window.Flags["fx.level"] == Level)
Effects:createButtonRows({
	{
		{text = "Soft", callback = function() Level:set(20) end},
		{text = "Strong", callback = function() Level:set(80) end},
	},
	{
		{text = "Off", callback = function() Effects:set(false) end},
		{text = "On", callback = function() Effects:set(true) end},
	},
})
Section:createButton({text = "Reset level", callback = function() Level:set(40) end})
```

[Complete LocalScript](../Examples/Components/Addons.client.luau) · [Back to index](#component-index)

## Editable sliders

**The original Leny design uses circular handles.** With no window overrides, single and range sliders use `"Stacked"` below the label. Choose `"Inline"` to put the track beside the label. Both styles use circles in sections and add-on menus. Choose `style = "Classic"` explicitly for square handles on a full-width track. Choose `Meter` for a filled bar and numeric readout. All four styles support one or two values. A profile restores the value or endpoint pair while the developer controls the style.

Typing a valid number and pressing Enter or leaving the field commits it once. The fill and handle ease out over 0.24 seconds using Quart. The two range fields follow the same rule. Dragging, a profile load or another edit cancels ongoing motion. Invalid entries and Escape restore the previous text. Reduced motion updates instantly.

Min and max default to 0 and 100. Use a maximum above the minimum. Drag or type a number into the field. Values are rounded and clamped. Supply `step = 0.05` to enable decimal steps. Read with `Slider:getValue()` and set with `Slider:set(35)`. The optional second argument suppresses the callback and notification.

```luau
local Slider = Section:createSlider({
	id = "demo.slider", text = "Slider",
	min = 0, max = 100, default = 60, suffix = "%",
	callback = function(value, control)
		print(control.text, value)
	end,
})
```

[Complete LocalScript](../Examples/Components/Slider.client.luau) · [Back to index](#component-index)

## Two-handle ranges

The callback receives a pair of ordered numbers. Both endpoints are editable and saved under one ID. Use `Range:set({15, 65})` to update the pair and `Range:getValue()` for a copy. A slider with `range = true` uses the same component.

```luau
local Range = Section:createRangeSlider({
	id = "demo.range", text = "Range slider",
	min = 0, max = 100, default = {15, 85}, suffix = "%",
	callback = function(pair)
		print("Minimum", pair[1], "Maximum", pair[2])
	end,
})
```

[Complete LocalScript](../Examples/Components/RangeSlider.client.luau) · [Back to index](#component-index)

## Single-selection dropdowns

Pass unique strings in `values` or `list`. For a single choice the callback gets a string. An empty selection reads as an empty string. Use `Choice:set("Option 3")`, `Choice:getValue()` and `Choice:open()`. Paged menus and lists with eight or more items show search automatically. Set `search = true` for shorter lists or chips.

```luau
local Choice = Section:createDropdown({
	id = "demo.dropdown", text = "Dropdown",
	values = {"Option 1", "Option 2", "Option 3"}, default = "Option 1",
	callback = function(value) print("Dropdown", value) end,
})
```

Set `searchAll = true` to search across pages. A saved dropdown retains the page you browsed even when the selected item is on another page. This works with ordinary controls and pages built on first use. If no page was saved, a searchable single selection opens on its item's page. Selecting another item moves to its page.

```luau
-- Pick a workspace, then browse another page without selecting an item.
-- Save and reload. Both the choice and the last browsed page should return.
local Workspace = Section:createDropdown({
	id = "demo.workspace", text = "Workspace", searchAll = true, default = "Draft",
	pages = {
		{text = "Local", values = {"Draft", "Sandbox"}},
		{text = "Team", values = {"Review", "Shared"}},
		{text = "Archive", values = {"Final", "Reference"}},
	},
})
```

[Complete LocalScript](../Examples/Components/Dropdown.client.luau) · [Back to index](#component-index)

## Paged multi-select

With `multi = true` or `multiple = true`, the value is a list. Each item must be unique across pages. The popup fits the current results up to six rows, then scrolls. `Selections:setPaged(false)` flattens the pages. `Selections:setPaged(true)` restores them. For a saved dropdown, profiles remember the selection, last open page and explicit changes to paged or flat mode. With no mode override the dropdown uses the developer’s default.

```luau
local Selections = Section:createDropdown({
	id = "demo.multi", text = "Multi-select",
	multi = true, paged = true, default = {"First"},
	pages = {
		{text = "Page 1", values = {"First", "Second"}},
		{text = "Page 2", values = {"Third", "Fourth", "Fifth", "Sixth"}},
	},
	callback = function(values)
		print("Multi-select", table.concat(values, ", "))
	end,
})
```

[Complete LocalScript](../Examples/Components/PagedDropdown.client.luau) · [Back to index](#component-index)

## Grouped chips

Use `chips = true` for selectable pills. Each entry in `pages` becomes a labeled group inside one scrollable popup. Use `values` alone for a flat list. Chips wrap with the active font. With `multi = true`, choices stay open and the saved array follows declaration order. Page switching applies only to ordinary lists.

```luau
local Layers = Section:createDropdown({
	id = "demo.layers", text = "Layers", chips = true, multi = true,
	default = {"Sky", "Props"},
	pages = {
		{text = "Scene", values = {"Sky", "Ground", "Props", "Water", "Foliage", "Terrain"}},
		{text = "Details", values = {"People", "Lighting", "Effects", "Atmosphere", "Shadows", "Reflections"}},
	},
	callback = function(values) print("Layers", table.concat(values, ", ")) end,
})
```

[Complete LocalScript](../Examples/Components/ChipDropdown.client.luau) · [Back to index](#component-index)

## Nested menus

Use `createDisclosure` on a page section for an arrow row that opens a group without a switch. Pass a `rows` array of control declarations. Nested menus open beside the parent when space allows. Escape dismisses one layer. The child handles and their flags survive closing the menu. For example, `View:getAddon("demo.tilt"):set(20)` updates the tilt while the menu is closed.

```luau
local View = Section:createDisclosure({
	id = "demo.view", text = "View options",
	rows = {
		{kind = "Dropdown", flag = "demo.angle", text = "Angle", values = {"Front", "Side", "Top"}, default = "Front"},
		{kind = "Slider", flag = "demo.tilt", text = "Tilt", style = "Classic", min = -45, max = 45, default = 10, suffix = "°"},
	},
})
```

[Complete LocalScript](../Examples/Components/Disclosure.client.luau) · [Back to index](#component-index)

## Buttons

Single buttons and grouped actions are 25 pixels tall with six pixels of padding on each side of the caption. The outline appears only on hover. Use the ButtonHeight, ButtonGap and ButtonRadius tokens for both layouts.

An action has no saved value. A button callback runs only when activated. Call `Apply:press()` to run it from code. `notify` can be true, a custom message or a notification options table.

```luau
local Apply = Section:createButton({
	text = "Apply",
	notify = "Settings applied.",
	callback = function()
		print("Settings applied")
	end,
})
```

[Complete LocalScript](../Examples/Components/Button.client.luau) · [Back to index](#component-index)

## Multiple button rows

Call `createButtons` once per row or use `createButtonRows` for several at a time. Each inner list makes one horizontal row. Children divide available space equally with a six-pixel gap. You can mix row lengths or reuse captions. Give globally addressable buttons unique IDs. Each button owns its callback, notification and optional confirmation. A row has no saved value. The controls it changes keep their own save rules.

`Section:createButtons({id = "row", text = "Slider presets", buttons = {...}})` returns one handle. Use `row:press(1)`, `row.buttons[1]:press()` or a child flag. A single `createButton` still accepts an ordinary action. The table layout uses `kind = "Buttons"` and a `buttons` list.

```luau
local Slider = Section:createSlider({
	id = "buttons.slider", text = "Slider", min = 0, max = 100, default = 40,
	callback = function(value) print("Slider", value) end,
})
local Rows = Section:createButtonRows({
	{
		{id = "buttons.low", text = "Low", callback = function() Slider:set(15) end},
		{id = "buttons.mid", text = "Medium", callback = function() Slider:set(50) end},
		{id = "buttons.high", text = "High", callback = function() Slider:set(90) end},
	},
	{
		{text = "Zero", callback = function() Slider:set(0) end},
		{text = "Reset", important = true, callback = function() Slider:set(40) end},
	},
})
-- Rows[1]:press(2) and Window.Flags["buttons.mid"]:press() both choose Medium.
```

[Complete LocalScript](../Examples/Components/Buttons.client.luau) · [Back to index](#component-index)

### Button columns

Use `Section:createButtonColumn` to stack actions vertically. Use `Section:createButtonColumns` for independent stacks that share the available width. Each inner array is one column. A short stack ends at its last button. The following control starts below the tallest stack. Layout uses `ButtonHeight` and `ButtonGap`.

```luau
local Level = Section:createSlider({text="Level", id="level", default=40})
local Stack = Section:createButtonColumn({id="step", buttons={
    {text="Lower", callback=function() Level:set(math.max(0, Level.value-10)) end},
    {text="Raise", callback=function() Level:set(math.min(100, Level.value+10)) end},
}})
local Columns = Section:createButtonColumns({id="levels", columns={
    {
        {text="Low", callback=function() Level:set(20) end},
        {text="Medium", callback=function() Level:set(50) end},
    },
    {animation=3, buttons={
        {text="High", callback=function() Level:set(90) end},
    }},
}})
-- Stack:press(2) raises the value. Columns[2]:press(1) selects High.
```

Both constructors accept an array directly or a named group. Set `type` and `animation` for the group, a column or one action. The most specific value wins. Each action needs text and a callback. Give actions unique explicit IDs when accessing them through `Window.Flags`. Search finds each label. The page filter compacts the remaining actions and preserves their original indices. Button presses are temporary. Save the value changed by the callback.

Toggle add-ons support both methods and return the toggle for chaining. Use `Toggle:getAddon("levels")[2]:press(1)` for the example above when declared on a toggle. Declarative controls accept `kind="ButtonColumn"` and `kind="ButtonColumns"`. A custom library can use either group without a preset gallery.

## Confirm important actions

Use `important = true` on a button or toggle. The confirmation overlay blocks the rest of the window. Cancel and Escape leave the value untouched. Confirm runs the action once. Use `Lock:setImportant(false)` to disable the prompt later. Direct value assignments skip confirmation.

```luau
local Lock = Section:createToggle({
	id = "preferences.locked", text = "Confirm changes", state = false,
	important = true, confirmTitle = "Change lock?",
	confirmText = "Change the lock setting for this profile?",
	confirmLabel = "Change",
	callback = function(enabled) print("Locked", enabled) end,
})
```

[Complete LocalScript](../Examples/Components/Confirmation.client.luau) · [Back to index](#component-index)

## Color pickers

**Copy code** uses the current HEX or RGB text, including an unapplied draft. If a host supports `setclipboard`, the call is guarded. You can supply `copyText = function(code) setclipboard(code) end` in the constructor for such hosts. In Studio the button selects the code for Ctrl+C or Cmd+C. A failing clipboard handler also falls back to selection. Copying never applies the color or triggers its change callback.

An independent swatch takes a Color3 default. A linked swatch takes a theme key. Use `Accent:getColor()` or `Accent:set(Color3.fromRGB(96, 184, 220), 0.1)`. The second value is transparency, where 0 is opaque. Live preview displays the draft. Closing discards it. Apply Color commits it and runs the callback.

```luau
local Accent = Section:createPicker({
	text = "Accent", key = "PrimaryColor",
	callback = function(color) print("Accent", color:ToHex()) end,
})
Section:createPicker({
	text = "Marker", id = "preferences.marker",
	default = Color3.fromRGB(246, 175, 89),
	callback = function(color) print("Marker", color:ToHex()) end,
})
```

[Complete LocalScript](../Examples/Components/ColorPicker.client.luau) · [Back to index](#component-index)

## Theme presets and custom keys

Palette values and theme listeners update immediately. Hidden pages apply the latest bound colors before they appear. Read the current color from `Window.Theme` when you need it while a page is hidden. An inactive GUI object's color can still reflect the previous palette.

Press **P** to cycle through presets. Set `themeKey = "T"` or `themeKey = false` in the constructor to change or omit the shortcut. The default Settings tab registers `ui.preset` at mount. Assignments, enabled state and mode are saved with other keybinds. A conflicting developer shortcut takes precedence. Typing in a field, hiding the window or editing a color suspends the shortcut. Use `Window:cyclePreset(-1)` to go back or `Window:cyclePreset()` for the next preset. Both wrap at the ends. The preset itself saves when Include theme is on.

The main example starts on Default. Profiles saved with the retired Dark preset restore their individual colors under Default. Choose **Reset colors** to restore the original palette.

The full DevKit palette browser lists 60 choices across ten pages, with 22 light and 38 dark palettes. Each preset defines its navigation, page, cards, fields, selection, text and accent. A white handle stays visible against an active light-theme switch. Existing profiles can keep their saved colors. Reapply a preset to try the updated colors, then save the profile to keep them. Core includes Default, Light and Midnight. Use `Window:randomPreset()` to apply a different visible palette and return its name. Use the arrow buttons to move between pages. Search matches names on every page. Pass `paged = false` to disable the page strip. Use `Window:setPreset("Light")` in code. Define custom saved keys in the constructor's `theme` table. Use `Window.Theme:setTheme(name, value)` to update a key later.

```luau
Section:createThemePicker({
	text = "Theme Preset",
	callback = function(name) print("Preset", name) end,
})
Section:createPicker({text = "Selected tab", key = "TabOnColor"})
Section:createPicker({text = "Icon rail", key = "Rail"})
Section:createPicker({text = "Tab list", key = "Sidebar"})
Section:createPicker({text = "Page background", key = "Page"})
Section:createToggle({
	text = "Alternate highlight", id = "look.alternate", state = true,
	theme = {PrimaryColor = "PrimaryTextColor"},
})
```

In **Settings → Colors → Surfaces**, the color and transparency of each layer can be edited independently. Use a built-in color key in `createPicker` to connect its transparency slider automatically. Transparency runs from 0 (opaque) to 1 (clear). The window color shows through translucent layers. Changing presets preserves your transparency settings.

| Surface | Color key | Transparency key |
| --- | --- | --- |
| Window base | `Window` | `WindowTransparency` |
| Icon rail | `Rail` | `RailTransparency` |
| Tab list | `Sidebar` | `SidebarTransparency` |
| Page behind the sections | `Page` | `PageTransparency` |
| Section | `Section` | `SectionTransparency` |

[Complete LocalScript](../Examples/Components/ThemePicker.client.luau) · [Back to index](#component-index)

## Typography by label type

Builder Sans is the default family. Window and section titles both start at Medium weight. Classic uses 17 px for the window title, 16 px for tabs, controls and section titles, 15 px for the breadcrumb, tab groups, buttons, menu items and profiles, and 14 px for values. Changing the **Controls** size updates section and popup titles too. Use **Section titles** to set a different size, or reset that role to follow Controls again. **All labels** updates every role without an explicit override. Profile loading restores each override.

Use one picker per property. The size picker is an editable slider from 10 to 17. Built-in families include Montserrat, Builder Sans, Source Sans, Roboto and Roboto Mono. `Window:setLabelFont("Tabs", {size = 14, fontStyle = "Medium"})` overrides a role. Pass nil to clear it.

```luau
Section:createFontPicker({property = "role"})
Section:createFontPicker({property = "font"})
Section:createFontPicker({property = "fontStyle"})
Section:createFontPicker({
	property = "size",
	callback = function(size) print("Text size", size) end,
})
Section:createButton({
	text = "Reset current typography",
	callback = function() Window:setLabelFont(Window.fontRole, nil) end,
})
```

[Complete LocalScript](../Examples/Components/FontPicker.client.luau) · [Back to index](#component-index)

## Single-line labels

Use a label for read-only text. Long captions scroll on hover. Call `Status:set("Ready")` to update the text. Static content stays out of profiles.

```luau
local Status = Section:createLabel({text = "Status"})
Status:set("Notebook ready")
```

[Complete LocalScript](../Examples/Components/Label.client.luau) · [Back to index](#component-index)

## Paragraphs

Use a paragraph for text that should be readable without hovering. It wraps at the section width and keeps explicit line breaks. Paragraphs get four extra UI pixels above the first line in sections and popups. The section adjusts the space above the next control when you resize the window, change the font or UI scale, or call `Help:set(newText)`.

```luau
local Help = Section:createParagraph({
	text = "Write a project note below. Save a profile to reopen it later with the same settings.",
})
```

For a paragraph in a disclosure or toggle menu, use `getAddon(id):set(text)`. The menu moves later rows and adjusts its scrolling height. A closed menu uses the latest font and scale when you reopen it.

```luau
-- A popup can grow and shrink while it is open. Its paragraph is display
-- text, so the button does not add a value to saved profiles.
local Details
local expanded = false
Details = Section:createDisclosure({
	text = "Profile help",
	rows = {
		{kind = "Paragraph", id = "help", text = "Profiles remember your settings."},
		{kind = "Action", text = "Toggle details", callback = function()
			expanded = not expanded
			Details:getAddon("help"):set(expanded
				and "Save your current settings in Profiles. Choose Load to restore them, or use the menu beside a profile to load it on startup."
				or "Profiles remember your settings.")
		end},
	},
})
```

[Complete LocalScript](../Examples/Components/Paragraph.client.luau) · [Back to index](#component-index)

## Dividers

A divider adds a thin themed line between rows. Call it without options or give it an ID. It has no callback or saved value.

```luau
Section:createDivider()
```

[Complete LocalScript](../Examples/Components/Divider.client.luau) · [Back to index](#component-index)

## Multiline text areas

A text area emits a string as its content changes. Read with `Note:getValue()` and replace with `Note:set("Draft")`. Default height is 96 and the default limit is 2,048 characters. Set `save = false` for temporary text.

```luau
local Note = Section:createTextArea({
	id = "notes.draft", text = "Project notes", height = 125,
	maxLength = 1000, placeholder = "Write a note…",
	callback = function(value)
		print("Note characters", utf8.len(value))
	end,
})
Section:createButton({
	text = "Clear notes", important = true, confirmText = "Clear this draft?",
	callback = function() Note:set("") end,
})
```

[Complete LocalScript](../Examples/Components/TextArea.client.luau) · [Back to index](#component-index)

## Built-in search

Each query returns its own result records. The library reuses the searchable text for unchanged rows, checks for new labels and updated search terms, and keeps references to live controls available through the results.

Click the magnifier or press **Ctrl+F**. The search drawer opens on the right side of the window. Type “slider” or “General captions”. Every word must match. Results on the current page appear first. The selected row is tinted. Each row shows the destination and a type badge.

Switch between **All**, **Controls**, **Pages** and **Profiles** to narrow the results while keeping your query. The count updates and selection returns to the first match. ↑ and ↓ wrap through the list. Page Up and Page Down move by a screen. Press Enter or click to reveal a target. A hidden branch reveals its controlling switch. Selecting a command or profile leaves it unexecuted. Escape, the close button and outside clicks dismiss the drawer.

After mounting, call `Window:openSearch("slider")`, then `Window:setSearchScope("Controls")` to filter the open drawer. Use `Window:closeSearch()` to dismiss it. Each opening starts on **All**. The query, filter and selection are transient. Use `searchShortcut=false` to reserve Ctrl+F or `header={search=false}` to remove the entry point.

`Window:findControls("slider")` searches all categories independently of the drawer. Results include `title`, `detail`, `location`, `typeName`, `scope`, tab index and optional page and control references. A control result has an `element` name such as `Slider`, `RangeSlider`, `Checkbox`, `Switch` or `ColorPicker`.

Open **All types**, check **Checkbox** and **Slider**, then choose **Done**. Matching either type is enough. Each selected type still respects the query. Select a checked type again to remove it. Clearing the last check or selecting **All types** removes the restriction. Counts reflect the current query. Use ↑ and ↓ to move through choices, Space or Enter to toggle and Escape to return to results. Choose **Filter page** to close the drawer and apply the query and selected types to the open page. The page checks the row label and element type, so a section name alone cannot keep unrelated rows visible.

For programmatic search, pass `{element="Slider", currentPage=true}` to `Window:setSearchFilters(...)` while the drawer is open, or as the second argument to `Window:findControls("", ...)`. For multiple types, pass `{elements={"Checkbox","Slider"}, currentPage=true}`. Use one of `element` and `elements` per call. Omit `currentPage` to include controls across loaded pages. Duplicates are ignored and an empty list accepts all control types. These options limit the search to controls.

Closing releases focus immediately and fades the drawer as it slides right. The inline filter fades upward. Both follow the motion speed setting and support instant dismissal when motion is off or reduced.

A deferred page may advertise topics with `Tab:createSubTab({text="Advanced",searchTerms="mixing equalizer",build=buildAudio})`. Selecting the page runs its builder. After a successful visit its individual controls are indexed. Unopened pages without keywords are discoverable by name.

```luau
Section:createToggle({id = "search.labels", text = "Show labels", state = true})
Section:createToggle({id = "search.captions", text = "Captions", state = false})
```

[Complete LocalScript](../Examples/Components/Search.client.luau) · [Back to index](#component-index)

### Filter a page

Click **Filter** beside the page title or press **Ctrl+Shift+F**. Start typing to hide nonmatching rows and empty sections immediately. All words must match. The **All types** menu lists the element types on this page. Select multiple types to show them together and press **Done** to close the list. **Slider** and **Range Slider** are separate choices. The remaining elements work normally.

Use **×** or **Escape** to restore the original rows and scroll position. Changing pages or opening global search clears the filter. Filters respect closed branches and the selected tab of a section. Filtering never runs a button, changes a control value or builds an unopened page. Profiles retain control values and exclude the temporary query and selected types.

```luau
Window:openPageFilter()             -- Open and focus the inline field.
Window:filterPage("opacity", "Slider") -- Match both name and exact type.
Window:filterPage("", "Checkbox")   -- Show every checkbox on the current page.
Window:filterPage("", {"Checkbox", "Slider"}) -- Keep both kinds of rows.
Window:clearPageFilter()            -- Restore the full layout.
```

Use these methods after mounting a page with sections. The Profiles page manages its own list. The keyboard shortcut follows `searchShortcut`, and `header={search=false}` hides both search entry points.

## Docking and detached tabs

With an unlocked dock, drag the six dots to an edge to attach both strips or past an edge to detach. The [dock lock](#dock-lock) hides this grip and disables placement changes. `Window:setDock("Left")` reattaches them. The two coordinates for Outside are fractions of the free screen space. The last argument controls the orientation. Use `Window:setSidebarCollapsed(true)` for the secondary strip.

```luau
Section:createDockPicker({
	text = "Tab holder",
	callback = function(edge) print("Tab holder", edge) end,
})
Section:createButton({
	text = "Float above window",
	callback = function() Window:setDock("Outside", 0.5, 0.02, "Top") end,
})
Section:createButton({
	text = "Collapse or expand tabs",
	callback = function() Window:setSidebarCollapsed(not Window.collapsed) end,
})
```

[Complete LocalScript](../Examples/Components/Dock.client.luau) · [Back to index](#component-index)

## Window size and position

Drag the title bar to move, the lower-right corner to resize and the short divider to resize the secondary strip. Preferred window sizes use UI units with a minimum of 460 × 388. Widths for the subtab list range from 100 to 280. Position is normalized between 0 and 1. `Window:getLayout()` captures these preferences.

Small screens fit the window to the available area. Narrow layouts stack sections in one column with horizontal navigation. Short landscape layouts use a compact side rail. The divider hides when space is limited and detached navigation temporarily docks inside. The lower-right window handle stays available for mouse and touch. When the normal minimum cannot fit on an axis, that axis can shrink to 344 UI units wide or 286 high. The available safe area and UI scale bound expansion. At the minimum on one axis, resize along the other.

Profiles store `compactWidth` and `compactHeight` when a player sizes a constrained axis. Rotating back to a larger viewport restores the normal preference on that axis. Reset clears the compact sizes. Older profiles use the available size until the player resizes.

Use the title in either the top bar or the tab holder to move the window. You can also drag the page title or unused space in the top bar. With the title docked, empty space along the top of the window remains draggable even when the top bar is hidden. The title fits the primary tab rail and leaves the subtab list clear. Narrow rails allow a second line and truncate longer titles. The search and profile buttons, page selector, filter and navigation grips keep their own input. Locking navigation still allows the window to move. Test both placements in [Resize](../Examples/Components/Resize.client.luau).

Smooth dragging starts enabled at 110 ms. Turn it off in **Settings → General → Window dragging → Smooth dragging** or pass `smoothDragging = false` to `Leny.new`. Set `dragSmoothing` to adjust the duration. Saved profiles restore both values. The range is 30–240 milliseconds. Higher values follow more gradually. Reduced motion keeps dragging immediate. Slider and resize gestures always track the pointer directly.

```luau
Window:setDragSmoothing(130)
Window:setSmoothDragging(true)
Section:createButton({
	text = "Compact layout",
	callback = function()
		Window:applyLayout({width = 560, height = 450, tabWidth = 120, x = 0.5, y = 0.5})
	end,
})
Section:createButton({
	text = "Reset layout",
	callback = function() Window:resetLayout() end,
})
```

[Complete LocalScript](../Examples/Components/Resize.client.luau) · [Back to index](#component-index)

## UI scale

Open **Settings → General → Window**. Choose a percentage in **UI scale**, or type a whole number from 65 to 150 in **Exact scale (%)**. Both `113` and `113%` work. Press Enter or click away to apply. The window stays still as you type. Invalid input restores the last valid percentage.

The menu offers 65, 75, 80, 90, 100, 110, 120, 125, 135 and 150 percent. A custom percentage appears while active. Save a profile to keep the requested scale in `layout.uiScale`. On small screens the window may render smaller to fit the viewport. Keep the unscaled measurements in your code.

```luau
local Menu, Exact = Section:createScalePicker({
	id = "display.scale",
	style = "Dropdown",
	text = "UI scale",
	exactText = "Exact scale (%)",
	callback = function(percent) print("Scale", percent) end,
})
Library:setScale(113)
```

The paired controls display percent strings. The callback receives a number. If you supply an ID, the field uses that ID with `.exact` appended. Each control reads from the same layout value, so neither needs a separate profile flag. Use `Section:createScalePicker()` to retain the standalone numeric slider and its design and animation options.

[Complete LocalScript](../Examples/Components/ScalePicker.client.luau) · [Back to index](#component-index)

## Keybind list and minimize button

Enable the panel with `showKeybinds = true` when creating the window. Drag its title. Click minus to keep only the header, then plus to restore the list. `callback` reports visibility changes. `onMinimize` reports folding and unfolding. Both receive the new boolean as the first argument. These controls leave keyboard input enabled.

```luau
local KeyList = Section:createKeybindList({
	text = "Show keybinds",
	callback = function(visible, control)
		print(control.text, visible)
	end,
	onMinimize = function(minimized, window)
		print("Minimized", minimized, "Visible setting", window.showKeybinds)
	end,
})
-- KeyList:setMinimized(true) and Window:setKeysMinimized(true) are equivalent.
-- KeyList:isMinimized() returns the current state.
-- Window:showKeys(false) hides the whole panel, including the header.
```

[Complete LocalScript](../Examples/Components/KeybindPanel.client.luau) · [Back to index](#component-index)

## Shortcuts and modes

Click a key to capture a replacement. Escape cancels and Delete clears it. Modes are Press, Release, Hold and Toggle. Press and Release send nil once at the chosen edge. Hold sends true then false. Toggle alternates true and false. The second argument is the binding. `Shortcut:set("J", true)` changes the key and enables it. `Shortcut:setMode("Hold")` changes the mode.

```luau
local Shortcut = Section:createKeybind({
	id = "shortcuts.sidebar", text = "Sidebar", default = "K", mode = "Press",
	callback = function(active, binding)
		if active == nil then active = not Window.collapsed end
		Window:setSidebarCollapsed(active)
		print(binding.key, binding.mode, active)
	end,
})
-- For a shortcut with no settings row, use Window:bindKey with the same options.
```

[Complete LocalScript](../Examples/Components/Keybind.client.luau) · [Back to index](#component-index)

## Notification location

Choose Window or Screen. A hidden window routes messages to the lower-right screen stack automatically. A message can override the preference with its own `position`.

```luau
Section:createNotificationPicker({
	text = "Position",
	callback = function(position) print("Message position", position) end,
})
```

[Complete LocalScript](../Examples/Components/NotificationPicker.client.luau) · [Back to index](#component-index)

## Stacked notifications

Pass a string or options to `Window:notify`. Use the same `id` to update a message in place. Duration is 1–30 seconds. A returned notice can be dismissed with `notice.close()`. Use `notify = true` on a value control for an automatic change message.

```luau
Section:createButton({
	text = "Test notifications",
	callback = function()
		Window:notify({title = "Controls", text = "First notification.", duration = 3})
		Window:notify({title = "Layout", text = "Second notification.", duration = 5})
		Window:notify({title = "Profile", text = "Third notification.", duration = 7})
	end,
})
Section:createButton({
	text = "Hide UI",
	callback = function()
		Window:setVisible(false)
		Window:notify({text = Window:getShowHint(), position = "Screen"})
	end,
})
```

[Complete LocalScript](../Examples/Components/Notification.client.luau) · [Back to index](#component-index)

## Page animation

Choose **Adaptive** (default), **Lift**, **Glide**, Vertical, Horizontal, Fade, Zoom, Spring or Instant in **Settings → Appearance → Motion**. With appearance settings disabled, use **General → Window**. Adaptive follows the navigation direction, using a short horizontal glide or a vertical lift with subtle scaling. Use `Window:setPageAnimation("Glide")` to select a fixed style. Switching again cancels the previous effect. Reduced motion skips the effect. `pageAnimation` is saved separately from `hideAnimation`.

```luau
Section:createPageAnimationPicker({
	flag = "preferences.transition",
	callback = function(style) print("Page animation", style) end,
})
Window:setPageAnimation("Spring") -- Synchronizes all transition pickers.
```

[Complete LocalScript](../Examples/Components/PageMotion.client.luau) · [Back to index](#component-index)

## Hide and show animations

**Zoom** is the default for both hiding and showing the window. It applies to Right Shift and `Window:setVisible()`. Other choices are Slide down, Slide up, Slide left, Slide right, Fade and Instant. Reduced motion skips the effect.

A second call during a hide or show reverses the active animation. The window returns to the same position even when the style changes. If a resize or UI scale change requires a new fit, the current transition finishes immediately before the new bounds apply. The saved preference is the animation style. Visibility and animation progress are temporary.

Inactive pages keep their controls and values outside the moving window. Use returned control handles, search and the profile API to work with them. Walking the descendants of the visible window only finds the current page. Long recyclable motion previews also keep offscreen rows in a hidden container until they approach the viewport.

Pass `hideAnimation = "Fade"` to `Leny.new` to start with a different style. Call `Window:setHideAnimation("Zoom")` to switch back. Loading a profile restores its saved style, including Slide down in older profiles. Windows start visible. Page transitions have their own setting.

```luau
Section:createAnimationPicker({
	text = "Hide animation",
	callback = function(style) print("Visibility style", style) end,
})
Section:createButton({
	text = "Hide window",
	callback = function()
		Window:setVisible(false)
		Window:notify(Window:getShowHint())
	end,
})
```

[Complete LocalScript](../Examples/Components/Visibility.client.luau) · [Back to index](#component-index)

## Saving and loading profiles

Call `Window:createProfiles()` once before mounting to add a dedicated Profiles tab. The database icon opens the profile list. The row menu supports loading, autoload, renaming and export. The optional server script enables per-player storage in a configured Roblox experience. A session-only label means data lasts until the playtest ends.

```luau
local Profiles = Window:createProfiles({text = "Profiles"})
Window:mount()

-- Use these in your own button callbacks after mounting.
-- Profiles:save("Evening")              -- create once
-- Profiles:save("Evening", true)        -- overwrite an existing profile
-- Profiles:load("Evening")
-- Profiles:setAutoload("Evening")
-- Profiles:clearAutoload()
-- local json = Profiles:export("Evening")
-- Profiles:import(json)                 -- requires an unused profile name
```

[Complete LocalScript](../Examples/Components/Profiles.client.luau) · [Back to index](#component-index)

## Theme catalog

| Page | Presets |
| --- | --- |
| Core | Default, Light, Midnight, Soft violet, Forest, Ember |
| Studio | Rosewood, Glacier, Sandstone, Graphite, Lagoon, Plum |
| Earth | Cobalt, Matcha, Copper, Mulberry, Carbon, Ochre |
| Calm | Spruce, Iris, Bordeaux, Deep sea, Sea salt, Lilac |
| Day | Cotton, Porcelain, Olive, Apricot, Parchment, Snow |
| Violet | Amethyst, Blackberry, Wisteria, Orchid, Heather, Ultraviolet |
| Coast | Abyss, Reef, Tidepool, Nautical, Surf, Driftwood |
| Grove | Cypress, Basil, Pistachio, Verdigris, Sage, Lichen |
| Sunset | Cranberry, Paprika, Mango, Sorbet, Peony, Saffron |
| Tech | Blueprint, Electric, Terminal, Blueprint paper, Inkstone, Titanium |

## What a profile restores

MainExample and Gallery save preferences without a design snapshot by default. In **Profiles**, choose **Export** and then **Include design** for a reusable design copy. **Values only** removes the design from the copy. Both options leave the stored profile unchanged.

| Call | Exported data |
| --- | --- |
| `Profiles:export(name)` | Exact saved profile, including its design if present |
| `Profiles:export(name, true)` | Saved preferences plus the stored design, or the current window design when none was saved |
| `Profiles:export(name, false)` | Saved values, layout and available theme without a design snapshot |

Overwriting a full profile with design saving off retains its existing design. Turn on `saveDesign` to refresh the design at every save. The [Profiles example](../Examples/Components/Profiles.client.luau) demonstrates this mode.

Long dropdowns recycle buttons. Read selections from the control or callback. A button instance can represent a different item after a scroll. For a color picker, closing without applying always discards the draft, including on a cached reopen.

Numbered controls store their values through the same stable IDs. Set `saveDesign=true` to include design metadata for a new window. See [Design profiles](Variants.md#save-load-and-recreate).

Profiles omit local search queries, uncommitted edits, hover states, open popups, progress displays and script-enforced dock locks. Set `saveDesign = true` to include design tokens and numbered variants for use when constructing a new window. Controls with `save = false` remain under application control.

| Saved group | Restored values |
| --- | --- |
| Controls | Toggle states including hidden children, decimal sliders, both range endpoints, list and table keys, single-line inputs, notes and independent swatches with transparency |
| Toggle add-ons | Saved values under their scoped ID or global flag, even when the menu is closed |
| Navigation | Last content tab and subtab, section tabs, table sort order, folded groups, scroll positions, dropdown pages and paged or flat overrides |
| Window | Position, dimensions, scale, dock side, detached placement, holder width and height, sidebar collapse, player dock lock, watermark visibility and position |
| Preferences | Smooth dragging and its duration, page transition, hide animation, font family, style, per-label sizes, live preview and notification position |
| Shortcuts | Keys, modes, enabled states, toggle states, key list position, visibility and minimization. This includes the Next theme shortcut |
| Include theme enabled | Preset, custom palette, rail, tab list and page colors, individual transparencies and shadows |

The **Include theme** option applies to the snapshot being written. Turn it off to keep the current palette when loading that profile. The shortcut remains a layout preference.

Loading a profile restores committed values through their setters. Button actions are never replayed. A typed value commits before its display animation finishes. Open dialogs, unfinished color previews, clipboard contents, notifications and held keys are temporary. Use `save = false` to exclude an ordinary control from profiles.

## Using saved profiles

Use `Profiles:list()` to inspect profiles, `Profiles:rename("Evening", "Night")` to rename an existing entry, and `Profiles:remove("Night")` only when the player confirms deletion. Wrap writes in `pcall` so the UI can report invalid names or unavailable storage. Autoload runs after mounting. Existing profiles remain readable when optional layout fields are absent.

```luau
local ok, result = pcall(function()
    return Profiles:save("Evening")
end)
if ok then
    Window:notify("Saved Evening.")
else
    warn(result)
    Window:notify("Could not create Evening. Check the name and storage.")
end
```

A blank Baseplate uses session storage by default. The optional storage Script runs in ServerScriptService. Test persistent DataStore saves in a separate published test experience configured for Studio API access. Use a dedicated test store and avoid real player data.

## Interactive examples

| Sample | Try it |
| --- | --- |
| [Segments](../Examples/Components/Segments.client.luau) | Select Near, Mid or Far and watch the active selection move. |
| [IconStrip](../Examples/Components/IconStrip.client.luau) | Choose an icon or replay the selection movement. |
| [Graph](../Examples/Components/Graph.client.luau) | Edit points and sample eased segments. |
| [LineChart](../Examples/Components/LineChart.client.luau) | Append samples and move the shared cursor. |
| [SectionDock](../Examples/Components/SectionDock.client.luau) | Rearrange, float and reset sections. |
| [Curve](../Examples/Components/Curve.client.luau) | Drag the handles, then replay a change to the whole curve. |
| [ItemGrid](../Examples/Components/ItemGrid.client.luau) | Search finishes, change pages and replay a tile selection. |
| [BarChart](../Examples/Components/BarChart.client.luau) | Select a bar, then replay a data update. Profiles store the selected ID. |
| [BindTable](../Examples/Components/BindTable.client.luau) | Click a key to rebind it or replay a mode change. Each table shows the same shortcuts. |
| [Console](../Examples/Components/Console.client.luau) | Try split scrolling, quick configurations, appearance controls and shortcuts. |
| [Appearance](../Examples/Components/Appearance.client.luau) | Mix a style and a layout, change spacing and transparency, then restore a profile. |

## Live appearance and settings

Use `UI.new({appearanceSettings=true, quickProfiles=true, saveDesign=true})` to enable appearance editing, the profile shortcut and saved design settings. Call `Window:openSettings("Header")` after mounting. General stands alone. The text-only Appearance group contains Layout & style, Colors, Backgrounds, Spacing, Typography, Motion, Effects, Color picker and Header. For a custom tab use `Window:createAppearancePage(tab)`, `Window:createSpacingPage(tab)` or `Window:createBackgroundPage(tab)`. Keep one editor for each preference.

### Surface effects

**Section shadow** in **Settings → Appearance → Effects** changes all section cards independently of the window and controls. Choose Shadow or Both to give every card a shadow. Default follows each section design. Off removes the effect, and Glow keeps only the glow. The master Shadows switch still controls shadow visibility. Use **Reset section shadow** to restore the initial mode and values for cards alone.

```luau
Window:setSurfaceEffects({
    sections = "Shadow", sectionShadowOpacity = 30, sectionShadowBlur = 6,
    sectionShadowOffset = 2, sectionShadowSpread = 0,
})
```

The four section settings accept whole numbers or `"Auto"` and persist with the layout. Automatic opacity follows the shared shadow opacity. Automatic blur and offset follow the section design or the shared shadow controls. With Classic and the Default theme, raised sections use 6 px blur, 2 px downward offset and zero spread. Switching to another theme returns the cards to their style settings. Explicit section overrides take priority across theme changes.

**Window background** controls the outer surface independently. Use `Window:setSurfaceEffects({window="Both", windowGlowOpacity=24, windowShadowBlur=20})`. Each window override accepts a whole number or `"Auto"` to follow the style and shared settings. The sliders show the effective values rounded to the nearest whole unit. Saved profiles retain each explicit override. **Reset window effects** restores the window's initial mode and overrides while preserving the other effect groups.

| Option | Units and range |
| --- | --- |
| `windowGlowOpacity`, `sectionShadowOpacity` | 0–100 percent |
| `windowGlowBlur`, `windowShadowBlur`, `sectionShadowBlur` | 0–32 px |
| `windowGlowSpread`, `windowShadowSpread`, `sectionShadowSpread` | 0–6 px |
| `windowShadowOffset`, `sectionShadowOffset` | −8 to 12 px vertically |

Open **Settings → Appearance → Effects**. Choose a shared control treatment, then override individual families. The preview controls on the right are temporary. The choices apply to existing and newly built controls.

```luau
Window:setSurfaceEffects({
    controls = "Default", checkboxes = "Glow", sliders = "Both",
    switches = "Shadow", dropdowns = "Glow", buttons = "Off",
    inputs = "Inherit", colorPickers = "Inherit",
    tabs = "Glow", subtabs = "Shadow", sections = "Default",
    window = "Default", panels = "Default", popups = "Default",
    glowColor = "Accent", glowOpacity = 38, glowBlur = 9, glowSpread = 1,
    shadowBlur = 8, shadowOffset = 2,
})
local effects = Window:getSurfaceEffects()
```

- All groups accept `Off`, `Shadow`, `Glow` and `Both`. The seven control families also accept `Inherit`, which follows `controls`. The shared controls, subtabs, sections, window, panels and popups accept `Default` for the design's own treatment. Classic uses a window shadow with 26 px blur, 4 px spread, 6 px downward offset and 64% opacity (`ShadowTransparency = 0.36`). Automatic values follow the style when switching presets. Explicit overrides take precedence. A soft accent at 40% of the configured glow opacity follows its outer edge. The starting 38% setting gives a 15.2% halo. **General → Shadows** toggles both automatic layers. Choose Off for the window to remove them or Glow for the full amount. Other presets and focused projects omit the automatic halo. Tab effects start off. Inactive navigation items have no layers.
- Pass `surfaceEffects` at construction to change initial values. A patch changes only the listed fields. Pass `nil` to restore the constructor choices. The getter returns a copy. Profiles retain overrides under `layout.surfaceEffects`. Design exports retain them when reconstructing a window. Legacy profiles start from the constructor choices.
- `glowColor` accepts `"Accent"`, a Color3 or six hex digits with an optional #. Opacity runs from 0 to 100 percent. Blur uses 0–32 px, spread 0–6 px and vertical offset −8 to 12 px. Use integers. **General → Shadows** controls dark shadows. Change their color and transparency through the theme. A custom glow remains independent of theme changes.

### Page holders

Use **Settings → Appearance → Header → Subtabs → Page**, then choose **Page style**. Call `Window:setHeader({subtabs="Page",subtabType=3})` for an underline. The number remains saved when the row returns to the dock. Read the names from `Leny.subtabStyles`.

| ID | Name | Selected state |
| --- | --- | --- |
| 1 | Rounded | Original filled selection on the sidebar surface |
| 2 | Segmented | Raised contrast inside a bordered track |
| 3 | Underline | Accent line under the label |
| 4 | Pills | Separate rounded backgrounds |
| 5 | Outline | Accent border on an open row |
| 6 | Text only | Accent label without a surrounding panel |
| 7 | Capsule | Fully rounded track and selection |
| 8 | Raised | Filled selection with a default shadow |
| 9 | Dot | A 6 px leading dot with a configurable gap before the label or its icon. Inactive tabs reserve the same space. |
| 10 | Inset | Accent outline inside a bordered track |
| 11 | Solid | Accent fill with contrasting text |
| 12 | Dropdown | Current page and chevron open the grouped list. The same buttons retain their fold state. |
| 13 | Fit labels | A leading, content-sized strip grows for longer labels and scrolls at its width limit. |
| 14 | Short line | A 20 px mark aligned to the label. |
| 15 | Center dot | A single round mark below the label. |
| 16 | Three dots | A larger center dot with two smaller neighbors. |
| 17 | Split dash | A pair of short horizontal strokes. |
| 18 | Diamond | A rotated square under the active label. |
| 19 | Tapered line | A 36 px stroke fading toward both ends. |
| 20 | Micro line | A thin 12 px accent. |
| 21 | Dot and line | A small dot followed by a rule. |
| 22 | Morse | Two short dashes around a longer stroke. |
| 23 | Long and short | A line with a small tail. |
| 24 | Slashes | Three diagonal ticks. |
| 25 | Beveled cap | A stepped accent along the selected page’s top edge. |
| 26 | Side brackets | Two short vertical accents on the selected page. |

Type 9 follows the text or icon when the row stretches or the Settings dropdown expands into individual pages. It keeps the configured icon gap. To place a dot below the label instead, choose type 15.

Use `markAlign="Left"`, `"Center"` or `"Right"` with IDs 14–24. Left places the mark under the first letter, excluding the button inset, icon and dropdown chevron. This setting is saved separately from the placement of the whole strip. The full example shows live samples under **Variants → Explore → Tab indicators**. In Settings use **Appearance → Header → Indicator alignment**.

Under **Settings → Appearance → Header → Page style**, choose a treatment or use `Window:setHeader({subtabs="Page header",subtabType=16})`. These styles follow the accent and reduced-motion setting. Long rows use arrow buttons and native scrolling. Choosing an off-screen page brings it into view.

Set **Page alignment** to Auto, Left, Center or Right. Auto preserves the original balanced buttons on a full row, centers manual widths and starts Fit labels at the leading edge. Explicit alignment moves the group inside a wide holder and places a shorter holder against the corresponding page margin. Scrolling takes precedence when space runs out. The primary dock and page caption have separate alignment rules.

```luau
Window:setHeader({subtabs="Page", subtabType=13, tabAlign="Right"})
Window:setHeader({subtabs="Page header", tabAlign="Left", format="Tab only"})
```

**Page header** shares one row with the page title and Filter. A compact window shortens or hides the title, then uses the dropdown temporarily if fewer than 226 layout units remain. The filter borrows the row while open. Closing it restores the page controls. Standalone height and spacing preferences return when switching back to Page.

Use `tabDisplay="Icons"`, `"Icons and text"`, `"Text"` or `"Grouped"` in the same header table for primary navigation. The rail adapts to compact widths. Settings subtabs stay text-only. The page holder is hidden on tabs with no subtabs.

### Compact header

In **Settings → Appearance → Header → Top bar**, turn off **Show top bar**. This removes the title strip and its divider. Enabled search and configuration icons move to the right of Filter in their selected order. Each shortcut keeps its own switch. Choose **Title position → Tab holder** to keep the title on a wide rail. To move the window, drag the title in the rail, the page title if visible or the grip at the bottom center. The subtab grip moves only the subtabs.

```luau
Window:setHeader({showTopBar=false,configs=true,search=true,subtabs="Page header"})
```

The compact row uses the same search, profile and subtab controls. When space runs low, the page caption gives way first, then the strip switches to a dropdown. Switching to Profiles hides secondary navigation on that page. Returning restores the selected subtab and the same holder design. A deliberate profile load can apply different saved settings.

### Grouped sidebar

Open **Settings → Appearance → Header**. Under **Grouped sidebar**, edit the title badge, initials, subtitle, category headings, nested indentation and selection fade. Under **Profile shortcuts**, **Show user row** hides or shows the complete footer. **Show user icon** and **Show user labels** let you display either detail independently. If both are hidden, the row releases its space. **Show title icon** in **Grouped sidebar** controls the initials above the tabs. The title and subtitle fields change the displayed footer text only. Clear them to restore the application labels. Hiding the footer returns its space to the scrollable tab list. The named profile and footer appear on full-height sidebars when there is room.

Without the title icon, the title area contracts to 36 pixels for one line or 46 pixels with a subtitle. Hiding the entire footer gives the list another 54 pixels. The dock controls follow the bottom of the list. Older vertical docks with `brand` or `account` content also release those blocks when hidden. Save a named profile to keep these choices. Loading it applies the layout even before you open Settings.

```luau
Window:setHeader({
    showBadge=true, showCategories=true, showIndent=true, selectionFade=true,
    showProfileName=true, showFooter=true, showFooterIcon=true, showFooterText=true,
    footerTitle="", footerSubtitle="", sidebarHeight="Auto", sidebarWidth=0,
})
```

These are the base defaults. Profiles store the choices under `layout.header`. Switching presets can change these presentation switches. The user's title, footer labels, search visibility and config visibility are preserved.

Set **Sidebar height** to **Full height** to apply a grouped left rail, tab-holder title and header subtabs with the page caption hidden. The current theme stays in place. **Standard** uses the separate header geometry. **Auto** follows the selected layout. The grouped **Sidebar width** accepts 140–224 px. **Automatic sidebar width** restores adaptive sizing. A pinned dock retains its placement. A narrow view can temporarily reduce the width or use the normal header. A custom layout policy can specify `railRatio` from 0.16 to 0.30 for its preferred share of the window.

For a labeled side rail, set **Header → Grouped sidebar → Tab labels** to **Grouped**. To apply the complete Navigator preset, call `Window:setLayoutPreset("Navigator")`. Give adjacent tabs the same `category` for one shared heading. The optional `indent=true` offsets the row. Both are presentation options and leave page IDs and callbacks intact. Vertical rails use the expanded layout where space allows. Compact screens fall back to the usual controls.

```luau
Window:setHeader({
    titlePlacement="Tab holder", tabDisplay="Grouped",
    monogram="WS", subtitle="Personal project",
    subtabs="Page header", subtabType=12,
    headerLine=false, railLine=false, sidebarLine=false, rowLines=false,
})
local LibraryTab=Window:createTab({text="Library", category="Workspace", icon="grid"})
local Display=Window:createTab({text="Display", indent=true, icon="eye"})
```

Use `titlePlacement="Top bar"` to return the title. The title follows the tab holder where there is space. Search, the profile icon and the drag area remain available. Classic places the title in the top bar. Choose a grouped sidebar and move the title to the tab holder to display branding. In **Header → Grouped sidebar**, enter a numeric **Logo asset ID** to show an image in the 32 px slot. Clearing the ID hides the slot. Enable **Show title icon** to display initials instead. `Window:setHeader({logo="123456789"})` accepts a Roblox image asset ID in decimal or `rbxassetid://` form. Use `Window:setHeader({showBadge=false})` to keep the ID and reclaim the space. Save a profile to retain your choices. Set the initials and subtitle in **Header**. Omit the initials to use the first character of the title. Four independent switches control the top bar rule, tab separator, page edge and automatic control separators. Explicit divider controls remain in the content.

### Subtab holder

Drag the six-dot grip above a vertical list or at the right of a horizontal row. Drop on the page to move the subtabs above its sections. Drop on the title row to put them beside Filter. Drag from there back onto the icon bar to dock them again. The preview highlights the destination. Release elsewhere or press Escape to cancel. Locking the dock hides the grip. The list itself still scrolls and selects pages normally.

For the same placement without dragging, set **Settings → Appearance → Header → Subtabs** to **Page**, **Page header** or **Dock**. The chosen placement is stored in `layout.header.subtabs` in a named profile, even in a window without the Settings editor. A profile saved before the first move records the initial dock position. An author-enforced dock lock takes precedence on load. The caption, active page and custom sizing survive a move.

The rounded holder uses the Tab holder background. Short left and right arrows appear only when more subtabs are available in that direction. The strip still supports scrolling and reveals the selected tab. On page, header, top and bottom rows, a grouped label opens its menu when the full set of pages would overflow or automatic expansion is off. Returning to a side dock restores the folded groups.

```luau
Window:setHeader({
    subtabs = "Page",
    alignSubtabs = true, tabTop = 6, tabBottom = 12,
    tabHeight = 40, tabRadius = 10,
    tabPaddingX = 5, tabPaddingY = 5, tabGap = 6,
    tabIconGap = 5, subtabIconGap = 4,
    subtabDotGap = 6, autoExpandGroups = true,
})
```

All dimensions except width percentage are integer UI units before scaling. These settings also work in the constructor's `header` table.

| Setting | Key | Range | Default |
| --- | --- | --- | --- |
| Align to sections | `alignSubtabs` | true or false | true |
| Side margins | `tabLeft`, `tabRight` | 0–48 each | Section edges |
| Vertical margins | `tabTop`, `tabBottom` | 0–48 each | 6, 12 |
| Page corner radius | `tabRadius` | 0–22 | 10 |
| Centered width after margins | `tabWidthPercent` | 50–100% | 100% |
| Page holder height | `tabHeight` | 36–84 | 40 |
| Horizontal and vertical space inside the row | `tabPaddingX`, `tabPaddingY` | 0–32, 0–20 | 5, 5 |
| Gap between horizontal buttons | `tabGap` | 0–24 | 6 |
| Tab icon to label | `tabIconGap` | 0–20 | 5 |
| Subtab icon to label | `subtabIconGap` | 0–20 | 4 |
| Indicator dot gap | `subtabDotGap` | 0–20 | 6 |
| Expand groups when they fit | `autoExpandGroups` | true or false | true |

Under **Settings → Appearance → Header → Subtab holder**, choose the **Dot** page style to see **Indicator dot gap**. It controls the space after the leading dot and before the first icon or letter. It leaves the icon-to-label gap and marks below the label unchanged. **Reset holder** restores 6 px and enables automatic expansion.

```luau
Window:setHeader({subtabs = "Page", subtabType = 9, subtabDotGap = 10, autoExpandGroups = true})
```

Profiles store both preferences. Leny decides which groups fit each time it lays out the row, so loading a wide layout on a small screen can show menus again. Set `autoExpandGroups = false` to keep group menus on wide rows. Style 12 always uses one page selector.

**Horizontal groups adapt to available space.** With `autoExpandGroups` enabled, show the individual pages of every group when the complete row fits. Measure their labels at the current font and scale. Account for icons, the dot and its gap, button padding, gaps and the grip. When space runs out, show the group menus again. Test both custom groups and Settings → Appearance. Preserve the selected page, close obsolete menus and recheck after resizing or changing fonts. Keep vertical groups collapsible and respect an explicit Dropdown style.

Use **Settings → Appearance → Header → Icon spacing** or `Window:setHeader({tabIconGap=5, subtabIconGap=4})`. Each gap starts at the edge of the icon frame. A glyph may include a small inset of its own. The icon and text stay together when the button stretches. Text-only items keep their original alignment. Older profiles inherit the window defaults.

**Align to sections** follows the outside edges of the section grid as you resize the window, change layout or edit page padding. Setting a custom left margin, right margin or width switches to manual sizing. Turn alignment back on in **Page subtab padding** or call `Window:setHeader({alignSubtabs=true})`. Saved profiles remember the mode. Height, inside padding, corner radius and vertical gaps work in both modes.

The default 40 px page holder fits 28 px buttons, 5 px above and below, and a 2 px clearance. Use **Reset holder** to apply the default dimensions to a saved design. Short rows divide the available width between their buttons. Overflowing rows scroll. The corner inset counts toward the inner padding. Horizontal buttons keep at least 26 units of height. The holder reserves space for a whole tab where possible. A small viewport can reduce padding, limit the requested height or increase the rendered width without overwriting the profile.

The docked strip has its own size. `Window:setDockSize(160, 56)` sets side width (100–280) and top or bottom height (46–120). Pass nil to preserve either preference. `Window:getDockSize()` returns both requested dimensions. `Window:resetDockSize()` returns to the starting size. Settings and the draggable divider share the same values. Ribbon uses a fixed shared row.

### Window title and page captions

```luau
Window:setHeader({
    title = "Workspace", order = {"Title", "Configs", "Search"},
    titleAlign = "Center", pageAlign = "Left", gap = 8,
    search = true, configs = true, format = "Breadcrumb", separator = "/",
})
Window:setPageTitle("Controls", "Components/General")
Window:setPageTitle(nil, "Components/General") -- Restore the generated label.
```

Use one of the six order IDs, a value from `Leny.headerOrders` or an array with each part once. Both alignments accept Left, Center and Right. The gap accepts 0–24. The Configs slot is a folder icon. Set `quickProfiles=true` to show it initially. An explicit `header.configs` value wins. Use **Settings → Appearance → Header → Show config icon** or `Window:setHeader({configs=false})` to hide it. The title reclaims the space. Use `Window:setHeader({configs=true})` to show it again. Visibility and order are stored in the profile. `Window:openProfiles()` works even when the icon is hidden. Choose Breadcrumb, Page only, Tab only or Hidden and a separator of /, ›, · or —. Set `header.pages` to a map keyed by the original page IDs. Omit the second argument to rename the current page. Visible captions leave search, profile and navigation IDs intact.

### Individual control padding

Open **Settings → Appearance → Spacing → Individual padding**. Search by element name, section or stable ID, then select a result. The second line shows its ID. Open a deferred page once before searching for its elements. Adjust **Left**, **Right**, **Top** and **Bottom** independently from 0 to 32 px. **Reset this element** restores that ID's initial padding. In the live preview, search for `spacing.sample` to edit Intensity alone.

```luau
local Level = Section:createSlider({id="audio.level",text="Level",padding={right=4}})
Level:setPadding({left=8,top=4})
Window:setControlPadding("audio.level",{bottom=6})
local padding = Window:getControlPadding("audio.level")
-- Level:setPadding(nil) resets just this control.
```

Left and right insets move the contents inside the row. Top and bottom add space outside its natural height. A narrow cell may reduce horizontal insets temporarily. The requested values are preserved. Section padding and row spacing still apply. You can also target a button group, a single action in the group or a toggle add-on through its handle.

Use `controlPadding={["audio.level"]={left=8}}` at construction to provide initial overrides. Runtime changes use `layout.controlPadding` and are included in design exports. Give each element a stable ID, particularly when two rows share a label. Search text, page number and the selected editor target are temporary.

### Layout, style and spacing

In the full DevKit, enable `appearanceSettings=true` and open **Settings → Appearance → Layout & style**. Use `Window:setLayoutPreset("Studio")` to apply a starting point and read `Leny.appearanceChoices.presets`, `.layouts` and `.styles` for the ten choices in each Settings list. The three arrays use the same order. `Leny.layoutPresets`, `Leny.layouts` and `Leny.styles` preserve all supported names for existing scripts. When a profile uses an additional style, the selector shows its name without adding it to the menu. A focused build keeps the project's own defaults and omits the preset buttons. Include only the design requested for a custom library.

#### Use the Onyx layout with the Classic appearance

Start with Classic. Set **Apply** to **Layout only**, then click **Onyx**. The navigation, spacing and section title placement change while colors, fonts, control variants and effects stay in place. This works with every preset. **Full preset** applies the matching style too. The gallery remembers this preference. A direct call uses the full preset unless you pass the second argument.

```luau
Window:setLayoutPreset("Onyx", "Layout only")
Window:setHeader({sidebarWidth=172,showTopBar=false,showBadge=false,showFooter=false})
```

To change only the sidebar of the current layout, use `Window:setHeader({sidebarHeight="Full height"})`. In a custom library, set the intended options at construction or during setup. The comparison gallery is optional.

| Preset | Navigation and content | Style |
| --- | --- | --- |
| Classic | Top bar, left icon rail, docked subtabs, breadcrumbs and two equal columns | Classic |
| Onyx | Narrow dark sidebar, compact page menu and captions above the cards | Onyx |
| Fluent | Light labeled navigation with left-aligned page tabs above the cards | Daylight |
| Studio | Compact tool rail with docked navigation and independently scrolling columns | Console |
| Inspector | Right tool rail, wide primary panel and a page dropdown | Graphite |
| Ribbon | Shared top strip, marine panels and cyan highlights | Marine |
| Material | Top navigation, pill tabs and balanced cards with generous margins | Pill |
| Reader | Single warm column, centered text tabs and a micro underline | Linen |
| Toolbar | Icons and text above a compact split-dash navigation row | Cloud |
| Palette | Floating tool strip and a centered, fitted page holder | Violet ink |

The remaining presets are available by name for existing scripts and profiles.

<details>
<summary>Additional API presets</summary>

| Preset | Navigation and content | Style |
| --- | --- | --- |
| Cupertino | Bottom navigation, pale panels and a segmented page strip | Porcelain |
| Dashboard | Bright top navigation and a side list with a wider primary column | Cloud |
| Workspace | Warm graphite panels between opposing tool rails | Graphite |
| Minimal | Dark single column and a dot below the active page | Carbon ink |
| Shelf | Bottom tools, right-side list and amber highlights | Carbon ink |
| Navigator | Grouped sidebar, frosted white cards and a tapered rule | Daylight |
| Cobalt | Independent scrolling columns and a dot with a short line | Cobalt |
| Jade | Wider secondary column, open spacing and left-aligned short marks | Jade |
| Slate | One wide column, a compact shortcut and right-aligned micro lines | Slate |
| Dusk | Violet panels, centered three-dot indicators and balanced cards | Dusk |

</details>

**Section titles** uses `headingPlacement="Auto"` to follow the style. Choose `"Inside"` or `"Above"` to position inherited titles. Tabbed sections and explicitly decorated cards keep their own headings. **Preset buttons** changes the DevKit gallery from paired `"Rows"` to a single `"Column"` without replacing the actions. Use `Window:setAppearanceOptions({headingPlacement="Above",presetButtons="Column"})`. A full preset restores automatic heading placement and keeps the gallery arrangement. Both values survive profile reload.

The [Onyx example](../Examples/Components/Onyx.client.luau) demonstrates the complete layout with interactive switches, inline sliders, dropdowns and expandable controls. The toolbar uses the active profile name, updates after rename or removal and opens the profile menu from the footer. It retains the user's search and profile visibility choices. A narrow window, alternate title placement, visible page caption or separate subtab row uses the standard header to preserve access to the controls.

These layouts use familiar navigation patterns from [NavigationView](https://learn.microsoft.com/en-us/windows/apps/develop/ui/controls/navigationview), [adaptive navigation](https://developer.android.com/develop/ui/compose/layouts/adaptive/build-adaptive-navigation), [header bars](https://developer.gnome.org/hig/patterns/containers/header-bars.html) and [editor workspaces](https://code.visualstudio.com/docs/configure/custom-layout). Compact and Split remain aliases for Fluent and Studio. Choose **Plain section titles** or call `Window:setAppearanceOptions({plainSections=true})` for simple inherited titles. Explicit section types still take precedence. New presets use plain headings so square title bands do not intersect rounded cards.

Applying a full preset replaces window spacing, density, corners, page caption format, subtab sizing, layout and style. Dock locks, custom titles, section overrides, motion, tool visibility and **Keep current font** are respected. Choose **Classic** to return to the default arrangement. Save a configuration to retain the resolved choices and any later edits. Enable **Include theme** to restore colors. The layout presets and color presets are separate controls.

- Use `Window:setStyleMode("Paper")` to restyle the current layout and `Window:setLayoutMode("Ribbon")` to change the geometry separately. Read `Leny.styles` and `Leny.layouts` for available names. Styles can set the font family, size, heading style and role overrides. `Window:setAppearanceOptions({keepFont=true})` keeps current typography.
- Set `density` to Default, Compact, Comfortable or Spacious and `corners` to Default, Square, Soft or Round. Set `motionSpeed` to Normal, Quick, Relaxed or Off. For `feedback` and `popupMotion` choose By variant, Instant, Ease, Spring, Pop, Bounce, Sweep or Turn. The numeric animation IDs remain 0–6.
- `Window:setSpacing({PagePadding=12, SectionGap=10})` changes page margins (4–30) and card gap (0–36). The four remaining fields work globally or for a section. Use `Window:setSpacing({SectionPadding=10, RowPadding=4, RowHeight=36, ComponentSpacing=2}, "main")` for a section with ID main. The ranges in that order are 6–20, 2–12, 24–64 and 0–20. Pass nil as the first argument to reset the selected scope. The section declaration also accepts `spacing`.
- **Colors → Tab list** sets `Sidebar`, the subtab holder background. Classic defaults to `#1A1D21` with `SidebarTransparency = 0.14`. **Colors → Icon rail** sets `Rail`, the primary icon strip. Classic uses `#20252B` with `RailTransparency = 0.12`. `Page` colors the content area. Both have separate opacity controls.
- Backgrounds has independent controls for Window, Rail, Sidebar, Page, Section, Control, TabOn, TabOff and Shadow. The theme uses a Transparency suffix and a fraction from 0 to 1. For example, `Window.Theme:setTheme("PageTransparency", 0.15)` corresponds to 15% in Settings.

### Color picker popups

Choose **Settings → Appearance → Color picker → Popup design**. Open **Try popup** to edit a sample. The main example also lists each menu on **Variants → Picker popups**. The popup layout is independent of the trigger and editor `type`, block order and animation.

```luau
Window:setPickerPopupType(3)
Section:createPicker({id="heading", text="Heading"})
Section:createPicker({id="accent", text="Accent", type=1, popupType=7, animation=2})
```

| ID | Menu | Interaction |
| --- | --- | --- |
| 1 | Classic | Standard editor, code, preview, transparency and actions |
| 2 | Split | Separate tool column with the active swatch |
| 3 | Compare | Before and after colors. Click the original to recover color and transparency. |
| 4 | Quick palette | Pick from 24 swatches |
| 5 | Tone ladder | Try eight shades of the current color |
| 6 | Harmony | Try related hues |
| 7 | Hue ring | Choose among 24 hue positions around a live sample |
| 8 | Channels | Adjust numeric color channels with sliders |
| 9 | Vertical opacity | Adjust opacity on the side rail |
| 10 | Compact | Short layout with a narrow-screen fallback |
| 11 | Text preview | Inspect text on light and dark surfaces |
| 12 | Joined editor | Shared beveled tabs over a color editor and palette or animation controls |
| 13 | Segmented editor | Inset segmented selector and the same two editor pages |

A picker with `motion=true` shows Animations as its second tab. Adjust playback, mode, speed or keyframes. These changes update the motion control directly. The base swatch still needs Apply. Without motion, the second tab offers 24 shades. The color field also accepts `#RRGGBBAA` and `R,G,B,A`. Hex alpha ranges from 00 to FF and decimal alpha from 0 to 1, where 1 means opaque. The stored Roblox transparency is one minus alpha.

The constructor accepts `pickerPopupType`. `Window:setPickerPopupType(nil)` restores the constructor default. An individual `popupType` takes priority. Use `Leny.pickerPopupTypes` to read the enabled IDs. The window selection is saved with the layout. Per-control presentation overrides use design saving and stable IDs. Apply commits the value. Closing a menu discards previews. A focused build keeps one menu, selected with `--picker-popup` or Classic if omitted.

### Color editor arrangement

`Window:setPickerOrder("Code first")` accepts Standard, Code first, Actions first, Preview first and Compact tools, their numeric IDs, or a permutation of all five blocks. For example, use `Window:setPickerOrder({"Preview","Editor","Code","Transparency","Actions"})`. A picker declaration can override `pickerOrder`. Apply commits the color and transparency. Dismissing the popup discards the draft. Use `picker:set(color, transparency, silent)` to update programmatically.

### Interactive controls and profile data

| Section method | What to try | Profile behavior |
| --- | --- | --- |
| `createSegments`, `createIconStrip` | Supply string items or records with stable IDs. Select with `row:set(id)`. | Restores the chosen ID. |
| `createItemGrid` | Use `row:filter(query, group)` and `row:setPage(n)`. | Restores the selected ID. The application supplies the dataset. |
| `createCurve` | Use 2–16 points. Edit with `row:setPoint(i, y)` and read with `row:sample(x)`. | Restores the editable point values. |
| `createBarChart` | Use records with id and value. Call `row:setValues({12, 9, 4})` to refresh the series. | Saves the selection. The underlying series stays with the application. |
| `createBindTable` | Filter and rebind registered shortcuts. | Follows the window's bindings and key modes. |

Ctrl+F opens search by default. Enable `quickProfiles=true` for the configuration folder icon. Use `watermark=true, liveWatermark=true` to show live metrics. `Window:createStatusPanel({text="Status", items={"Ready"}, visible=true})` returns a panel with `setItems` and `setVisible` methods.

A named profile restores the layout, header, spacing, typography, surface transparency, panel state, picker order and registered values. `Profiles:setAutoload(name)` selects a profile for the next mount. To change the current one, call `Profiles:load(name)`. Use `Window.SaveManager:setAutoSave(true, 1.3)` to opt into delayed writes to the active named profile for this session. Set a delay of 0.5–60 seconds. `Window:exportDesign()` records the reusable design and element choices. Use `saveDesign=true` to include that snapshot in a value profile. Save a named profile for player preferences such as the dock dimensions. Keep item sources, callbacks, temporary filters and uncommitted changes in the application.

Autosave also follows page and section choices, table sorting, dropdown paging, theme changes, docking, motion, typography and panel preferences. An active named profile is required. Restoring a profile does not schedule a second write.

The JSON importer accepts up to 512 KiB per profile. The optional Roblox storage adapter limits the entire encoded profile list to 512 KiB per player. A large gallery with design snapshots can fill that list quickly. Leave `saveDesign` off for value-only profiles. A session store expires when Play ends.
