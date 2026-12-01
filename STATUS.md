# MenuFit status

## Milestone 1 · Prototype verified in Studio

- Passed `python tools/build.py` and `tools/test.lua` on Lua 5.4 via Lupa 2.8. The shell has neither `lua` nor `texlua` on PATH.
- Passed `lune run tools/test-scan.luau` with Lune 0.11.2. Both built files decode directly after removing the optional XML declaration. Both embedded scripts match source, and the demo contains Shop, Settings, and Inventory with six controls.
- With synthetic bounds, the built plugin reported four checked and two skipped. The English title had zero findings. German flagged the title on Phone, Tablet, and Desktop. The Phone row selected the exact fixture instance in the selection stub. Widening Buy to 350 px cleared its rows. A selected empty table reported zero translated variants.
- The rounded menu regression went from four checked and five skipped to six checked and three skipped. The rounded title now flags German on Phone only. The control with a size constraint still reports a UI modifier skip.
- On 1 December 2026, Studio 0.748.0.7481526 in Edit mode showed 4 checked, 2 flagged, 2 skipped for source text. The English Inventory title fit in the viewport. Selecting MenuFitSample added one translated variant and raised the flagged count to 3. German flagged on all three presets. Clicking the German Phone row selected `StarterGui.Inventory.Title`. Widening Buy to 350 px cleared its rows and returned the flagged count to 2.
- The default dock clipped the summary. After changing the summary to grow with its text and moving the findings below it, the same narrow dock showed both skip reasons and the full zero-match count for the selected empty table. The German finding, selection, and Buy resize passed again on the rebuilt plugin.
- In Studio, adding UICorner to the title and setting it to 60% of screen width gave a single German finding on Phone. The Studio edits were discarded and the rebuilt plugin is installed locally.

## Private trial · Padding verified

- Studio measured the sample German title at 375 px. It fit the plain 399 px button and failed Studio's `TextFits` check on the padded button of the same outer width. A half-scale child of a padded frame measured 146 × 42 px, matching the inset calculation.
- Before padding support, the Studio fixture reported 5 checked, 3 flagged, 4 skipped. After the update it reported 7 checked, 4 flagged, 2 skipped. The padded title gained German overflow findings at all three presets. Its plain counterpart fit. The existing demo menu file was preserved.
- `python tools/build.py`, `tools/test.lua` via Lupa 2.8, and `lune run tools/test-scan.luau` passed. The rebuilt plugin is in the local Plugins folder. Reopen Studio to load it in an already-open window.
- Runtime localization, real-menu coverage, and willingness to pay remain unverified. Next action is to scan a real multilingual shop, inventory, or settings menu, confirm reported overflows in Studio's emulators, and record matched translations, skipped controls, and time to find and fix a bug.
