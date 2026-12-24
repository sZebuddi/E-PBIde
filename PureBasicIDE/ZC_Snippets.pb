; --------------------------------------------------------------------------------------------
;  [ZC-Licence] Copyright (c) 2026 Zeb (github.com/sZebuddi). Written by Zeb & Claude.
;  Part of an unofficial modified PureBasic IDE. Licensed under the GNU GPL v3 -
;  see LICENSE in the project root. Not made or supported by Fantaisie Software.
;  [ZC-Credit] Extra term (GPL v3 s.7b): keep the Zeb & Claude credit - see ZC-NOTICE.txt.
; --------------------------------------------------------------------------------------------
;  [ZC-Snippets] New file - added by Zeb & Claude, 2026-11-25
;  Last updated : 23/12/2026 UK   (version 9 [ZC-LintFred] the starter set's list snippet without FreeList(): PureBasic frees it);  25/11/2026 11:35 UK   (version 8 [ZC-Lang3] its messages in the IDE's language);  25/11/2026 09:14 UK   ([ZC-DlgLang] version 7 the window's texts in the IDE's language);  25/11/2026 07:44 UK   (version 6 [ZC-SnipLeave] the boxes go as soon as the cursor leaves the snippet
;                 (or another file is shown) - they stayed until the next Tab outside it);  25/11/2026 07:42 UK   (version 5 [ZC-SnipFix] Windows: the menu opened with TrackPopupMenu at the cursor
;                 (it still came up in one place); a copy of a part (${1}) starts with the part's text - newlist gave
;                 FreeList(()));  25/11/2026 04:00 UK   (version 4 [ZC-SnipPos] the snippets menu opens at the cursor (Windows: it opened
;                 in the same wrong place every time); the snippets above the first [[...]] are in "Snippets" (was "General"));  25/11/2026 03:45 UK   (version 3 [ZC-SnipGroups] collections: a line [[Loops]] in ZC_Snippets.txt starts
;                 one, the snippets menu has a submenu for each (Loops > fori); Ctrl+Alt+J (Edit > Snippets Menu) always
;                 opens the menu; [ZC-SnipSave] Edit > Save Selection as Snippet... (and the right-click menu): the selected
;                 code saved as a new snippet - keyword, description, collection asked for (ZC_Snippets.xml));
;                 25/11/2026 03:15 UK   (version 2 [ZC-SnipKey] Ctrl+J writes a snippet out (Edit > Insert Snippet, its key
;                 can be changed in Preferences > Shortcuts) - plain Tab no longer does, so it can't mix with AutoComplete or
;                 indenting; Ctrl+J with no keyword before the cursor: a menu of all the snippets; Tab / Shift+Tab (or Ctrl+J)
;                 still move between the parts while one is filled in);  25/11/2026 02:50 UK   (version 1)
;
;  Snippets with tab stops: type a snippet's keyword (fori, if, proc ...) and press Ctrl+J - it is written out, with
;  the first part to fill in selected (Ctrl+J with no keyword: a menu of them all). Type over it, Tab goes to the next
;  part (Shift+Tab back), and after the last
;  one the cursor goes where the snippet says ($0). A part used twice (${1} again) is copied when you Tab on.
;  The parts are shown with a box round them while you fill them in.
;
;  The snippets are in ZC_Snippets.txt in the IDE's settings folder (made with a starter set the first time):
;  Edit > Edit Snippets... opens it. Each snippet is a line [keyword] (a description may follow), then its lines:
;      ${1:iIndex}  the first part to fill in (iIndex written there to start with)
;      ${1}         the same part again (filled in from the first)
;      $0           where the cursor goes at the end (none: after the snippet)
;      $$           a $ sign
;  Its lines take the indent of the line the keyword is typed on. The file is read again when it changes.
;
;  Not in strings or comments; a keyword needs a space, a bracket or the line start in front of it (so a.fori and
;  #fori aren't snippets). Hooked into the IDE's Tab key (UserInterface.pb #MENU_Scintilla_Tab / ShiftTab and the
;  Linux key handler in ScintillaHighlighting.pb) and its text-changed notification (SCN_MODIFIED).
; --------------------------------------------------------------------------------------------

#ZC_Snip_File$		= "ZC_Snippets.txt"
; #INDICATOR_ZCSnippet (15): the boxes round the parts to fill in - in Common.pb with the others

Structure ZC_Snippet
	sKey.s			; the keyword, in small letters
	sText.s			; its lines, #LF$ between them
	sDesc.s			; [ZC-SnipKey] what it is (after [keyword] in the file)
	sGroup.s		; [ZC-SnipGroups] its collection ("Snippets": before the first [[...]] line)
EndStructure

Structure ZC_SnipField
	iNumber.i		; 1, 2 ... (0: where the cursor ends)
	iStart.i		; byte positions in the editor, kept up to date as the text changes
	iEnd.i
	bMirror.b		; a copy of an earlier part with the same number
EndStructure

