; --------------------------------------------------------------------------------------------
;  [ZC-Licence] Copyright (c) 2026 Zeb (github.com/sZebuddi). Written by Zeb & Claude.
;  Part of an unofficial modified PureBasic IDE. Licensed under the GNU GPL v3 -
;  see LICENSE in the project root. Not made or supported by Fantaisie Software.
;  [ZC-Credit] Extra term (GPL v3 s.7b): keep the Zeb & Claude credit - see ZC-NOTICE.txt.
; --------------------------------------------------------------------------------------------
;  [ZC-Tools] New file - added by Zeb & Claude, 2026-11-10
;  Last updated : 14/11/2026 11:00 UK   (version 4 - [ZC-VerTitle] its version in the title: "Flow Chart  v5  (tool v4)"; version 3 - [ZC-FlowWord] opens on the procedure named by %WORD, the word at the cursor)
;
;  ZC_FlowChart - E-PBIde's Tools > Flow Chart as a tool for any PureBasic IDE.
;  The same viewer: the module ZCFlow from ..\PureBasicIDE\ZC_FlowChart.pb (its IDE side is left
;  out because #ZC_Tool is set; this file is the tool's own small IDE side).
;
;  Tools > Configure Tools > New:
;      Command line   : ZC_FlowChart.exe    (in the PureBasic folder's ZC_Tools)
;      Arguments      : "%TEMPFILE" "%FILE" "%WORD"     ([ZC-FlowWord] "%WORD" is optional)
;      Name           : Flow Chart
;      Event to trigger the tool : Menu Or Shortcut
;      [ ] Wait until tool quits      (leave it off: the chart stays open beside the editor)
;      Reload Source : off
;
;  Charts the project (when one is open), or the source with its includes. It opens on the
;  procedure the cursor is in. [ZC-FlowWord] With "%WORD" in the arguments and the cursor on a call
;  (MyProc(...)), it opens on MyProc instead. Refresh (F5) charts it again - on Windows from the editor as it is
;  now (unsaved changes too), elsewhere from the copy it was started with and the files on disk.
;  Double-click / right-click a shape: the IDE shows its line (Windows: with the light blue box).
;  What it can't do from outside the IDE: follow the debugger (E-PBIde's built-in one does).
; --------------------------------------------------------------------------------------------

#ZC_ToolVersion$ = "4"		; [ZC-VerTitle] this tool's version (+ 1 each change), shown in the title after Flow Chart's own

XIncludeFile #PB_Compiler_FilePath + "ZC_ToolShim.pbi"

; [ZC-Tools] ZC_FlowChart.xml names its window #WINDOW_FlowChart (a Runtime constant in the IDE's Common.pb): the same here,
; after #WINDOW_Main (0)
Runtime Enumeration 1
	#WINDOW_FlowChart
EndEnumeration

XIncludeFile #PB_Compiler_FilePath + "../PureBasicIDE/ZC_FlowChart.pb"	; #ZC_Tool is set: the module only

; the source the tool was started for, as it is in the editor now (Windows: read from the IDE's editor;
; WM_GETTEXT is the one text message Windows carries from one program to another), else as it came in
Procedure.s sZC_FlowTool_SourceText()
	Protected sText.s = sZC_Tool_SciText()

	CompilerIf #PB_Compiler_OS = #PB_OS_Windows
		Protected iLength.i, sLive.s

		If hZCToolSci And IsWindow_(hZCToolSci)
			iLength = SendMessage_(hZCToolSci, #WM_GETTEXTLENGTH, 0, 0)

			If iLength > 0
				sLive = Space(iLength + 1)
				SendMessage_(hZCToolSci, #WM_GETTEXT, iLength + 1, @sLive)
				sLive = PeekS(@sLive)

				If sLive <> ""
					sText = sLive
				EndIf

			EndIf

		EndIf

	CompilerEndIf

	ProcedureReturn sText
EndProcedure

; ZCFlow's GetText: #True + the text for the source the tool was started for (it may be unsaved), #False = read the disk
Procedure.i iZC_FlowTool_GetText(sFile.s, *Out.String)

	If (sZCToolFile = "" And sFile = ZCFlow::#Untitled$) Or bZC_Tool_SameFile(sFile, sZCToolFile)
		*Out\s = sZC_FlowTool_SourceText()
		ProcedureReturn #True
	EndIf

	ProcedureReturn #False
EndProcedure

; ZCFlow's Jump: show that line in the IDE, and bring the IDE to the front (as the built-in one does)
Procedure ZC_FlowTool_Jump(sFile.s, iLine.i)

	If sFile = ZCFlow::#Untitled$
		sFile = ""
	EndIf

	ZC_Tool_Goto(sFile, iLine, -5, #True)
EndProcedure

Define sMain.s, sRoot.s, sCursorFile.s, iEvent.i, iWin.i
Define sWord.s = ProgramParameter(2)				; [ZC-FlowWord] %WORD: the word at the cursor - when it names a procedure, the chart opens on that one
NewList sFiles.s()
NewList sOpen.s()

ZCFlow::sTitleTail = "  (tool v" + #ZC_ToolVersion$ + ")"	; [ZC-VerTitle]

If bZC_Tool_Start("Flow Chart")
	sCursorFile = sZCToolFile

	If sCursorFile = ""
		sCursorFile = ZCFlow::#Untitled$
	EndIf

	sMain = sCursorFile

	If IsProject

		ForEach ProjectFiles()

			Select LCase(GetExtensionPart(ProjectFiles()\FileName$))
				Case "pb", "pbi"
					AddElement(sFiles())
					sFiles() = ProjectFiles()\FileName$
			EndSelect

		Next

		sRoot = "Project: " + GetFilePart(sZCToolProject, #PB_FileSystem_NoExtension)
	Else
		sRoot = "Files"
	EndIf

	ZCFlow::SetSelColor(RGB(9, 83, 2))		; Zeb's dark green, as in the IDE
	ZCFlow::Show(sMain, sFiles(), sOpen(), sRoot, sCursorFile, iZCToolLine, #WINDOW_Main, @iZC_FlowTool_GetText(), @ZC_FlowTool_Jump())

	If ZCFlow::bIsOpen()

		If sWord <> ""									; [ZC-FlowWord] on a call: that procedure (Back returns to the one the cursor is in)
			ZCFlow::bShowProc(sWord)
		EndIf

		CompilerIf #PB_Compiler_OS = #PB_OS_Windows		; its own button on the taskbar (its parent window is hidden), so it can't get lost
			iWin = GetActiveWindow()

			If iWin >= 0 And IsWindow(iWin)
				HideWindow(iWin, #True)
				SetWindowLongPtr_(WindowID(iWin), #GWL_EXSTYLE, GetWindowLongPtr_(WindowID(iWin), #GWL_EXSTYLE) | #WS_EX_APPWINDOW)
				HideWindow(iWin, #False)
			EndIf

		CompilerEndIf

		Repeat
			iEvent = WaitWindowEvent()
			ZCFlow::Events(iEvent)
		Until ZCFlow::bIsOpen() = #False

	EndIf

	ZCFlow::FreeAll()								; [ZC-FlowFree] the module's lists, maps and arrays
	ZC_Tool_End()
EndIf

FreeList(sFiles())
FreeList(sOpen())
End

; IDE Options = PureBasic 6.50 beta 5 (Windows - x64)
; Folding = -
; Optimizer
; EnableXP
; DPIAware
; DllProtection
; SharedUCRT
; Executable = C:\Users\Test\AppData\Roaming\PureBasic\PB_Tools\FlowChart\FlowChart.exe
; Compiler = PureBasic 6.50 beta 5 - C Backend (Windows - x64)