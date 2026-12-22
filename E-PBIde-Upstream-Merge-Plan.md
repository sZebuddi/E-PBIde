# E-PBIde - upstream merge plan (devel d6bf109 -> a4b341b)
Zeb & Claude - 16/12/2026 02:28 UK. To be done in the next session (Claude Code). [ZC-Merge2]

## Where we stand
- `purebasic-devel-merged` = fantaisie-software/purebasic devel **d6bf109** (18 Nov 2026) + all ZC work
  (see CHANGES-DarkMode.txt, "Merged with the official PureBasic source of 18 Nov 2026").
- Upstream devel is now **a4b341b** (11 Dec 2026): **66 commits** newer.
- Checked 16/12/2026 against the files on Z: (109 changed code files, not counting docs / catalogs):

| Result | Files |
|---|---|
| Untouched by us - take upstream as it is | 47 |
| Changed by us - git merge-file merges them with no conflict | 36 |
| Changed by us - need hand work | 26 files, 67 conflict spots |

## What upstream brings
- **#579 EnableExplicit for the whole IDE and debugger** + the bugs it found (debugger overwrote the default
  source path; Find in Files flushed events every character; ...). 109 files.
- **#578** buffer overruns / misparses fixed in the source scanner and highlighting.
- New: Debugger "View String" tab (#553), optional save-time editor behaviours (#387), tools panel width per
  tool (#548), PB_TOOL_EditorList tool variable (#583), SpiderBasic help tool (#582).
- Fixes: debugger window positions (#421, #610), selection repeat around `*` (#420), Form Designer DPI + tab
  indentation (#609, #598), File Viewer editable (#575), instance check with UTF-8 paths (#574), shortcuts lost
  on mouse drag on Linux (#564), fold on `;{...}` comments (#563), clear marks on source change (#562),
  per-monitor DPI compiler default (#561), help tool links / umlauts (#572, #600), Edit Help Source Path (#557),
  API functions returning negative ints on 64-bit.
- Restructure: all includes moved to **PureBasicIDE\PureBasicIncludes.pb** and **PureBasicDebugger\DebuggerIncludes.pb**;
  PureUnit unit tests (#547).
- Ours, now upstream: **#559** faster loading / list refills / tab changes, **#592** Toolbar icon path,
  **#595** RunOnce ~30 s start delay. Where upstream's version differs from ours, take upstream's (it is the
  reviewed one) unless ours has more in it - then keep ours and note why.
- Docs: 77 files (help, SpiderBasic, French / German). The 5 `Documentation\Catalogs\...\Editor.catalog` files
  changed too - check them against any ZC strings we added.

## EnableExplicit - Zeb chose B (16/12/2026): our code must comply, as the Linter rules require
Upstream's PureBasicIncludes.pb has `EnableExplicit` before every include; our PureBasic.pb runs with
`DisableExplicit`, so every ZC_*.pb would now be compiled under EnableExplicit.
- **A - quick:** take upstream as it is, put `DisableExplicit` / `EnableExplicit` around our ZC includes
  (marked [ZC-Merge2]), fix our files later.
- **B - proper:** make our ZC files pass EnableExplicit now (declare every variable). More work, finds real bugs,
  and every later merge is easier.

## Steps
1. Copy `purebasic-devel-merged` to a new folder (e.g. `purebasic-devel-merged2`); the old one stays as it is until
   the new one is built and tested. Point its ZC_BuildSetup.prefs Home / BuildDarkIDE.path at the new folder.
   (If the GitHub repo with upstream history exists by then, do it there as a branch + `git merge` instead.)
2. Get upstream a4b341b (clone, or the zip of the devel branch) and the base d6bf109.
3. The 47 untouched files: copy upstream's over ours. Add the new files (list below).
4. The 36 clean files: 3-way merge (base d6bf109, ours, upstream) - `git merge-file` - check each result.
5. The 26 conflict files (table below): merge by hand, keep every [ZC-...] change, mark the merge points
   [ZC-Merge2]. PureBasic.pb: our includes move into PureBasicIncludes.pb (ZC files at the end, after
   upstream's), keep our own start-up code in PureBasic.pb.
6. EnableExplicit (B) - also the Linter's own test:
   a. Before compiling, run the E-PBIde Linter (and pb_lint if available) over every ZC_*.pb / ZC change and save
      its undeclared-variable notes to `_ZCTest\Explicit-Linter.txt`.
   b. Compile with EnableExplicit on; save the compiler's "variables have to be declared" errors to
      `_ZCTest\Explicit-Compiler.txt` (keep fixing and recompiling until none are left - log every round).
   c. Compare: compiler errors the Linter missed = Linter bugs (false negatives); Linter notes the compiler didn't
      need = false positives. Fix the Linter for both before the release; note the results in CHANGES-DarkMode.txt.
   d. Declare with the ZC style (Protected / Global / Define, type letter names); mark [ZC-Explicit].
7. Compile-check the IDE (`/CHECK /THREAD`) and the debugger; then Zeb builds with the Builder and tests:
   Linter, Code Styler, Flow Chart, Variable Viewer, Find / Grep, Preferences, the Debugger (new View String tab).
8. Run upstream's unit tests (PureBasicIDE\UnitTests\README.md) if they build with our changes.
9. CHANGES-DarkMode.txt: a "Merged with the official PureBasic source of 11 Dec 2026" section like the 20 Nov one;
   E-PBIde-Additions.md; version +1 (1.2.6). Then copy the fixes into purebasic-dev-hybrid.

## The 26 conflict files (most spots first)
| File | Conflict spots | Our [ZC-] marks |
|---|---|---|
| `IDE/FormDesigner/helpingfunctions.pb` | 12 | 45 |
| `IDE/PureBasic.pb` | 9 | 283 |
| `IDE/ScintillaHighlighting.pb` | 5 | 253 |
| `IDE/FormDesigner/grid.pbi` | 3 | 61 |
| `IDE/Preferences.pb` | 3 | 523 |
| `IDE/ProjectManagement.pb` | 3 | 31 |
| `IDE/SourceManagement.pb` | 3 | 105 |
| `IDE/ToolsPanel.pb` | 3 | 18 |
| `IDE/WindowsMisc.pb` | 3 | 32 |
| `Debugger/StandaloneDebugger.pb` | 2 | 35 |
| `Debugger/Standalone_Preferences.pb` | 2 | 10 |
| `Debugger/VariableDebug.pb` | 2 | 10 |
| `IDE/EditHistory.pb` | 2 | 6 |
| `IDE/Issues.pb` | 2 | 7 |
| `IDE/VariableViewer.pb` | 2 | 640 |
| `Debugger/DebuggerCommon.pb` | 1 | 8 |
| `Debugger/History.pb` | 1 | 29 |
| `Debugger/Standalone_GUI.pb` | 1 | 26 |
| `IDE/AutoComplete.pb` | 1 | 16 |
| `IDE/Common.pb` | 1 | 342 |
| `IDE/ErrorHandler.pb` | 1 | 8 |
| `IDE/FindWindow.pb` | 1 | 311 |
| `IDE/FormDesigner/mainevents.pb` | 1 | 14 |
| `IDE/ProcedureBrowser.pb` | 1 | 51 |
| `IDE/ToolbarManagement.pb` | 1 | 25 |
| `IDE/UserInterface.pb` | 1 | 361 |

## The 36 files that merge cleanly
`Debugger/Communication.pb`, `Debugger/DataBreakPoints.pb`, `Debugger/DebugOutput.pb`, `Debugger/LibraryViewer.pb`, `Debugger/MemoryViewer.pb`, `Debugger/Profiler.pb`, `Debugger/Standalone_Common.pb`, `Debugger/Standalone_ScintillaStuff.pb`, `Debugger/VariableGadget.pb`, `IDE/AboutWindow.pb`, `IDE/AddHelpFiles.pb`, `IDE/AddTools.pb`, `IDE/AsciiTable.pb`, `IDE/CompilerInterface.pb`, `IDE/CompilerOptions.pb`, `IDE/CompilerWarnings.pb`, `IDE/CreateApp.pb`, `IDE/Declarations.pb`, `IDE/DiffWindow.pb`, `IDE/Explorer.pb`, `IDE/FormDesigner/FormManagement.pb`, `IDE/FormDesigner/declare.pb`, `IDE/FormDesigner/imageslistwindow.pb`, `IDE/FormDesigner/mainwindow.pb`, `IDE/GrepWindow.pb`, `IDE/HelpTool.pb`, `IDE/HighlightingFunctions.pb`, `IDE/IDEDebugger.pb`, `IDE/Language.pb`, `IDE/ShortcutManagement.pb`, `IDE/SourceParser.pb`, `IDE/StandaloneDebuggerControl.pb`, `IDE/Templates.pb`, `IDE/ThemeManagement.pb`, `IDE/UpdateCheck.pb`, `IDE/dialogs/Preferences.xml`

## The 47 untouched files (take upstream's)
`GetRequiredSize.pb`, `Debugger/AsmDebug.pb`, `Debugger/Communication_PipeUnix.pb`, `Debugger/Communication_PipeWindows.pb`, `Debugger/DebuggerGUI.pb`, `Debugger/Misc.pb`, `Debugger/Plugin_Image.pb`, `Debugger/Plugin_Xml.pb`, `Debugger/Purifier.pb`, `Debugger/WatchList.pb`, `IDE/CodeViewer.pb`, `IDE/ColorPicker.pb`, `IDE/ColorSchemes.pb`, `IDE/Commandline.pb`, `IDE/CompilerWindow.pb`, `IDE/ConstantsData.pbi`, `IDE/Debugging.pb`, `IDE/DisplayMacroError.pb`, `IDE/FileSystem.pb`, `IDE/FileViewer.pb`, `IDE/FormDesigner/codeviewer.pb`, `IDE/FormDesigner/copypaste.pb`, `IDE/FormDesigner/gadgetitemswindow.pb`, `IDE/FormDesigner/opensave.pb`, `IDE/FormDesigner/splitterwindow.pb`, `IDE/FormDesigner/undoredo.pb`, `IDE/GotoWindow.pb`, `IDE/HighlightingEngine.pb`, `IDE/IDEMisc.pb`, `IDE/LinuxDebugging.pb`, `IDE/LinuxExtensions.pb`, `IDE/LinuxMisc.pb`, `IDE/MacExtensions.pb`, `IDE/MacMisc.pb`, `IDE/Misc.pb`, `IDE/ProjectPanel.pb`, `IDE/RadixTree.pb`, `IDE/RecentFiles.pb`, `IDE/StructureFunctions.pb`, `IDE/StructureViewer.pb`, `IDE/WebView.pb`, `IDE/WindowsDebugging.pb`, `IDE/WindowsExtensions.pb`, `IDE/WindowsHelp.pb`, `IDE/tools/HighlightingDll.pb`, `Residents/Common.pb`, `Residents/JavaScript/PureBasic.pb`

## New upstream files
`Debugger/DebuggerIncludes.pb`, `Debugger/UnitTests/Communication.pb`, `Debugger/UnitTests/DebuggerTestHost.pbi`, `Debugger/UnitTests/Misc.pb`, `Debugger/UnitTests/Targets/Breakpoints.pb`, `Debugger/UnitTests/Targets/DebugOutput.pb`, `Debugger/UnitTests/Targets/RuntimeError.pb`, `Debugger/UnitTests/ViewString.pb`, `IDE/PureBasicIncludes.pb`, `IDE/UnitTests/DiffAlgorithm.pb`, `IDE/UnitTests/DiffWindow.pb`, `IDE/UnitTests/EditHistory.pb`, `IDE/UnitTests/FileSystem.pb`, `IDE/UnitTests/HelpTool.pb`, `IDE/UnitTests/HighlightingEngine.pb`, `IDE/UnitTests/HighlightingFunctions.pb`, `IDE/UnitTests/IDEMisc.pb`, `IDE/UnitTests/Language.pb`, `IDE/UnitTests/Macro.pb`, `IDE/UnitTests/Misc.pb`, `IDE/UnitTests/README.md`, `IDE/UnitTests/RadixTree.pb`, `IDE/UnitTests/ShortcutManagement.pb`, `IDE/UnitTests/SourceParser.pb`, `IDE/UnitTests/StructureFunctions.pb`, `IDE/UnitTests/Templates.pb`, `IDE/UnitTests/TestEnvironment.pbi`, `IDE/UnitTests/UpdateCheck.pb`, `IDE/UnitTests/WebView.pb`, `IDE/UnitTests/opensave.pb`

## Do first: GitHub repo with upstream history (agreed 16/12/2026)
- `sZebuddi/E-PBIde` stays **public** as it is (README, releases, install zips for testers).
- New **private** repo `sZebuddi/E-PBIde-dev`, branches each committed on top of Fantaisie's real history:

| Branch | Folder | On upstream commit |
|---|---|---|
| `upstream` | fantaisie-software/purebasic `devel`, untouched | a4b341b (update before each merge) |
| `original` | `Z:\programming\purebasic-devel` (the oldest) | edb9c0e (8 Oct 2026) |
| `main` | `Z:\programming\rust\Merged\purebasic-devel-merged` | d6bf109 (18 Nov 2026) |
| `hybrid` | `Z:\programming\rust\Merged\purebasic-dev-hybrid` | branched from `main` |

- How: clone upstream, `git checkout -b original edb9c0e`, copy the folder over the working tree, commit;
  the same for `main` on d6bf109; `hybrid` = `main` + the hybrid folder's changes. Check each with `git diff --stat`.
- `.gitignore` first: the built `PureBasic\` folder, `Build\x64\`, `*.log`, `*.prefs` (settings), `*.7z`, `*.zip`
  (PureBasic650B7.7z is 183 MB - GitHub refuses files over 100 MB), `_ZCTest\`, `New folder\`.
- Then the merge above is done as a branch from `main` (`merge-a4b341b`): `git merge upstream`, fix the
  conflicts git marks, compile-check, Zeb tests, merge into `main`. No folder copying needed.
