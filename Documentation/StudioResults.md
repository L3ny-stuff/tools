# Leny UI DevKit 1.9.0 · Studio results

[Current run](Results/StudioRendering.json) · [Feature audit](FeatureAudit.md) · [Repeat the checks](Checks.md)

## Renderer overrides, keyframes and capture scale

Ran the shared library on a Studio Play client. The full StudioBenchmark call used three tabs, two pages per tab, twelve rows, two samples, deferred building, the left Sidebar and 64 list records. Additional tests covered generated source with a single selected design per family. These timings describe this run only.

| Check | Observed result |
| --- | --- |
| Interaction | 44 cases and 84 actions with no recorded failures on the full and generated libraries. Mouse and simulated touch exercised both the badge and keyframe editor. |
| Profiles | 66 component examples and 28 comparison scripts reopened from disposable stores. The main example restored all 2,075 saved values across 47 pages, including the deferred views. The gallery and showcase also reopened. |
| Design coverage | 332 variants, 1,100 color picker combinations, 174 graph and docking checks and 189 geometry cases. All geometry cases aligned within one pixel. |
| Window movement | 20 layouts, 20 presets and 160 simulated phone and tablet drag and resize cases. Additional control tests used virtual touch and synthetic viewport bounds. No physical-device claim is made. |
| Color playback | Shared clock, pause, silent paint, teardown, invalid values, deferred restoration and a temporary picker passed. A thousand direct samples took about 0.15 ms in the full build. The scripted sample excludes rendering. |
| Main example performance | For 21 observations, median search took 1,479 µs, navigation 903 µs and an accent change 177 µs. The full raw results include the tail timings. |

### Comparison across resolutions

All 31 synthetic comparison checks passed. The same 562 × 562 reference and 479 × 478 resampled Studio crop were also measured with a channel tolerance of 10. The nearest method flagged 20,098 of 315,844 reference pixels, adaptive interpolation flagged 21,455, and the 479 × 478 shared grid flagged 14,951 of 228,962 pixels. Mean maximum channel errors were 5.56, 5.41 and 4.98 respectively. The shared grid avoids enlarging the smaller capture. All three measurements exceed the 2% example gate, so this pair remains a known visual mismatch. The JPEG capture, fonts and thin edges affect it. Keep the geometry checks and native-size inspection separate.

## Example and comparison checks

