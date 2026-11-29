; --------------------------------------------------------------------------------------------
;  [ZC-Licence] Copyright (c) 2026 Zeb (github.com/sZebuddi). Written by Zeb & Claude.
;  Part of an unofficial modified PureBasic IDE. Licensed under the GNU GPL v3 -
;  see LICENSE in the project root. Not made or supported by Fantaisie Software.
;  [ZC-Credit] Extra term (GPL v3 s.7b): keep the Zeb & Claude credit - see ZC-NOTICE.txt.
; --------------------------------------------------------------------------------------------
;  [ZC-Report] New file - added by Zeb & Claude, 29/11/2026
;  Last updated : 29/11/2026 13:40 UK   (version 1)
;
;  Help > Report a Problem... - everything a bug report needs in one text: E-PBIde's version and build, the compiler,
;  Windows / Linux, the screens and their scaling, memory, the language, dark mode, the folders, our parts' versions
;  and the last crash (E-PBIde-Crash.txt in the settings folder, written by ErrorHandler.pb [ZC-CrashLog]). The tester
;  adds what happened at the top, presses Copy and pastes it into the forum thread. Nothing is sent anywhere.
;  Window: ZC_Report.xml (Dialog library, IncludeBinary + CatchXML), all #PB_Any.
; --------------------------------------------------------------------------------------------

#ZC_Report_CrashFile$ = "E-PBIde-Crash.txt"	; in the settings folder (GetPathPart(PreferencesFile$))

