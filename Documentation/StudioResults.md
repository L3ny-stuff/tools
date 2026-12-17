# Leny UI DevKit 1.7.2 · Studio results

## Appearance and dragging

The palette pass in Studio Play covered all 60 choices (22 light and 38 dark). All 60 saved and restored their color keys. The minimum measured contrast was 4.83:1 across the tested text and accent pairs before transparency and scene blending. The mean synchronous preset change took 866 µs. The Classic card shadow returned to 6 px blur, 2 px offset and zero spread after switching back. Numeric overrides remained independent. See `effects.palettes` in the [raw results](Results/StudioDashboard.json).

The Studio Play checks for this update used Classic at launch and an isolated profile store. [Current measurements](Results/StudioDashboard.json) include the ten visible presets, ten layouts and ten styles. The compatibility suite also loaded all 20 supported preset names across 60 viewport checks and exercised 35 style definitions with 20 layouts. The updated drag suite waited for the window to settle after release and checked 160 simulated touch cases. These use simulated handlers, not physical devices.

The section shadow editor passed independent opacity, blur, offset, spread, reset and master-switch checks. Twenty opacity changes averaged 61 µs in the test window. Import, autoload and reload restored the four overrides. Saving with smooth dragging off restored that preference in a new window. Classic tabs render at 16 px and the window title at 17 px. The other measurements below retain their original test scope.

## Performance and recycling

[StudioPerformance](../Tools/StudioPerformance.luau) measured synchronous calls in Studio Play using a temporary in-memory profile store. Each time is the median of 11 calls after two warm-ups. Frame waits, animation completion and persistent storage latency are outside the timer. The [raw measurements](Results/StudioSourceChecks.json) under `tests.Performance` include the range for each operation. The [dashboard](Results/StudioDashboard.json) repeats the menu checks in a separate run. Results vary by machine.

| Operation | r21 | r22 |
| --- | ---: | ---: |
| Open 8 options | 5.34 ms | 2.85 ms |
| Open 80 options | 42.17 ms | 2.69 ms |
| Open 240 options | 102.75 ms | 2.76 ms |
| Open 240 options across ten pages | 14.53 ms | 4.87 ms |
| Open theme menu | 6.92 ms | 4.94 ms |
| Reopen a compatible picker | 3.36 ms | 0.91 ms |
| Load a profile at startup | 5.28 ms | 4.13 ms |
| Collect settings after visiting every page | 1.67 ms | 0.48 ms |
| Save after visiting every page | 5.44 ms | 1.18 ms |
| Load after visiting every page | 69.60 ms | 23.88 ms |
| GUI descendants in a 240-option menu | 1,222 | 62 |
| GUI descendants after a tour of all 45 pages | 109,286 | 45,430 |
| Default export after the tour, in bytes | 286,073 | 65,527 |
| Layout passes during a full reload | 8 | 5 |

The two gallery examples keep their two most recent motion pages mounted. Returning to an older motion page rebuilds it. The main example retained all 2,058 saved values and reproduced the 286,073-byte full export when design data was requested. The second and third tours each ended at 45,582 GUI descendants. A targeted check found a retired slider through search and restored its padding and edited value, a grid filter and replayed chart data. Ordinary application pages keep their normal lifetime.

