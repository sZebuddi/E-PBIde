; --------------------------------------------------------------------------------------------
;  [ZC-Licence] Copyright (c) 2026 Zeb (github.com/sZebuddi). Written by Zeb & Claude.
;  Part of an unofficial modified PureBasic IDE. Licensed under the GNU GPL v3 -
;  see LICENSE in the project root. Not made or supported by Fantaisie Software.
;  [ZC-Credit] Extra term (GPL v3 s.7b): keep the Zeb & Claude credit - see ZC-NOTICE.txt.
; --------------------------------------------------------------------------------------------
;  [ZC-Translate] New file - added by Zeb & Claude, 2026-11-05
;  Last updated : 25/11/2026 09:14 UK   ([ZC-DlgLang] version 10 the window's texts in the IDE's language);  25/11/2026 08:18 UK   (version 9 - [ZC-TrPages] the list shows 2000 rows at a time, ◀ ▶ for the
;                                   others (All files on Forge.pb: 43287 rows took 23 s); Tick all / Untick all / Strings / Comments and
;                                   the browser work on every page shown, the ticks kept per line);
;                 24/11/2026 18:17 UK   (version 8 - [ZC-TrHidden] the window made hidden (ZC_Translate.xml) and shown once its list is
;                                   filled - it stood there empty for seconds; a busy cursor while it is got ready (Windows));
;                 24/11/2026 18:12 UK   (version 7 - [ZC-TrFile] a File filter above the list: the active file to start with, any one
;                                   included file, or all (Forge.pb: 43287 rows in 266 files took 23 s to put in the list); the ticks are
;                                   kept per line when another file is shown; the browser sends the ticked lines shown;
;                                   [ZC-TrFast2] the list told how many rows are coming (LVM_SETITEMCOUNT), its fill timed in two parts
;                                   (rows, ticks); the info line counts from the lines, not the list);
;                 24/11/2026 17:58 UK   (version 6 - [ZC-TrTime] timers in every build: how long each step took (the text, splitting,
;                                   finding the strings, the list, ticking, the info line, showing the window) in the window's
;                                   bottom line and the status bar - to find what is slow on a big file (Forge.pb));
;                 24/11/2026 17:53 UK   (version 5 - [ZC-TrFast] big files (Forge.pb) no longer freeze it: the lines are split in one
;                                   pass (iZC_TR_SplitLines - FindString / Mid from a position measured the whole text again for every line)
;                                   and joined in one (sZC_TR_JoinLines - + copied the growing text every line); the list is filled without
;                                   drawing each row; the time taken goes to the Debug output in a debug build);
;                 14/11/2026 11:00 UK   (version 4 - [ZC-VerTitle] the version in the window title); 06/11/2026 UK   (version 3 - [ZC-TrSites] browser only, two translators; version 2 - [ZC-Translate2] stage 2: the Translate panel - browser round trip, local AI;
;                                   fixed: the pointer list is *ZCTrTicked() everywhere;
;                                   [ZC-TrMark] the line jumped to gets a box round it, no selection;
;                                   [ZC-TrParts] the browser gets the lines in parts that fit Google's 5000 characters,
;                                   and the clipboard is checked after copying;
;                                   [ZC-TrScript] a From language with its own letters (Russian, Greek, Chinese ...)
;                                   ticks only the lines that have those letters - the idea from Zeb's CommentLocalization;
;                                   [ZC-TrSites] browser only (Local AI / Ollama taken out - Zeb: most users won't want
;                                   it); a Translator choice: Google Translate (parts of 4500 characters) or
;                                   FreeTranslations.org (parts of 100 words - its limit per request);
;                                   [ZC-TrMarkers] the result read by its [n] markers wherever they are (FreeTranslations
;                                   gives it back as one line, Google joins some); single-word strings start unticked;
;                                   [ZC-TrApply] stage 3: Apply to files;
;                                   [ZC-TrOneWord] one-word strings ticked again ("Supprimer" was missed), unless
;                                   they look like a key (all small letters), a format (digits _ %) or a font)
;  Earlier      : 05/11/2026 UK   (version 1 - stage 1: collect the strings and comments, the tick-box list)
;
;  Tools > Translate Strings and Comments: every "string", ~"escaped string" and ; comment of the active
;  source and of every file it includes (XIncludeFile / IncludeFile, IncludePath followed, also without a
;  .pbp project), plus the code files of the open project. Each one is kept with its file, line and column
;  in ZCTrItems(), so the translations can later be put back in exactly the same place.
;
;  Stage 1 (this): collect, and the list with a tick box per line. Paths, file names, empty strings and
;    lines with no letters are unticked to start with; the IDE's own settings block at the end of a
;    file ("; IDE Options = ...") isn't collected at all. Double-click a row: that line in the editor.
;  Stage 2 [ZC-Translate2]: the Translate panel at the bottom of the window. The ticked lines are numbered
;    ([1] text, [2] text ...). "Copy + open browser" puts them on the clipboard in parts the translator takes and
;    opens it ([ZC-TrSites] Google Translate or FreeTranslations.org); "Paste the result" reads the translated lines
;    back from the clipboard and matches them up by their numbers. Results show in the Translation column;
;    "Edit translation..." changes one. From / To / the translator are kept in ZC_Translate.prefs.
;  Stage 3 [ZC-TrApply]: "Apply to files" puts the translations back. In each line the rightmost first (so the
;    columns of the others don't move), and only where the text at that line and column is still the original -
;    anything else is skipped and counted. Open files: changed in their editor as one Undo step (Ctrl+Z takes it
;    back), saved by you as usual. Closed files: a copy is kept as Name.pb.bak, then the file is written in its own
;    encoding (with its BOM if it had one). A " in a translated string becomes ' (\" in a ~"" string).
;
;  Uses ZC_CS_Tokenize() and sZC_CS_EditorText() from ZC_CodeStyle.pb (included before this file).
;  Also changed for this:  Common.pb (#MENU_ZCTranslate), Language.pb (the menu text), UserInterface.pb (Tools menu
;  item and its Case), PureBasic.pb (XIncludeFile of this file).
; --------------------------------------------------------------------------------------------

#ZC_Ver_Translate$ = "10"		; [ZC-DlgLang] 10 the window texts in the IDE language; [ZC-VerTitle] Translate's version (was "1" in ZC_Version.pbi, never raised): + 1 each change

; [ZC-VerTitle] the version, shown in the window's title (Zeb's rule: every addition / tool shows its version)
CompilerIf Defined(ZC_ToolVersion$, #PB_Constant)				; the standalone tool: its own number too
	#ZC_TR_TitleTail$ = "  v" + #ZC_Ver_Translate$ + "  (tool v" + #ZC_ToolVersion$ + ")"
CompilerElseIf Defined(ZC_BuildKind$, #PB_Constant)				; inside E-PBIde: + "  [DEBUG]" in a debug build
	#ZC_TR_TitleTail$ = "  v" + #ZC_Ver_Translate$ + #ZC_BuildKind$
CompilerElse
	#ZC_TR_TitleTail$ = "  v" + #ZC_Ver_Translate$
CompilerEndIf

#ZC_TR_String	= 1		; what an item is
#ZC_TR_Escaped	= 2		; ~"..." (escape sequences: \n \t \" ...)
#ZC_TR_Comment	= 3

Structure ZC_TrItem
	sFile.s			; the file it is in (full path, "" = the unsaved active source)
	iLine.i			; 1-based line
	iCol.i			; 1-based column (characters) of the token: the opening quote, ~ or ;
	iKind.i			; #ZC_TR_String / #ZC_TR_Escaped / #ZC_TR_Comment
	sOriginal.s		; the whole token as it is in the source ("Hello", ; a note ...)
	sText.s			; what is translated: the text inside the quotes / after the ;
	sNew.s			; the translation (stage 2), "" = none yet
	bTick.b			; ticked in the list
EndStructure

Global NewList ZCTrItems.ZC_TrItem()
Global NewMap ZCTrSeen.i()			; the files already read (lower case), so each is read once
Global iZCTrFiles.i					; how many files were read
Global qZCTrTimeText.q, qZCTrTimeSplit.q, qZCTrTimeTok.q	; [ZC-TrTime] ms: getting the files' text, splitting it, finding the strings (all files)
Global qZCTrTimeRows.q, qZCTrTimeTicks.q					; [ZC-TrFast2] ms: the list's rows put in, their ticks set
Global gsZCTrShowFile.s, gbZCTrShowAll.b					; [ZC-TrFile] the file whose lines the list shows (gbZCTrShowAll: every file)
#ZC_TR_PageRows = 2000										; [ZC-TrPages] added 25/11/2026 - at most this many rows in the list at once
Global giZCTrPage.i											; [ZC-TrPages] the page shown (0 = the first)
Global giZCTrPrev.i, giZCTrNext.i, giZCTrPageTxt.i			; [ZC-TrPages] its buttons and text (DialogGadget(), set when the window opens)
Global NewList gsZCTrFiles.s()								; [ZC-TrFile] the files in the File filter, in its order (after "All files")

; [ZC-Translate2] stage 2
#ZC_TR_Languages$ = "English (en)|French (fr)|German (de)|Spanish (es)|Italian (it)|Portuguese (pt)|Dutch (nl)|Polish (pl)|Russian (ru)|Ukrainian (uk)|Turkish (tr)|Greek (el)|Swedish (sv)|Danish (da)|Norwegian (no)|Finnish (fi)|Czech (cs)|Hungarian (hu)|Romanian (ro)|Japanese (ja)|Chinese (zh-CN)|Korean (ko)|Arabic (ar)|Hindi (hi)"

Global NewList *ZCTrTicked.ZC_TrItem()	; the ticked items, in list order: [n] is item n here
Global sZCTrFrom.s = "English (en)", sZCTrTo.s = "French (fr)"
Global iZCTrSite.i						; [ZC-TrSites] 0 = Google Translate, 1 = FreeTranslations.org

; [ZC-TrMark] the line a double-click jumped to: a box round it (an indicator, like the trace box), not a selection,
; so a key pressed by mistake can't delete it. Indicator 9: PureBasic uses 0-5 (our trace box 4, links 5).
#ZC_TR_Indicator = 9
Global iZCTrMarkGadget.i				; the editor the box is in (0 = none)

; [ZC-TrParts] Google Translate's page takes 5000 characters at most: the ticked lines go in parts
#ZC_TR_PartChars	= 4500				; characters per part (room to spare)
#ZC_TR_PartWords	= 95				; [ZC-TrSites] words per part for FreeTranslations.org (it takes 100 a request)
#ZC_TR_UrlChars		= 1800				; the part goes in the address too when its encoded form is this short
Global iZCTrPart.i						; the first ticked line of the next part (0 = start again)

; --------------------------------------------------------------------------------------------
; Reading
; --------------------------------------------------------------------------------------------

; the text of a file: from its editor when it is open in the IDE (may be unsaved), else from the disk
Procedure.s sZC_TR_FileText(sFile.s)
	Protected *Keep = @FileList(), *Found, sText.s, iFile.i, iFormat.i

	*Found = FindSourceFile(sFile)

	If *Keep
		ChangeCurrentElement(FileList(), *Keep)
	EndIf

	If *Found
		ProcedureReturn sZC_CS_EditorText(*Found)
	EndIf

	iFile = ReadFile(#PB_Any, sFile, #PB_File_SharedRead)

	If iFile
		iFormat = ReadStringFormat(iFile)

		If iFormat <> #PB_Unicode And iFormat <> #PB_Ascii
			iFormat = #PB_UTF8				; no BOM: PureBasic sources are UTF-8
		EndIf

		sText = ReadString(iFile, iFormat | #PB_File_IgnoreEOL)
		CloseFile(iFile)
	EndIf

	ProcedureReturn sText
EndProcedure

; an include line's file name made into a full path: absolute as it is, else from the IncludePath set before
; it, else from the folder of the file the line is in
Procedure.s sZC_TR_IncludePath(sName.s, sIncludePath.s, sFromFile.s)
	sName = ReplaceString(sName, "/", #PS$)
	sName = ReplaceString(sName, "\", #PS$)

	If Mid(sName, 2, 1) = ":" Or Left(sName, 1) = #PS$
		ProcedureReturn sName
	EndIf

	If sIncludePath <> ""
		ProcedureReturn sIncludePath + sName
	EndIf

	ProcedureReturn GetPathPart(sFromFile) + sName
EndProcedure

; [ZC-TrOneWord] a one-word string that is a key, a format or a font name, not text: all small letters without accents
; ("version", "name"), digits / _ / % in it ("%yyyy%mm%dd", "col_2"), or a well known font
Procedure.b bZC_TR_LooksLikeKey(sWord.s)	; [ZC-RetType] .b - a yes/no answer, to match the b prefix (was .i)
	Protected iPos.i, iC.i, bSmallOnly.i = #True

	If FindString("|consolas|menlo|monospace|sans|serif|arial|tahoma|verdana|courier|helvetica|calibri|", "|" + LCase(sWord) + "|")
		ProcedureReturn #True
	EndIf

	For iPos = 1 To Len(sWord)
		iC = Asc(Mid(sWord, iPos, 1))

		If (iC >= '0' And iC <= '9') Or iC = '_' Or iC = '%'
			ProcedureReturn #True
		EndIf

		If iC < 'a' Or iC > 'z'		; a capital, an accent ...: written text
			bSmallOnly = #False
		EndIf

	Next

	ProcedureReturn bSmallOnly
EndProcedure

; is this string / comment worth translating to start with? (the user can still tick it)
Procedure.b bZC_TR_DefaultTick(iKind.i, sText.s, sFirstWord.s)	; [ZC-RetType] .b - a yes/no answer, to match the b prefix (was .i)
	Protected sTrim.s = Trim(sText), iPos.i, iC.i, bLetter.i

	If sTrim = ""
		ProcedureReturn #False
	EndIf

	For iPos = 1 To Len(sTrim)
		iC = Asc(Mid(sTrim, iPos, 1))

		If (iC >= 'A' And iC <= 'Z') Or (iC >= 'a' And iC <= 'z') Or iC > 127
			bLetter = #True
			Break
		EndIf

	Next

	If bLetter = #False			; ;----- lines, ;{ ;} fold marks, "1234", "|"
		ProcedureReturn #False
	EndIf

	If iKind <> #ZC_TR_Comment

		If FindString("|xincludefile|includefile|includebinary|includepath|import|importc|", "|" + sFirstWord + "|")
			ProcedureReturn #False		; file names, library paths
		EndIf

		If FindString(sTrim, " ") = 0	; one word

			If FindString(sTrim, "\") Or FindString(sTrim, "/") Or FindString(sTrim, ".")
				ProcedureReturn #False		; a path, file name, web address or a.b key
			EndIf

			; [ZC-TrOneWord] changed - a menu item / button word ("Supprimer", "Hello") is text; keys, formats, fonts aren't
			If bZC_TR_LooksLikeKey(sTrim)
				ProcedureReturn #False
			EndIf

		EndIf

	EndIf

	ProcedureReturn #True
EndProcedure

; [ZC-TrFast] added 24/11/2026 - the text's lines into aLine(1 ...) in one pass; returns how many (the CR stays at
; the end of its line). (Was FindString(sText, #LF$, iPos) + Mid(sText, ...) per line: each measured the whole
; text again, so a big file took lines x size steps.)
Procedure.i iZC_TR_SplitLines(sText.s, Array aLine.s(1))
	Protected iCount.i, iLine.i, iLen.i, *pStart, *pChar.Character

	iCount = CountString(sText, #LF$) + 1
	ReDim aLine(iCount)
	*pStart	= @sText
	*pChar	= *pStart

	For iLine = 1 To iCount

		While *pChar\c <> 0 And *pChar\c <> #LF
			*pChar + SizeOf(Character)
		Wend

		iLen = (*pChar - *pStart) / SizeOf(Character)

		If iLen > 0
			aLine(iLine) = PeekS(*pStart, iLen)
		Else
			aLine(iLine) = ""
		EndIf

		If *pChar\c = #LF
			*pChar + SizeOf(Character)
		EndIf

		*pStart = *pChar
	Next

	ProcedureReturn iCount
EndProcedure

; [ZC-TrFast] added 24/11/2026 - aLine(1 ... iCount) joined with line feeds in one go (was sText + #LF$ + ... per line,
; which copied the growing text every time)
Procedure.s sZC_TR_JoinLines(Array aLine.s(1), iCount.i)
	Protected iLine.i, iChars.i, *pBuf, *pPos, sOut.s

	For iLine = 1 To iCount
		iChars + Len(aLine(iLine)) + 1
	Next

	*pBuf = AllocateMemory((iChars + 1) * SizeOf(Character))

	If *pBuf = 0
		ProcedureReturn ""
	EndIf

	*pPos = *pBuf
	CopyMemoryString(aLine(1), @*pPos)

	For iLine = 2 To iCount
		CopyMemoryString(#LF$)
		CopyMemoryString(aLine(iLine))
	Next

	sOut = PeekS(*pBuf)
	FreeMemory(*pBuf)	; cleanup
	ProcedureReturn sOut
EndProcedure

; one file: its strings and comments into ZCTrItems(), then the files it includes, the same way
Procedure ZC_TR_ReadFile(sFile.s, iDepth.i = 0)
	Protected sText.s, sLine.s, iLine.i, iCol.i, sFirstWord.s, sIncludePath.s, sInclude.s	; [ZC-TrFast] iPos, iEnd went
	Protected bFooter.i, iKind.i, sInner.s
	Protected NewList lTok.ZC_CSTok()
	Protected NewList lIncludes.s()
	Protected Dim aLine.s(0), iLines.i		; [ZC-TrFast] the file's lines, split once
	Protected qZCTrT.q						; [ZC-TrTime]

	If sFile <> ""

		If FindMapElement(ZCTrSeen(), LCase(sFile)) Or iDepth > 50
			FreeList(lTok())
			FreeList(lIncludes())
			FreeArray(aLine())	; [ZC-TrFast]
			ProcedureReturn
		EndIf

		qZCTrT = ElapsedMilliseconds()					; [ZC-TrTime]
		ZCTrSeen(LCase(sFile)) = 1
		sText = sZC_TR_FileText(sFile)
	Else
		qZCTrT = ElapsedMilliseconds()					; [ZC-TrTime]
		sText = sZC_CS_EditorText(*ActiveSource)		; the unsaved active source
	EndIf

	qZCTrTimeText + ElapsedMilliseconds() - qZCTrT		; [ZC-TrTime]
	iZCTrFiles + 1
	qZCTrT = ElapsedMilliseconds()						; [ZC-TrTime]
	iLines = iZC_TR_SplitLines(sText, aLine())	; [ZC-TrFast] in one pass (was FindString / Mid per line)
	sText = ""									; (not needed now: its memory back)
	qZCTrTimeSplit + ElapsedMilliseconds() - qZCTrT		; [ZC-TrTime]
	qZCTrT = ElapsedMilliseconds()						; [ZC-TrTime] finding the strings and comments, from here

	For iLine = 1 To iLines						; [ZC-TrFast] (was Repeat ... Until iEnd = 0)
		sLine	= RTrim(aLine(iLine), #CR$)

		If LCase(Left(LTrim(sLine), 13)) = "; ide options"
			bFooter = #True				; the IDE's own settings block at the end: not text
		EndIf

		If bFooter = #False And (FindString(sLine, #DQUOTE$) Or FindString(sLine, ";"))
			ClearList(lTok())
			ZC_CS_Tokenize(sLine, lTok())
			sFirstWord	= ""
			iCol		= 1

			ForEach lTok()

				If sFirstWord = "" And lTok()\iKind = #ZC_CS_Ident
					sFirstWord = LCase(lTok()\sText)
				EndIf

				iKind = 0

				If lTok()\iKind = #ZC_CS_Comment
					iKind	= #ZC_TR_Comment
					sInner	= Mid(lTok()\sText, 2)
				ElseIf lTok()\iKind = #ZC_CS_String And Left(lTok()\sText, 1) = "~"
					iKind	= #ZC_TR_Escaped
					sInner	= Mid(lTok()\sText, 3, Len(lTok()\sText) - 3)
				ElseIf lTok()\iKind = #ZC_CS_String
					iKind	= #ZC_TR_String
					sInner	= Mid(lTok()\sText, 2, Len(lTok()\sText) - 2)
				EndIf

				If iKind
					AddElement(ZCTrItems())
					ZCTrItems()\sFile		= sFile
					ZCTrItems()\iLine		= iLine
					ZCTrItems()\iCol		= iCol
					ZCTrItems()\iKind		= iKind
					ZCTrItems()\sOriginal	= lTok()\sText
					ZCTrItems()\sText		= sInner
					ZCTrItems()\bTick		= bZC_TR_DefaultTick(iKind, sInner, sFirstWord)

					; include lines: the file is read after this one
					If iKind <> #ZC_TR_Comment And sFile <> ""

						Select sFirstWord
							Case "xincludefile", "includefile"
								AddElement(lIncludes())
								lIncludes() = sZC_TR_IncludePath(sInner, sIncludePath, sFile)

							Case "includepath"
								sIncludePath = sZC_TR_IncludePath(sInner, "", sFile)

								If Right(sIncludePath, 1) <> #PS$
									sIncludePath + #PS$
								EndIf

						EndSelect

					EndIf

				EndIf

				iCol + Len(lTok()\sText)
			Next

		EndIf

	Next iLine		; [ZC-TrFast]

	qZCTrTimeTok + ElapsedMilliseconds() - qZCTrT		; [ZC-TrTime] (before the included files: they time themselves)

	FreeArray(aLine())	; cleanup [ZC-TrFast]

	ForEach lIncludes()

		If FileSize(lIncludes()) > 0
			ZC_TR_ReadFile(lIncludes(), iDepth + 1)
		EndIf

	Next

	FreeList(lTok())
	FreeList(lIncludes())
EndProcedure

; the active source and everything it includes, plus the open project's code files
Procedure ZC_TR_Collect()
	Protected *Keep = @FileList()

	ClearList(ZCTrItems())
	ClearMap(ZCTrSeen())
	iZCTrFiles		= 0
	qZCTrTimeText	= 0		; [ZC-TrTime]
	qZCTrTimeSplit	= 0
	qZCTrTimeTok	= 0

	If *ActiveSource And *ActiveSource <> *ProjectInfo
		ZC_TR_ReadFile(*ActiveSource\FileName$)
	EndIf

	If IsProject

		ForEach ProjectFiles()

			If FindString("|pb|pbi|", "|" + LCase(GetExtensionPart(ProjectFiles()\FileName$)) + "|")
				ZC_TR_ReadFile(ProjectFiles()\FileName$)
			EndIf

		Next

	EndIf

	If *Keep
		ChangeCurrentElement(FileList(), *Keep)
	EndIf

EndProcedure

; --------------------------------------------------------------------------------------------
; The list window
; --------------------------------------------------------------------------------------------

Procedure.s sZC_TR_KindName(iKind.i)
	Select iKind
		Case #ZC_TR_String	: ProcedureReturn "String"
		Case #ZC_TR_Escaped	: ProcedureReturn "~String"
	EndSelect

	ProcedureReturn "Comment"
EndProcedure

; [ZC-TrFile] added 24/11/2026 - is this line in the file the list shows?
Procedure.b bZC_TR_Shown(*Item.ZC_TrItem)
	ProcedureReturn Bool(gbZCTrShowAll Or *Item\sFile = gsZCTrShowFile)
EndProcedure

; [ZC-TrFile] changed 24/11/2026 - only the lines of the file shown (gbZCTrShowFile / gbZCTrShowAll); the rows first,
; then their ticks ([ZC-TrFast2] timed apart: qZCTrTimeRows / qZCTrTimeTicks)
; [ZC-TrPages] changed 25/11/2026 - a page of #ZC_TR_PageRows rows at most (giZCTrPage): "All files" on Forge.pb is
; 43287 rows, 23 s to put in a list - now 2000 at a time, ◀ ▶ for the others (their ticks are kept in their lines)
Procedure ZC_TR_FillList(iList.i)
	Protected iRow.i, iShown.i, qT.q, *Item.ZC_TrItem
	Protected iPages.i, iFirst.i, iLast.i, iIndex.i		; [ZC-TrPages]

	ForEach ZCTrItems()		; [ZC-TrFast2] how many rows are coming

		If bZC_TR_Shown(@ZCTrItems())
			iShown + 1
		EndIf

	Next

	; [ZC-TrPages] the page: kept in range, its first and last row of all those shown
	iPages = (iShown + #ZC_TR_PageRows - 1) / #ZC_TR_PageRows

	If giZCTrPage > iPages - 1
		giZCTrPage = iPages - 1
	EndIf

	If giZCTrPage < 0
		giZCTrPage = 0
	EndIf

	iFirst	= giZCTrPage * #ZC_TR_PageRows
	iLast	= iFirst + #ZC_TR_PageRows - 1

	If iLast > iShown - 1
		iLast = iShown - 1
	EndIf

	If giZCTrPageTxt And IsGadget(giZCTrPageTxt)

		If iPages > 1
			SetGadgetText(giZCTrPageTxt, "rows " + Str(iFirst + 1) + " - " + Str(iLast + 1) + " of " + Str(iShown))
		Else
			SetGadgetText(giZCTrPageTxt, "")
		EndIf

		DisableGadget(giZCTrPrev, Bool(giZCTrPage <= 0))
		DisableGadget(giZCTrNext, Bool(giZCTrPage >= iPages - 1))
	EndIf

	CompilerIf #CompileWindows	; [ZC-TrFast] the rows not drawn one by one: once, at the end
		SendMessage_(GadgetID(iList), #WM_SETREDRAW, #False, 0)
	CompilerEndIf

	ClearGadgetItems(iList)

	CompilerIf #CompileWindows	; [ZC-TrFast2] the list makes room for them all at once
		SendMessage_(GadgetID(iList), #LVM_SETITEMCOUNT, iLast - iFirst + 1, 0)	; [ZC-TrPages] this page's (was iShown)
	CompilerEndIf

	qT = ElapsedMilliseconds()

	ForEach ZCTrItems()

		If bZC_TR_Shown(@ZCTrItems())	; [ZC-TrFile]

			If iIndex >= iFirst And iIndex <= iLast		; [ZC-TrPages] on this page
				AddGadgetItem(iList, -1, ZCTrItems()\sText + #LF$ + sZC_TR_KindName(ZCTrItems()\iKind) + #LF$ + GetFilePart(ZCTrItems()\sFile) + #LF$ + Str(ZCTrItems()\iLine) + #LF$ + ZCTrItems()\sNew)
				SetGadgetItemData(iList, iRow, @ZCTrItems())
				iRow + 1
			EndIf

			iIndex + 1

			If iIndex > iLast
				Break
			EndIf

		EndIf

	Next

	qZCTrTimeRows	= ElapsedMilliseconds() - qT	; [ZC-TrFast2]
	qT				= ElapsedMilliseconds()

	For iRow = 0 To iLast - iFirst	; [ZC-TrFast2] the ticks after the rows (timed on their own) [ZC-TrPages] this page's (was iShown - 1)

		*Item = GetGadgetItemData(iList, iRow)

		If *Item And *Item\bTick
			SetGadgetItemState(iList, iRow, #PB_ListIcon_Checked)
		EndIf


	Next

	qZCTrTimeTicks = ElapsedMilliseconds() - qT	; [ZC-TrFast2]

	CompilerIf #CompileWindows	; [ZC-TrFast]
		SendMessage_(GadgetID(iList), #WM_SETREDRAW, #True, 0)
		InvalidateRect_(GadgetID(iList), 0, #True)
	CompilerEndIf

EndProcedure

; [ZC-Translate2] the Translation column again, from ZCTrItems()
Procedure ZC_TR_ShowTranslations(iList.i)
	Protected iRow.i, *Item.ZC_TrItem

	For iRow = 0 To CountGadgetItems(iList) - 1
		*Item = GetGadgetItemData(iList, iRow)

		If *Item
			SetGadgetItemText(iList, iRow, *Item\sNew, 4)
		EndIf

	Next

EndProcedure

; [ZC-TrPages] added 25/11/2026 - the ticks of the rows in the list now back into their lines
Procedure ZC_TR_KeepTicks(iList.i)
	Protected iRow.i, *Item.ZC_TrItem

	For iRow = 0 To CountGadgetItems(iList) - 1
		*Item = GetGadgetItemData(iList, iRow)

		If *Item
			*Item\bTick = Bool(GetGadgetItemState(iList, iRow) & #PB_ListIcon_Checked)
		EndIf

	Next

EndProcedure

; the ticks from the list back into ZCTrItems(), and [ZC-Translate2] the ticked ones into ZCTrTicked()
; [ZC-TrPages] changed 25/11/2026 - the ticked lines of every page shown (the file's, or all files'), not only the rows in
; the list now
Procedure ZC_TR_ReadTicks(iList.i)

	ClearList(*ZCTrTicked())
	ZC_TR_KeepTicks(iList)

	ForEach ZCTrItems()

		If ZCTrItems()\bTick And bZC_TR_Shown(@ZCTrItems())
			AddElement(*ZCTrTicked())
			*ZCTrTicked() = @ZCTrItems()
		EndIf

	Next

EndProcedure

; the info line: how much was found, how much is ticked
; [ZC-TrFile] changed 24/11/2026 - the file shown: its strings, comments, ticked and translated lines (the ticks read from
; the list into the lines first, then counted from the lines - was: every row of the list asked, 630 ms for 43000)
Procedure ZC_TR_ShowInfo(iDlg.i, iList.i)
	Protected iRow.i, iTicked.i, iStrings.i, iComments.i, iDone.i, *Item.ZC_TrItem, sWhere.s

	For iRow = 0 To CountGadgetItems(iList) - 1		; the ticks as they are in the list
		*Item = GetGadgetItemData(iList, iRow)

		If *Item
			*Item\bTick = Bool(GetGadgetItemState(iList, iRow) & #PB_ListIcon_Checked)
		EndIf

	Next

	ForEach ZCTrItems()

		If bZC_TR_Shown(@ZCTrItems()) = #False
			Continue
		EndIf

		If ZCTrItems()\iKind = #ZC_TR_Comment
			iComments + 1
		Else
			iStrings + 1
		EndIf

		If ZCTrItems()\bTick
			iTicked + 1
		EndIf

		If ZCTrItems()\sNew <> ""
			iDone + 1
		EndIf

	Next

	If gbZCTrShowAll
		sWhere = Str(iZCTrFiles) + " file(s)"
	Else
		sWhere = "this file (" + Str(ListSize(ZCTrItems())) + " lines in all " + Str(iZCTrFiles) + " files)"
	EndIf

	SetGadgetText(DialogGadget(iDlg, "TxtInfo"), Str(iStrings) + " string(s) and " + Str(iComments) + " comment(s) in " + sWhere + ", " + Str(iTicked) + " ticked, " + Str(iDone) + " translated.  Paths, file names and lines with no letters start unticked.  Double-click a row to see it in the editor.")
EndProcedure

; [ZC-TrFile] added 24/11/2026 - the File filter: "All files" and each file with lines, how many each has; the
; active file chosen to start with (the first one read)
Procedure ZC_TR_FileChoices(iCmb.i)
	Protected NewMap iRows.i(), sFirst.s, bFirst.b = #True, iTotal.i

	ClearList(gsZCTrFiles())

	ForEach ZCTrItems()

		If FindMapElement(iRows(), ZCTrItems()\sFile) = 0
			AddElement(gsZCTrFiles())
			gsZCTrFiles() = ZCTrItems()\sFile
		EndIf

		iRows(ZCTrItems()\sFile) + 1
		iTotal + 1
	Next

	ClearGadgetItems(iCmb)
	AddGadgetItem(iCmb, -1, "All files (" + Str(ListSize(gsZCTrFiles())) + ") - " + Str(iTotal) + " lines (slow to show when there are thousands)")

	ForEach gsZCTrFiles()

		If gsZCTrFiles() = ""
			AddGadgetItem(iCmb, -1, "(the unsaved source) - " + Str(iRows("")) + " lines")
		Else
			AddGadgetItem(iCmb, -1, GetFilePart(gsZCTrFiles()) + " - " + Str(iRows(gsZCTrFiles())) + " lines   (" + GetPathPart(gsZCTrFiles()) + ")")
		EndIf

	Next

	If FirstElement(gsZCTrFiles())		; the active file (read first)
		gsZCTrShowFile	= gsZCTrFiles()
		gbZCTrShowAll	= #False
		SetGadgetState(iCmb, 1)
	Else
		gbZCTrShowAll	= #True
		SetGadgetState(iCmb, 0)
	EndIf

	FreeMap(iRows())	; cleanup
EndProcedure

; [ZC-TrMark] the box round one line (1-based) of an editor; iLine 0 = take the box away
Procedure ZC_TR_MarkLine(iGadget.i, iLine.i)
	Protected iStart.i, iEnd.i

	If iZCTrMarkGadget And IsGadget(iZCTrMarkGadget)		; the old box, wherever it was
		ScintillaSendMessage(iZCTrMarkGadget, #SCI_SETINDICATORCURRENT, #ZC_TR_Indicator, 0)
		ScintillaSendMessage(iZCTrMarkGadget, #SCI_INDICATORCLEARRANGE, 0, ScintillaSendMessage(iZCTrMarkGadget, #SCI_GETLENGTH, 0, 0))
	EndIf

	iZCTrMarkGadget = 0

	If iGadget = 0 Or iLine < 1
		ProcedureReturn
	EndIf

	ScintillaSendMessage(iGadget, #SCI_INDICSETSTYLE,	#ZC_TR_Indicator, 7)					; 7 = INDIC_ROUNDBOX
	ScintillaSendMessage(iGadget, #SCI_INDICSETFORE,	#ZC_TR_Indicator, RGB(60, 200, 255))	; light blue (the trace box is orange)
	ScintillaSendMessage(iGadget, 2523,					#ZC_TR_Indicator, 40)					; SCI_INDICSETALPHA: the fill, faint
	ScintillaSendMessage(iGadget, 2558,					#ZC_TR_Indicator, 255)					; SCI_INDICSETOUTLINEALPHA: the frame, solid
	ScintillaSendMessage(iGadget, #SCI_SETINDICATORCURRENT, #ZC_TR_Indicator, 0)

	iStart	= ScintillaSendMessage(iGadget, #SCI_GETLINEINDENTPOSITION, iLine - 1, 0)
	iEnd	= ScintillaSendMessage(iGadget, #SCI_GETLINEENDPOSITION, iLine - 1, 0)

	If iEnd <= iStart				; an empty line: still something to see
		iStart	= ScintillaSendMessage(iGadget, #SCI_POSITIONFROMLINE, iLine - 1, 0)
		iEnd	= iStart + 1
	EndIf

	ScintillaSendMessage(iGadget, #SCI_INDICATORFILLRANGE, iStart, iEnd - iStart)
	ScintillaSendMessage(iGadget, #SCI_GOTOPOS, iStart, 0)		; the cursor to the start of the text, nothing selected
	iZCTrMarkGadget = iGadget
EndProcedure

; [ZC-TrScript] moved up here: used by bZC_TR_TickByScript() below
; "French (fr)" -> "French" / "fr" (a language typed in without brackets is used for both)
Procedure.s sZC_TR_LangName(sLang.s)
	If FindString(sLang, " (")
		ProcedureReturn Trim(Left(sLang, FindString(sLang, " (") - 1))
	EndIf

	ProcedureReturn Trim(sLang)
EndProcedure

Procedure.s sZC_TR_LangCode(sLang.s)
	Protected iOpen.i = FindString(sLang, "("), iClose.i = FindString(sLang, ")")

	If iOpen And iClose > iOpen
		ProcedureReturn Trim(Mid(sLang, iOpen + 1, iClose - iOpen - 1))
	EndIf

	ProcedureReturn Trim(sLang)
EndProcedure

; [ZC-TrScript] the alphabet of a language code: 0 = Latin letters (no filter), else one of these
Procedure.i iZC_TR_Script(sCode.s)
	Select LCase(Left(sCode, 2))
		Case "ru", "uk", "bg", "sr", "mk", "be", "kk"	: ProcedureReturn 1		; Cyrillic
		Case "el"										: ProcedureReturn 2		; Greek
		Case "zh"										: ProcedureReturn 3		; Chinese (Han)
		Case "ja"										: ProcedureReturn 4		; Japanese (kana + Han)
		Case "ko"										: ProcedureReturn 5		; Korean (Hangul)
		Case "ar", "fa", "ur"							: ProcedureReturn 6		; Arabic
		Case "he", "iw"									: ProcedureReturn 7		; Hebrew
		Case "hi", "mr", "ne"							: ProcedureReturn 8		; Devanagari
		Case "th"										: ProcedureReturn 9		; Thai
	EndSelect

	ProcedureReturn 0
EndProcedure

; [ZC-TrScript] does the text have a letter of that alphabet?
Procedure.b bZC_TR_InScript(sText.s, iScript.i)	; [ZC-RetType] .b - a yes/no answer, to match the b prefix (was .i)
	Protected iPos.i, iC.i

	For iPos = 1 To Len(sText)
		iC = Asc(Mid(sText, iPos, 1))

		Select iScript
			Case 1 : If iC >= $0400 And iC <= $04FF : ProcedureReturn #True : EndIf
			Case 2 : If iC >= $0370 And iC <= $03FF : ProcedureReturn #True : EndIf
			Case 3 : If (iC >= $4E00 And iC <= $9FFF) Or (iC >= $3400 And iC <= $4DBF) : ProcedureReturn #True : EndIf
			Case 4 : If (iC >= $3040 And iC <= $30FF) Or (iC >= $4E00 And iC <= $9FFF) : ProcedureReturn #True : EndIf
			Case 5 : If (iC >= $AC00 And iC <= $D7AF) Or (iC >= $1100 And iC <= $11FF) : ProcedureReturn #True : EndIf
			Case 6 : If iC >= $0600 And iC <= $06FF : ProcedureReturn #True : EndIf
			Case 7 : If iC >= $0590 And iC <= $05FF : ProcedureReturn #True : EndIf
			Case 8 : If iC >= $0900 And iC <= $097F : ProcedureReturn #True : EndIf
			Case 9 : If iC >= $0E00 And iC <= $0E7F : ProcedureReturn #True : EndIf
		EndSelect

	Next

	ProcedureReturn #False
EndProcedure

; [ZC-TrScript] From set to a language with its own letters: only the lines with those letters ticked.
; #False (nothing changed) for languages written in Latin letters.
Procedure.b bZC_TR_TickByScript(iDlg.i, iList.i)	; [ZC-RetType] .b - a yes/no answer, to match the b prefix (was .i)
	Protected sFrom.s = GetGadgetText(DialogGadget(iDlg, "CmbFrom")), iScript.i, iRow.i, *Item.ZC_TrItem, iTicked.i

	iScript = iZC_TR_Script(sZC_TR_LangCode(sFrom))

	If iScript = 0
		ProcedureReturn #False
	EndIf

	For iRow = 0 To CountGadgetItems(iList) - 1
		*Item = GetGadgetItemData(iList, iRow)

		If *Item And bZC_TR_InScript(*Item\sText, iScript)
			SetGadgetItemState(iList, iRow, #PB_ListIcon_Checked)
			iTicked + 1
		Else
			SetGadgetItemState(iList, iRow, 0)
		EndIf

	Next

	SetGadgetText(DialogGadget(iDlg, "TxtState"), Str(iTicked) + " line(s) with " + sZC_TR_LangName(sFrom) + " letters ticked, the rest unticked.")
	ProcedureReturn #True
EndProcedure

; --------------------------------------------------------------------------------------------
; [ZC-Translate2] Translating
; --------------------------------------------------------------------------------------------

Procedure ZC_TR_LoadSettings()
	If OpenPreferences(sZC_SettingsPath() + "ZC_Translate.prefs")	; [ZC-Portable] beside the preferences (was PureBasicConfigPath())
		sZCTrFrom	= ReadPreferenceString("From",		sZCTrFrom)
		sZCTrTo		= ReadPreferenceString("To",		sZCTrTo)
		iZCTrSite	= ReadPreferenceInteger("Site",		iZCTrSite)	; [ZC-TrSites] was Address / Model (the local AI)
		ClosePreferences()
	EndIf
EndProcedure

Procedure ZC_TR_SaveSettings()
	If CreatePreferences(sZC_SettingsPath() + "ZC_Translate.prefs")	; [ZC-Portable] beside the preferences (was PureBasicConfigPath())
		WritePreferenceString("From",		sZCTrFrom)
		WritePreferenceString("To",			sZCTrTo)
		WritePreferenceInteger("Site",		iZCTrSite)	; [ZC-TrSites]
		ClosePreferences()
	EndIf
EndProcedure

; the ticked lines iFirst .. iFirst + iCount - 1 (0-based), numbered "[n] text" with n counted over all ticked lines
Procedure.s sZC_TR_Numbered(iFirst.i, iCount.i)
	Protected sOut.s, iIndex.i

	ForEach *ZCTrTicked()

		If iIndex >= iFirst And iIndex < iFirst + iCount
			sOut + "[" + Str(iIndex + 1) + "] " + *ZCTrTicked()\sText + #LF$
		EndIf

		iIndex + 1
	Next

	ProcedureReturn sOut
EndProcedure

; [ZC-TrMarkers] changed - the translation back by its [n] markers, wherever they are: one per line (Google), all
; on one line (FreeTranslations.org) or two joined (Google, now and then). The text up to the next marker belongs to
; the number before it. A marker counts only when its number is higher than the last one (and not far past it), so a
; "[3]" inside a translated line (an array in a comment) isn't taken for one. A <think> ... </think> block is skipped.
; Was: line by line, "[12] text" / "12. text" at the start of a line only. Returns how many lines were matched.
Procedure.i iZC_TR_ReadNumbered(sText.s)
	Protected iPos.i = 1, iLen.i, iEnd.i, iNum.i, iLast.i, iTextStart.i, iFound.i, iThink.i, iMax.i

	iThink = FindString(sText, "</think>")

	If iThink
		sText = Mid(sText, iThink + 8)
	EndIf

	sText	= ReplaceString(sText, #CR$, "")
	iLen	= Len(sText)
	iMax	= ListSize(*ZCTrTicked())

	Repeat
		iPos = FindString(sText, "[", iPos)

		If iPos = 0
			Break
		EndIf

		iEnd = iPos + 1

		While iEnd <= iLen And FindString("0123456789", Mid(sText, iEnd, 1))
			iEnd + 1
		Wend

		iNum = 0

		If iEnd > iPos + 1 And Mid(sText, iEnd, 1) = "]"
			iNum = Val(Mid(sText, iPos + 1, iEnd - iPos - 1))
		EndIf

		If iNum > iLast And iNum <= iMax And iNum <= iLast + 50 + Bool(iLast = 0) * iMax	; a real marker

			If iLast And iTextStart				; the text of the number before it
				SelectElement(*ZCTrTicked(), iLast - 1)
				*ZCTrTicked()\sNew = Trim(ReplaceString(Mid(sText, iTextStart, iPos - iTextStart), #LF$, " "), " ")	; spaces off, a tab kept (comments start with one)
				iFound + 1
			EndIf

			iLast		= iNum
			iTextStart	= iEnd + 1
			iPos		= iEnd + 1
		Else
			iPos + 1
		EndIf

	ForEver

	If iLast And iTextStart						; the last one: to the end of the text
		SelectElement(*ZCTrTicked(), iLast - 1)
		*ZCTrTicked()\sNew = Trim(ReplaceString(Mid(sText, iTextStart), #LF$, " "), " ")
		iFound + 1
	EndIf

	ProcedureReturn iFound
EndProcedure

; [ZC-TrParts] changed - "Copy + open browser": the next part of the numbered lines (up to #ZC_TR_PartChars characters)
; on the clipboard; for the first part Google Translate is opened too (with the text in the address when it is
; short). Pressed again, the next part, until all have gone. The clipboard is read back to make sure it took.
Procedure ZC_TR_Browser(iDlg.i, iBtn.i)
	Protected sText.s, sLine.s, sUrl.s, sEncoded.s, iIndex.i, iFirst.i, iLast.i, iParts.i, iPart.i, iChars.i
	Protected iSize.i, iLimit.i = #ZC_TR_PartChars		; [ZC-TrSites] a part's size: characters, or words for FreeTranslations

	If iZCTrSite = 1
		iLimit = #ZC_TR_PartWords
	EndIf

	If iZCTrPart >= ListSize(*ZCTrTicked())
		iZCTrPart = 0
	EndIf

	; how many parts there are, and which one this is (for the button and the message)
	ForEach *ZCTrTicked()
		sLine = "[" + Str(iIndex + 1) + "] " + *ZCTrTicked()\sText + #LF$

		If iZCTrSite = 1		; [ZC-TrSites] words: the number counts as one
			iSize = CountString(ReplaceString(Trim(sLine), #LF$, ""), " ") + 1
		Else
			iSize = Len(sLine)
		EndIf

		If iChars = 0 Or iChars + iSize > iLimit
			iParts + 1
			iChars = 0
		EndIf

		iChars + iSize

		If iIndex = iZCTrPart
			iPart = iParts
		EndIf

		If iIndex >= iZCTrPart And iPart = iParts		; this part's lines
			sText + sLine
			iLast = iIndex
		EndIf

		iIndex + 1
	Next

	iFirst		= iZCTrPart
	iZCTrPart	= iLast + 1

	If sText = ""
		SetGadgetText(DialogGadget(iDlg, "TxtState"), "Nothing to copy - are the ticked lines empty?")
		ProcedureReturn
	EndIf

	SetClipboardText(sText)

	If GetClipboardText() <> sText		; another program holding the clipboard can stop it
		SetGadgetText(DialogGadget(iDlg, "TxtState"), "The clipboard couldn't be set - is another program using it? Press the button again.")
		iZCTrPart = iFirst
		ProcedureReturn
	EndIf

	If iFirst = 0						; the first part: the translator opened
		If iZCTrSite = 1		; [ZC-TrSites] FreeTranslations.org: no API, the text is pasted into its page
			sUrl = "https://www.freetranslations.org/"
		Else
			sUrl		= "https://translate.google.com/?sl=" + sZC_TR_LangCode(sZCTrFrom) + "&tl=" + sZC_TR_LangCode(sZCTrTo) + "&op=translate"
			sEncoded	= ReplaceString(ReplaceString(ReplaceString(URLEncoder(sText), "&", "%26"), "#", "%23"), "+", "%2B")	; & # + would end / change the text

			If Len(sEncoded) <= #ZC_TR_UrlChars
				sUrl + "&text=" + sEncoded
			EndIf

		EndIf

		CompilerIf #CompileWindows
			RunProgram(sUrl)
		CompilerElseIf #CompileMac
			RunProgram("open", sUrl, "")
		CompilerElse
			RunProgram("xdg-open", sUrl, "")
		CompilerEndIf

	EndIf

	SetGadgetText(DialogGadget(iDlg, "TxtState"), "Part " + Str(iPart) + " of " + Str(iParts) + " (lines " + Str(iFirst + 1) + " - " + Str(iLast + 1) + ", " + Str(Len(sText)) + " characters, " + Str(CountString(sText, " ") + CountString(sText, #LF$)) + " words) is on the clipboard: paste it into the translator (Ctrl+V), copy the translation, then 'Paste the result'.")

	If iZCTrPart < ListSize(*ZCTrTicked())
		SetGadgetText(iBtn, "Copy part " + Str(iPart + 1) + " of " + Str(iParts))
	Else
		SetGadgetText(iBtn, "Copy + open browser")
		iZCTrPart = 0
	EndIf

EndProcedure

; From / To / the translator from the window
Procedure ZC_TR_ReadFields(iDlg.i)
	sZCTrFrom	= GetGadgetText(DialogGadget(iDlg, "CmbFrom"))
	sZCTrTo		= GetGadgetText(DialogGadget(iDlg, "CmbTo"))
	iZCTrSite	= GetGadgetState(DialogGadget(iDlg, "CmbSite"))	; [ZC-TrSites]

	If iZCTrSite < 0
		iZCTrSite = 0
	EndIf

EndProcedure


; --------------------------------------------------------------------------------------------
; [ZC-TrApply] Stage 3: the translations back into the files
; --------------------------------------------------------------------------------------------

; the token as it will be in the source: the translation in the item's own quotes / after its ;
Procedure.s sZC_TR_NewToken(*Item.ZC_TrItem)
	Protected sNew.s = *Item\sNew

	Select *Item\iKind
		Case #ZC_TR_String
			ProcedureReturn #DQUOTE$ + ReplaceString(sNew, #DQUOTE$, "'") + #DQUOTE$		; a " would end the string

		Case #ZC_TR_Escaped
			sNew = ReplaceString(sNew, "\" + #DQUOTE$, Chr(1))								; \" kept as it is,
			sNew = ReplaceString(sNew, #DQUOTE$, "\" + #DQUOTE$)							; a bare " escaped
			ProcedureReturn "~" + #DQUOTE$ + ReplaceString(sNew, Chr(1), "\" + #DQUOTE$) + #DQUOTE$
	EndSelect

	ProcedureReturn ";" + sNew
EndProcedure

; one file's text with its translations put in: a line at a time, the rightmost first, each only where the
; original is still there. iDone / iSkipped counted.
Structure ZC_TrApplyRef		; an item to put in, with its sort key (line and column)
	iKey.i
	*Item.ZC_TrItem
EndStructure

Procedure.s sZC_TR_ApplyToText(sText.s, sFile.s, *iDone.Integer, *iSkipped.Integer)
	Protected iCount.i, iLine.i, sOld.s, sNewToken.s, iCol.i, *Item.ZC_TrItem	; [ZC-TrFast] iPos, iEnd went
	Protected NewList lMine.ZC_TrApplyRef()
	Protected Dim aLine.s(0)

	ForEach ZCTrItems()

		If ZCTrItems()\sFile = sFile And ZCTrItems()\sNew <> "" And ZCTrItems()\bTick
			AddElement(lMine())
			lMine()\iKey	= ZCTrItems()\iLine * 1000000 + ZCTrItems()\iCol
			lMine()\Item	= @ZCTrItems()
		EndIf

	Next

	If ListSize(lMine()) = 0
		FreeList(lMine())
		FreeArray(aLine())
		ProcedureReturn sText
	EndIf

	; the lines (one pass; the CR stays at the end of its line)
	iCount = iZC_TR_SplitLines(sText, aLine())	; [ZC-TrFast] (was FindString / Mid per line)

	; the rightmost first in each line: from the end of the file backwards
	SortStructuredList(lMine(), #PB_Sort_Descending, OffsetOf(ZC_TrApplyRef\iKey), #PB_Integer)

	ForEach lMine()
		*Item	= lMine()\Item
		iLine	= *Item\iLine
		iCol	= *Item\iCol
		sOld	= *Item\sOriginal

		If iLine >= 1 And iLine <= iCount And Mid(aLine(iLine), iCol, Len(sOld)) = sOld
			sNewToken		= sZC_TR_NewToken(*Item)
			aLine(iLine)	= Left(aLine(iLine), iCol - 1) + sNewToken + Mid(aLine(iLine), iCol + Len(sOld))
			*Item\sOriginal	= sNewToken			; what is there now (so it isn't put in twice)
			*Item\sText		= *Item\sNew
			*Item\sNew		= ""
			*iDone\i + 1
		Else
			*iSkipped\i + 1						; changed since it was collected
		EndIf

	Next

	sText = sZC_TR_JoinLines(aLine(), iCount)	; [ZC-TrFast] in one go (was sText + #LF$ + ... per line)

	FreeArray(aLine())
	FreeList(lMine())
	ProcedureReturn sText
EndProcedure

; an open file: its whole text replaced in the editor as one Undo step (from its own buffer - see ZC_CS_ReplaceText()),
; the view kept where it was. No auto indent here: only the strings and comments changed.
Procedure ZC_TR_SetEditorText(*Source.SourceFile, sText.s)
	Protected iGadget.i = *Source\EditorGadget, iFirst.i, iPos.i, iFormat.i = #PB_UTF8, *pText

	If *Source\Parser\Encoding = 0
		iFormat = #PB_Ascii
	EndIf

	*pText = AllocateMemory(StringByteLength(sText, iFormat) + 1)

	If *pText = 0
		ProcedureReturn
	EndIf

	PokeS(*pText, sText, -1, iFormat)
	iFirst	= ScintillaSendMessage(iGadget, #SCI_GETFIRSTVISIBLELINE, 0, 0)
	iPos	= ScintillaSendMessage(iGadget, #SCI_GETCURRENTPOS, 0, 0)
	ScintillaSendMessage(iGadget, #SCI_BEGINUNDOACTION, 0, 0)
	ScintillaSendMessage(iGadget, #SCI_SETTARGETSTART, 0, 0)
	ScintillaSendMessage(iGadget, #SCI_SETTARGETEND, ScintillaSendMessage(iGadget, #SCI_GETLENGTH, 0, 0), 0)
	ScintillaSendMessage(iGadget, #SCI_REPLACETARGET, -1, *pText)
	ScintillaSendMessage(iGadget, #SCI_ENDUNDOACTION, 0, 0)
	FreeMemory(*pText)
	ScintillaSendMessage(iGadget, #SCI_GOTOPOS, iPos, 0)
	ScintillaSendMessage(iGadget, #SCI_SETFIRSTVISIBLELINE, iFirst, 0)
EndProcedure

; a closed file: kept as .bak, then written in the encoding it had (and its BOM, if it had one)
Procedure.b bZC_TR_WriteFile(sFile.s, sText.s)	; [ZC-RetType] .b - a yes/no answer, to match the b prefix (was .i)
	Protected iFile.i, iFormat.i = #PB_UTF8, bBom.i

	iFile = ReadFile(#PB_Any, sFile, #PB_File_SharedRead)

	If iFile
		iFormat = ReadStringFormat(iFile)
		bBom	= Bool(Loc(iFile) > 0)			; a BOM was there (ReadStringFormat() read past it)
		CloseFile(iFile)
	EndIf

	If iFormat <> #PB_Unicode And iFormat <> #PB_Ascii
		iFormat = #PB_UTF8
	EndIf

	If CopyFile(sFile, sFile + ".bak") = 0
		ProcedureReturn #False					; no copy, no write
	EndIf

	iFile = CreateFile(#PB_Any, sFile)

	If iFile = 0
		ProcedureReturn #False
	EndIf

	If bBom
		WriteStringFormat(iFile, iFormat)
	EndIf

	WriteString(iFile, sText, iFormat)
	CloseFile(iFile)
	ProcedureReturn #True
EndProcedure

; "Apply to files": every file with ticked, translated lines. Returns the message for the status line.
Procedure.s sZC_TR_ApplyAll()
	Protected NewMap mFiles.i(), sFile.s, *Keep = @FileList(), *Src.SourceFile, sText.s, iDone.i, iSkipped.i, iFiles.i, iFailed.i

	ForEach ZCTrItems()

		If ZCTrItems()\sNew <> "" And ZCTrItems()\bTick
			mFiles(ZCTrItems()\sFile) = 1
		EndIf

	Next

	ForEach mFiles()
		sFile	= MapKey(mFiles())
		*Src	= 0

		If sFile = ""
			*Src = *ActiveSource						; the unsaved active source it was collected from
		Else
			*Src = FindSourceFile(sFile)
		EndIf

		If *Keep
			ChangeCurrentElement(FileList(), *Keep)
		EndIf

		If *Src											; open in the IDE: in its editor, one Undo step
			sText = sZC_TR_ApplyToText(sZC_CS_EditorText(*Src), sFile, @iDone, @iSkipped)
			ZC_TR_SetEditorText(*Src, sText)
			iFiles + 1
		ElseIf FileSize(sFile) >= 0						; closed: on the disk, with a .bak copy
			sText = sZC_TR_ApplyToText(sZC_TR_FileText(sFile), sFile, @iDone, @iSkipped)

			If bZC_TR_WriteFile(sFile, sText)
				iFiles + 1
			Else
				iFailed + 1
			EndIf

		Else
			iFailed + 1
		EndIf

	Next

	FreeMap(mFiles())

	sText = Str(iDone) + " translation(s) put into " + Str(iFiles) + " file(s)."

	If iSkipped
		sText + "  " + Str(iSkipped) + " skipped (the line had changed since it was collected)."
	EndIf

	If iFailed
		sText + "  " + Str(iFailed) + " file(s) couldn't be written."
	EndIf

	ProcedureReturn sText + "  Open files: Ctrl+Z takes it back; closed files: Name.bak."
EndProcedure

; Tools > Translate Strings and Comments
Procedure ZC_TranslateTool()
	Protected iXml.i, iDlg.i, iWin.i, iList.i, iEvent.i, iGadget.i, bDone.b, iRow.i, *Item.ZC_TrItem, iIndex.i, sNew.s
	Protected iBtnAll.i, iBtnNone.i, iBtnStrings.i, iBtnComments.i, iBtnEdit.i, iBtnClose.i
	Protected iBtnBrowser.i, iBtnPaste.i, iBtnClear.i, iCmbFrom.i, iCmbTo.i, iCmbSite.i, iFound.i, iBtnApply.i, iToApply.i, iApplyFiles.i	; [ZC-TrApply] + iBtnApply ...
	Protected iCmbFile.i, iFileIdx.i	; [ZC-TrFile]

	If *ActiveSource = 0 Or *ActiveSource = *ProjectInfo Or *ActiveSource\IsCode = #False
		ProcedureReturn
	EndIf

	; [ZC-TrTime] changed 24/11/2026 - timers in every build (was [ZC-TrFast]: the Debug output of a debug build only)
	Protected qZCTrT.q, qTotal.q, qCollect.q, qFill.q, qScript.q, qInfo.q, qShow.q, sTimes.s
	qTotal	= ElapsedMilliseconds()
	qZCTrT	= qTotal

	CompilerIf #CompileWindows	; [ZC-TrHidden] a busy cursor while the window is got ready
		SetCursor_(LoadCursor_(0, #IDC_WAIT))
	CompilerEndIf

	ZC_TR_Collect()
	qCollect = ElapsedMilliseconds() - qZCTrT	; [ZC-TrTime]

	If ListSize(ZCTrItems()) = 0
		ChangeStatus("Translate: no strings or comments found", 4000)
		ProcedureReturn
	EndIf

	iXml = iZC_DlgLang_CatchXML(#PB_Any, ?ZCTrXmlStart, ?ZCTrXmlEnd - ?ZCTrXmlStart)	; [ZC-DlgLang] was CatchXML(): the texts in the IDE's language

	If iXml = 0 Or XMLStatus(iXml) <> #PB_XML_Success

		If iXml
			FreeXML(iXml)
		EndIf

		ProcedureReturn
	EndIf

	iDlg = CreateDialog(#PB_Any)

	If iDlg = 0 Or OpenXMLDialog(iDlg, iXml, "trlist", #PB_Ignore, #PB_Ignore, #PB_Ignore, #PB_Ignore, WindowID(#WINDOW_Main)) = 0

		If iDlg
			FreeDialog(iDlg)
		EndIf

		FreeXML(iXml)
		ProcedureReturn
	EndIf

	iWin			= DialogWindow(iDlg)
	SetWindowTitle(iWin, GetWindowTitle(iWin) + #ZC_TR_TitleTail$)	; [ZC-VerTitle]
	iList			= DialogGadget(iDlg, "LstItems")
	iBtnAll			= DialogGadget(iDlg, "BtnAll")
	iBtnNone		= DialogGadget(iDlg, "BtnNone")
	iBtnStrings		= DialogGadget(iDlg, "BtnStrings")
	iBtnComments	= DialogGadget(iDlg, "BtnComments")
	iBtnEdit		= DialogGadget(iDlg, "BtnEdit")
	iBtnClose		= DialogGadget(iDlg, "BtnClose")
	iBtnBrowser		= DialogGadget(iDlg, "BtnBrowser")
	iBtnPaste		= DialogGadget(iDlg, "BtnPaste")
	iBtnClear		= DialogGadget(iDlg, "BtnClear")
	iBtnApply		= DialogGadget(iDlg, "BtnApply")		; [ZC-TrApply]
	iCmbFrom		= DialogGadget(iDlg, "CmbFrom")
	iCmbTo			= DialogGadget(iDlg, "CmbTo")
	iCmbSite		= DialogGadget(iDlg, "CmbSite")		; [ZC-TrSites]
	iCmbFile		= DialogGadget(iDlg, "CmbFile")		; [ZC-TrFile]
	giZCTrPrev		= DialogGadget(iDlg, "BtnPrev")		; [ZC-TrPages]
	giZCTrNext		= DialogGadget(iDlg, "BtnNext")
	giZCTrPageTxt	= DialogGadget(iDlg, "TxtPage")
	giZCTrPage		= 0
	ZC_TR_FileChoices(iCmbFile)							; [ZC-TrFile] the active file shown to start with
	GadgetToolTip(iCmbFile, "Which file's strings and comments the list shows (the ticks of the others are kept)")

	SetGadgetItemText(iList, -1, "Text", 0)
	SetGadgetItemAttribute(iList, -1, #PB_ListIcon_ColumnWidth, DesktopScaledX(380), 0)
	AddGadgetColumn(iList, 1, "Kind",			DesktopScaledX(70))
	AddGadgetColumn(iList, 2, "File",			DesktopScaledX(140))
	AddGadgetColumn(iList, 3, "Line",			DesktopScaledX(50))
	AddGadgetColumn(iList, 4, "Translation",	DesktopScaledX(380))

	; [ZC-Translate2] the languages, the address and the model as last time
	ZC_TR_LoadSettings()
	AddGadgetItem(iCmbFrom, -1, "Auto (auto)")

	For iIndex = 1 To CountString(#ZC_TR_Languages$, "|") + 1
		AddGadgetItem(iCmbFrom,	-1, StringField(#ZC_TR_Languages$, iIndex, "|"))
		AddGadgetItem(iCmbTo,	-1, StringField(#ZC_TR_Languages$, iIndex, "|"))
	Next

	SetGadgetText(iCmbFrom,								sZCTrFrom)
	SetGadgetText(iCmbTo,								sZCTrTo)
	AddGadgetItem(iCmbSite, -1, "Google Translate  (parts of 4500 characters)")	; [ZC-TrSites]
	AddGadgetItem(iCmbSite, -1, "FreeTranslations.org  (parts of 100 words)")
	SetGadgetState(iCmbSite, iZCTrSite)
	GadgetToolTip(iBtnBrowser,	"The ticked lines, numbered, to the clipboard; Google Translate opens in the browser")
	GadgetToolTip(iBtnPaste,	"The translated lines from the clipboard, matched up by their numbers")
	AddKeyboardShortcut(iWin, #PB_Shortcut_Escape, 1)

	qZCTrT = ElapsedMilliseconds()			; [ZC-TrTime]
	ZC_TR_FillList(iList)
	qFill	= ElapsedMilliseconds() - qZCTrT	; [ZC-TrTime]
	qZCTrT	= ElapsedMilliseconds()
	bZC_TR_TickByScript(iDlg, iList)		; [ZC-TrScript] From a language with its own letters (as last time): those lines
	qScript	= ElapsedMilliseconds() - qZCTrT	; [ZC-TrTime]
	qZCTrT	= ElapsedMilliseconds()
	ZC_TR_ShowInfo(iDlg, iList)
	qInfo	= ElapsedMilliseconds() - qZCTrT	; [ZC-TrTime]
	qZCTrT	= ElapsedMilliseconds()
	RefreshDialog(iDlg)
	ResizeWindow(iWin, #PB_Ignore, #PB_Ignore, DesktopScaledX(1100), DesktopScaledY(700))
	HideWindow(iWin, #False, #PB_Window_WindowCentered)	; [ZC-TrHidden] shown now, complete (hidden until here - ZC_Translate.xml)
	DisableWindow(#WINDOW_Main, #True)

	CompilerIf #CompileWindows	; [ZC-TrHidden] the normal cursor back
		SetCursor_(LoadCursor_(0, #IDC_ARROW))
	CompilerEndIf

	qShow	= ElapsedMilliseconds() - qZCTrT	; [ZC-TrTime]

	; [ZC-TrTime] added 24/11/2026 - how long each step took, in the window's bottom line and the status bar
	sTimes = "Timing: " + Str(ElapsedMilliseconds() - qTotal) + " ms in all - collect " + Str(qCollect) + " (text " + Str(qZCTrTimeText) + ", split " + Str(qZCTrTimeSplit) + ", find strings " + Str(qZCTrTimeTok) + "), list " + Str(qFill) + " (rows " + Str(qZCTrTimeRows) + ", ticks " + Str(qZCTrTimeTicks) + ", " + Str(CountGadgetItems(iList)) + " shown), by alphabet " + Str(qScript) + ", info " + Str(qInfo) + ", show " + Str(qShow) + "  (" + Str(ListSize(ZCTrItems())) + " rows, " + Str(iZCTrFiles) + " file(s))"
	SetGadgetText(DialogGadget(iDlg, "TxtState"), sTimes)
	ChangeStatus(sTimes, 30000)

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
				iGadget = EventGadget()

				Select iGadget
					Case iBtnAll, iBtnNone, iBtnStrings, iBtnComments

						; [ZC-TrPages] every line shown (all pages), then the rows in the list
						ForEach ZCTrItems()

							If bZC_TR_Shown(@ZCTrItems())
								ZCTrItems()\bTick = Bool(iGadget = iBtnAll Or (iGadget = iBtnStrings And ZCTrItems()\iKind <> #ZC_TR_Comment) Or (iGadget = iBtnComments And ZCTrItems()\iKind = #ZC_TR_Comment))
							EndIf

						Next

						For iRow = 0 To CountGadgetItems(iList) - 1
							*Item = GetGadgetItemData(iList, iRow)

							If iGadget = iBtnAll Or (iGadget = iBtnStrings And *Item\iKind <> #ZC_TR_Comment) Or (iGadget = iBtnComments And *Item\iKind = #ZC_TR_Comment)
								SetGadgetItemState(iList, iRow, #PB_ListIcon_Checked)
							Else
								SetGadgetItemState(iList, iRow, 0)
							EndIf

						Next

						ZC_TR_ShowInfo(iDlg, iList)

					Case iList

						If EventType() = #PB_EventType_LeftDoubleClick And GetGadgetState(iList) >= 0
							*Item = GetGadgetItemData(iList, GetGadgetState(iList))

							If *Item And *Item\sFile <> ""
								LoadSourceFile(*Item\sFile)			; opens it, or shows it when it is open already
								ChangeActiveLine(*Item\iLine, -5)

								If *ActiveSource						; [ZC-TrMark] a box round the line, nothing selected
									ZC_TR_MarkLine(*ActiveSource\EditorGadget, *Item\iLine)
								EndIf

							EndIf

						ElseIf EventType() = #PB_EventType_Change Or EventType() = #PB_EventType_LeftClick
							ZC_TR_ShowInfo(iDlg, iList)			; a tick changed
						EndIf

					Case iCmbFrom		; [ZC-TrScript] a From language with its own letters picked: its lines ticked

						If EventType() = #PB_EventType_Change And bZC_TR_TickByScript(iDlg, iList)
							ZC_TR_ShowInfo(iDlg, iList)
						EndIf

					Case iBtnEdit		; [ZC-Translate2] one translation by hand

						If GetGadgetState(iList) >= 0
							*Item = GetGadgetItemData(iList, GetGadgetState(iList))
							sNew  = InputRequester("Translation", *Item\sText, *Item\sNew)

							If sNew <> "" Or *Item\sNew = ""
								*Item\sNew = sNew
							EndIf

							SetGadgetItemText(iList, GetGadgetState(iList), *Item\sNew, 4)
							ZC_TR_ShowInfo(iDlg, iList)
						EndIf

					Case iBtnBrowser			; [ZC-Translate2]
						ZC_TR_ReadFields(iDlg)
						ZC_TR_ReadTicks(iList)

						If ListSize(*ZCTrTicked()) = 0
							SetGadgetText(DialogGadget(iDlg, "TxtState"), "Nothing is ticked.")
						Else
							ZC_TR_Browser(iDlg, iBtnBrowser)	; [ZC-TrParts] the next part each press
						EndIf

					Case iCmbFile				; [ZC-TrFile] added 24/11/2026 - another file shown (its lines' ticks are kept)

						If EventType() = #PB_EventType_Change
							ZC_TR_ShowInfo(iDlg, iList)		; the ticks shown now into their lines first
							iFileIdx = GetGadgetState(iCmbFile)

							If iFileIdx <= 0
								gbZCTrShowAll = #True
							ElseIf SelectElement(gsZCTrFiles(), iFileIdx - 1)
								gbZCTrShowAll	= #False
								gsZCTrShowFile	= gsZCTrFiles()
							EndIf

							iZCTrPart = 0						; [ZC-TrParts] the browser starts from part 1 again
							SetGadgetText(iBtnBrowser, "Copy + open browser")
							giZCTrPage = 0						; [ZC-TrPages] its first page
							qZCTrT = ElapsedMilliseconds()
							ZC_TR_FillList(iList)
							ZC_TR_ShowInfo(iDlg, iList)
							SetGadgetText(DialogGadget(iDlg, "TxtState"), Str(CountGadgetItems(iList)) + " line(s) shown in " + Str(ElapsedMilliseconds() - qZCTrT) + " ms (rows " + Str(qZCTrTimeRows) + ", ticks " + Str(qZCTrTimeTicks) + ")")
						EndIf

					Case giZCTrPrev, giZCTrNext		; [ZC-TrPages] added 25/11/2026 - the page before / after (the ticks shown kept first)
						ZC_TR_KeepTicks(iList)

						If iGadget = giZCTrPrev
							giZCTrPage - 1
						Else
							giZCTrPage + 1
						EndIf

						ZC_TR_FillList(iList)
						ZC_TR_ShowInfo(iDlg, iList)

					Case iCmbSite				; [ZC-TrSites] another translator: its parts start from 1 again
						iZCTrPart = 0
						SetGadgetText(iBtnBrowser, "Copy + open browser")

					Case iBtnPaste		; [ZC-Translate2] the browser's translation back
						ZC_TR_ReadTicks(iList)
						iFound = iZC_TR_ReadNumbered(GetClipboardText())
						ZC_TR_ShowTranslations(iList)
						ZC_TR_ShowInfo(iDlg, iList)

						If iFound
							SetGadgetText(DialogGadget(iDlg, "TxtState"), Str(iFound) + " of " + Str(ListSize(*ZCTrTicked())) + " line(s) matched up. Check them in the Translation column.")
						Else
							SetGadgetText(DialogGadget(iDlg, "TxtState"), "No numbered lines ([1] ...) on the clipboard - copy the whole translation first.")
						EndIf

					Case iBtnApply		; [ZC-TrApply] the translations into the files, after a yes
						ZC_TR_ReadTicks(iList)
						iToApply = 0

						ForEach ZCTrItems()

							If ZCTrItems()\sNew <> "" And ZCTrItems()\bTick
								iToApply + 1
							EndIf

						Next

						If iToApply = 0
							SetGadgetText(DialogGadget(iDlg, "TxtState"), "No ticked line has a translation yet.")
						ElseIf MessageRequester("Apply to files", "Put " + Str(iToApply) + " translation(s) into the source?" + #LF$ + #LF$ + "Open files are changed in the editor as one Undo step (Ctrl+Z takes it back)." + #LF$ + "Closed files are written, with the old one kept as Name.bak.", #PB_MessageRequester_YesNo | #PB_MessageRequester_Info) = #PB_MessageRequester_Yes
							SetGadgetText(DialogGadget(iDlg, "TxtState"), sZC_TR_ApplyAll())
							ZC_TR_FillList(iList)				; the texts as they are now, the Translation column empty
							ZC_TR_ShowInfo(iDlg, iList)
						EndIf

					Case iBtnClear
						iZCTrPart = 0							; [ZC-TrParts] the browser starts from part 1 again
						SetGadgetText(iBtnBrowser, "Copy + open browser")

						ForEach ZCTrItems()
							ZCTrItems()\sNew = ""
						Next

						ZC_TR_ShowTranslations(iList)
						ZC_TR_ShowInfo(iDlg, iList)
						SetGadgetText(DialogGadget(iDlg, "TxtState"), "")

					Case iBtnClose
						bDone = #True

				EndSelect

		EndSelect

	Until bDone

	ZC_TR_MarkLine(0, 0)		; [ZC-TrMark] the box goes when the window closes
	ZC_TR_ReadFields(iDlg)
	ZC_TR_SaveSettings()
	ZC_TR_ReadTicks(iList)		; kept for stage 3
	DisableWindow(#WINDOW_Main, #False)
	FreeDialog(iDlg)
	FreeXML(iXml)
	SetActiveWindow(#WINDOW_Main)

	If *ActiveSource
		SetActiveGadget(*ActiveSource\EditorGadget)
	EndIf

EndProcedure

DataSection
	ZCTrXmlStart:
	IncludeBinary #PB_Compiler_FilePath + "ZC_Translate.xml"	; [ZC-Translate]
	ZCTrXmlEnd:
EndDataSection
