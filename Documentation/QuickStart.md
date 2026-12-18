# Quick start

Choose [direct installation](#use-leny-ui-directly) to use Leny in your experience or [generate a library](#create-your-own-library-with-ai) for a separate project. To explore first, [run one example](#run-one-example).

## Use Leny UI directly

1. Import [Leny.rbxmx](../Leny.rbxmx) into **ReplicatedStorage**.
2. Create a **LocalScript** in **StarterPlayer → StarterPlayerScripts** and paste the code below.
3. Press **Play**. Toggle **Show captions** and check **Output** for the value. Open **Settings → Appearance** to adjust the interface.

```luau
local Leny = require(game:GetService("ReplicatedStorage"):WaitForChild("Leny"))
local Library = Leny.new({
    title = "Preferences",
    appearanceSettings = true,
    quickProfiles = true,
    -- Set saveDesign = true to store design metadata with every profile.
})

local Tab = Library:createTab({text = "Interface", icon = "grid"})
local Page = Tab:createSubTab({text = "General"})
local Section = Page:createSection({text = "Accessibility"})
Section:createCheckbox({
    id = "captions.enabled",
    text = "Show captions",
    state = true,
    callback = function(enabled)
        print("Captions", enabled)
    end,
})

Library:createProfiles()
Library:mount()
```

This example uses the built-in appearance editor, a profile shortcut and saved design preferences. Add application controls to the existing section or create another section before mounting. Keep the returned control handles if the application needs to update values later.

### Adjust the Classic window

The example above inherits Classic's **840 × 660** window and soft shadow. The Default palette uses 64% shadow opacity, 26 px blur, 4 px spread and a 6 px downward offset. Leny fits the window to the available viewport. Removing editor options changes which settings are available and leaves the window size alone.

To make the window narrower, add `sizeX = 720,` inside `Leny.new({ ... })`. The preferred height stays at 660. Set `sizeY` to override the height independently. Use **Reset layout** to return to the dimensions passed to the constructor. Loading a saved profile restores the dimensions in that profile.

To change just the blur, use one of these calls after mounting.

```luau
Library:setSurfaceEffects({windowShadowBlur = 14}) -- Shorter shadow
Library:setSurfaceEffects({windowShadowBlur = "Auto"}) -- Follow the current style again
```

Try the [Resize](../Examples/Components/Resize.client.luau) and [Surface effects](../Examples/Components/SurfaceEffects.client.luau) examples separately. The [window API](Components.md#window-and-visibility) explains how to override dimensions, opacity and geometry.

### Add pages directly or on demand

The `build` callback is optional. You can write the entire UI with [direct calls](Components.md#creating-controls-directly) like the example above. To defer one page, insert this declaration before `Library:createProfiles()` in the same example.

```luau
Tab:createSubTab({
    text = "Audio",
    build = function(page)
        local Mixer = page:createSection({text = "Mixer"})
        Mixer:createSlider({id = "audio.volume", text = "Volume", default = 60})
    end,
})
```

Open Audio, change Volume and switch back to General. Return to Audio to see the same value. The controls are created on the first visit and reused afterward. See [Navigation](../Examples/Components/Navigation.client.luau) for a complete mixed example.

You can also give an assistant the [component API](Components.md) and ask it to write a LocalScript that uses your existing module. No build step is required.

## Create your own library with AI

Open the extracted folder in your coding assistant and share your brief. Follow the [project questions](../AI-GUIDE.md#confirm-navigation-before-generation) for Settings, themes, Profiles, Components and mobile support. Use the [reference guide](Reference.md) for screenshots, video, inspiration or an open-ended design.

### Generate the project

Install Node.js 18 or later on the development machine. From the DevKit root, the following command creates an editable project with type 1 as the default for each family.

```sh
node Tools/create.mjs MyUI --out .
```

The generator creates `MyUI/` and builds its models. Choose a unique name of 1–30 characters, starting with a letter. Use letters, digits or underscores. Windows device names are reserved.

| Argument | Effect |
| --- | --- |
| `--out <directory>` | Sets the parent directory relative to the current working directory. Defaults to the kit's `Build/` folder. |
| `--leny` | Requests the Leny comparison starter with the full catalog unless a selection is specified. Omits the separate Demo. |
| `--dashboard` or `--showcase` | Selects a different starter with one design per family by default. |

Use a single starter option before `--out`. The `--gallery` and full `--leny` starters are for comparing Leny UI designs. Use `--only` with the default starter to select the styles required by a custom library. The generator preserves existing directories and stops when the target already exists.

## Select a reference design

**Explore in Studio.** Import [LenyMainExample.rbxmx](../Examples/LenyMainExample.rbxmx) into **StarterPlayer → StarterPlayerScripts**, then press **Play**. The module is bundled. The window opens on **Components → General** with type 1 defaults, including the classic section. Use **Actions → Browse variants** or the second navigation icon to compare all 332 choices, replay animations and open **Settings → Appearance** to adjust layouts, header, spacing, backgrounds, typography, motion and picker order. The [standalone gallery](../Examples/LenyGallery.rbxmx) is also available via `--gallery`.

**Build an original design or match a reference.** Choose a new project name if you already generated `MyUI` above. Select only the [designs](Variants.md#catalog) used in the interface. The generator selection is a starting point. [Redesign each element](Reference.md#redesign-each-element-to-match-the-reference) in the project wherever the reference differs. Quote the whole selection as one command argument.

```sh
node Tools/create.mjs MyUI --only "Section=1;Checkbox=4;Dropdown=3" --out .
```

The first number in each family becomes the generated library's default. Here, each window uses classic sections, radio-dot checkboxes and pill dropdowns. The generated main example omits the gallery. Its controls inherit their designs without repeating IDs.

```luau
-- Add these controls to an existing section in the generated library.
section:createCheckbox({id="audio.enabled", text="Enabled"})
section:createDropdown({id="audio.mode", text="Mode", list={"Mono","Stereo"}})
```

| Requested design | Selection | How to declare it |
| --- | --- | --- |
| Only checkbox 4 | `Checkbox=4` | Omit `type` on every checkbox. |
| Checkbox 12 with a single exception | `Checkbox=12,1` | Omit `type` for 12. Set `type=1` only on the exception. |
| RGB editor and diamond rule card | `ColorPicker=4;Section=2` | Omit `type` on the picker and section. |

Keep design IDs stable. Include an alternative only when the interface uses it. The generated README lists defaults and enabled types. `MyUI.defaultTypes` exposes the defaults and `MyUI.types` lists the enabled IDs. A window's `types` table can override retained choices for that window.

For a specific color picker menu add `--picker-popup 7` to a focused command. This keeps the hue ring and its original numeric ID. Omission keeps Classic. Choose the editor separately, for example `--only "ColorPicker=4"`. The full comparison starters keep all menus.

`--only` writes `Selection.json`, filters the catalog and removes separate unused rendering branches. Shared drawing code, legacy APIs, layout policies and motion helpers remain. Use the exact family names. Select `RangeSlider` separately. `Toggle` is an alias for `Checkbox` in the command. Use `--gallery` separately. Ordinary builds without `--only` keep type 1 for each family. Standalone single-design samples open directly on their usage example.

Edit `src/Demo.client.luau` or `src/MainExample.client.luau` to implement the application. Rebuild with `node build.mjs`. The build checks simple literal types on direct calls in Demo and MainExample. Runtime validation covers dynamic declarations. To add a previously removed renderer, generate the new selection in a fresh directory and merge your application changes. Editing the manifest alone cannot restore code.

## Install your custom library

Import `MyUI.rbxmx` from the generated project into **ReplicatedStorage**. Use your project name in the LocalScript. For the checkbox and dropdown selection above, the module supplies the chosen designs automatically.

```luau
local UI = require(game:GetService("ReplicatedStorage"):WaitForChild("MyUI"))
local Library = UI.new({title = "Preferences"})
local Tab = Library:createTab({text = "Interface", icon = "grid"})
local Page = Tab:createSubTab({text = "General"})
local Section = Page:createSection({text = "Accessibility"})
Section:createCheckbox({id = "captions.enabled", text = "Show captions", state = true})
Section:createDropdown({id = "captions.size", text = "Text size", list = {"Small", "Medium", "Large"}, default = "Medium"})
Library:createProfiles()
Library:mount()
```

Keep application pages and callbacks in the LocalScript. Declare direct controls and register any deferred pages before calling `Library:mount()` once. Include `Library:createProfiles()` once if the application needs a Profiles page.

## Configure either library

| Requirement | Configuration |
| --- | --- |
| Preserve Leny's window layout and geometry | Omit `layout` and `design` |
| Select a layout | Set `layout` to `Sidebar`, `Horizontal`, `Floating`, `Minimal`, `Dashboard`, `Inspector`, `Workbench`, `Console`, `Ribbon`, `Crossbar`, `Shelf`, `Bookends`, `Frost` or `Reader` |
| Change window-wide control styles | Pass a design table such as `design = {RowHeight = 44, ToggleStyle = "Checkbox"}` |
| Pin navigation | Set `dock = "Left", dockLocked = true` and omit player lock controls |
| Allow player control | Set `showDockLock = true` or call `section:createDockLock()` before mounting |
| Replace the built-in Settings tab | Set `settingsTab = false` and declare the replacement tab |

## Save and restore preferences

1. In **Profiles**, save a named configuration, change an editable control and reload the profile. Check that the original value returns.
2. Choose **Save** from the row menu to update a profile. Enable **Autoload** to apply a profile when the window mounts. To save changes to the active profile automatically during a session, call `Library.SaveManager:setAutoSave(true, 1.3)` after mounting.
3. For cross-session persistence, import the storage model that corresponds to your library into **ServerScriptService**. Use [LenyStorage.rbxmx](../LenyStorage.rbxmx) for Leny UI or `MyUIStorage.rbxmx` for MyUI. Verify saves and loads in separate sessions of a configured test experience before release.

Profiles use the `Leny/1` format. Keep control IDs, section tab names and table selection keys stable. A blank Studio place without a provider uses session storage. [Profile contents](Components.md#what-a-profile-restores) explains which values are restored.

## Run one example

The [examples folder](../Examples/README.md) contains 66 direct LocalScripts, all disabled on import. Use the [component index](../Examples/README.md#component-index) to pick one. Import [LenyExamples.rbxmx](../Examples/LenyExamples.rbxmx) into **StarterPlayerScripts**. Enable **Checkbox**, press Play and click the label. Check Output for the new value. To test save and load, stop Play, disable **Checkbox** and enable **Profiles**. Run one example at a time.

For a generated project, open its `Examples/README.md` and run `node build.mjs --examples` in the project root. Import `MyUIExamples.rbxmx` to try the project-specific scripts together with their own module. The generator removes unselected numeric examples and keeps shared API demonstrations. The runtime module contains no example LocalScripts.

Try dragging the six-dot grip from the top of the subtab list to the page. Return it by dragging the right end of the row onto the tab bar. Save the layout, move it again and reload the profile. See [the page layout](Images/PageSubtabs.jpg).

Each [component example](../Examples/Components) runs independently. In a window you already created, copy just the control declaration and callback. To test more designs, use the [optional comparison scripts](../Examples/README.md#compare-designs-and-motion) or the main example’s Variants tab.

## Maintain a generated project

| Generated path | Responsibility |
| --- | --- |
| `src/Library.luau` | Public API and window initialization |
| `src/Components/` | Control construction and behavior |
| `src/Views/` | Toggle, slider and dropdown rendering |
| `src/Layouts/` | Navigation placement and column policies |
| `src/Themes/` | Theme palettes and color definitions |
| `src/Modules/` | Shared design, validation, fonts, motion and persistence |
| `Components.md` | API reference and links to scripts |
| `Examples/` | Individual LocalScripts and an index of what to test |
| `src/MainExample.client.luau` | Full browser or a focused example for the selected build |

After editing source, run `node build.mjs` from the generated project directory. Replace the affected Studio models. Verify callbacks, responsive layout and profile restoration before distributing a build.

See [Source files and packaging](SourceDelivery.md) for the complete project structure and validation workflow.

## Library handbooks and themes

Read the generated `Documentation/README.md` and `AI-GUIDE.md` before extending a project. With `--themes` the example includes Default, Light, Midnight and seven unique random choices. The list is written once at creation. See [project delivery](SourceDelivery.md#deliver-a-documented-library).

## Edit a graph or rearrange sections

Use the [editor examples](../Examples/README.md#editing-and-docking). Start with Graph for exact X and Y entry, LineChart for live data or SectionDock for movable sections. In the main example, use the six-dot handles on General. Its Actions section opens Section layout and Curve editor. The first page demonstrates rearranging, floating, locking and resetting cards. The second connects a point editor to a live chart. Check the [API](Components.md#editing-graphs-and-sections) for save behavior.
