; --------------------------------------------------------------------------------------------
;  [ZC-Licence] Copyright (c) 2026 Zeb (github.com/sZebuddi). Written by Zeb & Claude.
;  Part of an unofficial modified PureBasic IDE. Licensed under the GNU GPL v3 -
;  see LICENSE in the project root. Not made or supported by Fantaisie Software.
;  [ZC-Credit] Extra term (GPL v3 s.7b): keep the Zeb & Claude credit - see ZC-NOTICE.txt.
; --------------------------------------------------------------------------------------------
;  [ZC-LintPreview] New file - added by Zeb & Claude, 26/11/2026
;  Last updated : 29/11/2026 00:55 UK   (version 4 [ZC-SpeedWorth] [Speed?] notes too; the Peek / Poke rewrite reads the call's name right when the note comes without its tag);  28/11/2026 22:23 UK   (version 3 [ZC-SBFix] the StringBuilder rewrite: the variable's name read right (was "built", so no line was changed), CreateStringBuilder(#PB_Any) (was (0) - the first parameter is the builder's number: FreeStringBuilder() crashed));  28/11/2026 19:38 UK   (version 2 [ZC-NoPeekS] a PeekS() / PokeS() note (from an older Linter) gets no pointer rewrite);  26/11/2026 15:44 UK   (version 1)
;
;  The Linter's [Speed] notes, shown the faster way - as Visual Studio's light bulb does: right-click a [Speed] note in
;  the Linter list > "Show the faster way...". A window shows the loop as it is now and as it would be, the changed and
;  new lines marked; Apply writes it in as one undo step (Ctrl+Z takes it all back) and checks the file again.
;
;    Peek / Poke in a For loop       a typed pointer: set once before the loop, moved on at the end of each pass
;                                    (PokeB(*Buf + n, x) -> *pBuf\b = x ... *pBuf + 1)
;    DialogGadget() in a loop        looked up once before the loop (iGadName = DialogGadget(iDlg, "Name"))
;    a string built with + in a loop the StringBuilder (PureBasic 6.40 or newer)
;
;  Only when the rewrite is sure to do the same thing; otherwise (a Step, a Continue, the variable read in the loop ...)
;  the window says why and shows an example instead, with Apply greyed.
; --------------------------------------------------------------------------------------------

#ZC_LP_Before	= 1		; a line (or lines, #LF$ between) put in above iLine
#ZC_LP_Replace	= 2		; iLine replaced
#ZC_LP_After	= 3		; a line (or lines) put in below iLine

Structure ZC_LPEdit
	iLine.i				; 0 based, in the file as it is now
	iKind.i				; #ZC_LP_...
	iOrder.i			; iLine * 4 + iKind: done from the bottom up, so the line numbers above stay right
	sText.s				; the new line(s), indent included
EndStructure

Global NewList gstZCLPEdit.ZC_LPEdit()
Global gsZCLPWhy.s						; why it isn't changed here ("" = it can be)
Global gsZCLPExample.s					; the example shown instead
Global gsZCLPNeeds.s					; a line under the preview, e.g. the PureBasic version needed
Global giZCLPFirst.i, giZCLPLast.i		; the lines shown (0 based)
Global giZCLPReAddr.i					; *Base + n (* size) - made once
Global giZCLPReFor.i					; For n = a To b - made once

; ---------------------------------------------------------------------------------------------
;  small helpers
; ---------------------------------------------------------------------------------------------

; where the ; comment starts in a line (strings skipped), 0 = none
Procedure.i iZC_LP_CommentPos(sLine.s)
	Protected iPos.i, sChar.s, iQuote.i

	For iPos = 1 To Len(sLine)
		sChar = Mid(sLine, iPos, 1)

		If iQuote

			If (iQuote = 1 And sChar = #DQUOTE$) Or (iQuote = 2 And sChar = "'")
				iQuote = 0
			EndIf

		ElseIf sChar = #DQUOTE$
			iQuote = 1
		ElseIf sChar = "'"
			iQuote = 2
		ElseIf sChar = ";"
			ProcedureReturn iPos
		EndIf

	Next

	ProcedureReturn 0
EndProcedure

; the code part of a line (no comment, no spaces at its end)
Procedure.s sZC_LP_CodePart(sLine.s)
	Protected iAt.i = iZC_LP_CommentPos(sLine)

	If iAt
		ProcedureReturn RTrim(RTrim(Left(sLine, iAt - 1)), #TAB$)
	EndIf

	ProcedureReturn RTrim(RTrim(sLine), #TAB$)
EndProcedure

; the comment of a line with the tab(s) before it, to put back after new code ("" = none)
Procedure.s sZC_LP_Tail(sLine.s)
	Protected iAt.i = iZC_LP_CommentPos(sLine)

	If iAt
		ProcedureReturn #TAB$ + Mid(sLine, iAt)
	EndIf

	ProcedureReturn ""
EndProcedure

; the spaces and tabs a line starts with
Procedure.s sZC_LP_Indent(sLine.s)
	Protected iAt.i = 1

	While Mid(sLine, iAt, 1) = " " Or Mid(sLine, iAt, 1) = #TAB$
		iAt + 1
	Wend

	ProcedureReturn Left(sLine, iAt - 1)
EndProcedure

; the first word of a line's code, lower case (strings and comment blanked)
Procedure.s sZC_LP_FirstWord(iLine.i)
	ProcedureReturn StringField(LCase(Trim(ReplaceString(sZC_LintFix_Blank(GetLine(iLine)), #TAB$, " "))), 1, " ")
EndProcedure

; is the line inside a procedure? (Protected there, Define in the main code)
Procedure.b bZC_LP_InProc(iLine.i)
	Protected iAt.i, sWord.s

	For iAt = iLine To 0 Step -1
		sWord = sZC_LP_FirstWord(iAt)

		If Left(sWord, 12) = "endprocedure"
			ProcedureReturn #False
		ElseIf Left(sWord, 9) = "procedure" And Left(sWord, 15) <> "procedurereturn"
			ProcedureReturn #True
		EndIf

	Next

	ProcedureReturn #False
EndProcedure

; the loop line a line is in (0 based), -1 = not in a loop
Procedure.i iZC_LP_LoopStart(iLine.i)
	Protected iAt.i, iDepth.i, sWord.s

	For iAt = iLine - 1 To 0 Step -1
		sWord = sZC_LP_FirstWord(iAt)

		Select sWord
			Case "next", "wend", "until", "forever"
				iDepth + 1

			Case "for", "foreach", "while", "repeat"

				If iDepth = 0
					ProcedureReturn iAt
				EndIf

				iDepth - 1
		EndSelect

		If Left(sWord, 9) = "procedure" And Left(sWord, 15) <> "procedurereturn"
			Break
		EndIf

	Next

	ProcedureReturn -1
EndProcedure

; the Next / Wend / Until / ForEver of the loop that starts at iStart, -1 = not found
Procedure.i iZC_LP_LoopEnd(iStart.i)
	Protected iAt.i, iDepth.i, sWord.s, iLines.i = SendEditorMessage(#SCI_GETLINECOUNT)

	For iAt = iStart + 1 To iLines - 1
		sWord = sZC_LP_FirstWord(iAt)

		Select sWord
			Case "for", "foreach", "while", "repeat"
				iDepth + 1

			Case "next", "wend", "until", "forever"

				If iDepth = 0
					ProcedureReturn iAt
				EndIf

				iDepth - 1
		EndSelect

		If Left(sWord, 12) = "endprocedure"
			Break
		EndIf

	Next

	ProcedureReturn -1
EndProcedure

; the ) that closes the ( at iOpen (strings skipped), 0 = none
Procedure.i iZC_LP_CloseParen(sText.s, iOpen.i)
	Protected iPos.i, sChar.s, iDepth.i, iQuote.i

	For iPos = iOpen To Len(sText)
		sChar = Mid(sText, iPos, 1)

		If iQuote

			If sChar = #DQUOTE$
				iQuote = 0
			EndIf

		ElseIf sChar = #DQUOTE$
			iQuote = 1
		ElseIf sChar = "("
			iDepth + 1
		ElseIf sChar = ")"
			iDepth - 1

			If iDepth = 0
				ProcedureReturn iPos
			EndIf

		EndIf

	Next

	ProcedureReturn 0
EndProcedure

; the first comma not inside brackets or a string, between iFrom and iTo, 0 = none
Procedure.i iZC_LP_TopComma(sText.s, iFrom.i, iTo.i)
	Protected iPos.i, sChar.s, iDepth.i, iQuote.i

	For iPos = iFrom To iTo
		sChar = Mid(sText, iPos, 1)

		If iQuote

			If sChar = #DQUOTE$
				iQuote = 0
			EndIf

		ElseIf sChar = #DQUOTE$
			iQuote = 1
		ElseIf sChar = "(" Or sChar = "["
			iDepth + 1
		ElseIf sChar = ")" Or sChar = "]"
			iDepth - 1
		ElseIf sChar = "," And iDepth = 0
			ProcedureReturn iPos
		EndIf

	Next

	ProcedureReturn 0
EndProcedure

; a name without its type letter, first letter big: "*RegBuffer" -> "RegBuffer", "iMem" -> "Mem", "sText$" -> "Text"
Procedure.s sZC_LP_Bare(sName.s)
	sName = RemoveString(RemoveString(sName, "*"), "$")

	If Len(sName) > 2 And Left(sName, 2) = LCase(Left(sName, 2)) And Mid(sName, 3, 1) = UCase(Mid(sName, 3, 1)) And Left(sName, 1) = "g"
		sName = Mid(sName, 3)		; gsName -> Name
	ElseIf Len(sName) > 1 And Left(sName, 1) = LCase(Left(sName, 1)) And Mid(sName, 2, 1) = UCase(Mid(sName, 2, 1)) And Mid(sName, 2, 1) <> LCase(Mid(sName, 2, 1))
		sName = Mid(sName, 2)		; iMem -> Mem
	EndIf

	ProcedureReturn UCase(Left(sName, 1)) + Mid(sName, 2)
EndProcedure

; a name made safe for a regular expression
Procedure.s sZC_LP_ReSafe(sText.s)
	Protected iPos.i, sChar.s, sOut.s

	For iPos = 1 To Len(sText)
		sChar = Mid(sText, iPos, 1)

		If FindString("\.^$|?*+()[]{}", sChar)
			sOut + "\"
		EndIf

		sOut + sChar
	Next

	ProcedureReturn sOut
EndProcedure

; one change to make
Procedure ZC_LP_Add(iLine.i, iKind.i, sText.s)
	AddElement(gstZCLPEdit())
	gstZCLPEdit()\iLine		= iLine
	gstZCLPEdit()\iKind		= iKind
	gstZCLPEdit()\iOrder	= iLine * 4 + iKind
	gstZCLPEdit()\sText		= sText
EndProcedure

; Protected in a procedure, Define in the main code
Procedure.s sZC_LP_Declare(iLine.i)

	If bZC_LP_InProc(iLine)
		ProcedureReturn "Protected "
	EndIf

	ProcedureReturn "Define "
EndProcedure

; ---------------------------------------------------------------------------------------------
;  the three kinds of note
; ---------------------------------------------------------------------------------------------

; PeekX() / PokeX() in a For loop -> a typed pointer
Procedure ZC_LP_PlanPointer(iLine.i, sNote.s)
	Protected sCall.s, sLetter.s, sType.s, sField.s, iSize.i, sLine.s, sCode.s, iAt.i, iOpen.i, iClose.i, iComma.i
	Protected sAddr.s, sValue.s, sBase.s, sIndex.s, sMult.s, iLoop.i, iEnd.i, sLoop.s, sVar.s, sStart.s, sPtr.s
	Protected sIndent.s, sNew.s, iAtBody.i, sBody.s, bHaveDecl.b, bHaveStep.b, bPoke.b

	; [ZC-SpeedWorth] changed 29/11/2026 - the note comes without its tag from the list and the light bulb (Mid(sNote, 9) cut
	; "PokeB() in a loop" to "a loop ..."), and may be [Speed?] now: any tag taken off first
	sNote = Trim(sNote)

	If Left(sNote, 1) = "[" And FindString(sNote, "]")
		sNote = Trim(Mid(sNote, FindString(sNote, "]") + 1))
	EndIf

	sCall	= Trim(StringField(sNote, 1, "("))						; "PokeB() in a loop ..." -> PokeB (was StringField(Mid(sNote, 9), 1, "("))
	sLetter	= UCase(Right(sCall, 1))
	bPoke	= Bool(LCase(Left(sCall, 4)) = "poke")

	Select sLetter
		Case "B"	: sType = "Byte"		: sField = "b"	: iSize = 1
		Case "A"	: sType = "Ascii"		: sField = "a"	: iSize = 1
		Case "C"	: sType = "Character"	: sField = "c"	: iSize = SizeOf(Character)
		Case "W"	: sType = "Word"		: sField = "w"	: iSize = 2
		Case "U"	: sType = "Unicode"		: sField = "u"	: iSize = 2
		Case "L"	: sType = "Long"		: sField = "l"	: iSize = 4
		Case "Q"	: sType = "Quad"		: sField = "q"	: iSize = 8
		Case "I"	: sType = "Integer"		: sField = "i"	: iSize = SizeOf(Integer)
		Case "F"	: sType = "Float"		: sField = "f"	: iSize = 4
		Case "D"	: sType = "Double"		: sField = "d"	: iSize = 8
		Default		: sType = "Character"	: sField = "c"	: iSize = SizeOf(Character)
	EndSelect

	; the example, for when it can't be done here
	gsZCLPExample	= "Protected *p" + sType + "." + sType + " = *Buffer	; before the loop" + #LF$ + #LF$	+
					  "For iIndex = 0 To iCount - 1" + #LF$

	If bPoke
		gsZCLPExample + #TAB$ + "*p" + sType + "\" + sField + " = iValue	; was " + sCall + "(*Buffer + iIndex * " + Str(iSize) + ", iValue)" + #LF$
	Else
		gsZCLPExample + #TAB$ + "iValue = *p" + sType + "\" + sField + "	; was iValue = " + sCall + "(*Buffer + iIndex * " + Str(iSize) + ")" + #LF$
	EndIf

	gsZCLPExample + #TAB$ + "*p" + sType + " + " + Str(iSize) + "	; on to the next one" + #LF$ + "Next"

	If sLetter = "S"
		gsZCLPWhy		= sZC_Tr("a string is not one value - walk its characters with a *p.Character pointer instead")
		gsZCLPExample	= "Protected *pChar.Character = @sText" + #LF$ + #LF$ + "While *pChar\c" + #LF$ + #TAB$ + "; *pChar\c is one character" + #LF$ + #TAB$ + "*pChar + SizeOf(Character)" + #LF$ + "Wend"
		ProcedureReturn
	EndIf

	sLine	= GetLine(iLine)
	sCode	= sZC_LP_CodePart(sLine)
	iAt		= FindString(LCase(sCode), LCase(sCall))

	If iAt = 0
		gsZCLPWhy = sZC_TrF("%1() isn't on this line now - check the file again (Ctrl+Alt+L)", sCall)
		ProcedureReturn
	EndIf

	iOpen = FindString(sCode, "(", iAt)
	iClose = 0

	If iOpen And Trim(Mid(sCode, iAt + Len(sCall), iOpen - iAt - Len(sCall))) = ""
		iClose = iZC_LP_CloseParen(sCode, iOpen)
	EndIf

	If iClose = 0
		gsZCLPWhy = sZC_TrF("%1()'s brackets couldn't be read", sCall)
		ProcedureReturn
	EndIf

	If bPoke
		iComma = iZC_LP_TopComma(sCode, iOpen + 1, iClose - 1)

		If iComma = 0
			gsZCLPWhy = sZC_TrF("%1()'s value couldn't be read", sCall)
			ProcedureReturn
		EndIf

		sAddr	= Trim(Mid(sCode, iOpen + 1, iComma - iOpen - 1))
		sValue	= Trim(Mid(sCode, iComma + 1, iClose - iComma - 1))

		If Trim(Left(sCode, iAt - 1)) <> "" Or Trim(Mid(sCode, iClose + 1)) <> ""
			gsZCLPWhy = sZC_TrF("%1() isn't on a line of its own", sCall)
			ProcedureReturn
		EndIf

	Else
		sAddr = Trim(Mid(sCode, iOpen + 1, iClose - iOpen - 1))
	EndIf

	If FindString(sCode, ":")
		gsZCLPWhy = sZC_Tr("the line has more than one statement (:)")
		ProcedureReturn
	EndIf

	; the address: *Base + n  or  *Base + n * size
	If giZCLPReAddr = 0
		giZCLPReAddr = CreateRegularExpression(#PB_Any, "^(\*?\w+)\s*\+\s*(\w+)(?:\s*\*\s*(\d+|SizeOf\s*\(\s*\w+\s*\)))?$", #PB_RegularExpression_NoCase)
	EndIf

	If giZCLPReAddr = 0 Or ExamineRegularExpression(giZCLPReAddr, sAddr) = 0 Or NextRegularExpressionMatch(giZCLPReAddr) = 0
		gsZCLPWhy = sZC_TrF("the address isn't 'start + counter' (it is %1)", sAddr)
		ProcedureReturn
	EndIf

	sBase	= RegularExpressionGroup(giZCLPReAddr, 1)
	sIndex	= RegularExpressionGroup(giZCLPReAddr, 2)
	sMult	= RemoveString(RemoveString(LCase(RegularExpressionGroup(giZCLPReAddr, 3)), " "), #TAB$)

	; the step must be the size of one value, or the pointer would not land where the Poke / Peek did
	If (sMult = "" And iSize <> 1) Or (sMult <> "" And Left(sMult, 6) <> "sizeof" And Val(sMult) <> iSize) Or (Left(sMult, 6) = "sizeof" And sMult <> "sizeof(" + LCase(sType) + ")")
		gsZCLPWhy = sZC_TrF("the counter doesn't move on by the size of one %1 (%2 bytes)", sType, Str(iSize))
		ProcedureReturn
	EndIf

	; the loop: For <counter> = a To b, no Step
	iLoop = iZC_LP_LoopStart(iLine)

	If iLoop < 0
		gsZCLPWhy = sZC_Tr("the loop starts on this line (or wasn't found)")
		ProcedureReturn
	EndIf

	iEnd = iZC_LP_LoopEnd(iLoop)

	If iEnd < 0
		gsZCLPWhy = sZC_Tr("the end of the loop wasn't found")
		ProcedureReturn
	EndIf

	giZCLPFirst	= iLoop
	giZCLPLast	= iEnd
	sLoop		= sZC_LP_CodePart(GetLine(iLoop))

	If giZCLPReFor = 0
		giZCLPReFor = CreateRegularExpression(#PB_Any, "^\s*For\s+(\w+)\s*=\s*(.+?)\s+To\s+(.+?)\s*$", #PB_RegularExpression_NoCase)
	EndIf

	bHaveStep = Bool(FindString(LCase(sZC_LintFix_Blank(sLoop)), " step "))

	If giZCLPReFor = 0 Or bHaveStep Or ExamineRegularExpression(giZCLPReFor, sLoop) = 0 Or NextRegularExpressionMatch(giZCLPReFor) = 0
		gsZCLPWhy = sZC_Tr("only a For loop without a Step moves the pointer on the same way")
		ProcedureReturn
	EndIf

	sVar	= RegularExpressionGroup(giZCLPReFor, 1)
	sStart	= Trim(RegularExpressionGroup(giZCLPReFor, 2))

	If LCase(sVar) <> LCase(sIndex)
		gsZCLPWhy = sZC_TrF("the address counts with %1, the loop with %2", sIndex, sVar)
		ProcedureReturn
	EndIf

	sPtr = "*p" + sZC_LP_Bare(sBase)

	; nothing in the loop may skip the end of a pass, or change the counter
	For iAtBody = iLoop + 1 To iEnd - 1
		sBody = LCase(Trim(ReplaceString(sZC_LintFix_Blank(GetLine(iAtBody)), #TAB$, " ")))

		If StringField(sBody, 1, " ") = "continue"
			gsZCLPWhy = sZC_TrF("the loop has a Continue (line %1) - the pointer would not move on", Str(iAtBody + 1))
			ProcedureReturn
		EndIf

		If Left(RemoveString(sBody, " "), Len(sVar) + 1) = LCase(sVar) + "=" Or Left(RemoveString(sBody, " "), Len(sVar) + 1) = LCase(sVar) + "+" Or Left(RemoveString(sBody, " "), Len(sVar) + 1) = LCase(sVar) + "-"
			gsZCLPWhy = sZC_TrF("%1 is changed inside the loop (line %2)", sVar, Str(iAtBody + 1))
			ProcedureReturn
		EndIf

	Next

	; already made by an earlier Apply? then it is used again
	If iLoop > 0 And FindString(LCase(GetLine(iLoop - 1)), LCase(sPtr) + "." + LCase(sType))
		bHaveDecl = #True
	EndIf

	sIndent = sZC_LP_Indent(GetLine(iLoop))

	If bHaveDecl = #False

		If sStart = "0"
			sNew = sIndent + sZC_LP_Declare(iLine) + sPtr + "." + sType + " = " + sBase
		ElseIf iSize = 1
			sNew = sIndent + sZC_LP_Declare(iLine) + sPtr + "." + sType + " = " + sBase + " + " + sStart
		Else
			sNew = sIndent + sZC_LP_Declare(iLine) + sPtr + "." + sType + " = " + sBase + " + (" + sStart + ") * " + Str(iSize)
		EndIf

		ZC_LP_Add(iLoop, #ZC_LP_Before, sNew + #TAB$ + "; [ZC-LintPreview] the pointer for " + sCall + "()")
	EndIf

	If bPoke
		sNew = sZC_LP_Indent(sLine) + sPtr + "\" + sField + " = " + sValue
	Else
		sNew = Left(sCode, iAt - 1) + sPtr + "\" + sField + Mid(sCode, iClose + 1)
	EndIf

	ZC_LP_Add(iLine, #ZC_LP_Replace, sNew + sZC_LP_Tail(sLine) + #TAB$ + "; was " + Trim(Trim(sCode), #TAB$))

	; the pointer moved on once per pass, at the end of the loop (once, however many lines use it)
	bHaveDecl = #False

	For iAtBody = iLoop + 1 To iEnd - 1

		If LCase(Trim(RemoveString(sZC_LP_CodePart(GetLine(iAtBody)), #TAB$))) = LCase(sPtr) + " + " + Str(iSize)
			bHaveDecl = #True
		EndIf

	Next

	If bHaveDecl = #False
		ZC_LP_Add(iEnd, #ZC_LP_Before, sIndent + #TAB$ + sPtr + " + " + Str(iSize) + #TAB$ + "; on to the next " + sType)
	EndIf

EndProcedure

; DialogGadget(iDlg, "Name") in a loop -> looked up once, before the loop
Procedure ZC_LP_PlanDialogGadget(iLine.i)
	Protected sLine.s, sCode.s, iRe.i, sDlg.s, sName.s, sGad.s, iLoop.i, iEnd.i, iAt.i, sBody.s, iReOne.i, sIndent.s

	gsZCLPExample = "Protected iGadList.i = DialogGadget(iDlg, " + #DQUOTE$ + "LstNames" + #DQUOTE$ + ")	; before the loop" + #LF$ + #LF$	+
					"For iIndex = 0 To iCount - 1" + #LF$																						+
					#TAB$ + "AddGadgetItem(iGadList, -1, sName(iIndex))	; was AddGadgetItem(DialogGadget(iDlg, " + #DQUOTE$ + "LstNames" + #DQUOTE$ + "), ...)" + #LF$ +
					"Next"

	sLine	= GetLine(iLine)
	sCode	= sZC_LP_CodePart(sLine)
	iRe		= CreateRegularExpression(#PB_Any, "DialogGadget\s*\(\s*(\w+)\s*,\s*" + #DQUOTE$ + "([^" + #DQUOTE$ + "]+)" + #DQUOTE$ + "\s*\)", #PB_RegularExpression_NoCase)

	If iRe = 0
		ProcedureReturn
	EndIf

	If ExamineRegularExpression(iRe, sCode) And NextRegularExpressionMatch(iRe)
		sDlg	= RegularExpressionGroup(iRe, 1)
		sName	= RegularExpressionGroup(iRe, 2)
	EndIf

	FreeRegularExpression(iRe)		; cleanup

	If sDlg = ""
		gsZCLPWhy = sZC_Tr("the gadget's name isn't written straight in as text here")
		ProcedureReturn
	EndIf

	iLoop = iZC_LP_LoopStart(iLine)

	If iLoop < 0
		gsZCLPWhy = sZC_Tr("the loop starts on this line (or wasn't found)")
		ProcedureReturn
	EndIf

	iEnd = iZC_LP_LoopEnd(iLoop)

	If iEnd < 0
		gsZCLPWhy = sZC_Tr("the end of the loop wasn't found")
		ProcedureReturn
	EndIf

	giZCLPFirst	= iLoop
	giZCLPLast	= iEnd
	sGad		= "iGad" + sZC_LP_Bare(ReplaceString(ReplaceString(sName, " ", "_"), "-", "_"))

	For iAt = iLoop + 1 To iEnd - 1
		sBody = RemoveString(RemoveString(LCase(sZC_LintFix_Blank(GetLine(iAt))), " "), #TAB$)

		If Left(sBody, Len(sDlg) + 1) = LCase(sDlg) + "="
			gsZCLPWhy = sZC_TrF("%1 is changed inside the loop (line %2)", sDlg, Str(iAt + 1))
			ProcedureReturn
		EndIf

	Next

	sIndent = sZC_LP_Indent(GetLine(iLoop))

	If iLoop = 0 Or FindString(LCase(GetLine(iLoop - 1)), LCase(sGad) + ".i = dialoggadget(") = 0
		ZC_LP_Add(iLoop, #ZC_LP_Before, sIndent + sZC_LP_Declare(iLine) + sGad + ".i = DialogGadget(" + sDlg + ", " + #DQUOTE$ + sName + #DQUOTE$ + ")" + #TAB$ + "; [ZC-LintPreview] looked up once")
	EndIf

	; every use of the same gadget in the loop
	iReOne = CreateRegularExpression(#PB_Any, "DialogGadget\s*\(\s*" + sZC_LP_ReSafe(sDlg) + "\s*,\s*" + #DQUOTE$ + sZC_LP_ReSafe(sName) + #DQUOTE$ + "\s*\)", #PB_RegularExpression_NoCase)

	If iReOne

		For iAt = iLoop + 1 To iEnd - 1
			sCode = sZC_LP_CodePart(GetLine(iAt))

			If MatchRegularExpression(iReOne, sCode)
				ZC_LP_Add(iAt, #ZC_LP_Replace, ReplaceRegularExpression(iReOne, sCode, sGad) + sZC_LP_Tail(GetLine(iAt)))
			EndIf

		Next

		FreeRegularExpression(iReOne)		; cleanup
	EndIf

EndProcedure

; sText + ... in a loop -> the StringBuilder
Procedure ZC_LP_PlanString(iLine.i, sNote.s)
	Protected sVar.s, sSB.s, iLoop.i, iEnd.i, iAt.i, sLine.s, sCode.s, sBlank.s, iReWord.i, iReAdd.i, sExpr.s, sIndent.s
	Protected sDecl.s, sWord.s

	gsZCLPNeeds		= sZC_Tr("Needs PureBasic 6.40 or newer (the StringBuilder library). Worth it for big loops - a few passes gain nothing.")
	gsZCLPExample	= "Protected iSB.i = CreateStringBuilder(#PB_Any)	; before the loop" + #LF$ + #LF$	+
					  "For iIndex = 0 To iCount - 1" + #LF$												+
					  #TAB$ + "AppendStringBuilderString(iSB, sPart(iIndex))	; was sText + sPart(iIndex)" + #LF$ +
					  "Next" + #LF$ + #LF$																+
					  "sText = GetStringBuilderString(iSB)	; once, after the loop" + #LF$				+
					  "FreeStringBuilder(iSB)"

	; [ZC-SBFix] changed 28/11/2026 - the note may come with or without its "[Speed] " tag (the Linter list and the light bulb
	; pass it without): Mid(sNote, 9) cut "sOut is built ..." to "built", so the plan used a variable called built and
	; changed none of the loop's lines
	sNote = Trim(sNote)

	If Left(sNote, 1) = "[" And FindString(sNote, "]")		; [ZC-SpeedWorth] any tag ([Speed?] too - was only "[Speed]")
		sNote = Trim(Mid(sNote, FindString(sNote, "]") + 1))
	EndIf

	sVar = Trim(StringField(sNote, 1, " "))		; "sText is built up ..." -> sText (was StringField(Mid(sNote, 9), 1, " "))

	If sVar = ""
		ProcedureReturn
	EndIf

	iLoop = iZC_LP_LoopStart(iLine)

	If iLoop < 0
		gsZCLPWhy = sZC_Tr("the loop starts on this line (or wasn't found)")
		ProcedureReturn
	EndIf

	iEnd = iZC_LP_LoopEnd(iLoop)

	If iEnd < 0
		gsZCLPWhy = sZC_Tr("the end of the loop wasn't found")
		ProcedureReturn
	EndIf

	giZCLPFirst	= iLoop
	giZCLPLast	= iEnd
	sSB			= "iSB" + sZC_LP_Bare(sVar)
	iReWord		= CreateRegularExpression(#PB_Any, "(?<![\w*])" + sZC_LP_ReSafe(sVar) + "(?![\w$])", #PB_RegularExpression_NoCase)
	iReAdd		= CreateRegularExpression(#PB_Any, "^\s*" + sZC_LP_ReSafe(sVar) + "\s*(?:=\s*" + sZC_LP_ReSafe(sVar) + "\s*)?\+\s*(.+)$", #PB_RegularExpression_NoCase)

	If iReWord = 0 Or iReAdd = 0

		If iReWord
			FreeRegularExpression(iReWord)
		EndIf

		If iReAdd
			FreeRegularExpression(iReAdd)
		EndIf

		ProcedureReturn
	EndIf

	; the loop's own lines must not read it (While sText ... / Until ...)
	If MatchRegularExpression(iReWord, sZC_LintFix_Blank(GetLine(iLoop))) Or MatchRegularExpression(iReWord, sZC_LintFix_Blank(GetLine(iEnd)))
		gsZCLPWhy = sZC_TrF("%1 is read by the loop's own line", sVar)
	EndIf

	For iAt = iLoop + 1 To iEnd - 1

		If gsZCLPWhy <> ""
			Break
		EndIf

		sLine	= GetLine(iAt)
		sCode	= sZC_LP_CodePart(sLine)
		sBlank	= sZC_LintFix_Blank(sLine)
		sWord	= StringField(LCase(Trim(ReplaceString(sBlank, #TAB$, " "))), 1, " ")

		If sWord = "procedurereturn" Or sWord = "goto" Or sWord = "end" Or sWord = "gosub"
			gsZCLPWhy = sZC_TrF("the loop has a %1 (line %2) - the join after the loop would be skipped", sWord, Str(iAt + 1))
			Break
		EndIf

		If MatchRegularExpression(iReWord, sBlank) = 0
			Continue
		EndIf

		If FindString(sBlank, ":")
			gsZCLPWhy = sZC_TrF("line %1 has more than one statement (:)", Str(iAt + 1))
			Break
		EndIf

		sExpr = ""

		If ExamineRegularExpression(iReAdd, sCode) And NextRegularExpressionMatch(iReAdd)
			sExpr = Trim(RegularExpressionGroup(iReAdd, 1))
		EndIf

		If sExpr = "" Or MatchRegularExpression(iReWord, sZC_LintFix_Blank(sExpr))
			gsZCLPWhy = sZC_TrF("%1 is also read inside the loop (line %2) - it isn't whole until after the loop", sVar, Str(iAt + 1))
			Break
		EndIf

		ZC_LP_Add(iAt, #ZC_LP_Replace, sZC_LP_Indent(sLine) + "AppendStringBuilderString(" + sSB + ", " + sExpr + ")" + sZC_LP_Tail(sLine))
	Next

	FreeRegularExpression(iReWord)		; cleanup
	FreeRegularExpression(iReAdd)

	If gsZCLPWhy <> ""
		ClearList(gstZCLPEdit())
		ProcedureReturn
	EndIf

	sIndent	= sZC_LP_Indent(GetLine(iLoop))
	sDecl	= sIndent + sZC_LP_Declare(iLine) + sSB + ".i = CreateStringBuilder(#PB_Any)" + #TAB$ + "; [ZC-LintPreview] " + sVar + " built in one go" + #LF$ +
			  sIndent + "AppendStringBuilderString(" + sSB + ", " + sVar + ")" + #TAB$ + "; what it held before the loop"
	ZC_LP_Add(iLoop, #ZC_LP_Before, sDecl)
	ZC_LP_Add(iEnd, #ZC_LP_After, sIndent + sVar + " = GetStringBuilderString(" + sSB + ")" + #LF$ + sIndent + "FreeStringBuilder(" + sSB + ")")
EndProcedure

; ---------------------------------------------------------------------------------------------
;  the preview text and Apply
; ---------------------------------------------------------------------------------------------

; the lines giZCLPFirst..giZCLPLast as they are (bNew = #False) or as they would be, changed lines marked
Procedure.s sZC_LP_Show(bNew.b)
	Protected iLine.i, sOut.s, sText.s, bReplaced.b, iPart.i

	For iLine = giZCLPFirst To giZCLPLast
		bReplaced = #False

		ForEach gstZCLPEdit()

			If gstZCLPEdit()\iLine = iLine

				Select gstZCLPEdit()\iKind
					Case #ZC_LP_Before

						If bNew

							For iPart = 1 To CountString(gstZCLPEdit()\sText, #LF$) + 1
								sOut + "+  " + StringField(gstZCLPEdit()\sText, iPart, #LF$) + #LF$
							Next

						EndIf

					Case #ZC_LP_Replace
						bReplaced = #True
						sText = gstZCLPEdit()\sText
				EndSelect

			EndIf

		Next

		If bReplaced And bNew
			sOut + "+  " + sText + #LF$
		ElseIf bReplaced
			sOut + "-  " + GetLine(iLine) + #LF$
		Else
			sOut + "   " + GetLine(iLine) + #LF$
		EndIf

		If bNew

			ForEach gstZCLPEdit()

				If gstZCLPEdit()\iLine = iLine And gstZCLPEdit()\iKind = #ZC_LP_After

					For iPart = 1 To CountString(gstZCLPEdit()\sText, #LF$) + 1
						sOut + "+  " + StringField(gstZCLPEdit()\sText, iPart, #LF$) + #LF$
					Next

				EndIf

			Next

		EndIf

	Next

	ProcedureReturn ReplaceString(RTrim(sOut, #LF$), #TAB$, "    ")
EndProcedure

; text put in at a place in the editor
Procedure ZC_LP_Insert(iPos.i, sText.s)
	Protected *pText

	If *ActiveSource\Parser\Encoding = 1
		*pText = UTF8(sText)
	Else
		*pText = Ascii(sText)
	EndIf

	If *pText
		SendEditorMessage(#SCI_INSERTTEXT, iPos, *pText)
		FreeMemory(*pText)		; cleanup
	EndIf

EndProcedure

; the changes written in, from the bottom up, as one undo step
Procedure ZC_LP_Apply()
	Protected sEol.s

	Select SendEditorMessage(#SCI_GETEOLMODE)
		Case #SC_EOL_CRLF	: sEol = #CRLF$
		Case #SC_EOL_CR		: sEol = #CR$
		Default				: sEol = #LF$
	EndSelect

	SortStructuredList(gstZCLPEdit(), #PB_Sort_Descending, OffsetOf(ZC_LPEdit\iOrder), TypeOf(ZC_LPEdit\iOrder))
	SendEditorMessage(#SCI_BEGINUNDOACTION)

	ForEach gstZCLPEdit()

		Select gstZCLPEdit()\iKind
			Case #ZC_LP_Replace
				ZC_LintFix_SetLine(gstZCLPEdit()\iLine, gstZCLPEdit()\sText)

			Case #ZC_LP_Before
				ZC_LP_Insert(SendEditorMessage(#SCI_POSITIONFROMLINE, gstZCLPEdit()\iLine), ReplaceString(gstZCLPEdit()\sText, #LF$, sEol) + sEol)

			Case #ZC_LP_After
				ZC_LP_Insert(SendEditorMessage(#SCI_GETLINEENDPOSITION, gstZCLPEdit()\iLine), sEol + ReplaceString(gstZCLPEdit()\sText, #LF$, sEol))
		EndSelect

	Next

	SendEditorMessage(#SCI_ENDUNDOACTION)
	ChangeStatus(sZC_TrF("The faster way written in (%1 change(s)) - Ctrl+Z takes it all back", Str(ListSize(gstZCLPEdit()))), 5000)
	ClearList(gstZCLPEdit())
	ZC_Rules_RunNow()		; the notes made again for the file as it is now
EndProcedure

; ---------------------------------------------------------------------------------------------
;  the window
; ---------------------------------------------------------------------------------------------

; right-click a [Speed] note > Show the faster way... (ZC_LintFix_Do)
Procedure ZC_LintPreview_Open(iLine.i, sNote.s)
	Protected iXml.i, iDlg.i, iWin.i, iNow.i, iNew.i, iNewTitle.i, iInfo.i, iApply.i, iClose.i, iFont.i, iEvent.i
	Protected bDone.b, bApply.b, sInfo.s

	ClearList(gstZCLPEdit())
	gsZCLPWhy		= ""
	gsZCLPExample	= ""
	gsZCLPNeeds		= ""
	giZCLPFirst		= iLine
	giZCLPLast		= iLine

	If FindString(sNote, "DialogGadget()")
		ZC_LP_PlanDialogGadget(iLine)
	ElseIf FindString(sNote, " is built up with + in a loop")
		ZC_LP_PlanString(iLine, sNote)
	ElseIf FindString(LCase(sNote), "peeks(") Or FindString(LCase(sNote), "pokes(")	; [ZC-NoPeekS] added 28/11/2026 - a whole string in one call
		gsZCLPWhy = sZC_Tr("PeekS() / PokeS() read or write the whole string in one call - there is nothing to make faster")
	ElseIf FindString(LCase(sNote), "peek") Or FindString(LCase(sNote), "poke")
		ZC_LP_PlanPointer(iLine, sNote)
	Else
		gsZCLPWhy = sZC_Tr("there is no rewrite for this note yet")
	EndIf

	If gsZCLPWhy = "" And ListSize(gstZCLPEdit()) = 0
		gsZCLPWhy = sZC_Tr("nothing found to change")
	EndIf

	iXml = iZC_DlgLang_CatchXML(#PB_Any, ?ZCLPXmlStart, ?ZCLPXmlEnd - ?ZCLPXmlStart)

	If iXml = 0 Or XMLStatus(iXml) <> #PB_XML_Success

		If iXml
			FreeXML(iXml)
		EndIf

		ProcedureReturn
	EndIf

	iDlg = CreateDialog(#PB_Any)

	If iDlg = 0 Or OpenXMLDialog(iDlg, iXml, "lintpreview", #PB_Ignore, #PB_Ignore, #PB_Ignore, #PB_Ignore, WindowID(#WINDOW_Main)) = 0

		If iDlg
			FreeDialog(iDlg)
		EndIf

		FreeXML(iXml)
		ProcedureReturn
	EndIf

	iWin		= DialogWindow(iDlg)
	iNow		= DialogGadget(iDlg, "EdNow")
	iNew		= DialogGadget(iDlg, "EdNew")
	iNewTitle	= DialogGadget(iDlg, "TxtNew")
	iInfo		= DialogGadget(iDlg, "TxtInfo")
	iApply		= DialogGadget(iDlg, "BtnApply")
	iClose		= DialogGadget(iDlg, "BtnClose")
	SetWindowTitle(iWin, GetWindowTitle(iWin) + "  v" + #ZC_Ver_LintPreview$ + #ZC_BuildKind$)
	SetGadgetText(DialogGadget(iDlg, "TxtNote"), sNote)

	CompilerIf #CompileWindows
		iFont = LoadFont(#PB_Any, "Consolas", 10)
	CompilerElse
		iFont = LoadFont(#PB_Any, "Monospace", 10)
	CompilerEndIf

	If iFont
		SetGadgetFont(iNow, FontID(iFont))
		SetGadgetFont(iNew, FontID(iFont))
	EndIf

	If gsZCLPWhy = ""
		SetGadgetText(iNow, sZC_LP_Show(#False))
		SetGadgetText(iNew, sZC_LP_Show(#True))
		sInfo = sZC_Tr("- = the line now   + = the line after Apply.   Apply is one undo step (Ctrl+Z).")
	Else
		SetGadgetText(iNow, sZC_LP_Show(#False))
		SetGadgetText(iNewTitle, sZC_Tr("Example:"))
		SetGadgetText(iNew, ReplaceString(gsZCLPExample, #TAB$, "    "))
		sInfo = sZC_Tr("Not changed here automatically:") + " " + gsZCLPWhy
		DisableGadget(iApply, #True)
	EndIf

	If gsZCLPNeeds <> ""
		sInfo + #LF$ + gsZCLPNeeds
	EndIf

	SetGadgetText(iInfo, sInfo)
	AddKeyboardShortcut(iWin, #PB_Shortcut_Escape, 1)
	RefreshDialog(iDlg)
	ResizeWindow(iWin, #PB_Ignore, #PB_Ignore, DesktopScaledX(820), DesktopScaledY(560))
	HideWindow(iWin, #False, #PB_Window_WindowCentered)
	DisableWindow(#WINDOW_Main, #True)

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
					Case iApply
						bApply	= #True
						bDone	= #True

					Case iClose
						bDone = #True
				EndSelect

		EndSelect

	Until bDone

	DisableWindow(#WINDOW_Main, #False)
	CloseWindow(iWin)
	FreeDialog(iDlg)		; cleanup
	FreeXML(iXml)

	If iFont
		FreeFont(iFont)
	EndIf

	SetActiveWindow(#WINDOW_Main)

	If bApply And gsZCLPWhy = "" And ListSize(gstZCLPEdit())
		ZC_LP_Apply()
	EndIf

	ClearList(gstZCLPEdit())
EndProcedure

; at shutdown
Procedure ZC_LintPreview_Free()
	FreeList(gstZCLPEdit())

	If giZCLPReAddr
		FreeRegularExpression(giZCLPReAddr)
		giZCLPReAddr = 0
	EndIf

	If giZCLPReFor
		FreeRegularExpression(giZCLPReFor)
		giZCLPReFor = 0
	EndIf

EndProcedure

DataSection
	ZCLPXmlStart:
	IncludeBinary #PB_Compiler_FilePath + "ZC_LintPreview.xml"	; [ZC-LintPreview]
	ZCLPXmlEnd:
EndDataSection
