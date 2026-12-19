# Review animation in a UI reference

Use the requested interval and original reference scale. Build a list of the interactions the library will ship. Review motion before selecting animation defaults and again after implementation.

Take time to review the complete requested video. A quick scan or a few keyframes cannot establish fidelity. Start with a timeline of every screen, layout, popup and transition, then revisit each interaction at higher temporal resolution. Recheck the beginning and end, cursor paths, intermediate and settled positions, repeated actions and reverse transitions. Compare actual measurements and normal-speed playback before declaring a match. State any gaps in the footage or review.

### Review navigation as a group

**Horizontal groups adapt to available space.** With `autoExpandGroups` enabled, show the individual pages of every group when the complete row fits. Measure their labels at the current font and scale. Account for icons, the dot and its gap, button padding, gaps and the grip. When space runs out, show the group menus again. Test both custom groups and Settings → Appearance. Preserve the selected page, close obsolete menus and recheck after resizing or changing fonts. Keep vertical groups collapsible and respect an explicit Dropdown style.

- Anchor selection marks to rendered text. Keep a leading dot beside the label or icon and reserve its space on inactive rows. Compare a plain tab with a dropdown at several widths and scales. Change fonts, switch quickly and reload the profile. Verify that one mark remains visible and the text stays in place.
- Keep each icon with its label. Center the pair within the button. Set the icon gap separately from the gap between buttons and the holder padding. Check short and long names, text-only items, selected states, chevrons and stretched rows after changing the font or scale.
- Use the same font family, weight, size and baseline for a plain subtab and a dropdown trigger at the same level. Compare **General** and **Appearance** after rendering. Reserve width for the arrow. Keep the smaller category style for static headings.
- Match motion from a supplied reference. For missing transitions, start with **Adaptive**. Use **Glide** along a horizontal strip and **Lift** for a vertical list. Keep navigation stationary. Use Fade when it suits the design. Test forward, backward and interrupted transitions, reduced motion and profile restore.
- Offer a dock lock when placement is configurable. Verify both grips disappear, both placement controls are disabled and switching pages, dragging the window and resizing still work. Restore the saved placement and lock together. Respect author-pinned layouts.

## Inspect the recording

1. Watch the full interval at normal speed, including the beginning and end. Mark every change of state and the time of each action. Look for repeat visits, slow and fast input, keyboard navigation and nested windows. Check later examples of the same control.
2. Revisit each transition at a tighter interval, frame by frame when available. Record the last resting frame before input, first visible change, midpoint, peak or overshoot, first settled frame and any delay. Use the actual presentation timestamps. For constant frame rate footage, duration in milliseconds is 1000 times the frame difference divided by frames per second. Give timing ranges for sparse samples. Cuts, compression, dropped frames and cursor movement can hide the start.
3. Identify which layers move independently. Measure position, size, opacity, color, rotation, clipping, anchor, shadow, stagger and direction. Check intermediate frames before selecting easing. Separate a camera move or edit from movement of the interface. Keep stationary surfaces still.
4. Inspect both directions. Check hover and leave, press and release, selected and cleared, focus and blur, menu open and dismiss, nested back navigation, scroll, tab changes, window show and hide, tooltips, loading, search results, confirmation and errors. Include each element the project actually uses.

## Complete missing elements and states

For a close recreation, fully redesign each element to match the reference. Use a built-in variant unchanged only when it matches every observed state. If any visible difference remains, change the renderer or build a completely new design. A close resemblance alone does not pass review.

Use the reference to design the visible parts of each control. Reuse compatible Leny behavior, callbacks, focus handling, profile IDs and input helpers independently of the visual design. Keep unrelated variants and galleries out of the project.

When a control is obscured, cut off or absent from the recording, infer the missing details and finish the interaction. Compare nearby labels, spacing, typography, icon weight, corner radius, alignment, colors, shadows, motion and density. For an unseen dropdown menu, carry the field's width, the card's rounding, the row spacing and the existing selected color into its options. Provide empty, long, selected, disabled and dismissal states where appropriate. For a requested control that never appears, design it in the same visual language and document the inference. Register its source, example and checks.

Record which details were observed, adapted from Leny or newly designed, along with the comparison and test result. Do not invent product behavior or override explicit omissions. Keep optional navigation decisions separate from these visual inferences.

## Responsive controls

Resize through a group’s fit point in both directions. Leny moves and fades the incoming page labels in a short sequence. The returning group button moves in the opposite direction. The hit areas already sit at their final positions. Resizing within one mode should preserve the running transition. Reverse direction before it settles and check that the active page, indicator and input targets still agree. Repeat with motion off or Instant page transitions.

