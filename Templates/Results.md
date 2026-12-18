# __NAME__ release report

**Status** · Unverified. Replace this template with observations from the release build.

**Component review** __REVIEW_SCOPE__

**Theme presets** __THEMES_SCOPE__

**Settings tab** __SETTINGS_SCOPE__

**Profiles tab** __PROFILES_SCOPE__

**Mobile scope** __MOBILE_SCOPE__

Record the user's decision and any restrictions. If mobile is excluded or pending, mark both mobile sections accordingly. Never count a skipped test as a pass.

## Mobile design decisions

Record supported devices and orientations, what the reference shows, inferred adaptations and the actual project screens tested. Include safe areas, touch alternatives, keyboard behavior, cross-device profile loading and any unsupported workflows. Separate physical hardware, Studio simulation and automated checks.

Record the build identifier, Studio mode, device, viewport, scale, input methods and storage provider. Use **Pass**, **Fail** or **Unverified** for each applicable check. Explain any omissions.

## Roblox documentation review

| Creator Hub URL and member | Design decision | Expected behavior | Studio observation and test conditions | Gaps or retest |
| --- | --- | --- | --- | --- |
| Pending | | | | |

## Reference comparison

Use the comparison that fits the brief. For inspiration, check only the requested design cues. For a close recreation, list the source, time range reviewed and exclusions, then compare each relevant state. Include screenshots when available.

| Frame or time | State or interaction | Reference measurement | Studio observation | Difference and retest |
| --- | --- | --- | --- | --- |
| Pending | | | | |

### Original design research

For a project without a supplied reference, record how the design was selected before implementation. Skip irrelevant fields when the user supplied a design or declined research.

- **Dribbble searches** — Record the dashboard and admin panel queries, other searches and candidate shots reviewed.
- **Primary visual reference** — Link directly to the chosen shot. Note what was visible, why it fit the brief, and which layout and control details you applied.
- **Supporting sources** — Link additional examples and distinguish observed states from inferred ones. Record inaccessible visuals and any fallback.
- **Studio comparison** — Compare the selected shot with the finished UI. Record intentional differences, mismatches, fixes and retests.

| Source link or local example | Observed pattern | Decision and rationale | Studio observation | Revision and retest |
| --- | --- | --- | --- | --- |
| Pending | | | | |

### Element comparison

Record every distinct element and observed state. Group repeated instances that share the same design. Include each open overlay and nested interaction. Report any remaining differences, inferred details and unverified states.

| Element and state | Source frame | Renderer reused, adapted or built from scratch | Studio capture and differences | Fix and retest |
| --- | --- | --- | --- | --- |

### UI backgrounds and open controls

List only layouts shown in the reference or requested by the user. Ignore external backdrops. Keep the Roblox world visible unless a full-screen backdrop was requested. Record a row per applicable surface and state.

| Layout and state | Timestamp or source | Studio dimensions and observation | Difference, fix and retest |
| --- | --- | --- | --- |
| Window, page and section backgrounds | | | |
| Tab endpoints, divider joins and selected seam | | | |
| Label baselines, icons, sections, gutters and control centers | | | |
| Overlay anchors, long text and fractional scale | | | |
| Closed dropdown and open list | | | |
| Color picker and nested editor | | | |

## Design and spacing review

| Page and state | Viewport and scale | Expected gap or alignment | Studio measurement or capture | Correction and retest |
| --- | --- | --- | --- | --- |
| Toolbar and first section | | | | |
| Icon gaps, dropdown font and alignment | | | | |
| Tab and subtab holders | | | | |
| Cards, columns, controls and separators | | | | |
| Open menus, long labels and last scrolled row | | | | |

## Element coverage

| Required control or state | Visible, partial or unseen | Leny component or custom module | Inferred details and validation |
| --- | --- | --- | --- |
| | | | |

## Animation comparison

Follow the [motion review](Motion.md). Record one row per interaction and direction, including inferred transitions for missing states.

| Element and trigger | Reference times and easing | Studio result | Observed, Leny default, adapted or custom | Interrupt and reduced motion |
| --- | --- | --- | --- | --- |
| | | | | |

## Visual consistency review

Record the selected geometry, title treatment and type scale. Note the reference frame or brief, the Studio viewport and differences after adjustment. Include observations on focus contrast, disabled state, scroll-edge clipping, open menus and restored effect settings where relevant.

## Feature changes

Record the public call, standalone example result and alignment of nearby elements for each new feature. Add a row to both tables for every new or changed feature. Link the actual scripts, documentation, raw samples and regression assertions. Mark missing tests as unverified.

| Feature | Settings review and default | Runnable example and index | Documentation updated | Saved and temporary fields | Save, load, compatibility and exclusion results |
| --- | --- | --- | --- | --- | --- |
| Pending | | | | | |

### Optimization results

