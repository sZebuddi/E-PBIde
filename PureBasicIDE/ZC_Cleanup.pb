; --------------------------------------------------------------------------------------------
;  [ZC-Licence] Copyright (c) 2026 Zeb (github.com/sZebuddi). Written by Zeb & Claude.
;  Part of an unofficial modified PureBasic IDE. Licensed under the GNU GPL v3 -
;  see LICENSE in the project root. Not made or supported by Fantaisie Software.
;  [ZC-Credit] Extra term (GPL v3 s.7b): keep the Zeb & Claude credit - see ZC-NOTICE.txt.
; --------------------------------------------------------------------------------------------
;  [ZC-Cleanup] New file - added by Zeb & Claude, 2026-11-22
;  Last updated : 10/12/2026 UK   (version 9 [ZC-GcCentre] its window opens in the middle of the editor);  10/12/2026 UK   (version 8 [ZC-ModernCleaner] the modern look: its window a page, ZC_CleanPage.pb);  10/12/2026 UK   (version 7 [ZC-GcPartly] also what is freed but not always (the Linter's newer leak notes));  09/12/2026 UK   (version 6 [ZC-GcLogOff] the temporary [ZC-GcLog] step log taken out again (the freeze is fixed));  07/12/2026 UK   (version 5 [ZC-GcSafeFree] a local's Free line goes before each ProcedureReturn (it went after the last one, where it never ran), not at all when it is handed on (still in use after the procedure));  07/12/2026 UK   ([ZC-GcMapFix] the freeze: the syntax check's line map overwrote memory (a .s field passed as *String) - now a String structure; [ZC-GcLog] temporary step log to E-PBIde-GcLog.txt, to find the freeze);  26/11/2026 14:20 UK   (version 3 [ZC-Lang5] its texts in the IDE's language);  25/11/2026 09:14 UK   ([ZC-DlgLang] version 2 the window's texts in the IDE's language);  22/11/2026 17:10 UK   (version 1)
;
;  Tools > Garbage Cleaner: writes the missing Free...() lines into the active source - but only after you
;  have seen them and said yes.
;    - the Linter (ZC_Rules.pb, rule 3) finds what is made and never freed in this file: AllocateMemory /
;      AllocateStructure, images, fonts, files, mutexes, semaphores, regular expressions, XML, JSON,
;      (not lists, maps and arrays: PureBasic frees them  [ZC-LintFred]). It hands them over in gstZCCleanMade() (it runs for this even when the
;      Linter is switched off; its marks are taken off again then)
;    - each one gets a line that frees it safely: If IsImage(#img) : FreeImage(#img) : EndIf,
;      If *pMem : FreeMemory(*pMem) : EndIf, FreeList(sNames()) ...
;    - where it goes:
;        made in a procedure and kept in a local variable  -> before each ProcedureReturn (on a line of its own)
;          after the line that made it, and before EndProcedure when the code can get there  [ZC-GcSafeFree]
;        everything else (constants, globals, made outside procedures) -> one block where the program ends:
;          before its last End outside any procedure and block, else before a DataSection that ends the file,
;          else at the end of the file; freed in the reverse order they were made
;    - not written (shown, with why): a procedure's parameter (whoever made it frees it), a Static (lives as
;      long as the program), a local the procedure returns (free it where it is used), a local handed on -
;      stored in a global / list / structure or given to a thread, event, gadget ... (still in use)  [ZC-GcSafeFree]
;    - the list: tick / untick each one, double-click a row to go to the line that made it
;    - the preview below shows every place the lines go, with the lines around them, as they will be written
;    - syntax checked first: the whole file as it would be, in a copy in %TEMP% (IncludePath on line 1, so relative
;      includes work and the line numbers stay), checked by the compiler (/CHECK) in its own thread once the ticks
;      stop changing. Write stays off until it passes; a failure shows the message and whether it is in the
;      Cleaner's lines or yours. The file as it is gets checked once too: an error already there is not blamed on
;      the Cleaner (it can then still be written)
;    - "Write into the source" writes the ticked ones as ONE undo step (Ctrl+Z in the editor takes it all out)
;      and marks each block "; [ZC-Cleanup]"
;  Its window is #PB_Any (Dialog library, ZC_Cleanup.xml) with events by BindEvent(), as the Call Map.
;  Included by PureBasic.pb after ZC_Rules.pb; UserInterface.pb calls ZC_CleanupOpen().
; --------------------------------------------------------------------------------------------

#ZC_Ver_Cleanup$	= "9"				; [ZC-GcLogOff] 6 the temporary step log taken out; [ZC-GcSafeFree] 5 Free lines before ProcedureReturn, not for locals handed on;  [ZC-GcMapFix] 4 the syntax check no longer overwrites memory (the freeze);  [ZC-DlgLang] 2 the window texts in the IDE language; version: + 1 each change (in the title bar)  [ZC-Lang5] 3 texts in the IDE's language
#ZC_Gc_Mark$		= "[ZC-Cleanup]"	; on the comment above each block written
#ZC_Gc_Timer		= 1				; its window timer: the syntax check starts once the ticks stop changing ...
#ZC_Gc_Delay		= 400				; ... for this many ms

Enumeration							; the syntax check (giZCGcChk)
	#ZC_Gc_ChkNone					; nothing to check, or it could not run (written anyway)
	#ZC_Gc_ChkWait					; waiting / checking (not written yet)
	#ZC_Gc_ChkOk					; the file compiles with the lines
	#ZC_Gc_ChkOldBad				; the file has an error without them too (written if you say so)
	#ZC_Gc_ChkBroken				; the lines would break the file (not written)
EndEnumeration

Structure stZCGcProc		; a procedure of the file
	sName.s
	iStart.i				; its Procedure line (0 based)
	iEnd.i					; its EndProcedure line (0 based), -1 = none found
	sIndent.s				; the EndProcedure line's indent
	bReturns.b				; it has a ProcedureReturn
	sParams.s				; its parameters "|*pdata|snames|" (small letters, no $)
	sLocal.s				; Protected / Define names
	sStatic.s				; Static names
	sShared.s				; Shared names
	sReturned.s				; every name on its ProcedureReturn lines
	sRetLines.s				; [ZC-GcSafeFree] lines that start with ProcedureReturn "|12|30|" (0 based)
	sRetInline.s			; [ZC-GcSafeFree] lines with a ProcedureReturn after other code ("If x : ProcedureReturn") "|12|"
	iLastCode.i				; [ZC-GcSafeFree] its last line with code before EndProcedure (0 based)
EndStructure

Structure stZCGcRun			; one run of the compiler
	sOut.s					; what it printed
	iExit.i					; its exit code, -1 = could not be started
EndStructure

Structure stZCGcJob			; one syntax check (made in the main thread, run in its own, freed by ZC_Gc_CheckDone())
	iGen.i					; giZCGcGen when it started
	sCompiler.s
	sDir.s					; working folder (the file's)
	sThread.s				; "1" = the source is compiled thread-safe
	sNew.s					; the copy with the lines in
	sOld.s					; the copy as it is ("" = known already)
	sMap.String				; where the lines went in the new copy ("at:lines|") [ZC-GcMapFix] 07/12/2026 was sMap.s: @*Job\sMap then gave the address of its characters, not of the string, and *sMap\s + ... wrote over memory
	rNew.stZCGcRun
	rOld.stZCGcRun
EndStructure

Structure stZCGcFix			; one thing to free
	iMade.i					; the line that made it (0 based)
	sMade.s					; what made it ("CatchImage")
	sFree.s					; what frees it ("FreeImage")
	sWhat.s					; what it is ("#imgDrop", "*pMem", "sNames()")
	sCode.s					; the line written (without its indent)
	iAt.i					; written before this line (0 based; = line count: at the end), -1 = not written
	sIndent.s				; its indent
	iGroup.i				; 0 = the end-of-program block, else the procedure's number (1 based)
	sWhere.s				; where it goes, for the list
	sNote.s					; why not written / something to know
	bTick.b					; ticked
EndStructure

Global giZCGcDlg.i, giZCGcXml.i, giZCGcWin.i, giZCGcInfo.i, giZCGcSplit.i, giZCGcList.i, giZCGcPreview.i
Global giZCGcAll.i, giZCGcNone.i, giZCGcRefresh.i, giZCGcApply.i, giZCGcCancel.i, giZCGcCheck.i
Global giZCGcGadget.i	= -1			; the editor that was read
Global giZCGcLength.i					; ... its length then (written only if it is the same now)
Global giZCGcLines.i					; ... its number of lines then
Global gsZCGcFile.s						; ... its file name (for the title)
Global gsZCGcWarn.s						; End inside a procedure: the cleanup at the end may never run
Global NewList gstZCGcFix.stZCGcFix()	; what to free
Global NewList gstZCGcProc.stZCGcProc()	; the file's procedures
Global giZCGcPlaces.i					; how many places lines go (ticked ones)
Global giZCGcGen.i						; + 1 at each change of the ticks (a check of older ticks is thrown away)
Global giZCGcChk.i						; the check: #ZC_Gc_Chk...
Global giZCGcOldExit.i	= -2			; the file as it is: the compiler's exit code, -2 = not checked yet
Global gsZCGcOldMsg.s					; ... its error
Global gbZCGcBound.b					; ZC_Gc_CheckDone() bound to #ZC_Event_GcCheckDone (once)

Declare ZC_Cleanup_Close()
Declare ZC_Gc_CheckDone()
Declare ZC_Gc_CheckSoon()
Declare ZC_CleanPage_Open()				; [ZC-ModernCleaner] added - the modern look's window (ZC_CleanPage.pb)
Declare ZC_CleanPage_Changed(bList.b)
Declare ZC_CleanPage_Close()

; ---------------------------------------------------------------------------------------------
; reading the file

; the blanks a line starts with
Procedure.s sZC_Gc_Indent(sLine.s)
	Protected iPos.i = 1

	While iPos <= Len(sLine) And (Mid(sLine, iPos, 1) = #TAB$ Or Mid(sLine, iPos, 1) = " ")
		iPos + 1
	Wend

	ProcedureReturn Left(sLine, iPos - 1)
EndProcedure

; how names are compared: small letters, no $, no () and only the part before a \ (*pObj\img -> *pobj)
Procedure.s sZC_Gc_Key(sName.s)
	sName = LCase(RemoveString(RemoveString(RemoveString(Trim(sName), "$"), "("), ")"))

	If FindString(sName, "\")
		sName = StringField(sName, 1, "\")
	EndIf

	ProcedureReturn sName
EndProcedure

; the names declared by "a.i, *b, NewList c.s()" as "|a|*b|c|"
Procedure.s sZC_Gc_Names(sText.s)
	Protected NewList sName.s()
	Protected sOut.s = "|"

	ZC_Rules_SplitNames(sText, sName())

	ForEach sName()
		sOut + sZC_Gc_Key(sName()) + "|"
	Next

	FreeList(sName())
	ProcedureReturn sOut
EndProcedure

; every name on a line as "|name|*p|" (for the ProcedureReturn lines)
Procedure.s sZC_Gc_Words(sCode.s)
	Protected iPos.i, sChar.s, sWord.s, sOut.s = "|"

	sCode = LCase(sCode) + " "

	For iPos = 1 To Len(sCode)
		sChar = Mid(sCode, iPos, 1)

		If FindString("*_abcdefghijklmnopqrstuvwxyz0123456789", sChar)
			sWord + sChar
		Else

			If sWord <> ""
				sOut + sWord + "|"
				sWord = ""
			EndIf

		EndIf

	Next

	ProcedureReturn sOut
EndProcedure

; the line that frees sWhat (made by what sFree frees), safe when it was never made / already freed
Procedure.s sZC_Gc_FreeLine(sFree.s, sWhat.s)
	Protected sIs.s

	Select LCase(sFree)
		Case "freeimage"				: sIs = "IsImage"
		Case "freefont"					: sIs = "IsFont"
		Case "closefile"				: sIs = "IsFile"
		Case "freeregularexpression"	: sIs = "IsRegularExpression"
		Case "freexml"					: sIs = "IsXML"
		Case "freejson"					: sIs = "IsJSON"
		Case "freelist", "freemap", "freearray"
			ProcedureReturn sFree + "(" + sWhat + ")"
		Default		; FreeMemory / FreeStructure / FreeMutex / FreeSemaphore: there is no Is...() - a 0 means not made
			ProcedureReturn "If " + sWhat + " : " + sFree + "(" + sWhat + ") : EndIf"
	EndSelect

	ProcedureReturn "If " + sIs + "(" + sWhat + ") : " + sFree + "(" + sWhat + ") : EndIf"
EndProcedure

; [ZC-GcSafeFree] added 07/12/2026 - is a procedure's local handed on to something that outlives the procedure?
; Looks at lines iFrom..iTo for sBase (a key from sZC_Gc_Key) being stored in a global / Static / Shared, in a
; list, map, array or structure field, or given to something that keeps it (a thread, an event, a gadget's image or
; font ...). Copying it into another local (*pByte.Ascii = *pMem) is not handing it on.
; Returns the line it is handed on (0 based), -1 = it stays in the procedure (safe to free there)
Procedure.i iZC_Gc_HandedOn(iFrom.i, iTo.i, sBase.s, sLocals.s, sKept.s)
	Protected iLine.i, sCode.s, sStatement.s, iStatements.i, iIndex.i, sPart.s, sWords.s, sFirst.s
	Protected iEq.i, sLeft.s, sKey.s, bDecl.b
	Protected sKeepers.s	= "|createthread|postevent|setgadgetdata|setwindowdata|setgadgetitemdata|imagegadget|buttonimagegadget|" +
							  "setgadgetstate|setgadgetattribute|setgadgetitemimage|addgadgetitem|menuitem|toolbarimagebutton|" +
							  "addsystrayicon|changesystrayicon|statusbarimage|setgadgetfont|sendmessage_|setprop_|"

	For iLine = iFrom To iTo
		sCode = LCase(sZC_Rules_Code(GetLine(iLine)))

		If FindString(sZC_Gc_Words(sCode), "|" + sBase + "|") = 0
			Continue
		EndIf

		sStatement	= ReplaceString(sCode, "::", "..")
		iStatements	= CountString(sStatement, ":") + 1

		For iIndex = 1 To iStatements
			sPart	= StringField(sStatement, iIndex, ":")
			sWords	= sZC_Gc_Words(sPart)

			If FindString(sWords, "|" + sBase + "|") = 0
				Continue
			EndIf

			; given to something that keeps it after the procedure ends
			sFirst = sZC_Rules_FirstWord(sPart)

			Select sFirst
				Case "if", "elseif", "while", "until", "case", "select", "procedurereturn", "debug", "for", "foreach"
					; a test / loop / return, not a store (a keeper inside it is still looked for below)
					sFirst = "-"
			EndSelect

			For iEq = 2 To CountString(sKeepers, "|")

				If FindString(sWords, "|" + StringField(sKeepers, iEq, "|") + "|")
					ProcedureReturn iLine
				EndIf

			Next

			If sFirst = "-"
				Continue
			EndIf

			; stored: name = ... sBase ...
			bDecl = #False

			Select sFirst
				Case "global", "static", "shared", "threaded"
					ProcedureReturn iLine
				Case "protected", "define"
					bDecl	= #True
					sPart	= Mid(LTrim(ReplaceString(sPart, #TAB$, " ")), Len(sFirst) + 1)

					If Left(sPart, 1) = "."		; Protected.i x = ...
						sPart = Mid(sPart, FindString(sPart + " ", " "))
					EndIf

			EndSelect

			iEq = FindString(sPart, "=")

			If iEq = 0 Or (iEq > 1 And FindString("<>!", Mid(sPart, iEq - 1, 1)))
				Continue
			EndIf

			sLeft = Trim(Left(sPart, iEq - 1))

			If FindString(sZC_Gc_Words(Mid(sPart, iEq + 1)), "|" + sBase + "|") = 0
				Continue		; it is given a new value here, not handed on
			EndIf

			If FindString(sLeft, "\") Or FindString(sLeft, "(")
				ProcedureReturn iLine		; into a structure field, a list, map or array element
			EndIf

			sKey = sZC_Gc_Key(StringField(sLeft, 1, "."))

			If sKey = sBase Or bDecl Or FindString(sLocals, "|" + sKey + "|")
				Continue		; a copy in another local
			EndIf

			If FindString(sKept, "|" + sKey + "|")
				ProcedureReturn iLine		; into a global / Static / Shared
			EndIf

		Next

	Next

	ProcedureReturn -1
EndProcedure

; the file's procedures, the globals, and where the program ends; returns the end-of-program line (0 based),
; sets *sIndent / *sWhere for it
Procedure.i iZC_Gc_ReadFile(*sIndent.String, *sWhere.String, *sGlobals.String)
	Protected iLines.i, iLine.i, sLine.s, sCode.s, sFirst.s, bInProc.b, iDepth.i, sStatement.s, iIndex.i, iStatements.i
	Protected iEnd.i = -1, sEndIndent.s, iTailData.i = -1, bInData.b, iReProc.i, iReDecl.i, sKey.s, sEndProcs.s, sWords.s

	iLines		= SendEditorMessage(#SCI_GETLINECOUNT)
	iReProc		= CreateRegularExpression(#PB_Any, "^\s*Procedure(?:C|DLL|CDLL)?(?:\.\w+)?\s+(\*?\w+\$?)\s*\((.*)\)", #PB_RegularExpression_NoCase)
	iReDecl		= CreateRegularExpression(#PB_Any, "^\s*(Protected|Define|Static|Shared|Global|Threaded)(?:\.\w+)?\s+(.*)$", #PB_RegularExpression_NoCase)
	ClearList(gstZCGcProc())
	gsZCGcWarn			= ""
	*sGlobals\s			= "|"

	If iReProc = 0 Or iReDecl = 0

		If iReProc : FreeRegularExpression(iReProc) : EndIf
		If iReDecl : FreeRegularExpression(iReDecl) : EndIf

		ProcedureReturn iLines
	EndIf

	For iLine = 0 To iLines - 1
		sLine	= GetLine(iLine)
		sCode	= sZC_Rules_Code(sLine)
		sFirst	= sZC_Rules_FirstWord(sCode)

		Select sFirst
			Case "procedure", "procedurec", "proceduredll", "procedurecdll"
				AddElement(gstZCGcProc())
				gstZCGcProc()\iStart	= iLine
				gstZCGcProc()\iEnd		= -1
				gstZCGcProc()\sParams	= "|"
				gstZCGcProc()\sLocal	= "|"
				gstZCGcProc()\sStatic	= "|"
				gstZCGcProc()\sShared	= "|"
				gstZCGcProc()\sReturned	= "|"
				gstZCGcProc()\sRetLines	= "|"		; [ZC-GcSafeFree]
				gstZCGcProc()\sRetInline	= "|"		; [ZC-GcSafeFree]
				gstZCGcProc()\iLastCode	= iLine		; [ZC-GcSafeFree]

				If ExamineRegularExpression(iReProc, sCode) And NextRegularExpressionMatch(iReProc)
					gstZCGcProc()\sName		= RegularExpressionGroup(iReProc, 1)
					gstZCGcProc()\sParams	= sZC_Gc_Names(ReplaceString(ReplaceString(ReplaceString(RegularExpressionGroup(iReProc, 2), "List ", "", #PB_String_NoCase), "Map ", "", #PB_String_NoCase), "Array ", "", #PB_String_NoCase))
				EndIf

				bInProc = #True
				Continue

			Case "endprocedure"

				If bInProc And ListSize(gstZCGcProc())
					gstZCGcProc()\iEnd		= iLine
					gstZCGcProc()\sIndent	= sZC_Gc_Indent(sLine)
				EndIf

				bInProc = #False
				Continue
		EndSelect

		; declarations: locals / statics / shared in a procedure, globals outside
		If ExamineRegularExpression(iReDecl, sCode) And NextRegularExpressionMatch(iReDecl)
			sKey = LCase(RegularExpressionGroup(iReDecl, 1))

			If bInProc

				Select sKey
					Case "protected", "define"	: gstZCGcProc()\sLocal  + Mid(sZC_Gc_Names(RegularExpressionGroup(iReDecl, 2)), 2)
					Case "static"				: gstZCGcProc()\sStatic + Mid(sZC_Gc_Names(RegularExpressionGroup(iReDecl, 2)), 2)
					Case "shared"				: gstZCGcProc()\sShared + Mid(sZC_Gc_Names(RegularExpressionGroup(iReDecl, 2)), 2)
				EndSelect

			ElseIf sKey = "global" Or sKey = "threaded"
				*sGlobals\s + Mid(sZC_Gc_Names(RegularExpressionGroup(iReDecl, 2)), 2)
			EndIf

		EndIf

		If bInProc
			sWords = sZC_Gc_Words(sCode)		; (looked at once)

			If FindString(sWords, "|procedurereturn|")
				gstZCGcProc()\bReturns	= #True
				gstZCGcProc()\sReturned	+ Mid(sWords, 2)

				; [ZC-GcSafeFree] where it returns: a line of its own (a Free line can go before it) or after other code
				If sFirst = "procedurereturn"
					gstZCGcProc()\sRetLines + Str(iLine) + "|"
				Else
					gstZCGcProc()\sRetInline + Str(iLine) + "|"
				EndIf

			EndIf

			If Trim(ReplaceString(sCode, #TAB$, " ")) <> ""
				gstZCGcProc()\iLastCode = iLine		; [ZC-GcSafeFree]
			EndIf

			If FindString(sWords, "|end|") And FindString(sEndProcs, "|" + gstZCGcProc()\sName + "|") = 0
				sEndProcs + "|" + gstZCGcProc()\sName + "|"
			EndIf

			Continue
		EndIf

		; outside procedures: a DataSection that ends the file, and the last End outside any block
		If sFirst = "datasection"
			bInData		= #True
			iTailData	= iLine
			Continue
		ElseIf sFirst = "enddatasection"
			bInData = #False
			Continue
		ElseIf bInData
			Continue
		EndIf

		If Trim(ReplaceString(sCode, #TAB$, " ")) <> ""
			iTailData = -1			; code after it: the DataSection does not end the file
		EndIf

		sStatement	= ReplaceString(sCode, "::", "..")
		iStatements	= CountString(sStatement, ":") + 1

		For iIndex = 1 To iStatements

			Select sZC_Rules_FirstWord(StringField(sStatement, iIndex, ":"))
				Case "if", "select", "for", "foreach", "while", "repeat", "with"
					iDepth + 1
				Case "endif", "endselect", "next", "wend", "until", "forever", "endwith"

					If iDepth > 0
						iDepth - 1
					EndIf

				Case "end"

					If iDepth = 0
						iEnd		= iLine
						sEndIndent	= sZC_Gc_Indent(sLine)
					EndIf

			EndSelect

		Next

	Next

	FreeRegularExpression(iReProc)
	FreeRegularExpression(iReDecl)

	If sEndProcs <> ""
		gsZCGcWarn = sZC_TrF("End is also called in %1() - when the program stops there, the block at the end does not run.", ReplaceString(Trim(ReplaceString(sEndProcs, "||", ", "), "|"), "|", ""))	; [ZC-Lang5] in the IDE's language
	EndIf

	If iEnd >= 0
		*sIndent\s	= sEndIndent
		*sWhere\s	= sZC_TrF("end of program: before End (line %1)", Str(iEnd + 1))	; [ZC-Lang5] in the IDE's language
		ProcedureReturn iEnd
	ElseIf iTailData >= 0
		*sIndent\s	= ""
		*sWhere\s	= sZC_TrF("end of program: before the DataSection (line %1)", Str(iTailData + 1))	; [ZC-Lang5] in the IDE's language
		ProcedureReturn iTailData
	EndIf

	*sIndent\s	= ""
	*sWhere\s	= sZC_Tr("end of program: the end of the file")	; [ZC-Lang5] in the IDE's language
	ProcedureReturn iLines
EndProcedure

; [ZC-GcSafeFree] added 07/12/2026 (was in iZC_Gc_Build) - the current gstZCGcFix() is dropped when the same
; thing is already freed at the same place (sKey = "freeimage(#img)")
Procedure ZC_Gc_Seen(Map bSeen.b(), sKey.s)
	sKey + "@" + Str(gstZCGcFix()\iAt)

	If FindMapElement(bSeen(), sKey)
		DeleteElement(gstZCGcFix())
	Else
		bSeen(sKey) = #True
	EndIf

EndProcedure

; what the Linter found, turned into lines to write; returns how many
Procedure.i iZC_Gc_Build()
	Protected iWas.i, iEndAt.i, sEndIndent.String, sEndWhere.String, sGlobals.String, sKey.s, sBase.s, sFirst.s
	Protected NewMap bSeen.b()
	Protected NewList iPlace.i()		; [ZC-GcSafeFree] where a local's Free line goes
	Protected sWhyNot.s, bAsks.b	; [ZC-GcPartly]
	Protected iHanded.i, iIndex.i, iLine.i, sInline.s, bSeenDone.b, stFix.stZCGcFix		; [ZC-GcSafeFree]

	ClearList(gstZCGcFix())
	giZCGcOldExit	= -2		; the file is checked again as it is now
	gsZCGcOldMsg	= ""

	; the Linter's rule 3, run for us (its marks go again if it is switched off)
	iWas				= iZCRules
	iZCRules			= 1
	gbZCCleanGather		= #True
	ZC_Rules_Check()
	gbZCCleanGather		= #False
	iZCRules			= iWas

	If iWas = 0
		ZC_Rules_ClearMarks()
	EndIf

	iEndAt			= iZC_Gc_ReadFile(@sEndIndent, @sEndWhere, @sGlobals)
	giZCGcGadget	= *ActiveSource\EditorGadget
	giZCGcLength	= SendEditorMessage(#SCI_GETLENGTH)
	giZCGcLines		= SendEditorMessage(#SCI_GETLINECOUNT)
	gsZCGcFile		= GetFilePart(*ActiveSource\FileName$)

	If gsZCGcFile = ""
		gsZCGcFile = "(new file)"
	EndIf

	ForEach gstZCCleanMade()
		sKey		= LCase(gstZCCleanMade()\sFree + "(" + RemoveString(RemoveString(gstZCCleanMade()\sWhat, " "), #TAB$) + ")")
		bSeenDone	= #False		; [ZC-GcSafeFree]

		AddElement(gstZCGcFix())
		gstZCGcFix()\iMade	= gstZCCleanMade()\iLine
		gstZCGcFix()\sMade	= gstZCCleanMade()\sMade
		gstZCGcFix()\sFree	= gstZCCleanMade()\sFree
		gstZCGcFix()\sWhat	= gstZCCleanMade()\sWhat
		gstZCGcFix()\sCode	= sZC_Gc_FreeLine(gstZCCleanMade()\sFree, gstZCCleanMade()\sWhat)
		gstZCGcFix()\bTick	= #True

		; the end-of-program block, unless it is a procedure's own local (below)
		gstZCGcFix()\iAt		= iEndAt
		gstZCGcFix()\sIndent	= sEndIndent\s
		gstZCGcFix()\sWhere		= sEndWhere\s

		; [ZC-GcPartly] added 10/12/2026 - freed, but not always: what must not get a Free line by itself. bAsks = its line asks
		; Is...() first, so it does nothing when it has been freed already; FreeMemory() and such would free it twice (a crash)
		bAsks	= Bool(FindString(gstZCGcFix()\sCode, "If Is") = 1)
		sWhyNot	= ""

		If gstZCCleanMade()\bPartly

			If gstZCCleanMade()\bInLoop
				sWhyNot = sZC_Tr("made in a loop and not always freed - free it yourself before the loop goes round again")
			ElseIf gstZCCleanMade()\bNarrow And bAsks = #False
				sWhyNot = sZC_TrF("sometimes freed already, so another %1 here could crash - move its Free line to where it is always reached", gstZCCleanMade()\sFree + "()")
			EndIf

		EndIf

		If gstZCCleanMade()\iProc > 0 And SelectElement(gstZCGcProc(), gstZCCleanMade()\iProc - 1)
			sBase	= sZC_Gc_Key(gstZCCleanMade()\sWhat)
			sFirst	= sZC_Rules_FirstWord(sZC_Rules_Code(GetLine(gstZCCleanMade()\iLine)))

			If Left(sBase, 1) = "#"
				; a constant: lives on after the procedure - freed at the end of the program

			ElseIf FindString(gstZCGcProc()\sParams, "|" + sBase + "|")
				gstZCGcFix()\iAt	= -1
				gstZCGcFix()\bTick	= #False
				gstZCGcFix()\sWhere	= "not written"
				gstZCGcFix()\sNote	= sZC_TrF("a parameter of %1() - whoever made it frees it", gstZCGcProc()\sName)	; [ZC-Lang5] in the IDE's language

			ElseIf sFirst = "static" Or FindString(gstZCGcProc()\sStatic, "|" + sBase + "|")
				gstZCGcFix()\iAt	= -1
				gstZCGcFix()\bTick	= #False
				gstZCGcFix()\sWhere	= "not written"
				gstZCGcFix()\sNote	= sZC_Tr("Static - it lives as long as the program")	; [ZC-Lang5] in the IDE's language

			ElseIf sFirst = "global" Or sFirst = "shared" Or sFirst = "threaded" Or FindString(gstZCGcProc()\sShared, "|" + sBase + "|") Or (FindString(sGlobals\s, "|" + sBase + "|") And FindString(gstZCGcProc()\sLocal, "|" + sBase + "|") = 0)
				; a global made in a procedure - freed at the end of the program

			ElseIf FindString(gstZCGcProc()\sReturned, "|" + sBase + "|")
				gstZCGcFix()\iAt	= -1
				gstZCGcFix()\bTick	= #False
				gstZCGcFix()\sWhere	= "not written"
				gstZCGcFix()\sNote	= sZC_TrF("%1() returns it - free it where it is used", gstZCGcProc()\sName)	; [ZC-Lang5] in the IDE's language

			ElseIf gstZCGcProc()\iEnd >= 0		; a local: freed before the procedure ends
				; [ZC-GcSafeFree] changed 07/12/2026 - was always before EndProcedure: after a last ProcedureReturn that
				; line never ran. Now: not written if it is handed on (still in use after the procedure); else before
				; every ProcedureReturn on a line of its own after the line that made it, and before EndProcedure
				; only when the code can get there
				iHanded = iZC_Gc_HandedOn(gstZCCleanMade()\iLine + 1, gstZCGcProc()\iEnd - 1, sBase, gstZCGcProc()\sLocal, sGlobals\s + Mid(gstZCGcProc()\sStatic, 2) + Mid(gstZCGcProc()\sShared, 2))

				If iHanded >= 0
					gstZCGcFix()\iAt	= -1
					gstZCGcFix()\bTick	= #False
					gstZCGcFix()\sWhere	= "not written"
					gstZCGcFix()\sNote	= sZC_TrF("handed on at line %1 - still in use after %2() ends: free it where its use ends", Str(iHanded + 1), gstZCGcProc()\sName)
				Else
					ClearList(iPlace())
					sInline = ""

					; [ZC-GcPartly] added - freed, but not always: only where it is missed
					If gstZCCleanMade()\bPartly

						For iIndex = 2 To CountString(gstZCCleanMade()\sReturns, "|")
							iLine = Val(StringField(gstZCCleanMade()\sReturns, iIndex, "|"))

							If FindString(gstZCGcProc()\sRetLines, "|" + Str(iLine) + "|")
								AddElement(iPlace())
								iPlace() = iLine
							Else
								sInline + ", " + Str(iLine + 1)
							EndIf

						Next

					Else

					; the ProcedureReturn lines after the line that made it
					For iIndex = 2 To CountString(gstZCGcProc()\sRetLines, "|")
						iLine = Val(StringField(gstZCGcProc()\sRetLines, iIndex, "|"))

						If iLine > gstZCCleanMade()\iLine
							AddElement(iPlace())
							iPlace() = iLine
						EndIf

					Next

					For iIndex = 2 To CountString(gstZCGcProc()\sRetInline, "|")
						iLine = Val(StringField(gstZCGcProc()\sRetInline, iIndex, "|"))

						If iLine > gstZCCleanMade()\iLine
							sInline + ", " + Str(iLine + 1)
						EndIf

					Next

					EndIf	; [ZC-GcPartly]

					; EndProcedure, unless the line before it is a ProcedureReturn (then it can never be reached)
					; [ZC-GcPartly] + freed on the way there (bNarrow: not always): no line
					If (gstZCCleanMade()\bPartly = #False Or gstZCCleanMade()\bNarrow) And FindString(gstZCGcProc()\sRetLines, "|" + Str(gstZCGcProc()\iLastCode) + "|") = 0
						AddElement(iPlace())
						iPlace() = gstZCGcProc()\iEnd
					EndIf

					If sInline <> ""
						sInline = sZC_TrF("not freed where line %1 returns (ProcedureReturn after other code on the line) - free it there yourself", Mid(sInline, 3))
					EndIf

					If sWhyNot <> ""	; [ZC-GcPartly]
						ClearList(iPlace())
					EndIf

					If ListSize(iPlace()) = 0		; nowhere it can go (e.g. it returns only on lines with other code)
						gstZCGcFix()\iAt	= -1
						gstZCGcFix()\bTick	= #False
						gstZCGcFix()\sWhere	= "not written"
						gstZCGcFix()\sNote	= sInline
					Else
						CopyStructure(@gstZCGcFix(), @stFix, stZCGcFix)

						ForEach iPlace()

							If ListIndex(iPlace()) > 0
								AddElement(gstZCGcFix())
								CopyStructure(@stFix, @gstZCGcFix(), stZCGcFix)
							EndIf

							gstZCGcFix()\iAt	= iPlace()
							gstZCGcFix()\iGroup	= gstZCCleanMade()\iProc
							gstZCGcFix()\sNote	= sInline

							If iPlace() = gstZCGcProc()\iEnd
								gstZCGcFix()\sIndent	= gstZCGcProc()\sIndent + #TAB$
								gstZCGcFix()\sWhere		= sZC_TrF("before EndProcedure of %1() (line %2)", gstZCGcProc()\sName, Str(iPlace() + 1))	; [ZC-Lang5] in the IDE's language
							Else
								gstZCGcFix()\sIndent	= sZC_Gc_Indent(GetLine(iPlace()))
								gstZCGcFix()\sWhere		= sZC_TrF("before ProcedureReturn of %1() (line %2)", gstZCGcProc()\sName, Str(iPlace() + 1))
							EndIf

							ZC_Gc_Seen(bSeen(), sKey)		; freed once per place
						Next

						bSeenDone = #True

						ClearStructure(@stFix, stZCGcFix)
					EndIf

				EndIf

			EndIf

		EndIf

		; [ZC-GcPartly] added - freed, but not always, and no line that is sure to be safe: shown, not written
		If gstZCCleanMade()\bPartly And bSeenDone = #False

			If sWhyNot = "" And gstZCGcFix()\sNote = ""
				sWhyNot = sZC_Tr("freed, but not always - free it yourself on the ways out that miss it")
			EndIf

		EndIf

		If sWhyNot <> "" And bSeenDone = #False
			gstZCGcFix()\iAt	= -1
			gstZCGcFix()\bTick	= #False
			gstZCGcFix()\sWhere	= "not written"
			gstZCGcFix()\sNote	= sWhyNot
		EndIf

		; made twice for the same place (e.g. CreateImage and LoadImage on #imgTemp): freed once there
		; (the same local name in two procedures is freed in each)
		; [ZC-GcSafeFree] in ZC_Gc_Seen() now (the places above did their own)
		If bSeenDone = #False
			ZC_Gc_Seen(bSeen(), sKey)
		EndIf

	Next

	FreeList(iPlace())		; [ZC-GcSafeFree]

	SortStructuredList(gstZCGcFix(), #PB_Sort_Ascending, OffsetOf(stZCGcFix\iMade), #PB_Integer)
	FreeMap(bSeen())
	ProcedureReturn ListSize(gstZCGcFix())
EndProcedure

; ---------------------------------------------------------------------------------------------
; the lines written

; the ticked lines that go before line iAt, as they will be written (each ends with sEol)
Procedure.s sZC_Gc_Block(iAt.i, sEol.s)
	Protected sOut.s, sIndent.s, iGroup.i = -1

	; freed in the reverse order they were made
	If LastElement(gstZCGcFix())

		Repeat

			If gstZCGcFix()\bTick And gstZCGcFix()\iAt = iAt

				If iGroup < 0
					iGroup	= gstZCGcFix()\iGroup
					sIndent	= gstZCGcFix()\sIndent
				EndIf

				sOut + gstZCGcFix()\sIndent + gstZCGcFix()\sCode + sEol
			EndIf

		Until PreviousElement(gstZCGcFix()) = 0

	EndIf

	If sOut = ""
		ProcedureReturn ""
	EndIf

	If iGroup > 0		; in a procedure
		ProcedureReturn sIndent + "; " + #ZC_Gc_Mark$ + " free what this procedure made (Garbage Cleaner)" + sEol + sOut
	ElseIf iAt >= giZCGcLines	; the end of the file: a blank line before it
		ProcedureReturn sEol + sIndent + "; " + #ZC_Gc_Mark$ + " free what this program made (Garbage Cleaner)" + sEol + sOut
	EndIf

	ProcedureReturn sIndent + "; " + #ZC_Gc_Mark$ + " free what this program made (Garbage Cleaner)" + sEol + sOut + sEol
EndProcedure

; the places lines go (ticked ones only), smallest line first
Procedure ZC_Gc_Places(List iAt.i())
	Protected NewMap bAt.b()

	ClearList(iAt())

	ForEach gstZCGcFix()

		If gstZCGcFix()\bTick And gstZCGcFix()\iAt >= 0 And FindMapElement(bAt(), Str(gstZCGcFix()\iAt)) = 0
			bAt(Str(gstZCGcFix()\iAt)) = #True
			AddElement(iAt())
			iAt() = gstZCGcFix()\iAt
		EndIf

	Next

	SortList(iAt(), #PB_Sort_Ascending)
	FreeMap(bAt())
EndProcedure

; one line of the editor for the preview: its number, tabs as 4 spaces
Procedure.s sZC_Gc_ShowLine(iLine.i)
	ProcedureReturn RSet(Str(iLine + 1), 6) + "    " + ReplaceString(RTrim(RTrim(GetLine(iLine), #LF$), #CR$), #TAB$, "    ")
EndProcedure

; the preview: each place, the lines around it, and the lines written there (+)
Procedure ZC_Gc_Preview()
	Protected NewList iAt.i()
	Protected sOut.s, sBlock.s, iLine.i, iIndex.i, iNot.i, sWhere.s

	ZC_Gc_Places(iAt())

	ForEach iAt()
		sWhere = ""

		ForEach gstZCGcFix()

			If gstZCGcFix()\bTick And gstZCGcFix()\iAt = iAt()
				sWhere = gstZCGcFix()\sWhere
				Break
			EndIf

		Next

		sOut + "-----  " + sWhere + "  -----" + #LF$

		For iLine = iAt() - 2 To iAt() - 1

			If iLine >= 0 And iLine < giZCGcLines
				sOut + sZC_Gc_ShowLine(iLine) + #LF$
			EndIf

		Next

		sBlock = sZC_Gc_Block(iAt(), #LF$)

		For iIndex = 1 To CountString(sBlock, #LF$)
			sOut + "     +    " + ReplaceString(StringField(sBlock, iIndex, #LF$), #TAB$, "    ") + #LF$
		Next

		If iAt() < giZCGcLines
			sOut + sZC_Gc_ShowLine(iAt()) + #LF$
		Else
			sOut + "          (end of the file)" + #LF$
		EndIf

		sOut + #LF$
	Next

	ForEach gstZCGcFix()

		If gstZCGcFix()\iAt < 0

			If iNot = 0
				sOut + "-----  not written  -----" + #LF$
			EndIf

			sOut + "  line " + Str(gstZCGcFix()\iMade + 1) + ": " + gstZCGcFix()\sWhat + " (" + gstZCGcFix()\sMade + ") - " + gstZCGcFix()\sNote + #LF$
			iNot + 1
		EndIf

	Next

	If sOut = ""
		sOut = sZC_Tr("Nothing ticked - nothing will be written.")	; [ZC-Lang5] in the IDE's language
	EndIf

	SetGadgetText(giZCGcPreview, sOut)
	giZCGcPlaces = ListSize(iAt())
	ZC_Gc_CheckSoon()		; the file with these lines: syntax checked before it can be written
	FreeList(iAt())
EndProcedure

; the list from gstZCGcFix()
Procedure ZC_Gc_Fill()
	Protected iRow.i, iCount.i, sInfo.s

	ClearGadgetItems(giZCGcList)

	ForEach gstZCGcFix()
		AddGadgetItem(giZCGcList, -1, Str(gstZCGcFix()\iMade + 1) + #LF$ + gstZCGcFix()\sMade + #LF$ + gstZCGcFix()\sWhat + #LF$ + gstZCGcFix()\sFree + #LF$ + gstZCGcFix()\sWhere + #LF$ + gstZCGcFix()\sNote)

		If gstZCGcFix()\bTick
			SetGadgetItemState(giZCGcList, iRow, #PB_ListIcon_Checked)
		EndIf

		If gstZCGcFix()\iAt >= 0
			iCount + 1
		EndIf

		iRow + 1
	Next

	sInfo = sZC_TrF("%1 thing(s) made in %2 are never freed (%3 can be freed here).", Str(ListSize(gstZCGcFix())), gsZCGcFile, Str(iCount)) + " "				+
		sZC_Tr("Tick what to free and look at the preview - nothing is written until you press 'Write into the source', and Ctrl+Z in the editor takes it all out again.") + " "			+
		gsZCGcWarn
	SetGadgetText(giZCGcInfo, sInfo)	; [ZC-Lang5] the sInfo lines above: in the IDE's language
	SetWindowTitle(giZCGcWin, sZC_Tr("Garbage Cleaner") + "  v" + #ZC_Ver_Cleanup$ + #ZC_BuildKind$ + "  -  " + gsZCGcFile)	; [ZC-Lang5] in the IDE's language
	ZC_CleanPage_Changed(#True)	; [ZC-ModernCleaner]
	ZC_Gc_Preview()
EndProcedure

; ---------------------------------------------------------------------------------------------
; the syntax check: the whole file as it would be after writing, in a copy in %TEMP%, checked by the compiler
; (/CHECK) in its own thread - written only when it passes. Your file is checked once too, so an error that was
; there already is not blamed on the Cleaner's lines.

; the line end the editor uses
Procedure.s sZC_Gc_Eol()
	Select SendEditorMessage(#SCI_GETEOLMODE)
		Case #SC_EOL_CRLF	: ProcedureReturn #CRLF$
		Case #SC_EOL_CR		: ProcedureReturn #CR$
	EndSelect

	ProcedureReturn #LF$
EndProcedure

; Write into the source: on only when there is something to write and the check let it through
; [ZC-ModernCleaner] (was in ZC_Gc_Buttons)
Procedure.b bZC_Gc_CanWrite()
	ProcedureReturn Bool(giZCGcPlaces > 0 And (giZCGcChk = #ZC_Gc_ChkOk Or giZCGcChk = #ZC_Gc_ChkOldBad Or giZCGcChk = #ZC_Gc_ChkNone))
EndProcedure

Procedure ZC_Gc_Buttons()
	DisableGadget(giZCGcApply, Bool(bZC_Gc_CanWrite() = #False))
	ZC_CleanPage_Changed(#False)	; [ZC-ModernCleaner]
EndProcedure

; runs the compiler on one copy (in the check's thread)
Procedure ZC_Gc_Run(sCompiler.s, sFile.s, sDir.s, sThread.s, *Run.stZCGcRun)
	Protected iProg.i, sArgs.s

	CompilerIf #CompileWindows
		sArgs = #DQUOTE$ + sFile + #DQUOTE$ + " /CHECK"

		If sThread <> ""
			sArgs + " /THREAD"
		EndIf

	CompilerElse
		sArgs = #DQUOTE$ + sFile + #DQUOTE$ + " --check"

		If sThread <> ""
			sArgs + " --thread"
		EndIf

	CompilerEndIf

	iProg = RunProgram(sCompiler, sArgs, sDir, #PB_Program_Open | #PB_Program_Read | #PB_Program_Hide)

	If iProg = 0
		*Run\iExit = -1			; the compiler couldn't be started
		ProcedureReturn
	EndIf

	While ProgramRunning(iProg)

		If AvailableProgramOutput(iProg)
			*Run\sOut + ReadProgramString(iProg) + #LF$
		Else
			Delay(10)
		EndIf

	Wend

	While AvailableProgramOutput(iProg)
		*Run\sOut + ReadProgramString(iProg) + #LF$
	Wend

	*Run\iExit = ProgramExitCode(iProg)
	CloseProgram(iProg)			; cleanup
EndProcedure

; the check's thread: the new copy, and the file as it is (when not known yet)
Procedure ZC_Gc_Thread(*Job.stZCGcJob)
	ZC_Gc_Run(*Job\sCompiler, *Job\sNew, *Job\sDir, *Job\sThread, @*Job\rNew)

	If *Job\sOld <> ""
		ZC_Gc_Run(*Job\sCompiler, *Job\sOld, *Job\sDir, *Job\sThread, @*Job\rOld)
	EndIf

	PostEvent(#ZC_Event_GcCheckDone, #WINDOW_Main, 0, 0, *Job)		; the main thread reads it (and frees the job)
EndProcedure

; a copy of the editor's text (*pText, iLen bytes of UTF-8), with the ticked lines in when bBlocks;
; *sMap gets where they went ("at:lines|"), so an error line can be traced back
Procedure.b bZC_Gc_WriteCopy(sFile.s, *pText, iLen.i, bBlocks.b, sDir.s, *sMap.String)
	Protected NewList iAt.i()
	Protected iFile.i, iFrom.i, iPos.i, sBlock.s, sEol.s

	iFile = CreateFile(#PB_Any, sFile)

	If iFile = 0
		FreeList(iAt())
		ProcedureReturn #False
	EndIf

	WriteStringFormat(iFile, #PB_UTF8)

	If *ActiveSource\FileName$ <> ""	; IncludePath at the start of line 1: relative includes work, line numbers stay the same
		WriteString(iFile, "IncludePath " + #DQUOTE$ + sDir + #DQUOTE$ + " : ", #PB_UTF8)
	EndIf

	If bBlocks
		sEol = sZC_Gc_Eol()
		ZC_Gc_Places(iAt())

		ForEach iAt()
			sBlock = sZC_Gc_Block(iAt(), sEol)

			If sBlock = ""
				Continue
			EndIf

			If iAt() >= giZCGcLines
				iPos = iLen

				If iLen > 0 And PeekA(*pText + iLen - 1) <> 10 And PeekA(*pText + iLen - 1) <> 13
					sBlock = sEol + sBlock		; as Write does: the last line has no line end yet
				EndIf

			Else
				iPos = SendEditorMessage(#SCI_POSITIONFROMLINE, iAt())
			EndIf

			If iPos > iFrom
				WriteData(iFile, *pText + iFrom, iPos - iFrom)
			EndIf

			WriteString(iFile, sBlock, #PB_UTF8)
			*sMap\s + Str(iAt()) + ":" + Str(CountString(sBlock, sEol)) + "|"
			iFrom = iPos
		Next

	EndIf

	If iLen > iFrom
		WriteData(iFile, *pText + iFrom, iLen - iFrom)
	EndIf

	CloseFile(iFile)		; cleanup
	FreeList(iAt())
	ProcedureReturn #True
EndProcedure

; the ticks changed: check again once they stop changing
Procedure ZC_Gc_CheckSoon()
	giZCGcGen + 1			; a check still running is now out of date

	If giZCGcPlaces = 0
		giZCGcChk = #ZC_Gc_ChkNone
		SetGadgetText(giZCGcCheck, "")
		RemoveWindowTimer(giZCGcWin, #ZC_Gc_Timer)
	Else
		giZCGcChk = #ZC_Gc_ChkWait
		SetGadgetText(giZCGcCheck, sZC_Tr("Syntax check: waiting..."))	; [ZC-Lang5] in the IDE's language
		RemoveWindowTimer(giZCGcWin, #ZC_Gc_Timer)
		AddWindowTimer(giZCGcWin, #ZC_Gc_Timer, #ZC_Gc_Delay)
	EndIf

	ZC_Gc_Buttons()
EndProcedure

; the timer fired: write the copies and start the thread
Procedure ZC_Gc_CheckStart()
	Protected *Job.stZCGcJob, *pText, iLen.i, sDir.s, sCompiler.s, sTemp.s

	RemoveWindowTimer(giZCGcWin, #ZC_Gc_Timer)

	If giZCGcPlaces = 0
		ProcedureReturn
	EndIf

	sCompiler = *CurrentCompiler\Executable$

	If FileSize(sCompiler) <= 0 Or *ActiveSource = 0 Or *ActiveSource = *ProjectInfo Or *ActiveSource\EditorGadget <> giZCGcGadget Or SendEditorMessage(#SCI_GETLENGTH) <> giZCGcLength
		giZCGcChk = #ZC_Gc_ChkNone
		SetGadgetText(giZCGcCheck, sZC_Tr("Syntax check: not possible now (no compiler, or another file in the editor) - skipped"))	; [ZC-Lang5] in the IDE's language
		ZC_Gc_Buttons()
		ProcedureReturn
	EndIf

	If gbZCGcBound = #False
		BindEvent(#ZC_Event_GcCheckDone, @ZC_Gc_CheckDone(), #WINDOW_Main)
		gbZCGcBound = #True
	EndIf

	*Job	= AllocateStructure(stZCGcJob)
	iLen	= SendEditorMessage(#SCI_GETLENGTH)
	*pText	= AllocateMemory(iLen + 1)

	If *Job = 0 Or *pText = 0

		If *Job : FreeStructure(*Job) : EndIf
		If *pText : FreeMemory(*pText) : EndIf

		ProcedureReturn
	EndIf

	SendEditorMessage(#SCI_GETTEXT, iLen + 1, *pText)
	sDir = GetPathPart(*ActiveSource\FileName$)

	If sDir = ""
		sDir = GetTemporaryDirectory()
	EndIf

	sTemp			= GetTemporaryDirectory() + "ZC_Cleanup_" + Str(giZCGcGen)
	*Job\iGen		= giZCGcGen
	*Job\sCompiler	= sCompiler
	*Job\sDir		= sDir
	*Job\sNew		= sTemp + "_new.pb"

	If *ActiveSource\EnableThread
		*Job\sThread = "1"
	EndIf

	If bZC_Gc_WriteCopy(*Job\sNew, *pText, iLen, #True, sDir, @*Job\sMap) = #False
		*Job\sNew = ""
	EndIf

	If giZCGcOldExit = -2		; the file as it is: checked once per reading
		*Job\sOld = sTemp + "_old.pb"

		If bZC_Gc_WriteCopy(*Job\sOld, *pText, iLen, #False, sDir, @*Job\sMap) = #False
			*Job\sOld = ""
		EndIf

	EndIf

	FreeMemory(*pText)		; cleanup

	If *Job\sNew = "" Or CreateThread(@ZC_Gc_Thread(), *Job) = 0

		If *Job\sNew <> "" : DeleteFile(*Job\sNew) : EndIf
		If *Job\sOld <> "" : DeleteFile(*Job\sOld) : EndIf

		FreeStructure(*Job)
		giZCGcChk = #ZC_Gc_ChkNone
		SetGadgetText(giZCGcCheck, sZC_Tr("Syntax check: could not be started - skipped"))	; [ZC-Lang5] in the IDE's language
		ZC_Gc_Buttons()
		ProcedureReturn
	EndIf

	giZCGcChk = #ZC_Gc_ChkWait
	SetGadgetText(giZCGcCheck, sZC_Tr("Syntax check: checking..."))	; [ZC-Lang5] in the IDE's language
	ZC_Gc_Buttons()
EndProcedure

Procedure ZC_Gc_OnTimer()
	If EventTimer() = #ZC_Gc_Timer
		ZC_Gc_CheckStart()
	EndIf
EndProcedure

; the compiler's message and its line (1 based, in the copy; -1 = in an included file / none)
Procedure.s sZC_Gc_Error(sOut.s, sFile.s, *iLine.Integer)
	Protected iRe.i, sMsg.s

	*iLine\i = -1
	iRe = CreateRegularExpression(#PB_Any, "Line (\d+)\s*-\s*(.+)")

	If iRe = 0
		ProcedureReturn Trim(StringField(sOut, 1, #LF$))
	EndIf

	If ExamineRegularExpression(iRe, sOut) And NextRegularExpressionMatch(iRe)
		*iLine\i	= Val(RegularExpressionGroup(iRe, 1))
		sMsg		= Trim(RegularExpressionGroup(iRe, 2))
		sFile		= GetFilePart(sFile)

		If LCase(Left(sMsg, Len(sFile) + 1)) = LCase(sFile + ":")		; "ZC_Cleanup_3_new.pb: ..." = this file
			sMsg = Trim(Mid(sMsg, Len(sFile) + 2))
		ElseIf FindString(Left(sMsg, FindString(sMsg + ":", ":")), ".pb")	; "Other.pbi: ..." = an included file
			sMsg		= sZC_Tr("in an included file") + " - " + sMsg	; [ZC-Lang5] in the IDE's language
			*iLine\i	= -1
		EndIf

	Else
		sMsg = Trim(StringField(Trim(sOut), 1, #LF$))
	EndIf

	FreeRegularExpression(iRe)		; cleanup
	ProcedureReturn sMsg
EndProcedure

; where line iLine (1 based) of the new copy is: one of yours, or one of the Cleaner's
Procedure.s sZC_Gc_MapLine(iLine.i, sMap.s)
	Protected iIndex.i, sPart.s, iAt.i, iCount.i, iShift.i

	iLine - 1		; 0 based from here

	For iIndex = 1 To CountString(sMap, "|")
		sPart	= StringField(sMap, iIndex, "|")
		iAt		= Val(StringField(sPart, 1, ":"))
		iCount	= Val(StringField(sPart, 2, ":"))

		If iLine < iAt + iShift
			Break
		ElseIf iLine < iAt + iShift + iCount

			If iAt >= giZCGcLines
				ProcedureReturn "in the Cleaner's lines at the end of the file"
			EndIf

			ProcedureReturn "in the Cleaner's lines before your line " + Str(iAt + 1)
		EndIf

		iShift + iCount
	Next

	ProcedureReturn "at your line " + Str(iLine - iShift + 1)
EndProcedure

; #ZC_Event_GcCheckDone: the result (an old one, for ticks since changed or a closed window, is only cleaned up)
Procedure ZC_Gc_CheckDone()
	Protected *Job.stZCGcJob = EventData(), sMsg.s, iLine.Integer

	If *Job = 0
		ProcedureReturn
	EndIf

	If *Job\iGen = giZCGcGen And giZCGcDlg And IsWindow(giZCGcWin)

		If *Job\sOld <> "" And *Job\rOld\iExit >= 0		; the file as it is
			giZCGcOldExit = *Job\rOld\iExit

			If giZCGcOldExit <> 0
				gsZCGcOldMsg = sZC_Gc_Error(*Job\rOld\sOut, *Job\sOld, @iLine)

				If iLine\i > 0
					gsZCGcOldMsg = "line " + Str(iLine\i) + ": " + gsZCGcOldMsg
				EndIf

			EndIf

		EndIf

		If *Job\rNew\iExit = 0
			giZCGcChk = #ZC_Gc_ChkOk
			SetGadgetText(giZCGcCheck, sZC_Tr("Syntax check: OK - the file compiles with these lines"))	; [ZC-Lang5] in the IDE's language
		ElseIf *Job\rNew\iExit < 0
			giZCGcChk = #ZC_Gc_ChkNone
			SetGadgetText(giZCGcCheck, sZC_Tr("Syntax check: the compiler could not be started - skipped"))	; [ZC-Lang5] in the IDE's language
		ElseIf giZCGcOldExit > 0
			giZCGcChk = #ZC_Gc_ChkOldBad
			SetGadgetText(giZCGcCheck, sZC_TrF("Syntax check: your file already has an error (%1) - the Cleaner's lines could not be checked", gsZCGcOldMsg))	; [ZC-Lang5] in the IDE's language
		Else
			giZCGcChk	= #ZC_Gc_ChkBroken
			sMsg		= sZC_Gc_Error(*Job\rNew\sOut, *Job\sNew, @iLine)

			If iLine\i > 0
				sMsg = sZC_Gc_MapLine(iLine\i, *Job\sMap\s) + ": " + sMsg	; [ZC-GcMapFix] \sMap\s
			EndIf

			SetGadgetText(giZCGcCheck, sZC_Tr("Syntax check FAILED - not written:") + " " + sMsg)	; [ZC-Lang5] in the IDE's language
		EndIf

		ZC_Gc_Buttons()
	EndIf

	If *Job\sNew <> "" : DeleteFile(*Job\sNew) : EndIf		; cleanup
	If *Job\sOld <> "" : DeleteFile(*Job\sOld) : EndIf

	FreeStructure(*Job)
EndProcedure

; ---------------------------------------------------------------------------------------------
; events

; the ticks as they are in the list now (one that can't be written can't be ticked); the preview if they changed
Procedure ZC_Gc_ReadTicks()
	Protected iRow.i, bTick.b, bChanged.b

	ForEach gstZCGcFix()
		bTick = Bool(GetGadgetItemState(giZCGcList, iRow) & #PB_ListIcon_Checked)

		If bTick And gstZCGcFix()\iAt < 0
			SetGadgetItemState(giZCGcList, iRow, 0)
			bTick = #False
		EndIf

		If bTick <> gstZCGcFix()\bTick
			gstZCGcFix()\bTick	= bTick
			bChanged			= #True
		EndIf

		iRow + 1
	Next

	If bChanged
		ZC_Gc_Preview()
	EndIf

EndProcedure

; [ZC-ModernCleaner] to the line that made it (was in ZC_Gc_OnList)
Procedure ZC_Gc_Go(iRow.i)
	If iRow >= 0 And SelectElement(gstZCGcFix(), iRow) And *ActiveSource And *ActiveSource <> *ProjectInfo And *ActiveSource\EditorGadget = giZCGcGadget
		SetActiveWindow(#WINDOW_Main)
		ChangeActiveLine(gstZCGcFix()\iMade + 1, -4)
		SetActiveGadget(*ActiveSource\EditorGadget)

		CompilerIf #ZC_Minimap		; [ZC-Features]
			ZC_MinimapArrowAt(*ActiveSource\EditorGadget, gstZCGcFix()\iMade)
		CompilerEndIf

	EndIf

EndProcedure

Procedure ZC_Gc_OnList()
	Protected iRow.i

	If EventType() = #PB_EventType_LeftDoubleClick		; go to the line that made it
		iRow = GetGadgetState(giZCGcList)

		ZC_Gc_Go(iRow)	; [ZC-ModernCleaner]
		ProcedureReturn
	EndIf

	ZC_Gc_ReadTicks()
EndProcedure

Procedure ZC_Gc_TickAll(bTick.b)
	Protected iRow.i

	ForEach gstZCGcFix()

		If bTick And gstZCGcFix()\iAt >= 0
			SetGadgetItemState(giZCGcList, iRow, #PB_ListIcon_Checked)
		Else
			SetGadgetItemState(giZCGcList, iRow, 0)
		EndIf

		iRow + 1
	Next

	ZC_Gc_ReadTicks()
EndProcedure

Procedure ZC_Gc_OnAll()
	ZC_Gc_TickAll(#True)
EndProcedure

Procedure ZC_Gc_OnNone()
	ZC_Gc_TickAll(#False)
EndProcedure

; the active file read again (it may have been edited)
Procedure ZC_Gc_OnRefresh()
	If *ActiveSource = 0 Or *ActiveSource = *ProjectInfo Or *ActiveSource\IsCode = 0
		ProcedureReturn
	EndIf

	iZC_Gc_Build()
	ZC_Gc_Fill()
EndProcedure

; writes the ticked lines into the source - one undo step
Procedure ZC_Gc_OnApply()
	Protected NewList iAt.i()
	Protected sEol.s, sBlock.s, iPos.i, *pUtf8, iWritten.i, iPlaces.i

	ZC_Gc_ReadTicks()

	If giZCGcChk = #ZC_Gc_ChkWait Or giZCGcChk = #ZC_Gc_ChkBroken		; not before the syntax check let it through
		FreeList(iAt())
		ProcedureReturn
	EndIf

	If *ActiveSource = 0 Or *ActiveSource = *ProjectInfo Or *ActiveSource\EditorGadget <> giZCGcGadget Or SendEditorMessage(#SCI_GETLENGTH) <> giZCGcLength
		gsZCGcWarn = sZC_TrF("The file in the editor is not the one read (or it was changed since) - go back to %1 and press Refresh.", gsZCGcFile)	; [ZC-Lang5] in the IDE's language
		SetGadgetText(giZCGcInfo, gsZCGcWarn)
		ZC_CleanPage_Changed(#False)	; [ZC-ModernCleaner]
		FreeList(iAt())
		ProcedureReturn
	EndIf

	sEol = sZC_Gc_Eol()

	ZC_Gc_Places(iAt())
	SendEditorMessage(#SCI_BEGINUNDOACTION)

	; from the bottom up, so the line numbers above stay right
	If LastElement(iAt())

		Repeat
			sBlock = sZC_Gc_Block(iAt(), sEol)

			If sBlock <> ""

				If iAt() >= SendEditorMessage(#SCI_GETLINECOUNT)
					iPos = SendEditorMessage(#SCI_GETLENGTH)

					If iPos > 0 And SendEditorMessage(#SCI_GETCHARAT, iPos - 1) <> 10 And SendEditorMessage(#SCI_GETCHARAT, iPos - 1) <> 13
						sBlock = sEol + sBlock		; the last line has no line end yet
					EndIf

				Else
					iPos = SendEditorMessage(#SCI_POSITIONFROMLINE, iAt())
				EndIf

				*pUtf8 = UTF8(sBlock)

				If *pUtf8
					SendEditorMessage(#SCI_INSERTTEXT, iPos, *pUtf8)
					FreeMemory(*pUtf8)			; cleanup
					iWritten + CountString(sBlock, sEol)
					iPlaces + 1
				EndIf

			EndIf

		Until PreviousElement(iAt()) = 0

	EndIf

	SendEditorMessage(#SCI_ENDUNDOACTION)
	FreeList(iAt())
	ZC_Cleanup_Close()

	If iPlaces

		If iZCRules		; the Linter's notes again, without the ones just put right
			gbZCCleanGather = #True		; (no "Saved" in the status bar)
			ZC_Rules_Check()
			gbZCCleanGather = #False
		EndIf

		ChangeStatus(sZC_Tr("Garbage Cleaner") + " v" + #ZC_Ver_Cleanup$ + ": " + sZC_TrF("%1 line(s) written in %2 place(s) - Ctrl+Z takes them out again", Str(iWritten), Str(iPlaces)), 6000)	; [ZC-Lang5] in the IDE's language
	EndIf

	If *ActiveSource And *ActiveSource\EditorGadget
		SetActiveGadget(*ActiveSource\EditorGadget)
	EndIf

EndProcedure

Procedure ZC_Gc_OnCancel()
	ZC_Cleanup_Close()
EndProcedure

Procedure ZC_Gc_OnClose()
	ZC_Cleanup_Close()
EndProcedure

; ---------------------------------------------------------------------------------------------
; open / close

; closes the window and frees everything
Procedure ZC_Cleanup_Close()
	If giZCGcDlg
		ZC_CleanPage_Close()	; [ZC-ModernCleaner]

		If IsWindow(giZCGcWin)
			RemoveWindowTimer(giZCGcWin, #ZC_Gc_Timer)
			UnbindEvent(#PB_Event_Timer,		@ZC_Gc_OnTimer(),	giZCGcWin)
			UnbindEvent(#PB_Event_CloseWindow,	@ZC_Gc_OnClose(),	giZCGcWin)
			UnbindGadgetEvent(giZCGcList,		@ZC_Gc_OnList())
			UnbindGadgetEvent(giZCGcAll,		@ZC_Gc_OnAll())
			UnbindGadgetEvent(giZCGcNone,		@ZC_Gc_OnNone())
			UnbindGadgetEvent(giZCGcRefresh,	@ZC_Gc_OnRefresh())
			UnbindGadgetEvent(giZCGcApply,		@ZC_Gc_OnApply())
			UnbindGadgetEvent(giZCGcCancel,		@ZC_Gc_OnCancel())
		EndIf

		FreeDialog(giZCGcDlg)
		giZCGcDlg = 0
	EndIf

	If giZCGcXml
		FreeXML(giZCGcXml)
		giZCGcXml = 0
	EndIf

	giZCGcWin		= 0
	giZCGcGadget	= -1
	giZCGcGen		+ 1		; a check still running is thrown away when it ends (its copies are deleted)
	giZCGcPlaces	= 0
	ClearList(gstZCGcFix())
	ClearList(gstZCGcProc())
	ClearList(gstZCCleanMade())
EndProcedure

; Tools > Garbage Cleaner
; [ZC-GcCentre] added 10/12/2026 - its window in the middle of the editor (never above or left of the main window)
Procedure ZC_Gc_Centre()

	CompilerIf #CompileWindows
		Protected stEdit.RECT, stWin.RECT, stMain.RECT, iX.i, iY.i

		If *ActiveSource = 0 Or IsGadget(*ActiveSource\EditorGadget) = 0
			ProcedureReturn
		EndIf

		If GetWindowRect_(GadgetID(*ActiveSource\EditorGadget), @stEdit) And GetWindowRect_(WindowID(giZCGcWin), @stWin) And GetWindowRect_(WindowID(#WINDOW_Main), @stMain)
			iX = stEdit\left + ((stEdit\right - stEdit\left) - (stWin\right - stWin\left)) / 2
			iY = stEdit\top + ((stEdit\bottom - stEdit\top) - (stWin\bottom - stWin\top)) / 2

			If iX < stMain\left : iX = stMain\left : EndIf
			If iY < stMain\top  : iY = stMain\top  : EndIf

			SetWindowPos_(WindowID(giZCGcWin), 0, iX, iY, 0, 0, #SWP_NOSIZE | #SWP_NOZORDER | #SWP_NOACTIVATE)
		EndIf

	CompilerEndIf

EndProcedure

Procedure ZC_CleanupOpen()
	Protected iCount.i

	If *ActiveSource = 0 Or *ActiveSource = *ProjectInfo Or *ActiveSource\IsCode = 0
		ProcedureReturn
	EndIf

	If giZCGcDlg And IsWindow(giZCGcWin)		; already open: read the active file again
		ZC_Gc_OnRefresh()
		SetActiveWindow(giZCGcWin)
		ProcedureReturn
	EndIf

	iCount = iZC_Gc_Build()

	If iCount = 0
		ChangeStatus(sZC_Tr("Garbage Cleaner") + " v" + #ZC_Ver_Cleanup$ + ": " + sZC_Tr("nothing in this file is left unfreed (or it has ; lint-off)"), 5000)	; [ZC-Lang5] in the IDE's language
		ClearList(gstZCGcProc())
		ClearList(gstZCCleanMade())
		ProcedureReturn
	EndIf

	giZCGcXml = iZC_DlgLang_CatchXML(#PB_Any, ?ZCGcXmlStart, ?ZCGcXmlEnd - ?ZCGcXmlStart)	; [ZC-DlgLang] was CatchXML(): the texts in the IDE's language

	If giZCGcXml = 0 Or XMLStatus(giZCGcXml) <> #PB_XML_Success

		If giZCGcXml
			MessageRequester("Garbage Cleaner", "ZC_Cleanup.xml error: " + XMLError(giZCGcXml), #PB_MessageRequester_Error)
			FreeXML(giZCGcXml)
			giZCGcXml = 0
		EndIf

		ProcedureReturn
	EndIf

	giZCGcDlg = CreateDialog(#PB_Any)

	If giZCGcDlg = 0 Or OpenXMLDialog(giZCGcDlg, giZCGcXml, "cleanup", WindowX(#WINDOW_Main) + 60, WindowY(#WINDOW_Main) + 60, DesktopUnscaledX(1100), DesktopUnscaledY(680), WindowID(#WINDOW_Main)) = 0

		If giZCGcDlg
			MessageRequester("Garbage Cleaner", "Dialog error: " + DialogError(giZCGcDlg), #PB_MessageRequester_Error)
			FreeDialog(giZCGcDlg)
			giZCGcDlg = 0
		EndIf

		FreeXML(giZCGcXml)
		giZCGcXml = 0
		ProcedureReturn
	EndIf

	giZCGcWin		= DialogWindow(giZCGcDlg)
	ZC_Gc_Centre()	; [ZC-GcCentre] added 10/12/2026 - in the middle of the editor
	giZCGcInfo		= DialogGadget(giZCGcDlg, "txtInfo")
	giZCGcSplit		= DialogGadget(giZCGcDlg, "splMain")
	giZCGcList		= DialogGadget(giZCGcDlg, "lstFix")
	giZCGcPreview	= DialogGadget(giZCGcDlg, "edtPreview")
	giZCGcAll		= DialogGadget(giZCGcDlg, "btnAll")
	giZCGcNone		= DialogGadget(giZCGcDlg, "btnNone")
	giZCGcRefresh	= DialogGadget(giZCGcDlg, "btnRefresh")
	giZCGcApply		= DialogGadget(giZCGcDlg, "btnApply")
	giZCGcCancel	= DialogGadget(giZCGcDlg, "btnCancel")
	giZCGcCheck		= DialogGadget(giZCGcDlg, "txtCheck")

	; the list's columns (the first, "Line", comes from the XML)
	SetGadgetItemAttribute(giZCGcList, 0, #PB_ListIcon_ColumnWidth, 60, 0)
	AddGadgetColumn(giZCGcList, 1, sZC_Tr("Made by"),		120)	; [ZC-Lang5] in the IDE's language
	AddGadgetColumn(giZCGcList, 2, sZC_Tr("What"),			170)	; [ZC-Lang5] in the IDE's language
	AddGadgetColumn(giZCGcList, 3, sZC_Tr("Freed by"),		150)	; [ZC-Lang5] in the IDE's language
	AddGadgetColumn(giZCGcList, 4, sZC_Tr("Where it goes"),	330)	; [ZC-Lang5] in the IDE's language
	AddGadgetColumn(giZCGcList, 5, sZC_Tr("Note"),			280)	; [ZC-Lang5] in the IDE's language

	If EditorFontID		; the preview in the editor's font, so the code lines up
		SetGadgetFont(giZCGcPreview, EditorFontID)
	EndIf

	SetGadgetState(giZCGcSplit, GadgetHeight(giZCGcSplit) * 2 / 5)		; the list two fifths, the preview the rest

	BindEvent(#PB_Event_CloseWindow,	@ZC_Gc_OnClose(),	giZCGcWin)
	BindEvent(#PB_Event_Timer,			@ZC_Gc_OnTimer(),	giZCGcWin)
	BindGadgetEvent(giZCGcList,			@ZC_Gc_OnList())
	BindGadgetEvent(giZCGcAll,			@ZC_Gc_OnAll())
	BindGadgetEvent(giZCGcNone,			@ZC_Gc_OnNone())
	BindGadgetEvent(giZCGcRefresh,		@ZC_Gc_OnRefresh())
	BindGadgetEvent(giZCGcApply,		@ZC_Gc_OnApply())
	BindGadgetEvent(giZCGcCancel,		@ZC_Gc_OnCancel())

	SetActiveGadget(giZCGcList)
	ZC_CleanPage_Open()	; [ZC-ModernCleaner]
	ZC_Gc_Fill()
EndProcedure

DataSection
	ZCGcXmlStart:
	IncludeBinary #PB_Compiler_FilePath + "ZC_Cleanup.xml"	; [ZC-Cleanup]
	ZCGcXmlEnd:
EndDataSection