Move the pointer from the caption onto a toggle, switch or checkbox. The outline belongs to the control surface. Keep the selected state readable and the add-on targets separate. While the pointer is still over a caption, hide its row or switch pages using the keyboard. Return with the pointer elsewhere and check that the idle outline is restored.

## Choose motion in order

**Use Leny motion first for missing states.** Match any animation the reference actually shows, including deliberate instant responses. When motion is missing, try the corresponding Leny control’s default animation in the finished design. Reuse the closest existing Leny animation and tune its duration, easing or travel to fit the neighboring controls. Create a custom effect only if none fits. Record the source of each choice and verify it at normal speed, on interruption and with reduced motion.

1. **Observed** — Reproduce the reference timing and direction. If only part of a transition is visible, keep that part and use Leny for the missing phase.
2. **Reused or adapted** — Review `Framework/Modules/Motion.luau`, `Examples/Components/Animations.client.luau` and the corresponding component example in the DevKit. In a generated project use `src/Modules/Motion.luau`, the available examples and `UI.animations`. Start with the component default. For an understated interface, test Ease first. Compare it with one relevant alternative. Keep one matching behavior per element.
3. **Custom** — If no existing option fits the interaction, adapt the shared motion helper. Explain why existing effects fell short. Keep the animation local to the relevant layer.

The Leny activation choices are 0 Instant, 1 Ease, 2 Spring, 3 Pop, 4 Bounce, 5 Sweep and 6 Turn. Check the current catalog before using an index. Hover, menu, page and window transitions use their own handlers. Inspect those separately. Use bounded easing for progress and sliders, keep live dragging direct and avoid adding motion to a static divider. Honor the user’s reduced-motion preference and Roblox reduced motion. The timing suggestions below are fallback starting points.

## Fill gaps in the reference

Reproduce visible behavior, including immediate responses. When an element or state is missing, **add a subtle, polished transition** consistent with nearby interactions. Choose one default for the component. Mark it as inferred in the comparison. A still image establishes no duration or easing. Respect explicit motion limits and reduced motion.

| Missing state | Starting point to tune against the rest of the UI |
| --- | --- |
| Button, row or icon | Tint the background over 90–130 ms. Settle a press quickly. |
| Checkbox, switch or selection | Ease the mark or thumb and its fill together over 130–180 ms. Keep the hit area fixed. |
| Dropdown, picker, tooltip or search | Fade the surface and settle it by 2–5 px over 120–180 ms. Dismiss in 90–140 ms. Keep the anchor and nested menus stable. |
| Page or subtab | Start with Adaptive. Glide across horizontal tabs or lift content into place for vertical navigation. Preserve the nav and cancel prior tweens. |
| Section or dialog | Match nearby controls with a small rise or scale change. Keep interaction targets steady. |
| Continuous drag, slider, color cursor or resize | Follow input immediately. Ease a small release highlight. Never delay the value or pointer. |

