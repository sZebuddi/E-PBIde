; --------------------------------------------------------------------------------------------
;  [ZC-Licence] Copyright (c) 2026 Zeb (github.com/sZebuddi). Written by Zeb & Claude.
;  Part of an unofficial modified PureBasic IDE. Licensed under the GNU GPL v3 -
;  see LICENSE in the project root. Not made or supported by Fantaisie Software.
;  [ZC-Credit] Extra term (GPL v3 s.7b): keep the Zeb & Claude credit - see ZC-NOTICE.txt.
; --------------------------------------------------------------------------------------------
;  [ZC-LintTest] New file - added by Zeb & Claude, 07/12/2026
;  Last updated : 23/12/2026 UK   (version 3: [ZC-LintFolder] every file read at once in the test);  08/12/2026 UK   (version 2: [ZC-LintTestClip] the report is also copied to the clipboard);  07/12/2026 UK   (version 1)
;
;  Tools > Linter Self-Test: checks that the Linter (ZC_Rules.pb) says what it should.
;    - asks for the test folder (the last one is offered again: it is on the report's second line)
;    - every .pb / .pbi file in it is opened (a file already open is used as it is and left open), checked by the
;      real ZC_Rules_Check(), its notes read back from the editor, and closed again
;    - each line's comment says what it expects:  "; expect: [Leak] [Style]"  /  "; expect: none"  /
;      "; expect?: none" (Zeb hasn't decided - a difference is a QUESTION, not a failure). A line without one must
;      get no note
;    - the report: MISSED (an expected note didn't come), FALSE ALARM (a note that wasn't expected), QUESTION,
;      a count for each file and the totals - written to E-PBIde-LintTest.txt in the settings folder and opened
;  The test files: programming\ZC_LintTests (README.txt there).
;  Included by PureBasic.pb after ZC_Cleanup.pb; UserInterface.pb calls ZC_LintTestRun().
; --------------------------------------------------------------------------------------------

#ZC_Ver_LintTest$	= "3"						; version: + 1 each change
#ZC_LT_AnnGet		= 2541						; Scintilla's SCI_ANNOTATIONGETTEXT
#ZC_LT_Report$		= "E-PBIde-LintTest.txt"	; in the settings folder

; the notes the Linter put under a line (one per text line), "" = none
Procedure.s sZC_LT_Notes(iLine.i)
	Protected iLen.i, *pBuf, sText.s

	iLen = SendEditorMessage(#ZC_LT_AnnGet, iLine, 0)

	If iLen > 0
		*pBuf = AllocateMemory(iLen + 1)

		If *pBuf
			SendEditorMessage(#ZC_LT_AnnGet, iLine, *pBuf)
			sText = PeekS(*pBuf, iLen, #PB_UTF8 | #PB_ByteLength)
			FreeMemory(*pBuf)
		EndIf

	EndIf

	ProcedureReturn sText
EndProcedure

; every [tag] in a text, small letters, sorted, each once: "|[leak]|[style]|"
Procedure.s sZC_LT_Tags(sText.s)
	Protected NewList ll_Tags.s()
	Protected iPos.i, iEnd.i, sOut.s = "|"

	iPos = FindString(sText, "[")

	While iPos
		iEnd = FindString(sText, "]", iPos)

		If iEnd = 0
			Break
		EndIf

		AddElement(ll_Tags())
		ll_Tags()	= LCase(Mid(sText, iPos, iEnd - iPos + 1))
		iPos		= FindString(sText, "[", iEnd)
	Wend

	SortList(ll_Tags(), #PB_Sort_Ascending)

	ForEach ll_Tags()

		If FindString(sOut, "|" + ll_Tags() + "|") = 0
			sOut + ll_Tags() + "|"
		EndIf

	Next

	FreeList(ll_Tags())
	ProcedureReturn sOut
EndProcedure

; the tag each note starts with ("[Leak] made ..." -> "[Leak]"), as one text for sZC_LT_Tags()
Procedure.s sZC_LT_NoteTags(sNotes.s)
	Protected iIndex.i, sNote.s, sOut.s

	For iIndex = 1 To CountString(sNotes, #LF$) + 1
		sNote = Trim(StringField(sNotes, iIndex, #LF$))

		If Left(sNote, 1) = "[" And FindString(sNote, "]")
			sOut + Left(sNote, FindString(sNote, "]")) + " "
		EndIf

	Next

	ProcedureReturn sOut
EndProcedure

; the note of sNotes that starts with sTag ("[leak]")
Procedure.s sZC_LT_NoteOf(sNotes.s, sTag.s)
	Protected iIndex.i, sNote.s

	For iIndex = 1 To CountString(sNotes, #LF$) + 1
		sNote = Trim(StringField(sNotes, iIndex, #LF$))

		If LCase(Left(sNote, Len(sTag))) = sTag
			ProcedureReturn sNote
		EndIf

	Next

	ProcedureReturn ""
EndProcedure

; the folder of the last run: the report's "Folder:" line
Procedure.s sZC_LT_LastFolder(sReport.s)
	Protected iFile.i, sLine.s, sFolder.s

	iFile = ReadFile(#PB_Any, sReport, #PB_UTF8)

	If iFile

		While Eof(iFile) = 0
			sLine = ReadString(iFile, #PB_UTF8)

			If Left(sLine, 7) = "Folder:"
				sFolder = Trim(Mid(sLine, 8))
				Break
			EndIf

		Wend

		CloseFile(iFile)
	EndIf

	ProcedureReturn sFolder
EndProcedure

; Tools > Linter Self-Test
Procedure ZC_LintTestRun()
	Protected NewList ll_Files.s()
	Protected sReport.s, sFolder.s, iDir.i, sPath.s, *pSrc, bOpened.b, iWasOn.i, bWasGather.b, iRe.i, iFile.i
	Protected iLines.i, iLine.i, sLine.s, sExpect.s, sGot.s, sNotes.s, bAsk.b, bHas.b, sKind.s, sTag.s, iIndex.i
	Protected iPass.i, iMiss.i, iFalse.i, iAsk.i, iFilePass.i, iFileBad.i, sBody.s, sFileOut.s, sCode.s
	Protected sHead.s		; [ZC-LintTestClip] the report's top lines (for the file and the clipboard)

	sReport = GetPathPart(PreferencesFile$) + #ZC_LT_Report$
	sFolder = PathRequester("Linter Self-Test: the folder with the test files (ZC_LintTests)", sZC_LT_LastFolder(sReport))

	If sFolder = ""
		FreeList(ll_Files())
		ProcedureReturn
	EndIf

	; the test files, in name order
	iDir = ExamineDirectory(#PB_Any, sFolder, "*.*")

	If iDir

		While NextDirectoryEntry(iDir)

			If DirectoryEntryType(iDir) = #PB_DirectoryEntry_File

				Select LCase(GetExtensionPart(DirectoryEntryName(iDir)))
					Case "pb", "pbi"
						AddElement(ll_Files())
						ll_Files() = DirectoryEntryName(iDir)
				EndSelect

			EndIf

		Wend

		FinishDirectory(iDir)
	EndIf

	SortList(ll_Files(), #PB_Sort_Ascending | #PB_Sort_NoCase)
	iRe = CreateRegularExpression(#PB_Any, ";\s*expect(\?)?:(.*)$", #PB_RegularExpression_NoCase)

	If ListSize(ll_Files()) = 0 Or iRe = 0

		If iRe
			FreeRegularExpression(iRe)
		EndIf

		MessageRequester("Linter Self-Test", "No .pb / .pbi test files in" + #LF$ + sFolder)
		FreeList(ll_Files())
		ProcedureReturn
	EndIf

	iWasOn		= iZCRules
	bWasGather	= gbZCCleanGather
	iZCRules	= 1
	gbZCCleanGather	= #True		; no "Saved - Linter" in the status bar for each file

	ForEach ll_Files()
		sPath		= sFolder + ll_Files()
		sFileOut	= ""
		iFilePass	= 0
		iFileBad	= 0
		*pSrc		= FindSourceFile(sPath)		; (makes it the current element of FileList())
		bOpened		= #False

		If *pSrc
			ChangeActiveSourcecode()
		ElseIf LoadSourceFile(sPath, 1, 0)
			*pSrc		= FindSourceFile(sPath)
			bOpened		= Bool(*pSrc <> 0)

			If *pSrc And *ActiveSource <> *pSrc
				ChangeActiveSourcecode()
			EndIf

		EndIf

		If *pSrc = 0 Or *ActiveSource <> *pSrc
			sBody + ll_Files() + #TAB$ + #TAB$ + "could not be opened" + #CRLF$ + #CRLF$
			Continue
		EndIf

		gbZCLintNow = #True		; [ZC-LintFolder] added 23/12/2026 - every note at once, nothing left for later
		ZC_Rules_Check()
		gbZCLintNow = #False
		iLines = SendEditorMessage(#SCI_GETLINECOUNT)

		For iLine = 0 To iLines - 1
			sLine	= RTrim(RTrim(GetLine(iLine), #LF$), #CR$)
			sNotes	= sZC_LT_Notes(iLine)
			sGot	= sZC_LT_Tags(sZC_LT_NoteTags(sNotes))
			bHas	= #False
			bAsk	= #False
			sExpect	= "|"

			If ExamineRegularExpression(iRe, sLine) And NextRegularExpressionMatch(iRe)
				bHas	= #True
				bAsk	= Bool(RegularExpressionGroup(iRe, 1) = "?")
				sExpect	= sZC_LT_Tags(RegularExpressionGroup(iRe, 2))
			EndIf

			If sExpect = sGot

				If bHas
					iFilePass + 1
				EndIf

				Continue
			EndIf

			sCode = Trim(ReplaceString(sLine, #TAB$, " "))

			If Len(sCode) > 70
				sCode = Left(sCode, 67) + "..."
			EndIf

			; expected, not given
			For iIndex = 2 To CountString(sExpect, "|")
				sTag = StringField(sExpect, iIndex, "|")

				If FindString(sGot, "|" + sTag + "|") = 0

					If bAsk
						sKind = "QUESTION   " : iAsk + 1
					Else
						sKind = "MISSED     " : iMiss + 1
					EndIf

					sFileOut + #TAB$ + "line " + RSet(Str(iLine + 1), 4) + #TAB$ + sKind + #TAB$ + sTag + " not given" + #CRLF$ +
						#TAB$ + #TAB$ + #TAB$ + #TAB$ + sCode + #CRLF$
					iFileBad + 1
				EndIf

			Next

			; given, not expected
			For iIndex = 2 To CountString(sGot, "|")
				sTag = StringField(sGot, iIndex, "|")

				If FindString(sExpect, "|" + sTag + "|") = 0

					If bAsk
						sKind = "QUESTION   " : iAsk + 1
					Else
						sKind = "FALSE ALARM" : iFalse + 1
					EndIf

					sFileOut + #TAB$ + "line " + RSet(Str(iLine + 1), 4) + #TAB$ + sKind + #TAB$ + sZC_LT_NoteOf(sNotes, sTag) + #CRLF$ +
						#TAB$ + #TAB$ + #TAB$ + #TAB$ + sCode + #CRLF$
					iFileBad + 1
				EndIf

			Next

		Next

		iPass + iFilePass
		sBody + ll_Files() + #TAB$ + #TAB$ + Str(iFilePass) + " pass, " + Str(iFileBad) + " wrong" + #CRLF$ + sFileOut + #CRLF$

		If bOpened
			RemoveSource(*pSrc)		; it was opened for the test
		EndIf

	Next

	iZCRules		= iWasOn
	gbZCCleanGather	= bWasGather
	FreeRegularExpression(iRe)

	; the report (an open copy of it is closed first, so the new one is shown)
	*pSrc = FindSourceFile(sReport)

	If *pSrc
		RemoveSource(*pSrc)
	EndIf

	; [ZC-LintTestClip] changed 08/12/2026 - the top lines made once, for the file and the clipboard (was written line by line)
	sHead	= "E-PBIde Linter Self-Test  (version " + #ZC_Ver_LintTest$ + ")   " + FormatDate("%dd/%mm/%yyyy %hh:%ii", Date()) + #CRLF$ +
			"Folder: " + sFolder + #CRLF$ +
			"Total:  " + Str(iPass) + " pass, " + Str(iMiss) + " missed, " + Str(iFalse) + " false alarms, " + Str(iAsk) + " questions   (" + Str(ListSize(ll_Files())) + " files)" + #CRLF$ + #CRLF$
	iFile	= CreateFile(#PB_Any, sReport, #PB_UTF8)

	If iFile
		WriteString(iFile, sHead + sBody, #PB_UTF8)
		CloseFile(iFile)
		SetClipboardText(sHead + sBody)		; [ZC-LintTestClip] ready to paste to Claude
		LoadSourceFile(sReport, 1, 0)
	Else
		MessageRequester("Linter Self-Test", "The report could not be written:" + #LF$ + sReport)
	EndIf

	FreeList(ll_Files())
EndProcedure
