; --------------------------------------------------------------------------------------------
;  Copyright (c) Fantaisie Software. All rights reserved.
;  Dual licensed under the GPL and Fantaisie Software licenses.
;  See LICENSE and LICENSE-FANTAISIE in the project root for license information.
; --------------------------------------------------------------------------------------------
;  [ZC-Licence] MODIFIED FILE - changed by Zeb & Claude (unofficial dark-mode IDE fork, not by Fantaisie Software).
;  Based on fantaisie-software/purebasic, branch devel, commit d6bf109 of 2026-11-18 ([ZC-Merge] merged 2026-11-20, first based on edb9c0e of 2026-10-08). Last modified 2026-12-03 ([ZC-StopTree] the Templates tree emptied away from the IDE's message handling; [ZC-StopTime] each step of ShutdownIDE() and ZC_FreeAll() logged, the main window hidden before it is destroyed; [ZC-StartStopLog] start / window / closing / closed logged; [ZC-Toolchain] ZC_Toolchain.pb declared and included); before: 2026-12-01 ([ZC-MenuFontOwn] ZC_MenuFont_Apply() at start); before: 2026-11-29 ([ZC-Report] ZC_Report.pb included); 2026-11-28 ([ZC-BulbMargin] Declare ZC_Rules_SetupMargin() (was iZC_Rules_MarginWidth()); [ZC-QuickFix] ZC_QuickFix.pb included, its Declares, ZC_QF_Free() at shutdown); 2026-11-26 ([ZC-GUILink] Tools > GUI Builder; earlier: [ZC-LogTabs] ZC_LogTabs.pb, #ZC_LogTabs / #ZC_LogUnit / tab numbers; [ZC-Console] ZC_Console.pb included; 2026-11-23 [ZC-ShellMenu] ZC_ExpShellMenu.pb included; [ZC-ExpSearch] ZC_ExpSearch.pb included, freed at shutdown); 2026-11-22 ([ZC-VarFont] Variable panel font option; [ZC-LintView] Linter notes left of the log); 2026-11-22 ([ZC-LiveAssist] live check / parameter hints / change bars); 2026-11-11 ([ZC-ModTpl], [ZC-Versions]).
;  Every change is marked [ZC-...]; see CHANGES-DarkMode.txt. Changes released under the GPL v3.
; --------------------------------------------------------------------------------------------

; Change: Now *every* file in the source tree is included from this main file
; This will reduce the number of XIncludeFile's in each file, and there is no more need to check dependencies.
; Even platform specific files are always included. Whether their code is compiled
; is decided in each file.
XIncludeFile "CompilerFlags.pb"
XIncludeFile "ZC_Features.pb"	; [ZC-Features] which of our extras are built in (switched by the Build Setup app)
XIncludeFile #BuildDirectory + "BuildInfo.pb"
XIncludeFile "Common.pb"                                                    ; must be before DebuggerCommon.pb
; [ZC-LintView] added - what sits in the log's place (bottom splitter or a side) = #ZC_LogUnit
; [ZC-LogTabs] changed 24/11/2026 - with the Linter or the console: the tabs Log | Linter | Console (were splitters
; side by side, #GADGET_ZCLogPair / #GADGET_ZCConsolePair); without either: the log alone, as before
CompilerIf #ZC_Rules Or #ZC_Console Or #ZC_Navigate	; [ZC-Navigate] + the References tab
	#ZC_LogTabs = #True
	#ZC_LogUnit = #GADGET_ZCLogTabs
CompilerElse
	#ZC_LogTabs = #False
	#ZC_LogUnit = #GADGET_ErrorLog
CompilerEndIf
#ZC_LogTab_Log		= 0					; [ZC-LogTabs] the tabs' numbers: the log first,
#ZC_LogTab_Linter	= 1					; then the Linter notes (when built in),
#ZC_LogTab_Console	= 1 + #ZC_Rules		; then the console (when built in)
#ZC_LogTab_Refs		= 1 + #ZC_Rules + #ZC_Console	; [ZC-Navigate] then the References (when built in)
CompilerIf #ZC_LogTabs	; [ZC-LogJump] added 25/11/2026 - declared this early: IDEDebugger.pb and FindWindow.pb call it
	Declare	ZC_LogTabs_Show(iTab.i)		; ZC_LogTabs.pb - bring a tab forward
CompilerEndIf
XIncludeFile "DialogLibrary.pb"                                             ; dialogs (with the Dialog library) [ZC-Merge] replaces the DialogManager
XIncludeFile #DEFAULT_DebuggerSource + "DebuggerCommon.pb"                  ; must be before Declarations.pb
XIncludeFile "Declarations.pb"
XIncludeFile "Macro.pb"
XIncludeFile ".." + #Separator + "PureBasicConfigPath.pb" ; for the config directory
XIncludeFile "FormDesigner/declare.pb"

; must be here to affect all OpenWindow() calls with a macro
XIncludeFile "LinuxWindowIcon.pb"

; include the TabBarGadget. Note: It has an EnableExplicit inside
XIncludeFile "TabBarGadget.pbi"
DisableExplicit

; [ZC-DarkMode] include DarkMode.pbi and the DarkTabBack()/DarkTabText() colour macros (Windows only)
; dark theme for the Windows IDE: switched on after LoadPreferences() when
; "Enable Dark Mode appearance" is ticked in the preferences (General)
CompilerIf #CompileWindows
	XIncludeFile "Module_DarkMode.pbi"
	DisableExplicit ; the module has an EnableExplicit inside
CompilerEndIf

XIncludeFile "ZC_Version.pbi"	; [ZC-Versions] added - every version number (E-PBIde and its components), after DarkMode and Common.pb (it reads their versions)

; colours the IDE sets itself (the coloured file tabs): made dark when dark mode is on
CompilerIf #CompileWindows
	Macro DarkTabBack(Colour) : DarkMode::Shade(Colour) : EndMacro
	Macro DarkTabText(Colour) : DarkMode::Text(Colour) : EndMacro
CompilerElse
	Macro DarkTabBack(Colour) : Colour : EndMacro
	Macro DarkTabText(Colour) : Colour : EndMacro
CompilerEndIf

; [ZC-Merge] the DialogManager include was here: the official IDE now uses the Dialog library (DialogLibrary.pb)

; debugging functions and macros (mostly active in debug mode only)
XIncludeFile "WindowsDebugging.pb"
XIncludeFile "LinuxDebugging.pb"

; should be before the debugger files, as they need some of this
XIncludeFile "WindowsExtensions.pb"
XIncludeFile "LinuxExtensions.pb"
XIncludeFile "MacExtensions.pb"

; debugger external files
XIncludeFile #DEFAULT_DebuggerSource	+ "Misc.pb"
XIncludeFile #DEFAULT_DebuggerSource	+ "VariableGadget.pb"
XIncludeFile #DEFAULT_DebuggerSource	+ "Communication_PipeWindows.pb"
XIncludeFile #DEFAULT_DebuggerSource	+ "Communication_PipeUnix.pb"
XIncludeFile #DEFAULT_DebuggerSource	+ "Communication.pb"
XIncludeFile #DEFAULT_DebuggerSource	+ "DebugOutput.pb"
XIncludeFile #DEFAULT_DebuggerSource	+ "AsmDebug.pb"
XIncludeFile #DEFAULT_DebuggerSource	+ "MemoryViewer.pb"
XIncludeFile #DEFAULT_DebuggerSource	+ "VariableDebug.pb"
XIncludeFile #DEFAULT_DebuggerSource	+ "History.pb"
XIncludeFile #DEFAULT_DebuggerSource	+ "WatchList.pb"
XIncludeFile #DEFAULT_DebuggerSource	+ "DataBreakPoints.pb"
XIncludeFile #DEFAULT_DebuggerSource	+ "Profiler.pb"
XIncludeFile #DEFAULT_DebuggerSource	+ "LibraryViewer.pb"
XIncludeFile #DEFAULT_DebuggerSource	+ "Purifier.pb"
XIncludeFile #DEFAULT_DebuggerSource	+ "DebuggerGUI.pb"


; Plugins for the LibraryViewer
XIncludeFile #DEFAULT_DebuggerSource	+ "Plugin_Image.pb"
XIncludeFile #DEFAULT_DebuggerSource	+ "Plugin_Xml.pb"


; debugger ide-files
XIncludeFile "IDEDebugger.pb"

XIncludeFile "CompilerInterface.pb"
XIncludeFile "Language.pb"
XIncludeFile "ZC_DialogLang.pb"	; [ZC-DlgLang] added - our dialog windows in the IDE's language (after Language.pb: uses its LanguageFile$)
XIncludeFile "ToolbarManagement.pb"
XIncludeFile "ThemeManagement.pb"
XIncludeFile "HighlightingEngine.pb"
XIncludeFile "HighlightingFunctions.pb"
XIncludeFile "ShortcutManagement.pb"
XIncludeFile "ProjectManagement.pb"
XIncludeFile "FormDesigner/grid.pbi"
XIncludeFile "FormDesigner/undoredo.pb"
XIncludeFile "FormDesigner/helpingfunctions.pb"
XIncludeFile "FormDesigner/gadgetitemswindow.pb"
XIncludeFile "FormDesigner/imageslistwindow.pb"
XIncludeFile "FormDesigner/splitterwindow.pb"
XIncludeFile "FormDesigner/codeviewer.pb"
XIncludeFile "FormDesigner/mainevents.pb"
XIncludeFile "FormDesigner/copypaste.pb"
XIncludeFile "FormDesigner/opensave.pb"
XIncludeFile "FormDesigner/mainwindow.pb"
XIncludeFile "FormDesigner/FormManagement.pb"
XIncludeFile "ZC_FileHeader.pb" ; [ZC-FileHeader] added - must be before SourceManagement.pb
CompilerIf #ZC_Rules	; [ZC-Features]
	Declare ZC_Rules_Check()	; [ZC-Rules] added - called by SaveSourceFile(), it is in ZC_Rules.pb (included near the end)
	Declare ZC_Rules_RunNow()	; [ZC-LintKey] added - Tools > Run Linter (MainMenuEvent)
	Declare ZC_Rules_SetupMargin()	; [ZC-BulbMargin] added 28/11/2026 - the light bulbs' own margin (ScintillaHighlighting.pb) - was Declare iZC_Rules_MarginWidth() [ZC-BulbSize]
	; [ZC-LintView] added - the Linter notes beside the log, in ZC_LintView.pb (included after ZC_Rules.pb)
	; [ZC-LintList] ZC_LintView_Callback() / ZC_LintView_Setup() went (no Scintilla now: a list)
	Declare		ZC_LintView_Create()								; [ZC-LintList] once, in its tab (CreateGUI)
	Declare		ZC_LintView_Layout()								; [ZC-LintList] its gadgets laid out (ZC_LogTabs_Layout)
	Declare		ZC_LintView_Colours()								; Preferences colours / font changed
	Declare		ZC_LintView_Refresh(bForce.b = #False)			; the rows read from the active editor (#False: only if the source changed)
	; [ZC-LogTabs] ZC_LintView_Layout() / ZC_LintView_SplitMoved() went (no split now: the notes have their own tab)
	Declare		ZC_LintView_Jump(iLine.i)							; a row double-clicked: go to its line [ZC-LintList] (was its row)
	Declare		ZC_LintView_Free()								; at shutdown
	Declare		ZC_LintPreview_Open(iLine.i, sNote.s)			; [ZC-LintPreview] added 26/11/2026 - a [Speed] note: the faster way shown (ZC_LintPreview.pb)
	Declare		ZC_LintFix_Do(iMenu.i)							; [ZC-LintFix] added 25/11/2026 - the Linter list's right-click menu chosen (MainMenuEvent)
	; [ZC-QuickFix] added 28/11/2026 - the light bulb (ZC_QuickFix.pb, included after ZC_LintView.pb)
	Declare		ZC_QF_Open(iLine.i, bAtCaret.b)					; Ctrl+. / a margin arrow clicked: the menu
	Declare		ZC_QF_Do(iMenu.i)								; an item chosen from it (MainMenuEvent)
	Declare.b	bZC_QF_MarginClick(iGadget.i, iLine.i, iModifiers.i)	; SCN_MARGINCLICK
	Declare		ZC_QF_CaretHint(iGadget.i)						; SCN_UPDATEUI: the status bar light bulb
	Declare		ZC_QF_Free()									; at shutdown
CompilerEndIf
CompilerIf #ZC_LogTabs	; [ZC-LogTabs] added 24/11/2026 - the tabs Log | Linter | Console, in ZC_LogTabs.pb (included near the end)
	Declare		ZC_LogTabs_Setup()						; once, after the tabs are made (CreateGUI)
	Declare		ZC_LogTabs_Layout()						; after a resize (ResizeMainWindow)
	Declare		ZC_LogTabs_LogChanged()					; the log filled again (ErrorLog_Refresh)
	Declare		ZC_LogTabs_LinterCount(iCount.i)			; the Linter tab's title (ZC_LintView_Refresh)
CompilerEndIf
CompilerIf #ZC_Console	; [ZC-Console] added 24/11/2026 - the console in the log's place, in ZC_Console.pb (included near the end)
	Declare		ZC_Console_Create()						; once, after the Linter notes / log are made (CreateGUI)
	Declare		ZC_Console_Colours()						; Preferences colours / font changed
	Declare		ZC_Console_Layout()						; after a resize
	Declare.b	bZC_Console_MenuKey(iMenuItem.i)			; Cut / Copy / Paste / Select All while it has the keyboard (MainMenuEvent)
	Declare		ZC_Console_Free()							; at shutdown
CompilerEndIf
CompilerIf #ZC_CodeStyle	; [ZC-Format] added 25/11/2026 - Edit > Format Code, in ZC_CodeFormat.pb (included after ZC_CodeStyle.pb)
	Declare		ZC_CodeFormat()
CompilerEndIf
CompilerIf #ZC_Navigate	; [ZC-Navigate] added 24/11/2026 - code navigation, in ZC_Navigate.pb (included near the end)
	Declare		ZC_Nav_RefsCreate()						; the References tab (CreateGUI)
	Declare		ZC_Nav_RefsLayout()						; its gadgets laid out (ZC_LogTabs_Layout)
	Declare		ZC_Nav_RefsColours()						; Preferences colours / font changed
	Declare		ZC_Nav_RefGo(iRow.i)						; a References row double-clicked (#ZC_Event_NavRef)
	Declare		ZC_NavGotoDef()							; Edit > Go to Definition
	Declare		ZC_NavFindRefs()							; Edit > Find All References
	CompilerIf #ZC_Spell	; [ZC-Spell] added 25/11/2026 - ZC_Spell.pb
		Declare		ZC_Spell_Mark(iEditor.i)				; SCN_UPDATEUI: the words on screen looked up
		Declare.b	bZC_Spell_Popup(iPos.i)					; right-click on a marked word: the spelling menu
		Declare		ZC_Spell_Menu(iMenu.i)					; an item of it chosen
		Declare		ZC_Spell_Toggle()						; Edit > Spell Check Comments
		Declare.b	bZC_Spell_IsOn()						; for the menu's tick
		Declare		ZC_Spell_Free()							; at shutdown
	CompilerEndIf
	CompilerIf #ZC_ReplFiles	; [ZC-ReplFiles] added 25/11/2026
		Declare	ZC_ReplFiles()							; Edit > Replace in Files (ZC_ReplaceFiles.pb)
	CompilerEndIf
	CompilerIf #ZC_Extract	; [ZC-Extract] added 25/11/2026
		Declare	ZC_Extract()							; Edit > Extract Procedure (ZC_Extract.pb)
	CompilerEndIf
	CompilerIf #ZC_Snippets	; [ZC-Snippets] added 25/11/2026 - ZC_Snippets.pb
		Declare.b	bZC_Snip_Tab(bBack.b)					; Tab / Shift+Tab in the editor (UserInterface.pb, the Linux key handler)
		Declare		ZC_Snip_Modified(iEditor.i, iType.i, iPos.i, iLen.i)	; SCN_MODIFIED while a snippet is filled in
		Declare		ZC_Snip_CaretMoved(iEditor.i)			; [ZC-SnipLeave] SCN_UPDATEUI while a snippet is filled in
		Declare		ZC_SnipEdit()							; Edit > Edit Snippets...
		Declare		ZC_SnipInsert()							; [ZC-SnipKey] Edit > Insert Snippet (Ctrl+J)
		Declare		ZC_SnipMenu()							; [ZC-SnipGroups] Edit > Snippets Menu (Ctrl+Alt+J)
		Declare		ZC_SnipSave()							; [ZC-SnipSave] Edit > Save Selection as Snippet...
		Declare		ZC_Snip_FromMenu(iItem.i)				; [ZC-SnipKey] one picked from the snippets menu
		Declare		ZC_Snip_Free()							; at shutdown
	CompilerEndIf
	Declare		ZC_Nav_Lens()							; [ZC-Lens] how often each procedure is used (on save, Ctrl+Alt+L)
	Declare		ZC_Scope_Mark(iEditor.i)				; [ZC-ScopeColour] SCN_UPDATEUI: the Globals on screen in gold
	Declare		ZC_NavRename(sSuggest.s = "")			; Edit > Rename Symbol [ZC-LintFix] sSuggest: the new name offered (a Linter fix)
	Declare		ZC_NavBack()								; Edit > Go Back
	Declare		ZC_NavForward()							; Edit > Go Forward
	Declare		ZC_NavSymbols()							; Edit > Go to Symbol
	Declare		ZC_Nav_Free()								; at shutdown
	Declare		ZC_Nav_PopupPrepare()						; [ZC-NavMenu] the right-click menu: its items say the word under the mouse
	Declare		ZC_NavPeek()								; [ZC-NavMenu] Peek Definition
	Declare		ZC_NavHighlight()							; [ZC-NavMenu] Highlight All
	Declare		ZC_NavFindWord()							; [ZC-NavMenu] right-click: Find in Files
	Declare		ZC_NavFlow()								; [ZC-NavMenu] right-click > More ...
	Declare		ZC_NavStructure()
	Declare		ZC_NavAddWatch()
	Declare		ZC_NavShowVar()
	Declare		ZC_NavOpenInclude()
	Declare		ZC_NavCopyName()
	Declare		ZC_NavSearchForum()
CompilerEndIf
CompilerIf #ZC_CallMap	; [ZC-Features]
	Declare ZC_CallMapOpen()	; [ZC-CallMap] added - called by MainMenuEvent() (UserInterface.pb), it is in ZC_CallMap.pb (included near the end)
	Declare ZC_CallMap_Close()	; [ZC-CallMap] added - at shutdown
CompilerEndIf
CompilerIf #ZC_Cleanup And #ZC_Rules	; [ZC-Features]
	Declare ZC_CleanupOpen()	; [ZC-Cleanup] added - called by MainMenuEvent() (UserInterface.pb), it is in ZC_Cleanup.pb (included near the end)
	Declare ZC_Cleanup_Close()	; [ZC-Cleanup] added - at shutdown
CompilerEndIf
CompilerIf #ZC_XmlPreview	; [ZC-Features]
	Declare ZC_XmlPreviewOpen()	; [ZC-XmlPreview] added - called by MainMenuEvent() (UserInterface.pb), it is in ZC_XmlPreview.pb (included near the end)
CompilerEndIf
Declare ZC_ReportOpen()	; [ZC-Report] added 29/11/2026 - called by MainMenuEvent() (UserInterface.pb), it is in ZC_Report.pb (included near the end)
CompilerIf #ZC_Toolchain And #CompileWindows	; [ZC-Toolchain] added 03/12/2026
	Declare ZC_ToolchainOpen()	; [ZC-Toolchain] called by MainMenuEvent() (UserInterface.pb), it is in ZC_Toolchain.pb (included near the end)
CompilerEndIf
Declare ZC_GUIBuilderOpen()	; [ZC-GUILink] added 26/11/2026 - called by MainMenuEvent() (UserInterface.pb), it is in ZC_GUIBuilderLink.pb (included near the end)
CompilerIf #ZC_Palette	; [ZC-Features]
	Declare ZC_PaletteOpen()	; [ZC-Palette] added - called by MainMenuEvent() (UserInterface.pb), it is in ZC_Palette.pb (included near the end)
CompilerEndIf
XIncludeFile "SourceManagement.pb"
XIncludeFile "ZC_DualView.pb" ; [ZC-DualView] added - split view, after SourceManagement.pb (uses VisibleScintillaGadget)
XIncludeFile "SourceParser.pb"
XIncludeFile "ZC_HoverInfo.pb" ; [ZC-HoverInfo] added - the tip for the word under the mouse, after SourceParser.pb and HighlightingFunctions.pb
XIncludeFile "ZC_LiveAssist.pb"	; [ZC-LiveAssist] added - live error check, parameter hints, change bars (each CompilerIf'd inside)
XIncludeFile "UserInterface.pb"
XIncludeFile "Misc.pb"
XIncludeFile "FileSystem.pb"
XIncludeFile "IDEMisc.pb"
XIncludeFile "RecentFiles.pb"
XIncludeFile "AddTools.pb"
XIncludeFile "AboutWindow.pb"
XIncludeFile "FileViewer.pb"
XIncludeFile "GotoWindow.pb"
XIncludeFile "StructureViewer.pb"
XIncludeFile "StructureFunctions.pb"
XIncludeFile "FindWindow.pb"
XIncludeFile "GrepWindow.pb"
XIncludeFile "CompilerWindow.pb"
XIncludeFile "CompilerWarnings.pb"
XIncludeFile "CompilerOptions.pb"
XIncludeFile "AddHelpFiles.pb"
XIncludeFile "ColorSchemes.pb"
XIncludeFile "AutoComplete.pb"
XIncludeFile "Preferences.pb"
XIncludeFile "Preferences.pb"
XIncludeFile "StandaloneDebuggerControl.pb"
XIncludeFile "ErrorHandler.pb"
XIncludeFile "Commandline.pb"
XIncludeFile "DiffAlgorithm.pb"
XIncludeFile "DiffWindow.pb"
XIncludeFile "EditHistory.pb"
XIncludeFile "UpdateCheck.pb"
XIncludeFile "RadixTree.pb"

CompilerIf #SpiderBasic
	XIncludeFile "CreateApp.pb"
CompilerEndIf

; toolspanel plugins
XIncludeFile "AsciiTable.pb"
XIncludeFile "Explorer.pb"
XIncludeFile "ZC_ExpSearch.pb"	; [ZC-ExpSearch] [ZC-ExpOpen] added - the Explorer's regex search + Open in Explorer panel (after Explorer.pb: uses its globals)

CompilerIf #ZC_ShellMenu And #CompileWindows	; [ZC-ShellMenu] added 23/11/2026
	XIncludeFile "ZC_ExpShellMenu.pb"		; the Windows shell's right-click menu in the Explorer panel (after ZC_ExpSearch.pb: uses its menu procedures)
CompilerEndIf
XIncludeFile "ProjectPanel.pb"
XIncludeFile "ColorPicker.pb"
XIncludeFile "ProcedureBrowser.pb"
XIncludeFile "VariableViewer.pb"
XIncludeFile "ZC_Zones.pb"	; [ZC-LogZone] added - the side zones (error log Left / Right), after VariableViewer.pb (uses its dock layout)
XIncludeFile "ZC_TbIcons.pbi"		; [ZC-TbVector] added 30/11/2026 - our own vector toolbar icons (the "ZC Vector" style), used by ZC_Toolbar.pb
XIncludeFile "ZC_Toolbar.pb"; [ZC-Toolbar] added - our own toolbar (Top / Bottom / Left / Right, icon size, text), after ZC_Zones.pb
CompilerIf #CompileLinuxGtk2 = 0 ; WebViewGadget needs webkit2gtk, which is GTK3 only and aborts a GTK2 process at startup
  XIncludeFile "HelpTool.pb"
CompilerEndIf
XIncludeFile "Issues.pb"

CompilerIf #SpiderBasic
	XIncludeFile "WebView.pb"
CompilerEndIf

; windows specific
XIncludeFile "WindowsMisc.pb"
XIncludeFile "WindowsHelp.pb"

; linux specific
XIncludeFile "LinuxMisc.pb"

; macos specific
XIncludeFile "MacMisc.pb"

; highlighting files
XIncludeFile "ScintillaHighlighting.pb"
CompilerIf #ZC_Minimap	; [ZC-Features]
	XIncludeFile "ZC_Minimap.pb"	; [ZC-Minimap] added - the code minimap beside the editor (after ScintillaHighlighting.pb: uses its editor messages)
CompilerEndIf
XIncludeFile "CodeViewer.pb"
XIncludeFile "DisplayMacroError.pb"
XIncludeFile "Templates.pb"

CompilerIf #ZC_ModTemplates	; [ZC-Features]
	XIncludeFile "ZC_ModuleTemplates.pb"	; [ZC-ModTpl] added - your modules in the Templates panel, after Templates.pb (uses its list and tree)
CompilerEndIf

XIncludeFile "ToolsPanel.pb"

CompilerIf #ZC_FlowChart	; [ZC-Features]
	XIncludeFile "ZC_FlowChart.pb"	; [ZC-FlowChart] added - Tools > Flow Chart, after ToolsPanel.pb (uses sZC_FileKey() from ProcedureBrowser.pb)
	ZCFlow::gpCatchXML = @iZC_DlgLang_CatchXML()	; [ZC-DlgLang] added - the Flow Chart window in the IDE's language
CompilerEndIf
CompilerIf #ZC_FlowChart And #ZC_FlowDock	; [ZC-Features]
	XIncludeFile "ZC_FlowDock.pb"	; [ZC-FlowDock] added - the Flow Chart docked in the Tools panel (after ZC_FlowChart.pb and ToolsPanel.pb)
CompilerEndIf

CompilerIf #ZC_CodeStyleCore	; [ZC-Features] the Code Styler, or Translate which uses its tokenizer
	XIncludeFile "ZC_CodeStyle.pb"	; [ZC-CodeStyle] added - Edit > Apply My Code Style (last: uses the Compare window, the panels ...)
CompilerEndIf
CompilerIf #ZC_CodeStyle		; [ZC-Format] added 25/11/2026
	XIncludeFile "ZC_CodeFormat.pb"	; Edit > Format Code: the Code Styler with a layout-only profile (no renaming)
CompilerEndIf

CompilerIf #ZC_Translate		; [ZC-Features]
	XIncludeFile "ZC_Translate.pb"	; [ZC-Translate] added - Tools > Translate Strings and Comments (uses ZC_CodeStyle.pb's tokenizer)
CompilerEndIf

CompilerIf #ZC_Rules		; [ZC-Features]
	XIncludeFile "ZC_Rules.pb"	; [ZC-Rules] added - checks Zeb's code rules on save (after ZC_CodeStyle.pb: uses its PureBasic names list)
	XIncludeFile "ZC_LintView.pb"	; [ZC-LintView] added - the Linter notes left of the log (after ZC_Rules.pb: uses its markers, colours and levels)
	XIncludeFile "ZC_LintPreview.pb"	; [ZC-LintPreview] added 26/11/2026 - "Show the faster way..." for a [Speed] note (after ZC_LintView.pb: uses its line tools)
	XIncludeFile "ZC_QuickFix.pb"	; [ZC-QuickFix] added 28/11/2026 - the light bulb: Ctrl+. / the margin arrows (after ZC_LintView.pb: uses its fixes)
CompilerEndIf
CompilerIf #ZC_Console		; [ZC-Console] added 24/11/2026
	XIncludeFile "ZC_Console.pb"	; the console (cmd / PowerShell / $SHELL) [ZC-LogTabs] in its own tab
CompilerEndIf
CompilerIf #ZC_LogTabs		; [ZC-LogTabs] added 24/11/2026
	XIncludeFile "ZC_LogTabs.pb"	; the tabs Log | Linter | Console in the log's place
CompilerEndIf
CompilerIf #ZC_Navigate	; [ZC-Navigate] added 24/11/2026
	XIncludeFile "ZC_Navigate.pb"	; Go to Definition / References / Rename / Back / Go to Symbol (after ProcedureBrowser.pb: uses its file list)
CompilerEndIf
CompilerIf #ZC_Spell	; [ZC-Spell] added 25/11/2026
	XIncludeFile "ZC_Spell.pb"	; spell check in comments and strings (word list: ZC_SpellWords.txt, IncludeBinary)
CompilerEndIf
CompilerIf #ZC_ReplFiles	; [ZC-ReplFiles] added 25/11/2026
	XIncludeFile "ZC_ReplaceFiles.pb"	; Edit > Replace in Files (after ZC_Navigate.pb: uses its file list and Go)
CompilerEndIf
CompilerIf #ZC_Snippets	; [ZC-Snippets] added 25/11/2026
	XIncludeFile "ZC_Snippets.pb"	; snippets with tab stops (after ZC_Navigate.pb: uses its name check)
CompilerEndIf
CompilerIf #ZC_Extract	; [ZC-Extract] added 25/11/2026
	XIncludeFile "ZC_Extract.pb"	; Edit > Extract Procedure (after ZC_Navigate.pb and ZC_Rules.pb: uses their helpers)
CompilerEndIf

CompilerIf #ZC_Palette		; [ZC-Features]
	XIncludeFile "ZC_Palette.pb"	; [ZC-Palette] added - Edit > Command Palette (after ShortcutManagement.pb and UserInterface.pb: uses their lists)
CompilerEndIf

CompilerIf #ZC_XmlPreview	; [ZC-Features]
	XIncludeFile "ZC_XmlPreview.pb"	; [ZC-XmlPreview] added - Tools > Dialog XML Preview
CompilerEndIf

CompilerIf #ZC_Toolchain And #CompileWindows	; [ZC-Toolchain] added 03/12/2026
	XIncludeFile "ZC_Toolchain.pb"	; [ZC-Toolchain] Compiler > Advanced C Options (+ ZC_Toolchain.xml)
CompilerEndIf

XIncludeFile "ZC_GUIBuilderLink.pb"	; [ZC-GUILink] added 26/11/2026 - Tools > GUI Builder... (starts ZC GUI Builder, its own program)
XIncludeFile "ZC_Report.pb"	; [ZC-Report] added 29/11/2026 - Help > Report a Problem... (+ ZC_Report.xml; after ZC_FlowChart.pb: shows its version)

CompilerIf #ZC_CallMap		; [ZC-Features]
	XIncludeFile "ZC_CallMap.pb"	; [ZC-CallMap] added - Tools > Call Map (+ ZC_CallMap.xml)
CompilerEndIf

CompilerIf #ZC_Cleanup And #ZC_Rules	; [ZC-Features]
	XIncludeFile "ZC_Cleanup.pb"	; [ZC-Cleanup] added - Tools > Garbage Cleaner (+ ZC_Cleanup.xml; after ZC_Rules.pb and ZC_Minimap.pb: uses both)
CompilerEndIf

; crossplatform debugging helpers
XIncludeFile "Debugging.pb"

;W__time.q = ElapsedMilliseconds()

;- Editor Start

; This must be before anything else, as it affects path settings and such
;

ParseCommandline()

ZC_StartStopLog("started")		; [ZC-StartStopLog] added 03/12/2026 (only while ZC_StartStop.log exists next to PureBasic.exe)

If CommandlineBuild
	OpenConsole()
EndIf

If OSStartupCode() = 0
	End
EndIf

InitToolbar()       ; must be before LoadPreferences() !

InitSyntaxCheckArrays() ; must be before LoadPreferences() ! (as it calls BuildFoldingVT() which needs this)

LoadPreferences()

; [ZC-DarkMode] switch dark mode on straight after the preferences are loaded
CompilerIf #CompileWindows
	
	; must be before the first window (splash screen) opens
	If DisplayDarkMode
		DarkMode::Enable()
	EndIf
	
	; [ZC-Centre] requesters (MessageRequester, Open/Save, Font...) open centred on the IDE window
	
	DarkMode::CentreRequesters()
CompilerEndIf

CompilerIf #CompileMac
	
	; Avoid to be run from the image disk, as some feature won't work.
	;
	If FindString(LCase(PureBasicPath$), "/apptranslocation/")
		MessageRequester("Error", #ProductName$ + " can't be run directly from the dmg disk, it needs to be drag'n'dropped in Application or in any other place.", #FLAG_Error)
		
		OSEndCode()
		End 1
	EndIf
	
CompilerEndIf

CompilerIf #CompileMac
	
	If OSVersion() >= #PB_OS_MacOSX_10_14
		
		; Force Appearance Aqua
		If Not DisplayDarkMode
			NSApp.i				= CocoaMessage(0, 0, "NSApplication sharedApplication")
			NSAppearanceAqua	= CocoaMessage(0, 0, "NSAppearance appearanceNamed:$", @"NSAppearanceNameAqua")
			CocoaMessage(0, NSApp, "setAppearance:", NSAppearanceAqua)
		EndIf
		
		; Init Apperance Observer
		
		InitAppearanceObserver()
	EndIf
	
CompilerEndIf

If Editor_RunOnce And CommandlineBuild = 0
	
	; New RunOnce handling, all in one OS-specifc routine
	; to allow a better method to be used on Windows (maybe also Linux)
	;
	If RunOnce_Startup(InitialSourceLine) ; Returns true when IDE should close
		OSEndCode()
		End
	EndIf
	
EndIf

LoadLanguage()  ; must be before StartCompiler()

StartCompiler(@DefaultCompiler) ; gets the compiler version for the splash screen


Procedure CloseSplashScreen()
	Static iIsClosed = 0
	
	If iIsClosed	= 0 And NoSplashScreen = 0
		iIsClosed	= 1
		
		CompilerIf #PB_Compiler_Debugger
			
			; Prevent debugger errors when missing Scintilla.dll causes early exit
			If IsWindow(#WINDOW_Startup)
				CloseWindow(#WINDOW_Startup)
			EndIf
			
			If IsImage(#IMAGE_Startup)
				FreeImage(#IMAGE_Startup)
			EndIf
			
		CompilerElse
			CloseWindow(#WINDOW_Startup)
			
			FreeImage(#IMAGE_Startup)
		CompilerEndIf
		
	EndIf
	
EndProcedure


If CommandlineBuild = 0 And NoSplashScreen = 0
	
	; display the startup logo, as loading could take a little on slower systems..
	; especially when lots of sources are reloaded.
	If OpenWindow(#WINDOW_Startup, 0, 0, 500, 200, #ProductName$ + " loading...", #PB_Window_ScreenCentered | #PB_Window_BorderLess | #PB_Window_Invisible)
		
		If CatchImage(#IMAGE_Startup, ?Image_Startup)
			
			; Image is HDPI with twice the wanted size. So resize it according to current screen DPI.
			;
			
			ResizeImage(#IMAGE_Startup, DesktopScaledX(ImageWidth(#IMAGE_Startup) / 2), DesktopScaledY(ImageHeight(#IMAGE_Startup) / 2))
			
			If StartDrawing(ImageOutput(#IMAGE_Startup))
				DrawingMode(#PB_2DDrawing_Transparent | #PB_2DDrawing_NativeText)
				
				CompilerIf #SpiderBasic
					FrontColor($777777) ; SpiderBasic splash screen background is white, so change the font color to a dark one
					
					OffsetX = DesktopScaledX(130) ; Spider has a logo at the left of the window, so shift the text display
				CompilerElse
					FrontColor($FFFFFF)
					
					OffsetX = 0
				CompilerEndIf  
				
				CompilerIf #CompileWindows
					DrawingFont(GetGadgetFont(#PB_Default)) ; The default GFX font on Windows is a bit ugly, so use the gadget one
				CompilerEndIf
				
				; on linux, this string is too long, so move the copyright to a second line
				
				Version$ = DefaultCompiler\VersionString$
				
				If TextWidth(Version$) > 480 And FindString(Version$, "- (c)", 1) <> 0
					CopyRight$	= Trim(Right(Version$, Len(Version$) - FindString(Version$, "- (c)", 1))) ; will still include the (c)
					Version$	= Trim(Left(Version$, FindString(Version$, "- (c)", 1) - 1))
					DrawText((OutputWidth() - TextWidth(Version$) - OffsetX) / 2	+ OffsetX, DesktopScaledY(145), Version$)
					DrawText((OutputWidth() - TextWidth(CopyRight$) - OffsetX) / 2	+ OffsetX, DesktopScaledY(145)	+ TextHeight(Version$)	+ 1, CopyRight$)
				Else
					DrawText((OutputWidth() - TextWidth(Version$) - OffsetX) / 2		+ OffsetX, DesktopScaledY(145), Version$)
					DrawText((OutputWidth() - TextWidth("00/00/0000") - OffsetX) / 2	+ OffsetX, DesktopScaledY(145)	+ TextHeight(Version$)	+ 1, FormatDate("%mm/%dd/%yyyy", #PB_Compiler_Date))
				EndIf
				
				StopDrawing()
			EndIf
			
			ImageGadget(#GADGET_Startup_Image, 0, 0, 500, 200, ImageID(#IMAGE_Startup))
			
			SetWindowStayOnTop(#WINDOW_Startup, #True) ; force the window to the top ! Note: every messagerequester are now wrapped to MessageRequesterSafe() and will close this splash screen if still opened
			
			HideWindow(#WINDOW_Startup, #False)
			
			FlushEvents()
		EndIf
		
	EndIf
	
EndIf

If CommandlineBuild		= 0
	LoadTheme()
	If NoSplashScreen	= 0: FlushEvents(): EndIf
EndIf

AddTools_Init() ; those must be before CreateGUI()
If CommandlineBuild = 0 And NoSplashScreen = 0: FlushEvents(): EndIf

AddHelpFiles_Init()
If CommandlineBuild = 0 And NoSplashScreen = 0: FlushEvents(): EndIf

; CPUMonitor_Init() ; before creategui!

;- Commandline Project building
If CommandlineBuild
	CommandlineProjectBuild()
	
	; commandline building should not affect IDE prefs, so no need to save them
	
	KillCompiler()
	
	DeleteRegisteredFiles()
	
	CompilerCleanup()
	
	OSEndCode()
	
	CloseConsole()
	
	If CommandlineBuildSuccess
		End 0
	Else
		End 1
	EndIf
	
EndIf

;- GUI creation
ZC_UIFont_Apply()	; [ZC-UIFont] the windows' own font, if one is chosen (before any gadget is made)
ZC_MenuFont_Apply()	; [ZC-MenuFontOwn] the drop-down menus' own font (before the menus are made)
If CreateGUI() = 0
	MessageRequester(#ProductName$,"Critical Error! Can't create GUI!")
	End
EndIf

If NoSplashScreen = 0: FlushEvents(): EndIf

FlushEvents()
If NoSplashScreen = 0: FlushEvents(): EndIf

CreateAutoCompleteWindow() ; prepare the autocomplete window (hidden)

EnsureWindowOnDesktop(#WINDOW_Main)

If IsWindowMaximized
	ShowWindowMaximized(#WINDOW_Main)
Else
	HideWindow(#WINDOW_Main, 0)
EndIf

FlushEvents() ; flush events even if no splashscreen is there, because of the main gui

; setup the timer for the file changes monitor

SetupFileMonitor()

; Calculate the hidden width of the toolspanel (for autohide)
; Can be done only after the gadget is displayed
CompilerIf #CompileLinux
  ToolsPanelHiddenWidth = GetGadgetAttribute(#GADGET_ToolsPanel, #PB_Panel_TabHeight)
  CompilerIf #CompileLinuxGtk
    ; The vertical tabs of the hidden panel can need more width than the horizontal tab height (GTK3),
    ; else they are pushed outside of the window and their labels can't be seen
    gtk_widget_size_request_(GadgetID(#GADGET_ToolsPanelFake), @FakePanelSize.GtkRequisition)
    ToolsPanelHiddenWidth = Max(ToolsPanelHiddenWidth, FakePanelSize\width)
  CompilerEndIf
  If ToolsPanelVisible = 0
    ResizeMainWindow()
  EndIf
CompilerEndIf

; apply the splitter positions now, as before all gadgets are 0 in size.
;
If ErrorLogVisible
	SetGadgetState(#GADGET_LogSplitter, GadgetHeight(#GADGET_LogSplitter) - ErrorLogHeight)
Else
	ErrorLogHeight_Hidden = ErrorLogHeight ; simply set the "hidden" value to the prefs one
EndIf

If ToolsPanelVisible
	FlushEvents()                          ; [ZC-PanelWidth] let a maximize finish resizing the splitter first
	
	ToolsPanel_ApplyWidth(ToolsPanelWidth) ; [ZC-PanelWidth]
	
	CompilerIf #PB_Compiler_Debugger
		Debug "[ZC-PanelWidth] Start-up wanted: " + Str(ToolsPanelWidth) + "  got: " + Str(GadgetWidth(#GADGET_ToolsPanel))
	CompilerEndIf
	
  CompilerIf #CompileMac
    ; SetGadgetState() doesn't send a splitter event on OS X, so resize the current tool here,
    ; else it keeps the size it had before the window got its final size
    If CurrentTool
      CurrentTool\ResizeHandler(GetPanelWidth(#GADGET_ToolsPanel), GetPanelHeight(#GADGET_ToolsPanel))
    EndIf
  CompilerEndIf
Else
	ToolsPanelWidth_Hidden = ToolsPanelWidth
EndIf

If ToolsPanelAutoHide Or ToolsPanelMode = 0 ; hide the panel if we do not need it
	ToolsPanel_Hide()
EndIf

; [ZC-GuiFirst] added 23/11/2026 - the whole IDE window (list views, panels, toolbar...) painted completely BEFORE
; any file is opened. The one FlushEvents() above only handled the events already waiting, so the gadgets stopped
; half drawn while the session files were loaded and coloured.
CompilerIf #CompileWindows
	RedrawWindow_(WindowID(#WINDOW_Main), 0, 0, #RDW_INVALIDATE | #RDW_ERASE | #RDW_ALLCHILDREN | #RDW_UPDATENOW)
CompilerEndIf

FlushEvents()	; [ZC-GuiFirst] added (Linux / Mac: lets GTK / Cocoa do their drawing)

; Initialize history session (do this before opening any files)
;

StartHistorySession()

; Now we can directly handle the OSX "open document" event
;
CompilerIf #CompileMac
	ReadyForDocumentEvent = 1
CompilerEndIf

; First try to load a project if provided on the commandline
; Do this before opening the last open project!
; Note: if there are multiple projects, only open the last one (we can only have one project open at a time)

CommandLineProject$ = ""

ForEach OpenFilesCommandLine()
	
	If IsProjectFile(OpenFilesCommandLine())
		CommandLineProject$ = OpenFilesCommandLine()
		
		DeleteElement(OpenFilesCommandLine())
	EndIf
	
Next OpenFilesCommandLine()

If CommandLineProject$ <> ""
	LoadProject(CommandLineProject$)
EndIf

; [ZC-SpeedStartup] while the last session's project and files are opened, the Procedure Browser and the
; Variable Viewer are not built for each tab in turn (each one was thrown away by the next): only once,
; for the tab that is shown at the end. Timings go to %TEMP%\ZC-Startup.txt with #IsDebugMode = #True.

bZCStartup		= #True
qZCStartLoad.q	= ElapsedMilliseconds()

ZC_DebugLog("Startup", "---- IDE start: opening the last session ----")

; Now load the default project (or LastOpen one) (only if there was not a project loaded from commandline)
; Always load the project first, so it does look better as all project files are also saved as opened file
;
If IsProject = 0
	
	; The last opened only if there is no default project!
	If AutoReload And LastOpenProjectFile$ And DefaultProjectFile$	= ""
		qZCStep.q													= ElapsedMilliseconds()										; [ZC-SpeedStartup]
		
		LoadProject(LastOpenProjectFile$)
		
		ZC_DebugTime("Startup", "project " + GetFilePart(LastOpenProjectFile$), qZCStep, 0)	; [ZC-SpeedStartup]
	ElseIf DefaultProjectFile$ <> ""
		
		If LoadProject(DefaultProjectFile$)	= 0
			DefaultProjectFile$				= "" ; do not try again next time
		EndIf
		
	EndIf
	
	; switch back to the last commandline source, if the -l option was present
	If *LastLoadedSource And *LastLoadedSource <> *ActiveSource
		ChangeCurrentElement(FileList(), *LastLoadedSource)
		
		ChangeActiveSourceCode()
	EndIf
	
EndIf

LastOpenProjectFile$ = "" ; reset after loading

; Now load any sourcefiles (both from commandline and preferences)
;
If AutoReload
	
	ForEach OpenFiles()
		qZCStep = ElapsedMilliseconds()											; [ZC-SpeedStartup]
		
		LoadSourceFile(OpenFiles())
		
		ZC_DebugTime("Startup", "  file " + GetFilePart(OpenFiles()), qZCStep, 0)	; [ZC-SpeedStartup]
		
		; Flush events. So when many sources are opened at once, the User can see a bit the
		; progress, instead of just an unresponsive window for quite a while.
		; There is almost no flicker anymore, so it actually looks quite good.
		;
		; Note: don't put this in the LoadSourceFile() routine as it can be call from the debugger and flushing the event will get another debug event !
		
		FlushEvents()
	Next OpenFiles()
	
EndIf

ClearList(OpenFiles()) ; reset after loading

ForEach OpenFilesCommandLine()
	LoadSourceFile(OpenFilesCommandLine())
	
	; Flush events. So when many sources are opened at once, the User can see a bit the
	; progress, instead of just an unresponsive window for quite a while.
	; There is almost no flicker anymore, so it actually looks quite good.
	;
	; Note: don't put this in the LoadSourceFile() routine as it can be call from the debugger and flushing the event will get another debug event !
	
	FlushEvents()
Next OpenFilesCommandLine()

ClearList(OpenFilesCommandLine())

; [ZC-SpeedStartup] all in: now the panels, once, for the tab that is shown - built straight away (they waited
; for the panel timer, which only ran after the 5 s wait for the compiler below)

bZCStartup = #False

ZC_DebugTime("Startup", "all files opened (panels not built yet)", qZCStartLoad, 0)

RemoveWindowTimer(#WINDOW_Main, #TIMER_ZCPanels)		; (LoadProject() asked for them later: not needed now)

If *ActiveSource
	qZCStep = ElapsedMilliseconds()
	
	UpdateProcedureList()
	
	ZC_DebugTime("Startup", "Procedure Browser built", qZCStep, 0)
	
	qZCStep = ElapsedMilliseconds()
	
	UpdateVariableViewer()
	
	ZC_DebugTime("Startup", "Variable Viewer built", qZCStep, 0)
EndIf

; apply the -l option (do this before opening the default project
;
If *ActiveSource And InitialSourceLine > 0 And InitialSourceLine < GetLinesCount(*ActiveSource)
	ChangeActiveLine(InitialSourceLine, -5)
	
	*LastLoadedSource	= *ActiveSource
Else
	*LastLoadedSource	= 0
EndIf

; Open a new source if nothing was loaded
;
If ListSize(FileList()) = 0 Or (ListSize(FileList()) = 1 And *ProjectInfo)
	NewSource("", #True)
	
	HistoryEvent(*ActiveSource, #HISTORY_Create)
EndIf

FlushEvents()

qZCStep = ElapsedMilliseconds()		; [ZC-SpeedStartup]

CloseSplashScreen()

ZC_DebugTime("Startup", "splash screen closed", qZCStep, 0)	; [ZC-SpeedStartup]
ZC_StartStopLog("window shown")		; [ZC-StartStopLog] added 03/12/2026 - the IDE is ready to use

FlushEvents()

CompilerIf #Demo
	DemoText$ = "This is the free version of "	+ DefaultCompiler\VersionString$									+ #NewLine
	DemoText$									+ "Please have a look at the 'Examples' folder for test programs."	+ #NewLine	+ #NewLine
	DemoText$									+ "Free version limitations:"										+ #NewLine
	
	CompilerIf #SpiderBasic
		DemoText$ + "- Program size limited to about 800 lines." + #NewLine + #NewLine
	CompilerElse
		
		CompilerIf #CompileWindows
			DemoText$ + "- No DLL creation" + #NewLine
		CompilerEndIf
		
		DemoText$ + "- Code size limitation (about 800 lines)" + #NewLine + #NewLine
	CompilerEndIf
	
	DemoText$	+ "Thanks a lot for using "	+ #ProductName$	+ " !"	+ #NewLine	+ #NewLine
	DemoText$	+ "The Fantaisie Software Team."
	MessageRequester("Information", DemoText$, #FLAG_INFO)
	
	FlushEvents()
CompilerEndIf

StartupCheckScreenReader()

qZCStep = ElapsedMilliseconds()		; [ZC-SpeedStartup]

AddTools_Execute(#TRIGGER_EditorStart, 0)

ZC_DebugTime("Startup", "tools started (EditorStart)", qZCStep, 0)	; [ZC-SpeedStartup]

;MessageRequester("startup time", Str(ElapsedMilliseconds()-__time))

; Detect possible crashed session and display info if so

qZCStep = ElapsedMilliseconds()		; [ZC-SpeedStartup]

DetectCrashedHistorySession()

ZC_DebugTime("Startup", "crashed-session check", qZCStep, 0)	; [ZC-SpeedStartup]

; Wait for the compiler to be loaded. (calls FlushEvents(), so the user can already start editing)

qZCStep = ElapsedMilliseconds()		; [ZC-SpeedStartup]

WaitForCompilerReady()

ZC_DebugTime("Startup", "compiler ready", qZCStep, 0)	; [ZC-SpeedStartup]

CompilerIf #CompileMacCocoa
	
	; Oddly enough, the main window isn't activated on Cocoa after loading all the files
	
	ActivateMainWindow()
CompilerEndIf

; Check for updates
; Do this after the WaitForCompilerReady() so we know the compiler version for the check!

qZCStep = ElapsedMilliseconds()		; [ZC-SpeedStartup]

CheckForUpdatesSchedule()

ZC_DebugTime("Startup", "update check scheduled", qZCStep, 0)	; [ZC-SpeedStartup]

; Display a warm welcome :)
;

AddGadgetItem(#GADGET_ErrorLog, -1, Language("Misc", "Welcome"))

;- Main loop

ZC_DebugTime("Startup", "==== ready, total since opening the session", qZCStartLoad, 0)	; [ZC-SpeedStartup]

QuitIDE = 0

Define iZCProfEvent.i, qZCProfT.q		; [ZC-ScrollProf] added 23/11/2026 - timing each event (see the end of the loop's first part)

Repeat
	iZCProfEvent	= WaitWindowEvent()		; [ZC-ScrollProf] changed: was DispatchEvent(WaitWindowEvent()) - the wait itself isn't timed
	qZCProfT		= ElapsedMilliseconds()	; [ZC-ScrollProf]
	giZCProfEvent	= iZCProfEvent			; [ZC-ScrollProf] added 23/11/2026 - for the colouring log
	DispatchEvent(iZCProfEvent)				; [ZC-ScrollProf]

	EventLoopCallback()
	ZC_DebugTime("Scroll", "event " + Str(iZCProfEvent) + "  gadget " + Str(EventGadget()) + "  timer " + Str(EventTimer()) + "  (handling it)", qZCProfT, 30)	; [ZC-ScrollProf] added - any event taking 30 ms or more
	giZCProfEvent	= 0						; [ZC-ScrollProf] added - waiting for an event again
	
	; On Linux x64 and Cocoa, opening the files from the RunOnce message filter causes the IDE to lock up
	; So check for new files in this list (a ListSize() is a really fast check, so this is ok)
	;
	CompilerIf #CompileLinux | #CompileMacCocoa
		
		If ListSize(OpenFilesCommandLine()) > 0
			
			ForEach OpenFilesCommandLine()
				FileName$ = OpenFilesCommandLine()
				
				If Left(FileName$, 7) = "--LINE "
					
					; apply the current line commandline option
					
					InitialSourceLine = Val(Right(FileName$, Len(FileName$) - 7))
					
					If InitialSourceLine > 0 And InitialSourceLine < GetLinesCount(*ActiveSource) ; apply the -l option
						ChangeActiveLine(InitialSourceLine, -5)
					EndIf
					
				ElseIf FileName$ <> ""
					LoadSourceFile(FileName$)
					
					; Flush events. So when many sources are opened at once, the User can see a bit the
					; progress, instead of just an unresponsive window for quite a while.
					; There is almost no flicker anymore, so it actually looks quite good.
					;
					; Note: don't put this in the LoadSourceFile() routine as it can be call from the debugger and flushing the event will get another debug event !
					
					FlushEvents()
				EndIf
				
			Next OpenFilesCommandLine()
			
			; Empty list and make sure the IDE is in the foreground now
			;
			
			ClearList(OpenFilesCommandLine())
			
			SetWindowForeground(#WINDOW_Main)
			
			ResizeMainWindow()
		EndIf
		
	CompilerEndIf
	
Until QuitIDE

;- Editor end

ShutdownIDE()

ZC_StartStopLog("closed")		; [ZC-StartStopLog] added 03/12/2026 - everything saved and freed, the process ends now

End


; [ZC-ZCFree] frees what our [ZC] extras made that lives until End - called once, near the end of ShutdownIDE()
; Last updated: 15/11/2026 11:30 UK  ([ZC-PBNames] PureBasic's names, the Code Styler's Macro / project maps; 14/11 09:55 [ZC-ZCFree2] + DebugOutput, History, FileHeader, Toolbar, Variable panel, Module Templates,
;                                     Code Styler, Translate; [ZC-PBLeaks] the status bar font)
Procedure ZC_FreeAll()
	Static bDone.b
	
	If bDone										; ShutdownIDE() can run twice (#WM_ENDSESSION, then the end)
		ProcedureReturn
	EndIf
	
	bDone = #True
	
	CompilerIf #CompileWindows
		ZC_DragLineFree()							; UserInterface.pb: the splitter drag line (window, class, brush)
		
		; [ZC-PBLeaks] WindowsMisc.pb: the status bar's bold font (made once at the start, never freed)
		If iZCStatusFont
			FreeFont(iZCStatusFont)					; the fallback font
			
			iZCStatusFont = 0
		ElseIf StatusbarBoldFontID
			DeleteObject_(StatusbarBoldFontID)		; CreateFontIndirect_()
		EndIf
		
		StatusbarBoldFontID = 0
		
	CompilerEndIf
	
	ZC_FindFree()									; FindWindow.pb: the count thread is stopped, then its mutex freed
	ZC_StartStopLog("    . find")		; [ZC-StopTime]
	
	FreeList(ZCFolderLog())							; Common.pb: [ZC-FindIn]
	
	FreeMap(iZCEditCount())							; Common.pb: [ZC-SpeedScan]
	FreeMap(iZCScanCount())
	
	CompilerIf #ZC_Minimap	; [ZC-Features]
		ZC_MinimapFree()							; ZC_Minimap.pb: [ZC-Minimap] its timer, canvas and image
	CompilerEndIf
	ZC_StartStopLog("    . minimap")		; [ZC-StopTime]
	CompilerIf #ZC_Rules	; [ZC-Features]
		ZC_LintView_Free()							; ZC_LintView.pb: [ZC-LintView] its row list
		ZC_QF_Free()								; ZC_QuickFix.pb: [ZC-QuickFix] its menu and arrays
		ZC_LintPreview_Free()						; ZC_LintPreview.pb: [ZC-LintPreview] its list and regular expressions
	CompilerEndIf
	ZC_StartStopLog("    . linter")		; [ZC-StopTime]
	CompilerIf #ZC_Console	; [ZC-Console] added
		ZC_Console_Free()							; ZC_Console.pb: [ZC-Console] its shell, thread, pipes, buffers
	CompilerEndIf
	ZC_StartStopLog("    . console")		; [ZC-StopTime]
	ZC_ExpSearch_Free()								; ZC_ExpSearch.pb: [ZC-ExpSearch] its thread and results list
	ZC_StartStopLog("    . explorer search")		; [ZC-StopTime]
	CompilerIf #ZC_Navigate	; [ZC-Navigate] added
		ZC_Nav_Free()								; ZC_Navigate.pb: its lists and font
	CompilerEndIf
	ZC_IncTrail_Free()								; ProcedureBrowser.pb: [ZC-IncTrail] the include lines kept for each file
	ZC_DlgLang_Free()								; ZC_DialogLang.pb: [ZC-DlgLang] its translations
	ZC_StartStopLog("    . navigate, trail, translations")		; [ZC-StopTime]
	CompilerIf #ZC_Spell	; [ZC-Spell] added
		ZC_Spell_Free()								; ZC_Spell.pb: the word lists
	CompilerEndIf
	ZC_StartStopLog("    . spell")		; [ZC-StopTime]
	CompilerIf #ZC_Snippets	; [ZC-Snippets] added
		ZC_Snip_Free()								; ZC_Snippets.pb: the snippets and the parts being filled in
	CompilerEndIf

	ZC_UIFont_Free()								; Preferences.pb: [ZC-UIFont] the windows' fonts
	
	If giZCVarFont And IsFont(giZCVarFont)		; Common.pb: [ZC-VarFont] the Variable panel's own font
		FreeFont(giZCVarFont)
		giZCVarFont = 0
	EndIf
	CompilerIf #ZC_CallMap	; [ZC-Features]
		ZC_CallMap_Close()							; ZC_CallMap.pb: [ZC-CallMap] its window, lists and maps
	CompilerEndIf
	CompilerIf #ZC_Cleanup And #ZC_Rules	; [ZC-Features]
		ZC_Cleanup_Close()							; ZC_Cleanup.pb: [ZC-Cleanup] its window and lists
	CompilerEndIf
	CompilerIf #ZC_ChangeBars	; [ZC-Features]
		ZC_ChangeBars_Free()						; ZC_LiveAssist.pb: [ZC-ChangeBars3] the bars' line maps
	CompilerEndIf
	ZC_StartStopLog("    . snippets, fonts, call map, cleanup, change bars")		; [ZC-StopTime]
	
	; [ZC-ZCFree2] the rest Garbage Inspector found in our files (amber "lives until End")
	
	FreeMap(gZCDbgOut())							; DebugOutput.pb: [ZC-DbgOut] one filter per debugger
	FreeMap(gZCHistOpen())							; History.pb
	FreeMap(ZC_Meta())								; ZC_FileHeader.pb: one per open source
	
	CompilerIf #CompileWindows
		ZC_TB_FreeScaled()							; ZC_Toolbar.pb: our resized copies of the icons
		ZC_TB_FreeMenuImages()						; [ZC-TbMenuIcons] ZC_Toolbar.pb: the menu icons in the Modern / ZC Vector style
	CompilerEndIf
	
	FreeList(ZCTb())								; ZC_Toolbar.pb: the buttons (their own icons are the IDE's)
	FreeMap(mp_ZCTbMenuImg())						; [ZC-TbMenuIcons] ZC_Toolbar.pb: the menu icons (freed just above)
	FreeList(gll_ZCTbMenuOld())						; [ZC-TbMenuIcons2] ZC_Toolbar.pb: the put-aside menu icons (freed just above)
	
	If iZCTbFont
		FreeFont(iZCTbFont)							; ZC_Toolbar.pb: the font under the icons
		
		iZCTbFont = 0
	EndIf
	
	CompilerIf #ZC_VarPanel							; VariableViewer.pb: [ZC-OptVar] only there with the Variable panel
		
		FreeMap(iZCScanned())
		
		FreeArray(ZCTip())
		
		FreeMap(sZCVarType())
		FreeMap(ZCVarInfo())
		FreeMap(sZCGlobalSet())
		FreeMap(iZCFilesNow())
		FreeMap(iZCGlobalsDone())
		FreeMap(sZCVarFile())
		FreeMap(sZCStructCache())
		FreeMap(iZCOwnCache())
		FreeMap(sZCProtoCache())
		FreeMap(sZCMenuLink())
		
	CompilerEndIf
	
	FreeList(ZCVarRows())							; VariableViewer.pb: there with or without the panel
	ZC_StartStopLog("    . toolbar, variable panel")		; [ZC-StopTime]
	
	CompilerIf #ZC_ModTemplates						; ZC_ModuleTemplates.pb
		
		If giZCModTplThread And IsThread(giZCModTplThread)
			WaitThread(giZCModTplThread, 3000)		; a start-up scan still running: let it finish (it fills the lists below)
		EndIf
		
		If giZCModTplThread = 0 Or IsThread(giZCModTplThread) = 0
			FreeList(gllZCModTplResult())
			FreeList(gllZCModTplShown())
			FreeList(gllZCModTplPreview())
			
			ZCModTpl::FreeAll()						; Module_ZCModuleTemplates.pbi: its log mutex
		EndIf
		
	CompilerEndIf
	ZC_StartStopLog("    . module templates")		; [ZC-StopTime]
	
	CompilerIf #ZC_CodeStyleCore					; ZC_CodeStyle.pb
		
		FreeList(ZCCSLines())
		
		FreeMap(ZCCSVars())
		FreeMap(ZCCSProcs())
		FreeMap(ZCCSDeclPos())
		FreeMap(ZCCSShared())
		FreeMap(ZCCSSkipType())
		FreeMap(ZCCSIdents())
		FreeMap(ZCCSOther())
		FreeMap(ZCCSMacroNames())					; [ZC-CSMacro]
		FreeMap(ZCCSTypeNames())					; [ZC-CSTypeName]
		FreeMap(ZCCSPublicNames())					; [ZC-CSModPub]
		FreeMap(ZCCSDataNames())					; [ZC-CSData]
		FreeMap(ZCCSRuntimeNames())					; [ZC-CSRuntime]
		FreeMap(ZCCSBareDim())						; [ZC-CSReDim]
		FreeMap(ZCCSAsmNames())						; [ZC-CSAsm]
		FreeMap(ZCCSUseIn())						; [ZC-CSProject]
		
		FreeList(ZCCSRows())
		
		ZC_PBN_Free()								; [ZC-PBNames] ZC_PBNames.pbi: PureBasic's names
		
	CompilerEndIf
	
	CompilerIf #ZC_Translate						; ZC_Translate.pb
		
		FreeList(ZCTrItems())
		
		FreeMap(ZCTrSeen())
		
		FreeList(*ZCTrTicked())
		
	CompilerEndIf
	
EndProcedure


Procedure ShutdownIDE()
	
	ZC_StartStopLog("closing")		; [ZC-StartStopLog] added 03/12/2026
	
	; This is now packed in a procedure, so the #WM_ENDSESSION message
	; can call it as well for an orderly shutdown.
	; (maybe this can be implemented for #SIGTERM on unix as well)
	
	AddTools_Execute(#TRIGGER_EditorEnd, 0)
	ZC_StartStopLog("  - tools at editor end")		; [ZC-StopTime] added 03/12/2026
	
	; make sure the project is saved and all related windows closed
	;
	If IsProject
		LastOpenProjectFile$ = ProjectFile$
	EndIf
	
	CloseProject(#True)
	ZC_StartStopLog("  - project closed")		; [ZC-StopTime] added 03/12/2026
	
	; Write close events for any remaining open files
	
	HistoryShutdownEvents()
	ZC_StartStopLog("  - history close events")		; [ZC-StopTime] added 03/12/2026
	
	ZC_FreeFileCache()		; [ZC-JumpAnyFile] free the jump-to-procedure disk scan cache
	ZC_StartStopLog("  - file cache freed")		; [ZC-StopTime] added 03/12/2026
	
	; make sure all window settings are saved by closing them if they are open
	;
	If IsWindow(#WINDOW_FileViewer)
		FileViewerWindowEvents(#PB_Event_CloseWindow)
	EndIf
	
	If IsWindow(#WINDOW_Find)
		FindWindowEvents(#PB_Event_CloseWindow)
	EndIf
	
	If IsWindow(#WINDOW_StructureViewer)
		StructureViewerWindowEvents(#PB_Event_CloseWindow)
	EndIf
	
	CompilerIf #ZC_FlowChart	; [ZC-Features]
		ZC_FlowChartClose()		; [ZC-FlowChart] close the flow chart window (frees what it made)
	CompilerEndIf
	
	If IsWindow(#WINDOW_Grep)
		GrepWindowEvents(#PB_Event_CloseWindow)
	EndIf
	
	If IsWindow(#WINDOW_GrepOutput)
		GrepOutputWindowEvents(#PB_Event_CloseWindow)
	EndIf
	
	If IsWindow(#WINDOW_EditTools)
		AddTools_EditWindowEvents(#PB_Event_CloseWindow)  ; close this one before the AddTools Window!
	EndIf
	
	If IsWindow(#WINDOW_AddTools)
		AddTools_WindowEvents(#PB_Event_CloseWindow)
	EndIf
	
	;
	;   If IsWindow(#WINDOW_CPUMonitor)
	;     CPUMonitorWindowEvents(#PB_Event_CloseWindow)
	;   EndIf
	
	If IsWindow(#WINDOW_Template)
		TemplateWindowEvents(#PB_Event_CloseWindow)
	EndIf
	
	If IsWindow(#WINDOW_MacroError)
		MacroErrorWindowEvents(#PB_Event_CloseWindow)
	EndIf
	
	If IsWindow(#WINDOW_Warnings)
		WarningWindowEvents(#PB_Event_CloseWindow)
	EndIf
	
	If IsWindow(#WINDOW_Diff)
		DiffWindowEvents(#PB_Event_CloseWindow)
	EndIf
	
	If IsWindow(#WINDOW_DiffDialog)
		DiffDialogWindowEvents(#PB_Event_CloseWindow)
	EndIf
	
	If IsWindow(#WINDOW_FileMonitor)
		FileMonitorWindowEvents(#PB_Event_CloseWindow)
	EndIf
	ZC_StartStopLog("  - other windows closed")		; [ZC-StopTime] added 03/12/2026
	
	; OptionWindow is closed when the source is closed
	
	; call the destroy function for all ToolsPanel items that have one
	;
	ForEach UsedPanelTools()
		*pPanelToolData.ToolsPanelEntry = UsedPanelTools()
		
		If *pPanelToolData\NeedDestroyFunction
			stPanelTool.ToolsPanelInterface = UsedPanelTools()
			stPanelTool\DestroyFunction()
		EndIf
		
	Next UsedPanelTools()
	ZC_StartStopLog("  - tool panels destroyed")		; [ZC-StopTime] added 03/12/2026
	
	; Close any tools in external tool windows
	;
	ForEach AvailablePanelTools()
		
		If AvailablePanelTools()\IsSeparateWindow
			
			If AvailablePanelTools()\NeedDestroyFunction
				stTool.ToolsPanelInterface = @AvailablePanelTools()
				stTool\DestroyFunction()
			EndIf
			
			If MemorizeWindow And IsWindowMinimized(AvailablePanelTools()\ToolWindowID)	= 0 And IsWindowMaximized(AvailablePanelTools()\ToolWindowID) = 0	; [ZC-Merge] official: not when maximized
				Window																	= AvailablePanelTools()\ToolWindowID
				AvailablePanelTools()\ToolWindowX										= WindowX(Window)
				AvailablePanelTools()\ToolWindowY										= WindowY(Window)
				AvailablePanelTools()\ToolWindowWidth									= WindowWidth(Window)
				AvailablePanelTools()\ToolWindowHeight									= WindowHeight(Window)
			EndIf
			
			CloseWindow(AvailablePanelTools()\ToolWindowID)
			
			AvailablePanelTools()\ToolWindowID		= -1
			AvailablePanelTools()\IsSeparateWindow	= 0
		EndIf
		
	Next AvailablePanelTools()
	ZC_StartStopLog("  - tool windows closed")		; [ZC-StopTime] added 03/12/2026
	
	; memorize main window settings
	;
	If MemorizeWindow And IsWindowMinimized(#Window_Main)	= 0
		IsWindowMaximized									= IsWindowMaximized(#WINDOW_Main)
		
		EditorWindowWidth	= Save_EditorWidth
		EditorWindowHeight	= Save_EditorHeight
		EditorWindowX		= Save_EditorX
		EditorWindowY		= Save_EditorY
		
	Else
		EditorWindowWidth	= Memorize_EditorWidth
		EditorWindowHeight	= Memorize_EditorHeight
	EndIf
	
	; Save the splitter positions if the PB splitters are used.
	; This is done also when MemorizeWindow is off, to be the same as the non-PB splitters
	;
	If ErrorLogVisible
		ErrorLogHeight	= GadgetHeight(#GADGET_LogSplitter) - GetGadgetState(#GADGET_LogSplitter)
	Else
		ErrorLogHeight	= ErrorLogHeight_Hidden
	EndIf
	
	If ToolsPanelVisible
		ToolsPanelWidth = GadgetWidth(#GADGET_ToolsPanel) ; [ZC-PanelWidth] save the real panel width
		
		CompilerIf #PB_Compiler_Debugger
			Debug "[ZC-PanelWidth] Saving width: " + Str(ToolsPanelWidth)
		CompilerEndIf
		
	Else
		ToolsPanelWidth = ToolsPanelWidth_Hidden
	EndIf
	
	; Close main window, macOS hide window (Fix IDE Crash)
	CompilerIf #CompileMac
		HideWindow(#WINDOW_Main, #True)
	CompilerElse
		; [ZC-StopTime] added 03/12/2026 - hidden first, so it is gone the moment it is closed (destroying it took ~5 s,
		; see ZC_StartStop.log), then the Templates tree emptied on its own, timed, to see if it is the slow part
		HideWindow(#WINDOW_Main, #True)
		ZC_StartStopLog("  - main window hidden")
		
		If IsGadget(#GADGET_Template_Tree)
			
			; [ZC-StopTree] added 03/12/2026 - emptying it took 3.8 - 5.1 s (the log): Windows tells the tree's parent about
			; each item it deletes, thousands of messages through the IDE's and the dark theme's message handling. So the
			; tree is first moved into a hidden plain window (and told to send its messages there), which ignores them.
			CompilerIf #CompileWindows
				Protected iZCQuiet.i = CreateWindowEx_(0, "STATIC", "", #WS_POPUP, 0, 0, 0, 0, 0, 0, GetModuleHandle_(0), 0)
				
				If iZCQuiet
					SetParent_(GadgetID(#GADGET_Template_Tree), iZCQuiet)
					SendMessage_(GadgetID(#GADGET_Template_Tree), $2009, iZCQuiet, 0)		; CCM_SETNOTIFYWINDOW
				EndIf
				
				SendMessage_(GadgetID(#GADGET_Template_Tree), #WM_SETREDRAW, #False, 0)
				ZC_StartStopLog("  - templates tree moved")
			CompilerEndIf
			
			ClearGadgetItems(#GADGET_Template_Tree)
			ZC_StartStopLog("  - templates tree emptied")
		EndIf
		
		CloseWindow(#WINDOW_Main)
	CompilerEndIf
	ZC_StartStopLog("  - main window closed")		; [ZC-StopTime] added 03/12/2026
	
	; Fix IDE crash on macOS Big Sur
	CompilerIf #CompileMac
		FlushEvents()
	CompilerEndIf
	
	; end history session. this could take a bit if many files were open (will display a small wait screen if so)
	
	EndHistorySession()
	ZC_StartStopLog("  - history session ended")		; [ZC-StopTime] added 03/12/2026
	
	Debugger_Quit()     ; kills all running debugger programs (should be before SavePreferences())
	ZC_StartStopLog("  - debuggers stopped")		; [ZC-StopTime] added 03/12/2026
	
	LibraryViewer_End()	; unload all libraryviewer plugin dlls
	ZC_StartStopLog("  - library viewer ended")		; [ZC-StopTime] added 03/12/2026
	
	SavePreferences()
	ZC_StartStopLog("  - preferences saved")		; [ZC-StopTime] added 03/12/2026
	
	KillCompiler()
	ZC_StartStopLog("  - compiler stopped")		; [ZC-StopTime] added 03/12/2026
	
	DeleteRegisteredFiles()
	ZC_StartStopLog("  - temp files deleted")		; [ZC-StopTime] added 03/12/2026
	
	CompilerCleanup()
	ZC_StartStopLog("  - compiler cleaned up")		; [ZC-StopTime] added 03/12/2026
	
	OSEndCode()
	ZC_StartStopLog("  - OS end code")		; [ZC-StopTime] added 03/12/2026
	
	ZC_FreeAll()		; [ZC-ZCFree] our extras' objects, before the dark theme's
	ZC_StartStopLog("  - ZC extras freed")		; [ZC-StopTime] added 03/12/2026
	
	CompilerIf #CompileWindows
		DarkMode::FreeAll()		; [ZC-DMFree] the dark theme's brushes, hook, libraries ... freed again (last: the windows lose the dark look)
	CompilerEndIf
	
EndProcedure


DataSection
	
	Image_Startup:
	CompilerIf #SpiderBasic
		IncludeBinary "data/SpiderBasic/SplashScreen_hdpi.png"
	CompilerElse
		IncludeBinary "data/startuplogo_hdpi.png"
	CompilerEndIf
	
EndDataSection
; IDE Options = PureBasic 6.50 beta 6 (Windows - x64)
; CursorPosition = 191
; FirstLine = 177
; Folding = --------
; EnableXP
; DPIAware