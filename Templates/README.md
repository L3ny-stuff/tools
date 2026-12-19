# __NAME__

A self-contained Roblox UI library for Luau, built with Leny UI DevKit 1.10.0. This directory contains the editable source, Studio models, examples and API reference for __NAME__.

> [!WARNING]
> **The first version may not match your reference exactly.** Point out the details that matter most with a timestamp or an annotated screenshot. If a menu or animation is hard to see, an extra reference can help. Say which details to take from each source and what to keep unchanged. [See an example of useful feedback](#refine-the-first-version).

Start with the [documentation index](Documentation/README.md) for installation, controls, appearance, profiles, architecture and testing. For AI-assisted changes, see the [AI guide](AI-GUIDE.md).

For each feature, follow the [feature checklist](Tests/README.md#when-a-feature-changes). Update the Examples folder and documentation, implement save/load for user preferences, optimize measured performance and rerun regression tests.

Run the [release checks](Tests/README.md) before delivery. The [Studio runner](Tests/StudioCheck.luau) uses disposable JSON storage and reports measured timings.

## Use a design reference

For a redesign, share a screenshot, video, sketch or link. Say whether you want inspiration or a close recreation. Identify what to keep, what to skip and any relevant timestamps.

## Original designs without a reference

References are optional. An open-ended design is harder to predict, so even a few words about your preferences help. Before choosing a concept, the assistant should announce its research and search Dribbble for [dashboards](https://dribbble.com/search/dashboard) and [admin panels](https://dribbble.com/search/admin-panel). It should inspect the images, share a direct link to one primary Dribbble shot and use its layout and controls to guide the design. Behance and Roblox UI libraries can fill gaps. If a source is unavailable, the assistant should explain which alternative it used. [Record the reference and Studio comparison](Tests/Results.md#original-design-research).

Before delivery, [review the design and spacing in Studio](Tests/README.md#review-the-design-and-spacing-in-studio). Check padding, borders, alignment and scrolling at normal and narrow widths. Record the fixes and retests.

## Refine the first version

Try the design in Studio. Name the screen and control, describe the difference and say what you want to change. For example, you could ask the assistant to make this adjustment.

> “At 0:57, the dropdown lines up with the field above it. Mine is wider. Match that width and use the second screenshot for the selected row. Keep the current colors.”

For motion, include a short clip if available. You can also edit the Luau files yourself. Rebuild and retest the changed behavior.

Before choosing UI objects, follow the [Roblox documentation workflow](Tests/RobloxUI.md#before-designing-or-editing-a-ui). Every new library includes an [in-depth review and project benchmark](Tests/README.md#in-depth-review-for-every-new-library).

## Phone and tablet support

**Component review** __REVIEW_SCOPE__

**Theme presets** __THEMES_SCOPE__

**Settings tab** __SETTINGS_SCOPE__

**Profiles tab** __PROFILES_SCOPE__

See the [reference animation guide](Tests/Motion.md) when adding controls or adapting a design.

**Mobile scope** __MOBILE_SCOPE__

If the choice is pending, ask before adapting the layout. Record the answer in [the test report](Tests/Results.md) and follow the [test setup](Tests/README.md).

When included, use the [mobile design guide](Tests/RobloxUI.md#design-for-phones-and-tablets) when adapting a reference or adding features. Start with the same component declarations and saved values across desktop, phone and tablet. Fit the page to the available safe area and give pointer-only actions a touch alternative. Test the application in both orientations and record each device and any limitations in [the release report](Tests/Results.md).

## Preview in Studio

Import `__NAME__MainExample.rbxmx` into **StarterPlayer → StarterPlayerScripts** and press **Play**. The example includes its own copy of the module. Disable it before testing your application.

## Add __NAME__ to your experience

Import `__NAME__.rbxmx` into **ReplicatedStorage**. Create a LocalScript in **StarterPlayer → StarterPlayerScripts**.

```luau
local UI = require(game:GetService("ReplicatedStorage"):WaitForChild("__NAME__"))
local Library = UI.new({title = "Preferences"})
local Tab = Library:createTab({text = "Interface", icon = "grid"})
local Page = Tab:createSubTab({text = "General"})
local Section = Page:createSection({text = "Appearance"})
Section:createThemePicker({id = "interface.theme"})
Library:createProfiles()
Library:mount()
```

The example declares its controls directly. The `build` callback is optional. Use [direct declarations](Components.md#creating-controls-directly) throughout or [defer selected pages](Components.md#large-page-lists) until the first visit. [Navigation](Examples/Navigation.client.luau) demonstrates both in one window.

Use [the component API](Components.md#component-index) to add controls before mounting. Keep pages, callbacks and application data in the LocalScript. The imported module runs independently of the DevKit.

When mobile is included, [check touch dragging and resizing](Tests/README.md#mobile-dragging-and-resizing) across all layouts on phones and tablets in both orientations. Report physical tests and simulation separately.

The Studio runner also checks [window dragging in every layout](Tests/README.md#verify-window-dragging-in-every-layout). Pass project-specific layouts to the runner and record pointer checks separately.

## Customize the library

Start with [window options](Components.md#design-settings) and [available designs](Variants.md). Each new window inherits the project defaults. Omit `type` to use the default for a component. Set an explicit ID only for an enabled alternative. Inspect `UI.defaultTypes` for inherited choices and `UI.types` for available IDs.

To work with an AI coding assistant, open this project folder and share [the development instructions](AGENTS.md), your design requirements and any reference material. Describe which behaviors should change and which settings must remain compatible. Ask the assistant to edit this source, rebuild the affected models and verify the result in Studio.

| Path | Responsibility |
| --- | --- |
| `src/Library.luau` | Public constructor and window methods |
| `src/Components/` | Controls, navigation and input handling |
| `src/Views/` | Toggle, slider and dropdown rendering |
| `src/Layouts/` | Navigation placement and section layout |
| `src/Themes/` | Theme palettes and color definitions |
| `src/Modules/` | Shared configuration, validation and persistence |

Run `node build.mjs` from this directory with Node.js 18 or later. Replace the affected Studio models after rebuilding. Preserve the module name, control IDs and storage keys across releases.

## Explore the examples

Run `node build.mjs --examples` to create `__NAME__Examples.rbxmx`. Import the folder into **StarterPlayerScripts**, enable one LocalScript and press **Play**. See the [example index](Examples/README.md) for a guide to each script.

Examples inherit this project's designs. Each sample runs on its own with the project library in ReplicatedStorage. Copy the relevant call into an existing section. The [example index](Examples/README.md) points to separate comparison tests when available.

## Save preferences

The sample adds a Profiles page with `Library:createProfiles()`. A blank Studio place keeps profiles during the current Play session. For cross-session storage, install `__NAME__Storage.rbxmx` in **ServerScriptService**. Keep the `__NAME__Profiles_v1` store and `__NAME__ProfileStorage` remote names stable. Verify a save and reload in a configured test experience.

[Saved preferences](Components.md#what-a-profile-restores) · [Dock locking](Components.md#dock-lock) · [Runtime flow](Flow.md)

## Source files and packaging

Open the [source index](Sources.md) to locate the editable file and direct dependencies for each component. The [project manifest](Project.json) lists required inputs. [Sources.json](Sources.json) records Studio paths, dependencies and SHA-256 hashes for the current build.

- Edit `src/MainExample.client.luau` or the generated `src/Demo.client.luau` when present. The full comparison starter omits the separate demo.
- To add a control, create `src/Components/Name.luau`, load it from the library or another registered module, then add its path to `inputs` and its name to `components` in `Project.json`.
- Run `node build.mjs --package` to regenerate the models and `__NAME__-Source.zip`. Run `node build.mjs --check` to verify the index and models without rewriting files. Share the complete ZIP so other developers can edit and rebuild the library.
