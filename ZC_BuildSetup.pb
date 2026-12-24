; --------------------------------------------------------------------------------------------
;  [ZC-Licence] Copyright (c) 2026 Zeb (github.com/sZebuddi). Written by Zeb & Claude.
;  Part of an unofficial modified PureBasic IDE. Licensed under the GNU GPL v3 -
;  see LICENSE in the project root. Not made or supported by Fantaisie Software.
;  [ZC-Credit] Extra term (GPL v3 s.7b): keep the Zeb & Claude credit - see ZC-NOTICE.txt.
; --------------------------------------------------------------------------------------------
; [ZC-BuildApp] New file - not part of the official PureBasic source. Added by Zeb & Claude.
; Last updated:	2026-12-10 UK  (v37 - [ZC-BuildTicks] a changed feature tick box is logged, "Leaving out: ..." in amber at the start of a build (the log is a ListIcon now),
;				all features ticked when there is no prefs file); 2026-12-03 10:30 UK  (v36 - [ZC-Toolchain] the "Advanced C Options" tick box); 2026-11-26 UK  (v35 - [ZC-Credit] the Flow Chart tool zip gets ZC-NOTICE.txt (the extra GPL v3 credit term), its HOW-TO-BUILD note says so)
;				2026-11-25 08:15 UK  (v34 - [ZC-BSNew25] tick boxes for the extras added 24-25/11: code navigation, Extract Procedure,
;				Snippets, Replace in Files, spell check (ZC_Navigate / ZC_Extract / ZC_Snippets / ZC_ReplFiles / ZC_Spell = 0 when unticked;
;				the three that need code navigation are left out with it))
;				2026-11-24 14:15 UK  (v33 - [ZC-Console] "Console" tick box (ZC_Console=0 when unticked))
;				2026-11-23 23:59 UK  (v32 - [ZC-ShellMenu] "Windows right-click menu in the Explorer panel" tick box (ZC_ShellMenu=0 when unticked))
;				2026-11-22 14:50 UK  (v31 - [ZC-BuildSound] a sound when a build ends: rising chime = done, low falling tones =
;				stopped; "Play a sound when the build ends" tick box, remembered)
;				2026-11-22 13:55 UK  (v30 - [ZC-Lint] the "Rules checker" tick box is now "Linter", with its three levels)
;				2026-11-21 07:20 UK  (v29 - [ZC-BuildName] title: "E_PBIde  Builder  (c) B.S.D Innovative App's", build date, [DEBUG] when debugging, version)
;				2026-11-21 07:05 UK  (v28 - [ZC-BuildName] titles say "Build E-PBIde" instead of "Build the Dark PureBasic IDE")
;				2026-11-17 06:50 UK  (v27 - [ZC-BuildScroll] for screens smaller than 4K: the frames are in a scroll
;				area with a splitter between them and the log (ZC_BuildSetup.xml); the window opens at most 90% of the screen high)
;				2026-11-17 06:35 UK  (v26 - [ZC-ZipFrame] the zips and the names file in their own frame "After the build:
;				zips and packages" (ZC_BuildSetup.xml), so they stand out)
;				2026-11-17 06:15 UK  (v25 - [ZC-BSNew] tick boxes for the extras added 15-16/11: Fuzzy AutoComplete,
;				Linter (was Rules checker - [ZC-Lint]), colour swatches, multi-cursor, Command Palette, sticky procedure line, structure peek, Dialog XML
;				Preview, docked Flow Chart - all ticked to start with)
;				2026-11-15 17:45 UK  (v24 - [ZC-BuildLogMin] the log list at least 220 high (ZC_BuildSetup.xml): it could
;				be squeezed out of sight, so a build looked hung)
;				2026-11-15 11:30 UK  (v23 - [ZC-PBNames] "Then write PureBasic's names for the tools": the chosen compiler's
;				commands, constants, structures, interfaces + its API list into ZC_Tools\ZC_PBNames.txt (the source, for GitHub)
;				and <PureBasic>\ZC_Tools (next to the tools' exes))
;				2026-11-14 13:10 UK  (v22 - [ZC-FlowPkg] "Then zip the Flow Chart tool for users": its source files in their folders,
;				the built exe, LICENSE and a how-to-build note, in Build\FlowChartTool-v<N>-tool<N>-<date>.zip)  (v21 - [ZC-VerTitle] its version in the title)  (v20 - Free Check renamed Garbage Inspector) [ZC-GarbageInspector]
; CHANGES:	v20 [ZC-GarbageInspector] the 4th tool is ZC_Tools\ZC_GarbageInspectorTool.pb now (was ZC_FreeCheckTool.pb).
;			v19 [ZC-FreeCheck] bBuildTools() also builds ZC_Tools\ZC_FreeCheckTool.pb (Free Check).
;			v18 [ZC-DbgOnly] "The debugger on its own" (#ChkDbgOnly, bJobDbgOnly): when the IDE isn't ticked, the scripts get
;				DARKIDE_DEBUGGER_ONLY=1 and build / install only PBDebugger. SetBusy() now also greys #ChkFtModTpl and #ChkDebug.
;			v17 [ZC-Versions] "Debug build" (#ChkDebug, /CONSTANT ZC_DebugBuild=1: logs in, [DEBUG] in the title) and [ZC-ModTpl]
;				"Module templates in the Templates panel" (#ChkFtModTpl, ZC_ModTemplates=0)
;			v16 [ZC-Tools] "The standalone tools" (#ChkTools, bJobTools, bBuildTools()): ZC_Tools\*Tool.pb compiled into
;				<PureBasic>\ZC_Tools (Code Styler, Translate, Flow Chart for Tools > Configure Tools of any IDE).
;				Linux: SetupDarkIDE.sh now only runs when "The IDE and debugger" is ticked.
;			v15 [ZC-OptVar] stage 4: "Variable panel" (#ChkFtVar, ZC_VarPanel=0)
;			v14 [ZC-Features] stage 3: "Flow Chart" (#ChkFtFlow, ZC_FlowChart=0)
;			v13 [ZC-Features] stage 2: "File header ... and the save history" (#ChkFtHeader, ZC_FileHeader=0)
;			v12 [ZC-Features] "Extras built into the IDE" tick boxes (Translate, Code Styler, Web links): the unticked
;				ones go to the scripts as DARKIDE_FEATURES (/CONSTANT ZC_...=0), so they aren't compiled in
;			v11 [ZC-CompileStats] each compile's line count ("... lines processed") and time, and a total at the end
;			v10 [ZC-ReleasePkg] "Then make the release package" (#ChkPkg, bJobPkg, MakeReleasePackage.cmd,
;				the "MakePackage" pref and a progress stage); it makes the install zip itself, so the
;				install zip step is skipped when both are ticked
; Needs:		ZC_BuildSetup.xml in the same folder (IncludeBinary)
;				Compile with "Create threadsafe executable" on (Setup.cmd does it for you)
;
; The Build Setup app: builds the dark IDE + debugger, the DarkMode user library and (if wanted)
; the Rust search DLL, from one window, with the build output shown as it runs.
;  - It runs the existing scripts (BuildDarkIDE.cmd, DarkModeLib\BuildDarkModeLib.cmd,
;    ZCSearch\Build.cmd) in their "no questions" mode (DARKIDE_UNATTENDED=1), so the scripts
;    stay the one place where the build steps live and still work on their own.
;  - Rust is optional: the ready-made ZCSearch.dll is used unless "Rebuild" is picked, and
;    "Install Rust..." downloads the official installer (rustup.rs) only after asking.
;  - The settings are kept in ZC_BuildSetup.prefs in the source folder.
;  - Dark theme only if the DarkMode user library is already installed (this app is what
;    builds it, so on a new PC it isn't there yet).
;
; Start it with Setup.cmd (compiles it, then runs it), or from the IDE with
;   parameters:  "<purebasic-devel folder>" "<PureBasic folder>"   (both optional)
; --------------------------------------------------------------------------------------------
; [ZC-FlowPkg] a CallDebugger left here was taken out (it stopped Build Setup at the start when run with the debugger)
#ZC_BS_Amber	= $0096E6		; [ZC-BuildTicks] added - RGB(230, 150, 0), the "Leaving out" log line
#ZC_BS_Version$ = "38"		; [ZC-CloseCrash] 38 /LINENUMBERING with Debug build; [ZC-VerTitle] Build Setup's version (+ 1 each change), shown in its title [ZC-BuildName] 28, 29 [ZC-ShellMenu] 32 [ZC-Console] 33 [ZC-BSNew25] 34 [ZC-Credit] 35 [ZC-Toolchain] 36 [ZC-BuildTicks] 37
UseZipPacker()				; [ZC-FlowPkg] for the Flow Chart tool zip
XIncludeFile #PB_Compiler_FilePath + "PureBasicIDE" + #PS$ + "ZC_PBNames.pbi"	; [ZC-PBNames] asks the compiler for its names, writes ZC_PBNames.txt

EnableExplicit

CompilerIf #PB_Compiler_Thread = #False
	CompilerError "ZC_BuildSetup.pb: switch on 'Create threadsafe executable' (Compiler Options) - the build runs in a thread"
CompilerEndIf

; ----------------------------------------------------------------------
; Constants
; ----------------------------------------------------------------------

Runtime Enumeration
	#WinSetup
EndEnumeration

Runtime Enumeration
	#StrHome
	#BtnBrowse
	#TxtHome
	#ChkIDE
	#OptASM
	#OptC
	#ChkLib
	#OptDllUse
	#OptDllRebuild
	#OptDllNone
	#TxtRust
	#BtnRust
	#BtnBuild
	#BtnCopyLog
	#BtnClose
	#TxtState
	#LstLog
	#TxtTitle		; [ZC-BuildFonts] the title line and the three frames, for their bigger fonts
	#FrmHome		; (after #LstLog so the SetBusy() range #StrHome To #BtnBuild is unchanged)
	#FrmBuild
	#FrmDll
	#FrmCompiler	; [ZC-BuildCompiler] the compiler choice's own frame
	#PrgBuild		; [ZC-BuildProgress] the progress bar (after #LstLog too, so SetBusy() leaves it alone)
	#ChkZip			; [ZC-InstallZip] make an install zip afterwards (SetBusy() greys it out itself)
	#ChkPkg			; [ZC-ReleasePkg] make the release package afterwards (source + guide + binaries zips)
	#ChkTools		; [ZC-Tools] the standalone tools (Code Styler, Translate, Flow Chart) for the Tools menu of any IDE
	#ChkDbgOnly		; [ZC-DbgOnly] the debugger on its own (when the IDE is not ticked)
	#FrmFeatures	; [ZC-Features] "Extras built into the IDE" and its tick boxes (after the SetBusy() range too)
	#FrmPackage		; [ZC-ZipFrame] added - "After the build: zips and packages" (after the SetBusy() range too)
	#SplMain		; [ZC-BuildScroll] added - the splitter: the frames above, buttons / progress / log below
	#ScrFrames		; [ZC-BuildScroll] added - the scroll area holding the frames
	#CntLog			; [ZC-BuildScroll] added - the container of the buttons, progress bar and log
	#ChkFtTranslate
	#ChkFtStyler
	#ChkFtLinks
	#ChkFtHeader	; [ZC-Features] stage 2
	#ChkFtFlow		; [ZC-Features] stage 3
	#ChkFtVar		; [ZC-OptVar] stage 4
	#ChkFtModTpl	; [ZC-ModTpl] stage 5 - Module templates
	#ChkFtFuzzy	; [ZC-BSNew] added 17/11/2026 - ZC_Fuzzy
	#ChkFtRules	; [ZC-BSNew] added 17/11/2026 - ZC_Rules
	#ChkFtSwatch	; [ZC-BSNew] added 17/11/2026 - ZC_Swatches
	#ChkFtMultiCur	; [ZC-BSNew] added 17/11/2026 - ZC_MultiCursor
	#ChkFtPalette	; [ZC-BSNew] added 17/11/2026 - ZC_Palette
	#ChkFtSticky	; [ZC-BSNew] added 17/11/2026 - ZC_Sticky
	#ChkFtPeek	; [ZC-BSNew] added 17/11/2026 - ZC_StructPeek
	#ChkFtXmlPrev	; [ZC-BSNew] added 17/11/2026 - ZC_XmlPreview
	#ChkFtToolchain	; [ZC-Toolchain] added v36 03/12/2026 - ZC_Toolchain (Compiler > Advanced C Options)
	#ChkFtFlowDock	; [ZC-BSNew] added 17/11/2026 - ZC_FlowDock
	#ChkFtShellMenu	; [ZC-ShellMenu] added 23/11/2026 - ZC_ShellMenu
	#ChkFtConsole	; [ZC-Console] added 24/11/2026 - ZC_Console
	#ChkFtNav	; [ZC-BSNew25] added 25/11/2026 - ZC_Navigate
	#ChkFtExtract	; [ZC-BSNew25] added 25/11/2026 - ZC_Extract
	#ChkFtSnip	; [ZC-BSNew25] added 25/11/2026 - ZC_Snippets
	#ChkFtRepl	; [ZC-BSNew25] added 25/11/2026 - ZC_ReplFiles
	#ChkFtSpell	; [ZC-BSNew25] added 25/11/2026 - ZC_Spell
	#ChkDebug		; [ZC-Versions] debug build (ZC_DebugBuild=1)
	#ChkSound		; [ZC-BuildSound] play a sound when a build ends
	#ChkFlowPkg		; [ZC-FlowPkg] zip the Flow Chart tool for users (source + exe), after the SetBusy() range too
	#ChkPBNames		; [ZC-PBNames] write ZC_PBNames.txt (PureBasic's names, for the tools)
EndEnumeration

Enumeration #PB_Event_FirstCustomValue
	#Event_Log						; new log lines are waiting in liLogQueue()
	#Event_JobDone					; the build / Rust install thread has finished (EventData() = #True if it worked)
EndEnumeration

#Job_Build			= 1
#Job_InstallRust	= 2
#RustInstallerUrl$	= "https://win.rustup.rs/x86_64"	; the official rustup-init.exe for Windows x64
#PrefsName$			= "ZC_BuildSetup.prefs"
#TimerProgress		= 1			; [ZC-BuildProgress] the window timer that moves the bar on (4 times a second)
#ProgressMax		= 1000		; [ZC-BuildProgress] the bar's top value, tenths of a percent (the XML says the same)

; [ZC-BuildFonts] fonts: title 14, headings 12, text 10 - easier to read than the 8/9 pt default
CompilerSelect #PB_Compiler_OS
	CompilerCase #PB_OS_Windows
		#UiFont$	= "Segoe UI"
		#LogFont$	= "Consolas"
	CompilerCase #PB_OS_MacOS
		#UiFont$	= "Helvetica Neue"
		#LogFont$	= "Menlo"
	CompilerDefault
		#UiFont$	= "Sans"
		#LogFont$	= "Monospace"
CompilerEndSelect

#TitleSize		= 14
#HeadSize		= 12
#TextSize		= 10

; ----------------------------------------------------------------------
; Globals
; ----------------------------------------------------------------------

Global sSrcDir.s						; the purebasic-devel folder (ends with a separator)
Global sPrefsFile.s
Global iXml.i, iDlg.i, iLogFont.i
Global iTitleFont.i, iHeadFont.i, iTextFont.i, iNoteFont.i	; [ZC-BuildFonts] title, frame headings, normal text, status lines (italic)
Global iLogMutex.i						; guards liLogQueue()
Global NewList liLogQueue.s()			; lines from the thread, waiting to be shown
Global iJobThread.i, iJob.i				; the running job (0 = none)
Global bRustFound.b
Global sJobHome.s, sJobBackend.s		; what the build thread should do (set before it starts)
Global bJobIDE.b, bJobLib.b, iJobDll.i	; iJobDll: 0 = use, 1 = rebuild, 2 = leave out
Global bJobZip.b						; [ZC-InstallZip] make the install zip at the end
Global bJobPkg.b						; [ZC-ReleasePkg] make the release package at the end (it makes the install zip itself)
Global bJobFlowPkg.b					; [ZC-FlowPkg] zip the Flow Chart tool for users at the end
Global bJobPBNames.b					; [ZC-PBNames] write ZC_PBNames.txt at the end
Global bJobTools.b						; [ZC-Tools] build the standalone tools into <PureBasic>\ZC_Tools
Global giSoundDone.i, giSoundStopped.i		; [ZC-BuildSound] the two sounds (0 = none: InitSound() failed)
Global *gWavDone, *gWavStopped				; [ZC-BuildSound] their WAV data in memory (freed at the end)
Global bJobDbgOnly.b						; [ZC-DbgOnly] build only the debugger (BuildDarkIDE.cmd / SetupDarkIDE.sh with DARKIDE_DEBUGGER_ONLY=1)
Global sJobFeatures.s					; [ZC-Features] the compiler switches for the extras left out, e.g. "/CONSTANT ZC_Translate=0"

; [ZC-CompileStats] read from the compiler's own output as it goes past (set by the build thread, read in AddLog)
Global sStatStep.s						; the step running, from its "==== ..." heading
Global iStatStartMs.i					; when the compile running now started (0 = none running)
Global iStatLines.i						; its "... lines processed" count so far
Global iStatTotalLines.i, iStatTotalMs.i, iStatCompiles.i	; all the compiles of this job
Global iStatJobMs.i						; when the job started

; [ZC-BuildProgress] one step of a job, for the progress bar
Structure ZC_Stage
	sKey.s			; the name its time is kept under in the prefs, e.g. IDE_C
	sMarker.s		; the start of the log line that says this step has begun
	iSecs.i			; how long it took last time (a rough guess until it has been timed once)
	iFrom.i			; its share of the bar, 0 - #ProgressMax
	iTo.i
	iStartMs.i		; when it began (ElapsedMilliseconds)
	iTookMs.i		; how long it took this time (0 = not timed)
EndStructure

Global Dim aStage.ZC_Stage(0)							; [ZC-BuildProgress] the steps of the running job
Global iStageCount.i, iStageNow.i = -1					; how many steps, and the one running now (-1 = none yet)
Global fProgress.f, bProgressOn.b						; where the bar is, and whether it is moving
Global NewMap miStageSecs.i()							; seconds each step took last time ([Times] in the prefs)

; ----------------------------------------------------------------------
; Small helpers
; ----------------------------------------------------------------------

Procedure.s sQuote(sText.s)
	ProcedureReturn #DQUOTE$ + sText + #DQUOTE$
EndProcedure

Procedure.s sWithSep(sPath.s)
	If sPath <> "" And Right(sPath, 1) <> "\" And Right(sPath, 1) <> "/" : sPath = sPath + #PS$ : EndIf
	ProcedureReturn sPath
EndProcedure

; [ZC-CompileStats] 12345 -> "12,345"
Procedure.s sThousands(iValue.i)
	Protected sDigits.s = Str(iValue), sOut.s, iLen.i = Len(sDigits), iPos.i

	For iPos = 1 To iLen
		sOut + Mid(sDigits, iPos, 1)

		If (iLen - iPos) % 3 = 0 And iPos < iLen
			sOut + ","
		EndIf

	Next

	ProcedureReturn sOut
EndProcedure

; [ZC-CompileStats] 38200 -> "38.2 s", 95000 -> "1 min 35 s"
Procedure.s sDuration(iMs.i)
	If iMs < 60000
		ProcedureReturn StrF(iMs / 1000.0, 1) + " s"
	EndIf

	ProcedureReturn Str(iMs / 60000) + " min " + Str((iMs % 60000) / 1000) + " s"
EndProcedure

; [ZC-CompileStats] the line for a compile that has just ended ("" when none was running)
Procedure.s sStatFinish()
	Protected iMs.i, sLine.s

	If iStatStartMs = 0
		ProcedureReturn ""
	EndIf

	iMs				= ElapsedMilliseconds() - iStatStartMs
	iStatStartMs	= 0
	iStatCompiles	+ 1
	iStatTotalLines	+ iStatLines
	iStatTotalMs	+ iMs
	sLine			= "    >> " + sStatStep + ": "

	If iStatLines > 0
		sLine + sThousands(iStatLines) + " lines compiled in " + sDuration(iMs)
	Else
		sLine + "compiled in " + sDuration(iMs)
	EndIf

	ProcedureReturn sLine
EndProcedure

; [ZC-CompileStats] looks at each log line: the compiler's banner ("PureBasic 6.21 (Windows - x64)") starts a compile,
; "104233 lines processed." gives its size (the last count wins - it counts up as it goes), and its closing line
; "- Feel the ..PuReBaSIC.. Power -" ends it. The small build tools count too ([ZC-NoQuiet] their /QUIET is gone).
; Returns a line to add after this one, or "".
Procedure.s sStatLine(sLine.s)
	Protected sTrim.s = Trim(sLine), iPos.i, iEnd.i, sExtra.s

	If iStatJobMs = 0						; not in a build job
		ProcedureReturn ""
	EndIf

	If Left(sTrim, 5) = "==== "
		sStatStep = Trim(Trim(sTrim, "="))	; "Building the IDE"

	; [ZC-CompileStats] the banner, but not the "... - (c) 2026 Fantaisie Software" line of the /VERSION check (no compile follows it)
	ElseIf Left(sTrim, 10) = "PureBasic " And FindString(sTrim, "(c)") = 0 And (FindString(sTrim, "(Windows") Or FindString(sTrim, "(Linux") Or FindString(sTrim, "(MacOS"))
		sExtra			= sStatFinish()		; one still open (its end line never came)
		iStatStartMs	= ElapsedMilliseconds()
		iStatLines		= 0

	ElseIf iStatStartMs And FindString(sTrim, "lines processed")
		iEnd = FindString(sTrim, "lines processed") - 1

		While iEnd > 0 And Mid(sTrim, iEnd, 1) = " "
			iEnd - 1
		Wend

		iPos = iEnd

		While iPos > 0 And FindString("0123456789", Mid(sTrim, iPos, 1))
			iPos - 1
		Wend

		If iEnd > iPos
			iStatLines = Val(Mid(sTrim, iPos + 1, iEnd - iPos))
		EndIf

	ElseIf iStatStartMs And FindString(sTrim, "Feel the")
		sExtra = sStatFinish()
	EndIf

	ProcedureReturn sExtra
EndProcedure

; one line for the log - safe to call from the thread (the window adds it later)
Procedure AddLog(sLine.s)
	Protected sExtra.s = sStatLine(sLine)	; [ZC-CompileStats]

	LockMutex(iLogMutex)
	AddElement(liLogQueue())
	liLogQueue() = sLine

	If sExtra <> ""							; [ZC-CompileStats] the compile's lines and time, under its last line
		AddElement(liLogQueue())
		liLogQueue() = sExtra
	EndIf

	UnlockMutex(iLogMutex)
	PostEvent(#Event_Log)
EndProcedure

Declare ProgressLine(sLine.s)	; [ZC-BuildProgress] further down, with the other progress bar parts

; [ZC-BuildTicks] added - the log's last line in view, its column as wide as the longest line
Procedure LogToEnd()
	Protected iCount.i = CountGadgetItems(#LstLog)

	If iCount > 0

		CompilerIf #PB_Compiler_OS = #PB_OS_Windows
			SendMessage_(GadgetID(#LstLog), #LVM_SETCOLUMNWIDTH, 0, #LVSCW_AUTOSIZE)
			SendMessage_(GadgetID(#LstLog), #LVM_ENSUREVISIBLE, iCount - 1, #False)
		CompilerElse
			SetGadgetState(#LstLog, iCount - 1)
		CompilerEndIf

	EndIf

EndProcedure

; the waiting lines into the list (main thread only)
Procedure ShowLogLines()

	LockMutex(iLogMutex)

	ForEach liLogQueue()
		AddGadgetItem(#LstLog, -1, liLogQueue())
		ProgressLine(liLogQueue())	; [ZC-BuildProgress] a step's heading moves the bar on
	Next

	ClearList(liLogQueue())
	UnlockMutex(iLogMutex)
	LogToEnd()	; keep the last line in view  [ZC-BuildTicks] was SetGadgetState()
EndProcedure

; ----------------------------------------------------------------------
; [ZC-BuildPty] Pseudo console (Windows 10 1809 and later)
; The PureBasic compiler only writes its progress lines ("Loading external libraries...",
; "Including source...", "... lines processed") when it is on a real console. Down a plain pipe
; (RunProgram) it only writes errors, so the log looked as if /QUIET was on. A pseudo console
; makes it think it is on a screen: its output then comes to us with the screen's control codes,
; which PtyReader() strips. On older Windows / Linux / macOS bRunStep() uses RunProgram as before.
; ----------------------------------------------------------------------

CompilerIf #PB_Compiler_OS = #PB_OS_Windows

	Prototype.l ProtoCreatePseudoConsole(lSize.l, hInput.i, hOutput.i, lFlags.l, *phPC)
	Prototype ProtoClosePseudoConsole(hPC.i)
	Prototype.l ProtoInitAttrList(*AttrList, lCount.l, lFlags.l, *iSize)
	Prototype.l ProtoUpdateAttr(*AttrList, lFlags.l, iAttribute.i, iValue.i, iSize.i, *Prev, *RetSize)
	Prototype ProtoDeleteAttrList(*AttrList)

	Structure ZC_StartupInfoEx
		si.STARTUPINFO
		iAttributeList.i
	EndStructure

	#PtyNotStarted						= -999999	; iRunPty(): no pseudo console here, use RunProgram
	#PtyCols							= 300		; wide, so long lines are not wrapped
	#PtyRows							= 50
	#ProcThreadAttributePseudoConsole	= $00020016
	#ExtendedStartupInfoPresent			= $00080000

	Global iKernel32.i, bPtyChecked.b, bPtyOK.b
	Global ZC_CreatePseudoConsole.ProtoCreatePseudoConsole
	Global ZC_ClosePseudoConsole.ProtoClosePseudoConsole
	Global ZC_InitAttrList.ProtoInitAttrList
	Global ZC_UpdateAttr.ProtoUpdateAttr
	Global ZC_DeleteAttrList.ProtoDeleteAttrList
	Global hPtyOut.i										; the end of the pipe PtyReader() reads

	; looks the functions up once (they are not in Windows before 10 1809)
	Procedure.b bPtyAvailable()	; [ZC-RetType] .b - a yes/no answer, to match the b prefix (was .i)

		If bPtyChecked = #False
			bPtyChecked	= #True
			iKernel32	= OpenLibrary(#PB_Any, "kernel32.dll")

			If iKernel32
				ZC_CreatePseudoConsole	= GetFunction(iKernel32, "CreatePseudoConsole")
				ZC_ClosePseudoConsole	= GetFunction(iKernel32, "ClosePseudoConsole")
				ZC_InitAttrList			= GetFunction(iKernel32, "InitializeProcThreadAttributeList")
				ZC_UpdateAttr			= GetFunction(iKernel32, "UpdateProcThreadAttribute")
				ZC_DeleteAttrList		= GetFunction(iKernel32, "DeleteProcThreadAttributeList")
				bPtyOK = Bool(ZC_CreatePseudoConsole And ZC_ClosePseudoConsole And ZC_InitAttrList And ZC_UpdateAttr And ZC_DeleteAttrList)
			EndIf

		EndIf

		ProcedureReturn bPtyOK
	EndProcedure

	; one finished line to the log (UTF-8, trailing spaces off)
	Procedure PtyFlush(*Line, iLen.i)
		AddLog(RTrim(PeekS(*Line, iLen, #PB_UTF8 | #PB_ByteLength)))
	EndProcedure

	; thread: reads the pseudo console's output until it is closed, strips the control codes
	; (ESC [ ... cursor / colour codes, ESC ] ... window title) and sends whole lines to the log.
	; A carriage return on its own (a progress line written over itself) keeps only the newest text.
	Procedure PtyReader(*Unused)
		Protected *Buf = AllocateMemory(4096), *Line = AllocateMemory(65536)
		Protected lRead.l, iLen.i, i.i, bByte.a, iState.i, bCR.b

		If *Buf = 0 Or *Line = 0
			If *Buf : FreeMemory(*Buf) : EndIf
			If *Line : FreeMemory(*Line) : EndIf
			ProcedureReturn
		EndIf

		While ReadFile_(hPtyOut, *Buf, 4096, @lRead, 0) And lRead > 0

			For i = 0 To lRead - 1
				bByte = PeekA(*Buf + i)

				Select iState

					Case 0									; normal text

						Select bByte
							Case 27								; ESC: a control code starts
								iState = 1
							Case 13								; CR: the next text writes over this line
								bCR = #True
							Case 10								; LF: the line is done
								PtyFlush(*Line, iLen)
								iLen	= 0
								bCR		= #False
							Case 8								; backspace
								If iLen > 0 : iLen - 1 : EndIf
							Default

								If bByte >= 32 Or bByte = 9

									If bCR : iLen = 0 : bCR = #False : EndIf
									If iLen < 65535 : PokeA(*Line + iLen, bByte) : iLen + 1 : EndIf

								EndIf

						EndSelect

					Case 1									; after ESC

						Select bByte
							Case '['	: iState = 2
							Case ']'	: iState = 3
							Default		: iState = 0
						EndSelect

					Case 2									; ESC [ ... ends with a byte from @ to ~

						If bByte >= $40 And bByte <= $7E
							iState = 0

							; cursor moved to another row: the line so far is finished
							If (bByte = 'H' Or bByte = 'f') And iLen > 0
								PtyFlush(*Line, iLen)
								iLen	= 0
								bCR		= #False
							EndIf

						EndIf

					Case 3									; ESC ] ... ends with BEL or ESC \

						If bByte = 7
							iState = 0
						ElseIf bByte = 27
							iState = 4
						EndIf

					Case 4									; the \ after ESC
						iState = 0

				EndSelect

			Next

		Wend

		If iLen > 0 : PtyFlush(*Line, iLen) : EndIf
		FreeMemory(*Buf)
		FreeMemory(*Line)
	EndProcedure

	; runs a command line in a hidden pseudo console, its output into the log.
	; Returns the exit code, or #PtyNotStarted if it could not be done this way.
	Procedure.i iRunPty(sCmdLine.s, sDir.s)
		Protected hInRead.i, hInWrite.i, hOutRead.i, hOutWrite.i, hPC.i, iSize.i, *AttrList, *Cmd
		Protected siEx.ZC_StartupInfoEx, piProc.PROCESS_INFORMATION, lExit.l, iReader.i, *Dir
		Protected iResult.i = #PtyNotStarted

		If bPtyAvailable() = #False : ProcedureReturn #PtyNotStarted : EndIf
		If CreatePipe_(@hInRead, @hInWrite, 0, 0) = 0 : ProcedureReturn #PtyNotStarted : EndIf

		If CreatePipe_(@hOutRead, @hOutWrite, 0, 0) = 0
			CloseHandle_(hInRead) : CloseHandle_(hInWrite)
			ProcedureReturn #PtyNotStarted
		EndIf

		If ZC_CreatePseudoConsole(#PtyCols | (#PtyRows << 16), hInRead, hOutWrite, 0, @hPC) = 0	; S_OK
			ZC_InitAttrList(0, 1, 0, @iSize)							; asks how big the list must be
			*AttrList	= AllocateMemory(iSize)
			*Cmd		= AllocateMemory(StringByteLength(sCmdLine) + SizeOf(Character))	; CreateProcess may write into it

			If *AttrList And *Cmd And ZC_InitAttrList(*AttrList, 1, 0, @iSize)

				If ZC_UpdateAttr(*AttrList, 0, #ProcThreadAttributePseudoConsole, hPC, SizeOf(Integer), 0, 0)
					PokeS(*Cmd, sCmdLine)
					siEx\si\cb		= SizeOf(ZC_StartupInfoEx)
					siEx\si\dwFlags	= #STARTF_USESTDHANDLES			; no handles: it must use the pseudo console
					siEx\iAttributeList	= *AttrList
					If sDir <> "" : *Dir = @sDir : EndIf

					If CreateProcess_(0, *Cmd, 0, 0, #False, #ExtendedStartupInfoPresent, 0, *Dir, @siEx, @piProc)
						CloseHandle_(hInRead)  : hInRead = 0			; the pseudo console has its own copies
						CloseHandle_(hOutWrite) : hOutWrite = 0
						hPtyOut	= hOutRead
						iReader	= CreateThread(@PtyReader(), 0)

						WaitForSingleObject_(piProc\hProcess, #INFINITE)
						GetExitCodeProcess_(piProc\hProcess, @lExit)
						CloseHandle_(piProc\hThread)
						CloseHandle_(piProc\hProcess)

						ZC_ClosePseudoConsole(hPC) : hPC = 0			; the reader gets the rest, then the pipe ends

						If iReader And WaitThread(iReader, 5000) = 0	; still stuck after 5 s: close its pipe
							CloseHandle_(hOutRead) : hOutRead = 0
							WaitThread(iReader, 2000)
						EndIf

						iResult = lExit
					EndIf

				EndIf

				ZC_DeleteAttrList(*AttrList)
			EndIf

			If *AttrList	: FreeMemory(*AttrList)	: EndIf
			If *Cmd			: FreeMemory(*Cmd)		: EndIf
			If hPC			: ZC_ClosePseudoConsole(hPC) : EndIf
		EndIf

		If hInRead		: CloseHandle_(hInRead)		: EndIf
		If hInWrite		: CloseHandle_(hInWrite)	: EndIf
		If hOutRead		: CloseHandle_(hOutRead)	: EndIf
		If hOutWrite	: CloseHandle_(hOutWrite)	: EndIf
		hPtyOut = 0
		ProcedureReturn iResult
	EndProcedure

CompilerEndIf

; runs a program, sends every line it writes to the log, and returns #True if it ended with 0
Procedure.b bRunStep(sTitle.s, sExe.s, sArgs.s, sDir.s)	; [ZC-RetType] .b - a yes/no answer, to match the b prefix (was .i)
	Protected iProg.i, iExit.i = -1, sLine.s

	AddLog("")
	AddLog("==== " + sTitle + " ====")

	CompilerIf #PB_Compiler_OS = #PB_OS_Windows				; [ZC-BuildPty] in a pseudo console first, so the compiler shows its progress
		iExit = iRunPty(sQuote(sExe) + " " + sArgs, sDir)

		If iExit <> #PtyNotStarted
			If iExit <> 0 : AddLog("****  " + sTitle + " stopped (exit code " + Str(iExit) + ")") : EndIf
			ProcedureReturn Bool(iExit = 0)
		EndIf

		iExit = -1												; not possible here (Windows before 10 1809): a plain pipe as before
	CompilerEndIf

	iProg = RunProgram(sExe, sArgs, sDir, #PB_Program_Open | #PB_Program_Read | #PB_Program_Error | #PB_Program_Hide)

	If iProg = 0
		AddLog("****  Could not start: " + sExe)
		ProcedureReturn #False
	EndIf

	While ProgramRunning(iProg)

		If AvailableProgramOutput(iProg)
			AddLog(ReadProgramString(iProg, #PB_Ascii))
		Else
			sLine = ReadProgramError(iProg, #PB_Ascii)

			If sLine <> ""
				AddLog(sLine)
			Else
				Delay(15)
			EndIf

		EndIf

	Wend

	While AvailableProgramOutput(iProg)					; whatever is still waiting
		AddLog(ReadProgramString(iProg, #PB_Ascii))
	Wend

	Repeat
		sLine = ReadProgramError(iProg, #PB_Ascii)
		If sLine <> "" : AddLog(sLine) : EndIf
	Until sLine = ""

	iExit = ProgramExitCode(iProg)
	CloseProgram(iProg)

	If iExit <> 0 : AddLog("****  " + sTitle + " stopped (exit code " + Str(iExit) + ")") : EndIf
	ProcedureReturn Bool(iExit = 0)
EndProcedure

; a .cmd script, run by cmd.exe with its arguments (cmd needs the whole line in quotes)
Procedure.b bRunScript(sTitle.s, sScript.s, sArgs.s)	; [ZC-RetType] .b - a yes/no answer, to match the b prefix (was .i)
	CompilerIf #PB_Compiler_OS = #PB_OS_Windows
		ProcedureReturn bRunStep(sTitle, "cmd.exe", "/c " + #DQUOTE$ + sQuote(sScript) + " " + sArgs + #DQUOTE$, GetPathPart(sScript))
	CompilerElse
		ProcedureReturn bRunStep(sTitle, "/bin/bash", sQuote(sScript) + " " + sArgs, GetPathPart(sScript))	; [ZC-BuildLinux] was /bin/sh (BuildEnv.sh needs bash)
	CompilerEndIf
EndProcedure

; ----------------------------------------------------------------------
; Checks
; ----------------------------------------------------------------------

Procedure.s sCompilerName(bCBackend.b)
	CompilerIf #PB_Compiler_OS = #PB_OS_Windows
		If bCBackend : ProcedureReturn "pbcompilerc.exe" : EndIf
		ProcedureReturn "pbcompiler.exe"
	CompilerElse
		If bCBackend : ProcedureReturn "pbcompilerc" : EndIf
		ProcedureReturn "pbcompiler"
	CompilerEndIf
EndProcedure

; [ZC-BuildLinux] the compilers folder: "Compilers" on Windows, "compilers" on Linux / macOS (names are case sensitive there)
Procedure.s sCompilersDir(sHome.s)
	CompilerIf #PB_Compiler_OS = #PB_OS_Windows
		ProcedureReturn sWithSep(sHome) + "Compilers" + #PS$
	CompilerElse
		ProcedureReturn sWithSep(sHome) + "compilers" + #PS$
	CompilerEndIf
EndProcedure

; [ZC-LinuxDeps] the PureBasic folder: if the "compilers" folder inside it was picked (an easy slip on
; Linux, where the IDE itself lives in there), the folder above it. No closing separator.
Procedure.s sHomeFolder(sHome.s)
	sHome = Trim(sHome)

	If Len(sHome) > 3 And (Right(sHome, 1) = "\" Or Right(sHome, 1) = "/")
		sHome = Left(sHome, Len(sHome) - 1)
	EndIf

	If LCase(GetFilePart(sHome)) = "compilers"
		sHome = GetPathPart(sHome)
		If Len(sHome) > 3 : sHome = Left(sHome, Len(sHome) - 1) : EndIf
	EndIf

	ProcedureReturn sHome
EndProcedure

; the compiler's version line, "" if there is no compiler in that folder
Procedure.s sCompilerVersion(sHome.s)
	Protected iProg.i, sVersion.s, sExe.s = sCompilersDir(sHome) + sCompilerName(#False)	; [ZC-BuildLinux] was + "Compilers" + #PS$
	Protected sSwitch.s = "/VERSION"

	CompilerIf #PB_Compiler_OS <> #PB_OS_Windows
		sSwitch = "--version"											; [ZC-BuildLinux] Linux / macOS switches start with -
	CompilerEndIf

	If sHome = "" Or FileSize(sExe) < 0 : ProcedureReturn "" : EndIf
	iProg = RunProgram(sExe, sSwitch, "", #PB_Program_Open | #PB_Program_Read | #PB_Program_Hide)	; [ZC-BuildLinux] was "/VERSION"

	If iProg
		While ProgramRunning(iProg) Or AvailableProgramOutput(iProg)

			If AvailableProgramOutput(iProg)
				sVersion = Trim(ReadProgramString(iProg, #PB_Ascii))
				If sVersion <> "" : Break : EndIf
			Else
				Delay(10)
			EndIf

		Wend

		CloseProgram(iProg)
	EndIf

	If sVersion = "" : sVersion = "PureBasic (version not known)" : EndIf
	ProcedureReturn sVersion
EndProcedure

Procedure.b bHasCBackend(sHome.s)	; [ZC-RetType] .b - a yes/no answer, to match the b prefix (was .i)
	ProcedureReturn Bool(FileSize(sCompilersDir(sHome) + sCompilerName(#True)) >= 0)	; [ZC-BuildLinux] was sWithSep(sHome) + "Compilers" + #PS$
EndProcedure

; checks the folder that was typed / picked and says what is there
Procedure CheckHome()
	Protected sHome.s = sHomeFolder(GetGadgetText(#StrHome)), sVersion.s, sText.s	; [ZC-LinuxDeps] was Trim(GetGadgetText(#StrHome))

	sVersion = sCompilerVersion(sHome)

	If sHome = ""
		sText = "Type or pick the PureBasic folder."
	ElseIf sVersion = ""
		sText = "No PureBasic compiler there (" + sCompilersDir(sHome) + sCompilerName(#False) + " is missing)."	; [ZC-BuildLinux]
	Else
		sText = "Found: " + sVersion

		If bHasCBackend(sHome)
			sText = sText + "  -  C backend: yes"
		Else
			CompilerIf #PB_Compiler_OS = #PB_OS_Windows
				sText = sText + "  -  C backend: NOT found (needed for the C option and the DarkMode library)"
			CompilerElse
				sText = sText + "  -  C backend: NOT found (needed for the C option)"	; [ZC-BuildLinux] no DarkMode library here
			CompilerEndIf
		EndIf

	EndIf

	SetGadgetText(#TxtHome, sText)
EndProcedure

; is Rust (rustup) there? Also finds a fresh install that isn't on the PATH yet
Procedure CheckRust()
	CompilerIf #PB_Compiler_OS = #PB_OS_Windows
		Protected iProg.i, sCargo.s = GetEnvironmentVariable("CARGO_HOME")

		bRustFound = #False
		If sCargo <> "" And FileSize(sWithSep(sCargo) + "bin\rustup.exe") >= 0 : bRustFound = #True : EndIf
		If FileSize(GetEnvironmentVariable("USERPROFILE") + "\.cargo\bin\rustup.exe") >= 0 : bRustFound = #True : EndIf

		If bRustFound = #False
			iProg = RunProgram("where.exe", "rustup", "", #PB_Program_Open | #PB_Program_Read | #PB_Program_Hide)

			If iProg
				WaitProgram(iProg, 3000)
				If ProgramRunning(iProg) = 0 And ProgramExitCode(iProg) = 0 : bRustFound = #True : EndIf
				CloseProgram(iProg)
			EndIf

		EndIf

		If bRustFound
			SetGadgetText(#TxtRust, "Rust: installed - the DLL can be rebuilt.")
			SetGadgetText(#BtnRust, "Reinstall...")
		Else
			SetGadgetText(#TxtRust, "Rust: not installed - only needed for 'Rebuild'. Install it with the button (about 300 MB, a few minutes).")
			SetGadgetText(#BtnRust, "Install Rust...")
		EndIf

	CompilerEndIf
EndProcedure

; ----------------------------------------------------------------------
; Settings
; ----------------------------------------------------------------------

Procedure LoadSettings(sHomeParam.s)
	Protected sHome.s, iFile.i

	If OpenPreferences(sPrefsFile)
		sHome = ReadPreferenceString("Home", "")
		SetGadgetState(#ChkIDE,	ReadPreferenceInteger("BuildIDE", #True))
		SetGadgetState(#ChkLib,	ReadPreferenceInteger("BuildLib", #True))
		SetGadgetState(#ChkZip,	ReadPreferenceInteger("MakeZip", #False))	; [ZC-InstallZip]
		SetGadgetState(#ChkPkg,	ReadPreferenceInteger("MakePackage", #False))	; [ZC-ReleasePkg]
		SetGadgetState(#ChkTools,	ReadPreferenceInteger("BuildTools", #True))	; [ZC-Tools]
		SetGadgetState(#ChkFlowPkg,	ReadPreferenceInteger("ZipFlowTool", #False))	; [ZC-FlowPkg]
		SetGadgetState(#ChkPBNames,	ReadPreferenceInteger("PBNames", #True))	; [ZC-PBNames]
		SetGadgetState(#ChkDbgOnly,	ReadPreferenceInteger("DebuggerOnly", #False))	; [ZC-DbgOnly]
		SetGadgetState(#ChkFtTranslate,	ReadPreferenceInteger("FeatureTranslate",	#True))	; [ZC-Features] all in to start with
		SetGadgetState(#ChkFtStyler,	ReadPreferenceInteger("FeatureStyler",		#True))
		SetGadgetState(#ChkFtLinks,		ReadPreferenceInteger("FeatureLinks",		#True))
		SetGadgetState(#ChkFtHeader,	ReadPreferenceInteger("FeatureHeader",		#True))	; [ZC-Features] stage 2
		SetGadgetState(#ChkFtFlow,		ReadPreferenceInteger("FeatureFlow",		#True))	; [ZC-Features] stage 3
		SetGadgetState(#ChkFtVar,		ReadPreferenceInteger("FeatureVarPanel",	#True))	; [ZC-OptVar] stage 4
		SetGadgetState(#ChkFtModTpl,	ReadPreferenceInteger("FeatureModTpl",		#True))	; [ZC-ModTpl] stage 5
		SetGadgetState(#ChkFtFuzzy,	ReadPreferenceInteger("FeatureFuzzy",	#True))	; [ZC-BSNew]
		SetGadgetState(#ChkFtRules,	ReadPreferenceInteger("FeatureRules",	#True))	; [ZC-BSNew]
		SetGadgetState(#ChkFtSwatch,	ReadPreferenceInteger("FeatureSwatches",	#True))	; [ZC-BSNew]
		SetGadgetState(#ChkFtMultiCur,	ReadPreferenceInteger("FeatureMultiCursor",	#True))	; [ZC-BSNew]
		SetGadgetState(#ChkFtPalette,	ReadPreferenceInteger("FeaturePalette",	#True))	; [ZC-BSNew]
		SetGadgetState(#ChkFtSticky,	ReadPreferenceInteger("FeatureSticky",	#True))	; [ZC-BSNew]
		SetGadgetState(#ChkFtPeek,	ReadPreferenceInteger("FeatureStructPeek",	#True))	; [ZC-BSNew]
		SetGadgetState(#ChkFtXmlPrev,	ReadPreferenceInteger("FeatureXmlPreview",	#True))	; [ZC-BSNew]
		SetGadgetState(#ChkFtToolchain,	ReadPreferenceInteger("FeatureToolchain",	#True))	; [ZC-Toolchain]
		SetGadgetState(#ChkFtFlowDock,	ReadPreferenceInteger("FeatureFlowDock",	#True))	; [ZC-BSNew]
		SetGadgetState(#ChkFtShellMenu,	ReadPreferenceInteger("FeatureShellMenu",	#True))	; [ZC-ShellMenu]
		SetGadgetState(#ChkFtConsole,	ReadPreferenceInteger("FeatureConsole",	#True))	; [ZC-Console]
		SetGadgetState(#ChkFtNav,	ReadPreferenceInteger("FeatureNavigate",	#True))	; [ZC-BSNew25]
		SetGadgetState(#ChkFtExtract,	ReadPreferenceInteger("FeatureExtract",	#True))	; [ZC-BSNew25]
		SetGadgetState(#ChkFtSnip,	ReadPreferenceInteger("FeatureSnippets",	#True))	; [ZC-BSNew25]
		SetGadgetState(#ChkFtRepl,	ReadPreferenceInteger("FeatureReplFiles",	#True))	; [ZC-BSNew25]
		SetGadgetState(#ChkFtSpell,	ReadPreferenceInteger("FeatureSpell",	#True))	; [ZC-BSNew25]
		SetGadgetState(#ChkDebug,		ReadPreferenceInteger("DebugBuild",			#False))	; [ZC-Versions]
		SetGadgetState(#ChkSound,		ReadPreferenceInteger("BuildSound",			#True))	; [ZC-BuildSound]
		SetGadgetState(#OptC,	Bool(ReadPreferenceString("Backend", "ASM") = "C"))
		SetGadgetState(#OptASM,	Bool(ReadPreferenceString("Backend", "ASM") <> "C"))

		Select ReadPreferenceInteger("Dll", 0)
			Case 1	: SetGadgetState(#OptDllRebuild, #True)
			Case 2	: SetGadgetState(#OptDllNone, #True)
			Default	: SetGadgetState(#OptDllUse, #True)
		EndSelect

		If PreferenceGroup("Times")							; [ZC-BuildProgress] how long each step took last time

			If ExaminePreferenceKeys()

				While NextPreferenceKey()
					miStageSecs(PreferenceKeyName()) = Val(PreferenceKeyValue())
				Wend

			EndIf

		EndIf

		ClosePreferences()
	Else
		SetGadgetState(#ChkIDE, #True)
		SetGadgetState(#ChkLib, #True)
		SetGadgetState(#ChkTools, #True)	; [ZC-Tools]
		SetGadgetState(#ChkFtTranslate, #True)	; [ZC-BuildTicks] was missing
		SetGadgetState(#ChkFtStyler, #True)	; [ZC-BuildTicks] was missing
		SetGadgetState(#ChkFtLinks, #True)	; [ZC-BuildTicks] was missing
		SetGadgetState(#ChkFtHeader, #True)	; [ZC-BuildTicks] was missing
		SetGadgetState(#ChkFtFlow, #True)	; [ZC-BuildTicks] was missing
		SetGadgetState(#ChkFtVar, #True)	; [ZC-BuildTicks] was missing
		SetGadgetState(#ChkFtModTpl, #True)	; [ZC-ModTpl] stage 5
		SetGadgetState(#ChkFtFuzzy, #True)	; [ZC-BSNew]
		SetGadgetState(#ChkFtRules, #True)	; [ZC-BSNew]
		SetGadgetState(#ChkFtSwatch, #True)	; [ZC-BSNew]
		SetGadgetState(#ChkFtMultiCur, #True)	; [ZC-BSNew]
		SetGadgetState(#ChkFtPalette, #True)	; [ZC-BSNew]
		SetGadgetState(#ChkFtSticky, #True)	; [ZC-BSNew]
		SetGadgetState(#ChkFtPeek, #True)	; [ZC-BSNew]
		SetGadgetState(#ChkFtXmlPrev, #True)	; [ZC-BSNew]
		SetGadgetState(#ChkFtToolchain, #True)	; [ZC-Toolchain]
		SetGadgetState(#ChkFtFlowDock, #True)	; [ZC-BSNew]
		SetGadgetState(#ChkFtShellMenu, #True)	; [ZC-ShellMenu]
		SetGadgetState(#ChkFtConsole, #True)	; [ZC-Console]
		SetGadgetState(#ChkFtNav, #True)	; [ZC-BSNew25]
		SetGadgetState(#ChkFtExtract, #True)	; [ZC-BSNew25]
		SetGadgetState(#ChkFtSnip, #True)	; [ZC-BSNew25]
		SetGadgetState(#ChkFtRepl, #True)	; [ZC-BSNew25]
		SetGadgetState(#ChkFtSpell, #True)	; [ZC-BSNew25]
		SetGadgetState(#OptASM, #True)
		SetGadgetState(#OptDllUse, #True)
	EndIf

	If sHomeParam <> "" : sHome = sHomeParam : EndIf

	If sHome = ""											; the folder the build scripts used last
		iFile = ReadFile(#PB_Any, sSrcDir + "BuildDarkIDE.path")

		If iFile
			sHome = Trim(ReadString(iFile))
			CloseFile(iFile)
		EndIf

	EndIf

	SetGadgetText(#StrHome, sHome)
EndProcedure

Procedure SaveSettings()
	Protected iDll.i

	If GetGadgetState(#OptDllRebuild) : iDll = 1 : EndIf
	If GetGadgetState(#OptDllNone) : iDll = 2 : EndIf

	If CreatePreferences(sPrefsFile)
		WritePreferenceString("Home",		Trim(GetGadgetText(#StrHome)))
		WritePreferenceInteger("BuildIDE",	GetGadgetState(#ChkIDE))
		WritePreferenceInteger("BuildLib",	GetGadgetState(#ChkLib))
		WritePreferenceInteger("MakeZip",	GetGadgetState(#ChkZip))	; [ZC-InstallZip]
		WritePreferenceInteger("MakePackage",	GetGadgetState(#ChkPkg))	; [ZC-ReleasePkg]
		WritePreferenceInteger("BuildTools",	GetGadgetState(#ChkTools))	; [ZC-Tools]
		WritePreferenceInteger("ZipFlowTool",	GetGadgetState(#ChkFlowPkg))	; [ZC-FlowPkg]
		WritePreferenceInteger("PBNames",		GetGadgetState(#ChkPBNames))	; [ZC-PBNames]
		WritePreferenceInteger("DebuggerOnly",	GetGadgetState(#ChkDbgOnly))	; [ZC-DbgOnly]
		WritePreferenceInteger("FeatureTranslate",	GetGadgetState(#ChkFtTranslate))	; [ZC-Features]
		WritePreferenceInteger("FeatureStyler",		GetGadgetState(#ChkFtStyler))
		WritePreferenceInteger("FeatureLinks",		GetGadgetState(#ChkFtLinks))
		WritePreferenceInteger("FeatureHeader",		GetGadgetState(#ChkFtHeader))	; [ZC-Features] stage 2
		WritePreferenceInteger("FeatureFlow",		GetGadgetState(#ChkFtFlow))		; [ZC-Features] stage 3
		WritePreferenceInteger("FeatureVarPanel",	GetGadgetState(#ChkFtVar))		; [ZC-OptVar] stage 4
		WritePreferenceInteger("FeatureModTpl",		GetGadgetState(#ChkFtModTpl))	; [ZC-ModTpl] stage 5
		WritePreferenceInteger("FeatureFuzzy",	GetGadgetState(#ChkFtFuzzy))	; [ZC-BSNew]
		WritePreferenceInteger("FeatureRules",	GetGadgetState(#ChkFtRules))	; [ZC-BSNew]
		WritePreferenceInteger("FeatureSwatches",	GetGadgetState(#ChkFtSwatch))	; [ZC-BSNew]
		WritePreferenceInteger("FeatureMultiCursor",	GetGadgetState(#ChkFtMultiCur))	; [ZC-BSNew]
		WritePreferenceInteger("FeaturePalette",	GetGadgetState(#ChkFtPalette))	; [ZC-BSNew]
		WritePreferenceInteger("FeatureSticky",	GetGadgetState(#ChkFtSticky))	; [ZC-BSNew]
		WritePreferenceInteger("FeatureStructPeek",	GetGadgetState(#ChkFtPeek))	; [ZC-BSNew]
		WritePreferenceInteger("FeatureXmlPreview",	GetGadgetState(#ChkFtXmlPrev))	; [ZC-BSNew]
		WritePreferenceInteger("FeatureToolchain",	GetGadgetState(#ChkFtToolchain))	; [ZC-Toolchain]
		WritePreferenceInteger("FeatureFlowDock",	GetGadgetState(#ChkFtFlowDock))	; [ZC-BSNew]
		WritePreferenceInteger("FeatureShellMenu",	GetGadgetState(#ChkFtShellMenu))	; [ZC-ShellMenu]
		WritePreferenceInteger("FeatureConsole",	GetGadgetState(#ChkFtConsole))	; [ZC-Console]
		WritePreferenceInteger("FeatureNavigate",	GetGadgetState(#ChkFtNav))	; [ZC-BSNew25]
		WritePreferenceInteger("FeatureExtract",	GetGadgetState(#ChkFtExtract))	; [ZC-BSNew25]
		WritePreferenceInteger("FeatureSnippets",	GetGadgetState(#ChkFtSnip))	; [ZC-BSNew25]
		WritePreferenceInteger("FeatureReplFiles",	GetGadgetState(#ChkFtRepl))	; [ZC-BSNew25]
		WritePreferenceInteger("FeatureSpell",	GetGadgetState(#ChkFtSpell))	; [ZC-BSNew25]
		WritePreferenceInteger("DebugBuild",		GetGadgetState(#ChkDebug))		; [ZC-Versions]
		WritePreferenceInteger("BuildSound",		GetGadgetState(#ChkSound))		; [ZC-BuildSound]
		WritePreferenceInteger("Dll",		iDll)

		If GetGadgetState(#OptC)
			WritePreferenceString("Backend", "C")
		Else
			WritePreferenceString("Backend", "ASM")
		EndIf

		If MapSize(miStageSecs()) > 0						; [ZC-BuildProgress] the step times, for the next build's bar
			PreferenceGroup("Times")

			ForEach miStageSecs()
				WritePreferenceInteger(MapKey(miStageSecs()), miStageSecs())
			Next

		EndIf

		ClosePreferences()
	EndIf

EndProcedure

; ----------------------------------------------------------------------
; [ZC-BuildProgress] The progress bar
; A job is split into steps (the DLL, the IDE, the debugger, installing, the library). A step
; starts when its "==== ..." heading turns up in the log. Each step gets a share of the bar as
; big as the time it took last time (kept in the prefs, [Times]), so the bar moves at an even
; speed. Within a step it creeps on with the clock and stops at 90% of the step's share, then
; only inches on, so it never runs ahead of the build. The first build uses rough guesses.
; ----------------------------------------------------------------------

; empties the plan, before the steps of a new job are added
Procedure ClearStages()
	iStageCount	= 0
	iStageNow	= -1
EndProcedure

; adds one step to the plan; iGuessSecs is used until the step has been timed once
Procedure AddStage(sKey.s, sMarker.s, iGuessSecs.i)
	Protected iIdx.i = iStageCount

	iStageCount + 1
	ReDim aStage(iStageCount - 1)
	aStage(iIdx)\sKey		= sKey
	aStage(iIdx)\sMarker	= sMarker
	aStage(iIdx)\iSecs		= iGuessSecs
	aStage(iIdx)\iStartMs	= 0
	aStage(iIdx)\iTookMs	= 0

	If FindMapElement(miStageSecs(), sKey) And miStageSecs() > 0
		aStage(iIdx)\iSecs = miStageSecs()
	EndIf

EndProcedure

; the bar, and the percentage in the status line
Procedure ShowProgress()
	SetGadgetState(#PrgBuild, Int(fProgress))
	SetGadgetText(#TxtState, "  Working - " + Str(Int(fProgress / 10)) + "%  - the output is shown below ...")
EndProcedure

; works out each step's share of the bar, then starts the bar and its timer
Procedure ProgressStart()
	Protected iIdx.i, iTotal.i, iSum.i

	For iIdx = 0 To iStageCount - 1
		iTotal + aStage(iIdx)\iSecs
	Next

	If iTotal < 1 : iTotal = 1 : EndIf

	For iIdx = 0 To iStageCount - 1
		aStage(iIdx)\iFrom	= iSum * #ProgressMax / iTotal
		iSum + aStage(iIdx)\iSecs
		aStage(iIdx)\iTo	= iSum * #ProgressMax / iTotal
	Next

	fProgress	= 0
	iStageNow	= -1
	bProgressOn	= #True
	ShowProgress()
	AddWindowTimer(#WinSetup, #TimerProgress, 250)
EndProcedure

; a log line: is it the heading of a later step? (main thread, from ShowLogLines)
Procedure ProgressLine(sLine.s)
	Protected iIdx.i

	If bProgressOn = #False : ProcedureReturn : EndIf
	sLine = LTrim(sLine)

	For iIdx = iStageNow + 1 To iStageCount - 1

		If Left(sLine, Len(aStage(iIdx)\sMarker)) = aStage(iIdx)\sMarker

			If iStageNow >= 0
				aStage(iStageNow)\iTookMs = ElapsedMilliseconds() - aStage(iStageNow)\iStartMs
			EndIf

			iStageNow					= iIdx
			aStage(iIdx)\iStartMs		= ElapsedMilliseconds()
			If fProgress < aStage(iIdx)\iFrom : fProgress = aStage(iIdx)\iFrom : EndIf
			ShowProgress()
			Break
		EndIf

	Next

EndProcedure

; the timer, 4 times a second: the bar creeps on within the step that is running
Procedure ProgressTick()
	Protected fSpan.f, fCap.f

	If bProgressOn = #False Or iStageNow < 0 : ProcedureReturn : EndIf

	fSpan	= aStage(iStageNow)\iTo - aStage(iStageNow)\iFrom
	fCap	= aStage(iStageNow)\iFrom + fSpan * 0.9

	If fProgress < fCap
		fProgress + fSpan * 0.25 / aStage(iStageNow)\iSecs			; the speed it went last time
		If fProgress > fCap : fProgress = fCap : EndIf
	Else
		fProgress + (aStage(iStageNow)\iTo - fProgress) * 0.01		; slower than last time: only inches on
	EndIf

	ShowProgress()
EndProcedure

; [ZC-BuildSound] added (v31) - a two-tone sound made in memory as a WAV (no sound files needed): fFirst then fSecond Hz,
; each fading out; its WAV memory goes in *pWav (freed at the end). Returns the sound, 0 = couldn't be made
Procedure.i iZC_BS_MakeTones(fFirst.f, fSecond.f, *pWav.Integer)
	Protected iPerTone.i = 22050 * 0.2, iSamples.i, iData.i, iIndex.i, fTime.f, fFreq.f, fFade.f, *pData

	iSamples	= iPerTone * 2
	iData		= iSamples * 2
	*pData		= AllocateMemory(44 + iData)

	If *pData = 0
		ProcedureReturn 0
	EndIf

	PokeS(*pData,		"RIFF",	4, #PB_Ascii | #PB_String_NoZero)	; the WAV header: 22050 Hz, 16 bit, mono
	PokeL(*pData + 4,	36 + iData)
	PokeS(*pData + 8,	"WAVE",	4, #PB_Ascii | #PB_String_NoZero)
	PokeS(*pData + 12,	"fmt ",	4, #PB_Ascii | #PB_String_NoZero)
	PokeL(*pData + 16,	16)
	PokeW(*pData + 20,	1)
	PokeW(*pData + 22,	1)
	PokeL(*pData + 24,	22050)
	PokeL(*pData + 28,	44100)
	PokeW(*pData + 32,	2)
	PokeW(*pData + 34,	16)
	PokeS(*pData + 36,	"data",	4, #PB_Ascii | #PB_String_NoZero)
	PokeL(*pData + 40,	iData)

	For iIndex = 0 To iSamples - 1

		If iIndex < iPerTone
			fFreq = fFirst
			fTime = iIndex / 22050.0
		Else
			fFreq = fSecond
			fTime = (iIndex - iPerTone) / 22050.0
		EndIf

		fFade = Exp(-fTime * 9.0)

		If fTime < 0.005	; a soft start (no click)
			fFade * (fTime / 0.005)
		EndIf

		PokeW(*pData + 44 + iIndex * 2, Sin(2 * #PI * fFreq * fTime) * fFade * 24000)
	Next

	*pWav\i = *pData
	ProcedureReturn CatchSound(#PB_Any, *pData, 44 + iData)
EndProcedure

; [ZC-BuildSound] the build has ended: the chime (worked) or the low tones (stopped) - a plain beep if there's no sound
Procedure ZC_BS_PlayDone(bOK.b)

	If bOK And giSoundDone
		PlaySound(giSoundDone)
	ElseIf bOK = #False And giSoundStopped
		PlaySound(giSoundStopped)
	Else

		CompilerIf #PB_Compiler_OS = #PB_OS_Windows

			If bOK
				Beep_(880, 200)
			Else
				Beep_(330, 400)
			EndIf

		CompilerEndIf

	EndIf

EndProcedure

; the job has ended: if it worked the bar is filled and the step times are kept for next time
Procedure ProgressDone(bOK.b)
	Protected iIdx.i

	If bProgressOn = #False : ProcedureReturn : EndIf
	RemoveWindowTimer(#WinSetup, #TimerProgress)
	bProgressOn = #False

	If bOK

		If iStageNow >= 0
			aStage(iStageNow)\iTookMs = ElapsedMilliseconds() - aStage(iStageNow)\iStartMs
		EndIf

		For iIdx = 0 To iStageCount - 1
			If aStage(iIdx)\iTookMs > 0 : miStageSecs(aStage(iIdx)\sKey) = (aStage(iIdx)\iTookMs + 999) / 1000 : EndIf
		Next

		fProgress = #ProgressMax
		SetGadgetState(#PrgBuild, #ProgressMax)
	EndIf

EndProcedure

; [ZC-Tools] the standalone tools (ZC_Tools\*Tool.pb) into <PureBasic>\ZC_Tools, with their README
; (Windows: with the modern theme, as the IDE; they are small, so the ASM backend always does them)
Procedure.b bBuildTools()	; [ZC-RetType] .b - a yes/no answer, to match the b prefix (was .i)
	Protected sOut.s		= sWithSep(sJobHome) + "ZC_Tools" + #PS$
	Protected sSrc.s		= sSrcDir + "ZC_Tools" + #PS$
	Protected sCompiler.s	= sCompilersDir(sJobHome) + sCompilerName(#False)
	Protected sName.s, sTitle.s, sExe.s, sArgs.s, iTool.i, bOK.b = #True

	If FileSize(sSrc + "ZC_ToolShim.pbi") < 0
		AddLog("****  The tools' source isn't in " + sSrc)
		ProcedureReturn #False
	EndIf

	If FileSize(sOut) <> -2 And CreateDirectory(sOut) = 0
		AddLog("****  Could not make the folder " + sOut)
		ProcedureReturn #False
	EndIf

	For iTool = 1 To 4		; [ZC-FreeCheck] was 3

		Select iTool
			Case 1 : sName = "ZC_CodeStyler"	: sTitle = "Code Styler"
			Case 2 : sName = "ZC_Translate"		: sTitle = "Translate"
			Case 3 : sName = "ZC_FlowChart"		: sTitle = "Flow Chart"
			Case 4 : sName = "ZC_GarbageInspector"	: sTitle = "Garbage Inspector"	; [ZC-GarbageInspector] was ZC_FreeCheck / Free Check
		EndSelect

		sExe = sOut + sName

		CompilerIf #PB_Compiler_OS = #PB_OS_Windows
			sExe	+ ".exe"
			sArgs	= sQuote(sSrc + sName + "Tool.pb") + " /EXE " + sQuote(sExe) + " /XP /DPIAWARE"
		CompilerElse
			sArgs	= sQuote(sSrc + sName + "Tool.pb") + " --executable " + sQuote(sExe)
		CompilerEndIf

		bOK = bRunStep("Standalone tool: " + sTitle + "  ->  " + sExe, sCompiler, sArgs, sSrc)

		If bOK = #False
			Break
		EndIf

	Next

	If bOK
		CopyFile(sSrc + "ZC_Tools-README.txt", sOut + "ZC_Tools-README.txt")
		AddLog("The tools are in " + sOut + "  - add them in the IDE with Tools > Configure Tools (see ZC_Tools-README.txt there).")
	EndIf

	ProcedureReturn bOK
EndProcedure

; [ZC-PBNames] the chosen PureBasic's names (commands, constants, structures, interfaces - asked from its compiler in
; standby mode - and its API list) into ZC_Tools\ZC_PBNames.txt (the source: keep it on GitHub) and a copy in
; <PureBasic>\ZC_Tools, next to the tools (their Code Styler reads it there)
Procedure.b bWritePBNames()
	Protected sCompiler.s	= sCompilersDir(sJobHome) + sCompilerName(#False)
	Protected sFile.s		= sSrcDir + "ZC_Tools" + #PS$ + "ZC_PBNames.txt"
	Protected sOut.s		= sWithSep(sJobHome) + "ZC_Tools" + #PS$
	Protected iCount.i

	AddLog("")
	AddLog("==== PureBasic's names for the tools  ->  " + sFile + " ====")
	iCount = iZC_PBN_MakeFile(sCompiler, sFile)

	If iCount = 0
		AddLog("****  The compiler gave no names (" + sCompiler + " in standby mode), or the file couldn't be written")
		ProcedureReturn #False
	EndIf

	AddLog(sThousands(iCount) + " names from " + sZCPBNamesFrom)

	If FileSize(sOut) = -2
		If CopyFile(sFile, sOut + "ZC_PBNames.txt")
			AddLog("Copied next to the tools: " + sOut + "ZC_PBNames.txt")
		Else
			AddLog("****  Could not copy it to " + sOut)
		EndIf
	EndIf

	ProcedureReturn #True
EndProcedure

; [ZC-FlowPkg] the number in a line like  #Version$ = "6"  of a source file ("?" when not found)
Procedure.s sVersionIn(sFile.s, sConstant.s)
	Protected iFile.i, sLine.s, iPos.i, sResult.s = "?"

	iFile = ReadFile(#PB_Any, sFile)

	If iFile = 0
		ProcedureReturn sResult
	EndIf

	ReadStringFormat(iFile)

	While Eof(iFile) = 0
		sLine	= Trim(ReplaceString(ReadString(iFile), #TAB$, " "))
		iPos	= FindString(sLine, sConstant)

		If iPos And FindString(Left(sLine, iPos), ";") = 0 And FindString(sLine, "=", iPos)
			sResult = StringField(Mid(sLine, FindString(sLine, "=", iPos) + 1), 2, #DQUOTE$)
			Break
		EndIf

	Wend

	CloseFile(iFile)

	If sResult = ""
		sResult = "?"
	EndIf

	ProcedureReturn sResult
EndProcedure

; [ZC-FlowPkg] the Flow Chart tool for users in one zip: its source files in their folders (so it compiles as it
; is), the built exe if the tools were built, LICENSE and a short how-to-build note
Procedure.b bZipFlowTool()
	Protected sVer.s		= sVersionIn(sSrcDir + "PureBasicIDE" + #PS$ + "ZC_FlowChart.pb", "#Version$")
	Protected sToolVer.s	= sVersionIn(sSrcDir + "ZC_Tools" + #PS$ + "ZC_FlowChartTool.pb", "#ZC_ToolVersion$")
	Protected sTop.s		= "E-PBIde-FlowChartTool/"
	Protected sZip.s, sOutDir.s, sExe.s, sNote.s, iPack.i, iFile.i, bOK.b = #True, *pNote
	Protected NewList sFiles.s()

	AddLog("==== Zipping the Flow Chart tool (Flow Chart v" + sVer + ", tool v" + sToolVer + ")")

	; the files it needs, as the includes find them (relative to the source folder)
	AddElement(sFiles()) : sFiles() = "PureBasicConfigPath.pb"
	AddElement(sFiles()) : sFiles() = "PureBasicIDE/ZC_FlowChart.pb"
	AddElement(sFiles()) : sFiles() = "PureBasicIDE/ZC_FlowChart.xml"
	AddElement(sFiles()) : sFiles() = "PureBasicIDE/ZC_CodeStyleOpts.pbi"
	AddElement(sFiles()) : sFiles() = "PureBasicIDE/Module_DarkMode.pbi"
	AddElement(sFiles()) : sFiles() = "ZC_Tools/ZC_ToolShim.pbi"
	AddElement(sFiles()) : sFiles() = "ZC_Tools/ZC_FlowChartTool.pb"
	AddElement(sFiles()) : sFiles() = "ZC_Tools/ZC_Tools-README.txt"
	AddElement(sFiles()) : sFiles() = "LICENSE"
	AddElement(sFiles()) : sFiles() = "ZC-NOTICE.txt"		; [ZC-Credit] the extra GPL v3 credit term goes in the zip too

	ForEach sFiles()

		If FileSize(sSrcDir + ReplaceString(sFiles(), "/", #PS$)) < 0
			AddLog("****  Missing: " + sSrcDir + ReplaceString(sFiles(), "/", #PS$))
			bOK = #False
		EndIf

	Next

	If bOK = #False
		FreeList(sFiles())
		ProcedureReturn #False
	EndIf

	sOutDir = sSrcDir + "Build" + #PS$

	If FileSize(sOutDir) <> -2 And CreateDirectory(sOutDir) = 0
		AddLog("****  Could not make the folder " + sOutDir)
		FreeList(sFiles())
		ProcedureReturn #False
	EndIf

	sZip = sOutDir + "FlowChartTool-v" + sVer + "-tool" + sToolVer + "-" + FormatDate("%yyyy-%mm-%dd", Date()) + ".zip"

	If FileSize(sZip) >= 0
		DeleteFile(sZip)
	EndIf

	iPack = CreatePack(#PB_Any, sZip, #PB_PackerPlugin_Zip)

	If iPack = 0
		AddLog("****  Could not make " + sZip)
		FreeList(sFiles())
		ProcedureReturn #False
	EndIf

	ForEach sFiles()

		If AddPackFile(iPack, sSrcDir + ReplaceString(sFiles(), "/", #PS$), sTop + sFiles()) = 0
			AddLog("****  Could not add " + sFiles())
			bOK = #False
		EndIf

	Next

	; the exe, when the tools were built into the PureBasic folder
	sExe = sWithSep(sJobHome) + "ZC_Tools" + #PS$ + "ZC_FlowChart"

	CompilerIf #PB_Compiler_OS = #PB_OS_Windows
		sExe + ".exe"
	CompilerEndIf

	If FileSize(sExe) >= 0
		AddPackFile(iPack, sExe, sTop + "bin/" + GetFilePart(sExe))
	Else
		AddLog("     (no built " + GetFilePart(sExe) + " in " + GetPathPart(sExe) + " - tick the standalone tools to put it in the zip too)")
	EndIf

	; how to build it
	sNote	= "E-PBIde Flow Chart tool  -  Flow Chart v" + sVer + ", tool v" + sToolVer + "  (" + FormatDate("%dd/%mm/%yyyy", Date()) + ")"		+ #CRLF$ +
			""																																	+ #CRLF$ +
			"bin\ZC_FlowChart.exe (when there) is ready to use: Tools > Configure Tools in any PureBasic IDE,"									+ #CRLF$ +
			"see ZC_Tools\ZC_Tools-README.txt for the settings (arguments: %FILE %WORD and the rest)."											+ #CRLF$ +
			""																																	+ #CRLF$ +
			"To build it yourself: keep the folders as they are (the includes are relative) and compile"										+ #CRLF$ +
			"ZC_Tools\ZC_FlowChartTool.pb (Windows: with 'Enable modern theme' / DPI aware)."													+ #CRLF$ +
			""																																	+ #CRLF$ +
			"The version is in the window's title: Flow Chart  v" + sVer + "  (tool v" + sToolVer + ")."										+ #CRLF$ +
			"Licensed under the GNU GPL v3 with an extra credit term - see LICENSE and ZC-NOTICE.txt. Written by Zeb & Claude."								+ #CRLF$	; [ZC-Credit] was "Licensed under the GNU GPL v3 - see LICENSE. ..."
	*pNote = UTF8(sNote)

	If *pNote
		AddPackMemory(iPack, *pNote, MemorySize(*pNote) - 1, sTop + "HOW-TO-BUILD.txt")
		FreeMemory(*pNote)
	EndIf

	ClosePack(iPack)
	FreeList(sFiles())

	If bOK
		AddLog("The Flow Chart tool zip: " + sZip)
	EndIf

	ProcedureReturn bOK
EndProcedure

; ----------------------------------------------------------------------
; The jobs (run in a thread, so the window stays alive)
; ----------------------------------------------------------------------

Procedure BuildThread(*Unused)
	Protected bOK.b = #True
	Protected sExtraStat.s		; [ZC-CompileStats]

	; [ZC-CompileStats] a fresh count for this job
	sStatStep		= ""
	iStatStartMs	= 0
	iStatLines		= 0
	iStatTotalLines	= 0
	iStatTotalMs	= 0
	iStatCompiles	= 0
	iStatJobMs		= ElapsedMilliseconds()

	SetEnvironmentVariable("DARKIDE_UNATTENDED",	"1")	; the scripts never ask or wait
	SetEnvironmentVariable("DARKIDE_FEATURES",		sJobFeatures)	; [ZC-Features] the extras left out ("" = all in)
	SetEnvironmentVariable("DARKIDE_NOPAUSE",		"1")

	If bJobDbgOnly												; [ZC-DbgOnly] the scripts build and install only the debugger
		SetEnvironmentVariable("DARKIDE_DEBUGGER_ONLY", "1")
	Else
		RemoveEnvironmentVariable("DARKIDE_DEBUGGER_ONLY")
	EndIf

	CompilerIf #PB_Compiler_OS = #PB_OS_Windows

		If iJobDll = 2
			SetEnvironmentVariable("ZC_NODLL", "1")
		Else
			RemoveEnvironmentVariable("ZC_NODLL")
		EndIf

		If bOK And iJobDll = 1
			bOK = bRunScript("Rebuilding ZCSearch.dll from the Rust source", sSrcDir + "ZCSearch\Build.cmd", "")
		EndIf

		If bOK And bJobIDE
			bOK = bRunScript("The IDE and debugger (" + sJobBackend + " backend)", sSrcDir + "BuildDarkIDE.cmd", sQuote(sJobHome) + " " + sJobBackend)
		EndIf

		If bOK And bJobDbgOnly									; [ZC-DbgOnly] same script, DARKIDE_DEBUGGER_ONLY=1
			bOK = bRunScript("The debugger only (" + sJobBackend + " backend)", sSrcDir + "BuildDarkIDE.cmd", sQuote(sJobHome) + " " + sJobBackend)
		EndIf

		If bOK And bJobLib
			bOK = bRunScript("The DarkMode user library", sSrcDir + "DarkModeLib\BuildDarkModeLib.cmd", sQuote(sJobHome))
		EndIf

		If bOK And bJobTools									; [ZC-Tools] before the zip, so it can take them
			bOK = bBuildTools()
		EndIf

		If bOK And bJobPkg										; [ZC-ReleasePkg] install zip + source zip + guide, all in Build\Package-date.zip
			bOK = bRunScript("Making the release package", sSrcDir + "MakeReleasePackage.cmd", sQuote(sJobHome))
		ElseIf bOK And bJobZip									; [ZC-InstallZip] what is in the PureBasic folder now, zipped
			bOK = bRunScript("Making the install zip", sSrcDir + "MakeInstallZip.cmd", sQuote(sJobHome))
		EndIf

	CompilerElse

		If bJobIDE Or bJobDbgOnly								; [ZC-Tools] only when it is ticked (the tools can be built on their own)  [ZC-DbgOnly] or the debugger alone

			If FileSize(sSrcDir + "SetupDarkIDE.sh") >= 0			; Linux / macOS: the shell setup script does it all
				bOK = bRunScript("The IDE and debugger (" + sJobBackend + " backend)", sSrcDir + "SetupDarkIDE.sh", sQuote(sJobHome) + " " + sJobBackend)	; [ZC-BuildLinux] + the backend
			Else
				AddLog("****  SetupDarkIDE.sh was not found in " + sSrcDir)
				bOK = #False
			EndIf

		EndIf

		If bOK And bJobTools									; [ZC-Tools]
			bOK = bBuildTools()
		EndIf

	CompilerEndIf

	If bOK And bJobPBNames										; [ZC-PBNames] before the zip, so ZC_PBNames.txt goes in
		bOK = bWritePBNames()
	EndIf

	If bOK And bJobFlowPkg										; [ZC-FlowPkg] after the tools, so the new exe goes in
		bOK = bZipFlowTool()
	EndIf

	AddLog("")

	; [ZC-CompileStats] the totals (and a compile whose end line never came)
	sExtraStat = sStatFinish()
	If sExtraStat <> "" : AddLog(sExtraStat) : EndIf

	If iStatCompiles > 0
		AddLog("==== Compiled " + sThousands(iStatTotalLines) + " lines in " + Str(iStatCompiles) + " compile(s), " + sDuration(iStatTotalMs) + " compiling  (the whole job " + sDuration(ElapsedMilliseconds() - iStatJobMs) + ") ====")
	EndIf

	iStatJobMs = 0

	If bOK
		AddLog("==== All done. ====")
		CompilerIf #PB_Compiler_OS = #PB_OS_Windows
			If bJobIDE : AddLog("Start " + sWithSep(sJobHome) + "PureBasic.exe, then Preferences > General > 'Enable Dark Mode appearance' and restart the IDE.") : EndIf
		CompilerElse
			If bJobIDE : AddLog("Start " + sCompilersDir(sJobHome) + "purebasic") : EndIf	; [ZC-BuildLinux] where make puts it (macOS: PureBasic.app)
		CompilerEndIf
	Else
		AddLog("==== Stopped - see the messages above. Nothing after the failed step was done. ====")
	EndIf

	PostEvent(#Event_JobDone, #WinSetup, 0, 0, bOK)
EndProcedure

Procedure RustThread(*Unused)
	CompilerIf #PB_Compiler_OS = #PB_OS_Windows
		Protected sInstaller.s = GetTemporaryDirectory() + "rustup-init.exe", bOK.b

		AddLog("")
		AddLog("==== Installing Rust ====")
		AddLog("Downloading " + #RustInstallerUrl$ + " ...")

		CompilerIf Defined(InitNetwork, #PB_Function)
			InitNetwork()
		CompilerEndIf

		If ReceiveHTTPFile(#RustInstallerUrl$, sInstaller)
			AddLog("Downloaded. Running the installer (it downloads the GNU toolchain - this takes a few minutes) ...")
			bOK = bRunStep("rustup-init", sInstaller, "-y --default-host x86_64-pc-windows-gnu --profile minimal", GetTemporaryDirectory())
			DeleteFile(sInstaller)
		Else
			AddLog("****  The download failed - check the internet connection, or install Rust by hand from https://rustup.rs")
		EndIf

		If bOK : AddLog("==== Rust is installed. ====") : EndIf
		PostEvent(#Event_JobDone, #WinSetup, 0, 0, bOK)
	CompilerEndIf
EndProcedure

; greys out what can't be used while a job runs
Procedure SetBusy(bBusy.b)
	Protected iGadget.i

	For iGadget = #StrHome To #BtnBuild
		If iGadget <> #TxtHome And iGadget <> #TxtRust : DisableGadget(iGadget, bBusy) : EndIf
	Next

	DisableGadget(#ChkZip, bBusy)							; [ZC-InstallZip] (it is after the range above)
	DisableGadget(#ChkPkg, bBusy)							; [ZC-ReleasePkg]
	DisableGadget(#ChkTools, bBusy)							; [ZC-Tools]
	DisableGadget(#ChkDbgOnly, bBusy)						; [ZC-DbgOnly]
	DisableGadget(#ChkFtTranslate,	bBusy)					; [ZC-Features]
	DisableGadget(#ChkFtStyler,		bBusy)
	DisableGadget(#ChkFtLinks,		bBusy)
	DisableGadget(#ChkFtHeader,		bBusy)					; [ZC-Features] stage 2
	DisableGadget(#ChkFtFlow,		bBusy)					; [ZC-Features] stage 3
	DisableGadget(#ChkFtVar,		bBusy)					; [ZC-OptVar] stage 4
	DisableGadget(#ChkFtModTpl,	bBusy)					; [ZC-DbgOnly] was missed: stage 5 [ZC-ModTpl]
	DisableGadget(#ChkFtFuzzy,	bBusy)					; [ZC-BSNew]
	DisableGadget(#ChkFtRules,	bBusy)					; [ZC-BSNew]
	DisableGadget(#ChkFtSwatch,	bBusy)					; [ZC-BSNew]
	DisableGadget(#ChkFtMultiCur,	bBusy)					; [ZC-BSNew]
	DisableGadget(#ChkFtPalette,	bBusy)					; [ZC-BSNew]
	DisableGadget(#ChkFtSticky,	bBusy)					; [ZC-BSNew]
	DisableGadget(#ChkFtPeek,	bBusy)					; [ZC-BSNew]
	DisableGadget(#ChkFtXmlPrev,	bBusy)					; [ZC-BSNew]
	DisableGadget(#ChkFtToolchain,	bBusy)					; [ZC-Toolchain]
	DisableGadget(#ChkFtFlowDock,	bBusy)					; [ZC-BSNew]
	DisableGadget(#ChkFtShellMenu,	bBusy)					; [ZC-ShellMenu]
	DisableGadget(#ChkFtConsole,	bBusy)					; [ZC-Console]
	DisableGadget(#ChkFtNav,	bBusy)					; [ZC-BSNew25]
	DisableGadget(#ChkFtExtract,	bBusy)					; [ZC-BSNew25]
	DisableGadget(#ChkFtSnip,	bBusy)					; [ZC-BSNew25]
	DisableGadget(#ChkFtRepl,	bBusy)					; [ZC-BSNew25]
	DisableGadget(#ChkFtSpell,	bBusy)					; [ZC-BSNew25]
	DisableGadget(#ChkDebug,		bBusy)					; [ZC-DbgOnly] was missed: [ZC-Versions]
	DisableGadget(#ChkFlowPkg,		bBusy)					; [ZC-FlowPkg]
	DisableGadget(#ChkPBNames,		bBusy)					; [ZC-PBNames]

	DisableGadget(#BtnClose, bBusy)

	CompilerIf #PB_Compiler_OS <> #PB_OS_Windows				; [ZC-BuildLinux] the Windows only parts stay off
		DisableGadget(#ChkLib,			#True)
		DisableGadget(#OptDllUse,		#True)
		DisableGadget(#OptDllRebuild,	#True)
		DisableGadget(#OptDllNone,		#True)
		DisableGadget(#BtnRust,			#True)
		DisableGadget(#ChkZip,			#True)					; [ZC-InstallZip] the zip script is Windows only
		DisableGadget(#ChkPkg,			#True)					; [ZC-ReleasePkg] so is the package script
	CompilerEndIf

	If bBusy
		SetGadgetText(#TxtState, "  Working - the output is shown below ...")
	EndIf

EndProcedure

; [ZC-Features] the compiler switch that leaves one extra out (see PureBasicIDE\ZC_Features.pb)
Procedure.s sFeatureOff(sName.s)
	CompilerIf #PB_Compiler_OS = #PB_OS_Windows
		ProcedureReturn " /CONSTANT " + sName + "=0"
	CompilerElse
		ProcedureReturn " --constant " + sName + "=0"
	CompilerEndIf
EndProcedure

; [ZC-BuildTicks] added - a feature tick box's short name, for the log
Procedure.s sFeatureName(iGadget.i)

	Select iGadget
		Case #ChkFtTranslate	: ProcedureReturn "Translate"
		Case #ChkFtStyler		: ProcedureReturn "Code Styler"
		Case #ChkFtLinks		: ProcedureReturn "Web links"
		Case #ChkFtHeader		: ProcedureReturn "File header"
		Case #ChkFtFlow			: ProcedureReturn "Flow Chart"
		Case #ChkFtVar			: ProcedureReturn "Variable panel"
		Case #ChkFtModTpl		: ProcedureReturn "Module templates"
		Case #ChkFtFuzzy		: ProcedureReturn "Fuzzy AutoComplete"
		Case #ChkFtRules		: ProcedureReturn "Linter"
		Case #ChkFtSwatch		: ProcedureReturn "Colour swatches"
		Case #ChkFtMultiCur		: ProcedureReturn "Multi-cursor editing"
		Case #ChkFtPalette		: ProcedureReturn "Command Palette"
		Case #ChkFtSticky		: ProcedureReturn "Sticky procedure line"
		Case #ChkFtPeek			: ProcedureReturn "Structure peek"
		Case #ChkFtXmlPrev		: ProcedureReturn "Dialog XML Preview"
		Case #ChkFtToolchain	: ProcedureReturn "Advanced C Options"
		Case #ChkFtFlowDock		: ProcedureReturn "Flow Dock"
		Case #ChkFtShellMenu	: ProcedureReturn "Explorer right-click menu"
		Case #ChkFtConsole		: ProcedureReturn "Console"
		Case #ChkFtNav			: ProcedureReturn "Code navigation"
		Case #ChkFtExtract		: ProcedureReturn "Extract Procedure"
		Case #ChkFtSnip			: ProcedureReturn "Snippets"
		Case #ChkFtRepl			: ProcedureReturn "Replace in Files"
		Case #ChkFtSpell		: ProcedureReturn "Spell check"
	EndSelect

	ProcedureReturn ""
EndProcedure

; [ZC-BuildTicks] added - a feature tick box was clicked: say so in the log, so an accidental click shows up
Procedure LogFeatureTick(iGadget.i)

	If GetGadgetState(iGadget)
		AddLog(sFeatureName(iGadget) + ": ON")
	Else
		AddLog(sFeatureName(iGadget) + ": OFF (unticked)")
	EndIf

EndProcedure

; [ZC-BuildTicks] added - the features left out of this build, in amber (nothing when all are ticked)
Procedure LogLeftOut()
	Protected iGadget.i, sNames.s

	For iGadget = #ChkFtTranslate To #ChkFtSpell

		If GetGadgetState(iGadget) = #False

			If sNames <> ""
				sNames + ", "
			EndIf

			sNames + sFeatureName(iGadget)
		EndIf

	Next iGadget

	If sNames <> ""
		AddGadgetItem(#LstLog, -1, "Leaving out: " + sNames)
		SetGadgetItemColor(#LstLog, CountGadgetItems(#LstLog) - 1, #PB_Gadget_FrontColor, #ZC_BS_Amber)
		LogToEnd()
	EndIf

EndProcedure

Procedure StartBuild()
	Protected sHome.s = sHomeFolder(GetGadgetText(#StrHome))	; [ZC-LinuxDeps] no closing separator (the scripts add their own), never the compilers folder

	bJobIDE		= GetGadgetState(#ChkIDE)
	bJobLib		= GetGadgetState(#ChkLib)
	bJobZip		= GetGadgetState(#ChkZip)					; [ZC-InstallZip]
	bJobPkg		= GetGadgetState(#ChkPkg)					; [ZC-ReleasePkg]
	bJobTools	= GetGadgetState(#ChkTools)				; [ZC-Tools]
	bJobFlowPkg	= GetGadgetState(#ChkFlowPkg)				; [ZC-FlowPkg]
	bJobPBNames	= GetGadgetState(#ChkPBNames)				; [ZC-PBNames]
	bJobDbgOnly	= Bool(GetGadgetState(#ChkDbgOnly) And bJobIDE = #False)	; [ZC-DbgOnly] the IDE build makes the debugger anyway

	; [ZC-Features] each unticked extra as a compiler switch (/CONSTANT on Windows, --constant on Linux / macOS)
	sJobFeatures = ""

	If GetGadgetState(#ChkFtTranslate) = #False : sJobFeatures + sFeatureOff("ZC_Translate") : EndIf
	If GetGadgetState(#ChkFtStyler) = #False    : sJobFeatures + sFeatureOff("ZC_CodeStyle") : EndIf
	If GetGadgetState(#ChkFtLinks) = #False     : sJobFeatures + sFeatureOff("ZC_Links") : EndIf
	If GetGadgetState(#ChkFtHeader) = #False    : sJobFeatures + sFeatureOff("ZC_FileHeader") : EndIf	; stage 2
	If GetGadgetState(#ChkFtFlow) = #False      : sJobFeatures + sFeatureOff("ZC_FlowChart") : EndIf	; stage 3
	If GetGadgetState(#ChkFtVar) = #False       : sJobFeatures + sFeatureOff("ZC_VarPanel") : EndIf	; stage 4 [ZC-OptVar]
	If GetGadgetState(#ChkFtModTpl) = #False    : sJobFeatures + sFeatureOff("ZC_ModTemplates") : EndIf	; stage 5 [ZC-ModTpl]
	If GetGadgetState(#ChkFtFuzzy) = #False	: sJobFeatures + sFeatureOff("ZC_Fuzzy") : EndIf	; [ZC-BSNew]
	If GetGadgetState(#ChkFtRules) = #False	: sJobFeatures + sFeatureOff("ZC_Rules") : EndIf	; [ZC-BSNew]
	If GetGadgetState(#ChkFtSwatch) = #False	: sJobFeatures + sFeatureOff("ZC_Swatches") : EndIf	; [ZC-BSNew]
	If GetGadgetState(#ChkFtMultiCur) = #False	: sJobFeatures + sFeatureOff("ZC_MultiCursor") : EndIf	; [ZC-BSNew]
	If GetGadgetState(#ChkFtPalette) = #False	: sJobFeatures + sFeatureOff("ZC_Palette") : EndIf	; [ZC-BSNew]
	If GetGadgetState(#ChkFtSticky) = #False	: sJobFeatures + sFeatureOff("ZC_Sticky") : EndIf	; [ZC-BSNew]
	If GetGadgetState(#ChkFtPeek) = #False	: sJobFeatures + sFeatureOff("ZC_StructPeek") : EndIf	; [ZC-BSNew]
	If GetGadgetState(#ChkFtXmlPrev) = #False	: sJobFeatures + sFeatureOff("ZC_XmlPreview") : EndIf	; [ZC-BSNew]
	If GetGadgetState(#ChkFtToolchain) = #False	: sJobFeatures + sFeatureOff("ZC_Toolchain") : EndIf	; [ZC-Toolchain]
	If GetGadgetState(#ChkFtFlowDock) = #False	: sJobFeatures + sFeatureOff("ZC_FlowDock") : EndIf	; [ZC-BSNew]
	If GetGadgetState(#ChkFtShellMenu) = #False	: sJobFeatures + sFeatureOff("ZC_ShellMenu") : EndIf	; [ZC-ShellMenu]
	If GetGadgetState(#ChkFtConsole) = #False	: sJobFeatures + sFeatureOff("ZC_Console") : EndIf	; [ZC-Console]
	If GetGadgetState(#ChkFtNav) = #False	: sJobFeatures + sFeatureOff("ZC_Navigate") : EndIf	; [ZC-BSNew25]
	If GetGadgetState(#ChkFtExtract) = #False	: sJobFeatures + sFeatureOff("ZC_Extract") : EndIf	; [ZC-BSNew25]
	If GetGadgetState(#ChkFtSnip) = #False	: sJobFeatures + sFeatureOff("ZC_Snippets") : EndIf	; [ZC-BSNew25]
	If GetGadgetState(#ChkFtRepl) = #False	: sJobFeatures + sFeatureOff("ZC_ReplFiles") : EndIf	; [ZC-BSNew25]
	If GetGadgetState(#ChkFtSpell) = #False	: sJobFeatures + sFeatureOff("ZC_Spell") : EndIf	; [ZC-BSNew25]
	If GetGadgetState(#ChkDebug)                : sJobFeatures + ReplaceString(sFeatureOff("ZC_DebugBuild"), "=0", "=1") : EndIf	; [ZC-Versions] debug build
	CompilerIf #PB_Compiler_OS = #PB_OS_Windows	; [ZC-CloseCrash] added 23/12/2026 - a debug build gets OnError line support: a crash names its file and line
		If GetGadgetState(#ChkDebug)	: sJobFeatures + " /LINENUMBERING" : EndIf
	CompilerElse
		If GetGadgetState(#ChkDebug)	: sJobFeatures + " --linenumbering" : EndIf
	CompilerEndIf

	sJobFeatures = Trim(sJobFeatures)
	iJobDll		= 0
	If GetGadgetState(#OptDllRebuild) : iJobDll = 1 : EndIf
	If GetGadgetState(#OptDllNone) : iJobDll = 2 : EndIf
	sJobHome	= sHome
	sJobBackend	= "ASM"
	If GetGadgetState(#OptC) : sJobBackend = "C" : EndIf

	If sCompilerVersion(sHome) = ""
		MessageRequester("Build", "Pick a PureBasic folder first (one with a Compilers folder).", #PB_MessageRequester_Warning)
		ProcedureReturn
	EndIf

	If bJobIDE = #False And bJobLib = #False And iJobDll <> 1 And bJobZip = #False And bJobPkg = #False And bJobTools = #False And bJobDbgOnly = #False And bJobFlowPkg = #False And bJobPBNames = #False	; [ZC-PBNames] + bJobPBNames [ZC-FlowPkg] + bJobFlowPkg  [ZC-InstallZip] + bJobZip (the zip alone is fine) [ZC-ReleasePkg] + bJobPkg [ZC-Tools] + bJobTools [ZC-DbgOnly] + bJobDbgOnly
		MessageRequester("Build", "Nothing is ticked to build.", #PB_MessageRequester_Info)
		ProcedureReturn
	EndIf

	If (bJobLib Or sJobBackend = "C") And bHasCBackend(sHome) = #False
		MessageRequester("Build", "The C backend compiler isn't in that PureBasic folder." + #LF$ + "It is needed for the C option and for the DarkMode library.", #PB_MessageRequester_Warning)
		ProcedureReturn
	EndIf

	If iJobDll = 1 And bRustFound = #False
		MessageRequester("Build", "Rebuilding the DLL needs Rust. Install it first (Install Rust...)," + #LF$ + "or pick 'Use the ready-made DLL'.", #PB_MessageRequester_Warning)
		ProcedureReturn
	EndIf

	SaveSettings()
	ShowLogLines()				; [ZC-BuildTicks] a tick line still waiting goes with the old log
	ClearGadgetItems(#LstLog)
	LogLeftOut()				; [ZC-BuildTicks] "Leaving out: ..." in amber
	SetBusy(#True)

	; [ZC-BuildProgress] the steps of this build, for the bar (headings from bRunStep() and BuildDarkIDE.cmd)
	ClearStages()

	CompilerIf #PB_Compiler_OS = #PB_OS_Windows

		If iJobDll = 1 : AddStage("Dll", "==== Rebuilding ZCSearch.dll", 90) : EndIf

		If bJobIDE

			If sJobBackend = "C"
				AddStage("IDE_C",			"==== Building the IDE",		300)
				AddStage("Debugger_C",		"==== Building the debugger",	120)
			Else
				AddStage("IDE_ASM",			"==== Building the IDE",		60)
				AddStage("Debugger_ASM",	"==== Building the debugger",	20)
			EndIf

			AddStage("Install",				"==== Installing into",			5)
		EndIf

		If bJobDbgOnly												; [ZC-DbgOnly]

			If sJobBackend = "C"
				AddStage("Debugger_C",		"==== Building the debugger",	120)
			Else
				AddStage("Debugger_ASM",	"==== Building the debugger",	20)
			EndIf

			AddStage("Install",				"==== Installing into",			5)
		EndIf

		If bJobLib : AddStage("DarkModeLib", "==== The DarkMode user library", 40) : EndIf
		If bJobTools : AddStage("ZCTools", "==== Standalone tool", 30) : EndIf							; [ZC-Tools]
		If bJobZip Or bJobPkg : AddStage("InstallZip", "==== Making the install zip", 10) : EndIf	; [ZC-InstallZip] [ZC-ReleasePkg] the package makes it too
		If bJobPkg : AddStage("ReleasePkg", "==== Making the release package", 30) : EndIf		; [ZC-ReleasePkg]

	CompilerElse
		If bJobIDE : AddStage("Linux_" + sJobBackend, "==== The IDE and debugger", 300) : EndIf		; the shell script does it all in one go  [ZC-Tools] only when ticked
		If bJobDbgOnly : AddStage("Linux_Dbg", "==== Building the debugger", 60) : EndIf					; [ZC-DbgOnly]
		If bJobTools : AddStage("ZCTools", "==== Standalone tool", 30) : EndIf							; [ZC-Tools]
	CompilerEndIf

	ProgressStart()

	iJob		= #Job_Build
	iJobThread	= CreateThread(@BuildThread(), 0)
	If iJobThread = 0 : ProgressDone(#False) : SetBusy(#False) : iJob = 0 : EndIf	; [ZC-BuildProgress] + ProgressDone()
EndProcedure

Procedure StartRustInstall()
	Protected sText.s

	sText = "This downloads the official Rust installer from" + #LF$ + #RustInstallerUrl$ + "  (rustup.rs)" + #LF$ + #LF$ +
	        "and installs Rust with the GNU toolchain into your user folder"                        + #LF$ +
	        "(%USERPROFILE%\.cargo and \.rustup - no Visual Studio needed)."                       + #LF$ + #LF$ +
	        "About 300 MB of downloads, a few minutes. Go ahead?"

	If MessageRequester("Install Rust", sText, #PB_MessageRequester_YesNo) <> #PB_MessageRequester_Yes : ProcedureReturn : EndIf
	SetBusy(#True)

	ClearStages()													; [ZC-BuildProgress] download, then the installer
	AddStage("RustDownload",	"==== Installing Rust",	20)
	AddStage("RustSetup",		"==== rustup-init",		180)
	ProgressStart()

	iJob		= #Job_InstallRust
	iJobThread	= CreateThread(@RustThread(), 0)
	If iJobThread = 0 : ProgressDone(#False) : SetBusy(#False) : iJob = 0 : EndIf	; [ZC-BuildProgress] + ProgressDone()
EndProcedure

Procedure CopyLog()
	Protected iIdx.i, sText.s

	For iIdx = 0 To CountGadgetItems(#LstLog) - 1
		sText = sText + GetGadgetItemText(#LstLog, iIdx) + #CRLF$
	Next

	SetClipboardText(sText)
	SetGadgetText(#TxtState, "  The log is on the clipboard.")
EndProcedure

; ----------------------------------------------------------------------
; Main
; ----------------------------------------------------------------------

Define iEvent.i, bQuit.b, sPath.s, sHomeParam.s

CompilerIf Defined(DarkModeEnable, #PB_Function)				; only when the DarkMode library is installed
	DarkModeEnable()
CompilerEndIf

; the source folder: 1st parameter, else the folder of this program or the one above it
sSrcDir = sWithSep(ProgramParameter(0))
If CountProgramParameters() > 1 : sHomeParam = ProgramParameter(1) : EndIf

If sSrcDir = "" Or FileSize(sSrcDir + "BuildDarkIDE.cmd") < 0
	sSrcDir = GetPathPart(ProgramFilename())
	If FileSize(sSrcDir + "BuildDarkIDE.cmd") < 0 : sSrcDir = sWithSep(GetPathPart(Left(sSrcDir, Len(sSrcDir) - 1))) : EndIf
EndIf

CompilerIf #PB_Compiler_Debugger									; started from the IDE: the folder of this source
	If FileSize(sSrcDir + "BuildDarkIDE.cmd") < 0 : sSrcDir = #PB_Compiler_FilePath : EndIf
CompilerEndIf

If FileSize(sSrcDir + "BuildDarkIDE.cmd") < 0 And FileSize(sSrcDir + "SetupDarkIDE.sh") < 0
	sSrcDir = sWithSep(PathRequester("Where is the purebasic-devel source folder?", ""))
	If sSrcDir = "" : End : EndIf
EndIf

sPrefsFile = sSrcDir + #PrefsName$
iLogMutex = CreateMutex()

iXml = CatchXML(#PB_Any, ?XmlStart, ?XmlEnd - ?XmlStart)

If iXml = 0 Or XMLStatus(iXml) <> #PB_XML_Success
	MessageRequester("Build Setup", "ZC_BuildSetup.xml could not be read.", #PB_MessageRequester_Error)
	End
EndIf

; [ZC-BuildFonts] the normal text font is the default for every gadget the dialog creates, so the
; layout is worked out with it from the start
iTitleFont	= LoadFont(#PB_Any, #UiFont$,	#TitleSize,	#PB_Font_Bold | #PB_Font_Italic | #PB_Font_HighQuality)
iHeadFont	= LoadFont(#PB_Any, #UiFont$,	#HeadSize,	#PB_Font_Bold | #PB_Font_Italic | #PB_Font_HighQuality)
iTextFont	= LoadFont(#PB_Any, #UiFont$,	#TextSize,	#PB_Font_HighQuality)
iNoteFont	= LoadFont(#PB_Any, #UiFont$,	#TextSize,	#PB_Font_Italic | #PB_Font_HighQuality)
If iTextFont : SetGadgetFont(#PB_Default, FontID(iTextFont)) : EndIf

iDlg = CreateDialog(#PB_Any)

If iDlg = 0 Or OpenXMLDialog(iDlg, iXml, "setup") = 0
	MessageRequester("Build Setup", "The window could not be opened.", #PB_MessageRequester_Error)
	End
EndIf

If InitSound()	; [ZC-BuildSound] the two end-of-build sounds, made once (no sound card: a plain beep instead on Windows)
	giSoundDone		= iZC_BS_MakeTones(880.0, 1318.5, @*gWavDone)		; rising: done
	giSoundStopped	= iZC_BS_MakeTones(440.0, 311.1, @*gWavStopped)		; falling, low: stopped
EndIf

iLogFont = LoadFont(#PB_Any, #LogFont$, #TextSize)	; [ZC-BuildFonts] was "Consolas", 9
If iLogFont = 0 : iLogFont = LoadFont(#PB_Any, "Courier New", #TextSize) : EndIf
If iLogFont : SetGadgetFont(#LstLog, FontID(iLogFont)) : EndIf

; [ZC-BuildFonts] title and headings bigger, the status lines in italic, then the layout is redone
If iTitleFont : SetGadgetFont(#TxtTitle, FontID(iTitleFont)) : EndIf

If iHeadFont
	SetGadgetFont(#FrmHome,		FontID(iHeadFont))
	SetGadgetFont(#FrmBuild,	FontID(iHeadFont))
	SetGadgetFont(#FrmDll,		FontID(iHeadFont))
	SetGadgetFont(#FrmCompiler,	FontID(iHeadFont))	; [ZC-BuildCompiler]
	SetGadgetFont(#FrmFeatures,	FontID(iHeadFont))	; [ZC-Features]
	SetGadgetFont(#FrmPackage,	FontID(iHeadFont))	; [ZC-ZipFrame] added
EndIf

If iNoteFont
	SetGadgetFont(#TxtHome,		FontID(iNoteFont))
	SetGadgetFont(#TxtRust,		FontID(iNoteFont))
	SetGadgetFont(#TxtState,	FontID(iNoteFont))
EndIf

RefreshDialog(iDlg)

; [ZC-BuildScroll] added - the window as high as the frames need plus a 300 high log, but at most 90% of the screen;
; then the splitter so that the log part is 300 high (smaller screens scroll the frames instead)
Define iScreenH.i, iWinH.i
ExamineDesktops()
iScreenH	= DesktopUnscaledY(DesktopHeight(0)) * 9 / 10
iWinH		= GetGadgetAttribute(#ScrFrames, #PB_ScrollArea_InnerHeight) + 460	; + the title line, buttons, progress bar, log, margins

If iWinH > iScreenH
	iWinH = iScreenH
EndIf

ResizeWindow(#WinSetup, #PB_Ignore, (DesktopUnscaledY(DesktopHeight(0)) - iWinH) / 2, #PB_Ignore, iWinH)
RefreshDialog(iDlg)
SetGadgetState(#SplMain, GadgetHeight(#SplMain) - 300)

; [ZC-BuildName] v29: "E_PBIde  Builder  (c) B.S.D Innovative App's  <build date>  [DEBUG]  v29  -  <source folder>"
Define sTitleDebug.s = ""												; [ZC-BuildName] [DEBUG] only when run with the debugger
CompilerIf #PB_Compiler_Debugger								; [ZC-BuildName]
	sTitleDebug = "  [DEBUG]"									; [ZC-BuildName]
CompilerEndIf													; [ZC-BuildName]
SetWindowTitle(#WinSetup, "E_PBIde  Builder  " + Chr($A9) + " B.S.D Innovative App's  " + FormatDate("%dd/%mm/%yyyy", #PB_Compiler_Date) + sTitleDebug + "  v" + #ZC_BS_Version$ + "  -  " + sSrcDir)	; [ZC-VerTitle] + the version [ZC-BuildName] was "Build E-PBIde  v..." (before that "Build the Dark PureBasic IDE")

CompilerIf #PB_Compiler_OS <> #PB_OS_Windows					; the Rust DLL is Windows x64 only
	DisableGadget(#OptDllUse, #True)
	DisableGadget(#OptDllRebuild, #True)
	DisableGadget(#OptDllNone, #True)
	DisableGadget(#BtnRust, #True)
	SetGadgetText(#TxtRust, "Windows only.")
CompilerEndIf

LoadSettings(sHomeParam)

CompilerIf #PB_Compiler_OS = #PB_OS_Windows							; [ZC-BuildTicks] the log's column heading isn't needed
	SetWindowLongPtr_(GadgetID(#LstLog), #GWL_STYLE, GetWindowLongPtr_(GadgetID(#LstLog), #GWL_STYLE) | #LVS_NOCOLUMNHEADER)
	SetWindowPos_(GadgetID(#LstLog), 0, 0, 0, 0, 0, #SWP_NOMOVE | #SWP_NOSIZE | #SWP_NOZORDER | #SWP_NOACTIVATE | #SWP_FRAMECHANGED)
CompilerEndIf

CompilerIf #PB_Compiler_OS <> #PB_OS_Windows						; [ZC-BuildLinux] the DarkMode library is Windows only
	SetGadgetState(#ChkLib, #False)
	DisableGadget(#ChkLib, #True)
	SetGadgetState(#ChkZip, #False)									; [ZC-InstallZip] so is the zip script
	DisableGadget(#ChkZip, #True)
	SetGadgetState(#ChkPkg, #False)									; [ZC-ReleasePkg] and the package script
	DisableGadget(#ChkPkg, #True)
CompilerEndIf

CheckHome()
CheckRust()
AddGadgetItem(#LstLog, -1, "Source folder: " + sSrcDir)
AddGadgetItem(#LstLog, -1, "Pick what to build, then press Build. The output of every step is shown here.")
LogToEnd()	; [ZC-BuildTicks]

Repeat
	iEvent = WaitWindowEvent()

	Select iEvent

		Case #Event_Log
			ShowLogLines()

		Case #Event_JobDone
			ShowLogLines()
			If iJobThread : WaitThread(iJobThread) : iJobThread = 0 : EndIf
			ProgressDone(EventData())							; [ZC-BuildProgress] full bar + the step times kept

			If EventData()
				SetGadgetText(#TxtState, "  Finished.")
				SaveSettings()									; [ZC-BuildProgress] the new step times into the prefs straight away
			Else
				SetGadgetText(#TxtState, "  Stopped - see the log.")
			EndIf

			If iJob = #Job_InstallRust : CheckRust() : EndIf
			iJob = 0
			SetBusy(#False)

			If GetGadgetState(#ChkSound)		; [ZC-BuildSound] tell the ear too
				ZC_BS_PlayDone(EventData())
			EndIf

		Case #PB_Event_Timer									; [ZC-BuildProgress]
			If EventTimer() = #TimerProgress : ProgressTick() : EndIf

		Case #PB_Event_Gadget

			Select EventGadget()
				Case #BtnBrowse
					sPath = PathRequester("The PureBasic folder to build into", GetGadgetText(#StrHome))
					If sPath <> "" : SetGadgetText(#StrHome, sPath) : CheckHome() : EndIf
				Case #StrHome
					If EventType() = #PB_EventType_LostFocus : CheckHome() : EndIf
				Case #BtnRust
					StartRustInstall()
				Case #BtnBuild
					StartBuild()
				Case #BtnCopyLog
					CopyLog()
				Case #ChkFtTranslate To #ChkFtSpell				; [ZC-BuildTicks]
					LogFeatureTick(EventGadget())
				Case #BtnClose
					bQuit = #True
			EndSelect

		Case #PB_Event_CloseWindow
			If iJob = 0 : bQuit = #True : EndIf				; not while a build is running

	EndSelect

Until bQuit

; ----------------------------------------------------------------------
; Cleanup
; ----------------------------------------------------------------------

SaveSettings()
FreeDialog(iDlg)

If giSoundDone And IsSound(giSoundDone)			; [ZC-BuildSound] cleanup
	FreeSound(giSoundDone)
EndIf

If giSoundStopped And IsSound(giSoundStopped)	; [ZC-BuildSound]
	FreeSound(giSoundStopped)
EndIf

If *gWavDone	: FreeMemory(*gWavDone)		: EndIf	; [ZC-BuildSound]
If *gWavStopped	: FreeMemory(*gWavStopped)	: EndIf	; [ZC-BuildSound]
FreeXML(iXml)
If iLogFont	: FreeFont(iLogFont)	: EndIf
If iTitleFont	: FreeFont(iTitleFont)	: EndIf	; [ZC-BuildFonts]
If iHeadFont	: FreeFont(iHeadFont)	: EndIf
If iTextFont	: FreeFont(iTextFont)	: EndIf
If iNoteFont	: FreeFont(iNoteFont)	: EndIf
FreeMutex(iLogMutex)

CompilerIf #PB_Compiler_OS = #PB_OS_Windows
	If iKernel32 : CloseLibrary(iKernel32) : EndIf	; [ZC-BuildPty]
CompilerEndIf

FreeList(liLogQueue())
FreeArray(aStage())			; [ZC-BuildProgress]
FreeMap(miStageSecs())
End

DataSection
	XmlStart:
	IncludeBinary #PB_Compiler_FilePath + "ZC_BuildSetup.xml"
	XmlEnd:
EndDataSection

; IDE Options = PureBasic 6.50 (Windows - x64)
; CursorPosition = 24
; Folding = ------------
; EnableThread
; EnableXP
; DPIAware
; DllProtection
; SharedUCRT
; DarkModeApp
; UseIcon = PureBasicIDE\data\E-PBIde-Builder.ico
; Executable = Build\ZC_BuildSetup1.exe
; Compiler = PureBasic 6.50 - C Backend (Windows - x64)