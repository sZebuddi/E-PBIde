; --------------------------------------------------------------------------------------------
;  [ZC-Licence] Copyright (c) 2026 Zeb (github.com/sZebuddi). Written by Zeb & Claude.
;  Part of an unofficial modified PureBasic IDE. Licensed under the GNU GPL v3 -
;  see LICENSE in the project root. Not made or supported by Fantaisie Software.
;  [ZC-Credit] Extra term (GPL v3 s.7b): keep the Zeb & Claude credit - see ZC-NOTICE.txt.
; --------------------------------------------------------------------------------------------
; =============================================================
; DarkModeProbe2.pb
; [ZC-DarkFix6] Added by Zeb & Claude
; Last updated:	2026-10-17
; Makes a ListIconGadget with grid lines and writes into DarkModeProbe2.log
; (next to this source) what Windows and DarkMode set on it, to find out
; why its grid lines come out white. Closes by itself after a second.
; =============================================================

EnableExplicit

DarkModeEnable()

#LVM_GETEXTENDEDLISTVIEWSTYLE_	= $1037
#LVS_EX_GRIDLINES_				= $0001

Define iLogFile.i
Define iWin.i
Define iList.i
Define hList.i
Define iExStyle.i
Define iEvent.i
Define iStart.i

iLogFile = CreateFile(#PB_Any, #PB_Compiler_FilePath + "DarkModeProbe2.log")

If iLogFile
	WriteStringN(iLogFile, "DarkModeProbe2  " + FormatDate("%yyyy-%mm-%dd %hh:%ii:%ss", Date()))

	iWin = OpenWindow(#PB_Any, 0, 0, 300, 200, "DarkMode probe 2", #PB_Window_SystemMenu | #PB_Window_ScreenCentered)

	If iWin
		iList = ListIconGadget(#PB_Any, 10, 10, 280, 180, "Name", 120, #PB_ListIcon_GridLines)
		AddGadgetItem(iList, -1, "first line")
		AddGadgetItem(iList, -1, "second line")
		hList = GadgetID(iList)

		; straight after creating it
		iExStyle = SendMessage_(hList, #LVM_GETEXTENDEDLISTVIEWSTYLE_, 0, 0)
		WriteStringN(iLogFile, "After ListIconGadget():")
		WriteStringN(iLogFile, "  Windows grid line style on:   " + Str(Bool(iExStyle & #LVS_EX_GRIDLINES_)))
		WriteStringN(iLogFile, "  DM_Grid (our lines):          " + Str(GetProp_(hList, "DM_Grid")))
		WriteStringN(iLogFile, "  DM_Old (DarkMode subclass):   " + Str(Bool(GetProp_(hList, "DM_Old"))))
		WriteStringN(iLogFile, "  DM_ListOld (list subclass):   " + Str(Bool(GetProp_(hList, "DM_ListOld"))))

		; let the posted messages run, then look again
		iStart = ElapsedMilliseconds()

		Repeat
			iEvent = WaitWindowEvent(50)
		Until ElapsedMilliseconds() - iStart > 1000 Or iEvent = #PB_Event_CloseWindow

		iExStyle = SendMessage_(hList, #LVM_GETEXTENDEDLISTVIEWSTYLE_, 0, 0)
		WriteStringN(iLogFile, "One second later:")
		WriteStringN(iLogFile, "  Windows grid line style on:   " + Str(Bool(iExStyle & #LVS_EX_GRIDLINES_)))
		WriteStringN(iLogFile, "  DM_Grid (our lines):          " + Str(GetProp_(hList, "DM_Grid")))
		WriteStringN(iLogFile, "  DM_Old (DarkMode subclass):   " + Str(Bool(GetProp_(hList, "DM_Old"))))
		WriteStringN(iLogFile, "  DM_ListOld (list subclass):   " + Str(Bool(GetProp_(hList, "DM_ListOld"))))
		WriteStringN(iLogFile, "  DarkMode enabled:             " + Str(DarkModeIsEnabled()))

		CloseWindow(iWin)
	EndIf

	CloseFile(iLogFile)
	MessageRequester("DarkMode probe 2", "Done - the log is DarkModeProbe2.log next to this source.")
EndIf
