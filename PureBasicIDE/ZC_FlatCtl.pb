; --------------------------------------------------------------------------------------------
;  [ZC-Licence] Copyright (c) 2026 Zeb (github.com/sZebuddi). Written by Zeb & Claude.
;  Part of an unofficial modified PureBasic IDE. Licensed under the GNU GPL v3 -
;  see LICENSE in the project root. Not made or supported by Fantaisie Software.
;  [ZC-Credit] Extra term (GPL v3 s.7b): keep the Zeb & Claude credit - see ZC-NOTICE.txt.
; --------------------------------------------------------------------------------------------
;  [ZC-ModernFlat] New file - added by Zeb & Claude, 09/12/2026
;  Last updated : 10/12/2026 UK   (version 5 [ZC-ModernAll2] also group frames, sliders and the tick boxes in lists and trees);  10/12/2026 UK   (version 4 [ZC-ModernAll] every window: its buttons, tick boxes, round buttons, text boxes, drop-downs and tabs are found and drawn flat by themselves);  10/12/2026 UK   (version 3 [ZC-ModernFindWin] #ZC_FlatCtl_Push and #ZC_FlatCtl_Combo, right-aligned tick boxes, a teal edge with the keyboard);  09/12/2026 UK   (version 2 [ZC-ModernAbout] #ZC_FlatCtl_Accent: a teal main button);  09/12/2026 UK   (version 1 [ZC-ModernFlat] Modern look step 6: the small icon bars, < > buttons,
;                 filter boxes and Regex tick boxes of the tool panels drawn flat)
;
;  In the modern look (giZCModern, ZC_Theme.pbi) the gadgets handed to ZC_FlatCtl_Add() are drawn flat:
;    - #ZC_FlatCtl_Button  icon / text buttons: no 3D edge; a raised fill under the mouse, a teal line when pressed in
;    - #ZC_FlatCtl_Check   tick boxes: a flat square, filled teal with a tick when ticked
;    - #ZC_FlatCtl_Edit    text boxes: a thin border (teal while typing in it), the panel colour, a little room inside
;    - #ZC_FlatCtl_Push    a dialog's buttons: raised, a thin border (teal under the mouse) [ZC-ModernFindWin]
;    - #ZC_FlatCtl_Combo   drop-down boxes: a thin border (teal while in use), a flat arrow [ZC-ModernFindWin]
;    as the Welcome page's filter box. Each is subclassed once; ZC_FlatCtl_Check() (Preferences) switches them on / off,
;  so the classic look is exactly as before. The panels make their gadgets again when moved: they call ZC_FlatCtl_Add() again.
;  Windows only (Linux: the procedures at the end do nothing).
; --------------------------------------------------------------------------------------------

; #ZC_FlatCtl_Button / _Check / _Edit: in Declarations.pb (the panels use them before this file is included)

