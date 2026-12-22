; --------------------------------------------------------------------------------------------
;  [ZC-Licence] Copyright (c) 2026 Zeb (github.com/sZebuddi). Written by Zeb & Claude.
;  Part of an unofficial modified PureBasic IDE. Licensed under the GNU GPL v3 -
;  see LICENSE in the project root. Not made or supported by Fantaisie Software.
;  [ZC-Credit] Extra term (GPL v3 s.7b): keep the Zeb & Claude credit - see ZC-NOTICE.txt.
; --------------------------------------------------------------------------------------------
; =============================================================
; DarkModeProbe.pb
; [ZC-DarkFix3] Added by Zeb & Claude
; Last updated:	2026-10-17
; Opens an InputRequester and writes what that window is made of
; (window classes, styles, and what DarkMode did to each part) into
; DarkModeProbe.log next to this source. Just close the requester.
; =============================================================

EnableExplicit

DarkModeEnable()

Global iLogFile.i
Global iProbeWin.i
Global bLogged.b

Procedure.s sClassOf(hWnd.i)
	Protected sClass.s = Space(256)

	GetClassName_(hWnd, @sClass, 256)
	ProcedureReturn sClass
EndProcedure

Procedure.s sTextOf(hWnd.i)
	Protected sText.s = Space(256)

	GetWindowText_(hWnd, @sText, 256)
	ProcedureReturn sText
EndProcedure

; one line per window: class, styles, id, text, and the DarkMode properties on it
Procedure LogWindow(hWnd.i, sIndent.s)
	WriteStringN(iLogFile, sIndent + "Class: " + sClassOf(hWnd)																	+
		"   Style: $"	+ Hex(GetWindowLong_(hWnd, #GWL_STYLE) & $FFFFFFFF)															+
		"   ExStyle: $"	+ Hex(GetWindowLong_(hWnd, #GWL_EXSTYLE) & $FFFFFFFF)														+
		"   ID: "		+ Str(GetDlgCtrlID_(hWnd))																						+
		"   Text: '"	+ sTextOf(hWnd) + "'"																							+
		"   DM_Old: "	+ Str(Bool(GetProp_(hWnd, "DM_Old")))																			+
		"   DM_Kind: "	+ Str(GetProp_(hWnd, "DM_Kind"))																				+
		"   DM_Dialog: "	+ Str(GetProp_(hWnd, "DM_Dialog"))																			+
		"   DM_Root: "	+ Str(GetProp_(hWnd, "DM_Root")))
EndProcedure

Procedure ProbeChild(hWnd.i, lParam.i)
	LogWindow(hWnd, "    ")
	ProcedureReturn #True
EndProcedure

; runs while the requester is open (a timer still fires in its message loop)
Procedure ProbeTimer(hWnd.i, uMsg.i, idEvent.i, dwTime.i)
	Protected hTop.i = GetForegroundWindow_()

	If bLogged = #False And hTop And hTop <> WindowID(iProbeWin)
		bLogged = #True
		KillTimer_(0, idEvent)

		WriteStringN(iLogFile, "InputRequester window:")
		LogWindow(hTop, "  ")
		WriteStringN(iLogFile, "  its controls:")
		EnumChildWindows_(hTop, @ProbeChild(), 0)
		WriteStringN(iLogFile, "")
		FlushFileBuffers(iLogFile)
	EndIf

EndProcedure

iLogFile = CreateFile(#PB_Any, #PB_Compiler_FilePath + "DarkModeProbe.log")

If iLogFile
	WriteStringN(iLogFile, "DarkModeProbe  " + FormatDate("%yyyy-%mm-%dd %hh:%ii:%ss", Date()))
	WriteStringN(iLogFile, "")

	iProbeWin = OpenWindow(#PB_Any, 0, 0, 300, 120, "DarkMode probe", #PB_Window_SystemMenu | #PB_Window_ScreenCentered)

	If iProbeWin
		SetTimer_(0, 0, 500, @ProbeTimer())
		InputRequester("DarkMode probe", "Type something:", "default text")
		CloseWindow(iProbeWin)
	EndIf

	CloseFile(iLogFile)
	MessageRequester("DarkMode probe", "Done - the log is DarkModeProbe.log next to this source.")
EndIf
