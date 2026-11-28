; --------------------------------------------------------------------------------------------
;  [ZC-Licence] Copyright (c) 2026 Zeb (github.com/sZebuddi). Written by Zeb & Claude.
;  Part of an unofficial modified PureBasic IDE. Licensed under the GNU GPL v3 -
;  see LICENSE in the project root. Not made or supported by Fantaisie Software.
;  [ZC-Credit] Extra term (GPL v3 s.7b): keep the Zeb & Claude credit - see ZC-NOTICE.txt.
; --------------------------------------------------------------------------------------------
;  [ZC-Extract] New file - added by Zeb & Claude, 2026-11-25
;  Last updated : 25/11/2026 11:35 UK   (version 3 [ZC-Lang3] its messages in the IDE's language);  25/11/2026 07:35 UK   (version 2 [ZC-ExFix] a fixed-length string (.s{10}) comes in as a .s parameter and
;                 goes back as .s - it was written .s{10} (not taken for a parameter) and returned as .i);
;                 25/11/2026 02:10 UK   (version 1)
;
;  Edit > Extract Procedure (Ctrl+Alt+E, and in the editor's right-click menu): the selected lines become a new
;  procedure, and a call to it goes in their place - in one Undo step.
;
;  How the new procedure is made (from the IDE's parser - so never from strings or comments):
;    - a variable used in the lines that already has a value before them (or is a parameter of the procedure they
;      are in) comes in as a parameter; Globals (and Shared ones) are left as they are - the new procedure sees them
;    - a variable given a value in the lines and used after them goes back as the return value (one only: a
;      procedure returns one value - with more, it says which and stops)
;    - arrays, lists and maps come in as Array / List / Map parameters (PureBasic passes them as they are, so what
;      the lines do to them is kept); a structured variable comes in as a pointer (*stPoint.Point) and its fields
;      are used through it
;    - a variable made in the lines (Protected / Define ...) and only used there stays in the new procedure
;    - the new procedure goes in above the procedure the lines were in (above its comment lines), or for main
;      code above the block they are in; its lines are moved one tab in from where they were
;  It stops (and says why) when the lines can't be moved as they are: ProcedureReturn, Goto, Gosub, Return or a
;  label in them; Break / Continue without their loop; a block (If, For, Select ...) begun or ended outside them;
;  inside a With; a Procedure / Structure / Module ... line in them.
;  Before anything changes: the name is asked for, then the new procedure's first line and the call are shown.
;
;  Built in with code navigation and the Linter (#ZC_Extract: #ZC_Navigate and #ZC_Rules).
; --------------------------------------------------------------------------------------------

#ZC_Ex_KindVar		= 0
#ZC_Ex_KindArray	= 1
#ZC_Ex_KindList		= 2
#ZC_Ex_KindMap		= 3
#ZC_Ex_KindCall		= -1	; only seen with brackets, never made as an array / list / map: a call

Structure ZC_ExVar
	sName.s			; as first written in the lines (Count, Name$, *pMem)
	sType.s			; its type as written where it is made ("i", "s", "point" ...), "" = none written
	iKind.i			; #ZC_Ex_Kind...
	bBefore.b		; used before the lines (in the same procedure / the main code)
	bIn.b			; used in the lines
	bAfter.b		; used after them
	bDeclIn.b		; made in the lines (Protected, Define, Dim, NewList ...)
	bGlobal.b		; a Global / Threaded / Shared one: the new procedure sees it as it is
	bSet.b			; given a value in the lines (x = ..., x + 1, For x = ...)
	iOrder.i		; the order it was first met in the lines (the parameters keep it)
EndStructure

; the first word of a statement, in small letters
Procedure.s sZC_Ex_FirstWord(sStatement.s)
	Protected iPos.i = 1, sLow.s = LCase(Trim(ReplaceString(sStatement, #TAB$, " ")))

	While iPos <= Len(sLow) And FindString("abcdefghijklmnopqrstuvwxyz0123456789_", Mid(sLow, iPos, 1))
		iPos + 1
	Wend

	ProcedureReturn Left(sLow, iPos - 1)
EndProcedure

; the statements of a line (its comment and the inside of its strings left out, split at the colons)
Procedure ZC_Ex_Statements(sLine.s, List sOut.s())
	Protected sCode.s = sZC_Rules_Code(sLine), iField.i

	ClearList(sOut())

	For iField = 1 To CountString(sCode, ":") + 1
		AddElement(sOut())
		sOut() = Trim(ReplaceString(StringField(sCode, iField, ":"), #TAB$, " "))
	Next

EndProcedure

; the tabs and spaces a line starts with
Procedure.s sZC_Ex_Lead(sLine.s)
	Protected iPos.i = 1

	While Mid(sLine, iPos, 1) = " " Or Mid(sLine, iPos, 1) = #TAB$
		iPos + 1
	Wend

	ProcedureReturn Left(sLine, iPos - 1)
EndProcedure

; is the statement giving this variable a value? (sRest: what comes after its name - x = 1, x + 1, x.s = "", x$ = "")
Procedure.b bZC_Ex_Sets(sRest.s)
	Protected iPos.i = 1

	If Left(sRest, 1) = "$"
		sRest = Mid(sRest, 2)
	EndIf

	If Left(sRest, 1) = "."		; its type (.i, .Point, .s{10}) passed over
		iPos = 2

		While FindString("abcdefghijklmnopqrstuvwxyz0123456789_{}", LCase(Mid(sRest, iPos, 1))) And Mid(sRest, iPos, 1) <> ""
			iPos + 1
		Wend

		sRest = Mid(sRest, iPos)
	EndIf

	sRest = Trim(sRest)

	If sRest <> "" And FindString("=+-*/|&%<>!", Left(sRest, 1))
		ProcedureReturn #True
	EndIf

	ProcedureReturn #False
EndProcedure

; can these lines be moved into a procedure as they are? "" = yes, else why not
Procedure.s sZC_Ex_Check(Array aLine.s(1))
	Protected NewList sStat.s(), NewList sBlock.s()
	Protected iLine.i, sWord.s, sCode.s, iLoops.i, sWhy.s
	Protected sOpen.s	= ",if,for,foreach,while,repeat,select,with,compilerif,compilerselect,"
	Protected sStop.s	= ",procedurereturn,goto,gosub,return,fakereturn,procedure,procedurec,proceduredll,procedurecdll,endprocedure,macro,endmacro,structure,endstructure,interface,endinterface,declaremodule,enddeclaremodule,module,endmodule,enumeration,enumerationbinary,endenumeration,datasection,enddatasection,shared,"

	For iLine = 0 To ArraySize(aLine())
		sCode = Trim(ReplaceString(sZC_Rules_Code(aLine(iLine)), #TAB$, " "))

		; a label (Name:) on its own
		If Right(sCode, 1) = ":" And FindString(sCode, " ") = 0 And Len(sCode) > 1
			sWhy = sZC_TrF("line %1 of them is a label (%2)", Str(iLine + 1), sCode)	; [ZC-Lang3] in the IDE's language
			Break
		EndIf

		ZC_Ex_Statements(aLine(iLine), sStat())

		ForEach sStat()
			sWord = sZC_Ex_FirstWord(sStat())

			If sWord = ""
				Continue
			EndIf

			If FindString(sStop, "," + sWord + ",")
				sWhy = sZC_TrF("they have %1 in them (line %2 of them)", sStat(), Str(iLine + 1))	; [ZC-Lang3] in the IDE's language
				Break 2
			EndIf

			If FindString(sOpen, "," + sWord + ",")
				LastElement(sBlock())
				AddElement(sBlock())
				sBlock() = sWord

				If sWord = "for" Or sWord = "foreach" Or sWord = "while" Or sWord = "repeat"
					iLoops + 1
				EndIf

				Continue
			EndIf

			Select sWord
				Case "endif", "next", "wend", "until", "forever", "endselect", "endwith", "compilerendif", "compilerendselect"

					If LastElement(sBlock()) = 0
						sWhy = sZC_TrF("their %1 (line %2 of them) ends a block begun above them", sStat(), Str(iLine + 1))	; [ZC-Lang3] in the IDE's language
						Break 2
					EndIf

					If (sWord = "endif" And sBlock() <> "if") Or (sWord = "next" And sBlock() <> "for" And sBlock() <> "foreach") Or (sWord = "wend" And sBlock() <> "while") Or ((sWord = "until" Or sWord = "forever") And sBlock() <> "repeat") Or (sWord = "endselect" And sBlock() <> "select") Or (sWord = "endwith" And sBlock() <> "with") Or (sWord = "compilerendif" And sBlock() <> "compilerif") Or (sWord = "compilerendselect" And sBlock() <> "compilerselect")
						sWhy = sZC_TrF("their blocks don't match (%1 on line %2 of them)", sStat(), Str(iLine + 1))	; [ZC-Lang3] in the IDE's language
						Break 2
					EndIf

					If sBlock() = "for" Or sBlock() = "foreach" Or sBlock() = "while" Or sBlock() = "repeat"
						iLoops - 1
					EndIf

					DeleteElement(sBlock())

				Case "else", "elseif", "case", "default", "compilerelse", "compilerelseif", "compilercase", "compilerdefault"

					If LastElement(sBlock()) = 0
						sWhy = sZC_TrF("their %1 (line %2 of them) belongs to a block begun above them", sStat(), Str(iLine + 1))	; [ZC-Lang3] in the IDE's language
						Break 2
					EndIf

				Case "break", "continue"

					If iLoops = 0
						sWhy = sZC_TrF("their %1 (line %2 of them) is for a loop outside them", sStat(), Str(iLine + 1))	; [ZC-Lang3] in the IDE's language
						Break 2
					EndIf

			EndSelect

		Next

	Next

	If sWhy = "" And ListSize(sBlock())
		LastElement(sBlock())
		sWhy = sZC_TrF("a block (%1) begun in them isn't ended in them", sBlock())	; [ZC-Lang3] in the IDE's language
	EndIf

	FreeList(sStat())	; cleanup
	FreeList(sBlock())
	ProcedureReturn sWhy
EndProcedure

; how many blocks are open at the start of line iLine, counting from line iFrom (the main code: lines in procedures
; passed over); *piWith gets how many of them are With blocks, *piTop the last line (up to iLine) no block is open at
Procedure.i iZC_Ex_Depth(iFrom.i, iLine.i, List stRange.ZC_NavRange(), bMain.b, *piWith.Integer, *piTop.Integer)
	Protected NewList sStat.s(), iAt.i, iDepth.i, sWord.s
	Protected sOpen.s	= ",if,for,foreach,while,repeat,select,with,compilerif,compilerselect,"
	Protected sClose.s	= ",endif,next,wend,until,forever,endselect,endwith,compilerendif,compilerendselect,"

	*piWith\i	= 0
	*piTop\i	= iFrom

	For iAt = iFrom To iLine - 1

		If bMain And iZC_Nav_RangeAt(stRange(), iAt)
			Continue
		EndIf

		If iDepth = 0
			*piTop\i = iAt
		EndIf

		ZC_Ex_Statements(GetLine(iAt), sStat())

		ForEach sStat()
			sWord = sZC_Ex_FirstWord(sStat())

			If sWord = ""
				Continue
			ElseIf FindString(sOpen, "," + sWord + ",")
				iDepth + 1

				If sWord = "with"
					*piWith\i + 1
				EndIf

			ElseIf FindString(sClose, "," + sWord + ",") And iDepth > 0
				iDepth - 1

				If sWord = "endwith" And *piWith\i > 0
					*piWith\i - 1
				EndIf

			EndIf

		Next

	Next

	If iDepth = 0
		*piTop\i = iLine
	EndIf

	FreeList(sStat())	; cleanup
	ProcedureReturn iDepth
EndProcedure

; the dimensions of an array, from the first place it is written with brackets in these lines (a(1, 2) -> 2)
Procedure.i iZC_Ex_Dims(sName.s, iFirst.i, iLast.i)
	Protected iLine.i, sCode.s, iAt.i, iPos.i, iDepth.i, iCommas.i, sChar.s

	For iLine = iFirst To iLast
		sCode	= sZC_Rules_Code(GetLine(iLine))
		iAt		= iZC_Rules_FindWord(sCode, sName + "(")

		If iAt
			iPos	= iAt + Len(sName) + 1
			iDepth	= 1

			While iPos <= Len(sCode) And iDepth > 0
				sChar = Mid(sCode, iPos, 1)

				If sChar = "(" Or sChar = "["
					iDepth + 1
				ElseIf sChar = ")" Or sChar = "]"
					iDepth - 1
				ElseIf sChar = "," And iDepth = 1
					iCommas + 1
				EndIf

				iPos + 1
			Wend

			ProcedureReturn iCommas + 1
		EndIf

	Next

	ProcedureReturn 1
EndProcedure

; is the type a structure (not one of PureBasic's own: b a c w u l i q f d s, or none)?
Procedure.b bZC_Ex_Structured(sType.s)
	sType = LCase(sType)

	If sType = "" Or (Len(sType) = 1 And FindString("bacwuliqfds", sType))
		ProcedureReturn #False
	EndIf

	If Left(sType, 2) = "s{"		; a fixed string: .s{10}
		ProcedureReturn #False
	EndIf

	ProcedureReturn #True
EndProcedure

; [ZC-ExFix] added 25/11/2026 - a parameter's type as PureBasic takes it: a fixed string (s{10}) is .s
Procedure.s sZC_Ex_ParamType(sType.s)

	If Left(sType, 2) = "s{"
		ProcedureReturn "s"
	EndIf

	ProcedureReturn sType
EndProcedure

; a line of the new procedure: a structured variable that came in as a pointer used through it (stPt\x -> *stPt\x,
; @stPt -> *stPt)
Procedure.s sZC_Ex_PointerUse(sLine.s, sName.s)
	Protected iAt.i, sLow.s, sKey.s = LCase(sName), iFrom.i = 1, sBefore.s, sAfter.s
	Protected sWord.s = "abcdefghijklmnopqrstuvwxyz0123456789_"

	iAt = FindString(LCase(sLine), sKey, iFrom)

	While iAt
		sBefore	= Mid(sLine, iAt - 1, 1)
		sAfter	= Mid(sLine, iAt + Len(sKey), 1)

		If (iAt = 1 Or FindString(sWord + "*#.\", LCase(sBefore)) = 0) And (sAfter = "" Or FindString(sWord + "$", LCase(sAfter)) = 0)

			If sBefore = "@"
				sLine	= Left(sLine, iAt - 2) + "*" + Mid(sLine, iAt)
				iFrom	= iAt + Len(sKey)
			ElseIf sAfter = "\"
				sLine	= Left(sLine, iAt - 1) + "*" + Mid(sLine, iAt)
				iFrom	= iAt + Len(sKey) + 1
			Else
				iFrom	= iAt + Len(sKey)
			EndIf

		Else
			iFrom = iAt + Len(sKey)
		EndIf

		iAt = FindString(LCase(sLine), sKey, iFrom)
	Wend

	ProcedureReturn sLine
EndProcedure

; Edit > Extract Procedure
Procedure ZC_Extract()
	Protected NewList stRange.ZC_NavRange(), NewList Targets.ZC_JumpTarget(), NewList sStat.s()
	Protected NewMap stVar.ZC_ExVar(), NewMap bGlobal.b()
	Protected Dim aLine.s(0)
	Protected *Parser.ParserData, *Range.ZC_NavRange, *Item.SourceItem, *TParser.ParserData, *Other.ZC_NavRange
	Protected iSelA.i, iSelB.i, iA.i, iB.i, iLine.i, iFirst.i, iLast.i, iLines.i, iScope.i, iKind.i, iOrder.i
	Protected sKey.s, sWhy.s, sWord.s, sCode.s, bInside.b, bMain.b, stWith.Integer, stTop.Integer, iDepth.i, iIns.i, sTop.s
	Protected sParams.s, sArgs.s, sOut.s, sOutKey.s, sRet.s, sName.s, sHead.s, sCall.s, sNL.s, sIndent.s, sBody.s
	Protected sOne.s, sOuts.s, iOuts.i, sProcText.s, iStart.i, iEnd.i, *pText, sDecl.s, iParams.i
	Protected NewList sOrder.s()

	If *ActiveSource = 0 Or *ActiveSource = *ProjectInfo Or *ActiveSource\IsCode = 0 Or *ActiveSource\IsForm
		ProcedureReturn
	EndIf

	; the lines: every line the selection touches (one ending at the very start of a line leaves that line out)
	iSelA	= SendEditorMessage(#SCI_GETSELECTIONSTART)
	iSelB	= SendEditorMessage(#SCI_GETSELECTIONEND)

	If iSelA = iSelB
		ChangeStatus(sZC_Tr("Extract Procedure: select the lines to make into a procedure first"), 4000)	; [ZC-Lang3] in the IDE's language
		ProcedureReturn
	EndIf

	iA = SendEditorMessage(#SCI_LINEFROMPOSITION, iSelA)
	iB = SendEditorMessage(#SCI_LINEFROMPOSITION, iSelB)

	If iB > iA And iSelB = SendEditorMessage(#SCI_POSITIONFROMLINE, iB)
		iB - 1
	EndIf

	; the parser's view of the file, and the procedures in it
	SortParserData(@*ActiveSource\Parser, *ActiveSource)
	*Parser = @*ActiveSource\Parser

	If *Parser\SourceItemArray = 0 Or iB >= *Parser\SourceItemCount
		ChangeStatus(sZC_Tr("Extract Procedure: the file isn't read yet - try again in a moment"), 4000)	; [ZC-Lang3] in the IDE's language
		FreeList(stRange()) : FreeList(Targets()) : FreeList(sStat()) : FreeMap(stVar()) : FreeMap(bGlobal()) : FreeArray(aLine()) : FreeList(sOrder())
		ProcedureReturn
	EndIf

	ZC_Nav_Ranges(*Parser, stRange())
	*Range	= iZC_Nav_RangeAt(stRange(), iA)
	iLines	= *Parser\SourceItemCount

	If *Range
		iFirst	= *Range\iFirst
		iLast	= *Range\iLast

		If iZC_Nav_RangeAt(stRange(), iB) <> *Range Or iA = iFirst Or iB >= iLast
			sWhy = sZC_Tr("the lines must be inside one procedure (not its Procedure or EndProcedure line)")	; [ZC-Lang3] in the IDE's language
		EndIf

	Else
		bMain	= #True
		iFirst	= 0
		iLast	= iLines - 1

		ForEach stRange()

			If stRange()\iFirst <= iB And stRange()\iLast >= iA
				sWhy = sZC_Tr("the lines take in part of a procedure")	; [ZC-Lang3] in the IDE's language
				Break
			EndIf

		Next

	EndIf

	; can they be moved as they are?
	If sWhy = ""
		ReDim aLine(iB - iA)

		For iLine = iA To iB
			aLine(iLine - iA) = GetLine(iLine)
		Next

		sWhy = sZC_Ex_Check(aLine())
	EndIf

	If sWhy = ""
		iDepth = iZC_Ex_Depth(iFirst, iA, stRange(), bMain, @stWith, @stTop)

		If stWith\i > 0
			sWhy = sZC_Tr("the lines are inside a With block (their \fields belong to it)")	; [ZC-Lang3] in the IDE's language
		EndIf

	EndIf

	If sWhy <> ""
		MessageRequester(sZC_Tr("Extract Procedure") + "  (v" + #ZC_Ver_Extract$ + ")", sZC_Tr("These lines can't be made into a procedure as they are:") + #LF$ + #LF$ + sWhy + ".", #PB_MessageRequester_Warning)	; [ZC-Lang3] in the IDE's language
		FreeList(stRange()) : FreeList(Targets()) : FreeList(sStat()) : FreeMap(stVar()) : FreeMap(bGlobal()) : FreeArray(aLine()) : FreeList(sOrder())
		ProcedureReturn
	EndIf

	; the Globals of every file the program is made of (they need no parameter)
	ZC_BuildTargets(Targets())

	ForEach Targets()
		*TParser = iZC_TargetParser(@Targets())

		If *TParser And *TParser\SourceItemArray

			For iLine = 0 To *TParser\SourceItemCount - 1
				*Item = *TParser\SourceItemArray\Line[iLine]\First

				While *Item

					If bZC_Nav_IsVarItem(*Item) And (*Item\Scope = #SCOPE_GLOBAL Or *Item\Scope = #SCOPE_THREADED)
						bGlobal(sZC_Nav_Key(*Item\Name$)) = #True
					EndIf

					*Item = *Item\Next
				Wend

			Next

		EndIf

	Next

	; every variable in the procedure (or the main code): where it is used, made, given a value
	For iLine = iFirst To iLast

		If bMain And iZC_Nav_RangeAt(stRange(), iLine)
			Continue		; the main code only
		EndIf

		*Item = *Parser\SourceItemArray\Line[iLine]\First

		While *Item

			If bZC_Nav_IsVarItem(*Item) And *Item\Name$ <> ""
				sKey = sZC_Nav_Key(*Item\Name$)

				If FindMapElement(stVar(), sKey) = 0
					AddMapElement(stVar(), sKey)
					stVar()\iKind = #ZC_Ex_KindCall
				EndIf

				Select *Item\Type
					Case #ITEM_Variable		: stVar()\iKind = #ZC_Ex_KindVar
					Case #ITEM_Array		: stVar()\iKind = #ZC_Ex_KindArray
					Case #ITEM_LinkedList	: stVar()\iKind = #ZC_Ex_KindList
					Case #ITEM_Map			: stVar()\iKind = #ZC_Ex_KindMap
				EndSelect

				If stVar()\sType = ""
					stVar()\sType = StringField(*Item\Type$, 1, Chr(10))
				EndIf

				If *Item\Scope = #SCOPE_GLOBAL Or *Item\Scope = #SCOPE_THREADED Or *Item\Scope = #SCOPE_SHARED
					stVar()\bGlobal = #True
				EndIf

				If iLine < iA
					stVar()\bBefore = #True
				ElseIf iLine > iB
					stVar()\bAfter = #True
				Else

					If stVar()\bIn = #False
						stVar()\bIn		= #True
						stVar()\sName	= *Item\Name$
						iOrder + 1
						stVar()\iOrder	= iOrder
						AddElement(sOrder())
						sOrder() = sKey
					EndIf

					iScope = iZC_Nav_DeclScope(*Parser, iLine, *Item, Bool(bMain = #False))

					If iScope = 1 Or (bMain And iScope = 2 And *Item\Scope <> #SCOPE_GLOBAL And *Item\Scope <> #SCOPE_THREADED)
						stVar()\bDeclIn = #True
					EndIf

				EndIf

			EndIf

			*Item = *Item\Next
		Wend

	Next

	; given a value in the lines: x = ..., x + 1 (and the other sums), For x = ...
	For iLine = iA To iB
		ZC_Ex_Statements(GetLine(iLine), sStat())

		ForEach sStat()
			sCode = LCase(sStat())

			If Left(sCode, 4) = "for "
				sCode = Trim(Mid(sCode, 5))
			EndIf

			If Left(sCode, 1) = "*"		; a pointer: *pMem = ...
				sWord = "*" + sZC_Ex_FirstWord(Mid(sCode, 2))
			Else
				sWord = sZC_Ex_FirstWord(sCode)
			EndIf

			If sWord <> "" And sWord <> "*" And FindMapElement(stVar(), sWord) And bZC_Ex_Sets(Mid(sCode, Len(sWord) + 1))
				stVar()\bSet = #True
			EndIf

		Next

	Next

	; the parameters (in the order first met) and the value that goes back
	ForEach sOrder()
		FindMapElement(stVar(), sOrder())
		sKey = sOrder()

		If stVar()\bGlobal Or FindMapElement(bGlobal(), sKey) Or stVar()\iKind = #ZC_Ex_KindCall
			Continue		; a Global (seen in the new procedure as it is), or a call
		EndIf

		If stVar()\bDeclIn

			If stVar()\bAfter

				If stVar()\iKind <> #ZC_Ex_KindVar
					sWhy = sZC_TrF("%1() is made in the lines and used after them (an array, list or map can't be given back)", stVar()\sName)	; [ZC-Lang3] in the IDE's language
					Break
				EndIf

				sOuts + ", " + stVar()\sName
				iOuts + 1
				sOutKey = sKey
			EndIf

			Continue		; made here: it stays in the new procedure
		EndIf

		If stVar()\bBefore		; it comes in
			iParams + 1

			Select stVar()\iKind
				Case #ZC_Ex_KindArray
					sOne = "Array " + stVar()\sName
					If stVar()\sType <> "" And Right(stVar()\sName, 1) <> "$" : sOne + "." + sZC_Ex_ParamType(stVar()\sType) : EndIf	; [ZC-ExFix]
					sOne + "(" + Str(iZC_Ex_Dims(stVar()\sName, iFirst, iLast)) + ")"
					sArgs + ", " + stVar()\sName + "()"

				Case #ZC_Ex_KindList, #ZC_Ex_KindMap
					sOne = StringField("List,Map", stVar()\iKind - 1, ",") + " " + stVar()\sName
					If stVar()\sType <> "" And Right(stVar()\sName, 1) <> "$" : sOne + "." + sZC_Ex_ParamType(stVar()\sType) : EndIf	; [ZC-ExFix]
					sOne + "()"
					sArgs + ", " + stVar()\sName + "()"

				Default

					If bZC_Ex_Structured(stVar()\sType) And Left(stVar()\sName, 1) <> "*"
						sOne = "*" + stVar()\sName + "." + stVar()\sType		; a structure comes in as a pointer to it
						sArgs + ", @" + stVar()\sName
					Else
						sOne = stVar()\sName

						If stVar()\sType <> "" And Right(stVar()\sName, 1) <> "$"
							sOne + "." + sZC_Ex_ParamType(stVar()\sType)	; [ZC-ExFix] a fixed string (.s{10}) comes in as .s
						EndIf

						sArgs + ", " + stVar()\sName
					EndIf

			EndSelect

			sParams + ", " + sOne
		EndIf

		If stVar()\bAfter And stVar()\iKind = #ZC_Ex_KindVar And (stVar()\bSet Or stVar()\bBefore = #False)
			sOuts + ", " + stVar()\sName
			iOuts + 1
			sOutKey = sKey
		EndIf

	Next

	sParams	= Mid(sParams, 3)
	sArgs	= Mid(sArgs, 3)
	sOuts	= Mid(sOuts, 3)

	If sWhy = "" And iOuts > 1
		sWhy = sZC_TrF("more than one variable given a value in them is used after them (%1) - a procedure gives back one value", sOuts)	; [ZC-Lang3] in the IDE's language
	EndIf

	If sWhy = "" And iOuts = 1
		FindMapElement(stVar(), sOutKey)

		If bZC_Ex_Structured(stVar()\sType) And Left(stVar()\sName, 1) <> "*"
			sWhy = sZC_TrF("%1 (a structure) is given a value in them and used after them - a procedure can't give back a structure", stVar()\sName)	; [ZC-Lang3] in the IDE's language
		EndIf

	EndIf

	If sWhy <> ""
		MessageRequester(sZC_Tr("Extract Procedure") + "  (v" + #ZC_Ver_Extract$ + ")", sZC_Tr("These lines can't be made into a procedure as they are:") + #LF$ + #LF$ + sWhy + ".", #PB_MessageRequester_Warning)	; [ZC-Lang3] in the IDE's language
		FreeList(stRange()) : FreeList(Targets()) : FreeList(sStat()) : FreeMap(stVar()) : FreeMap(bGlobal()) : FreeArray(aLine()) : FreeList(sOrder())
		ProcedureReturn
	EndIf

	; the return type: the type of what goes back (a name$ or .s: s, a pointer: i)
	If iOuts = 1
		FindMapElement(stVar(), sOutKey)
		sOut = stVar()\sName

		If Right(sOut, 1) = "$"
			sRet = "s"
		ElseIf Left(sOut, 1) = "*"
			sRet = "i"
		ElseIf stVar()\sType <> "" And Len(stVar()\sType) = 1
			sRet = stVar()\sType
		ElseIf Left(stVar()\sType, 2) = "s{"		; [ZC-ExFix] a fixed string goes back as a string
			sRet = "s"
		Else
			sRet = "i"
		EndIf

	EndIf

	; its name (a returned value: its type letter in front, as the Linter wants)
	sName = Trim(InputRequester("Extract Procedure  (v" + #ZC_Ver_Extract$ + ")", "Name of the new procedure:", sRet + "Extracted"))

	If sName = ""
		FreeList(stRange()) : FreeList(Targets()) : FreeList(sStat()) : FreeMap(stVar()) : FreeMap(bGlobal()) : FreeArray(aLine()) : FreeList(sOrder())
		ProcedureReturn
	EndIf

	If bZC_Nav_ValidName(sName, #ZC_Nav_KindProc) = #False Or Right(sName, 1) = "$"
		MessageRequester("Extract Procedure  (v" + #ZC_Ver_Extract$ + ")", sName + " isn't a name PureBasic takes (letters, digits and _, not starting with a digit).", #PB_MessageRequester_Warning)
		FreeList(stRange()) : FreeList(Targets()) : FreeList(sStat()) : FreeMap(stVar()) : FreeMap(bGlobal()) : FreeArray(aLine()) : FreeList(sOrder())
		ProcedureReturn
	EndIf

	; the new procedure: its lines one tab in from the least indented of them
	sNL		= sZC_EditorNL(*ActiveSource)
	sIndent	= ""

	For iLine = 0 To ArraySize(aLine())

		If Trim(ReplaceString(aLine(iLine), #TAB$, " ")) <> ""
			sOne = sZC_Ex_Lead(aLine(iLine))

			If bInside = #False
				sIndent	= sOne
				bInside	= #True
			Else

				While sIndent <> "" And Left(sOne, Len(sIndent)) <> sIndent
					sIndent = Left(sIndent, Len(sIndent) - 1)
				Wend

			EndIf

		EndIf

	Next

	sHead = "Procedure"

	If sRet <> ""
		sHead + "." + sRet
	EndIf

	sHead		+ " " + sName + "(" + sParams + ")"
	sProcText	= sHead + sNL

	For iLine = 0 To ArraySize(aLine())
		sOne = aLine(iLine)

		If Trim(ReplaceString(sOne, #TAB$, " ")) = ""
			sProcText + sNL
			Continue
		EndIf

		sOne = #TAB$ + Mid(sOne, Len(sIndent) + 1)

		; a structure that came in as a pointer: used through it
		ForEach sOrder()
			FindMapElement(stVar(), sOrder())

			If stVar()\bBefore And stVar()\bDeclIn = #False And stVar()\bGlobal = #False And FindMapElement(bGlobal(), sOrder()) = 0 And stVar()\iKind = #ZC_Ex_KindVar And bZC_Ex_Structured(stVar()\sType) And Left(stVar()\sName, 1) <> "*"
				sOne = sZC_Ex_PointerUse(sOne, stVar()\sName)
			EndIf

		Next

		sProcText + sOne + sNL
	Next

	If sOut <> ""
		sProcText + sNL + #TAB$ + "ProcedureReturn " + sOut + sNL
	EndIf

	sProcText + "EndProcedure" + sNL + sNL

	; the call that goes in the lines' place
	sCall = sName + "(" + sArgs + ")"

	If sOut <> ""
		FindMapElement(stVar(), sOutKey)

		If stVar()\bDeclIn		; made in the lines: made at the call now
			sDecl = "Define "

			If bMain = #False
				sDecl = "Protected "
			EndIf

			sOne = sOut

			If stVar()\sType <> "" And Right(sOut, 1) <> "$"
				sOne + "." + stVar()\sType
			EndIf

			sCall = sDecl + sOne + " = " + sCall
		Else
			sCall = sOut + " = " + sCall
		EndIf

	EndIf

	sCall = sIndent + sCall

	; where it goes: above the procedure the lines are in (above its comment lines) - main code: above the block
	; the lines are in
	If bMain
		iIns = stTop\i		; the last line above them with no block open (iZC_Ex_Depth, above)
	Else
		iIns = iFirst
	EndIf

	While iIns > 0
		sTop = Trim(ReplaceString(GetLine(iIns - 1), #TAB$, " "))

		If Left(sTop, 1) <> ";"
			Break
		EndIf

		iIns - 1
	Wend

	; shown first
	sOne = sZC_TrF("The new procedure (above line %1):", Str(iIns + 1)) + #LF$ + #LF$ + "    " + sHead + #LF$ + "    " + sZC_TrF("... %1 line(s) ...", Str(iB - iA + 1)) + #LF$	; [ZC-Lang3] in the IDE's language

	If sOut <> ""
		sOne + "    ProcedureReturn " + sOut + #LF$
	EndIf

	sOne + "    EndProcedure" + #LF$ + #LF$ + sZC_TrF("Lines %1 - %2 become:", Str(iA + 1), Str(iB + 1)) + #LF$ + #LF$ + "    " + Trim(sCall) + #LF$ + #LF$	; [ZC-Lang3] in the IDE's language

	If iParams = 0
		sOne + sZC_Tr("No parameters: what the lines use is Global, or made in them.") + #LF$	; [ZC-Lang3] in the IDE's language
	EndIf

	sOne + sZC_Tr("Ctrl+Z takes it all back in one step. Go ahead?")	; [ZC-Lang3] in the IDE's language

	If MessageRequester("Extract Procedure  (v" + #ZC_Ver_Extract$ + ")", sOne, #PB_MessageRequester_YesNo | #PB_MessageRequester_Info) = #PB_MessageRequester_Yes
		SendEditorMessage(#SCI_BEGINUNDOACTION)

		; 1. the lines -> the call (lower in the file first, so the place above doesn't move)
		iStart	= SendEditorMessage(#SCI_POSITIONFROMLINE, iA)
		iEnd	= SendEditorMessage(#SCI_GETLINEENDPOSITION, iB)

		If *ActiveSource\Parser\Encoding = 1
			*pText = UTF8(sCall)
		Else
			*pText = Ascii(sCall)
		EndIf

		If *pText
			SendEditorMessage(#SCI_SETTARGETRANGE, iStart, iEnd)
			SendEditorMessage(#SCI_REPLACETARGET, -1, *pText)
			FreeMemory(*pText)	; cleanup
		EndIf

		; 2. the new procedure above
		iStart = SendEditorMessage(#SCI_POSITIONFROMLINE, iIns)

		If *ActiveSource\Parser\Encoding = 1
			*pText = UTF8(sProcText)
		Else
			*pText = Ascii(sProcText)
		EndIf

		If *pText
			SendEditorMessage(#SCI_SETTARGETRANGE, iStart, iStart)
			SendEditorMessage(#SCI_REPLACETARGET, -1, *pText)
			FreeMemory(*pText)	; cleanup
		EndIf

		SendEditorMessage(#SCI_ENDUNDOACTION)
		ChangeStatus(sZC_TrF("Extract Procedure: %1() made above line %2 - Ctrl+Z takes it back", sName, Str(iIns + 1)), 6000)	; [ZC-Lang3] in the IDE's language
	EndIf

	FreeList(stRange())	; cleanup
	FreeList(Targets())
	FreeList(sStat())
	FreeMap(stVar())
	FreeMap(bGlobal())
	FreeArray(aLine())
	FreeList(sOrder())
EndProcedure
