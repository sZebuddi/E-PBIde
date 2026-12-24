; --------------------------------------------------------------------------------------------
;  [ZC-Licence] Copyright (c) 2026 Zeb (github.com/sZebuddi). Written by Zeb & Claude.
;  Part of an unofficial modified PureBasic IDE. Licensed under the GNU GPL v3 -
;  see LICENSE in the project root. Not made or supported by Fantaisie Software.
;  [ZC-Credit] Extra term (GPL v3 s.7b): keep the Zeb & Claude credit - see ZC-NOTICE.txt.
; --------------------------------------------------------------------------------------------
;  [ZC-ModernStrips] New file - added by Zeb & Claude, 09/12/2026
;  Last updated : 09/12/2026 UK   (version 4 [ZC-ModernTabs] the log strip taken away; the log's tabs flat, the open tab clicked folds / unfolds the log);  09/12/2026 UK   (version 3 [ZC-ModernHead] the panels' own tab rows hidden: a slim header with the open tool's name);  09/12/2026 UK   (version 2 [ZC-ModernLight] the light set when Dark mode is off; , Phase 2 step 7: the tool-window strips)
;
;  The modern look (giZCModern, ZC_Theme.pbi) puts a thin strip down each side of the main window:
;    - on the Tools panel's side: one entry per Tools panel tab (Procedures, Explorer, Templates ...)
;    - on the other side: the log's tabs (Log, Linter, Console, References - with their counts)
;  The names are written up / down the strip. Click an entry: its panel opens on that tab; click the
;  entry that is open: the panel hides (the editor gets the room). The IDE's own ToolsPanel_Show() /
;  ToolsPanel_Hide() and the Show Log menu item do the work, so nothing about the panels changes.
;  The open entry has an accent edge; the strips follow the panels (checked with the toolbar's
;  250 ms timer, drawn again only when something changed).
;  Windows only for now (Linux: the procedures at the end do nothing).
;  ResizeMainWindow() calls iZC_Strips_Layout() / iZC_Strips_LeftUsed(); CreateGUI() ZC_Strips_Create().
; --------------------------------------------------------------------------------------------

CompilerIf #CompileWindows

	Structure ZC_StripEntry
		iSide.i		; 0 = the Tools panel's strip, 1 = the log's strip
		iTab.i		; the tab it opens
		iY.i		; place on its strip (pixels)
		iH.i
	EndStructure

	Global NewList gll_ZCStrip.ZC_StripEntry()	; the entries, made again each time a strip is drawn
	Global giZCStripTools.i						; the Tools panel's strip (canvas)
	Global giZCStripLog.i						; the log's strip (canvas)
	Global giZCStripHotSide.i	= -1			; the entry under the mouse: its strip ...
	Global giZCStripHotTab.i	= -1			; ... and tab, -1 = none
	Global giZCStripLeftUsed.i					; width taken on the left at the last layout (window units)
	Global gsZCStripSig.s						; what the strips showed when last drawn

	; how many entries a strip has, and their names
	Procedure.i iZC_Strip_Count(iSide.i)

		If iSide = 0

			If IsGadget(#GADGET_ToolsPanel)
				ProcedureReturn CountGadgetItems(#GADGET_ToolsPanel)
			EndIf

			ProcedureReturn 0
		EndIf

		CompilerIf #ZC_LogTabs

			If IsGadget(#GADGET_ZCLogTabs)
				ProcedureReturn CountGadgetItems(#GADGET_ZCLogTabs)
			EndIf

		CompilerEndIf

		ProcedureReturn 1
	EndProcedure

	Procedure.s sZC_Strip_Text(iSide.i, iTab.i)

		If iSide = 0
			ProcedureReturn GetGadgetItemText(#GADGET_ToolsPanel, iTab)
		EndIf

		CompilerIf #ZC_LogTabs

			If IsGadget(#GADGET_ZCLogTabs)
				ProcedureReturn GetGadgetItemText(#GADGET_ZCLogTabs, iTab)
			EndIf

		CompilerEndIf

		ProcedureReturn sZC_Tr("Log")
	EndProcedure

	; the open entry of a strip, -1 = its panel is hidden
	Procedure.i iZC_Strip_Open(iSide.i)

		If iSide = 0

			If ToolsPanelVisible And IsGadget(#GADGET_ToolsPanel)
				ProcedureReturn GetGadgetState(#GADGET_ToolsPanel)
			EndIf

			ProcedureReturn -1
		EndIf

		If ErrorLogVisible = 0 And giZCSideLogShown = 0
			ProcedureReturn -1
		EndIf

		CompilerIf #ZC_LogTabs

			If IsGadget(#GADGET_ZCLogTabs)
				ProcedureReturn GetGadgetState(#GADGET_ZCLogTabs)
			EndIf

		CompilerEndIf

		ProcedureReturn 0
	EndProcedure

	; one strip drawn (its entries placed again)
	Procedure ZC_Strip_Draw(iSide.i)
		Protected iCanvas.i, bLeft.i, lBack.l, lHot.l, lOpen.l, lEdge.l, lText.l, lTextDim.l
		Protected iIdx.i, iCount.i, iOpen.i, iY.i, iH.i, iW.i, iPad.i, iTextH.i, sText.s, lColour.l

		If iSide = 0
			iCanvas = giZCStripTools
			bLeft	= Bool(ToolsPanelSide = 1)
		Else
			iCanvas = giZCStripLog
			bLeft	= Bool(ToolsPanelSide = 0)
		EndIf

		If IsGadget(iCanvas) = 0 Or giZCModern = 0
			ProcedureReturn
		EndIf

		lBack		= gstZCTheme\lPanel											; [ZC-ModernLight] the theme's dark or light set (was: Windows' colours when light)
		lHot		= gstZCTheme\lRaised
		lOpen		= iZC_ThemeMix(gstZCTheme\lPanel, gstZCTheme\lRaised, 70)
		lEdge		= gstZCTheme\lBorder
		lText		= gstZCTheme\lText
		lTextDim	= gstZCTheme\lTextDim

		ForEach gll_ZCStrip()

			If gll_ZCStrip()\iSide = iSide
				DeleteElement(gll_ZCStrip())
			EndIf

		Next

		iCount	= iZC_Strip_Count(iSide)
		iOpen	= iZC_Strip_Open(iSide)
		iPad	= DesktopScaledY(10)

		If StartDrawing(CanvasOutput(iCanvas))
			iW = OutputWidth()
			Box(0, 0, iW, OutputHeight(), lBack)
			DrawingFont(GetGadgetFont(#PB_Default))
			iTextH	= TextHeight("Ag")
			iY		= DesktopScaledY(6)

			For iIdx = 0 To iCount - 1
				sText	= sZC_Strip_Text(iSide, iIdx)
				iH		= TextWidth(sText) + 2 * iPad

				AddElement(gll_ZCStrip())
				gll_ZCStrip()\iSide	= iSide
				gll_ZCStrip()\iTab	= iIdx
				gll_ZCStrip()\iY	= iY
				gll_ZCStrip()\iH	= iH

				lColour = lTextDim

				If iIdx = iOpen

					Box(0, iY, iW, iH, lOpen)

					If bLeft																	; the accent edge on the window's side
						Box(0, iY, DesktopScaledX(2), iH, gstZCTheme\lAccent)
					Else
						Box(iW - DesktopScaledX(2), iY, DesktopScaledX(2), iH, gstZCTheme\lAccent)
					EndIf

					lColour = lText

				ElseIf iSide = giZCStripHotSide And iIdx = giZCStripHotTab

					Box(0, iY, iW, iH, lHot)
					lColour = lText

				EndIf

				DrawingMode(#PB_2DDrawing_Transparent)

				If bLeft																		; up the left strip, down the right one
					DrawRotatedText((iW - iTextH) / 2, iY + iH - iPad, sText, 90, lColour)
				Else
					DrawRotatedText((iW + iTextH) / 2, iY + iPad, sText, 270, lColour)
				EndIf

				DrawingMode(#PB_2DDrawing_Default)
				iY + iH + DesktopScaledY(2)
			Next

			If bLeft																			; a thin line on the side facing the editor
				Box(iW - 1, 0, 1, OutputHeight(), lEdge)
			Else
				Box(0, 0, 1, OutputHeight(), lEdge)
			EndIf

			StopDrawing()
		EndIf

	EndProcedure

	Procedure ZC_Strip_DrawAll()
		ZC_Strip_Draw(0)
		ZC_Strip_Draw(1)
	EndProcedure

	; the entry (tab) under the mouse on a strip, -1 = none
	Procedure.i iZC_Strip_HitTest(iCanvas.i, iSide.i)
		Protected iMY.i = GetGadgetAttribute(iCanvas, #PB_Canvas_MouseY)

		ForEach gll_ZCStrip()

			If gll_ZCStrip()\iSide = iSide And iMY >= gll_ZCStrip()\iY And iMY < gll_ZCStrip()\iY + gll_ZCStrip()\iH
				ProcedureReturn gll_ZCStrip()\iTab
			EndIf

		Next

		ProcedureReturn -1
	EndProcedure

	; a Tools panel tab brought forward - the same as clicking its tab (UserInterface.pb, Case #GADGET_ToolsPanel)
	Procedure ZC_Strip_SelectTool(iTab.i)

		If ToolsPanelMode = 0 Or iTab < 0 Or iTab >= CountGadgetItems(#GADGET_ToolsPanel)
			ProcedureReturn
		EndIf

		SetGadgetState(#GADGET_ToolsPanel, iTab)
		SelectElement(UsedPanelTools(), iTab)
		CurrentTool = UsedPanelTools()
		CurrentTool\ResizeHandler(GetPanelWidth(#GADGET_ToolsPanel), GetPanelHeight(#GADGET_ToolsPanel))

		If MapSize(gmp_ZCPanelFontLater())		; [ZC-PanelFontLater] a tree on it still waiting for the panel font
			ZC_PanelFont_Later()
		EndIf

	EndProcedure

	; an entry clicked: open its panel on that tab, or hide the panel when it is the open one
	Procedure ZC_Strip_Click(iSide.i, iTab.i)
		Protected iOpen.i = iZC_Strip_Open(iSide)

		If iTab < 0
			ProcedureReturn
		EndIf

		If iSide = 0

			If iOpen = iTab
				ToolsPanel_Hide()
			Else

				If ToolsPanelVisible = 0
					ToolsPanel_Show()
				EndIf

				ZC_Strip_SelectTool(iTab)
			EndIf

		Else

			If iOpen = iTab
				PostMessage_(WindowID(#WINDOW_Main), #WM_COMMAND, #MENU_ShowLog & $FFFF, 0)	; hide it, as Debugger > Show Log does
			Else

				CompilerIf #ZC_LogTabs
					ZC_LogTabs_Show(iTab)
				CompilerEndIf

				If iOpen = -1
					PostMessage_(WindowID(#WINDOW_Main), #WM_COMMAND, #MENU_ShowLog & $FFFF, 0)
				EndIf

			EndIf

		EndIf

		gsZCStripSig = ""	; drawn again at the next check (the log is shown / hidden by the posted menu event)
		ZC_Strip_DrawAll()
	EndProcedure

	Procedure ZC_Strip_Event()
		Protected iCanvas.i = EventGadget(), iSide.i, iHit.i

		iSide = Bool(iCanvas = giZCStripLog)

		Select EventType()

			Case #PB_EventType_MouseMove
				iHit = iZC_Strip_HitTest(iCanvas, iSide)

				If iHit <> giZCStripHotTab Or iSide <> giZCStripHotSide
					giZCStripHotSide	= iSide
					giZCStripHotTab		= iHit

					If iHit >= 0
						GadgetToolTip(iCanvas, sZC_Strip_Text(iSide, iHit))
					Else
						GadgetToolTip(iCanvas, "")
					EndIf

					ZC_Strip_Draw(iSide)
				EndIf

			Case #PB_EventType_MouseLeave
				giZCStripHotSide	= -1
				giZCStripHotTab		= -1
				ZC_Strip_Draw(iSide)

			Case #PB_EventType_LeftClick
				ZC_Strip_Click(iSide, iZC_Strip_HitTest(iCanvas, iSide))

		EndSelect

	EndProcedure

	;- ----- [ZC-ModernHead] added 09/12/2026 - the strips choose the tool, so the panels lose their own tab rows:
	; only the open tool shows, under a slim header with its name. The tab control is subclassed: TCM_ADJUSTRECT
	; gives the tool the whole inside below the header, WM_PAINT draws the header, clicks on it are ignored.
	; The Tools panel always (modern look), the log only while it is on a side (at the bottom it keeps its tabs).

	#ZC_Theme_ToolHead	= 26	; [ZC-ModernHead] the header's height (pixels at 100 %)

	Global NewMap gmp_ZCHeadText.s()	; [ZC-ModernHead] what each header shows (drawn again only when it changes)

	Procedure.i iZC_Head_Proc(hWnd.i, iMsg.i, iWParam.i, iLParam.i)
		Protected iOld.i = GetProp_(hWnd, "ZCHeadOld"), iGadget.i, iHead.i, iState.i, hDC.i, hBrush.i, hFont.i, hOldFont.i
		Protected *rcAdjust.RECT, rcAll.RECT, rcText.RECT, stPaint.PAINTSTRUCT, sText.s

		If iMsg = #WM_NCDESTROY										; going: its own procedure back
			SetWindowLongPtr_(hWnd, #GWLP_WNDPROC, iOld)
			RemoveProp_(hWnd, "ZCHeadOld")
			RemoveProp_(hWnd, "ZCHeadOn")
			RemoveProp_(hWnd, "ZCHeadGadget")
			DeleteMapElement(gmp_ZCHeadText(), Str(hWnd))
		ElseIf GetProp_(hWnd, "ZCHeadOn")
			iHead = DesktopScaledY(#ZC_Theme_ToolHead)

			Select iMsg

				Case #TCM_ADJUSTRECT								; the tool gets everything below the header
					*rcAdjust = iLParam

					If *rcAdjust

						If iWParam
							*rcAdjust\top - iHead
						Else
							*rcAdjust\top + iHead
						EndIf

					EndIf

					ProcedureReturn 0

				Case #WM_ERASEBKGND
					ProcedureReturn 1

				Case #WM_PAINT
					iGadget	= GetProp_(hWnd, "ZCHeadGadget") - 1
					hDC		= BeginPaint_(hWnd, @stPaint)

					If hDC
						GetClientRect_(hWnd, @rcAll)
						hBrush = CreateSolidBrush_(gstZCTheme\lPanel)
						FillRect_(hDC, @rcAll, hBrush)
						DeleteObject_(hBrush)	; cleanup
						rcText\left		= 0
						rcText\top		= iHead - 1
						rcText\right	= rcAll\right
						rcText\bottom	= iHead
						hBrush = CreateSolidBrush_(gstZCTheme\lBorder)	; the 1 px line under the header
						FillRect_(hDC, @rcText, hBrush)
						DeleteObject_(hBrush)	; cleanup

						If iGadget >= 0 And IsGadget(iGadget)
							iState = GetGadgetState(iGadget)

							If iState >= 0
								sText = GetGadgetItemText(iGadget, iState)
							EndIf

						EndIf

						hFont = SendMessage_(hWnd, #WM_GETFONT, 0, 0)

						If hFont
							hOldFont = SelectObject_(hDC, hFont)
						EndIf

						SetBkMode_(hDC, #TRANSPARENT)
						SetTextColor_(hDC, gstZCTheme\lText)
						rcText\left		= DesktopScaledX(10)
						rcText\top		= 0
						rcText\right	= rcAll\right - DesktopScaledX(6)
						rcText\bottom	= iHead - 1
						DrawText_(hDC, sText, -1, @rcText, #DT_SINGLELINE | #DT_VCENTER | #DT_LEFT | #DT_END_ELLIPSIS | #DT_NOPREFIX)

						If hFont
							SelectObject_(hDC, hOldFont)
						EndIf

						EndPaint_(hWnd, @stPaint)
					EndIf

					ProcedureReturn 0

				Case #WM_LBUTTONDOWN, #WM_LBUTTONUP, #WM_LBUTTONDBLCLK, #WM_RBUTTONDOWN, #WM_RBUTTONUP, #WM_MBUTTONDOWN, #WM_MOUSEMOVE
					ProcedureReturn 0								; no tabs to click: the strip does that

			EndSelect

		EndIf

		If iOld
			ProcedureReturn CallWindowProc_(iOld, hWnd, iMsg, iWParam, iLParam)
		EndIf

		ProcedureReturn DefWindowProc_(hWnd, iMsg, iWParam, iLParam)
	EndProcedure

	; one panel: header on / off as wanted; returns #True when it changed (the tools must be laid out again)
	Procedure.i iZC_Head_CheckOne(iGadget.i, bWanted.i)
		Protected hWnd.i, iW.i, iH.i, sText.s, iState.i, rcHead.RECT

		If IsGadget(iGadget) = 0
			ProcedureReturn #False
		EndIf

		hWnd = GadgetID(iGadget)

		If GetProp_(hWnd, "ZCHeadOld") = 0

			If bWanted = #False
				ProcedureReturn #False
			EndIf

			SetProp_(hWnd, "ZCHeadGadget", iGadget + 1)
			SetProp_(hWnd, "ZCHeadOld", SetWindowLongPtr_(hWnd, #GWLP_WNDPROC, @iZC_Head_Proc()))
		EndIf

		If Bool(GetProp_(hWnd, "ZCHeadOn")) <> Bool(bWanted)

			If bWanted
				SetProp_(hWnd, "ZCHeadOn", 1)
			Else
				RemoveProp_(hWnd, "ZCHeadOn")
			EndIf

			DeleteMapElement(gmp_ZCHeadText(), Str(hWnd))
			iW = GadgetWidth(iGadget)
			iH = GadgetHeight(iGadget)

			If iW > 2 And iH > 2											; resized twice: PureBasic places the tool again
				ResizeGadget(iGadget, #PB_Ignore, #PB_Ignore, iW, iH - 1)
				ResizeGadget(iGadget, #PB_Ignore, #PB_Ignore, iW, iH)
			EndIf

			InvalidateRect_(hWnd, 0, #True)
			ProcedureReturn #True
		EndIf

		If bWanted															; the open tool (or its count) changed: the header again
			iState = GetGadgetState(iGadget)

			If iState >= 0
				sText = GetGadgetItemText(iGadget, iState)
			EndIf

			If FindMapElement(gmp_ZCHeadText(), Str(hWnd)) = 0
				AddMapElement(gmp_ZCHeadText(), Str(hWnd))
				gmp_ZCHeadText() = Chr(1)										; not drawn yet
			EndIf

			If gmp_ZCHeadText() <> sText
				gmp_ZCHeadText() = sText
				GetClientRect_(hWnd, @rcHead)
				rcHead\bottom = DesktopScaledY(#ZC_Theme_ToolHead)
				InvalidateRect_(hWnd, @rcHead, #True)
			EndIf

		EndIf

		ProcedureReturn #False
	EndProcedure

	;- ----- [ZC-ModernTabs] added 09/12/2026 - the log's tabs flat (Log / Linter / Console / References): no box,
	; dim text, the open tab in full text with a 2 px accent line under it. Clicking the open tab folds the log
	; down to its tab row, clicking it again (or another tab) brings it back. Subclassed like the headers above.

	#ZC_Event_LogFold	= #PB_Event_FirstCustomValue + 322	; [ZC-ModernTabs] the open log tab was clicked

	Structure ZC_TcHitTest			; [ZC-ModernTabs] Win32 TCHITTESTINFO (not built into PureBasic)
		pt.POINT
		flags.l
	EndStructure

	Global gbZCLogFolded.i			; [ZC-ModernTabs] #True while the log is folded down to its tabs
	Global giZCLogFoldKeep.i		; its height before (window units)

	; the tab row's height (pixels, from the top of the tabs)
	Procedure.i iZC_Flat_RowH(hWnd.i)
		Protected rcItem.RECT

		If SendMessage_(hWnd, #TCM_GETITEMRECT, 0, @rcItem)
			ProcedureReturn rcItem\bottom + DesktopScaledY(3)
		EndIf

		ProcedureReturn DesktopScaledY(28)
	EndProcedure

	Procedure.i iZC_Flat_Proc(hWnd.i, iMsg.i, iWParam.i, iLParam.i)
		Protected iOld.i = GetProp_(hWnd, "ZCFlatOld"), iRow.i, iIdx.i, iCount.i, iCur.i, iPad.i, hDC.i, hBrush.i, hFont.i, hOldFont.i
		Protected *rcAdjust.RECT, rcAll.RECT, rcItem.RECT, rcLine.RECT, stPaint.PAINTSTRUCT, stHit.ZC_TcHitTest, sText.s

		If iMsg = #WM_NCDESTROY												; going: its own procedure back
			SetWindowLongPtr_(hWnd, #GWLP_WNDPROC, iOld)
			RemoveProp_(hWnd, "ZCFlatOld")
			RemoveProp_(hWnd, "ZCFlatOn")
		ElseIf GetProp_(hWnd, "ZCFlatOn")

			Select iMsg

				Case #TCM_ADJUSTRECT										; the inside: everything below the tab row, no border
					*rcAdjust	= iLParam
					iRow		= iZC_Flat_RowH(hWnd)

					If *rcAdjust

						If iWParam
							*rcAdjust\top - iRow
						Else
							*rcAdjust\top + iRow
						EndIf

					EndIf

					ProcedureReturn 0

				Case #WM_ERASEBKGND
					ProcedureReturn 1

				Case #WM_PAINT
					hDC = BeginPaint_(hWnd, @stPaint)

					If hDC
						GetClientRect_(hWnd, @rcAll)
						iRow	= iZC_Flat_RowH(hWnd)
						iCur	= SendMessage_(hWnd, #TCM_GETCURSEL, 0, 0)
						iCount	= SendMessage_(hWnd, #TCM_GETITEMCOUNT, 0, 0)
						iPad	= DesktopScaledX(6)
						hBrush	= CreateSolidBrush_(gstZCTheme\lPanel)
						FillRect_(hDC, @rcAll, hBrush)
						DeleteObject_(hBrush)	; cleanup
						hFont	= SendMessage_(hWnd, #WM_GETFONT, 0, 0)

						If hFont
							hOldFont = SelectObject_(hDC, hFont)
						EndIf

						SetBkMode_(hDC, #TRANSPARENT)

						For iIdx = 0 To iCount - 1

							If SendMessage_(hWnd, #TCM_GETITEMRECT, iIdx, @rcItem)

								If IsGadget(#GADGET_ZCLogTabs)
									sText = GetGadgetItemText(#GADGET_ZCLogTabs, iIdx)		; with the Linter's "(9)"
								EndIf

								If iIdx = iCur
									SetTextColor_(hDC, gstZCTheme\lText)
									rcLine\left		= rcItem\left + iPad
									rcLine\right	= rcItem\right - iPad
									rcLine\top		= iRow - DesktopScaledY(2) - 1
									rcLine\bottom	= iRow - 1
									hBrush = CreateSolidBrush_(gstZCTheme\lAccent)		; the 2 px line under the open tab
									FillRect_(hDC, @rcLine, hBrush)
									DeleteObject_(hBrush)	; cleanup
								Else
									SetTextColor_(hDC, gstZCTheme\lTextDim)
								EndIf

								rcItem\top		= 0
								rcItem\bottom	= iRow - DesktopScaledY(2)
								DrawText_(hDC, sText, -1, @rcItem, #DT_SINGLELINE | #DT_VCENTER | #DT_CENTER | #DT_NOPREFIX)
							EndIf

						Next

						If hFont
							SelectObject_(hDC, hOldFont)
						EndIf

						EndPaint_(hWnd, @stPaint)
					EndIf

					ProcedureReturn 0

				Case #WM_LBUTTONDOWN										; the open tab clicked: fold / unfold
					stHit\pt\x	= iLParam & $FFFF
					stHit\pt\y	= (iLParam >> 16) & $FFFF
					iIdx		= SendMessage_(hWnd, #TCM_HITTEST, 0, @stHit)

					If iIdx >= 0 And iIdx = SendMessage_(hWnd, #TCM_GETCURSEL, 0, 0)
						PostEvent(#ZC_Event_LogFold, #WINDOW_Main, 0)
						ProcedureReturn 0
					EndIf

			EndSelect

		EndIf

		If iOld
			ProcedureReturn CallWindowProc_(iOld, hWnd, iMsg, iWParam, iLParam)
		EndIf

		ProcedureReturn DefWindowProc_(hWnd, iMsg, iWParam, iLParam)
	EndProcedure

	; the open tab clicked: the log folded down to its tab row, or back to its height (only at the bottom)
	Procedure ZC_LogFold()
		Protected iSecond.i, iRow.i

		CompilerIf #ZC_LogTabs

			If IsGadget(#GADGET_LogSplitter) = 0 Or IsGadget(#GADGET_ZCLogTabs) = 0 Or ErrorLogVisible = 0 Or giZCSideLogShown
				gbZCLogFolded = #False
				ProcedureReturn
			EndIf

			iSecond	= GadgetHeight(#ZC_LogUnit)
			iRow	= DesktopUnscaledY(iZC_Flat_RowH(GadgetID(#GADGET_ZCLogTabs)))

			If gbZCLogFolded And iSecond <= iRow + 4									; folded: back to its height
				gbZCLogFolded = #False
				SetGadgetState(#GADGET_LogSplitter, GetGadgetState(#GADGET_LogSplitter) - (giZCLogFoldKeep - iSecond))
			ElseIf iSecond > iRow														; (also when the divider was dragged since)
				gbZCLogFolded	= #True
				giZCLogFoldKeep	= iSecond
				SetGadgetState(#GADGET_LogSplitter, GetGadgetState(#GADGET_LogSplitter) + (iSecond - iRow))
			EndIf

			ResizeMainWindow()

		CompilerEndIf

	EndProcedure

	; another log tab chosen while folded: the log back to its height
	Procedure ZC_LogFold_Open()

		If gbZCLogFolded
			ZC_LogFold()
		EndIf

	EndProcedure

	; the toolbar's timer and Preferences: the headers and the flat tabs follow the modern switch
	Procedure ZC_Head_Check()
		Protected bRelayout.i, hWnd.i, iW.i, iH.i

		bRelayout | iZC_Head_CheckOne(#GADGET_ToolsPanel, Bool(giZCModern And ToolsPanelMode))

		CompilerIf #ZC_LogTabs
			bRelayout | iZC_Head_CheckOne(#GADGET_ZCLogTabs, #False)	; [ZC-ModernTabs] changed: the log keeps its (flat) tabs - no strip for it now

			If IsGadget(#GADGET_ZCLogTabs)								; [ZC-ModernTabs] the flat log tabs on / off
				hWnd = GadgetID(#GADGET_ZCLogTabs)

				If GetProp_(hWnd, "ZCFlatOld") = 0 And giZCModern
					SetProp_(hWnd, "ZCFlatOld", SetWindowLongPtr_(hWnd, #GWLP_WNDPROC, @iZC_Flat_Proc()))
				EndIf

				If GetProp_(hWnd, "ZCFlatOld") And Bool(GetProp_(hWnd, "ZCFlatOn")) <> Bool(giZCModern)

					If giZCModern
						SetProp_(hWnd, "ZCFlatOn", 1)
					Else
						RemoveProp_(hWnd, "ZCFlatOn")

						If gbZCLogFolded
							ZC_LogFold()										; back to its height
						EndIf

					EndIf

					iW = GadgetWidth(#GADGET_ZCLogTabs)
					iH = GadgetHeight(#GADGET_ZCLogTabs)

					If iW > 2 And iH > 2										; resized twice: PureBasic places the tabs' inside again
						ResizeGadget(#GADGET_ZCLogTabs, #PB_Ignore, #PB_Ignore, iW, iH - 1)
						ResizeGadget(#GADGET_ZCLogTabs, #PB_Ignore, #PB_Ignore, iW, iH)
					EndIf

					InvalidateRect_(hWnd, 0, #True)
					bRelayout = #True
				EndIf

			EndIf

			If ErrorLogVisible = 0 Or giZCSideLogShown					; hidden or on a side: not folded any more
				gbZCLogFolded = #False
			EndIf

		CompilerEndIf

		If bRelayout
			ResizeMainWindow()													; the tools fill their new room
		EndIf

	EndProcedure

	; the toolbar's 250 ms timer: draw the strips again when what they show changed (a tab clicked, a panel hidden...)
	Procedure ZC_Strip_Check()
		Protected sSig.s, iSide.i, iIdx.i

		ZC_Head_Check()	; [ZC-ModernHead] first: it also takes the headers off when the modern look is switched off

		If giZCModern = 0
			ProcedureReturn
		EndIf

		For iSide = 0 To 1
			sSig + Str(iZC_Strip_Open(iSide)) + "|"

			For iIdx = 0 To iZC_Strip_Count(iSide) - 1
				sSig + sZC_Strip_Text(iSide, iIdx) + "|"
			Next

		Next

		If sSig <> gsZCStripSig
			gsZCStripSig = sSig
			ZC_Strip_DrawAll()
		EndIf

	EndProcedure

	; called once by CreateGUI() (main window gadget list open)
	Procedure ZC_Strips_Create()
		giZCStripTools	= CanvasGadget(#PB_Any, 0, 0, 0, 0)
		giZCStripLog	= CanvasGadget(#PB_Any, 0, 0, 0, 0)
		HideGadget(giZCStripTools,	#True)
		HideGadget(giZCStripLog,	#True)
		BindGadgetEvent(giZCStripTools,	@ZC_Strip_Event())
		BindGadgetEvent(giZCStripLog,	@ZC_Strip_Event())
		BindEvent(#ZC_Event_LogFold, @ZC_LogFold(), #WINDOW_Main)	; [ZC-ModernTabs] the open log tab clicked
	EndProcedure

	; ResizeMainWindow(): the strips at the edges of the editor's room; returns the width they take (window units)
	Procedure.i iZC_Strips_Layout(iLeft.i, iTop.i, iWidth.i, iHeight.i)
		Protected iStrip.i = #ZC_Theme_StripWidth, iUsed.i, iLeftCanvas.i, iRightCanvas.i, bToolsOn.i

		giZCStripLeftUsed = 0

		If IsGadget(giZCStripTools) = 0 Or IsGadget(giZCStripLog) = 0
			ProcedureReturn 0
		EndIf

		If giZCModern = 0 Or iWidth < 4 * iStrip
			HideGadget(giZCStripTools,	#True)
			HideGadget(giZCStripLog,	#True)
			ProcedureReturn 0
		EndIf

		bToolsOn = Bool(ToolsPanelMode <> 0)
		HideGadget(giZCStripLog, #True)	; [ZC-ModernTabs] changed 09/12/2026 - no log strip: it only repeated the log's own (flat) tabs

		If bToolsOn = #False
			HideGadget(giZCStripTools, #True)
		ElseIf ToolsPanelSide = 1		; Tools panel on the left
			ResizeGadget(giZCStripTools, iLeft, iTop, iStrip, iHeight)
			HideGadget(giZCStripTools, #False)
			giZCStripLeftUsed	= iStrip
			iUsed				+ iStrip
		Else
			ResizeGadget(giZCStripTools, iLeft + iWidth - iStrip, iTop, iStrip, iHeight)
			HideGadget(giZCStripTools, #False)
			iUsed + iStrip
		EndIf

		ZC_Strip_DrawAll()
		ProcedureReturn iUsed
	EndProcedure

	Procedure.i iZC_Strips_LeftUsed()
		ProcedureReturn giZCStripLeftUsed
	EndProcedure

CompilerElse	; Linux / macOS: no strips yet

	Procedure ZC_Strip_Check()
	EndProcedure

	Procedure ZC_Head_Check()	; [ZC-ModernHead]
	EndProcedure

	Procedure ZC_LogFold_Open()	; [ZC-ModernTabs]
	EndProcedure

	Procedure ZC_Strips_Create()
	EndProcedure

	Procedure.i iZC_Strips_Layout(iLeft.i, iTop.i, iWidth.i, iHeight.i)
		ProcedureReturn 0
	EndProcedure

	Procedure.i iZC_Strips_LeftUsed()
		ProcedureReturn 0
	EndProcedure

CompilerEndIf
