; --------------------------------------------------------------------------------------------
;  [ZC-Licence] Copyright (c) 2026 Zeb (github.com/sZebuddi). Written by Zeb & Claude.
;  Part of an unofficial modified PureBasic IDE. Licensed under the GNU GPL v3 -
;  see LICENSE in the project root. Not made or supported by Fantaisie Software.
;  [ZC-Credit] Extra term (GPL v3 s.7b): keep the Zeb & Claude credit - see ZC-NOTICE.txt.
; --------------------------------------------------------------------------------------------
;  [ZC-Progress] New file - added by Zeb & Claude, 10/12/2026
;  Last updated : 10/12/2026 UK   (version 2 [ZC-ProgressBar2] a real bar in the status bar, 1.5 s at the end)
;
;  A progress bar in the status bar while something slow works: the Linter,
;  Find All in the project / a folder, the Find window's counting, Replace in Files.
;    ZC_Progress(what, done, total)	: call it as often as you like (it draws 25 times a second at most);
;									total 0 = the length isn't known: a block that moves along
;    ZC_Progress_Done(what)		: the bar full; it goes by itself 1.5 s later
;    ZC_Progress_Tick()				: from the toolbar's 250 ms timer (ZC_TB_Timer)
;  Main thread only. The modern status bar draws it itself (ZC_SB_Draw()); on the IDE's own status
;  bar it is drawn straight on. Windows only for now.
; --------------------------------------------------------------------------------------------

; where the bar is on a status bar iWidth wide
Procedure ZC_Progress_Bar(iWidth.i, *piX.Integer, *piW.Integer)

	If giZCProgPct >= 0
		*piX\i	= 0
		*piW\i	= iWidth * giZCProgPct / 100
	Else
		*piW\i	= iWidth / 5
		*piX\i	= (ElapsedMilliseconds() % 1500) * (iWidth + *piW\i) / 1500 - *piW\i
	EndIf

EndProcedure

CompilerIf #CompileWindows

	Procedure ZC_Progress_Paint()
		Protected hBar.i, hDC.i, hBrush.i, stRect.RECT, iX.i, iW.i
		ZC_SBLog("Progress_Paint  " + Str(giZCProgState) + "  " + gsZCProgText)	; [ZC-SBLog] added 19/12/2026

		If giZCModern And IsGadget(giZCSB)
			ZC_SB_Draw()
			UpdateWindow_(GadgetID(giZCSB))	; shown now: the job doesn't let Windows do it

		ElseIf IsStatusBar(#STATUSBAR)
			hBar = StatusBarID(#STATUSBAR)

			If giZCProgState <> 1 Or giZCProgPct < 0		; the old bar wiped off first
				InvalidateRect_(hBar, 0, #True)
				UpdateWindow_(hBar)
			EndIf

			If giZCProgState
				hDC = GetDC_(hBar)

				If hDC
					GetClientRect_(hBar, @stRect)
					ZC_Progress_Bar(stRect\right, @iX, @iW)
					stRect\left		= iX
					stRect\right	= iX + iW
					stRect\top		= 0
					stRect\bottom	= DesktopScaledY(3)
					hBrush = CreateSolidBrush_(RGB($2E, $B8, $A6))

					If hBrush
						FillRect_(hDC, @stRect, hBrush)
						DeleteObject_(hBrush)	; cleanup
					EndIf

					ReleaseDC_(hBar, hDC)
				EndIf

			EndIf

		EndIf

	EndProcedure

	Procedure ZC_Progress(sWhat.s, iDone.i, iTotal.i)
		Protected qNow.q = ElapsedMilliseconds()

		If giZCProgState = 1 And qNow - gqZCProgLast < 40
			ProcedureReturn
		EndIf

		giZCProgState	= 1
		gqZCProgLast	= qNow

		If iTotal > 0
			giZCProgPct = iDone * 100 / iTotal

			If giZCProgPct > 100
				giZCProgPct = 100
			ElseIf giZCProgPct < 0
				giZCProgPct = 0
			EndIf

			gsZCProgText = sWhat + "  " + Str(giZCProgPct) + "%"
		Else
			giZCProgPct		= -1
			gsZCProgText	= sWhat + " ..."
		EndIf

		ZC_Progress_Paint()
	EndProcedure

	Procedure ZC_Progress_Done(sWhat.s)	; [ZC-ProgressBar2] + its name
		giZCProgState	= 2
		gsZCProgText	= sWhat + "  100%"
		giZCProgPct		= 100
		gqZCProgLast	= ElapsedMilliseconds()
		ZC_Progress_Paint()
	EndProcedure

	Procedure ZC_Progress_Tick()

		If iZCCountThread And IsThread(iZCCountThread)		; the Find window counting in its thread
			gbZCProgBack = #True
			ZC_Progress(sZC_Tr("Searching"), 0, 0)
			ProcedureReturn
		EndIf

		If gbZCProgBack
			gbZCProgBack = #False
			ZC_Progress_Done(sZC_Tr("Searching"))
		EndIf

		; full long enough, or a job that stopped half-way
		; [ZC-ProgressHold] 19/12/2026 a working bar is only taken off after 10 s without news (one slow step - a big file - took it off mid-job); a full one after 1.5 s
		If (giZCProgState = 2 And ElapsedMilliseconds() - gqZCProgLast >= 1500) Or (giZCProgState = 1 And ElapsedMilliseconds() - gqZCProgLast >= 10000)
			giZCProgState = 0
			ZC_Progress_Paint()
		EndIf

	EndProcedure

CompilerElse

	Procedure ZC_Progress(sWhat.s, iDone.i, iTotal.i)
	EndProcedure

	Procedure ZC_Progress_Done(sWhat.s)
	EndProcedure

	Procedure ZC_Progress_Tick()
	EndProcedure

CompilerEndIf