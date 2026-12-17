# Interface design

Before choosing UI objects, follow the [Roblox documentation workflow](RobloxUI.md#before-designing-or-editing-a-ui). Match each design decision to the relevant Creator Hub page and test it in Studio.

When using Leny UI directly, configure the interface in your LocalScript. When creating a library with an [AI coding assistant](../AI-GUIDE.md), define its visual defaults in the generated project so that every application can inherit them.

Configure the window through [design settings](Components.md#design-settings). Omitting `layout` and `design` preserves the original Leny appearance. An explicit control style overrides its window default.

| Change | Implementation |
| --- | --- |
| Navigation and content columns | Choose any built-in layout, pass a layout policy table or call `UI.registerLayout`. Coordinate structural changes with `Dock`, `Navigation`, `Resize` and `Section`. |
| Spacing and geometry | Set row height, component spacing, section padding, corner radius and border thickness in `design`. Keep input areas aligned with rendered controls. |
| Control presentation | For reference work, [design each view from the reference](Reference.md#redesign-each-element-to-match-the-reference). Use a [catalog type](Variants.md) only where it matches, or build a new view in `Views/`. Keep state, validation and callbacks in the corresponding controller. |
| Color and typography | Use semantic theme keys and font roles. Provide values for each supported preset. |
| Motion | Use the shared Motion module. Respect reduced motion and cancel superseded transitions. |

The DevKit stores these folders in `Framework/`. Generated projects use `src/`. Keep public handles, saved IDs and callback signatures stable when changing the appearance.

Verify the layout at narrow and wide viewport sizes, with long labels, scaled text, dock changes and open popups. See [verification procedures](Checks.md).

## Choose a component design

The full main example starts with type 1 in each family, including the classic section. Open **Actions → Browse variants** to compare alternatives. For an independent library, keep only the designs the brief calls for. The catalog can supply starting code for a custom view. For example, `--only "Section=2;Checkbox=1"` makes the diamond rule section and inset tick checkbox the defaults in every new window. The two numbers are independent.

```luau
local section = page:createSection({text = "Display"})
section:createCheckbox({id = "display.enabled", text = "Enabled", animation = 2})
```

If the brief calls for another design, list its ID after the default. With `Section=2,1`, only a section that explicitly requests `type = 1` uses the classic card. Choose the animation independently. Use tokens for shared measurements and theme keys for colors. The [variant catalog](Variants.md) lists supported values and defaults. For projects with a fixed design, [generate a focused build](QuickStart.md#select-a-reference-design) and retain the selection manifest with the source.