The menu checks use [CanvasPosition](https://create.roblox.com/docs/reference/engine/classes/ScrollingFrame#CanvasPosition) to test fractional scroll positions, list ends and empty searches at 65%, 100%, 125% and 150% scale. Mouse input exercised [button activation](https://create.roblox.com/docs/reference/engine/classes/GuiButton#Activated) on the last row and a filtered row. The multiselect retained choices 001, 123 and 240. All eleven picker layouts discarded invalid drafts on close. Changing the value or arrangement replaced the cached panel. The [destruction check](https://create.roblox.com/docs/reference/engine/classes/Instance#Destroying) verified that closing the window also released the detached panel. Applying a new color by mouse committed `#99FABC`.

## Example and comparison checks

The installed Studio client passed all 93 sample runs. The [fresh-window test](../Tools/StudioSampleSweep.luau) opened each sample, visited its pages, changed editable values, exported and imported a profile, then destroyed the window. A second instance loaded the JSON and saved again before opening deferred pages. The test compared live control values, add-ons, layout, theme and saved design records. The [client records](Results/StudioSourceChecks.json) are under `tests.SampleSweep` and `tests.MotionExamples`.

| Sample group | Scripts | Edited values restored | Deferred values retained |
| --- | ---: | ---: | ---: |
| Direct components | 62 | 138 | 3 |
| Comparisons | 28 | 5,172 | 1,380 |
| Main, Gallery and Design Showcase | 3 | 4,142 | 3,389 |
| **Total** | **93** | **9,452** | **4,772** |

The comparison test checked 7,314 design and motion entries, 4,832 generated snippets, 647 replays and 1,582 menu openings including 88 alternate picker popups. A separate client check exercised 35 styles across 20 layouts. The Navigator check now uses the current 57.5% split.

- **Profile exports** — Edited profiles measured 72,232 bytes in Main and 73,009 bytes in Gallery. Both reloaded with deferred values intact. Explicit design exports retained 6,092 design entries together. Mouse input in **Profiles → Export** switched **Include design** on and off. Only the requested export changed. Both formats use the 512 KiB import limit.
- **Startup** — Console now seeds only an empty store. Appearance honors the destination restored by autoload. The test changed each of 19 autosave preferences independently and verified that the final queued write restored the edited settings. Restoring did not schedule another write.
- **Actions** — Mouse clicks saved and rebuilt DesignProfile twice. Both passes restored the level, linked meter and toggle with one profile. Button rows, columns and closed add-ons also changed and restored the expected slider values. Replay actions, transient selectors, temporary filters and readouts stay outside saved control values.

The final Play run logged no warnings or errors. The tests used disposable memory stores, simulated mobile cases and scripted interaction with mounted controls. Physical devices, live DataStores and a manual visual review of every animation were outside this run. [Repeat the checks](Checks.md#reopen-each-sample).

## Direct examples

In a Studio Play client, each of the 62 scripts in [Components](../Examples/Components) mounted with an isolated copy of the library and a temporary profile store. The [profile check](../Tools/StudioExampleProfiles.luau) exercised export, import, changes to supported fields and restoration. The [recorded results](Results/StudioSourceChecks.json) separate the full library under `tests.Examples` from a generated library under `tests.DirectProject`.

For the generated library, the client used the sources in the rebuilt examples model. All 61 included examples passed the profile test. The selection used checkbox 12 as the default and 1 as an alternative, plus slider 3 and section 2. The focused build omits the Onyx demonstration. The optional comparison scripts remain outside the examples model.

The direct and generated project records above are the earlier setup checks. The current sample run includes deferred pages and the full client benchmark.

## Classic release

The packaged [main example](../Examples/LenyMainExample.rbxmx) opened in Studio at 840 × 660 with Components, Variants, Profiles and Settings. Its outer shadow measured 26 px blur, 4 px spread, 6 px vertical offset and 64% opacity. A separate test window verified the Effects shortcut, restored the starting shadow, resized to 720 × 570 and reloaded the saved size and shadow from an isolated profile. Reset layout also returned to 840 × 660. The standalone library now supplies these values. The surface effects regression also checks the return from Onyx and a 775 × 590 window with custom shadow values through profile reload and reset.

In the Studio Play client, the **Leading dot** action in the main example gallery applied type 9. Mouse input opened Appearance and selected Colors. The selected marker became fully visible and General's marker became transparent. Switching to a stretched header and clicking General reversed those states. A second pass against the installed library reproduced the indicator measurements below. Tests used isolated windows with temporary storage.

The installed main example also passed a mouse test in a disposable window. Moving **Indicator dot gap** to 10 px and switching automatic expansion off survived a holder reset followed by a profile reload. Turning expansion on exposed all ten Settings pages at 1300 units wide. At 710 units the Appearance menu returned. Expanding again closed its open popup and kept Header selected.

The [standalone test](Results/StudioSourceChecks.json) and full benchmark agreed on both partial overrides. Setting only the width produced 720 × 660. Setting only the height produced 840 × 540. Layout reset preserved the 14 px blur in both windows. Returning blur to automatic restored 26 px. The Studio client also exercised the packaged Window, Resize, SurfaceEffects and PageHolders scripts using disposable profiles. All four passed, including the compact layout, both shadow buttons and all 24 holder styles.

[Full client benchmark data](Results/StudioDashboard.json) records a Studio run with four tabs, three pages per tab, sixteen controls per page, ten timing samples and 80 data records. Reproduce it by placing the Studio benchmark modules together and running `require(StudioBenchmark)(Leny,4,3,16,10,true,"Left",100,"Sidebar",80,"all")` on the Play client. Pass the Leny ModuleScript as the first argument.

| Check | Observed result |
| --- | --- |
| Search | The initial run stopped on a scope count mismatch. The benchmark now releases text focus after opening the search and checks the query separately. The rerun returned 48 matching controls and no pages for `note`. |
| Layouts | Classic returned to docked subtabs, the top bar and the charcoal Default palette. All 20 presets loaded in a second window and passed 60 size checks. The two-column preset chooser measured 8 px gaps on each axis. |
| Controls | All 332 catalog variants passed restoration. Settings coverage included 35 styles, 40 layout and placement combinations, 100 picker combinations and 10 Settings pages. |
| Subtabs | All 24 treatments passed rendering, docking and reload checks. Eleven compact marks passed all 33 alignment cases. Overflow arrows hid at both endpoints. The left-aligned mark matched the first letter of Explore within 0 px in the full example. |
| Scale entry | Mouse and keyboard input applied 113% on Enter. Choosing 90% synchronized the controls. Typing 200 restored 90%. The automated test also verified a click-away commit, five invalid inputs, custom menu cleanup, both endpoints and a fresh profile load at 113%. |
| Label hover | Hovering each caption lit its switch or checkbox. A page change initially left an outline visible. After the fix, switching away while hovered and hiding a checkbox row both restored the idle border. A checked hollow box retained its normal outline. |
| Resize motion | Seven resize steps exercised five incoming pages, one returning menu, an immediate reversal, a same-mode reflow and motion cancellation. No temporary animation padding remained. See `settingsReview.feedback` in the full benchmark. |
| Responsive groups | Two custom groups passed 11 layout checks, including wide and narrow rows on Page and Page header. Changing the dot gap, resetting the holder, reloading a profile and autoloading it in a fresh window passed. Style 12 kept its selector. The separate standalone check verified top and bottom docks, Fit labels and a fresh autoload with Settings disabled. |
| Subtab indicators | At 65%, 100%, 125% and 150% scale, 84 leading-dot checks measured a maximum gap error of 0.5 screen pixels. The 396 compact mark checks measured up to 1 pixel of alignment error. All 20 selection checks passed, including rapid changes, profile restoration and expanding Appearance into separate pages. The standalone run is stored under `tests.IndicatorReview` in [StudioSourceChecks.json](Results/StudioSourceChecks.json). |
| Themes | 60 distinct named choices. Ten random changes, Light, Midnight, Default and legacy Dark profile restoration passed. |
| Movement | Drag handlers ran across 20 layouts and 20 presets. Mobile coverage used 160 simulated cases and four phone and tablet viewport fixtures. This run did not include physical devices. |
| Destroy UI | Studio mouse clicks exercised Cancel and Destroy UI in standard, expanded and custom Settings. Confirming removed the test window and cleared its controls and bindings. The other window and stored data remained available. A queued autosave made zero writes after teardown. A fresh window loaded the saved value from the same test store. [Click and persistence results](Results/StudioSourceChecks.json) appear under `tests.DestroyUI`. |
| Cleanup | Repeated destruction released one held shortcut exactly once. Pending timers stopped, input and theme registrations cleared, and the icon rail matched `#20252B` and the subtab holder matched `#1A1D21`. Six additional windows with a live watermark and open dropdown closed cleanly. Three used `Window:destroy()` and three used external ScreenGui removal. Each restored both navigation colors after switching presets and loading a profile. The main example also passed Cancel and Confirm with mouse input. |
| Persistence | The test provider used disposable JSON. No live DataStore was touched. The logo field accepts image IDs. Visibility and reflow are checked separately from externally hosted asset delivery. |

## Additional Studio checks

[Mobile simulator records](Results/StudioMobileChecks.json) cover 168 drag and resize cases across four device views. The touch control fixture also tested eight controls, scrolling and profile restore. Text entry used the Studio keyboard. Physical devices and software keyboards remain unverified.

The desktop drag checks covered 20 layouts, 20 presets and two custom cases. A separate test kept the window still during seven interactions, including slider changes and resizing. See the [movement checklist](Checks.md#verify-window-dragging-in-every-layout) and [feature audit](FeatureAudit.md).

## Earlier comparison runs

These results document earlier builds. Use the [current benchmark](#classic-release) for current coverage.

### Example installations

The 1.7.1 comparison mounted 62 examples both with the library in ReplicatedStorage and with the bundled library. Control counts, saved values, profile changes, temporary controls and instance counts agreed. [Source checks](Results/StudioSourceChecks.json) retain the per-example records.

### Direct and deferred creation

In a 1.7.1 [construction test](../Tools/StudioConstruction.luau), a page containing 24 sliders moved its construction cost to first visit. Both versions built their controls once and retained an edited value. Six alternating pairs were measured after warm-up.

| Method | Median startup | Median first visit | Median repeat visit | Instances at startup / after visit |
| --- | ---: | ---: | ---: | ---: |
| Direct | 29.765 ms | 0.398 ms | 0.285 ms | 766 / 766 |
| Deferred | 13.113 ms | 16.593 ms | 0.292 ms | 328 / 766 |

### Timing baselines

[Baseline data](Results/StudioMeasurements.json) retains the 1.1.0 study of 28 runs across 14 layouts and the separate 1.5.0 opacity drag samples. Run `node Tools/report.mjs` to check the stored measurements. See [benchmark reproduction](Checks.md#reproduce-the-release-benchmark) for the workloads.
