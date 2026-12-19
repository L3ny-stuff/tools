# Leny UI DevKit

## Choose the workflow

If a message contains only the DevKit link, folder or archive and no clear request, ask once and wait for the answer.

> Would you like to create your own UI library or learn how to use Leny UI?

If the conversation already gives a goal, follow it directly.

- **Use Leny UI.** Follow the [installation example](README.md#use-leny-ui-directly) and [API](Documentation/Components.md). Show where to put the module and a runnable LocalScript in Studio. Reuse an existing window and its mount call. Keep application-specific changes out of the shared library.
- **Create or customize a library.** Read the [AI guide](AI-GUIDE.md) first. Resolve [unanswered project choices](AI-GUIDE.md#confirm-navigation-before-generation), follow the [reference workflow](Documentation/Reference.md) and deliver [complete editable source](Documentation/SourceDelivery.md). Use the generated project's own instructions for subsequent changes.
- **Maintain the DevKit.** Follow the steps below. Keep the two workflows above working independently.

Before making visual changes, consult the [Roblox UI documentation workflow](Documentation/RobloxUI.md#before-designing-or-editing-a-ui).

## Creating an independent library

When a user asks for a reference recreation, tell them once at the start that the first version may need refinement. Invite them to point out priorities with a timestamp or an annotated screenshot and to share an extra reference for unclear details. Keep these suggestions optional and continue with the available material. Check and correct visible differences yourself before delivery.

For a close recreation, fully redesign each element to match the reference. Use a built-in variant unchanged only when it matches every observed state. If any visible difference remains, change the renderer or build a completely new design. A close resemblance alone does not pass review. Follow the [element review](Documentation/Reference.md#redesign-each-element-to-match-the-reference).

Build only the layouts shown in the reference or explicitly requested. A single layout is a complete project. Keep responsive resizing, alternate tab states and color themes within that layout. Omit unrelated presets, layout selectors and comparison pages. When maintaining the full DevKit, keep its layout catalog and regression coverage.

Check alignment for every visible element. Match tab edges to divider lines, including the first and last tab. Inspect all text baselines, icons, control centers, panel edges, gutters and open popups in Studio before and after interaction, resizing and scaling.

Ignore external backdrops by default. Leave the Roblox world visible around the interface. Exclude desktop wallpaper, taskbars, video frames, scenery and recording overlays. Reproduce the UI's own backgrounds, including floating panels and popup surfaces. Add a full-screen backdrop only when the user explicitly requests one.

Follow the [background and open control checks](Documentation/Reference.md#inspect-ui-backgrounds-and-open-controls) before delivery.

1. Honor the project name, reference scope, omissions and previous answers. Before generating, confirm any unresolved Settings, theme, Profiles, Components and mobile choices together. A dedicated Profiles page in a reference already answers that choice.
2. Review the full reference and its motion. For an open brief, follow the [design research steps](Documentation/Reference.md#original-designs-without-a-reference) before choosing a layout. Set the chosen designs as library defaults.
3. Follow the [validation and delivery steps](AI-GUIDE.md#4-validate-and-deliver) for every library. Run the project in Studio, test its actual controls and profile restoration, compare matching views, measure performance, fix issues and retest. Report unverified steps. Deliver all editable Luau sources and the verified package.

Follow the [window animation guide](Documentation/Motion.md#optimize-hide-and-show-animations) and [time hide and show](Documentation/Checks.md#hide-and-show-timing) on a fresh page, after a full tour and on the busiest page.

For projects with live appearance changes, [optimize layout and theme switching](Documentation/Motion.md#optimize-layout-and-theme-switching) and [test rapid switches and the first return to a hidden page](Documentation/Checks.md#layout-and-theme-switching). Keep single-layout projects within scope.

## Maintain the DevKit

Keep the main example on the Classic window with type 1 defaults and the complete catalog available through **Browse variants**.

Change [window defaults](Documentation/QuickStart.md#adjust-the-classic-window) in the shared library. Let the main example and ordinary component examples inherit them. Keep explicit dimensions only for examples that demonstrate a different layout. Test a fresh standalone window, each dimension independently, automatic and explicit shadow values, preset changes, reset and a saved profile. Check the fitted window separately on a small viewport. Update the guides, API, example exercises, [benchmark](Documentation/Checks.md#classic-window-defaults) and recorded results together. Rebuild the models and compare the packaged scripts with the editable files.

1. Review [Architecture](Documentation/Architecture.md) and [Components](Documentation/Components.md). Edit the shared sources in `Framework/`. Keep callbacks and persistence in the controller, and presentation in the view.
2. Preserve method signatures, type numbers, control IDs and storage names. Update validation, the generator, examples and documentation when the API changes.
3. Keep startup controls and global shortcuts available before the first visit to a [deferred page](Documentation/Components.md#large-page-lists). Test interrupted builds, retries, scroll reachability and profile restoration for unopened pages.
4. Update [the examples index](Examples/README.md), the matching script in `Examples/Components/` and the component API together. Give each sample a short exercise and explain its data flow. Keep the optional folder disabled on import. Run `node Tools/rebuild.mjs` and `node Tools/verify.mjs`. Keep test modules separate from production models.
5. Follow [the test guide](Documentation/Checks.md) for changes to controls, layouts or storage. Run the classic, design, variant, visual and persistence suites. Measure the affected [benchmark workloads](Tools/StudioBenchmark.luau) and update the summary and raw results together. Resolve failures and repeat the relevant checks. Report the providers and devices tested.

## Examples and verification

Keep `Examples/Components/*.client.luau` short, readable and self-contained. Show the actual library calls, inline callbacks and one `Library:mount()` per window. Avoid helper functions, gallery loops and unrelated setup. Maintain full design and motion tests in `Examples/Comparisons/`. Use [StudioExamples](Tools/StudioExamples.luau) for those scripts and verify the direct examples separately.

Expose every new feature through the public library API. A developer must be able to use it from a fresh LocalScript without loading the demo, copying its UI tree or reading private flags. Follow the existing constructor or option pattern, return the usual control handle and document defaults, callbacks, setters and saved state where applicable.

Follow the [feature checklist](Documentation/Checks.md#when-a-feature-changes). Include Settings, persistence, optimization, docs, examples and benchmark coverage. Check [window movement](Documentation/Checks.md#verify-window-dragging-in-every-layout), [touch](Documentation/Checks.md#mobile-dragging-and-resizing) and [control input](Documentation/Checks.md#mobile-control-test) when relevant. Record test scope and remaining limitations.

## Capture, compare and retest

Follow [visual verification](Documentation/VisualFidelity.md) for each reference state. Before editing, plan matched frame pairs and define crop regions, masks and thresholds. Run the PNG comparator, inspect the overlays, correct the underlying components and repeat. Review timing separately. Record unmeasured differences and explain skipped states. Use the [interaction tests](Documentation/Checks.md#automated-control-input) on a disposable client. Add real user input and a state assertion for each new interactive family, including failures and reversals. Keep behavior tests separate from release models.

## Main example coverage

When adding a user-facing feature, expose it in the shipped main example and a small direct example. Check the actual path from startup, explain the gesture where the user can try it, and provide a way to undo or reset changes. Keep project-specific libraries within their requested scope. Test persistence through fresh instances and recycled pages with an isolated store. The [main example regression](Documentation/Checks.md#main-example-regression) covers section positions and graph editing.

## Views, animated colors and capture scale

When a reference introduces a distinct look, keep the controller if its behavior fits. Replace its view hooks through `renderers` on the window or `renderer` on the row. Check the open menu, editing, keyboard and touch targets as well as the resting trigger. Use `Section:createControl` for a new boolean, number or string row. Return a handle, register cleanup and route edits through the same setter used for profile loading. Avoid a second hidden window to handle state.

Inspect animated swatches separately from ordinary transitions. Match keyframe colors, opacity, sequence, speed, looping and the editor itself. Add `motion` only where it fits. A static theme color should not repaint the entire window on every frame. Test pause, cancel, reset, hidden windows, reduced motion and fresh-profile loading. Save the motion definition and exclude the current playback phase.

Record the actual viewport and capture image dimensions. Compare matching UI crops at native resolution when possible. For different resolutions, declare both viewport mappings and compare on a shared grid. Keep a reference-grid result too. Record both changed pixels and mean color error, and inspect the difference images. Never choose a sampling mode or tolerance after the fact just to make a result pass.

## Fidelity checks for a new view

Follow [Check the details of a reference](AI-GUIDE.md#check-the-details-of-a-reference) and [Visual fidelity](Documentation/VisualFidelity.md). Inspect typography and panel corners, record transition timing, verify clipped and long text, and check each open editor at multiple scales. Run the Studio fidelity suite and both generated and full control checks. Keep Classic defaults stable. Record evidence and name any checks that could not run.