CompilerIf Defined(ZC_FlatCtl_Button, #PB_Constant) = #False	; [ZC-ModernAll] the separate debugger has no Declarations.pb

	Enumeration 1
		#ZC_FlatCtl_Button
		#ZC_FlatCtl_Check
		#ZC_FlatCtl_Edit
		#ZC_FlatCtl_Accent
		#ZC_FlatCtl_Push
		#ZC_FlatCtl_Combo
		#ZC_FlatCtl_Radio
		#ZC_FlatCtl_Tab
		#ZC_FlatCtl_Group
		#ZC_FlatCtl_Slider
		#ZC_FlatCtl_List
	EndEnumeration

CompilerEndIf

CompilerIf #CompileWindows

	#ZC_FlatCtl_MultiLine	= $2000		; [ZC-ModernAll] BS_MULTILINE

	; [ZC-ModernAll2] Windows' numbers for the track bar and the lists (not all known to PureBasic)
	#ZC_FlatCtl_TBM_GetPos		= #WM_USER
	#ZC_FlatCtl_TBM_SetPos		= #WM_USER + 5
	#ZC_FlatCtl_TBM_GetTicPos	= #WM_USER + 15
	#ZC_FlatCtl_TBM_GetNumTics	= #WM_USER + 16
	#ZC_FlatCtl_TBM_GetThumb	= #WM_USER + 25
	#ZC_FlatCtl_TBM_GetChannel	= #WM_USER + 26
	#ZC_FlatCtl_LVM_SetImages	= $1003
	#ZC_FlatCtl_LVM_GetExStyle	= $1037
	#ZC_FlatCtl_TVM_SetImages	= $1109
	#ZC_FlatCtl_StateImages		= 2			; LVSIL_STATE / TVSIL_STATE

	Global NewMap gmp_ZCFlatCtl.i()		; the gadgets handed in (key Str(gadget)) -> their kind

	; the colour the parent paints behind it (the tool panel's own), lFallback if it can't say
	Procedure.i iZC_FlatCtl_ParentBack(hWnd.i, hDC.i, lFallback.l)
		Protected hBrush.i, stBrush.LOGBRUSH

		hBrush = SendMessage_(GetParent_(hWnd), #WM_CTLCOLORSTATIC, hDC, hWnd)

		If hBrush And GetObject_(hBrush, SizeOf(LOGBRUSH), @stBrush) And stBrush\lbStyle = #BS_SOLID
			ProcedureReturn stBrush\lbColor & $FFFFFF
		EndIf

		ProcedureReturn lFallback
	EndProcedure

	; [ZC-ModernAll] the text of a control by its handle (it may not be one of our gadgets)
	Procedure.s sZC_FlatCtl_Text(hWnd.i)
		Protected iLen.i = GetWindowTextLength_(hWnd), sText.s

		If iLen > 0
			sText = Space(iLen + 1)
			GetWindowText_(hWnd, @sText, iLen + 1)
			sText = PeekS(@sText)
		EndIf

		ProcedureReturn sText
	EndProcedure

	; [ZC-ModernAll] a text in a rectangle, as the control's style wants it (centred / left / right, on more lines, "&" = no sign)
	Procedure ZC_FlatCtl_DrawText(hWnd.i, hDC.i, hFont.i, sText.s, iLeft.i, iTop.i, iRight.i, iBottom.i, lColour.l, iAlign.i)
		Protected stText.RECT, stSize.RECT, hOldFont.i, iFlags.i = iAlign | $100000	; DT_HIDEPREFIX

		If sText = "" Or hDC = 0
			ProcedureReturn
		EndIf

		If hFont
			hOldFont = SelectObject_(hDC, hFont)
		EndIf

		stText\left		= iLeft
		stText\top		= iTop
		stText\right	= iRight
		stText\bottom	= iBottom
		SetBkMode_(hDC, #TRANSPARENT)
		SetTextColor_(hDC, lColour)

		If GetWindowLongPtr_(hWnd, #GWL_STYLE) & #ZC_FlatCtl_MultiLine
			CopyStructure(@stText, @stSize, RECT)
			DrawText_(hDC, @sText, -1, @stSize, iFlags | #DT_WORDBREAK | #DT_CALCRECT)
			stText\top + (iBottom - iTop - (stSize\bottom - stSize\top)) / 2
			DrawText_(hDC, @sText, -1, @stText, iFlags | #DT_WORDBREAK)
		Else
			DrawText_(hDC, @sText, -1, @stText, iFlags | #DT_SINGLELINE | #DT_VCENTER)
		EndIf

		If hFont
			SelectObject_(hDC, hOldFont)
		EndIf

	EndProcedure

	; a button or a tick box drawn into an image, then onto the window in one go (no flicker)
	Procedure ZC_FlatCtl_Paint(hWnd.i, iGadget.i, iKind.i)
		Protected stPaint.PAINTSTRUCT, stRect.RECT, stBmp.BITMAP, hDC.i, hMem.i, hOld.i, hFont.i
		Protected iImg.i, iW.i, iH.i, iX.i, iY.i, iBox.i, iState.i, bChecked.b, bHot.b, bOn.b, bPushed.b
		Protected bKeys.b, iTextX.i		; [ZC-ModernFindWin]
		Protected lBack.l, lText.l, iImage.i, sText.s, hDraw.i, iAlign.i, dMid.d, dSize.d		; [ZC-ModernAll] + hDraw, iAlign, dMid, dSize

		hDC = BeginPaint_(hWnd, @stPaint)
		GetClientRect_(hWnd, @stRect)
		iW = stRect\right
		iH = stRect\bottom

		If iW > 0 And iH > 0
			iState		= SendMessage_(hWnd, #BM_GETSTATE, 0, 0)
			bChecked	= Bool(SendMessage_(hWnd, #BM_GETCHECK, 0, 0) = #BST_CHECKED)
			bPushed		= Bool(iState & #BST_PUSHED)
			bHot		= Bool(GetProp_(hWnd, "ZCFcHot"))
			bOn			= Bool(IsWindowEnabled_(hWnd))
			bKeys		= Bool(GetFocus_() = hWnd And SendMessage_(hWnd, $0129, 0, 0) & 1 = 0)	; [ZC-ModernFindWin] reached with the keyboard ($0129 = WM_QUERYUISTATE, 1 = UISF_HIDEFOCUS)
			lBack		= iZC_FlatCtl_ParentBack(hWnd, hDC, gstZCTheme\lPanel)
			lText		= gstZCTheme\lText
			hFont		= SendMessage_(hWnd, #WM_GETFONT, 0, 0)
			sText		= sZC_FlatCtl_Text(hWnd)	; [ZC-ModernAll] was GetGadgetText()

			If bOn = #False
				lText = gstZCTheme\lTextDim
			EndIf

			iImg = CreateImage(#PB_Any, iW, iH, 24, lBack)

			iAlign = #DT_CENTER							; [ZC-ModernAll] #PB_Button_Left / _Right

			If GetWindowLongPtr_(hWnd, #GWL_STYLE) & #BS_CENTER = #BS_LEFT
				iAlign = #DT_LEFT
			ElseIf GetWindowLongPtr_(hWnd, #GWL_STYLE) & #BS_CENTER = #BS_RIGHT
				iAlign = #DT_RIGHT
			EndIf

			If iImg And iKind = #ZC_FlatCtl_Radio And StartVectorDrawing(ImageVectorOutput(iImg))	; [ZC-ModernAll] a round button (smooth)
				dSize	= DesktopScaledY(14)
				dMid	= iH / 2

				If bChecked
					AddPathCircle(dSize / 2, dMid, dSize / 2)

					If bOn
						VectorSourceColor(gstZCTheme\lAccent | $FF000000)
					Else
						VectorSourceColor(gstZCTheme\lTextDim | $FF000000)
					EndIf

					FillPath()
					AddPathCircle(dSize / 2, dMid, dSize / 5)
					VectorSourceColor(gstZCTheme\lOnAccent | $FF000000)
					FillPath()
				Else
					AddPathCircle(dSize / 2, dMid, dSize / 2 - 1)

					If (bHot Or bKeys) And bOn
						VectorSourceColor(gstZCTheme\lAccent | $FF000000)
					Else
						VectorSourceColor(gstZCTheme\lTextDim | $FF000000)
					EndIf

					StrokePath(1.2)
				EndIf

				StopVectorDrawing()
			EndIf

			If iImg
				hDraw = StartDrawing(ImageOutput(iImg))
			EndIf

			If hDraw

				If hFont
					DrawingFont(hFont)
				EndIf

				DrawingMode(#PB_2DDrawing_Transparent)

				If iKind = #ZC_FlatCtl_Accent And bOn		; [ZC-ModernAbout] the teal main button

					If bPushed
						Box(0, 0, iW, iH, gstZCTheme\lRaised)
						ZC_FlatCtl_DrawText(hWnd, hDraw, hFont, sText, 0, 0, iW, iH, gstZCTheme\lText, iAlign)
					Else
						Box(0, 0, iW, iH, gstZCTheme\lAccent)

						If bHot Or bKeys		; [ZC-ModernFindWin]
							DrawingMode(#PB_2DDrawing_Outlined)
							Box(0, 0, iW, iH, gstZCTheme\lText)
							DrawingMode(#PB_2DDrawing_Transparent)
						EndIf

						ZC_FlatCtl_DrawText(hWnd, hDraw, hFont, sText, 0, 0, iW, iH, gstZCTheme\lOnAccent, iAlign)
					EndIf

				ElseIf iKind = #ZC_FlatCtl_Push Or iKind = #ZC_FlatCtl_Accent		; [ZC-ModernFindWin] a dialog's button

					If bPushed Or bChecked
						Box(0, 0, iW, iH, gstZCTheme\lBorder)
					ElseIf bOn
						Box(0, 0, iW, iH, gstZCTheme\lRaised)
					EndIf

					DrawingMode(#PB_2DDrawing_Outlined)

					If bOn And (bHot Or bKeys Or bChecked)
						Box(0, 0, iW, iH, gstZCTheme\lAccent)
					Else
						Box(0, 0, iW, iH, gstZCTheme\lBorder)
					EndIf

					DrawingMode(#PB_2DDrawing_Transparent)
					ZC_FlatCtl_DrawText(hWnd, hDraw, hFont, sText, DesktopScaledX(5), 0, iW - DesktopScaledX(5), iH, lText, iAlign)

				ElseIf iKind = #ZC_FlatCtl_Button

					If bPushed
						Box(0, 0, iW, iH, gstZCTheme\lBorder)
					ElseIf (bHot And bOn) Or bChecked
						Box(0, 0, iW, iH, gstZCTheme\lRaised)
					EndIf

					If bChecked		; a toggle button that is in
						Box(DesktopScaledX(3), iH - DesktopScaledY(2), iW - DesktopScaledX(6), DesktopScaledY(2), gstZCTheme\lAccent)
					EndIf

					If iGadget <> -1		; [ZC-ModernAll]
						iImage = GetGadgetAttribute(iGadget, #PB_Button_Image)
					EndIf

					If iImage And GetObject_(iImage, SizeOf(BITMAP), @stBmp)
						iX = (iW - stBmp\bmWidth) / 2
						iY = (iH - Abs(stBmp\bmHeight)) / 2
						DrawingMode(#PB_2DDrawing_AlphaBlend)

						If bOn
							DrawAlphaImage(iImage, iX, iY)
						Else
							DrawAlphaImage(iImage, iX, iY, 90)
						EndIf

					ElseIf sText <> ""
						DrawText((iW - TextWidth(sText)) / 2, (iH - TextHeight(sText)) / 2, sText, lText)
					EndIf

				Else		; #ZC_FlatCtl_Check, _Radio
					iBox	= DesktopScaledY(14)
					iY		= (iH - iBox) / 2

					If iKind = #ZC_FlatCtl_Radio	; [ZC-ModernAll] drawn above

					ElseIf bChecked

						If bOn
							Box(0, iY, iBox, iBox, gstZCTheme\lAccent)
						Else		; [ZC-ModernFindWin] ticked but greyed
							Box(0, iY, iBox, iBox, gstZCTheme\lTextDim)
						EndIf

						LineXY(DesktopScaledX(3), iY + iBox / 2, iBox * 2 / 5, iY + iBox - DesktopScaledY(4), gstZCTheme\lOnAccent)		; the tick, 2 px
						LineXY(DesktopScaledX(3), iY + iBox / 2 + 1, iBox * 2 / 5, iY + iBox - DesktopScaledY(3), gstZCTheme\lOnAccent)
						LineXY(iBox * 2 / 5, iY + iBox - DesktopScaledY(4), iBox - DesktopScaledX(3), iY + DesktopScaledY(3), gstZCTheme\lOnAccent)
						LineXY(iBox * 2 / 5, iY + iBox - DesktopScaledY(3), iBox - DesktopScaledX(3), iY + DesktopScaledY(4), gstZCTheme\lOnAccent)
					Else
						DrawingMode(#PB_2DDrawing_Outlined)

						If (bHot Or bKeys) And bOn		; [ZC-ModernFindWin]
							Box(0, iY, iBox, iBox, gstZCTheme\lAccent)
						Else
							Box(0, iY, iBox, iBox, gstZCTheme\lTextDim)
						EndIf

						DrawingMode(#PB_2DDrawing_Transparent)

						If SendMessage_(hWnd, #BM_GETCHECK, 0, 0) = #BST_INDETERMINATE	; [ZC-ModernAll] neither
							Box(iBox / 4, iY + iBox / 4, iBox - 2 * (iBox / 4), iBox - 2 * (iBox / 4), gstZCTheme\lAccent)
						EndIf

					EndIf

					iTextX = iBox + DesktopScaledX(5)

					If GetWindowLongPtr_(hWnd, #GWL_STYLE) & #BS_RIGHT	; [ZC-ModernFindWin] #PB_CheckBox_Right: its text ends at the right edge

						If iW - TextWidth(sText) > iTextX
							iTextX = iW - TextWidth(sText)
						EndIf

					EndIf

					ZC_FlatCtl_DrawText(hWnd, hDraw, hFont, sText, iTextX, 0, iW, iH, lText, #DT_LEFT)
				EndIf

				StopDrawing()
				hMem = CreateCompatibleDC_(hDC)

				If hMem
					hOld = SelectObject_(hMem, ImageID(iImg))
					BitBlt_(hDC, 0, 0, iW, iH, hMem, 0, 0, #SRCCOPY)
					SelectObject_(hMem, hOld)
					DeleteDC_(hMem)
				EndIf

			EndIf

			If iImg
				FreeImage(iImg)
			EndIf

		EndIf

		EndPaint_(hWnd, @stPaint)
	EndProcedure

	; [ZC-ModernFindWin] added 10/12/2026 - a drop-down box: drawn into an image, then onto the window around its edit field
	Procedure ZC_FlatCtl_PaintCombo(hWnd.i, iGadget.i)
		Protected stPaint.PAINTSTRUCT, stRect.RECT, stEdit.RECT, stInfo.COMBOBOXINFO, stBrush.LOGBRUSH
		Protected hDC.i, hMem.i, hOld.i, hFont.i, hBrush.i, hEdit.i, hFocus.i, iImg.i, iW.i, iH.i, iX.i, iY.i, iStep.i
		Protected lBack.l, lText.l, lLine.l, sText.s

		hDC = BeginPaint_(hWnd, @stPaint)
		GetClientRect_(hWnd, @stRect)
		iW				= stRect\right
		iH				= stRect\bottom
		stInfo\cbSize	= SizeOf(COMBOBOXINFO)

		If iW > 0 And iH > 0 And SendMessage_(hWnd, $164, 0, @stInfo)	; $164 = CB_GETCOMBOBOXINFO
			lBack	= gstZCTheme\lRaised
			lText	= gstZCTheme\lText
			lLine	= gstZCTheme\lBorder
			hFont	= SendMessage_(hWnd, #WM_GETFONT, 0, 0)
			hFocus	= GetFocus_()

			If stInfo\hwndItem And stInfo\hwndItem <> hWnd
				hEdit = stInfo\hwndItem
			EndIf

			If hEdit		; the same colour as the edit field in it

				If IsWindowEnabled_(hEdit)
					hBrush = SendMessage_(hWnd, #WM_CTLCOLOREDIT, hDC, hEdit)
				Else
					hBrush = SendMessage_(hWnd, #WM_CTLCOLORSTATIC, hDC, hEdit)
				EndIf

				If hBrush And GetObject_(hBrush, SizeOf(LOGBRUSH), @stBrush) And stBrush\lbStyle = #BS_SOLID
					lBack = stBrush\lbColor & $FFFFFF
				EndIf

			EndIf

			If IsWindowEnabled_(hWnd) = 0
				lText = gstZCTheme\lTextDim

				If hEdit = 0
					lBack = iZC_FlatCtl_ParentBack(hWnd, hDC, gstZCTheme\lPanel)
				EndIf

			ElseIf hFocus = hWnd Or (hEdit And hFocus = hEdit) Or GetProp_(hWnd, "ZCFcHot") Or SendMessage_(hWnd, #CB_GETDROPPEDSTATE, 0, 0)
				lLine = gstZCTheme\lAccent
			EndIf

			iImg = CreateImage(#PB_Any, iW, iH, 24, lBack)

			If iImg And StartDrawing(ImageOutput(iImg))

				If hEdit = 0		; the chosen line (an edit field shows its own text)
					sText = sZC_FlatCtl_Text(hWnd)	; [ZC-ModernAll] was GetGadgetText()

					If hFont
						DrawingFont(hFont)
					EndIf

					DrawingMode(#PB_2DDrawing_Transparent)
					ClipOutput(0, 0, stInfo\rcButton\left, iH)
					DrawText(DesktopScaledX(5), (iH - TextHeight(sText)) / 2, sText, lText)
					UnclipOutput()
				EndIf

				iX = (stInfo\rcButton\left + stInfo\rcButton\right) / 2
				iY = iH / 2 + DesktopScaledY(2)

				For iStep = 0 To DesktopScaledX(4)		; the arrow: a "v", 2 px thick
					Plot(iX - iStep, iY - iStep, lText)
					Plot(iX - iStep, iY - iStep + 1, lText)
					Plot(iX + iStep, iY - iStep, lText)
					Plot(iX + iStep, iY - iStep + 1, lText)
				Next

				DrawingMode(#PB_2DDrawing_Outlined)
				Box(0, 0, iW, iH, lLine)
				StopDrawing()
				hMem = CreateCompatibleDC_(hDC)

				If hMem

					If hEdit		; not over the edit field
						GetWindowRect_(hEdit, @stEdit)
						MapWindowPoints_(0, hWnd, @stEdit, 2)
						ExcludeClipRect_(hDC, stEdit\left, stEdit\top, stEdit\right, stEdit\bottom)
					EndIf

					hOld = SelectObject_(hMem, ImageID(iImg))
					BitBlt_(hDC, 0, 0, iW, iH, hMem, 0, 0, #SRCCOPY)
					SelectObject_(hMem, hOld)
					DeleteDC_(hMem)
				EndIf

			EndIf

			If iImg
				FreeImage(iImg)
			EndIf

		EndIf

		EndPaint_(hWnd, @stPaint)
	EndProcedure

	; the border of a flat text box (in place of the 3D edge)
	Procedure ZC_FlatCtl_EditFrame(hWnd.i)
		Protected stRect.RECT, hDC.i, hBrush.i

		GetWindowRect_(hWnd, @stRect)
		OffsetRect_(@stRect, -stRect\left, -stRect\top)
		hDC = GetWindowDC_(hWnd)

		If hDC

			If GetFocus_() = hWnd
				hBrush = CreateSolidBrush_(gstZCTheme\lAccent)
			Else
				hBrush = CreateSolidBrush_(gstZCTheme\lBorder)
			EndIf

			If hBrush
				FrameRect_(hDC, @stRect, hBrush)
				DeleteObject_(hBrush)
			EndIf

			If GetWindowLongPtr_(hWnd, #GWL_EXSTYLE) & #WS_EX_CLIENTEDGE	; [ZC-ModernAll] a 2 px edge: its inner line in the box's own colour

				If IsWindowEnabled_(hWnd) = 0 Or GetWindowLongPtr_(hWnd, #GWL_STYLE) & #ES_READONLY
					hBrush = SendMessage_(GetParent_(hWnd), #WM_CTLCOLORSTATIC, hDC, hWnd)
				Else
					hBrush = SendMessage_(GetParent_(hWnd), #WM_CTLCOLOREDIT, hDC, hWnd)
				EndIf

				InflateRect_(@stRect, -1, -1)

				If hBrush
					FrameRect_(hDC, @stRect, hBrush)	; (the window's brush: not ours to delete)
				EndIf

			EndIf

			ReleaseDC_(hWnd, hDC)
		EndIf

	EndProcedure

	; [ZC-ModernAll] added 10/12/2026 - the tabs of a panel: flat words, a teal line under the open one
	Procedure ZC_FlatCtl_PaintTabs(hWnd.i)
		Protected stPaint.PAINTSTRUCT, stAll.RECT, stItem.RECT, stLine.RECT, stTab.TC_ITEM, hDC.i, hBrush.i, hFont.i, hChild.i
		Protected iIndex.i, iCur.i, iRow.i, iList.i, sText.s, lColour.l, lBack.l, bClip.b

		hDC = BeginPaint_(hWnd, @stPaint)

		If hDC = 0
			ProcedureReturn
		EndIf

		hChild = GetWindow_(hWnd, #GW_CHILD)		; not over the open page (it draws itself)

		While hChild

			If IsWindowVisible_(hChild)
				GetWindowRect_(hChild, @stItem)
				MapWindowPoints_(0, hWnd, @stItem, 2)
				ExcludeClipRect_(hDC, stItem\left, stItem\top, stItem\right, stItem\bottom)
			EndIf

			hChild = GetWindow_(hChild, #GW_HWNDNEXT)
		Wend

		GetClientRect_(hWnd, @stAll)
		lBack	= iZC_FlatCtl_ParentBack(hWnd, hDC, gstZCTheme\lPanel)
		hFont	= SendMessage_(hWnd, #WM_GETFONT, 0, 0)
		iCur	= SendMessage_(hWnd, #TCM_GETCURSEL, 0, 0)
		iList	= SendMessage_(hWnd, #TCM_GETIMAGELIST, 0, 0)
		hBrush	= CreateSolidBrush_(lBack)
		FillRect_(hDC, @stAll, hBrush)
		DeleteObject_(hBrush)

		For iIndex = 0 To SendMessage_(hWnd, #TCM_GETITEMCOUNT, 0, 0) - 1

			If SendMessage_(hWnd, #TCM_GETITEMRECT, iIndex, @stItem)

				If stItem\bottom > iRow
					iRow = stItem\bottom
				EndIf

				sText				= Space(260)
				stTab\mask			= #TCIF_TEXT | #TCIF_IMAGE
				stTab\pszText		= @sText
				stTab\cchTextMax	= 259
				stTab\iImage		= -1
				SendMessage_(hWnd, #TCM_GETITEM, iIndex, @stTab)
				sText = PeekS(@sText)

				If iIndex = iCur
					lColour			= gstZCTheme\lText
					stLine\left		= stItem\left + DesktopScaledX(5)
					stLine\right	= stItem\right - DesktopScaledX(5)
					stLine\bottom	= stItem\bottom
					stLine\top		= stItem\bottom - DesktopScaledY(2)
					hBrush = CreateSolidBrush_(gstZCTheme\lAccent)
					FillRect_(hDC, @stLine, hBrush)
					DeleteObject_(hBrush)
				Else
					lColour = gstZCTheme\lTextDim
				EndIf

				If iList And stTab\iImage >= 0
					ImageList_Draw_(iList, stTab\iImage, hDC, stItem\left + DesktopScaledX(6), (stItem\top + stItem\bottom - DesktopScaledY(16)) / 2, 1)
					stItem\left + DesktopScaledX(20)
				EndIf

				ZC_FlatCtl_DrawText(hWnd, hDC, hFont, sText, stItem\left, stItem\top, stItem\right, stItem\bottom - DesktopScaledY(2), lColour, #DT_CENTER)
			EndIf

		Next

		stLine\left		= 0							; a thin line under them all (the teal one is on the tab's own last pixels, above it)
		stLine\right	= stAll\right
		stLine\top		= iRow
		stLine\bottom	= iRow + 1
		hBrush = CreateSolidBrush_(gstZCTheme\lBorder)
		FillRect_(hDC, @stLine, hBrush)
		DeleteObject_(hBrush)
		EndPaint_(hWnd, @stPaint)
	EndProcedure

	; [ZC-ModernAll2] added 10/12/2026 - a group: a thin rounded frame, its name in teal
	Procedure ZC_FlatCtl_PaintGroup(hWnd.i)
		Protected stPaint.PAINTSTRUCT, stAll.RECT, stText.RECT, stSize.SIZE, hDC.i, hFont.i, hOldFont.i, hPen.i, hOldPen.i, hOldBrush.i, hBrush.i
		Protected iRound.i = DesktopScaledX(8), sText.s = sZC_FlatCtl_Text(hWnd), lColour.l = gstZCTheme\lAccent

		hDC = BeginPaint_(hWnd, @stPaint)

		If hDC = 0
			ProcedureReturn
		EndIf

		GetClientRect_(hWnd, @stAll)
		hFont = SendMessage_(hWnd, #WM_GETFONT, 0, 0)

		If hFont
			hOldFont = SelectObject_(hDC, hFont)
		EndIf

		GetTextExtentPoint32_(hDC, @"Ag", 2, @stSize)
		hPen		= CreatePen_(#PS_SOLID, 1, gstZCTheme\lBorder)
		hOldPen		= SelectObject_(hDC, hPen)
		hOldBrush	= SelectObject_(hDC, GetStockObject_(#NULL_BRUSH))
		RoundRect_(hDC, 0, stSize\cy / 2, stAll\right, stAll\bottom, iRound, iRound)
		SelectObject_(hDC, hOldBrush)
		SelectObject_(hDC, hOldPen)
		DeleteObject_(hPen)

		If sText <> ""

			If IsWindowEnabled_(hWnd) = 0
				lColour = gstZCTheme\lTextDim
			EndIf

			DrawText_(hDC, @sText, -1, @stText, #DT_SINGLELINE | #DT_CALCRECT | $100000)		; $100000 = DT_HIDEPREFIX
			OffsetRect_(@stText, DesktopScaledX(10), 0)
			InflateRect_(@stText, DesktopScaledX(4), 0)							; a gap in the frame for it
			hBrush = CreateSolidBrush_(iZC_FlatCtl_ParentBack(hWnd, hDC, gstZCTheme\lPanel))
			FillRect_(hDC, @stText, hBrush)
			DeleteObject_(hBrush)
			InflateRect_(@stText, -DesktopScaledX(4), 0)
			SetBkMode_(hDC, #TRANSPARENT)
			SetTextColor_(hDC, lColour)
			DrawText_(hDC, @sText, -1, @stText, #DT_SINGLELINE | $100000)
		EndIf

		If hFont
			SelectObject_(hDC, hOldFont)
		EndIf

		EndPaint_(hWnd, @stPaint)
	EndProcedure

	; [ZC-ModernAll2] added 10/12/2026 - a track bar: a thin line, teal up to a round teal knob
	Procedure ZC_FlatCtl_PaintSlider(hWnd.i)
		Protected stPaint.PAINTSTRUCT, stAll.RECT, stLine.RECT, stThumb.RECT, hDC.i, hMem.i, hOld.i, iImg.i, iTick.i, iTicks.i, iX.i, iEnd.i
		Protected dX.d, dY.d, dR.d, dThick.d, lBack.l, lKnob.l

		hDC = BeginPaint_(hWnd, @stPaint)

		If hDC = 0
			ProcedureReturn
		EndIf

		GetClientRect_(hWnd, @stAll)

		If stAll\right > 0 And stAll\bottom > 0
			SendMessage_(hWnd, #ZC_FlatCtl_TBM_GetChannel, 0, @stLine)
			SendMessage_(hWnd, #ZC_FlatCtl_TBM_GetThumb, 0, @stThumb)
			lBack	= iZC_FlatCtl_ParentBack(hWnd, hDC, gstZCTheme\lPanel)
			lKnob	= gstZCTheme\lAccent
			dX		= (stThumb\left + stThumb\right) / 2
			dY		= (stLine\top + stLine\bottom) / 2
			dR		= DesktopScaledY(7)
			dThick	= DesktopScaledY(3)

			If IsWindowEnabled_(hWnd) = 0
				lKnob = gstZCTheme\lTextDim
			EndIf

			If GetWindowLongPtr_(hWnd, #GWL_STYLE) & $10 = 0		; $10 = TBS_NOTICKS
				iTicks = SendMessage_(hWnd, #ZC_FlatCtl_TBM_GetNumTics, 0, 0)
			EndIf

			iImg = CreateImage(#PB_Any, stAll\right, stAll\bottom, 24, lBack)

			If iImg

				If StartVectorDrawing(ImageVectorOutput(iImg))
					VectorSourceColor(gstZCTheme\lBorder | $FF000000)
					MovePathCursor(stLine\left, dY)
					AddPathLine(stLine\right, dY)
					StrokePath(dThick, #PB_Path_RoundEnd)
					VectorSourceColor(lKnob | $FF000000)
					MovePathCursor(stLine\left, dY)
					AddPathLine(dX, dY)
					StrokePath(dThick, #PB_Path_RoundEnd)
					iEnd = stThumb\right - stThumb\left

					For iTick = 0 To iTicks - 1

						If iTick = 0							; the first and last are at the ends of the knob's way
							iX = stLine\left + iEnd / 2
						ElseIf iTick = iTicks - 1
							iX = stLine\right - iEnd / 2
						Else
							iX = SendMessage_(hWnd, #ZC_FlatCtl_TBM_GetTicPos, iTick - 1, 0)
						EndIf

						VectorSourceColor(gstZCTheme\lTextDim | $FF000000)
						AddPathCircle(iX, dY + dR + DesktopScaledY(6), DesktopScaledY(1))
						FillPath()
					Next

					AddPathCircle(dX, dY, dR)
					VectorSourceColor(lKnob | $FF000000)
					FillPath()

					If GetFocus_() = hWnd And SendMessage_(hWnd, $0129, 0, 0) & 1 = 0		; with the keyboard: a ring
						AddPathCircle(dX, dY, dR - 1)
						VectorSourceColor(gstZCTheme\lText | $FF000000)
						StrokePath(1.5)
					EndIf

					StopVectorDrawing()
				EndIf

				hMem = CreateCompatibleDC_(hDC)

				If hMem
					hOld = SelectObject_(hMem, ImageID(iImg))
					BitBlt_(hDC, 0, 0, stAll\right, stAll\bottom, hMem, 0, 0, #SRCCOPY)
					SelectObject_(hMem, hOld)
					DeleteDC_(hMem)
				EndIf

				FreeImage(iImg)
			EndIf

		EndIf

		EndPaint_(hWnd, @stPaint)
	EndProcedure

	; [ZC-ModernAll2] added 10/12/2026 - the tick boxes of a list (or a tree: its first picture is "no box"): not ticked, ticked, in between
	Procedure.i iZC_FlatCtl_CheckImages(bTree.b)
		Protected iSize.i = DesktopScaledX(16), iBox.i = DesktopScaledX(14), hList.i, iImg.i, iIndex.i, iState.i, iX.i, iMask.i = $FF00FF

		hList = ImageList_Create_(iSize, iSize, #ILC_COLOR24 | #ILC_MASK, 4, 0)

		If hList = 0
			ProcedureReturn 0
		EndIf

		iX = (iSize - iBox) / 2

		For iIndex = 0 To 3
			iState	= iIndex - bTree		; 0 not ticked, 1 ticked, 2 in between, others none
			iImg	= CreateImage(#PB_Any, iSize, iSize, 24, iMask)

			If iImg

				If iState >= 0 And iState <= 2 And StartDrawing(ImageOutput(iImg))

					If iState = 1
						Box(iX, iX, iBox, iBox, gstZCTheme\lAccent)
						LineXY(iX + DesktopScaledX(3), iX + iBox / 2, iX + iBox * 2 / 5, iX + iBox - DesktopScaledY(4), gstZCTheme\lOnAccent)
						LineXY(iX + DesktopScaledX(3), iX + iBox / 2 + 1, iX + iBox * 2 / 5, iX + iBox - DesktopScaledY(3), gstZCTheme\lOnAccent)
						LineXY(iX + iBox * 2 / 5, iX + iBox - DesktopScaledY(4), iX + iBox - DesktopScaledX(3), iX + DesktopScaledY(3), gstZCTheme\lOnAccent)
						LineXY(iX + iBox * 2 / 5, iX + iBox - DesktopScaledY(3), iX + iBox - DesktopScaledX(3), iX + DesktopScaledY(4), gstZCTheme\lOnAccent)
					Else

						If iState = 2
							Box(iX + iBox / 4, iX + iBox / 4, iBox - 2 * (iBox / 4), iBox - 2 * (iBox / 4), gstZCTheme\lAccent)
						EndIf

						DrawingMode(#PB_2DDrawing_Outlined)
						Box(iX, iX, iBox, iBox, gstZCTheme\lTextDim)
					EndIf

					StopDrawing()
				EndIf

				ImageList_AddMasked_(hList, ImageID(iImg), iMask)
				FreeImage(iImg)
			EndIf

		Next

		ProcedureReturn hList
	EndProcedure

	; [ZC-ModernAll2] a list or tree given them (hWnd's own procedure iOld is called: ours keeps other pictures out)
	Procedure ZC_FlatCtl_ListChecks(hWnd.i, iOld.i)
		Protected sClass.s = Space(64), bTree.b, hList.i, hGone.i

		GetClassName_(hWnd, @sClass, 63)
		bTree = Bool(LCase(PeekS(@sClass)) = "systreeview32")
		hList = iZC_FlatCtl_CheckImages(bTree)

		If hList

			If bTree
				hGone = CallWindowProc_(iOld, hWnd, #ZC_FlatCtl_TVM_SetImages, #ZC_FlatCtl_StateImages, hList)
			Else
				hGone = CallWindowProc_(iOld, hWnd, #ZC_FlatCtl_LVM_SetImages, #ZC_FlatCtl_StateImages, hList)
			EndIf

			If hGone
				ImageList_Destroy_(hGone)
			EndIf

			If bTree Or GetWindowLongPtr_(hWnd, #GWL_STYLE) & #LVS_SHAREIMAGELISTS	; a list frees its pictures itself, otherwise we do
				SetProp_(hWnd, "ZCFcImages", hList)
			EndIf

		EndIf

	EndProcedure

	Procedure.i iZC_FlatCtl_Proc(hWnd.i, iMsg.i, iWParam.i, iLParam.i)
		Protected iOld.i = GetProp_(hWnd, "ZCFcOld"), iKind.i = GetProp_(hWnd, "ZCFcKind"), iGadget.i = GetProp_(hWnd, "ZCFcGadget") - 1
		Protected iResult.i, stTrack.TRACKMOUSEEVENT

		If iOld = 0
			ProcedureReturn DefWindowProc_(hWnd, iMsg, iWParam, iLParam)
		EndIf

		If iMsg = #WM_NCDESTROY
			SetWindowLongPtr_(hWnd, #GWLP_WNDPROC, iOld)
			RemoveProp_(hWnd, "ZCFcOld")
			RemoveProp_(hWnd, "ZCFcKind")
			RemoveProp_(hWnd, "ZCFcGadget")
			RemoveProp_(hWnd, "ZCFcOn")
			RemoveProp_(hWnd, "ZCFcAuto")	; [ZC-ModernAll]
			RemoveProp_(hWnd, "ZCFcHot")
			iKind	= GetProp_(hWnd, "ZCFcImages")	; [ZC-ModernAll2]
			RemoveProp_(hWnd, "ZCFcImages")
			iResult	= CallWindowProc_(iOld, hWnd, iMsg, iWParam, iLParam)

			If iKind
				ImageList_Destroy_(iKind)
			EndIf

			ProcedureReturn iResult
		EndIf

		If GetProp_(hWnd, "ZCFcOn") = 0 Or (iGadget <> -1 And IsGadget(iGadget) = 0) Or (giZCModern = 0 And GetProp_(hWnd, "ZCFcAuto"))	; [ZC-ModernAll] + -1, ZCFcAuto
			ProcedureReturn CallWindowProc_(iOld, hWnd, iMsg, iWParam, iLParam)
		EndIf

		Select iKind		; [ZC-ModernAll2] added
			Case #ZC_FlatCtl_Group

				If iMsg = #WM_PAINT
					ZC_FlatCtl_PaintGroup(hWnd)
					ProcedureReturn 0
				EndIf

				iResult = CallWindowProc_(iOld, hWnd, iMsg, iWParam, iLParam)

				If iMsg = #WM_SETTEXT Or iMsg = #WM_ENABLE
					InvalidateRect_(hWnd, 0, #True)
				EndIf

				ProcedureReturn iResult

			Case #ZC_FlatCtl_Slider

				Select iMsg
					Case #WM_PAINT
						ZC_FlatCtl_PaintSlider(hWnd)
						ProcedureReturn 0

					Case #WM_ERASEBKGND
						ProcedureReturn 1
				EndSelect

				iResult = CallWindowProc_(iOld, hWnd, iMsg, iWParam, iLParam)

				Select iMsg
					Case #ZC_FlatCtl_TBM_SetPos, #WM_LBUTTONDOWN, #WM_LBUTTONUP, #WM_KEYDOWN, #WM_KEYUP, #WM_MOUSEWHEEL, #WM_SETFOCUS, #WM_KILLFOCUS, #WM_ENABLE, #WM_UPDATEUISTATE
						InvalidateRect_(hWnd, 0, #False)

					Case #WM_MOUSEMOVE

						If GetCapture_() = hWnd
							InvalidateRect_(hWnd, 0, #False)
						EndIf

				EndSelect

				ProcedureReturn iResult

			Case #ZC_FlatCtl_List

				If (iMsg = #ZC_FlatCtl_LVM_SetImages Or iMsg = #ZC_FlatCtl_TVM_SetImages) And iWParam = #ZC_FlatCtl_StateImages And iLParam
					ImageList_Destroy_(iLParam)		; DarkMode's tick boxes again (it makes them for this list alone): ours stay
					ProcedureReturn 0
				EndIf

				ProcedureReturn CallWindowProc_(iOld, hWnd, iMsg, iWParam, iLParam)
		EndSelect

		If iKind = #ZC_FlatCtl_Tab		; [ZC-ModernAll]

			Select iMsg
				Case #WM_PAINT
					ZC_FlatCtl_PaintTabs(hWnd)
					ProcedureReturn 0

				Case #WM_ERASEBKGND
					ProcedureReturn 1
			EndSelect

			ProcedureReturn CallWindowProc_(iOld, hWnd, iMsg, iWParam, iLParam)
		EndIf

		If iKind = #ZC_FlatCtl_Edit

			Select iMsg
				Case #WM_NCPAINT
					CallWindowProc_(iOld, hWnd, iMsg, iWParam, iLParam)	; [ZC-ModernAll] added: its scroll bars
					ZC_FlatCtl_EditFrame(hWnd)
					ProcedureReturn 0

				Case #WM_SETFOCUS, #WM_KILLFOCUS
					iResult = CallWindowProc_(iOld, hWnd, iMsg, iWParam, iLParam)
					ZC_FlatCtl_EditFrame(hWnd)
					ProcedureReturn iResult
			EndSelect

			ProcedureReturn CallWindowProc_(iOld, hWnd, iMsg, iWParam, iLParam)
		EndIf

		If iKind = #ZC_FlatCtl_Combo		; [ZC-ModernFindWin]

			Select iMsg
				Case #WM_PAINT
					ZC_FlatCtl_PaintCombo(hWnd, iGadget)
					ProcedureReturn 0

				Case #WM_ERASEBKGND
					ProcedureReturn 1

				Case #WM_MOUSEMOVE

					If GetProp_(hWnd, "ZCFcHot") = 0
						SetProp_(hWnd, "ZCFcHot", 1)
						stTrack\cbSize		= SizeOf(TRACKMOUSEEVENT)
						stTrack\dwFlags		= #TME_LEAVE
						stTrack\hwndTrack	= hWnd
						TrackMouseEvent_(@stTrack)
						RedrawWindow_(hWnd, 0, 0, #RDW_INVALIDATE | #RDW_NOCHILDREN)
					EndIf

				Case #WM_MOUSELEAVE, #WM_SETFOCUS, #WM_KILLFOCUS, #WM_ENABLE, #WM_SETTEXT, #WM_COMMAND, #WM_LBUTTONDOWN, #WM_LBUTTONUP, #WM_CAPTURECHANGED, #WM_KEYDOWN, #WM_CHAR, #WM_MOUSEWHEEL, #CB_SETCURSEL, #CB_SHOWDROPDOWN

					If iMsg = #WM_MOUSELEAVE
						RemoveProp_(hWnd, "ZCFcHot")
					EndIf

					iResult = CallWindowProc_(iOld, hWnd, iMsg, iWParam, iLParam)
					RedrawWindow_(hWnd, 0, 0, #RDW_INVALIDATE | #RDW_NOCHILDREN)	; not its edit field: that draws itself
					ProcedureReturn iResult
			EndSelect

			ProcedureReturn CallWindowProc_(iOld, hWnd, iMsg, iWParam, iLParam)
		EndIf

		Select iMsg		; buttons and tick boxes
			Case #WM_PAINT
				ZC_FlatCtl_Paint(hWnd, iGadget, iKind)
				ProcedureReturn 0

			Case #WM_ERASEBKGND
				ProcedureReturn 1

			Case #WM_MOUSEMOVE

				If GetProp_(hWnd, "ZCFcHot") = 0
					SetProp_(hWnd, "ZCFcHot", 1)
					stTrack\cbSize		= SizeOf(TRACKMOUSEEVENT)
					stTrack\dwFlags		= #TME_LEAVE
					stTrack\hwndTrack	= hWnd
					TrackMouseEvent_(@stTrack)
					InvalidateRect_(hWnd, 0, #False)
				EndIf

			Case #WM_MOUSELEAVE
				RemoveProp_(hWnd, "ZCFcHot")
				InvalidateRect_(hWnd, 0, #False)

			Case #BM_SETSTATE, #BM_SETCHECK, #WM_ENABLE, #WM_SETTEXT, #WM_LBUTTONDOWN, #WM_LBUTTONUP, #WM_SETFOCUS, #WM_KILLFOCUS, #WM_KEYDOWN, #WM_KEYUP, #WM_UPDATEUISTATE
				iResult = CallWindowProc_(iOld, hWnd, iMsg, iWParam, iLParam)		; Windows draws these straight away: drawn again flat
				InvalidateRect_(hWnd, 0, #False)
				ProcedureReturn iResult
		EndSelect

		ProcedureReturn CallWindowProc_(iOld, hWnd, iMsg, iWParam, iLParam)
	EndProcedure

	; one gadget flat (bOn) or back to its own look
	Procedure ZC_FlatCtl_Set(iGadget.i, iKind.i, bOn.i)
		Protected hWnd.i, iEx.i, iStyle.i

		If IsGadget(iGadget) = 0
			ProcedureReturn
		EndIf

		hWnd = GadgetID(iGadget)

		If bOn And GetProp_(hWnd, "ZCFcAuto")		; [ZC-ModernAll] found by itself before: from now on as asked for
			RemoveProp_(hWnd, "ZCFcAuto")
			RemoveProp_(hWnd, "ZCFcOn")
			SetProp_(hWnd, "ZCFcKind", iKind)
			SetProp_(hWnd, "ZCFcGadget", iGadget + 1)
		EndIf

		If GetProp_(hWnd, "ZCFcOld") = 0

			If bOn = #False
				ProcedureReturn		; never made flat: nothing to undo
			EndIf

			SetProp_(hWnd, "ZCFcKind", iKind)
			SetProp_(hWnd, "ZCFcGadget", iGadget + 1)
			SetProp_(hWnd, "ZCFcOld", SetWindowLongPtr_(hWnd, #GWLP_WNDPROC, @iZC_FlatCtl_Proc()))
		EndIf

		If Bool(GetProp_(hWnd, "ZCFcOn")) = Bool(bOn)
			ProcedureReturn
		EndIf

		If bOn
			SetProp_(hWnd, "ZCFcOn", 1)
		Else
			RemoveProp_(hWnd, "ZCFcOn")
		EndIf

		If iKind = #ZC_FlatCtl_Edit		; the 3D edge swapped for a 1 px border, a little room inside
			iEx		= GetWindowLongPtr_(hWnd, #GWL_EXSTYLE)
			iStyle	= GetWindowLongPtr_(hWnd, #GWL_STYLE)

			If bOn
				SetWindowLongPtr_(hWnd, #GWL_EXSTYLE, iEx & ~#WS_EX_CLIENTEDGE)
				SetWindowLongPtr_(hWnd, #GWL_STYLE, iStyle | #WS_BORDER)
				SendMessage_(hWnd, #EM_SETMARGINS, #EC_LEFTMARGIN | #EC_RIGHTMARGIN, (DesktopScaledX(5) << 16) | DesktopScaledX(5))
			Else
				SetWindowLongPtr_(hWnd, #GWL_EXSTYLE, iEx | #WS_EX_CLIENTEDGE)
				SetWindowLongPtr_(hWnd, #GWL_STYLE, iStyle & ~#WS_BORDER)
				SendMessage_(hWnd, #EM_SETMARGINS, #EC_LEFTMARGIN | #EC_RIGHTMARGIN, 0)
			EndIf

			SetWindowPos_(hWnd, 0, 0, 0, 0, 0, #SWP_NOMOVE | #SWP_NOSIZE | #SWP_NOZORDER | #SWP_NOACTIVATE | #SWP_FRAMECHANGED)
		EndIf

		RedrawWindow_(hWnd, 0, 0, #RDW_INVALIDATE | #RDW_FRAME | #RDW_ERASE)
	EndProcedure

	; [ZC-ModernAll] added 10/12/2026 - what a control of any window is drawn as, 0 = left alone
	Procedure.i iZC_FlatCtl_Kind(hWnd.i, iGadget.i)
		Protected sClass.s = Space(64), iStyle.i = GetWindowLongPtr_(hWnd, #GWL_STYLE), sText.s

		GetClassName_(hWnd, @sClass, 63)

		Select LCase(PeekS(@sClass))
			Case "button"

				If iStyle & (#BS_BITMAP | #BS_ICON)		; with a picture: only one whose picture we can ask for

					If iGadget <> -1

						If GadgetType(iGadget) = #PB_GadgetType_ButtonImage
							ProcedureReturn #ZC_FlatCtl_Button
						EndIf

					EndIf

					ProcedureReturn 0
				EndIf

				Select iStyle & $F
					Case #BS_PUSHBUTTON, #BS_DEFPUSHBUTTON
						sText = LCase(RemoveString(sZC_FlatCtl_Text(hWnd), "&"))

						If iStyle & $F = #BS_DEFPUSHBUTTON Or sText = "ok"
							ProcedureReturn #ZC_FlatCtl_Accent
						EndIf

						ProcedureReturn #ZC_FlatCtl_Push

					Case #BS_GROUPBOX		; [ZC-ModernAll2]
						ProcedureReturn #ZC_FlatCtl_Group

					Case #BS_CHECKBOX, #BS_AUTOCHECKBOX, #BS_3STATE, #BS_AUTO3STATE

						If iStyle & #BS_PUSHLIKE
							ProcedureReturn #ZC_FlatCtl_Push
						EndIf

						ProcedureReturn #ZC_FlatCtl_Check

					Case #BS_RADIOBUTTON, #BS_AUTORADIOBUTTON

						If iStyle & #BS_PUSHLIKE
							ProcedureReturn #ZC_FlatCtl_Push
						EndIf

						ProcedureReturn #ZC_FlatCtl_Radio
				EndSelect

			Case "edit"
				GetClassName_(GetParent_(hWnd), @sClass, 63)

				If LCase(PeekS(@sClass)) <> "combobox"

					If iStyle & #WS_BORDER Or GetWindowLongPtr_(hWnd, #GWL_EXSTYLE) & #WS_EX_CLIENTEDGE
						ProcedureReturn #ZC_FlatCtl_Edit
					EndIf

				EndIf

			Case "combobox"

				If iStyle & 3 <> #CBS_SIMPLE And iStyle & (#CBS_OWNERDRAWFIXED | #CBS_OWNERDRAWVARIABLE) = 0
					ProcedureReturn #ZC_FlatCtl_Combo
				EndIf

			Case "msctls_trackbar32"		; [ZC-ModernAll2]

				If iStyle & 2 = 0				; 2 = TBS_VERT
					ProcedureReturn #ZC_FlatCtl_Slider
				EndIf

			Case "syslistview32"		; [ZC-ModernAll2]

				If SendMessage_(hWnd, #ZC_FlatCtl_LVM_GetExStyle, 0, 0) & 4		; 4 = LVS_EX_CHECKBOXES
					ProcedureReturn #ZC_FlatCtl_List
				EndIf

			Case "systreeview32"		; [ZC-ModernAll2]

				If iStyle & #TVS_CHECKBOXES
					ProcedureReturn #ZC_FlatCtl_List
				EndIf

			Case "systabcontrol32"

				If iStyle & (#TCS_BOTTOM | #TCS_VERTICAL) = 0
					ProcedureReturn #ZC_FlatCtl_Tab
				EndIf

		EndSelect

		ProcedureReturn 0
	EndProcedure

	Procedure.i iZC_FlatCtl_ChildProc(hWnd.i, lParam.i)
		Protected iKind.i, iGadget.i

		If GetProp_(hWnd, "ZCFcOld") = 0
			iGadget = GetProp_(hWnd, "PB_ID")			; PureBasic's own note of the gadget's number

			If IsGadget(iGadget)

				If GadgetID(iGadget) <> hWnd
					iGadget = -1
				EndIf

			Else
				iGadget = -1
			EndIf

			iKind = iZC_FlatCtl_Kind(hWnd, iGadget)

			If iKind
				SetProp_(hWnd, "ZCFcKind", iKind)
				SetProp_(hWnd, "ZCFcGadget", iGadget + 1)
				SetProp_(hWnd, "ZCFcAuto", 1)
				SetProp_(hWnd, "ZCFcOn", 1)
				SetProp_(hWnd, "ZCFcOld", SetWindowLongPtr_(hWnd, #GWLP_WNDPROC, @iZC_FlatCtl_Proc()))

				If iKind = #ZC_FlatCtl_List		; [ZC-ModernAll2]
					ZC_FlatCtl_ListChecks(hWnd, GetProp_(hWnd, "ZCFcOld"))
				EndIf

				RedrawWindow_(hWnd, 0, 0, #RDW_INVALIDATE | #RDW_FRAME | #RDW_ERASE)
			EndIf

		EndIf

		ProcedureReturn #True
	EndProcedure

	; the controls of one window drawn flat (those that aren't yet)
	Procedure ZC_FlatCtl_Window(hWnd.i)

		If giZCModern
			EnumChildWindows_(hWnd, @iZC_FlatCtl_ChildProc(), 0)
		EndIf

	EndProcedure

	Procedure.i iZC_FlatCtl_TopProc(hWnd.i, lParam.i)

		If iZC_ThemeIsToolWindow(hWnd)
			ZC_FlatCtl_Window(hWnd)
		EndIf

		ProcedureReturn #True
	EndProcedure

	Global giZCFlatCtlTimer.i

	Procedure ZC_FlatCtl_Timer(hWnd.i, iMsg.i, iID.i, iTime.i)
		KillTimer_(0, giZCFlatCtlTimer)
		giZCFlatCtlTimer = 0
		EnumThreadWindows_(GetCurrentThreadId_(), @iZC_FlatCtl_TopProc(), 0)
	EndProcedure

	; a window or a control has been made (the theme's hook, main thread): looked at once things are quiet
	Procedure ZC_FlatCtl_Wake()

		If giZCModern And giZCFlatCtlTimer = 0
			giZCFlatCtlTimer = SetTimer_(0, 0, 30, @ZC_FlatCtl_Timer())
		EndIf

	EndProcedure

	; a panel made a gadget that should be flat in the modern look
	Procedure ZC_FlatCtl_Add(iGadget.i, iKind.i)

		If IsGadget(iGadget)
			gmp_ZCFlatCtl(Str(iGadget)) = iKind
			ZC_FlatCtl_Set(iGadget, iKind, giZCModern)
		EndIf

	EndProcedure

	; the modern look switched on / off (Preferences): every gadget handed in follows
	Procedure ZC_FlatCtl_Check()

		ForEach gmp_ZCFlatCtl()

			If IsGadget(Val(MapKey(gmp_ZCFlatCtl())))
				ZC_FlatCtl_Set(Val(MapKey(gmp_ZCFlatCtl())), gmp_ZCFlatCtl(), giZCModern)
			EndIf

		Next

	EndProcedure

CompilerElse		; Linux: the classic look stays

	Procedure ZC_FlatCtl_Add(iGadget.i, iKind.i)
	EndProcedure

	Procedure ZC_FlatCtl_Check()
	EndProcedure

CompilerEndIf
