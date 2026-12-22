; --------------------------------------------------------------------------------------------
;  [ZC-Licence] Copyright (c) 2026 Zeb (github.com/sZebuddi). Written by Zeb & Claude.
;  Part of an unofficial modified PureBasic IDE. Licensed under the GNU GPL v3 -
;  see LICENSE in the project root. Not made or supported by Fantaisie Software.
;  [ZC-Credit] Extra term (GPL v3 s.7b): keep the Zeb & Claude credit - see ZC-NOTICE.txt.
; --------------------------------------------------------------------------------------------
;  [ZC-ModernMsg] New file - added by Zeb & Claude, 09/12/2026
;  Last updated : 09/12/2026 UK   (version 2 [ZC-ModernLight] the light set when Dark mode is off; , Phase 3 step 9: the ZC message box)
;
;  Every MessageRequester() in the IDE goes through MessageRequesterSafe() (Declarations.pb), which
;  asks iZC_MsgBox() first. With the modern look on (giZCModern, ZC_Theme.pbi) it shows a flat message
;  box in the theme: accent line along the top, the title in bold, the usual icon, the text, flat
;  buttons in the IDE's language. Keys: Enter / Space = the focused button, Esc = Cancel (OK when it
;  is the only button; nothing for Yes / No, as Windows does it), Y / N, Tab / arrows, Ctrl+C copies
;  the message. Drag it anywhere.
;  It is a plain Win32 window with its own message loop (as MessageBox has), so no PureBasic event
;  of the IDE is taken from its main loop while it is open. The owner window is disabled meanwhile.
;  Returns -1 (= show Windows' own box) when the look is off, for button sets it doesn't have
;  (Abort/Retry...) and for texts too tall for the screen.
;  Windows only for now (Linux: always -1).
; --------------------------------------------------------------------------------------------

CompilerIf #CompileWindows

	Structure ZC_MsgBoxData
		sTitle.s
		sText.s
		hIcon.i
		iCount.i				; buttons
		sLabel.s[3]
		iResult.i[3]			; what each button returns (#IDYES ...)
		rcBtn.RECT[3]
		iEscape.i				; the button Esc / close chooses, -1 = none
		iFocus.i
		iHot.i
		iPressed.i
		iDone.i
		iAnswer.i
		bDark.i
		iFontText.i				; PB fonts
		iFontTitle.i
		iIconSize.i
		iIconX.i
		iIconY.i
		rcTitle.RECT
		rcText.RECT
		iBarY.i
		iCorner.i
		iAccentH.i
	EndStructure

	#ZC_MsgClass$ = "ZC_MsgBox"

	; the button under a point of the box, -1 = none
	Procedure.i iZC_Msg_BtnAt(*d.ZC_MsgBoxData, iX.i, iY.i)
		Protected iIdx.i

		For iIdx = 0 To *d\iCount - 1

			If iX >= *d\rcBtn[iIdx]\left And iX < *d\rcBtn[iIdx]\right And iY >= *d\rcBtn[iIdx]\top And iY < *d\rcBtn[iIdx]\bottom
				ProcedureReturn iIdx
			EndIf

		Next

		ProcedureReturn -1
	EndProcedure

	Procedure ZC_Msg_Choose(*d.ZC_MsgBoxData, iIdx.i)

		If iIdx >= 0 And iIdx < *d\iCount
			*d\iAnswer	= *d\iResult[iIdx]
			*d\iDone	= #True
		EndIf

	EndProcedure

	; a GDI rectangle filled
	Procedure ZC_Msg_Fill(hDC.i, iLeft.i, iTop.i, iRight.i, iBottom.i, lColour.l)
		Protected rc.RECT, hBrush.i = CreateSolidBrush_(lColour)

		rc\left = iLeft : rc\top = iTop : rc\right = iRight : rc\bottom = iBottom
		FillRect_(hDC, @rc, hBrush)
		DeleteObject_(hBrush)
	EndProcedure

	Procedure ZC_Msg_Paint(*d.ZC_MsgBoxData, hWnd.i, hDC.i)
		Protected rc.RECT, rcCopy.RECT, hMem.i, hBmp.i, hOldBmp.i, hOldFont.i, hBrush.i, hPen.i, hOldBrush.i, hOldPen.i
		Protected lBack.l, lBar.l, lBorder.l, lText.l, lTextDim.l, lBtn.l, lBtnHot.l, lBtnText.l, lFill.l, lLine.l, lLabel.l
		Protected iIdx.i

		; [ZC-ModernLight] the theme's dark or light set (was: fixed light colours); light: white body, grey button row
		If *d\bDark
			lBack	= gstZCTheme\lPanel
			lBar	= gstZCTheme\lEditorBack
		Else
			lBack	= gstZCTheme\lEditorBack
			lBar	= gstZCTheme\lPanel
		EndIf

		lBorder		= gstZCTheme\lBorder
		lText		= gstZCTheme\lText
		lTextDim	= iZC_ThemeMix(gstZCTheme\lText, gstZCTheme\lTextDim, 30)
		lBtn		= gstZCTheme\lRaised
		lBtnHot		= iZC_ThemeMix(gstZCTheme\lRaised, gstZCTheme\lText, 15)
		lBtnText	= gstZCTheme\lOnAccent

		GetClientRect_(hWnd, @rc)
		hMem	= CreateCompatibleDC_(hDC)
		hBmp	= CreateCompatibleBitmap_(hDC, rc\right, rc\bottom)
		hOldBmp	= SelectObject_(hMem, hBmp)

		ZC_Msg_Fill(hMem, 0, 0, rc\right, rc\bottom, lBack)
		ZC_Msg_Fill(hMem, 0, *d\iBarY, rc\right, rc\bottom, lBar)						; the button row
		ZC_Msg_Fill(hMem, 0, 0, rc\right, *d\iAccentH, gstZCTheme\lAccent)					; the accent line along the top
		hBrush = CreateSolidBrush_(lBorder)
		FrameRect_(hMem, @rc, hBrush)
		DeleteObject_(hBrush)

		If *d\hIcon
			DrawIconEx_(hMem, *d\iIconX, *d\iIconY, *d\hIcon, *d\iIconSize, *d\iIconSize, 0, 0, #DI_NORMAL)
		EndIf

		SetBkMode_(hMem, #TRANSPARENT)
		hOldFont = SelectObject_(hMem, FontID(*d\iFontTitle))

		If *d\sTitle <> ""
			CopyMemory(@*d\rcTitle, @rcCopy, SizeOf(RECT))
			SetTextColor_(hMem, lText)
			DrawText_(hMem, @*d\sTitle, -1, @rcCopy, #DT_SINGLELINE | #DT_END_ELLIPSIS | #DT_NOPREFIX)
		EndIf

		SelectObject_(hMem, FontID(*d\iFontText))
		CopyMemory(@*d\rcText, @rcCopy, SizeOf(RECT))
		SetTextColor_(hMem, lTextDim)
		DrawText_(hMem, @*d\sText, -1, @rcCopy, #DT_WORDBREAK | #DT_EXPANDTABS | #DT_NOPREFIX)

		For iIdx = 0 To *d\iCount - 1

			If iIdx = *d\iFocus																; the focused button: filled with the accent
				lFill	= gstZCTheme\lAccent
				lLine	= gstZCTheme\lAccent
				lLabel	= lBtnText

				If iIdx = *d\iHot Or iIdx = *d\iPressed
					lFill = iZC_ThemeMix(gstZCTheme\lAccent, RGB(255, 255, 255), 15)
					lLine = lFill
				EndIf

			Else
				lFill	= lBtn
				lLine	= lBorder
				lLabel	= lText

				If iIdx = *d\iHot Or iIdx = *d\iPressed
					lFill = lBtnHot
				EndIf

			EndIf

			hBrush		= CreateSolidBrush_(lFill)
			hPen		= CreatePen_(#PS_SOLID, 1, lLine)
			hOldBrush	= SelectObject_(hMem, hBrush)
			hOldPen		= SelectObject_(hMem, hPen)
			RoundRect_(hMem, *d\rcBtn[iIdx]\left, *d\rcBtn[iIdx]\top, *d\rcBtn[iIdx]\right, *d\rcBtn[iIdx]\bottom, *d\iCorner, *d\iCorner)
			SelectObject_(hMem, hOldBrush)
			SelectObject_(hMem, hOldPen)
			DeleteObject_(hBrush)
			DeleteObject_(hPen)

			CopyMemory(@*d\rcBtn[iIdx], @rcCopy, SizeOf(RECT))
			SetTextColor_(hMem, lLabel)
			DrawText_(hMem, @*d\sLabel[iIdx], -1, @rcCopy, #DT_CENTER | #DT_VCENTER | #DT_SINGLELINE | #DT_NOPREFIX)
		Next

		BitBlt_(hDC, 0, 0, rc\right, rc\bottom, hMem, 0, 0, #SRCCOPY)
		SelectObject_(hMem, hOldFont)
		SelectObject_(hMem, hOldBmp)
		DeleteObject_(hBmp)
		DeleteDC_(hMem)
	EndProcedure

	Procedure.i ZC_Msg_Proc(hWnd.i, uMsg.i, wParam.i, lParam.i)
		Protected *d.ZC_MsgBoxData = GetWindowLongPtr_(hWnd, #GWLP_USERDATA)
		Protected ps.PAINTSTRUCT, pt.POINT, tme.TRACKMOUSEEVENT, hDC.i, iIdx.i, wX.w, wY.w

		If *d = 0
			ProcedureReturn DefWindowProc_(hWnd, uMsg, wParam, lParam)
		EndIf

		Select uMsg

			Case #WM_ERASEBKGND
				ProcedureReturn 1

			Case #WM_PAINT
				hDC = BeginPaint_(hWnd, @ps)
				ZC_Msg_Paint(*d, hWnd, hDC)
				EndPaint_(hWnd, @ps)
				ProcedureReturn 0

			Case #WM_NCHITTEST																	; a button = client, anywhere else drags the box
				wX		= lParam & $FFFF
				wY		= (lParam >> 16) & $FFFF
				pt\x	= wX
				pt\y	= wY
				ScreenToClient_(hWnd, @pt)

				If iZC_Msg_BtnAt(*d, pt\x, pt\y) >= 0
					ProcedureReturn #HTCLIENT
				EndIf

				ProcedureReturn #HTCAPTION

			Case #WM_MOUSEMOVE
				wX		= lParam & $FFFF
				wY		= (lParam >> 16) & $FFFF
				iIdx	= iZC_Msg_BtnAt(*d, wX, wY)

				If iIdx <> *d\iHot
					*d\iHot = iIdx
					InvalidateRect_(hWnd, 0, #False)
				EndIf

				tme\cbSize		= SizeOf(TRACKMOUSEEVENT)
				tme\dwFlags		= #TME_LEAVE
				tme\hwndTrack	= hWnd
				TrackMouseEvent_(@tme)

			Case #WM_MOUSELEAVE, #WM_NCMOUSEMOVE

				If *d\iHot <> -1
					*d\iHot = -1
					InvalidateRect_(hWnd, 0, #False)
				EndIf

			Case #WM_LBUTTONDOWN
				iIdx = iZC_Msg_BtnAt(*d, lParam & $FFFF, (lParam >> 16) & $FFFF)

				If iIdx >= 0
					*d\iPressed	= iIdx
					*d\iFocus	= iIdx
					SetCapture_(hWnd)
					InvalidateRect_(hWnd, 0, #False)
				EndIf

				ProcedureReturn 0

			Case #WM_LBUTTONUP

				If *d\iPressed >= 0
					ReleaseCapture_()
					wX		= lParam & $FFFF
					wY		= (lParam >> 16) & $FFFF

					If iZC_Msg_BtnAt(*d, wX, wY) = *d\iPressed
						ZC_Msg_Choose(*d, *d\iPressed)
					EndIf

					*d\iPressed = -1
					InvalidateRect_(hWnd, 0, #False)
				EndIf

				ProcedureReturn 0

			Case #WM_KEYDOWN

				Select wParam

					Case #VK_RETURN, #VK_SPACE
						ZC_Msg_Choose(*d, *d\iFocus)

					Case #VK_ESCAPE
						ZC_Msg_Choose(*d, *d\iEscape)

					Case #VK_TAB, #VK_RIGHT, #VK_LEFT

						If wParam = #VK_LEFT Or (wParam = #VK_TAB And GetKeyState_(#VK_SHIFT) < 0)
							*d\iFocus = (*d\iFocus + *d\iCount - 1) % *d\iCount
						Else
							*d\iFocus = (*d\iFocus + 1) % *d\iCount
						EndIf

						InvalidateRect_(hWnd, 0, #False)

					Case 'Y', 'N'

						For iIdx = 0 To *d\iCount - 1

							If (wParam = 'Y' And *d\iResult[iIdx] = #IDYES) Or (wParam = 'N' And *d\iResult[iIdx] = #IDNO)
								ZC_Msg_Choose(*d, iIdx)
							EndIf

						Next

					Case 'C'

						If GetKeyState_(#VK_CONTROL) < 0
							SetClipboardText(*d\sTitle + #CRLF$ + #CRLF$ + *d\sText)
						EndIf

				EndSelect

				ProcedureReturn 0

			Case #WM_CLOSE																		; Alt+F4: as Esc (nothing for Yes / No)
				ZC_Msg_Choose(*d, *d\iEscape)
				ProcedureReturn 0

		EndSelect

		ProcedureReturn DefWindowProc_(hWnd, uMsg, wParam, lParam)
	EndProcedure

	; MessageRequesterSafe(): the ZC message box; returns what MessageRequester() would (#IDOK / #IDYES / #IDNO /
	; #IDCANCEL), or -1 = not shown here (the caller shows Windows' own)
	Procedure.i iZC_MsgBox(sTitle.s, sText.s, iFlags.i)
		Protected *d.ZC_MsgBoxData, wc.WNDCLASSEX, msg.MSG, rcM.RECT, rcOwner.RECT, mi.MONITORINFO
		Protected hOwner.i, hWnd.i, hDC.i, hOldFont.i, hMonitor.i, iIcon.i, iIdx.i, iAnswer.i
		Protected iPad.i, iMaxTextW.i, iTextW.i, iTextH.i, iTitleW.i, iTitleH.i, iLabelW.i, iBtnW.i, iBtnH.i, iBtnGap.i
		Protected iRowW.i, iContentX.i, iContentW.i, iW.i, iH.i, iTextY.i, iBottom.i, iX.i, iY.i, bQuit.i, iQuitCode.i
		Protected sClass.s = #ZC_MsgClass$

		If giZCModern = 0
			ProcedureReturn -1
		EndIf

		*d = AllocateStructure(ZC_MsgBoxData)

		If *d = 0
			ProcedureReturn -1
		EndIf

		; the buttons
		Select iFlags & $F

			Case #MB_OK
				*d\iCount		= 1
				*d\sLabel[0]	= Language("Misc", "Ok")	:	*d\iResult[0] = #IDOK
				*d\iEscape		= 0

			Case #MB_OKCANCEL
				*d\iCount		= 2
				*d\sLabel[0]	= Language("Misc", "Ok")		:	*d\iResult[0] = #IDOK
				*d\sLabel[1]	= Language("Misc", "Cancel")	:	*d\iResult[1] = #IDCANCEL
				*d\iEscape		= 1

			Case #MB_YESNO
				*d\iCount		= 2
				*d\sLabel[0]	= Language("Misc", "Yes")	:	*d\iResult[0] = #IDYES
				*d\sLabel[1]	= Language("Misc", "No")	:	*d\iResult[1] = #IDNO
				*d\iEscape		= -1

			Case #MB_YESNOCANCEL
				*d\iCount		= 3
				*d\sLabel[0]	= Language("Misc", "Yes")		:	*d\iResult[0] = #IDYES
				*d\sLabel[1]	= Language("Misc", "No")		:	*d\iResult[1] = #IDNO
				*d\sLabel[2]	= Language("Misc", "Cancel")	:	*d\iResult[2] = #IDCANCEL
				*d\iEscape		= 2

			Default																				; Abort / Retry ...: Windows' own box
				FreeStructure(*d)
				ProcedureReturn -1

		EndSelect

		For iIdx = 0 To *d\iCount - 1															; before the language is loaded

			If *d\sLabel[iIdx] = ""

				Select *d\iResult[iIdx]
					Case #IDOK		:	*d\sLabel[iIdx] = "OK"
					Case #IDYES		:	*d\sLabel[iIdx] = "Yes"
					Case #IDNO		:	*d\sLabel[iIdx] = "No"
					Default			:	*d\sLabel[iIdx] = "Cancel"
				EndSelect

			EndIf

		Next

		Select iFlags & $F00																	; the default button
			Case #MB_DEFBUTTON2	:	*d\iFocus = 1
			Case #MB_DEFBUTTON3	:	*d\iFocus = 2
		EndSelect

		If *d\iFocus >= *d\iCount
			*d\iFocus = 0
		EndIf

		Select iFlags & $F0																		; the icon (Windows' own)
			Case #MB_ICONERROR			:	iIcon = #IDI_HAND
			Case #MB_ICONQUESTION		:	iIcon = #IDI_QUESTION
			Case #MB_ICONWARNING		:	iIcon = #IDI_EXCLAMATION
			Case #MB_ICONINFORMATION	:	iIcon = #IDI_ASTERISK
		EndSelect

		If iIcon
			*d\hIcon = LoadIcon_(0, iIcon)														; shared icon: not freed
		EndIf

		*d\sTitle		= sTitle
		*d\sText		= ReplaceString(sText, #CRLF$, #LF$)
		*d\iHot			= -1
		*d\iPressed		= -1
		*d\bDark		= DarkMode::IsEnabled()
		*d\iFontText	= LoadFont(#PB_Any, sZC_ThemeUIFont(), 9.5)
		*d\iFontTitle	= LoadFont(#PB_Any, sZC_ThemeUIFont(), 10.5, #PB_Font_Bold)

		If *d\iFontText = 0 Or *d\iFontTitle = 0

			If *d\iFontText
				FreeFont(*d\iFontText)
			EndIf

			If *d\iFontTitle
				FreeFont(*d\iFontTitle)
			EndIf

			FreeStructure(*d)
			ProcedureReturn -1
		EndIf

		; the sizes
		iPad			= DesktopScaledX(20)
		iMaxTextW		= DesktopScaledX(520)
		iBtnH			= DesktopScaledY(30)
		iBtnGap			= DesktopScaledX(8)
		*d\iCorner		= DesktopScaledX(#ZC_Theme_Corner)
		*d\iAccentH		= DesktopScaledY(3)

		If *d\hIcon
			*d\iIconSize = DesktopScaledX(32)
		EndIf

		hDC			= GetDC_(0)
		hOldFont	= SelectObject_(hDC, FontID(*d\iFontText))
		rcM\right	= iMaxTextW
		DrawText_(hDC, @*d\sText, -1, @rcM, #DT_CALCRECT | #DT_WORDBREAK | #DT_EXPANDTABS | #DT_NOPREFIX)
		iTextW		= rcM\right
		iTextH		= rcM\bottom

		For iIdx = 0 To *d\iCount - 1
			rcM\left = 0 : rcM\top = 0 : rcM\right = 0 : rcM\bottom = 0
			DrawText_(hDC, @*d\sLabel[iIdx], -1, @rcM, #DT_CALCRECT | #DT_SINGLELINE | #DT_NOPREFIX)

			If rcM\right > iLabelW
				iLabelW = rcM\right
			EndIf

		Next

		SelectObject_(hDC, FontID(*d\iFontTitle))

		If sTitle <> ""
			rcM\left = 0 : rcM\top = 0 : rcM\right = 0 : rcM\bottom = 0
			DrawText_(hDC, @sTitle, -1, @rcM, #DT_CALCRECT | #DT_SINGLELINE | #DT_NOPREFIX)
			iTitleW = rcM\right
			iTitleH = rcM\bottom

			If iTitleW > iMaxTextW
				iTitleW = iMaxTextW
			EndIf

		EndIf

		SelectObject_(hDC, hOldFont)
		ReleaseDC_(0, hDC)

		iBtnW = iLabelW + DesktopScaledX(28)

		If iBtnW < DesktopScaledX(84)
			iBtnW = DesktopScaledX(84)
		EndIf

		iRowW		= *d\iCount * iBtnW + (*d\iCount - 1) * iBtnGap
		iContentX	= iPad

		If *d\hIcon
			iContentX + *d\iIconSize + DesktopScaledX(14)
		EndIf

		iContentW = iTextW

		If iTitleW > iContentW
			iContentW = iTitleW
		EndIf

		iW = iContentX + iContentW + iPad

		If iW < iRowW + 2 * iPad
			iW = iRowW + 2 * iPad
		EndIf

		If iW < DesktopScaledX(340)
			iW = DesktopScaledX(340)
		EndIf

		iY = *d\iAccentH + iPad
		*d\iIconX		= iPad
		*d\iIconY		= iY
		*d\rcTitle\left	= iContentX	:	*d\rcTitle\top = iY	:	*d\rcTitle\right = iW - iPad	:	*d\rcTitle\bottom = iY + iTitleH
		iTextY			= iY

		If iTitleH
			iTextY + iTitleH + DesktopScaledY(8)
		EndIf

		*d\rcText\left	= iContentX	:	*d\rcText\top = iTextY	:	*d\rcText\right = iContentX + iTextW	:	*d\rcText\bottom = iTextY + iTextH
		iBottom			= iTextY + iTextH

		If *d\iIconY + *d\iIconSize > iBottom
			iBottom = *d\iIconY + *d\iIconSize
		EndIf

		*d\iBarY	= iBottom + iPad
		iH			= *d\iBarY + iBtnH + 2 * DesktopScaledY(14)
		iX			= iW - iPad - iRowW

		For iIdx = 0 To *d\iCount - 1
			*d\rcBtn[iIdx]\left		= iX
			*d\rcBtn[iIdx]\top		= *d\iBarY + DesktopScaledY(14)
			*d\rcBtn[iIdx]\right	= iX + iBtnW
			*d\rcBtn[iIdx]\bottom	= *d\iBarY + DesktopScaledY(14) + iBtnH
			iX + iBtnW + iBtnGap
		Next

		; where: centred on the window it belongs to, inside that screen's work area
		hOwner = GetActiveWindow_()

		If hOwner
			hMonitor = MonitorFromWindow_(hOwner, #MONITOR_DEFAULTTONEAREST)
		Else
			hMonitor = MonitorFromWindow_(GetDesktopWindow_(), #MONITOR_DEFAULTTOPRIMARY)
		EndIf

		mi\cbSize = SizeOf(MONITORINFO)
		GetMonitorInfo_(hMonitor, @mi)

		If iH > (mi\rcWork\bottom - mi\rcWork\top) * 85 / 100 Or iW > mi\rcWork\right - mi\rcWork\left	; too big: Windows' own box
			FreeFont(*d\iFontText)
			FreeFont(*d\iFontTitle)
			FreeStructure(*d)
			ProcedureReturn -1
		EndIf

		If hOwner And IsIconic_(hOwner) = 0
			GetWindowRect_(hOwner, @rcOwner)
		Else
			CopyMemory(@mi\rcWork, @rcOwner, SizeOf(RECT))
		EndIf

		iX = rcOwner\left + (rcOwner\right - rcOwner\left - iW) / 2
		iY = rcOwner\top + (rcOwner\bottom - rcOwner\top - iH) / 2

		If iX + iW > mi\rcWork\right	:	iX = mi\rcWork\right - iW	:	EndIf
		If iY + iH > mi\rcWork\bottom	:	iY = mi\rcWork\bottom - iH	:	EndIf
		If iX < mi\rcWork\left			:	iX = mi\rcWork\left			:	EndIf
		If iY < mi\rcWork\top			:	iY = mi\rcWork\top			:	EndIf

		; the window (its class registered the first time; again is harmless)
		wc\cbSize			= SizeOf(WNDCLASSEX)
		wc\style			= #CS_DROPSHADOW
		wc\lpfnWndProc		= @ZC_Msg_Proc()
		wc\hInstance		= GetModuleHandle_(0)
		wc\hCursor			= LoadCursor_(0, #IDC_ARROW)
		wc\lpszClassName	= @sClass
		RegisterClassEx_(@wc)

		hWnd = CreateWindowEx_(0, sClass, sTitle, #WS_POPUP, iX, iY, iW, iH, hOwner, 0, GetModuleHandle_(0), 0)

		If hWnd = 0
			FreeFont(*d\iFontText)
			FreeFont(*d\iFontTitle)
			FreeStructure(*d)
			ProcedureReturn -1
		EndIf

		SetWindowLongPtr_(hWnd, #GWLP_USERDATA, *d)
		iZC_ThemeDwmSet(hWnd, 33, 2)															; Windows 11: rounded corners

		If iFlags & $F0
			MessageBeep_(iFlags & $F0)															; the sound Windows' box makes
		EndIf

		If hOwner
			EnableWindow_(hOwner, #False)
		EndIf

		ShowWindow_(hWnd, #SW_SHOW)
		SetForegroundWindow_(hWnd)
		SetFocus_(hWnd)

		; its own message loop (as MessageBox's): the IDE's windows still paint, their PB events wait in the queue
		While *d\iDone = #False

			If GetMessage_(@msg, 0, 0, 0) <= 0													; WM_QUIT: passed on after the box closes
				bQuit		= #True
				iQuitCode	= msg\wParam
				Break
			EndIf

			TranslateMessage_(@msg)
			DispatchMessage_(@msg)
		Wend

		If hOwner																				; enabled again before the box goes, so it gets the focus back
			EnableWindow_(hOwner, #True)
			SetActiveWindow_(hOwner)
		EndIf

		SetWindowLongPtr_(hWnd, #GWLP_USERDATA, 0)
		DestroyWindow_(hWnd)

		If bQuit
			PostQuitMessage_(iQuitCode)
		EndIf

		iAnswer = *d\iAnswer

		If *d\iDone = #False																	; closed without a choice (quit): as Esc / the first button
			iAnswer = *d\iResult[0]

			If *d\iEscape >= 0
				iAnswer = *d\iResult[*d\iEscape]
			EndIf

		EndIf

		FreeFont(*d\iFontText)
		FreeFont(*d\iFontTitle)
		FreeStructure(*d)
		ProcedureReturn iAnswer
	EndProcedure

CompilerElse	; Linux / macOS: the system's own requester

	Procedure.i iZC_MsgBox(sTitle.s, sText.s, iFlags.i)
		ProcedureReturn -1
	EndProcedure

CompilerEndIf
