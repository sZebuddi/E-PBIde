# E-PBIde - the additions (quick lookup)

Written by Zeb & Claude. Kept up to date with every change.
Last updated: 03/12/2026 16:30 UK  (E-PBIde 1.2.5 in progress)

Each line gives: what it is - where to find it / its key - its file - its version.

## Editor

- **Dark mode** - the whole IDE themed dark - DarkModeLib / Module_DarkMode.pbi
- **Fuzzy AutoComplete** - finds names from the letters you type in any order - ZC_FuzzyComplete.pb - v2
- **Multi-cursor editing** - several cursors that type at once - ScintillaHighlighting.pb - v2
- **Colour swatches** - a colour shown beside RGB() / $ values - ScintillaHighlighting.pb - v1
- **Sticky procedure line** - the current procedure's name stays at the top / in the status bar - ScintillaHighlighting.pb - v2
- **Web links** - Ctrl+click a link in the editor to open it - ScintillaHighlighting.pb
- **Hover info** - tips for names, structure fields, With blocks and set values - ZC_HoverInfo.pb - v8
- **Structure peek** - a structure's fields shown on hover - ZC_HoverInfo.pb
- **Live error check** - errors found while you type, red / green status message - ZC_LiveAssist.pb - v3
- **Parameter hints** - a procedure's parameters while you type - ZC_LiveAssist.pb - v1
- **Change bars** - changed lines tinted or marked with thin bars (your choice) - ZC_LiveAssist.pb - v3
- **Minimap** - the code minimap beside the editor, with the Linter's tag colours, Highlight All ticks and yellow procedure names, their size 7 - 12 pt (Preferences > Editor); the hover preview only over the code, not the empty strip below it - ZC_Minimap.pb - v24
- **File header** - a header in new files (date, PB version, OS, user), Amended lines and the save history - ZC_FileHeader.pb - v16 (its text goes into the editor from its own buffer, so a save can no longer write junk into the header)
- **Dual view** - the same source in two views - ZC_DualView.pb - v1
- **Spell check** - comments and strings, British English: a wavy red line under misspelt words; right-click one for suggestions, Add to my words (ZC_SpellUser.txt), Ignore; Edit > Spell Check Comments turns it on / off - ZC_Spell.pb + ZC_SpellWords.txt - v2
- **Snippets with tab stops** - type a keyword then Ctrl+J (Edit > Insert Snippet); Ctrl+Alt+J (Edit > Snippets Menu, or Ctrl+J with no keyword): a menu at the cursor with a submenu per collection (Loops, Blocks, Procedures, Data, Files, Windows, Debug - [[Name]] lines in the file; the rest under Snippets); Tab / Shift+Tab move between the parts; Edit / right-click > Save Selection as Snippet... (keyword, description, collection); Edit > Edit Snippets... opens ZC_Snippets.txt (settings folder) - ZC_Snippets.pb + ZC_Snippets.xml - v8

## Navigation (right-click the word under the mouse)

- **Go to Definition** - Ctrl+F12 - ZC_Navigate.pb - v13
- **Globals in gold** - global variables coloured gold wherever they are used (not where a procedure has its own of the name; Shared ones are) - ZC_Navigate.pb (to the end of the name as written now, renamed names and the $ too - v13)
- **Use counts** - "used 5 times" / "not used" in grey at the end of each Procedure line, counted in all the program's files - on save and Ctrl+Alt+L - ZC_Navigate.pb
- **Peek Definition** - Alt+F12: the definition in a tip; click the tip to go there, Esc closes it - ZC_Navigate.pb
- **Find All References** - Shift+F12, results in the References tab - ZC_Navigate.pb
- **Rename Symbol** - Ctrl+Alt+R - ZC_Navigate.pb
- **Go Back / Go Forward** - Alt+Left / Alt+Right - ZC_Navigate.pb
- **Go to Symbol** - Ctrl+Alt+T (the "symbols" window) - ZC_Navigate.pb + ZC_Navigate.xml
- **Highlight All** - Ctrl+Alt+H: every copy in the file and on the minimap; again to clear - ZC_Navigate.pb
- **Find in Files** for the word - right-click - ZC_Navigate.pb
- **Include trail** - with no project, files in the same folder (and the one above) that include the active file are searched too, with everything they include - Go to Definition, References, Rename, Peek - ProcedureBrowser.pb
- **More ▸** - Flow Chart from here, Structure Viewer, Add to Watchlist, Show in Variable panel, Open Include, Copy Name, Search the forum - ZC_Navigate.pb
- On a keyword (Wend, If ...) the word items are greyed out; Structure Viewer only for a structure, interface or constant it has
- (Help is F1, for the word at the cursor - no longer in the right-click menu)

