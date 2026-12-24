; --------------------------------------------------------------------------------------------
;  Copyright (c) Fantaisie Software. All rights reserved.
;  Dual licensed under the GPL and Fantaisie Software licenses.
;  See LICENSE and LICENSE-FANTAISIE in the project root for license information.
; --------------------------------------------------------------------------------------------
;  [ZC-Licence] MODIFIED FILE - changed by Zeb & Claude (unofficial dark-mode IDE fork, not by Fantaisie Software).
;  Based on fantaisie-software/purebasic, branch devel, commit d6bf109 of 2026-11-18 ([ZC-Merge] merged 2026-11-20, first based on edb9c0e of 2026-10-08). Last modified 2026-12-11 ([ZC-LogSame] the log panel's tabs the same background); 2026-12-10 ([ZC-ModernOpts] ZC_OptPage.pb included); 2026-12-10 ([ZC-ModernFind] ZC_FindPage.pb declared and included); 2026-12-10 ([ZC-CopyCmdLine] ZC_CopyCmdLine.pb included); 2026-12-09 ([ZC-ModernFlat] ZC_FlatCtl.pb included; [ZC-LintStale] two declares; [ZC-ModernTheme] ZC_Theme.pbi included; [ZC-ModernTabs] before TabBarGadget.pbi; [ZC-ModernStrips] + ZC_Strips.pb; [ZC-ModernStatus] + ZC_StatusBar.pb; [ZC-ModernMsg] + ZC_MsgBox.pb; [ZC-PrefSearch] + ZC_PrefSearch.pb; [ZC-ModernLight] the theme colours chosen after Dark mode; [ZC-Welcome] + ZC_Welcome.pb, shown at start-up); 2026-12-07 ([ZC-LintTest] ZC_LintTest.pb declared and included); 2026-12-05 ([ZC-Freeze] ZC_Freeze.pb included, the watchdog started / stopped, the main loop notes its step); 2026-12-04 ([ZC-LintPause] ZC_Rules_Changed() / ZC_Rules_PauseCheck() declared); 2026-12-03 ([ZC-FontPick] ZC_FontPick.pb included; [ZC-FastExit] Windows: the main window hidden, not destroyed, and the process ended with ExitProcess_() - closing ~5 s faster; a module-template scan still running is told to stop; [ZC-StopTime] each step of ShutdownIDE() and ZC_FreeAll() logged, the main window hidden before it is destroyed; [ZC-StartStopLog] start / window / closing / closed logged; [ZC-Toolchain] ZC_Toolchain.pb declared and included); before: 2026-12-01 ([ZC-MenuFontOwn] ZC_MenuFont_Apply() at start); before: 2026-11-29 ([ZC-Report] ZC_Report.pb included); 2026-11-28 ([ZC-BulbMargin] Declare ZC_Rules_SetupMargin() (was iZC_Rules_MarginWidth()); [ZC-QuickFix] ZC_QuickFix.pb included, its Declares, ZC_QF_Free() at shutdown); 2026-11-26 ([ZC-GUILink] Tools > GUI Builder; earlier: [ZC-LogTabs] ZC_LogTabs.pb, #ZC_LogTabs / #ZC_LogUnit / tab numbers; [ZC-Console] ZC_Console.pb included; 2026-11-23 [ZC-ShellMenu] ZC_ExpShellMenu.pb included; [ZC-ExpSearch] ZC_ExpSearch.pb included, freed at shutdown); 2026-11-22 ([ZC-VarFont] Variable panel font option; [ZC-LintView] Linter notes left of the log); 2026-11-22 ([ZC-LiveAssist] live check / parameter hints / change bars); 2026-11-11 ([ZC-ModTpl], [ZC-Versions]).
;  Every change is marked [ZC-...]; see CHANGES-DarkMode.txt. Changes released under the GPL v3.
; --------------------------------------------------------------------------------------------

EnableExplicit

XIncludeFile "PureBasicIncludes.pb" ; all the source files, see there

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

	ZC_ThemeColours(DarkMode::IsEnabled())	; [ZC-ModernLight] the modern look's dark or light colours, to match
	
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
			Define iNSApp.i, NSAppearanceAqua	; [ZC-Merge2] upstream #579
			iNSApp.i				= CocoaMessage(0, 0, "NSApplication sharedApplication")
			NSAppearanceAqua	= CocoaMessage(0, 0, "NSAppearance appearanceNamed:$", @"NSAppearanceNameAqua")
			CocoaMessage(0, iNSApp, "setAppearance:", NSAppearanceAqua)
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
				Define OffsetX, Version$, CopyRight$	; [ZC-Merge2] upstream #579
				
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
		Define FakePanelSize.GtkRequisition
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

ToolsPanelWidthsReady = #True ; the events dispatched before this point must not store a width

If ToolsPanelVisible
	FlushEvents()                          ; [ZC-PanelWidth] let a maximize finish resizing the splitter first
	
	ToolsPanel_ApplyWidth(ToolsPanelWidth) ; [ZC-PanelWidth]
	
	CompilerIf #PB_Compiler_Debugger
		Debug "[ZC-PanelWidth] Start-up wanted: " + Str(ToolsPanelWidth) + "  got: " + Str(GadgetWidth(#GADGET_ToolsPanel))
	CompilerEndIf
	
	ApplyToolWidth() ; width of the first tool, if it has one  [ZC-Merge2] upstream #548, after our [ZC-PanelWidth] setter
	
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
Define CommandLineProject$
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

Define *LastLoadedSource

; [ZC-SpeedStartup] while the last session's project and files are opened, the Procedure Browser and the
; Variable Viewer are not built for each tab in turn (each one was thrown away by the next): only once,
; for the tab that is shown at the end. Timings go to %TEMP%\ZC-Startup.txt with #IsDebugMode = #True.

giZCStartup		= #True
Define qZCStartLoad.q	= ElapsedMilliseconds()	; [ZC-Explicit] [ZC-Merge2] Define: upstream #579 turns EnableExplicit on here

ZC_DebugLog("Startup", "---- IDE start: opening the last session ----")

; Now load the default project (or LastOpen one) (only if there was not a project loaded from commandline)
; Always load the project first, so it does look better as all project files are also saved as opened file
;
If IsProject = 0
	
	; The last opened only if there is no default project!
	If AutoReload And LastOpenProjectFile$ And DefaultProjectFile$	= ""
		Define qZCStep.q	; [ZC-Explicit] 18/12/2026 was undeclared (EnableExplicit)
		qZCStep													= ElapsedMilliseconds()										; [ZC-SpeedStartup] [ZC-Explicit]
		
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

giZCStartup = #False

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
ZC_FreezeStart(#WINDOW_Main, GetPathPart(PreferencesFile$))	; [ZC-Freeze] added 05/12/2026 - the watchdog: E-PBIde-Freeze.txt if the IDE stops responding

FlushEvents()

CompilerIf #Demo
	Define DemoText$	; [ZC-Merge2] upstream #579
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

ZC_WelcomeStartup()	; [ZC-Welcome] the Welcome page, when the modern look is on and it is wanted at start-up

;- Main loop

ZC_DebugTime("Startup", "==== ready, total since opening the session", qZCStartLoad, 0)	; [ZC-SpeedStartup]

QuitIDE = gbZCLoadQuit	; [ZC-LoadStop] 19/12/2026 a close asked for while the project was loading at start is kept (was QuitIDE = 0)

Define iZCProfEvent.i, qZCProfT.q		; [ZC-ScrollProf] added 23/11/2026 - timing each event (see the end of the loop's first part)

Repeat
	ZC_FreezeStep(#ZC_St_Idle)				; [ZC-Freeze] added 05/12/2026 - waiting
	iZCProfEvent	= WaitWindowEvent()		; [ZC-ScrollProf] changed: was DispatchEvent(WaitWindowEvent()) - the wait itself isn't timed
	qZCProfT		= ElapsedMilliseconds()	; [ZC-ScrollProf]
	giZCProfEvent	= iZCProfEvent			; [ZC-ScrollProf] added 23/11/2026 - for the colouring log
	giZCFreezeEvent	= iZCProfEvent			; [ZC-Freeze] the event handled now: its gadget / menu / type
	giZCFreezeGadget	= 0
	giZCFreezeMenu	= 0
	giZCFreezeType	= 0
	Select iZCProfEvent
		Case #PB_Event_Gadget	: giZCFreezeGadget = EventGadget() : giZCFreezeType = EventType()
		Case #PB_Event_Menu		: giZCFreezeMenu = EventMenu()
	EndSelect
	ZC_FreezeStep(#ZC_St_Event)				; [ZC-Freeze]
	DispatchEvent(iZCProfEvent)				; [ZC-ScrollProf]

	ZC_FreezeStep(#ZC_St_LoopCallback)		; [ZC-Freeze]
	EventLoopCallback()
	ZC_DebugTime("Scroll", "event " + Str(iZCProfEvent) + "  gadget " + Str(EventGadget()) + "  timer " + Str(EventTimer()) + "  (handling it)", qZCProfT, 30)	; [ZC-ScrollProf] added - any event taking 30 ms or more
	giZCProfEvent	= 0						; [ZC-ScrollProf] added - waiting for an event again
	
	; On Linux x64 and Cocoa, opening the files from the RunOnce message filter causes the IDE to lock up
	; So check for new files in this list (a ListSize() is a really fast check, so this is ok)
	;
	CompilerIf #CompileLinux | #CompileMacCocoa
		
		If ListSize(OpenFilesCommandLine()) > 0
			
			ForEach OpenFilesCommandLine()
				Define FileName$	; [ZC-Merge2] upstream #579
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

CompilerIf #CompileWindows
	ExitProcess_(0)		; [ZC-FastExit] added 03/12/2026 - Windows throws the hidden main window away in one go (End destroyed it gadget by gadget: ~5 s)
CompilerEndIf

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
	FreeMap(gmp_ZCLoadSkipped())					; Common.pb: [ZC-LoadStop]
	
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
	ZC_FindPage_Free()								; ZC_FindPage.pb: [ZC-ModernFind] its lines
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
			gstZCModTplScan\bCancel = #True			; [ZC-FastExit] added 03/12/2026 - told to stop first: closing soon after the start
													; waited the full 3 s for the scan (ZC_StartStop.log)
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
	Protected *pPanelToolData.ToolsPanelEntry, stPanelTool.ToolsPanelInterface, stTool.ToolsPanelInterface	; [ZC-Explicit] 18/12/2026 were undeclared (EnableExplicit)
	;Protected *PanelToolData.ToolsPanelEntry, PanelTool.ToolsPanelInterface, Tool.ToolsPanelInterface	; [ZC-Merge2] upstream #579
	Protected Window
	
	ZC_StartStopLog("closing")		; [ZC-StartStopLog] added 03/12/2026
	gbZCShuttingDown = #True		; [ZC-CloseCrash] added 23/12/2026 - no more scope colouring from here (it ran after the files were freed, just before a crash)
	ZC_FreezeStep(#ZC_St_Shutdown)	; [ZC-Freeze] added 05/12/2026
	ZC_FreezeStop()					; [ZC-Freeze] the watchdog stops (closing can take a moment: not a freeze)
	
	CompilerIf #CompileWindows
		SendMessage_(WindowID(#WINDOW_Main), #WM_SETREDRAW, #False, 0)	; [ZC-ExitFreeze] added 20/12/2026 - closing handles no events, so nothing could repaint (the minimap showed white): the window keeps its picture until it is hidden below
	CompilerEndIf
	
	CompilerIf #ZC_VarPanel
		ZC_VarDebug_Shutdown()		; [ZC-VarShutdown] added 19/12/2026 - Variable panel stopped before the sources close
	CompilerEndIf
	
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
	ZC_StartStopLog("    : closing FileViewer")	; [ZC-CloseCrash] added 23/12/2026 - which step a crash on closing was in
	If IsWindow(#WINDOW_FileViewer)
		FileViewerWindowEvents(#PB_Event_CloseWindow)
	EndIf
	
	ZC_StartStopLog("    : closing Find")	; [ZC-CloseCrash] added 23/12/2026 - which step a crash on closing was in
	If IsWindow(#WINDOW_Find)
		FindWindowEvents(#PB_Event_CloseWindow)
	EndIf
	
	ZC_StartStopLog("    : closing StructureViewer")	; [ZC-CloseCrash] added 23/12/2026 - which step a crash on closing was in
	If IsWindow(#WINDOW_StructureViewer)
		StructureViewerWindowEvents(#PB_Event_CloseWindow)
	EndIf
	
	CompilerIf #ZC_FlowChart	; [ZC-Features]
		ZC_StartStopLog("    : closing FlowChart")	; [ZC-CloseCrash] added 23/12/2026
		ZC_FlowChartClose()		; [ZC-FlowChart] close the flow chart window (frees what it made)
	CompilerEndIf
	
	ZC_StartStopLog("    : closing Grep")	; [ZC-CloseCrash] added 23/12/2026 - which step a crash on closing was in
	If IsWindow(#WINDOW_Grep)
		GrepWindowEvents(#PB_Event_CloseWindow)
	EndIf
	
	ZC_StartStopLog("    : closing GrepOutput")	; [ZC-CloseCrash] added 23/12/2026 - which step a crash on closing was in
	If IsWindow(#WINDOW_GrepOutput)
		GrepOutputWindowEvents(#PB_Event_CloseWindow)
	EndIf
	
	ZC_StartStopLog("    : closing EditTools")	; [ZC-CloseCrash] added 23/12/2026 - which step a crash on closing was in
	If IsWindow(#WINDOW_EditTools)
		AddTools_EditWindowEvents(#PB_Event_CloseWindow)  ; close this one before the AddTools Window!
	EndIf
	
	ZC_StartStopLog("    : closing AddTools")	; [ZC-CloseCrash] added 23/12/2026 - which step a crash on closing was in
	If IsWindow(#WINDOW_AddTools)
		AddTools_WindowEvents(#PB_Event_CloseWindow)
	EndIf
	
	;
	;   If IsWindow(#WINDOW_CPUMonitor)
	;     CPUMonitorWindowEvents(#PB_Event_CloseWindow)
	;   EndIf
	
	ZC_StartStopLog("    : closing Template")	; [ZC-CloseCrash] added 23/12/2026 - which step a crash on closing was in
	If IsWindow(#WINDOW_Template)
		TemplateWindowEvents(#PB_Event_CloseWindow)
	EndIf
	
	ZC_StartStopLog("    : closing MacroError")	; [ZC-CloseCrash] added 23/12/2026 - which step a crash on closing was in
	If IsWindow(#WINDOW_MacroError)
		MacroErrorWindowEvents(#PB_Event_CloseWindow)
	EndIf
	
	ZC_StartStopLog("    : closing Warnings")	; [ZC-CloseCrash] added 23/12/2026 - which step a crash on closing was in
	If IsWindow(#WINDOW_Warnings)
		WarningWindowEvents(#PB_Event_CloseWindow)
	EndIf
	
	ZC_StartStopLog("    : closing Diff")	; [ZC-CloseCrash] added 23/12/2026 - which step a crash on closing was in
	If IsWindow(#WINDOW_Diff)
		DiffWindowEvents(#PB_Event_CloseWindow)
	EndIf
	
	ZC_StartStopLog("    : closing DiffDialog")	; [ZC-CloseCrash] added 23/12/2026 - which step a crash on closing was in
	If IsWindow(#WINDOW_DiffDialog)
		DiffDialogWindowEvents(#PB_Event_CloseWindow)
	EndIf
	
	ZC_StartStopLog("    : closing FileMonitor")	; [ZC-CloseCrash] added 23/12/2026 - which step a crash on closing was in
	If IsWindow(#WINDOW_FileMonitor)
		FileMonitorWindowEvents(#PB_Event_CloseWindow)
	EndIf
	ZC_StartStopLog("  - other windows closed")		; [ZC-StopTime] added 03/12/2026
	
	; OptionWindow is closed when the source is closed
	
	; call the destroy function for all ToolsPanel items that have one
	;
	ForEach UsedPanelTools()
		*pPanelToolData = UsedPanelTools()	; [ZC-Explicit] type moved to the declaration
		
		If *pPanelToolData\NeedDestroyFunction
			stPanelTool = UsedPanelTools()	; [ZC-Explicit] type moved to the declaration
			stPanelTool\DestroyFunction()
		EndIf
		
	Next UsedPanelTools()
	ZC_StartStopLog("  - tool panels destroyed")		; [ZC-StopTime] added 03/12/2026
	
	; Close any tools in external tool windows
	;
	ForEach AvailablePanelTools()
		
		If AvailablePanelTools()\IsSeparateWindow
			
			If AvailablePanelTools()\NeedDestroyFunction
				stTool = @AvailablePanelTools()	; [ZC-Explicit] type moved to the declaration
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
	
	RememberToolWidth() ; width of the displayed tool, saved by SavePreferences()
	
	; [ZC-Merge2] upstream #548: ToolsPanelWidth is not updated from the panel: each tool has its own width, and ToolsPanelWidth
	; stays the width given to the tools that have none ([ZC-PanelWidth] saved the real panel width here)
	
	; Close main window, macOS hide window (Fix IDE Crash)
	CompilerIf #CompileMac
		HideWindow(#WINDOW_Main, #True)
	CompilerElseIf #CompileWindows
		; [ZC-FastExit] added 03/12/2026 - Windows: hidden, not destroyed. Destroying it took ~5 s, nearly all of it Windows
		; deleting the Templates tree's items one by one (ZC_StartStop.log: 3.8 - 5.1 s, the same when the tree was first
		; moved out of the IDE's message handling - [ZC-StopTree], taken out again). Everything is still saved and freed
		; below; at the very end the process ends with ExitProcess_(), and Windows throws the window away in one go.
		HideWindow(#WINDOW_Main, #True)
	CompilerElse
		CloseWindow(#WINDOW_Main)
	CompilerEndIf
	ZC_StartStopLog("  - main window hidden / closed")		; [ZC-StopTime] added 03/12/2026 ([ZC-FastExit] Windows: hidden)
	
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
; IDE Options = PureBasic 6.50 (Windows - x64)
; CursorPosition = 833
; FirstLine = 816
; Folding = -------
; EnableXP
; DPIAware