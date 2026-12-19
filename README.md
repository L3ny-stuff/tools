# Leny UI DevKit

**1.10.0 · Roblox Studio · Luau**

Use Leny UI in a Roblox experience or build an independent library from its source.

| I want to… | Start here |
| --- | --- |
| Try the interface | Import [LenyMainExample.rbxmx](Examples/LenyMainExample.rbxmx) into **StarterPlayer → StarterPlayerScripts** and press **Play**. It includes Leny. |
| Use the library in my experience | [Install the module](#use-leny-ui-directly) and add a LocalScript. |
| Create a library with AI | Open the extracted folder and follow the [AI guide](AI-GUIDE.md). |
| Find a control or compare styles | Browse the [API](Documentation/Components.md), [examples](Examples/README.md) or [design catalog](Documentation/Variants.md). |

> [!WARNING]
> **The first version may not match your reference exactly.** Point out the details that matter most with a timestamp or an annotated screenshot. If a menu or animation is hard to see, an extra reference can help. Say which details to take from each source and what to keep unchanged. [See an example of useful feedback](Documentation/Reference.md#refine-the-first-version).

**New in 1.10.0** · Try **Variants → Explore → Panel tabs**, **Controls → Keybinds** and **Picker popups**. Change the title effect and watermark in **Settings → General → Title and watermark**. See the [356 designs](Documentation/Variants.md), [rendering options](Documentation/Components.md#panel-tabs-and-display-options) and [Studio results](Documentation/StudioResults.md).

Try **Components → Custom views** in the main example. [Override a renderer or animate a color](Documentation/Components.md#custom-views-and-color-playback) while keeping Leny’s profile and input handling. The [visual comparison tool](Documentation/VisualFidelity.md) can map live viewport coordinates to resampled captures.

![Leny UI with the classic layout in Roblox Studio](Documentation/Images/ReleaseGeneral.jpg)

The main example keeps preference saves small. To include the design in a copy, open **Profiles → Export → Include design**. See the [performance results](Documentation/StudioResults.md#performance-and-recycling).

For new features, follow [the public API and standalone test checklist](Documentation/Checks.md#make-the-feature-reusable). For reference work, use [the visual comparison guide](Documentation/Reference.md#inspect-ui-backgrounds-and-open-controls).

## Use Leny UI directly

1. Import [Leny.rbxmx](Leny.rbxmx) into **ReplicatedStorage**. Keep the ModuleScript named `Leny`.
2. Create a **LocalScript** in **StarterPlayer → StarterPlayerScripts** and paste the example below.
3. Start **Play**. Open **Interface → General** and toggle **Show captions**. The callback prints the new value in **Output**.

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

Place controls before the single `Library:mount()` call. For a large page, you can [build controls on first visit](Documentation/Components.md#large-page-lists). Keep control IDs stable when changing labels.

**Profiles** saves named configurations. Save a profile, change the checkbox, then reload the profile to confirm the setting is restored. A blank Studio place keeps profiles for the current Play session. For cross-session storage, install [LenyStorage.rbxmx](LenyStorage.rbxmx) in **ServerScriptService** and follow the [storage guide](Documentation/QuickStart.md#save-and-restore-preferences).

## Build your own library with AI

Share your brief and any screenshots, recordings or links. Say which details to reproduce and which to adapt. The [AI guide](AI-GUIDE.md) covers [project choices](AI-GUIDE.md#confirm-navigation-before-generation), [design research](Documentation/Reference.md#original-designs-without-a-reference) and [mobile support](Documentation/RobloxUI.md#design-for-phones-and-tablets).

With Node.js 18 or later, run this example from the DevKit root to generate `MyUI/` with selected designs.

```sh
node Tools/create.mjs MyUI --only "Section=1;Checkbox=4;Dropdown=3" --out .
```

The first selected style in each family becomes its default. See [generator options](Documentation/QuickStart.md#create-your-own-library-with-ai) and [how to install the result](Documentation/QuickStart.md#install-your-custom-library).

## Try the examples

Start with one model at a time. The [main example](Examples/LenyMainExample.rbxmx) includes Components, Variants, Profiles and Settings. To test a single control, import [LenyExamples.rbxmx](Examples/LenyExamples.rbxmx) and enable one of its **66** LocalScripts. Each component file shows a direct working example. The [optional comparisons](Examples/README.md#compare-designs-and-motion) live separately.

In **Settings → General → Window**, choose a [scale](Documentation/Components.md#ui-scale) or type a percentage. Use **Settings → Appearance → Header** to change the subtab layout. Press **Ctrl+F** to search or **Ctrl+Shift+F** to filter the current page.

## Documentation

- [Quick start](Documentation/QuickStart.md) · [Classic window defaults](Documentation/QuickStart.md#adjust-the-classic-window) · [Release notes](CHANGELOG.md)
- [Interface design](Documentation/Designing.md) · [Design references](Documentation/Reference.md) · [Motion](Documentation/Motion.md) · [Roblox UI](Documentation/RobloxUI.md)
- [Architecture](Documentation/Architecture.md) · [Data flow](Documentation/Flow.md) · [Packaging](Documentation/SourceDelivery.md)
- [Test guide](Documentation/Checks.md) · [Studio results](Documentation/StudioResults.md) · [Feature audit](Documentation/FeatureAudit.md)

## Editing and verification

Start **LenyMainExample** and open **Components → General**. Use a six-dot handle to move a section. Choose **Section layout** for four compact cards or **Curve editor** to edit points and plot the result. [Walk through the controls](Examples/README.md#editing-and-docking).

The example enables [movable sections](Documentation/Components.md#editing-graphs-and-sections) with `sectionDocking = true`. Standalone windows keep their existing defaults.

For reference projects, follow [visual verification](Documentation/VisualFidelity.md) and [Studio interaction checks](Documentation/Checks.md#automated-control-input). Run `node Tools/compare.test.mjs` to test the image comparator without Studio.
