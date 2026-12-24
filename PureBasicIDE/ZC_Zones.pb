; --------------------------------------------------------------------------------------------
;  [ZC-Licence] Copyright (c) 2026 Zeb (github.com/sZebuddi). Written by Zeb & Claude.
;  Part of an unofficial modified PureBasic IDE. Licensed under the GNU GPL v3 -
;  see LICENSE in the project root. Not made or supported by Fantaisie Software.
;  [ZC-Credit] Extra term (GPL v3 s.7b): keep the Zeb & Claude credit - see ZC-NOTICE.txt.
; --------------------------------------------------------------------------------------------
; [ZC-LogZone] New file - not part of the official PureBasic source. Added by Zeb & Claude.
; Last updated:	2026-11-22 22:30 UK ([ZC-LintView] version 2: the log's place is #ZC_LogUnit - the Linter notes + log pair, or the log alone); 2026-11-05
;
; Slot docking, step 2: the zones of the main window.
;
;   Bottom : under the editor - the error log's usual place (#GADGET_LogSplitter)
;   Left   : at the window's left edge
;   Right  : at the window's right edge
;
; The Variable panel (VariableViewer.pb, [ZC-VarSide]) and the error log can each go Left or
; Right (Preferences > ToolsPanel). When both are on the same side they share one column: the
; Variable panel on top, the log below, with a bar between them to drag. Alone on a side, the
; log gets its own column, with its own bar to drag for its width.
;
; How the log leaves the bottom: the IDE already swaps gadgets in and out of its splitters to
; hide the log (ErrorLog_Hide puts #GADGET_LogDummy in place of the source container). Here the
; log is hidden that way first, then swapped out of #GADGET_LogSplitter for a dummy of its own
; (iZCLogDummy), so it is a plain gadget of the main window that ResizeMainWindow() can place.
; Putting it back is the same swap the other way. ErrorLogVisible keeps meaning "the bottom log
; is shown"; giZCSideLogShown says whether the log is shown on a side.
;
; Dragging a bar only moves the bar; the panels are resized once when the mouse button is let go.
; --------------------------------------------------------------------------------------------

Global iZCLogDummy.i		; [ZC-LogZone] takes the log's place in #GADGET_LogSplitter while it is on a side
Global iZCLogBar.i			; [ZC-LogZone] vertical bar beside the log's own column (drag: width)
Global iZCStackBar.i		; [ZC-LogZone] horizontal bar between the Variable panel and the log (drag: height)
Global iZCZonesUsed.i		; [ZC-LogZone] width taken at the left edge (the editor starts after it)
Global iZCZoneDrag.i		; [ZC-LogZone] 0 = no drag, 1 = log bar, 2 = stack bar
Global iZCZoneDragStart.i	; [ZC-LogZone] width / height when the drag started
Global iZCZoneDragMouse.i	; [ZC-LogZone] desktop mouse X / Y when the drag started
Global iZCZoneDragBarPos.i	; [ZC-LogZone] bar X / Y when the drag started
Global iZCZoneDragValue.i	; [ZC-LogZone] width / height the bar is at now
Global iZCZoneMaxW.i		; [ZC-LogZone] room there was for the log column at the last layout (drag limit)
Global iZCZoneMaxH.i		; [ZC-LogZone] height of the shared column at the last layout (drag limit)


Procedure ZC_Zones_DrawBar(iBar.i, bVertical.i)	; [ZC-LogZone] paint a bar like the Variable panel's one
	Protected lBack.l = RGB(212, 212, 212)
	Protected lEdge.l = RGB(150, 150, 150)

	If IsGadget(iBar) = 0
		ProcedureReturn
	EndIf

	CompilerIf #CompileWindows

		If DarkMode::IsEnabled()
			lBack = DarkMode::#BackColor
			lEdge = DarkMode::#BorderColor
		Else
			lBack = GetSysColor_(#COLOR_BTNFACE)
		EndIf

	CompilerEndIf

	If StartDrawing(CanvasOutput(iBar))
		Box(0, 0, OutputWidth(), OutputHeight(), lBack)

		If bVertical
			Box(OutputWidth() / 2 - 1,	0,							2,				OutputHeight(),	lEdge)
		Else
			Box(0,						OutputHeight() / 2 - 1,		OutputWidth(),	2,				lEdge)
		EndIf

		StopDrawing()
	EndIf

EndProcedure


Procedure ZC_Zones_BarEvent()	; [ZC-LogZone] drag the log bar (width) or the stack bar (height)
	Protected iBar.i = EventGadget()
	Protected iMove.i, iValue.i

	Select EventType()

		Case #PB_EventType_LeftButtonDown

			If iBar = iZCLogBar
				iZCZoneDrag			= 1
				iZCZoneDragStart	= giZCLogWidth
				iZCZoneDragMouse	= DesktopMouseX()
				iZCZoneDragBarPos	= GadgetX(iBar)
			Else
				iZCZoneDrag			= 2
				iZCZoneDragStart	= giZCLogHeight
				iZCZoneDragMouse	= DesktopMouseY()
				iZCZoneDragBarPos	= GadgetY(iBar)
			EndIf

			iZCZoneDragValue = iZCZoneDragStart

		Case #PB_EventType_MouseMove

			If iZCZoneDrag = 1
				iMove = DesktopUnscaledX(DesktopMouseX() - iZCZoneDragMouse)

				If giZCLogZone = 2	; log on the right: dragging left widens it
					iValue = iZCZoneDragStart - iMove
				Else
					iValue = iZCZoneDragStart + iMove
				EndIf

				If iValue > iZCZoneMaxW
					iValue = iZCZoneMaxW
				EndIf

				If iValue < 150
					iValue = 150
				EndIf

				If iValue <> iZCZoneDragValue

					If giZCLogZone = 2
						ResizeGadget(iBar, iZCZoneDragBarPos - (iValue - iZCZoneDragStart), #PB_Ignore, #PB_Ignore, #PB_Ignore)
					Else
						ResizeGadget(iBar, iZCZoneDragBarPos + (iValue - iZCZoneDragStart), #PB_Ignore, #PB_Ignore, #PB_Ignore)
					EndIf

					iZCZoneDragValue = iValue
				EndIf

			ElseIf iZCZoneDrag = 2
				iMove	= DesktopUnscaledY(DesktopMouseY() - iZCZoneDragMouse)
				iValue	= iZCZoneDragStart - iMove	; dragging up makes the log taller

				If iValue > iZCZoneMaxH - 150	; leave the Variable panel at least 150
					iValue = iZCZoneMaxH - 150
				EndIf

				If iValue < 60
					iValue = 60
				EndIf

				If iValue <> iZCZoneDragValue
					ResizeGadget(iBar, #PB_Ignore, iZCZoneDragBarPos - (iValue - iZCZoneDragStart), #PB_Ignore, #PB_Ignore)
					iZCZoneDragValue = iValue
				EndIf

			EndIf

		Case #PB_EventType_LeftButtonUp

			If iZCZoneDrag = 1
				giZCLogWidth = iZCZoneDragValue
			ElseIf iZCZoneDrag = 2
				giZCLogHeight = iZCZoneDragValue
			EndIf

			If iZCZoneDrag
				iZCZoneDrag = 0
				ResizeMainWindow()	; now resize everything once
			EndIf

	EndSelect

EndProcedure


Procedure ZC_Zones_Create()	; [ZC-LogZone] called once by CreateGUI() (main window gadget list open, after the log splitter)

	iZCLogDummy = ContainerGadget(#PB_Any, 0, 0, 0, 0)
	CloseGadgetList()
	HideGadget(iZCLogDummy, #True)

	iZCLogBar = CanvasGadget(#PB_Any, 0, 0, 0, 0)
	SetGadgetAttribute(iZCLogBar, #PB_Canvas_Cursor, #PB_Cursor_LeftRight)
	HideGadget(iZCLogBar, #True)

	iZCStackBar = CanvasGadget(#PB_Any, 0, 0, 0, 0)
	SetGadgetAttribute(iZCStackBar, #PB_Canvas_Cursor, #PB_Cursor_UpDown)
	HideGadget(iZCStackBar, #True)

	BindGadgetEvent(iZCLogBar,		@ZC_Zones_BarEvent())
	BindGadgetEvent(iZCStackBar,	@ZC_Zones_BarEvent())

	If giZCLogZone	; the log is on a side from the start (Preferences): take it out now (no source yet, so no sync)
		ZC_LogZone_Set(giZCLogZone, #False)
	EndIf

EndProcedure


; [ZC-LogZone] put the log in a zone: 0 = bottom, 1 = left, 2 = right.
; bSync: show / hide it as the current source wants (not at start-up: there is no source yet).
Procedure ZC_LogZone_Set(iZone.i, bSync.i = #True)

	If iZone < 0 Or iZone > 2
		iZone = 0
	EndIf

	If iZone <> 0 And giZCLogSide = #False	; bottom -> side
		ErrorLog_Hide()	; the usual bottom hide (giZCLogSide is still #False here)
		SetGadgetAttribute(#GADGET_LogSplitter, #PB_Splitter_SecondGadget, iZCLogDummy)
		HideGadget(#ZC_LogUnit, #True)	; [ZC-LintView] #ZC_LogUnit (was #GADGET_ErrorLog)
		giZCLogSide		= #True
		giZCSideLogShown	= #False
		giZCLogZone		= iZone

		If bSync
			ErrorLog_SyncState(#True)	; shows it on the side if this source wants the log
		EndIf

	ElseIf iZone = 0 And giZCLogSide		; side -> bottom
		HideGadget(iZCLogBar,	#True)
		HideGadget(iZCStackBar,	#True)
		SetGadgetAttribute(#GADGET_LogSplitter, #PB_Splitter_SecondGadget, #ZC_LogUnit)	; [ZC-LintView] #ZC_LogUnit (was #GADGET_ErrorLog)
		HideGadget(#ZC_LogUnit, #False)	; back in the (still hidden) splitter [ZC-LintView] #ZC_LogUnit (was #GADGET_ErrorLog)
		giZCLogSide		= #False
		giZCSideLogShown	= #False
		giZCLogZone		= 0

		If bSync
			ErrorLog_SyncState(#True)	; shows it at the bottom if this source wants the log
		Else
			ResizeMainWindow()
		EndIf

	Else								; same place, or one side to the other
		giZCLogZone = iZone
		ResizeMainWindow()
	EndIf

EndProcedure


; [ZC-LogZone] ResizeMainWindow(): lay out the side zones (Variable panel, log on a side) in the
; editor area, return the width left for the editor (iZC_Zones_Used() says how far it moves right)
Procedure.i iZC_Zones_Layout(iLeft.i, iTop.i, iWidth.i, iHeight.i)
	Protected iLogSide.i, iBar.i, iCol.i, iColX.i, iVarH.i, iLogH.i, iLeftOver.i

	iZCZonesUsed	= 0
	iBar			= DesktopScaledX(5)

	If giZCLogSide And giZCSideLogShown

		If iWidth >= DesktopScaledX(360)
			iLogSide = giZCLogZone						; 1 = left, 2 = right
		Else
			ResizeGadget(#ZC_LogUnit, 0, 0, 0, 0)	; window far too small: out of the way [ZC-LintView] #ZC_LogUnit (was #GADGET_ErrorLog)
		EndIf

	EndIf

	; ---- the log shares the Variable panel's column: panel on top, bar, log below
	If iLogSide And iZCVarDebugWin And iLogSide = giZCVarDockSide + 1
		HideGadget(iZCLogBar, #True)
		iZCZoneMaxH	= iHeight
		iLogH		= giZCLogHeight

		If iLogH > iHeight - 150 - iBar
			iLogH = iHeight - 150 - iBar
		EndIf

		If iLogH < 60
			iLogH = 60
		EndIf

		iVarH		= iHeight - iLogH - iBar
		iLeftOver	= iZC_VarDock_Layout(iLeft, iTop, iWidth, iVarH)
		iCol		= iWidth - iLeftOver	; panel + its bar

		If iLogSide = 1
			iColX = iLeft
		Else
			iColX = iLeft + iLeftOver
		EndIf

		ResizeGadget(iZCStackBar,		iColX,	iTop + iVarH,			iCol,	iBar)
		ResizeGadget(#ZC_LogUnit,	iColX,	iTop + iVarH + iBar,	iCol,	iLogH)	; [ZC-LintView] #ZC_LogUnit (was #GADGET_ErrorLog)
		HideGadget(iZCStackBar, #False)
		ZC_Zones_DrawBar(iZCStackBar, #False)
		iZCZonesUsed = iZC_VarDock_Used()
		ProcedureReturn iLeftOver
	EndIf

	HideGadget(iZCStackBar, #True)

	; ---- the log in its own column at the window edge, then the Variable panel (if shown) inside it
	If iLogSide
		iCol		= giZCLogWidth
		iZCZoneMaxW	= iWidth - DesktopScaledX(200) - iBar	; leave the editor at least 200

		If iCol > iZCZoneMaxW
			iCol = iZCZoneMaxW
		EndIf

		If iCol < 150
			iCol = 150
		EndIf

		If iLogSide = 1
			ResizeGadget(#ZC_LogUnit,	iLeft,			iTop,	iCol,	iHeight)	; [ZC-LintView] #ZC_LogUnit (was #GADGET_ErrorLog)
			ResizeGadget(iZCLogBar,			iLeft + iCol,	iTop,	iBar,	iHeight)
			iLeft			+ iCol + iBar
			iZCZonesUsed	= iCol + iBar
		Else
			ResizeGadget(#ZC_LogUnit,	iLeft + iWidth - iCol,			iTop,	iCol,	iHeight)	; [ZC-LintView] #ZC_LogUnit (was #GADGET_ErrorLog)
			ResizeGadget(iZCLogBar,			iLeft + iWidth - iCol - iBar,	iTop,	iBar,	iHeight)
		EndIf

		iWidth - iCol - iBar
		HideGadget(iZCLogBar, #False)
		ZC_Zones_DrawBar(iZCLogBar, #True)
	Else
		HideGadget(iZCLogBar, #True)
	EndIf

	iLeftOver		= iZC_VarDock_Layout(iLeft, iTop, iWidth, iHeight)
	iZCZonesUsed	+ iZC_VarDock_Used()
	ProcedureReturn iLeftOver
EndProcedure


Procedure.i iZC_Zones_Used()	; [ZC-LogZone] ResizeMainWindow() moves the editor right by this much
	ProcedureReturn iZCZonesUsed
EndProcedure
