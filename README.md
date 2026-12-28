# MenuFit

MenuFit is an open-source Roblox Studio plugin that finds menu text that will overflow on common screen sizes and in translated strings.

Design-time menus often look fine in one Studio viewport and then clip on a phone, a tablet, or a longer German label. MenuFit scans `StarterGui`, measures each supported label with Studio’s `TextService`, and lists the controls that overflow. Click a finding to select that instance in Explorer.

Version 0.1.0 · MIT License

## What it checks

- **Multi-resolution overflow.** Each label is measured against three logical content rectangles: phone `360×640`, tablet `768×1024`, and desktop `1280×720`. Nested scale and offset sizes are resolved from those rectangles.
- **Translation overflow.** Select a local `LocalizationTable` before scanning. MenuFit matches unique, context-free source strings and measures each eligible translated literal.
- **Width-risk screening.** When a control has no usable translation, a source string that still fits is flagged as `width risk` if a synthetic 30% width increase would overflow. That signal is a heuristic, separate from confirmed overflow.
- **Explorer navigation.** Each finding names the instance, locale or `source`, preset, and result. Activating the row selects the control.

Overflow means the measured text exceeds the estimated interior width or height by more than one pixel. A single `UIPadding` on a control, an ancestor, or the `ScreenGui` shrinks the available space. `UICorner` is ignored and the rectangular bounds are used.

## Install in Roblox Studio

1. Install [Roblox Studio](https://create.roblox.com/) and sign in.
2. Download or clone this repository.
3. In Studio, open **Plugins → Plugins Folder**.
4. Copy `dist/MenuFit.rbxmx` into that folder. Keep the file itself in the folder, not inside a subfolder.
5. Restart Studio. Open any place, then click the **Plugins** tab. The **MenuFit** button opens the dock widget.

Default plugin folders:

- Windows: `%LOCALAPPDATA%\Roblox\Plugins`
- macOS: `~/Documents/Roblox/Plugins`

To uninstall, delete `MenuFit.rbxmx` from the Plugins folder and restart Studio.

Official references: [Studio plugins](https://create.roblox.com/docs/studio/plugins) and [Studio testing modes](https://create.roblox.com/docs/studio/testing-modes).

## First scan with the demo place

1. Open `dist/MenuFit-Demo.rbxlx` in Studio and stay in Edit mode. `StarterGui` holds Shop, Settings, and Inventory templates.
2. Open MenuFit and click **Scan StarterGui**. Expect four measured controls and two skipped. `Shop.Buy` is too narrow on every preset. `Settings.Language` overflows on the phone. `Shop.Back` and `Inventory.Title` fit their source strings.
3. Click a finding to select its instance in Explorer.
4. Focus the Command Bar with **Ctrl+9** (Windows) or **⌘+9** (macOS). Paste `tools/demo-table.lua` and click **Run**. This creates and selects a local sample translation table named `MenuFitSample`.
5. Scan again. The summary should name `MenuFitSample`, count one translated variant, and flag `Inventory.Title` for German. Run the same command again to reselect the sample table.
6. Set `Shop.Buy.Size` to a width of 350 pixels (`X.Scale` 0, `X.Offset` 350) and rescan. Its finding should disappear. Close the demo without saving to restore the original fixture.

If the toolbar button is missing, open Output and read the first MenuFit error. Confirm `Fit` is nested under the installed `MenuFit` script. A selected table with zero translated variants means the checked controls had no eligible matches in that table. A scan that skips many controls is a coverage warning: inspect those screens in Studio’s Device and Player emulators.

## How a scan works

1. If exactly one `LocalizationTable` is selected, MenuFit reads its entries. Duplicate sources, entries with context, empty values, multiline values, and format placeholders are left out.
2. Visible `TextLabel` and `TextButton` instances under enabled `ScreenGui` objects in `StarterGui` are candidates.
3. Each candidate’s source string, and each matched translation when `AutoLocalize` stays enabled up the tree, is measured at the control’s font and `TextSize`.
4. The plugin walks from the control up to the `ScreenGui`, applying sizes and padding, then classifies fit, overflow, width risk, or unmeasurable on each preset.
5. Findings appear in the dock widget. The summary reports checked, flagged, and skipped counts, plus skip reasons.

The plugin’s only place-side effect is Explorer selection. The demo Command Bar script writes a sample table only when you run it.

## Supported controls and limits

MenuFit currently measures literal single-line strings at a fixed font size. It is a screening tool for Edit-mode menu templates.

Checked when supported:

- Visible `TextLabel` and `TextButton` objects
- Nested scale and offset sizes
- One `UIPadding` on the control, an ancestor, or the `ScreenGui`
- `UICorner`
- Local `LocalizationTable` matches as described above

Skipped or out of scope:

- Hidden or disabled UI, empty text
- Wrapped, scaled, rich, multiline, or unknown-font text
- `AutomaticSize`, scrolling frames, size constraints, and most other `UIComponent` modifiers
- `TextBox`, world-space UI, and runtime-generated menus
- Cloud localization, runtime translation fallback, safe areas, sibling overlap, rotation, and ancestor clipping

Confirm important findings in Studio’s emulators before shipping a layout change. Device presets are logical content sizes.

## Project structure

| Path | Role |
| --- | --- |
| `src/MenuFit.lua` | Studio widget, traversal, text measurement, preset simulation, Explorer selection |
| `src/Fit.lua` | Axis sizing, padding insets, overflow classification, translation indexing |
| `dist/MenuFit.rbxmx` | Built plugin for the Studio Plugins folder |
| `dist/MenuFit-Demo.rbxlx` | Three-menu demo place |
| `tools/build.py` | Rebuilds the plugin and demo from `src/` |
| `tools/test.lua` | Syntax plus geometry, classification, and translation tests |
| `tools/test-scan.luau` | Offline scan regression with synthetic text bounds |
| `tools/demo-table.lua` | Optional localized fixture for the demo place |
| `CHANGELOG.md` | Release notes |

`src/` is the source of truth. Rebuild `dist/` after editing plugin code.

## Development

Python 3.9+ rebuilds the Studio files with the standard library:

```bash
python tools/build.py
```

Run the portable tests with Lua 5.3+:

```bash
lua tools/test.lua
```

If [Lune](https://lune-org.github.io/docs/) 0.11 is available, rebuild first, then run the offline scan regression from the repository root:

```bash
lune run tools/test-scan.luau
```

Studio is required to exercise widget installation, live font metrics, and Explorer selection.

## Roadmap

- Wrapped and scaled text measurement
- `TextBox` and additional GUI classes
- Richer `FontFace` coverage
- Optional comparison of two scans after a menu or language update
- Broader localization sources, including cloud tables, once matching can stay conservative

## License

[MIT](LICENSE) © 2026 Azizbek Fayzullayev
