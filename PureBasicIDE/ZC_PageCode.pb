; --------------------------------------------------------------------------------------------
;  [ZC-Licence] Copyright (c) 2026 Zeb (github.com/sZebuddi). Written by Zeb & Claude.
;  Part of an unofficial modified PureBasic IDE. Licensed under the GNU GPL v3 -
;  see LICENSE in the project root. Not made or supported by Fantaisie Software.
;  [ZC-Credit] Extra term (GPL v3 s.7b): keep the Zeb & Claude credit - see ZC-NOTICE.txt.
; --------------------------------------------------------------------------------------------
;  [ZC-PageCode] New file - added by Zeb & Claude, 10/12/2026
;  Last updated : 10/12/2026 UK   (version 1)
;  Code on the pages (Garbage Cleaner's preview, Find results) in the editor's colours: the IDE's own highlighter says
;  what each character is, and the page gets <c2>..</c2> (keyword), <c3>..</c3> (comment) ... with the scheme's colours.
;    ZC_PageCode_Read() a line, then sZC_PageCode_Part() for any part of it as HTML; sZC_PageCode_Css() once for the page.
;  Windows only.
; --------------------------------------------------------------------------------------------

CompilerIf #CompileWindows

	#ZC_PageCode_Longest = 1000		; a longer line is shown without colours

	Global *pgZCPageCode									; the line being coloured (UTF-8) ...
	Global giZCPageCodeBytes.i								; ... and how many bytes
	Global Dim garr_ZCPageByte.a(#ZC_PageCode_Longest * 4)	; what each byte is (1 - 16, the editor's style numbers)
	Global Dim garr_ZCPageChar.a(#ZC_PageCode_Longest)		; what each character is

	; a colour's side: dark or light
	Procedure.b bZC_PageCode_Dark(lColour.l)
		ProcedureReturn Bool(Red(lColour) + Green(lColour) + Blue(lColour) < 384)
	EndProcedure

	; the scheme's colours suit a page with the theme's background (both dark, or both light)
	Procedure.b bZC_PageCode_Suits()
		ProcedureReturn Bool(EnableColoring And bZC_PageCode_Dark(Colors(#COLOR_GlobalBackground)\DisplayValue) = bZC_PageCode_Dark(gstZCTheme\lEditorBack))
	EndProcedure

	; the page's CSS for the code ("" = colouring is off)
	Procedure.s sZC_PageCode_Css()
		Protected sCss.s, iStyle.i, iColour.i

		If EnableColoring = 0
			ProcedureReturn ""
		EndIf

		Restore ZC_PageCode_Styles

		For iStyle = 2 To 16
			Read.i iColour
			sCss + "c" + Str(iStyle) + "{color:" + sZC_Welcome_Css(Colors(iColour)\DisplayValue)

			If EnableKeywordBolding And (iStyle = 2 Or iStyle = 14)
				sCss + ";font-weight:700"
			EndIf

			sCss + "}"
		Next

		ProcedureReturn sCss + "mark *{color:inherit!important}"
	EndProcedure

	; the highlighter found a word, a string, a comment ...
	Procedure ZC_PageCode_Callback(*pStart.BYTE, iLength, *pStyle, iBold, iChanged)
		Protected iFrom.i = *pStart - *pgZCPageCode, iStyle.i = *pStyle

		If iStyle >= #STYLE_FirstIssue		; TODO and such in a comment
			iStyle = 3
		EndIf

		If iStyle < 1 Or iStyle > 16 Or iFrom < 0 Or iLength <= 0 Or iFrom + iLength > giZCPageCodeBytes
			ProcedureReturn
		EndIf

		FillMemory(@garr_ZCPageByte(iFrom), iLength, iStyle)
	EndProcedure

	; a line of code read: what each of its characters is
	Procedure ZC_PageCode_Read(sCode.s)
		Protected *pChar.Unicode, iChar.i, iByte.i, iLen.i = Len(sCode)

		FillMemory(@garr_ZCPageChar(0), #ZC_PageCode_Longest + 1, 0)

		If iLen = 0 Or iLen > #ZC_PageCode_Longest Or EnableColoring = 0
			ProcedureReturn
		EndIf

		*pgZCPageCode = UTF8(sCode)

		If *pgZCPageCode = 0
			ProcedureReturn
		EndIf

		giZCPageCodeBytes = MemorySize(*pgZCPageCode) - 1
		FillMemory(@garr_ZCPageByte(0), #ZC_PageCode_Longest * 4 + 1, 0)
		HighlightingEngine(*pgZCPageCode, giZCPageCodeBytes, 0, @ZC_PageCode_Callback(), #False, #True)	; #True: the text isn't changed (case correction)
		FreeMemory(*pgZCPageCode)	; cleanup
		*pgZCPageCode = 0

		; bytes to characters
		*pChar = @sCode

		While iChar < iLen
			garr_ZCPageChar(iChar) = garr_ZCPageByte(iByte)

			Select *pChar\u
				Case 0 To $7F			: iByte + 1
				Case $80 To $7FF		: iByte + 2
				Case $D800 To $DFFF		: iByte + 2		; half of a pair (4 bytes the two)
				Default					: iByte + 3
			EndSelect

			*pChar + 2
			iChar + 1
		Wend

	EndProcedure

	; part of the line read last, as HTML (iFrom: 0 = its first character)
	Procedure.s sZC_PageCode_Part(sCode.s, iFrom.i, iLen.i)
		Protected sOut.s, sPart.s, iEnd.i, iStart.i, iStyle.i

		If Len(sCode) > #ZC_PageCode_Longest
			ProcedureReturn sZC_Welcome_Html(Mid(sCode, iFrom + 1, iLen))
		EndIf

		iEnd = iFrom + iLen

		If iEnd > Len(sCode)
			iEnd = Len(sCode)
		EndIf

		While iFrom < iEnd
			iStart	= iFrom
			iStyle	= garr_ZCPageChar(iFrom)

			While iFrom < iEnd And garr_ZCPageChar(iFrom) = iStyle
				iFrom + 1
			Wend

			sPart = Mid(sCode, iStart + 1, iFrom - iStart)

			If iStyle > 1 And Trim(sPart) <> ""
				sOut + "<c" + Str(iStyle) + ">" + sZC_Welcome_Html(sPart) + "</c" + Str(iStyle) + ">"
			Else
				sOut + sZC_Welcome_Html(sPart)
			EndIf

		Wend

		ProcedureReturn sOut
	EndProcedure

	DataSection

		ZC_PageCode_Styles:		; the editor's styles 2 - 16 (SetUpHighlightingColors() in ScintillaHighlighting.pb)
		Data.i #COLOR_BasicKeyword, #COLOR_Comment, #COLOR_Constant, #COLOR_String, #COLOR_PureKeyword, #COLOR_ASMKeyword
		Data.i #COLOR_Operator, #COLOR_Structure, #COLOR_Number, #COLOR_Pointer, #COLOR_Separator, #COLOR_Label
		Data.i #COLOR_CustomKeyword, #COLOR_Module, #COLOR_BadBrace

	EndDataSection

CompilerEndIf