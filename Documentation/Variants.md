# Numbered element designs

Leny UI DevKit 1.10.0 · Luau · Roblox Studio

The full catalog contains **356 choices across 18 families**. Single and range sliders share 24 track designs. Each family starts at type 1. In the main example, choose **Actions → Browse variants** to compare controls or **Settings → Appearance** to change layouts.

## Choose project defaults

When using Leny UI directly, omit `type` to inherit the window default. Use the catalog to explore the available designs or specify a particular treatment in a design brief.

For a custom library, [generate a focused build](QuickStart.md#select-a-reference-design) with one design per required family. With `--only "Checkbox=4;Dropdown=3"`, every checkbox inherits design 4 and every dropdown inherits design 3. Add another ID only when the interface needs a second design. For example, `Checkbox=12,1` makes 12 the default and enables `type = 1` for a specific row.

`UI.defaultTypes` is the read-only table of project defaults. `UI.new({types=...})` can change an enabled choice for a specific window. A control can override it with `type`. Imported design records are applied when their IDs match. Use stable IDs and retain any types the imported design needs.

## Try the examples

Open the [example index](../Examples/README.md) for the Studio folder and each component script. [VariantDefaults](../Examples/Components/VariantDefaults.client.luau) reads sparse type IDs and previews the inherited checkbox. [Animations](../Examples/Components/Animations.client.luau) replays all seven effects. [DesignProfile](../Examples/Components/DesignProfile.client.luau) restores the presentation before it loads editable values.

The numbered designs are available in the DevKit’s separate comparison scripts. Open **All types** to see each design. Select a motion page to replay it. Where available, **Use in code** displays the options for one design. Ordinary examples inherit the project defaults.

Decorative sections and dividers have no activation effect in the library. Their comparison scripts provide title and artwork previews. Do not add an animation option to a section or divider to reproduce those previews.

## Pick by number

```luau
local UI = require(game:GetService("ReplicatedStorage"):WaitForChild("Leny"))
local window = UI.new({
    title = "Playback",
    tokens = {SectionPadding = 12, CheckboxSize = 16, LabelGap = 8},
    theme = {PrimaryColor = Color3.fromHex("AFE0FF")},
    saveDesign = true,
})
local page = window:createTab({text = "Audio", icon = "audio"}):createSubTab({text = "Mixer"})
local mix = page:createSection({text = "Output", id = "output"})
local enabled = mix:createCheckbox({
    text = "Enabled", id = "on", type = 1, animation = 2, state = true,
    callback = function(value) print("Enabled", value) end,
})
mix:createSlider({text = "Level", id = "gain", type = 1, default = 64, suffix = "%"})
mix:createDropdown({text = "Mode", id = "mode", type = 1, list = {"Mono", "Stereo"}, default = "Stereo"})
mix:createPicker({text = "Accent", key = "PrimaryColor", id = "accent", type = 1})
window:createProfiles()
window:mount()
```

Checkbox type 1 draws a checkmark inside a 14-unit accent fill with a 16-unit outer frame. The fill follows the active theme. Clicking the square or its label toggles the same value. Section type 1 retains the classic card. Section type 2 adds a diamond marker. Its top rule appears on square cards only. Explicit type selections take precedence over inherited heading styles. Each element can be configured independently of the window layout.

## Catalog

The final ten IDs in each family are additional visual treatments. Controls reuse the established geometry, input, keyboard and value behavior. For example, slider 13 uses the stacked circle with a fine border. Pickers 11–20 pair the first ten editing layouts with new swatch and panel finishes. Sections 21–30 keep the title plain and change the card. Dividers 7–16 use separate line patterns. A focused build retains only the selected public IDs and their required drawing code.

| Family | Method | Type numbers and designs |
| --- | --- | --- |
| `Checkbox` | `createCheckbox` | **1** Inset tick · **2** Outline tick · **3** Round tick · **4** Radio dot · **5** Solid square · **6** Diamond · **7** Cross · **8** Plus · **9** Dash · **10** Double ring · **11** Flag · **12** Pixel tick · **13** Hairline inset tick · **14** Frosted outline tick · **15** Halo round tick · **16** Twin edge radio dot · **17** Bevel solid square · **18** Soft tint diamond · **19** Inset cross · **20** Edge fade plus · **21** Notched dash · **22** Two-tone double ring · **23** Recessed light · **24** Double box |
| `Switch` | `createSwitch` | **1** Pill · **2** Slim · **3** Square · **4** Outline · **5** Power · **6** Split · **7** Material · **8** Rocker · **9** Ring · **10** Diamond · **11** Hairline pill · **12** Frosted slim · **13** Halo square · **14** Twin edge outline · **15** Bevel power · **16** Soft tint split · **17** Inset material · **18** Edge fade rocker · **19** Notched ring · **20** Two-tone diamond · **21** Console slider · **22** Power rail |
| `Slider` | `createSlider` | **1** Stacked circle · **2** Thin line · **3** Stepped · **4** Pin · **5** Gradient · **6** Diamond · **7** Meter · **8** Inline · **9** Halo · **10** Grip · **11** Rounded fill · **12** Notched · **13** Hairline stacked circle · **14** Frosted thin line · **15** Halo stepped · **16** Twin edge pin · **17** Bevel gradient · **18** Soft tint diamond · **19** Inset meter · **20** Edge fade inline · **21** Notched halo · **22** Two-tone grip · **23** Bevel needle · **24** Survey track |
| `RangeSlider` | `createRangeSlider` | **1** Stacked circle · **2** Thin line · **3** Stepped · **4** Pin · **5** Gradient · **6** Diamond · **7** Meter · **8** Inline · **9** Halo · **10** Grip · **11** Rounded fill · **12** Notched · **13** Hairline stacked circle · **14** Frosted thin line · **15** Halo stepped · **16** Twin edge pin · **17** Bevel gradient · **18** Soft tint diamond · **19** Inset meter · **20** Edge fade inline · **21** Notched halo · **22** Two-tone grip · **23** Bevel needle · **24** Survey track |
| `Dropdown` | `createDropdown` | **1** Chevron · **2** Outline · **3** Pill · **4** Underline · **5** Accent rail · **6** Split arrow · **7** Compact · **8** Tag · **9** Double rail · **10** Focus dot · **11** Grid · **12** Pinned · **13** Hairline chevron · **14** Frosted outline · **15** Halo pill · **16** Twin edge underline · **17** Bevel accent rail · **18** Soft tint split arrow · **19** Inset compact · **20** Edge fade tag · **21** Notched double rail · **22** Two-tone focus dot · **23** Flush list · **24** Accent list |
| `ColorPicker` | `createColorPicker` | **1** Compact HSV · **2** Vertical hue · **3** Swatch palette · **4** RGB channels · **5** Before and after · **6** Hue spectrum · **7** HSV channels · **8** Tonal ramp · **9** Palette matrix · **10** Left hue · **11** Hairline compact hsv · **12** Frosted vertical hue · **13** Halo swatch palette · **14** Twin edge rgb channels · **15** Bevel before and after · **16** Soft tint hue spectrum · **17** Inset hsv channels · **18** Edge fade tonal ramp · **19** Notched palette matrix · **20** Two-tone left hue · **21** Beveled sample · **22** Split chip |
| `Button` | `createButton` | **1** Quiet · **2** Solid · **3** Outline · **4** Ghost · **5** Pill · **6** Gradient · **7** Raised · **8** Link · **9** Tinted · **10** Rail · **11** End caps · **12** Inset line · **13** Hairline quiet · **14** Frosted solid · **15** Halo outline · **16** Twin edge ghost · **17** Bevel pill · **18** Soft tint gradient · **19** Inset raised · **20** Edge fade link · **21** Notched tinted · **22** Two-tone rail · **23** Command bevel · **24** Corner trim |
| `Input` | `createInput` | **1** Soft · **2** Outline · **3** Pill · **4** Underline · **5** Left rail · **6** Terminal · **7** Search · **8** Inset · **9** Double rail · **10** Focus dot · **11** Bracket · **12** Pinned · **13** Hairline soft · **14** Frosted outline · **15** Halo pill · **16** Twin edge underline · **17** Bevel left rail · **18** Soft tint terminal · **19** Inset search · **20** Edge fade inset · **21** Notched double rail · **22** Two-tone focus dot · **23** Terminal well · **24** Ticket |
| `Progress` | `createProgress` | **1** Capsule · **2** Segments · **3** Gradient · **4** Hairline · **5** Ticks · **6** Blocks · **7** Runner · **8** Stripes · **9** Hairline capsule · **10** Frosted segments · **11** Halo gradient · **12** Twin edge hairline · **13** Bevel ticks · **14** Soft tint blocks · **15** Inset runner · **16** Edge fade stripes · **17** Notched capsule · **18** Two-tone segments |
| `Section` | `createSection` | **1** Classic · **2** Diamond rule · **3** Left rail · **4** Underline · **5** Tinted header · **6** Numbered · **7** Pill · **8** Bracket · **9** Minimal · **10** Solid banner · **11** Corner frame · **12** Spine · **13** Dashed · **14** Aurora · **15** Inset border · **16** Status dot · **17** Index stripe · **18** Twin rules · **19** Dot grid · **20** Folded corner · **21** Fine frame · **22** Frosted panel · **23** Accent halo · **24** Twin border · **25** Beveled edge · **26** Tinted surface · **27** Inner frame · **28** Fading border · **29** Corner ticks · **30** Two-tone frame · **31** Joined tabs · **32** Inset tabs · **33** Capped tabs · **34** Bracket tabs |
| `Divider` | `createDivider` | **1** Accent · **2** Faded · **3** Double · **4** Dashed · **5** Diamond · **6** Dots · **7** Bookends · **8** Triple dot · **9** Fine dash · **10** Center gap · **11** Pulse · **12** Crosshair · **13** Inset rule · **14** Fading ends · **15** Linked circles · **16** Gradient pair |
| `Segments` | `createSegments` | **1** Inset · **2** Underline · **3** Pills · **4** Solid · **5** Outline · **6** Top line · **7** Hairline inset · **8** Frosted underline · **9** Halo pills · **10** Twin edge solid · **11** Bevel outline · **12** Soft tint top line · **13** Inset inset · **14** Edge fade underline · **15** Notched pills · **16** Two-tone solid |
| `IconStrip` | `createIconStrip` | **1** Tiles · **2** Indicator · **3** Round · **4** Filled · **5** Outline · **6** Top line · **7** Hairline tiles · **8** Frosted indicator · **9** Halo round · **10** Twin edge filled · **11** Bevel outline · **12** Soft tint top line · **13** Inset tiles · **14** Edge fade indicator · **15** Notched round · **16** Two-tone filled |
| `Curve` | `createCurve` | **1** Smooth area · **2** Linear · **3** Dotted spline · **4** Columns · **5** Outline · **6** Ribbon · **7** Hairline smooth area · **8** Frosted linear · **9** Halo dotted spline · **10** Twin edge columns · **11** Bevel outline · **12** Soft tint ribbon · **13** Inset smooth area · **14** Edge fade linear · **15** Notched dotted spline · **16** Two-tone columns |
| `ItemGrid` | `createItemGrid` | **1** Tiles · **2** Wide cards · **3** List · **4** Color bands · **5** Swatch list · **6** Medallions · **7** Hairline tiles · **8** Frosted wide cards · **9** Halo list · **10** Twin edge color bands · **11** Bevel swatch list · **12** Soft tint medallions · **13** Inset tiles · **14** Edge fade wide cards · **15** Notched list · **16** Two-tone color bands |
| `BarChart` | `createBarChart` | **1** Columns · **2** Horizontal · **3** Gradient · **4** Lollipops · **5** Floating caps · **6** Centered · **7** Hairline columns · **8** Frosted horizontal · **9** Halo gradient · **10** Twin edge lollipops · **11** Bevel floating caps · **12** Soft tint centered · **13** Inset columns · **14** Edge fade horizontal · **15** Notched gradient · **16** Two-tone lollipops |
| `BindTable` | `createBindTable` | **1** Stacked · **2** Accent rail · **3** Compact · **4** Pills · **5** Keycaps · **6** Ruled · **7** Hairline stacked · **8** Frosted accent rail · **9** Halo compact · **10** Twin edge pills · **11** Bevel keycaps · **12** Soft tint ruled · **13** Inset stacked · **14** Edge fade accent rail · **15** Notched compact · **16** Two-tone pills |
| `Keybind` | `createKeybind` | **1** Classic · **2** Bracket · **3** Keycap · **4** Split badge |

The `ColorPicker` family supports both `createPicker` and `createColorPicker`. The twenty designs share HEX/RGB entry, alpha, live preview, Apply Color, Reset Color and UI sampling. Type 2 uses a vertical hue strip. Type 3 adds twelve quick colors. Type 4 exposes three draggable channel bars. Type 5 compares original and draft colors. Type 6 uses a hue/saturation plane and a value strip. Types 7–10 provide HSV channel bars, a tonal ramp, a 48-color matrix and a left-side hue strip. `pickerOrder` accepts a named arrangement or a permutation of Editor, Transparency, Code, Preview and Actions. Closing the panel without applying cancels the draft.

Dropdown types change the field and selection marker. Search, paging, multi-selection and grouped chips retain their original data model. Chips keep their own group layout. The radio dot is a boolean appearance. Use a single-selection dropdown when choices must be exclusive. Section tabs keep their own headings while using the selected card treatment. Pass a type to a button row for all actions, or override each button individually.

## Compatibility and precedence

- In the complete library, type 1 uses a stacked circular slider and a chevron dropdown. With no overrides, `createToggle({text="A"})` uses a switch. `createToggle({text="A",type=1})` uses the first checkbox. `createCheckbox` and `createSwitch` each default to type 1 in the complete library. A focused build inherits the selected IDs instead. A generic toggle follows the checkbox selection when only checkboxes are selected. Prefer the family-specific methods when both are present. Their handles support `:set(boolean, silent)`, `:press()`, `:getState()`, branches, confirmations and add-ons.
- Use `types = {Toggle=1, Checkbox=1, Switch=2, Dropdown=3, Section=2}` on the window to opt into defaults. `Toggle` selects a checkbox for generic toggle declarations. The legacy `design.ToggleStyle`, `SliderStyle`, `RangeSliderStyle` and `DropdownStyle` remain valid. An explicit element type wins over a named style for slider and menu presentation. Prefer one selector.
- `UI.types.Checkbox[1]` gives the caption for number 1. A focused build has sparse indices. Iterate with `pairs` and sort the numbers when presenting them. Runtime checks reject missing or out-of-range choices before creating the row.
- Use stable text-independent IDs. Changing a design keeps the flag kind, setter, callback signature and save format. A deliberate design import can replace element settings by ID.

## Popup and navigation designs

The 356 control choices are separate from [13 picker menus](Components.md#color-picker-popups) and [26 page holder styles](Components.md#page-holders). Classic starts with docked subtabs. Moving them onto the page uses Rounded (type 1) until another style is selected. IDs 14–24 add compact selection marks. Styles 25 and 26 frame the selected page with a stepped cap or side brackets. Use `popupType` on the picker, `pickerPopupType` on the window and `header.subtabType` for the page holder. Set `header.tabAlign` to Left, Center or Right to position the group within the page. Auto keeps the default behavior.

### Shared tabs and editors

Section types 31–34 show their full treatment with a stable section ID and two to four tab names. On plain sections the same types draw a header accent. The [panel example](../Examples/Comparisons/SectionTabs.client.luau) demonstrates both the content and the selector. Choose picker menu 12 or 13 for the tabbed editor. Enable `motion` on the picker to replace its palette tab with animation tools.

Use [keybind comparisons](../Examples/Comparisons/Keybind.client.luau) to test rebinding, modes and visibility. The display name for the first keybind design is Classic. A project can select a different default with `--only "Keybind=3;Dropdown=24;Section=31"`. Select a picker menu separately with `--picker-popup 12`.

## Animation numbers

Pass `animation` independently to a control, or set a window default. Interactive controls use their own type-based default when neither is set. Use `UI.animations[index]` for the display name.

| Number | Motion | Typical use |
| --- | --- | --- |
| 0 | Instant | Immediate feedback |
| 1 | Ease | Short, smooth transition |
| 2 | Spring | Checkmark and button overshoot |
| 3 | Pop | Quick scale change |
| 4 | Bounce | Playful feedback |
| 5 | Sweep | Lateral movement for marks and captions |
| 6 | Turn | Brief rotated entry on marks and menus |

Each control animates its relevant property. Tracks and progress bars use bounded easing to keep values inside the track. Dragging stays direct. The setting covers variant transitions. Hover, page and window transitions have separate controls. Roblox reduced motion suppresses tweens. Static dividers and section frames have no activation animation.

## Tokens

Pass measurements through `tokens` in `UI.new`. They override matching numeric `design` fields and are frozen for the window. Changes to colors use `theme` or `window.Theme:setTheme`. Explicit font choices and saved label settings take precedence over the role size tokens. Component-specific radii override a general radius where applicable. Handle and glyph proportions can be fixed by their design.

| Token | Integer range in unscaled UI units |
| --- | --- |
| `WindowRadius` | 0–22 |
| `SectionRadius` | 0–20 |
| `ControlRadius` | 0–16 |
| `ButtonRadius` | 0–18 |
| `ButtonHeight` | 22–40 |
| `ButtonGap` | 2–14 |
| `FieldHeight` | 22–36 |
| `CheckboxSize` | 12–20 |
| `CheckboxRadius` | 0–10 |
| `LabelGap` | 4–14 |
| `TrackHeight` | 2–12 |
| `ThumbSize` | 8–16 |
| `SectionGap` | 0–36 |
| `PagePadding` | 4–30 |
| `TitleSize` | 10–22 |
| `HeadingSize` | 10–18 |
| `LabelSize` | 10–18 |
| `ValueSize` | 10–18 |
| `ButtonSize` | 10–18 |
| `MenuSize` | 10–18 |
| `RowPadding` | 2–12 |
| `CornerRadius` | 0–16 |
| `RowHeight` | 24–64 |
| `SectionPadding` | 6–20 |
| `ComponentSpacing` | 0–20 |
| `BorderThickness` | 0–3 |
| `FontSize` | 10–17 |

A minimum row height cannot shrink a tall field or wrapped paragraph. The inset border keeps at least 12 units of interior padding. The meter track keeps room for its readout.

## Layouts

Sidebar is the original layout. Console gives each column its own scroll area when both fit. Frost groups icons above the page list. Ribbon shares a top row. Crossbar places the main tools above a left-hand list. Shelf places them below a right-hand list. Bookends separates the icon rail and page list across opposite edges. Horizontal docks above, Floating detaches, Minimal stacks, and Dashboard balances the columns from the bottom dock. Inspector uses a larger left column and right dock. Workbench balances unequal columns below a top dock. Reader uses one spacious reading column. Navigator supports grouped navigation with indented labels. The Onyx preset uses a full-height side rail and places compact captions above its section surfaces. Each can respond to a changing viewport while keeping the stored dock.

```luau
-- Register once per required library module, before creating windows.
UI.registerLayout("Review", {
    base = "Horizontal", gap = 14, margin = 16, threshold = 440,
    columns = function(width) return width > 700 and 0.6 or 0.5 end,
    place = function(id, authoredSide, index, leftHeight, rightHeight)
        if id == "pinned" then return 1 end
        return leftHeight <= rightHeight and 1 or 2
    end,
})
local window = UI.new({layout = "Review"})
```

You may also pass the policy table directly as `layout`. The available policy options are listed below.

| Option | Behavior |
| --- | --- |
| `base`, `dock` | Start from a registered layout. Choose Left, Right, Top, Bottom or Outside. |
| `gap`, `margin` | Set a 0–40 unit section gap and 4–36 unit outer margin. SectionGap and PagePadding tokens take priority. |
| `ratio`, `minColumn`, `threshold` | Left fraction 0.2–0.8, minimum column 160–480, stack below 340–1600 units. |
| `balance`, `singleColumn`, `compact`, `centerWithDock` | Boolean layout policies for placement, stacking, navigation and centering. |
| `columns(width)` | Return 1 for a single column or a fraction strictly between 0 and 1. Small windows stack automatically. |
| `place(id, side, index, leftHeight, rightHeight)` | Return 1 or 2. The callback runs on a two-column layout pass. Keep it fast and free of UI changes. |

## Save, load and recreate

```luau
local profiles = window.SaveManager
profiles:save("Evening")
enabled:set(false)
profiles:load("Evening")
local profileJSON = profiles:export("Evening")
local designJSON = window:exportDesign()
```

Use `profiles:import(profileJSON)` followed by `profiles:load("Evening")` in a fresh store. Profiles keep the existing `Leny/1` format. Editable values, text, alpha, multi-selections, saved layout preferences and configured theme data survive reload. Set `save=false` on transient user input. Buttons, static decoration and derived progress have no independent saved value. Drive progress from the saved control's callback. Loading may run value callbacks. Action buttons never fire during a load.

Use `UI.new({designProfile=designJSON})` to reconstruct the window design before declaring the same controls with their original IDs. With `saveDesign=true`, the normal exported profile also contains a `LenyDesign/1` design block and can be passed directly to `designProfile`. Import and load the values separately. A normal load updates values in the existing controls. Rebuilding applies different geometry and element designs. Re-register any named custom policy first. For an inline layout that used code hooks, supply the layout table again. JSON carries no executable code. Keep application-specific labels, callbacks, data sources and external assets in the client script.

MainExample and Gallery leave `saveDesign` off for preference saves. Use `Profiles:export(name, true)` to include the design when sharing a copy. Test motion keeps two recent comparison pages mounted. Returning to an older page rebuilds it with its independent values and motion number.

The demo gallery uses an isolated in-memory store. Choose **Profiles** using the database icon. Its profiles persist across layout previews during the same Play session. For durable storage, configure the separate server model or your own provider. See [Profiles](Components.md#what-a-profile-restores).