The [1.9.0 sweep](Results/StudioRendering.json) saved each sample, changed its values and reopened it in a fresh window. The [per-control audit](FeatureAudit.md#per-example-results) measures individual exports separately.

| Group | Scripts | Pages | Saved entries | Changed values |
| --- | ---: | ---: | ---: | ---: |
| Component examples | 66 | 166 | 144 | 144 |
| Comparison scripts | 28 | 338 | 5,172 | 5,172 |
| Main example, gallery and showcase | 3 | 80 | 4,154 | 4,154 |
| Total | 97 | 584 | 9,470 | 9,470 |

## Performance and recycling

The 1.9.0 run measured the synchronous cost of [layout and theme switching](Checks.md#layout-and-theme-switching). Each value below is the mean time per call within one batch. The two workloads use different windows. Neither includes the time to render the next frame.

| Workload | Batch 1 (µs) | Batch 2 (µs) |
| --- | ---: | ---: |
| Full preset on two short pages | 2,790 | 2,759 |
| Layout only on the interactive window | 1,624 | 1,653 |

The first round trip from General to Section layout and back after accent edits took 2,406 µs. This single observation measures a return after color edits. Full preset return times and frame intervals were not recorded. The second and third tours each ended with 49,209 descendants.

The editing benchmark warms up each operation three times and measures 50 calls. The 1.9.0 means were 15.90 µs to reorder a section, 108.08 µs to move and redraw a graph point, 0.26 µs to sample a curve and 38.98 µs to append a pair of chart samples. The editor profile occupied 3,116 bytes.

## Direct and deferred creation

[StudioConstruction](../Tools/StudioConstruction.luau) ran six pairs with 24 sliders in 1.9.0. Deferred creation moved most of the second page's cost to its first visit. Both windows ended with 768 descendants. Times are medians in milliseconds.

| Creation | Initial descendants | Mount | First visit | Revisit |
| --- | ---: | ---: | ---: | ---: |
| Direct | 768 | 14.733 | 1.003 | 0.859 |
| Deferred | 330 | 6.113 | 10.393 | 0.838 |

## Generated library

The generated 1.9.0 project with one design per family passed 44 input cases, 84 actions and 174 editing checks. The run also exercised the custom renderer, animated color playback and profile restoration. See the `generated` records in the [current run](Results/StudioRendering.json).

## Earlier measurements

[Performance baseline](Results/StudioPerformance.json) · [Earlier source checks](Results/StudioSourceChecks.json)

## Theme editing, search and profiles in 1.8.3

[Repeat the timing and regression checks](Checks.md#performance-and-recycling)

A local Studio Play client ran the same main example in the order 1.8.2, 1.8.3, 1.8.3, 1.8.2. Each pass used a fresh window, an isolated memory store, a 2255 × 1114 viewport and a tour of all tabs before the repeated measurements. Each table entry shows the two run medians for 21 synchronous calls after two warm-ups. Smaller numbers are faster.

| Workload | 1.8.2 (ms) | 1.8.3 (ms) |
| --- | ---: | ---: |
| Change the primary color on General | 12.16, 12.28 | 0.16, 0.19 |
| Find controls by alternating Slider and Theme | 5.24, 4.39 | 1.40, 1.47 |
| Load an already applied profile | 15.24, 14.86 | 9.56, 8.84 |
| Save a profile | 1.09, 1.15 | 1.13, 1.08 |
| Switch between General and Section layout | 0.92, 0.91 | 1.03, 0.96 |

The gain depends on the number of hidden controls and unchanged values. Hidden pages apply pending colors when selected. The first trip to Section layout and back after a color edit took 2.24–2.56 ms on 1.8.3 and 1.91–2.26 ms on 1.8.2. Opening the example took 134–179 ms on 1.8.3 and 130–132 ms on 1.8.2. Two runs per version are insufficient to attribute a startup difference to this change. The measurements exclude rendering time and network or disk I/O. No physical mobile device was tested.

The final run passed 42 virtual input cases (74 actions), 189 geometry cases, all seven hide and show styles and the 332-design restoration check. The main example restored 2,073 values across 46 pages. Its last two performance tours both ended with 49,118 descendants. The new regression checks verified changes to offscreen colors and bindings, search after a rename, independent result records, five profile callbacks for both changed and unchanged selections, grid paging and bar chart updates.

## Visibility performance in 1.8.2

[Matched runs and regression results](Results/StudioVisibility.json) · [Repeat the test](Checks.md#hide-and-show-timing)

Measured in a local desktop Studio Play client with a 2255 × 1114 viewport, a disposable main example and an isolated profile store. The paired runs used three hide and show cycles per style. Time in `setVisible` includes synchronous Luau and engine calls. Frame intervals use the client PreRender event and include two trailing frames. The values are specific to this session.

| Page and animation | Median call, 1.8.1 → 1.8.2 | p95 frame interval, 1.8.1 → 1.8.2 |
| --- | ---: | ---: |
| Fresh General, Zoom | 11.04 → 1.20 ms | 33.74 → 18.71 ms |
| General after 46 pages, Zoom | 73.03 → 2.07 ms | 297.93 → 18.42 ms |
| General after 46 pages, Fade | 63.51 → 2.15 ms | 92.35 → 17.90 ms |
| General after 46 pages, Slide right | 67.80 → 1.06 ms | 107.14 → 17.65 ms |
| Ease motion page, Zoom | 29.15 → 3.25 ms | 96.43 → 20.90 ms |

General moved 814 descendants after the tour, down from 48,913. The Ease page moved 1,856, down from 20,400. Inactive controls remain available in a hidden container. These counts measure work on the moving window and do not estimate memory savings. The second and third performance tours both ended with 49,179 descendants in the entire screen.

The seven styles passed reversals, style changes and reduced motion. Separate checks covered 60 rapid toggles, floating cards, detached tabs, resizing, filtering, destroying during Zoom and 433 scrolling and recycling assertions. The sample sweep restored 2,073 values across 46 pages. The design, regression, variants, persistence, settings, editing, search, filtering, tabs, window drag and geometry suites passed. The geometry suite checked 189 cases. The classic benchmark restored 332 designs. All 42 virtual input cases passed over 74 actions. No physical phone or tablet was measured.

## Classic release

[1.8.1 baseline measurements](Results/StudioSourceChecks.json)

The 1.8.1 desktop Play client used temporary modules and isolated profile stores. Its viewport measured 975 × 623 pixels. The full release benchmark and main example checks ran in Studio. Separate suites, unchanged component and comparison results, generated-library tests and visual comparisons from 1.8.0 remain identified as baseline evidence. The integrated benchmark used three tabs, three pages, twelve rows per page, three timing samples, deferred creation, a left dock, 100% scale, the Sidebar layout and 120 records. Timing includes synchronous Luau work unless specified.

| Test | Observed |
| --- | --- |
| Registered numeric designs | 332 restored |
| Virtual input | 42 cases passed, 74 actions, zero recorded case failures |
| Advanced editing | 174 assertions across 20 layouts |
| Layout and preset movement handlers | 20 layouts and 20 registered presets |
| Visual geometry (1.8.0 baseline) | 189 cases aligned, 5,670 sections, 42,336 rows, maximum edge error 0.105 px |
| Color picker | 1,100 editor, menu and order combinations plus 33 small openings |
| Subtab holders | 24 designs, 396 indicator checks |
| Persistence | Fresh-window and deferred restore, rejected writes, export modes, autosave and import size checks |

The input suite sent virtual mouse and keyboard events to mounted controls. It also sent touch input to drag a slider, tap a toggle, move sections, drag and resize the window and edit a graph. Separate handler checks covered 160 simulated mobile layout cases. This run did not test physical phones, on-screen keyboards or published DataStore access. [Earlier simulator results](Results/StudioMobileChecks.json) are retained as historical evidence for device-specific behavior.

### Main example regression in 1.8.1

The full benchmark passed at 975 × 623. A detached rail covered the center of one header. Input over the rail was rejected and dropping on the exposed header worked. All 60 inline drops and 40 customization drops passed. The additional main example performance and profile tests ran separately with the same adapter contract.

The second and third visits to every page each finished with 49,147 UI descendants. Moving a section on a motion page, unloading the page, saving, exporting, importing and reopening in a fresh window preserved the placement. The profile checks also restored card order, floating position, locks, speed, range, point coordinates, easing and chart cursor. Reset cleared saved positions. Chart samples and undo history stayed temporary.

## Reference frame comparison

The [1.8.0 comparison baseline](Results/StudioSourceChecks.json) retains the original same-size checks. See the [current comparison](#comparison-across-resolutions) for the resampled captures.

An identical Studio capture produced zero changed pixels out of 1,914,240. A diagnostic recording-to-Studio comparison used different source resolutions and explicitly normalized the crop. It masked a differently scrolled column and flagged 13,365 of 58,403 compared pixels above a threshold of 14. The full crop and both named regions failed the strict comparison as expected for the different frames. This tests discrepancy detection. It is not a claim of visual parity. Review the crop and mask conventions in [visual verification](VisualFidelity.md).

For a controlled test in Studio, the reference showed a three-point curve beside a two-series line chart. Moving the middle point from (0.45, 90) to (0.68, 38) changed 2,849 of 39,690 graph pixels above a channel tolerance of 12. The adjacent chart stayed unchanged across 40,572 pixels. Undo returned the full 170,128-pixel crop to zero differences above tolerance. The raw report records the crop, regions and bounds. No masks or resizing were used for this test.

## Reproduce

Use the [Studio input instructions](Checks.md#automated-control-input) and [build verification](Checks.md). Run `node Tools/report.mjs` to check the raw data against today's source, examples, constructors and published counts. Run `node Tools/verify.mjs` to check the generator, links, models and comparison utility.
