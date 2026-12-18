# Leny UI DevKit 1.8.0 · Studio results

[Raw measurements](Results/StudioSourceChecks.json) · [Feature audit](FeatureAudit.md) · [Run the checks](Checks.md)

## Classic release

Desktop Play client in a local Roblox Studio place. Tests used temporary client modules and disposable stores. The test host supplied 2,255 × 1,172 viewport pixels at full size. The integrated benchmark used three tabs, three pages, twelve rows per page, three timing samples, deferred creation, a left dock, 100% scale, the Sidebar layout and 120 records. Timing includes synchronous Luau work unless specified.

| Test | Observed |
| --- | --- |
| Registered numeric designs | 332 restored |
| Virtual input | 42 cases passed, 74 actions, zero recorded case failures |
| Advanced editing | 174 assertions across 20 layouts |
| Layout and preset movement handlers | 20 layouts and 20 registered presets |
| Visual geometry | 189 cases aligned, 5,670 sections, 42,336 rows, maximum edge error 0.105 px |
| Color picker | 1,100 editor, menu and order combinations plus 33 small openings |
| Subtab holders | 24 designs, 396 indicator checks |
| Persistence | Fresh-window and deferred restore, rejected writes, export modes, autosave and import size checks |

The input suite sent virtual mouse and keyboard events to mounted controls. It also sent touch input to drag a slider, tap a toggle, move sections, drag and resize the window and edit a graph. Separate handler checks covered 160 simulated mobile layout cases. This run did not test physical phones, on-screen keyboards or published DataStore access. [Earlier simulator results](Results/StudioMobileChecks.json) are retained as historical evidence for device-specific behavior.

## Performance and recycling

The editing benchmark warms each operation three times, then measures the mean time across 50 calls. These figures describe one local client and exclude presentation latency.

| Operation | Mean in microseconds |
| --- | ---: |
| Reorder a section | 10.19 |
| Move and redraw a graph point | 108.98 |
| Sample an eased curve | 0.27 |
| Append a pair of live samples | 45.16 |

The chart's instance count stayed constant across a further 50 appends at capacity. The editor profile occupied 3125 bytes. In the main example, a fresh consumer restored 2,065 saved entries, including 1,823 deferred entries. The sweep covered 45 pages. The full benchmark also exercised recycled search rows, dropdowns and picker reopens.

## Example and comparison checks

All 65 direct examples, 28 comparison scripts and three complete interfaces passed the separate sample sweep. It checked 9,458 saved entries and 9,458 changed values across 581 page visits in the initial pass. The direct profile audit independently exports and imports each example. Display controls remain temporary. The interactive sweep and the numeric design catalog are different tests. Event injection exercises representative controls in each family.

## Direct and deferred creation

Six paired builds used 24 sliders. Direct creation started with 766 descendants. Deferred creation started with 328. Both finished at 766. Median mount times were 18.25 ms direct and 7.90 ms deferred. The deferred version paid for the remaining controls on first visit. For other page sizes compare the raw mount, open and revisit samples separately.

## Generated library

A desktop build with Settings, themes, Profiles, Components and single control designs passed the same 42 input cases, 74 pointer actions and 174 editing checks in Studio. The packaged project passed the source and model checks. The generated copy of the comparison utility also passed its 12 tests.

## Reference frame comparison

The comparator passed 12 automated checks, including detection of a small changed region, masks, invalid rectangles and corrupt input. An identical Studio capture produced zero changed pixels out of 1,914,240. A diagnostic recording-to-Studio comparison used different source resolutions and explicitly normalized the crop. It masked a differently scrolled column and flagged 13,365 of 58,403 compared pixels above a threshold of 14. The full crop and both named regions failed the strict comparison as expected for the different frames. This tests discrepancy detection. It is not a claim of visual parity. Review the crop and mask conventions in [visual verification](VisualFidelity.md).

For a controlled test in Studio, the reference showed a three-point curve beside a two-series line chart. Moving the middle point from (0.45, 90) to (0.68, 38) changed 2,849 of 39,690 graph pixels above a channel tolerance of 12. The adjacent chart stayed unchanged across 40,572 pixels. Undo returned the full 170,128-pixel crop to zero differences above tolerance. The raw report records the crop, regions and bounds. No masks or resizing were used for this test.

## Reproduce

Use the [Studio input instructions](Checks.md#automated-control-input) and [build verification](Checks.md). Run `node Tools/report.mjs` to check the raw data against today's source, examples, constructors and published counts. Run `node Tools/verify.mjs` to check the generator, links, models and comparison utility.
