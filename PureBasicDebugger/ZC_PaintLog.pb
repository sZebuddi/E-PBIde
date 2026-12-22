; --------------------------------------------------------------------------------------------
;  [ZC-Licence] Copyright (c) 2026 Zeb (github.com/sZebuddi). Written by Zeb & Claude.
;  Part of an unofficial modified PureBasic IDE. Licensed under the GNU GPL v3 -
;  see LICENSE in the project root. Not made or supported by Fantaisie Software.
;  [ZC-Credit] Extra term (GPL v3 s.7b): keep the Zeb & Claude credit - see ZC-NOTICE.txt.
; --------------------------------------------------------------------------------------------
;  [ZC-PaintLog] ZC_PaintLog.pb  -  Zeb & Claude  -  last updated 13/11/2026
;  Windows only, debugger only. A log to find out why a window goes blank while it is dragged.
;  - every WM_SETREDRAW sent to any window of the debugger (a "redraw off" left on blanks a gadget)
;  - when a move / size starts: a snapshot of the window and all its gadgets (visible, waiting paint)
;  - during the move / size: every message the debugger's windows get, with the time in ms
;  Written to ZC_PaintLog.txt in the temp folder when the move / size ends (each move appended).
;  Switch it off with #ZC_PaintLog = 0 (or take the XIncludeFile out) when done.
; --------------------------------------------------------------------------------------------