## Code tools

- **Extract Procedure** - Ctrl+Alt+E, Edit menu / right-click: the selected lines become a new procedure (parameters and return value worked out), a call in their place - ZC_Extract.pb - v3
- **Replace in Files** - Ctrl+Shift+H, Edit menu: across the program's files or a folder (subfolders, *.pb;*.pbi;*.pbf), match case / whole words / regex; a ticked preview of every line (now / becomes), double-click to go; open files changed in their editor (Undo), disk files written with a .bak copy - ZC_ReplaceFiles.pb + .xml - v4
- **Code Styler** - Ctrl+Shift+Y: renames to your naming style plus layout (one file or the whole project) - ZC_CodeStyle.pb / ZC_CodeStyleProject.pbi / ZC_CodeStyle.xml - v44
- **Format Code** - Ctrl+Alt+F, Edit menu: layout only, nothing renamed, its own options and profile (ZC_CodeFormat.prefs), its own windows without the names list - ZC_CodeFormat.pb - v2
- **Linter / Rules checker** - Ctrl+Alt+L: tags Leak / Risk / Clash / Advisory / Style / Speed, each with its own colour and underline; unused code greyed out (a variable never used, a whole procedure never called) - ZC_Rules.pb; a constant PureBasic already has: Advisory "constant already defined in the residents" ; lists / arrays / maps named by their kind (gll_ ll_, garr_ arr_, gmp_ mp_) ; Debug "text" + (maths) -> a [Risk], it won't compile -> consider Str() (rule 15); every file checked in full except the IDE's own source (was: files indented with spaces skipped); more than 5 space-indented lines: one note for the file; PeekS / PokeS not flagged as slow; light bulbs in the margin (red / amber / blue), their size Small / Medium / Large in Preferences > Editor, in their own margin beside the code; a grey bulb on a fold line with notes inside its block; Speed notes only where they can matter - the loop's likely size decides (a For to a fixed number up to 1000: no note; a string's length / a variable: **[Speed?] teal "unsure"**; files / lists / databases / folders / loops inside loops: Speed), one note per name per loop "(n places)"; the issues colour 5 lines now (marker 10 is the teal bulb) - v28
- **Linter list** - a sortable list with a filter, in the Linter tab, double-click to go - ZC_LintView.pb - v12
- **Linter quick fixes** - right-click a note: Fix it (prefix rename, return type, tabs, CallDebugger, Debug maths -> Str(), EnableExplicit, Garbage Cleaner, clash rename) / Ignore on this line (; lint-ok) / Go to the line - ZC_LintView.pb ; a one-line fix shows the line before and after first; Indent the whole file with tabs (one undo step); a name clash offers a new name (serverID -> iServerID, httpRequest$ -> sHttpRequest$) - v17
- **Light bulb (Quick Fix)** - Ctrl+. (Edit > Quick Fix) on a line with a Linter note: its fixes at the cursor, Ignore on this line, Check again; click a Linter arrow in the margin for the same menu (their own margin, so a plain click on any line); the status bar shows a light bulb when the cursor is on a noted line - ZC_QuickFix.pb - v3; on a fold line it also lists the notes inside (Line n ... -> go there, unfolded) ; the teal [Speed?] bulb too - v4
- **Show the faster way** - right-click a [Speed] note in the Linter list: the loop now and the faster way side by side (Peek/Poke -> a typed pointer, DialogGadget() looked up once, string + -> the StringBuilder), Apply writes it in as one undo step; when it can't be done safely it says why and shows an example - ZC_LintPreview.pb / .xml; not for PeekS / PokeS; the StringBuilder rewrite fixed - v4 ([Speed?] notes too; the Peek / Poke rewrite reads the name right)
- **Garbage Cleaner** - Ctrl+Alt+G: writes the missing Free...() lines the Linter finds, after showing them - ZC_Cleanup.pb - v3
- **Translate Strings and Comments** - Tools menu, with a File filter, timers, 2000 rows at a time (◀ ▶) - ZC_Translate.pb + ZC_Translate.xml - v10
- **Flow Chart** - Ctrl+Shift+G; Flow Chart at Variable Ctrl+Shift+J; follows the debugger - ZC_FlowChart.pb - v19 (v16 the view stays still while the whole chart is in view; v17 the zoom %; v18 / v19 fewer direction arrows - a quarter of before)
- **Flow Chart Web view** - the Web button in the Flow Chart window: the chart drawn by a WebView (SVG) - smooth zoom / pan, sharp at any size, click = show in editor, double-click = go into; Fit / 100% / Top / Legend / F5 / F11 / Backspace / Esc work there; the map and the debugger trace still use the canvas (stage 1 of 3) - ZC_FlowChart.pb + ZC_FlowPresent.html - v14 ; v15: the debugger's trace shown in it (the shape lit up and bigger, the way it came green / red / cyan, older steps fading, the "2/4" step circle) and the Web button remembered
- **Flow Chart Presentation view** - Present button / F11 in the Flow Chart: the chart as a glowing, animated SVG in a full-screen WebView (zoom, pan, Tour, Clean mode for a background, Save SVG / 4K PNG; click = show in editor, double-click = go into) - ZC_FlowChart.pb + ZC_FlowPresent.html - v13
- **Flow Chart docked** in the Tools panel - ZC_FlowDock.pb - v2
- **Help Files open PDFs** - Help > Help Files: a .pdf / .html in PureBasic's Help folder (E-PBIde-Guide.pdf, ZCStudio_Designer_Guide.pdf ...) opens in your PDF reader / browser (was the IDE's file viewer) - AddHelpFiles.pb [ZC-HelpPdf]
- **Report a Problem** - Help > Report a Problem...: a report ready to paste (versions, OS, screens, folders, last crash) - Copy / Open Settings Folder - ZC_Report.pb + .xml [ZC-Report] [ZC-CrashLog] - v1
- **E-PBIde update check** - the PureBasic update check also looks at version.txt on github.com/sZebuddi/E-PBIde and offers the download page - UpdateCheck.pb [ZC-EPBUpdate]
- **Call Map** - ZC_CallMap.pb + ZC_CallMap.xml - v3
- **Command Palette** - Ctrl+Shift+P - ZC_Palette.pb - v4
- **Dialog XML Preview** - ZC_XmlPreview.pb - v3
- **Advanced C Options** - Compiler > Advanced C Options... (F5 in its window = Run): runs gcc / ar / polink / lld-link / pbcompilerc / clang steps with your own flags - C libs and DLLs for ImportC / OpenLibrary, your own gcc flags on PureBasic's generated C, debug builds with PDB files; built-in presets, your own saved when a run ends OK; each preset remembers its input files; Windows only; Builder tick box - ZC_Toolchain.pb + ZC_Toolchain.xml - v2.3 (v1 from ZC Studio Toolchain 2.9; v2 input files per preset; v2.1 the warning says it is for advanced users; v2.2 the warning at the first open after each IDE start, in its own window, until "don't show this again" is ticked; v2.3 its text box sized to fit the text) - guide: Help\E-PBIde_Advanced_C_Options_Guide.pdf (Help > Help Files)
- **ZC Studio Designer link** - Tools > ZC Studio GUI Designer... (was GUI Builder...): starts ZC Studio Designer (ZCStudio_Designer.exe, its own program in programming\ZC_GUIBuilder - asked for once; a saved path to the old ZC_GUIBuilder.exe moves to the new exe by itself); its Generate opens the new .pb in the IDE - ZC_GUIBuilderLink.pb (v2, 28/11/2026)
- **Trace** - Shift+F8 (F8 = Step) - [ZC-Trace]