Describe the measured bottleneck and the change made, or why the original implementation was retained. Include sample counts, units and any remaining tradeoffs.

| Feature and workload | Before and after median / p95 | Instances before and after | Behavior and regression results | Output, reproduction, fix and retest |
| --- | --- | --- | --- | --- |
| Pending | | | | |

## Window dragging by layout

Add a row for each layout actually delivered. Record automated and pointer checks separately. Include the measured change in window position, release behavior, active controls, saved position and retest. Mark unsupported or untested devices explicitly.

| Group and layout name | Header and scale | Automated result | Mouse or touch and target | Expected / actual movement | Control conflicts and restore | Fix and retest |
| --- | --- | --- | --- | --- | --- | --- |
| | | Unverified | Unverified | | | |

## Mobile movement and sizing

Use one row per layout, device and orientation. Include a phone and tablet in both orientations. Keep physical tests separate from simulator results. Check a second contact, release, interrupted touches, minimum bounds, UI scale, rotation and reload. Mark any missing check as unverified.

| Layout | Device and orientation | Safe area and scale | Handler result | Touch source and target | Position change | Size change and anchor | Release, limits and restore | Retest |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| | | | Unverified | Unverified | | | | |

## Mobile controls

| Device and orientation | Checkbox and toggle | Slider and both handles | Dropdown and picker | Text focus and entry method | Button count and list swipe | Window stationary and profile restored |
| --- | --- | --- | --- | --- | --- | --- |
| | Unverified | Unverified | Unverified | Unverified | Unverified | Unverified |

## Functional results

| Check | Status | Observed result, fix and retest |
| --- | --- | --- |
| Source index, standalone module, demo, main example and ZIP | Unverified | |
| Input, keyboard focus, overlays, page changes and scrolling | Unverified | |
| Resizing, small viewports, motion and repeated use | Unverified | |
| All saved families, nondefault values and excluded state | Unverified | |
| Save, overwrite, load, export, import, fresh-window autoload and delete | Unverified | |
| Malformed data and failed writes | Unverified | |
| Output, cleanup and remount | Unverified | |

## Performance

Use the [Studio runner](StudioCheck.luau). Link the raw measurements and specify the warm-up and number of samples. Report synchronous call timings separately from completed animation or frame latency.

| Workload | Controls and instances | Mount ms | Navigation median and p95 ms | Save median and p95 ms | Load median and p95 ms |
| --- | --- | --- | --- | --- | --- |
| Typical | | | | | |
| Dense | | | | | |

### Layout and theme switching

Use the [switching check](README.md#layout-and-theme-switching). Record fresh and fully visited windows separately. Include the device, viewport and scale. Mark unsupported cases and missing measurements explicitly.

| Change and workload | Samples | Switch median / p95 ms | First return median / p95 ms | Frame interval median / p95 ms | Final style, state and callbacks |
| --- | --- | --- | --- | --- | --- |
| | | | | | |

### Window visibility

Use the [hide and show test](README.md#hide-and-show-timing). Record one row per supported style and workload. Include a fresh page, the same page after a full tour and the busiest page. Note the viewport, scale, motion settings and untested cases. Record any clipping, stale input, scroll or profile regressions.

| Page and style | Cycles | Moving descendants before → after | Call median / p95 ms before → after | Frame median / p95 ms before → after | Reversal and cleanup |
| --- | --- | --- | --- | --- | --- |
| | | | | | |

## Bug and error review

List the Studio Output interval checked, client and server warnings, unexpected callbacks, original reproduction and the final retest. Include newly discovered edge cases. Track each failure until resolved or reported.

| Feature and input | Expected and actual | Cause and fix | Regression test and final status |
| --- | --- | --- | --- |
| | | | |

## Delivery review

- Identify the packaged build, real workload, dense workload and repeated-use measurements. Flag missing project-specific benchmarks.
- Record which requirements, features, reference states, supported devices and examples were tested.
- List what remains unverified, out of scope or failing. Include the impact and the next reproduction step.

## Remaining differences and limitations

Record any substitutions, assumptions, warnings, regressions, unavailable providers and untested devices. Identify the final package checked.

## Reference comparisons

Record state, timestamp, Studio capture, scale, crops, masks, thresholds, measured pixel changes, manual findings, revisions and remaining deviations. Attach both review outputs. For missing frames record the unverified state and reason.

## Automated controls

List the cases tested with real pointer, keyboard and simulated touch input. Record failures, corrected behavior, fresh-window restores and any omissions. Separate display checks from interaction checks.

## Rendering and motion

Record the overridden hooks, controller behavior, edited keyframe sequence, activation, cancel and reset behavior, callback and cleanup counts, profile reload, timing and any input failures. For scaled captures, record the source and capture dimensions, viewport mappings, sampling mode, comparison grid and mean channel error as well as the percentage of changed pixels.
