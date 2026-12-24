; --------------------------------------------------------------------------------------------
;  Copyright (c) Fantaisie Software. All rights reserved.
;  Dual licensed under the GPL and Fantaisie Software licenses.
;  See LICENSE and LICENSE-FANTAISIE in the project root for license information.
; --------------------------------------------------------------------------------------------
;  [ZC-Licence] MODIFIED FILE - changed by Zeb & Claude (unofficial dark-mode IDE fork, not by Fantaisie Software).
;  Based on fantaisie-software/purebasic, branch devel, commit d6bf109 of 2026-11-18 ([ZC-Merge] merged 2026-11-20, first based on edb9c0e of 2026-10-08). Last modified 2026-12-11 ([ZC-LogSame] the log panel's tabs the same background); 2026-12-10 ([ZC-ModernFind] Preferences: the Find results page in the new colours); 2026-12-10 ([ZC-ModernStatus6] ChangeStatus() notes Quick Help's text; [ZC-QuickHelpNow] and redraws the status bar at once); 2026-12-09 ([ZC-LintStale] #TIMER_ZCLintStale; [ZC-ModernFrame] ZC_ThemeApply() when the main window opens; [ZC-ModernStrips] the side strips made and laid out; [ZC-ModernStatus] the flat status bar; [ZC-Welcome] Help > Welcome page); 2026-12-07 ([ZC-LintTest] Tools > Linter Self-Test); 2026-12-04 ([ZC-LintPause] #TIMER_ZCLintPause: the Linter checks when typing pauses); 2026-12-03 ([ZC-MenuOrder] the Edit and Tools menus sorted into groups; [ZC-ShowAll] Edit > Show All Characters (Ctrl+Alt+W); [ZC-Toolchain] Compiler > Advanced C Options...); before: 2026-12-01 ([ZC-MenuBarFont] the menu bar in the Menu font; [ZC-UIFontLive] the file tabs as tall as the windows font needs; [ZC-PanelFontLater] a waiting tree gets the panel font when its tab is clicked); before: 2026-11-30 ([ZC-ApplyTime] timing marks for the slow Apply - [ZC-LogsOut] removed again 2026-11-30); before: 2026-11-29 ([ZC-Report] Help > Report a Problem...); 2026-11-28 ([ZC-QuickFix] Edit > Quick Fix (Ctrl+.), its menu items, #ZC_Event_QuickFix); 2026-11-26 ([ZC-GUILink] Tools > GUI Builder; earlier: [ZC-Lang4] the log tab names in the IDE's language); 2026-11-24 ([ZC-LintKey] Run Linter menu item; [ZC-SplitDrag5] the log divider drags as a line; [ZC-LogTabs] Log | Linter | Console tabs; [ZC-Console] the console hooked in); 2026-11-23 ([ZC-ExpOpen] Open in Explorer panel in the editor menu; [ZC-ExpSearch] its search timer; [ZC-ExpMenu] Copy Path / Insert Path menu events); 2026-11-22 ([ZC-LintView] Linter notes left of the log; [ZC-LiveAssist] live check / parameter hints / change bars); 2026-11-21 ([ZC-TplSearch] search row in the Templates panel, [ZC-TplFast] search timer); 2026-11-16 ([ZC-Palette], [ZC-Sticky], [ZC-XmlPreview]); 2026-11-13 ([ZC-FlowBtn]; 2026-11-11 [ZC-Versions]; 2026-11-05 [ZC-LogZone]).
;  Every change is marked [ZC-...]; see CHANGES-DarkMode.txt. Changes released under the GPL v3.
;  [ZC-Credit] Extra term for these changes (GPL v3 s.7b): keep the Zeb & Claude credit - see ZC-NOTICE.txt.
; --------------------------------------------------------------------------------------------


Global RunOnceMessageID ; setup in WindowsMisc.pb, handled in here, because messages are posted to the queue

#WINDOW_Main_Flags = #PB_Window_Invisible | #PB_Window_SizeGadget | #PB_Window_MaximizeGadget | #PB_Window_MinimizeGadget | #PB_Window_SystemMenu

Procedure StartupCheckScreenReader()
  Protected i, *Source, *ToolData.ToolsPanelEntry, PanelTool.ToolsPanelInterface
  
  ; Only ask this on the first start so we do not annoy the user
  If ScreenReaderChecked = #False 
    
    If IsScreenReaderActive()
      If MessageRequester(#ProductName$, Language("Misc", "AskScreenReader"), #PB_MessageRequester_YesNo) = #PB_MessageRequester_Yes
        
        ; Set the accessibility flag and disable related options
        EnableAccessibility = #True
        EnableMenuIcons = #False
        
        ; Switch to the "Accessibility" scheme
        Restore AccessibilityColorScheme
        Read.l ToolsPanelFrontColor
        Read.l ToolsPanelBackColor
        For i = 0 To #COLOR_Last
          Read.l Colors(i)\UserValue
        Next i
        
        ; Refresh the main menu
        CreateIDEMenu()
        CreateIDEPopupMenu()
        
        ; Refresh editor colors
        CalculateHighlightingColors()
        *Source = *ActiveSource
        ForEach FileList()
          If @FileList() <> *ProjectInfo
            *ActiveSource = @FileList()

            If EnableColoring
              SetUpHighlightingColors() ; needed for every gadget individually now (scintilla)
              SetBackgroundColor()
              SetLineNumberColor()
              UpdateHighlighting()   ; highlight everything after a prefs update
            Else
              RemoveAllColoring()
            EndIf
          EndIf
        Next FileList()
        ChangeCurrentElement(FileList(), *Source)
        *ActiveSource = *Source
        
        ; Destroy and recreate toolspanel for the color change
        ForEach UsedPanelTools()
          *ToolData.ToolsPanelEntry = UsedPanelTools()
          If *ToolData\NeedDestroyFunction
            PanelTool.ToolsPanelInterface = UsedPanelTools()
            PanelTool\DestroyFunction()
          EndIf
        Next UsedPanelTools()
        
        If IsGadget(#GADGET_ToolsPanel)
          ClearGadgetItems(#GADGET_ToolsPanel) ; no more freegadget
        EndIf
        
        ToolsPanel_Create(#True)
        ZC_LogColours()	; [ZC-LogSame] (was ToolsPanel_ApplyColors(#GADGET_ErrorLog))
        CompilerIf #ZC_Rules		; [ZC-LintView]
        	ZC_LintView_Colours()	; [ZC-LintView] the Linter notes follow the new colours
        CompilerEndIf				; [ZC-LintView]
        CompilerIf #ZC_Console		; [ZC-Console] added
        	ZC_Console_Colours()	; [ZC-Console] the console too
        CompilerEndIf				; [ZC-Console]
        CompilerIf #ZC_Navigate		; [ZC-Navigate] added
        	ZC_Nav_RefsColours()	; the References tab too
        CompilerEndIf
        
      EndIf
      
      ScreenReaderChecked = #True
      SavePreferences()
    EndIf
    
  EndIf
  
EndProcedure


Procedure CreateIDEMenu()
  Protected Result
  
  ; note: there is no flicker fix directly in here. The code that calls CreateIDEMenu()
  ; is responsible for calling Start.../StopFlickerFix()
  ; this allows for more flexibility in whether or not to redraw the window after the fix
  
  If EnableMenuIcons
    *MainMenu = CreateImageMenu(#MENU, WindowID(#WINDOW_Main))
  Else
    *MainMenu = CreateMenu(#MENU, WindowID(#WINDOW_Main))
  EndIf
  
  If *MainMenu
    
    MenuTitle(Language("MenuTitle","File"))
    
    ShortcutMenuItem(#MENU_New   , Language("MenuItem","New"))
    ShortcutMenuItem(#MENU_Open  , Language("MenuItem","Open"))
    ShortcutMenuItem(#MENU_Save  , Language("MenuItem","Save"))
    ShortcutMenuItem(#MENU_SaveAs, Language("MenuItem","SaveAs"))
    ShortcutMenuItem(#MENU_SaveAll, Language("MenuItem","SaveAll"))
    ShortcutMenuItem(#MENU_Reload, Language("MenuItem","Reload"))
    ShortcutMenuItem(#MENU_Close , Language("MenuItem","Close"))
    ShortcutMenuItem(#MENU_CloseAll, Language("MenuItem","CloseAll"))
    ShortcutMenuItem(#MENU_DiffCurrent, Language("MenuItem","DiffCurrent"))
    MenuBar()
    ShortcutMenuItem(#MENU_ShowInFolder, Language("MenuItem","ShowInFolder"))
    MenuBar()
    OpenSubMenu(Language("MenuItem","FileFormat"))
    ShortcutMenuItem(#MENU_EncodingPlain,  Language("MenuItem", "EncodingPlain"))
    ShortcutMenuItem(#MENU_EncodingUtf8,   Language("MenuItem", "EncodingUtf8"))
    MenuBar()
    ShortcutMenuItem(#MENU_NewlineWindows, Language("MenuItem", "NewlineWindows"))
    ShortcutMenuItem(#MENU_NewlineLinux,   Language("MenuItem", "NewlineLinux"))
    ShortcutMenuItem(#MENU_NewlineMacOS,   Language("MenuItem", "NewlineMacOS"))
    CloseSubMenu()
    
    CompilerIf #CompileMac = #False
      MenuBar()
    CompilerEndIf
    
    ShortcutMenuItem(#MENU_Preference, Language("MenuItem","Preferences"))
    MenuBar()
    ShortcutMenuItem(#MENU_EditHistory, Language("MenuItem", "EditHistory"))
    OpenSubMenu(Language("MenuItem","RecentFiles"))
    RecentFiles_AddMenuEntries(#False)
    CloseSubMenu()
    
    CompilerIf #CompileMac = #False
      MenuBar()
    CompilerEndIf
    
    ShortcutMenuItem(#MENU_Exit, Language("MenuItem","Quit"))
    
    
    MenuTitle(Language("MenuTitle","Edit"))
    
    
	; [ZC-MenuOrder] 03/12/2026 - the Edit menu sorted into groups (our additions were all at the end of the
	; navigation group): undo | clipboard + select | code changes | snippets | going places | view | folds |
	; markers | find. Same items, same ids and shortcuts - only the order and the separators changed.
    ShortcutMenuItem(#MENU_Undo, Language("MenuItem","Undo"))
    ShortcutMenuItem(#MENU_Redo, Language("MenuItem","Redo"))
    MenuBar()
    ShortcutMenuItem(#MENU_Cut  , Language("MenuItem","Cut"))
    ShortcutMenuItem(#MENU_Copy , Language("MenuItem","Copy"))
    ShortcutMenuItem(#MENU_Paste, Language("MenuItem","Paste"))
    ShortcutMenuItem(#MENU_PasteAsComment, Language("MenuItem","PasteComment"))
    ShortcutMenuItem(#MENU_SelectAll, Language("MenuItem","SelectAll"))		; [ZC-MenuOrder] was on its own after the code items
    MenuBar()
    ShortcutMenuItem(#MENU_CommentSelection,   Language("MenuItem","InsertComment"))
    ShortcutMenuItem(#MENU_UnCommentSelection, Language("MenuItem","RemoveComment"))
    ShortcutMenuItem(#MENU_AutoIndent, Language("MenuItem","AutoIndent"))
	CompilerIf #ZC_CodeStyle	; [ZC-Features]
		ShortcutMenuItem(#MENU_ZCCodeStyle, Language("MenuItem","ZCCodeStyle"))	; [ZC-CodeStyle] [ZC-StylerKey] Ctrl+Alt+Y
		ShortcutMenuItem(#MENU_ZCFormat, Language("MenuItem","ZCFormat"))		; [ZC-Format] added 25/11/2026 - Ctrl+Alt+F
	CompilerEndIf
	CompilerIf #ZC_Navigate	; [ZC-MenuOrder] the code changing items here (were in the navigation group)
		ShortcutMenuItem(#MENU_ZCRename,	Language("MenuItem","ZCRename"))		; [ZC-Navigate]
		CompilerIf #ZC_Extract	; [ZC-Extract] added 25/11/2026
			ShortcutMenuItem(#MENU_ZCExtract,	Language("MenuItem","ZCExtract"))
		CompilerEndIf
		CompilerIf #ZC_Rules		; [ZC-QuickFix] added 28/11/2026 - Ctrl+.
			ShortcutMenuItem(#MENU_ZCQuickFix,	Language("MenuItem","ZCQuickFix"))
		CompilerEndIf
		CompilerIf #ZC_Snippets	; [ZC-Snippets] added 25/11/2026 - [ZC-MenuOrder] their own group
			MenuBar()
			ShortcutMenuItem(#MENU_ZCSnipInsert,	Language("MenuItem","ZCSnipInsert"))	; [ZC-SnipKey] Ctrl+J
			ShortcutMenuItem(#MENU_ZCSnipMenu,	Language("MenuItem","ZCSnipMenu"))	; [ZC-SnipGroups] Ctrl+Alt+J
			MenuItem(#MENU_ZCSnipSave,		Language("MenuItem","ZCSnipSave"), ToolbarMenuImage(#MENU_ZCSnipSave))		; [ZC-SnipSave] [ZC-TbMenuIcons2] + its icon
			MenuItem(#MENU_ZCSnippets,		Language("MenuItem","ZCSnippets"), ToolbarMenuImage(#MENU_ZCSnippets))	; [ZC-TbMenuIcons2] + its icon
		CompilerEndIf
	CompilerEndIf
    MenuBar()
    ShortcutMenuItem(#MENU_Goto, Language("MenuItem","Goto"))
    ShortcutMenuItem(#MENU_JumpToKeyword, Language("MenuItem","JumpToKeyword"))
    ShortcutMenuItem(#MENU_LastViewedLine, Language("MenuItem","LastViewedLine"))
	CompilerIf #ZC_Navigate	; [ZC-Navigate] added 24/11/2026 - code navigation [ZC-MenuOrder] in the same group as Goto
		ShortcutMenuItem(#MENU_ZCGotoDef,	Language("MenuItem","ZCGotoDef"))
		ShortcutMenuItem(#MENU_ZCPeekDef,	Language("MenuItem","ZCPeekDef"))		; [ZC-NavMenu]
		ShortcutMenuItem(#MENU_ZCFindRefs,	Language("MenuItem","ZCFindRefs"))
		ShortcutMenuItem(#MENU_ZCSymbols,	Language("MenuItem","ZCSymbols"))
		ShortcutMenuItem(#MENU_ZCNavBack,	Language("MenuItem","ZCNavBack"))
		ShortcutMenuItem(#MENU_ZCNavFwd,	Language("MenuItem","ZCNavFwd"))
	CompilerEndIf			; [ZC-Navigate]
	MenuBar()															; [ZC-MenuOrder] the view group: what the editor shows
	ShortcutMenuItem(#MENU_ZCShowAll,	Language("MenuItem","ZCShowAll"))			; [ZC-ShowAll] added 03/12/2026 - Ctrl+Alt+W, ticked when on
	SetMenuItemState(#MENU, #MENU_ZCShowAll, Bool(ShowWhiteSpace And gbZCShowEOL))
	CompilerIf #ZC_Navigate
		ShortcutMenuItem(#MENU_ZCHighlight,	Language("MenuItem","ZCHighlight"))	; [ZC-NavMenu]
		CompilerIf #ZC_Spell		; [ZC-Spell] added 25/11/2026 - ticked when on
			MenuItem(#MENU_ZCSpellToggle,	Language("MenuItem","ZCSpellToggle"))
			SetMenuItemState(#MENU, #MENU_ZCSpellToggle, bZC_Spell_IsOn())
		CompilerEndIf
	CompilerEndIf
	CompilerIf #ZC_Palette	; [ZC-Features]
		ShortcutMenuItem(#MENU_ZCPalette, Language("MenuItem","ZCPalette"))	; [ZC-Palette] added - Ctrl+Shift+P
	CompilerEndIf			; [ZC-Palette]
    
    If EnableFolding
      MenuBar()
      ShortcutMenuItem(#MENU_ToggleThisFold, Language("MenuItem","ToggleThisFold"))
      ShortcutMenuItem(#MENU_ToggleFolds, Language("MenuItem","ToggleFolds"))
    EndIf
    
    If EnableMarkers
      MenuBar()
      ShortcutMenuItem(#MENU_AddMarker,    Language("MenuItem","AddMarker"))
      ShortcutMenuItem(#MENU_JumpToMarker, Language("MenuItem","JumpToMarker"))
      ShortcutMenuItem(#MENU_ClearMarkers, Language("MenuItem","ClearMarkers"))
    EndIf
    
    MenuBar()
    ShortcutMenuItem(#MENU_Find, Language("MenuItem","Find"))
    ShortcutMenuItem(#MENU_FindNext, Language("MenuItem","FindNext"))
    ShortcutMenuItem(#MENU_FindPrevious, Language("MenuItem","FindPrevious"))
    ShortcutMenuItem(#MENU_Replace, Language("MenuItem","Replace"))			; [ZC-MenuOrder] was after Find in Files
    ShortcutMenuItem(#MENU_FindInFiles, Language("MenuItem","FindInFiles"))
	CompilerIf #ZC_Navigate And #ZC_ReplFiles	; [ZC-ReplFiles] added 25/11/2026 - [ZC-MenuOrder] beside Find in Files
		ShortcutMenuItem(#MENU_ZCReplFiles,	Language("MenuItem","ZCReplFiles"))
	CompilerEndIf
    
    MenuTitle(Language("MenuTitle","Project"))
    
    ShortcutMenuItem(#MENU_NewProject, Language("MenuItem","NewProject"))
    ShortcutMenuItem(#MENU_OpenProject, Language("MenuItem","OpenProject"))
    OpenSubMenu(Language("MenuItem","RecentProjects"))
    RecentFiles_AddMenuEntries(#True)
    CloseSubMenu()
    ShortcutMenuItem(#MENU_CloseProject, Language("MenuItem","CloseProject"))
    
    MenuBar()
    ShortcutMenuItem(#MENU_ProjectOptions, Language("MenuItem","ProjectOptions"))
    ShortcutMenuItem(#MENU_AddProjectFile, Language("MenuItem","AddProjectFile"))
    ShortcutMenuItem(#MENU_RemoveProjectFile, Language("MenuItem","RemoveProjectFile"))
    
    MenuBar()
    ShortcutMenuItem(#MENU_OpenProjectFolder, Language("MenuItem","OpenProjectFolder"))
    
    CompilerIf Not #SpiderBasic
      MenuTitle(Language("MenuTitle","Form"))
      
      ShortcutMenuItem(#MENU_NewForm, Language("MenuItem","NewForm"))
      
      MenuBar()
      ShortcutMenuItem(#MENU_FormSwitch, Language("MenuItem","FormSwitch"))
      
      MenuBar()
      ShortcutMenuItem(#MENU_Duplicate, Language("MenuItem","FormDuplicate"))
      ShortcutMenuItem(#MENU_FormImageManager, Language("MenuItem","FormImageManager"))
    CompilerEndIf
    
    MenuTitle(Language("MenuTitle","Compiler"))
    
    ShortcutMenuItem(#MENU_CompileRun      , Language("MenuItem","Compile"))
    CompilerIf Not #SpiderBasic
      ShortcutMenuItem(#MENU_RunExe          , Language("MenuItem","RunExe"))
    CompilerEndIf
    ShortcutMenuItem(#MENU_SyntaxCheck     , Language("MenuItem","SyntaxCheck"))
    
    MenuBar()
    ShortcutMenuItem(#MENU_DebuggerCompile, Language("MenuItem","DebuggerCompile"))
    ShortcutMenuItem(#MENU_NoDebuggerCompile, Language("MenuItem","NoDebuggerCompile"))
    
    MenuBar()
    ShortcutMenuItem(#MENU_RestartCompiler , Language("MenuItem","RestartCompiler"))
    
    MenuBar()
    ShortcutMenuItem(#MENU_CompilerOption  , Language("MenuItem","CompilerOptions"))
	CompilerIf #ZC_Toolchain And #CompileWindows	; [ZC-Toolchain] added 03/12/2026 - Compiler > Advanced C Options... (ZC_Toolchain.pb)
		MenuItem(#MENU_ZCToolchain, Language("MenuItem","ZCToolchain"), ToolbarMenuImage(#MENU_ZCToolchain))
	CompilerEndIf								; [ZC-Toolchain]
    ShortcutMenuItem(#MENU_CreateExecutable, Language("MenuItem","CreateExe")) ; Will be "Create App" in SpiderBasic
    
    MenuBar()
    OpenSubMenu(Language("MenuItem","SetDefaultTarget"))
    AddProjectDefaultMenuEntries()
    CloseSubMenu()
    
    OpenSubMenu(Language("MenuItem","BuildTarget"))
    AddProjectBuildMenuEntries()
    CloseSubMenu()
    
    ShortcutMenuItem(#MENU_BuildAllTargets, Language("MenuItem","BuildAllTargets"))
    
    
    MenuTitle(Language("MenuTitle","Debugger"))
    
    *DebuggerMenuItem = ShortcutMenuItem(#MENU_Debugger   , Language("MenuItem","Debugger"))
    MenuBar()
    
    CompilerIf Not #SpiderBasic
      ShortcutMenuItem(#MENU_Stop, Language("MenuItem", "Stop"))
      ShortcutMenuItem(#MENU_Run, Language("MenuItem", "Run"))
    CompilerEndIf
      ShortcutMenuItem(#MENU_Kill, Language("MenuItem", "Kill"))
    CompilerIf Not #SpiderBasic
      MenuBar()
      ShortcutMenuItem(#MENU_Step, Language("MenuItem", "Step"))
      ShortcutMenuItem(#MENU_StepX, Language("MenuItem", "StepX"))
      ShortcutMenuItem(#MENU_StepOver, Language("MenuItem", "StepOver"))
      ShortcutMenuItem(#MENU_StepOut, Language("MenuItem", "StepOut"))
			MenuBar()																		; [ZC-Trace]
			ShortcutMenuItem(#MENU_ZCTrace, Language("MenuItem", "ZCTrace"))				; [ZC-Trace] Shift+F8
			MenuItem(#MENU_ZCTraceSpeed, Language("MenuItem", "ZCTraceSpeed"), ToolbarMenuImage(#MENU_ZCTraceSpeed))			; [ZC-Trace] [ZC-TbMenuIcons2] + its icon
			MenuItem(#MENU_ZCTraceOver, Language("MenuItem", "ZCTraceOver"))				; [ZC-Trace]
			SetMenuItemState(#MENU, #MENU_ZCTraceOver, giZCTraceOver)						; [ZC-Trace]
      MenuBar()
      ShortcutMenuItem(#MENU_BreakPoint, Language("MenuItem", "BreakPoint"))
      ShortcutMenuItem(#MENU_BreakClear, Language("MenuItem", "BreakClear"))
      ShortcutMenuItem(#MENU_DataBreakPoints, Language("MenuItem", "DataBreakPoints"))
      MenuBar()
    CompilerEndIf
    
    If AlwaysHideLog = 0
      OpenSubMenu(Language("MenuItem","ErrorLog"))
      *ErrorLogMenuItem = ShortcutMenuItem(#MENU_ShowLog, Language("MenuItem", "ShowLog"))
      If *ActiveSource
        If *ActiveSource = *ProjectInfo Or *ActiveSource\ProjectFile
          SetMenuItemState(#MENU, #MENU_ShowLog, ProjectShowLog)
        Else
          SetMenuItemState(#MENU, #MENU_ShowLog, *ActiveSource\ErrorLog)
        EndIf
      EndIf
      MenuBar()
      ShortcutMenuItem(#MENU_ClearLog, Language("MenuItem", "ClearLog"))
      ShortcutMenuItem(#MENU_CopyLog, Language("MenuItem", "CopyLog"))
      MenuBar()
      ShortcutMenuItem(#MENU_ClearErrorMarks, Language("MenuItem","ClearErrorMarks"))
      CloseSubMenu()
      
    Else
      ShortcutMenuItem(#MENU_ClearErrorMarks, Language("MenuItem","ClearErrorMarks")) ; this one makes sense without the log even
    EndIf
    
    MenuBar()
    ShortcutMenuItem(#MENU_DebugOutput, Language("MenuItem", "DebugOutput"))
    
    CompilerIf Not #SpiderBasic
      ShortcutMenuItem(#MENU_Watchlist, Language("MenuItem", "WatchList"))
      ShortcutMenuItem(#MENU_VariableList, Language("MenuItem", "VariableList"))
      ShortcutMenuItem(#MENU_Profiler, Language("MenuItem", "Profiler"))
      ShortcutMenuItem(#MENU_History, Language("MenuItem", "History"))
      ShortcutMenuItem(#MENU_Memory, Language("MenuItem", "Memory"))
      ShortcutMenuItem(#MENU_LibraryViewer, Language("MenuItem","LibraryViewer"))
      ShortcutMenuItem(#MENU_DebugAsm, Language("MenuItem", "DebugAsm"))
      ShortcutMenuItem(#MENU_Purifier, Language("MenuItem", "Purifier"))
      ;     MenuBar()
      ;     ShortcutMenuItem(#MENU_CPUMonitor, Language("MenuItem","CPUMonitor"))
      
      ;     If IsCPUMonitorInitialized = 0
      ;       DisableMenuItem(#MENU, #MENU_CPUMonitor, 1)
      ;     EndIf
    CompilerEndIf
    
    MenuTitle(Language("MenuTitle","Tools"))
    
	; [ZC-MenuOrder] 03/12/2026 - the Tools menu sorted into groups (our additions were in the middle of the panels):
	; viewers | the tool panels | code checks | pictures of the code and GUI | converters. Same items, same ids.
    CompilerIf #SpiderBasic
      ShortcutMenuItem(#MENU_WebView, Language("MenuItem","WebView"))
    CompilerElse
      ShortcutMenuItem(#MENU_VisualDesigner , Language("MenuItem","VisualDesigner"))
    CompilerEndIf
    ShortcutMenuItem(#MENU_FileViewer, Language("MenuItem","FileViewer"))
    ShortcutMenuItem(#MENU_StructureViewer, Language("MenuItem","StructureViewer"))
    ShortcutMenuItem(#MENU_VariableViewer, Language("MenuItem","VariableViewer"))
    ShortcutMenuItem(#MENU_Diff, Language("MenuItem","Diff"))
    MenuBar()																	; [ZC-MenuOrder] the tool panels
    ShortcutMenuItem(#MENU_ProcedureBrowser, Language("MenuItem","ProcedureBrowser"))
    ShortcutMenuItem(#MENU_Issues, Language("MenuItem","Issues"))
    ShortcutMenuItem(#MENU_ProjectPanel, Language("MenuItem","ProjectPanel"))
    ShortcutMenuItem(#MENU_Templates, Language("MenuItem","Templates"))
    ShortcutMenuItem(#MENU_Explorer, Language("MenuItem","Explorer"))
    ShortcutMenuItem(#MENU_ColorPicker, Language("MenuItem","ColorPicker"))
    ShortcutMenuItem(#MENU_AsciiTable, Language("MenuItem","AsciiTable"))
	CompilerIf #ZC_Rules			; [ZC-LintKey] added 24/11/2026 - Tools > Run Linter (Ctrl+Alt+L) [ZC-MenuOrder] the code checks
		MenuBar()
		ShortcutMenuItem(#MENU_ZCLint, Language("MenuItem","ZCLint"))
		CompilerIf #ZC_Cleanup		; [ZC-Features]
			ShortcutMenuItem(#MENU_ZCCleanup, Language("MenuItem","ZCCleanup"))	; [ZC-Cleanup] added - ZC_Cleanup.pb [ZC-LintKey] ShortcutMenuItem (was MenuItem): Ctrl+Alt+G
		CompilerEndIf
		MenuItem(#MENU_ZCLintTest, Language("MenuItem","ZCLintTest"))	; [ZC-LintTest] added 07/12/2026 - ZC_LintTest.pb
	CompilerEndIf					; [ZC-LintKey]
	MenuBar()																	; [ZC-MenuOrder] pictures of the code and the GUI
	CompilerIf #ZC_FlowChart	; [ZC-Features]
		ShortcutMenuItem(#MENU_FlowChart, Language("MenuItem","FlowChart"))	; [ZC-FlowChart]
		ShortcutMenuItem(#MENU_FlowChartVar, Language("MenuItem","FlowChartVar"))	; [ZC-FlowVar]
	CompilerEndIf
	CompilerIf #ZC_CallMap			; [ZC-Features]
		MenuItem(#MENU_ZCCallMap, Language("MenuItem","ZCCallMap"), ToolbarMenuImage(#MENU_ZCCallMap))		; [ZC-CallMap] added - ZC_CallMap.pb [ZC-TbMenuIcons2] + its icon
	CompilerEndIf					; [ZC-CallMap]
	CompilerIf #ZC_XmlPreview		; [ZC-Features]
		MenuItem(#MENU_ZCXmlPreview, Language("MenuItem","ZCXmlPreview"), ToolbarMenuImage(#MENU_ZCXmlPreview))	; [ZC-XmlPreview] added - ZC_XmlPreview.pb [ZC-TbMenuIcons2] + its icon
	CompilerEndIf					; [ZC-XmlPreview]
	MenuItem(#MENU_ZCGUIBuilder, Language("MenuItem","ZCGUIBuilder"), ToolbarMenuImage(#MENU_ZCGUIBuilder))	; [ZC-GUILink] added 26/11/2026 - ZC_GUIBuilderLink.pb [ZC-TbMenuIcons2] + its icon
	CompilerIf #ZC_Translate Or #ZC_CodeStyleCore	; [ZC-MenuOrder] the converters
		MenuBar()
	CompilerEndIf
	CompilerIf #ZC_Translate	; [ZC-Features]
		MenuItem(#MENU_ZCTranslate, Language("MenuItem","ZCTranslate"), ToolbarMenuImage(#MENU_ZCTranslate))	; [ZC-Translate] ZC_Translate.pb [ZC-TbMenuIcons2] + its icon
	CompilerEndIf
	CompilerIf #ZC_CodeStyleCore	; [ZC-PBNames] ZC_PBNames.pbi (included by ZC_CodeStyle.pb)
		MenuItem(#MENU_ZCPBNames, Language("MenuItem","ZCPBNames"), ToolbarMenuImage(#MENU_ZCPBNames))	; [ZC-TbMenuIcons2] + its icon
	CompilerEndIf
    
    MenuBar()
    ShortcutMenuItem(#MENU_AddTools, Language("MenuItem","AddTools"))
    AddTools_AddMenuEntries()
    
    
    MenuTitle(Language("MenuTitle","Help"))
    ShortcutMenuItem(#MENU_Help , Language("MenuItem","Help"))
	MenuItem(#MENU_ZCWelcome, Language("MenuItem","ZCWelcome"))	; [ZC-Welcome] the Welcome page (ZC_Welcome.pb)
    MenuItem(#MENU_ZCGuide, Language("MenuItem","ZCGuide"), ToolbarMenuImage(#MENU_ZCGuide))	; [ZC-GuideMenu] the E-PBIde guide, Help\E-PBIde-Guide.pdf [ZC-TbMenuIcons2] + its icon
    MenuItem(#MENU_ZCDarkGuide, Language("MenuItem","ZCDarkGuide"), ToolbarMenuImage(#MENU_ZCDarkGuide))	; [ZC-GuideMenu] the DarkMode reference, Help\Module_DarkMode.pdf [ZC-TbMenuIcons2] + its icon
	MenuBar()																	; [ZC-Report] added 29/11/2026
	MenuItem(#MENU_ZCReport, Language("MenuItem","ZCReport"), ToolbarMenuImage(#MENU_ZCReport))				; [ZC-Report] everything a bug report needs, ready to paste [ZC-TbMenuIcons2] + its icon
    
    If AddHelpFiles_Count > 0
      MenuBar()
      OpenSubMenu(Language("MenuItem","ExternalHelp"))
      AddHelpFiles_AddMenuEntries()
      CloseSubMenu()
      
      CompilerIf #CompileMac = #False ; No 'About' menu on Mac, so no need for a separator
        MenuBar()
      CompilerEndIf
    EndIf
    
    CompilerIf Not #SpiderBasic
      ShortcutMenuItem(#MENU_UpdateCheck, Language("MenuItem","UpdateCheck"))
    CompilerEndIf
    
    CompilerIf #DEBUG
      MenuItem(#MENU_Debugging, "Debugging...") ; special menu item for IDE debugging
    CompilerEndIf
    
    ShortcutMenuItem(#MENU_About, Language("MenuItem","About"))

    Result = 1
    
    UpdateMenuStates()
    SetDebuggerMenuStates()

		CompilerIf #CompileWindows			; [ZC-MenuBarFont] the menu bar's titles (File, Edit ...) in the Menu font too
			DarkMode::MenuBarFont(WindowID(#WINDOW_Main))
		CompilerEndIf
  EndIf
  
  ProcedureReturn Result
EndProcedure

Procedure CreateIDEPopupMenu()
  Protected *Popup
  
  If IsMenu(#POPUPMENU)
    FreeMenu(#POPUPMENU)
  EndIf
  
  If EnableMenuIcons
    *Popup = CreatePopupImageMenu(#POPUPMENU)
  Else
    *Popup = CreatePopupMenu(#POPUPMENU)
  EndIf
  
  If *Popup
    
	CompilerIf #ZC_Navigate	; [ZC-Navigate] added 24/11/2026 - for the name under the mouse
		; [ZC-NavMenu] changed 24/11/2026 - + Peek, Highlight All, Find in Files, Help, and More; each item says the word
		; (ZC_Nav_PopupPrepare(), just before the menu opens)
		ShortcutMenuItem(#MENU_ZCGotoDef,	Language("MenuItem", "ZCGotoDef"))
		ShortcutMenuItem(#MENU_ZCPeekDef,	Language("MenuItem", "ZCPeekDef"))
		ShortcutMenuItem(#MENU_ZCFindRefs,	Language("MenuItem", "ZCFindRefs"))
		ShortcutMenuItem(#MENU_ZCRename,	Language("MenuItem", "ZCRename"))
		CompilerIf #ZC_Extract	; [ZC-Extract] added 25/11/2026 - greyed out with nothing selected (ZC_Nav_PopupPrepare)
			ShortcutMenuItem(#MENU_ZCExtract,	Language("MenuItem", "ZCExtract"))
		CompilerEndIf
		CompilerIf #ZC_Snippets	; [ZC-SnipSave] added 25/11/2026 - greyed out with nothing selected (ZC_Nav_PopupPrepare)
			MenuItem(#MENU_ZCSnipSave,		Language("MenuItem", "ZCSnipSave"), ToolbarMenuImage(#MENU_ZCSnipSave))	; [ZC-TbMenuIcons2] + its icon
		CompilerEndIf
		ShortcutMenuItem(#MENU_ZCHighlight,	Language("MenuItem", "ZCHighlight"))
		MenuItem(#MENU_ZCFindWord,			Language("MenuItem", "ZCFindWord"), ToolbarMenuImage(#MENU_ZCFindWord))	; [ZC-TbMenuIcons2] + its icon
		MenuBar()
		; [ZC-NavNoHelp] 25/11/2026 Help taken out (easy to click by mistake) - F1 gives Help for the word at the cursor
		OpenSubMenu(Language("MenuItem", "ZCMore"))
			CompilerIf #ZC_FlowChart
				MenuItem(#MENU_ZCFlowWord,	Language("MenuItem", "ZCFlowWord"), ToolbarMenuImage(#MENU_ZCFlowWord))	; [ZC-TbMenuIcons2] + its icon
			CompilerEndIf
			MenuItem(#MENU_ZCStructWord,	Language("MenuItem", "ZCStructWord"), ToolbarMenuImage(#MENU_ZCStructWord))	; [ZC-TbMenuIcons2] + its icon
			MenuItem(#MENU_ZCAddWatch,		Language("MenuItem", "ZCAddWatch"), ToolbarMenuImage(#MENU_ZCAddWatch))	; [ZC-TbMenuIcons2] + its icon
			CompilerIf #ZC_VarPanel
				MenuItem(#MENU_ZCShowVar,	Language("MenuItem", "ZCShowVar"), ToolbarMenuImage(#MENU_ZCShowVar))	; [ZC-TbMenuIcons2] + its icon
			CompilerEndIf
			MenuItem(#MENU_ZCOpenInclude,	Language("MenuItem", "ZCOpenInclude"), ToolbarMenuImage(#MENU_ZCOpenInclude))	; [ZC-TbMenuIcons2] + its icon
			MenuItem(#MENU_ZCCopyName,		Language("MenuItem", "ZCCopyName"), ToolbarMenuImage(#MENU_ZCCopyName))	; [ZC-TbMenuIcons2] + its icon
			MenuItem(#MENU_ZCSearchForum,	Language("MenuItem", "ZCSearchForum"), ToolbarMenuImage(#MENU_ZCSearchForum))	; [ZC-TbMenuIcons2] + its icon
		CloseSubMenu()
		MenuBar()
	CompilerEndIf			; [ZC-Navigate]
    ShortcutMenuItem(#MENU_Cut  , Language("MenuItem", "Cut"))
    ShortcutMenuItem(#MENU_Copy , Language("MenuItem", "Copy"))
    ShortcutMenuItem(#MENU_Paste, Language("MenuItem", "Paste"))
    ShortcutMenuItem(#MENU_PasteAsComment, Language("MenuItem", "PasteComment"))
    MenuBar()
    ; [ZC-FindMenu] Find/Replace in the editor's right-click menu (selected text goes into the search box)
    ShortcutMenuItem(#MENU_Find,    Language("MenuItem", "Find"))
    ShortcutMenuItem(#MENU_Replace, Language("MenuItem", "Replace"))
		MenuItem(#MENU_ZCOpenExplorer, Language("MenuItem", "ZCOpenExplorer"), ToolbarMenuImage(#MENU_ZCOpenExplorer))	; [ZC-ExpOpen] the Explorer panel at the path under the mouse (ZC_ExpSearch.pb) [ZC-TbMenuIcons2] + its icon
    MenuBar()
    ShortcutMenuItem(#MENU_CommentSelection,   Language("MenuItem", "InsertComment"))
    ShortcutMenuItem(#MENU_UnCommentSelection, Language("MenuItem", "RemoveComment"))
    ShortcutMenuItem(#MENU_AutoIndent,         Language("MenuItem","AutoIndent"))
	CompilerIf #ZC_CodeStyle	; [ZC-Features]
		ShortcutMenuItem(#MENU_ZCCodeStyle,        Language("MenuItem","ZCCodeStyle"))	; [ZC-Styler] the Code Styler in the right-click menu too
		ShortcutMenuItem(#MENU_ZCFormat,           Language("MenuItem","ZCFormat"))		; [ZC-Format] added 25/11/2026
	CompilerEndIf
    
    MenuBar()
    ShortcutMenuItem(#MENU_LastViewedLine, Language("MenuItem","LastViewedLine"))
    
    If EnableFolding
      MenuBar()
      ShortcutMenuItem(#MENU_ToggleThisFold, Language("MenuItem","ToggleThisFold"))
      ShortcutMenuItem(#MENU_ToggleFolds, Language("MenuItem","ToggleFolds"))
    EndIf
    
    If EnableMarkers
      MenuBar()
      ShortcutMenuItem(#MENU_AddMarker,    Language("MenuItem","AddMarker"))
      ShortcutMenuItem(#MENU_JumpToMarker, Language("MenuItem","JumpToMarker"))
    EndIf
    
    MenuBar()
    ShortcutMenuItem(#MENU_SelectAll, Language("MenuItem", "SelectAll"))
    MenuBar()
    If AddHelpFiles_Count > 0
      OpenSubMenu(Language("MenuItem","ExternalHelp"))
      AddHelpFiles_AddMenuEntries()
      CloseSubMenu()
      MenuBar()
    EndIf
	CompilerIf #ZC_Navigate = 0	; [ZC-NavMenu] with Navigate built in Help is at the top (for the word under the mouse)
    ShortcutMenuItem(#MENU_Help  , Language("MenuItem", "Help"))
	CompilerEndIf
    ShortcutMenuItem(#MENU_SaveAll, Language("MenuItem","SaveAll"))
    ShortcutMenuItem(#MENU_CloseAll, Language("MenuItem","CloseAll"))
    ShortcutMenuItem(#MENU_Close , Language("MenuItem","Close"))
    
    ;
    ; Create the ProjectInfo PopupMenu's here as well
    ;
    
    ; Shared with ProjectPanel
    ;
    If EnableMenuIcons
      *Popup = CreatePopupImageMenu(#POPUPMENU_ProjectPanel)
    Else
      *Popup = CreatePopupMenu(#POPUPMENU_ProjectPanel)
    EndIf
    
    If *Popup
      MenuItem(#MENU_ProjectPanel_Open,       Language("Project","PanelOpen"), OptionalImageID(#IMAGE_ProjectPanel_Open))
      MenuItem(#MENU_ProjectPanel_OpenViewer, Language("Project","PanelOpenViewer"), ToolbarMenuImage(#MENU_FileViewer))
      MenuItem(#MENU_ProjectPanel_OpenExplorer, LanguagePattern("Project","PanelOpenIn", "%name%", GetExplorerName()), ToolbarMenuImage(#MENU_OpenProjectFolder))
      MenuItem(#MENU_ProjectPanel_Close,      Language("Project","PanelClose"), ToolbarMenuImage(#MENU_Close))	; [ZC-ProjClose]
      MenuBar()
      MenuItem(#MENU_ProjectPanel_Add,        Language("Project","PanelAdd"), OptionalImageID(#IMAGE_ProjectPanel_AddFile))
      MenuItem(#MENU_ProjectPanel_Remove,     Language("Project","PanelRemove"), OptionalImageID(#IMAGE_ProjectPanel_RemoveFile))
      MenuBar()
      MenuItem(#MENU_ProjectPanel_Rescan,     Language("Project","PanelRescan"), OptionalImageID(#IMAGE_ProjectPanel_RescanFile))
    EndIf
    
    ; ProjectInfo only
    ;
    If EnableMenuIcons
      *Popup = CreatePopupImageMenu(#POPUPMENU_Targets)
    Else
      *Popup = CreatePopupMenu(#POPUPMENU_Targets)
    EndIf
    
    If *Popup
      MenuItem(#MENU_ProjectInfo_EditTarget,     Language("Compiler","EditTarget"),    ImageID(#IMAGE_Option_EditTarget))
      MenuBar()
      MenuItem(#MENU_ProjectInfo_DefaultTarget, Language("Compiler","DefaultTarget"))
      MenuItem(#MENU_ProjectInfo_EnableTarget, Language("Compiler","EnableTarget"))
    EndIf
    
    
    ; TabBar specific popup menu
    ;
    If EnableMenuIcons
      *Popup = CreatePopupImageMenu(#POPUPMENU_TabBar)
    Else
      *Popup = CreatePopupMenu(#POPUPMENU_TabBar)
    EndIf
    
    If *Popup
      ShortcutMenuItem(#MENU_Save, Language("MenuItem","Save"))
      ShortcutMenuItem(#MENU_SaveAs, Language("MenuItem","SaveAs"))
      ShortcutMenuItem(#MENU_SaveAll, Language("MenuItem","SaveAll"))
      MenuBar()
      ShortcutMenuItem(#MENU_Reload, Language("MenuItem","Reload"))
      MenuBar()
      ShortcutMenuItem(#MENU_AddProjectFile, Language("MenuItem","AddProjectFile"))
      ShortcutMenuItem(#MENU_RemoveProjectFile, Language("MenuItem","RemoveProjectFile"))
      MenuBar()
      ShortcutMenuItem(#MENU_ShowInFolder, Language("MenuItem","ShowInFolder"))
      MenuBar()
			MenuItem(#MENU_DualViewShow, Language("MenuItem","DualViewShow"))		; [ZC-DualView]
			MenuItem(#MENU_DualViewClone, Language("MenuItem","DualViewClone"))		; [ZC-DualClone]
			MenuItem(#MENU_DualViewSingle, Language("MenuItem","DualViewSingle"))	; [ZC-DualView]
			MenuBar()															; [ZC-DualView]
      ShortcutMenuItem(#MENU_Close , Language("MenuItem","Close"))
      ShortcutMenuItem(#MENU_CloseAll, Language("MenuItem","CloseAll"))
    EndIf
    
  EndIf
  
EndProcedure


Procedure ResizeTools()
  Protected Window, Tool.ToolsPanelInterface, Height
  
  Window = AvailablePanelTools()\ToolWindowID
  Tool.ToolsPanelInterface = @AvailablePanelTools()
  
  If #DEFAULT_CanWindowStayOnTop
    Height = GetRequiredHeight(AvailablePanelTools()\ToolStayOnTop)
    ResizeGadget(AvailablePanelTools()\ToolStayOnTop, 5, WindowHeight(Window)-Height-5, WindowWidth(Window)-10, Height)
    Tool\ResizeHandler(WindowWidth(Window), WindowHeight(Window)-Height-5)
  Else
    Tool\ResizeHandler(WindowWidth(Window), WindowHeight(Window))
  EndIf
EndProcedure


Declare ResizeFileViewer()

Procedure RealtimeSizeWindowEventHandler()
  Protected Window
  
  Window = EventWindow()
  
  Select Window
    Case #WINDOW_Main
      ResizeMainWindow()

    Case #WINDOW_FileViewer
      ResizeFileViewer()
      
    Case #WINDOW_MacroError
      MacroErrorWindowEvents(#PB_Event_SizeWindow)
      
    Case #WINDOW_StructureViewer
      If StructureViewerDialog
        StructureViewerDialog\SizeUpdate()
      EndIf
      
    Case #WINDOW_ProjectOptions
      If ProjectOptionsDialog
        ProjectOptionsDialog\SizeUpdate()
      EndIf
      
    Case #WINDOW_AddTools
      If AddToolsWindowDialog
        AddToolsWindowDialog\SizeUpdate()
      EndIf
      
    Case #WINDOW_GrepOutput
      If GrepOutputDialog
        GrepOutputDialog\SizeUpdate()
      EndIf
      
    Case #WINDOW_Build
      If BuildWindowDialog
        BuildWindowDialog\SizeUpdate()
      EndIf
      
    Case #WINDOW_EditHistory
      If EditHistoryDialog
        EditHistoryDialog\SizeUpdate()
        CompilerIf #CompileWindows
          SendMessage_(GadgetID(#GADGET_History_FileList), #LVM_SETCOLUMNWIDTH, 0, #LVSCW_AUTOSIZE_USEHEADER)
        CompilerEndIf
      EndIf
      
    Default:
      PushListPosition(AvailablePanelTools())
      ForEach AvailablePanelTools()
        If AvailablePanelTools()\IsSeparateWindow And AvailablePanelTools()\ToolWindowID = Window
          ResizeTools()
          PopListPosition(AvailablePanelTools())
          ProcedureReturn
        EndIf
      Next
      PopListPosition(AvailablePanelTools())
      
      PushListPosition(RunningDebuggers())
      ForEach RunningDebuggers()
        Select Window
          Case RunningDebuggers()\Windows[#DEBUGGER_WINDOW_Debug]
            DebugWindowEvents(RunningDebuggers(), #PB_Event_SizeWindow)
            PopListPosition(RunningDebuggers())
            ProcedureReturn
            
          Case RunningDebuggers()\Windows[#DEBUGGER_WINDOW_Asm]
            AsmWindowEvents(RunningDebuggers(), #PB_Event_SizeWindow)
            PopListPosition(RunningDebuggers())
            ProcedureReturn
            
          Case RunningDebuggers()\Windows[#DEBUGGER_WINDOW_Library]
            LibraryViewerEvents(RunningDebuggers(), #PB_Event_SizeWindow)
            PopListPosition(RunningDebuggers())
            ProcedureReturn
            
          Case RunningDebuggers()\Windows[#DEBUGGER_WINDOW_WatchList]
            WatchListWindowEvents(RunningDebuggers(), #PB_Event_SizeWindow)
            PopListPosition(RunningDebuggers())
            ProcedureReturn
            
          Case RunningDebuggers()\Windows[#DEBUGGER_WINDOW_Variable]
            VariableWindowEvents(RunningDebuggers(), #PB_Event_SizeWindow)
            PopListPosition(RunningDebuggers())
            ProcedureReturn
            
          Case RunningDebuggers()\Windows[#DEBUGGER_WINDOW_Profiler]
            ProfilerWindowEvents(RunningDebuggers(), #PB_Event_SizeWindow)
            PopListPosition(RunningDebuggers())
            ProcedureReturn
            
          Case RunningDebuggers()\Windows[#DEBUGGER_WINDOW_History]
            HistoryWindowEvents(RunningDebuggers(), #PB_Event_SizeWindow)
            PopListPosition(RunningDebuggers())
            ProcedureReturn
            
          Case RunningDebuggers()\Windows[#DEBUGGER_WINDOW_Memory]
            MemoryViewerWindowEvents(RunningDebuggers(), #PB_Event_SizeWindow)
            PopListPosition(RunningDebuggers())
            ProcedureReturn
            
        EndSelect
      Next
      PopListPosition(RunningDebuggers())
      
  EndSelect
EndProcedure

CompilerIf #CompileMacCocoa
  
  Procedure CocoaGadgetEventHandler()
    Protected Gadget
    
    Gadget = EventGadget()
    
    Select Gadget
      Case #GADGET_ToolsSplitter ; Resize current ToolsPanel Item
        If ToolsPanelVisible And CurrentTool
          CurrentTool\ResizeHandler(GetPanelWidth(#GADGET_ToolsPanel), GetPanelHeight(#GADGET_ToolsPanel))
        EndIf
        
        If ErrorLogVisible = 0
          UpdateSourceContainer()
        EndIf
        
      Case #GADGET_LogSplitter
        If ErrorLogVisible
          UpdateSourceContainer()
        EndIf

    EndSelect
  EndProcedure
  
CompilerEndIf

Procedure CustomizeTabBarGadget()
  Protected CGColor, NbComponents, *Components, c, r, g, b
  
  TabBarGadgetInclude\EnableDoubleClickForNewTab = #False
  ;TabBarGadgetInclude\EnableMiddleClickForCloseTab = #False
  
  TabBarGadgetInclude\ArrowWidth = DesktopScaledX(18)
  TabBarGadgetInclude\ArrowHeight = DesktopScaledY(18)
  
  ; determine colors and font in an OS-specific way
  ;
  CompilerIf #CompileWindows
    ; [ZC-DarkMode] source tab bar takes DarkMode colours when dark mode is on (the bar is a canvas DarkMode.pbi cannot reach)
    ; Windows defaults of the TabBarGadget are ok (light).
    ; With dark mode on, the source tabs get DarkMode's colours (the bar is drawn on a canvas,
    ; so DarkMode.pbi can't reach it by itself)
    If DarkMode::IsEnabled()
      With TabBarGadgetInclude
        \TabBarColor    = $FF<<24 | DarkMode::#BackColor
        \FaceColor      = $FF<<24 | DarkMode::#ControlColor
        \BorderColor    = $FF<<24 | DarkMode::#BorderColor
        \TextColor      = $FF<<24 | DarkMode::#TextColor
        \ActivColorPlus = $FF202020 ; the selected tab stands out a little more among many
      EndWith
    EndIf
  CompilerEndIf
  
  CompilerIf #CompileLinuxGtk
    *Style.GtkStyle = gtk_widget_get_style_(WindowID(#WINDOW_Main))
    TabBarGadgetInclude\TabBarColor = RGB(*Style\bg[#GTK_STATE_NORMAL]\red >> 8, *Style\bg[#GTK_STATE_NORMAL]\green >> 8, *Style\bg[#GTK_STATE_NORMAL]\blue >> 8)

    ;Added to get nicer tabbar on darkmode: Erlend 'Preacher' Rovik
    TabBarGadgetInclude\BorderColor = $FF<<24 | RGB(*Style\dark[#GTK_STATE_NORMAL]\red >> 8, *Style\dark[#GTK_STATE_NORMAL]\green >> 8, *Style\dark[#GTK_STATE_NORMAL]\blue >> 8)
    TabBarGadgetInclude\FaceColor = $FF<<24 | RGB(*Style\mid[#GTK_STATE_NORMAL]\red >> 8 +30, *Style\mid[#GTK_STATE_NORMAL]\green >> 8+30, *Style\mid[#GTK_STATE_NORMAL]\blue >> 8+30)
    TabBarGadgetInclude\TextColor = $FF<<24 | RGB(*Style\fg[#GTK_STATE_NORMAL]\red >> 8, *Style\fg[#GTK_STATE_NORMAL]\green >> 8, *Style\fg[#GTK_STATE_NORMAL]\blue >> 8)
    
    ; some adjustments to the generally larger fonts on Linux
    TabBarGadgetInclude\CloseButtonSize = DesktopScaledX(15)
  CompilerEndIf
  
  CompilerIf #CompileLinuxQt
    TabBarGadgetInclude\TabBarColor = QT_WindowBackgroundColor(WindowID(#WINDOW_Main))
    TabBarGadgetInclude\CloseButtonSize = DesktopScaledX(15)
  CompilerEndIf
  
  CompilerIf #CompileMac
    With TabBarGadgetInclude
      If OSVersion() >= #PB_OS_MacOSX_10_14
        \TabBarColor   = GetCocoaColor("windowBackgroundColor")
        \TextColor   = GetCocoaColor("windowFrameTextColor")
        \FaceColor   = GetCocoaColor("windowBackgroundColor")
      Else
        ;
        ; Note: The GetThemeBrushAsColor() color below always gives me full white no matter what brush i try (except the black brush),
        ;   so i think there is something wrong with that.
        ;   Try the 10.4+ only alternative first in the x86 version where this is always available
        ;
        HIThemeBrushCreateCGColor(#kThemeBrushAlertBackgroundActive, @CGColor.i)
        If CGColor
          NbComponents = CGColorGetNumberOfComponents(CGColor)
          *Components  = CGColorGetComponents(CGColor)
          
          If *Components And NbComponents = 2 ; its grey and alpha
            
            CompilerIf #PB_Compiler_64Bit ; CGFloat is a double on 64 bit system
              c = 255 * PeekD(*Components)
            CompilerElse
              c = 255 * PeekF(*Components)
            CompilerEndIf
            
            \TabBarColor = RGBA(c, c, c, $FF)
            
          ElseIf *Components And NbComponents = 4 ; its rgba
            
            CompilerIf #PB_Compiler_64Bit
              r = 255 * PeekD(*Components)
              g = 255 * PeekD(*Components + 8)
              b = 255 * PeekD(*Components + 16)
            CompilerElse
              r = 255 * PeekF(*Components)
              g = 255 * PeekF(*Components + 4)
              b = 255 * PeekF(*Components + 8)
            CompilerEndIf
            
            \TabBarColor = RGBA(r, g, b, $FF)
          EndIf
          
          CGColorRelease(CGColor)
        EndIf
      EndIf
      \BorderColor = GetCocoaColor("systemGrayColor")
    EndWith
  CompilerEndIf
  
EndProcedure

; [ZC-SplitDrag] ----------------------------------------------------------------------------
; Dragging the Tools panel splitter: only a line moves with the mouse, and the panels are resized
; once, when the button is let go - the same as the Variable Viewer panel ([ZC-VarDrag]).
; Before, the editor, the log and the tool were all resized and repainted on every mouse move.
; [ZC-SplitDrag2] the main window is locked while dragging (LockWindowUpdate), so nothing in it
; repaints - that stopped the redraw trails.
; [ZC-SplitDrag3] changed: the line is a small grey window of its own again (not inverted pixels):
; grey looks better than the inverted white, and Windows moves a window on its own (no drawing
; into the IDE), so it keeps up with the mouse better. The ZC_DragLine...() helpers are also used
; by the Variable Viewer bar ([ZC-VarDrag2]).
; Windows only: the splitter window is subclassed (on top of the dark mode one).
CompilerIf #CompileWindows

  Global iZCSplitGadget.i = -1		; the splitter gadget being dragged (-1 = none)
  Global iZCSplitGrab.i				; where on the separator it was taken (pixels)
  Global iZCSplitPos.i				; separator position while dragging (pixels, inside the splitter)
  Global iZCSplitSize.i				; separator thickness (pixels)
  Global iZCDragLine.i				; [ZC-SplitDrag3] the line window
  Global iZCDragBrush.i				; [ZC-SplitDrag3] its colour
  Global sZCDragClass.s = "ZC_DragLine"	; [ZC-SplitDrag3] its window class
  Global gbZCSplitDragged.b				; [ZC-ResizePaint] added: a splitter line drag just ended - the Tools splitter event paints the window once

  Procedure ZC_DragLineProc(hWnd, uMsg, wParam, lParam)	; [ZC-SplitDrag3] a plain window, filled with its class brush
    ProcedureReturn DefWindowProc_(hWnd, uMsg, wParam, lParam)
  EndProcedure

  ; [ZC-SplitDrag3] a drag starts: lock the IDE window, make the line window once
  Procedure ZC_DragLineStart()
    Protected wc.WNDCLASS

    If iZCDragLine = 0
      iZCDragBrush		= CreateSolidBrush_(RGB(128, 128, 128))	; grey: shows on the dark and the light theme
      wc\lpfnWndProc	= @ZC_DragLineProc()
      wc\hInstance		= GetModuleHandle_(0)
      wc\hbrBackground	= iZCDragBrush
      wc\lpszClassName	= @sZCDragClass
      RegisterClass_(@wc)

      DarkMode::Pause(#True)		; the dark theme would paint it in the background colour
      iZCDragLine = CreateWindowEx_(#WS_EX_TOOLWINDOW | #WS_EX_NOACTIVATE | #WS_EX_TOPMOST, sZCDragClass, "", #WS_POPUP, 0, 0, 1, 1, WindowID(#WINDOW_Main), 0, GetModuleHandle_(0), 0)
      DarkMode::Pause(#False)
    EndIf

    UpdateWindow_(WindowID(#WINDOW_Main))		; finish any waiting paint first
    LockWindowUpdate_(WindowID(#WINDOW_Main))	; no painting in the IDE while dragging
  EndProcedure

  ; [ZC-SplitDrag3] put the line here (screen pixels)
  Procedure ZC_DragLineMove(iX.i, iY.i, iWidth.i, iHeight.i)

    If iZCDragLine
      SetWindowPos_(iZCDragLine, #HWND_TOPMOST, iX, iY, iWidth, iHeight, #SWP_NOACTIVATE | #SWP_SHOWWINDOW)
    EndIf

  EndProcedure

  ; [ZC-SplitDrag3] the drag is over (let go or cut off): line away, IDE window unlocked
  Procedure ZC_DragLineEnd()

    If iZCDragLine
      ShowWindow_(iZCDragLine, #SW_HIDE)
    EndIf

    gbZCSplitDragged = #True		; [ZC-ResizePaint] added
    LockWindowUpdate_(0)
  EndProcedure

	; [ZC-ZCFree] at shutdown (ZC_FreeAll()): the line window, its class and its brush
	Procedure ZC_DragLineFree()

		If iZCDragLine

			If IsWindow_(iZCDragLine)					; it may be gone with the IDE window already (it is owned by it)
				DestroyWindow_(iZCDragLine)
			EndIf

			UnregisterClass_(sZCDragClass, GetModuleHandle_(0))
			iZCDragLine = 0
		EndIf

		If iZCDragBrush
			DeleteObject_(iZCDragBrush)				; after the class is gone: it was the class background
			iZCDragBrush = 0
		EndIf

	EndProcedure

  ; the splitter's line where the separator would be now
  ; [ZC-SplitDrag5] bHorz: a top / bottom splitter (the log's): a line across (was: left / right ones only)
  Procedure ZC_SplitShow(hSplitter.i, bHorz.b = #False)
    Protected rc.RECT

    GetWindowRect_(hSplitter, @rc)

    If bHorz	; [ZC-SplitDrag5]
      ZC_DragLineMove(rc\left, rc\top + iZCSplitPos, rc\right - rc\left, iZCSplitSize)
    Else
      ZC_DragLineMove(rc\left + iZCSplitPos, rc\top, iZCSplitSize, rc\bottom - rc\top)
    EndIf

  EndProcedure

  Procedure ZC_SplitDragProc(hWnd, uMsg, wParam, lParam)
    Protected iOld.i		= GetProp_(hWnd, "ZC_SplitOld")
    Protected iGadget.i		= GetProp_(hWnd, "ZC_SplitGadget") - 1
    Protected iFirst.i
    Protected iSecond.i
    Protected iTotal.i
    Protected iLow.i
    Protected iHigh.i
    Protected iMouse.i
    Protected iNewPos.i
    Protected bHorz.b		= Bool(GetProp_(hWnd, "ZC_SplitHorz"))	; [ZC-SplitDrag5] a top / bottom splitter: heights and y instead

    Select uMsg

      Case #WM_LBUTTONDOWN		; the separator was taken (the rest of the splitter is covered by its two gadgets)

        If IsGadget(iGadget)
          iFirst			= GetGadgetAttribute(iGadget, #PB_Splitter_FirstGadget)
          iSecond			= GetGadgetAttribute(iGadget, #PB_Splitter_SecondGadget)

          If bHorz	; [ZC-SplitDrag5] top / bottom: heights, y
            iTotal			= DesktopScaledY(GadgetHeight(iGadget))
            iZCSplitPos		= DesktopScaledY(GadgetHeight(iFirst))
            iZCSplitSize	= iTotal - iZCSplitPos - DesktopScaledY(GadgetHeight(iSecond))
            iMouse			= PeekW(@lParam + 2)				; y in the splitter (signed)
          Else
            iTotal			= DesktopScaledX(GadgetWidth(iGadget))
            iZCSplitPos		= DesktopScaledX(GadgetWidth(iFirst))
            iZCSplitSize	= iTotal - iZCSplitPos - DesktopScaledX(GadgetWidth(iSecond))
            iMouse			= PeekW(@lParam)					; x in the splitter (signed)
          EndIf

          If iZCSplitSize < 2
            iZCSplitSize = 2
          EndIf

          iZCSplitGrab		= iMouse - iZCSplitPos
          iZCSplitGadget	= iGadget

          SetCapture_(hWnd)
          ZC_DragLineStart()								; [ZC-SplitDrag3]
          ZC_SplitShow(hWnd, bHorz)						; [ZC-SplitDrag5] + bHorz
          ProcedureReturn 0
        EndIf

      Case #WM_MOUSEMOVE

        If iZCSplitGadget = iGadget And iGadget >= 0
          If bHorz	; [ZC-SplitDrag5] top / bottom: heights, y
            iTotal	= DesktopScaledY(GadgetHeight(iGadget))
            iLow	= DesktopScaledY(GetGadgetAttribute(iGadget, #PB_Splitter_FirstMinimumSize))
            iHigh	= iTotal - iZCSplitSize - DesktopScaledY(GetGadgetAttribute(iGadget, #PB_Splitter_SecondMinimumSize))
            iMouse	= PeekW(@lParam + 2)
          Else
            iTotal	= DesktopScaledX(GadgetWidth(iGadget))
            iLow	= DesktopScaledX(GetGadgetAttribute(iGadget, #PB_Splitter_FirstMinimumSize))
            iHigh	= iTotal - iZCSplitSize - DesktopScaledX(GetGadgetAttribute(iGadget, #PB_Splitter_SecondMinimumSize))
            iMouse	= PeekW(@lParam)
          EndIf

          iNewPos	= iMouse - iZCSplitGrab

          If iNewPos > iHigh
            iNewPos = iHigh
          EndIf

          If iNewPos < iLow
            iNewPos = iLow
          EndIf

          If iNewPos <> iZCSplitPos
            iZCSplitPos = iNewPos
            ZC_SplitShow(hWnd, bHorz)					; [ZC-SplitDrag3] [ZC-SplitDrag5] + bHorz
          EndIf

          ProcedureReturn 0								; the splitter itself doesn't move yet
        EndIf

      Case #WM_LBUTTONUP

        If iZCSplitGadget = iGadget And iGadget >= 0
          iZCSplitGadget = -1								; first, so WM_CAPTURECHANGED below is not a cancel
          ZC_DragLineEnd()								; [ZC-SplitDrag3]
          ReleaseCapture_()

          If bHorz	; [ZC-SplitDrag5]
            SetGadgetState(iGadget, DesktopUnscaledY(iZCSplitPos))	; now resize everything once
          Else
            SetGadgetState(iGadget, DesktopUnscaledX(iZCSplitPos))
          EndIf

          PostEvent(#PB_Event_Gadget, #WINDOW_Main, iGadget)		; so the tool and the editor follow (see #GADGET_ToolsSplitter)
          ProcedureReturn 0
        EndIf

      Case #WM_CAPTURECHANGED

        If iZCSplitGadget = iGadget And iGadget >= 0		; the drag was cut off (another window, Alt+Tab): nothing changes
          iZCSplitGadget = -1
          ZC_DragLineEnd()
        EndIf

      Case #WM_NCDESTROY
        RemoveProp_(hWnd, "ZC_SplitOld")
        RemoveProp_(hWnd, "ZC_SplitGadget")
        RemoveProp_(hWnd, "DM_NoDragPaint")					; [ZC-SplitDrag4]
        RemoveProp_(hWnd, "ZC_SplitHorz")					; [ZC-SplitDrag5]

    EndSelect

    ProcedureReturn CallWindowProc_(iOld, hWnd, uMsg, wParam, lParam)
  EndProcedure

  ; give a splitter gadget the line-only drag; called after it is made
  ; [ZC-SplitDrag5] bHorz = #True for a top / bottom splitter (e.g. #GADGET_LogSplitter); was: left / right ones only
  Procedure ZC_SplitDragOn(iGadget.i, bHorz.b = #False)
    Protected hWnd.i = GadgetID(iGadget)

    If GetProp_(hWnd, "ZC_SplitOld") = 0
      SetProp_(hWnd, "ZC_SplitGadget", iGadget + 1)		; + 1 so gadget 0 isn't "not set"
      SetProp_(hWnd, "ZC_SplitHorz", Bool(bHorz))			; [ZC-SplitDrag5]
      SetProp_(hWnd, "DM_NoDragPaint", 1)					; [ZC-SplitDrag4] the dark theme must not repaint everything on each mouse move
      SetProp_(hWnd, "ZC_SplitOld", SetWindowLongPtr_(hWnd, #GWLP_WNDPROC, @ZC_SplitDragProc()))
    EndIf

  EndProcedure

CompilerEndIf
; [ZC-SplitDrag] end -------------------------------------------------------------------------

CompilerIf #CompileWindows
	Global gpZCSrcOldProc.i					; [ZC-SrcDark2] added 21/12/2026: the source container's own window procedure

	Procedure.i iZC_SrcContainerProc(hWnd.i, uMsg.i, wParam.i, lParam.i)	; [ZC-SrcDark2] its background in the panel colour, not white -
		Protected rcFill.RECT, hBrush.i, iResult.i								; it showed in the editor area while the window grew

		If uMsg = #WM_ERASEBKGND And wParam And giZCModern
			GetClientRect_(hWnd, @rcFill)				; WS_CLIPCHILDREN: only the gaps between its children get filled
			hBrush = CreateSolidBrush_(gstZCTheme\lPanel)
			FillRect_(wParam, @rcFill, hBrush)
			DeleteObject_(hBrush)
			iResult = 1
		Else
			iResult = CallWindowProc_(gpZCSrcOldProc, hWnd, uMsg, wParam, lParam)
		EndIf

		ProcedureReturn iResult
	EndProcedure
CompilerEndIf

; [ZC-TabRows] added 22/12/2026 - the file tab bar gets the row limit (multi-row mode: at most giZCTabMaxRows rows, 0 = all)
Procedure ZC_TabRows_Apply()
	Protected *TabBar.TabBarGadget

	If IsGadget(#GADGET_FilesPanel)
		*TabBar = GetGadgetData(#GADGET_FilesPanel)

		If *TabBar
			*TabBar\ZCMaxRows = giZCTabMaxRows
			UpdateTabBarGadget(#GADGET_FilesPanel)	; laid out again with the new limit
		EndIf

	EndIf

	If IsGadget(#GADGET_DualTabs)	; [ZC-DualOwn] the right view's own bar too
		*TabBar = GetGadgetData(#GADGET_DualTabs)

		If *TabBar
			*TabBar\ZCMaxRows = giZCTabMaxRows
		EndIf

	EndIf

EndProcedure

Procedure CreateGUI()
  Protected Success, PanelFlags
  
  Success = 0
  
  LoadEditorFonts()
  
  If OpenWindow(#WINDOW_Main, EditorWindowX, EditorWindowY, EditorWindowWidth, EditorWindowHeight, DefaultCompiler\VersionString$, #WINDOW_Main_Flags)
    
    CompilerIf #CompileMac
      If OSVersion() >= #PB_OS_MacOSX_10_14
        ; Fix Toolbar style from titlebar to expanded (Top Left)
        #NSWindowToolbarStyleExpanded = 1
        CocoaMessage(0, WindowID(#WINDOW_Main), "setToolbarStyle:", #NSWindowToolbarStyleExpanded)
      EndIf
    CompilerEndIf
    
    SmartWindowRefresh(#WINDOW_Main, 1)

    CompilerIf #CompileWindows	; [ZC-ClipKids] added 21/12/2026: the window's background fill stops at its panels - without it every erase
      SetWindowLongPtr_(WindowID(#WINDOW_Main), #GWL_STYLE, GetWindowLongPtr_(WindowID(#WINDOW_Main), #GWL_STYLE) | #WS_CLIPCHILDREN)
    CompilerEndIf				; wiped all the panels (white, or grey with [ZC-SizeDark]) before they repainted

    ZC_ThemeApply()	; [ZC-ModernFrame] the modern look (Windows 11 rounded frame + Mica) when it is switched on

    RemoveKeyboardShortcut(#WINDOW_Main, #PB_Shortcut_All)
    
    If CreateIDEMenu()
      DisableMenuItem(#MENU, #MENU_StructureViewer, 1)
      DisableMenuItem(#MENU, #MENU_CompileRun, 1)
      DisableMenuItem(#MENU, #MENU_SyntaxCheck, 1)
      DisableMenuItem(#MENU, #MENU_CreateExecutable, 1)
      
      ContainerGadget(#GADGET_SourceContainer, 0, 0, 0, 0) ; put all the source part in a container
      
      ; To remove bad flickering when resizing the editor area
      CompilerIf #CompileWindows
        SetWindowLongPtr_(GadgetID(#GADGET_SourceContainer), #GWL_STYLE, GetWindowLongPtr_(GadgetID(#GADGET_SourceContainer), #GWL_STYLE) | #WS_CLIPCHILDREN)
      CompilerEndIf
      
      CompilerIf #CompileWindows	; [ZC-SrcDark2] changed 21/12/2026: [ZC-SrcDark]'s SetGadgetColor had no effect on the erase while
        gpZCSrcOldProc = SetWindowLongPtr_(GadgetID(#GADGET_SourceContainer), #GWLP_WNDPROC, @iZC_SrcContainerProc())	; resizing - the
      CompilerEndIf				; container's WM_ERASEBKGND is handled in iZC_SrcContainerProc() now
      
      ; customize some TabBarGadget global settings for the IDE
      CustomizeTabBarGadget()
      
      If FilesPanelMultiline
        PanelFlags = #TabBarGadget_MultiLine
        If giZCTabMaxRows > 0	; [ZC-TabRows] a row limit: the list button too (the rows not shown can be picked from it)
          PanelFlags | #TabBarGadget_PopupButton
        EndIf
      Else
        PanelFlags = #TabBarGadget_PopupButton ; include this only in non-multiline mode as it is weird otherwise (always disabled)
      EndIf
      
      If FilesPanelCloseButtons
        PanelFlags | #TabBarGadget_CloseButton
      EndIf
      
      ; 0 height means autosize for the height (according to the used font)
      CompilerIf #CompileWindows
        TabBarGadget(#GADGET_FilesPanel, 0, 0, 0, iZC_TabBarHeight(), PanelFlags, #WINDOW_Main) ; Auto height doesn't look OK on Windows	; [ZC-UIFontLive] taller for a bigger windows font (was 25)
        SetClassLongPtr_(GadgetID(#GADGET_FilesPanel), -10, 0)	; [ZC-CanvasNoErase] added 21/12/2026: -10 = GCLP_HBRBACKGROUND (not a PB constant) - PB's canvas class gets no background
																			; brush - a canvas paints all of itself, and the brush made a grown canvas
																			; (tab bar, minimap) flash white first. Windows only (this branch)
        
      CompilerElseIf #CompileMacCocoa
        TabBarGadget(#GADGET_FilesPanel, 0, 0, 0, 27, PanelFlags, #WINDOW_Main) ; Auto height doesn't look OK on OS X
        
      CompilerElse
        TabBarGadget(#GADGET_FilesPanel, 0, 0, 0, 0, PanelFlags, #WINDOW_Main)
        
      CompilerEndIf
      
      ZC_TabRows_Apply()	; [ZC-TabRows]
      
      If FilesPanelNewButton
        AddTabBarGadgetItem(#GADGET_FilesPanel, #TabBarGadgetItem_NewTab, "", ImageID(#IMAGE_FilePanel_New))
      EndIf
      

			; [ZC-DualView] the bar between the two editors in split view (drag it to resize the views)
			CanvasGadget(#GADGET_DualDivider, 0, 0, 0, 0)									; [ZC-DualView]
			SetGadgetAttribute(#GADGET_DualDivider, #PB_Canvas_Cursor, #PB_Cursor_LeftRight)	; [ZC-DualView]
			HideGadget(#GADGET_DualDivider, 1)													; [ZC-DualView]
			CanvasGadget(#GADGET_DualHeader, 0, 0, 0, 0)										; [ZC-DualView2] tab header of the right view
			HideGadget(#GADGET_DualHeader, 1)													; [ZC-DualView2]
			TabBarGadget(#GADGET_DualTabs, 0, 0, 0, GadgetHeight(#GADGET_FilesPanel), #TabBarGadget_MultiLine | #TabBarGadget_NoTabMoving | #TabBarGadget_CloseButton, #WINDOW_Main)	; [ZC-DualOwn] added 22/12/2026 - the right view's own tab bar
			HideGadget(#GADGET_DualTabs, 1)													; [ZC-DualOwn] shown only in split view with each view keeping its own files

      CloseGadgetList() ; close source container
      
      ; [ZC-LogTabs] changed 24/11/2026 - Log | Linter | Console as tabs in the log's place (#ZC_LogUnit), each the full
      ; width (were side by side in splitters: too narrow). Without the Linter and the console: the log alone, as before.
      CompilerIf #ZC_LogTabs
      	PanelGadget(#GADGET_ZCLogTabs, 0, 0, 0, 0)
      	AddGadgetItem(#GADGET_ZCLogTabs, #ZC_LogTab_Log, sZC_Tr("Log"))	; [ZC-Lang4] in the IDE's language
      CompilerEndIf
      ListViewGadget(#GADGET_ErrorLog, 0, 0, 0, 0)
      ZC_LogColours()	; [ZC-LogSame] (was ToolsPanel_ApplyColors(#GADGET_ErrorLog))
      CompilerIf #ZC_Rules	; [ZC-LintView] the Linter notes [ZC-LogTabs] in their own tab (was left of the log)
      	AddGadgetItem(#GADGET_ZCLogTabs, #ZC_LogTab_Linter, sZC_Tr("Linter"))	; [ZC-LogTabs]	; [ZC-Lang4] in the IDE's language
      	ZC_LintView_Create()	; [ZC-LintList] changed 24/11/2026 - its panel: filter, counts and the list (was a read-only ScintillaGadget + ZC_LintView_Setup())
      CompilerEndIf			; [ZC-LintView]
      CompilerIf #ZC_Console	; [ZC-Console] added 24/11/2026 [ZC-LogTabs] in its own tab
      	AddGadgetItem(#GADGET_ZCLogTabs, #ZC_LogTab_Console, sZC_Tr("Console"))	; [ZC-LogTabs]	; [ZC-Lang4] in the IDE's language
      	ZC_Console_Create()
      CompilerEndIf				; [ZC-Console]
      CompilerIf #ZC_Navigate	; [ZC-Navigate] added 24/11/2026 - the References tab
      	AddGadgetItem(#GADGET_ZCLogTabs, #ZC_LogTab_Refs, sZC_Tr("References"))	; [ZC-Lang4] in the IDE's language
      	ZC_Nav_RefsCreate()
      CompilerEndIf				; [ZC-Navigate]
      CompilerIf #ZC_LogTabs	; [ZC-LogTabs]
      	CloseGadgetList()		; the tabs
      	ZC_LogTabs_Setup()		; the tab used last time, its event
      CompilerEndIf
      ToolsPanel_Create(#False)
      
      ErrorLogVisible = 1 ; important to set the state correctly now
      ToolsPanelVisible = 1
      
      ; create our dummy gadgets and splitters...
      ContainerGadget(#GADGET_LogDummy, 0, 0, 0, 0): CloseGadgetList()
      ContainerGadget(#GADGET_ToolsDummy, 0, 0, 0, 0): CloseGadgetList()
      HideGadget(#GADGET_LogDummy, 1)
      HideGadget(#GADGET_ToolsDummy, 1)
      
      SplitterGadget(#GADGET_LogSplitter, 0, 0, 0, 0, #GADGET_SourceContainer, #ZC_LogUnit, #PB_Splitter_SecondFixed)	; [ZC-LintView] #ZC_LogUnit (was #GADGET_ErrorLog)
      
      ; LINUX-X64:
      ;   This causes a wrong debugger message (#Gadget not initialized) and a crash later
      ;   probably a compiler error when calling the debug routine because the gadgets are initialized (as shown in library viewer)
      ;
      DisableDebugger
      If ToolsPanelSide = 0
        SplitterGadget(#GADGET_ToolsSplitter, 0, 0, 0, 0, #GADGET_LogSplitter, #GADGET_ToolsPanel, #PB_Splitter_Vertical | #PB_Splitter_SecondFixed)
      Else
        SplitterGadget(#GADGET_ToolsSplitter, 0, 0, 0, 0, #GADGET_ToolsPanel, #GADGET_LogSplitter, #PB_Splitter_Vertical | #PB_Splitter_FirstFixed)
      EndIf
      ToolsPanelFixedSide = ToolsPanelSide ; [ZC-PanelSide] the "fixed" flag can't be changed later, so remember it
      EnableDebugger
      
      ; set a minimum size for all the splitters
      SetGadgetAttribute(#GADGET_LogSplitter, #PB_Splitter_FirstMinimumSize, 80)
      SetGadgetAttribute(#GADGET_LogSplitter, #PB_Splitter_SecondMinimumSize, 20)
      SetGadgetAttribute(#GADGET_ToolsSplitter, #PB_Splitter_FirstMinimumSize, 30)
      SetGadgetAttribute(#GADGET_ToolsSplitter, #PB_Splitter_SecondMinimumSize, 30)
      
      CompilerIf #CompileWindows
        ZC_SplitDragOn(#GADGET_ToolsSplitter)	; [ZC-SplitDrag] only a line moves while dragging, resized when let go
        ZC_SplitDragOn(#GADGET_LogSplitter, #True)	; [ZC-SplitDrag5] added 24/11/2026 - the log's divider too: no flicker of the console / minimap while dragging
      CompilerEndIf
      
      ZC_VarDock_Create()	; [ZC-VarDock] Variable Viewer debug panel on the left [ZC-VarDockL] (hidden until it is opened)
			ZC_Zones_Create()	; [ZC-LogZone] the side zones (and the log taken out to a side, if set so)
			ZC_TB_Create()		; [ZC-Toolbar] our own toolbar (Windows), before CreateIDEToolbar() below fills it
			ZC_Strips_Create()	; [ZC-ModernStrips] the modern look's side strips (hidden until laid out)
			ZC_SB_Create()		; [ZC-ModernStatus] the modern look's flat status bar (hidden until laid out)
      
      *MainStatusBar = CreateStatusBar(#STATUSBAR, WindowID(#WINDOW_Main))
      If *MainStatusBar
        AddStatusBarField(230)
        AddStatusBarField(#PB_Ignore)
        StatusBarText(#STATUSBAR, 1, "", #PB_StatusBar_BorderLess)
				CompilerIf #ZC_Sticky	; [ZC-Features]
					AddStatusBarField(420)	; [ZC-Sticky] added - field 2: the procedure the view is in (after the message field, so field 1 stays)
				CompilerEndIf			; [ZC-Sticky]
        
        CreateIDEPopupMenu()
        
        If CreateIDEToolbar()
          Success = 1
        EndIf
      EndIf
    EndIf
  EndIf
  
  GetWindowMetrics()
  
  CompilerIf #CompileMac
    ; Adding the toolbar moves the window down and takes part of its height from the window content,
    ; so restore the requested position and height, else the window moves down and gets smaller on each start
    If WindowY(#WINDOW_Main) <> EditorWindowY Or WindowHeight(#WINDOW_Main) <> EditorWindowHeight
      ResizeWindow(#WINDOW_Main, #PB_Ignore, EditorWindowY, #PB_Ignore, EditorWindowHeight)
    EndIf
  CompilerEndIf
  
  ResizeMainWindow()
  
  ; For the toolpanel auto-hide stuff
  AddWindowTimer(#WINDOW_Main, #TIMER_ToolPanelAutoHide, 500)
  
  BindEvent(#PB_Event_SizeWindow, @RealtimeSizeWindowEventHandler(), #PB_All, #PB_All, #PB_All)
  
  CompilerIf #CompileWindows | #CompileMac | #CompileLinuxQt ; special shortcuts for tab/enter on scintilla
    AddKeyboardShortcut(#WINDOW_Main, #PB_Shortcut_Return, #MENU_Scintilla_Enter)
    AddKeyboardShortcut(#WINDOW_Main, #PB_Shortcut_Tab, #MENU_Scintilla_Tab)
    AddKeyboardShortcut(#WINDOW_Main, #PB_Shortcut_Shift | #PB_Shortcut_Tab, #MENU_Scintilla_ShiftTab)
  CompilerEndIf
  
  CreateKeyboardShortcuts(#WINDOW_Main) ; Some shortcuts are not menu related, so we add them all on OS X as well
  
  CompilerIf #CompileMacCocoa
    PB_Gadget_AddFullScreenButton(WindowID(#WINDOW_Main)) ; Add the full screen button for OS X 10.7+
    
    BindEvent(#PB_Event_Gadget    , @CocoaGadgetEventHandler(), #PB_All, #PB_All, #PB_All)
  CompilerEndIf
  
  ProcedureReturn Success
EndProcedure

Procedure ActivateMainWindow()
  Protected *Form.FormWindow
  
  SetActiveWindow(#WINDOW_Main)
  
  If *ActiveSource
    If *ActiveSource = *ProjectInfo
      ; todo
    ElseIf *ActiveSource\IsForm
      ; The editor is hidden in the design view, typing in it crashes the IDE (https://www.purebasic.fr/english/viewtopic.php?t=67111)
      *Form.FormWindow = *ActiveSource\IsForm
      If *Form\current_view = 1
        SetActiveGadget(*ActiveSource\EditorGadget)
      EndIf
    Else
      SetActiveGadget(*ActiveSource\EditorGadget)
    EndIf
  EndIf
EndProcedure

; Update menu item states after a source switch (except debugger/error log)
;
Procedure UpdateMenuStates()
  Protected IsProjectSource, NonPBFile, Index, NoRealSource, Item
  
  ; Can be 0 during startup. in this case we need no change as it will be
  ; applied when creating the first source.
  ;
  If *ActiveSource
    
    If *ActiveSource\IsForm
      DisableMenuItem(#MENU, #MENU_FormSwitch, 0)
      DisableMenuItem(#MENU, #MENU_Duplicate, 0)
      DisableMenuItem(#MENU, #MENU_FormImageManager, 0)
    Else
      DisableMenuItem(#MENU, #MENU_FormSwitch, 1)
      DisableMenuItem(#MENU, #MENU_Duplicate, 1)
      DisableMenuItem(#MENU, #MENU_FormImageManager, 1)
    EndIf
    
    If *ActiveSource\Parser\Encoding = 0 ; ascii
      SetMenuItemState(#MENU, #MENU_EncodingPlain, 1)
      SetMenuItemState(#MENU, #MENU_EncodingUtf8,  0)
    Else ; utf8
      SetMenuItemState(#MENU, #MENU_EncodingPlain, 0)
      SetMenuItemState(#MENU, #MENU_EncodingUtf8,  1)
    EndIf
    
    Select *ActiveSource\NewLineType
      Case 0 ; windows
        SetMenuItemState(#MENU, #MENU_NewlineWindows, 1)
        SetMenuItemState(#MENU, #MENU_NewlineLinux,   0)
        SetMenuItemState(#MENU, #MENU_NewlineMacOS,   0)
        
      Case 1 ; linux
        SetMenuItemState(#MENU, #MENU_NewlineWindows, 0)
        SetMenuItemState(#MENU, #MENU_NewlineLinux,   1)
        SetMenuItemState(#MENU, #MENU_NewlineMacOS,   0)
        
      Case 2 ; macos
        SetMenuItemState(#MENU, #MENU_NewlineWindows, 0)
        SetMenuItemState(#MENU, #MENU_NewlineLinux,   0)
        SetMenuItemState(#MENU, #MENU_NewlineMacOS,   1)
        
    EndSelect
    
    If *ActiveSource = *ProjectInfo Or *ActiveSource\ProjectFile
      IsProjectSource = 1
    Else
      IsProjectSource = 0
    EndIf
    
    If IsProjectSource Or *ActiveSource\IsCode
      NonPBFile = 0
    Else
      NonPBFile = 1
    EndIf
    
    If HistoryActive
      DisableMenuAndToolbarItem(#MENU_EditHistory, 0)
    Else
      DisableMenuAndToolbarItem(#MENU_EditHistory, 1)
    EndIf
    
    If IsProject
      DisableMenuAndToolbarItem(#MENU_CloseProject, 0)
      DisableMenuAndToolbarItem(#MENU_ProjectOptions, 0)
      DisableMenuAndToolbarItem(#MENU_OpenProjectFolder, 0)
      
      If *ActiveSource = *ProjectInfo
        DisableMenuAndToolbarItem(#MENU_AddProjectFile, 1)
        DisableMenuAndToolbarItem(#MENU_RemoveProjectFile, 1)
      Else
        DisableMenuAndToolbarItem(#MENU_AddProjectFile, IsProjectSource)
        DisableMenuAndToolbarItem(#MENU_RemoveProjectFile, 1-IsProjectSource)
      EndIf
      
    Else
      DisableMenuAndToolbarItem(#MENU_CloseProject, 1)
      DisableMenuAndToolbarItem(#MENU_ProjectOptions, 1)
      DisableMenuAndToolbarItem(#MENU_AddProjectFile, 1)
      DisableMenuAndToolbarItem(#MENU_RemoveProjectFile, 1)
      DisableMenuAndToolbarItem(#MENU_OpenProjectFolder, 1)
      
    EndIf
    
    DisableMenuAndToolbarItem(#MENU_BuildAllTargets, 1-IsProject)
    
    ForEach ProjectTargets()
      Index = ListIndex(ProjectTargets())
      DisableMenuAndToolbarItem(#MENU_DefaultTarget_Start+Index, 1-IsProject)
      DisableMenuAndToolbarItem(#MENU_BuildTarget_Start+Index, 1-IsProject)
    Next ProjectTargets()
    
    ; Disable Menu entries if we are on the ProjectInfo tab
    ;
    If *ActiveSource = *ProjectInfo
      NoRealSource = 1
    Else
      NoRealSource = 0
    EndIf
    
    ; File menu
    DisableMenuAndToolbarItem(#MENU_Save, NoRealSource)
    DisableMenuAndToolbarItem(#MENU_SaveAs, NoRealSource)
    DisableMenuAndToolbarItem(#MENU_Close, NoRealSource)
    DisableMenuAndToolbarItem(#MENU_EncodingPlain, NoRealSource)
    DisableMenuAndToolbarItem(#MENU_EncodingUtf8, NoRealSource)
    DisableMenuAndToolbarItem(#MENU_NewlineWindows, NoRealSource)
    DisableMenuAndToolbarItem(#MENU_NewlineLinux, NoRealSource)
    DisableMenuAndToolbarItem(#MENU_NewlineMacOS, NoRealSource)
    
    ; File menu special cases
    DisableMenuAndToolbarItem(#MENU_Reload, Bool( (*ActiveSource\FileName$ = "") Or (*ActiveSource = *ProjectInfo) Or (*ActiveSource\IsForm) ))
    DisableMenuAndToolbarItem(#MENU_DiffCurrent, Bool( (*ActiveSource\FileName$ = "") Or (*ActiveSource = *ProjectInfo) Or (*ActiveSource\IsForm) Or (GetSourceModified(*ActiveSource) = 0) ))
    DisableMenuAndToolbarItem(#MENU_ShowInFolder, Bool( (*ActiveSource <> *ProjectInfo) And (*ActiveSource\FileName$ = "") ))
    
    ; Edit menu (disable all, except FileInFiles)
    ;
    For Item = #MENU_Undo To #MENU_FindPrevious
      DisableMenuAndToolbarItem(Item, NoRealSource)
    Next Item
    
    ; Disable some edit stuff when in non-pb mode
    If NoRealSource = 0
      DisableMenuAndToolbarItem(#MENU_CommentSelection,   NonPBFile)
      DisableMenuAndToolbarItem(#MENU_UnCommentSelection, NonPBFile)
      DisableMenuAndToolbarItem(#MENU_AutoIndent,         NonPBFile)
      DisableMenuAndToolbarItem(#MENU_JumpToKeyword,      NonPBFile)
      DisableMenuAndToolbarItem(#MENU_ToggleThisFold,     NonPBFile)
      DisableMenuAndToolbarItem(#MENU_ToggleFolds ,       NonPBFile)
    EndIf
    
    ; Compiler menu
    DisableMenuAndToolbarItem(#MENU_CompileRun,        NonPBFile)
    DisableMenuAndToolbarItem(#MENU_RunExe,            NonPBFile)
    DisableMenuAndToolbarItem(#MENU_SyntaxCheck,       NonPBFile)
    DisableMenuAndToolbarItem(#MENU_DebuggerCompile,   NonPBFile)
    DisableMenuAndToolbarItem(#MENU_NoDebuggerCompile, NonPBFile)
    DisableMenuAndToolbarItem(#MENU_CompilerOption,    NonPBFile)
    DisableMenuAndToolbarItem(#MENU_CreateExecutable,  NonPBFile)
    DisableMenuAndToolbarItem(#MENU_BuildAllTargets,   NonPBFile)
    
    ; Project Menu done above
    ; Compiler Menu: no changes needed
    ; Debugger Menu: done in SetDebuggerMenuStates()
    ; Tools Menu: no changes needed
    ; Help Menu: no changes needed
  EndIf
  
EndProcedure

; Update the main window title with new filename
;
Procedure UpdateMainWindowTitle()
  Protected Title$
  
  Title$ = DefaultCompiler\VersionString$
  Title$ = RemoveString(Title$, "Windows - ") ; remove the OS part as it is redundant information
  Title$ = RemoveString(Title$, "Linux - ")
  Title$ = RemoveString(Title$, "MacOS X - ")
  
  If IsProject And (*ActiveSource = *ProjectInfo Or *ActiveSource\ProjectFile)
    Title$ + " - " + ProjectName$
  EndIf
  
  If *ActiveSource And *ActiveSource <> *ProjectInfo And *ActiveSource\FileName$ <> ""
    If DisplayFullPath
      Title$ + " - " + *ActiveSource\FileName$
    Else
      Title$ + " - " + GetFilePart(*ActiveSource\FileName$)
    EndIf
  EndIf
  

	; [ZC-BuildStamp] which build is running: the time this IDE exe was compiled, e.g. "[ZC build 2026-10-16 17:42]"
	Title$ + "   [E-PBIde " + #ZC_EPBIdeVersion$ + "  build " + FormatDate("%yyyy-%mm-%dd %hh:%ii", #PB_Compiler_Date) + "]" + #ZC_BuildKind$	; [ZC-BuildStamp] [ZC-Versions] changed - + the version and [DEBUG] (was "[ZC build ...]")

  SetWindowTitle(#WINDOW_Main, Title$)
EndProcedure

; the sticky time parameter defines how long the message should stay in the statusbar (in MS)
; values:
; 0  - low priority message, only displayed if no sticky message is on (for the quickhelp messages)
; -1 - overwrites a sticky message, but is itself low-priority (for language updates)
; other values: defines in MS, how long the message will have priority over '0' messages.
; Note: a new sticky message always overwrites an old one, no matter how long it is to stay on.
;
; [ZC-StatusColour] added - the message ChangeStatus() just put in the status bar gets giZCStatusColour (-1 = the normal colour);
; DarkMode paints the bar, so only in dark mode (Windows)
Procedure ZC_StatusColourNow()
	CompilerIf #PB_Compiler_OS = #PB_OS_Windows
		DarkMode::StatusTextColour(#STATUSBAR, 1, giZCStatusColour)
	CompilerEndIf
	ZC_SB_Refresh()	; [ZC-ModernStatus] the flat status bar shows the new message
EndProcedure

Procedure ChangeStatus(Message$, StickyTime)
  Protected time.q
  Shared StatusMessageTimeout.q ; shared for the special access in QuickHelpFromLine()
  
  time.q = ElapsedMilliseconds()
	ZC_SBLog("ChangeStatus  " + Str(StickyTime) + "  " + Message$)	; [ZC-SBLog] added 19/12/2026

	If giZCInQuickHelp And gsZCSBQuickHelp <> Message$		; [ZC-ModernStatus6] added 10/12/2026 - Quick Help's text: the modern status bar shows it centred
		gsZCSBQuickHelp = Message$
		ZC_SB_Refresh()		; [ZC-QuickHelpNow] at once, even while a held message (the Linter's 6 s) keeps the left part
	EndIf

  If StickyTime = -1
    StatusMessageTimeout = 0
    StatusBarText(#STATUSBAR, 1, Message$, #PB_StatusBar_BorderLess)
	ZC_StatusColourNow()	; [ZC-StatusColour]
    
  ElseIf StickyTime > 0
    StatusMessageTimeout = time + StickyTime
    StatusBarText(#STATUSBAR, 1, Message$, #PB_StatusBar_BorderLess)
	ZC_StatusColourNow()	; [ZC-StatusColour]
    
  ElseIf StickyTime = 0 And time > StatusMessageTimeout
    StatusMessageTimeout = 0
    StatusBarText(#STATUSBAR, 1, Message$, #PB_StatusBar_BorderLess)
	ZC_StatusColourNow()	; [ZC-StatusColour]
    
  EndIf
  
	giZCStatusColour = -1	; [ZC-StatusColour] used once: the next message is in the normal colour unless it asks too
EndProcedure

Procedure ChangeCurrentFile(Previous)
  Protected NbFiles, Index
  Protected iZCSide.i, iZCTries.i	; [ZC-DualOwn3] added 22/12/2026
  
  NbFiles = ListSize(FileList())-1
  
  If NbFiles > 0 ; At least 2 files else there is nothing to do
    Index = ListIndex(FileList())
    iZCSide = iDualView_InRight(@FileList())	; [ZC-DualOwn3] split view, each view its own files: only the files of this view's group
    
    Repeat	; [ZC-DualOwn3] (was done once: the next / previous tab whatever its group)
    If Previous  ; Need to display the previous file
      If Index
        Index - 1  ; Previous one
      Else
        Index = NbFiles  ; Go back to last if we were on the first
      EndIf
    Else
      If Index < NbFiles
        Index + 1  ; Next one
      Else
        Index = 0  ; Go back to first
      EndIf
    EndIf
      iZCTries + 1
      PushListPosition(FileList())
      SelectElement(FileList(), Index)
      If iDualView_InRight(@FileList()) = iZCSide
        iZCTries = -1	; found one in the same group
      EndIf
      PopListPosition(FileList())
    Until iZCTries < 0 Or iZCTries > NbFiles
    If iZCTries > NbFiles	; [ZC-DualOwn3] no other file in this group: stay
      ProcedureReturn
    EndIf
    
    Debug "selecting... " + Str(Index)
    
    SelectElement(FileList(), Index)
    ChangeActiveSourcecode()
  EndIf
  
EndProcedure

; [ZC-ShowAll] added 03/12/2026 - Edit > Show All Characters (Ctrl+Alt+W), like Notepad++: the spaces, tabs and
; line ends (CR LF / LF) shown in every open editor, or all hidden again. Kept in the preferences straight away.
Procedure ZC_ShowAll_Toggle()
	Protected bOn.b = Bool((ShowWhiteSpace And gbZCShowEOL) = #False), iWS.i

	ShowWhiteSpace	= bOn
	gbZCShowEOL		= bOn
	iWS				= #SCWS_INVISIBLE
	If bOn : iWS = #SCWS_VISIBLEALWAYS : EndIf

	ForEach FileList()

		If @FileList() <> *ProjectInfo And FileList()\EditorGadget And IsGadget(FileList()\EditorGadget)
			ScintillaSendMessage(FileList()\EditorGadget, #SCI_SETVIEWWS,	iWS)
			ScintillaSendMessage(FileList()\EditorGadget, #SCI_SETVIEWEOL,	bOn)
		EndIf

	Next

	If *ActiveSource
		ChangeCurrentElement(FileList(), *ActiveSource)
	EndIf

	CompilerIf Defined(iCloneExtra, #PB_Variable)				; [ZC-DualClone] the second editor of a file shown in both views
		If iCloneExtra And IsGadget(iCloneExtra)
			ScintillaSendMessage(iCloneExtra, #SCI_SETVIEWWS,	iWS)
			ScintillaSendMessage(iCloneExtra, #SCI_SETVIEWEOL,	bOn)
		EndIf
	CompilerEndIf

	SetMenuItemState(#MENU, #MENU_ZCShowAll, bOn)
	SavePreferences()
	ChangeStatus("Show All Characters: " + StringField("off,on", bOn + 1, ","), 3000)
EndProcedure

Procedure MainMenuEvent(MenuItemID)
  Protected Quit, NbFiles, i, Reverse, *Target.CompileTarget, Index, StartLine, EndLine, RangeStart
  Protected RangeEnd, LineCount, FoldStart, Line, LineEnd, LineStart, RowEnd, *Debugger.DebuggerData
  Protected ShowLog, Text$, *Current, ActiveWindow
  Protected sZCGuide.s	; [ZC-Explicit] 18/12/2026 were undeclared (EnableExplicit)
  
  Quit = 0

	; [ZC-Console] added 24/11/2026 - Cut / Copy / Paste / Select All while the console has the keyboard: for the
	; console (Ctrl+C copies its selection or stops the program, Ctrl+V pastes to the shell), not the editor
	CompilerIf #ZC_Console

		If bZC_Console_MenuKey(MenuItemID)
			ProcedureReturn Quit
		EndIf

	CompilerEndIf
  
  Select MenuItemID
      
    Case #MENU_New
      NewSource("", #True)
      HistoryEvent(*ActiveSource, #HISTORY_Create)
      
    Case #MENU_Open
      LoadSource()
      
    Case #MENU_Save
      SaveSource()
      
    Case #MENU_SaveAs
      SaveSourceAs()
      
    Case #MENU_Reload
      ReloadSource()
      
    Case #MENU_Close
      CompilerIf #CompileMac
        ; The menu bar is shared by all windows on macOS, so Cmd+W comes here even when another window
        ; (Debug Output, Help, ...) is in front: close that window, like any other macOS application
        ActiveWindow = GetActiveWindow()
        If ActiveWindow <> -1 And ActiveWindow <> #WINDOW_Main
          PostEvent(#PB_Event_CloseWindow, ActiveWindow, 0)
          ProcedureReturn 0
        EndIf
      CompilerEndIf
      
      If *ActiveSource = *ProjectInfo
        ; 'Close' on the project tab (tab popup menu, shortcut) closes the project (https://www.purebasic.fr/english/viewtopic.php?t=68181)
        CloseProject()
      ElseIf CheckSourceSaved() = 1  ; -1 means user abort, 0=error
        RemoveSource()
      EndIf
      
    Case #MENU_SaveAll
      SaveAll()
      
    Case #MENU_CloseAll
      If CheckAllSourcesSaved() ; returns true if abort was not chosen.
        NbFiles = ListSize(FileList())
        If *ProjectInfo
          NbFiles - 1
        EndIf
        
				giZCBulkClose = #True		; [ZC-SpeedClose] no panel / log / scan work for each file in between
				
        For i = 1 To NbFiles
          ; the ProjectInfo cannot be removed, so make sure its not the current display
          If *ActiveSource = *ProjectInfo
            LastElement(FileList())
            ChangeActiveSourceCode()
          EndIf
					
					If i = NbFiles			; [ZC-SpeedClose] the last one: the tab that stays open gets everything again
						giZCBulkClose = #False
					EndIf
					
          RemoveSource()
        Next i
				
				giZCBulkClose = #False		; [ZC-SpeedClose]
      EndIf
      
    Case #MENU_DiffCurrent
      If *ActiveSource And *ActiveSource <> *ProjectInfo And *ActiveSource\FileName$
        DiffSourceToFile(*ActiveSource, *ActiveSource\FileName$, #True) ; swap output, so it is File -> Source
      EndIf
      
    Case #MENU_ShowInFolder
      ShowInFolder()
      
		Case #MENU_DualViewShow		; [ZC-DualView]
			DualView_ShowInOther()		; [ZC-DualView]

		Case #MENU_DualViewClone	; [ZC-DualClone]
			DualView_CloneView()	; [ZC-DualClone]

		Case #MENU_DualViewSingle	; [ZC-DualView]
			DualView_Single()			; [ZC-DualView]
      
    Case #MENU_EncodingPlain
      ChangeTextEncoding(*ActiveSource, 0) ; only changes the encoding if needed, also sets the "edited" flag (because it modifies the text)
      UpdateMenuStates()
      
    Case #MENU_EncodingUtf8
      ChangeTextEncoding(*ActiveSource, 1)
      UpdateMenuStates()
      
    Case #MENU_NewlineWindows
      If *ActiveSource\NewLineType <> 0
        *ActiveSource\NewLineType = 0 ; this only affects the saving, not the current display state
        UpdateSourceStatus(#True)
        UpdateMenuStates()
      EndIf
      
    Case #MENU_NewlineLinux
      If *ActiveSource\NewLineType <> 1
        *ActiveSource\NewLineType = 1
        UpdateSourceStatus(#True)
        UpdateMenuStates()
      EndIf
      
    Case #MENU_NewlineMacOS
      If *ActiveSource\NewLineType <> 2
        *ActiveSource\NewLineType = 2
        UpdateSourceStatus(#True)
        UpdateMenuStates()
      EndIf
      
    Case #MENU_Preference
      OpenPreferencesWindow()
      
    Case #MENU_EditHistory
      OpenEditHistoryWindow()
      
    Case #MENU_Exit
      Quit = CheckAllSourcesSaved()
      
    Case #MENU_Undo
      If *ActiveSource And *ActiveSource\IsForm And FormWindows()\current_view = 0
        FormUndo()
      Else
        Undo()
      EndIf
      
    Case #MENU_Redo
      If *ActiveSource And *ActiveSource\IsForm And FormWindows()\current_view = 0
        FormRedo()
      Else
        Redo()
      EndIf
      
    Case #MENU_Cut
      If *ActiveSource And *ActiveSource\IsForm And FormWindows()\current_view = 0
        FD_CutEvent()
      Else
        Cut()
      EndIf
      
    Case #MENU_Copy
      If *ActiveSource And *ActiveSource\IsForm And FormWindows()\current_view = 0
        FD_CopyEvent()
      Else
        Copy()
      EndIf
      
    Case #MENU_Paste
      If *ActiveSource And *ActiveSource\IsForm And FormWindows()\current_view = 0
        FD_PasteEvent()
      Else
        Paste()
      EndIf
      
    Case #MENU_PasteAsComment
      If *ActiveSource And *ActiveSource\IsForm = 0
        PasteAsComment()
      EndIf
      
    Case #MENU_CommentSelection
      InsertComments()
      
    Case #MENU_UnCommentSelection
      RemoveComments()
      
    Case #MENU_AutoIndent
      AutoIndent()
      ;AlignComments()
      
    Case #MENU_SelectAll
      SelectAll()
      
    Case #MENU_Goto
      OpenGotoWindow()
      
    Case #MENU_JumpToKeyword
      JumpToMatchingKeyword()
      
    Case #MENU_Find
      OpenFindWindow()
      
    Case #MENU_FindNext,
         #MENU_FindPrevious
      If *ActiveSource <> *ProjectInfo
        If FindSearchString$ = ""
          OpenFindWindow()
        Else
          If MenuItemID = #MENU_FindPrevious
            Reverse = 1
          EndIf
          FindText(1, Reverse)
        EndIf
      EndIf
      
    Case #MENU_FindInFiles
			OpenFindWindow(2)	; [ZC-FindIn] was OpenGrepWindow(): Find in files is "Search in: Folder" of the Find window (2 = folder)
      
    Case #MENU_Replace
      OpenFindWindow(#True)     ; Replace=#True
       
    Case #MENU_NewProject
      OpenProjectOptions(#True) ; creates a new project
      
    Case #MENU_OpenProject
      OpenProject()
      
    Case #MENU_CloseProject
      CloseProject()
      
    Case #MENU_ProjectOptions
      OpenProjectOptions(#False)
      
    Case #MENU_AddProjectFile
      AddProjectFile()
      
    Case #MENU_RemoveProjectFile
      RemoveProjectFile()
      
      ;       Case #MENU_BackupManager
      ;       Case #MENU_MakeBackup
      ;       Case #MENU_TodoList
      ;         ; todo
      
    Case #MENU_OpenProjectFolder
      If IsProject
        ShowExplorerDirectory(GetPathPart(ProjectFile$))
      EndIf
      
    Case #MENU_CompileRun
      ForceDebugger = 0   ; use the source file setting
      ForceNoDebugger = 0
      If *ActiveSource And (*ActiveSource = *ProjectInfo Or *ActiveSource\ProjectFile) And *DefaultTarget
        CompileRunProject(#False)
      Else
        If *ActiveSource\IsForm
          FD_PrepareTestCode()
        EndIf
        
        CompileRun(#False)
      EndIf
      
    Case #MENU_SyntaxCheck
      ForceDebugger = 0   ; use the source file setting
      ForceNoDebugger = 0
      If *ActiveSource And (*ActiveSource = *ProjectInfo Or *ActiveSource\ProjectFile) And *DefaultTarget
        CompileRunProject(#True)
      Else
        If *ActiveSource\IsForm
          FD_PrepareTestCode()
        EndIf
        
        CompileRun(#True)
      EndIf
      
    Case #MENU_RunExe
      If *ActiveSource And (*ActiveSource = *ProjectInfo Or *ActiveSource\ProjectFile) And *DefaultTarget
        RunProject()
      Else
        Run()
      EndIf
      
    Case #MENU_DebuggerCompile
      ForceDebugger = 1   ; force debugger on
      ForceNoDebugger = 0
      If *ActiveSource And (*ActiveSource = *ProjectInfo Or *ActiveSource\ProjectFile) And *DefaultTarget
        CompileRunProject(#False)
      Else
        CompileRun(#False)
      EndIf
      
    Case #MENU_NoDebuggerCompile
      ForceDebugger = 0
      ForceNoDebugger = 1 ; force debugger off
      If *ActiveSource And (*ActiveSource = *ProjectInfo Or *ActiveSource\ProjectFile) And *DefaultTarget
        CompileRunProject(#False)
      Else
        CompileRun(#False)
      EndIf
      
    Case #MENU_Debugger
      *Target.CompileTarget = GetActiveCompileTarget()
      If *Target
        *Target\Debugger = 1-*Target\Debugger
        SetDebuggerMenuStates()
      EndIf
      
    Case #MENU_RestartCompiler
      If CompilerBusy
        MessageRequester(#ProductName$, Language("Compiler","Busy"))
      Else
        RestartCompiler(@DefaultCompiler)
      EndIf
      
    Case #MENU_CompilerOption
      If *ActiveSource And (*ActiveSource = *ProjectInfo Or *ActiveSource\ProjectFile Or *ActiveSource\IsCode)
        OpenOptionWindow(#False)
      EndIf
      
    Case #MENU_CreateExecutable
      
      If *ActiveSource And (*ActiveSource = *ProjectInfo Or *ActiveSource\ProjectFile) And *DefaultTarget
        
        CompilerIf #SpiderBasic
          ; Note: CreateExecutableProject() will be called by CreateApp window
          ;
          OpenCreateAppWindow(*DefaultTarget, #True)
        CompilerElse
          CreateExecutableProject()
        CompilerEndIf
        
      Else
        If *ActiveSource\IsForm
          FD_PrepareTestCode()
        EndIf
        
        CreateExecutable()
      EndIf
      
    Case #MENU_DefaultTarget_Start To #MENU_DefaultTarget_End
      If IsProject
        Index = MenuItemID-#MENU_DefaultTarget_Start
        
        *DefaultTarget = 0
        ForEach ProjectTargets()
          If Index = ListIndex(ProjectTargets())
            ProjectTargets()\IsDefault = #True
            SetMenuItemState(#MENU, #MENU_DefaultTarget_Start+ListIndex(ProjectTargets()), #True)
            *DefaultTarget = @ProjectTargets()
          Else
            ProjectTargets()\IsDefault = #False
            SetMenuItemState(#MENU, #MENU_DefaultTarget_Start+ListIndex(ProjectTargets()), #False)
          EndIf
        Next ProjectTargets()
      EndIf
      
    Case #MENU_BuildTarget_Start To #MENU_BuildTarget_End
      If IsProject
        If SelectElement(ProjectTargets(), MenuItemID-#MENU_BuildTarget_Start)
          BuildTarget(@ProjectTargets())
        EndIf
      EndIf
      
    Case #MENU_BuildAllTargets
      If IsProject
        BuildAll()
      EndIf
      
    Case #MENU_NewForm
      NewForm()
      
    Case #MENU_FormImageManager
      InitImgList()
      
    Case #MENU_VisualDesigner
      ActivateTool("Form")
      
	CompilerIf #ZC_CallMap		; [ZC-Features]
	Case #MENU_ZCCallMap		; [ZC-CallMap] added - Tools > Call Map
		ZC_CallMapOpen()		; [ZC-CallMap]
	CompilerEndIf
	CompilerIf #ZC_Cleanup And #ZC_Rules	; [ZC-Features]
	Case #MENU_ZCCleanup		; [ZC-Cleanup] added - Tools > Garbage Cleaner
		ZC_CleanupOpen()		; [ZC-Cleanup]
	CompilerEndIf
	CompilerIf #ZC_Rules		; [ZC-LintTest] added 07/12/2026
	Case #MENU_ZCLintTest		; [ZC-LintTest] Tools > Linter Self-Test
		ZC_LintTestRun()		; [ZC-LintTest] ZC_LintTest.pb
	CompilerEndIf
	CompilerIf #ZC_Navigate		; [ZC-Navigate] added 24/11/2026 - code navigation (ZC_Navigate.pb)
	Case #MENU_ZCGotoDef		: ZC_NavGotoDef()
	Case #MENU_ZCFindRefs		: ZC_NavFindRefs()
	Case #MENU_ZCRename			: ZC_NavRename()
	CompilerIf #ZC_Extract		; [ZC-Extract] added 25/11/2026
	Case #MENU_ZCExtract		: ZC_Extract()
	CompilerEndIf
	CompilerIf #ZC_Snippets		; [ZC-Snippets] added 25/11/2026
	Case #MENU_ZCSnippets		: ZC_SnipEdit()
	Case #MENU_ZCSnipInsert		: ZC_SnipInsert()		; [ZC-SnipKey] Ctrl+J
	Case #MENU_ZCSnipMenu		: ZC_SnipMenu()			; [ZC-SnipGroups] Ctrl+Alt+J
	Case #MENU_ZCSnipSave		: ZC_SnipSave()			; [ZC-SnipSave]
	Case #MENU_ZCSnipFirst To #MENU_ZCSnipLast	: ZC_Snip_FromMenu(MenuItemID - #MENU_ZCSnipFirst)	; [ZC-SnipKey] one picked from the snippets menu
	CompilerEndIf
	CompilerIf #ZC_ReplFiles		; [ZC-ReplFiles] added 25/11/2026
	Case #MENU_ZCReplFiles		: ZC_ReplFiles()
	CompilerEndIf
	Case #MENU_ZCShowAll		: ZC_ShowAll_Toggle()	; [ZC-ShowAll] added 03/12/2026
	CompilerIf #ZC_Spell			; [ZC-Spell] added 25/11/2026
	Case #MENU_ZCSpellToggle	: ZC_Spell_Toggle()
	Case #MENU_ZCSpellFirst To #MENU_ZCSpellLast, #MENU_ZCSpellAdd, #MENU_ZCSpellIgnore, #MENU_ZCSpellNormal
		ZC_Spell_Menu(MenuItemID)
	CompilerEndIf
	Case #MENU_ZCNavBack		: ZC_NavBack()
	Case #MENU_ZCNavFwd			: ZC_NavForward()
	Case #MENU_ZCSymbols		: ZC_NavSymbols()
	Case #MENU_ZCPeekDef		: ZC_NavPeek()			; [ZC-NavMenu] added 24/11/2026
	Case #MENU_ZCHighlight		: ZC_NavHighlight()
	Case #MENU_ZCFindWord		: ZC_NavFindWord()
	Case #MENU_ZCFlowWord		: ZC_NavFlow()
	Case #MENU_ZCStructWord		: ZC_NavStructure()
	Case #MENU_ZCAddWatch		: ZC_NavAddWatch()
	Case #MENU_ZCShowVar		: ZC_NavShowVar()
	Case #MENU_ZCOpenInclude	: ZC_NavOpenInclude()
	Case #MENU_ZCCopyName		: ZC_NavCopyName()
	Case #MENU_ZCSearchForum	: ZC_NavSearchForum()
	CompilerEndIf
	CompilerIf #ZC_Rules		; [ZC-LintKey] added 24/11/2026
	Case #MENU_ZCLint			; Tools > Run Linter (Ctrl+Alt+L): the active source checked now, the Linter tab shown
		ZC_Rules_RunNow()
	CompilerEndIf

	CompilerIf #ZC_FlowChart	; [ZC-Features]
	Case #MENU_FlowChart		; [ZC-FlowChart]
		ZC_FlowChartOpen()		; [ZC-FlowChart]

	Case #MENU_FlowChartVar		; [ZC-FlowVar]
		ZC_FlowChartAtVariable()	; [ZC-FlowVar]
	CompilerEndIf

	CompilerIf #ZC_CodeStyle	; [ZC-Features]
	Case #MENU_ZCFormat			; [ZC-Format] added 25/11/2026 - Edit > Format Code (layout only)
		ZC_CodeFormat()

	Case #MENU_ZCCodeStyle		; [ZC-CodeStyle]
		ZC_CodeStyleApply()		; [ZC-CodeStyle]
	CompilerEndIf

	CompilerIf #ZC_Palette		; [ZC-Features]
	Case #MENU_ZCPalette		; [ZC-Palette] added - the Command Palette
		ZC_PaletteOpen()		; [ZC-Palette]
	CompilerEndIf				; [ZC-Palette]

    Case #MENU_StructureViewer
      OpenStructureViewerWindow()
      
    Case #MENU_FileViewer
      OpenFileViewerWindow()
      
    Case #MENU_AddTools
      AddTools_OpenWindow()
      
    Case #MENU_Help
      DisplayHelp(GetCurrentWord())
      
    Case #MENU_UpdateCheck
      CheckForUpdatesManual()
      
    Case #MENU_About
      OpenAboutWindow()
      
    Case #MENU_NextOpenedFile
      ChangeCurrentFile(0)
      
    Case #MENU_PreviousOpenedFile
      ChangeCurrentFile(1)
      
    Case #MENU_ShiftCommentRight
      ShiftComments(#True)
      
    Case #MENU_ShiftCommentLeft
      ShiftComments(#False)
      
    Case #MENU_SelectBlock
      SelectBlock()
      
    Case #MENU_DeselectBlock
      DeselectBlock()
      
    Case #MENU_MoveLinesUp
      If *ActiveSource And *ActiveSource\IsForm = 0
        SendEditorMessage(#SCI_MOVESELECTEDLINESUP)
      EndIf
      
    Case #MENU_MoveLinesDown
      If *ActiveSource And *ActiveSource\IsForm = 0
        SendEditorMessage(#SCI_MOVESELECTEDLINESDOWN)
      EndIf
      
    Case #MENU_DeleteLines
      If *ActiveSource And *ActiveSource\IsForm = 0
        ; Do this manually, because the built-in Scintilla functions have drawbacks:
        ; #SCI_LINECUT can delete multiple selected lines (nice!) but overwrites your clipboard
        ; #SCI_LINEDELETE does not touch the clipboard, but can only delete 1 line at a time
        StartLine  = SendEditorMessage(#SCI_LINEFROMPOSITION, SendEditorMessage(#SCI_GETSELECTIONSTART))
        EndLine    = SendEditorMessage(#SCI_LINEFROMPOSITION, SendEditorMessage(#SCI_GETSELECTIONEND))
        RangeStart = SendEditorMessage(#SCI_POSITIONFROMLINE, StartLine)
        RangeEnd   = SendEditorMessage(#SCI_POSITIONFROMLINE, EndLine) + SendEditorMessage(#SCI_LINELENGTH, EndLine)
        SendEditorMessage(#SCI_DELETERANGE, RangeStart, RangeEnd - RangeStart)
      EndIf
      
    Case #MENU_DuplicateSelection
      If *ActiveSource And *ActiveSource\IsForm = 0
        SendEditorMessage(#SCI_SELECTIONDUPLICATE)
      EndIf
      
    Case #MENU_UpperCase
      AdjustSelection(0)
    Case #MENU_LowerCase
      AdjustSelection(1)
    Case #MENU_InvertCase
      AdjustSelection(2)
    Case #MENU_SelectWord
      AdjustSelection(3)
      
    Case #MENU_ZoomIn
      If *ActiveSource And *ActiveSource\IsForm = 0 And *ActiveSource <> *ProjectInfo
        ZoomStep(1)
      EndIf
      
    Case #MENU_ZoomOut
      If *ActiveSource And *ActiveSource\IsForm = 0 And *ActiveSource <> *ProjectInfo
        ZoomStep(-1)
      EndIf
      
    Case #MENU_ZoomDefault
      CompilerIf #CompileLinuxGtk2 = 0
        If HelpTool_ResetZoom() ; the focus is in a help page: its zoom, not the one of the editor
        ElseIf *ActiveSource And *ActiveSource\IsForm = 0 And *ActiveSource <> *ProjectInfo
          ZoomDefault()
        EndIf
      CompilerElse ; no help tool with GTK2 (HelpTool.pb isn't included, see PureBasic.pb)
        If *ActiveSource And *ActiveSource\IsForm = 0 And *ActiveSource <> *ProjectInfo
          ZoomDefault()
        EndIf
      CompilerEndIf
      
    Case #MENU_ToggleFolds
      *ActiveSource\ToggleFolds = 1-*ActiveSource\ToggleFolds
      LineCount = GetLinesCount(*ActiveSource)-1
      For i = 0 To LineCount
        If IsFoldPoint(i)
          SetFoldState(i, *ActiveSource\ToggleFolds)
        EndIf
      Next i
      
      ; make sure the caret remains in view (if not inside a closed fold now)
      If *ActiveSource\ToggleFolds Or SendEditorMessage(#SCI_GETFOLDPARENT, *ActiveSource\CurrentLine-1, 0) = -1
        SendEditorMessage(#SCI_SCROLLCARET, 0, 0)
      EndIf
      
    Case #MENU_ToggleThisFold
      UpdateCursorPosition()
      If IsFoldPoint(*ActiveSource\CurrentLine-1)
        SendEditorMessage(#SCI_TOGGLEFOLD, *ActiveSource\CurrentLine-1, 0)
      Else
        FoldStart = SendEditorMessage(#SCI_GETFOLDPARENT, *ActiveSource\CurrentLine-1, 0)
        If FoldStart <> -1
          SendEditorMessage(#SCI_TOGGLEFOLD, FoldStart, 0)
        EndIf
      EndIf
      
    Case #MENU_LastViewedLine
      If *ActiveSource
        ; first "POP" the line history stack.
        ; we set the last seen current line (index 0) to the line we jump to (index 1),
        ; to avoid that this jump triggers no update of the line history
        ;
        MoveMemory(@*ActiveSource\LineHistory[1], @*ActiveSource\LineHistory[0], (#MAX_LineHistory-1)*4)
        ChangeActiveLine(*ActiveSource\LineHistory[0], -5)
      EndIf
      
    Case #MENU_AddMarker
      AddMarker()
      
    Case #MENU_JumpToMarker
      MarkerJump()
      
    Case #MENU_ClearMarkers
      ClearMarkers()
      
    Case #MENU_AutoComplete
      OpenAutoCompleteWindow()
      
    Case #MENU_AutoComplete_OK
      If AutoCompleteWindowOpen
        AutoComplete_Insert()
      ElseIf AutoCompleteKeywordInserted
        AutoComplete_InsertEndKEyword()
      EndIf
      
    Case #MENU_ProcedureListUpdate
      FullSourceScan(*ActiveSource)
      UpdateFolding(*ActiveSource, 0, -1)
      UpdateProcedureList()
      UpdateVariableViewer()
      UpdateSelectionRepeat()
      
    Case #MENU_VariableViewer
      ActivateTool("VariableViewer")
      
    Case #MENU_ColorPicker
      ActivateTool("ColorPicker")
      
    Case #MENU_AsciiTable
      ActivateTool("AsciiTable")
      
    Case #MENU_Explorer
      ActivateTool("Explorer")

		Case #MENU_ZCOpenExplorer	; [ZC-ExpOpen] editor right-click menu: the Explorer panel at the path under the mouse
			ZC_ExpOpenAtCursor()	; [ZC-ExpOpen] ZC_ExpSearch.pb

		Case #MENU_ZCExpCopyPath	; [ZC-ExpMenu] Explorer right-click menu: the selected paths to the clipboard
			ZC_ExpMenu_Copy()		; [ZC-ExpMenu] ZC_ExpSearch.pb

		Case #MENU_ZCExpInsertPath	; [ZC-ExpMenu] Explorer right-click menu: the selected paths, quoted, at the caret
			ZC_ExpMenu_Insert()		; [ZC-ExpMenu] ZC_ExpSearch.pb

		CompilerIf #ZC_Rules		; [ZC-LintFix] added 25/11/2026 - the Linter list's right-click menu
		Case #MENU_ZCLintFix, #MENU_ZCLintIgnore, #MENU_ZCLintGo, #MENU_ZCLintFix2	; [ZC-LintUnusedFix] + the second fix
			ZC_LintFix_Do(MenuItemID)	; ZC_LintView.pb
		Case #MENU_ZCQuickFix		; [ZC-QuickFix] added 28/11/2026 - Edit > Quick Fix (Ctrl+.): the light bulb menu at the cursor
			ZC_QF_Open(-1, #True)		; ZC_QuickFix.pb
		Case #MENU_ZCQuickFirst To #MENU_ZCQuickLast, #MENU_ZCQuickIgnore, #MENU_ZCQuickCheck, #MENU_ZCQuick2First To #MENU_ZCQuick2Last	; [ZC-QuickFix] chosen from it
			ZC_QF_Do(MenuItemID)
		CompilerEndIf

    Case #MENU_WebView
      ActivateTool("WebView")
      
    Case #MENU_ProcedureBrowser
      ActivateTool("ProcedureBrowser")
      
    Case #MENU_Issues
      ActivateTool("Issues")
      
    Case #MENU_ProjectPanel
      ActivateTool("ProjectPanel")
      
    Case #MENU_Templates
      ActivateTool("Templates")
      
    Case #MENU_Diff
      OpenDiffDialogWindow()
      
    Case #MENU_Stop
      Debugger_Stop()
      
    Case #MENU_Run
      Debugger_Run()
      
    Case #MENU_Step
      Debugger_Step()
      
    Case #MENU_StepX
      Debugger_StepX()
      
    Case #MENU_StepOver
      Debugger_StepOver()
      
    Case #MENU_StepOut
      Debugger_StepOut()

		Case #MENU_ZCTrace						; [ZC-Trace]
			ZC_TraceToggle()

		Case #MENU_ZCTraceSpeed					; [ZC-Trace]
			ZC_TraceSpeed()

		Case #MENU_ZCTraceOver					; [ZC-Trace]
			giZCTraceOver = Bool(giZCTraceOver = #False)
			SetMenuItemState(#MENU, #MENU_ZCTraceOver, giZCTraceOver)

		CompilerIf #ZC_Translate				; [ZC-Features]
		Case #MENU_ZCTranslate					; [ZC-Translate] the strings and comments of the file / project, to translate
			ZC_TranslateTool()
		CompilerEndIf

		CompilerIf #ZC_XmlPreview				; [ZC-Features]
		Case #MENU_ZCXmlPreview					; [ZC-XmlPreview] added - the Dialog XML being edited, shown as you type
			ZC_XmlPreviewOpen()					; [ZC-XmlPreview]
		CompilerEndIf							; [ZC-XmlPreview]

		Case #MENU_ZCGUIBuilder					; [ZC-GUILink] added 26/11/2026 - starts ZC GUI Builder (its own program)
			ZC_GUIBuilderOpen()

		CompilerIf #ZC_Toolchain And #CompileWindows	; [ZC-Toolchain] added 03/12/2026
		Case #MENU_ZCToolchain					; [ZC-Toolchain] Compiler > Advanced C Options...
			ZC_ToolchainOpen()					; [ZC-Toolchain]
		CompilerEndIf							; [ZC-Toolchain]

		CompilerIf #ZC_CodeStyleCore			; [ZC-PBNames]
		Case #MENU_ZCPBNames					; PureBasic's names (commands, constants, structures, interfaces, API) into ZC_PBNames.txt
			ZC_PBN_Export()
		CompilerEndIf

		Case #MENU_ZCReport						; [ZC-Report] added 29/11/2026 - Help > Report a Problem... (ZC_Report.pb)
			ZC_ReportOpen()

		Case #MENU_ZCWelcome						; [ZC-Welcome] Help > Welcome page
			ZC_WelcomeOpen()

		Case #MENU_ZCGuide, #MENU_ZCDarkGuide		; [ZC-GuideMenu] the guides, in the PureBasic folder's Help folder (put there by
			; BuildDarkIDE.cmd and by the install zip), opened with the program Windows has for PDF files
			If MenuItemID = #MENU_ZCDarkGuide
				sZCGuide = PureBasicPath$ + "Help" + #PS$ + "Module_DarkMode.pdf"	; [ZC-GuideMenu] .s: the IDE has no EnableExplicit, so a name without a type was an integer [ZC-Explicit]
			Else
				sZCGuide = PureBasicPath$ + "Help" + #PS$ + "E-PBIde-Guide.pdf"
			EndIf

			If FileSize(sZCGuide) > 0
				CompilerIf #CompileWindows
					RunProgram(sZCGuide)
				CompilerElseIf #CompileMac
					RunProgram("open", #DQUOTE$ + sZCGuide + #DQUOTE$, "")
				CompilerElse
					RunProgram("xdg-open", #DQUOTE$ + sZCGuide + #DQUOTE$, "")
				CompilerEndIf
			Else
				MessageRequester("E-PBIde", "The guide isn't there:" + #LF$ + sZCGuide + #LF$ + #LF$ + "It comes with the install zip, and the build copies it there.", #PB_MessageRequester_Warning)
			EndIf
      
    Case #MENU_Kill
      CompilerIf #SpiderBasic
        SetWebViewUrl("") ; Set a blank URL to empty the webview and actually stop the JS program
      CompilerElse
        Debugger_Kill()
      CompilerEndIf
            
    Case #MENU_BreakPoint
      UpdateCursorPosition() ; to get the current line
      Line = *ActiveSource\CurrentLine
      
      ; When full lines are selected (like with a click on the line numbers), the caret is at the start of the next line
      GetSelection(@LineStart, 0, @LineEnd, @RowEnd)
      If Line = LineEnd And LineEnd > LineStart And RowEnd <= 1
        Line - 1
      EndIf
      
      Debugger_BreakPoint(Line-1)
      
    Case #MENU_BreakClear
      Debugger_ClearBreakPoints()
      
    Case #MENU_DataBreakPoints
      *Debugger.DebuggerData = GetDebuggerForFile(*ActiveSource)
      If *Debugger
        OpenDataBreakpointWindow(*Debugger)
      EndIf
      
    Case #MENU_ShowLog
      If *ActiveSource\ProjectFile
        ProjectShowLog = 1-ProjectShowLog
        ShowLog = ProjectShowLog
      Else
        *ActiveSource\ErrorLog = 1-*ActiveSource\ErrorLog
        ShowLog = *ActiveSource\ErrorLog
      EndIf
      
      If AlwaysHideLog = 0 And ShowLog
        ErrorLog_Show()
      Else
        ErrorLog_Hide()
      EndIf
      SetMenuItemState(#MENU, #MENU_ShowLog, ShowLog)
      ResizeMainWindow()
      
    Case #MENU_ClearLog
      ClearGadgetItems(#GADGET_ErrorLog)
      If *ActiveSource\ProjectFile
        ClearList(ProjectLog())
      Else
        *ActiveSource\LogSize = 0
      EndIf
      SetDebuggerMenuStates()
      
    Case #MENU_CopyLog
      Text$ = ""
      If *ActiveSource\ProjectFile
        ForEach ProjectLog()
          Text$ + ProjectLog() + #NewLine
        Next ProjectLog()
      Else
        For i = 0 To *ActiveSource\LogSize-1
          Text$ + *ActiveSource\LogLines$[i] + #NewLine
        Next i
      EndIf
      If Text$ <> ""
        SetClipboardText(Text$)
      EndIf
      
    Case #MENU_ClearErrorMarks
      ClearErrorLines(*ActiveSource)
      
    Case #MENU_DebugOutput
      *Debugger.DebuggerData = GetDebuggerForFile(*ActiveSource)
      If *Debugger
        OpenDebugWindow(*Debugger, #True)
      EndIf
      
    Case #MENU_Watchlist
      *Debugger.DebuggerData = GetDebuggerForFile(*ActiveSource)
      If *Debugger
        OpenWatchListWindow(*Debugger)
      EndIf
      
    Case #MENU_VariableList
      *Debugger.DebuggerData = GetDebuggerForFile(*ActiveSource)
      If *Debugger
        OpenVariableWindow(*Debugger)
      EndIf
      
    Case #MENU_Profiler
      *Debugger.DebuggerData = GetDebuggerForFile(*ActiveSource)
      If *Debugger
        OpenProfilerWindow(*Debugger)
      EndIf
      
    Case #MENU_History
      *Debugger.DebuggerData = GetDebuggerForFile(*ActiveSource)
      If *Debugger
        OpenHistoryWindow(*Debugger)
      EndIf
      
    Case #MENU_Memory
      *Debugger.DebuggerData = GetDebuggerForFile(*ActiveSource)
      If *Debugger
        OpenMemoryViewerWindow(*Debugger)
      EndIf
      
    Case #MENU_LibraryViewer
      *Debugger.DebuggerData = GetDebuggerForFile(*ActiveSource)
      If *Debugger
        OpenLibraryViewerWindow(*Debugger)
      EndIf
      
    Case #MENU_Purifier
      *Debugger.DebuggerData = GetDebuggerForFile(*ActiveSource)
      If *Debugger
        OpenPurifierWindow(*Debugger)
      EndIf
      
    Case #MENU_DebugAsm
      *Debugger.DebuggerData = GetDebuggerForFile(*ActiveSource)
      If *Debugger
        OpenAsmWindow(*Debugger)
      EndIf
      
      ;       Case #MENU_CPUMonitor
      ;         OpenCPUMonitorWindow()
      ;
    Case #MENU_ProjectInfo_EditTarget
      index = GetGadgetState(#GADGET_ProjectInfo_Targets)
      If index <> -1 And SelectElement(ProjectTargets(), index)
        OpenOptionWindow(#True, @ProjectTargets())
      EndIf
      
    Case #MENU_ProjectInfo_DefaultTarget
      index = GetGadgetState(#GADGET_ProjectInfo_Targets)
      If index <> -1 And SelectElement(ProjectTargets(), index)
        *Current = @ProjectTargets()
        
        If ProjectTargets()\IsDefault
          If ListSize(ProjectTargets()) = 1
            ProjectTargets()\IsDefault = 1 ; cannot unset this in this case
            *DefaultTarget = @ProjectTargets()
          Else
            ProjectTargets()\IsDefault = 0
            
            ; Set the first found target as the default
            ForEach ProjectTargets()
              If @ProjectTargets() <> *Current
                ProjectTargets()\IsDefault = 1
                *DefaultTarget = @ProjectTargets()
                Break
              EndIf
            Next ProjectTargets()
          EndIf
        Else
          ProjectTargets()\IsDefault = 1
          *DefaultTarget = *Current
          
          ForEach ProjectTargets()
            If @ProjectTargets() <> *Current
              ProjectTargets()\IsDefault = 0
            EndIf
          Next ProjectTargets()
        EndIf
        
        ; Update the icons
        ForEach ProjectTargets()
          SetGadgetItemImage(#GADGET_ProjectInfo_Targets, ListIndex(ProjectTargets()), ProjectTargetImage(@ProjectTargets()))
        Next ProjectTargets()
      EndIf
      
    Case #MENU_ProjectInfo_EnableTarget
      index = GetGadgetState(#GADGET_ProjectInfo_Targets)
      If index <> -1 And SelectElement(ProjectTargets(), index)
        If ProjectTargets()\IsEnabled
          ProjectTargets()\IsEnabled = 0
        Else
          ProjectTargets()\IsEnabled = 1
        EndIf
        SetGadgetItemImage(#GADGET_ProjectInfo_Targets, index, ProjectTargetImage(@ProjectTargets()))
      EndIf
      
      ; Enter handling in Scintilla (and other places) via global shortcut
      ; For linux this is done via ScintillaShortcutHandler()
      CompilerIf #CompileWindows | #CompileMac | #CompileLinuxQt
        
      Case #MENU_Scintilla_Enter
        If AutoCompleteWindowOpen And KeyboardShortcuts(#MENU_AutoComplete_OK) = #PB_Shortcut_Return    ; special handling when enter is used here
          AutoComplete_Insert()
          
        ElseIf GetFocusGadgetID(#WINDOW_Main) = GadgetID(*ActiveSource\EditorGadget)
          If AutoCompleteKeywordInserted And KeyboardShortcuts(#MENU_AutoComplete_OK) = #PB_Shortcut_Return
            AutoComplete_InsertEndKEyword()
          Else
            SendEditorMessage(#SCI_BEGINUNDOACTION) ; undo the newline and its auto indentation in one step
            SendEditorMessage(#SCI_NEWLINE, 0, 0)
            SendEditorMessage(#SCI_ENDUNDOACTION)
          EndIf
          
        ; See ProjectInfo_EnterKeyHandler() in ProjectManagement.pb for Linux specific handling of this
        ElseIf IsProject And (GetFocusGadgetID(#WINDOW_Main) = GadgetID(#GADGET_ProjectInfo_Files))
          PostEvent(#PB_Event_Gadget, #WINDOW_Main, #GADGET_ProjectInfo_Files, #PB_EventType_LeftDoubleClick)
          
        ElseIf IsProject And (GetFocusGadgetID(#WINDOW_Main) = GadgetID(#GADGET_ProjectInfo_Targets))
          PostEvent(#PB_Event_Gadget, #WINDOW_Main, #GADGET_ProjectInfo_Targets, #PB_EventType_LeftDoubleClick)
          
		ElseIf IsGadget(#GADGET_Template_ZCSearch) And GetFocusGadgetID(#WINDOW_Main) = GadgetID(#GADGET_Template_ZCSearch)	; [ZC-TplSearch] Enter in the Templates search box:
			ZC_TplSearch_Step(1)																									; [ZC-TplSearch] next match
			
        Else
          CompilerIf #CompileWindows
            SendMessage_(GetFocus_(), #WM_KEYDOWN, #VK_RETURN, 0) ; for the label editing in Templates for example
            SendMessage_(GetFocus_(), #WM_KEYUP, #VK_RETURN, 0)
          CompilerEndIf
          
        EndIf
        
      Case #MENU_Scintilla_Tab
        If AutoCompleteWindowOpen And KeyboardShortcuts(#MENU_AutoComplete_OK) = #PB_Shortcut_Tab ; special handling when tab is used
          AutoComplete_Insert()
          
        ElseIf GetFocusGadgetID(#WINDOW_Main) = GadgetID(*ActiveSource\EditorGadget)
          If AutoCompleteKeywordInserted And KeyboardShortcuts(#MENU_AutoComplete_OK) = #PB_Shortcut_Tab
            AutoComplete_InsertEndKEyword()
          Else
            GetSelection(@LineStart, 0, @LineEnd, 0)
            If LineStart = LineEnd ; normal tab
				CompilerIf #ZC_Snippets		; [ZC-Snippets] added 25/11/2026 - a snippet's next part [ZC-SnipKey] (Ctrl+J writes one out)
					If bZC_Snip_Tab(#False) = #False
						SendEditorMessage(#SCI_TAB, 0, 0)
					EndIf
				CompilerElse
              SendEditorMessage(#SCI_TAB, 0, 0)
				CompilerEndIf
            Else
              InsertTab()
            EndIf
          EndIf
        
        ElseIf IsProject And (GetFocusGadgetID(#WINDOW_Main) = GadgetID(#GADGET_ProjectInfo_Files))
          EnsureListIconSelection(#GADGET_ProjectInfo_Targets)
          SetActiveGadget(#GADGET_ProjectInfo_Targets)
        ElseIf IsProject And (*ActiveSource = *ProjectInfo)
          EnsureListIconSelection(#GADGET_ProjectInfo_Files)
          SetActiveGadget(#GADGET_ProjectInfo_Files)

          
        EndIf
        
      Case #MENU_Scintilla_ShiftTab
        If GetFocusGadgetID(#WINDOW_Main) = GadgetID(*ActiveSource\EditorGadget)
          GetSelection(@LineStart, 0, @LineEnd, 0)
          If LineStart = LineEnd ; normal tab
				CompilerIf #ZC_Snippets		; [ZC-Snippets] added 25/11/2026 - a snippet's last part
					If bZC_Snip_Tab(#True) = #False
						SendEditorMessage(#SCI_BACKTAB, 0, 0)
					EndIf
				CompilerElse
            SendEditorMessage(#SCI_BACKTAB, 0, 0)
				CompilerEndIf
          Else
            RemoveTab()
          EndIf
        
        ElseIf IsProject And (GetFocusGadgetID(#WINDOW_Main) = GadgetID(#GADGET_ProjectInfo_Files))
          EnsureListIconSelection(#GADGET_ProjectInfo_Targets)
          SetActiveGadget(#GADGET_ProjectInfo_Targets)
        ElseIf IsProject And (*ActiveSource = *ProjectInfo)
          EnsureListIconSelection(#GADGET_ProjectInfo_Files)
          SetActiveGadget(#GADGET_ProjectInfo_Files)
        
        EndIf
        
      CompilerEndIf
      
      ;
      ; for the template tool
      ;
    Case #MENU_Template_Use:       TemplatePlugin\EventHandler(#GADGET_Template_Use)
    Case #MENU_Template_New:       TemplatePlugin\EventHandler(#GADGET_Template_Add)
    Case #MENU_Template_Edit:      TemplatePlugin\EventHandler(#GADGET_Template_Edit)
    Case #MENU_Template_Remove:    TemplatePlugin\EventHandler(#GADGET_Template_Remove)
    Case #MENU_Template_NewDir:    TemplatePlugin\EventHandler(#GADGET_Template_AddDir)
    Case #MENU_Template_RemoveDir: TemplatePlugin\EventHandler(#GADGET_Template_RemoveDir)
    Case #MENU_Template_Rename:    TemplatePlugin\EventHandler(#GADGET_Template_Rename)
    Case #MENU_Template_Up:        TemplatePlugin\EventHandler(#GADGET_Template_Up)
    Case #MENU_Template_Down:      TemplatePlugin\EventHandler(#GADGET_Template_Down)
      
      
      ;
      ; for ProjectPanel tool
      ;
    Case #MENU_ProjectPanel_Open To #MENU_ProjectPanel_Remove
      ProjectPanelMenuEvent(MenuItemID)
      
      
      CompilerIf #CompileMacCocoa
        
      Case #MENU_AutocompleteUp
        AutoComplete_ChangeSelectedItem(0) ; Up
        
      Case #MENU_AutocompleteDown
        AutoComplete_ChangeSelectedItem(1) ; Down
        
      Case #MENU_AutocompleteEscape
        AutoComplete_Close()
        
      CompilerEndIf
      
      
      CompilerIf #DEBUG
        
      Case #MENU_Debugging
        OpenDebuggingWindow() ; our special debug window
        
      CompilerEndIf
      
    Default
      If MenuItemID >= #MENU_RecentFiles_Start And MenuItemID <= #MENU_RecentFiles_End
        RecentFiles_Open(MenuItemID)
        
      ElseIf MenuItemID >= #MENU_AddTools_Start And MenuItemID <= #MENU_AddTools_End
        AddTools_Execute(#TRIGGER_Menu, MenuItemID)
        
      ElseIf MenuItemID >= #MENU_AddHelpFiles_Start And MenuItemID <= #MENU_AddHelpFiles_End
        AddHelpFiles_Display(MenuItemID)
        
			; [ZC-MenuRange] changed: only a real open file. Our own popup menus (toolbar right-click 64900+, Variable
			; panel 60000+) use numbers up here too; they handle their items with BindMenuEvent(), but the event
			; also comes here, and SelectElement() of a file that doesn't exist left FileList() without a current
			; element: "The list doesn't have a current element" (debugger) / a freeze (release).
			; Was: ElseIf MenuItemID >= #MENU_FirstOpenFile
			ElseIf MenuItemID >= #MENU_FirstOpenFile And MenuItemID - #MENU_FirstOpenFile < ListSize(FileList())	; [ZC-MenuRange]
        Index = EventMenu() - #MENU_FirstOpenFile
        SelectElement(FileList(), Index)
        ChangeActiveSourcecode()
        
      EndIf
      
  EndSelect
  
  ProcedureReturn Quit
EndProcedure


Procedure ZC_UpdateSourceContainer_Inner()	; [ZC-PanelTime] 20/12/2026 renamed: the timing wrapper UpdateSourceContainer() follows
  Protected EditWidth, EditHeight, PanelTabHeight
  
  EditWidth  = GadgetWidth(#GADGET_SourceContainer)
  EditHeight = GadgetHeight(#GADGET_SourceContainer)
  
  CompilerIf #CompileWindows	; [ZC-CanvasHold] added 21/12/2026: the tab bar (a canvas) shown once, already drawn - a resized
    SendMessage_(GadgetID(#GADGET_FilesPanel), #WM_SETREDRAW, #False, 0)	; canvas showed its new white picture before we drew on it
  CompilerEndIf

  ResizeGadget(#GADGET_FilesPanel, 0, 0, DualView_TabBarWidth(EditWidth), #PB_Ignore) ; [ZC-DualView2] only over the left view in split view (was EditWidth)
  UpdateTabBarGadget(#GADGET_FilesPanel)

  CompilerIf #CompileWindows	; [ZC-CanvasHold]
    SendMessage_(GadgetID(#GADGET_FilesPanel), #WM_SETREDRAW, #True, 0)
    RedrawWindow_(GadgetID(#GADGET_FilesPanel), 0, 0, #RDW_INVALIDATE | #RDW_UPDATENOW)
  CompilerEndIf

  PanelTabHeight = GadgetHeight(#GADGET_FilesPanel)
  
  Protected iZCEditW.i = EditWidth	; [ZC-Minimap] the width left for the editor beside the minimap
  
  If *ActiveSource ; Check if a source is opened!
    If *ActiveSource = *ProjectInfo
      CompilerIf #ZC_Minimap	; [ZC-Features]
        ZC_MinimapHide()		; [ZC-Minimap] not on the project page
      CompilerEndIf
      ResizeGadget(#GADGET_ProjectInfo, 0, PanelTabHeight, EditWidth, EditHeight-PanelTabHeight)
      ResizeProjectInfo(EditWidth, EditHeight-PanelTabHeight)
    Else
      If *ActiveSource\IsForm <> 0
        ResizeGadget(#GADGET_Form, 0, PanelTabHeight, EditWidth, EditHeight-PanelTabHeight)
        ResizeFormInfo(EditWidth, EditHeight-PanelTabHeight)
      EndIf
      

			If DualView_Layout(EditWidth, EditHeight, PanelTabHeight) = #False	; [ZC-DualView] split view lays out both editors itself
				CompilerIf #ZC_Minimap	; [ZC-Features]
					iZCEditW = iZC_MinimapLayout(0, PanelTabHeight, EditWidth, EditHeight-PanelTabHeight)	; [ZC-Minimap] the strip on the right (hidden for a form)
				CompilerEndIf
        ResizeEditorGadget(*ActiveSource\EditorGadget, 0, PanelTabHeight, iZCEditW, EditHeight-PanelTabHeight)	; [ZC-Minimap] iZCEditW (was EditWidth)
			Else																; [ZC-Minimap]
				CompilerIf #ZC_Minimap	; [ZC-Features]
					ZC_MinimapHide()											; [ZC-Minimap] not in split view
				CompilerEndIf
			EndIf															; [ZC-DualView]

    EndIf
  EndIf
EndProcedure

; [ZC-PanelTime] added 20/12/2026 - a timing wrapper round the real one above (only logs while a project loads and 10 s after)
Procedure UpdateSourceContainer()
	Protected qT.q = ElapsedMilliseconds()

	ZC_UpdateSourceContainer_Inner()
	ZC_PanelTime("UpdateSourceContainer", qT)
EndProcedure


Procedure MainWindowEvents(EventID)
  Protected Quit, *Form.FormWindow, Files$, count, i, File$, EventGadgetID
  Protected ToolsSplitterCurrentState, LogSplitterCurrentState, *TabBarGadget.TabBarGadget, TabIndex
  Protected Disabled, Index, *Source, OldIndex, NewIndex, *Other, *ProjectFiles.ProjectFile
  Static LogSplitterState, ToolsSplitterState
  Protected *ZCPausedClone.SourceFile	; [ZC-DualFix] cloned file closed for a compile
  Protected qZCPanels.q	; [ZC-Explicit] 18/12/2026 were undeclared (EnableExplicit)
  Quit = 0

	CompilerIf #ZC_Rules		; [ZC-LintView]
		If giZCBulkLoad = #False	; [ZC-LoadHidden] 19/12/2026 not while a project loads (the source changes with every file; the Linter list was rebuilt each time)
			ZC_LintView_Refresh()	; [ZC-LintView] another source shown: its Linter notes (does nothing if it's the same one)
		EndIf
	CompilerEndIf				; [ZC-LintView]
  
  If EventID = #PB_Event_ActivateWindow
    If GetActiveWindow() = #WINDOW_Main  ; check if it still got the focus and it is not just a delayed focus event!
      If *ActiveSource And *ActiveSource <> *ProjectInfo
        If *ActiveSource\IsForm = 0
          SetActiveGadget(*ActiveSource\EditorGadget) ; Always give back the focus to the editor when the window gets activated
        Else
          *Form.FormWindow = *ActiveSource\IsForm
          If *Form\current_view = 0
            AddStringShortcuts() ; Restore the 4 string shortcuts in Form Designer design view, removed by #SCN_FOCUSOUT after F5 Compile/Run
          EndIf
        EndIf
      EndIf
      FileMonitorEvent()
    EndIf
    
  ElseIf EventID = #ZC_Event_FlowTron		; [ZC-FlowTron] the standalone debugger stopped at a line: follow it in the Flow Chart
		CompilerIf #ZC_FlowChart	; [ZC-Features]
			ZC_FlowTronLine(StringField(gsZCTronMsg, 2, #TAB$), Val(StringField(gsZCTronMsg, 1, #TAB$)))
		CompilerEndIf

  ElseIf EventID = #ZC_Event_FlowOpen		; [ZC-FlowBtn] the standalone debugger's Flow Chart button: open it at its line
		CompilerIf #ZC_FlowChart	; [ZC-Features]
			ZC_FlowChartOpen(StringField(gsZCFlowOpenMsg, 2, #TAB$), Val(StringField(gsZCFlowOpenMsg, 1, #TAB$)))
		CompilerEndIf

  ElseIf EventID = #ZC_Event_NavRef		; [ZC-Navigate] added 24/11/2026 - a References row double-clicked: go there (here, so the editor gets the focus)
		CompilerIf #ZC_Navigate
			ZC_Nav_RefGo(EventData())
		CompilerEndIf

  ElseIf EventID = #ZC_Event_QuickFix		; [ZC-QuickFix] added 28/11/2026 - a Linter arrow clicked in the margin: the light bulb menu at the mouse
		CompilerIf #ZC_Rules
			ZC_QF_Open(EventData(), #False)
		CompilerEndIf

  ElseIf EventID = #ZC_Event_LintJump		; [ZC-LintView] a Linter notes row double-clicked: go to its line (here, so the editor gets the focus)
		CompilerIf #ZC_Rules	; [ZC-LintView]
			ZC_LintView_Jump(EventData())
		CompilerEndIf			; [ZC-LintView]

  ElseIf EventID = #PB_Event_CloseWindow
    Quit = CheckAllSourcesSaved()
    
  ElseIf EventID = #PB_Event_GadgetDrop
    
    Select EventGadget()
        
      Case #GADGET_Template_Tree
        Template_DropEvent()
        
      Case #GADGET_Explorer_Favorites
        Explorer_FavoritesDropEvent()
        
      Default
        ; We stay with WM_DROPFILES for Windows, as somehow PB's own D+D stuff is
        ; not working right as Scintilla has its own D+D handling...
        ;
        CompilerIf #CompileWindows = 0
          
          ; No #Gadget check, as this is set for all scintilla gadgets
          ;
          If EventDropType() = #PB_Drop_Files And EventDropAction() = #PB_Drag_Copy
            Files$ = EventDropFiles()
            If Files$ <> ""
              
              count = CountString(Files$, Chr(10)) + 1
              For i = 1 To count
                File$ = StringField(Files$, i, Chr(10))
                
                If FileSize(File$) >= 0 ; filter out directories (which can appear in the list)
                  LoadSourceFile(File$)
                  
                  ; Flush events. So when many sources are opened at once, the User can see a bit the
                  ; progress, instead of just an unresponsive window for quite a while.
                  ; There is almost no flicker anymore, so it actually looks quite good.
                  ;
                  ; Note: don't put this in the LoadSourceFile() routine as it can be call from the debugger and flushing the event will get another debug event !
                  FlushEvents()
                EndIf
              Next i
              
            EndIf
          EndIf
          
        CompilerEndIf
        
        
    EndSelect
    
    
  ElseIf EventID = #PB_Event_Timer
    Select EventTimer()
        
      Case #TIMER_FileMonitor
        If GetActiveWindow() = #WINDOW_Main
          ; only fire the event when the main window has the focus
          FileMonitorEvent()
        EndIf
        
      Case #TIMER_History
        HistoryTimer()
        
      Case #TIMER_DebuggerProcessing
        If ListSize(RunningDebuggers()) > 0 Or StandaloneDebuggers_IsRunning()
          ProcessDebuggerEvent()
        Else
          Debug "[Remove debug timer]"
          RemoveWindowTimer(#WINDOW_Main, #TIMER_DebuggerProcessing) ; remove the timer to save some CPU time on OS X
          IsDebuggerTimer = 0
        EndIf
        
      Case #TIMER_UpdateCheck
        UpdateCheckTimer()
        
      Case #TIMER_ToolPanelAutoHide
        ToolsPanel_CheckAutoHide()
        
			Case #TIMER_ZCTrace								; [ZC-Trace] the next trace step
				ZC_TraceTick()

			Case #TIMER_ZCLiveCheck								; [ZC-LiveCheck] typing paused: syntax-check the source (in a thread)

				If giZCBulkLoad = #False		; [ZC-LoadStop] added 19/12/2026 - while a project loads the timer keeps running: the check comes once loading is over
					RemoveWindowTimer(#WINDOW_Main, #TIMER_ZCLiveCheck)	; [ZC-LiveCheck] one shot

					CompilerIf #ZC_LiveCheck							; [ZC-LiveCheck]
						ZC_Live_Start()
					CompilerEndIf

				EndIf

			Case #TIMER_ZCLivePulse								; [ZC-LiveLoud] added 22/12/2026 - a new error's line tint: the next pulse

				CompilerIf #ZC_LiveCheck
					ZC_Live_Pulse()
				CompilerElse
					RemoveWindowTimer(#WINDOW_Main, #TIMER_ZCLivePulse)
				CompilerEndIf

			Case #TIMER_ZCLintPause								; [ZC-LintPause] added 04/12/2026 - typing paused: the Linter checks again
				RemoveWindowTimer(#WINDOW_Main, #TIMER_ZCLintPause)	; one shot

				CompilerIf #ZC_Rules
					ZC_Rules_PauseCheck()
				CompilerEndIf

			Case #TIMER_ZCLintRead								; [ZC-LintFolder] added 23/12/2026 - the next few files of a big folder read

				CompilerIf #ZC_Rules
					ZC_Rules_ReadStep()
				CompilerElse
					RemoveWindowTimer(#WINDOW_Main, #TIMER_ZCLintRead)
				CompilerEndIf

			Case #TIMER_ZCLintStale								; [ZC-LintStale] added 09/12/2026 - lines moved: the Linter list read again
				RemoveWindowTimer(#WINDOW_Main, #TIMER_ZCLintStale)	; one shot

				CompilerIf #ZC_Rules
					ZC_Rules_StaleTimer()
				CompilerEndIf

			Case #TIMER_ZCLintLeave								; [ZC-LintHold] added 04/12/2026 - the cursor off the held line for a second
				RemoveWindowTimer(#WINDOW_Main, #TIMER_ZCLintLeave)	; one shot

				CompilerIf #ZC_Rules
					ZC_Rules_LeaveCheck()
				CompilerEndIf

			Case #TIMER_ZCChangeBars								; [ZC-ChangeBars3] the changes paused: the change bars drawn again
				RemoveWindowTimer(#WINDOW_Main, #TIMER_ZCChangeBars)	; one shot

				CompilerIf #ZC_ChangeBars
					ZC_ChangeBars_Update()
				CompilerEndIf
				
			Case #TIMER_ZCTplSearch								; [ZC-TplFast] typing in the Templates search paused: search now
				RemoveWindowTimer(#WINDOW_Main, #TIMER_ZCTplSearch)	; [ZC-TplFast] one shot
				ZC_TplSearch_Start(#True)							; [ZC-TplFast]

			Case #TIMER_ZCExpSearch								; [ZC-ExpSearch] typing in the Explorer search paused: search now
				RemoveWindowTimer(#WINDOW_Main, #TIMER_ZCExpSearch)	; [ZC-ExpSearch] one shot
				ZC_ExpSearch_Start()								; [ZC-ExpSearch]

      Case #TIMER_ZCPanels								; [ZC-SpeedPanels] typing paused: rebuild the panels once

				If giZCBulkLoad = #False		; [ZC-LoadHidden] added 19/12/2026 - while a project loads the timer keeps running: the panels were rebuilt for every hidden file (the Procedures panel flickered); once loading is over they are built once
					RemoveWindowTimer(#WINDOW_Main, #TIMER_ZCPanels)	; [ZC-SpeedPanels] one shot

					If *ActiveSource And giZCStartup = #False			; [ZC-SpeedPanels] [ZC-SpeedStartup] not while the last session opens
						qZCPanels = ElapsedMilliseconds()											; [ZC-SpeedStartup] [ZC-Explicit]
						UpdateProcedureList()							; [ZC-SpeedPanels]
						ZC_DebugTime("Startup", "Procedure Browser built", qZCPanels, 0)			; [ZC-SpeedStartup]
						qZCPanels = ElapsedMilliseconds()
						UpdateVariableViewer()							; [ZC-SpeedPanels]
						ZC_DebugTime("Startup", "Variable Viewer built", qZCPanels, 0)				; [ZC-SpeedStartup]
					EndIf												; [ZC-SpeedPanels]

				EndIf
        
    EndSelect
    
    ;- Gadget Events
  ElseIf EventID = #PB_Event_Gadget
    EventGadgetID = EventGadget()
    Select EventGadgetID
        
      Case #GADGET_ToolsSplitter ; Resize current ToolsPanel Item only if there is a real change in the splitter position
        ToolsSplitterCurrentState   = GetGadgetState(#GADGET_ToolsSplitter)
        If ToolsSplitterCurrentState <> ToolsSplitterState
          ToolsSplitterState = ToolsSplitterCurrentState
          
          If ToolsPanelVisible And CurrentTool
            CurrentTool\ResizeHandler(GetPanelWidth(#GADGET_ToolsPanel), GetPanelHeight(#GADGET_ToolsPanel))
          EndIf
          
          If ErrorLogVisible = 0
            UpdateSourceContainer()
          EndIf
          
					; [ZC-SplitPaint] added - after the Tools splitter's line drag ([ZC-SplitDrag]) the IDE could stay
					; unpainted with a file cloned in both views (toolbar, log, panels blank; CPU idle) until the window
					; was moved. Make sure the window is unlocked and paint it all once the new layout is in.
					CompilerIf #CompileWindows
						If gbZCSplitDragged			; [ZC-ResizePaint] only after a line drag: not on every step of a window resize (the splitter moves then too)
							gbZCSplitDragged = #False
							LockWindowUpdate_(0)
							RedrawWindow_(WindowID(#WINDOW_Main), 0, 0, #RDW_INVALIDATE | #RDW_ERASE | #RDW_FRAME | #RDW_ALLCHILDREN | #RDW_UPDATENOW)
						EndIf
					CompilerEndIf
        EndIf
      
      Case #GADGET_LogSplitter ; Resize current LogPanel Item only if there is a real change in the splitter position
        LogSplitterCurrentState   = GetGadgetState(#GADGET_LogSplitter)
        If LogSplitterCurrentState <> LogSplitterState
          LogSplitterState = LogSplitterCurrentState
          
          If ErrorLogVisible
            UpdateSourceContainer()
				CompilerIf #ZC_LogTabs		; [ZC-LogTabs2] added 24/11/2026 - the tabs' contents follow the divider (Linux; Windows also via WM_SIZE)
					ZC_LogTabs_Layout()
				CompilerEndIf
          EndIf
        EndIf
      
      Case #GADGET_SourceContainer  ; Resize Item only if there is a real change in the splitters positions
        LogSplitterCurrentState   = GetGadgetState(#GADGET_LogSplitter)
        ToolsSplitterCurrentState = GetGadgetState(#GADGET_ToolsSplitter)
        If LogSplitterCurrentState <> LogSplitterState
           LogSplitterState = LogSplitterCurrentState
          
          UpdateSourceContainer()
        ElseIf  ToolsSplitterCurrentState <> ToolsSplitterState
          ToolsSplitterState = ToolsSplitterCurrentState
          
          UpdateSourceContainer()
        EndIf
        
			Case #GADGET_DualDivider		; [ZC-DualView] drag the bar, or the other view was clicked
				DualView_DividerEvent()		; [ZC-DualView]

			Case #GADGET_DualTabs		; [ZC-DualOwn] added 22/12/2026 - the right view's own tab bar
				DualView_TabsEvent()

			Case #GADGET_DualHeader		; [ZC-DualView2] the right view's tab: x = single view
				DualView_HeaderEvent()		; [ZC-DualView2]

      Case #GADGET_FilesPanel
				DualView_TabBarEvent()	; [ZC-DualDrag] a tab dragged onto the right view goes into that view
        Select EventType()
          Case #PB_EventType_RightClick
            ; special handler for right-click event
            
            ; find the hovered and select it
            *TabBarGadget.TabBarGadget = GetGadgetData(#GADGET_FilesPanel)
            
            If *TabBarGadget\HoverItem And *TabBarGadget\HoverItem <> *TabBarGadget\NewTabItem
              
              ; change active source if it does not match the hover item
              ChangeCurrentElement(*TabBarGadget\Item(), *TabBarGadget\HoverItem)
              TabIndex = ListIndex(*TabBarGadget\Item())
              
              If TabIndex <> ListIndex(FileList())
                SelectElement(FileList(), TabIndex)
                ChangeActiveSourcecode()
                UpdateTabBarGadget(#GADGET_FilesPanel) ; force a redraw
              EndIf
              
              ; Disable some items in the popupmenu if needed
              ;
              Disabled = #True
              If IsProject And *ActiveSource <> *ProjectInfo And *ActiveSource\ProjectFile = #False ; File not in the project
                Disabled = #False
              EndIf
              DisableMenuItem(#POPUPMENU_TabBar, #MENU_AddProjectFile, Disabled)
              
              Disabled = #True
              If IsProject And *ActiveSource <> *ProjectInfo And *ActiveSource\ProjectFile ; File already in the project
                Disabled = #False
              EndIf
              DisableMenuItem(#POPUPMENU_TabBar, #MENU_RemoveProjectFile, Disabled)
              
              ; Disable the Save items if project info tab
              DisableMenuItem(#POPUPMENU_TabBar, #MENU_Save, Bool(*ActiveSource = *ProjectInfo))
              DisableMenuItem(#POPUPMENU_TabBar, #MENU_SaveAs, Bool(*ActiveSource = *ProjectInfo))
              
              ; Disable the Reload item if new source, project info tab, or form
              DisableMenuItem(#POPUPMENU_TabBar, #MENU_Reload, Bool( (*ActiveSource\FileName$ = "") Or (*ActiveSource = *ProjectInfo) Or (*ActiveSource\IsForm) ))
              
              Disabled = #True
              If *ActiveSource = *ProjectInfo Or *ActiveSource\FileName$
                Disabled = #False
              EndIf
              DisableMenuItem(#POPUPMENU_TabBar, #MENU_ShowInFolder, Disabled)
              
							DisableMenuItem(#POPUPMENU_TabBar, #MENU_DualViewShow, Bool(DualView_IsCode(*ActiveSource) = 0))	; [ZC-DualView] not for the project tab or forms
							DisableMenuItem(#POPUPMENU_TabBar, #MENU_DualViewSingle, Bool(*DualRight = 0 And *DualClone = 0))	; [ZC-DualView] only in split view   ; [ZC-DualClone] or a clone
							DisableMenuItem(#POPUPMENU_TabBar, #MENU_DualViewClone, Bool(DualView_IsCode(*ActiveSource) = 0))	; [ZC-DualClone]

              ; Display the TabBar popup menu
              DisplayPopupMenu(#POPUPMENU_TabBar, WindowID(#WINDOW_Main))
              
            EndIf
            
            ChangeCurrentElement(*TabBarGadget\Item(), *TabBarGadget\SelectedItem)
            
          Case #TabBarGadget_EventType_NewItem
            NewSource("", #True)
            HistoryEvent(*ActiveSource, #HISTORY_Create)
            
          Case #TabBarGadget_EventType_CloseItem
            Index = GetTabBarGadgetItemPosition(#GADGET_FilesPanel, #TabBarGadgetItem_Event)
            PushListPosition(FileList())
            *Source = SelectElement(FileList(), Index)
            PopListPosition(FileList())
            If *Source = *ProjectInfo
              ; ask to avoid accidental clicks on the close button
              If MessageRequester(#ProductName$, Language("Project","ReallyClose"), #PB_MessageRequester_YesNo|#FLAG_Question) = #PB_MessageRequester_Yes
                CloseProject()
              EndIf
            Else
              If CheckSourceSaved(*Source) = 1  ; -1 means user abort, 0=error
                RemoveSource(*Source)
              EndIf
            EndIf
            
          Case #TabBarGadget_EventType_Change
            SelectElement(FileList(), GetTabBarGadgetItemPosition(#GADGET_FilesPanel, #TabBarGadgetItem_Event))
            ChangeActiveSourcecode()
            
          Case #TabBarGadget_EventType_SwapItem
            ; when swapping a form tab, it seems the FileList() position is sometimes wrong
            ; and end up swapping the wrong content to a new position - dirty fix but it works.
            If *ActiveSource <> FileList()
              ChangeCurrentElement(FileList(), *ActiveSource)
            EndIf
            
            OldIndex = ListIndex(FileList())
            NewIndex = GetTabBarGadgetItemPosition(#GADGET_FilesPanel, #TabBarGadgetItem_Event)
            If OldIndex > NewIndex
              PushListPosition(FileList())
              *Other = SelectElement(FileList(), NewIndex)
              PopListPosition(FileList())
              MoveElement(FileList(), #PB_List_Before, *Other)
            ElseIf OldIndex < NewIndex
              PushListPosition(FileList())
              *Other = SelectElement(FileList(), NewIndex)
              PopListPosition(FileList())
              MoveElement(FileList(), #PB_List_After, *Other)
            EndIf
            
          Case #TabBarGadget_EventType_PopupButton
            ; clear any menu from a previous time
            If IsMenu(#POPUPMENU_FilesPanel)
              FreeMenu(#POPUPMENU_FilesPanel)
            EndIf
            
            CreatePopupMenu(#POPUPMENU_FilesPanel)
            ForEach FileList()
              If iDualView_InRight(@FileList())	; [ZC-DualOwn3] 22/12/2026 - the right view's files are in its own bar, not in this list
                Continue
              EndIf
              MenuItem(#MENU_FirstOpenFile + ListIndex(FileList()), GetSourceTitle(@FileList()))
            Next FileList()
            DisplayPopupMenu(#POPUPMENU_FilesPanel, WindowID(#WINDOW_Main))
            
          Case #TabBarGadget_EventType_Resize

						If giZCBulkLoad				; [ZC-LoadResize] added 20/12/2026 - while a project loads: noted only (each new tab re-laid the whole window, 153 times, 11.6 s - the Procedures panel blinked); one ResizeMainWindow() after loading
							gbZCResizeWanted = #True
						Else
							ResizeMainWindow()
						EndIf

            
        EndSelect
        
      Case #GADGET_ToolsPanel ; set new current ToolsPanel tool and resize it
        If ToolsPanelMode And GetGadgetState(#GADGET_ToolsPanel) >= 0
          RememberToolWidth() ; width of the tool we leave (CurrentTool is still the old one)
          SelectElement(UsedPanelTools(), GetGadgetState(#GADGET_ToolsPanel))
          CurrentTool = UsedPanelTools()
          If ApplyToolWidth() = #False ; else the tool is resized by the splitter event
            CurrentTool\ResizeHandler(GetPanelWidth(#GADGET_ToolsPanel), GetPanelHeight(#GADGET_ToolsPanel))
          EndIf
        EndIf

				CompilerIf #CompileWindows			; [ZC-PanelFontLater] a tree on this panel still waiting for a new panel font gets it now
					If MapSize(gmp_ZCPanelFontLater())
						ZC_PanelFont_Later()
					EndIf
				CompilerEndIf
        
			; [ZC-LogTabs] the Linter notes / log split taken out (they are tabs now): its Case #GADGET_ZCLogPair went too

      Case #GADGET_ErrorLog

				If EventType() = #PB_EventType_LeftDoubleClick		; [ZC-FindAll] a Find All line: go to it in the editor
					FindAllJump(GetGadgetState(#GADGET_ErrorLog))		; [ZC-FindAll]
				EndIf												; [ZC-FindAll]

        If EventType() = #PB_EventType_RightClick
          ; show the error log specific popup menu
          If EnableMenuIcons
            CreatePopupImageMenu(#POPUPMENU_ErrorLog)
          Else
            CreatePopupMenu(#POPUPMENU_ErrorLog)
          EndIf
          ShortcutMenuItem(#MENU_ClearLog, Language("MenuItem", "ClearLog"))
          ShortcutMenuItem(#MENU_CopyLog, Language("MenuItem", "CopyLog"))
          MenuBar()
          ShortcutMenuItem(#MENU_ClearErrorMarks, Language("MenuItem","ClearErrorMarks"))
          
          DisplayPopupMenu(#POPUPMENU_ErrorLog, WindowID(#WINDOW_Main))
        EndIf
              
      Case #GADGET_ProjectInfo_FilterInput
        If EventType() = #PB_EventType_Change
          ProjectInfo_Filter(GetGadgetText(#GADGET_ProjectInfo_FilterInput))
        EndIf
        
      Case #GADGET_ProjectInfo_SortFiles
        ProjectFilesSort = GetGadgetState(#GADGET_ProjectInfo_SortFiles)
        giZCProjSortCol  = -1	; [ZC-ProjSort] 22/12/2026 - the tick box decides again (a column title click is undone)
        UpdateProjectInfo()
        
      Case #GADGET_ProjectInfo_Files
        index = GetGadgetState(#GADGET_ProjectInfo_Files)
        Select EventType()
            
          Case #PB_EventType_DragStart
            If index <> -1
              *ProjectFiles.ProjectFile = GetGadgetItemData(#GADGET_ProjectInfo_Files, index)
              DragFiles(*ProjectFiles\Filename$)
            EndIf
            
          Case #PB_EventType_LeftDoubleClick
            If index <> -1
              *ProjectFiles.ProjectFile = GetGadgetItemData(#GADGET_ProjectInfo_Files, index)
              LoadSourceFile(*ProjectFiles\Filename$) ; will just switch if open
            EndIf
            
          Case #PB_EventType_RightClick
            DisplayProjectPanelMenu(0, #GADGET_ProjectInfo_Files) ; shared with ProjectPanel menu
            
          Case #ZC_EventType_ProjSort	; [ZC-ProjSort] added 22/12/2026 - a column title clicked: sort on it, again = the other way
            If EventData() = giZCProjSortCol
              giZCProjSortDown = Bool(giZCProjSortDown = 0)
            Else
              giZCProjSortCol  = EventData()
              giZCProjSortDown = Bool(giZCProjSortCol >= 6)	; Size and Last Modified: biggest / newest first
            EndIf
            UpdateProjectInfo()
            
        EndSelect
        
        
      Case #GADGET_ProjectInfo_Targets
        index = GetGadgetState(#GADGET_ProjectInfo_Targets)
        Select EventType()
            
          Case #PB_EventType_LeftDoubleClick
            If index <> -1 And SelectElement(ProjectTargets(), index)
              OpenOptionWindow(#True, @ProjectTargets())
            EndIf
            
          Case #PB_EventType_RightClick
            If IsWindow(#WINDOW_Option) = 0 ; no menu when the options are open
              If index <> -1 And SelectElement(ProjectTargets(), index)
                SetMenuItemState(#POPUPMENU_Targets, #MENU_ProjectInfo_DefaultTarget, ProjectTargets()\IsDefault)
                SetMenuItemState(#POPUPMENU_Targets, #MENU_ProjectInfo_EnableTarget, ProjectTargets()\IsEnabled)
                DisplayPopupMenu(#POPUPMENU_Targets, WindowID(#WINDOW_Main))
              EndIf
            Else
              SetWindowForeground(#WINDOW_Option)
            EndIf
            
        EndSelect
        
      Case #GADGET_ProjectInfo_OpenOptions
        OpenProjectOptions(#False) ; no new project
        
      Case #GADGET_ProjectInfo_OpenCompilerOptions
        OpenOptionWindow(#True)
        
      Default ; unknown gadget .. pass to active ToolsPanel item..
        
        ; Detect right click on scintilla gadget
        If *ActiveSource And EventGadget() = *ActiveSource\EditorGadget And EventType() = #PB_EventType_RightClick
					giZCExpPopupPos = iZC_ExpMousePos()	; [ZC-ExpOpen] where the mouse was, for "Open in Explorer panel"
					giZCNavPopupPos	= giZCExpPopupPos		; [ZC-Navigate] and for Go to Definition / References / Rename
					gqZCNavPopupTime	= ElapsedMilliseconds()
					CompilerIf #ZC_Spell	; [ZC-Spell] added 25/11/2026 - on a word marked as misspelt: the spelling menu instead
					If bZC_Spell_Popup(giZCNavPopupPos) = #False
					CompilerEndIf
					CompilerIf #ZC_Navigate	; [ZC-NavMenu] added 24/11/2026 - the items say which word they are for
						ZC_Nav_PopupPrepare()
					CompilerEndIf
          DisplayPopupMenu(#POPUPMENU, WindowID(#WINDOW_Main))
					CompilerIf #ZC_Spell	; [ZC-Spell]
					EndIf
					CompilerEndIf
					CompilerIf #CompileWindows	; [ZC-NavMenu] Windows waits while the menu is open: from when it closed
						gqZCNavPopupTime = ElapsedMilliseconds()
					CompilerEndIf
        EndIf
        
        
        If CurrentTool
          CurrentTool\EventHandler(EventGadgetID)
        EndIf
    EndSelect
    
  ElseIf EventID = #PB_Event_Menu
    *ZCPausedClone = DualView_PauseClone(EventMenu())	; [ZC-DualFix] no clone while compiling (it froze the IDE)
    Quit = MainMenuEvent(EventMenu())
    DualView_ResumeClone(*ZCPausedClone)				; [ZC-DualFix] and back afterwards
    
  ElseIf EventID = #PB_Event_SizeWindow
    ResizeMainWindow()
    
  ElseIf EventID = #PB_Event_MoveWindow
    If IsWindowMaximized(#WINDOW_Main) = 0 And IsWindowMinimized(#WINDOW_Main) = 0
      Save_EditorX = WindowX(#WINDOW_Main)
      Save_EditorY = WindowY(#WINDOW_Main)
    EndIf
    
  EndIf
  
  ProcedureReturn Quit
EndProcedure


Procedure ZC_ResizeMainWindow_Inner()	; [ZC-PanelTime] 20/12/2026 renamed: the timing wrapper ResizeMainWindow() follows
  Protected EditTop, EditHeight, PanelTabHeight, EditWidth, EditLeft, ImageTop
  Protected PanelKeepWidth	; [ZC-Explicit] 18/12/2026 were undeclared (EnableExplicit)
  
	Protected iZCTbThick.i	; [ZC-Toolbar] room our toolbar takes (window units), 0 when hidden
	Protected iZCStripsUsed.i	; [ZC-ModernStrips] room the side strips take (window units)
	
  EditorWindowWidth  = WindowWidth(#WINDOW_Main)   ; update the global variables to speed up things like splitter movement
  EditorWindowHeight = WindowHeight(#WINDOW_Main)
  
  If IsWindowMaximized(#WINDOW_Main) = 0 And IsWindowMinimized(#WINDOW_Main) = 0
    Save_EditorX = WindowX(#WINDOW_Main)
    Save_EditorY = WindowY(#WINDOW_Main)
    Save_EditorWidth = EditorWindowWidth
    Save_EditorHeight = EditorWindowHeight
  EndIf
  
	; [ZC-Toolbar] Windows: our own toolbar (ZC_Toolbar.pb), Top / Bottom / Left / Right, any size. Top and
	; Bottom take height here; Left and Right take width further down. (Linux / macOS: as before.)
	CompilerIf #CompileWindows
		iZCTbThick = iZC_TB_Thick()	; 0 when hidden
		EditTop		= 0
		EditHeight	= EditorWindowHeight - StatusbarHeight - MenuHeight

		If giZCTbPos = 0
			EditTop		= iZCTbThick
			EditHeight	- iZCTbThick
		ElseIf giZCTbPos = 1
			EditHeight	- iZCTbThick
		EndIf

	CompilerElse	; [ZC-Toolbar] the original code below, now for Linux / macOS only
  If ShowMainToolbar
    EditTop = ToolbarTopOffset
    CompilerIf #CompileLinux
      ; On linux the toolbar can accept any sized icon, so use a dynamic height (https://www.purebasic.fr/english/viewtopic.php?f=23&t=48951)
      EditHeight = EditorWindowHeight - ToolBarHeight(#TOOLBAR) - StatusbarHeight - MenuHeight
    CompilerElse
      EditHeight = EditorWindowHeight - ToolbarHeight - StatusbarHeight - MenuHeight
    CompilerEndIf
  Else
    EditTop = 0
    EditHeight = EditorWindowHeight - StatusbarHeight - MenuHeight
  EndIf
	CompilerEndIf	; [ZC-Toolbar]

  PanelTabHeight = GadgetHeight(#GADGET_FilesPanel)
  
  CompilerIf #CompileMacCocoa
    EditHeight - 9
  CompilerEndIf
  
  If ToolsPanelMode = 0 ; no toolspanel
    EditWidth = EditorWindowWidth
    EditLeft = 0
    
  ElseIf ToolsPanelAutoHide And ToolsPanelVisible = 0 ; toolspanel existing, but hidden
    EditWidth = EditorWindowWidth - ToolsPanelHiddenWidth
    
    CompilerIf #CompileLinuxGtk
      ; On linux, we have a nice vertical panel As well here...
      If ToolsPanelSide = 0  ; ToolsPanel on right side
        EditLeft = 0
        ResizeGadget(#GADGET_ToolsPanelFake, EditWidth-1, EditTop+PanelTabHeight, ToolsPanelHiddenWidth, EditHeight-PanelTabHeight)
      Else
        EditLeft = ToolsPanelHiddenWidth
        ResizeGadget(#GADGET_ToolsPanelFake, 3, EditTop+PanelTabHeight, ToolsPanelHiddenWidth, EditHeight-PanelTabHeight)
      EndIf
      
    CompilerElse
      
      CompilerIf #CompileWindows
        ; on windows we have a special replacement for the hidden panel (= vertical tab)
        ; which does not work on XP
        If FakeToolsPanelID
          If ToolsPanelSide = 0  ; ToolsPanel on right side
            EditLeft = 0
            ResizeGadget(#GADGET_ToolsPanelFake, EditWidth+1, EditTop+PanelTabHeight, 22, EditHeight-PanelTabHeight)
          Else
            EditLeft = ToolsPanelHiddenWidth - 1
            ResizeGadget(#GADGET_ToolsPanelFake, 3, EditTop+PanelTabHeight, 22, EditHeight-PanelTabHeight)
          EndIf
          MoveWindow_(FakeToolsPanelID, 0, 0, 22, EditHeight, 1)
        Else
          
        CompilerEndIf
        
        If ErrorLogVisible
          ImageTop = EditTop+(EditHeight-ErrorLogHeight-16)/2
        Else
          ImageTop = EditTop+(EditHeight-16)/2
        EndIf
        
        If ToolsPanelSide = 0  ; ToolsPanel on right side
          EditLeft = 0
          ResizeGadget(#GADGET_ToolsPanelFake, EditWidth+1, ImageTop, 16, 16)
        Else
          EditLeft = ToolsPanelHiddenWidth + 2
          ResizeGadget(#GADGET_ToolsPanelFake, 1, ImageTop, 16, 16)
        EndIf
        
        CompilerIf #CompileWindows
        EndIf
      CompilerEndIf
      
    CompilerEndIf
    
  Else
    EditWidth = EditorWindowWidth ; if the toolspanel is present, it is in the splitter
    EditLeft = 0
    
  EndIf
  
  CompilerIf #CompileLinux
    EditLeft + 2
    EditWidth - 4 ; on linux this looks a bit better
  CompilerEndIf

	; [ZC-Toolbar] our toolbar (ZC_Toolbar.pb) at the window edge: top / bottom take height (above), left / right
	; take width here, outside everything else
	CompilerIf #CompileWindows

		Select giZCTbPos
			Case 0	:	ZC_TB_Place(0,								0,						EditorWindowWidth,	iZCTbThick)
			Case 1	:	ZC_TB_Place(0,								EditTop + EditHeight,	EditorWindowWidth,	iZCTbThick)
			Case 2	:	ZC_TB_Place(0,								EditTop,				iZCTbThick,			EditHeight)
				EditLeft	+ iZCTbThick
				EditWidth	- iZCTbThick
			Case 3	:	ZC_TB_Place(EditorWindowWidth - iZCTbThick,	EditTop,				iZCTbThick,			EditHeight)
				EditWidth	- iZCTbThick
		EndSelect

		; [ZC-ModernStatus] the flat status bar where the IDE's own one is (below a toolbar at the bottom)
		If giZCTbPos = 1
			ZC_SB_Layout(EditTop + EditHeight + iZCTbThick,	EditorWindowWidth,	StatusbarHeight)
		Else
			ZC_SB_Layout(EditTop + EditHeight,				EditorWindowWidth,	StatusbarHeight)
		EndIf

	CompilerEndIf

	; [ZC-ModernStrips] the modern look's strips down the sides (Windows), inside the toolbar, outside everything else
	iZCStripsUsed	= iZC_Strips_Layout(EditLeft, EditTop, EditWidth, EditHeight)
	EditLeft		+ iZC_Strips_LeftUsed()
	EditWidth		- iZCStripsUsed

	EditWidth = iZC_Zones_Layout(EditLeft, EditTop, EditWidth, EditHeight)	; [ZC-LogZone] was iZC_VarDock_Layout() [ZC-VarDock]: room for the Variable panel and a log on a side
	EditLeft  + iZC_Zones_Used()											; [ZC-LogZone] was iZC_VarDock_Used() [ZC-VarDockL]: what is on the left, the editor starts after it
  
  ; resize the right splitter/container
  ; everything else is resized as a response to the events from this
  ;
  If ToolsPanelVisible
    
    ; [ZC-PanelSide] if the panel was moved to the other side after start-up, the splitter
    ; keeps the wrong side "fixed" (PB can't change that flag), so the panel would stretch
    ; with the window. Keep the panel's width ourselves in that case.
    If ToolsPanelFixedSide <> ToolsPanelSide
      PanelKeepWidth = GadgetWidth(#GADGET_ToolsPanel)
    EndIf
    
    ResizeGadget(#GADGET_ToolsSplitter, EditLeft, EditTop, EditWidth, EditHeight)
    
    If ToolsPanelFixedSide <> ToolsPanelSide And PanelKeepWidth > 0
      ToolsPanel_ApplyWidth(PanelKeepWidth)
    EndIf
    
  ElseIf ErrorLogVisible
    ResizeGadget(#GADGET_LogSplitter, EditLeft, EditTop, EditWidth, EditHeight)
  Else
    ResizeGadget(#GADGET_SourceContainer, EditLeft, EditTop, EditWidth, EditHeight)
  EndIf
  
  ; Update the tool size in realtime as well
  If ToolsPanelVisible And CurrentTool
    CurrentTool\ResizeHandler(GetPanelWidth(#GADGET_ToolsPanel), GetPanelHeight(#GADGET_ToolsPanel))
  EndIf
  
  UpdateSourceContainer()
	CompilerIf #ZC_LogTabs	; [ZC-LogTabs] changed 24/11/2026 (was ZC_LintView_Layout() + ZC_Console_Layout(): the splits' shares)
		ZC_LogTabs_Layout()		; [ZC-LogTabs] each tab's gadget fills the tabs; the console's buttons, columns / rows
	CompilerEndIf			; [ZC-LogTabs]
  
EndProcedure

; [ZC-PanelTime] added 20/12/2026 - a timing wrapper round the real one above (only logs while a project loads and 10 s after)
Procedure ResizeMainWindow()
	If giZCBulkLoad And gbZCLoadOneShown		; [ZC-LoadResize2] added 21/12/2026: while a project loads (after its first file) every
		gbZCResizeWanted = #True			; resize is only noted - LoadProject() lays the window out once at the end. It ran
		ProcedureReturn						; once per file (~30 ms x 110 files), from a caller [ZC-LoadResize] did not cover
	EndIf

	Protected qT.q = ElapsedMilliseconds()
	Protected bZCBatch.b = Bool(gbZCSizing And gbZCOutlineOn = #False)	; [ZC-SizeBatch] [ZC-OutlineSize] changed 21/12/2026: live drags only (with the outline
										; there is one resize, and painting off made the window show white until repainted).
										; [ZC-SizeBatch] added 21/12/2026: while the window edge is dragged, lay it all out with
										; painting off, then paint it once (no erase) - each part repainted on its own made
										; the panels look half drawn, ~15 separate repaints per step

	CompilerIf #CompileWindows
		If bZCBatch
			SendMessage_(WindowID(#WINDOW_Main), #WM_SETREDRAW, #False, 0)	; [ZC-SizeBatch] no painting while it all moves
		EndIf
	CompilerEndIf

	ZC_ResizeMainWindow_Inner()

	CompilerIf #CompileWindows
		If gbZCOutlineOn			; [ZC-GrowFill] added 21/12/2026: outline mode - paint everything waiting now, in one go
			RedrawWindow_(WindowID(#WINDOW_Main), 0, 0, #RDW_UPDATENOW | #RDW_ALLCHILDREN)
		EndIf
	CompilerEndIf

	CompilerIf #CompileWindows
		If bZCBatch								; [ZC-SizeBatch] painted once, children included
			SendMessage_(WindowID(#WINDOW_Main), #WM_SETREDRAW, #True, 0)
			RedrawWindow_(WindowID(#WINDOW_Main), 0, 0, #RDW_INVALIDATE | #RDW_FRAME | #RDW_ALLCHILDREN | #RDW_UPDATENOW)
		EndIf
	CompilerEndIf

	ZC_PanelTime("ResizeMainWindow", qT)
EndProcedure


; Update the main window after a preferences change
;
; [ZC-LogSame] added 11/12/2026 - Zeb & Claude: the background and text of the log panel's tabs (Log, Linter, Console,
; References), alike: the theme's in the modern look, else the Tools panel's own colours, else the editor's
Procedure.i iZC_LogBack()

	If giZCModern
		ProcedureReturn gstZCTheme\lEditorBack
	ElseIf ToolsPanelUseColors
		ProcedureReturn ToolsPanelBackColor
	EndIf

	ProcedureReturn Colors(#COLOR_GlobalBackground)\DisplayValue
EndProcedure

Procedure.i iZC_LogFore()

	If ToolsPanelUseColors And (giZCModern = 0 Or lZC_VarReadable(ToolsPanelFrontColor, gstZCTheme\lEditorBack) <> #PB_Default)
		ProcedureReturn ToolsPanelFrontColor	; your own text colour stays (in the modern look: if it reads there)
	ElseIf giZCModern
		ProcedureReturn gstZCTheme\lText
	EndIf

	ProcedureReturn Colors(#COLOR_NormalText)\DisplayValue
EndProcedure

; [ZC-LogSame] the Log itself (a list on a panel: DarkMode gives those its own grey, unless "DM_OwnColour" says not to)
Procedure ZC_LogColours()
	ToolsPanel_ApplyColors(#GADGET_ErrorLog)

	CompilerIf #CompileWindows

		If giZCModern
			SetProp_(GadgetID(#GADGET_ErrorLog), "DM_OwnColour", 1)
			SetGadgetColor(#GADGET_ErrorLog, #PB_Gadget_BackColor,	iZC_LogBack())
			SetGadgetColor(#GADGET_ErrorLog, #PB_Gadget_FrontColor,	iZC_LogFore())
		ElseIf RemoveProp_(GadgetID(#GADGET_ErrorLog), "DM_OwnColour")	; the modern look just switched off

			If ToolsPanelUseColors = 0
				SetGadgetColor(#GADGET_ErrorLog, #PB_Gadget_BackColor,	#PB_Default)
				SetGadgetColor(#GADGET_ErrorLog, #PB_Gadget_FrontColor,	#PB_Default)
			EndIf

		EndIf

		InvalidateRect_(GadgetID(#GADGET_ErrorLog), #Null, #True)
	CompilerEndIf

EndProcedure

Procedure UpdateMainWindow()
  
  CompilerIf #CompileMac
    If OSVersion() >= #PB_OS_MacOSX_10_14
      ; Update DarkMode
      UpdateAppearance()
    EndIf
  CompilerEndIf
  
  ToolsPanel_Update()

  ZC_LogColours()	; [ZC-LogSame] (was ToolsPanel_ApplyColors(#GADGET_ErrorLog))
	CompilerIf #ZC_Rules	; [ZC-LintView]
		ZC_LintView_Colours()	; [ZC-LintView] Preferences changed: the Linter notes' colours and font
	CompilerEndIf			; [ZC-LintView]
	CompilerIf #ZC_Console	; [ZC-Console] added
		ZC_Console_Colours()	; [ZC-Console] and the console's
	CompilerEndIf			; [ZC-Console]
	CompilerIf #ZC_Navigate	; [ZC-Navigate] added
		ZC_Nav_RefsColours()	; and the References tab's
	CompilerEndIf
	ZC_FindPage_Colours()	; [ZC-ModernFind] added 10/12/2026 - and the Find results page's
  
  ; update the files panel
  ; always re-create the newTab to update any theme changes
  ;
  RemoveTabBarGadgetItem(#GADGET_FilesPanel, #TabBarGadgetItem_NewTab)
  If FilesPanelNewButton
    AddTabBarGadgetItem(#GADGET_FilesPanel, #TabBarGadgetItem_NewTab, "", ImageID(#IMAGE_FilePanel_New))
  EndIf
  SetTabBarGadgetAttribute(#GADGET_FilesPanel, #TabBarGadget_MultiLine, FilesPanelMultiline)
  SetTabBarGadgetAttribute(#GADGET_FilesPanel, #TabBarGadget_PopupButton, Bool(FilesPanelMultiline = 0 Or giZCTabMaxRows > 0))	; [ZC-TabRows] also with a row limit: the list of all files (was 1-FilesPanelMultiline)
  ZC_TabRows_Apply()	; [ZC-TabRows]
  SetTabBarGadgetAttribute(#GADGET_FilesPanel, #TabBarGadget_CloseButton, FilesPanelCloseButtons)
  
  ; update current source stuff:
  ;
  ChangeActiveSourcecode()     ; updates linenumbers and stuff
  ChangeStatus("", -1)         ; clear the message field (-1 forces an update, even if a sticky string is present)
  
  ; update gadget sizes
  ;
  ResizeMainWindow()
  
EndProcedure

; This procedure is called in all places where there is an event loop
; in-between the calls to (Wait)WindowEvent(). This can be used to check
; on some special event conditions and react
;
Procedure EventLoopCallback()
  Protected Word$
  
  ; See the main ScintillaCallback with #SCN_DOUBLECLICK for the cause of this
  CompilerIf #CompileLinux = 0
    If CtrlDoubleClickHappened
      CtrlDoubleClickHappened = #False
      
      Word$ = LCase(GetCurrentWord())
      If Word$ = "includefile" Or Word$ = "xincludefile" Or Word$ = "includebinary"
        OpenIncludeOnDoubleClick()
      Else
        ; On Mac, Ctrl+Click is a right-click, so it opens the context menu
        ; So use the Command key instead here
        ; (On other OS, Command just maps to Control)
        If ModifierKeyPressed(#PB_Shortcut_Command)
          CompilerIf #CompileWindows
            SendMessage_(GadgetID(*ActiveSource\EditorGadget), #WM_LBUTTONUP, 0, 0) ; simulate a mouseup to fix the ugly selection problem (https://www.purebasic.fr/english/viewtopic.php?f=4&t=50135)
          CompilerEndIf
          
          JumpToProcedure()
        EndIf
      EndIf
    EndIf
  CompilerEndIf
  
EndProcedure

; Processes all events.
; Moved into a procedure, so it can be called from the FlushEvents() too, so no events are lost.
;
Procedure DispatchEvent(EventID)
  Protected ID
  Protected Window, Tool.ToolsPanelInterface
  
  CompilerIf #PB_Compiler_Debugger
    If InDebuggerCallback
      Debug "DispatchEvent() can't be call inside the debugger callback !"
      CallDebugger
    EndIf
  CompilerEndIf
  
  
  If EventID = 0
    ProcedureReturn 0
  EndIf
  
  ; Handle the RunOnce message here as it is posted to the queue
  CompilerIf #CompileWindows
    If EventID = RunOnceMessageID And EventWindow() = #WINDOW_Main
      CompilerIf #DEBUG
        ID = EventwParam()
        Debug "[RunOnceMessage received] Code = '" + PeekS(@ID, 4, #PB_Ascii) + "', Window = " + Hex(EventlParam())
      CompilerEndIf
      
      If EventwParam() = AsciiConst('F', 'I', 'N', 'D')
        PostMessage_(EventlParam(), RunOnceMessageID, AsciiConst('H', 'W', 'N', 'D'), WindowID(#WINDOW_Main))
        
      ElseIf EventwParam() = AsciiConst('O', 'P', 'E', 'N') And Editor_RunOnce
        ; to this one we only answer when RunOnce is enabled
        ; This way non-runonce instances are not affected
        ; The data is actually sent after this with WM_COPYDATA (see Window callback)
        PostMessage_(EventlParam(), RunOnceMessageID, AsciiConst('H', 'W', 'N', 'D'), WindowID(#WINDOW_Main))
      EndIf
      ProcedureReturn 1
    EndIf
  CompilerEndIf
  
  CompilerIf #CompileMac
    ; The focus callback is a mess on OS X, so do it the 'easy' way (may be we can do that on every OSes).
    ;
    If EventID = #PB_Event_ActivateWindow
      If AutoCompleteWindowOpen And EventWindow() <> #WINDOW_AutoComplete
        AutoComplete_Close()
      EndIf
    EndIf
    
    ; On MacOS X, the quit can be invoked from the dock for example, so there will be no current window
    ;
    If EventID = #PB_Event_Menu And EventMenu() = #MENU_Exit
      QuitIDE = MainWindowEvents(EventID)
      ProcedureReturn EventID
    EndIf
  CompilerEndIf
  
  ;   If EventID <> 4 And EventID <> -1
  ;   ;  Debug "Event: "+Str(EventID)+"   Window: " + Str(EventWindow())
  ;   EndIf
  
  ; Form events - this is not in the main window event procedure as it handles the grid events as well
  ; it also handles the specific menu events related to form popups
  FD_Event(EventID, EventGadget(), EventType())
  
  Select EventWindow()
      
    Case #WINDOW_Main
      QuitIDE = MainWindowEvents(EventID)
      
    Case #WINDOW_About
      AboutWindowEvents(EventID)
      
    Case #WINDOW_Preferences
      PreferencesWindowEvents(EventID)
      
    Case #WINDOW_FileViewer
      FileViewerWindowEvents(EventID)
      
    Case #WINDOW_Goto
      GotoWindowEvents(EventID)
      
    Case #WINDOW_Find
      FindWindowEvents(EventID)
      
    Case #WINDOW_StructureViewer
      StructureViewerWindowEvents(EventID)
      
    Case #WINDOW_Grep
      GrepWindowEvents(EventID)
      
    Case #WINDOW_GrepOutput
      GrepOutputWindowEvents(EventID)
      
    Case #WINDOW_Option
      OptionWindowEvents(EventID)
      
      CompilerIf #SpiderBasic
      Case #WINDOW_CreateApp
        CreateAppWindowEvents(EventID)
      CompilerEndIf
      
    Case #WINDOW_AddTools
      AddTools_WindowEvents(EventID)
      
    Case #WINDOW_EditTools
      AddTools_EditWindowEvents(EventID)
      
    Case #WINDOW_AutoComplete
      AutoCompleteWindowEvents(EventID)
      
    Case #WINDOW_Template
      TemplateWindowEvents(EventID)
      
    Case #WINDOW_MacroError
      MacroErrorWindowEvents(EventID)
      
    Case #WINDOW_Warnings
      WarningWindowEvents(EventID)
      
    Case #WINDOW_Compiler
      CompilerWindowEvents(EventID)
      
    Case #WINDOW_ProjectOptions
      ProjectOptionsEvents(EventID)
      
    Case #WINDOW_Build
      BuildWindowEvents(EventID)
      
    Case #WINDOW_Diff
      DiffWindowEvents(EventID)
      
    Case #WINDOW_DiffDialog
      DiffDialogWindowEvents(EventID)
      
    Case #WINDOW_FileMonitor
      FileMonitorWindowEvents(EventID)
      
    Case #Form_ImgList
      FormImgListWindowEvents(EventID)
      
    Case #Form_Columns
      FormColumnsWindowEvents(EventID)
      
    Case #Form_Items
      FormItemsWindowEvents(EventID)
      
    Case #WINDOW_Form_Parent
      FD_EventSelectParent(EventID)
      
    Case #WINDOW_EditHistory
      EditHistoryWindowEvent(EventID)
      
	CompilerIf #ZC_FlowChart	; [ZC-Features]
	Case #WINDOW_FlowChart			; [ZC-FlowChart]
		ZC_FlowChartEvents(EventID)	; [ZC-FlowChart]
	CompilerEndIf

    Case #WINDOW_Updates
      UpdateWindowEvents(EventID)

      CompilerIf #DEBUG
        
      Case #WINDOW_Debugging
        DebuggingWindowEvents(EventID)
        
      CompilerEndIf
      
    Default
      ; check debugger events
      ;
      If Debugger_ProcessShortcuts(EventWindow(), EventID) = 0 ; ide debugger
        If Debugger_ProcessEvents(EventWindow(), EventID) = 0  ; 0 means unhandled (debugger general function)
          
          ; check ToolsPanel tools in separate windows
          ;
          ForEach AvailablePanelTools()
            If AvailablePanelTools()\IsSeparateWindow And AvailablePanelTools()\ToolWindowID = EventWindow()
              If EventID = #PB_Event_CloseWindow

                If MemorizeWindow
                  Window = AvailablePanelTools()\ToolWindowID
                  If IsWindowMinimized(Window) = 0 And IsWindowMaximized(Window) = 0
                    AvailablePanelTools()\ToolWindowX     = WindowX(Window)
                    AvailablePanelTools()\ToolWindowY      = WindowY(Window)
                    AvailablePanelTools()\ToolWindowWidth  = WindowWidth(Window)
                    AvailablePanelTools()\ToolWindowHeight = WindowHeight(Window)
                  EndIf
                EndIf

                If AvailablePanelTools()\ToolID$ = "WebView" ; SpiderBasic
                  ; Really closed, as it stops the program running in it
                  If AvailablePanelTools()\NeedDestroyFunction
                    Tool.ToolsPanelInterface = @AvailablePanelTools()
                    Tool\DestroyFunction()
                  EndIf
                  CloseWindow(AvailablePanelTools()\ToolWindowID)
                  AvailablePanelTools()\ToolWindowID = -1
                  AvailablePanelTools()\IsSeparateWindow = 0
                Else
                  ; The window is only hidden (the tool stays created), so it can be displayed again instantly with
                  ; ActivateTool(). It is really closed by ToolsPanel_Update() and when the IDE quits.
                  HideWindow(AvailablePanelTools()\ToolWindowID, #True)
                EndIf

              ElseIf EventID = #PB_Event_Gadget
                If #DEFAULT_CanWindowStayOnTop And EventGadget() = AvailablePanelTools()\ToolStayOnTop
                  AvailablePanelTools()\IsToolStayOnTop = GetGadgetState(AvailablePanelTools()\ToolStayOnTop)
                  SetWindowStayOnTop(AvailablePanelTools()\ToolWindowID, AvailablePanelTools()\IsToolStayOnTop)
                Else
                  Tool.ToolsPanelInterface = @AvailablePanelTools()
                  Tool\EventHandler(EventGadget())
                EndIf
                
                ; menu events in a separate toolspanel item are treated as main window events,
                ; same as when they are integrated in the sidepanel
                ; same for drag & drop events
              ElseIf EventID = #PB_Event_Menu Or EventID = #PB_Event_GadgetDrop
                MainWindowEvents(EventID)
                
              ElseIf EventID = #PB_Event_SizeWindow
                ResizeTools()
                
              ElseIf EventID = #PB_Event_GadgetDrop
                ; special case for the Templates D+D
                If EventGadget() = #GADGET_Template_Tree
                  Template_DropEvent()
                EndIf
                
              EndIf
              
              Break
            EndIf
          Next AvailablePanelTools()
          
        EndIf
      EndIf
      
  EndSelect
  
  ProcedureReturn EventID ; return the eventid still, to be able to check for 0 events (empty queue)
EndProcedure

; [ZC-LoadEvents] added 19/12/2026 - FlushEvents() while a project loads its files (giZCLoadTiming): each event, and the
; time inside WindowEvent() itself (bound callbacks, painting), that takes 20 ms or more goes into ZC_StartStop.log
Procedure ZC_FlushEventsTimed()
	Protected iEv.i, qT.q, sWhat.s

	Repeat
		qT	= ElapsedMilliseconds()
		iEv	= WindowEvent()
		ZC_LoadTime("    inside WindowEvent() (callbacks, painting)", qT)

		If iEv = 0
			Break
		EndIf

		sWhat = "    event " + Str(iEv) + "  window " + Str(EventWindow())

		Select iEv
			Case #PB_Event_Timer	:	sWhat + "  timer " + Str(EventTimer())
			Case #PB_Event_Menu		:	sWhat + "  menu " + Str(EventMenu())
			Case #PB_Event_Gadget	:	sWhat + "  gadget " + Str(EventGadget()) + "  type " + Str(EventType())
		EndSelect

		qT = ElapsedMilliseconds()
		DispatchEvent(iEv)
		EventLoopCallback()
		ZC_LoadTime(sWhat, qT)
	ForEver

EndProcedure

; remove all events from the queue.
;
Procedure FlushEvents()
  
  CompilerIf #PB_Compiler_Debugger
    ; When debugging the IDE with a new tab then drag and drop a project, it crashes with: [ERROR] WindowEvent() can Not be called from a 'binded' event callback.
    If InDragDropCallback = #False
      While DispatchEvent(WindowEvent()) ; returns the eventid
        EventLoopCallback()
      Wend
    EndIf
  CompilerElse

	If giZCLoadTiming		; [ZC-LoadEvents] added 19/12/2026 - while a project loads: the slow events into ZC_StartStop.log
		ZC_FlushEventsTimed()
	Else
		While DispatchEvent(WindowEvent()) ; returns the eventid
			EventLoopCallback()
		Wend
	EndIf

  CompilerEndIf        
  
EndProcedure


Procedure ErrorLog_Refresh()
  Protected i
  
  ClearGadgetItems(#GADGET_ErrorLog)
  
  If *ActiveSource
    If *ActiveSource = *ProjectInfo Or *ActiveSource\ProjectFile
      
      If ListSize(ProjectLog()) > 0
        ForEach ProjectLog()
          AddGadgetItem(#GADGET_ErrorLog, -1, ProjectLog())
        Next ProjectLog()
        SetGadgetState(#GADGET_ErrorLog, CountGadgetItems(#GADGET_ErrorLog)-1)
      EndIf
      
    Else
      
      If *ActiveSource\LogSize <> 0
        For i = 0 To *ActiveSource\LogSize-1
          AddGadgetItem(#GADGET_ErrorLog, -1, *ActiveSource\LogLines$[i])
        Next i
        SetGadgetState(#GADGET_ErrorLog, CountGadgetItems(#GADGET_ErrorLog)-1)
				
			ElseIf ListSize(ZCFolderLog()) > 0	; [ZC-FindIn] no messages of its own: the last Find All in a folder, so it stays
				
				ForEach ZCFolderLog()			; [ZC-FindIn] while you go through the files it found
					AddGadgetItem(#GADGET_ErrorLog, -1, ZCFolderLog())
				Next
				
      EndIf
      
    EndIf
  EndIf

	CompilerIf #ZC_LogTabs		; [ZC-LogTabs] added 24/11/2026 - new lines in the same source's log (compiling ...): the Log tab comes forward
		ZC_LogTabs_LogChanged()
	CompilerEndIf
EndProcedure

Procedure ErrorLog_Show()

	; [ZC-LogZone] the log is on a side (ZC_Zones.pb): just show it there, the bottom stays hidden
	If giZCLogSide

		If giZCSideLogShown = #False
			giZCSideLogShown = #True
			HideGadget(#ZC_LogUnit, #False)	; [ZC-LintView] #ZC_LogUnit (was #GADGET_ErrorLog)
			ResizeMainWindow()
		EndIf

		ProcedureReturn
	EndIf

  If ErrorLogVisible = 0 ; only do this if it is needed ! (problems otherwise)
    
    If ToolsPanelVisible
      ; switch the logsplitter with the source container, so the logsplitter is again in the toolspanel one
      ; if there is no toolspanel, this step is not needed
      ;
      If ToolsPanelSide = 0
        SetGadgetAttribute(#GADGET_ToolsSplitter, #PB_Splitter_FirstGadget, #GADGET_LogSplitter)
      Else
        SetGadgetAttribute(#GADGET_ToolsSplitter, #PB_Splitter_SecondGadget, #GADGET_LogSplitter)
      EndIf
    EndIf
    
    ; switch the SourceContainer with the dummy so it is back in the correct splitter
    SetGadgetAttribute(#GADGET_LogSplitter, #PB_Splitter_FirstGadget, #GADGET_SourceContainer)
    
    HideGadget(#GADGET_LogSplitter, 0)
    ErrorLogVisible = 1  ; must be before the resize!
    ResizeMainWindow()   ; resize main window and we are done.
    
    ; restore splitter position
    SetGadgetState(#GADGET_LogSplitter, GadgetHeight(#GADGET_LogSplitter)-ErrorLogHeight_Hidden)
  EndIf
EndProcedure

Procedure ErrorLog_Hide()

	; [ZC-LogZone] the log is on a side (ZC_Zones.pb): just hide it there
	If giZCLogSide

		If giZCSideLogShown
			giZCSideLogShown = #False
			HideGadget(#ZC_LogUnit, #True)	; [ZC-LintView] #ZC_LogUnit (was #GADGET_ErrorLog)
			ResizeMainWindow()
		EndIf

		ProcedureReturn
	EndIf

  If ErrorLogVisible
    ErrorLogHeight_Hidden = GadgetHeight(#GADGET_LogSplitter) - GetGadgetState(#GADGET_LogSplitter)
    HideGadget(#GADGET_LogSplitter, 1)
    
    ; switch the SourceContainer with the dummy
    SetGadgetAttribute(#GADGET_LogSplitter, #PB_Splitter_FirstGadget, #GADGET_LogDummy)
    
    If ToolsPanelVisible
      ; switch the logsplitter with the source container, so the container is directly in the ToolsSplitter
      ; if there is no toolspanel, the sourcecontainer is already on the main window.
      ;
      If ToolsPanelSide = 0
        SetGadgetAttribute(#GADGET_ToolsSplitter, #PB_Splitter_FirstGadget, #GADGET_SourceContainer)
      Else
        SetGadgetAttribute(#GADGET_ToolsSplitter, #PB_Splitter_SecondGadget, #GADGET_SourceContainer)
      EndIf
    EndIf
    
    ErrorLogVisible = 0  ; must be before the resize!
    ResizeMainWindow()   ; resize main window and we are done.
  EndIf
EndProcedure

Procedure ErrorLog_SyncState(DoResize = #True) ; make sure the errorlog reflects the show/hide state of the current source
  Protected Show
  
  If *ActiveSource = *ProjectInfo Or *ActiveSource\ProjectFile
    Show = ProjectShowLog
  Else
    Show = *ActiveSource\ErrorLog
  EndIf
  
  If AlwaysHideLog = 0 And Show
    ErrorLog_Show()
    SetMenuItemState(#MENU, #MENU_ShowLog, #True)
  Else
    ErrorLog_Hide()
    SetMenuItemState(#MENU, #MENU_ShowLog, #False)
  EndIf
  UpdateErrorLogMenuState()
  
  If DoResize
    ResizeMainWindow()
  EndIf
EndProcedure

Procedure DisableMenuAndToolbarItem(MenuItemID, State)
  DisableMenuItem(#MENU, MenuItemID, State)
  If *MainToolbar
    DisableToolBarButton(#TOOLBAR, MenuItemID, State)
  EndIf
EndProcedure
