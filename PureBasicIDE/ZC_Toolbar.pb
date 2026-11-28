; --------------------------------------------------------------------------------------------
;  [ZC-Licence] Copyright (c) 2026 Zeb (github.com/sZebuddi). Written by Zeb & Claude.
;  Part of an unofficial modified PureBasic IDE. Licensed under the GNU GPL v3 -
;  see LICENSE in the project root. Not made or supported by Fantaisie Software.
;  [ZC-Credit] Extra term (GPL v3 s.7b): keep the Zeb & Claude credit - see ZC-NOTICE.txt.
; --------------------------------------------------------------------------------------------
; [ZC-Toolbar] New file - not part of the official PureBasic source. Added by Zeb & Claude.
; Last updated:	25/11/2026 11:13 UK   (version 2 - [ZC-TbWrap] a long text under an icon goes onto two lines);  2026-11-05
;
; The main toolbar, drawn by us (Windows), so it can go anywhere:
;   - Top, Bottom, Left or Right of the main window (Left / Right: the icons in a column)
;   - icon size 16, 24, 32 or 48
;   - text under the icons (on / off)
; Right-click the toolbar for all of these (and to hide it); also in Preferences > Toolbar.
;
; How it works: the IDE still makes its normal toolbar (CreateIDEToolBar), which keeps doing its
; job as the "model": every DisableToolBarButton() / SetToolBarButtonState() in the IDE still goes
; to it. That toolbar is just never shown. CreateIDEToolBar() also hands each button to us
; (ZC_TB_Add...); we draw them on a CanvasGadget, read their enabled / checked state from the
; hidden toolbar (TB_GETSTATE, checked 4 times a second, repainted only when something changed),
; and a click sends the same WM_COMMAND the menu would, so the IDE can't tell the difference.
;
; Linux / macOS: the normal toolbar as before (the procedures below do nothing there).
; --------------------------------------------------------------------------------------------

#ZC_TbTimer			= 60131	; [ZC-Toolbar] main window timer: button states checked 4x a second
#ZC_TbMenuFirst		= 64900	; [ZC-Toolbar] right-click menu items (far above the IDE's own menu numbers)
#ZC_TbMenuTop		= #ZC_TbMenuFirst
#ZC_TbMenuBottom	= #ZC_TbMenuFirst + 1
#ZC_TbMenuLeft		= #ZC_TbMenuFirst + 2
#ZC_TbMenuRight		= #ZC_TbMenuFirst + 3
#ZC_TbMenuSize16	= #ZC_TbMenuFirst + 4
#ZC_TbMenuSize24	= #ZC_TbMenuFirst + 5
#ZC_TbMenuSize32	= #ZC_TbMenuFirst + 6
#ZC_TbMenuSize48	= #ZC_TbMenuFirst + 7
#ZC_TbMenuText		= #ZC_TbMenuFirst + 8
#ZC_TbMenuHide		= #ZC_TbMenuFirst + 9

#ZC_TbKindButton	= 0
#ZC_TbKindSep		= 1
#ZC_TbKindSpace		= 2

Structure ZC_TbButton
	iKind.i		; #ZC_TbKind...
	iId.i		; menu item number (what a click sends)
	iImage.i	; the IDE's image (theme icon), 0 = none
	iScaled.i	; our copy at the chosen size
	sTip.s		; tooltip
	sLabel.s	; text under the icon (first line)
	sLabel2.s	; [ZC-TbWrap] added - its second line, "" = one line
	sFull.s		; [ZC-TbWrap] added - the whole text (sLabel / sLabel2 are made from it each time it is measured)
	iTextW.i	; [ZC-TbWrap] added - width of the wider line
	iX.i		; place on the canvas (pixels)
	iY.i
	iW.i
	iH.i
EndStructure