Global NewMap gstZCSnip.ZC_Snippet()		; key = the keyword
Global NewList gstZCSnipField.ZC_SnipField()	; the parts of the snippet being filled in
Global gqZCSnipDate.q = -1					; ZC_Snippets.txt's date when read
Global gqZCSnipLooked.q						; when its date was last looked at
; gbZCSnipOn (a snippet is being filled in): in Common.pb, as ScintillaHighlighting.pb looks at it
Global giZCSnipGadget.i						; in this editor
Global giZCSnipNumber.i						; the part being filled in (its number)
Global giZCSnipStart.i						; the whole snippet: from here
Global giZCSnipEnd.i						; to here
Global giZCSnipMirrorAt.i = -1				; ZC_Snip_Mirrors(): the copy being written (left alone by ZC_Snip_Modified)
Global NewList gsZCSnipMenu.s()				; [ZC-SnipKey] the keywords in the snippets menu, in its order
Global giZCSnipMenu.i						; [ZC-SnipKey] that menu (#PB_Any)
Global NewList gsZCSnipGroup.s()			; [ZC-SnipGroups] the collections, in the file's order

#ZC_Snip_General$	= "Snippets"			; [ZC-SnipGroups] the collection of the snippets above the first [[...]] [ZC-SnipPos] 25/11/2026 was "General"

Declare ZC_Snip_Write(sKey.s, iWordStart.i, iCaret.i, sBefore.s)	; [ZC-SnipKey] below: bZC_Snip_Expand() calls it

; the starter set, written to ZC_Snippets.txt the first time
Procedure.s sZC_Snip_Starter()
	Protected sT.s = #TAB$, sN.s = #LF$, sOut.s

	sOut + "; E-PBIde snippets - type the keyword, then Ctrl+J (no keyword: a menu of them). Tab: the next part, Shift+Tab: back." + sN
	sOut + "; [keyword] description, then the lines.  ${1:text} a part to fill in, ${1} the same part again," + sN
	sOut + "; $0 where the cursor goes at the end, $$ a $ sign. The lines take the indent of the keyword's line." + sN
	sOut + "; [[Loops]] starts a collection: the snippets under it (to the next [[...]]) are in Loops > in the menu." + sN
	sOut + sN
	sOut + "[[Loops]]" + sN + sN
	sOut + "[fori] For loop with a counter" + sN + "For ${1:iIndex} = ${2:0} To ${3:10}" + sN + sT + "$0" + sN + "Next" + sN + sN
	sOut + "[fore] ForEach over a list" + sN + "ForEach ${1:liItems}()" + sN + sT + "$0" + sN + "Next" + sN + sN
	sOut + "[while] While ... Wend" + sN + "While ${1:bRun}" + sN + sT + "$0" + sN + "Wend" + sN + sN
	sOut + "[rep] Repeat ... Until" + sN + "Repeat" + sN + sT + "$0" + sN + "Until ${1:bDone}" + sN + sN
	sOut + "[[Blocks]]" + sN + sN
	sOut + "[if] If ... EndIf" + sN + "If ${1:bOk}" + sN + sT + "$0" + sN + "EndIf" + sN + sN
	sOut + "[ife] If ... Else ... EndIf" + sN + "If ${1:bOk}" + sN + sT + "${2}" + sN + "Else" + sN + sT + "$0" + sN + "EndIf" + sN + sN
	sOut + "[sel] Select ... EndSelect" + sN + "Select ${1:iValue}" + sN + sT + "Case ${2:1}" + sN + sT + sT + "$0" + sN + sN + sT + "Default" + sN + sT + sT + sN + "EndSelect" + sN + sN
	sOut + "[[Procedures]]" + sN + sN
	sOut + "[proc] a procedure" + sN + "Procedure ${1:Name}(${2})" + sN + sT + "$0" + sN + "EndProcedure" + sN + sN
	sOut + "[procr] a procedure that returns a value" + sN + "Procedure.${1:i} ${2:iName}(${3})" + sN + sT + "Protected ${4:iResult}.${1}" + sN + sN + sT + "$0" + sN + sN + sT + "ProcedureReturn ${4}" + sN + "EndProcedure" + sN + sN
	sOut + "[[Data]]" + sN + sN
	sOut + "[struct] a structure" + sN + "Structure ${1:Name}" + sN + sT + "${2:iField}.${3:i}" + sN + sT + "$0" + sN + "EndStructure" + sN + sN
	sOut + "[newlist] a list" + sN + "NewList ${1:liItems}.${2:s}()" + sN + "$0" + sN + sN	; [ZC-LintFred] 23/12/2026 no FreeList(): PureBasic frees it
	sOut + "[[Files]]" + sN + sN
	sOut + "[readfile] read a text file line by line" + sN + "Define iFile.i = ReadFile(#PB_Any, ${1:sFile})" + sN + sN + "If iFile" + sN + sN + sT + "While Eof(iFile) = 0" + sN + sT + sT + "${2:sLine} = ReadString(iFile)" + sN + sT + sT + "$0" + sN + sT + "Wend" + sN + sN + sT + "CloseFile(iFile)" + sN + "EndIf" + sN + sN
	sOut + "[[Windows]]" + sN + sN
	sOut + "[win] a window and its event loop" + sN + "If OpenWindow(${1:0}, 0, 0, ${2:640}, ${3:480}, " + #DQUOTE$ + "${4:Title}" + #DQUOTE$ + ", #PB_Window_SystemMenu | #PB_Window_ScreenCentered)" + sN + sN + sT + "Repeat" + sN + sN + sT + sT + "Select WaitWindowEvent()" + sN + sT + sT + sT + "Case #PB_Event_CloseWindow" + sN + sT + sT + sT + sT + "Break" + sN + sT + sT + sT + "$0" + sN + sT + sT + "EndSelect" + sN + sN + sT + "ForEver" + sN + sN + "EndIf" + sN + sN
	sOut + "[thread] a thread that posts back to the main loop" + sN + "Procedure ${1:Worker}(*pData)" + sN + sT + "$0" + sN + sT + "PostEvent(#PB_Event_FirstCustomValue)" + sN + "EndProcedure" + sN + sN
	sOut + "[[Debug]]" + sN + sN
	sOut + "[dbg] Debug with a number" + sN + "Debug " + #DQUOTE$ + "${1:Value}: " + #DQUOTE$ + " + Str(${2:iValue})$0" + sN
	ProcedureReturn sOut
EndProcedure

; ZC_Snippets.txt read (again, when it has changed - looked at once every 2 seconds at most); made the first time
Procedure ZC_Snip_Load()
	Protected sFile.s = sZC_SettingsPath() + #ZC_Snip_File$, iFile.i, sLine.s, sKey.s, sText.s, qDate.q, iEnd.i, sDesc.s	; [ZC-Portable] beside the preferences (was PureBasicConfigPath())
	Protected sGroup.s = #ZC_Snip_General$, sNextGroup.s, NewMap bGroup.b()

	If ElapsedMilliseconds() - gqZCSnipLooked < 2000 And gqZCSnipDate <> -1
		ProcedureReturn
	EndIf

	gqZCSnipLooked = ElapsedMilliseconds()

	If FileSize(sFile) < 0		; the first time: the starter set
		iFile = CreateFile(#PB_Any, sFile, #PB_UTF8)

		If iFile
			WriteStringFormat(iFile, #PB_UTF8)
			WriteString(iFile, ReplaceString(sZC_Snip_Starter(), #LF$, #NewLine), #PB_UTF8)
			CloseFile(iFile)
		EndIf

	EndIf

	qDate = GetFileDate(sFile, #PB_Date_Modified)

	If qDate = gqZCSnipDate
		ProcedureReturn
	EndIf

	gqZCSnipDate = qDate
	ClearMap(gstZCSnip())
	ClearList(gsZCSnipGroup())
	iFile = ReadFile(#PB_Any, sFile)

	If iFile = 0
		ProcedureReturn
	EndIf

	ReadStringFormat(iFile)

	While Eof(iFile) = 0
		sLine		= RTrim(RemoveString(ReadString(iFile, #PB_UTF8), #CR$))
		iEnd		= FindString(sLine, "]")
		sNextGroup	= ""

		If Left(sLine, 2) = "[[" And FindString(sLine, "]]") > 3		; [ZC-SnipGroups] [[Loops]] starts a collection
			sNextGroup = Trim(Mid(sLine, 3, FindString(sLine, "]]") - 3))
		EndIf

		; [keyword] starts a snippet (a keyword is letters, digits and _)
		If sNextGroup <> "" Or (Left(sLine, 1) = "[" And iEnd > 2 And bZC_Nav_ValidName(Mid(sLine, 2, iEnd - 2), #ZC_Nav_KindProc))

			If sKey <> ""
				gstZCSnip(sKey)\sKey	= sKey
				gstZCSnip()\sText		= RTrim(sText, #LF$)
				gstZCSnip()\sDesc		= sDesc
				gstZCSnip()\sGroup		= sGroup		; [ZC-SnipGroups]

				If FindMapElement(bGroup(), LCase(sGroup)) = 0
					bGroup(LCase(sGroup)) = #True
					AddElement(gsZCSnipGroup())
					gsZCSnipGroup() = sGroup
				EndIf

			EndIf

			sKey	= ""
			sText	= ""

			If sNextGroup <> ""
				sGroup = sNextGroup
				Continue
			EndIf

			sKey	= LCase(Mid(sLine, 2, iEnd - 2))
			sDesc	= Trim(Mid(sLine, iEnd + 1))
		ElseIf sKey <> ""
			sText + sLine + #LF$
		EndIf

	Wend

	If sKey <> ""
		gstZCSnip(sKey)\sKey	= sKey
		gstZCSnip()\sText		= RTrim(sText, #LF$)
		gstZCSnip()\sDesc		= sDesc
		gstZCSnip()\sGroup		= sGroup		; [ZC-SnipGroups]

		If FindMapElement(bGroup(), LCase(sGroup)) = 0
			AddElement(gsZCSnipGroup())
			gsZCSnipGroup() = sGroup
		EndIf

	EndIf

	FreeMap(bGroup())	; cleanup
	CloseFile(iFile)
EndProcedure

; how many bytes the text is in the editor (UTF-8, or one a character in an Ascii file)
Procedure.i iZC_Snip_Bytes(sText.s)

	If *ActiveSource\Parser\Encoding = 1
		ProcedureReturn StringByteLength(sText, #PB_UTF8)
	EndIf

	ProcedureReturn Len(sText)
EndProcedure

; the editor's text from iStart to iEnd (bytes)
Procedure.s sZC_Snip_Range(iStart.i, iEnd.i)
	Protected stRange.TextRange, *pBuf, sText.s

	If iEnd <= iStart
		ProcedureReturn ""
	EndIf

	*pBuf = AllocateMemory(iEnd - iStart + 2)

	If *pBuf
		stRange\chrg\cpMin	= iStart
		stRange\chrg\cpMax	= iEnd
		stRange\lpstrText	= *pBuf
		SendEditorMessage(#SCI_GETTEXTRANGE, 0, @stRange)

		If *ActiveSource\Parser\Encoding = 1
			sText = PeekS(*pBuf, iEnd - iStart, #PB_UTF8 | #PB_ByteLength)
		Else
			sText = PeekS(*pBuf, iEnd - iStart, #PB_Ascii)
		EndIf

		FreeMemory(*pBuf)	; cleanup
	EndIf

	ProcedureReturn sText
EndProcedure

; text into the editor in place of iStart - iEnd
Procedure ZC_Snip_Replace(iStart.i, iEnd.i, sText.s)
	Protected *pText

	If *ActiveSource\Parser\Encoding = 1
		*pText = UTF8(sText)
	Else
		*pText = Ascii(sText)
	EndIf

	If *pText
		SendEditorMessage(#SCI_SETTARGETRANGE, iStart, iEnd)
		SendEditorMessage(#SCI_REPLACETARGET, -1, *pText)
		FreeMemory(*pText)	; cleanup
	EndIf

EndProcedure

; is the end of this text code (not in a string, not in a comment)?
Procedure.b bZC_Snip_InCode(sText.s)
	Protected iPos.i, sChar.s, iQuote.i

	For iPos = 1 To Len(sText)
		sChar = Mid(sText, iPos, 1)

		If iQuote

			If (iQuote = 1 And sChar = #DQUOTE$) Or (iQuote = 2 And sChar = "'")
				iQuote = 0
			EndIf

		ElseIf sChar = #DQUOTE$
			iQuote = 1
		ElseIf sChar = "'"
			iQuote = 2
		ElseIf sChar = ";"
			ProcedureReturn #False
		EndIf

	Next

	ProcedureReturn Bool(iQuote = 0)
EndProcedure

; the boxes drawn again round the parts still to fill in
Procedure ZC_Snip_Boxes()
	SendEditorMessage(#SCI_SETINDICATORCURRENT, #INDICATOR_ZCSnippet)
	SendEditorMessage(#SCI_INDICATORCLEARRANGE, 0, SendEditorMessage(#SCI_GETLENGTH))

	If gbZCSnipOn
		SendEditorMessage(#SCI_INDICSETSTYLE, #INDICATOR_ZCSnippet, 7)			; INDIC_ROUNDBOX
		SendEditorMessage(#SCI_INDICSETFORE, #INDICATOR_ZCSnippet, $3399FF)
		SendEditorMessage(#SCI_INDICSETALPHA, #INDICATOR_ZCSnippet, 50)

		ForEach gstZCSnipField()

			If gstZCSnipField()\iNumber > 0 And gstZCSnipField()\iEnd > gstZCSnipField()\iStart
				SendEditorMessage(#SCI_INDICATORFILLRANGE, gstZCSnipField()\iStart, gstZCSnipField()\iEnd - gstZCSnipField()\iStart)
			EndIf

		Next

	EndIf

EndProcedure

; the snippet is done (or left): the boxes go
Procedure ZC_Snip_Stop()

	; [ZC-SnipLeave] changed 25/11/2026 - the boxes cleared in the snippet's own editor, even when another file is
	; showing now (was: only when its editor was the active one)
	If gbZCSnipOn And giZCSnipGadget And IsGadget(giZCSnipGadget)
		ScintillaSendMessage(giZCSnipGadget, #SCI_SETINDICATORCURRENT, #INDICATOR_ZCSnippet)
		ScintillaSendMessage(giZCSnipGadget, #SCI_INDICATORCLEARRANGE, 0, ScintillaSendMessage(giZCSnipGadget, #SCI_GETLENGTH))
	EndIf

	gbZCSnipOn = #False
	ClearList(gstZCSnipField())
EndProcedure

; [ZC-SnipLeave] added 25/11/2026 - the cursor moved (SCN_UPDATEUI): out of the snippet being filled in (or into
; another file) - it is left, and its boxes go
Procedure ZC_Snip_CaretMoved(iEditor.i)
	Protected iCaret.i

	If gbZCSnipOn = #False
		ProcedureReturn
	EndIf

	If iEditor <> giZCSnipGadget
		ZC_Snip_Stop()
		ProcedureReturn
	EndIf

	iCaret = ScintillaSendMessage(iEditor, #SCI_GETCURRENTPOS)

	If iCaret < giZCSnipStart Or iCaret > giZCSnipEnd
		ZC_Snip_Stop()
	EndIf

EndProcedure

; the text changed (SCN_MODIFIED, while a snippet is filled in): the parts' places kept up to date
Procedure ZC_Snip_Modified(iEditor.i, iType.i, iPos.i, iLen.i)
	Protected iEnd.i = iPos + iLen

	If gbZCSnipOn = #False Or iEditor <> giZCSnipGadget Or iLen <= 0
		ProcedureReturn
	EndIf

	If iType & #SC_MOD_INSERTTEXT

		ForEach gstZCSnipField()

			If ListIndex(gstZCSnipField()) = giZCSnipMirrorAt
				Continue		; the copy being written: set by ZC_Snip_Mirrors() itself
			EndIf

			If iPos < gstZCSnipField()\iStart
				gstZCSnipField()\iStart	+ iLen
				gstZCSnipField()\iEnd	+ iLen
			ElseIf iPos <= gstZCSnipField()\iEnd

				; typed into it (or onto either end of the part being filled in): it grows; onto the start of another
				; part next to it: that one moves on
				If (iPos > gstZCSnipField()\iStart And iPos < gstZCSnipField()\iEnd) Or gstZCSnipField()\iNumber = giZCSnipNumber
					gstZCSnipField()\iEnd + iLen
				ElseIf iPos = gstZCSnipField()\iStart
					gstZCSnipField()\iStart	+ iLen
					gstZCSnipField()\iEnd	+ iLen
				EndIf

			EndIf

		Next

		If iPos < giZCSnipStart
			giZCSnipStart	+ iLen
			giZCSnipEnd		+ iLen
		ElseIf iPos <= giZCSnipEnd
			giZCSnipEnd + iLen
		EndIf

	ElseIf iType & #SC_MOD_DELETETEXT

		ForEach gstZCSnipField()

			If ListIndex(gstZCSnipField()) = giZCSnipMirrorAt
				Continue
			EndIf

			If gstZCSnipField()\iStart > iPos
				gstZCSnipField()\iStart = iPos + Bool(gstZCSnipField()\iStart > iEnd) * (gstZCSnipField()\iStart - iEnd)
			EndIf

			If gstZCSnipField()\iEnd > iPos
				gstZCSnipField()\iEnd = iPos + Bool(gstZCSnipField()\iEnd > iEnd) * (gstZCSnipField()\iEnd - iEnd)
			EndIf

		Next

		If giZCSnipStart > iPos
			giZCSnipStart = iPos + Bool(giZCSnipStart > iEnd) * (giZCSnipStart - iEnd)
		EndIf

		If giZCSnipEnd > iPos
			giZCSnipEnd = iPos + Bool(giZCSnipEnd > iEnd) * (giZCSnipEnd - iEnd)
		EndIf

	EndIf

EndProcedure

; the copies of part iNumber filled in from it (the first one with that number)
Procedure ZC_Snip_Mirrors(iNumber.i)
	Protected sText.s, bFound.b, iStart.i, *pCur

	If iNumber <= 0
		ProcedureReturn
	EndIf

	ForEach gstZCSnipField()

		If gstZCSnipField()\iNumber = iNumber And gstZCSnipField()\bMirror = #False
			sText	= sZC_Snip_Range(gstZCSnipField()\iStart, gstZCSnipField()\iEnd)
			bFound	= #True
			Break
		EndIf

	Next

	If bFound = #False
		ProcedureReturn
	EndIf

	ForEach gstZCSnipField()

		If gstZCSnipField()\iNumber = iNumber And gstZCSnipField()\bMirror

			If sZC_Snip_Range(gstZCSnipField()\iStart, gstZCSnipField()\iEnd) <> sText
				iStart				= gstZCSnipField()\iStart
				*pCur				= @gstZCSnipField()
				giZCSnipMirrorAt	= ListIndex(gstZCSnipField())
				ZC_Snip_Replace(iStart, gstZCSnipField()\iEnd, sText)		; ZC_Snip_Modified() moves the others (and this list's place)
				giZCSnipMirrorAt	= -1
				ChangeCurrentElement(gstZCSnipField(), *pCur)
				gstZCSnipField()\iStart	= iStart
				gstZCSnipField()\iEnd	= iStart + iZC_Snip_Bytes(sText)
			EndIf

		EndIf

	Next

EndProcedure

; the part with this number selected (0: the cursor where the snippet ends)
Procedure ZC_Snip_Select(iNumber.i)

	ForEach gstZCSnipField()

		If gstZCSnipField()\iNumber = iNumber And gstZCSnipField()\bMirror = #False
			giZCSnipNumber = iNumber
			SendEditorMessage(#SCI_SETSEL, gstZCSnipField()\iStart, gstZCSnipField()\iEnd)
			ProcedureReturn
		EndIf

	Next

EndProcedure

; the keyword before the cursor written out as its snippet. #True = done
Procedure.b bZC_Snip_Expand()
	Protected iCaret.i, iLine.i, iLineStart.i, sBefore.s, iPos.i, sWord.s, sChar.s

	iCaret = SendEditorMessage(#SCI_GETCURRENTPOS)

	If iCaret <> SendEditorMessage(#SCI_GETANCHOR)
		ProcedureReturn #False		; something is selected: a normal Tab
	EndIf

	iLine		= SendEditorMessage(#SCI_LINEFROMPOSITION, iCaret)
	iLineStart	= SendEditorMessage(#SCI_POSITIONFROMLINE, iLine)
	sBefore		= sZC_Snip_Range(iLineStart, iCaret)
	iPos		= Len(sBefore)

	While iPos > 0 And FindString("abcdefghijklmnopqrstuvwxyz0123456789_", LCase(Mid(sBefore, iPos, 1)))
		iPos - 1
	Wend

	sWord = LCase(Mid(sBefore, iPos + 1))
	sChar = Mid(sBefore, iPos, 1)

	If sWord = "" Or (iPos > 0 And FindString(" " + #TAB$ + "(:=,+-*/<>", sChar) = 0)
		ProcedureReturn #False		; nothing typed, or a.fori / #fori / *fori ...
	EndIf

	ZC_Snip_Load()

	If FindMapElement(gstZCSnip(), sWord) = 0 Or bZC_Snip_InCode(sBefore) = #False
		ProcedureReturn #False
	EndIf

	ZC_Snip_Write(sWord, iCaret - iZC_Snip_Bytes(sWord), iCaret, sBefore)
	ProcedureReturn #True
EndProcedure

; [ZC-SnipKey] the snippet sKey written in place of iWordStart - iCaret (sBefore: the line's text before the cursor,
; for its indent)
Procedure ZC_Snip_Write(sKey.s, iWordStart.i, iCaret.i, sBefore.s)
	Protected sIndent.s, sText.s, sOut.s, iNumber.i, iAt.i, iClose.i, sDefault.s, iLineNo.i, sBody.s, sChar.s
	Protected NewMap bSeen.b(), bAny.b, bEnd.b, sWord.s = sKey
	Protected NewMap sFirstText.s()		; [ZC-SnipFix] each part's starting text, for its copies

	If FindMapElement(gstZCSnip(), sKey) = 0
		FreeMap(bSeen())
		ProcedureReturn
	EndIf

	sBody	= gstZCSnip()\sText
	sIndent	= ""

	While Len(sIndent) < Len(sBefore) And (Mid(sBefore, Len(sIndent) + 1, 1) = " " Or Mid(sBefore, Len(sIndent) + 1, 1) = #TAB$)
		sIndent + Mid(sBefore, Len(sIndent) + 1, 1)
	Wend

	ZC_Snip_Stop()			; a snippet being filled in before this one: left (its boxes go) [ZC-SnipGroups] (was gbZCSnipOn = #False)
	ClearList(gstZCSnipField())

	; the lines written out, the parts noted where they fall (byte offsets from the keyword's start)
	For iLineNo = 1 To CountString(sBody, #LF$) + 1
		sText = StringField(sBody, iLineNo, #LF$)

		If iLineNo > 1
			sOut + sZC_EditorNL(*ActiveSource)

			If sText <> ""
				sOut + sIndent
			EndIf

		EndIf

		iAt = 1

		While iAt <= Len(sText)
			sChar = Mid(sText, iAt, 1)

			If sChar = "$" And Mid(sText, iAt + 1, 1) = "$"			; $$
				sOut + "$"
				iAt + 2
			ElseIf sChar = "$" And Mid(sText, iAt + 1, 1) = "{"		; ${1:text} or ${1}
				iClose = FindString(sText, "}", iAt)

				If iClose = 0
					sOut + sChar
					iAt + 1
					Continue
				EndIf

				iNumber		= Val(StringField(Mid(sText, iAt + 2, iClose - iAt - 2), 1, ":"))
				sDefault	= ""

				If FindString(Mid(sText, iAt + 2, iClose - iAt - 2), ":")
					sDefault = Mid(sText, FindString(sText, ":", iAt) + 1, iClose - FindString(sText, ":", iAt) - 1)
				EndIf

				AddElement(gstZCSnipField())
				gstZCSnipField()\iNumber	= iNumber
				gstZCSnipField()\bMirror	= Bool(FindMapElement(bSeen(), Str(iNumber)) <> 0)
				gstZCSnipField()\iStart		= iWordStart + iZC_Snip_Bytes(sOut)

				If gstZCSnipField()\bMirror = #False
					bSeen(Str(iNumber))			= #True
					sFirstText(Str(iNumber))	= sDefault		; [ZC-SnipFix]
				ElseIf sDefault = ""
					sDefault = sFirstText(Str(iNumber))			; [ZC-SnipFix] a copy (${1}) starts with the part's own text - FreeList(liItems()), not FreeList(())
				EndIf

				sOut						+ sDefault
				gstZCSnipField()\iEnd		= iWordStart + iZC_Snip_Bytes(sOut)
				iAt							= iClose + 1
			ElseIf sChar = "$" And FindString("0123456789", Mid(sText, iAt + 1, 1)) And Mid(sText, iAt + 1, 1) <> ""	; $0, $1
				iNumber = Val(Mid(sText, iAt + 1, 1))
				AddElement(gstZCSnipField())
				gstZCSnipField()\iNumber	= iNumber
				gstZCSnipField()\bMirror	= Bool(FindMapElement(bSeen(), Str(iNumber)) <> 0)
				gstZCSnipField()\iStart		= iWordStart + iZC_Snip_Bytes(sOut)
				gstZCSnipField()\iEnd		= gstZCSnipField()\iStart

				If gstZCSnipField()\bMirror = #False
					bSeen(Str(iNumber)) = #True
				EndIf

				iAt + 2
			Else
				sOut + sChar
				iAt + 1
			EndIf

		Wend

	Next

	; written in, in one Undo step
	SendEditorMessage(#SCI_BEGINUNDOACTION)
	gbZCSnipOn = #False		; not followed while it goes in (the places above are already where it ends up)
	ZC_Snip_Replace(iWordStart, iCaret, sOut)
	SendEditorMessage(#SCI_ENDUNDOACTION)

	giZCSnipGadget	= *ActiveSource\EditorGadget
	giZCSnipStart	= iWordStart
	giZCSnipEnd		= iWordStart + iZC_Snip_Bytes(sOut)

	ForEach gstZCSnipField()

		If gstZCSnipField()\iNumber > 0
			bAny = #True
		ElseIf gstZCSnipField()\bMirror = #False
			bEnd = #True
		EndIf

	Next

	If bEnd = #False		; no $0: the cursor ends after the snippet
		AddElement(gstZCSnipField())
		gstZCSnipField()\iNumber	= 0
		gstZCSnipField()\iStart		= giZCSnipEnd
		gstZCSnipField()\iEnd		= giZCSnipEnd
	EndIf

	If bAny
		gbZCSnipOn = #True
		ZC_Snip_Select(1)

		If giZCSnipNumber <> 1	; no part 1: the lowest number there is
			iNumber = 0

			ForEach gstZCSnipField()

				If gstZCSnipField()\iNumber > 0 And (iNumber = 0 Or gstZCSnipField()\iNumber < iNumber)
					iNumber = gstZCSnipField()\iNumber
				EndIf

			Next

			ZC_Snip_Select(iNumber)
		EndIf

		ZC_Snip_Boxes()
		ChangeStatus("Snippet " + sWord + ": type over the part, Tab (or Ctrl+J) = next, Shift+Tab = back  (Snippets v" + #ZC_Ver_Snippets$ + ")", 5000)
	Else
		ZC_Snip_Select(0)
		ClearList(gstZCSnipField())
	EndIf

	FreeMap(bSeen())	; cleanup
	FreeMap(sFirstText())
EndProcedure

; Tab (bBack = #False) or Shift+Tab pressed in the editor while a snippet is filled in: its next / last part.
; #False = not ours: the IDE's own Tab
Procedure.b bZC_Snip_Tab(bBack.b)
	Protected iCaret.i, iNext.i, iNumber.i

	If *ActiveSource = 0 Or *ActiveSource = *ProjectInfo Or *ActiveSource\IsCode = 0
		ProcedureReturn #False
	EndIf

	; filling one in: only while the cursor is in it, in the same editor
	If gbZCSnipOn
		iCaret = SendEditorMessage(#SCI_GETCURRENTPOS)

		If *ActiveSource\EditorGadget <> giZCSnipGadget Or iCaret < giZCSnipStart Or iCaret > giZCSnipEnd
			ZC_Snip_Stop()
		Else
			ZC_Snip_Mirrors(giZCSnipNumber)

			; the next part (by number), or the last one
			iNext = -1

			ForEach gstZCSnipField()
				iNumber = gstZCSnipField()\iNumber

				If gstZCSnipField()\bMirror Or iNumber = 0
					Continue
				EndIf

				If bBack = #False And iNumber > giZCSnipNumber And (iNext = -1 Or iNumber < iNext)
					iNext = iNumber
				ElseIf bBack And iNumber < giZCSnipNumber And iNumber > iNext
					iNext = iNumber
				EndIf

			Next

			If iNext = -1 And bBack		; back from the first: stays on it
				ZC_Snip_Select(giZCSnipNumber)
			ElseIf iNext = -1			; on from the last: the cursor where the snippet ends, done
				ZC_Snip_Select(0)
				ZC_Snip_Stop()
				ProcedureReturn #True
			Else
				ZC_Snip_Select(iNext)
			EndIf

			ZC_Snip_Boxes()
			ProcedureReturn #True
		EndIf

	EndIf

	ProcedureReturn #False	; [ZC-SnipKey] not filling one in: the IDE's own Tab (Ctrl+J writes a snippet out - was this Tab)
EndProcedure

; [ZC-SnipKey] Edit > Insert Snippet (Ctrl+J): filling one in - its next part; a keyword before the cursor - written out;
; else a menu of all the snippets
Procedure ZC_SnipInsert()

	If *ActiveSource = 0 Or *ActiveSource = *ProjectInfo Or *ActiveSource\IsCode = 0 Or *ActiveSource\IsForm
		ProcedureReturn
	EndIf

	If bZC_Snip_Tab(#False) Or bZC_Snip_Expand()
		ProcedureReturn
	EndIf

	ZC_SnipMenu()
EndProcedure

; [ZC-SnipGroups] Edit > Snippets Menu (Ctrl+Alt+J, and Ctrl+J with no keyword): every snippet in a menu at the
; cursor - a submenu for each collection, in the file's order, the snippets in it A - Z
Procedure ZC_SnipMenu()
	Protected NewList sKeys.s(), iCaret.i, iItem.i, sBefore.s, iX.i, iY.i

	If *ActiveSource = 0 Or *ActiveSource = *ProjectInfo Or *ActiveSource\IsCode = 0 Or *ActiveSource\IsForm
		FreeList(sKeys())
		ProcedureReturn
	EndIf

	iCaret	= SendEditorMessage(#SCI_GETCURRENTPOS)
	sBefore	= sZC_Snip_Range(SendEditorMessage(#SCI_POSITIONFROMLINE, SendEditorMessage(#SCI_LINEFROMPOSITION, iCaret)), iCaret)

	If bZC_Snip_InCode(sBefore) = #False
		ChangeStatus(sZC_Tr("Snippets: not in a string or a comment"), 3000)	; [ZC-Lang3] in the IDE's language
		FreeList(sKeys())
		ProcedureReturn
	EndIf

	ZC_Snip_Load()

	If MapSize(gstZCSnip()) = 0
		ChangeStatus(sZC_Tr("Snippets: there are none - Edit > Edit Snippets... to make some"), 4000)	; [ZC-Lang3] in the IDE's language
		FreeList(sKeys())
		ProcedureReturn
	EndIf

	If giZCSnipMenu And IsMenu(giZCSnipMenu)
		FreeMenu(giZCSnipMenu)
	EndIf

	giZCSnipMenu = CreatePopupMenu(#PB_Any)

	If giZCSnipMenu = 0
		FreeList(sKeys())
		ProcedureReturn
	EndIf

	ClearList(gsZCSnipMenu())

	ForEach gsZCSnipGroup()
		ClearList(sKeys())

		ForEach gstZCSnip()

			If LCase(gstZCSnip()\sGroup) = LCase(gsZCSnipGroup())
				AddElement(sKeys())
				sKeys() = MapKey(gstZCSnip())
			EndIf

		Next

		If ListSize(sKeys()) = 0
			Continue
		EndIf

		SortList(sKeys(), #PB_Sort_Ascending | #PB_Sort_NoCase)
		OpenSubMenu(gsZCSnipGroup())

		ForEach sKeys()

			If iItem > #MENU_ZCSnipLast - #MENU_ZCSnipFirst
				Break
			EndIf

			FindMapElement(gstZCSnip(), sKeys())
			MenuItem(#MENU_ZCSnipFirst + iItem, sKeys() + "   -   " + gstZCSnip()\sDesc)
			AddElement(gsZCSnipMenu())
			gsZCSnipMenu() = sKeys()
			iItem + 1
		Next

		CloseSubMenu()
	Next

	FreeList(sKeys())	; cleanup

	; at the cursor, just under its line (screen position, as the menu wants it)
	; [ZC-SnipPos] changed 25/11/2026 - Windows: the editor's own screen place from Windows (ClientToScreen) - GadgetX()
	; with #PB_Gadget_ScreenCoordinate gave the same wrong place every time for the editor
	CompilerIf #CompileWindows
		Protected ptAt.POINT

		ptAt\x = SendEditorMessage(#SCI_POINTXFROMPOSITION, 0, iCaret)
		ptAt\y = SendEditorMessage(#SCI_POINTYFROMPOSITION, 0, iCaret) + SendEditorMessage(#SCI_TEXTHEIGHT, SendEditorMessage(#SCI_LINEFROMPOSITION, iCaret))
		ClientToScreen_(GadgetID(*ActiveSource\EditorGadget), @ptAt)

		; [ZC-SnipFix] Windows' own TrackPopupMenu with those pixels (DisplayPopupMenu() still put it in one place); the
		; item picked comes to the main window as a menu event, as before
		TrackPopupMenu_(MenuID(giZCSnipMenu), #TPM_LEFTALIGN | #TPM_TOPALIGN | #TPM_RIGHTBUTTON, ptAt\x, ptAt\y, 0, WindowID(#WINDOW_Main), 0)
		ProcedureReturn
	CompilerElse
		iX = GadgetX(*ActiveSource\EditorGadget, #PB_Gadget_ScreenCoordinate) + DesktopUnscaledX(SendEditorMessage(#SCI_POINTXFROMPOSITION, 0, iCaret))
		iY = GadgetY(*ActiveSource\EditorGadget, #PB_Gadget_ScreenCoordinate) + DesktopUnscaledY(SendEditorMessage(#SCI_POINTYFROMPOSITION, 0, iCaret) + SendEditorMessage(#SCI_TEXTHEIGHT, SendEditorMessage(#SCI_LINEFROMPOSITION, iCaret)))
	CompilerEndIf

	DisplayPopupMenu(giZCSnipMenu, WindowID(#WINDOW_Main), iX, iY)	; its events come to the main window (MainMenuEvent)
EndProcedure

; [ZC-SnipKey] a snippet picked from that menu (MainMenuEvent): written in at the cursor
Procedure ZC_Snip_FromMenu(iItem.i)
	Protected iCaret.i, sBefore.s

	If *ActiveSource = 0 Or *ActiveSource = *ProjectInfo Or *ActiveSource\IsCode = 0 Or SelectElement(gsZCSnipMenu(), iItem) = 0
		ProcedureReturn
	EndIf

	iCaret	= SendEditorMessage(#SCI_GETCURRENTPOS)
	sBefore	= sZC_Snip_Range(SendEditorMessage(#SCI_POSITIONFROMLINE, SendEditorMessage(#SCI_LINEFROMPOSITION, iCaret)), iCaret)
	ZC_Snip_Write(gsZCSnipMenu(), iCaret, iCaret, sBefore)
EndProcedure

; Edit > Edit Snippets...: ZC_Snippets.txt opened in the editor (made first if need be)
Procedure ZC_SnipEdit()
	gqZCSnipLooked = 0
	gqZCSnipDate = -1
	ZC_Snip_Load()
	LoadSourceFile(sZC_SettingsPath() + #ZC_Snip_File$)	; [ZC-Portable] beside the preferences (was PureBasicConfigPath())
EndProcedure

; [ZC-SnipSave] is this line of ZC_Snippets.txt a [keyword] or a [[collection]] line?
Procedure.b bZC_Snip_Header(sLine.s)
	Protected iEnd.i = FindString(sLine, "]")

	If Left(sLine, 2) = "[[" And FindString(sLine, "]]") > 3
		ProcedureReturn #True
	EndIf

	If Left(sLine, 1) = "[" And iEnd > 2 And bZC_Nav_ValidName(Mid(sLine, 2, iEnd - 2), #ZC_Nav_KindProc)
		ProcedureReturn #True
	EndIf

	ProcedureReturn #False
EndProcedure

; [ZC-SnipSave] the snippet put into ZC_Snippets.txt under its collection (one of the same keyword taken out first).
; #True = written
Procedure.b bZC_Snip_SaveToFile(sKey.s, sDesc.s, sGroup.s, List sCode.s())
	Protected NewList sLine.s(), sFile.s = sZC_SettingsPath() + #ZC_Snip_File$, iFile.i, sText.s, bTake.b	; [ZC-Portable] beside the preferences (was PureBasicConfigPath())
	Protected *pAt, bFound.b, sLow.s, bGeneral.b = Bool(LCase(sGroup) = LCase(#ZC_Snip_General$))

	ZC_Snip_Load()		; made first if it isn't there yet
	iFile = ReadFile(#PB_Any, sFile)

	If iFile
		ReadStringFormat(iFile)

		While Eof(iFile) = 0
			sText = RTrim(RemoveString(ReadString(iFile, #PB_UTF8), #CR$))

			; the old one of this keyword left out (its header line to the next header line)
			If bZC_Snip_Header(sText)
				bTake = Bool(LCase(Left(sText, Len(sKey) + 2)) = "[" + LCase(sKey) + "]")
			EndIf

			If bTake = #False
				AddElement(sLine())
				sLine() = sText
			EndIf

		Wend

		CloseFile(iFile)
	EndIf

	; where it goes: before the next collection's [[...]] after its own - for General, before the first [[...]]
	ForEach sLine()
		sLow = LCase(Trim(sLine()))

		If bGeneral And bFound = #False And Left(sLow, 2) = "[[" And sLow <> "[[" + LCase(#ZC_Snip_General$) + "]]"
			*pAt	= @sLine()
			bFound	= #True
			Break
		EndIf

		If bFound And Left(sLow, 2) = "[["
			*pAt = @sLine()
			Break
		EndIf

		If sLow = "[[" + LCase(sGroup) + "]]"
			bFound = #True
		EndIf

	Next

	If *pAt
		ChangeCurrentElement(sLine(), *pAt)
		InsertElement(sLine())		; above it
	Else
		LastElement(sLine())

		If bFound = #False And bGeneral = #False		; a new collection, at the end
			AddElement(sLine())
			sLine() = ""
			AddElement(sLine())
			sLine() = "[[" + sGroup + "]]"
		EndIf

		AddElement(sLine())
	EndIf

	sLine() = ""
	AddElement(sLine())
	sLine() = "[" + sKey + "] " + sDesc

	ForEach sCode()
		AddElement(sLine())
		sLine() = sCode()
	Next

	AddElement(sLine())
	sLine() = ""

	; written back
	iFile = CreateFile(#PB_Any, sFile, #PB_UTF8)

	If iFile = 0
		FreeList(sLine())
		ProcedureReturn #False
	EndIf

	WriteStringFormat(iFile, #PB_UTF8)

	ForEach sLine()
		WriteStringN(iFile, sLine(), #PB_UTF8)
	Next

	CloseFile(iFile)
	FreeList(sLine())		; cleanup
	gqZCSnipDate	= -1	; read again next time
	gqZCSnipLooked	= 0
	ProcedureReturn #True
EndProcedure

; [ZC-SnipSave] Edit > Save Selection as Snippet...: the selected code saved as a snippet (keyword, description and
; collection asked for). Its lines keep their indent from the least indented one; a $ in it is written $$.
Procedure ZC_SnipSave()
	Protected NewList sCode.s(), iSelA.i, iSelB.i, iA.i, iB.i, iLine.i, sText.s, sLead.s, bFirst.b = #True
	Protected iXml.i, iDlg.i, iWin.i, iKey.i, iDesc.i, iGroup.i, iCode.i, iSave.i, iCancel.i, iEvent.i, bDone.b
	Protected sKey.s, sDesc.s, sGroup.s, sShow.s, iPos.i

	If *ActiveSource = 0 Or *ActiveSource = *ProjectInfo Or *ActiveSource\IsCode = 0 Or *ActiveSource\IsForm
		FreeList(sCode())
		ProcedureReturn
	EndIf

	iSelA = SendEditorMessage(#SCI_GETSELECTIONSTART)
	iSelB = SendEditorMessage(#SCI_GETSELECTIONEND)

	If iSelA = iSelB
		ChangeStatus(sZC_Tr("Save Selection as Snippet: select the code first"), 4000)	; [ZC-Lang3] in the IDE's language
		FreeList(sCode())
		ProcedureReturn
	EndIf

	iA = SendEditorMessage(#SCI_LINEFROMPOSITION, iSelA)
	iB = SendEditorMessage(#SCI_LINEFROMPOSITION, iSelB)

	If iB > iA And iSelB = SendEditorMessage(#SCI_POSITIONFROMLINE, iB)
		iB - 1		; ends at the very start of a line: that line isn't in it
	EndIf

	; the lines (one line: just what is selected; more: the whole lines)
	If iA = iB And SendEditorMessage(#SCI_LINEFROMPOSITION, iSelB) = iA
		AddElement(sCode())
		sCode() = sZC_Snip_Range(iSelA, iSelB)
	Else

		For iLine = iA To iB
			AddElement(sCode())
			sCode() = RTrim(RTrim(GetLine(iLine), #TAB$))
		Next

	EndIf

	; the indent they all have, taken off
	ForEach sCode()

		If Trim(ReplaceString(sCode(), #TAB$, " ")) <> ""
			sText	= sCode()
			iPos	= 1

			While Mid(sText, iPos, 1) = " " Or Mid(sText, iPos, 1) = #TAB$
				iPos + 1
			Wend

			If bFirst
				sLead	= Left(sText, iPos - 1)
				bFirst	= #False
			Else

				While sLead <> "" And Left(sText, Len(sLead)) <> sLead
					sLead = Left(sLead, Len(sLead) - 1)
				Wend

			EndIf

		EndIf

	Next

	ForEach sCode()

		If Left(sCode(), Len(sLead)) = sLead
			sCode() = Mid(sCode(), Len(sLead) + 1)
		EndIf

		sCode() = ReplaceString(sCode(), "$", "$$")		; not a part to fill in
		sShow + sCode() + #CRLF$
	Next

	; the window: keyword, description, collection
	ZC_Snip_Load()
	iXml = iZC_DlgLang_CatchXML(#PB_Any, ?ZCSnipXmlStart, ?ZCSnipXmlEnd - ?ZCSnipXmlStart)	; [ZC-DlgLang] was CatchXML(): the texts in the IDE's language

	If iXml = 0 Or XMLStatus(iXml) <> #PB_XML_Success

		If iXml
			FreeXML(iXml)
		EndIf

		FreeList(sCode())
		ProcedureReturn
	EndIf

	iDlg = CreateDialog(#PB_Any)

	If iDlg = 0 Or OpenXMLDialog(iDlg, iXml, "snipsave", #PB_Ignore, #PB_Ignore, #PB_Ignore, #PB_Ignore, WindowID(#WINDOW_Main)) = 0

		If iDlg
			FreeDialog(iDlg)
		EndIf

		FreeXML(iXml)
		FreeList(sCode())
		ProcedureReturn
	EndIf

	iWin	= DialogWindow(iDlg)
	iKey	= DialogGadget(iDlg, "StrKey")
	iDesc	= DialogGadget(iDlg, "StrDesc")
	iGroup	= DialogGadget(iDlg, "CmbGroup")
	iCode	= DialogGadget(iDlg, "EdtCode")
	iSave	= DialogGadget(iDlg, "BtnSave")
	iCancel	= DialogGadget(iDlg, "BtnCancel")
	SetWindowTitle(iWin, GetWindowTitle(iWin) + "  (Snippets v" + #ZC_Ver_Snippets$ + ")")

	ForEach gsZCSnipGroup()
		AddGadgetItem(iGroup, -1, gsZCSnipGroup())
	Next

	If ListSize(gsZCSnipGroup()) = 0
		AddGadgetItem(iGroup, -1, #ZC_Snip_General$)
	EndIf

	SetGadgetState(iGroup, 0)
	SetGadgetText(iCode, sShow)
	AddKeyboardShortcut(iWin, #PB_Shortcut_Escape, 1)
	RefreshDialog(iDlg)
	ResizeWindow(iWin, #PB_Ignore, #PB_Ignore, DesktopScaledX(640), DesktopScaledY(460))
	HideWindow(iWin, #False, #PB_Window_WindowCentered)
	DisableWindow(#WINDOW_Main, #True)
	SetActiveGadget(iKey)

	Repeat
		iEvent = WaitWindowEvent()

		If EventWindow() <> iWin
			DispatchEvent(iEvent)		; the rest of the IDE carries on as normal
			Continue
		EndIf

		Select iEvent
			Case #PB_Event_CloseWindow
				bDone = #True

			Case #PB_Event_Menu

				If EventMenu() = 1		; Esc
					bDone = #True
				EndIf

			Case #PB_Event_Gadget

				Select EventGadget()
					Case iCancel
						bDone = #True

					Case iSave
						sKey	= LCase(Trim(GetGadgetText(iKey)))
						sDesc	= Trim(GetGadgetText(iDesc))
						sGroup	= Trim(RemoveString(RemoveString(GetGadgetText(iGroup), "["), "]"))

						If sGroup = ""
							sGroup = #ZC_Snip_General$
						EndIf

						If bZC_Nav_ValidName(sKey, #ZC_Nav_KindProc) = #False Or Right(sKey, 1) = "$"
							MessageRequester(sZC_Tr("Save Selection as Snippet"), sZC_Tr("The keyword is letters, digits and _ (not starting with a digit)."), #PB_MessageRequester_Warning)	; [ZC-Lang3] in the IDE's language
							SetActiveGadget(iKey)
						ElseIf FindMapElement(gstZCSnip(), sKey) And MessageRequester(sZC_Tr("Save Selection as Snippet"), sZC_TrF("There is a snippet %1 already (%2). Put this one in its place?", sKey, gstZCSnip()\sGroup), #PB_MessageRequester_YesNo | #PB_MessageRequester_Warning) <> #PB_MessageRequester_Yes	; [ZC-Lang3] in the IDE's language
							SetActiveGadget(iKey)
						ElseIf bZC_Snip_SaveToFile(sKey, sDesc, sGroup, sCode())
							ChangeStatus(sZC_TrF("Snippet %1 saved in %2 - type %1 then Ctrl+J", sKey, sGroup), 6000)	; [ZC-Lang3] in the IDE's language
							bDone = #True
						Else
							MessageRequester(sZC_Tr("Save Selection as Snippet"), sZC_TrF("Could not write %1", sZC_SettingsPath() + #ZC_Snip_File$), #PB_MessageRequester_Error)	; [ZC-Lang3] in the IDE's language	; [ZC-Portable] beside the preferences (was PureBasicConfigPath())
						EndIf

				EndSelect

		EndSelect

	Until bDone

	DisableWindow(#WINDOW_Main, #False)
	FreeDialog(iDlg)
	FreeXML(iXml)
	FreeList(sCode())	; cleanup
	SetActiveWindow(#WINDOW_Main)

	If *ActiveSource
		SetActiveGadget(*ActiveSource\EditorGadget)
	EndIf

EndProcedure

; at shutdown
Procedure ZC_Snip_Free()
	FreeMap(gstZCSnip())
	FreeList(gstZCSnipField())
	FreeList(gsZCSnipMenu())		; [ZC-SnipKey]
	FreeList(gsZCSnipGroup())		; [ZC-SnipGroups]

	If giZCSnipMenu And IsMenu(giZCSnipMenu)
		FreeMenu(giZCSnipMenu)
	EndIf

EndProcedure

DataSection		; [ZC-SnipSave] the Save Selection as Snippet window
	ZCSnipXmlStart:
	IncludeBinary #PB_Compiler_FilePath + "ZC_Snippets.xml"
	ZCSnipXmlEnd:
EndDataSection
