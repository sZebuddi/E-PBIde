; --------------------------------------------------------------------------------------------
;  [ZC-Licence] Copyright (c) 2026 Zeb (github.com/sZebuddi). Written by Zeb & Claude.
;  Part of an unofficial modified PureBasic IDE. Licensed under the GNU GPL v3 -
;  see LICENSE in the project root. Not made or supported by Fantaisie Software.
;  [ZC-Credit] Extra term (GPL v3 s.7b): keep the Zeb & Claude credit - see ZC-NOTICE.txt.
; --------------------------------------------------------------------------------------------
;  [ZC-ModernStatus] New file - added by Zeb & Claude, 09/12/2026
;  Last updated : 10/12/2026 UK   (version 12 [ZC-ProgressBar2] a real progress bar with its label);  10/12/2026 UK   (version 11 [ZC-Progress] the progress bar; [ZC-NoLintStatus] the Linter counts gone);  10/12/2026 UK   (version 10 [ZC-QHLogOff] the temporary Quick Help timing log removed - it confirmed [ZC-QuickHelpNow]);  10/12/2026 UK   (version 9 [ZC-QHLog] TEMPORARY Quick Help timing log, ZC_QHLog());  10/12/2026 UK   (version 8 [ZC-QuickHelpNow] Quick Help drawn on its own, at once, even while the Linter's held message is on the left);  10/12/2026 UK   (version 7 [ZC-ModernStatus6] Quick Help's text centred in semibold);  09/12/2026 UK   (version 6 [ZC-ModernStatus5] Risk counted apart, its number red; the tag colours now really used);  09/12/2026 UK   (version 5 [ZC-ModernStatus4] Clash / Advisory / Style counted apart, each count in the Linter list's tag colour);  09/12/2026 UK   (version 4 [ZC-ModernStatus3] the Linter message's parts placed by their measured width - they were drawn on top of each other);  09/12/2026 UK   (version 3 [ZC-ModernStatus2] the Linter message's counts each in their colour; the Linter field taken out);  09/12/2026 UK   (version 2 [ZC-ModernLight] the light set when Dark mode is off; , Phase 2 step 8: the flat status bar)
;
;  The modern look (giZCModern, ZC_Theme.pbi) hides the IDE's status bar and draws a flat one in its
;  place (a canvas), in the theme's colours:
;    left : the procedure the view is in (field 2, [ZC-Sticky]) and the IDE's messages (field 1)
;    right: clickable segments -
;           Line / Column      -> Go to line
;           Tabs / Spaces size -> Preferences
;           encoding + line ends -> a little menu: ASCII / UTF-8
;           Linter count       -> the Linter tab (amber when there are notes)
;           compiler           -> Compiler Options
;           E-PBIde version    -> About
;  The IDE still writes to its own (hidden) status bar; the texts are read from there, so nothing
;  else had to change. Drawn again only when a text changed: UpdateCursorPosition(), ChangeStatus()
;  (ZC_StatusColourNow()) and the toolbar's 250 ms timer call ZC_SB_Refresh().
;  Windows only for now (Linux: the procedures at the end do nothing).
; --------------------------------------------------------------------------------------------

CompilerIf #CompileWindows

	#ZC_SB_GetTextLength	= #WM_USER + 12		; SB_GETTEXTLENGTHW
	#ZC_SB_GetText			= #WM_USER + 13		; SB_GETTEXTW
	#ZC_SB_GetParts			= #WM_USER + 6		; SB_GETPARTS
	#ZC_SB_OwnerDraw		= $1000				; SBT_OWNERDRAW (in the high word of the length)

	Structure ZC_SBSegment
		sKey.s		; pos / tab / enc / lint / comp / ver
		iX.i		; place on the bar (pixels)
		iW.i
		sTip.s
	EndStructure

	Global NewList gll_ZCSBSeg.ZC_SBSegment()	; the clickable segments, placed each time the bar is drawn
	Global giZCSB.i								; the bar (canvas)
	Global gsZCSBHot.s							; the segment under the mouse ("" = none)
	Global gsZCSBSig.s							; what the bar showed when last drawn
	Global gbZCSBNativeHidden.i					; #True while the IDE's own status bar is hidden by us

	; a field of the IDE's (hidden) status bar
	Procedure.s sZC_SB_Field(iField.i)
		Protected hWnd.i, iInfo.i, sText.s

		If IsStatusBar(#STATUSBAR) = 0
			ProcedureReturn ""
		EndIf

		hWnd = StatusBarID(#STATUSBAR)

		If iField >= SendMessage_(hWnd, #ZC_SB_GetParts, 0, 0)
			ProcedureReturn ""
		EndIf

		iInfo = SendMessage_(hWnd, #ZC_SB_GetTextLength, iField, 0)

		If (iInfo >> 16) & #ZC_SB_OwnerDraw	; an image field: no text
			ProcedureReturn ""
		EndIf

		sText = Space((iInfo & $FFFF) + 1)
		SendMessage_(hWnd, #ZC_SB_GetText, iField, @sText)
		ProcedureReturn Trim(PeekS(@sText), #TAB$)
	EndProcedure

	; the compiler the active source uses: full text, and a short one for the bar
	Procedure.s sZC_SB_CompilerFull()

		If *ActiveSource And *ActiveSource\CustomCompiler And *ActiveSource\CompilerVersion$ <> ""
			ProcedureReturn *ActiveSource\CompilerVersion$
		EndIf

		ProcedureReturn DefaultCompiler\VersionString$
	EndProcedure

	Procedure.s sZC_SB_CompilerShort(sFull.s)
		Protected iPos.i = FindString(sFull, " - (c)")

		If iPos
			sFull = Left(sFull, iPos - 1)
		EndIf

		sFull = ReplaceString(sFull, "PureBasic ", "")
		sFull = ReplaceString(sFull, " - C Backend", " C")
		sFull = ReplaceString(sFull, "(Windows - ", "(")
		sFull = ReplaceString(sFull, "(Linux - ", "(")
		sFull = ReplaceString(sFull, "(MacOS X - ", "(")
		ProcedureReturn Trim(sFull)
	EndProcedure

	; how many Linter notes (read from the Linter tab's title "Linter (5)"), -1 = no Linter tab
	Procedure.i iZC_SB_LintCount()
		Protected sText.s, iOpen.i

		CompilerIf #ZC_LogTabs

			If IsGadget(#GADGET_ZCLogTabs) And CountGadgetItems(#GADGET_ZCLogTabs) > #ZC_LogTab_Linter
				sText	= GetGadgetItemText(#GADGET_ZCLogTabs, #ZC_LogTab_Linter)
				iOpen	= FindString(sText, "(")

				If iOpen
					ProcedureReturn Val(Mid(sText, iOpen + 1))
				EndIf

				ProcedureReturn 0
			EndIf

		CompilerEndIf

		ProcedureReturn -1
	EndProcedure

	; the segments' texts, in order (key Chr(1) text Chr(2) ...)
	Procedure.s sZC_SB_SegText(sKey.s)
		Protected iCount.i

		Select sKey

			Case "pos"
				ProcedureReturn ReplaceString(sZC_SB_Field(0), "   ", "  ")

			Case "tab"

				If RealTab
					ProcedureReturn sZC_Tr("Tab size") + ": " + Str(TabLength)
				EndIf

				ProcedureReturn sZC_Tr("Spaces") + ": " + Str(TabLength)

			Case "enc"

				If *ActiveSource = 0
					ProcedureReturn ""
				EndIf

				If *ActiveSource\Parser\Encoding = 1
					sKey = "UTF-8"
				Else
					sKey = "ASCII"
				EndIf

				Select *ActiveSource\NewLineType
					Case 0	:	ProcedureReturn sKey + "  CRLF"
					Case 1	:	ProcedureReturn sKey + "  LF"
					Default	:	ProcedureReturn sKey + "  CR"
				EndSelect

			Case "lint"	; [ZC-ModernStatus2] changed 09/12/2026 - no Linter field: the Linter's own message and its tab show the count
				ProcedureReturn ""

			Case "comp"
				ProcedureReturn sZC_SB_CompilerShort(sZC_SB_CompilerFull())

			Case "ver"
				ProcedureReturn "E-PBIde " + #ZC_EPBIdeVersion$

		EndSelect

		ProcedureReturn ""
	EndProcedure

	Procedure.s sZC_SB_SegTip(sKey.s)

		Select sKey
			Case "pos"	:	ProcedureReturn sZC_Tr("Go to line")
			Case "tab"	:	ProcedureReturn sZC_Tr("Tabs") + " - " + sZC_Tr("Preferences")
			Case "enc"	:	ProcedureReturn sZC_Tr("Encoding")
			Case "lint"	:	ProcedureReturn sZC_Tr("Linter")
			Case "comp"	:	ProcedureReturn sZC_SB_CompilerFull() + " - " + sZC_Tr("Compiler Options")
			Case "ver"	:	ProcedureReturn sZC_Tr("About")
		EndSelect

		ProcedureReturn ""
	EndProcedure

	; the bar drawn (its segments placed again)
	; [ZC-ModernStatus6] added 10/12/2026 - a semibold copy of the status bar's font (made again only when that font changes)
	Global ghZCSBSemi.i, ghZCSBSemiBase.i

	Procedure ZC_SB_SemiFont(hBase.i)
		Protected stFont.LOGFONT

		If hBase = 0 Or hBase = ghZCSBSemiBase
			ProcedureReturn
		EndIf

		If ghZCSBSemi
			DeleteObject_(ghZCSBSemi)
			ghZCSBSemi = 0
		EndIf

		ghZCSBSemiBase = hBase

		If GetObject_(hBase, SizeOf(LOGFONT), @stFont)
			stFont\lfWeight	= 600		; FW_SEMIBOLD
			ghZCSBSemi		= CreateFontIndirect_(@stFont)
		EndIf

	EndProcedure

	Procedure ZC_SB_Draw()
		Protected lBack.l, lHot.l, lEdge.l, lText.l, lTextDim.l, lColour.l, iW.i, iH.i, iPad.i, iX.i, iY.i
		Protected iLeftEnd.i, iStickyW.i, sText.s, sSticky.s, sMessage.s, iIdx.i, iSegW.i, sKey.s
		Protected iBarX.i, iBarW.i, iBarH.i, iTextW.i	; [ZC-ProgressBar2]; iTextW [ZC-ProgressText] 19/12/2026
		Protected Dim arr_Key.s(5)
		ZC_SBLog("SB_Draw")	; [ZC-SBLog] added 19/12/2026

		If IsGadget(giZCSB) = 0 Or giZCModern = 0
			ProcedureReturn
		EndIf

		lBack		= gstZCTheme\lPanel											; [ZC-ModernLight] the theme's dark or light set (was: Windows' colours when light)
		lHot		= gstZCTheme\lRaised
		lEdge		= gstZCTheme\lBorder
		lText		= gstZCTheme\lText
		lTextDim	= gstZCTheme\lTextDim

		arr_Key(0) = "pos"	:	arr_Key(1) = "tab"	:	arr_Key(2) = "enc"
		arr_Key(3) = "lint"	:	arr_Key(4) = "comp"	:	arr_Key(5) = "ver"

		ClearList(gll_ZCSBSeg())
		iPad = DesktopScaledX(10)

		If StartDrawing(CanvasOutput(giZCSB))
			iW = OutputWidth()
			iH = OutputHeight()
			Box(0, 0, iW, iH, lBack)
			Box(0, 0, iW, 1, lEdge)															; a thin line along the top


			If IsStatusBar(#STATUSBAR)
				DrawingFont(SendMessage_(StatusBarID(#STATUSBAR), #WM_GETFONT, 0, 0))
				ZC_SB_SemiFont(SendMessage_(StatusBarID(#STATUSBAR), #WM_GETFONT, 0, 0))		; [ZC-ModernStatus6]
			EndIf

			iY = (iH - TextHeight("Ag")) / 2
			DrawingMode(#PB_2DDrawing_Transparent)

			; the segments on the right, laid out from the right edge
			iX = iW - iPad / 2

			For iIdx = 5 To 0 Step -1
				sKey	= arr_Key(iIdx)
				sText	= sZC_SB_SegText(sKey)

				If sText = ""
					Continue
				EndIf

				iSegW	= TextWidth(sText) + 2 * iPad
				iX		- iSegW

				If iX < iW / 3																; no room left: the rest is not shown
					iX + iSegW
					Break
				EndIf

				AddElement(gll_ZCSBSeg())
				gll_ZCSBSeg()\sKey	= sKey
				gll_ZCSBSeg()\iX	= iX
				gll_ZCSBSeg()\iW	= iSegW
				gll_ZCSBSeg()\sTip	= sZC_SB_SegTip(sKey)

				lColour = lTextDim

				If sKey = gsZCSBHot
					DrawingMode(#PB_2DDrawing_Default)
					Box(iX, 1, iSegW, iH - 1, lHot)
					DrawingMode(#PB_2DDrawing_Transparent)
					lColour = lText
				EndIf

				If sKey = "lint" And iZC_SB_LintCount() > 0
					lColour = gstZCTheme\lWarning
				EndIf

				DrawText(iX + iPad, iY, sText, lColour)
			Next

			; the left: the procedure the view is in, then the IDE's message
			iLeftEnd	= iX - iPad
			iX			= iPad
			sSticky		= sZC_SB_Field(2)
			sMessage	= sZC_SB_Field(1)

			If sSticky <> "" And iLeftEnd > iX And giZCProgState = 0	; [ZC-ProgressHold] 19/12/2026 not while the progress bar shows: it starts at the left edge
				iStickyW = TextWidth(sSticky)

				If iStickyW > (iLeftEnd - iX) * 35 / 100
					iStickyW = (iLeftEnd - iX) * 35 / 100
				EndIf

				ClipOutput(iX, 0, iStickyW, iH)
				DrawText(iX, iY, sSticky, gstZCTheme\lAccent)
				UnclipOutput()
				iX + iStickyW + 2 * iPad
			EndIf

			If giZCProgState And iLeftEnd - iX > TextWidth(gsZCProgText) + DesktopScaledX(200)		; [ZC-ProgressText] 19/12/2026 room for the text + the bar (was > 330) [ZC-ProgressBar2] 10/12/2026 - "Linter  45%" and a real bar
				DrawText(iX, iY, gsZCProgText, lText)
				iTextW = TextWidth(gsZCProgText) + iPad		; [ZC-ProgressText] 19/12/2026 the bar after the text, however long it is (was always + 130: it covered longer texts)

				If iTextW < DesktopScaledX(130)				; (short ones still don't make it jump about)
					iTextW = DesktopScaledX(130)
				EndIf

				iX + iTextW
				iSegW	= DesktopScaledX(180)
				iBarH	= DesktopScaledY(10)
				ZC_Progress_Bar(iSegW, @iBarX, @iBarW)
				Box(iX, (iH - iBarH) / 2, iSegW, iBarH, lEdge)
				ClipOutput(iX, 0, iSegW, iH)		; the moving block stays inside
				Box(iX + iBarX, (iH - iBarH) / 2, iBarW, iBarH, gstZCTheme\lAccent)
				UnclipOutput()
				iX + iSegW + 2 * iPad
				sMessage = ""
			EndIf

			If sMessage = gsZCSBQuickHelp And ghZCSBSemi	; [ZC-QuickHelpNow] Quick Help is drawn in the centre below, not here
				sMessage = ""
			EndIf

			If sMessage <> "" And iLeftEnd > iX
				lColour = lText

				If IsStatusBar(#STATUSBAR)														; [ZC-StatusColour] the message's own colour, kept by DarkMode::StatusTextColour()
					iIdx = GetProp_(StatusBarID(#STATUSBAR), "DM_SBText1")

					If iIdx & $1000000
						lColour = iIdx & $FFFFFF
					EndIf

				EndIf

				ClipOutput(iX, 0, iLeftEnd - iX, iH)

				DrawText(iX, iY, sMessage, lColour)	; [ZC-NoLintStatus] (the coloured Linter counts are gone)
				iX + TextWidth(sMessage)
				UnclipOutput()
				iX + iPad		; [ZC-QuickHelpNow] where the left message ends
			EndIf

			; [ZC-ModernStatus6] [ZC-QuickHelpNow] changed 10/12/2026 - Quick Help (the procedure / command under the cursor): centred,
			; semibold, on its own - shown at once, even while a held message (the Linter's) is on the left
			If gsZCSBQuickHelp <> "" And ghZCSBSemi And iLeftEnd - iX > iPad * 4
				DrawingFont(ghZCSBSemi)
				iSegW	= TextWidth(gsZCSBQuickHelp)
				iIdx	= (iW - iSegW) / 2

				If iIdx + iSegW > iLeftEnd		; not over the right-hand parts ...
					iIdx = iLeftEnd - iSegW
				EndIf

				If iIdx < iX					; ... nor the left message (cut at the right if it is still too long)
					iIdx = iX
				EndIf

				ClipOutput(iX, 0, iLeftEnd - iX, iH)
				DrawText(iIdx, (iH - TextHeight("Ag")) / 2, gsZCSBQuickHelp, lText)
				UnclipOutput()
			EndIf

			StopDrawing()
		EndIf

		FreeArray(arr_Key())
	EndProcedure

	; what the bar shows, as one string (to see whether it changed)
	Procedure.s sZC_SB_Sig()
		ProcedureReturn sZC_SB_Field(0) + #LF$ + sZC_SB_Field(1) + #LF$ + gsZCSBQuickHelp + #LF$ + sZC_SB_Field(2) + #LF$ + sZC_SB_SegText("tab") + #LF$ +	; [ZC-QuickHelpNow] + Quick Help
		                sZC_SB_SegText("enc") + #LF$ + sZC_SB_SegText("lint") + #LF$ + sZC_SB_SegText("comp") + #LF$ + Str(GetProp_(StatusBarID(#STATUSBAR), "DM_SBText1"))
	EndProcedure

	; UpdateCursorPosition(), ChangeStatus() and the toolbar's timer: draw again when something changed
	Procedure ZC_SB_Refresh()
		Protected sSig.s

		If giZCModern = 0 Or IsGadget(giZCSB) = 0
			ProcedureReturn
		EndIf

		sSig = sZC_SB_Sig()

		If sSig <> gsZCSBSig
			gsZCSBSig = sSig
			ZC_SB_Draw()
		EndIf

	EndProcedure

	; the segment under the mouse ("" = none)
	Procedure.s sZC_SB_HitTest()
		Protected iMX.i = GetGadgetAttribute(giZCSB, #PB_Canvas_MouseX)

		ForEach gll_ZCSBSeg()

			If iMX >= gll_ZCSBSeg()\iX And iMX < gll_ZCSBSeg()\iX + gll_ZCSBSeg()\iW
				ProcedureReturn gll_ZCSBSeg()\sKey
			EndIf

		Next

		ProcedureReturn ""
	EndProcedure

	Procedure ZC_SB_Command(iMenuItem.i)
		PostMessage_(WindowID(#WINDOW_Main), #WM_COMMAND, iMenuItem & $FFFF, 0)
	EndProcedure

	; a segment clicked
	Procedure ZC_SB_Click(sKey.s)
		Protected iMenu.i

		Select sKey

			Case "pos"	:	ZC_SB_Command(#MENU_Goto)
			Case "tab"	:	ZC_SB_Command(#MENU_Preference)
			Case "comp"	:	ZC_SB_Command(#MENU_CompilerOption)
			Case "ver"	:	ZC_SB_Command(#MENU_About)

			Case "enc"																			; the same items as the Format menu's (their events go to the IDE)
				iMenu = CreatePopupMenu(#PB_Any)

				If iMenu
					MenuItem(#MENU_EncodingPlain,	GetMenuItemText(#MENU, #MENU_EncodingPlain))
					MenuItem(#MENU_EncodingUtf8,	GetMenuItemText(#MENU, #MENU_EncodingUtf8))

					If *ActiveSource
						SetMenuItemState(iMenu, #MENU_EncodingPlain,	Bool(*ActiveSource\Parser\Encoding <> 1))
						SetMenuItemState(iMenu, #MENU_EncodingUtf8,		Bool(*ActiveSource\Parser\Encoding = 1))
					EndIf

					DisplayPopupMenu(iMenu, WindowID(#WINDOW_Main))									; waits for the choice (Windows)
					FreeMenu(iMenu)
				EndIf

			Case "lint"

				CompilerIf #ZC_LogTabs
					ZC_Strip_Click(1, #ZC_LogTab_Linter)											; ZC_Strips.pb: open the log on the Linter tab (or hide it)
				CompilerEndIf

		EndSelect

	EndProcedure

	Procedure ZC_SB_Event()
		Protected sHit.s

		Select EventType()

			Case #PB_EventType_MouseMove
				sHit = sZC_SB_HitTest()

				If sHit <> gsZCSBHot
					gsZCSBHot = sHit
					GadgetToolTip(giZCSB, "")

					ForEach gll_ZCSBSeg()

						If gll_ZCSBSeg()\sKey = sHit
							GadgetToolTip(giZCSB, gll_ZCSBSeg()\sTip)
							Break
						EndIf

					Next

					ZC_SB_Draw()
				EndIf

			Case #PB_EventType_MouseLeave

				If gsZCSBHot <> ""
					gsZCSBHot = ""
					ZC_SB_Draw()
				EndIf

			Case #PB_EventType_LeftClick
				ZC_SB_Click(sZC_SB_HitTest())

		EndSelect

	EndProcedure

	; called once by CreateGUI() (main window gadget list open)
	Procedure ZC_SB_Create()
		giZCSB = CanvasGadget(#PB_Any, 0, 0, 0, 0)
		HideGadget(giZCSB, #True)
		BindGadgetEvent(giZCSB, @ZC_SB_Event())
	EndProcedure

	; ResizeMainWindow(): the bar where the IDE's status bar is (the IDE's is hidden while the modern look is on)
	Procedure ZC_SB_Layout(iY.i, iWidth.i, iHeight.i)

		If IsGadget(giZCSB) = 0 Or IsStatusBar(#STATUSBAR) = 0
			ProcedureReturn
		EndIf

		If giZCModern And iHeight > 0

			If gbZCSBNativeHidden = #False
				ShowWindow_(StatusBarID(#STATUSBAR), #SW_HIDE)
				gbZCSBNativeHidden = #True
			EndIf

			ResizeGadget(giZCSB, 0, iY, iWidth, iHeight)
			HideGadget(giZCSB, #False)
			gsZCSBSig = sZC_SB_Sig()
			ZC_SB_Draw()

		Else
			HideGadget(giZCSB, #True)

			If gbZCSBNativeHidden
				ShowWindow_(StatusBarID(#STATUSBAR), #SW_SHOW)
				gbZCSBNativeHidden = #False
			EndIf

		EndIf

	EndProcedure

CompilerElse	; Linux / macOS: the IDE's own status bar, as before

	Procedure ZC_SB_Refresh()
	EndProcedure

	Procedure ZC_SB_Create()
	EndProcedure

	Procedure ZC_SB_Layout(iY.i, iWidth.i, iHeight.i)
	EndProcedure

CompilerEndIf
