# Roblox UI engineering notes

Use the Studio instance tree, live measurements and the current Creator Hub reference together. Verify any uncertain behavior with a small Studio reproduction. Treat these notes as a starting point. Extend the tests whenever the design introduces a new kind of interaction.

## Design for phones and tablets

For custom libraries, ask whether to add and test mobile compatibility if the brief leaves it open. Apply this section to the requested mobile scope. The DevKit itself retains full touch regression coverage.

Include mobile behavior in the design brief, examples and acceptance tests for a custom library. Review [mobile input](https://create.roblox.com/docs/input/mobile), [screen insets](https://create.roblox.com/docs/reference/engine/classes/ScreenGui#ScreenInsets) and [Device Simulator](https://create.roblox.com/docs/studio/device-simulator). Document the project's supported orientations. For a desktop-only reference, identify which mobile decisions you inferred.

| Design question | Implementation and acceptance check |
| --- | --- |
| What fits on the screen? | Work from the rendered safe area. Allow room for Roblox controls, display cutouts and the software keyboard. Reflow when available space changes. Test the smallest supported width, height and scale. |
| How should the reference adapt? | Preserve fonts, color, hierarchy and component behavior. Stack columns in reading order, compact the rail and scroll long lists. Fit the window title inside the primary tabs. Keep the subtab holder clear. |
| How does each action work by touch? | Give hover details, right-click menus and keyboard shortcuts a visible touch alternative. Provide a way to reopen a hidden window. Keep neighboring hit targets separate. Allow drag handles to have a larger hit area than their visible mark. |
| Which gesture owns the input? | Track the initiating contact through release or cancellation. Keep sliders, range handles, color fields, scrolling, moving, resizing and navigation independent. Release any temporary scroll lock on interruption, rotation or teardown. |
| Can users finish the action? | Open dropdowns and pickers near each screen edge. Ensure the last option, Apply, Cancel and text commit are reachable. Check text entry with a software keyboard and retain edits when focus changes. |
| What persists? | Preserve stable IDs and logical values across devices. Store deliberate size and placement choices. Recompute temporary fit, safe insets and popup placement. Verify loading a desktop profile on a phone and the reverse. |

For example, a two-column settings page can place its sections in one column on a phone. Keep the title separate from page navigation, expose search and profiles as tappable actions and put the color editor inside the safe area. On rotation, retain the selected tab, entered values and the user's preferred dimensions wherever they fit.

Test the generated demo and the application's actual controls. A passing sample covers only the behavior it exercises. Record a phone and tablet in portrait and landscape, the input method, unsupported orientations, differences from the reference and outstanding hardware checks. Separate simulator touch, physical devices and programmatic tests.

## Moving a window across layouts

A visible title can change parents when a layout moves the title into the tab holder. Bind both possible drag surfaces when the window is created. Gate input using the current rendered bounds of each visible button or selector. A transparent parent may span the whole toolbar while the interactive child occupies only part of it. Compare both axes with [AbsolutePosition and AbsoluteSize](https://create.roblox.com/docs/reference/engine/classes/GuiBase2d#AbsolutePosition) when handling [InputBegan](https://create.roblox.com/docs/reference/engine/classes/GuiObject#InputBegan). For a custom component, also review [UI drag detectors](https://create.roblox.com/docs/ui/ui-drag-detectors).

Test with a real pointer after moving the title, hiding the top bar and switching presets. Keep a reachable drag surface when both titles are hidden. Check that sliders, text entry, dock handles, scroll areas and resize handles retain their own gestures. Recheck the window position after saving and loading at a different scale.

## Before designing or editing a UI

1. List the visible states and what must remain stable when the screen changes size. Include the smallest target viewport, longest text, input methods, open menus and the closing frame of any animation. For a reference, record the relevant frame or time.
2. Choose the relevant topics below. Open the **current Creator Hub pages** and read the specific class members, defaults, restrictions and examples before choosing a technique. Follow links to related classes. Search the [engine reference](https://create.roblox.com/docs/reference/engine) for any property missing from this guide. If a page is unavailable, record the gap and verify the assumption in Studio.
3. Translate the documented behavior into a design decision. Identify which object owns each dimension, the coordinate space, how content reflows and where input goes. Prototype uncertain behavior with the smallest possible hierarchy in Studio.
4. Inspect the live objects after layout settles. Compare the reference and Studio at the same scale, then test another size and a difficult state. Record the Creator Hub URL, member, decision, expected result, actual measurement and remaining gaps in the project's test report. Keep documented engine behavior separate from local observations.

| Design task | Read on Creator Hub | Decide and verify in Studio |
| --- | --- | --- |
| Place a window or align a toolbar | [Position and size](https://create.roblox.com/docs/ui/position-and-size), [ScreenGui](https://create.roblox.com/docs/reference/engine/classes/ScreenGui) | Choose an anchor and inset policy. Measure both edges after resizing and rotating the viewport. |
| Fit sections, tabs and rows | [List and flex layouts](https://create.roblox.com/docs/ui/list-flex-layouts), [UIPadding](https://create.roblox.com/docs/reference/engine/classes/UIPadding) | A list layout can take control of sibling geometry. Choose layout order and gaps at the parent. Test wrapping, a hidden child and one remaining row. |
| Choose typography and scaling | [Size modifiers](https://create.roblox.com/docs/ui/size-modifiers), [TextLabel](https://create.roblox.com/docs/reference/engine/classes/TextLabel) | Choose the axis that grows, font weight and size bounds. Check `TextFits` and `TextBounds` with long translations and larger text. |
| Reveal a filtered result | [ScrollingFrame](https://create.roblox.com/docs/reference/engine/classes/ScrollingFrame#AbsoluteWindowSize) | Distinguish the viewport from the canvas. Check the last result after hiding rows and resizing, including any scrollbar inset. |
| Round a panel and open a popup | [UICorner](https://create.roblox.com/docs/reference/engine/classes/UICorner), [CanvasGroup](https://create.roblox.com/docs/reference/engine/classes/CanvasGroup) | Check clipping and the ancestor's `ZIndexBehavior`. Place menus that must extend beyond the group in a separate overlay. Test near every edge. |
| Animate and dismiss a panel | [TweenBase.Completed](https://create.roblox.com/docs/reference/engine/classes/TweenBase#Completed), [GuiObject.Interactable](https://create.roblox.com/docs/reference/engine/classes/GuiObject#Interactable) | Cancellation can fire completion. Invalidate the previous close before opening again. Check fast reversal, instant motion, focus and input during dismissal. |
| Support different input methods | [GuiButton.Activated](https://create.roblox.com/docs/reference/engine/classes/GuiButton#Activated), [TextBox](https://create.roblox.com/docs/reference/engine/classes/TextBox) | Choose a common activation path and document keyboard shortcuts. Test touch, pointer, selection, text entry and focus restoration where supported. |

### Worked example · a drawer that closes smoothly

Check the CanvasGroup and TweenBase references above. For a right-aligned drawer, keep the right edge anchored, animate a small horizontal offset and fade the contents together with `GroupTransparency`. CanvasGroup clips descendants and needs sibling Z ordering for grouped rendering. Keep the backdrop separate. Release focus when dismissal starts and hide the overlay only if the same close is still current. In Studio, close and immediately reopen, wait longer than the transition, then verify the reopened field still receives typing. Repeat with motion off and with a dropdown near the bottom edge.

In a Studio reversal test, switching motion off during dismissal left the reopened bar transparent. Setting properties immediately allowed the old tween to finish later. Cancel the previous tween on both the panel and the backdrop even if the next state is instantaneous. Verify final visibility, opacity, position and focus after the original duration.

## Coordinates, scale and scrolling

- Keep the dimensions used to lay out controls separate from rendered pixel coordinates. A [UIScale](https://create.roblox.com/docs/reference/engine/classes/UIScale) changes rendered sizes. [AbsolutePosition and AbsoluteSize](https://create.roblox.com/docs/reference/engine/classes/GuiBase2d) describe the rendered bounds. To compare two objects on the same screen, subtract their absolute positions directly. To place an offset-based child, convert the difference back to the parent's local units once.
- Compare coordinates in the same inset space. Check the ScreenGui inset policy, viewport, anchors and any nested scale. Test at 100% and at fractional scales before applying manual corrections.
- [ScrollingFrame](https://create.roblox.com/docs/reference/engine/classes/ScrollingFrame) exposes current displacement through `CanvasPosition`. Use `AbsoluteWindowSize` for the visible area. For a stable rendered tree, compute the destination in pixels with the following pattern. Wait for layout to settle after a resize or reparent.

```luau
local y = row.AbsolutePosition.Y - list.AbsolutePosition.Y + list.CanvasPosition.Y
local limit = math.max(0, list.AbsoluteCanvasSize.Y - list.AbsoluteWindowSize.Y)
list.CanvasPosition = Vector2.new(list.CanvasPosition.X, math.clamp(y - 12, 0, limit))
```

For an animating page, sum its stable local offsets and apply the appropriate scale instead. Verify the first and final items, nested scroll areas, multi-column views and restored positions. In a split layout scroll the pane that owns the result. Avoid filtering the live page while a global search dialog is open.

### Fitting page tabs to text

Use [TextService.GetTextBoundsAsync](https://create.roblox.com/docs/reference/engine/classes/TextService#GetTextBoundsAsync) with the actual FontFace, size and string. Custom font loading can yield. Cache each visible label measurement and ignore a result if the row has been reused or destroyed. Reserve the icon, chevron, drag grip, gaps and padding once. Use [GuiObject positions and dimensions](https://create.roblox.com/docs/ui/position-and-size) in the same coordinate space. Give overflowing rows a scrollable canvas with the selected page in view.

Test left, center and right placement with different widths, font weights, scale factors and an active filter. A fallback for a short row should leave the requested style in the saved profile. Confirm a full-width bar remains inside both rounded edges. If it cannot, remove it or move it inside the corner tangents.

## Clipping and layering

An outline and rounded background alone do not mask descendants. The [clipping rules](https://create.roblox.com/docs/reference/engine/classes/GuiObject#ClipsDescendants) distinguish rotated children from rotated clipping parents. Check the experience's rotation support before relying on it. Keep scrolling clips axis-aligned, inset content at rounded edges and put floating menus outside the clipped subtree. Check overlay stacking, outside clicks, profile dialogs and click-through with real pointer input.

## Shadows, rounding and selection

Review [UIShadow](https://create.roblox.com/docs/reference/engine/classes/UIShadow), [UICorner](https://create.roblox.com/docs/reference/engine/classes/UICorner) and [appearance modifiers](https://create.roblox.com/docs/ui/appearance-modifiers) when choosing the controls' geometry. Inspect the live hierarchy with a transparent window and a high-contrast game scene. Confirm the intended layer stays visible above its parent background and below the selected text.

- Use a native UIShadow on the visible field or knob. Offset and spread take UDim2 values. BlurRadius takes a UDim. Use a zero offset for an even glow and a small vertical offset for a cast shadow. A glow at 38% opacity uses 0.62 transparency.
- Keep the selection mark independent of any glow. Compare on and off states in both palettes. Use measured space for an indicator and a group's disclosure chevron, especially when a page holder is reduced to the minimum width.
- Treat the heading as part of its section. Match radii or inset a title band. On a softly rounded panel, prefer a plain title and a single divider. Check grouped tabs, disclosure and long text before designing more decoration.
- Follow [Roblox mobile input guidance](https://create.roblox.com/docs/input/mobile) and inspect the [InputObject](https://create.roblox.com/docs/reference/engine/classes/InputObject) received by the target. Preserve the starting finger throughout movement and release. Check both orientations with the Device Simulator, including safe insets, hit targets, scaling, limits and rotation during a gesture. Distinguish handler checks, simulated touch events and physical device results.
- Reuse the existing layers during drags. Ensure deselection, moving to the dock, replacing a theme and destroying a popup release the appropriate bindings. Measure instance count before and after a repeated change. Check the actual output for warnings even after all geometry assertions pass.

## Input and lifecycle

Treat a window as the owner of its input connections, frame updates and delayed tasks. Disconnect service listeners when the window closes. Use [task.cancel](https://create.roblox.com/docs/reference/engine/libraries/task#cancel) only on a waiting thread. Clear its stored handle before the callback starts. Route explicit destruction and external [ScreenGui destruction](https://create.roblox.com/docs/reference/engine/classes/Instance#Destroying) through one idempotent cleanup function. Avoid depending on deferred signals to complete synchronous cleanup. Test shutdown with two independent windows. Confirming destruction in one must leave the other responsive and its saved profile intact.

Use the [TextBox focus events](https://create.roblox.com/docs/reference/engine/classes/TextBox#FocusLost) to distinguish submission from dismissal. Test the hardware Enter key, on-screen keyboard completion and loss of focus. Close a dialog once, consume its navigation keys, and release focus before routing shortcuts back to the application. Recheck the placeholder, text bounds, tooltip and hit area under custom fonts.

Studio testing exposed a resize callback that could run during teardown. Before a delayed callback touches UI, verify that its owner still belongs to the live window. Disconnect persistent service listeners, guard old animation completions and return reusable popup children before destroying an overlay. Compare descendant, listener and binding counts after repeated open, close, remount and resize cycles.

## Look for cases the checklist missed

Identify the assumptions behind each changed feature. Vary the order and timing of two operations and try the least convenient combination of size, input, layout and saved state. For example, collapse navigation during a drag, load an older profile after reordering controls, type while a page builds, or destroy a window while a fit callback is queued. Include failed builders, rejected writes, duplicate IDs, text containing pattern characters and empty data.

For each new issue, record the minimal reproduction, expected and observed outcomes, relevant Studio settings, fix and a repeatable regression check. Test the original case and a nearby variation. Update these notes when new findings change implementation guidance. Separate engine documentation from behavior observed on one client.

## Studio input and rendered pixels

Use [VirtualInput](https://create.roblox.com/docs/reference/engine/classes/VirtualInput) in a Studio client test harness. Set ScreenInsets to CoreUISafeInsets when using GuiObject.AbsolutePosition and AbsoluteSize. Wait for layout and focus changes before sending the next input. Verify the resulting state or callback. Release mouse buttons and touches even when an assertion fails. A simulated touch event does not validate device cutouts, soft keyboards or physical device performance.

Screen captures may have different dimensions from the Studio viewport. Measure the actual output before comparing pixels. Use [frame comparison](VisualFidelity.md) on corresponding regions.

## Playback lifecycle

When adding a frame-driven color effect, check [RunService](https://create.roblox.com/docs/reference/engine/classes/RunService#Heartbeat), [GuiService](https://create.roblox.com/docs/reference/engine/classes/GuiService#ReducedMotionEnabled), [events](https://create.roblox.com/docs/scripting/events) and [UI animation](https://create.roblox.com/docs/ui/animation). Verify reduced motion on the client, stop unused connections and separate sampling from profile writes. Use a scaled popup's measured bounds to test the entire input region.

## Native and bitmap label checks

Review current Creator Hub entries for [TextLabel](https://create.roblox.com/docs/reference/engine/classes/TextLabel), [EditableImage](https://create.roblox.com/docs/reference/engine/classes/EditableImage), [ImageLabel](https://create.roblox.com/docs/reference/engine/classes/ImageLabel) and [RunService](https://create.roblox.com/docs/reference/engine/classes/RunService) before changing the renderer. Measure actual output in Studio. Use the same text, family, weight and size in an unconstrained measurement label to size a dynamic overlay. Measuring text after ellipsis can lock a label to its previous width.

Preserve native text for localization and fallback. Treat editable image creation as fallible. Share strips within one window, release the previous strip when a caption changes, and dispose of the atlas on close. Verify unsupported glyphs, constrained labels, fallback after resizing and switching back to native text. Sample motion on the client with PreRender and retain real frame timestamps.
