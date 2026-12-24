; --------------------------------------------------------------------------------------------
;  Copyright (c) Fantaisie Software. All rights reserved.
;  Dual licensed under the GPL and Fantaisie Software licenses.
;  See LICENSE and LICENSE-FANTAISIE in the project root for license information.
; --------------------------------------------------------------------------------------------
;  [ZC-Licence] MODIFIED FILE - changed by Zeb & Claude (unofficial dark-mode IDE fork, not by Fantaisie Software).
;  Based on fantaisie-software/purebasic, branch devel, commit a4b341b of 2026-12-11 ([ZC-Merge2] merged 2026-12-17). New upstream file; our includes moved in from PureBasic.pb, each at its old place in the list.
;  Every change is marked [ZC-...]; see CHANGES-DarkMode.txt. Changes released under the GPL v3.
;  [ZC-Credit] Extra term for these changes (GPL v3 s.7b): keep the Zeb & Claude credit - see ZC-NOTICE.txt.
; --------------------------------------------------------------------------------------------

; All the IDE source files (and the debugger ones it uses), without any startup code.
; Included by PureBasic.pb, and by the unit tests (UnitTests/) to test the IDE code without starting it.
; Note: Procedures defined in PureBasic.pb itself (ShutdownIDE(), ...) must be defined by a test too.

; Change: Now *every* file in the source tree is included from this file (for PureBasic.pb)
; This will reduce the number of XIncludeFile's in each file, and there is no more need to check dependencies.
; Even platform specific files are always included. Whether their code is compiled
; is decided in each file.

; All the variables of the IDE and the debugger have to be declared
EnableExplicit

