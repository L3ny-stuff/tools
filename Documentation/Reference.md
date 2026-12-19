# Design a custom UI library

## Original designs without a reference

A request for a random library leaves more room for interpretation. Without a reference, predicting the user's preferred style and judging visual fidelity is harder. A screenshot or even a short description can make the result more predictable. References are optional.

### Research an original direction

When someone asks for a random UI library or gives no design reference, tell them before starting that you will search Dribbble for dashboards and admin panels. Do this before choosing a concept, naming the project or generating code. Respect any supplied reference, purpose, source preference or request to skip browsing.

> I’ll look through dashboards and admin panels on Dribbble, choose a visual reference and show you which details I’m using for the library.

1. **Start with Dribbble.** Search both [dashboards](https://dribbble.com/search/dashboard) and [admin panels](https://dribbble.com/search/admin-panel). Try [settings pages](https://dribbble.com/search/settings-page), [UI kits](https://dribbble.com/search/ui-kit), SaaS workspaces, control panels and design systems for additional states. Add the user's requirements to the searches. For an open brief, favor a reusable interface with navigation, sections, forms and controls. Keep domain-specific demos optional.
2. **Inspect the actual designs.** Open individual shots and examine the visuals at a readable size. Compare a few candidates for navigation, grouping, type hierarchy, spacing and visible controls. Search snippets, tags and titles alone cannot establish the design. Prioritize layouts that can support the requested pages and real Roblox input.
3. **Choose one primary Dribbble shot.** Share a direct link to the shot and briefly describe what will carry over before building. Map at least one layout detail and one control detail to the project. For example, a narrow icon rail with a secondary text column can become tabs and subtabs, and compact labeled fields can become inline dropdowns. Use the selected visual as the reference throughout implementation. Preserve the user's scope and use original assets.
4. **Fill specific gaps.** Consult [Behance](https://www.behance.net/), [shadcn/ui dashboards](https://ui.shadcn.com/blocks/dashboard), [Tabler](https://docs.tabler.io/ui) and Roblox UI libraries for missing controls and interactions. Verify Roblox behavior in Creator Hub. Distinguish visible details from inferred motion, focus, loading and error states.
5. **Check the result against the selected shot.** Compare a representative Studio capture with the reference at normal and narrow widths. Check navigation proportions, section spacing, type, control alignment, selected states and contrast. Correct unintended differences and retest. Record direct links, observations, deliberate changes and remaining differences in the release report. Follow the full review and benchmark checklist.

If Dribbble images are inaccessible, disclose the limitation and use a viewable alternative such as Behance or a working dashboard. If browsing is unavailable or excluded, use local examples and say which design decisions you inferred. Never claim to have seen a design from its description alone.

## Visual review for every project

### Redesign each element to match the reference

For a close recreation, fully redesign each element to match the reference. Use a built-in variant unchanged only when it matches every observed state. If any visible difference remains, change the renderer or build a completely new design. A close resemblance alone does not pass review.

1. **Inventory the parts.** Work through every requested page, container, control and overlay. For each distinct design, collect the source frame and interaction for each visible state. Include labels, icons, separators, borders, handles and nested controls. Respect explicit omissions and changes.
2. **Build from the observed design.** Match the structure, dimensions, typography, spacing, surfaces, artwork and motion. A different structure may require replacing the entire view, including the arrangement of Roblox UI objects. Reuse compatible input handling, validation, callbacks and profile IDs. If the behavior also differs, implement it in a reusable component with a public API, editable source, an example and tests. Make the finished design the library default for that control.
3. **Review the entire interaction.** For a dropdown, verify the field, arrow, open list, row treatment, selection, scrolling and dismissal. For a color picker, verify the swatch, popup layout, editor tabs, color area, hue and opacity controls, values and nested menus. Apply the same review to every other element, including hover, press, focus, disabled states and transitions where shown.
4. **Compare and correct.** Capture each state in Studio at the same scale as the source. Fix visible mismatches, repeat the interaction and capture it again. A palette change alone cannot resolve differences in shape or behavior. Record each remaining limitation and mark unseen details as inferred. Claim a match only for states the comparison supports.

For inspiration requests, apply this process to the details the user wants to preserve. Use the agreed creative direction for the rest.

### Inspect UI backgrounds and open controls

Build only the layouts shown in the reference or explicitly requested. A single layout is a complete project. Keep responsive resizing, alternate tab states and color themes within that layout. Omit unrelated presets, layout selectors and comparison pages. When maintaining the full DevKit, keep its layout catalog and regression coverage.

Ignore external backdrops by default. Leave the Roblox world visible around the interface. Exclude desktop wallpaper, taskbars, video frames, scenery and recording overlays. Reproduce the UI's own backgrounds, including floating panels and popup surfaces. Add a full-screen backdrop only when the user explicitly requests one.

Use matching timestamps and equivalent window sizes. Capture the same states in Studio before signing off.

- **Backgrounds.** Compare the window frame, title and footer, navigation strip, page, sections, fields and open menus separately. Sample clear interior pixels and edges across several frames. Check fill, transparency, gradients, inset highlights, borders, corner treatment, shadows and the gaps between layers. Verify transparency against a changing scene.
- **Tabs.** Check idle, hover and selected states. Compare label weight, spacing, accent placement and the edge where the selected tab meets the page. Look for doubled borders or an unwanted line across that join.
- **Dropdowns.** Check the closed field and expanded list. Compare their widths, gap, arrow direction, row height, text inset, selection color, hover fill and any checkmarks. Test long labels, multi-select, scrolling, dismissal and flipping near screen edges when applicable.
- **Color pickers.** Open the swatch and each visible editor tab. Compare the saturation and value area, hue rail, opacity track, cursor, value field, nested menus and animation endpoints. Edit a value, reopen the picker and check profile restoration. Preserve the parent menu when dismissing a nested editor.

Record the reference timestamp, Studio observation and any remaining difference. Mark unshown states as inferred and retest adjusted controls at normal and narrow widths.

### Review the design and spacing in Studio

Check alignment for every visible element. Match tab edges to divider lines, including the first and last tab. Inspect all text baselines, icons, control centers, panel edges, gutters and open popups in Studio before and after interaction, resizing and scaling.

1. Identify the shared edges, centerlines, baselines and gaps in the reference. Compare against a Studio capture at the same size. Use rendered `AbsolutePosition`, `AbsoluteSize` and `TextBounds` alongside a close visual inspection. Include the visible extent of strokes, insets and clipping. A correct frame size can still leave a one-pixel offset.
2. **Tabs and divider lines.** Follow the line from the first tab to the last, across gaps, around the active tab and down both page edges. Align each endpoint with its adjoining border. Check that selection marks follow their labels or tab bounds as designed. Reject stray pixels, gaps, overhangs, doubled strokes and a line crossing an intentionally open selected tab. Repeat for subtabs, grouped controls and tabs inside popups.
3. **Containers and text.** Check title bars, toolbars, search fields, columns, cards, section headings, separators, footers, scrollbars and resize grips. Verify matching insets and gutters. Align text with its intended column and compare icon centers, text baselines, label spacing, wrapping and truncation. Preserve intentional differences in height or indentation.
4. **Controls and overlays.** Check every row type present, including buttons, toggles, checkboxes, slider tracks, handles, values, shortcuts, text inputs and arrows. Line dropdown lists up with their fields. Verify swatches, color tracks, values, popups, tooltips and notifications against their anchors and viewport edges. Check hit targets as well as painted bounds.
5. Test idle, hover, focus, press, selection, disabled and open states where available. Move the pointer away and let animations settle. Repeat with long labels, scrolling, narrow and wide windows, fractional scale and restored profiles. Check for shifts after reflow. For repeated geometry, add assertions for the intended joins, gaps and centers to the project benchmark. Record the measured difference, fix and retest in the report.

Inspect the first and last controls on every page. Divide rendered measurements by the active scale to compare logical pixels. Give each border one owner and allow room for rounded corners, shadows and strokes. Check empty lists, theme changes, text size and hidden regions. Hidden controls should release their space. Fix shared calculations at the source and record the viewport, scale and retest. Mark unverified states explicitly.

### Review navigation as a group

**Horizontal groups adapt to available space.** With `autoExpandGroups` enabled, show the individual pages of every group when the complete row fits. Measure their labels at the current font and scale. Account for icons, the dot and its gap, button padding, gaps and the grip. When space runs out, show the group menus again. Test both custom groups and Settings → Appearance. Preserve the selected page, close obsolete menus and recheck after resizing or changing fonts. Keep vertical groups collapsible and respect an explicit Dropdown style.

- Anchor selection marks to rendered text. Keep a leading dot beside the label or icon and reserve its space on inactive rows. Compare a plain tab with a dropdown at several widths and scales. Change fonts, switch quickly and reload the profile. Verify that one mark remains visible and the text stays in place.
- Keep each icon with its label. Center the pair within the button. Set the icon gap separately from the gap between buttons and the holder padding. Check short and long names, text-only items, selected states, chevrons and stretched rows after changing the font or scale.
- Use the same font family, weight, size and baseline for a plain subtab and a dropdown trigger at the same level. Compare **General** and **Appearance** after rendering. Reserve width for the arrow. Keep the smaller category style for static headings.
- Match motion from a supplied reference. For missing transitions, start with **Adaptive**. Use **Glide** along a horizontal strip and **Lift** for a vertical list. Keep navigation stationary. Use Fade when it suits the design. Test forward, backward and interrupted transitions, reduced motion and profile restore.
- Offer a dock lock when placement is configurable. Verify both grips disappear, both placement controls are disabled and switching pages, dragging the window and resizing still work. Restore the saved placement and lock together. Respect author-pinned layouts.

### Check toolbar spacing

When a toolbar sits above the first section, check the gap between the divider and the top of the cards. Use the page padding as a guide. Keep 8–16 logical pixels clear on direct pages and pages with inline subtabs. Give a separate subtab row its own margins. Check the divider on and off, the hidden toolbar, narrow windows, filter results and a restored profile. Avoid doubled lines where a stroke meets a divider.

## Refine the first version

> [!WARNING]
> **The first version may not match your reference exactly.** Point out the details that matter most with a timestamp or an annotated screenshot. If a menu or animation is hard to see, an extra reference can help. Say which details to take from each source and what to keep unchanged.

Try the UI in Studio. If something looks off, name the page and control, describe the difference and say what should change. You can edit the Luau files yourself or ask the assistant to revise them.

> “At 0:57, the dropdown lines up with the field above it. Mine is wider. Match that width and use the second screenshot for the selected row. Keep the current colors.”

A short recording helps with timing. For a color picker, show the swatch, the open editor and how the popup closes. If two sources disagree, identify which one takes priority. After each change, rebuild and retest the interaction and saved preferences.

## Use a design reference

A screenshot, sketch, video, link or existing interface is enough to get started. No design specification or component names are required. Say whether you want inspiration or a close recreation.

- **Inspiration** — “Use this screenshot for the color palette and navigation. Design the controls to suit my application.”
- **Close recreation** — “Match this video from 0:40 to 2:10, including spacing, typography, interaction states and animations.”

Include must-keep details or exclusions if you have any. For multiple references, you can assign a different source to each part. The assistant should identify the useful patterns, map them to Leny controls, finish missing states in the same style and compare the result in Studio. Follow the requested degree of similarity. If access is blocked, ask for the specific missing image, clip or view.

Before choosing UI objects, follow the [Roblox documentation workflow](RobloxUI.md#before-designing-or-editing-a-ui). Match each design decision to the relevant Creator Hub page and test it in Studio.

Use a design brief, a screenshot or a video to define the library’s appearance and behavior. When [working with an AI coding assistant](../AI-GUIDE.md), specify which details to reproduce, which behaviors to implement and which elements to omit. To build directly with the existing module, start with [Leny UI in Studio](QuickStart.md#use-leny-ui-directly).

Start with the [main example](../Examples/LenyMainExample.rbxmx). Use **Browse variants** to compare the shapes of controls and **Settings → Appearance** to compare fonts, space and navigation. The full kit starts with Classic and type 1 throughout.

If the reference includes a Profiles page, include it once without asking again. A profile menu alone leaves the tab decision open. Follow the [navigation questions](../AI-GUIDE.md#confirm-navigation-before-generation).

## Adapt a reference for mobile

Confirm whether to add and test mobile compatibility before adapting the design. A desktop video by itself leaves that decision open. If the user wants desktop only, preserve the desktop interaction model and skip the mobile checklist.

For mobile projects, look for small-screen examples and touch interactions during the first review. When the reference only shows a desktop, record the desktop measurements and plan a [phone and tablet adaptation](RobloxUI.md#design-for-phones-and-tablets). Identify which elements move, wrap or scroll and how to open, close and operate the UI with touch. Compare the original viewport separately from portrait and landscape. Keep this behavior in the library so application scripts can use the same controls on every device.

## Review the full reference

Use a brief record of the design and its behavior while building. Aim for a 1:1 match within the requested scope. Respect explicit changes, excluded elements and time ranges.

Take time to review the complete requested video. A quick scan or a few keyframes cannot establish fidelity. Start with a timeline of every screen, layout, popup and transition, then revisit each interaction at higher temporal resolution. Recheck the beginning and end, cursor paths, intermediate and settled positions, repeated actions and reverse transitions. Compare actual measurements and normal-speed playback before declaring a match. State any gaps in the footage or review.

### First pass

Inspect every supplied view. For video, cover the entire requested interval, or the full timeline if no range is specified. Include the opening and final moments. Log each screen, subpage, menu and interaction by timestamp. Revisit quick changes frame by frame or at slower speed. Check the corners and edges for floating widgets, indicators and notifications. A thumbnail or transcript cannot establish how the interface looks.

If a frame is obscured, find the same component elsewhere. If part of a source is unavailable, record what you could verify and request the missing view when it affects the result. Mark inferred details explicitly.

### Measurement pass

Choose a sharp frame for each state. Record the source viewport and the window rectangle. Use the window width or another stable dimension to normalize video scaling. Measure from the same origin in each view. Use the outer edges of the window body for size. Record the surrounding shadow separately, including its blur, spread, vertical offset and opacity. Check for clipping against both light and dark scenes. Compare the library with a clean profile before judging the demo's saved size. For example, a 16-pixel inset in a window rendered at twice its logical size corresponds to 8 UI units.

| Area | What to record |
| --- | --- |
| Structure | Navigation groups, selected tab, header, section order, dimensions, alignment, gaps and independent scroll regions |
| Typography | Font family or closest available equivalent, weight, baseline, size, line spacing, clipping and wrapping |
| Surfaces | Sampled colors, transparency, gradients, borders, radius, elevation and edge fades |
| Controls | Resting size, icon silhouette, track and thumb, hit area, value formatting, focus ring and disabled treatment |
| Motion | Trigger, start and end frames, duration, easing, direction, interrupted transitions and dismissal |
| State | Initial values, hover, press, selection, editing, opened overlays, reordering, resizing and restoration |

Capture a sequence for transient states. For a dropdown, record the closed field, the opening direction, the selected row, scrolling behavior and how the list closes. Check alternate pages for exceptions before selecting a default. Follow the [element review](#redesign-each-element-to-match-the-reference) for every distinct design.

## Complete missing elements and states

Use the reference to design the visible parts of each control. Reuse compatible Leny behavior, callbacks, focus handling, profile IDs and input helpers independently of the visual design. Keep unrelated variants and galleries out of the project.

When a control is obscured, cut off or absent from the recording, infer the missing details and finish the interaction. Compare nearby labels, spacing, typography, icon weight, corner radius, alignment, colors, shadows, motion and density. For an unseen dropdown menu, carry the field's width, the card's rounding, the row spacing and the existing selected color into its options. Provide empty, long, selected, disabled and dismissal states where appropriate. For a requested control that never appears, design it in the same visual language and document the inference. Register its source, example and checks.

Use the [motion guide](Motion.md) to fill animation gaps. Record which details were observed, adapted from Leny or newly designed, along with the comparison and test result. Do not invent product behavior or override explicit omissions. Keep optional navigation decisions separate from these visual inferences.

### Review motion

**Use Leny motion first for missing states.** Match any animation the reference actually shows, including deliberate instant responses. When motion is missing, try the corresponding Leny control’s default animation in the finished design. Reuse the closest existing Leny animation and tune its duration, easing or travel to fit the neighboring controls. Create a custom effect only if none fits. Record the source of each choice and verify it at normal speed, on interruption and with reduced motion.

Follow the [animation review](Motion.md) for every element and state. Record timestamps and compare intermediate frames, both directions of the transition, interruption and reduced motion. For missing states, add restrained animations that match the reference and identify them as inferred. Keep visibly immediate actions immediate.

### Compare and correct

Run the rebuilt example in Studio with matching content, viewport, scale, theme and state. Compare the window bounds and column edges first, followed by text baselines, control geometry, color and small details. Use aligned screenshots side by side or an overlay. Match the start and end of a transition before adjusting timing. Reproduce each input, fix visible discrepancies and capture the same states again. Check smaller supported viewports and saved state separately.

Keep a short record with the project. One row per distinct state is usually sufficient.

| Source time or image | State and input | Observed measurements | Studio comparison | Difference or assumption |
| --- | --- | --- | --- | --- |
| Frame or filename | Page, interaction and outcome | Size, spacing, motion | Capture or test result | Remaining adjustment or limitation |

Report unverified interactions, substitutions and rendering differences. Reserve a claim of an exact match for states where the comparison supports it.

## Review the whole design

For a new design, a close recreation or an interpretation, decide which visual features belong together before choosing controls. Compare the title, section outline, navigation, field corners, typography, selected state and elevation at the actual target size. Use the verified design as the project default. Include additional treatments only where the reference or brief requires them. Keep comparison galleries and unused alternatives in the DevKit.

A square title bar or block marker can collide with the curved edge of a rounded card. Prefer an inset label and one quiet divider on rounded surfaces. If the reference clearly shows a band, measure its inset and match the upper corners or clip it to a matching inner surface. Keep a visible reason for every extra accent. Check a plain heading, a tabbed section and a long label side by side in both narrow and wide windows.

Use glow to communicate emphasis or selection. Check that an unchecked control is easy to distinguish and that a shadow does not obscure the next row. Compare effects on and off, light and dark backgrounds, open menus, keyboard focus, fast changes of selection and the last visible row of a scroll area. Confirm that turning motion off leaves every indicator in its final state. Record the trade-offs and any visual differences in the test report.

## Translate the design into a library

1. Identify the main navigation edge, the location of the second row, which regions scroll independently and the order of the title, search and profile button. Measure outside gaps separately from padding inside cards and buttons.
2. Compare the [numbered designs](Variants.md) and choose a primary ID for each required family. Include additional IDs only when the brief requires distinct treatments of the same control.
3. Generate a clean project. The first ID in each selection becomes that family's default for every window. Omit `type` on ordinary controls. Leave the DevKit gallery, unrelated examples and comparison controls out of the final interface.
4. Give sections and editable rows stable IDs before saving a test profile. Compare the window at normal scale and at the smallest supported size. Test opening and dismissing menus, restoring saved choices and turning motion off.

Run this command from the kit directory for a panel with a circular slider, chevron dropdown and tonal color editor.

```sh
node Tools/create.mjs MyUI --only "Section=1;Slider=1;Dropdown=1;ColorPicker=8" --out .
```

Import the generated MyUI ModuleScript into ReplicatedStorage and run this LocalScript in StarterPlayerScripts.

```luau
local UI = require(game:GetService("ReplicatedStorage"):WaitForChild("MyUI"))
local window = UI.new({
    title = "Studio",
    settingsTab = false,
    saveDesign = true,
    header = {
        order = {"Title", "Search", "Configs"},
        subtabs = "Page",
        alignSubtabs = true, tabTop = 6, tabBottom = 12,
        tabHeight = 40, tabRadius = 10,
        tabPaddingX = 5, tabPaddingY = 5, tabGap = 8,
        pages = {["Components/General"] = "Capture"},
    },
    spacing = {PagePadding = 12, SectionPadding = 10, SectionGap = 10, ComponentSpacing = 2},
    pickerOrder = {"Code", "Editor", "Transparency", "Preview", "Actions"},
})
local tab = window:createTab({text = "Components", icon = "grid"})
local page = tab:createSubTab({text = "General"})
local card = page:createSection({id = "main", text = "Controls", spacing = {RowPadding = 4}})
card:createSlider({id = "level", text = "Level", min = 0, max = 100, default = 57, suffix = "%"})
card:createDropdown({id = "quality", text = "Quality", list = {"Low", "High"}, default = "High"})
local tint = tab:createSubTab({text = "Color"}):createSection({id = "tint", text = "Color"})
tint:createPicker({id = "accent", text = "Accent", default = Color3.fromRGB(139, 173, 255)})
window:mount()
```

The color picker inherits type 8. Check `UI.defaultTypes.ColorPicker` and the project's `Selection.json` before adding any explicit overrides. Keep internal IDs stable when changing a visible page caption. A profile can then restore the same controls after a title edit.

## Independent layout and style

Choose the navigation layout and visual style separately. The geometry leaves the chosen color treatment, typography, top bar order, page caption, picker arrangement and subtab placement intact. **Keep current font** preserves the current type choices when changing style. Section IDs here apply to the full DevKit. Focused builds use the selected section default.

| Style | Section | Body and size | Section title |
| --- | ---: | --- | --- |
| Classic | 1 | Window default | Window default |
| Console | 9 | Roboto 14 | Roboto · Medium |
| Terminal | 8 | Roboto Mono 13 | Roboto Mono · Bold |
| Blueprint | 11 | Roboto 14 | Roboto Mono · Bold |
| Soft glass | 14 | Montserrat 14 | Montserrat · Medium |
| Paper | 4 | Source Sans 16 | Source Sans · Bold italic |
| Graphite | 3 | Builder Sans 14 | Builder Sans · Bold |
| Pill | 1 | Montserrat 14 | Montserrat · Bold |
| Ember | 12 | Roboto 15 | Montserrat · Bold |
| Porcelain | 15 | Source Sans 16 | Source Sans · Medium |
| Orchid | 1 | Montserrat 14 | Montserrat · Medium |
| Signal | 1 | Roboto 14 | Roboto Mono · Bold |
| Ledger | 6 | Roboto Mono 13 | Roboto · Medium |
| Meadow | 16 | Builder Sans 15 | Montserrat · Medium |
| Editorial | 13 | Source Sans 16 | Montserrat · Bold italic |
| Coral | 1 | Montserrat 14 | Montserrat · Medium |
| Frost | 1 | Builder Sans 13 | Builder Sans · Medium |
| Studio ink | 4 | Roboto 14 | Builder Sans · Bold |
| Lagoon | 3 | Montserrat 14 | Roboto · Medium |
| Notebook | 6 | Source Sans 16 | Source Sans · Italic |
| Ribbon | 1 | Source Sans 15 | Builder Sans · Bold |
| Crossbar | 17 | Roboto 13 | Roboto Mono · Medium |
| Shelf | 19 | Montserrat 15 | Montserrat · Bold |
| Bookends | 1 | Builder Sans 15 | Source Sans · Bold italic |
| Daylight | 1 | Builder Sans 14 | Builder Sans · Medium |
| Marine | 1 | Roboto 14 | Builder Sans · Bold |
| Linen | 1 | Source Sans 16 | Source Sans · Medium |
| Carbon ink | 1 | Roboto 13 | Roboto · Medium |
| Cloud | 1 | Builder Sans 15 | Builder Sans · Bold |
| Violet ink | 1 | Montserrat 14 | Montserrat · Medium |
| Onyx | 1 | Roboto 14 | Roboto · Regular, uppercase above the card |

**Frost** shares a column between the icon rail and page links. **Ribbon** shares the top row. **Crossbar** puts the icon rail above a left list, **Shelf** below a right list and **Bookends** puts the two navigation areas on opposite sides. Narrow screens can change the visible arrangement temporarily.

## Identify navigation and popup behavior

Check whether the primary navigation uses category headings, indented rows and a brand tile. In the full DevKit, Navigator demonstrates this arrangement. Record the title's actual parent, the divider lines present at each edge and the location of secondary pages. A row beside Filter maps to `subtabs="Page header"`. Measure the first and last items with short and long labels. Match both the occupied width and the alignment using `subtabType=13` for a fitted holder or `subtabType=12` for a grouped selector. Verify the closed state and the open list.

Treat the color picker menu as its own reference. Compare the editor, preview, alpha control, copy field, action order and dismiss behavior. For a focused build, use `--picker-popup` for the menu and `--only` for the controls. Compare both light and dark backgrounds before delivery.

## Align and size the subtab holder

Choose **Settings → Appearance → Header**. In **Page title**, set **Subtabs** to **Page**. Keep **Align to sections** on to match both outside edges of the section grid. Adjust **Spacing → Page margins** to move the grid and holder together. Editing Left, Right or Page width switches the holder to manual sizing. Set top and bottom gaps and the radius in **Page subtab padding**. Then use **Subtab holder** to size the strip and space the buttons. Auto balances short rows and centers a manually narrowed strip. Choose Left, Center or Right under **Subtab holder → Page alignment** to align the buttons and holder explicitly. Fit labels shrinks to the visible group. Longer lists retain readable widths and scroll. Set the separate **Docked subtab size** values to adjust the divider position when returning to Dock.

See the [settings API](Components.md#live-appearance-and-settings) for limits and [Studio checks](Checks.md) for tests.

Check [window dragging in every layout](Checks.md#verify-window-dragging-in-every-layout) of the finished library. Include the actual title placement and header visibility from the reference. Verify the visible drag surface with a pointer after the final styling pass. If mobile support was requested, [test mobile dragging and resizing](Checks.md#mobile-dragging-and-resizing) in both orientations. Include the title, compact grip and resize corner in the final touch test.

## Deliver an editable library

Follow [Source files and packaging](SourceDelivery.md) when implementing a reference. Check every requested control against the generated source index. Include the complete source ZIP, all required modules and the rebuilt Studio models. Keep the selected appearance as the default.

## Deliver a documented library

Every generated library should be usable independently of this kit. Ship a linked `Documentation/README.md` with a quick start, control guide, appearance and motion settings, profiles, architecture and release checks. Include project-specific examples, the complete API and source index, an AI guide and measured Studio results. Keep the folder and source ZIP in sync. When adding controls or changing defaults, edit the examples, API, guide, benchmark and tests in the same change. Run the documented install and rebuild steps from a fresh extraction, and check links and module paths. Identify any untested behavior.

If the user chooses ten theme presets, keep the authored design as Default, include Light and Midnight for light and dark modes, then sample seven distinct additional palettes without replacement when creating the project. Store the resulting list in source and document the actual names. Reopening, rebuilding and loading profiles must preserve the selection. A Random theme action can choose another visible palette on demand. Test all ten, a saved theme and the Default reset.

## Navigation details

Match the active mark to the label width and the visual weight of the surrounding controls. Choose a short line, a centered dot, three dots, a split dash, a diamond or a tapered rule for a quieter header. Measure the first visible letter after applying the actual font. A left-aligned mark should start under that letter, including dropdown triggers and labels with icons. Test overflow arrows at both ends and confirm they disappear after a resize. Keep branding optional. Without a logo, let the text use the available space and check its drag target. Use the user's own image asset when one is supplied.

## Compare a recorded state

Follow [visual verification](VisualFidelity.md) before approval. Pair each reference timestamp with a Studio capture, save the crop specification and inspect the differences. Document remaining deviations, interaction results and animation timing. A missing reference state needs an explicit design decision and a Studio test.

## Views, animated colors and capture scale

When a reference introduces a distinct look, keep the controller if its behavior fits. Replace its view hooks through `renderers` on the window or `renderer` on the row. Check the open menu, editing, keyboard and touch targets as well as the resting trigger. Use `Section:createControl` for a new boolean, number or string row. Return a handle, register cleanup and route edits through the same setter used for profile loading. Avoid a second hidden window to handle state.

Inspect animated swatches separately from ordinary transitions. Match keyframe colors, opacity, sequence, speed, looping and the editor itself. Add `motion` only where it fits. A static theme color should not repaint the entire window on every frame. Test pause, cancel, reset, hidden windows, reduced motion and fresh-profile loading. Save the motion definition and exclude the current playback phase.

Record the actual viewport and capture image dimensions. Compare matching UI crops at native resolution when possible. For different resolutions, declare both viewport mappings and compare on a shared grid. Keep a reference-grid result too. Record both changed pixels and mean color error, and inspect the difference images. Never choose a sampling mode or tolerance after the fact just to make a result pass.

## Check the details of a reference

1. Review the entire reference at its original scale. Make a table of visible, inferred and unavailable states. Record the timestamp, viewport, UI scale, text, theme and cursor position for every comparison. Ignore wallpaper and game scenery. Ask for a sharper crop when a critical feature cannot be distinguished.
2. Measure labels and value readouts separately. Compare capital height, lowercase height, baseline, spacing, punctuation, weight, and ambiguous forms such as `Il1`, `Oo0` and numerals. Try a native face first. If the reference has visibly pixel-drawn glyphs, check the bitmap option at the intended size and retain a readable native fallback for unsupported characters and unavailable image allocation.
3. Inspect the selected tab and adjacent empty space together. Use one border construction for main panels, keybind menus and picker tabs that share a treatment. Check endpoints, one-pixel joins, corner colors, clipping, indicator anchors and grip clearance at 65%, 85%, 100%, 115% and 150%. Record the effective scale after viewport fitting.
4. Open every popup. Check its body, options, selected and hovered rows, fold direction, mode selectors, secondary tabs, alpha handling, Apply, cancel and reopen. Match the whole interaction. Build a dedicated view whenever the nearest built-in variant leaves a visible difference. Keep new behaviors accessible through the public API and use a stable ID for user choices.
5. Measure the longest live watermark text before truncation. Check a short name, long name, Unicode, changing statistics, hiding, resizing, profile restore and teardown. Verify that a hidden shortcut can remain active. Test an interrupted transition, repeated rapid switches and reduced motion.
6. Trace start, intermediate frames, overshoot and settling against video timestamps. Compare both directions, inspect actual screenshots and report any untested states. Timings from synthetic fixtures test the tools. They cannot establish a visual match to missing footage. Recheck the finished project after generation, including an isolated fresh-window save, export, import and load.
