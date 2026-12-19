# Reference fidelity and visual verification

The first version may not match every detail. Ask for a timestamp, annotated screenshot or extra reference when an important state is ambiguous. Record what to keep unchanged before revising it.

## 1. Record the reference

Review the entire recording. Save timestamps for idle, hover, pressed, disabled, focus, scrolling, open and closed popups, nested menus, resizing and interrupted motion. Record the intended viewport, scale, theme, pointer location and selected state. Describe what was inferred. Check the full surfaces of dropdowns and pickers, including every expanded page. Build a new component when the nearest existing design cannot reproduce the reference.

Measure the outer frame, title area, tab spacing, baseline positions, section margins, row pitch, control geometry, color swatches, border widths, gradients and shadows. Use the same units throughout. Note any uncertain measurements caused by compression or scaling.

## 2. Capture the same state

In Studio, set the same viewport and UI scale. Allow fonts, layouts and tweens to settle. Open the same popup and scroll to the same item. Capture the client with screen_capture. Keep the game world visible and exclude it from the comparison. Record Studio viewport pixels and image dimensions separately. A capture provider may resample the image.

Export both images as 8-bit non-interlaced RGB or RGBA PNG. The comparison uses only Node.js 18 or later. In the DevKit, run these commands from Tools. In a generated library, run them from Tests.

```sh
node compare.test.mjs
node compare.mjs reference.png studio.png ReferenceSpec.json review
```

Make a copy of ReferenceSpec.json for each state. Without crop coordinates the entire images must have matching dimensions. A sample for a 406 × 454 menu follows.

```json
{
  "reference": [757, 269, 406, 454],
  "actual": [780, 258, 406, 454],
  "resize": false,
  "tolerance": 10,
  "maxChanged": 0.02,
  "ignore": [[300, 4, 56, 15]],
  "regions": [
    {"name": "Tab rail", "box": [7, 27, 392, 18], "maxChanged": 0.01},
    {"name": "Checkbox", "box": [18, 71, 16, 16], "tolerance": 6}
  ]
}
```

Each rectangle is [left, top, width, height] in image pixels. The two outer rectangles use their respective full frames. Regions and masks use the cropped reference origin. Only mask genuinely variable details such as clocks, character imagery or cursors. Document each exclusion. Never hide a visual mismatch by masking it.

## 3. Inspect and correct

The command writes diff.png and report.json. Pink pixels exceeded the global or a regional tolerance. Masked pixels are transparent in the diff. Each unmasked pixel is counted once per applicable region if the largest absolute channel difference, including alpha, exceeds its tolerance. The report gives changed fractions, mean maximum channel error and inclusive error bounds. A region with no comparable pixels is invalid. All regions and the full crop must pass. A mismatch returns exit code 1.

A strict gate compares equal dimensions. Only enable resize for a separate diagnostic comparison when the source has been resampled. The tool uses nearest-neighbor mapping and reports resized=true. Report actual size differences separately. Define per-region limits before testing. Match same-build controls tightly and use judgment for antialiased fonts and compressed video.

Review each cluster in the difference image. Check repeated offsets against padding, clipping, stroke placement, scale and anchor points. Recheck text size, wrapping, shape and rhythm at native size. Correct the source, rebuild, repeat identical actions, recapture and compare. Preserve the original pair and the corrected pair.

Use separate captures at onset, midpoint and completion to inspect motion. Time the changes from the recording. Static pixel differences do not prove easing, animation timing, interaction quality or semantic accuracy. Supplement comparisons with pointer and keyboard tests. Compare unrelated states separately. A large difference with a different scroll position is not a design verdict.

## 4. Record the result

Write the frame IDs, crops, masks, thresholds, measured results, manual findings, changes and remaining limitations in the release report. Distinguish reviewed states from unobserved or inferred ones. For a project with no supplied reference, approve a baseline capture after manual review and use it for future regression checks. If comparable frames are unavailable, explicitly mark visual comparison unverified. Do not fabricate similarity scores.

## Viewport coordinates and unequal resolutions

Use a lossless capture when available. A Studio screenshot may have fewer pixels than the viewport reported by the client. Add the applicable GUI inset to the measured origin once. Set `referenceViewport` or `actualViewport` to the full coordinate space used for the corresponding crop. The comparator converts both edges to capture pixels before sampling.

```json
{
  "reference": [578, 188, 562, 562],
  "referenceViewport": [1920, 1080],
  "actual": [745, 228, 562, 562],
  "actualViewport": [2255, 1172],
  "resize": true,
  "grid": "shared",
  "resample": "adaptive",
  "maxAspectError": 0.01,
  "tolerance": 10,
  "maxChanged": 0.02
}
```

- With `resize` omitted, different crop dimensions are rejected. With `resize: true`, the default reference grid keeps the reference resolution. The shared grid uses the smaller width and height to avoid inventing missing pixels. Define masks and regions in reference crop pixels. Their reported boxes and error bounds use the comparison grid.
- Adaptive sampling uses area coverage when reducing and linear interpolation at pixel centers when enlarging. Use `linear` for bilinear only, or `nearest` to reproduce earlier measurements. Set `maxAspectError` to limit the relative aspect ratio error. A mismatched aspect ratio may indicate an incorrect crop.
- Keep separate output folders for every run. Inspect normalized.png and, for unequal shared grids, reference-grid.png beside diff.png. The report records capture, source and grid dimensions, sample mode, per-region error and pass status. A smaller grid can hide tiny shifts. Verify baselines and single-pixel seams at native resolution separately. Compression artifacts remain measurable after converting JPEG to PNG.

## Measure text at native resolution

Crop the same single-line label from a reference PNG and a matching Studio PNG. Keep the same origin and dimensions with a clear border around the glyphs. Use a flat background. A border, gradient, shadow or icon in the crop will bias the measurement. Keep the letter sequence identical.

```sh
node typography.mjs reference-label.png studio-label.png 36
```

Run this in the folder containing the tool. The optional threshold is the minimum channel difference from the upper-left background pixel. The report gives ink bounds, blank column runs, pixel coverage and four signed edge offsets. A crop touching an edge, a drift above one pixel or an ink density difference above 0.06 needs review. These statistics cannot identify a font. Inspect the letter shapes and baseline alongside the measurements. For scale-dependent UI record both the viewport and the capture grid. Compare the same crop again after repositioning the panel.

## Trace an animation

In Studio Play call `require(StudioFidelity)(libraryModule)` on a disposable client copy. The returned table includes requested and effective scales, font samples, edge errors, label fit checks and a `frames` array for one tab change. Export the result with `HttpService:JSONEncode`. For a different animation, sample the same property in both sources. Use one file per channel, such as panel width, highlight position, title offset or opacity.

```json
{"tolerance":0.06,"timingMs":34,"maxGapMs":50,"settleTolerance":0.01,
 "frames":[{"ms":0,"value":0},{"ms":33,"value":0.6},{"ms":66,"value":1},{"ms":99,"value":1}]}
```

```sh
node motion.mjs reference.json candidate.json report.json
node motion.test.mjs
```

Use the input event as time zero. Include paused frames after the motion settles. Derive video times from timestamps or actual frame cadence. Normalize positions to the same start and end only if comparing progress. Preserve overshoot. Compare raw pixels separately to detect a wrong travel distance. The tool interpolates both traces at the union of their timestamps and reports the worst frame, settling-time difference and largest capture gap. It returns a failing status on excessive error, incomplete coverage or sparse sampling. Choose thresholds before comparing and document changes for lower frame rates. Inspect the reported frame in the recording. A trace alone cannot verify colors, corners or text.