XIncludeFile "CompilerFlags.pb"
; [ZC-Merge2] moved here from PureBasic.pb (upstream #579 moved the includes into this file) - same place in the list as before
XIncludeFile "ZC_Features.pb"	; [ZC-Features] which of our extras are built in (switched by the Build Setup app)
XIncludeFile #BuildDirectory + "BuildInfo.pb"
XIncludeFile "Common.pb"                                                    ; must be before DebuggerCommon.pb
; [ZC-Merge2] moved here from PureBasic.pb (upstream #579 moved the includes into this file) - same place in the list as before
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
Declare.b	bZC_FindPage_Show(sHead.s)						; [ZC-ModernFind] added 10/12/2026 - ZC_FindPage.pb: Find All's results on their page
Declare		ZC_FindPage_Layout(iWidth.i, iHeight.i)			; [ZC-ModernFind] the page fills its tab (ZC_LogTabs_Layout)
Declare		ZC_FindPage_Colours()							; [ZC-ModernFind] Preferences changed
Declare.b	bZC_LintPage_On()								; [ZC-ModernLint] added 10/12/2026 - ZC_LintPage.pb: the Linter's notes on a page (modern look)
Declare.l	lZC_VarReadable(lColor.l, lBack.l)				; [ZC-LogSame] VariableViewer.pb
Declare.i	iZC_LogBack()										; [ZC-LogSame] added 11/12/2026 - UserInterface.pb: the colours of the log panel's tabs
Declare.i	iZC_LogFore()										; [ZC-LogSame]
Declare		ZC_LogColours()										; [ZC-LogSame] the Log itself
Declare		ZC_LintPage_Later()								; [ZC-ModernLint] see to the page in a moment
Declare		ZC_LintPage_New()								; [ZC-ModernLint] the notes are new
Declare		ZC_LintPage_Colours()							; [ZC-ModernLint] Preferences changed
Declare		ZC_LintPage_Layout(iWidth.i, iHeight.i)			; [ZC-ModernLint] the page fills its tab
XIncludeFile "DialogLibrary.pb"                                             ; dialogs (with the Dialog library)
XIncludeFile #DEFAULT_DebuggerSource + "DebuggerCommon.pb"                  ; must be before Declarations.pb
XIncludeFile "Declarations.pb"
XIncludeFile "Macro.pb"
XIncludeFile ".." + #Separator + "PureBasicConfigPath.pb" ; for the config directory
XIncludeFile "FormDesigner/declare.pb"
; must be here to affect all OpenWindow() calls with a macro
XIncludeFile "LinuxWindowIcon.pb"

; [ZC-Merge2] moved here from PureBasic.pb (upstream #579 moved the includes into this file) - same place in the list as before
XIncludeFile "ZC_Theme.pbi"	; [ZC-ModernTheme] added 09/12/2026 - the modern look's colours, fonts, sizes + ZC_ThemeApply() (before Preferences.pb) [ZC-ModernTabs] and before TabBarGadget.pbi

; include the TabBarGadget
XIncludeFile "TabBarGadget.pbi"

; [ZC-Merge2] moved here from PureBasic.pb (upstream #579 moved the includes into this file) - same place in the list as before
; [ZC-DarkMode] include DarkMode.pbi and the DarkTabBack()/DarkTabText() colour macros (Windows only)
; dark theme for the Windows IDE: switched on after LoadPreferences() when
; "Enable Dark Mode appearance" is ticked in the preferences (General)
CompilerIf #CompileWindows
	XIncludeFile "Module_DarkMode.pbi"
	; [ZC-Merge2] the DisableExplicit that followed is gone: our files comply with EnableExplicit (plan choice B)
CompilerEndIf

XIncludeFile "ZC_Version.pbi"	; [ZC-Versions] added - every version number (E-PBIde and its components), after DarkMode and Common.pb (it reads their versions)
XIncludeFile "ZC_Freeze.pb"	; [ZC-Freeze] added 05/12/2026 - the freeze recorder (after ZC_Version.pbi: it writes the version)
; [ZC-ModernTabs] ZC_Theme.pbi moved up, before TabBarGadget.pbi (the tabs read giZCModern and the theme colours)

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
XIncludeFile #DEFAULT_DebuggerSource + "Misc.pb"
XIncludeFile #DEFAULT_DebuggerSource + "VariableGadget.pb"
XIncludeFile #DEFAULT_DebuggerSource + "Communication_PipeWindows.pb"
XIncludeFile #DEFAULT_DebuggerSource + "Communication_PipeUnix.pb"
XIncludeFile #DEFAULT_DebuggerSource + "Communication.pb"
XIncludeFile #DEFAULT_DebuggerSource + "DebugOutput.pb"
XIncludeFile #DEFAULT_DebuggerSource + "AsmDebug.pb"
XIncludeFile #DEFAULT_DebuggerSource + "MemoryViewer.pb"
XIncludeFile #DEFAULT_DebuggerSource + "VariableDebug.pb"
XIncludeFile #DEFAULT_DebuggerSource + "History.pb"
XIncludeFile #DEFAULT_DebuggerSource + "WatchList.pb"
XIncludeFile #DEFAULT_DebuggerSource + "DataBreakPoints.pb"
XIncludeFile #DEFAULT_DebuggerSource + "Profiler.pb"
XIncludeFile #DEFAULT_DebuggerSource + "LibraryViewer.pb"
XIncludeFile #DEFAULT_DebuggerSource + "Purifier.pb"
XIncludeFile #DEFAULT_DebuggerSource + "DebuggerGUI.pb"


; Plugins for the LibraryViewer
XIncludeFile #DEFAULT_DebuggerSource + "Plugin_Image.pb"
XIncludeFile #DEFAULT_DebuggerSource + "Plugin_Xml.pb"


; debugger ide-files
XIncludeFile "IDEDebugger.pb"

XIncludeFile "CompilerInterface.pb"
XIncludeFile "Language.pb"
; [ZC-Merge2] moved here from PureBasic.pb (upstream #579 moved the includes into this file) - same place in the list as before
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
; [ZC-Merge2] moved here from PureBasic.pb (upstream #579 moved the includes into this file) - same place in the list as before
XIncludeFile "ZC_FileHeader.pb" ; [ZC-FileHeader] added - must be before SourceManagement.pb
CompilerIf #ZC_Rules	; [ZC-Features]
	Declare ZC_Rules_Check()	; [ZC-Rules] added - called by SaveSourceFile(), it is in ZC_Rules.pb (included near the end)
	Declare ZC_Rules_RunNow()	; [ZC-LintKey] added - Tools > Run Linter (MainMenuEvent)
	Declare ZC_Rules_Changed()	; [ZC-LintPause] added 04/12/2026 - the text changed (ScintillaHighlighting.pb): the timer started
	Declare ZC_Rules_ReadStep()	; [ZC-LintFolder] added 23/12/2026 - reads the next few files of a big folder (the timer, UserInterface.pb)
	Declare ZC_Rules_PauseCheck(bForce.b = #False)	; [ZC-LintPause] typing paused (the timer, UserInterface.pb): checked again
	Declare ZC_Rules_CaretMoved()	; [ZC-LintHold] the cursor moved (ScintillaHighlighting.pb)
	Declare ZC_Rules_LeaveCheck()	; [ZC-LintHold] off the held line for a second (the timer, UserInterface.pb)
	Declare ZC_Rules_Edited(iPos.i, iLinesAdded.i)	; [ZC-LintStale] added 09/12/2026 - the text changed (ScintillaHighlighting.pb): notes grey, the line's own go
	Declare ZC_Rules_StaleTimer()	; [ZC-LintStale] lines moved: the Linter list read again (the timer, UserInterface.pb)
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
	Declare		ZC_LintFix_MenuFor(iLine.i, sTag.s, sNote.s)	; [ZC-ModernLint] the same menu for a note on the Linter page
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
CompilerIf #ZC_Rules	; [ZC-LintTest] added 07/12/2026
	Declare ZC_LintTestRun()	; [ZC-LintTest] Tools > Linter Self-Test - called by MainMenuEvent() (UserInterface.pb), in ZC_LintTest.pb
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
; [ZC-Merge2] moved here from PureBasic.pb (upstream #579 moved the includes into this file) - same place in the list as before
XIncludeFile "ZC_DualView.pb" ; [ZC-DualView] added - split view, after SourceManagement.pb (uses VisibleScintillaGadget)
XIncludeFile "SourceParser.pb"
; [ZC-Merge2] moved here from PureBasic.pb (upstream #579 moved the includes into this file) - same place in the list as before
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
; [ZC-Merge2] moved here from PureBasic.pb (upstream #579 moved the includes into this file) - same place in the list as before
XIncludeFile "ZC_CopyCmdLine.pb"	; [ZC-CopyCmdLine] added 10/12/2026 - Compiler Options: Copy command line
XIncludeFile "AddHelpFiles.pb"
XIncludeFile "ColorSchemes.pb"
XIncludeFile "AutoComplete.pb"
; [ZC-Merge2] moved here from PureBasic.pb (upstream #579 moved the includes into this file) - same place in the list as before
XIncludeFile "ZC_FontPick.pb"	; [ZC-FontPick] added 03/12/2026 - our font window, before Preferences.pb (its font buttons use it)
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
; [ZC-Merge2] moved here from PureBasic.pb (upstream #579 moved the includes into this file) - same place in the list as before
XIncludeFile "ZC_ExpSearch.pb"	; [ZC-ExpSearch] [ZC-ExpOpen] added - the Explorer's regex search + Open in Explorer panel (after Explorer.pb: uses its globals)

CompilerIf #ZC_ShellMenu And #CompileWindows	; [ZC-ShellMenu] added 23/11/2026
	XIncludeFile "ZC_ExpShellMenu.pb"		; the Windows shell's right-click menu in the Explorer panel (after ZC_ExpSearch.pb: uses its menu procedures)
CompilerEndIf
XIncludeFile "ProjectPanel.pb"
XIncludeFile "ColorPicker.pb"
XIncludeFile "ProcedureBrowser.pb"
XIncludeFile "VariableViewer.pb"
; [ZC-Merge2] moved here from PureBasic.pb (upstream #579 moved the includes into this file) - same place in the list as before
XIncludeFile "ZC_Zones.pb"	; [ZC-LogZone] added - the side zones (error log Left / Right), after VariableViewer.pb (uses its dock layout)
XIncludeFile "ZC_TbIcons.pbi"		; [ZC-TbVector] added 30/11/2026 - our own vector toolbar icons (the "ZC Vector" style), used by ZC_Toolbar.pb
XIncludeFile "ZC_Toolbar.pb"; [ZC-Toolbar] added - our own toolbar (Top / Bottom / Left / Right, icon size, text), after ZC_Zones.pb
CompilerIf #CompileLinuxGtk2 = 0 ; WebViewGadget needs webkit2gtk, which is GTK3 only and aborts a GTK2 process at startup
  XIncludeFile "HelpTool.pb"
CompilerEndIf
XIncludeFile "Issues.pb"
; [ZC-Merge2] moved here from PureBasic.pb (upstream #579 moved the includes into this file) - same place in the list as before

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
; [ZC-Merge2] moved here from PureBasic.pb (upstream #579 moved the includes into this file) - same place in the list as before
CompilerIf #ZC_Minimap	; [ZC-Features]
	XIncludeFile "ZC_Minimap.pb"	; [ZC-Minimap] added - the code minimap beside the editor (after ScintillaHighlighting.pb: uses its editor messages)
CompilerEndIf
XIncludeFile "CodeViewer.pb"
XIncludeFile "DisplayMacroError.pb"
XIncludeFile "Templates.pb"
; [ZC-Merge2] moved here from PureBasic.pb (upstream #579 moved the includes into this file) - same place in the list as before

CompilerIf #ZC_ModTemplates	; [ZC-Features]
	XIncludeFile "ZC_ModuleTemplates.pb"	; [ZC-ModTpl] added - your modules in the Templates panel, after Templates.pb (uses its list and tree)
CompilerEndIf

XIncludeFile "ToolsPanel.pb"
; [ZC-Merge2] moved here from PureBasic.pb (upstream #579 moved the includes into this file) - same place in the list as before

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
XIncludeFile "ZC_Strips.pb"	; [ZC-ModernStrips] added 09/12/2026 - the modern look's tool-window strips (after ZC_LogTabs.pb: uses its tabs)
XIncludeFile "ZC_FlatCtl.pb"	; [ZC-ModernFlat] added 09/12/2026 - the tool panels' small buttons, filter boxes and tick boxes flat in the modern look
XIncludeFile "ZC_StatusBar.pb"	; [ZC-ModernStatus] added 09/12/2026 - the modern look's flat status bar (after ZC_Strips.pb: uses ZC_Strip_Click())
XIncludeFile "ZC_Progress.pb"	; [ZC-Progress] added 10/12/2026 - the progress bar on the status bar (after ZC_StatusBar.pb: drawn by it)
XIncludeFile "ZC_MsgBox.pb"	; [ZC-ModernMsg] added 09/12/2026 - the modern look's message box (MessageRequesterSafe() asks it first)
XIncludeFile "ZC_PrefSearch.pb"	; [ZC-PrefSearch] added 09/12/2026 - Preferences: the search box, the flat page list
XIncludeFile "ZC_PageKeys.pb"	; [ZC-PageKeys] added 10/12/2026 - the IDE's shortcuts work while a page has the keyboard (before the pages: they use it)
XIncludeFile "ZC_Welcome.pb"	; [ZC-Welcome] added 09/12/2026 - the Welcome page (Help menu, start-up)
CompilerIf #ZC_Navigate	; [ZC-Navigate] added 24/11/2026
	XIncludeFile "ZC_Navigate.pb"	; Go to Definition / References / Rename / Back / Go to Symbol (after ProcedureBrowser.pb: uses its file list)
CompilerEndIf
XIncludeFile "ZC_PageCode.pb"	; [ZC-PageCode] added 10/12/2026 - code on the pages in the editor's colours (before the pages: they use it)
XIncludeFile "ZC_FindPage.pb"	; [ZC-ModernFind] added 10/12/2026 - the modern look's Find results page (after ZC_Welcome.pb and ZC_Navigate.pb: uses them)
XIncludeFile "ZC_LintPage.pb"	; [ZC-ModernLint] added 10/12/2026 - the modern look's Linter page (after ZC_LintView.pb and ZC_Welcome.pb: uses them)
XIncludeFile "ZC_StylePage.pb"	; [ZC-ModernStyler] added 10/12/2026 - the modern look's Code Styler window (after ZC_CodeStyle.pb and ZC_Welcome.pb: uses them)
XIncludeFile "ZC_OptPage.pb"	; [ZC-ModernOpts] added 10/12/2026 - the modern look's options windows: Format Code, Code Styler (after ZC_Welcome.pb: uses it)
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

CompilerIf #ZC_Rules	; [ZC-LintTest] added 07/12/2026
	XIncludeFile "ZC_LintTest.pb"	; [ZC-LintTest] Tools > Linter Self-Test (uses ZC_Rules.pb)
CompilerEndIf

CompilerIf #ZC_Cleanup And #ZC_Rules	; [ZC-Features]
	XIncludeFile "ZC_Cleanup.pb"	; [ZC-Cleanup] added - Tools > Garbage Cleaner (+ ZC_Cleanup.xml; after ZC_Rules.pb and ZC_Minimap.pb: uses both)
	XIncludeFile "ZC_CleanPage.pb"	; [ZC-ModernCleaner] added 10/12/2026 - the modern look's Garbage Cleaner window (uses ZC_Cleanup.pb and ZC_Welcome.pb)
CompilerEndIf

; crossplatform debugging helpers
XIncludeFile "Debugging.pb"