Prefer one shared motion implementation. In Roblox, review [TweenService](https://create.roblox.com/docs/reference/engine/classes/TweenService) and [TweenBase](https://create.roblox.com/docs/reference/engine/classes/TweenBase) before wiring cancellation. Cancel stale completions, start an interrupted transition at its visible value and prevent dismissed layers from taking input. Do not run a render loop for an idle control. Apply initial, restored and reduced-motion states immediately. Save the motion preference when appropriate. Keep active tweens and hover state temporary.

## Polish inferred motion

Choose a consistent tempo by watching related controls in the reference. Use small, purposeful changes in emphasis. Coordinate the thumb, track, icon and text so they feel like a single action. Try at least two timings for a new motion pattern at normal speed. Keep the one that feels immediate, settles cleanly and lets the next interaction begin without a wait. Reverse from the current visual state. Avoid bounce on routine actions, large travel, flashing surfaces, delayed input and unrelated movement. Keep decorative animation away from reading and editing. Check the completed sequence in context, including close, cancel, rapid repetition and reduced motion.

## Optimize layout and theme switching

Apply these steps to the changes the project supports. A single-layout library can use the same approach for a theme editor or a responsive header. Keep its existing scope.

1. **Update the mounted window in place.** Resolve the new layout, spacing and style together. Reuse page roots, controls, IDs, handles and connections. Apply the result in one style pass and reflow affected sections. A layout-only change should leave colors, font choices and effects alone.
2. **Track which properties use each theme color.** Record page ownership when binding a control. On a color change, update the window frame, visible overlays and active page. For each hidden page, remember only the affected color keys. Keep inactive pages outside the moving window. Before revealing a page, apply the latest values once without tweening, then clear its pending keys. Build unopened pages with the current theme.
3. **Skip redundant work.** Ignore unchanged theme values. Restyle labels only when their font role changes. Keep measured bounds unless the text, font, size or available width changes. Skip a tween if the property already matches its target.
4. **Let the last choice win.** Disconnect the previous completion handler and cancel its tween before starting a replacement from the current visual value. Cancel old work even when the new value applies instantly. Respect reduced motion and release bindings and pending updates on destruction.

### Check rapid switches and first return

Open a second page, edit a control and scroll down. Leave it and switch quickly from A to B and back to A before the transition ends. Then select B and reopen the second page. Its first visible frame should show B with the edit and scroll position intact. Check for stale colors, repeated callbacks, clipped labels and extra connections. Repeat with reduced motion and after restoring a profile. Where supported, open a previously unbuilt page and check it too.

Measure the switch and the first return separately, both just after launch and after visiting every page. Use the same device, viewport, scale and control count. Record sample counts, median and p95 for synchronous work and frame intervals separately. Compare the same workload before and after. Check that a faster switch did not move the delay to the next page visit.

## Optimize hide and show animations

Keep the timing, easing and travel the design calls for. First compare the same page immediately after launch and after visiting every page. If the second run is slower, count the descendants of the moving window in both runs. Check whether it still carries previously visited pages. Measure frame intervals separately from the time spent in `setVisible`.

1. **Move only what the user can see.** Keep the active page in the window. Park inactive page roots in a hidden sibling outside the moving tree, with matching scale and font constraints. On selection, reattach the existing page and restore its scroll position. Preserve handles, callbacks, global shortcuts, search and saved values. Keep stationary notifications outside the moving layer.
2. **Slide the window directly.** Tween the root's `Position` from its current value. Add travel in viewport units to the original position so dragging offsets survive the round trip. Avoid wrapping and reparenting the entire window for each slide.
3. **Bound the fade or zoom surface.** For group opacity, fit a temporary, fixed-size `CanvasGroup` around the window, shadow and travel. Tween `GroupTransparency`. For Zoom, animate a `UIScale` on an inner frame. Check the corners and outermost pixels throughout the transition. Expand the bounds when detached tabs or floating sections would be clipped.
4. **Use one transition at a time.** Disconnect stale completion handlers and cancel all related tweens. Reverse from the current visual state. Let only the active tween's completion restore the parent, position and input, then release temporary layers. Settle immediately for Instant or reduced motion. Handle resizing, scale changes and destruction mid-transition without leaving a delayed cleanup that could affect the next show.
5. **Optimize long lists only when profiling supports it.** Keep a buffer of rows above and below the viewport. Reuse or park distant rows while preserving scroll extent, stable IDs and data. Keep focused, dragged and floating controls live. Recheck both columns after filtering, scrolling quickly and changing scale. Ordinary pages can use direct or deferred creation.

Retest every supported style on the same device and viewport, including the busiest page. Record median and p95 timings, sample counts and moving descendant counts before and after. Check for regressions in page switching, scrolling, input and profile restoration. A smaller moving tree alone does not establish a speedup or a memory saving.

## Compare and verify

Capture the same action in Studio with the same theme, viewport and input sequence. Align both recordings at input, compare start, intermediate and settled states at normal speed and again in slow motion. Check movement distance, timing, opacity, clipping, stacking, easing, focus, return path and clickability. Adjust the implementation and repeat the comparison. A matching final frame alone cannot verify animation.

Test rapid reversals, reopen during dismissal, focus loss, resize, hidden parents, reload and destruction mid-animation. Check reduced motion, low frame rate and touch when requested. Confirm a single callback per committed action, no invisible blocker, correct final value and no growing instance or connection counts. Time the first response and full visible transition separately from synchronous setter cost. Record gaps honestly.

| Element and direction | Source times or missing state | Measured or inferred | Studio comparison and differences | Interruption and reduced motion |
| --- | --- | --- | --- | --- |
| | | | | |

## Animated swatches

Use `motion = true` for a static swatch with an optional Motion editor. Supply an enabled definition only if the design should play on launch. Compare the first frame, turning point, final frame and wrap. Verify the base color never changes during playback. Test editing a keyframe with transparency, canceling a live draft, pausing the window and reopening the profile on an unbuilt page. Confirm that repeated frames do not write a profile, refresh search results or rebuild the popup. Use a short, non-yielding onFrame callback for external previews.

## Tab and window animation

Keep selection input stationary. Move a single decorative surface by the measured slot distance, including gaps, and cancel the previous tween before a rapid switch. A silent restoration settles immediately. Re-read motion settings at selection time. Disable frame-driven title motion on wrapped titles and pause updates while the window is hidden. Remove connections when the effect is cleared or its window is destroyed.

For comparison, log the same channel on each rendered frame with elapsed milliseconds. Follow [Trace an animation](VisualFidelity.md#trace-an-animation). Compare normal, interrupted and reduced-motion runs. Keep a visibly instant reference action instant.
