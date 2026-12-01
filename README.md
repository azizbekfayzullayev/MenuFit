# MenuFit • Roblox Studio developer workspace

Version 0.1 | Private prototype | 1 December 2026

Start with the local demo. The commercial decision and evidence are in docs/Market.md. All prices in that report are USD. The source of truth for edits is src/. dist/ contains built Studio files.

## First run on Windows

1. Install and sign in to Roblox Studio from https://create.roblox.com/ . Extract this entire ZIP. Open dist/MenuFit-Demo.rbxlx with Studio. Stay in Edit mode. A place is a project file. Explorer shows its tree. StarterGui holds the menu templates the scanner reads.
2. In the Studio menu bar, choose **Plugins → Plugins Folder**. Copy dist/MenuFit.rbxmx into the folder that opens. Restart Studio, reopen the demo, and click the **Plugins** toolbar tab. The MenuFit button should appear.
3. Open MenuFit and click Scan StarterGui. Expect four measured controls and two skipped. Shop.Buy is too narrow on every preset. Settings.Language should overflow on the phone. Shop.Back and Inventory.Title should fit their source strings. Click a finding to select its instance in Explorer.
4. Press **Ctrl+9** to focus Studio’s Command Bar. Paste the contents of tools/demo-table.lua and click **Run**. This creates and selects a local example translation table. Click Scan StarterGui again. The summary should name MenuFitSample, count one translated variant, and flag Inventory.Title for German. Clicking a finding changes Explorer selection. Run the same command again to reselect the sample table for another localized scan.
5. In Explorer change Shop.Buy.Size to a width of 350 pixels (X.Scale 0 and X.Offset 350). Rescan. Its finding should disappear. Close the demo without saving to restore the original fixture. To remove the plugin, delete its copy from Studio’s local plugins folder and restart.

If no toolbar button appears, open Output and inspect the first MenuFit error. Confirm Fit is nested under the installed Script. When a selected table shows zero translated variants tested, the checked controls had no eligible translation matches from that table. A zero finding count with many skipped controls tells you little about the screen. Test your own work on a copy and compare results with Studio’s Device and Player emulators.

Official guides: https://create.roblox.com/docs/studio/plugins and https://create.roblox.com/docs/studio/testing-modes

## Developer map

| File | Responsibility |
| --- | --- |
| src/MenuFit.lua | Studio widget, traversal, text measurement, preset simulation and Explorer selection |
| src/Fit.lua | One-axis sizing, overflow classification and conservative translation indexing |
| tools/build.py | Deterministic Studio XML builder for plugin and three-menu demo |
| tools/test.lua | Syntax and portable policy tests. Run with Lua 5.3+ or texlua |
| tools/test-scan.luau | Offline scan regression using built files and synthetic text bounds. Run with Lune 0.11 |
| tools/demo-table.lua | Optional reproducible localized test input for the demo |
| docs/Market.md | Niche, competitors, economics, evidence, product and release decisions |

From the extracted project root run `python tools/build.py` and `lua tools/test.lua`. Python 3.9+ is sufficient for packaging. If Lune is available, run `lune run tools/test-scan.luau` after building to check the generated files and scan callbacks. Studio is required to exercise widget installation, font metrics, and Explorer selection. The workspace has no service credentials, dependencies to purchase, or deployment step.

## Measurement contract

The prototype measures literal single-line strings at a fixed font size using Studio's TextService. It resolves nested scale and offset sizes against three assumed content rectangles, 360×640, 768×1024 and 1280×720. These are logical content sizes, not named physical devices. Overflow means measured text exceeds estimated interior width or height by more than one pixel. Width risk means only a synthetic 30% increase in measured width would exceed the box. It is a screening heuristic. A translated finding uses the literal candidate string in the selected local table. Safe areas, sibling overlap, rotation, runtime scripts, intentional truncation and clipping by ancestors need visual inspection.

The translation matcher compares exact source text against a single selected local LocalizationTable. It accepts unique context-free entries, excludes empty values and format placeholders, and sorts locale IDs. It does not reproduce Roblox’s runtime translation fallback or query cloud translations. Local tables with few exact matches are a serious commercial coverage risk. The reported match count is per control and translated variant.

Only visible TextLabel and TextButton instances under enabled ScreenGui templates are candidates. Hidden/disabled, empty, wrapped, scaled, custom font, rich text, advanced layout, scrolling and other unsupported cases are skipped conservatively. TextBoxes, world-space UI and runtime-generated menus are outside this scan. Controls with UICorner are measured using their rectangular bounds. A single UIPadding on a control or one of its ancestors adjusts the available space using its scale and pixel offsets. The filter skips other UI components, including strokes and constraints. Private editor UI and Explorer selection are the only plugin side effects. The separate demo script creates data only when run manually.

## Acceptance record

See [STATUS.md](STATUS.md) for the latest verification record. Record the Studio version, counts in steps 3–5, the selected Explorer path, and any unexpected findings alongside your first test.
