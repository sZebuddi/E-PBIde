; --------------------------------------------------------------------------------------------
;  [ZC-Licence] Copyright (c) 2026 Zeb (github.com/sZebuddi). Written by Zeb & Claude.
;  Part of an unofficial modified PureBasic IDE. Licensed under the GNU GPL v3 -
;  see LICENSE in the project root. Not made or supported by Fantaisie Software.
;  [ZC-Credit] Extra term (GPL v3 s.7b): keep the Zeb & Claude credit - see ZC-NOTICE.txt.
; --------------------------------------------------------------------------------------------
;  [ZC-Freeze] New file - added by Zeb & Claude, 2026-12-05
;  Last updated : 05/12/2026 20:30 UK   (version 1)
;
;  The freeze recorder. The main thread notes the step it is on (ZC_FreezeStep(), an integer -
;  no strings shared between threads) and keeps a trail of the last 32 steps. A small watchdog
;  thread asks Windows once a second whether the main window has stopped responding
;  (IsHungAppWindow - the same test that puts "(Not Responding)" in the title). After 5 seconds
;  of that it writes E-PBIde-Freeze.txt in the settings folder: the step it stopped in, the
;  event that started it, how deep in closing tabs it was, and the trail. If the IDE comes back,
;  that is written too. Nothing is written while the IDE works normally.
;
;  Windows only (elsewhere the procedures are empty). Started at the end of the start-up
;  (PureBasic.pb), stopped at shutdown. Steps are set in: PureBasic.pb (the main loop),
;  SourceManagement.pb (closing a tab - RemoveSource()), ZC_Rules.pb (Linter checks).
; --------------------------------------------------------------------------------------------

#ZC_Ver_Freeze$	= "1"		; [ZC-Freeze]

Enumeration ZC_FreezeSteps		; what the main thread is doing (names in sZC_FreezeStepName())
	#ZC_St_None
	#ZC_St_Idle					; waiting for an event (WaitWindowEvent)
	#ZC_St_Event				; handling an event (DispatchEvent)
	#ZC_St_LoopCallback			; EventLoopCallback()
	#ZC_St_CloseStart			; RemoveSource(): closing a tab - FlushEvents()
	#ZC_St_CloseHistory			; edit history (HistoryEvent)
	#ZC_St_CloseTools			; tools run on close
	#ZC_St_CloseProject			; unlinked from the project
	#ZC_St_CloseFree			; the tab freed / removed
	#ZC_St_CloseTabChange		; switched to the next tab (all its updates)
	#ZC_St_CloseEvents			; events after
	#ZC_St_CloseEditor			; the editor freed
	#ZC_St_CloseDone			; closed
	#ZC_St_LintCheck			; the Linter: ZC_Rules_Check()
	#ZC_St_LintPause			; the Linter: typing paused
	#ZC_St_LintLeave			; the Linter: the cursor left the held line
	#ZC_St_LintRefresh			; the Linter: the notes list refreshed
	#ZC_St_Shutdown				; closing the IDE
EndEnumeration

#ZC_FreezeTrail	= 32			; steps kept in the trail