; the system's name: "Windows 11", "Windows 10", "Linux" ...
Procedure.s sZC_Report_OS()
	Protected iOS.i = OSVersion(), sName.s

	CompilerIf #CompileWindows

		Select iOS
			CompilerIf Defined(PB_OS_Windows_11, #PB_Constant)
				Case #PB_OS_Windows_11			: sName = "Windows 11"
			CompilerEndIf
			Case #PB_OS_Windows_10				: sName = "Windows 10"
			Case #PB_OS_Windows_8_1				: sName = "Windows 8.1"
			Case #PB_OS_Windows_8				: sName = "Windows 8"
			Case #PB_OS_Windows_7				: sName = "Windows 7"
			Default								: sName = "Windows (" + Str(iOS) + ")"
		EndSelect

	CompilerElseIf #CompileMac
		sName = "macOS (" + Str(iOS) + ")"
	CompilerElse
		sName = "Linux (" + Str(iOS) + ")"
	CompilerEndIf

	CompilerIf #PB_Compiler_Processor = #PB_Processor_x64
		sName + ", 64-bit IDE"
	CompilerElseIf #PB_Compiler_Processor = #PB_Processor_Arm64
		sName + ", ARM64 IDE"
	CompilerElse
		sName + ", 32-bit IDE"
	CompilerEndIf

	ProcedureReturn sName
EndProcedure

; the screens: "2560 x 1440 at 125%, 1920 x 1080 at 100%"
Procedure.s sZC_Report_Screens()
	Protected iCount.i = ExamineDesktops(), iDesk.i, sOut.s

	For iDesk = 0 To iCount - 1

		If sOut <> ""
			sOut + ", "
		EndIf

		sOut + Str(DesktopWidth(iDesk)) + " x " + Str(DesktopHeight(iDesk)) + " at " + Str(Round(DesktopResolutionX() * 100, #PB_Round_Nearest)) + "%"
	Next

	If sOut = ""
		sOut = "?"
	EndIf

	ProcedureReturn sOut
EndProcedure

; the last crash in E-PBIde-Crash.txt (each one starts with a "----" line), "" = none
Procedure.s sZC_Report_LastCrash()
	Protected sFile.s = GetPathPart(PreferencesFile$) + #ZC_Report_CrashFile$, iFile.i, sLine.s, sLast.s

	If FileSize(sFile) <= 0
		ProcedureReturn ""
	EndIf

	iFile = ReadFile(#PB_Any, sFile, #PB_UTF8)

	If iFile

		While Eof(iFile) = 0
			sLine = ReadString(iFile)

			If Left(sLine, 4) = "----"
				sLast = "                 " + Trim(Mid(sLine, 5)) + #LF$		; a new crash: its date and version line
			ElseIf Trim(sLine) <> ""
				sLast + "                 " + sLine + #LF$
			EndIf

		Wend

		CloseFile(iFile)
	EndIf

	ProcedureReturn sLast
EndProcedure

; the whole report
Procedure.s sZC_Report_Text()
	Protected sOut.s, sCrash.s, sParts.s, sDark.s = "off"

	CompilerIf #CompileWindows
		If DarkMode::IsEnabled()
			sDark = "on"
		EndIf
	CompilerEndIf

	sParts = "Linter " + #ZC_Ver_Rules$ + ", Linter list " + #ZC_Ver_LintView$ + ", Light bulb " + #ZC_Ver_QuickFix$ +
	         ", Faster way " + #ZC_Ver_LintPreview$ + ", Navigate " + #ZC_Ver_Navigate$ + ", Snippets " + #ZC_Ver_Snippets$ +
	         ", Console " + #ZC_Ver_Console$ + ", Hover info " + #ZC_Ver_HoverInfo$

	CompilerIf Defined(ZC_FlowChartOpen, #PB_Procedure)
		sParts + ", Flow Chart " + ZCFlow::#Version$
	CompilerEndIf

	sOut = "E-PBIde problem report" + #LF$ +
	       "======================" + #LF$ +
	       "What happened:   (what you did, what you expected, what you got - and does it happen every time?)" + #LF$ +
	       #LF$ +
	       #LF$ +
	       "----------------------" + #LF$ +
	       "E-PBIde          " + #ZC_EPBIdeVersion$ + #ZC_BuildKind$ + "  (built " + FormatDate("%dd/%mm/%yyyy %hh:%ii", #PB_Compiler_Date) + ")" + #LF$ +
	       "PureBasic        " + DefaultCompiler\VersionString$ + #LF$ +
	       "System           " + sZC_Report_OS() + #LF$ +
	       "Screens          " + sZC_Report_Screens() + #LF$ +
	       "Memory / CPU     " + Str(MemoryStatus(#PB_System_TotalPhysical) / 1073741824) + " GB, " + Str(CountCPUs(#PB_System_ProcessCPUs)) + " threads, " + Trim(CPUName()) + #LF$ +
	       "Language         " + CurrentLanguage$ + #LF$ +
	       "Dark mode        " + sDark + #LF$ +
	       "PureBasic folder " + PureBasicPath$ + #LF$ +
	       "Settings folder  " + GetPathPart(PreferencesFile$) + #LF$ +
	       "Parts            " + sParts + #LF$

	sCrash = sZC_Report_LastCrash()

	If sCrash <> ""
		sOut + "Last crash       (from " + #ZC_Report_CrashFile$ + ")" + #LF$ + sCrash
	Else
		sOut + "Last crash       none recorded" + #LF$
	EndIf

	ProcedureReturn sOut
EndProcedure

Procedure ZC_ReportOpen()
	Protected iXml.i, iDlg.i, iWin.i, iEdit.i, iCopy.i, iFolder.i, iClose.i, iEvent.i, bDone.b, iX.i, iY.i, sDir.s, sText.s, iAt.i

	iXml = iZC_DlgLang_CatchXML(#PB_Any, ?ZCReportXmlStart, ?ZCReportXmlEnd - ?ZCReportXmlStart)	; the texts in the IDE's language

	If iXml = 0 Or XMLStatus(iXml) <> #PB_XML_Success

		If iXml
			MessageRequester("Report a Problem", "ZC_Report.xml error: " + XMLError(iXml), #PB_MessageRequester_Error)
			FreeXML(iXml)
		EndIf

		ProcedureReturn
	EndIf

	iDlg = CreateDialog(#PB_Any)

	If iDlg = 0 Or OpenXMLDialog(iDlg, iXml, "report", #PB_Ignore, #PB_Ignore, #PB_Ignore, #PB_Ignore, WindowID(#WINDOW_Main)) = 0

		If iDlg
			MessageRequester("Report a Problem", "Dialog error: " + DialogError(iDlg), #PB_MessageRequester_Error)
			FreeDialog(iDlg)
		EndIf

		FreeXML(iXml)
		ProcedureReturn
	EndIf

	iWin	= DialogWindow(iDlg)
	iEdit	= DialogGadget(iDlg, "EdtReport")
	iCopy	= DialogGadget(iDlg, "BtnCopy")
	iFolder	= DialogGadget(iDlg, "BtnFolder")
	iClose	= DialogGadget(iDlg, "BtnClose")
	SetWindowTitle(iWin, GetWindowTitle(iWin) + "  v" + #ZC_Ver_Report$ + #ZC_BuildKind$)	; the version in the title bar

	; in the middle of the IDE
	iX = WindowX(#WINDOW_Main) + (WindowWidth(#WINDOW_Main)  - WindowWidth(iWin)) / 2
	iY = WindowY(#WINDOW_Main) + (WindowHeight(#WINDOW_Main) - WindowHeight(iWin)) / 3
	ResizeWindow(iWin, iX, iY, #PB_Ignore, #PB_Ignore)

	SetGadgetFont(iEdit, FontID(#FONT_Editor))		; the editor's (fixed width) font: the columns line up
	sText = sZC_Report_Text()
	SetGadgetText(iEdit, sText)
	SetActiveGadget(iEdit)

	CompilerIf #CompileWindows
		iAt = FindString(sText, "time?)" + #LF$)							; the cursor on the empty line under "What happened:"

		If iAt
			iAt + Len("time?)")											; (0-based: just after the line's end)
			SendMessage_(GadgetID(iEdit), #EM_SETSEL, iAt, iAt)
		EndIf
	CompilerEndIf

	AddKeyboardShortcut(iWin, #PB_Shortcut_Escape, 1)
	DisableWindow(#WINDOW_Main, #True)

	Repeat
		iEvent = WaitWindowEvent()

		If EventWindow() <> iWin
			DispatchEvent(iEvent)		; the rest of the IDE (debugger, timers) carries on as normal
			Continue
		EndIf

		Select iEvent

			Case #PB_Event_CloseWindow
				bDone = #True

			Case #PB_Event_Menu

				If EventMenu() = 1		; Esc
					bDone = #True
				EndIf

			Case #PB_Event_Gadget

				Select EventGadget()

					Case iCopy
						SetClipboardText(GetGadgetText(iEdit))
						SetGadgetText(iCopy, sZC_Tr("Copied"))

					Case iFolder
						sDir = GetPathPart(PreferencesFile$)

						CompilerIf #CompileWindows
							RunProgram(sDir)
						CompilerElseIf #CompileMac
							RunProgram("open", #DQUOTE$ + sDir + #DQUOTE$, "")
						CompilerElse
							RunProgram("xdg-open", #DQUOTE$ + sDir + #DQUOTE$, "")
						CompilerEndIf

					Case iClose
						bDone = #True

				EndSelect

		EndSelect

	Until bDone

	DisableWindow(#WINDOW_Main, #False)
	FreeDialog(iDlg)
	FreeXML(iXml)
	SetActiveWindow(#WINDOW_Main)
EndProcedure

DataSection
	ZCReportXmlStart:
	IncludeBinary #PB_Compiler_FilePath + "ZC_Report.xml"
	ZCReportXmlEnd:
EndDataSection