Global NewList ZCTb.ZC_TbButton()	; [ZC-Toolbar] the buttons, in order
Global iZCTbCanvas.i				; [ZC-Toolbar] the toolbar we draw
Global iZCTbFont.i					; [ZC-Toolbar] font for the text under the icons
Global iZCTbHot.i = -1				; [ZC-Toolbar] button under the mouse (list index), -1 = none
Global iZCTbDown.i = -1				; [ZC-Toolbar] button being pressed, -1 = none
Global sZCTbStates.s				; [ZC-Toolbar] the buttons' states last drawn (to repaint only on a change)
Global iZCTbPopup.i					; [ZC-Toolbar] the right-click menu
Global iZCTbThickPx.i				; [ZC-Toolbar] toolbar height (Top / Bottom) or width (Left / Right), pixels


CompilerIf #CompileWindows

	#ZC_TB_GETSTATE		= $400 + 18	; TB_GETSTATE
	#ZC_TBSTATE_CHECKED	= $01
	#ZC_TBSTATE_ENABLED	= $04


	Procedure.i iZC_TB_Vertical()	; [ZC-Toolbar] #True when the toolbar is a column (Left / Right)
		ProcedureReturn Bool(iZCTbPos = 2 Or iZCTbPos = 3)
	EndProcedure


	Procedure.i iZC_TB_State(iId.i)	; [ZC-Toolbar] TB_GETSTATE of a button of the hidden IDE toolbar

		If *MainToolbar
			ProcedureReturn SendMessage_(*MainToolbar, #ZC_TB_GETSTATE, iId, 0)
		EndIf

		ProcedureReturn #ZC_TBSTATE_ENABLED
	EndProcedure


	Procedure ZC_TB_FreeScaled()	; [ZC-Toolbar] free our resized copies of the icons

		ForEach ZCTb()

			If ZCTb()\iScaled And IsImage(ZCTb()\iScaled)
				FreeImage(ZCTb()\iScaled)
			EndIf

			ZCTb()\iScaled = 0
		Next

	EndProcedure


	; [ZC-Toolbar] CreateIDEToolBar() calls these while it builds the (hidden) IDE toolbar
	Procedure ZC_TB_Reset()
		ZC_TB_Log("Reset (buttons before: " + Str(ListSize(ZCTb())) + ")")	; [ZC-TbLog]
		ZC_TB_FreeScaled()
		ClearList(ZCTb())
		iZCTbHot	= -1
		iZCTbDown	= -1
		sZCTbStates	= ""
	EndProcedure


	Procedure ZC_TB_AddButton(iId.i, iImage.i, sTip.s)
		Protected sLabel.s = Trim(RemoveString(RemoveString(sTip, "&"), "..."))

		AddElement(ZCTb())
		ZCTb()\iKind	= #ZC_TbKindButton
		ZCTb()\iId		= iId
		ZCTb()\iImage	= iImage
		ZCTb()\sTip		= RemoveString(sTip, "&")
		ZCTb()\sLabel	= sLabel
		ZCTb()\sFull	= sLabel		; [ZC-TbWrap] added
	EndProcedure


	Procedure ZC_TB_AddSeparator()
		AddElement(ZCTb())
		ZCTb()\iKind = #ZC_TbKindSep
	EndProcedure


	Procedure ZC_TB_AddSpace(iId.i)
		AddElement(ZCTb())
		ZCTb()\iKind	= #ZC_TbKindSpace
		ZCTb()\iId		= iId
	EndProcedure


	; [ZC-TbWrap] added - sText cut to iMaxText pixels, ending in "..." if it had to be cut.
	; Call between StartDrawing / StopDrawing (it measures text with the font in use).
	Procedure.s sZC_TB_FitLabel(sText.s, iMaxText.i)
		If sText = "" Or TextWidth(sText) <= iMaxText
			ProcedureReturn sText
		EndIf

		While Len(sText) > 1 And TextWidth(sText + "...") > iMaxText
			sText = Left(sText, Len(sText) - 1)
		Wend

		ProcedureReturn RTrim(sText) + "..."
	EndProcedure


	; [ZC-TbWrap] added - ZCTb()\sFull on two lines: split after a space, / or - where the longer of the two lines is
	; shortest ("Flussdiagramm bei Variable" -> "Flussdiagramm" + "bei Variable"); a line still wider than
	; iMaxText ends in "...". Call between StartDrawing / StopDrawing.
	Procedure ZC_TB_SplitLabel(iMaxText.i)
		Protected sFull.s = ZCTb()\sFull, sChar.s, sOne.s, sTwo.s, sBestOne.s, sBestTwo.s
		Protected iPos.i, iW.i, iW2.i, iBestW.i = -1

		For iPos = 2 To Len(sFull) - 1
			sChar = Mid(sFull, iPos, 1)

			If sChar = " " Or sChar = "/" Or sChar = "-"

				If sChar = " "
					sOne = RTrim(Left(sFull, iPos - 1))		; the space itself is dropped
				Else
					sOne = Left(sFull, iPos)				; / and - stay at the end of the first line
				EndIf

				sTwo	= LTrim(Mid(sFull, iPos + 1))
				iW		= TextWidth(sOne)
				iW2		= TextWidth(sTwo)

				If iW2 > iW
					iW = iW2
				EndIf

				If sOne <> "" And sTwo <> "" And (iBestW = -1 Or iW < iBestW)
					iBestW		= iW
					sBestOne	= sOne
					sBestTwo	= sTwo
				EndIf

			EndIf

		Next

		If iBestW = -1		; nowhere to split: one line, cut
			ZCTb()\sLabel	= sZC_TB_FitLabel(sFull, iMaxText)
			ZCTb()\sLabel2	= ""
		Else
			ZCTb()\sLabel	= sZC_TB_FitLabel(sBestOne, iMaxText)
			ZCTb()\sLabel2	= sZC_TB_FitLabel(sBestTwo, iMaxText)
		EndIf

	EndProcedure


	; [ZC-Toolbar] work out every button's place and the toolbar's thickness, and make the resized icons
	Procedure ZC_TB_Measure()
		Protected iIcon.i, iPad.i, iSepGap.i, iTextH.i, iMaxText.i, iBtnW.i, iBtnH.i, iColW.i
		Protected iPos.i, iText.i, iMeasure.i, bTwoLines.b	; [ZC-TbWrap] + bTwoLines, - sLabel

		ZC_TB_FreeScaled()

		Select iZCTbSize	; [ZC-TbLog] only these sizes, whatever came in
			Case 16, 24, 32, 48
			Default
				iZCTbSize = 16
		EndSelect

		iIcon		= DesktopScaledX(iZCTbSize)
		iPad		= DesktopScaledX(4)
		iSepGap		= DesktopScaledX(9)
		iMaxText	= DesktopScaledX(84)	; longest line under an icon ([ZC-TbWrap] longer texts go onto two lines, then end in "...")

		If bZCTbText

			If iZCTbFont = 0
				iZCTbFont = LoadFont(#PB_Any, "Segoe UI", 8)
			EndIf

		EndIf

		; [ZC-TbLog] button size set first, so it is never 0 even if the measuring below fails
		iBtnH = iIcon + 2 * iPad
		iColW = iIcon + 2 * iPad	; widest button (a column is as wide as its widest button)

		iMeasure = CreateImage(#PB_Any, 1, 1)

		If iMeasure And StartDrawing(ImageOutput(iMeasure))

			If bZCTbText And iZCTbFont
				DrawingFont(FontID(iZCTbFont))
				iTextH = TextHeight("Ag")
			EndIf

			; button size: icon + padding, taller for its text if that's shown
			If bZCTbText
				iBtnH + iTextH + DesktopScaledY(2)
			EndIf

			ForEach ZCTb()

				If ZCTb()\iKind = #ZC_TbKindButton And bZCTbText
					; [ZC-TbWrap] changed - made from the whole text each time (was: cut to one line, which was also kept for the next measure)
					ZCTb()\sLabel	= ZCTb()\sFull
					ZCTb()\sLabel2	= ""

					If TextWidth(ZCTb()\sFull) > iMaxText
						ZC_TB_SplitLabel(iMaxText)

						If ZCTb()\sLabel2 <> ""
							bTwoLines = #True
						EndIf

					EndIf

					ZCTb()\iTextW = TextWidth(ZCTb()\sLabel)

					If TextWidth(ZCTb()\sLabel2) > ZCTb()\iTextW
						ZCTb()\iTextW = TextWidth(ZCTb()\sLabel2)
					EndIf

					iText = ZCTb()\iTextW + 2 * iPad	; [ZC-TbWrap] was TextWidth(ZCTb()\sLabel)

					If iText > iColW
						iColW = iText
					EndIf

				EndIf

			Next

			If bTwoLines		; [ZC-TbWrap] added - room for a second line of text under every icon
				iBtnH + iTextH
			EndIf

			; places
			iPos = DesktopScaledX(2)

			ForEach ZCTb()
				iBtnW = iIcon + 2 * iPad

				If ZCTb()\iKind = #ZC_TbKindButton And bZCTbText
					iText = ZCTb()\iTextW + 2 * iPad	; [ZC-TbWrap] was TextWidth(ZCTb()\sLabel)

					If iText > iBtnW
						iBtnW = iText
					EndIf

				EndIf

				If iZC_TB_Vertical()

					If ZCTb()\iKind = #ZC_TbKindSep
						ZCTb()\iX = DesktopScaledX(2)	:	ZCTb()\iY = iPos	:	ZCTb()\iW = iColW	:	ZCTb()\iH = iSepGap
					Else
						ZCTb()\iX = DesktopScaledX(2)	:	ZCTb()\iY = iPos	:	ZCTb()\iW = iColW	:	ZCTb()\iH = iBtnH
					EndIf

					iPos + ZCTb()\iH + DesktopScaledY(1)
				Else

					If ZCTb()\iKind = #ZC_TbKindSep
						ZCTb()\iX = iPos	:	ZCTb()\iY = DesktopScaledY(2)	:	ZCTb()\iW = iSepGap	:	ZCTb()\iH = iBtnH
					Else
						ZCTb()\iX = iPos	:	ZCTb()\iY = DesktopScaledY(2)	:	ZCTb()\iW = iBtnW	:	ZCTb()\iH = iBtnH
					EndIf

					iPos + ZCTb()\iW + DesktopScaledX(1)
				EndIf

			Next

			StopDrawing()
		Else																; [ZC-TbLog]
			ZC_TB_Log("Measure: StartDrawing on the measuring image FAILED")	; [ZC-TbLog]
		EndIf

		If iMeasure
			FreeImage(iMeasure)
		EndIf

		If iZC_TB_Vertical()
			iZCTbThickPx = iColW + DesktopScaledX(4)
		Else
			iZCTbThickPx = iBtnH + DesktopScaledY(4)
		EndIf

		; the icons at the chosen size (smooth resize of a copy; the IDE's own images are left alone)
		ForEach ZCTb()

			If ZCTb()\iKind = #ZC_TbKindButton And ZCTb()\iImage And IsImage(ZCTb()\iImage)
				ZCTb()\iScaled = CopyImage(ZCTb()\iImage, #PB_Any)

				If ZCTb()\iScaled And (ImageWidth(ZCTb()\iScaled) <> iIcon Or ImageHeight(ZCTb()\iScaled) <> iIcon)
					ResizeImage(ZCTb()\iScaled, iIcon, iIcon, #PB_Image_Smooth)
				EndIf

			EndIf

		Next

		ZC_TB_Log("Measure: pos " + Str(iZCTbPos) + ", size " + Str(iZCTbSize) + ", text " + Str(bZCTbText) + ", buttons " + Str(ListSize(ZCTb())) + ", thick px " + Str(iZCTbThickPx))	; [ZC-TbLog]

	EndProcedure


	Procedure ZC_TB_Draw()	; [ZC-Toolbar] paint the whole toolbar
		Protected lBack.l, lHot.l, lDown.l, lCheck.l, lEdge.l, lText.l, lTextOff.l
		Protected iState.i, iIndex.i, iIcon.i, iPad.i, iX.i, iY.i
		Protected lLabel.l, iTextY.i		; [ZC-TbWrap] added

		If IsGadget(iZCTbCanvas) = 0
			ProcedureReturn
		EndIf
		
		ZC_TB_Log("Draw: start")	; [ZC-TbLog]

		If DarkMode::IsEnabled()
			lBack		= DarkMode::#BackColor
			lHot		= RGB(62, 62, 64)
			lDown		= RGB(80, 80, 84)
			lCheck		= RGB(48, 72, 104)
			lEdge		= DarkMode::#BorderColor
			lText		= DarkMode::#TextColor
			lTextOff	= RGB(110, 110, 110)
		Else
			lBack		= GetSysColor_(#COLOR_BTNFACE)
			lHot		= RGB(229, 241, 251)
			lDown		= RGB(204, 228, 247)
			lCheck		= RGB(204, 228, 247)
			lEdge		= RGB(160, 160, 160)
			lText		= RGB(0, 0, 0)
			lTextOff	= RGB(150, 150, 150)
		EndIf

		iIcon	= DesktopScaledX(iZCTbSize)
		iPad	= DesktopScaledX(4)

		If StartDrawing(CanvasOutput(iZCTbCanvas))
			Box(0, 0, OutputWidth(), OutputHeight(), lBack)

			If bZCTbText And iZCTbFont
				DrawingFont(FontID(iZCTbFont))
			EndIf

			ForEach ZCTb()
				iIndex = ListIndex(ZCTb())

				Select ZCTb()\iKind

					Case #ZC_TbKindSep

						If iZC_TB_Vertical()
							Box(ZCTb()\iX + iPad,	ZCTb()\iY + ZCTb()\iH / 2,	ZCTb()\iW - 2 * iPad,	1,						lEdge)
						Else
							Box(ZCTb()\iX + ZCTb()\iW / 2,	ZCTb()\iY + iPad,	1,						ZCTb()\iH - 2 * iPad,	lEdge)
						EndIf

					Case #ZC_TbKindButton
						iState = iZC_TB_State(ZCTb()\iId)

						; background: pressed, hot, or checked (the Debugger button)
						If iState & #ZC_TBSTATE_ENABLED

							If iIndex = iZCTbDown And iIndex = iZCTbHot
								RoundBox(ZCTb()\iX, ZCTb()\iY, ZCTb()\iW, ZCTb()\iH, 3, 3, lDown)
							ElseIf iIndex = iZCTbHot
								RoundBox(ZCTb()\iX, ZCTb()\iY, ZCTb()\iW, ZCTb()\iH, 3, 3, lHot)
							ElseIf iState & #ZC_TBSTATE_CHECKED
								RoundBox(ZCTb()\iX, ZCTb()\iY, ZCTb()\iW, ZCTb()\iH, 3, 3, lCheck)
							EndIf

						EndIf

						If iState & #ZC_TBSTATE_CHECKED	; checked: also a thin frame, so it shows on hover too
							DrawingMode(#PB_2DDrawing_Outlined)
							RoundBox(ZCTb()\iX, ZCTb()\iY, ZCTb()\iW, ZCTb()\iH, 3, 3, lEdge)
							DrawingMode(#PB_2DDrawing_Default)
						EndIf

						; icon, centred in the button's width; faded when the button is disabled
						iX = ZCTb()\iX + (ZCTb()\iW - iIcon) / 2
						iY = ZCTb()\iY + iPad

						If ZCTb()\iScaled And IsImage(ZCTb()\iScaled)

							If iState & #ZC_TBSTATE_ENABLED
								DrawAlphaImage(ImageID(ZCTb()\iScaled), iX, iY)
							Else
								DrawAlphaImage(ImageID(ZCTb()\iScaled), iX, iY, 90)
							EndIf

						EndIf

						; text under the icon
						If bZCTbText And iZCTbFont
							DrawingMode(#PB_2DDrawing_Transparent)

							; [ZC-TbWrap] changed - one or two lines, each centred (was one line)
							If iState & #ZC_TBSTATE_ENABLED
								lLabel = lText
							Else
								lLabel = lTextOff
							EndIf

							iTextY = iY + iIcon + DesktopScaledY(2)
							DrawText(ZCTb()\iX + (ZCTb()\iW - TextWidth(ZCTb()\sLabel)) / 2,	iTextY,							ZCTb()\sLabel,		lLabel)

							If ZCTb()\sLabel2 <> ""
								DrawText(ZCTb()\iX + (ZCTb()\iW - TextWidth(ZCTb()\sLabel2)) / 2,	iTextY + TextHeight("Ag"),	ZCTb()\sLabel2,	lLabel)
							EndIf


							DrawingMode(#PB_2DDrawing_Default)
						EndIf

				EndSelect

			Next

			; a thin line on the side that faces the editor
			Select iZCTbPos
				Case 0	:	Box(0,					OutputHeight() - 1,	OutputWidth(),	1,				lEdge)	; top
				Case 1	:	Box(0,					0,					OutputWidth(),	1,				lEdge)	; bottom
				Case 2	:	Box(OutputWidth() - 1,	0,					1,				OutputHeight(),	lEdge)	; left
				Case 3	:	Box(0,					0,					1,				OutputHeight(),	lEdge)	; right
			EndSelect

			StopDrawing()
		EndIf
		
		ZC_TB_Log("Draw: end")	; [ZC-TbLog]

	EndProcedure


	Procedure.i iZC_TB_HitTest()	; [ZC-Toolbar] the button (list index) under the mouse, -1 = none
		Protected iMX.i = GetGadgetAttribute(iZCTbCanvas, #PB_Canvas_MouseX)
		Protected iMY.i = GetGadgetAttribute(iZCTbCanvas, #PB_Canvas_MouseY)

		ForEach ZCTb()

			If ZCTb()\iKind = #ZC_TbKindButton

				If iMX >= ZCTb()\iX And iMX < ZCTb()\iX + ZCTb()\iW And iMY >= ZCTb()\iY And iMY < ZCTb()\iY + ZCTb()\iH
					ProcedureReturn ListIndex(ZCTb())
				EndIf

			EndIf

		Next

		ProcedureReturn -1
	EndProcedure


	; [ZC-Toolbar] the toolbar's place, size or text changed: measure again and lay the window out again
	Procedure ZC_TB_Changed()
		ZC_TB_Measure()
		ResizeMainWindow()
		ZC_TB_Draw()
	EndProcedure


	Procedure ZC_TB_MenuEvent()	; [ZC-Toolbar] the right-click menu
		ZC_TB_Log("Menu: item " + Str(EventMenu()))	; [ZC-TbLog]

		Select EventMenu()
			Case #ZC_TbMenuTop		:	iZCTbPos	= 0
			Case #ZC_TbMenuBottom	:	iZCTbPos	= 1
			Case #ZC_TbMenuLeft		:	iZCTbPos	= 2
			Case #ZC_TbMenuRight	:	iZCTbPos	= 3
			Case #ZC_TbMenuSize16	:	iZCTbSize	= 16
			Case #ZC_TbMenuSize24	:	iZCTbSize	= 24
			Case #ZC_TbMenuSize32	:	iZCTbSize	= 32
			Case #ZC_TbMenuSize48	:	iZCTbSize	= 48
			Case #ZC_TbMenuText		:	bZCTbText	= 1 - bZCTbText

			Case #ZC_TbMenuHide		; Preferences > General > "Show main Toolbar" brings it back
				ShowMainToolbar = 0
				UpdateToolbarView()
				ProcedureReturn
		EndSelect

		ZC_TB_Changed()
	EndProcedure


	Procedure ZC_TB_ShowMenu()	; [ZC-Toolbar] right-click: where, how big, text, hide
		Protected iItem.i

		If iZCTbPopup And IsMenu(iZCTbPopup)
			FreeMenu(iZCTbPopup)
		EndIf

		iZCTbPopup = CreatePopupMenu(#PB_Any)

		If iZCTbPopup
			MenuItem(#ZC_TbMenuTop,		"Toolbar at the top")
			MenuItem(#ZC_TbMenuBottom,	"Toolbar at the bottom")
			MenuItem(#ZC_TbMenuLeft,	"Toolbar on the left")
			MenuItem(#ZC_TbMenuRight,	"Toolbar on the right")
			MenuBar()
			MenuItem(#ZC_TbMenuSize16,	"Small icons (16)")
			MenuItem(#ZC_TbMenuSize24,	"Medium icons (24)")
			MenuItem(#ZC_TbMenuSize32,	"Large icons (32)")
			MenuItem(#ZC_TbMenuSize48,	"Extra large icons (48)")
			MenuBar()
			MenuItem(#ZC_TbMenuText,	"Text under the icons")
			MenuBar()
			MenuItem(#ZC_TbMenuHide,	"Hide the toolbar")

			SetMenuItemState(iZCTbPopup, #ZC_TbMenuTop + iZCTbPos, #True)

			Select iZCTbSize
				Case 24	:	SetMenuItemState(iZCTbPopup, #ZC_TbMenuSize24, #True)
				Case 32	:	SetMenuItemState(iZCTbPopup, #ZC_TbMenuSize32, #True)
				Case 48	:	SetMenuItemState(iZCTbPopup, #ZC_TbMenuSize48, #True)
				Default	:	SetMenuItemState(iZCTbPopup, #ZC_TbMenuSize16, #True)
			EndSelect

			SetMenuItemState(iZCTbPopup, #ZC_TbMenuText, bZCTbText)

			For iItem = #ZC_TbMenuTop To #ZC_TbMenuHide
				BindMenuEvent(iZCTbPopup, iItem, @ZC_TB_MenuEvent())
			Next

			DisplayPopupMenu(iZCTbPopup, WindowID(#WINDOW_Main))
		EndIf

	EndProcedure


	Procedure ZC_TB_CanvasEvent()	; [ZC-Toolbar] mouse on the toolbar
		Protected iHit.i
		
		If EventType() <> #PB_EventType_MouseMove					; [ZC-TbLog]
			ZC_TB_Log("Canvas event " + Str(EventType()))	; [ZC-TbLog]
		EndIf													; [ZC-TbLog]

		Select EventType()

			Case #PB_EventType_MouseMove
				iHit = iZC_TB_HitTest()

				If iHit <> iZCTbHot
					iZCTbHot = iHit

					If iHit >= 0
						SelectElement(ZCTb(), iHit)
						GadgetToolTip(iZCTbCanvas, ZCTb()\sTip)
					Else
						GadgetToolTip(iZCTbCanvas, "")
					EndIf

					ZC_TB_Draw()
				EndIf

			Case #PB_EventType_MouseLeave
				iZCTbHot = -1
				ZC_TB_Draw()

			Case #PB_EventType_LeftButtonDown
				iZCTbDown = iZC_TB_HitTest()
				ZC_TB_Draw()

			Case #PB_EventType_LeftButtonUp
				iHit = iZC_TB_HitTest()

				If iHit >= 0 And iHit = iZCTbDown
					SelectElement(ZCTb(), iHit)

					If iZC_TB_State(ZCTb()\iId) & #ZC_TBSTATE_ENABLED	; the same message as the menu item: the IDE handles it as always
						PostMessage_(WindowID(#WINDOW_Main), #WM_COMMAND, ZCTb()\iId & $FFFF, 0)
					EndIf

				EndIf

				iZCTbDown = -1
				ZC_TB_Draw()

			Case #PB_EventType_RightButtonUp
				ZC_TB_ShowMenu()

		EndSelect

	EndProcedure


	Procedure ZC_TB_Timer()	; [ZC-Toolbar] repaint when a button got enabled / disabled / checked
		Protected sStates.s

		If EventTimer() <> #ZC_TbTimer Or IsGadget(iZCTbCanvas) = 0 Or ShowMainToolbar = 0
			ProcedureReturn
		EndIf

		ForEach ZCTb()

			If ZCTb()\iKind = #ZC_TbKindButton
				sStates + Chr(65 + (iZC_TB_State(ZCTb()\iId) & $0F))
			EndIf

		Next

		If sStates <> sZCTbStates
			ZC_TB_Log("Timer: states changed")	; [ZC-TbLog]
			sZCTbStates = sStates
			ZC_TB_Draw()
		EndIf

	EndProcedure


	Procedure ZC_TB_Create()	; [ZC-Toolbar] called once by CreateGUI() (main window gadget list open)
		iZCTbCanvas = CanvasGadget(#PB_Any, 0, 0, 0, 0)
		BindGadgetEvent(iZCTbCanvas, @ZC_TB_CanvasEvent())
		AddWindowTimer(#WINDOW_Main, #ZC_TbTimer, 250)
		BindEvent(#PB_Event_Timer, @ZC_TB_Timer(), #WINDOW_Main)
	EndProcedure


	; [ZC-Toolbar] the IDE toolbar was built: measure ours and keep the IDE's own one hidden
	Procedure ZC_TB_Built()
		ZC_TB_Log("Built: start, IDE toolbar handle " + Str(*MainToolbar))	; [ZC-TbLog]

		If *MainToolbar
			ShowWindow_(*MainToolbar, #SW_HIDE)
		EndIf

		ZC_TB_Measure()
		sZCTbStates = ""	; draw at the next check for sure
		ZC_TB_Log("Built: end")	; [ZC-TbLog]
	EndProcedure


	Procedure.i iZC_TB_Thick()	; [ZC-Toolbar] how much room the toolbar takes (window units), 0 when hidden

		If ShowMainToolbar = 0 Or IsGadget(iZCTbCanvas) = 0
			ProcedureReturn 0
		EndIf

		If iZC_TB_Vertical()
			ProcedureReturn DesktopUnscaledX(iZCTbThickPx)
		EndIf

		ProcedureReturn DesktopUnscaledY(iZCTbThickPx)
	EndProcedure


	Procedure ZC_TB_Place(iX.i, iY.i, iWidth.i, iHeight.i)	; [ZC-Toolbar] ResizeMainWindow(): put the toolbar there
		ZC_TB_Log("Place: " + Str(iX) + ", " + Str(iY) + ", " + Str(iWidth) + " x " + Str(iHeight) + "  (show " + Str(ShowMainToolbar) + ")")	; [ZC-TbLog]

		If IsGadget(iZCTbCanvas) = 0
			ProcedureReturn
		EndIf

		If ShowMainToolbar = 0
			HideGadget(iZCTbCanvas, #True)
			ProcedureReturn
		EndIf

		If GadgetX(iZCTbCanvas) <> iX Or GadgetY(iZCTbCanvas) <> iY Or GadgetWidth(iZCTbCanvas) <> iWidth Or GadgetHeight(iZCTbCanvas) <> iHeight
			ResizeGadget(iZCTbCanvas, iX, iY, iWidth, iHeight)
			ZC_TB_Draw()
		EndIf

		HideGadget(iZCTbCanvas, #False)
	EndProcedure


CompilerElse	; Linux / macOS: the normal toolbar

	Procedure ZC_TB_Reset()
	EndProcedure

	Procedure ZC_TB_AddButton(iId.i, iImage.i, sTip.s)
	EndProcedure

	Procedure ZC_TB_AddSeparator()
	EndProcedure

	Procedure ZC_TB_AddSpace(iId.i)
	EndProcedure

	Procedure ZC_TB_Create()
	EndProcedure

	Procedure ZC_TB_Built()
	EndProcedure

	Procedure ZC_TB_Changed()
	EndProcedure

	Procedure.i iZC_TB_Thick()
		ProcedureReturn 0
	EndProcedure

	Procedure ZC_TB_Place(iX.i, iY.i, iWidth.i, iHeight.i)
	EndProcedure

CompilerEndIf
