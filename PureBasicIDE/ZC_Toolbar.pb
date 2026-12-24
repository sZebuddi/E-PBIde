; --------------------------------------------------------------------------------------------
;  [ZC-Licence] Copyright (c) 2026 Zeb (github.com/sZebuddi). Written by Zeb & Claude.
;  Part of an unofficial modified PureBasic IDE. Licensed under the GNU GPL v3 -
;  see LICENSE in the project root. Not made or supported by Fantaisie Software.
;  [ZC-Credit] Extra term (GPL v3 s.7b): keep the Zeb & Claude credit - see ZC-NOTICE.txt.
; --------------------------------------------------------------------------------------------
; [ZC-Toolbar] New file - not part of the official PureBasic source. Added by Zeb & Claude.
; Last updated:	10/12/2026 UK   ([ZC-Progress] its timer);  09/12/2026 UK   ([ZC-ModernLight] the light set when Dark mode is off;  its timer also checks the side strips; [ZC-ModernStatus] and the flat status bar);  09/12/2026 UK   ([ZC-ModernBar] version 11 - the modern look: one compact row, groups with gaps, the Run group on the right (green Compile / Run, red Kill), a search box for the Command Palette);  03/12/2026 20:45 UK  ([ZC-ShowAll] #MENU_ZCShowAll ticked in the menu);  02/12/2026 16:10 UK   ([ZC-TbIco] toolbar pictures from .ico files show again - iZC_TB_HIconImage());  02/12/2026 00:20 UK   ([ZC-TbFontOwn] the text under the icons in the toolbar's own font, ZC_TB_FontChanged());  01/12/2026 23:55 UK   ([ZC-MenuFontOwn] the menu icons grow with the menus' own font, not the Windows font);  30/11/2026 08:27 UK   (version 10 - [ZC-LogsOut] the temporary [ZC-TbLog] log lines removed);  30/11/2026 08:17 UK   (version 9 - [ZC-MenuFont5] the menu icons grow with the Windows font);  30/11/2026 08:07 UK   (version 8 - [ZC-MenuFont4] iZC_TB_MenuIconFor(): the pictures for DarkMode's menu drawing);  30/11/2026 07:08 UK   (version 7 - [ZC-ToolIcons] the Configure Tools entries show their program's icon);  30/11/2026 07:01 UK   (version 6 - [ZC-TbMenuIcons2] every menu item gets an icon: sZC_TB_MenuIdAction() for items not in the toolbar list);  30/11/2026 06:46 UK   (version 5 - [ZC-TbMenuIcons] the main menu's icons follow the style);  30/11/2026 06:38 UK   (version 4 - [ZC-TbVector] a third style, "ZC Vector": our own icons, ZC_TbIcons.pbi);  30/11/2026 06:45 UK   (version 3 - [ZC-TbModern] "Modern" icon style: drawn from Windows' icon font, sharp at any size);  25/11/2026 11:13 UK   (version 2 - [ZC-TbWrap] a long text under an icon goes onto two lines);  2026-11-05
;
; The main toolbar, drawn by us (Windows), so it can go anywhere:
;   - Top, Bottom, Left or Right of the main window (Left / Right: the icons in a column)
;   - icon size 16, 24, 32 or 48
;   - text under the icons (on / off)
;   - [ZC-TbModern] icon style: Classic (the theme's pictures, resized) or Modern (Windows' own icon font,
;     Segoe Fluent Icons / Segoe MDL2 Assets - drawn at the size shown, so sharp at 48 and at any DPI)
;     [ZC-TbVector] or ZC Vector (our own drawings, ZC_TbIcons.pbi, also sharp; Modern glyph where we have none)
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
#ZC_TbMenuClassic	= #ZC_TbMenuFirst + 10	; [ZC-TbModern]
#ZC_TbMenuModern	= #ZC_TbMenuFirst + 11	; [ZC-TbModern]
#ZC_TbMenuVector	= #ZC_TbMenuFirst + 12	; [ZC-TbVector]

#ZC_TbKindButton	= 0
#ZC_TbKindSep		= 1
#ZC_TbKindSpace		= 2

Structure ZC_TbButton
	iKind.i		; #ZC_TbKind...
	iId.i		; menu item number (what a click sends)
	iImage.i	; the IDE's image (theme icon), 0 = none
	iScaled.i	; our copy at the chosen size
	sTip.s		; tooltip
	sAction.s	; [ZC-TbModern] added - the toolbar action ("Menu:Save"), picks the Modern glyph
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
Global giZCTbGlyphFont.i			; [ZC-TbModern] the icon font, loaded at the icon size
Global giZCTbGlyphSize.i			; [ZC-TbModern] the size it was loaded at
Global gsZCTbGlyphName.s			; [ZC-TbModern] "Segoe Fluent Icons" (Windows 11) or "Segoe MDL2 Assets" (10); "" = none found
Global gbZCTbGlyphLooked.b			; [ZC-TbModern] looked for it already
Global giZCTbSearchX.i, giZCTbSearchY.i, giZCTbSearchW.i, giZCTbSearchH.i	; [ZC-ModernBar] the search box (pixels), W = 0: none
Global gbZCTbSearchHot.b			; [ZC-ModernBar] the mouse is over the search box


CompilerIf #CompileWindows

	#ZC_TB_GETSTATE		= $400 + 18	; TB_GETSTATE
	#ZC_TBSTATE_CHECKED	= $01
	#ZC_TBSTATE_ENABLED	= $04


	Procedure.i iZC_TB_Vertical()	; [ZC-Toolbar] #True when the toolbar is a column (Left / Right)
		ProcedureReturn Bool(giZCTbPos = 2 Or giZCTbPos = 3)
	EndProcedure

	; [ZC-ModernBar] #True when the modern toolbar is drawn: the modern look on and the toolbar a row (Top / Bottom)
	Procedure.i iZC_TB_Modern()
		ProcedureReturn Bool(giZCModern And iZC_TB_Vertical() = 0)
	EndProcedure

	; [ZC-ModernBar] #True when the text goes under the icons (the modern row is compact: tooltips only)
	Procedure.i iZC_TB_ShowText()
		ProcedureReturn Bool(giZCTbText And iZC_TB_Modern() = 0)
	EndProcedure

	; [ZC-ModernBar] #True for the buttons that go into the Run group on the right of the modern row
	Procedure.i iZC_TB_RunGroup(sAction.s)

		Select sAction
			Case "Menu:Compile", "Menu:RunExe", "Menu:Debugger", "Menu:Stop", "Menu:Run", "Menu:Step", "Menu:StepX", "Menu:StepOver", "Menu:StepOut", "Menu:Kill"
				ProcedureReturn #True
		EndSelect

		ProcedureReturn #False
	EndProcedure

	; [ZC-ModernBar] the modern row laid out for a canvas iWidth pixels wide: the groups on the left (a gap where a
	; separator was), the Run group on the right, the search box in the room between
	Procedure ZC_TB_ModernLayout(iWidth.i)
		Protected iEdge.i = DesktopScaledX(6), iGap.i = DesktopScaledX(10), iStep.i = DesktopScaledX(1)
		Protected iPos.i, iLeftEnd.i, iRunW.i, iRunX.i, iRoom.i, bGap.i, iBoxW.i

		iPos				= iEdge
		giZCTbSearchW		= 0

		ForEach ZCTb()

			If ZCTb()\iKind = #ZC_TbKindSep
				bGap		= #True
				ZCTb()\iW	= 0

			ElseIf ZCTb()\iKind = #ZC_TbKindButton And iZC_TB_RunGroup(ZCTb()\sAction)
				iRunW + ZCTb()\iW + iStep

			Else

				If bGap And iPos > iEdge
					iPos + iGap
				EndIf

				bGap		= #False
				ZCTb()\iX	= iPos
				iPos + ZCTb()\iW + iStep
			EndIf

		Next

		iLeftEnd	= iPos
		iRunX		= iWidth - iEdge - iRunW

		If iRunX < iLeftEnd + iGap
			iRunX = iLeftEnd + iGap
		EndIf

		iPos = iRunX

		ForEach ZCTb()

			If ZCTb()\iKind = #ZC_TbKindButton And iZC_TB_RunGroup(ZCTb()\sAction)
				ZCTb()\iX = iPos
				iPos + ZCTb()\iW + iStep
			EndIf

		Next

		; the search box: up to 280 px, centred in the room left; none when there is less than 120 px
		iRoom = iRunX - iLeftEnd - 2 * iGap
		iBoxW = DesktopScaledX(280)

		If iBoxW > iRoom
			iBoxW = iRoom
		EndIf

		If iBoxW >= DesktopScaledX(120) And FirstElement(ZCTb())
			giZCTbSearchW	= iBoxW
			giZCTbSearchX	= iLeftEnd + iGap + (iRoom - iBoxW) / 2
			giZCTbSearchY	= ZCTb()\iY + DesktopScaledY(3)
			giZCTbSearchH	= ZCTb()\iH - DesktopScaledY(6)
		EndIf

	EndProcedure

	; [ZC-ModernBar] #True when the mouse is over the search box
	Procedure.i iZC_TB_OverSearch()
		Protected iMX.i = GetGadgetAttribute(iZCTbCanvas, #PB_Canvas_MouseX)
		Protected iMY.i = GetGadgetAttribute(iZCTbCanvas, #PB_Canvas_MouseY)

		If iZC_TB_Modern() = 0 Or giZCTbSearchW = 0
			ProcedureReturn #False
		EndIf

		ProcedureReturn Bool(iMX >= giZCTbSearchX And iMX < giZCTbSearchX + giZCTbSearchW And iMY >= giZCTbSearchY And iMY < giZCTbSearchY + giZCTbSearchH)
	EndProcedure


	Procedure.i iZC_TB_State(iId.i)	; [ZC-Toolbar] TB_GETSTATE of a button of the hidden IDE toolbar

		If *MainToolbar
			ProcedureReturn SendMessage_(*MainToolbar, #ZC_TB_GETSTATE, iId, 0)
		EndIf

		ProcedureReturn #ZC_TBSTATE_ENABLED
	EndProcedure


	; [ZC-TbFontOwn] added 02/12/2026 - the toolbar's font was changed in Preferences: the old one goes, ZC_TB_Measure() loads
	; the new one when the toolbar is made again (ApplyPreferences() does that straight after)
	Procedure ZC_TB_FontChanged()

		If iZCTbFont And IsFont(iZCTbFont)
			FreeFont(iZCTbFont)
		EndIf

		iZCTbFont = 0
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
		ZC_TB_FreeScaled()
		ClearList(ZCTb())
		iZCTbHot	= -1
		iZCTbDown	= -1
		sZCTbStates	= ""
	EndProcedure


	Procedure ZC_TB_AddButton(iId.i, iImage.i, sTip.s, sAction.s = "")	; [ZC-TbModern] + sAction
		Protected sLabel.s = Trim(RemoveString(RemoveString(sTip, "&"), "..."))

		AddElement(ZCTb())
		ZCTb()\iKind	= #ZC_TbKindButton
		ZCTb()\iId		= iId
		ZCTb()\iImage	= iImage
		ZCTb()\sAction	= sAction		; [ZC-TbModern]
		ZCTb()\sTip		= RemoveString(sTip, "&")
		ZCTb()\sLabel	= sLabel
		ZCTb()\sFull	= sLabel		; [ZC-TbWrap] added
	EndProcedure


	; [ZC-TbModern] added 30/11/2026 - the glyph (Segoe Fluent Icons / MDL2 Assets code) for a toolbar action, 0 = none (Classic picture)
	Procedure.i iZC_TB_Glyph(sAction.s)

		Select sAction
			Case "Menu:New", "Menu:NewForm"							:	ProcedureReturn $E8A5	; Document
			Case "Menu:Open"										:	ProcedureReturn $E8E5	; OpenFile
			Case "Menu:Save"										:	ProcedureReturn $E74E	; Save
			Case "Menu:SaveAs"										:	ProcedureReturn $E792	; SaveAs
			Case "Menu:SaveAll"										:	ProcedureReturn $E78C	; SaveLocal
			Case "Menu:Reload"										:	ProcedureReturn $E72C	; Refresh
			Case "Menu:Close", "Menu:CloseAll", "Menu:CloseProject"	:	ProcedureReturn $E711	; Cancel
			Case "Menu:Preferences", "Menu:ProjectOptions"			:	ProcedureReturn $E713	; Setting
			Case "Menu:EditHistory", "Menu:History"					:	ProcedureReturn $E81C	; History
			Case "Menu:Quit"										:	ProcedureReturn $E7E8	; PowerButton
			Case "Menu:Undo"										:	ProcedureReturn $E7A7	; Undo
			Case "Menu:Redo"										:	ProcedureReturn $E7A6	; Redo
			Case "Menu:Cut"											:	ProcedureReturn $E8C6	; Cut
			Case "Menu:Copy"										:	ProcedureReturn $E8C8	; Copy
			Case "Menu:Paste"										:	ProcedureReturn $E77F	; Paste
			Case "Menu:InsertComment", "Menu:RemoveComment"			:	ProcedureReturn $E90A	; Comment
			Case "Menu:SelectAll"									:	ProcedureReturn $E8B3	; SelectAll
			Case "Menu:Goto", "Menu:LastViewedLine"					:	ProcedureReturn $E8AD	; Go
			Case "Menu:AddMarker", "Menu:JumpToMarker"				:	ProcedureReturn $E8EC	; Tag
			Case "Menu:ClearMarkers", "Menu:BreakClear", "Menu:ClearLog", "Menu:ClearErrorMarks"	:	ProcedureReturn $E894	; Clear
			Case "Menu:Find", "Menu:FindNext", "Menu:FindPrevious", "Menu:FindInFiles"				:	ProcedureReturn $E721	; Find
			Case "Menu:Replace"										:	ProcedureReturn $E8AB	; Switch
			Case "Menu:NewProject"									:	ProcedureReturn $E8F4	; NewFolder
			Case "Menu:OpenProject", "Menu:OpenProjectFolder", "Menu:ShowInFolder", "Menu:Explorer"	:	ProcedureReturn $E8B7	; Folder
			Case "Menu:Compile", "Menu:RunExe", "Menu:Run", "Menu:DebuggerCompile", "Menu:NoDebuggerCompile"	:	ProcedureReturn $E768	; Play
			Case "Menu:SyntaxCheck"									:	ProcedureReturn $E73E	; CheckMark
			Case "Menu:CompilerOptions"								:	ProcedureReturn $E90F	; Repair
			Case "Menu:CreateEXE", "Menu:BuildAllTargets"			:	ProcedureReturn $E7B8	; Package
			Case "Menu:Debugger"									:	ProcedureReturn $EBE8	; Bug
			Case "Menu:Stop"										:	ProcedureReturn $E769	; Pause
			Case "Menu:Kill"										:	ProcedureReturn $E71A	; Stop
			Case "Menu:Step", "Menu:StepX"							:	ProcedureReturn $E76C	; ChevronRight
			Case "Menu:StepOver"									:	ProcedureReturn $E72A	; Forward
			Case "Menu:StepOut"										:	ProcedureReturn $E74A	; Up
			Case "Menu:BreakPoint"									:	ProcedureReturn $E91F	; a filled circle
			Case "Menu:DebugOutput", "Menu:ShowLog"					:	ProcedureReturn $E756	; CommandPrompt
			Case "Menu:WatchList"									:	ProcedureReturn $E890	; View
			Case "Menu:VariableList", "Menu:VariableViewer", "Menu:ProcedureBrowser", "Menu:TodoList"	:	ProcedureReturn $E8FD	; List
			Case "Menu:Profiler"									:	ProcedureReturn $E9D9	; Diagnostic
			Case "Menu:ColorPicker"									:	ProcedureReturn $E790	; Color
			Case "Menu:AsciiTable"									:	ProcedureReturn $E8D2	; Font
			Case "Menu:Templates"									:	ProcedureReturn $E8F1	; Library
			Case "Menu:Issues"										:	ProcedureReturn $E7BA	; Warning
			Case "Menu:WebView"										:	ProcedureReturn $E774	; Globe
			Case "Menu:FlowChart", "Menu:FlowChartVar"				:	ProcedureReturn $E8A9	; ViewAll
		EndSelect

		ProcedureReturn 0
	EndProcedure

	; [ZC-TbModern] its colour: Run green, Pause amber, Kill red, Debugger blue, the rest the toolbar's text colour
	Procedure.i iZC_TB_GlyphColour(sAction.s)
		Protected lText.i = RGB(30, 30, 30)

		If DarkMode::IsEnabled()
			lText = DarkMode::#TextColor
		EndIf

		Select sAction
			Case "Menu:Compile", "Menu:RunExe", "Menu:Run", "Menu:DebuggerCompile", "Menu:NoDebuggerCompile"	:	ProcedureReturn RGB(63, 185, 80)
			Case "Menu:Stop"										:	ProcedureReturn RGB(210, 153, 34)
			Case "Menu:Kill"										:	ProcedureReturn RGB(229, 83, 75)
			Case "Menu:Debugger"									:	ProcedureReturn RGB(88, 166, 255)
		EndSelect

		ProcedureReturn lText
	EndProcedure

	; [ZC-TbModern] the icon drawn from the icon font at iPx pixels, on a see-through image; 0 = can't (no font / no glyph)
	Procedure.i iZC_TB_GlyphImage(sAction.s, iPx.i)
		Protected iCode.i = iZC_TB_Glyph(sAction), iImage.i, sChar.s, lColour.i, sFonts.s

		If iCode = 0
			ProcedureReturn 0
		EndIf

		If gbZCTbGlyphLooked = #False								; which icon font this Windows has (looked for once)
			gbZCTbGlyphLooked	= #True
			sFonts				= GetEnvironmentVariable("WINDIR") + "\Fonts\"

			If FileSize(sFonts + "SegoeIcons.ttf") > 0
				gsZCTbGlyphName = "Segoe Fluent Icons"
			ElseIf FileSize(sFonts + "segmdl2.ttf") > 0
				gsZCTbGlyphName = "Segoe MDL2 Assets"
			EndIf

		EndIf

		If gsZCTbGlyphName = ""
			ProcedureReturn 0
		EndIf

		If giZCTbGlyphFont = 0 Or giZCTbGlyphSize <> iPx			; the font at this pixel size (points = pixels x 72 / the screen's DPI)

			If giZCTbGlyphFont And IsFont(giZCTbGlyphFont)
				FreeFont(giZCTbGlyphFont)
			EndIf

			giZCTbGlyphFont = LoadFont(#PB_Any, gsZCTbGlyphName, iPx * 72 / DesktopResolutionY() / 96 * 0.85, #PB_Font_HighQuality)
			giZCTbGlyphSize = iPx
		EndIf

		If giZCTbGlyphFont = 0
			ProcedureReturn 0
		EndIf

		iImage = CreateImage(#PB_Any, iPx, iPx, 32, #PB_Image_Transparent)

		If iImage And StartDrawing(ImageOutput(iImage))
			sChar	= Chr(iCode)
			lColour	= iZC_TB_GlyphColour(sAction)
			DrawingMode(#PB_2DDrawing_AlphaBlend | #PB_2DDrawing_Transparent)
			DrawingFont(FontID(giZCTbGlyphFont))
			DrawText((iPx - TextWidth(sChar)) / 2, (iPx - TextHeight(sChar)) / 2, sChar, RGBA(Red(lColour), Green(lColour), Blue(lColour), 255))
			StopDrawing()
		EndIf

		ProcedureReturn iImage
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
	Declare.i iZC_TB_HIconImage(hIcon.i, iPx.i)	; [ZC-TbIco] further down

	Procedure ZC_TB_Measure()
		Protected iIcon.i, iPad.i, iSepGap.i, iTextH.i, iMaxText.i, iBtnW.i, iBtnH.i, iColW.i
		Protected iPos.i, iText.i, iMeasure.i, bTwoLines.b	; [ZC-TbWrap] + bTwoLines, - sLabel

		ZC_TB_FreeScaled()

		Select giZCTbSize	; [ZC-TbLog] only these sizes, whatever came in
			Case 16, 24, 32, 48
			Default
				giZCTbSize = 16
		EndSelect

		iIcon		= DesktopScaledX(giZCTbSize)
		iPad		= DesktopScaledX(4)
		iSepGap		= DesktopScaledX(9)
		iMaxText	= DesktopScaledX(84)	; longest line under an icon ([ZC-TbWrap] longer texts go onto two lines, then end in "...")

		If giZCTbFontUse And gsZCTbFont <> "" And giZCTbFontSize > 8	; [ZC-TbFontOwn] a bigger toolbar font: longer lines under the icons too
			iMaxText = DesktopScaledX(84 * giZCTbFontSize / 8)
		EndIf

		If iZC_TB_ShowText()	; [ZC-ModernBar] was giZCTbText (the modern row has no text)

			If iZCTbFont = 0

				If giZCTbFontUse And gsZCTbFont <> ""	; [ZC-TbFontOwn] its own font, chosen in Preferences (was always Segoe UI 8)
					iZCTbFont = LoadFont(#PB_Any, gsZCTbFont, giZCTbFontSize, giZCTbFontStyle)
				EndIf

				If iZCTbFont = 0
					iZCTbFont = LoadFont(#PB_Any, "Segoe UI", 8)
				EndIf

			EndIf

		EndIf

		; [ZC-TbLog] button size set first, so it is never 0 even if the measuring below fails
		iBtnH = iIcon + 2 * iPad
		iColW = iIcon + 2 * iPad	; widest button (a column is as wide as its widest button)

		iMeasure = CreateImage(#PB_Any, 1, 1)

		If iMeasure And StartDrawing(ImageOutput(iMeasure))

			If iZC_TB_ShowText() And iZCTbFont	; [ZC-ModernBar] was giZCTbText
				DrawingFont(FontID(iZCTbFont))
				iTextH = TextHeight("Ag")
			EndIf

			; button size: icon + padding, taller for its text if that's shown
			If iZC_TB_ShowText()	; [ZC-ModernBar] was giZCTbText
				iBtnH + iTextH + DesktopScaledY(2)
			EndIf

			ForEach ZCTb()

				If ZCTb()\iKind = #ZC_TbKindButton And iZC_TB_ShowText()	; [ZC-ModernBar] was giZCTbText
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

				If ZCTb()\iKind = #ZC_TbKindButton And iZC_TB_ShowText()	; [ZC-ModernBar] was giZCTbText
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

			If ZCTb()\iKind = #ZC_TbKindButton And giZCTbStyle = 2					; [ZC-TbVector] our own vector icon, when there is one
				ZCTb()\iScaled = iZC_TbVec_Image(ZCTb()\sAction, iIcon)
			EndIf

			If ZCTb()\iKind = #ZC_TbKindButton And giZCTbStyle >= 1 And ZCTb()\iScaled = 0	; [ZC-TbModern] the Modern glyph, when it has one ([ZC-TbVector] >= 1: also when ZC Vector has none)
				ZCTb()\iScaled = iZC_TB_GlyphImage(ZCTb()\sAction, iIcon)
			EndIf

			If ZCTb()\iKind = #ZC_TbKindButton And ZCTb()\iScaled = 0 And ZCTb()\iImage And IsImage(ZCTb()\iImage)	; [ZC-TbModern] + iScaled = 0 (no glyph: the picture)
				If GetObjectType_(ImageID(ZCTb()\iImage)) = #OBJ_BITMAP									; [ZC-TbIco] a picture (bmp / png ...): copy and size it
					ZCTb()\iScaled = CopyImage(ZCTb()\iImage, #PB_Any)

					If ZCTb()\iScaled And (ImageWidth(ZCTb()\iScaled) <> iIcon Or ImageHeight(ZCTb()\iScaled) <> iIcon)
						ResizeImage(ZCTb()\iScaled, iIcon, iIcon, #PB_Image_Smooth)
					EndIf

				Else																						; [ZC-TbIco] an icon (.ico): DrawAlphaImage() can't draw it - make it a picture
					ZCTb()\iScaled = iZC_TB_HIconImage(ImageID(ZCTb()\iImage), iIcon)
				EndIf

			EndIf

		Next


	EndProcedure


	Procedure ZC_TB_Draw()	; [ZC-Toolbar] paint the whole toolbar
		Protected lBack.l, lHot.l, lDown.l, lCheck.l, lEdge.l, lText.l, lTextOff.l
		Protected iState.i, iIndex.i, iIcon.i, iPad.i, iX.i, iY.i
		Protected lLabel.l, iTextY.i		; [ZC-TbWrap] added
		Protected bModern.i = iZC_TB_Modern(), iRound.i = 3, lFill.l, lRunBase.l, sKey.s	; [ZC-ModernBar]

		If IsGadget(iZCTbCanvas) = 0
			ProcedureReturn
		EndIf
		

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

		; [ZC-ModernBar] the modern row: the theme's colours (dark mode), rounder buttons

		If bModern

			lBack		= gstZCTheme\lPanel											; [ZC-ModernLight] the dark or light set (was: dark mode only)
			lHot		= gstZCTheme\lRaised
			lDown		= iZC_ThemeMix(gstZCTheme\lRaised, gstZCTheme\lText, 15)
			lCheck		= iZC_ThemeMix(gstZCTheme\lPanel, gstZCTheme\lAccent, 35)
			lEdge		= gstZCTheme\lBorder
			lText		= gstZCTheme\lText
			lTextOff	= gstZCTheme\lTextDim

			iRound = DesktopScaledX(#ZC_Theme_Corner)
		EndIf

		iIcon	= DesktopScaledX(giZCTbSize)
		iPad	= DesktopScaledX(4)

		If StartDrawing(CanvasOutput(iZCTbCanvas))
			Box(0, 0, OutputWidth(), OutputHeight(), lBack)

			If bModern						; [ZC-ModernBar] the places depend on the width: laid out each time
				ZC_TB_ModernLayout(OutputWidth())
			EndIf

			If iZC_TB_ShowText() And iZCTbFont	; [ZC-ModernBar] was giZCTbText
				DrawingFont(FontID(iZCTbFont))
			EndIf

			ForEach ZCTb()
				iIndex = ListIndex(ZCTb())

				Select ZCTb()\iKind

					Case #ZC_TbKindSep

						If bModern						; [ZC-ModernBar] a gap, no line
						ElseIf iZC_TB_Vertical()		; [ZC-ModernBar] was If
							Box(ZCTb()\iX + iPad,	ZCTb()\iY + ZCTb()\iH / 2,	ZCTb()\iW - 2 * iPad,	1,						lEdge)
						Else
							Box(ZCTb()\iX + ZCTb()\iW / 2,	ZCTb()\iY + iPad,	1,						ZCTb()\iH - 2 * iPad,	lEdge)
						EndIf

					Case #ZC_TbKindButton
						iState = iZC_TB_State(ZCTb()\iId)

						; [ZC-ModernBar] the modern row: Compile / Run on a green pill, Kill tinted red, while they can be used
						lRunBase = -1

						If bModern And iState & #ZC_TBSTATE_ENABLED

							Select ZCTb()\sAction
								Case "Menu:Compile"	:	lRunBase = gstZCTheme\lRun
								Case "Menu:Kill"	:	lRunBase = gstZCTheme\lError
							EndSelect

						EndIf

						; background: pressed, hot, or checked (the Debugger button) - [ZC-ModernBar] corners iRound (was 3)
						If iState & #ZC_TBSTATE_ENABLED

							If lRunBase <> -1	; [ZC-ModernBar] the green / red pill, stronger under the mouse / pressed

								If iIndex = iZCTbDown And iIndex = iZCTbHot
									lFill = iZC_ThemeMix(lBack, lRunBase, 60)
								ElseIf iIndex = iZCTbHot
									lFill = iZC_ThemeMix(lBack, lRunBase, 45)
								Else
									lFill = iZC_ThemeMix(lBack, lRunBase, 28)
								EndIf

								RoundBox(ZCTb()\iX, ZCTb()\iY, ZCTb()\iW, ZCTb()\iH, iRound, iRound, lFill)

							ElseIf iIndex = iZCTbDown And iIndex = iZCTbHot
								RoundBox(ZCTb()\iX, ZCTb()\iY, ZCTb()\iW, ZCTb()\iH, iRound, iRound, lDown)
							ElseIf iIndex = iZCTbHot
								RoundBox(ZCTb()\iX, ZCTb()\iY, ZCTb()\iW, ZCTb()\iH, iRound, iRound, lHot)
							ElseIf iState & #ZC_TBSTATE_CHECKED
								RoundBox(ZCTb()\iX, ZCTb()\iY, ZCTb()\iW, ZCTb()\iH, iRound, iRound, lCheck)
							EndIf

						EndIf

						If iState & #ZC_TBSTATE_CHECKED	; checked: also a thin frame, so it shows on hover too
							DrawingMode(#PB_2DDrawing_Outlined)

							If bModern					; [ZC-ModernBar] the accent frame
								RoundBox(ZCTb()\iX, ZCTb()\iY, ZCTb()\iW, ZCTb()\iH, iRound, iRound, gstZCTheme\lAccent)
							Else
								RoundBox(ZCTb()\iX, ZCTb()\iY, ZCTb()\iW, ZCTb()\iH, 3, 3, lEdge)
							EndIf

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
						If iZC_TB_ShowText() And iZCTbFont	; [ZC-ModernBar] was giZCTbText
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

			; [ZC-ModernBar] the search box: click it for the Command Palette
			If bModern And giZCTbSearchW > 0

				If gbZCTbSearchHot
					lFill = iZC_ThemeMix(lHot, lText, 8)
				Else
					lFill = lHot
				EndIf

				RoundBox(giZCTbSearchX, giZCTbSearchY, giZCTbSearchW, giZCTbSearchH, iRound, iRound, lFill)
				DrawingMode(#PB_2DDrawing_Outlined)
				RoundBox(giZCTbSearchX, giZCTbSearchY, giZCTbSearchW, giZCTbSearchH, iRound, iRound, lEdge)
				DrawingMode(#PB_2DDrawing_Transparent)
				DrawingFont(GetGadgetFont(#PB_Default))

				If #MENU_ZCPalette <= #MENU_LastShortcutItem And KeyboardShortcuts(#MENU_ZCPalette)
					sKey = GetShortcutText(KeyboardShortcuts(#MENU_ZCPalette))
				EndIf

				iY = giZCTbSearchY + (giZCTbSearchH - TextHeight("Ag")) / 2
				DrawText(giZCTbSearchX + DesktopScaledX(10), iY, sZC_Tr("Search everywhere"), lTextOff)

				If sKey <> "" And TextWidth(sZC_Tr("Search everywhere") + sKey) + DesktopScaledX(40) < giZCTbSearchW
					DrawText(giZCTbSearchX + giZCTbSearchW - DesktopScaledX(10) - TextWidth(sKey), iY, sKey, lTextOff)
				EndIf

				DrawingMode(#PB_2DDrawing_Default)
			EndIf

			; a thin line on the side that faces the editor
			Select giZCTbPos
				Case 0	:	Box(0,					OutputHeight() - 1,	OutputWidth(),	1,				lEdge)	; top
				Case 1	:	Box(0,					0,					OutputWidth(),	1,				lEdge)	; bottom
				Case 2	:	Box(OutputWidth() - 1,	0,					1,				OutputHeight(),	lEdge)	; left
				Case 3	:	Box(0,					0,					1,				OutputHeight(),	lEdge)	; right
			EndSelect

			StopDrawing()
		EndIf
		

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
	Procedure ZC_TB_RetireMenuImages()	; [ZC-TbMenuIcons2] style change: put the old menu icons aside (not freed - a menu made
		; earlier, like the Project panel's right-click menu, may still show them) - freed when the IDE closes

		ForEach mp_ZCTbMenuImg()

			If mp_ZCTbMenuImg()
				AddElement(gll_ZCTbMenuOld())
				gll_ZCTbMenuOld() = mp_ZCTbMenuImg()
			EndIf

		Next

		ClearMap(mp_ZCTbMenuImg())
	EndProcedure

	Procedure ZC_TB_FreeMenuImages()	; [ZC-TbMenuIcons] free the menu icons when the IDE closes ([ZC-TbMenuIcons2] + the put-aside ones)
		ZC_TB_RetireMenuImages()

		ForEach gll_ZCTbMenuOld()

			If IsImage(gll_ZCTbMenuOld())
				FreeImage(gll_ZCTbMenuOld())
			EndIf

		Next

		ClearList(gll_ZCTbMenuOld())
	EndProcedure

	; [ZC-TbMenuIcons2] 30/11/2026 - the icon action for menu items that are not in the toolbar list (ToolbarMenuName$()),
	; plus #MENU_History, which the list names twice ("Menu:EditHistory" comes first, so the Debugger's History got the
	; Session History picture). "" = use the toolbar list as before.
	Procedure.s sZC_TB_MenuIdAction(iMenu.i)
		Select iMenu
			Case #MENU_EditHistory		:	ProcedureReturn "ZC:EditHistory"
			Case #MENU_History			:	ProcedureReturn "Menu:History"
			Case #MENU_ZCOpenExplorer	:	ProcedureReturn "ZC:OpenExplorer"
			Case #MENU_ZCCodeStyle		:	ProcedureReturn "ZC:CodeStyle"
			Case #MENU_ZCFormat			:	ProcedureReturn "ZC:Format"
			Case #MENU_ZCPalette			:	ProcedureReturn "ZC:Palette"
			Case #MENU_ZCGotoDef			:	ProcedureReturn "ZC:GotoDef"
			Case #MENU_ZCPeekDef			:	ProcedureReturn "ZC:PeekDef"
			Case #MENU_ZCFindRefs		:	ProcedureReturn "ZC:FindRefs"
			Case #MENU_ZCRename			:	ProcedureReturn "ZC:Rename"
			Case #MENU_ZCExtract			:	ProcedureReturn "ZC:Extract"
			Case #MENU_ZCSnipInsert		:	ProcedureReturn "ZC:SnipInsert"
			Case #MENU_ZCSnipMenu		:	ProcedureReturn "ZC:SnipMenu"
			Case #MENU_ZCSnipSave		:	ProcedureReturn "ZC:SnipSave"
			Case #MENU_ZCSnippets		:	ProcedureReturn "ZC:Snippets"
			Case #MENU_ZCReplFiles		:	ProcedureReturn "ZC:ReplFiles"
			Case #MENU_ZCQuickFix		:	ProcedureReturn "ZC:QuickFix"
			Case #MENU_ZCSymbols			:	ProcedureReturn "ZC:Symbols"
			Case #MENU_ZCHighlight		:	ProcedureReturn "ZC:Highlight"
			Case #MENU_ZCNavBack			:	ProcedureReturn "ZC:NavBack"
			Case #MENU_ZCNavFwd			:	ProcedureReturn "ZC:NavFwd"
			Case #MENU_ZCTraceSpeed		:	ProcedureReturn "ZC:TraceSpeed"
			Case #MENU_ZCGUIBuilder		:	ProcedureReturn "ZC:GUIBuilder"
			Case #MENU_ZCTranslate		:	ProcedureReturn "ZC:Translate"
			Case #MENU_ZCPBNames			:	ProcedureReturn "ZC:PBNames"
			Case #MENU_ZCXmlPreview		:	ProcedureReturn "ZC:XmlPreview"
			Case #MENU_ZCCallMap			:	ProcedureReturn "ZC:CallMap"
			Case #MENU_ZCLint			:	ProcedureReturn "ZC:Lint"
			Case #MENU_ZCCleanup			:	ProcedureReturn "ZC:Cleanup"
			Case #MENU_ZCGuide			:	ProcedureReturn "ZC:Guide"
			Case #MENU_ZCDarkGuide		:	ProcedureReturn "ZC:DarkGuide"
			Case #MENU_ZCReport			:	ProcedureReturn "ZC:Report"
			Case #MENU_ZCFindWord		:	ProcedureReturn "ZC:FindWord"
			Case #MENU_ZCFlowWord		:	ProcedureReturn "ZC:FlowWord"
			Case #MENU_ZCStructWord		:	ProcedureReturn "ZC:StructWord"
			Case #MENU_ZCAddWatch		:	ProcedureReturn "ZC:AddWatch"
			Case #MENU_ZCShowVar			:	ProcedureReturn "ZC:ShowVar"
			Case #MENU_ZCOpenInclude		:	ProcedureReturn "ZC:OpenInclude"
			Case #MENU_ZCCopyName		:	ProcedureReturn "ZC:CopyName"
			Case #MENU_ZCSearchForum		:	ProcedureReturn "ZC:SearchForum"
		EndSelect

		ProcedureReturn ""
	EndProcedure

	; [ZC-TbIco] added 02/12/2026 - an icon (HICON) copied pixel by pixel into an iPx x iPx see-through 32-bit image
	; (was part of iZC_TB_ToolIcon). DrawAlphaImage() can't draw an icon, only a bitmap: a toolbar picture loaded
	; from a .ico file is an icon, so it goes through here too (le_magn's report, 02/12/2026). 0 = it couldn't.
	; The caller keeps the image, and keeps (or destroys) the icon.
	Procedure.i iZC_TB_HIconImage(hIcon.i, iPx.i)
		Protected ii.ICONINFO, bm.BITMAP, bmi.BITMAPINFO
		Protected hDC.i, iW.i, iH.i, x.i, y.i, iImage.i, bAlpha.b, lPix.l, iAlpha.i

		If hIcon = 0
			ProcedureReturn 0
		EndIf

		If GetIconInfo_(hIcon, @ii) And ii\hbmColor
			GetObject_(ii\hbmColor, SizeOf(BITMAP), @bm)
			iW = bm\bmWidth
			iH = bm\bmHeight

			If iW > 0 And iH > 0 And iW <= 256 And iH <= 256
				Protected Dim arr_ZCCol.l(iW * iH - 1)
				Protected Dim arr_ZCMask.l(iW * iH - 1)

				bmi\bmiHeader\biSize			= SizeOf(BITMAPINFOHEADER)
				bmi\bmiHeader\biWidth			= iW
				bmi\bmiHeader\biHeight		= -iH											; top-down rows
				bmi\bmiHeader\biPlanes		= 1
				bmi\bmiHeader\biBitCount		= 32
				bmi\bmiHeader\biCompression	= #BI_RGB

				hDC = GetDC_(0)
				GetDIBits_(hDC, ii\hbmColor, 0, iH, @arr_ZCCol(0), @bmi, #DIB_RGB_COLORS)

				If ii\hbmMask
					bmi\bmiHeader\biHeight	= -iH
					bmi\bmiHeader\biBitCount	= 32
					GetDIBits_(hDC, ii\hbmMask, 0, iH, @arr_ZCMask(0), @bmi, #DIB_RGB_COLORS)
				EndIf

				ReleaseDC_(0, hDC)

				For x = 0 To iW * iH - 1											; does the icon have its own see-through (alpha) part?

					If arr_ZCCol(x) & $FF000000
						bAlpha = #True
						Break
					EndIf

				Next

				iImage = CreateImage(#PB_Any, iW, iH, 32, #PB_Image_Transparent)

				If iImage

					If StartDrawing(ImageOutput(iImage))
						DrawingMode(#PB_2DDrawing_AllChannels)

						For y = 0 To iH - 1

							For x = 0 To iW - 1
								lPix = arr_ZCCol(y * iW + x)

								If bAlpha
									iAlpha = (lPix >> 24) & $FF
								ElseIf arr_ZCMask(y * iW + x) & $FFFFFF					; old icons: the mask's white = see-through
									iAlpha = 0
								Else
									iAlpha = 255
								EndIf

								Plot(x, y, RGBA((lPix >> 16) & $FF, (lPix >> 8) & $FF, lPix & $FF, iAlpha))
							Next

						Next

						StopDrawing()

						If iW <> iPx Or iH <> iPx
							ResizeImage(iImage, iPx, iPx, #PB_Image_Smooth)
						EndIf

					Else
						FreeImage(iImage)
						iImage = 0
					EndIf

				EndIf

				FreeArray(arr_ZCCol())
				FreeArray(arr_ZCMask())
			EndIf

		EndIf

		If ii\hbmColor
			DeleteObject_(ii\hbmColor)
		EndIf

		If ii\hbmMask
			DeleteObject_(ii\hbmMask)
		EndIf

		ProcedureReturn iImage
	EndProcedure

	; [ZC-ToolIcons] 30/11/2026 - a Configure Tools entry's icon for its menu item: the program's own icon (or the icon
	; Windows shows for that kind of file, e.g. a script), copied pixel by pixel into an iPx x iPx see-through image.
	; 0 = none. The caller (iZC_TB_MenuImage) keeps the image.
	Procedure.i iZC_TB_ToolIcon(sPath.s, iPx.i)
		Protected sfi.SHFILEINFO																; [ZC-TbIco] ii / bm / bmi / hDC ... moved to iZC_TB_HIconImage()
		Protected iImage.i, iSize.i																; [ZC-MenuFont5] + iSize

		sPath = Trim(Trim(sPath), Chr(34))												; the command may be in quotes

		If sPath = ""
			ProcedureReturn 0
		EndIf

		If iPx > GetSystemMetrics_(#SM_CXSMICON)										; [ZC-MenuFont5] bigger than the small icon: start from the large one (sharper)
			iSize = #SHGFI_LARGEICON
		Else
			iSize = #SHGFI_SMALLICON
		EndIf

		If SHGetFileInfo_(sPath, 0, @sfi, SizeOf(SHFILEINFO), #SHGFI_ICON | iSize) = 0 Or sfi\hIcon = 0
			SHGetFileInfo_(sPath, #FILE_ATTRIBUTE_NORMAL, @sfi, SizeOf(SHFILEINFO), #SHGFI_ICON | iSize | #SHGFI_USEFILEATTRIBUTES)	; not found: the icon for its file type
		EndIf

		If sfi\hIcon = 0
			ProcedureReturn 0
		EndIf

		iImage = iZC_TB_HIconImage(sfi\hIcon, iPx)										; [ZC-TbIco] the copying moved into its own procedure

		DestroyIcon_(sfi\hIcon)
		ProcedureReturn iImage
	EndProcedure

	; [ZC-TbMenuIcons] 30/11/2026 - the main menu's icons in the toolbar's style (Modern / ZC Vector), so they match.
	; sAction = "Menu:..." (ToolbarMenuName$()); returns an ImageID, or 0 = use the classic picture. The images are
	; kept until the style / theme / DPI changes, then freed and made again (CreateIDEMenu() asks for them all
	; again straight after making the new menu, so no old menu still shows the freed ones).
	Procedure.i iZC_TB_MenuImage(sAction.s)
		Protected sKey.s, iPx.i, iImage.i

		If giZCTbStyle = 0 And Left(sAction, 5) <> "Tool:"					; [ZC-ToolIcons] + tools get their icon in every style (they have no classic one)
			ProcedureReturn 0
		EndIf

		iPx		= DesktopScaledX(16)

		If giZCMenuFont And giZCMenuFontSize > 9 And DarkMode::IsEnabled()	; [ZC-MenuFont5] DarkMode draws the menus in their font: the icons grow with it (9 pt = Windows' menu font) [ZC-MenuFontOwn] the menu font now (was the Windows font)
			iPx = DesktopScaledX(16 * giZCMenuFontSize / 9)

			If iPx > DesktopScaledX(48)
				iPx = DesktopScaledX(48)
			EndIf

		EndIf

		sKey	= Str(giZCTbStyle) + "|" + Str(iPx) + "|" + Str(DarkMode::IsEnabled())

		If sKey <> gsZCTbMenuKey											; style / size / theme changed: start again
			gsZCTbMenuKey = sKey
			ZC_TB_RetireMenuImages()										; [ZC-TbMenuIcons2] was ZC_TB_FreeMenuImages()
		EndIf

		If FindMapElement(mp_ZCTbMenuImg(), sAction) = 0					; not made yet (0 is kept too: "has none")

			If Left(sAction, 5) = "Tool:"									; [ZC-ToolIcons] a Configure Tools entry: its program's icon
				iImage = iZC_TB_ToolIcon(Mid(sAction, 6), iPx)
			ElseIf giZCTbStyle = 2
				iImage = iZC_TbVec_Image(sAction, iPx)
			EndIf

			If iImage = 0
				iImage = iZC_TB_GlyphImage(sAction, iPx)
			EndIf

			If iImage = 0 And giZCTbStyle = 1								; [ZC-TbMenuIcons2] Modern has no glyph for it: the ZC Vector icon, not a classic / blank one
				iImage = iZC_TbVec_Image(sAction, iPx)
			EndIf

			mp_ZCTbMenuImg(sAction) = iImage
		EndIf

		iImage = mp_ZCTbMenuImg(sAction)

		If iImage And IsImage(iImage)
			ProcedureReturn ImageID(iImage)
		EndIf

		ProcedureReturn 0
	EndProcedure

	; [ZC-MenuFont4] 30/11/2026 - DarkMode draws the menus itself when the Windows font is set (SetMenuFont), but PureBasic's
	; image menus keep their pictures to themselves: this tells it each item's picture (the ImageID, 0 = none) - the same
	; ones ShortcutMenuItem() / AddTools give the menu, no picture for the ticked items (their tick shows instead)
	Procedure.i iZC_TB_MenuIconFor(iMenuItem.i)

		Select iMenuItem
			Case #MENU_Debugger, #MENU_EncodingPlain, #MENU_EncodingUtf8, #MENU_NewlineWindows, #MENU_NewlineLinux, #MENU_NewlineMacOS, #MENU_ShowLog, #MENU_ZCTrace, #MENU_ZCTraceOver, #MENU_ZCSpellToggle, #MENU_ZCShowAll	; [ZC-ShowAll] + #MENU_ZCShowAll
				ProcedureReturn 0
		EndSelect

		If iMenuItem >= #MENU_AddTools_Start And iMenuItem <= #MENU_AddTools_End		; a Configure Tools entry: its program's icon

			If iMenuItem - #MENU_AddTools_Start < ListSize(ToolsList()) And SelectElement(ToolsList(), iMenuItem - #MENU_AddTools_Start)
				ProcedureReturn iZC_TB_MenuImage("Tool:" + ToolsList()\CommandLine$)
			EndIf

			ProcedureReturn 0
		EndIf

		ProcedureReturn ToolbarMenuImage(iMenuItem)
	EndProcedure

	Procedure ZC_TB_RemakeMenu()	; [ZC-TbMenuIcons] the style changed: make the main menu again so its icons match
		StartFlickerFix(#WINDOW_Main)
		CreateIDEMenu()
		CreateIDEPopupMenu()	; [ZC-TbMenuIcons2] the editor's right-click menu has the icons too
		StopFlickerFix(#WINDOW_Main, 1)
	EndProcedure

	Procedure ZC_TB_Changed()
		ZC_TB_Measure()
		ResizeMainWindow()
		ZC_TB_Draw()
	EndProcedure


	Procedure ZC_TB_MenuEvent()	; [ZC-Toolbar] the right-click menu

		Select EventMenu()
			Case #ZC_TbMenuTop		:	giZCTbPos	= 0
			Case #ZC_TbMenuBottom	:	giZCTbPos	= 1
			Case #ZC_TbMenuLeft		:	giZCTbPos	= 2
			Case #ZC_TbMenuRight	:	giZCTbPos	= 3
			Case #ZC_TbMenuSize16	:	giZCTbSize	= 16
			Case #ZC_TbMenuSize24	:	giZCTbSize	= 24
			Case #ZC_TbMenuSize32	:	giZCTbSize	= 32
			Case #ZC_TbMenuSize48	:	giZCTbSize	= 48
			Case #ZC_TbMenuText		:	giZCTbText	= 1 - giZCTbText
			Case #ZC_TbMenuClassic	:	giZCTbStyle	= 0	: ZC_TB_RemakeMenu()	; [ZC-TbModern] [ZC-TbMenuIcons] + the menu's icons follow
			Case #ZC_TbMenuModern	:	giZCTbStyle	= 1	: ZC_TB_RemakeMenu()	; [ZC-TbModern] [ZC-TbMenuIcons]
			Case #ZC_TbMenuVector	:	giZCTbStyle	= 2	: ZC_TB_RemakeMenu()	; [ZC-TbVector] [ZC-TbMenuIcons]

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
			MenuItem(#ZC_TbMenuClassic,	"Classic icons")				; [ZC-TbModern]
			MenuItem(#ZC_TbMenuModern,	"Modern icons (sharp at any size)")	; [ZC-TbModern]
			MenuItem(#ZC_TbMenuVector,	"ZC Vector icons (our own, in colour)")	; [ZC-TbVector]
			MenuBar()
			MenuItem(#ZC_TbMenuHide,	"Hide the toolbar")

			SetMenuItemState(iZCTbPopup, #ZC_TbMenuTop + giZCTbPos, #True)

			Select giZCTbSize
				Case 24	:	SetMenuItemState(iZCTbPopup, #ZC_TbMenuSize24, #True)
				Case 32	:	SetMenuItemState(iZCTbPopup, #ZC_TbMenuSize32, #True)
				Case 48	:	SetMenuItemState(iZCTbPopup, #ZC_TbMenuSize48, #True)
				Default	:	SetMenuItemState(iZCTbPopup, #ZC_TbMenuSize16, #True)
			EndSelect

			SetMenuItemState(iZCTbPopup, #ZC_TbMenuText, giZCTbText)
			SetMenuItemState(iZCTbPopup, #ZC_TbMenuClassic + giZCTbStyle, #True)	; [ZC-TbModern] [ZC-TbVector] 0 / 1 / 2

			For iItem = #ZC_TbMenuTop To #ZC_TbMenuVector	; [ZC-TbModern] [ZC-TbVector] was To #ZC_TbMenuHide
				BindMenuEvent(iZCTbPopup, iItem, @ZC_TB_MenuEvent())
			Next

			DisplayPopupMenu(iZCTbPopup, WindowID(#WINDOW_Main))
		EndIf

	EndProcedure


	Procedure ZC_TB_CanvasEvent()	; [ZC-Toolbar] mouse on the toolbar
		Protected iHit.i
		

		Select EventType()

			Case #PB_EventType_MouseMove
				iHit = iZC_TB_HitTest()

				If iZC_TB_OverSearch() <> gbZCTbSearchHot	; [ZC-ModernBar] the search box lit under the mouse
					gbZCTbSearchHot = iZC_TB_OverSearch()

					If gbZCTbSearchHot
						GadgetToolTip(iZCTbCanvas, sZC_Tr("Command Palette"))
					Else
						GadgetToolTip(iZCTbCanvas, "")
					EndIf

					ZC_TB_Draw()
				EndIf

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
				iZCTbHot		= -1
				gbZCTbSearchHot	= #False	; [ZC-ModernBar]
				ZC_TB_Draw()

			Case #PB_EventType_LeftButtonDown
				iZCTbDown = iZC_TB_HitTest()
				ZC_TB_Draw()

			Case #PB_EventType_LeftButtonUp
				iHit = iZC_TB_HitTest()

				If iHit < 0 And iZC_TB_OverSearch()	; [ZC-ModernBar] the search box: the Command Palette, as Ctrl+Shift+P
					PostMessage_(WindowID(#WINDOW_Main), #WM_COMMAND, #MENU_ZCPalette & $FFFF, 0)
				EndIf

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

		If EventTimer() = #ZC_TbTimer	; [ZC-ModernStrips] the side strips checked on the same timer (also with the toolbar hidden)
			ZC_Strip_Check()
			ZC_SB_Refresh()	; [ZC-ModernStatus] and the flat status bar (Linter count, encoding, the procedure ...)
			ZC_Progress_Tick()	; [ZC-Progress] a finished progress bar goes; the Find count's one moves
		EndIf

		If EventTimer() <> #ZC_TbTimer Or IsGadget(iZCTbCanvas) = 0 Or ShowMainToolbar = 0
			ProcedureReturn
		EndIf

		ForEach ZCTb()

			If ZCTb()\iKind = #ZC_TbKindButton
				sStates + Chr(65 + (iZC_TB_State(ZCTb()\iId) & $0F))
			EndIf

		Next

		If sStates <> sZCTbStates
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

		If *MainToolbar
			ShowWindow_(*MainToolbar, #SW_HIDE)
		EndIf

		ZC_TB_Measure()
		sZCTbStates = ""	; draw at the next check for sure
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

	Procedure ZC_TB_FontChanged()	; [ZC-TbFontOwn] Linux / macOS: the normal toolbar has no text font of ours
	EndProcedure

	Procedure.i iZC_TB_MenuImage(sAction.s)	; [ZC-TbMenuIcons] Linux / macOS: the classic menu pictures
		ProcedureReturn 0
	EndProcedure

	Procedure.i iZC_TB_MenuIconFor(iMenuItem.i)	; [ZC-MenuFont4] Linux / macOS: not used
		ProcedureReturn 0
	EndProcedure

	Procedure.s sZC_TB_MenuIdAction(iMenu.i)	; [ZC-TbMenuIcons2] Linux / macOS: none
		ProcedureReturn ""
	EndProcedure

	Procedure ZC_TB_Reset()
	EndProcedure

	Procedure ZC_TB_AddButton(iId.i, iImage.i, sTip.s, sAction.s = "")	; [ZC-TbModern] + sAction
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
