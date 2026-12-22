; --------------------------------------------------------------------------------------------
;  [ZC-Licence] Copyright (c) 2026 Zeb (github.com/sZebuddi). Written by Zeb & Claude.
;  Part of an unofficial modified PureBasic IDE. Licensed under the GNU GPL v3 -
;  see LICENSE in the project root. Not made or supported by Fantaisie Software.
;  [ZC-Credit] Extra term (GPL v3 s.7b): keep the Zeb & Claude credit - see ZC-NOTICE.txt.
; --------------------------------------------------------------------------------------------
;  [ZC-HoverInfo] New file - added by Zeb & Claude, 2026-11-13
;  Last updated : 22/11/2026 14:12 UK   (version 8 [ZC-HoverValue] the values the source sets: "= 1   (line 23)" under a
;                 variable, field or constant - as written in the code, not live);  22/11/2026 14:05 UK   (version 7 [ZC-HoverField] a tip on a structure field too (*Data\UserID, *Data\Files()\Name):
;                 the path and the field's type, the structure it belongs to, and that field lit in the list;
;                 inside a With block a bare \Field is worked out from the With line above);  20/11/2026 23:10 UK   (version 6 [ZC-HoverSkip] no tip on a Procedure / Declare / Macro / Prototype line: it only repeated the line);  20/11/2026 22:50 UK   (version 5: v4's code preview taken out again - pointless);  20/11/2026 22:39 UK   (version 4 [ZC-HoverCode] a procedure's code above the line - taken out in v5);  17/11/2026 06:10 UK   (version 3 [ZC-Switches] the log off, structure peek has its own Preferences switch);  16/11/2026 22:55 UK   (version 2 [ZC-StructPeek] the fields of a structured variable);  14/11/2026 10:35 UK   (version 1 + [ZC-HoverLog] a test log, %TEMP%\ZC_HoverInfo.log, while #ZC_HoverLog = 1)
;
;  When no program is being debugged and the mouse rests on a word in the editor (#SCN_DWELLSTART), a
;  tip says what the word is - the same text as the status bar's quick help, plus:
;    - a procedure of the source: the return type it is declared with (Procedure.b bName(...))
;    - a variable / array / list / map: its type ("iCount.i", "List sNames.s()")
;    - a name with a type prefix (b i l w q f d a c u s + a capital or _) whose type doesn't match it:
;      a [!] line saying so (Zeb's rule: the prefix matches the type)
;    - [ZC-StructPeek] a variable of a structure (sCust.Customer, *pItem.Item, List stHits.Hit()): its fields
;      listed under the tip, one per line, with their types (at most #ZC_Hover_MaxFields, then "... and N more")
;    - [ZC-HoverField] a structure field after a \ (*Data\UserID, gPoint\iX, *Data\Files()\Name): the path with the
;      field's type, then the structure the field belongs to with that field lit (Scintilla's call tip highlight);
;      a bare \Field inside With ... EndWith takes its type from the With line (nested Withs too)
;    - [ZC-HoverValue] the values the source sets it to: "Set in the source:  = 1   (line 23)" for a variable, a field path
;      (*th1\UserID = 1) or a constant (#Max = 10) - only as written in the code under that same name (a pointer to the
;      same data under another name, or a change while running, isn't seen); at most #ZC_Hover_MaxValues lines
;  The tip is Scintilla's own call tip (#SCI_CALLTIPSHOW), not a PB window or canvas.
;  [ZC-HoverSkip] No tip on a line that declares names (Procedure..., Declare..., Macro, Prototype...): it would only
;  repeat what the line already shows.
;  Preferences > Editor > "Show what a word is when the mouse rests on it" (iZCHoverInfo) switches it off.
;  ScintillaHighlighting.pb calls ZC_HoverInfo() where the IDE's own call was left out ("Todo").
; --------------------------------------------------------------------------------------------

#ZC_HoverLog = 0		; [ZC-Switches] changed: was 1 (the test is done) - [ZC-HoverLog] 1 = write what happens to %TEMP%\ZC_HoverInfo.log (to find why no tip shows), 0 = off

; [ZC-HoverLog] one line onto the end of the test log
Procedure ZC_HoverLog(sText.s)

	CompilerIf #ZC_HoverLog
		Protected iFile.i = OpenFile(#PB_Any, GetTemporaryDirectory() + "ZC_HoverInfo.log", #PB_File_Append | #PB_UTF8)

		If iFile
			WriteStringN(iFile, FormatDate("%hh:%ii:%ss", Date()) + "  " + sText)
			CloseFile(iFile)
		EndIf
	CompilerEndIf

EndProcedure

; the return type a procedure of the active source is declared with: "b", "s" ... "" = none given (.i),
; "-" = not found in the active source (another file, or not a procedure)
Procedure.s sZC_Hover_ProcType(sName.s)
	Protected iEnd.i, iFrom.i, iFound.i, iLine.i, iAt.i, iBytes.i, *pName
	Protected iOldFlags.i, iOldStart.i, iOldEnd.i, sLine.s, sHead.s, sResult.s = "-"

	iEnd		= SendEditorMessage(#SCI_GETLENGTH)
	iOldFlags	= SendEditorMessage(#SCI_GETSEARCHFLAGS)
	iOldStart	= SendEditorMessage(#SCI_GETTARGETSTART)
	iOldEnd		= SendEditorMessage(#SCI_GETTARGETEND)
	*pName		= ToUTF8(sName + "(")
	iBytes		= MemorySize(*pName) - 1

	SendEditorMessage(#SCI_SETSEARCHFLAGS, 0)					; not case sensitive, as PureBasic

	Repeat
		SendEditorMessage(#SCI_SETTARGETSTART, iFrom)
		SendEditorMessage(#SCI_SETTARGETEND, iEnd)
		iFound = SendEditorMessage(#SCI_SEARCHINTARGET, iBytes, *pName)

		If iFound < 0
			Break
		EndIf

		iLine	= SendEditorMessage(#SCI_LINEFROMPOSITION, iFound)
		sLine	= LCase(Trim(ReplaceString(GetLine(iLine), #TAB$, " ")))
		iAt		= FindString(sLine, LCase(sName) + "(")

		; "Procedure[C|DLL|CDLL][.type] Name(" - the name a whole word, straight after the keyword
		If iAt And Left(sLine, 9) = "procedure" And Left(sLine, 15) <> "procedurereturn"
			sHead = Trim(Left(sLine, iAt - 1))

			If FindString(sHead, " ") = 0 Or Trim(StringField(sHead, 2, " ")) = ""
				sHead = StringField(sHead, 1, " ")
				iAt = FindString(sHead, ".")

				If iAt
					sResult = Trim(Mid(sHead, iAt + 1))
				Else
					sResult = ""
				EndIf

				Break
			EndIf

		EndIf

		iFrom = iFound + iBytes
	ForEver

	SendEditorMessage(#SCI_SETSEARCHFLAGS, iOldFlags)
	SendEditorMessage(#SCI_SETTARGETSTART, iOldStart)
	SendEditorMessage(#SCI_SETTARGETEND, iOldEnd)
	ProcedureReturn sResult
EndProcedure

; the [!] line when a name's type prefix doesn't match its type; "" = fine, or no prefix
Procedure.s sZC_Hover_PrefixNote(sName.s, sType.s, bProc.b, bContainer.b = #False)
	Protected sFirst.s = Left(sName, 1), sSecond.s = Mid(sName, 2, 1)

	If FindString("bilwqfdacus", sFirst) = 0 Or sFirst = ""
		ProcedureReturn ""
	EndIf

	If (sSecond < "A" Or sSecond > "Z") And sSecond <> "_"
		ProcedureReturn ""									; iCount, sName ... not "index", "data"
	EndIf

	If bContainer And sFirst = "a"
		ProcedureReturn ""									; aNames.s(): "a" for an array, not .a
	EndIf

	sType = LCase(sType)

	If sType = ""
		sType = "i"											; PureBasic's default
	EndIf

	If Len(sType) > 1 Or sType = sFirst
		ProcedureReturn ""									; a structure, or it matches
	EndIf

	If bProc
		ProcedureReturn #LF$ + "[!] the name says ." + sFirst + " but it returns ." + sType
	EndIf

	ProcedureReturn #LF$ + "[!] the name says ." + sFirst + " but it is ." + sType
EndProcedure

#ZC_Hover_MaxValues = 3	; [ZC-HoverValue] most "= value" lines in a tip

; [ZC-HoverValue] added 22/11/2026 - a line's statements without its comment (split at colons outside strings), into sOut()
Procedure ZC_Hover_Statements(sLine.s, List sOut.s())
	Protected iPos.i, sChar.s, sNow.s, bString.b

	For iPos = 1 To Len(sLine)
		sChar = Mid(sLine, iPos, 1)

		If sChar = #DQUOTE$
			bString = 1 - bString
		ElseIf bString = #False And sChar = ";"	; the comment
			Break
		ElseIf bString = #False And sChar = ":" And Mid(sLine, iPos + 1, 1) <> ":" And Mid(sLine, iPos - 1, 1) <> ":"	; not Module::Name
			AddElement(sOut())
			sOut() = sNow
			sNow   = ""
			Continue
		EndIf

		sNow + sChar
	Next

	AddElement(sOut())
	sOut() = sNow
EndProcedure

; [ZC-HoverValue] added 22/11/2026 - where the source sets sPath (a variable, *pointer, field path or #constant):
; "Set in the source:" + one line per place ("= 1   (line 23)"), "" = nowhere
Procedure.s sZC_Hover_Assigned(sPath.s)
	Protected NewList sStatement.s()
	Protected iLines.i, iLine.i, iFound.i, iEnd.i, sWant.s, sCode.s, sLow.s, sValue.s, sOut.s

	sWant  = LCase(RemoveString(RemoveString(sPath, " "), #TAB$))
	iLines = SendEditorMessage(#SCI_GETLINECOUNT)

	If sWant = ""
		FreeList(sStatement())
		ProcedureReturn ""
	EndIf

	For iLine = 0 To iLines - 1
		ClearList(sStatement())
		ZC_Hover_Statements(GetLine(iLine), sStatement())

		ForEach sStatement()
			sCode = Trim(ReplaceString(sStatement(), #TAB$, " "))
			sLow  = LCase(RemoveString(sCode, " "))

			Select StringField(LCase(sCode), 1, " ")	; "Global *p.Item = ..." / "Protected iCount.i = 5": the name follows the keyword
				Case "global", "protected", "define", "static", "shared", "threaded"
					sLow = LCase(RemoveString(Mid(sCode, FindString(sCode, " ") + 1), " "))
			EndSelect

			If Left(sLow, Len(sWant)) <> sWant
				Continue
			EndIf

			iEnd = Len(sWant) + 1

			If Mid(sLow, iEnd, 1) = "."	; a type after the name (iCount.i = 5)
				iEnd + 1

				While FindString("abcdefghijklmnopqrstuvwxyz0123456789_", Mid(sLow, iEnd, 1)) And iEnd <= Len(sLow)
					iEnd + 1
				Wend

			EndIf

			If Mid(sLow, iEnd, 1) <> "=" Or Mid(sLow, iEnd + 1, 1) = "="	; not set here (iCountX, a compare ...)
				Continue
			EndIf

			iFound + 1

			If iFound <= #ZC_Hover_MaxValues
				sValue = Trim(Mid(sCode, FindString(sCode, "=") + 1))

				If Len(sValue) > 40
					sValue = Left(sValue, 40) + "..."
				EndIf

				sOut + #LF$ + "    = " + sValue + "   (line " + Str(iLine + 1) + ")"
			EndIf

		Next

	Next

	FreeList(sStatement())	; cleanup

	If iFound > #ZC_Hover_MaxValues
		sOut + #LF$ + "    ... and " + Str(iFound - #ZC_Hover_MaxValues) + " more"
	EndIf

	If sOut <> ""
		sOut = #LF$ + "Set in the source:" + sOut
	EndIf

	ProcedureReturn sOut
EndProcedure

CompilerIf #ZC_StructPeek	; [ZC-Features]
#ZC_Hover_MaxFields = 20		; [ZC-StructPeek] most fields listed in the tip
#ZC_Hover_LitColour = $00D7FF	; [ZC-HoverField] BGR: the lit field in the tip (gold)

Global giZCHoverLitStart.i = -1	; [ZC-HoverField] the lit field: where it starts / ends in the text sZC_Hover_Fields() returns (characters, -1 = none)
Global giZCHoverLitEnd.i   = -1
Global gsZCHoverFieldKind.s		; [ZC-HoverField] set by sZC_Hover_FieldType(): "List", "Array", "Map" or ""

; [ZC-StructPeek] added 16/11/2026 - the fields of structure sType, one per line for under the tip ("" = not a structure, or not found)
Procedure.s sZC_Hover_Fields(sType.s, sLit.s = "")	; [ZC-HoverField] + sLit: the field to light up (its place goes in giZCHoverLitStart / End)
	Protected NewList sField.s()
	Protected sOut.s, sName.s, sKind.s, sFieldType.s, iCount.i, iMore.i, sHead.s

	giZCHoverLitStart	= -1	; [ZC-HoverField]
	giZCHoverLitEnd		= -1

	Select LCase(sType)
		Case "", "a", "b", "c", "d", "f", "i", "l", "q", "s", "u", "w", "ascii", "byte", "character", "double", "float", "integer", "long", "quad", "string", "unicode", "word"
			FreeList(sField())
			ProcedureReturn ""										; a basic type: no fields
	EndSelect

	If FindStructure(sType, sField())

		ForEach sField()
			sName = StructureFieldName(sField())

			If sName = ""
				Continue
			EndIf

			iCount + 1

			If iCount > #ZC_Hover_MaxFields
				iMore + 1
				Continue
			EndIf

			sKind		= StructureFieldKind(sField())
			sFieldType	= StructureFieldType(sField())
			sOut + #LF$ + "    "

			If sLit <> "" And LCase(sName) = LCase(RemoveString(sLit, "$"))	; [ZC-HoverField] this field's line is lit from here ...
				giZCHoverLitStart = Len(sOut)
			EndIf

			If sKind <> ""
				sOut + sKind + " "
			EndIf

			If FindString(sField(), "*")
				sOut + "*"											; a pointer field
			EndIf

			sOut + sName

			If sFieldType <> ""
				sOut + "." + sFieldType
			EndIf

			If sKind <> ""
				sOut + "()"
			EndIf

			If giZCHoverLitStart >= 0 And giZCHoverLitEnd < 0	; [ZC-HoverField] ... to here
				giZCHoverLitEnd = Len(sOut)
			EndIf

		Next

		If iMore
			sOut + #LF$ + "    ... and " + Str(iMore) + " more"
		EndIf

		If sOut <> ""
			sHead = #LF$ + "Structure " + sType + ":"
			sOut  = sHead + sOut

			If giZCHoverLitStart >= 0	; [ZC-HoverField] the heading went in front
				giZCHoverLitStart	+ Len(sHead)
				giZCHoverLitEnd		+ Len(sHead)
			EndIf

		EndIf

	EndIf

	FreeList(sField())
	ProcedureReturn sOut
EndProcedure

; [ZC-HoverField] added 22/11/2026 - the type of field sField in structure sStructure ("" = .i, "-" = no such field);
; its kind ("List", "Array", "Map" or "") goes in gsZCHoverFieldKind
Procedure.s sZC_Hover_FieldType(sStructure.s, sField.s)
	Protected NewList sLines.s()
	Protected sResult.s = "-"

	gsZCHoverFieldKind = ""

	If FindStructure(sStructure, sLines())

		ForEach sLines()

			If LCase(StructureFieldName(sLines())) = LCase(RemoveString(sField, "$"))
				sResult				= StructureFieldType(sLines())
				gsZCHoverFieldKind	= StructureFieldKind(sLines())
				Break
			EndIf

		Next

	EndIf

	FreeList(sLines())	; cleanup
	ProcedureReturn sResult
EndProcedure

Declare.s sZC_Hover_ExprType(sLine.s, iLine.i, iStart.i, sExpr.s)

; [ZC-HoverField] the With ... EndWith block line iLine is in: its line number (-1 = not in one), its text in *sWith,
; the column (0 based) where its expression starts in *iStart
Procedure.i iZC_Hover_FindWith(iLine.i, *sWith.String, *iStart.Integer)
	Protected iIndex.i, iDepth.i, sText.s, sFirst.s, iAt.i

	For iIndex = iLine - 1 To 0 Step -1
		sText  = GetLine(iIndex)
		sFirst = LCase(StringField(Trim(ReplaceString(sText, #TAB$, " ")), 1, " "))

		Select sFirst
			Case "endwith"
				iDepth + 1

			Case "with"

				If iDepth = 0
					iAt = FindString(LCase(sText), "with")	; the expression starts after "With "
					iAt + 4

					While Mid(sText, iAt, 1) = " " Or Mid(sText, iAt, 1) = #TAB$
						iAt + 1
					Wend

					*sWith\s	= sText
					*iStart\i	= iAt - 1
					ProcedureReturn iIndex
				EndIf

				iDepth - 1

			Case "procedure", "procedurec", "proceduredll", "procedurecdll", "endprocedure"	; a With can't reach over these
				Break
		EndSelect

	Next

	ProcedureReturn -1
EndProcedure

; [ZC-HoverField] the type of an expression like *Data, gPoint, *Data\Files() or \Sub (inside another With) that starts
; at column iStart (0 based) of line iLine ("" = can't tell)
Procedure.s sZC_Hover_ExprType(sLine.s, iLine.i, iStart.i, sExpr.s)
	Protected iIndex.i, iCut.i, iWithLine.i, sPart.s, sType.s, sNext.s, *Item.SourceItem, iOutType.i
	Protected sWith.String, iWithStart.Integer

	sExpr = Trim(StringField(StringField(sExpr, 1, ";"), 1, ":"))	; no comment, nothing after a colon

	If Left(sExpr, 1) = "\"	; a nested With (With \Sub): the outer With gives the start
		iWithLine = iZC_Hover_FindWith(iLine, @sWith, @iWithStart)

		If iWithLine < 0
			ProcedureReturn ""
		EndIf

		sType = sZC_Hover_ExprType(sWith\s, iWithLine, iWithStart\i, Mid(sWith\s, iWithStart\i + 1))
		sExpr = Mid(sExpr, 2)
	Else

		If Left(sExpr, 1) = "*"	; the parser finds a pointer by its name, after the *
			iStart + 1
		EndIf

		*Item = LocateSourceItem(@*ActiveSource\Parser, iLine, CharsToBytes(sLine, 0, *ActiveSource\Parser\Encoding, iStart))

		If *Item = 0
			ProcedureReturn ""
		EndIf

		sType = ResolveItemType(*Item, iLine, @iOutType)
		iCut  = FindString(sExpr, "\")	; the fields after the variable

		If iCut
			sExpr = Mid(sExpr, iCut + 1)
		Else
			sExpr = ""
		EndIf

	EndIf

	For iIndex = 1 To CountString(sExpr, "\") + 1	; each field: the type it has
		sPart = Trim(StringField(StringField(StringField(sExpr, iIndex, "\"), 1, "("), 1, "["))

		If sPart = "" Or sType = ""
			Continue
		EndIf

		sNext = sZC_Hover_FieldType(sType, sPart)

		If sNext = "-"
			sType = ""
		Else
			sType = sNext
		EndIf

	Next

	ProcedureReturn sType
EndProcedure

; [ZC-HoverField] added 22/11/2026 - the tip for a field: sWord at iCol (0 based) of sLine comes right after a "\"
; e.g. *Data\Files()\Name: walks back to the variable (*Data), takes its type from the parser, then each field's type
; from its structure. "" = can't tell (a With block's \Field, an unknown type ...)
Procedure.s sZC_Hover_FieldTip(sLine.s, iLine.i, iCol.i, sWord.s)
	Protected NewList sPart.s()
	Protected iPos.i = iCol, iEnd.i, iDepth.i, iBase.i, iOutType.i, sChar.s, sType.s, sNext.s, sHead.s, sTip.s, *Item.SourceItem
	Protected bWith.b, iWithLine.i, sWith.String, iWithStart.Integer, sWithText.s

	giZCHoverLitStart	= -1
	giZCHoverLitEnd		= -1

	; walk back over "name\", "name()\", "name(1)\" ... to the variable at the start (iPos is the 1-based place of a "\")
	While iPos >= 1 And Mid(sLine, iPos, 1) = "\"
		iPos - 1

		If iPos >= 1 And (Mid(sLine, iPos, 1) = ")" Or Mid(sLine, iPos, 1) = "]")	; skip ( ... ) / [ ... ]
			iDepth = 0

			Repeat
				sChar = Mid(sLine, iPos, 1)

				If sChar = ")" Or sChar = "]"
					iDepth + 1
				ElseIf sChar = "(" Or sChar = "["
					iDepth - 1
				EndIf

				iPos - 1
			Until iDepth = 0 Or iPos < 1

		EndIf

		iEnd = iPos

		While iPos >= 1 And FindString("abcdefghijklmnopqrstuvwxyz0123456789_$", LCase(Mid(sLine, iPos, 1)))
			iPos - 1
		Wend

		If iEnd = iPos	; no name before the "\": a With block's \Field - the With line above says what it is
			bWith = #True
			iBase = iPos
			Break
		EndIf

		ResetList(sPart())	; in front: the parts end up in reading order
		AddElement(sPart())
		sPart() = Mid(sLine, iPos + 1, iEnd - iPos)
		iBase   = iPos		; 0-based column of the leftmost name so far
	Wend

	If bWith	; the With block's expression gives the start; every part of the path is then a field
		iWithLine = iZC_Hover_FindWith(iLine, @sWith, @iWithStart)

		If iWithLine < 0
			FreeList(sPart())
			ProcedureReturn ""
		EndIf

		sWithText = Trim(StringField(StringField(Mid(sWith\s, iWithStart\i + 1), 1, ";"), 1, ":"))
		sType     = sZC_Hover_ExprType(sWith\s, iWithLine, iWithStart\i, sWithText)
		ResetList(sPart())	; NextElement() below starts at the first part
	Else

		If FirstElement(sPart()) = 0
			FreeList(sPart())
			ProcedureReturn ""
		EndIf

		; the variable's type, from the parser (as the tip on the variable itself)
		*Item = LocateSourceItem(@*ActiveSource\Parser, iLine, CharsToBytes(sLine, 0, *ActiveSource\Parser\Encoding, iBase))

		If *Item = 0
			FreeList(sPart())
			ProcedureReturn ""
		EndIf

		sType = ResolveItemType(*Item, iLine, @iOutType)
	EndIf

	While sType <> "" And NextElement(sPart())	; each field in the middle of the path: the type it has
		sNext = sZC_Hover_FieldType(sType, sPart())

		If sNext = "-"
			sType = ""
		Else
			sType = sNext
		EndIf

	Wend

	FreeList(sPart())	; cleanup

	If sType = ""	; a basic type has no fields, or a field wasn't found
		ProcedureReturn ""
	EndIf

	sNext = sZC_Hover_FieldType(sType, sWord)	; the field under the mouse

	If sNext = "-"
		ProcedureReturn ""
	EndIf

	If iBase > 0 And Mid(sLine, iBase, 1) = "*"	; the path as written, from the * of a pointer
		iBase - 1
	EndIf

	sHead = Mid(sLine, iBase + 1, iCol - iBase) + sWord

	If bWith	; e.g. "\UserID" is shown as "*Data\UserID" - the With expression in front
		sHead = sWithText + Trim(sHead)
	EndIf

	If sNext = ""
		sHead + ".i"
	Else
		sHead + "." + sNext
	EndIf

	If gsZCHoverFieldKind <> ""
		sHead = gsZCHoverFieldKind + " " + sHead + "()"
	EndIf

	sTip = sZC_Hover_Fields(sType, sWord)	; the structure the field belongs to, the field lit

	If bWith = #False	; [ZC-HoverValue] what the source sets this path to (as written: *th1\UserID = 1)
		sHead + sZC_Hover_Assigned(Mid(sLine, iBase + 1, iCol - iBase) + sWord)
	EndIf

	If giZCHoverLitStart >= 0
		giZCHoverLitStart	+ Len(sHead)
		giZCHoverLitEnd		+ Len(sHead)
	EndIf

	ProcedureReturn sHead + sTip
EndProcedure
CompilerEndIf				; [ZC-StructPeek]

Procedure ZC_HoverInfo(iPosition.i)
	Protected iWordStart.i, iWordEnd.i, iLine.i, iLineStart.i, iOffset.i, iCol.i, iLen.i, iOutType.i
	Protected sLine.s, sWord.s, sText.s, sType.s, sKind.s, *Item.SourceItem

	ZC_HoverLog("ZC_HoverInfo(" + Str(iPosition) + ")  pref = " + Str(iZCHoverInfo))		; [ZC-HoverLog]

	If iZCHoverInfo = 0 Or *ActiveSource = 0 Or *ActiveSource\IsCode = 0
		ProcedureReturn
	EndIf

	iWordStart	= SendEditorMessage(#SCI_WORDSTARTPOSITION, iPosition, #True)
	iWordEnd	= SendEditorMessage(#SCI_WORDENDPOSITION, iPosition, #True)

	If iWordEnd <= iWordStart
		ProcedureReturn
	EndIf

	iLine		= SendEditorMessage(#SCI_LINEFROMPOSITION, iWordStart)
	iLineStart	= SendEditorMessage(#SCI_POSITIONFROMLINE, iLine)
	sLine		= GetContinuationLine(iLine, @iOffset)
	iCol		= SendEditorMessage(#SCI_COUNTCHARACTERS, iLineStart, iWordStart) + iOffset	; 0 based, in sLine
	iLen		= SendEditorMessage(#SCI_COUNTCHARACTERS, iWordStart, iWordEnd)
	sWord		= Mid(sLine, iCol + 1, iLen)

	; [ZC-HoverSkip] added - a Procedure / Declare / Macro / Prototype line: the tip would only repeat the line
	Select LCase(StringField(StringField(Trim(ReplaceString(sLine, #TAB$, " ")), 1, " "), 1, "."))
		Case "procedure", "procedurec", "proceduredll", "procedurecdll", "declare", "declarec", "declaredll", "declarecdll", "macro", "prototype", "prototypec"
			ProcedureReturn
	EndSelect

	If iCol > 0 And Mid(sLine, iCol, 1) = "#"	; [ZC-HoverValue] changed - a constant: its value, when this source sets it (was: no tip)
		sText = sZC_Hover_Assigned("#" + sWord)

		If sText <> ""
			SendEditorMessage(#SCI_CALLTIPSHOW, iPosition, ToUTF8("#" + sWord + sText))
		EndIf

		ProcedureReturn
	EndIf

	CompilerIf #ZC_StructPeek	; [ZC-HoverField] added - a structure field (after a ""): its own tip, the field lit

		If iZCStructPeek And iCol > 0 And Mid(sLine, iCol, 1) = "\"
			sText = sZC_Hover_FieldTip(sLine, iLine, iCol, sWord)

			If sText <> ""
				SendEditorMessage(#SCI_CALLTIPSHOW, iPosition, ToUTF8(sText))

				If giZCHoverLitStart >= 0	; Scintilla counts the tip's text in UTF-8 bytes
					SendEditorMessage(#SCI_CALLTIPSETFOREHLT,	#ZC_Hover_LitColour)
					SendEditorMessage(#SCI_CALLTIPSETHLT,		StringByteLength(Left(sText, giZCHoverLitStart), #PB_UTF8), StringByteLength(Left(sText, giZCHoverLitEnd), #PB_UTF8))
				EndIf

			EndIf

			ProcedureReturn
		EndIf

	CompilerEndIf				; [ZC-HoverField]

	If Mid(sLine, iCol + iLen + 1, 1) = "$" And Right(sWord, 1) <> "$"
		sWord + "$"
	EndIf

	If sWord = "" Or Left(sWord, 1) = "#" Or (Asc(sWord) >= '0' And Asc(sWord) <= '9')
		ProcedureReturn
	EndIf

	sText = GenerateQuickHelpText(sLine, sWord, iLine, iCol)
	ZC_HoverLog("  word [" + sWord + "]  line " + Str(iLine + 1) + "  col " + Str(iCol) + "  quick help [" + sText + "]")	; [ZC-HoverLog]

	If sText <> ""

		; a procedure of this source: with the return type it is declared with, and the prefix check
		If FindString(sText, "(") And IsBasicFunction(UCase(sWord)) = -1 And IsAPIFunction(ToAscii(sWord), Len(sWord)) = -1
			sType = sZC_Hover_ProcType(sWord)

			If sType <> "-"

				If sType = ""
					sText = "Procedure " + sText
				Else
					sText = "Procedure." + sType + " " + sText
				EndIf

				sText + sZC_Hover_PrefixNote(sWord, sType, #True)
			EndIf

		EndIf

	Else
		; a variable, array, list or map
		*Item = LocateSourceItem(@*ActiveSource\Parser, iLine, CharsToBytes(sLine, 0, *ActiveSource\Parser\Encoding, iCol))

		If *Item And (*Item\Type = #ITEM_Variable Or *Item\Type = #ITEM_Array Or *Item\Type = #ITEM_LinkedList Or *Item\Type = #ITEM_Map Or *Item\Type = #ITEM_UnknownBraced)
			sType = ResolveItemType(*Item, iLine, @iOutType)

			Select iOutType
				Case #ITEM_Variable		: sKind = ""
				Case #ITEM_Array		: sKind = "Array "
				Case #ITEM_LinkedList	: sKind = "List "
				Case #ITEM_Map			: sKind = "Map "
				Default					: ProcedureReturn		; a procedure etc.: done above
			EndSelect

			If sType = ""
				sText = sKind + sWord + "   (no type given: .i)"
			Else
				sText = sKind + sWord + "." + sType
			EndIf

			If sKind <> ""
				sText + "()"
			EndIf

			sText + sZC_Hover_PrefixNote(sWord, sType, #False, Bool(sKind <> ""))

			If sKind = ""	; [ZC-HoverValue] a plain variable: what the source sets it to (a pointer with its *)

				If iCol > 0 And Mid(sLine, iCol, 1) = "*"
					sText + sZC_Hover_Assigned("*" + sWord)
				Else
					sText + sZC_Hover_Assigned(sWord)
				EndIf

			EndIf

			CompilerIf #ZC_StructPeek	; [ZC-Features]
				If iZCStructPeek					; [ZC-Switches] added - Preferences > Editor
					sText + sZC_Hover_Fields(sType)	; [ZC-StructPeek] added - its fields, when it is a structure
				EndIf								; [ZC-Switches]
			CompilerEndIf				; [ZC-StructPeek]
		EndIf

	EndIf

	ZC_HoverLog("  tip [" + sText + "]")		; [ZC-HoverLog]

	If sText <> ""
		SendEditorMessage(#SCI_CALLTIPSHOW, iPosition, ToUTF8(sText))
	EndIf

EndProcedure
