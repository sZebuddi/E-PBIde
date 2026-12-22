# E-PBIde Modern - the plan
Zeb & Claude - 09/12/2026. Goal: E-PBIde looks modern, sharp and inviting (IntelliJ / Fleet / VS Code class)
without losing anything it does. Native Win32 first (no rewrite); WebView only where it clearly pays.
Every change is marked `[ZC-Modern...]`, can be switched off in Preferences (General > "Modern look"),
and keeps building on Linux (Windows-only parts in CompilerIf #CompileWindows).

## The look ("E-PBIde Modern")
| Thing | Choice |
|---|---|
| Editor background | #1E1F22 |
| Panels / tool windows | #2B2D30 |
| Raised (tabs, inputs, hover) | #393B40 |
| Lines / borders | #43454A (1 px, used sparingly) |
| Text / dim text | #DFE1E5 / #8C8F94 |
| Accent (E-PBIde) | teal #2FB7A5 - active tab underline, focus, selected row edge, Run |
| Warnings / leaks | amber #E5A84B / red #F75464 (Linter colours stay) |
| UI font | Segoe UI Variable 9.5 pt (Linux: system UI font) |
| Code font | JetBrains Mono 11 pt (fallback Cascadia Code, Consolas) + 2 px extra line spacing |
| Spacing | 4 / 8 / 12 px grid; list rows 24 px; panel headers 32 px |
| Corners | 6 px on popups, dialogs, inputs, buttons; window: Windows 11 rounded |
| Icons | one set of flat 16 px line icons (ZC vector icons), one colour + accent |

## Phase 0 - foundation (do first)
- `ZC_Theme.pbi`: every colour, font, size and spacing above as constants + one `ZC_ThemeApply()`.
  Nothing else hard-codes a colour again. Light variant later from the same table.
- Preferences: "Modern look" on/off (off = today's look), so nothing is ever lost.

## Phase 1 - quick wins (biggest change for the least work)
1. Window frame: Windows 11 rounded corners + Mica title backdrop (`DwmSetWindowAttribute`
   DWMWA_WINDOW_CORNER_PREFERENCE / DWMWA_SYSTEMBACKDROP_TYPE); title bar colour = panel colour.
2. Fonts: UI font on every panel, list, tree, status bar; code font + extra line spacing in the editor
   (SCI_SETEXTRAASCENT / SCI_SETEXTRADESCENT).
3. Spacing: row heights, padding in Procedures / Explorer / Linter / Find lists; panel header bars.
4. Editor polish: softer current-line band, thin indent guides, rounded find/highlight boxes
   (INDIC_ROUNDBOX), gutter without the grey slab, caret in the accent colour.

## Phase 2 - the modern frame
5. Tab bar (TabBarGadget is already custom-drawn): flat tabs, accent underline on the active one,
   close (x) only on hover, a dot for "modified", file-type icon.
6. Toolbar: compact, one row, grouped; big green Run / Debug / Stop on the right; a
   "Search everywhere" box in the middle (opens the Command Palette - Ctrl+Shift+P - and file/procedure search).
7. Tool-window strips: thin icon strips down the left and right edges (Procedures, Explorer, Variables,
   Templates | Linter, Find, Console, Log). Click = show/hide its panel; uses the existing slot docking.
8. Status bar: flat, clickable segments - Ln/Col, tab size, encoding, Linter count (opens the Linter),
   compiler + backend, E-PBIde version.

## Phase 3 - one feel everywhere
9. ZC dialog/message box in the theme (replaces MessageRequester - already on the to-do list).
10. Preferences restyled: left list of sections + search box.
11. Every ZC tool window (Garbage Cleaner, Flow Chart, Lint Preview ...) uses ZC_Theme.

## Phase 4 - later, if wanted
12. WebView panels where HTML clearly wins (Flow Chart, Linter, Find results, a Welcome page with
    recent files and the 90+ additions).
13. Light theme from the same ZC_Theme table.

## Order and size
| Phase | Effort | Risk | Shows in a video |
|---|---|---|---|
| 0 foundation | small | none | - |
| 1 quick wins | 1-2 days | low | a lot |
| 2 frame | 3-5 days | medium (tab bar, docking) | the "new IDE" moment |
| 3 one feel | 2-3 days | low | polish |
| 4 later | open | medium | wow |

Rule for every step: rebuild, compare with "Modern look" off, Zeb approves the look before the next step.
