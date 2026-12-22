; --------------------------------------------------------------------------------------------
;  [ZC-Licence] Copyright (c) 2026 Zeb (github.com/sZebuddi). Written by Zeb & Claude.
;  Part of an unofficial modified PureBasic IDE. Licensed under the GNU GPL v3 -
;  see LICENSE in the project root. Not made or supported by Fantaisie Software.
;  [ZC-Credit] Extra term (GPL v3 s.7b): keep the Zeb & Claude credit - see ZC-NOTICE.txt.
; --------------------------------------------------------------------------------------------
;  [ZC-FontPick] New file - added by Zeb & Claude, 2026-12-03
;  Last updated : 03/12/2026 22:30 UK   (version 1.2 - [ZC-FontPick3] the list follows the scroll bar while it is dragged
;                 (BindGadgetEvent: the event loop only heard of it when the mouse was let go));
;                 03/12/2026 22:10 UK   (version 1.1 - [ZC-FontPick2] the list and the preview are drawn again whenever
;                 their size changes (a part was left white: the window got its final size after the first drawing));
;                 03/12/2026 21:30 UK   (version 1.0)
;
;  ZC Font Picker - our own font window, used by every font button in Preferences in place of
;  the Windows font box (FontRequester()):
;    - a search box that filters the list as you type
;    - the font list with each name drawn in its own font (a canvas; symbol fonts in the normal font)
;    - "Fixed-width fonts only" (ticked to start with for the code fonts)
;    - size, Bold, Italic
;    - the preview: for code fonts a real editor with PureBasic code in the IDE's own colours (tabs
;      included, so the alignment shows), for the other fonts a menu and list mock-up
;    - the last 6 fonts picked at the top of the list (ZC_FontPick.prefs beside the preferences)
;
;  Use:   If iZC_FontPick(sName, iSize, 0, 0, iStyle, #ZC_FP_Code)
;             sName = sZC_FontPickName() : iSize = iZC_FontPickSize() : iStyle = iZC_FontPickStyle()
;  The same arguments as FontRequester() (Flags and Color are not used), plus the preview kind.
;  Windows only - elsewhere it is FontRequester() itself.
;  Window: ZC_FontPick.xml (IncludeBinary). Used by: Preferences.pb (the 10 font buttons).
; --------------------------------------------------------------------------------------------

#ZC_Ver_FontPick$	= "1.2"		; [ZC-FontPick] in the window's title bar

Enumeration		; [ZC-FontPick] the preview kinds
	#ZC_FP_UI		; menus, lists and panels: a mock-up
	#ZC_FP_Code		; code: an editor with coloured PureBasic code
EndEnumeration

Global gsZCFPName.s, giZCFPSize.i, giZCFPStyle.i		; what was picked (read with the procedures below)

Procedure.s sZC_FontPickName()
	ProcedureReturn gsZCFPName
EndProcedure

Procedure.i iZC_FontPickSize()
	ProcedureReturn giZCFPSize
EndProcedure

Procedure.i iZC_FontPickStyle()
	ProcedureReturn giZCFPStyle
EndProcedure

CompilerIf #CompileWindows

	Structure ZC_FPFont
		sName.s
		bFixed.b
		bSymbol.b
	EndStructure

	Global Dim arr_ZCFPAll.ZC_FPFont(255)			; every font family on the PC, sorted (found once)
	Global giZCFPCount.i
	Global NewMap mp_ZCFPIndex.i()					; lower case name -> its place in arr_ZCFPAll()
	Global Dim arr_ZCFPView.i(0)					; the list as shown: places in arr_ZCFPAll(), -1 = the line under the recent fonts
	Global giZCFPViewCount.i, giZCFPSel.i, giZCFPTop.i, giZCFPRowH.i
	Global NewMap mp_ZCFPCache.i()					; the list's fonts (one per name drawn), freed when the window closes
	Global NewList gll_ZCFPRecent.s()				; the last fonts picked, newest first
	Global gsZCFPCur.s, giZCFPCurSize.i, giZCFPCurStyle.i, giZCFPMode.i, gbZCFPDark.b
	Global giZCFPCnv.i, giZCFPScroll.i, giZCFPFind.i, giZCFPFixed.i, giZCFPChosen.i, giZCFPHost.i
	Global giZCFPSci.i, giZCFPPrevCnv.i, giZCFPUIFont.i, giZCFPPrevFont.i
	Global giZCFPLastW.i, giZCFPLastH.i, giZCFPLastPW.i, giZCFPLastPH.i		; [ZC-FontPick2] the sizes last drawn at

	#ZC_FP_Recent	= 6
	#ZC_FP_Prefs$	= "ZC_FontPick.prefs"

	; -------------------------------------------------------------------------------------------
	; The font families (EnumFontFamiliesEx, once per IDE run)
	; -------------------------------------------------------------------------------------------

	Procedure.l ZC_FP_EnumProc(*lf.LOGFONT, *tm, lType.l, lParam.i)
		Protected sName.s = PeekS(@*lf\lfFaceName[0])

		If sName <> "" And Left(sName, 1) <> "@" And FindMapElement(mp_ZCFPIndex(), LCase(sName)) = 0
			mp_ZCFPIndex(LCase(sName)) = 0

			If giZCFPCount > ArraySize(arr_ZCFPAll())
				ReDim arr_ZCFPAll(giZCFPCount + 256)
			EndIf

			arr_ZCFPAll(giZCFPCount)\sName		= sName
			arr_ZCFPAll(giZCFPCount)\bFixed		= Bool((*lf\lfPitchAndFamily & 3) = #FIXED_PITCH)
			arr_ZCFPAll(giZCFPCount)\bSymbol	= Bool(*lf\lfCharSet = #SYMBOL_CHARSET)
			giZCFPCount + 1
		EndIf

		ProcedureReturn 1
	EndProcedure

	Procedure ZC_FP_FindFonts()
		Protected stLf.LOGFONT, hDC.i, iIdx.i

		If giZCFPCount > 0
			ProcedureReturn		; found already
		EndIf

		stLf\lfCharSet = #DEFAULT_CHARSET
		hDC = GetDC_(0)
		EnumFontFamiliesEx_(hDC, @stLf, @ZC_FP_EnumProc(), 0, 0)
		ReleaseDC_(0, hDC)

		If giZCFPCount > 1
			SortStructuredArray(arr_ZCFPAll(), #PB_Sort_Ascending | #PB_Sort_NoCase, OffsetOf(ZC_FPFont\sName), #PB_String, 0, giZCFPCount - 1)
		EndIf

		ClearMap(mp_ZCFPIndex())

		For iIdx = 0 To giZCFPCount - 1
			mp_ZCFPIndex(LCase(arr_ZCFPAll(iIdx)\sName)) = iIdx
		Next

	EndProcedure

	Procedure.i iZC_FP_Index(sName.s)		; -1 = not on this PC

		If FindMapElement(mp_ZCFPIndex(), LCase(sName))
			ProcedureReturn mp_ZCFPIndex()
		EndIf

		ProcedureReturn -1
	EndProcedure

	; -------------------------------------------------------------------------------------------
	; The recent fonts
	; -------------------------------------------------------------------------------------------

	Procedure ZC_FP_ReadRecent()
		Protected iIdx.i, sName.s

		ClearList(gll_ZCFPRecent())

		If OpenPreferences(sZC_SettingsPath() + #ZC_FP_Prefs$)

			For iIdx = 0 To #ZC_FP_Recent - 1
				sName = ReadPreferenceString("Recent" + Str(iIdx), "")

				If sName <> ""
					AddElement(gll_ZCFPRecent())
					gll_ZCFPRecent() = sName
				EndIf

			Next

			ClosePreferences()
		EndIf

	EndProcedure

	Procedure ZC_FP_SaveRecent(sName.s)
		Protected iIdx.i

		ForEach gll_ZCFPRecent()

			If LCase(gll_ZCFPRecent()) = LCase(sName)
				DeleteElement(gll_ZCFPRecent())
			EndIf

		Next

		ResetList(gll_ZCFPRecent())
		InsertElement(gll_ZCFPRecent())		; at the top
		gll_ZCFPRecent() = sName

		While ListSize(gll_ZCFPRecent()) > #ZC_FP_Recent
			LastElement(gll_ZCFPRecent())
			DeleteElement(gll_ZCFPRecent())
		Wend

		If CreatePreferences(sZC_SettingsPath() + #ZC_FP_Prefs$)
			ForEach gll_ZCFPRecent()
				WritePreferenceString("Recent" + Str(iIdx), gll_ZCFPRecent())
				iIdx + 1
			Next
			ClosePreferences()
		EndIf

	EndProcedure

	; -------------------------------------------------------------------------------------------
	; The list: what is shown, drawing, moving
	; -------------------------------------------------------------------------------------------

	Procedure.i iZC_FP_Rows()		; whole rows that fit in the list
		Protected iRows.i = DesktopScaledY(GadgetHeight(giZCFPCnv)) / giZCFPRowH

		If iRows < 1 : iRows = 1 : EndIf
		ProcedureReturn iRows
	EndProcedure

	Procedure ZC_FP_ClampTop()
		Protected iMax.i = giZCFPViewCount - iZC_FP_Rows()

		If iMax < 0 : iMax = 0 : EndIf
		If giZCFPTop > iMax : giZCFPTop = iMax : EndIf
		If giZCFPTop < 0 : giZCFPTop = 0 : EndIf
	EndProcedure

	Procedure ZC_FP_ShowSel()		; the selected row scrolled into view
		Protected iRows.i = iZC_FP_Rows()

		If giZCFPSel < giZCFPTop
			giZCFPTop = giZCFPSel
		ElseIf giZCFPSel >= giZCFPTop + iRows
			giZCFPTop = giZCFPSel - iRows + 1
		EndIf

		ZC_FP_ClampTop()
	EndProcedure

	; the list again, after the search text or the fixed-width tick changed
	Procedure ZC_FP_BuildView()
		Protected sFind.s = LCase(Trim(GetGadgetText(giZCFPFind))), bFixed.b = GetGadgetState(giZCFPFixed)
		Protected iIdx.i, iRecent.i

		ReDim arr_ZCFPView(giZCFPCount + #ZC_FP_Recent + 1)
		giZCFPViewCount = 0

		If sFind = ""		; the recent fonts at the top (not while searching)

			ForEach gll_ZCFPRecent()
				iIdx = iZC_FP_Index(gll_ZCFPRecent())

				If iIdx >= 0 And (bFixed = #False Or arr_ZCFPAll(iIdx)\bFixed)
					arr_ZCFPView(giZCFPViewCount) = iIdx
					giZCFPViewCount + 1
					iRecent + 1
				EndIf

			Next

			If iRecent
				arr_ZCFPView(giZCFPViewCount) = -1		; the line under them
				giZCFPViewCount + 1
			EndIf

		EndIf

		For iIdx = 0 To giZCFPCount - 1

			If (bFixed = #False Or arr_ZCFPAll(iIdx)\bFixed) And (sFind = "" Or FindString(LCase(arr_ZCFPAll(iIdx)\sName), sFind))
				arr_ZCFPView(giZCFPViewCount) = iIdx
				giZCFPViewCount + 1
			EndIf

		Next

		; keep the chosen font selected; if it isn't in the list now, the first one is chosen
		giZCFPSel = -1

		For iIdx = 0 To giZCFPViewCount - 1

			If arr_ZCFPView(iIdx) >= 0 And LCase(arr_ZCFPAll(arr_ZCFPView(iIdx))\sName) = LCase(gsZCFPCur)
				giZCFPSel = iIdx
				Break
			EndIf

		Next

		If giZCFPSel < 0

			For iIdx = 0 To giZCFPViewCount - 1

				If arr_ZCFPView(iIdx) >= 0
					giZCFPSel	= iIdx
					gsZCFPCur	= arr_ZCFPAll(arr_ZCFPView(iIdx))\sName
					Break
				EndIf

			Next

		EndIf

		ZC_FP_ShowSel()
	EndProcedure

	Procedure.i iZC_FP_ListFont(iIdx.i)		; the font a name is drawn in (made when first needed)
		Protected sKey.s = LCase(arr_ZCFPAll(iIdx)\sName), iFont.i

		If arr_ZCFPAll(iIdx)\bSymbol		; pictures, not letters: the name in the normal font
			ProcedureReturn giZCFPUIFont
		EndIf

		If FindMapElement(mp_ZCFPCache(), sKey)
			ProcedureReturn mp_ZCFPCache()
		EndIf

		iFont = LoadFont(#PB_Any, arr_ZCFPAll(iIdx)\sName, 12)

		If iFont = 0
			ProcedureReturn giZCFPUIFont
		EndIf

		mp_ZCFPCache(sKey) = iFont
		ProcedureReturn iFont
	EndProcedure

	Procedure ZC_FP_DrawList()
		Protected iW.i, iH.i, iRow.i, iView.i, iIdx.i, iY.i, iFont.i, iTextH.i, iMax.i, iRows.i
		Protected iBack.i, iFront.i, iSelBack.i, iDim.i, sTag.s = "fixed"

		If gbZCFPDark
			iBack		= RGB(43, 43, 43)
			iFront		= RGB(230, 230, 230)
			iSelBack	= RGB(38, 79, 120)
			iDim		= RGB(140, 140, 140)
		Else
			iBack		= RGB(255, 255, 255)
			iFront		= RGB(0, 0, 0)
			iSelBack	= RGB(204, 232, 255)
			iDim		= RGB(128, 128, 128)
		EndIf

		iRows = iZC_FP_Rows()

		If StartDrawing(CanvasOutput(giZCFPCnv))
			iW = OutputWidth()
			iH = OutputHeight()
			Box(0, 0, iW, iH, iBack)
			DrawingMode(#PB_2DDrawing_Transparent)

			For iRow = 0 To iRows		; (the last one may be cut off)
				iView = giZCFPTop + iRow

				If iView >= giZCFPViewCount
					Break
				EndIf

				iY		= iRow * giZCFPRowH
				iIdx	= arr_ZCFPView(iView)

				If iIdx < 0		; the line under the recent fonts
					Box(DesktopScaledX(8), iY + giZCFPRowH / 2, iW - DesktopScaledX(16), 1, iDim)
					Continue
				EndIf

				If iView = giZCFPSel
					Box(0, iY, iW, giZCFPRowH, iSelBack)
				EndIf

				If arr_ZCFPAll(iIdx)\bFixed		; a little "fixed" at the right
					DrawingFont(FontID(giZCFPUIFont))
					DrawText(iW - TextWidth(sTag) - DesktopScaledX(6), iY + (giZCFPRowH - TextHeight(sTag)) / 2, sTag, iDim)
				EndIf

				iFont = iZC_FP_ListFont(iIdx)
				DrawingFont(FontID(iFont))
				iTextH = TextHeight("Ag")
				DrawText(DesktopScaledX(8), iY + (giZCFPRowH - iTextH) / 2, arr_ZCFPAll(iIdx)\sName, iFront)
			Next

			StopDrawing()
		EndIf

		iMax = giZCFPViewCount - 1
		If iMax < 0 : iMax = 0 : EndIf
		SetGadgetAttribute(giZCFPScroll, #PB_ScrollBar_Maximum,		iMax)
		SetGadgetAttribute(giZCFPScroll, #PB_ScrollBar_PageLength,	iRows)
		SetGadgetState(giZCFPScroll, giZCFPTop)
	EndProcedure

	; -------------------------------------------------------------------------------------------
	; The preview
	; -------------------------------------------------------------------------------------------

	Procedure.s sZC_FP_Sample()		; the code shown in the editor (tabs for the alignment)
		Protected sT.s = #TAB$, sN.s = #LF$, sText.s

		sText = "; ZC Font Picker - how your code will look" + sN
		sText + "EnableExplicit" + sN + sN
		sText + "#ZC_MaxItems" + sT + "= 100" + sN
		sText + "#ZC_Title$" + sT + sT + "= " + #DQUOTE$ + "Font test" + #DQUOTE$ + sN + sN
		sText + "Structure ZCItem" + sN
		sText + sT + "sName.s" + sN
		sText + sT + "iSize.i" + sN
		sText + "EndStructure" + sN + sN
		sText + "Global NewList gll_Items.ZCItem()" + sN + sN
		sText + "Procedure.i iZC_CountBig(iMin.i)" + sN
		sText + sT + "Protected iCount.i" + sN + sN
		sText + sT + "ForEach gll_Items()" + sN + sN
		sText + sT + sT + "If gll_Items()\iSize >= iMin" + sT + sT + "; big enough" + sN
		sText + sT + sT + sT + "iCount + 1" + sN
		sText + sT + sT + "EndIf" + sN + sN
		sText + sT + "Next" + sN + sN
		sText + sT + "ProcedureReturn iCount" + sN
		sText + "EndProcedure" + sN + sN
		sText + "Debug " + #DQUOTE$ + "Big items: " + #DQUOTE$ + " + Str(iZC_CountBig(10))" + sT + "; 0O Il1 {} [] <>" + sN
		ProcedureReturn sText
	EndProcedure

	; the style of each character of the sample: 0 text, 1 keyword, 2 comment, 3 constant, 4 string,
	; 5 PureBasic function, 6 number, 7 operator, 8 separator, 9 structure
	Procedure ZC_FP_StyleText(sText.s, Array aStyle.a(1))
		Protected iLen.i = Len(sText), iPos.i = 1, iEnd.i, iStyle.i, sChar.s, sWord.s, iIdx.i
		Protected sKeys.s		= "|enableexplicit|structure|endstructure|global|newlist|procedure|protected|foreach|if|endif|next|procedurereturn|endprocedure|debug|"
		Protected sIdChars.s	= "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789_$"

		ReDim aStyle(iLen)

		While iPos <= iLen
			sChar	= Mid(sText, iPos, 1)
			iEnd	= iPos

			If sChar = ";"
				iStyle = 2

				While iEnd < iLen And Mid(sText, iEnd + 1, 1) <> #LF$
					iEnd + 1
				Wend

			ElseIf sChar = #DQUOTE$
				iStyle	= 4
				iEnd	= FindString(sText, #DQUOTE$, iPos + 1)
				If iEnd = 0 : iEnd = iLen : EndIf
			ElseIf sChar = "#"
				iStyle = 3

				While iEnd < iLen And FindString(sIdChars, Mid(sText, iEnd + 1, 1))
					iEnd + 1
				Wend

			ElseIf FindString("0123456789", sChar)
				iStyle = 6

				While iEnd < iLen And FindString("0123456789", Mid(sText, iEnd + 1, 1))
					iEnd + 1
				Wend

			ElseIf FindString(sIdChars, sChar)

				While iEnd < iLen And FindString(sIdChars, Mid(sText, iEnd + 1, 1))
					iEnd + 1
				Wend

				sWord	= LCase(Mid(sText, iPos, iEnd - iPos + 1))
				iStyle	= 0

				If FindString(sKeys, "|" + sWord + "|")
					iStyle = 1
				ElseIf sWord = "str"
					iStyle = 5
				ElseIf sWord = "zcitem"
					iStyle = 9
				EndIf

			ElseIf FindString("=+-*/<>\.", sChar)
				iStyle = 7
			ElseIf FindString("(),", sChar)
				iStyle = 8
			Else
				iStyle = 0
			EndIf

			For iIdx = iPos To iEnd
				aStyle(iIdx - 1) = iStyle
			Next

			iPos = iEnd + 1
		Wend

	EndProcedure

	Procedure ZC_FP_SciSend(iMsg.i, iParam.i = 0, lParam.i = 0)
		ScintillaSendMessage(giZCFPSci, iMsg, iParam, lParam)
	EndProcedure

	Procedure ZC_FP_StyleSci()		; the editor in the chosen font and the IDE's colours
		Protected *pText, iWidth.i

		*pText = UTF8(gsZCFPCur)
		ZC_FP_SciSend(#SCI_STYLESETFONT,	#STYLE_DEFAULT,	*pText)
		FreeMemory(*pText)
		ZC_FP_SciSend(#SCI_STYLESETSIZE,	#STYLE_DEFAULT,	giZCFPCurSize)
		ZC_FP_SciSend(#SCI_STYLESETBOLD,	#STYLE_DEFAULT,	Bool(giZCFPCurStyle & #PB_Font_Bold))
		ZC_FP_SciSend(#SCI_STYLESETITALIC,	#STYLE_DEFAULT,	Bool(giZCFPCurStyle & #PB_Font_Italic))
		ZC_FP_SciSend(#SCI_STYLESETBACK,	#STYLE_DEFAULT,	Colors(#COLOR_GlobalBackground)\DisplayValue)
		ZC_FP_SciSend(#SCI_STYLESETFORE,	#STYLE_DEFAULT,	Colors(#COLOR_NormalText)\DisplayValue)
		ZC_FP_SciSend(#SCI_STYLECLEARALL)

		ZC_FP_SciSend(#SCI_STYLESETFORE,	0,	Colors(#COLOR_NormalText)\DisplayValue)
		ZC_FP_SciSend(#SCI_STYLESETFORE,	1,	Colors(#COLOR_BasicKeyword)\DisplayValue)
		ZC_FP_SciSend(#SCI_STYLESETFORE,	2,	Colors(#COLOR_Comment)\DisplayValue)
		ZC_FP_SciSend(#SCI_STYLESETFORE,	3,	Colors(#COLOR_Constant)\DisplayValue)
		ZC_FP_SciSend(#SCI_STYLESETFORE,	4,	Colors(#COLOR_String)\DisplayValue)
		ZC_FP_SciSend(#SCI_STYLESETFORE,	5,	Colors(#COLOR_PureKeyword)\DisplayValue)
		ZC_FP_SciSend(#SCI_STYLESETFORE,	6,	Colors(#COLOR_Number)\DisplayValue)
		ZC_FP_SciSend(#SCI_STYLESETFORE,	7,	Colors(#COLOR_Operator)\DisplayValue)
		ZC_FP_SciSend(#SCI_STYLESETFORE,	8,	Colors(#COLOR_Separator)\DisplayValue)
		ZC_FP_SciSend(#SCI_STYLESETFORE,	9,	Colors(#COLOR_Structure)\DisplayValue)

		If EnableKeywordBolding		; as the IDE shows them
			ZC_FP_SciSend(#SCI_STYLESETBOLD, 1, #True)
		EndIf

		ZC_FP_SciSend(#SCI_STYLESETBACK,	#STYLE_LINENUMBER,	Colors(#COLOR_LineNumberBack)\DisplayValue)
		ZC_FP_SciSend(#SCI_STYLESETFORE,	#STYLE_LINENUMBER,	Colors(#COLOR_LineNumber)\DisplayValue)
		ZC_FP_SciSend(#SCI_SETCARETLINEVISIBLE,	#True)
		ZC_FP_SciSend(#SCI_SETCARETLINEBACK,	Colors(#COLOR_CurrentLine)\DisplayValue)
		ZC_FP_SciSend(#SCI_SETCARETFORE,		Colors(#COLOR_Cursor)\DisplayValue)
		ZC_FP_SciSend(#SCI_SETSELBACK,			#True,	Colors(#COLOR_Selection)\DisplayValue)
		ZC_FP_SciSend(#SCI_SETTABWIDTH,			TabLength)

		*pText = UTF8("_999")
		iWidth = ScintillaSendMessage(giZCFPSci, #SCI_TEXTWIDTH, #STYLE_LINENUMBER, *pText)
		FreeMemory(*pText)
		ZC_FP_SciSend(#SCI_SETMARGINTYPEN,	0,	#SC_MARGIN_NUMBER)
		ZC_FP_SciSend(#SCI_SETMARGINWIDTHN,	0,	iWidth)
		ZC_FP_SciSend(#SCI_SETMARGINWIDTHN,	1,	DesktopScaledX(4))
		ZC_FP_SciSend(#SCI_SETMARGINWIDTHN,	2,	0)
	EndProcedure

	Procedure ZC_FP_MakeSci()		; the editor, with the sample coloured once
		Protected sText.s = sZC_FP_Sample(), *pText
		Protected Dim aStyle.a(0)

		giZCFPSci = ScintillaGadget(#PB_Any, 0, 0, GadgetWidth(giZCFPHost), GadgetHeight(giZCFPHost), 0)

		If giZCFPSci
			ZC_FP_StyleSci()
			*pText = UTF8(sText)
			ZC_FP_SciSend(#SCI_SETTEXT, 0, *pText)
			FreeMemory(*pText)
			ZC_FP_StyleText(sText, aStyle())
			ZC_FP_SciSend(#SCI_STARTSTYLING,	0,			0)
			ZC_FP_SciSend(#SCI_SETSTYLINGEX,	Len(sText),	@aStyle(0))
			ZC_FP_SciSend(#SCI_EMPTYUNDOBUFFER)
		EndIf

		FreeArray(aStyle())
	EndProcedure

	Procedure ZC_FP_DrawUI()		; the menu and list mock-up
		Protected iW.i, iH.i, iY.i, iX.i, iLineH.i, iMenuW.i, iIdx.i, sLeft.s, sRight.s, iPad.i = DesktopScaledX(10)
		Protected iBack.i, iFront.i, iBar.i, iMenuBack.i, iHot.i, iDim.i

		If gbZCFPDark
			iBack		= RGB(32, 32, 32)
			iFront		= RGB(230, 230, 230)
			iBar		= RGB(43, 43, 43)
			iMenuBack	= RGB(43, 43, 43)
			iHot		= RGB(64, 64, 64)
			iDim		= RGB(150, 150, 150)
		Else
			iBack		= RGB(240, 240, 240)
			iFront		= RGB(0, 0, 0)
			iBar		= RGB(255, 255, 255)
			iMenuBack	= RGB(249, 249, 249)
			iHot		= RGB(204, 232, 255)
			iDim		= RGB(110, 110, 110)
		EndIf

		If StartDrawing(CanvasOutput(giZCFPPrevCnv))
			iW = OutputWidth()
			iH = OutputHeight()
			Box(0, 0, iW, iH, iBack)
			DrawingMode(#PB_2DDrawing_Transparent)
			DrawingFont(FontID(giZCFPPrevFont))
			iLineH = TextHeight("Ag") + DesktopScaledY(8)

			Box(0, 0, iW, iLineH, iBar)		; the menu bar
			DrawText(iPad, DesktopScaledY(4), "File      Edit      Project      Compiler      Tools      Help", iFront)

			iMenuW = TextWidth("Show All Characters") + TextWidth("Ctrl+Shift+F") + iPad * 5		; a drop-down menu
			iY = iLineH
			Box(iPad, iY, iMenuW, iLineH * 6 + DesktopScaledY(8), iMenuBack)
			DrawingMode(#PB_2DDrawing_Outlined)
			Box(iPad, iY, iMenuW, iLineH * 6 + DesktopScaledY(8), iDim)
			DrawingMode(#PB_2DDrawing_Transparent)
			iY + DesktopScaledY(4)

			For iIdx = 1 To 6
				sLeft	= StringField("Undo|Copy|Paste|Show All Characters|Find in Files...|Replace in Files...", iIdx, "|")
				sRight	= StringField("Ctrl+Z|Ctrl+C|Ctrl+V|Ctrl+Alt+W|Ctrl+Shift+F|Ctrl+Shift+H", iIdx, "|")

				If iIdx = 4
					Box(iPad + 2, iY, iMenuW - 4, iLineH, iHot)
				EndIf

				DrawText(iPad * 2, iY + DesktopScaledY(4), sLeft, iFront)
				DrawText(iPad + iMenuW - iPad - TextWidth(sRight), iY + DesktopScaledY(4), sRight, iDim)
				iY + iLineH
			Next

			iY + iLineH		; a list, as in the panels
			iX = iPad

			For iIdx = 1 To 3
				DrawText(iX, iY, StringField("gbToolError.b|gsCompilerPath.s|giCount.i", iIdx, "|"), iFront)
				DrawText(iX + iMenuW, iY, StringField("Byte|String|Integer", iIdx, "|"), iDim)
				iY + iLineH
			Next

			iY + iLineH / 2
			DrawText(iX, iY, "The quick brown fox jumps over the lazy dog", iFront)
			iY + iLineH
			DrawText(iX, iY, "0123456789   O0 Il1 {} [] <> @ & %", iFront)
			StopDrawing()
		EndIf

	EndProcedure

	Procedure ZC_FP_Preview()		; the preview and the "chosen" text after any change
		Protected sStyle.s

		If giZCFPCurStyle & #PB_Font_Bold		: sStyle + ", bold"		: EndIf
		If giZCFPCurStyle & #PB_Font_Italic		: sStyle + ", italic"	: EndIf
		SetGadgetText(giZCFPChosen, gsZCFPCur + ", " + Str(giZCFPCurSize) + " pt" + sStyle)

		If giZCFPMode = #ZC_FP_Code

			If giZCFPSci
				ZC_FP_StyleSci()
			EndIf

		Else

			If giZCFPPrevFont And IsFont(giZCFPPrevFont)
				FreeFont(giZCFPPrevFont)
			EndIf

			giZCFPPrevFont = LoadFont(#PB_Any, gsZCFPCur, giZCFPCurSize, giZCFPCurStyle)

			If giZCFPPrevFont = 0
				giZCFPPrevFont = LoadFont(#PB_Any, "Segoe UI", giZCFPCurSize, giZCFPCurStyle)
			EndIf

			ZC_FP_DrawUI()
		EndIf

	EndProcedure

	Procedure ZC_FP_Layout()		; after the window's size changed
		Protected iW.i = GadgetWidth(giZCFPHost), iH.i = GadgetHeight(giZCFPHost)

		If giZCFPSci
			ResizeGadget(giZCFPSci, 0, 0, iW, iH)
		EndIf

		If giZCFPPrevCnv
			ResizeGadget(giZCFPPrevCnv, 0, 0, iW, iH)
			ZC_FP_DrawUI()
		EndIf

		ZC_FP_ClampTop()
		ZC_FP_DrawList()
	EndProcedure

	; [ZC-FontPick2] added - the list or the preview a new size (the dialog sets the final sizes after the first
	; drawing, and on its own when the window is resized): laid out and drawn again
	Procedure ZC_FP_CheckSize()

		If GadgetWidth(giZCFPCnv) <> giZCFPLastW Or GadgetHeight(giZCFPCnv) <> giZCFPLastH Or GadgetWidth(giZCFPHost) <> giZCFPLastPW Or GadgetHeight(giZCFPHost) <> giZCFPLastPH
			giZCFPLastW		= GadgetWidth(giZCFPCnv)
			giZCFPLastH		= GadgetHeight(giZCFPCnv)
			giZCFPLastPW	= GadgetWidth(giZCFPHost)
			giZCFPLastPH	= GadgetHeight(giZCFPHost)
			ZC_FP_Layout()
		EndIf

	EndProcedure

	; [ZC-FontPick3] added - the scroll bar moved, also while it is being dragged
	Procedure ZC_FP_ScrollEvent()
		giZCFPTop = GetGadgetState(giZCFPScroll)
		ZC_FP_ClampTop()
		ZC_FP_DrawList()
	EndProcedure

	Procedure ZC_FP_Move(iDelta.i)		; Up / Down / Page Up / Page Down / a click
		Protected iView.i = giZCFPSel + iDelta, iStep.i = 1

		If giZCFPViewCount = 0
			ProcedureReturn
		EndIf

		If iDelta < 0 : iStep = -1 : EndIf
		If iView < 0 : iView = 0 : EndIf
		If iView > giZCFPViewCount - 1 : iView = giZCFPViewCount - 1 : EndIf

		If arr_ZCFPView(iView) < 0		; the line: one more
			iView + iStep
			If iView < 0 Or iView > giZCFPViewCount - 1 : iView - iStep * 2 : EndIf
		EndIf

		If iView < 0 Or iView > giZCFPViewCount - 1 Or arr_ZCFPView(iView) < 0
			ProcedureReturn
		EndIf

		giZCFPSel	= iView
		gsZCFPCur	= arr_ZCFPAll(arr_ZCFPView(iView))\sName
		ZC_FP_ShowSel()
		ZC_FP_DrawList()
		ZC_FP_Preview()
	EndProcedure

	; -------------------------------------------------------------------------------------------
	; The window
	; -------------------------------------------------------------------------------------------

	Procedure.i iZC_FontPick(sName.s, iSize.i, iFlags.i = 0, iColor.i = 0, iStyle.i = 0, iMode.i = #ZC_FP_UI)
		Protected iXml.i, iDlg.i, iWin.i, iParent.i, iEvent.i, iGadget.i, iType.i, bDone.b, bOk.b, iIdx.i, iX.i, iY.i
		Protected iCmbSize.i, iChkBold.i, iChkItalic.i, iBtnOk.i, iBtnCancel.i, iRow.i, sSize.s

		ZC_FP_FindFonts()
		ZC_FP_ReadRecent()

		If sName = ""
			sName = StringField("Segoe UI|Consolas", iMode + 1, "|")
		EndIf

		If iSize <= 0
			iSize = 10
		EndIf

		gsZCFPCur		= sName
		giZCFPCurSize	= iSize
		giZCFPCurStyle	= iStyle & (#PB_Font_Bold | #PB_Font_Italic)
		giZCFPMode		= iMode
		giZCFPSci		= 0
		giZCFPPrevCnv	= 0
		giZCFPPrevFont	= 0
		giZCFPTop		= 0
		giZCFPRowH		= DesktopScaledY(28)
		giZCFPLastW		= 0		; [ZC-FontPick2]
		giZCFPLastH		= 0
		giZCFPLastPW	= 0
		giZCFPLastPH	= 0

		iParent = #WINDOW_Main
		If IsWindow(#WINDOW_Preferences) : iParent = #WINDOW_Preferences : EndIf

		iXml = iZC_DlgLang_CatchXML(#PB_Any, ?ZCFontPickXmlStart, ?ZCFontPickXmlEnd - ?ZCFontPickXmlStart)

		If iXml = 0 Or XMLStatus(iXml) <> #PB_XML_Success
			If iXml : FreeXML(iXml) : EndIf
			ProcedureReturn FontRequester(sName, iSize, iFlags, iColor, iStyle)		; (never expected) the Windows box after all
		EndIf

		iDlg = CreateDialog(#PB_Any)

		If iDlg = 0 Or OpenXMLDialog(iDlg, iXml, "fontpick", #PB_Ignore, #PB_Ignore, #PB_Ignore, #PB_Ignore, WindowID(iParent)) = 0
			If iDlg : FreeDialog(iDlg) : EndIf
			FreeXML(iXml)
			ProcedureReturn FontRequester(sName, iSize, iFlags, iColor, iStyle)
		EndIf

		iWin			= DialogWindow(iDlg)
		SetWindowTitle(iWin, "ZC " + GetWindowTitle(iWin) + " v" + #ZC_Ver_FontPick$)
		giZCFPCnv		= DialogGadget(iDlg, "CnvList")
		giZCFPScroll	= DialogGadget(iDlg, "ScrList")
		giZCFPFind		= DialogGadget(iDlg, "StrFind")
		giZCFPFixed		= DialogGadget(iDlg, "ChkFixed")
		giZCFPChosen	= DialogGadget(iDlg, "TxtChosen")
		giZCFPHost		= DialogGadget(iDlg, "CntPreview")
		iCmbSize		= DialogGadget(iDlg, "CmbSize")
		iChkBold		= DialogGadget(iDlg, "ChkBold")
		iChkItalic		= DialogGadget(iDlg, "ChkItalic")
		iBtnOk			= DialogGadget(iDlg, "BtnOk")
		iBtnCancel		= DialogGadget(iDlg, "BtnCancel")
		gbZCFPDark		= DarkMode::IsDark(iWin)
		giZCFPUIFont	= LoadFont(#PB_Any, "Segoe UI", 9)

		iX = WindowX(iParent) + (WindowWidth(iParent)  - WindowWidth(iWin))  / 2		; centred on the window it was opened from
		iY = WindowY(iParent) + (WindowHeight(iParent) - WindowHeight(iWin)) / 2
		ResizeWindow(iWin, iX, iY, #PB_Ignore, #PB_Ignore)

		For iIdx = 1 To 19
			AddGadgetItem(iCmbSize, -1, StringField("6,7,8,9,10,11,12,13,14,16,18,20,22,24,28,32,36,48,72", iIdx, ","))
		Next

		SetGadgetText(iCmbSize, Str(giZCFPCurSize))
		SetGadgetState(iChkBold,	Bool(giZCFPCurStyle & #PB_Font_Bold))
		SetGadgetState(iChkItalic,	Bool(giZCFPCurStyle & #PB_Font_Italic))

		iIdx = iZC_FP_Index(gsZCFPCur)		; fixed-width only: for code fonts, when the font now is one

		If iIdx >= 0
			gsZCFPCur = arr_ZCFPAll(iIdx)\sName		; (its own spelling)
			SetGadgetState(giZCFPFixed, Bool(iMode = #ZC_FP_Code And arr_ZCFPAll(iIdx)\bFixed))
		Else
			SetGadgetState(giZCFPFixed, #False)
		EndIf

		OpenGadgetList(giZCFPHost)		; the preview

		If iMode = #ZC_FP_Code
			ZC_FP_MakeSci()
		Else
			giZCFPPrevCnv = CanvasGadget(#PB_Any, 0, 0, GadgetWidth(giZCFPHost), GadgetHeight(giZCFPHost))
		EndIf

		CloseGadgetList()

		ZC_FP_BuildView()
		giZCFPTop = giZCFPSel - iZC_FP_Rows() / 2		; the chosen font in the middle
		ZC_FP_ClampTop()
		ZC_FP_DrawList()
		ZC_FP_Preview()
		SetActiveGadget(giZCFPFind)

		AddKeyboardShortcut(iWin, #PB_Shortcut_Escape,	1)
		AddKeyboardShortcut(iWin, #PB_Shortcut_Return,	2)
		AddKeyboardShortcut(iWin, #PB_Shortcut_Up,		3)
		AddKeyboardShortcut(iWin, #PB_Shortcut_Down,	4)
		AddKeyboardShortcut(iWin, #PB_Shortcut_PageUp,	5)
		AddKeyboardShortcut(iWin, #PB_Shortcut_PageDown,	6)
		DisableWindow(iParent, #True)
		AddWindowTimer(iWin, 1, 150)		; [ZC-FontPick2] the sizes checked
		BindGadgetEvent(giZCFPScroll, @ZC_FP_ScrollEvent())		; [ZC-FontPick3] live while dragging

		Repeat
			iEvent = WaitWindowEvent()

			If EventWindow() <> iWin
				DispatchEvent(iEvent)		; the rest of the IDE carries on as normal
				Continue
			EndIf

			Select iEvent

				Case #PB_Event_CloseWindow
					bDone = #True

				Case #PB_Event_SizeWindow, #PB_Event_Timer		; [ZC-FontPick2] (was ZC_FP_Layout() on a size event only)
					ZC_FP_CheckSize()

				Case #PB_Event_Menu

					Select EventMenu()
						Case 1 : bDone = #True
						Case 2 : bOk = #True : bDone = #True
						Case 3 : ZC_FP_Move(-1)
						Case 4 : ZC_FP_Move(1)
						Case 5 : ZC_FP_Move(-iZC_FP_Rows())
						Case 6 : ZC_FP_Move(iZC_FP_Rows())
					EndSelect

				Case #PB_Event_Gadget
					iGadget	= EventGadget()
					iType	= EventType()

					Select iGadget

						Case giZCFPFind, giZCFPFixed

							If iGadget = giZCFPFixed Or iType = #PB_EventType_Change
								ZC_FP_BuildView()
								ZC_FP_DrawList()
								ZC_FP_Preview()
							EndIf

						Case giZCFPCnv

							Select iType
								Case #PB_EventType_LeftButtonDown
									iRow = GetGadgetAttribute(giZCFPCnv, #PB_Canvas_MouseY) / giZCFPRowH

									If giZCFPTop + iRow < giZCFPViewCount And arr_ZCFPView(giZCFPTop + iRow) >= 0
										ZC_FP_Move(giZCFPTop + iRow - giZCFPSel)
									EndIf

								Case #PB_EventType_LeftDoubleClick
									bOk		= #True
									bDone	= #True
								Case #PB_EventType_MouseWheel
									giZCFPTop - GetGadgetAttribute(giZCFPCnv, #PB_Canvas_WheelDelta) * 3
									ZC_FP_ClampTop()
									ZC_FP_DrawList()
							EndSelect

						; [ZC-FontPick3] giZCFPScroll: ZC_FP_ScrollEvent() (bound), was handled here

						Case iCmbSize
							iIdx = Val(GetGadgetText(iCmbSize))

							If iIdx >= 4 And iIdx <= 96 And iIdx <> giZCFPCurSize
								giZCFPCurSize = iIdx
								ZC_FP_Preview()
							EndIf

						Case iChkBold, iChkItalic
							giZCFPCurStyle = 0
							If GetGadgetState(iChkBold)		: giZCFPCurStyle | #PB_Font_Bold	: EndIf
							If GetGadgetState(iChkItalic)	: giZCFPCurStyle | #PB_Font_Italic	: EndIf
							ZC_FP_Preview()

						Case iBtnOk
							bOk		= #True
							bDone	= #True

						Case iBtnCancel
							bDone = #True

					EndSelect

			EndSelect

		Until bDone

		If bOk
			iIdx = Val(GetGadgetText(iCmbSize))		; a size typed and Enter pressed straight away
			If iIdx >= 4 And iIdx <= 96 : giZCFPCurSize = iIdx : EndIf

			gsZCFPName	= gsZCFPCur
			giZCFPSize	= giZCFPCurSize
			giZCFPStyle	= giZCFPCurStyle
			ZC_FP_SaveRecent(gsZCFPCur)
		EndIf

		RemoveWindowTimer(iWin, 1)		; [ZC-FontPick2]
		UnbindGadgetEvent(giZCFPScroll, @ZC_FP_ScrollEvent())		; [ZC-FontPick3]
		DisableWindow(iParent, #False)
		FreeDialog(iDlg)
		FreeXML(iXml)

		ForEach mp_ZCFPCache()		; the list's fonts
			If IsFont(mp_ZCFPCache()) : FreeFont(mp_ZCFPCache()) : EndIf
		Next

		ClearMap(mp_ZCFPCache())
		If giZCFPUIFont And IsFont(giZCFPUIFont)		: FreeFont(giZCFPUIFont)	: EndIf
		If giZCFPPrevFont And IsFont(giZCFPPrevFont)	: FreeFont(giZCFPPrevFont)	: EndIf
		giZCFPUIFont	= 0
		giZCFPPrevFont	= 0
		giZCFPSci		= 0
		giZCFPPrevCnv	= 0
		SetActiveWindow(iParent)

		ProcedureReturn bOk
	EndProcedure

	DataSection
		ZCFontPickXmlStart:
		IncludeBinary "ZC_FontPick.xml"
		ZCFontPickXmlEnd:
	EndDataSection

CompilerElse

	; not Windows: the system's own font box
	Procedure.i iZC_FontPick(sName.s, iSize.i, iFlags.i = 0, iColor.i = 0, iStyle.i = 0, iMode.i = #ZC_FP_UI)
		Protected iResult.i = FontRequester(sName, iSize, iFlags, iColor, iStyle)

		If iResult And SelectedFontName() <> ""
			gsZCFPName	= SelectedFontName()
			giZCFPSize	= SelectedFontSize()
			giZCFPStyle	= SelectedFontStyle()
		Else
			iResult = 0
		EndIf

		ProcedureReturn iResult
	EndProcedure

CompilerEndIf