## Panels and layout

- **Panel zones** - slot docking: Left / Right / Bottom chosen in Preferences - ZC_Zones.pb - v2
- **Log tabs** - Log | Linter | Console | References as tabs - ZC_LogTabs.pb; the tab with new results comes forward by itself (Find All and debugger messages -> Log, Run Linter -> Linter, Find All References -> References) - v7
- **Console** - a real console (cmd, PowerShell option; Linux: your shell) in the log's place - ZC_Console.pb - v5
- **Variable panel** - variables beside the editor; all of it (background, title, legend) in the Tools panel colours [ZC-VarPanelColors]; a name's syntax colour only when it reads on that background [ZC-VarReadable] - VariableViewer.pb
- **Procedure Browser filter** - plain text, * ? wildcards, or a regex (Regex tick box) - ProcedureBrowser.pb - v1
- **Explorer search** - regex search + Open in Explorer panel, Copy Path / Insert Path at Cursor - ZC_ExpSearch.pb - v5
- **Explorer shell menu** - the Windows right-click menu in the Explorer panel - ZC_ExpShellMenu.pb - v2
- **Module templates** - Templates panel: a folder per module with XIncludeFile, UseModule and each procedure - ZC_ModuleTemplates.pb
- **Toolbar** - ZC_Toolbar.pb - long German / French texts under the icons go onto two lines - v2
- **Help tool** - HelpTool.pb - v1

