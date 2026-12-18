# Leny UI DevKit 1.8.1 · Studio results

[Raw measurements](Results/StudioSourceChecks.json) · [Feature audit](FeatureAudit.md) · [Run the checks](Checks.md)

## Classic release

Desktop Play client in a local Roblox Studio place. Tests used temporary client modules and disposable stores. The 1.8.1 Play client measured 975 × 623 pixels. The full release benchmark and main example checks ran in Studio. Separate suites, unchanged component and comparison results, generated-library tests and visual comparisons from 1.8.0 remain identified as baseline evidence. The integrated benchmark used three tabs, three pages, twelve rows per page, three timing samples, deferred creation, a left dock, 100% scale, the Sidebar layout and 120 records. Timing includes synchronous Luau work unless specified.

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

## Performance and recycling

The editing benchmark warms each operation three times, then measures the mean time across 50 calls. These figures describe one local client and exclude presentation latency.

| Operation | Mean in microseconds |
| --- | ---: |
| Reorder a section | 10.34 |
| Move and redraw a graph point | 112.95 |
| Sample an eased curve | 0.27 |
| Append a pair of live samples | 37.37 |

The chart's instance count stayed constant across a further 50 appends at capacity. The editor profile occupied 3,095 bytes. The main example sweep covered 46 pages. A fresh window restored 2,073 saved entries, including 1,831 deferred entries. The full benchmark also exercised recycled search rows, dropdowns and picker reopens.

## Main example regression

The full benchmark passed at 975 × 623. A detached rail covered the center of one header. Input over the rail was rejected and dropping on the exposed header worked. All 60 inline drops and 40 customization drops passed. The additional main example performance and profile tests ran separately with the same adapter contract.

The second and third visits to every page each finished with 49,147 UI descendants. Moving a section on a motion page, unloading the page, saving, exporting, importing and reopening in a fresh window preserved the placement. The profile checks also restored card order, floating position, locks, speed, range, point coordinates, easing and chart cursor. Reset cleared saved positions. Chart samples and undo history stayed temporary.

## Example and comparison checks

The refreshed main example and the retained 1.8.0 results for the other two interfaces, 65 direct examples and 28 comparisons cover 9,466 saved entries and 9,466 changed values across 582 page visits. The direct profile audit independently exports and imports each example. Display controls remain temporary. The interactive sweep and the numeric design catalog are different tests. Event injection exercises representative controls in each family.

## Direct and deferred creation

Baseline from 1.8.0.

Six paired builds used 24 sliders. Direct creation started with 766 descendants. Deferred creation started with 328. Both finished at 766. Median mount times were 18.25 ms direct and 7.90 ms deferred. The deferred version paid for the remaining controls on first visit. For other page sizes compare the raw mount, open and revisit samples separately.

## Generated library

Studio baseline from 1.8.0.

A desktop build with Settings, themes, Profiles, Components and single control designs passed the same 42 input cases, 74 pointer actions and 174 editing checks in Studio. The packaged project passed the source and model checks. The generated copy of the comparison utility also passed its 12 tests.

## Reference frame comparison

Studio frame comparisons from 1.8.0.

The comparator passed 12 automated checks, including detection of a small changed region, masks, invalid rectangles and corrupt input. An identical Studio capture produced zero changed pixels out of 1,914,240. A diagnostic recording-to-Studio comparison used different source resolutions and explicitly normalized the crop. It masked a differently scrolled column and flagged 13,365 of 58,403 compared pixels above a threshold of 14. The full crop and both named regions failed the strict comparison as expected for the different frames. This tests discrepancy detection. It is not a claim of visual parity. Review the crop and mask conventions in [visual verification](VisualFidelity.md).

For a controlled test in Studio, the reference showed a three-point curve beside a two-series line chart. Moving the middle point from (0.45, 90) to (0.68, 38) changed 2,849 of 39,690 graph pixels above a channel tolerance of 12. The adjacent chart stayed unchanged across 40,572 pixels. Undo returned the full 170,128-pixel crop to zero differences above tolerance. The raw report records the crop, regions and bounds. No masks or resizing were used for this test.

## Reproduce

Use the [Studio input instructions](Checks.md#automated-control-input) and [build verification](Checks.md). Run `node Tools/report.mjs` to check the raw data against today's source, examples, constructors and published counts. Run `node Tools/verify.mjs` to check the generator, links, models and comparison utility.
