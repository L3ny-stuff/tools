// Generate a self-contained handbook for the exact project. The API reference,
// manifests, examples and measured results each have one canonical location.
import fs from 'node:fs'
import path from 'node:path'

export function writeProjectDocs(target,name,scope) {
  const directory=path.join(target,'Documentation')
  fs.mkdirSync(directory,{recursive:true})
  const write=(file,body)=>fs.writeFileSync(path.join(target,file),body.trim().replaceAll('§','`')+'\n',{flag:'wx'})
  const page=(key,title,body)=>write('Documentation/'+key+'.md','# '+name+' '+title+'\n\n'+body.trim()+'\n\n[Documentation index](README.md) · [Project](../README.md)')
  const source=fs.readFileSync(path.join(target,'src/Themes/Presets.luau'),'utf8')
  const palettes=[...source.split('Presets.names =')[0].matchAll(/values\s*=\s*\{([^}]+)\}/g)].flatMap(m=>JSON.parse('['+m[1]+']'))
  const listed=scope.themes==='included'
  const off=scope.settings==='excluded'
  const profile=scope.profiles==='included'
  const summary=['Settings','Profiles','Components','Mobile'].map(k=>'| '+k+' | '+(scope[k.toLowerCase()]||'pending')+' |').join('\n')
  write('Documentation/README.md',`# ${name} documentation

Start with a Studio model or build a window from source. Each guide uses this project's module name and file paths.

| Task | Guide |
| --- | --- |
| Run the example or add the library to a place | [Quick start](QuickStart.md) |
| Build a page, change a value or add a control | [Components](Components.md) · [Full API](../Components.md) |
| Change colors, spacing, docking and motion | [Appearance](Appearance.md) · [Selected designs](../Variants.md) |
| Save and restore user choices | [Profiles](Profiles.md) |
| Find a module and understand the build | [Architecture](Architecture.md) · [Source index](../Sources.md) |
| Review a release and reproduce a problem | [Checks](Checks.md) · [Results](../Tests/Results.md) |
| Extend the project with AI | [AI guide](../AI-GUIDE.md) |

## Project scope

| Feature | Selection |
| --- | --- |
${summary}

See the [project overview](../README.md) for the enabled defaults and the [example index](../Examples/README.md) for runnable scripts.`)
  page('QuickStart','quick start',`## Run the example

Import §${name}MainExample.rbxmx§ into **StarterPlayer → StarterPlayerScripts**. Start Play. The example bundles the module. Disable that script before running your own application.

## Create a window

Import §${name}.rbxmx§ into **ReplicatedStorage**. Add a LocalScript under **StarterPlayer → StarterPlayerScripts**.

§§§luau
local UI = require(game:GetService("ReplicatedStorage"):WaitForChild("${name}"))
local Window = UI.new({title = "Preferences", settingsTab = ${scope.settings==='included'}, appearanceSettings = ${scope.settings==='included'}})
local Tab = Window:createTab({text = "Workspace", icon = "grid"})
local General = Tab:createSubTab({text = "General"})
local Section = General:createSection({text = "Display"})
Section:createCheckbox({id = "display.enabled", text = "Enabled", state = true})
${profile?'Window:createProfiles()\n':''}Window:mount()
§§§

${scope.settings==='included'?'In the built-in Settings tab, use General → Keybinds → Hide UI to hide the window temporarily. Save changes before confirming Destroy UI. Run the setup code again to reopen the window.':''}

If the window is missing, check Output for a mismatched module name, confirm that the LocalScript is running on the client and run only one example at a time. For additional examples see [Components](Components.md).`)
  page('Components','components',`## Add a control

Insert this declaration before §Window:mount()§ in the [quick start](QuickStart.md). Use unique IDs that remain stable when labels are renamed or translated.

§§§luau
local Volume = Section:createSlider({
    id = "audio.volume", text = "Volume", min = 0, max = 100,
    default = 60, suffix = "%", callback = function(value)
        print("Volume", value)
    end,
})
Volume:set(75, true)
§§§

The second argument suppresses callback work when synchronizing a value. Declare controls directly for short pages. For expensive pages, use the [deferred build example](../Components.md#large-page-lists) and verify that the first visit restores saved values. A tab can also hold sections directly when no secondary navigation is needed.

Use [the example index](../Examples/README.md) to find runnable declarations. The [component API](../Components.md#component-index) describes methods, events, options and profile behavior. Use only the [designs included in this project](../Variants.md). Keep temporary review controls out of saved data with §save = false§.`)
  page('Appearance','appearance',`## Color and contrast

${off?'The example does not include a Settings tab. Use the window API for color changes.':scope.settings==='included'?'Settings includes a color editor. Use it to compare text, fields, outlines and selected states on the same page.':'Confirm whether Settings should be included before adding a theme editor.'}

${listed?'This project ships with **'+palettes.join('**, **')+'**. Default restores the design. Light and Midnight stay available. Seven additional palettes were sampled without replacement at creation. Builds and profile loads preserve these choices. Use §Window:randomPreset()§ to try another visible palette.':'The example has no preset browser. Use §Window.Theme:setTheme("PrimaryColor", Color3.fromHex("7088E8"))§ to change the accent.'}

## Navigation and movement

§§§luau
Window:setHeader({subtabs = "Page", tabIconGap = 5, subtabIconGap = 4})
Window:setPageAnimation("Adaptive")
Window:setDockLocked(true)
§§§

Use §Window:setHeader({subtabType=14, markAlign="Left"})§ for a short line under the first letter of the active label. IDs 14–24 support Left, Center and Right. Long strips use edge arrows. Use §showBadge=false§ to hide the grouped sidebar icon or specify a §logo§ image asset ID.\n\nIcon gaps are measured in UI pixels from 0 to 20. Wide horizontal Settings rows show individual Appearance destinations. Narrow rows collapse into one trigger, with the same type size as General. Resizing should preserve the current destination. The dock lock pins both navigation holders. Window dragging and resizing remain independent.

Check text contrast on selected, disabled and focused controls, including popups. Review [motion](../Tests/Motion.md) and [Roblox UI behavior](../Tests/RobloxUI.md) before revising an interaction.`)
  page('Profiles','profiles',`## Choose storage

${profile?'The example includes a Profiles tab. Create it once before mounting.':'The storage API is available without a Profiles tab.'} Use local session storage for development. For persistence between joins follow the [storage setup](../Components.md#what-a-profile-restores) and the [installation instructions](../README.md). Verify a published test place separately before promising persistent storage.

## Round-trip a configuration

After mounting, run this in a disposable test session with an unused profile name.

§§§luau
local Profiles = Window.SaveManager
Profiles:save("Preview")
Window.Flags["display.enabled"]:set(false)
Profiles:load("Preview")
assert(Window.Flags["display.enabled"].value == true)
§§§

Save durable choices and stable IDs. Exclude button presses, transient menus, drag state and review controls. Also test renamed captions, delayed pages, malformed imports and a fresh window using the same storage. Preserve user data when migrating an ID. See the [full API](../Components.md) for import, export and autoload.`)
  page('Architecture','architecture',`## Follow a declaration

A LocalScript requires §src/Library.luau§, creates a window and registers its pages. §src/Components§ implements control behavior, §src/Views§ builds Roblox UI objects, §src/Modules§ coordinates state and layout, and §src/Themes§ defines colors. Compare the [call flow](../Flow.md) and [source index](../Sources.md).

## Rebuild

Edit source files and register new inputs in §Project.json§. Run these commands in the project folder with Node.js installed.

§§§sh
node build.mjs --examples --package
node build.mjs --examples --check
§§§

The first command rebuilds models, source indexes and the shareable archive. The second detects stale outputs. Keep the editable Luau sources, examples, documentation, test scripts and build tools together. Import the updated model before testing again.`)
  page('Checks','release checks',`## Before shipping

1. Rebuild and run the [Studio runner](../Tests/StudioCheck.luau) with the [test instructions](../Tests/README.md). Exercise the actual project workload as well as the library baseline. Record sample counts, timings, errors and retests in [Results](../Tests/Results.md).
2. Follow [visual verification](../Tests/VisualFidelity.md). Compare screenshots at normal and narrow widths. Inspect the toolbar gap, card edges, text clipping, icon spacing and both states of the Appearance strip. Test rapid page changes and reduced motion.
3. Drag and resize in every supported layout. Check dock locks, keyboard input and focus after closing menus. ${scope.mobile==='included'?'Test phones and tablets in both orientations, distinguishing simulation from hardware.':scope.mobile==='excluded'?'This project targets desktop.':'Confirm device scope before claiming support.'}
4. Test [profile restoration](Profiles.md) across windows, including a failed import. ${listed?'Apply all ten palettes and check Default, Light, Midnight and repeated random choices.':''}
5. Check cleanup with a queued save, held key and notification. Cancel any destruction prompt, then confirm it. Reopen the saved profile in a new window and check that no stale callbacks run.
6. Open the source ZIP in a clean folder. Check local links, run the build again, and audit Output and cleanup after mounting and destroying two windows.

Follow the [feature checklist](../Tests/README.md#when-a-feature-changes) whenever a feature changes.`)
  write('AI-GUIDE.md',`# Working on ${name} with AI

Read [the project instructions](AGENTS.md), [project scope](Documentation/README.md) and [source index](Sources.md) first. Confirm unresolved choices. Preserve this project's visual identity and public IDs.

Follow [visual verification](Tests/VisualFidelity.md). Compare corresponding PNG frames before and after corrections. Check masks, overlays and timestamps, and document any unmatched states. Adapt the interaction cases in Tests/StudioControlInput.luau to the finished control geometry and test every included control in a disposable Studio client.

Expose every new feature through the public library API. A developer must be able to use it from a fresh LocalScript without loading the demo, copying its UI tree or reading private flags. Follow the existing constructor or option pattern, return the usual control handle and document defaults, callbacks, setters and saved state where applicable. Follow [the standalone test](Tests/README.md#make-the-feature-reusable).

### Custom rendering and animated colors

See [renderer hooks and color playback](Components.md#custom-views-and-color-playback) before replacing a controller. Preserve stable IDs and callbacks. Start from a per-control view override for an existing interaction or use createControl for a new scalar control. Keep animated color state separate from the base color. Test editing, cancellation, pause, saving and cleanup with Tests/StudioRenderers.luau. When capture dimensions differ, use the viewport mappings, check the shared-resolution image and review fine edges at native size.

### Match the visible interface

> [!WARNING]
> **The first version may not match your reference exactly.** Point out the details that matter most with a timestamp or an annotated screenshot. If a menu or animation is hard to see, an extra reference can help. Say which details to take from each source and what to keep unchanged. [See an example of useful feedback](README.md#refine-the-first-version).

For a close recreation, fully redesign each element to match the reference. Use a built-in variant unchanged only when it matches every observed state. If any visible difference remains, change the renderer or build a completely new design. A close resemblance alone does not pass review. Follow the [element review](AGENTS.md#redesign-each-element-to-match-the-reference).

Build only the layouts shown in the reference or explicitly requested. A single layout is a complete project. Keep responsive resizing, alternate tab states and color themes within that layout. Omit unrelated presets, layout selectors and comparison pages.

Check alignment for every visible element. Match tab edges to divider lines, including the first and last tab. Inspect all text baselines, icons, control centers, panel edges, gutters and open popups in Studio before and after interaction, resizing and scaling.

Ignore external backdrops by default. Leave the Roblox world visible around the interface. Exclude desktop wallpaper, taskbars, video frames, scenery and recording overlays. Reproduce the UI's own backgrounds, including floating panels and popup surfaces. Add a full-screen backdrop only when the user explicitly requests one.

Review open controls as carefully as closed controls. Check dropdown lists, nested color editors and the way the selected tab joins the page. Compare every UI background at matching timestamps. Record observations in the project report.

See the [visual checks](AGENTS.md#inspect-ui-backgrounds-and-open-controls).

[Optimize layout and theme switching](Tests/Motion.md#optimize-layout-and-theme-switching) in place. Reuse controls, skip unchanged values, cancel interrupted tweens and apply pending colors before a hidden page appears. [Measure rapid changes and the first return](Tests/README.md#layout-and-theme-switching) for the transitions this project supports. Keep the requested layout scope.

[Optimize window animations](Tests/Motion.md#optimize-hide-and-show-animations) while preserving the intended timing. Keep inactive pages outside the moving window, slide the root directly and bound the fade or zoom surface. [Measure each supported style](Tests/README.md#hide-and-show-timing) on a fresh page, after a full tour and on the busiest page. Record the results in the project report.

For each change, update the implementation, a runnable example, the [handbook](Documentation/README.md), [API](Components.md) and [benchmark](Tests/README.md). Keep the guide accurate for the selected controls and device scope. Check [Roblox UI behavior](Tests/RobloxUI.md), [motion](Tests/Motion.md), [profile restoration](Documentation/Profiles.md) and [release checks](Documentation/Checks.md). Record measurements and limitations in [Results](Tests/Results.md). Rebuild and inspect the packaged source before delivery.`)
}