## Settings

- **Portable mode** - start E-PBIde with /PORTABLE: all its settings (PureBasic's and the additions' own files) stay in the program folder, nothing in %APPDATA% - sZC_SettingsPath() in PureBasicConfigPath.pb [ZC-Portable]
- **Decimal + hex in the debugger** - Preferences > Debugger > Variable Viewer: "Decimal and hex together" shows 255 ($FF) - DebuggerCommon.pb sZC_VarInt(), VariableGadget.pb [ZC-HexBoth]
- **Modern toolbar icons** - right-click the toolbar / Preferences > Toolbar: Classic or Modern (Windows' icon font, sharp at any size) - ZC_Toolbar.pb v3 [ZC-TbModern]
- **ZC Vector toolbar icons** - right-click the toolbar / Preferences > Toolbar: ZC Vector (our own colour icons, sharp at any size) - ZC_TbIcons.pbi v2, ZC_Toolbar.pb v4 [ZC-TbVector]
- **Menu icons match the toolbar** - the main menu shows the Modern / ZC Vector icons too, follows the toolbar style - ZC_Toolbar.pb v5, ToolbarManagement.pb [ZC-TbMenuIcons]
- **An icon for every menu item** - 91 more ZC Vector icons (118 in all), main and right-click menus - ZC_TbIcons.pbi v2, ZC_Toolbar.pb v6, UserInterface.pb [ZC-TbMenuIcons2]
- **Tool icons** - your Configure Tools entries show their program's icon in the Tools menu - ZC_Toolbar.pb v7, AddTools.pb [ZC-ToolIcons]
- **Fonts page** - Preferences > Editor > Fonts: every font in one place, each with a sample (name and size in that font): Editor, Flow chart, Tools panel, Variable panel, Linter notes, Debug output, Menu, Toolbar, Windows - Preferences.pb, dialogs\Preferences.xml [ZC-FontsPage] [ZC-FontSample] (1.2.3)
- **Global font** - the Fonts page's first row: one font and size for every row (ticked: the Code rows too) [ZC-FontsAll] (1.2.3)
- **Menu font** - the drop-down menus and the menu bar (File, Edit ...) in their own font, Alt+letters still work (dark mode) - Preferences.pb, Module_DarkMode.pbi 0.3.5 [ZC-MenuFontOwn] [ZC-MenuBarFont] (1.2.3)
- **Toolbar font** - the text under the toolbar icons - ZC_Toolbar.pb [ZC-TbFontOwn] (1.2.3)
- **Windows font** - a font and size for the dialogs, Preferences, debugger windows and the tabs; a change reaches the open main window too, and the Preferences window never grows past the screen, with the usual font too - Preferences.pb [ZC-UIFont] [ZC-UIFontLive] [ZC-PrefFit] [ZC-PrefFitAll]
- **Quick Apply** - a font change no longer makes the Tools panels again (10 s -> 1 s); the Templates tree gets a new font when its tab is opened - ToolsPanel.pb, WindowsMisc.pb [ZC-PanelFont] [ZC-PanelFontLater] (1.2.3)
- **Its own settings folder** - %APPDATA%\E-PBIde\ (Linux / Mac: ~/.e-pbide/), so it never changes a normal PureBasic IDE's settings; the first start copies the PureBasic settings folder in - PureBasicConfigPath.pb - [ZC-OwnSettings], 28/11/2026
- **E-PBIde.prefs** - a safety copy of E-PBIde's settings beside PureBasic.prefs - Preferences.pb - [ZC-KeepPrefs]

## Languages

- **Translated menus and Preferences** - 176 E-PBIde strings in German, French, Italian, Russian and Spanish (choose the language in Preferences > General) - Catalogs\<Language>\Editor.catalog, marked [ZC-Lang] - stage 1 of 3 - list: ZC_Strings.md
- **Translated dialog windows** - 169 button / label / title texts of our 13 windows (Code Styler, Format Code, Replace in Files, Snippets, Translate, Flow Chart, Call Map, Garbage Cleaner, Go to Symbol, Command Palette, File header, Module templates, XML Preview), swapped in as each window opens - ZC_DialogLang.pb + the [ZC_Dialogs] group of each Editor.catalog - v2 - stage 2 of 3
- **Translated messages** - stage 3 of 3, under way: the messages, menus and status lines in the code of Replace in Files, Snippets, Extract Procedure, Spell check, the Linter list, the log tabs, Navigate, the Console, Garbage Cleaner, Call Map, Command Palette, XML Preview, live check, File header and Module templates (197 texts; the Linter notes stay English) - sZC_Tr() / sZC_TrF() in ZC_DialogLang.pb v3

## Building and versions

- **E_PBIde Builder** - ZC_BuildSetup.pb + ZC_BuildSetup.xml: builds the IDE, with the extras switchable per build (incl. code navigation, Extract Procedure, Snippets, Replace in Files, spell check) - v34
- **Feature switches** - each addition can be built in or left out - ZC_Features.pb
- **Version numbers** - in every addition's title bar or tooltip - ZC_Version.pbi
- **Debug / release builds** - #ZC_DebugBuild (logs, [DEBUG] in the title)
- **ZCSearch.dll** - the Rust project search (optional)

## Standalone tools (ZC_Tools folder)

- **ZC_CodeStylerTool.pb** - the Code Styler outside the IDE
- **ZC_FlowChartTool.pb** - the Flow Chart outside the IDE
- **ZC_TranslateTool.pb** - Translate outside the IDE
- **ZC_GarbageInspectorTool.pb** - the Garbage Inspector
- **ZC_IconMaker.pb** - the icon maker
