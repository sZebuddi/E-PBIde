; --------------------------------------------------------------------------------------------
;  [ZC-Licence] Copyright (c) 2026 Zeb (github.com/sZebuddi). Written by Zeb & Claude.
;  Part of an unofficial modified PureBasic IDE. Licensed under the GNU GPL v3 -
;  see LICENSE in the project root. Not made or supported by Fantaisie Software.
;  [ZC-Credit] Extra term (GPL v3 s.7b): keep the Zeb & Claude credit - see ZC-NOTICE.txt.
; --------------------------------------------------------------------------------------------
;  [ZC-DlgLang] New file - added by Zeb & Claude, 2026-11-25
;  Last updated : 26/11/2026 07:46 UK   (version 3 [ZC-Lang4] sZC_TrF() takes up to 5 parts);  25/11/2026 11:35 UK   (version 2 [ZC-Lang3] sZC_Tr() / sZC_TrF() - texts in the code too);  25/11/2026 09:13 UK   (version 1)
;
;  Our dialog windows in the IDE's language. The XML files stay in English (so DialogDesign0R and n++ still
;  open them); just before a window is made, iZC_DlgLang_CatchXML() swaps each text="..." for its translation.
;  The translations are in the language file the IDE uses (Catalogs\<Language>\Editor.catalog), in a group of
;  their own, one per line:
;
;      [ZC_Dialogs]
;      English text => translated text
;
;  A text with no line there stays English, so a missing translation never breaks a window. The group is read
;  once, the first time a window opens, and again only when the language is changed in Preferences.
; --------------------------------------------------------------------------------------------

#ZC_DlgLang_Group$	= "[zc_dialogs]"	; the group's header line, in small letters
#ZC_DlgLang_Sep$	= " => "			; English => translation

Global NewMap gsZCDlgLang.s()		; English text -> translated text
Global gsZCDlgLangFile.s			; the language file gsZCDlgLang() was read from ("" = English)
Global gbZCDlgLangRead.b			; #True once gsZCDlgLang() has been filled for gsZCDlgLangFile

