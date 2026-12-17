# Runtime flow

The client creates a window, declares controls or registers page callbacks and calls `mount()` once. Direct declarations register controls immediately. A subtab that uses the optional `build` callback registers its controls on its first successful visit, which can happen during mounting for the initial page. Later visits reuse the controls. A control setter validates its input, updates the view and commits the value. The row handle exposes the result through `Window.Flags`. A silent update suppresses callbacks and notifications.

Profile loading validates registered controls before applying their values. The manager keeps pending values for unbuilt pages. A failed page builder rolls back its registrations so the next selection can retry.

## Moving the subtab holder

Only the six-dot grip starts a subtab drag. Movement of at least five screen pixels previews the other surface. On release, the library checks the current position and lock state, closes open menus and applies `header.subtabs` through the same setter as Settings. An invalid release, Escape or lost focus clears the preview. The existing page and controls stay mounted. A saved profile records the placement and spacing. Pointer coordinates and preview visibility are temporary.

## How a design reaches a control

1. A focused build records the first selected ID in each family in `UI.defaultTypes`. All retained IDs remain in `UI.types`. The full main example chooses type 1 for its window.
2. A window merges its `types` overrides with the project defaults. A row can choose another enabled type. An imported design with a matching stable ID can restore the original presentation during construction.
3. The row resolves motion from its `animation`, the window setting or the numbered design. Zero selects instant feedback.
4. After mounting, loading a profile applies editable values to the existing controls. A new window can reconstruct the design when given `designProfile`. A value callback can refresh a related progress bar.

## Component lifecycle

```mermaid
flowchart TD
    Client["Client LocalScript"] --> Library["Library.new"]
    Library --> Design["Project types, design profile, tokens and layout policy"]
    Design --> Window
    Library --> Window["Window, Dock, Resize and Search"]
    Library --> Theme["Theme, Fonts and Motion"]
    Library --> Manager["SaveManager"]
    Client --> Builder["Builder / table layout"]
    Library --> Validate["Validate options and values"]
    Rows --> Views["Numbered views and control effects"]
    Rows --> Validate
    Builder --> Mount["Window:mount"]
    Mount --> Nav["Navigation and PageMotion"]
    Nav --> Settings["Settings / General and Colors"]
    Nav --> Visit{"First visit with a builder?"}
    Visit -->|No| Sections["Sections and controls"]
    Visit -->|Yes| Build["Declare rows and restore pending values"]
    Build -->|Success| Sections
    Build -->|Failure| Retry["Remove partial controls and keep pending values"]
    Retry -.->|Select again| Visit
    Nav --> Profiles["Profiles tab"]
    Settings --> Sections
    Sections --> Rows["Buttons, sliders, toggles and pickers"]
    Rows --> Handle["Section:row / Window.Flags"]
    Rows --> Options["Toggle add-ons and popup"]
    Options --> Handle
    Handle --> Commit["Commit a value"]
    Commit --> Callback["Callback and optional notification"]
    Theme --> Rows
    Profiles --> Manager
    Commit --> Snapshot["Control values and add-ons"]
    Snapshot --> Manager
    Settings --> Layout["Layout, fonts, shortcuts and palette"]
    Sections --> Preferences["Section tabs and table order"]
    Preferences --> Layout
    Layout --> Manager
    Manager <--> Storage["ProfileStore / session, files, adapter or server"]
    Manager --> Restore["Validate and restore"]
    Restore --> Handle
    Restore --> Nav
    Restore --> Theme
```

## Source locations

Use `Framework/` in the DevKit or `src/` in a generated project. Window configuration is resolved in `Modules/Design.luau`. Control registration lives in `Components/Section.luau`. Profile snapshots, layout validation and provider selection are handled by `Modules/SaveManager.luau`, `Modules/Layout.luau` and `Modules/ProfileStore.luau`.

## Numbered design flow

The constructor reads a saved design when supplied, resolves a layout and freezes tokens and type defaults. Individual constructors resolve the selected variant before adding a flag. Rendering and animation do not own the saved value. The same controller commits the value for every presentation. A saved design can initialize a new window. A normal profile load restores values, theme and layout preferences. See [the catalog](Variants.md).

## Live appearance

Set the layout and visual style independently. Header validates saved dimensions, title keys and order. LayoutPolicy computes the outside edges once for both the holder and the section grid. When alignment is enabled, Header follows those insets and Dock fills the space between them. Resize holds preferred dock dimensions and keeps the sliders in sync with its grip. The viewport fit can temporarily compress the visual result. A later save uses the requested dimensions.

Save a stable section ID for each spacing override. Restore header and picker order before drawing the selected page. Use a named profile to restore player state and a design snapshot to rebuild the component appearance.