Global giZCFreezeStep.i			; the step now
Global giZCFreezeEvent.i		; the event being handled (and its gadget / menu / type)
Global giZCFreezeGadget.i
Global giZCFreezeMenu.i
Global giZCFreezeType.i
Global giZCFreezeCloseDepth.i	; RemoveSource() calls inside each other (FlushEvents() can close another tab)
Global Dim arr_ZCFreezeTrail.i(#ZC_FreezeTrail - 1)		; the last steps (a ring)
Global Dim arr_ZCFreezeTime.q(#ZC_FreezeTrail - 1)		; ... and when (ElapsedMilliseconds())
Global giZCFreezeTrailPos.i
Global giZCFreezeThread.i, gbZCFreezeStop.b, giZCFreezeHwnd.i
Global gsZCFreezeFile.s			; set once before the thread starts, only read after

Procedure ZC_FreezeStep(iStep.i)		; the main thread: the step it is on now
	Protected iPos.i = giZCFreezeTrailPos

	giZCFreezeStep				= iStep
	arr_ZCFreezeTime(iPos)		= ElapsedMilliseconds()
	arr_ZCFreezeTrail(iPos)		= iStep
	giZCFreezeTrailPos			= (iPos + 1) % #ZC_FreezeTrail
EndProcedure

Procedure.s sZC_FreezeStepName(iStep.i)

	Select iStep
		Case #ZC_St_Idle			: ProcedureReturn "waiting for an event"
		Case #ZC_St_Event			: ProcedureReturn "handling an event"
		Case #ZC_St_LoopCallback	: ProcedureReturn "EventLoopCallback()"
		Case #ZC_St_CloseStart		: ProcedureReturn "closing a tab: FlushEvents()"
		Case #ZC_St_CloseHistory	: ProcedureReturn "closing a tab: edit history"
		Case #ZC_St_CloseTools		: ProcedureReturn "closing a tab: tools run on close"
		Case #ZC_St_CloseProject	: ProcedureReturn "closing a tab: project unlink"
		Case #ZC_St_CloseFree		: ProcedureReturn "closing a tab: free / remove the tab"
		Case #ZC_St_CloseTabChange	: ProcedureReturn "closing a tab: changing to the next tab"
		Case #ZC_St_CloseEvents		: ProcedureReturn "closing a tab: events after"
		Case #ZC_St_CloseEditor		: ProcedureReturn "closing a tab: free the editor"
		Case #ZC_St_CloseDone		: ProcedureReturn "closing a tab: done"
		Case #ZC_St_LintCheck		: ProcedureReturn "Linter: checking the file"
		Case #ZC_St_LintPause		: ProcedureReturn "Linter: typing paused"
		Case #ZC_St_LintLeave		: ProcedureReturn "Linter: cursor left the held line"
		Case #ZC_St_LintRefresh		: ProcedureReturn "Linter: refreshing the notes list"
		Case #ZC_St_Shutdown		: ProcedureReturn "closing the IDE"
	EndSelect

	ProcedureReturn "step " + Str(iStep)
EndProcedure

CompilerIf #CompileWindows

	Prototype.l ZC_ProtoIsHung(hWnd.i)		; user32's IsHungAppWindow (PureBasic has no IsHungAppWindow_())
	Global gpZCIsHung.ZC_ProtoIsHung
	Global giZCFreezeLib.i					; user32.dll - stays open (the watchdog may be calling it when we stop; Windows has user32 loaded anyway)

	Procedure ZC_FreezeWrite(sText.s)
		Protected iFile.i = OpenFile(#PB_Any, gsZCFreezeFile, #PB_File_Append | #PB_UTF8)

		If iFile
			WriteString(iFile, sText)
			CloseFile(iFile)
		EndIf

	EndProcedure

	Procedure ZC_FreezeThread(*Dummy)		; the watchdog
		Protected iHungFor.i, bReported.b, sText.s, iIdx.i, iPos.i, qNow.q, iStep.i

		While gbZCFreezeStop = #False
			Delay(1000)

			If gbZCFreezeStop
				Break
			EndIf

			If giZCFreezeHwnd And gpZCIsHung(giZCFreezeHwnd)
				iHungFor + 1

				If iHungFor = 5 And bReported = #False		; 5 s not answering (Windows says hung after 5 s without messages)
					bReported	= #True
					qNow		= ElapsedMilliseconds()
					iStep		= giZCFreezeStep
					sText		= "---- " + FormatDate("%dd/%mm/%yyyy %hh:%ii:%ss", Date()) + "  E-PBIde " + #ZC_EPBIdeVersion$ + " - not responding for 5 s" + #LF$
					sText + "Stopped in      : " + sZC_FreezeStepName(iStep) + #LF$
					sText + "Event           : " + Str(giZCFreezeEvent) + "  gadget " + Str(giZCFreezeGadget) + "  menu " + Str(giZCFreezeMenu) + "  type " + Str(giZCFreezeType) + #LF$
					sText + "Closing tabs    : " + Str(giZCFreezeCloseDepth) + " deep" + #LF$
					sText + "The last steps (newest last, seconds before now):" + #LF$
					iPos = giZCFreezeTrailPos

					For iIdx = 0 To #ZC_FreezeTrail - 1

						If arr_ZCFreezeTrail(iPos) <> #ZC_St_None
							sText + "  -" + StrF((qNow - arr_ZCFreezeTime(iPos)) / 1000, 2) + " s" + #TAB$ + sZC_FreezeStepName(arr_ZCFreezeTrail(iPos)) + #LF$
						EndIf

						iPos = (iPos + 1) % #ZC_FreezeTrail
					Next

					ZC_FreezeWrite(sText)
				EndIf

			Else

				If bReported		; it came back
					ZC_FreezeWrite("     came back after about " + Str(iHungFor) + " s" + #LF$ + #LF$)
				EndIf

				iHungFor	= 0
				bReported	= #False
			EndIf

		Wend

	EndProcedure

	Procedure ZC_FreezeStart(iWindow.i, sFolder.s)		; at the end of the start-up
		gsZCFreezeFile	= sFolder + "E-PBIde-Freeze.txt"
		giZCFreezeHwnd	= WindowID(iWindow)
		gbZCFreezeStop	= #False

		If giZCFreezeLib = 0
			giZCFreezeLib = OpenLibrary(#PB_Any, "user32.dll")
			If giZCFreezeLib : gpZCIsHung = GetFunction(giZCFreezeLib, "IsHungAppWindow") : EndIf
		EndIf

		If gpZCIsHung = 0
			ProcedureReturn		; (never expected) no way to ask Windows: no watchdog
		EndIf

		If giZCFreezeThread = 0
			giZCFreezeThread = CreateThread(@ZC_FreezeThread(), 0)
		EndIf

	EndProcedure

	Procedure ZC_FreezeStop()		; at shutdown (the thread sees it within a second; ExitProcess_() ends it anyway)
		gbZCFreezeStop	= #True
		giZCFreezeHwnd	= 0
	EndProcedure

CompilerElse

	Procedure ZC_FreezeStart(iWindow.i, sFolder.s)
	EndProcedure

	Procedure ZC_FreezeStop()
	EndProcedure

CompilerEndIf