CompilerIf Defined(ZC_PaintLog, #PB_Constant) = 0
	#ZC_PaintLog	= 0		;[ZC-PaintLog] off (was 1) - the log did its job
CompilerEndIf

CompilerIf #CompileWindows And #ZC_PaintLog

	#ZC_PL_MaxLines	= 8000		;lines kept per move, so a stuck loop can't eat the memory

	Global hZCPLGetMsg.i, hZCPLCall.i, bZCPLMoving.b, iZCPLStart.i, iZCPLLines.i
	Global iZCPLPaints.i, iZCPLPosted.i, iZCPLSent.i
	Global NewList sZCPLLine.s()

	;CWPSTRUCT laid out as in C (the message is padded to 8 bytes on x64)
	Structure ZC_PL_CWP Align #PB_Structure_AlignC
		lParam.i
		wParam.i
		message.l
		hwnd.i
	EndStructure

	Procedure.s sZC_PL_Class(hWnd.i)
		Protected sClass.s = Space(64)

		GetClassName_(hWnd, @sClass, 64)
		ProcedureReturn sClass + " $" + Hex(hWnd) + " id " + Str(GetDlgCtrlID_(hWnd))
	EndProcedure

	Procedure.s sZC_PL_MsgName(iMsg.i)

		Select iMsg
			Case $0003	:	ProcedureReturn "WM_MOVE"
			Case $0005	:	ProcedureReturn "WM_SIZE"
			Case $000B	:	ProcedureReturn "WM_SETREDRAW"
			Case $000F	:	ProcedureReturn "WM_PAINT"
			Case $0014	:	ProcedureReturn "WM_ERASEBKGND"
			Case $0046	:	ProcedureReturn "WM_WINDOWPOSCHANGING"
			Case $0047	:	ProcedureReturn "WM_WINDOWPOSCHANGED"
			Case $004E	:	ProcedureReturn "WM_NOTIFY"
			Case $0085	:	ProcedureReturn "WM_NCPAINT"
			Case $00A0	:	ProcedureReturn "WM_NCMOUSEMOVE"
			Case $0113	:	ProcedureReturn "WM_TIMER"
			Case $0118	:	ProcedureReturn "WM_SYSTIMER"
			Case $0200	:	ProcedureReturn "WM_MOUSEMOVE"
			Case $0216	:	ProcedureReturn "WM_MOVING"
			Case $0214	:	ProcedureReturn "WM_SIZING"
			Case $0231	:	ProcedureReturn "WM_ENTERSIZEMOVE"
			Case $0232	:	ProcedureReturn "WM_EXITSIZEMOVE"
			Case $0318	:	ProcedureReturn "WM_PRINTCLIENT"
		EndSelect

		If iMsg >= $0400 And iMsg < $8000
			ProcedureReturn "WM_USER+" + Str(iMsg - $0400)
		ElseIf iMsg >= $8000 And iMsg < $C000
			ProcedureReturn "WM_APP+" + Str(iMsg - $8000)
		EndIf

		ProcedureReturn "$" + RSet(Hex(iMsg), 4, "0")
	EndProcedure

	Procedure ZC_PL_Add(sText.s)

		If iZCPLLines < #ZC_PL_MaxLines
			AddElement(sZCPLLine())
			sZCPLLine()	= RSet(Str(ElapsedMilliseconds() - iZCPLStart), 6) + #TAB$ + sText
			iZCPLLines + 1
		EndIf

	EndProcedure

	;one line for each gadget: visible or not, and whether it has a paint still waiting
	Procedure.i iZC_PL_EnumChild(hWnd.i, lParam.i)
		Protected rc.RECT, sWait.s = "-"

		If GetUpdateRect_(hWnd, @rc, #False)
			sWait = "WAITING " + Str(rc\left) + "," + Str(rc\top) + "-" + Str(rc\right) + "," + Str(rc\bottom)
		EndIf

		ZC_PL_Add("  child " + sZC_PL_Class(hWnd) + "  style-visible " + Str(Bool(GetWindowLongPtr_(hWnd, #GWL_STYLE) & #WS_VISIBLE)) + "  shown " + Str(IsWindowVisible_(hWnd)) + "  paint " + sWait)
		ProcedureReturn #True
	EndProcedure

	Procedure ZC_PL_Snapshot(hRoot.i)
		Protected rc.RECT, sWait.s = "-"

		If GetUpdateRect_(hRoot, @rc, #False)
			sWait = "WAITING " + Str(rc\left) + "," + Str(rc\top) + "-" + Str(rc\right) + "," + Str(rc\bottom)
		EndIf

		ZC_PL_Add("SNAPSHOT window " + sZC_PL_Class(hRoot) + "  paint " + sWait)
		EnumChildWindows_(hRoot, @iZC_PL_EnumChild(), 0)
	EndProcedure

	Procedure ZC_PL_Write()
		Protected iFile.i

		iFile	= OpenFile(#PB_Any, GetTemporaryDirectory() + "ZC_PaintLog.txt", #PB_File_Append)

		If iFile

			WriteStringN(iFile, "==== move / size  " + FormatDate("%dd/%mm/%yyyy %hh:%ii:%ss", Date()) + "  lines " + Str(iZCPLLines) + "  WM_PAINT got " + Str(iZCPLPaints) + "  posted " + Str(iZCPLPosted) + "  sent " + Str(iZCPLSent))

			ForEach sZCPLLine()
				WriteStringN(iFile, sZCPLLine())
			Next

			WriteStringN(iFile, "")
			CloseFile(iFile)

		EndIf

		ClearList(sZCPLLine())
		iZCPLLines	= 0
	EndProcedure

	;messages taken from the queue (posted ones, WM_PAINT, WM_TIMER, mouse...)
	Procedure.i iZC_PL_GetMsgHook(nCode.l, wParam.i, lParam.i)
		Protected *msg.MSG = lParam

		If nCode >= 0 And bZCPLMoving And wParam = #PM_REMOVE And *msg

			If *msg\message = #WM_PAINT
				iZCPLPaints + 1
			Else
				iZCPLPosted + 1
			EndIf

			ZC_PL_Add("got  " + LSet(sZC_PL_MsgName(*msg\message), 22) + #TAB$ + sZC_PL_Class(*msg\hwnd) + "  w $" + Hex(*msg\wParam) + "  l $" + Hex(*msg\lParam))

		EndIf

		ProcedureReturn CallNextHookEx_(hZCPLGetMsg, nCode, wParam, lParam)
	EndProcedure

	;messages sent straight to a window (SendMessage, SetWindowPos, RedrawWindow...)
	Procedure.i iZC_PL_CallHook(nCode.l, wParam.i, lParam.i)
		Protected *cwp.ZC_PL_CWP = lParam

		If nCode >= 0 And *cwp

			Select *cwp\message

				Case $0231		;WM_ENTERSIZEMOVE: start logging
					;the WM_SETREDRAW lines from before the move are kept
					iZCPLPaints	= 0
					iZCPLPosted	= 0
					iZCPLSent	= 0
					iZCPLStart	= ElapsedMilliseconds()
					ZC_PL_Add("ENTERSIZEMOVE " + sZC_PL_Class(*cwp\hwnd))
					ZC_PL_Snapshot(*cwp\hwnd)
					bZCPLMoving	= #True

				Case $0232		;WM_EXITSIZEMOVE: write it out
					ZC_PL_Add("EXITSIZEMOVE " + sZC_PL_Class(*cwp\hwnd))
					ZC_PL_Snapshot(*cwp\hwnd)
					bZCPLMoving	= #False
					ZC_PL_Write()

				Case #WM_SETREDRAW	;always logged (also outside a move), written with the next move

					If bZCPLMoving = #False And iZCPLLines = 0
						iZCPLStart	= ElapsedMilliseconds()
					EndIf

					If bZCPLMoving = #False And ListSize(sZCPLLine()) >= 200	;only the last 200 from before a move
						FirstElement(sZCPLLine())
						DeleteElement(sZCPLLine())
						iZCPLLines - 1
						LastElement(sZCPLLine())
					EndIf


					ZC_PL_Add("SETREDRAW " + Str(*cwp\wParam) + "  " + sZC_PL_Class(*cwp\hwnd))

				Default

					If bZCPLMoving
						iZCPLSent + 1
						ZC_PL_Add("sent " + LSet(sZC_PL_MsgName(*cwp\message), 22) + #TAB$ + sZC_PL_Class(*cwp\hwnd) + "  w $" + Hex(*cwp\wParam) + "  l $" + Hex(*cwp\lParam))
					EndIf

			EndSelect

		EndIf

		ProcedureReturn CallNextHookEx_(hZCPLCall, nCode, wParam, lParam)
	EndProcedure

	Procedure ZC_PL_Start()
		hZCPLGetMsg	= SetWindowsHookEx_(#WH_GETMESSAGE, @iZC_PL_GetMsgHook(), 0, GetCurrentThreadId_())
		hZCPLCall	= SetWindowsHookEx_(#WH_CALLWNDPROC, @iZC_PL_CallHook(), 0, GetCurrentThreadId_())
	EndProcedure

	Procedure ZC_PL_Stop()

		If hZCPLGetMsg
			UnhookWindowsHookEx_(hZCPLGetMsg)
			hZCPLGetMsg	= 0
		EndIf

		If hZCPLCall
			UnhookWindowsHookEx_(hZCPLCall)
			hZCPLCall	= 0
		EndIf

		FreeList(sZCPLLine())
	EndProcedure

CompilerElse

	Macro ZC_PL_Start()
	EndMacro

	Macro ZC_PL_Stop()
	EndMacro

CompilerEndIf