; The XML characters back to plain text (the catalog keys are plain text).
Procedure.s sZC_DlgLang_Unescape(sText.s)
	If FindString(sText, "&") = 0
		ProcedureReturn sText
	EndIf

	sText = ReplaceString(sText, "&lt;",		"<")
	sText = ReplaceString(sText, "&gt;",		">")
	sText = ReplaceString(sText, "&quot;",	#DQUOTE$)
	sText = ReplaceString(sText, "&apos;",	"'")
	sText = ReplaceString(sText, "&amp;",		"&")		; last, so "&amp;lt;" stays "&lt;"
	ProcedureReturn sText
EndProcedure

; Plain text made safe to put between the quotes of an XML attribute.
Procedure.s sZC_DlgLang_Escape(sText.s)
	sText = ReplaceString(sText, "&",			"&amp;")	; first, so the ones added below are not doubled
	sText = ReplaceString(sText, "<",			"&lt;")
	sText = ReplaceString(sText, ">",			"&gt;")
	sText = ReplaceString(sText, #DQUOTE$,	"&quot;")
	ProcedureReturn sText
EndProcedure

; Fills gsZCDlgLang() from the [ZC_Dialogs] group of the language file in use (nothing for English).
; Does nothing when it is already filled for that file.
Procedure ZC_DlgLang_Read()
	Protected sFile.s, iFile.i, iFormat.i, sLine.s, bInGroup.b, iSep.i, sKey.s, sValue.s

	If UCase(CurrentLanguage$) <> "ENGLISH"
		sFile = LanguageFile$
	EndIf

	If gbZCDlgLangRead And sFile = gsZCDlgLangFile
		ProcedureReturn
	EndIf

	ClearMap(gsZCDlgLang())
	gsZCDlgLangFile	= sFile
	gbZCDlgLangRead	= #True

	If sFile = ""
		ProcedureReturn
	EndIf

	iFile = ReadFile(#PB_Any, sFile, #PB_File_SharedRead)

	If iFile
		iFormat = ReadStringFormat(iFile)

		If iFormat <> #PB_UTF8 And iFormat <> #PB_Unicode
			iFormat = #PB_UTF8		; no BOM: the catalogs are UTF-8
		EndIf

		While Eof(iFile) = 0
			sLine = Trim(Trim(ReadString(iFile, iFormat), #TAB$))

			If Left(sLine, 1) = "["
				bInGroup = Bool(LCase(sLine) = #ZC_DlgLang_Group$)

			ElseIf bInGroup And sLine <> "" And Left(sLine, 1) <> ";"
				iSep = FindString(sLine, #ZC_DlgLang_Sep$)

				If iSep
					sKey	= Trim(Left(sLine, iSep - 1))
					sValue	= Trim(Mid(sLine, iSep + Len(#ZC_DlgLang_Sep$)))

					If sKey <> "" And sValue <> ""
						gsZCDlgLang(sKey) = sValue
					EndIf

				EndIf

			EndIf

		Wend

		CloseFile(iFile)
	EndIf

EndProcedure

; Used in place of CatchXML() for our dialog XML: the same, but with the texts in the IDE's language.
; Returns the XML number (or 0), as CatchXML() does.
Procedure.i iZC_DlgLang_CatchXML(iXml.i, *pXml, iSize.i)
	Protected sXml.s, sOut.s, sKey.s, iPos.i, iValue.i, iEnd.i, iLast.i, iChar.i

	ZC_DlgLang_Read()

	If MapSize(gsZCDlgLang()) = 0 Or *pXml = 0 Or iSize <= 0
		ProcedureReturn CatchXML(iXml, *pXml, iSize)		; English (or nothing translated): as before
	EndIf

	sXml = PeekS(*pXml, iSize, #PB_UTF8 | #PB_ByteLength)

	If Left(sXml, 1) = Chr($FEFF)
		sXml = Mid(sXml, 2)		; a BOM read as a character
	EndIf

	iLast	= 1
	iPos	= FindString(sXml, "text=" + #DQUOTE$)

	While iPos
		iValue	= iPos + 6		; just after the opening quote
		iEnd	= FindString(sXml, #DQUOTE$, iValue)

		If iEnd = 0
			Break
		EndIf

		iChar = 0

		If iPos > 1
			iChar = Asc(Mid(sXml, iPos - 1, 1))
		EndIf

		; only a whole attribute called text (a space, tab or new line before it)
		If iChar = ' ' Or iChar = 9 Or iChar = 10 Or iChar = 13
			sKey = sZC_DlgLang_Unescape(Mid(sXml, iValue, iEnd - iValue))

			If sKey <> "" And FindMapElement(gsZCDlgLang(), sKey)
				sOut	+ Mid(sXml, iLast, iValue - iLast) + sZC_DlgLang_Escape(gsZCDlgLang())
				iLast	= iEnd		; the closing quote is copied with the next part
			EndIf

		EndIf

		iPos = FindString(sXml, "text=" + #DQUOTE$, iEnd + 1)
	Wend

	sOut + Mid(sXml, iLast)
	ProcedureReturn ParseXML(iXml, sOut)
EndProcedure

; [ZC-Lang3] added 25/11/2026 - a text written in our code, in the IDE's language: looked up in the same [ZC_Dialogs] group
; (English => translation); the English when it has no line there. Use it on the whole text, with %1 %2 %3 for the parts
; that change (sZC_TrF), so each language can put them where its grammar wants them.
Procedure.s sZC_Tr(sText.s)
	ZC_DlgLang_Read()

	If FindMapElement(gsZCDlgLang(), sText)
		ProcedureReturn gsZCDlgLang()
	EndIf

	ProcedureReturn sText
EndProcedure

; [ZC-Lang3] added 25/11/2026 - sZC_Tr() with %1 %2 %3 (%4 %5: [ZC-Lang4]) filled in (a part can be used more than once)
Procedure.s sZC_TrF(sText.s, s1.s = "", s2.s = "", s3.s = "", s4.s = "", s5.s = "")	; [ZC-Lang4] + s4, s5
	sText = sZC_Tr(sText)
	sText = ReplaceString(sText, "%1", s1)
	sText = ReplaceString(sText, "%2", s2)
	sText = ReplaceString(sText, "%3", s3)
	sText = ReplaceString(sText, "%4", s4)	; [ZC-Lang4] added
	sText = ReplaceString(sText, "%5", s5)	; [ZC-Lang4] added
	ProcedureReturn sText
EndProcedure

; At shutdown.
Procedure ZC_DlgLang_Free()
	FreeMap(gsZCDlgLang())
	gsZCDlgLangFile	= ""
	gbZCDlgLangRead	= #False
EndProcedure
