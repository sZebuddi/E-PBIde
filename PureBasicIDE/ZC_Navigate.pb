; --------------------------------------------------------------------------------------------
;  [ZC-Licence] Copyright (c) 2026 Zeb (github.com/sZebuddi). Written by Zeb & Claude.
;  Part of an unofficial modified PureBasic IDE. Licensed under the GNU GPL v3 -
;  see LICENSE in the project root. Not made or supported by Fantaisie Software.
;  [ZC-Credit] Extra term (GPL v3 s.7b): keep the Zeb & Claude credit - see ZC-NOTICE.txt.
; --------------------------------------------------------------------------------------------
;  [ZC-Navigate] New file - added by Zeb & Claude, 2026-11-24
;  Last updated : 22/12/2026 UK   (version 17 [ZC-RenameScope] + [ZC-RenameRescan] each renamed file read again at once; Rename Symbol: one window - the new name, All files / This file only, and the files it changes with a tick box each);  11/12/2026 UK   (version 15 [ZC-LogSame] the References tab's background as the other tabs');  09/12/2026 UK   ([ZC-ModernSpace] References rows 24 px in the modern look);  04/12/2026 11:50 UK   (version 14 [ZC-DollarToS] Rename Symbol: Folder$ -> sFolder (no $) makes it sFolder.s where
;                 it is declared (or first written) and plain sFolder everywhere else - it stays a string);  28/11/2026 21:25 UK   (version 13 [ZC-LiveLen2] a Global ending in $ has its $ coloured too);  28/11/2026 21:15 UK   (version 12 [ZC-LiveLen] a Global is coloured to the end of its name as written now (a renamed, longer name was coloured to its old length));  26/11/2026 07:46 UK   (version 11 [ZC-Lang4] its texts in the IDE's language);  25/11/2026 09:14 UK   ([ZC-DlgLang] version 10 the window's texts in the IDE's language);  25/11/2026 07:56 UK   (version 9 [ZC-NavKeyword] right-click on a PureBasic keyword (Wend, If ...): Go to
;                 Definition, Peek, References, Rename, Watchlist greyed out; Structure Viewer only for a structure, interface or
;                 constant the viewer has);  25/11/2026 07:52 UK   (version 8 [ZC-ScopeColour] global variables in gold wherever they are used (not
;                 where a procedure has its own of the name; Shared ones are) - the lines on screen);  25/11/2026 07:48 UK   (version 7 [ZC-Lens] how often each procedure is used, at the end of its
;                 Procedure line, grey: "used 5 times" / "not used" - on save and Ctrl+Alt+L);  25/11/2026 03:45 UK   (version 6 [ZC-SnipSave] Save Selection as Snippet in the right-click menu
;                 (greyed out with nothing selected));  25/11/2026 02:10 UK   (version 5 [ZC-Extract] Extract Procedure in the right-click menu (greyed out
;                 with nothing selected));  25/11/2026 01:30 UK   (version 4 [ZC-LintFix] Rename Symbol can be given the new name to offer (a Linter fix));
;                 25/11/2026 00:52 UK   (version 3 [ZC-NavNoHelp] Help taken out of the right-click menu - easy to click by
;                 mistake; F1 gives Help for the word at the cursor);  24/11/2026 23:49 UK   (version 2 [ZC-NavMenu] the editor's right-click menu acts on the word under the mouse and
;                 says which in its items ("Go to Definition  'OpenMain'"): + Peek Definition (Alt+F12: the definition in a tip
;                 beside it, click the tip to go there, Esc closes it), Highlight All (Ctrl+Alt+H: every copy in the file and on
;                 the minimap, again to clear), Find in Files, Help, and a More menu: Flow Chart from here, Structure Viewer,
;                 Add to Watchlist / Show in Variable Panel (while debugging), Open Included File, Copy Name, Search the
;                 PureBasic Forum);  24/11/2026 23:32 UK   (version 1)
;
;  Finding your way round the code, the way the big IDEs do it (Edit menu, the editor's right-click menu, the
;  Command Palette; the keys can be changed in Preferences > Shortcuts):
;
;    Go to Definition		Ctrl+F12		where the name under the cursor is made: a variable's Global / Protected /
;											Define / Dim / NewList ... line (or the procedure's parameter), a constant's
;											#Name = ... or Enumeration line, a procedure, macro, structure, interface,
;											prototype or label. In any file: the open ones, the project's, every
;											included one. On the definition itself: Find All References instead.
;    Find All References		Shift+F12		every place the name is used, in the References tab beside Log / Linter /
;											Console; double-click a row to go there. A variable made inside a procedure
;											is looked for in that procedure only; a global one everywhere except in
;											procedures that make their own of the same name. Not in strings or comments.
;    Rename Symbol			Ctrl+Alt+R		renames it in every one of those places, as one Undo step per file. Files that
;											aren't open are opened (not saved), so you can look and Ctrl+Z if need be.
;    Go Back / Go Forward		Alt+Left / Alt+Right	back to where you were before a jump (and forward again)
;    Go to Symbol				Ctrl+Alt+T		type part of a name: every procedure, macro, structure, interface, prototype,
;											constant, label and global in the project; Enter goes there
;
;  The files searched are the ones Ctrl+double-click on a procedure already searches ([ZC-JumpAnyFile],
;  ZC_BuildTargets() in ProcedureBrowser.pb): the active source, the project's files, the other open sources, and every
;  file they include, scanned with the IDE's own parser (closed files are scanned once and kept until they change).
;
;  Window: ZC_Navigate.xml (Go to Symbol - PB Dialog library, IncludeBinary + CatchXML).
;  Also changed for this: ZC_Features.pb (#ZC_Navigate), Common.pb (menu items, gadgets), ShortcutManagement.pb (the
;  keys), Language.pb (the menu texts), UserInterface.pb (menus, their Cases, the References tab, right-click position),
;  PureBasic.pb (Declares, include, #ZC_LogTab_Refs, cleanup), ZC_LogTabs.pb (its layout), ZC_Version.pbi.
; --------------------------------------------------------------------------------------------

; what kind of name it is
#ZC_Nav_KindVar		= 1		; a variable, array, list or map
#ZC_Nav_KindConst	= 2		; #Constant
#ZC_Nav_KindProc	= 3		; procedure, macro, declare, import (called with brackets)
#ZC_Nav_KindText	= 4		; anything else (structure, interface, prototype, label, module): found as a whole word

#ZC_Nav_MaxBack		= 50	; how many places Go Back remembers
#ZC_Nav_MaxSymbols	= 400	; how many rows Go to Symbol shows at most

; a place in a file: where to come back to (Go Back / Go Forward)
Structure ZC_NavSpot
	*Source.SourceFile		; the open source it was in (checked before use: it may have been closed)
	sFile.s					; its file name, to open it again ("" = never saved)
	iPos.i					; the editor position (bytes)
EndStructure

; one place a name was found (a reference, a definition or a symbol)
Structure ZC_NavRef
	*Source.SourceFile		; the open source it is in (0 = a file not open)
	sFile.s					; its file name
	iLine.i					; 0 based
	iPos.i					; byte column in the line (as Scintilla counts)
	iLen.i					; byte length of the name
	sName.s					; the name as written there (Go to Symbol)
	sKind.s					; "Procedure", "Structure" ... (Go to Symbol)
	sText.s					; the line's text, trimmed (the References tab)
	sSort.s					; what Go to Symbol sorts by
EndStructure

; a procedure's lines in one file
Structure ZC_NavRange
	iFirst.i				; the Procedure line, 0 based
	iLast.i					; the EndProcedure line
	bOwn.b					; it makes its own variable of the name looked for (so the global one isn't used in it)
EndStructure

Global NewList gstZCNavBack.ZC_NavSpot()		; Go Back
Global NewList gstZCNavFwd.ZC_NavSpot()		; Go Forward
Global NewList gstZCNavRef.ZC_NavRef()		; the References tab's rows
Global gsZCNavRefName.s						; the name they are for
Global giZCNavRefKind.i						; and its kind
; giZCNavPopupPos / gqZCNavPopupTime: in Common.pb (UserInterface.pb sets them when the right-click menu opens)
Global giZCNavRefsFont.i					; the References list's font (#PB_Any), 0 = none loaded

; [ZC-NavMenu] Peek Definition: where the tip's definition is (clicking the tip goes there)
Global gstZCNavPeek.ZC_NavRef
Global gsZCNavHighlight.s			; [ZC-NavMenu] the word Highlight All marked ("" = none)
Global giZCNavHighlightGadget.i		; and the editor it is marked in

; ----------------------------------------------------------------------------------------------------------------
; Small helpers
; ----------------------------------------------------------------------------------------------------------------

; a name to compare by: small letters, a string variable's $ left off (Line$ and Line are the same variable)
Procedure.s sZC_Nav_Key(sName.s)
	ProcedureReturn LCase(RemoveString(sName, "$"))
EndProcedure

; is this item a variable, array, list or map (or one used with brackets: a list / array / map, or a call)?
Procedure.b bZC_Nav_IsVarItem(*Item.SourceItem)

	Select *Item\Type
		Case #ITEM_Variable, #ITEM_Array, #ITEM_LinkedList, #ITEM_Map, #ITEM_UnknownBraced
			ProcedureReturn #True
	EndSelect

	ProcedureReturn #False
EndProcedure

; is this source still open? (a pointer kept in Go Back may be to one closed since)
Procedure.b bZC_Nav_SourceOpen(*Source.SourceFile)
	Protected bFound.b

	If *Source = 0
		ProcedureReturn #False
	EndIf

	PushListPosition(FileList())

	ForEach FileList()

		If @FileList() = *Source
			bFound = #True
			Break
		EndIf

	Next

	PopListPosition(FileList())
	ProcedureReturn bFound
EndProcedure

; the open source of a target, 0 for a file that isn't open
Procedure.i iZC_Nav_TargetSource(*Target.ZC_JumpTarget)

	Select *Target\iKind
		Case #ZC_Jump_Active, #ZC_Jump_OpenSource
			ProcedureReturn *Target\Source
	EndSelect

	ProcedureReturn 0
EndProcedure

; a target's file name
Procedure.s sZC_Nav_TargetFile(*Target.ZC_JumpTarget)

	Select *Target\iKind
		Case #ZC_Jump_Active, #ZC_Jump_OpenSource
			ProcedureReturn *Target\Source\FileName$
	EndSelect

	ProcedureReturn *Target\sFileName
EndProcedure

; the whole text of an open source (from its editor: may be unsaved)
Procedure.s sZC_Nav_EditorText(*Source.SourceFile)
	Protected iLen.i, *pBuf, sText.s

	iLen = ScintillaSendMessage(*Source\EditorGadget, #SCI_GETLENGTH, 0, 0)
	*pBuf = AllocateMemory(iLen + 2)

	If *pBuf
		ScintillaSendMessage(*Source\EditorGadget, #SCI_GETTEXT, iLen + 1, *pBuf)

		If *Source\Parser\Encoding = 1
			sText = PeekS(*pBuf, iLen, #PB_UTF8 | #PB_ByteLength)
		Else
			sText = PeekS(*pBuf, iLen, #PB_Ascii)
		EndIf

		FreeMemory(*pBuf)	; cleanup
	EndIf

	ProcedureReturn sText
EndProcedure

; the whole text of a file on disk
Procedure.s sZC_Nav_FileText(sFile.s)
	Protected iFile.i, iFormat.i, sText.s

	iFile = ReadFile(#PB_Any, sFile, #PB_File_SharedRead)

	If iFile
		iFormat = ReadStringFormat(iFile)

		If iFormat <> #PB_Unicode And iFormat <> #PB_Ascii
			iFormat = #PB_UTF8		; no BOM: PureBasic sources are UTF-8
		EndIf

		sText = ReadString(iFile, iFormat | #PB_File_IgnoreEOL)
		CloseFile(iFile)
	EndIf

	ProcedureReturn sText
EndProcedure

; a text's lines into aLine(0 ...), in one pass, the CR taken off; returns how many
Procedure.i iZC_Nav_SplitLines(sText.s, Array aLine.s(1))
	Protected iCount.i, iLine.i, iLen.i, *pStart, *pChar.Character

	iCount = CountString(sText, #LF$) + 1
	ReDim aLine(iCount - 1)
	*pStart	= @sText
	*pChar	= *pStart

	For iLine = 0 To iCount - 1

		While *pChar\c <> 0 And *pChar\c <> #LF
			*pChar + SizeOf(Character)
		Wend

		iLen = (*pChar - *pStart) / SizeOf(Character)

		If iLen > 0
			aLine(iLine) = RTrim(PeekS(*pStart, iLen), #CR$)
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

; a target's lines (its editor's text when it is open, else the file's)
Procedure.i iZC_Nav_TargetLines(*Target.ZC_JumpTarget, Array aLine.s(1))
	Protected *Source.SourceFile = iZC_Nav_TargetSource(*Target)

	If *Source
		ProcedureReturn iZC_Nav_SplitLines(sZC_Nav_EditorText(*Source), aLine())
	EndIf

	ProcedureReturn iZC_Nav_SplitLines(sZC_Nav_FileText(*Target\sFileName), aLine())
EndProcedure

; the procedures of a file: their first and last lines
Procedure ZC_Nav_Ranges(*Parser.ParserData, List stRange.ZC_NavRange())
	Protected iLine.i, *Item.SourceItem

	ClearList(stRange())

	If *Parser = 0 Or *Parser\SourceItemArray = 0
		ProcedureReturn
	EndIf

	For iLine = 0 To *Parser\SourceItemCount - 1
		*Item = *Parser\SourceItemArray\Line[iLine]\First

		While *Item

			If *Item\Type = #ITEM_Procedure
				AddElement(stRange())
				stRange()\iFirst	= iLine
				stRange()\iLast		= *Parser\SourceItemCount - 1	; until its EndProcedure is found
			ElseIf *Item\Type = #ITEM_ProcedureEnd And ListSize(stRange())
				stRange()\iLast		= iLine
			EndIf

			*Item = *Item\Next
		Wend

	Next

EndProcedure

; the procedure a line is in (0 = none: the main code)
Procedure.i iZC_Nav_RangeAt(List stRange.ZC_NavRange(), iLine.i)

	ForEach stRange()

		If iLine >= stRange()\iFirst And iLine <= stRange()\iLast
			ProcedureReturn @stRange()
		EndIf

	Next

	ProcedureReturn 0
EndProcedure

; is this variable item where it is made? iScope gets: 1 = in a procedure (local), 2 = global, 3 = Shared (the
; global one, named in a procedure); 0 = not a declaration
Procedure.i iZC_Nav_DeclScope(*Parser.ParserData, iLine.i, *Item.SourceItem, bInProc.b)
	Protected *First.SourceItem = *Parser\SourceItemArray\Line[iLine]\First, *Walk.SourceItem

	; made by Global / Protected / Static / Shared / Threaded (and a procedure's parameters): the parser says so
	Select *Item\Scope
		Case #SCOPE_GLOBAL, #SCOPE_THREADED	: ProcedureReturn 2
		Case #SCOPE_SHARED					: ProcedureReturn 3
		Case #SCOPE_LOCAL, #SCOPE_STATIC

			If bInProc
				ProcedureReturn 1
			EndIf

			ProcedureReturn 2
	EndSelect

	; Dim / NewList / NewMap at the start of the line (their arrays, lists and maps)
	Select *Item\Type
		Case #ITEM_Array, #ITEM_LinkedList, #ITEM_Map

			If *First And *First\Type = #ITEM_Keyword

				Select *First\Keyword
					Case #KEYWORD_Dim, #KEYWORD_NewList, #KEYWORD_NewMap

						If bInProc
							ProcedureReturn 1
						EndIf

						ProcedureReturn 2
				EndSelect

			EndIf

	EndSelect

	; Define x (straight after the keyword)
	*Walk = *Item\Previous

	If *Walk And *Walk\Type = #ITEM_Keyword And *Walk\Keyword = #KEYWORD_Define

		If bInProc
			ProcedureReturn 1
		EndIf

		ProcedureReturn 2
	EndIf

	ProcedureReturn 0
EndProcedure

; is this constant item where it is made: #Name = ..., or alone at the start of its line (an Enumeration)?
Procedure.b bZC_Nav_ConstDecl(*Item.SourceItem)

	If *Item\IsAssignment Or *Item\Previous = 0
		ProcedureReturn #True
	EndIf

	ProcedureReturn #False
EndProcedure

; ----------------------------------------------------------------------------------------------------------------
; What is under the cursor
; ----------------------------------------------------------------------------------------------------------------

; a right-click menu item: the cursor first goes where the mouse was when the menu opened
; [ZC-NavMenu] Windows: gqZCNavPopupTime is when the menu closed (DisplayPopupMenu waits), so 2 s is plenty; elsewhere
; it is when it opened
Procedure ZC_Nav_FromPopup()
	Protected iWait.i = 15000

	CompilerIf #CompileWindows
		iWait = 2000
	CompilerEndIf

	If giZCNavPopupPos >= 0 And ElapsedMilliseconds() - gqZCNavPopupTime < iWait And *ActiveSource
		SendEditorMessage(#SCI_GOTOPOS, giZCNavPopupPos)
	EndIf

	giZCNavPopupPos = -1	; used once
EndProcedure

; the name under the cursor and its kind; #False = nothing there. *ppItem gets its parser item (0 = a plain word)
Procedure.b bZC_Nav_Symbol(*psName.String, *piKind.Integer, *ppItem.Integer)
	Protected *Item.SourceItem

	*psName\s	= ""
	*piKind\i	= 0
	*ppItem\i	= 0

	If *ActiveSource = 0 Or *ActiveSource = *ProjectInfo Or *ActiveSource\IsCode = 0
		ProcedureReturn #False
	EndIf

	ZC_Nav_FromPopup()
	UpdateCursorPosition()
	SortParserData(@*ActiveSource\Parser, *ActiveSource)
	*Item = LocateSourceItem(@*ActiveSource\Parser, *ActiveSource\CurrentLine - 1, *ActiveSource\CurrentColumnBytes - 1)

	If *Item And *Item\Name$ <> ""
		*psName\s	= *Item\Name$
		*ppItem\i	= *Item

		Select *Item\Type
			Case #ITEM_Variable, #ITEM_Array, #ITEM_LinkedList, #ITEM_Map
				*piKind\i = #ZC_Nav_KindVar

			Case #ITEM_UnknownBraced, #ITEM_Procedure, #ITEM_Declare, #ITEM_Macro, #ITEM_Import
				*piKind\i = #ZC_Nav_KindProc

			Case #ITEM_Constant
				*piKind\i = #ZC_Nav_KindConst

			Default
				*piKind\i = #ZC_Nav_KindText
		EndSelect

		ProcedureReturn #True
	EndIf

	; no parser item (a structure name in a type, a module name ...): the word itself
	*psName\s = Trim(GetCurrentWord())

	If *psName\s <> ""
		*piKind\i = #ZC_Nav_KindText
		ProcedureReturn #True
	EndIf

	ProcedureReturn #False
EndProcedure

; is there a procedure / macro / declare / import of this name anywhere? (a name used with brackets is a call then,
; else a list, array or map)
Procedure.b bZC_Nav_IsCallable(List Targets.ZC_JumpTarget(), sKey.s)
	Protected *Parser.ParserData, iLine.i, *Item.SourceItem

	ForEach Targets()
		*Parser = iZC_TargetParser(@Targets())

		If *Parser = 0 Or *Parser\SourceItemArray = 0
			Continue
		EndIf

		For iLine = 0 To *Parser\SourceItemCount - 1
			*Item = *Parser\SourceItemArray\Line[iLine]\First

			While *Item

				Select *Item\Type
					Case #ITEM_Procedure, #ITEM_Declare, #ITEM_Macro, #ITEM_Prototype

						If LCase(*Item\Name$) = sKey
							ProcedureReturn #True
						EndIf

				EndSelect

				*Item = *Item\Next
			Wend

		Next
	Next

	ProcedureReturn #False
EndProcedure

; ----------------------------------------------------------------------------------------------------------------
; Going somewhere, and back
; ----------------------------------------------------------------------------------------------------------------

; where the cursor is now, onto Go Back (Go Forward is emptied: a new path)
Procedure ZC_Nav_PushBack()

	If *ActiveSource = 0 Or *ActiveSource = *ProjectInfo
		ProcedureReturn
	EndIf

	LastElement(gstZCNavBack())
	AddElement(gstZCNavBack())
	gstZCNavBack()\Source	= *ActiveSource
	gstZCNavBack()\sFile	= *ActiveSource\FileName$
	gstZCNavBack()\iPos		= SendEditorMessage(#SCI_GETCURRENTPOS)

	If ListSize(gstZCNavBack()) > #ZC_Nav_MaxBack
		FirstElement(gstZCNavBack())
		DeleteElement(gstZCNavBack())
	EndIf

	ClearList(gstZCNavFwd())
EndProcedure

; the source a place is in made the active one (opened first if need be); #False = it can't be
Procedure.b bZC_Nav_ShowSource(*Source.SourceFile, sFile.s)

	If bZC_Nav_SourceOpen(*Source)

		If *Source <> *ActiveSource
			ChangeCurrentElement(FileList(), *Source)
			ChangeActiveSourcecode()
		EndIf

		ProcedureReturn #True
	EndIf

	If sFile <> "" And FileSize(sFile) >= 0
		ProcedureReturn Bool(LoadSourceFile(sFile))
	EndIf

	ProcedureReturn #False
EndProcedure

; to a line and column of a file, the name selected (iLen bytes); bRemember: Go Back can come back here
Procedure.b bZC_Nav_Go(*Source.SourceFile, sFile.s, iLine.i, iPos.i, iLen.i, bRemember.b = #True)
	Protected iStart.i

	If bRemember
		ZC_Nav_PushBack()
	EndIf

	If bZC_Nav_ShowSource(*Source, sFile) = #False
		ChangeStatus(sZC_TrF("Can't open %1", sFile), 4000)	; [ZC-Lang4] in the IDE's language
		ProcedureReturn #False
	EndIf

	ChangeActiveLine(iLine + 1, -5)						; 1 based, a few lines shown above it
	SendEditorMessage(#SCI_ENSUREVISIBLE, iLine)		; unfolded if it was folded
	iStart = SendEditorMessage(#SCI_POSITIONFROMLINE, iLine) + iPos
	SendEditorMessage(#SCI_SETSEL, iStart, iStart + iLen)
	SetActiveGadget(*ActiveSource\EditorGadget)
	ProcedureReturn #True
EndProcedure

; to a place kept in Go Back / Go Forward
Procedure ZC_Nav_GoSpot(*Spot.ZC_NavSpot)
	Protected iPos.i, iLine.i

	If bZC_Nav_ShowSource(*Spot\Source, *Spot\sFile) = #False
		ChangeStatus(sZC_Tr("That file isn't open any more"), 3000)	; [ZC-Lang4] in the IDE's language
		ProcedureReturn
	EndIf

	iPos = *Spot\iPos

	If iPos > SendEditorMessage(#SCI_GETLENGTH)
		iPos = SendEditorMessage(#SCI_GETLENGTH)
	EndIf

	iLine = SendEditorMessage(#SCI_LINEFROMPOSITION, iPos)
	ChangeActiveLine(iLine + 1, -5)
	SendEditorMessage(#SCI_ENSUREVISIBLE, iLine)
	SendEditorMessage(#SCI_GOTOPOS, iPos)
	SetActiveGadget(*ActiveSource\EditorGadget)
EndProcedure

; Go Back (Alt+Left)
Procedure ZC_NavBack()
	Protected stHere.ZC_NavSpot

	If LastElement(gstZCNavBack()) = 0
		ChangeStatus(sZC_Tr("Nothing to go back to"), 2000)	; [ZC-Lang4] in the IDE's language
		ProcedureReturn
	EndIf

	If *ActiveSource And *ActiveSource <> *ProjectInfo	; here, for Go Forward
		LastElement(gstZCNavFwd())
		AddElement(gstZCNavFwd())
		gstZCNavFwd()\Source	= *ActiveSource
		gstZCNavFwd()\sFile		= *ActiveSource\FileName$
		gstZCNavFwd()\iPos		= SendEditorMessage(#SCI_GETCURRENTPOS)
	EndIf

	LastElement(gstZCNavBack())
	stHere\Source	= gstZCNavBack()\Source
	stHere\sFile	= gstZCNavBack()\sFile
	stHere\iPos		= gstZCNavBack()\iPos
	DeleteElement(gstZCNavBack())
	ZC_Nav_GoSpot(@stHere)
EndProcedure

; Go Forward (Alt+Right)
Procedure ZC_NavForward()
	Protected stHere.ZC_NavSpot

	If LastElement(gstZCNavFwd()) = 0
		ChangeStatus(sZC_Tr("Nothing to go forward to"), 2000)	; [ZC-Lang4] in the IDE's language
		ProcedureReturn
	EndIf

	If *ActiveSource And *ActiveSource <> *ProjectInfo	; here, for Go Back
		LastElement(gstZCNavBack())
		AddElement(gstZCNavBack())
		gstZCNavBack()\Source	= *ActiveSource
		gstZCNavBack()\sFile	= *ActiveSource\FileName$
		gstZCNavBack()\iPos		= SendEditorMessage(#SCI_GETCURRENTPOS)
	EndIf

	LastElement(gstZCNavFwd())
	stHere\Source	= gstZCNavFwd()\Source
	stHere\sFile	= gstZCNavFwd()\sFile
	stHere\iPos		= gstZCNavFwd()\iPos
	DeleteElement(gstZCNavFwd())
	ZC_Nav_GoSpot(@stHere)
EndProcedure

; ----------------------------------------------------------------------------------------------------------------
; Finding where a name is made
; ----------------------------------------------------------------------------------------------------------------

; the first item of one of the given types (iType1 .. iType4, -1 = unused) named sKey, in all targets;
; bDefOnly: constants only where made, labels only where they stand. Fills *Found, #False = none
Procedure.b bZC_Nav_FindItem(List Targets.ZC_JumpTarget(), sKey.s, *Found.ZC_NavRef, iType1.i, iType2.i = -1, iType3.i = -1, iType4.i = -1)
	Protected *Parser.ParserData, iLine.i, *Item.SourceItem

	ForEach Targets()
		*Parser = iZC_TargetParser(@Targets())

		If *Parser = 0 Or *Parser\SourceItemArray = 0
			Continue
		EndIf

		For iLine = 0 To *Parser\SourceItemCount - 1
			*Item = *Parser\SourceItemArray\Line[iLine]\First

			While *Item

				If (*Item\Type = iType1 Or *Item\Type = iType2 Or *Item\Type = iType3 Or *Item\Type = iType4) And *Item\Position >= 0 And LCase(*Item\Name$) = sKey

					Select *Item\Type
						Case #ITEM_Constant

							If bZC_Nav_ConstDecl(*Item) = #False
								*Item = *Item\Next
								Continue
							EndIf

						Case #ITEM_Label

							If *Item\IsDefinition = #False
								*Item = *Item\Next
								Continue
							EndIf

					EndSelect

					*Found\Source	= iZC_Nav_TargetSource(@Targets())
					*Found\sFile	= sZC_Nav_TargetFile(@Targets())
					*Found\iLine	= iLine
					*Found\iPos		= *Item\Position
					*Found\iLen		= *Item\Length
					ProcedureReturn #True
				EndIf

				*Item = *Item\Next
			Wend

		Next
	Next

	ProcedureReturn #False
EndProcedure

; where a variable is made, seen from line iFromLine of the active source: in its procedure first (Protected,
; Static, Define, Dim ... or a parameter), else the global one in any file, else (no EnableExplicit) the first
; place it is used. *pbLocal gets #True for one made in the procedure.
Procedure.b bZC_Nav_FindVarDecl(List Targets.ZC_JumpTarget(), sKey.s, iFromLine.i, *Found.ZC_NavRef, *pbLocal.Byte)
	Protected NewList stRange.ZC_NavRange()
	Protected *Parser.ParserData, *Range.ZC_NavRange, iLine.i, *Item.SourceItem, iScope.i, iFirst.i, iLast.i
	Protected bFound.b

	*pbLocal\b = #False

	; 1. in the procedure the cursor is in (the active source is the first target)
	If FirstElement(Targets())
		*Parser = iZC_TargetParser(@Targets())

		If *Parser And *Parser\SourceItemArray
			ZC_Nav_Ranges(*Parser, stRange())
			*Range = iZC_Nav_RangeAt(stRange(), iFromLine)

			If *Range
				iFirst	= *Range\iFirst
				iLast	= *Range\iLast

				For iLine = iFirst To iLast
					*Item = *Parser\SourceItemArray\Line[iLine]\First

					While *Item

						If bZC_Nav_IsVarItem(*Item) And *Item\Position >= 0 And sZC_Nav_Key(*Item\Name$) = sKey
							iScope = iZC_Nav_DeclScope(*Parser, iLine, *Item, #True)

							If iScope = 1		; made here (Shared / Global ones: the global one is looked for below)
								*Found\Source	= iZC_Nav_TargetSource(@Targets())
								*Found\sFile	= sZC_Nav_TargetFile(@Targets())
								*Found\iLine	= iLine
								*Found\iPos		= *Item\Position
								*Found\iLen		= *Item\Length
								*pbLocal\b		= #True
								FreeList(stRange())
								ProcedureReturn #True
							EndIf

						EndIf

						*Item = *Item\Next
					Wend

				Next

			EndIf

		EndIf

	EndIf

	; 2. the global one, in any file: made outside the procedures (or with Global / Threaded)
	ForEach Targets()
		*Parser = iZC_TargetParser(@Targets())

		If *Parser = 0 Or *Parser\SourceItemArray = 0
			Continue
		EndIf

		ZC_Nav_Ranges(*Parser, stRange())

		For iLine = 0 To *Parser\SourceItemCount - 1
			*Item = *Parser\SourceItemArray\Line[iLine]\First

			While *Item

				If bZC_Nav_IsVarItem(*Item) And *Item\Position >= 0 And sZC_Nav_Key(*Item\Name$) = sKey
					iScope = iZC_Nav_DeclScope(*Parser, iLine, *Item, Bool(iZC_Nav_RangeAt(stRange(), iLine) <> 0))

					If iScope = 2
						*Found\Source	= iZC_Nav_TargetSource(@Targets())
						*Found\sFile	= sZC_Nav_TargetFile(@Targets())
						*Found\iLine	= iLine
						*Found\iPos		= *Item\Position
						*Found\iLen		= *Item\Length
						FreeList(stRange())
						ProcedureReturn #True
					EndIf

				EndIf

				*Item = *Item\Next
			Wend

		Next
	Next

	; 3. not declared anywhere (no EnableExplicit): the first time it is used in the active source - in its
	;    procedure when it is in one, else in the main code
	If FirstElement(Targets())
		*Parser = iZC_TargetParser(@Targets())

		If *Parser And *Parser\SourceItemArray
			ZC_Nav_Ranges(*Parser, stRange())
			*Range = iZC_Nav_RangeAt(stRange(), iFromLine)

			For iLine = 0 To *Parser\SourceItemCount - 1

				If *Range And (iLine < *Range\iFirst Or iLine > *Range\iLast)
					Continue
				ElseIf *Range = 0 And iZC_Nav_RangeAt(stRange(), iLine)
					Continue
				EndIf

				*Item = *Parser\SourceItemArray\Line[iLine]\First

				While *Item

					If bZC_Nav_IsVarItem(*Item) And *Item\Position >= 0 And sZC_Nav_Key(*Item\Name$) = sKey
						*Found\Source	= iZC_Nav_TargetSource(@Targets())
						*Found\sFile	= sZC_Nav_TargetFile(@Targets())
						*Found\iLine	= iLine
						*Found\iPos		= *Item\Position
						*Found\iLen		= *Item\Length
						*pbLocal\b		= Bool(*Range <> 0)
						bFound			= #True
						Break 2
					EndIf

					*Item = *Item\Next
				Wend

			Next

		EndIf

	EndIf

	FreeList(stRange())
	ProcedureReturn bFound
EndProcedure

; where a name of another kind is made (structure, interface, prototype, macro, procedure, label, constant, module)
Procedure.b bZC_Nav_FindOther(List Targets.ZC_JumpTarget(), sKey.s, *Found.ZC_NavRef)

	If bZC_Nav_FindItem(Targets(), sKey, *Found, #ITEM_Structure, #ITEM_Interface, #ITEM_Prototype, #ITEM_Macro)
		ProcedureReturn #True
	EndIf

	If bZC_Nav_FindItem(Targets(), sKey, *Found, #ITEM_Procedure, #ITEM_Label, #ITEM_DeclareModule, #ITEM_Declare)
		ProcedureReturn #True
	EndIf

	If bZC_Nav_FindItem(Targets(), "#" + sKey, *Found, #ITEM_Constant)
		ProcedureReturn #True
	EndIf

	ProcedureReturn #False
EndProcedure

; ----------------------------------------------------------------------------------------------------------------
; Finding every place a name is used
; ----------------------------------------------------------------------------------------------------------------

; the whole-word places of sKey in a line (character positions, 1 based), not in strings or after a ;
Procedure ZC_Nav_WordsInLine(sLine.s, sKey.s, List iCol.i())
	Protected iLen.i = Len(sLine), iKeyLen.i = Len(sKey), iPos.i = 1, sChar.s, sBefore.s, sAfter.s
	Protected sLow.s = LCase(sLine), sWord.s = "abcdefghijklmnopqrstuvwxyz0123456789_"

	ClearList(iCol())

	While iPos <= iLen
		sChar = Mid(sLow, iPos, 1)

		If sChar = ";"							; a comment: the rest of the line
			Break
		ElseIf sChar = #DQUOTE$					; a string ("" or ~"" with \" inside)

			If iPos > 1 And Mid(sLow, iPos - 1, 1) = "~"
				iPos + 1

				While iPos <= iLen And Mid(sLow, iPos, 1) <> #DQUOTE$

					If Mid(sLow, iPos, 1) = "\"
						iPos + 1
					EndIf

					iPos + 1
				Wend

			Else
				iPos = FindString(sLow, #DQUOTE$, iPos + 1)

				If iPos = 0
					Break
				EndIf

			EndIf

			iPos + 1
		ElseIf sChar = "'"						; a character: 'A'
			iPos = FindString(sLow, "'", iPos + 1)

			If iPos = 0
				Break
			EndIf

			iPos + 1
		ElseIf Mid(sLow, iPos, iKeyLen) = sKey
			sBefore	= Mid(sLow, iPos - 1, 1)
			sAfter	= Mid(sLow, iPos + iKeyLen, 1)

			If (iPos = 1 Or FindString(sWord + "\#*", sBefore) = 0 Or sBefore = "") And (sAfter = "" Or FindString(sWord, sAfter) = 0)
				AddElement(iCol())
				iCol() = iPos
			EndIf

			iPos + iKeyLen
		Else
			iPos + 1
		EndIf

	Wend

EndProcedure

; the rows of the References tab for a name: item by item for variables, constants and procedures (the parser's own
; items: never in strings or comments, never a structure field), word by word for the rest. Returns how many.
Procedure.i iZC_Nav_CollectRefs(List Targets.ZC_JumpTarget(), sName.s, iKind.i, *Decl.ZC_NavRef, bLocal.b, List stRef.ZC_NavRef())
	Protected NewList stRange.ZC_NavRange(), NewList iCol.i()
	Protected Dim aLine.s(0)
	Protected *Parser.ParserData, *Item.SourceItem, *Walk.SourceItem, *Range.ZC_NavRange, *Source.SourceFile
	Protected iLine.i, iLines.i, iFirst.i, iLast.i, bTake.b, bLinesRead.b, sKey.s, sFile.s, bUtf8.b
	Protected iDeclLine.i = -1, sDeclFile.s

	ClearList(stRef())
	sKey = sZC_Nav_Key(sName)

	If iKind = #ZC_Nav_KindConst Or iKind = #ZC_Nav_KindText
		sKey = LCase(sName)
	EndIf

	If *Decl And bLocal			; a local variable: only the procedure it is made in
		iDeclLine	= *Decl\iLine
		sDeclFile	= LCase(*Decl\sFile)
	EndIf

	ForEach Targets()
		*Parser		= iZC_TargetParser(@Targets())
		*Source		= iZC_Nav_TargetSource(@Targets())
		sFile		= sZC_Nav_TargetFile(@Targets())
		bLinesRead	= #False

		If *Parser = 0 Or *Parser\SourceItemArray = 0
			Continue
		EndIf

		If iDeclLine >= 0	; local: only the file and procedure it is in
			If (*Decl\Source And *Decl\Source <> *Source) Or (*Decl\Source = 0 And LCase(sFile) <> sDeclFile)
				Continue
			EndIf
		EndIf

		bUtf8 = #True

		If *Source And *Source\Parser\Encoding = 0
			bUtf8 = #False
		EndIf

		ZC_Nav_Ranges(*Parser, stRange())
		iFirst	= 0
		iLast	= *Parser\SourceItemCount - 1

		If iDeclLine >= 0
			*Range = iZC_Nav_RangeAt(stRange(), iDeclLine)

			If *Range
				iFirst	= *Range\iFirst
				iLast	= *Range\iLast
			EndIf

		ElseIf iKind = #ZC_Nav_KindVar		; a global one: not in procedures that make their own of the name

			ForEach stRange()

				For iLine = stRange()\iFirst To stRange()\iLast
					*Item = *Parser\SourceItemArray\Line[iLine]\First

					While *Item

						If bZC_Nav_IsVarItem(*Item) And sZC_Nav_Key(*Item\Name$) = sKey And iZC_Nav_DeclScope(*Parser, iLine, *Item, #True) = 1
							stRange()\bOwn = #True
							Break 2
						EndIf

						*Item = *Item\Next
					Wend

				Next

			Next

		EndIf

		For iLine = iFirst To iLast

			If iKind = #ZC_Nav_KindText		; word by word, in the line's text

				If bLinesRead = #False
					iLines		= iZC_Nav_TargetLines(@Targets(), aLine())
					bLinesRead	= #True
				EndIf

				If iLine >= iLines
					Break
				EndIf

				ZC_Nav_WordsInLine(aLine(iLine), sKey, iCol())

				ForEach iCol()
					AddElement(stRef())
					stRef()\Source	= *Source
					stRef()\sFile	= sFile
					stRef()\iLine	= iLine

					If bUtf8
						stRef()\iPos	= StringByteLength(Left(aLine(iLine), iCol() - 1), #PB_UTF8)
						stRef()\iLen	= StringByteLength(Mid(aLine(iLine), iCol(), Len(sKey)), #PB_UTF8)
					Else
						stRef()\iPos	= iCol() - 1
						stRef()\iLen	= Len(sKey)
					EndIf

					stRef()\sText	= Trim(Trim(aLine(iLine)), #TAB$)
				Next

				Continue
			EndIf

			*Item = *Parser\SourceItemArray\Line[iLine]\First

			While *Item
				bTake = #False

				If *Item\Position >= 0

					Select iKind
						Case #ZC_Nav_KindVar

							If bZC_Nav_IsVarItem(*Item) And sZC_Nav_Key(*Item\Name$) = sKey
								bTake = #True

								If iDeclLine < 0	; global: not where a procedure has its own
									*Range = iZC_Nav_RangeAt(stRange(), iLine)

									If *Range And *Range\bOwn
										bTake = #False
									EndIf

								EndIf

							EndIf

						Case #ZC_Nav_KindConst
							bTake = Bool(*Item\Type = #ITEM_Constant And LCase(*Item\Name$) = sKey)

						Case #ZC_Nav_KindProc

							Select *Item\Type
								Case #ITEM_UnknownBraced, #ITEM_Procedure, #ITEM_Declare, #ITEM_Macro, #ITEM_Prototype
									bTake = Bool(LCase(*Item\Name$) = sKey)
							EndSelect

					EndSelect

				EndIf

				If bTake

					If bLinesRead = #False	; the line texts, once a file has a row
						iLines		= iZC_Nav_TargetLines(@Targets(), aLine())
						bLinesRead	= #True
					EndIf

					AddElement(stRef())
					stRef()\Source	= *Source
					stRef()\sFile	= sFile
					stRef()\iLine	= iLine
					stRef()\iPos	= *Item\Position
					stRef()\iLen	= *Item\Length

					If iLine < iLines
						stRef()\sText = Trim(Trim(aLine(iLine)), #TAB$)
					EndIf

				EndIf

				*Item = *Item\Next
			Wend

		Next
	Next

	FreeList(stRange())
	FreeList(iCol())
	FreeArray(aLine())
	ProcedureReturn ListSize(stRef())
EndProcedure

; the name under the cursor: its kind settled, where it is made found. #False = nothing to look for
Procedure.b bZC_Nav_Resolve(List Targets.ZC_JumpTarget(), *psName.String, *piKind.Integer, *Decl.ZC_NavRef, *pbLocal.Byte, *pbHasDecl.Byte)
	Protected iItem.i, *Item.SourceItem, sKey.s, iFromLine.i

	*pbLocal\b		= #False
	*pbHasDecl\b	= #False

	If bZC_Nav_Symbol(*psName, *piKind, @iItem) = #False
		ProcedureReturn #False
	EndIf

	*Item		= iItem
	iFromLine	= *ActiveSource\CurrentLine - 1
	ZC_BuildTargets(Targets())

	Select *piKind\i
		Case #ZC_Nav_KindProc
			sKey = LCase(*psName\s)

			If *Item And *Item\Type = #ITEM_UnknownBraced And bZC_Nav_IsCallable(Targets(), sKey) = #False
				*piKind\i = #ZC_Nav_KindVar		; a list, array or map used with brackets
			Else
				*pbHasDecl\b = Bool(bZC_Nav_FindItem(Targets(), sKey, *Decl, #ITEM_Procedure, #ITEM_Macro, #ITEM_Import) Or bZC_Nav_FindItem(Targets(), sKey, *Decl, #ITEM_Declare, #ITEM_Prototype))
			EndIf

		Case #ZC_Nav_KindConst
			*pbHasDecl\b = bZC_Nav_FindItem(Targets(), LCase(*psName\s), *Decl, #ITEM_Constant)

		Case #ZC_Nav_KindText
			*pbHasDecl\b = bZC_Nav_FindOther(Targets(), LCase(*psName\s), *Decl)
	EndSelect

	If *piKind\i = #ZC_Nav_KindVar
		*pbHasDecl\b = bZC_Nav_FindVarDecl(Targets(), sZC_Nav_Key(*psName\s), iFromLine, *Decl, *pbLocal)
	EndIf

	ProcedureReturn #True
EndProcedure

; ----------------------------------------------------------------------------------------------------------------
; The References tab
; ----------------------------------------------------------------------------------------------------------------

; colours and font: the Tools panel's colours (when it uses its own), else the editor's; the editor's font
Procedure ZC_Nav_RefsColours()
	Protected iBack.i, iFore.i, iNew.i

	If IsGadget(#GADGET_ZCRefsList) = 0
		ProcedureReturn
	EndIf

	iBack	= iZC_LogBack()	; [ZC-LogSame] all the tabs of the log panel alike (were: the Tools panel's, else the editor's)
	iFore	= iZC_LogFore()

	SetGadgetColor(#GADGET_ZCRefsView,	#PB_Gadget_BackColor,	iBack)
	SetGadgetColor(#GADGET_ZCRefsHead,	#PB_Gadget_BackColor,	iBack)
	SetGadgetColor(#GADGET_ZCRefsHead,	#PB_Gadget_FrontColor,	iFore)
	SetGadgetColor(#GADGET_ZCRefsList,	#PB_Gadget_BackColor,	iBack)
	SetGadgetColor(#GADGET_ZCRefsList,	#PB_Gadget_FrontColor,	iFore)

	If EditorFontName$ <> "" And EditorFontSize > 0
		iNew = LoadFont(#PB_Any, EditorFontName$, EditorFontSize)

		If iNew
			SetGadgetFont(#GADGET_ZCRefsList, FontID(iNew))

			If giZCNavRefsFont And IsFont(giZCNavRefsFont)
				FreeFont(giZCNavRefsFont)	; cleanup: the old one
			EndIf

			giZCNavRefsFont = iNew
		EndIf

	EndIf

EndProcedure

; the tab's gadgets laid out (ZC_LogTabs_Layout() sizes the panel first)
Procedure ZC_Nav_RefsLayout()
	Protected iWidth.i, iHeight.i, iRowH.i, iCodeW.i

	If IsGadget(#GADGET_ZCRefsList) = 0
		ProcedureReturn
	EndIf

	iWidth	= GadgetWidth(#GADGET_ZCRefsView)
	iHeight	= GadgetHeight(#GADGET_ZCRefsView)
	iRowH	= DesktopScaledY(22)

	ResizeGadget(#GADGET_ZCRefsHead,	4,	3,			iWidth - 8,	iRowH - 3)
	ResizeGadget(#GADGET_ZCRefsList,	0,	iRowH + 2,	iWidth,		iHeight - iRowH - 2)

	; the Code column takes what is left
	iCodeW = iWidth - GetGadgetItemAttribute(#GADGET_ZCRefsList, 0, #PB_ListIcon_ColumnWidth, 0) - GetGadgetItemAttribute(#GADGET_ZCRefsList, 0, #PB_ListIcon_ColumnWidth, 1) - DesktopScaledX(24)

	If iCodeW < DesktopScaledX(200)
		iCodeW = DesktopScaledX(200)
	EndIf

	SetGadgetItemAttribute(#GADGET_ZCRefsList, 0, #PB_ListIcon_ColumnWidth, iCodeW, 2)
EndProcedure

; a row double-clicked: its line sent to the main loop (a jump from inside a gadget's bound event can leave the
; editor without the focus)
Procedure ZC_Nav_RefsDoubleClick()
	Protected iItem.i = GetGadgetState(#GADGET_ZCRefsList)

	If iItem >= 0
		PostEvent(#ZC_Event_NavRef, #WINDOW_Main, 0, 0, iItem)
	EndIf

EndProcedure

; once, from CreateGUI(), in its tab
Procedure ZC_Nav_RefsCreate()
	ContainerGadget(#GADGET_ZCRefsView, 0, 0, 1, 1)
	TextGadget(#GADGET_ZCRefsHead, 0, 0, 1, 1, sZC_Tr("References") + "  " + sZC_Tr("(Shift+F12 on a name)"))	; [ZC-Lang4] in the IDE's language
	ListIconGadget(#GADGET_ZCRefsList, 0, 0, 1, 1, sZC_Tr("File"), DesktopScaledX(170), #PB_ListIcon_FullRowSelect | #PB_ListIcon_AlwaysShowSelection)	; [ZC-Lang4] in the IDE's language
	AddGadgetColumn(#GADGET_ZCRefsList, 1, sZC_Tr("Line"), DesktopScaledX(60))	; [ZC-Lang4] in the IDE's language
	AddGadgetColumn(#GADGET_ZCRefsList, 2, sZC_Tr("Code"), DesktopScaledX(600))	; [ZC-Lang4] in the IDE's language
	ZC_ThemeRows(#GADGET_ZCRefsList)	; [ZC-ModernSpace] rows 24 px in the modern look
	CloseGadgetList()

	GadgetToolTip(#GADGET_ZCRefsList, "Double-click a row to go there  (Navigate v" + #ZC_Ver_Navigate$ + ")")
	BindGadgetEvent(#GADGET_ZCRefsList, @ZC_Nav_RefsDoubleClick(), #PB_EventType_LeftDoubleClick)
	ZC_Nav_RefsColours()
EndProcedure

; the References tab filled from gstZCNavRef() and brought forward (the log shown if it was hidden)
Procedure ZC_Nav_RefsShow(sTitle.s)
	Protected iFiles.i, NewMap iSeen.i()

	If IsGadget(#GADGET_ZCRefsList) = 0
		ProcedureReturn
	EndIf

	CompilerIf #CompileWindows
		SendMessage_(GadgetID(#GADGET_ZCRefsList), #WM_SETREDRAW, #False, 0)
	CompilerEndIf

	ClearGadgetItems(#GADGET_ZCRefsList)

	ForEach gstZCNavRef()
		AddGadgetItem(#GADGET_ZCRefsList, -1, GetFilePart(gstZCNavRef()\sFile) + #LF$ + Str(gstZCNavRef()\iLine + 1) + #LF$ + gstZCNavRef()\sText)

		If FindMapElement(iSeen(), LCase(gstZCNavRef()\sFile)) = 0
			iSeen(LCase(gstZCNavRef()\sFile)) = 1
			iFiles + 1
		EndIf

	Next

	CompilerIf #CompileWindows
		SendMessage_(GadgetID(#GADGET_ZCRefsList), #WM_SETREDRAW, #True, 0)
		InvalidateRect_(GadgetID(#GADGET_ZCRefsList), 0, #True)
	CompilerEndIf

	SetGadgetText(#GADGET_ZCRefsHead, sTitle + ":  " + sZC_TrF("%1 place(s) in %2 file(s)", Str(ListSize(gstZCNavRef())), Str(iFiles)) + "      " + sZC_Tr("(double-click a row to go there)"))	; [ZC-Lang4] in the IDE's language
	SetGadgetItemText(#GADGET_ZCLogTabs, #ZC_LogTab_Refs, sZC_Tr("References") + " (" + Str(ListSize(gstZCNavRef())) + ")")	; [ZC-Lang4] in the IDE's language
	FreeMap(iSeen())	; cleanup

	If ErrorLogVisible = 0
		ErrorLog_Show()
	EndIf

	SetGadgetState(#GADGET_ZCLogTabs, #ZC_LogTab_Refs)
	giZCLogTab = #ZC_LogTab_Refs
	ZC_LogTabs_Layout()
EndProcedure

; #ZC_Event_NavRef: a References row double-clicked ([ZC-NavMenu] -1 = the Peek Definition tip clicked)
Procedure ZC_Nav_RefGo(iRow.i)

	If iRow = -1	; [ZC-NavMenu]
		gbZCNavPeekOn = #False

		If *ActiveSource
			SendEditorMessage(#SCI_CALLTIPCANCEL)
		EndIf

		bZC_Nav_Go(gstZCNavPeek\Source, gstZCNavPeek\sFile, gstZCNavPeek\iLine, gstZCNavPeek\iPos, gstZCNavPeek\iLen)
		ProcedureReturn
	EndIf

	If SelectElement(gstZCNavRef(), iRow)
		bZC_Nav_Go(gstZCNavRef()\Source, gstZCNavRef()\sFile, gstZCNavRef()\iLine, gstZCNavRef()\iPos, gstZCNavRef()\iLen)
	EndIf

EndProcedure

; ----------------------------------------------------------------------------------------------------------------
; The commands
; ----------------------------------------------------------------------------------------------------------------

; Go to Definition (Ctrl+F12)
Procedure ZC_NavGotoDef()
	Protected NewList Targets.ZC_JumpTarget()
	Protected stName.String, iKind.i, stDecl.ZC_NavRef, bLocal.b, bHasDecl.b, iHereLine.i, *Here.SourceFile

	If bZC_Nav_Resolve(Targets(), @stName, @iKind, @stDecl, @bLocal, @bHasDecl) = #False
		ChangeStatus(sZC_Tr("Go to Definition: put the cursor on a name first"), 3000)	; [ZC-Lang4] in the IDE's language
		FreeList(Targets())
		ProcedureReturn
	EndIf

	*Here		= *ActiveSource
	iHereLine	= *ActiveSource\CurrentLine - 1

	If bHasDecl = #False
		ChangeStatus(sZC_TrF("Go to Definition: where %1 is made wasn't found", stName\s), 4000)	; [ZC-Lang4] in the IDE's language
	ElseIf stDecl\Source = *Here And stDecl\iLine = iHereLine
		FreeList(Targets())
		ZC_NavFindRefs()	; on the definition already: where it is used instead
		ProcedureReturn
	Else
		bZC_Nav_Go(stDecl\Source, stDecl\sFile, stDecl\iLine, stDecl\iPos, stDecl\iLen)
		ChangeStatus(sZC_TrF("Go to Definition: %1  (Alt+Left: back)", stName\s), 3000)	; [ZC-Lang4] in the IDE's language
	EndIf

	FreeList(Targets())
EndProcedure

; Find All References (Shift+F12)
Procedure ZC_NavFindRefs()
	Protected NewList Targets.ZC_JumpTarget()
	Protected stName.String, iKind.i, stDecl.ZC_NavRef, bLocal.b, bHasDecl.b, *pDecl, sWhat.s

	CompilerIf #CompileWindows
		SetCursor_(LoadCursor_(0, #IDC_WAIT))
	CompilerEndIf

	If bZC_Nav_Resolve(Targets(), @stName, @iKind, @stDecl, @bLocal, @bHasDecl)

		If bHasDecl
			*pDecl = @stDecl
		EndIf

		iZC_Nav_CollectRefs(Targets(), stName\s, iKind, *pDecl, bLocal, gstZCNavRef())
		gsZCNavRefName	= stName\s
		giZCNavRefKind	= iKind

		Select iKind
			Case #ZC_Nav_KindVar

				If bLocal
					sWhat = "References to the local variable %1"	; [ZC-Lang4] in the IDE's language
				Else
					sWhat = "References to the variable %1"	; [ZC-Lang4] in the IDE's language
				EndIf

			Case #ZC_Nav_KindConst	: sWhat = "References to the constant %1"	; [ZC-Lang4] in the IDE's language
			Case #ZC_Nav_KindProc	: sWhat = "References to the procedure %1"	; [ZC-Lang4] in the IDE's language
			Default					: sWhat = "References to %1"	; [ZC-Lang4] in the IDE's language
		EndSelect

		ZC_Nav_RefsShow(sZC_TrF(sWhat, stName\s))	; [ZC-Lang4] in the IDE's language
	Else
		ChangeStatus(sZC_Tr("Find All References: put the cursor on a name first"), 3000)	; [ZC-Lang4] in the IDE's language
	EndIf

	CompilerIf #CompileWindows
		SetCursor_(LoadCursor_(0, #IDC_ARROW))
	CompilerEndIf

	FreeList(Targets())
EndProcedure

; is this a name PureBasic takes? letters, digits and _, not starting with a digit; a $ at the end (variables),
; a # at the start (constants)
Procedure.b bZC_Nav_ValidName(sName.s, iKind.i)
	Protected iPos.i, sChar.s, sBody.s = sName

	If iKind = #ZC_Nav_KindConst

		If Left(sBody, 1) <> "#"
			ProcedureReturn #False
		EndIf

		sBody = Mid(sBody, 2)
	EndIf

	If Right(sBody, 1) = "$"
		sBody = Left(sBody, Len(sBody) - 1)
	EndIf

	If sBody = "" Or FindString("0123456789", Left(sBody, 1))
		ProcedureReturn #False
	EndIf

	For iPos = 1 To Len(sBody)
		sChar = LCase(Mid(sBody, iPos, 1))

		If FindString("abcdefghijklmnopqrstuvwxyz0123456789_", sChar) = 0
			ProcedureReturn #False
		EndIf

	Next

	ProcedureReturn #True
EndProcedure

; [ZC-RenameScope] added 22/12/2026 - the note under the Rename window's file list: what is left alone, and the $ note
; when a $ variable is given a name without the $ (see [ZC-DollarToS])
Procedure.s sZC_Nav_RenameNote(sOld.s, iKind.i, sNew.s)
	Protected sNote.s = sZC_Tr("Not in strings or comments. Files that aren't open are opened (not saved): look them over, Ctrl+Z takes it back in each file.")

	If iKind = #ZC_Nav_KindVar And Right(sOld, 1) = "$" And sNew <> "" And Right(sNew, 1) <> "$"
		sNote + #LF$ + sZC_TrF("The $ goes: %1 is declared as %2 where it is first written, so it stays a string.", sNew, sNew + ".s")
	EndIf

	ProcedureReturn sNote
EndProcedure

; Rename Symbol (Ctrl+Alt+R): every reference changed, file by file, each file one Undo step
; [ZC-RenameScope] 22/12/2026 - one window in place of the two requesters: the new name, All files / This file only, and
; the list of files it will change (places in each, open or not) with a tick box each, so a file can be left out
Procedure ZC_NavRename(sSuggest.s = "")	; [ZC-LintFix] sSuggest added 25/11/2026: the new name offered first (a Linter fix), "" = the name now
	Protected NewList Targets.ZC_JumpTarget(), NewList stRef.ZC_NavRef(), NewMap iFileOf.i()
	Protected NewList sFiles.s()
	Protected NewMap iPlaces.i()		; [ZC-RenameScope] places in each file
	Protected NewMap sNameOf.s()		; [ZC-RenameScope] each file's name as written
	Protected NewMap bUse.b()			; [ZC-RenameScope] the ticked files
	Protected stName.String, iKind.i, stDecl.ZC_NavRef, bLocal.b, bHasDecl.b, *pDecl
	Protected sNew.s, sNewBase.s, sOld.s, sRepl.s, iCount.i, iDone.i, iSkipped.i, iStart.i, *pBuf, *Keep.SourceFile
	Protected sFileKey.s, *pText, iFiles.i, stRange.TextRange
	Protected bToS.b, *pTypeRef				; [ZC-DollarToS]
	Protected iXml.i, iDlg.i, iWin.i, iAsk.i, iName.i, iAll.i, iThis.i, iList.i, iNote.i, iOK.i, iCancel.i	; [ZC-RenameScope]
	Protected iEvent.i, iResult.i, iRow.i, iRows.i, sThisKey.s, iUseFiles.i, iUsePlaces.i, sShow.s, sOpen.s	; [ZC-RenameScope]

	If bZC_Nav_Resolve(Targets(), @stName, @iKind, @stDecl, @bLocal, @bHasDecl) = #False
		ChangeStatus(sZC_Tr("Rename Symbol: put the cursor on a name first"), 3000)	; [ZC-Lang4] in the IDE's language
		ProcedureReturn
	EndIf

	If bHasDecl
		*pDecl = @stDecl
	EndIf

	iCount = iZC_Nav_CollectRefs(Targets(), stName\s, iKind, *pDecl, bLocal, stRef())

	If iCount = 0
		ChangeStatus(sZC_TrF("Rename Symbol: %1 wasn't found anywhere", stName\s), 3000)	; [ZC-Lang4] in the IDE's language
		ProcedureReturn
	EndIf

	If sSuggest = ""			; [ZC-LintFix]
		sSuggest = stName\s
	EndIf

	; the files, in order, with how many places each - and which one is this file
	ForEach stRef()
		sFileKey = LCase(stRef()\sFile) + "|" + Str(stRef()\Source)

		If FindMapElement(iFileOf(), sFileKey) = 0
			iFileOf(sFileKey)	= 1
			sNameOf(sFileKey)	= stRef()\sFile
			AddElement(sFiles())
			sFiles() = sFileKey
		EndIf

		iPlaces(sFileKey) + 1

		If stRef()\Source And stRef()\Source = *ActiveSource
			sThisKey = sFileKey
		EndIf

	Next

	; [ZC-RenameScope] the window (ZC_Navigate.xml "rename")
	iXml = iZC_DlgLang_CatchXML(#PB_Any, ?ZCNavXmlStart, ?ZCNavXmlEnd - ?ZCNavXmlStart)

	If iXml = 0 Or XMLStatus(iXml) <> #PB_XML_Success

		If iXml
			FreeXML(iXml)
		EndIf

		ProcedureReturn
	EndIf

	iDlg = CreateDialog(#PB_Any)

	If iDlg = 0 Or OpenXMLDialog(iDlg, iXml, "rename", #PB_Ignore, #PB_Ignore, #PB_Ignore, #PB_Ignore, WindowID(#WINDOW_Main)) = 0

		If iDlg
			FreeDialog(iDlg)
		EndIf

		FreeXML(iXml)
		ProcedureReturn
	EndIf

	iWin	= DialogWindow(iDlg)
	iAsk	= DialogGadget(iDlg, "TxtAsk")
	iName	= DialogGadget(iDlg, "StrName")
	iAll	= DialogGadget(iDlg, "OptAll")
	iThis	= DialogGadget(iDlg, "OptThis")
	iList	= DialogGadget(iDlg, "LstFiles")
	iNote	= DialogGadget(iDlg, "TxtNote")
	iOK		= DialogGadget(iDlg, "BtnOK")
	iCancel	= DialogGadget(iDlg, "BtnCancel")

	SetWindowTitle(iWin, sZC_Tr("Rename Symbol") + "  (Navigate v" + #ZC_Ver_Navigate$ + ")")
	SetGadgetText(iAsk,		sZC_TrF("Rename %1 (%2 place(s)) to:", stName\s, Str(iCount)))
	SetGadgetText(iName,	sSuggest)
	SetGadgetText(iAll,		sZC_TrF("All files of the program (%1 file(s), %2 place(s))", Str(ListSize(sFiles())), Str(iCount)))
	SetGadgetText(iNote,	sZC_Nav_RenameNote(stName\s, iKind, sSuggest))

	If sThisKey
		SetGadgetText(iThis, sZC_TrF("This file only (%1 place(s))", Str(iPlaces(sThisKey))))
	Else
		SetGadgetText(iThis, sZC_Tr("This file only"))
		DisableGadget(iThis, #True)		; the cursor's file has none of them (it can't happen, but just in case)
	EndIf

	SetGadgetItemText(iList, -1, sZC_Tr("File"), 0)
	SetGadgetItemAttribute(iList, -1, #PB_ListIcon_ColumnWidth, DesktopScaledX(220), 0)
	AddGadgetColumn(iList, 1, sZC_Tr("Places"),	DesktopScaledX(70))
	AddGadgetColumn(iList, 2, sZC_Tr("Open"),	DesktopScaledX(60))
	AddGadgetColumn(iList, 3, sZC_Tr("Folder"),	DesktopScaledX(340))

	ForEach sFiles()

		If sNameOf(sFiles()) <> ""
			sShow = GetFilePart(sNameOf(sFiles()))
		Else
			sShow = sZC_Tr("(new file, not saved)")
		EndIf

		If Val(StringField(sFiles(), 2, "|"))
			sOpen = sZC_Tr("Yes")
		Else
			sOpen = sZC_Tr("No")
		EndIf

		AddGadgetItem(iList, -1, sShow + #LF$ + Str(iPlaces(sFiles())) + #LF$ + sOpen + #LF$ + GetPathPart(sNameOf(sFiles())))
		SetGadgetItemState(iList, CountGadgetItems(iList) - 1, #PB_ListIcon_Checked)
	Next

	SetGadgetState(iAll, 1)
	AddKeyboardShortcut(iWin, #PB_Shortcut_Return,	1)
	AddKeyboardShortcut(iWin, #PB_Shortcut_Escape,	2)
	RefreshDialog(iDlg)
	ResizeWindow(iWin, #PB_Ignore, #PB_Ignore, DesktopScaledX(700), DesktopScaledY(440))
	HideWindow(iWin, #False, #PB_Window_WindowCentered)
	DisableWindow(#WINDOW_Main, #True)
	SetActiveGadget(iName)
	CompilerIf #CompileWindows
		SendMessage_(GadgetID(iName), #EM_SETSEL, 0, -1)	; the name selected, so typing replaces it
	CompilerEndIf

	iRows	= CountGadgetItems(iList)
	iResult	= 0

	Repeat
		iEvent = WaitWindowEvent()

		If EventWindow() <> iWin
			DispatchEvent(iEvent)		; the rest of the IDE carries on as normal
			Continue
		EndIf

		Select iEvent
			Case #PB_Event_CloseWindow
				iResult = 1

			Case #PB_Event_Menu

				Select EventMenu()
					Case 1		; Enter / Rename button: check the name and the ticks
						sNew = Trim(GetGadgetText(iName))

						If sNew = "" Or sNew = stName\s
							iResult = 1
						Else

							If iKind = #ZC_Nav_KindConst And Left(sNew, 1) <> "#"
								sNew = "#" + sNew
							EndIf

							ClearMap(bUse())
							iUseFiles	= 0
							iUsePlaces	= 0

							For iRow = 0 To iRows - 1

								If GetGadgetItemState(iList, iRow) & #PB_ListIcon_Checked
									SelectElement(sFiles(), iRow)
									bUse(sFiles()) = #True
									iUseFiles	+ 1
									iUsePlaces	+ iPlaces(sFiles())
								EndIf

							Next

							If bZC_Nav_ValidName(sNew, iKind) = #False
								MessageRequester(sZC_Tr("Rename Symbol"), sZC_TrF("%1 isn't a name PureBasic takes (letters, digits and _, not starting with a digit).", sNew), #PB_MessageRequester_Warning)	; [ZC-Lang4] in the IDE's language
								SetActiveGadget(iName)
							ElseIf iUseFiles = 0
								MessageRequester(sZC_Tr("Rename Symbol"), sZC_Tr("Tick at least one file."), #PB_MessageRequester_Warning)
							Else
								iResult = 2
							EndIf

						EndIf

					Case 2		; Esc
						iResult = 1

				EndSelect

			Case #PB_Event_Gadget

				Select EventGadget()
					Case iAll, iThis		; tick every file, or only this one

						For iRow = 0 To iRows - 1
							SelectElement(sFiles(), iRow)

							If GetGadgetState(iAll) Or sFiles() = sThisKey
								SetGadgetItemState(iList, iRow, #PB_ListIcon_Checked)
							Else
								SetGadgetItemState(iList, iRow, 0)
							EndIf

						Next

					Case iName

						If EventType() = #PB_EventType_Change
							SetGadgetText(iNote, sZC_Nav_RenameNote(stName\s, iKind, Trim(GetGadgetText(iName))))
						EndIf

					Case iOK
						PostEvent(#PB_Event_Menu, iWin, 1)		; as Enter

					Case iCancel
						iResult = 1

				EndSelect

		EndSelect

	Until iResult

	DisableWindow(#WINDOW_Main, #False)
	FreeDialog(iDlg)
	FreeXML(iXml)
	SetActiveWindow(#WINDOW_Main)

	If iResult <> 2

		If *ActiveSource
			SetActiveGadget(*ActiveSource\EditorGadget)
		EndIf

		ProcedureReturn
	EndIf

	; [ZC-DollarToS] added 04/12/2026 - a $ variable given a name without the $ (Folder$ -> sFolder): it stays a string - the
	; place it is declared (else the first place it is written) gets sFolder.s, every other place plain sFolder
	; [ZC-RenameScope] only in a ticked file
	bToS = Bool(iKind = #ZC_Nav_KindVar And Right(stName\s, 1) = "$" And Right(sNew, 1) <> "$")

	If bToS
		*pTypeRef = 0

		If bHasDecl

			ForEach stRef()

				If stRef()\iLine = stDecl\iLine And stRef()\iPos = stDecl\iPos And stRef()\Source = stDecl\Source And LCase(stRef()\sFile) = LCase(stDecl\sFile)

					If FindMapElement(bUse(), LCase(stRef()\sFile) + "|" + Str(stRef()\Source))
						*pTypeRef = @stRef()
					EndIf

					Break
				EndIf

			Next

		EndIf

		If *pTypeRef = 0

			ForEach stRef()

				If FindMapElement(bUse(), LCase(stRef()\sFile) + "|" + Str(stRef()\Source))
					*pTypeRef = @stRef()
					Break
				EndIf

			Next

		EndIf

	EndIf

	sNewBase	= RemoveString(sNew, "$")
	*Keep		= *ActiveSource
	ZC_Nav_PushBack()

	; file by file: opened when need be, its places changed from the last one up (so the earlier ones don't move)
	ForEach sFiles()

		If FindMapElement(bUse(), sFiles()) = 0		; [ZC-RenameScope] not ticked: left alone
			Continue
		EndIf

		ForEach stRef()

			If LCase(stRef()\sFile) + "|" + Str(stRef()\Source) = sFiles()
				Break
			EndIf

		Next

		If bZC_Nav_ShowSource(stRef()\Source, stRef()\sFile) = #False
			iSkipped + 1
			Continue
		EndIf

		iFiles + 1
		SendEditorMessage(#SCI_BEGINUNDOACTION)
		LastElement(stRef())

		Repeat

			If LCase(stRef()\sFile) + "|" + Str(stRef()\Source) = sFiles()
				iStart	= SendEditorMessage(#SCI_POSITIONFROMLINE, stRef()\iLine) + stRef()\iPos
				*pBuf	= AllocateMemory(stRef()\iLen + 2)
				sOld	= ""

				If *pBuf
					stRange\chrg\cpMin	= iStart
					stRange\chrg\cpMax	= iStart + stRef()\iLen
					stRange\lpstrText	= *pBuf
					SendEditorMessage(#SCI_GETTEXTRANGE, 0, @stRange)
					sOld = PeekS(*pBuf, stRef()\iLen, #PB_UTF8 | #PB_ByteLength)
					FreeMemory(*pBuf)	; cleanup
				EndIf

				; still the old name there? (iKind var: Line and Line$ are one variable - the $ kept as it was written)
				If LCase(RemoveString(sOld, "$")) = LCase(RemoveString(stName\s, "$"))

					If bToS						; [ZC-DollarToS] no $: .s where it is declared
						sRepl = sNewBase
						If @stRef() = *pTypeRef : sRepl + ".s" : EndIf
					ElseIf iKind = #ZC_Nav_KindVar And Right(sOld, 1) = "$"
						sRepl = sNewBase + "$"
					ElseIf iKind = #ZC_Nav_KindVar
						sRepl = sNewBase
					Else
						sRepl = sNew
					EndIf

					*pText = UTF8(sRepl)

					If *pText
						SendEditorMessage(#SCI_SETTARGETRANGE, iStart, iStart + stRef()\iLen)
						SendEditorMessage(#SCI_REPLACETARGET, -1, *pText)
						FreeMemory(*pText)	; cleanup
						iDone + 1
					EndIf

				Else
					iSkipped + 1		; the text there has changed since it was found
				EndIf

			EndIf

		Until PreviousElement(stRef()) = 0

		SendEditorMessage(#SCI_ENDUNDOACTION)

		; [ZC-RenameRescan] added 22/12/2026 - the file read again now (as Replace All does): the IDE only re-reads a
		; file as it is typed in, so a second rename / Find References found the new name in this file only
		FullSourceScan(*ActiveSource)
		UpdateFolding(*ActiveSource, 0, -1)
	Next

	If bZC_Nav_SourceOpen(*Keep)	; back to the file it started in
		bZC_Nav_ShowSource(*Keep, "")
	EndIf

	If iFiles > 0					; [ZC-RenameRescan] the lists of the file shown now
		UpdateProcedureList()
		UpdateVariableViewer()
	EndIf

	ChangeStatus(sZC_TrF("Rename Symbol: %1 -> %2 in %3 place(s), %4 file(s), %5 skipped. Ctrl+Z in a file takes it back.", stName\s, sNew, Str(iDone), Str(iFiles), Str(iSkipped)), 8000)	; [ZC-Lang4] in the IDE's language
	; (the Protected lists and maps are freed by PureBasic when the procedure ends)
EndProcedure

; ----------------------------------------------------------------------------------------------------------------
; Go to Symbol (Ctrl+Alt+T)
; ----------------------------------------------------------------------------------------------------------------

; every named thing that is made somewhere: procedures, macros, structures, interfaces, prototypes, constants, labels,
; modules and globals, in all targets
Procedure ZC_Nav_AllSymbols(List Targets.ZC_JumpTarget(), List stSym.ZC_NavRef())
	Protected NewList stRange.ZC_NavRange()
	Protected *Parser.ParserData, iLine.i, *Item.SourceItem, sKind.s

	ClearList(stSym())

	ForEach Targets()
		*Parser = iZC_TargetParser(@Targets())

		If *Parser = 0 Or *Parser\SourceItemArray = 0
			Continue
		EndIf

		ZC_Nav_Ranges(*Parser, stRange())

		For iLine = 0 To *Parser\SourceItemCount - 1
			*Item = *Parser\SourceItemArray\Line[iLine]\First

			While *Item
				sKind = ""

				If *Item\Position >= 0 And *Item\Name$ <> ""

					Select *Item\Type
						Case #ITEM_Procedure		: sKind = "Procedure"
						Case #ITEM_Macro			: sKind = "Macro"
						Case #ITEM_Structure		: sKind = "Structure"
						Case #ITEM_Interface		: sKind = "Interface"
						Case #ITEM_Prototype		: sKind = "Prototype"
						Case #ITEM_DeclareModule	: sKind = "Module"

						Case #ITEM_Constant

							If bZC_Nav_ConstDecl(*Item)
								sKind = "Constant"
							EndIf

						Case #ITEM_Label

							If *Item\IsDefinition
								sKind = "Label"
							EndIf

						Case #ITEM_Variable, #ITEM_Array, #ITEM_LinkedList, #ITEM_Map

							If iZC_Nav_DeclScope(*Parser, iLine, *Item, Bool(iZC_Nav_RangeAt(stRange(), iLine) <> 0)) = 2
								sKind = "Global"
							EndIf

					EndSelect

				EndIf

				If sKind <> ""
					AddElement(stSym())
					stSym()\Source	= iZC_Nav_TargetSource(@Targets())
					stSym()\sFile	= sZC_Nav_TargetFile(@Targets())
					stSym()\iLine	= iLine
					stSym()\iPos	= *Item\Position
					stSym()\iLen	= *Item\Length
					stSym()\sName	= *Item\Name$
					stSym()\sKind	= sKind
				EndIf

				*Item = *Item\Next
			Wend

		Next
	Next

	FreeList(stRange())
EndProcedure

; the list for what is typed: names that start with it first, then the ones that have it, shortest first
Procedure ZC_Nav_SymFill(iList.i, iInfo.i, sFind.s, List stSym.ZC_NavRef(), List *Shown.ZC_NavRef())
	Protected sLow.s = LCase(Trim(sFind)), iAt.i, iCount.i, sName.s

	ClearList(*Shown())

	ForEach stSym()
		sName = LCase(RemoveString(stSym()\sName, "#"))

		If sLow = ""
			iAt = 1
		Else
			iAt = FindString(sName, RemoveString(sLow, "#"))
		EndIf

		If iAt
			stSym()\sSort = Str(Bool(iAt > 1)) + RSet(Str(Len(sName)), 4, "0") + sName
		EndIf

	Next

	SortStructuredList(stSym(), #PB_Sort_Ascending | #PB_Sort_NoCase, OffsetOf(ZC_NavRef\sSort), #PB_String)
	ClearList(*Shown())

	ForEach stSym()

		If stSym()\sSort <> ""
			AddElement(*Shown())
			*Shown() = @stSym()
		EndIf

	Next

	CompilerIf #CompileWindows
		SendMessage_(GadgetID(iList), #WM_SETREDRAW, #False, 0)
	CompilerEndIf

	ClearGadgetItems(iList)

	ForEach *Shown()

		If iCount >= #ZC_Nav_MaxSymbols
			Break
		EndIf

		AddGadgetItem(iList, -1, *Shown()\sName + #LF$ + sZC_Tr(*Shown()\sKind) + #LF$ + GetFilePart(*Shown()\sFile) + #LF$ + Str(*Shown()\iLine + 1))	; [ZC-Lang4] in the IDE's language
		iCount + 1
	Next

	CompilerIf #CompileWindows
		SendMessage_(GadgetID(iList), #WM_SETREDRAW, #True, 0)
		InvalidateRect_(GadgetID(iList), 0, #True)
	CompilerEndIf

	If iCount
		SetGadgetState(iList, 0)
	EndIf

	If ListSize(*Shown()) > iCount
		SetGadgetText(iInfo, sZC_TrF("%1 match(es), the first %2 shown - type more.", Str(ListSize(*Shown())), Str(iCount)) + "   " + sZC_Tr("Enter: go there   Esc: close"))	; [ZC-Lang4] in the IDE's language
	Else
		SetGadgetText(iInfo, sZC_TrF("%1 match(es) of %2 names.", Str(ListSize(*Shown())), Str(ListSize(stSym()))) + "   " + sZC_Tr("Up / Down: pick") + "   " + sZC_Tr("Enter: go there   Esc: close"))	; [ZC-Lang4] in the IDE's language
	EndIf

	ForEach stSym()		; ready for the next search
		stSym()\sSort = ""
	Next

EndProcedure

; Go to Symbol (Ctrl+Alt+T)
Procedure ZC_NavSymbols()
	Protected NewList Targets.ZC_JumpTarget(), NewList stSym.ZC_NavRef(), NewList *Shown.ZC_NavRef()
	Protected iXml.i, iDlg.i, iWin.i, iFind.i, iList.i, iInfo.i, iEvent.i, bDone.b, iRow.i, *Pick.ZC_NavRef, stGo.ZC_NavRef

	If *ActiveSource = 0 Or *ActiveSource = *ProjectInfo
		ProcedureReturn
	EndIf

	CompilerIf #CompileWindows
		SetCursor_(LoadCursor_(0, #IDC_WAIT))
	CompilerEndIf

	ZC_BuildTargets(Targets())
	ZC_Nav_AllSymbols(Targets(), stSym())

	CompilerIf #CompileWindows
		SetCursor_(LoadCursor_(0, #IDC_ARROW))
	CompilerEndIf

	iXml = iZC_DlgLang_CatchXML(#PB_Any, ?ZCNavXmlStart, ?ZCNavXmlEnd - ?ZCNavXmlStart)	; [ZC-DlgLang] was CatchXML(): the texts in the IDE's language

	If iXml = 0 Or XMLStatus(iXml) <> #PB_XML_Success

		If iXml
			FreeXML(iXml)
		EndIf

		FreeList(Targets()) : FreeList(stSym()) : FreeList(*Shown())
		ProcedureReturn
	EndIf

	iDlg = CreateDialog(#PB_Any)

	If iDlg = 0 Or OpenXMLDialog(iDlg, iXml, "symbols", #PB_Ignore, #PB_Ignore, #PB_Ignore, #PB_Ignore, WindowID(#WINDOW_Main)) = 0

		If iDlg
			FreeDialog(iDlg)
		EndIf

		FreeXML(iXml)
		FreeList(Targets()) : FreeList(stSym()) : FreeList(*Shown())
		ProcedureReturn
	EndIf

	iWin	= DialogWindow(iDlg)
	iFind	= DialogGadget(iDlg, "StrFind")
	iList	= DialogGadget(iDlg, "LstSym")
	iInfo	= DialogGadget(iDlg, "TxtInfo")
	SetWindowTitle(iWin, GetWindowTitle(iWin) + "  v" + #ZC_Ver_Navigate$)

	SetGadgetItemText(iList, -1, sZC_Tr("Name"), 0)	; [ZC-Lang4] in the IDE's language
	SetGadgetItemAttribute(iList, -1, #PB_ListIcon_ColumnWidth, DesktopScaledX(300), 0)
	AddGadgetColumn(iList, 1, sZC_Tr("Kind"),	DesktopScaledX(90))	; [ZC-Lang4] in the IDE's language
	AddGadgetColumn(iList, 2, sZC_Tr("File"),	DesktopScaledX(180))	; [ZC-Lang4] in the IDE's language
	AddGadgetColumn(iList, 3, sZC_Tr("Line"),	DesktopScaledX(60))	; [ZC-Lang4] in the IDE's language

	AddKeyboardShortcut(iWin, #PB_Shortcut_Return,	1)
	AddKeyboardShortcut(iWin, #PB_Shortcut_Escape,	2)
	AddKeyboardShortcut(iWin, #PB_Shortcut_Down,	3)
	AddKeyboardShortcut(iWin, #PB_Shortcut_Up,		4)

	ZC_Nav_SymFill(iList, iInfo, "", stSym(), *Shown())
	RefreshDialog(iDlg)
	ResizeWindow(iWin, #PB_Ignore, #PB_Ignore, DesktopScaledX(760), DesktopScaledY(480))
	HideWindow(iWin, #False, #PB_Window_WindowCentered)
	DisableWindow(#WINDOW_Main, #True)
	SetActiveGadget(iFind)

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

				Select EventMenu()
					Case 1		; Enter: go there
						iRow = GetGadgetState(iList)

						If iRow >= 0 And SelectElement(*Shown(), iRow)
							*Pick = *Shown()
							stGo\Source	= *Pick\Source
							stGo\sFile	= *Pick\sFile
							stGo\iLine	= *Pick\iLine
							stGo\iPos	= *Pick\iPos
							stGo\iLen	= *Pick\iLen
							bDone		= 2
						EndIf

					Case 2		; Esc
						bDone = #True

					Case 3		; Down
						iRow = GetGadgetState(iList)

						If iRow < CountGadgetItems(iList) - 1
							SetGadgetState(iList, iRow + 1)
						EndIf

					Case 4		; Up
						iRow = GetGadgetState(iList)

						If iRow > 0
							SetGadgetState(iList, iRow - 1)
						EndIf

				EndSelect

			Case #PB_Event_Gadget

				Select EventGadget()
					Case iFind

						If EventType() = #PB_EventType_Change
							ZC_Nav_SymFill(iList, iInfo, GetGadgetText(iFind), stSym(), *Shown())
						EndIf

					Case iList

						If EventType() = #PB_EventType_LeftDoubleClick
							PostEvent(#PB_Event_Menu, iWin, 1)	; as Enter
						EndIf

				EndSelect

		EndSelect

	Until bDone

	DisableWindow(#WINDOW_Main, #False)
	FreeDialog(iDlg)
	FreeXML(iXml)
	SetActiveWindow(#WINDOW_Main)

	If bDone = 2
		bZC_Nav_Go(stGo\Source, stGo\sFile, stGo\iLine, stGo\iPos, stGo\iLen)
	ElseIf *ActiveSource
		SetActiveGadget(*ActiveSource\EditorGadget)
	EndIf

	FreeList(Targets())
	FreeList(stSym())
	FreeList(*Shown())
EndProcedure

; ----------------------------------------------------------------------------------------------------------------
; [ZC-NavMenu] The right-click menu: the word under the mouse
; ----------------------------------------------------------------------------------------------------------------

; the word at an editor position (a constant with its #, a string variable with its $), "" = none
Procedure.s sZC_Nav_WordAt(iPos.i)
	Protected iStart.i, iEnd.i, *pBuf, sWord.s, stRange.TextRange

	If *ActiveSource = 0 Or *ActiveSource = *ProjectInfo Or iPos < 0
		ProcedureReturn ""
	EndIf

	iStart	= SendEditorMessage(#SCI_WORDSTARTPOSITION, iPos, 1)
	iEnd	= SendEditorMessage(#SCI_WORDENDPOSITION, iPos, 1)

	If iEnd <= iStart
		ProcedureReturn ""
	EndIf

	If iStart > 0 And SendEditorMessage(#SCI_GETCHARAT, iStart - 1) = '#'
		iStart - 1
	EndIf

	If SendEditorMessage(#SCI_GETCHARAT, iEnd) = '$'
		iEnd + 1
	EndIf

	*pBuf = AllocateMemory(iEnd - iStart + 2)

	If *pBuf
		stRange\chrg\cpMin	= iStart
		stRange\chrg\cpMax	= iEnd
		stRange\lpstrText	= *pBuf
		SendEditorMessage(#SCI_GETTEXTRANGE, 0, @stRange)
		sWord = PeekS(*pBuf, iEnd - iStart, #PB_UTF8 | #PB_ByteLength)
		FreeMemory(*pBuf)	; cleanup
	EndIf

	If FindString("0123456789", Left(sWord, 1))	; a number isn't a name
		sWord = ""
	EndIf

	ProcedureReturn sWord
EndProcedure

; the word for a menu item: the one under the mouse when the menu opened, else the cursor's
Procedure.s sZC_Nav_MenuWord()
	ZC_Nav_FromPopup()

	If *ActiveSource = 0 Or *ActiveSource = *ProjectInfo
		ProcedureReturn ""
	EndIf

	ProcedureReturn sZC_Nav_WordAt(SendEditorMessage(#SCI_GETCURRENTPOS))
EndProcedure

; one right-click menu item: its text with the word, its shortcut kept, greyed out when bOff
Procedure ZC_Nav_PopupItem(iItem.i, sText.s, sWord.s, bOff.b)
	Protected sShort.s

	sText = RemoveString(sText, "&")

	If sWord <> ""
		sText + "   '" + sWord + "'"
	EndIf

	If iItem <= #MENU_LastShortcutItem
		sShort = GetShortcutText(KeyboardShortcuts(iItem))
	EndIf

	If sShort <> ""
		sText + Chr(9) + sShort
	EndIf

	SetMenuItemText(#POPUPMENU, iItem, sText)
	DisableMenuItem(#POPUPMENU, iItem, bOff)
EndProcedure

; just before the right-click menu opens (UserInterface.pb): the items say which word they are for
; [ZC-NavKeyword] added 25/11/2026 - is the word one the Structure Viewer has (a structure, an interface, or a
; constant - its own lists, from the compiler)?
Procedure.b bZC_Nav_InViewer(sWord.s)
	Protected iIndex.i, sLow.s = LCase(sWord)

	If sLow = ""
		ProcedureReturn #False
	EndIf

	If Left(sLow, 1) = "#"
		sLow = Mid(sLow, 2)
	EndIf

	For iIndex = 0 To StructureListSize - 1

		If LCase(StructureList(iIndex)) = sLow Or LCase(StructureList(iIndex)) = "#" + sLow
			ProcedureReturn #True
		EndIf

	Next

	For iIndex = 0 To InterfaceListSize - 1

		If LCase(InterfaceList(iIndex)) = sLow
			ProcedureReturn #True
		EndIf

	Next

	ProcedureReturn #False
EndProcedure

Procedure ZC_Nav_PopupPrepare()
	Protected iPos.i = giZCNavPopupPos, sWord.s, bNone.b, bDebug.b, sLine.s, iLine.i, sFirst.s
	Protected bKeyword.b, iStyle.i		; [ZC-NavKeyword]

	If IsMenu(#POPUPMENU) = 0 Or *ActiveSource = 0 Or *ActiveSource = *ProjectInfo
		ProcedureReturn
	EndIf

	If iPos < 0
		iPos = SendEditorMessage(#SCI_GETCURRENTPOS)
	EndIf

	sWord	= sZC_Nav_WordAt(iPos)
	bNone	= Bool(sWord = "")

	; [ZC-NavKeyword] a PureBasic keyword (Wend, If, EndIf ...: the editor colours it as one - style 2) has no
	; definition, no uses to list and nothing to rename: those items greyed out for it
	iStyle		= SendEditorMessage(#SCI_GETSTYLEAT, iPos)
	bKeyword	= Bool(sWord <> "" And iStyle = 2)
	bDebug	= Bool(GetDebuggerForFile(*ActiveSource) <> 0)
	iLine	= SendEditorMessage(#SCI_LINEFROMPOSITION, iPos)
	sLine	= LCase(Trim(ReplaceString(GetLine(iLine), #TAB$, " ")))
	sFirst	= StringField(sLine, 1, " ")

	ZC_Nav_PopupItem(#MENU_ZCGotoDef,		Language("MenuItem", "ZCGotoDef"),		sWord,	Bool(bNone Or bKeyword))	; [ZC-NavKeyword] (was bNone)
	ZC_Nav_PopupItem(#MENU_ZCPeekDef,		Language("MenuItem", "ZCPeekDef"),		sWord,	Bool(bNone Or bKeyword))	; [ZC-NavKeyword] (was bNone)
	ZC_Nav_PopupItem(#MENU_ZCFindRefs,		Language("MenuItem", "ZCFindRefs"),		sWord,	Bool(bNone Or bKeyword))	; [ZC-NavKeyword] (was bNone)
	ZC_Nav_PopupItem(#MENU_ZCRename,		Language("MenuItem", "ZCRename"),		sWord,	Bool(bNone Or bKeyword))	; [ZC-NavKeyword] (was bNone)

	CompilerIf #ZC_Extract	; [ZC-Extract] added 25/11/2026 - only with lines selected
		ZC_Nav_PopupItem(#MENU_ZCExtract,	Language("MenuItem", "ZCExtract"),		"",		Bool(SendEditorMessage(#SCI_GETSELECTIONSTART) = SendEditorMessage(#SCI_GETSELECTIONEND)))
	CompilerEndIf

	CompilerIf #ZC_Snippets	; [ZC-SnipSave] added 25/11/2026 - only with something selected
		ZC_Nav_PopupItem(#MENU_ZCSnipSave,	Language("MenuItem", "ZCSnipSave"),		"",		Bool(SendEditorMessage(#SCI_GETSELECTIONSTART) = SendEditorMessage(#SCI_GETSELECTIONEND)))
	CompilerEndIf

	If gsZCNavHighlight <> "" And giZCNavHighlightGadget = *ActiveSource\EditorGadget
		ZC_Nav_PopupItem(#MENU_ZCHighlight,	Language("MenuItem", "ZCHighlightOff"),	gsZCNavHighlight,	#False)
	Else
		ZC_Nav_PopupItem(#MENU_ZCHighlight,	Language("MenuItem", "ZCHighlight"),	sWord,	bNone)
	EndIf

	ZC_Nav_PopupItem(#MENU_ZCFindWord,		Language("MenuItem", "ZCFindWord"),		sWord,	bNone)

	CompilerIf #ZC_FlowChart
		ZC_Nav_PopupItem(#MENU_ZCFlowWord,	Language("MenuItem", "ZCFlowWord"),	"",		#False)
	CompilerEndIf

	ZC_Nav_PopupItem(#MENU_ZCStructWord,	Language("MenuItem", "ZCStructWord"),	sWord,	Bool(bNone Or bKeyword Or bZC_Nav_InViewer(sWord) = #False))	; [ZC-NavKeyword] only a structure / interface / constant the viewer has (was bNone)
	ZC_Nav_PopupItem(#MENU_ZCAddWatch,		Language("MenuItem", "ZCAddWatch"),		sWord,	Bool(bNone Or bKeyword Or bDebug = #False))	; [ZC-NavKeyword] + bKeyword

	CompilerIf #ZC_VarPanel
		ZC_Nav_PopupItem(#MENU_ZCShowVar,	Language("MenuItem", "ZCShowVar"),		sWord,	Bool(bNone Or bKeyword Or bDebug = #False))	; [ZC-NavKeyword] + bKeyword
	CompilerEndIf

	ZC_Nav_PopupItem(#MENU_ZCOpenInclude,	Language("MenuItem", "ZCOpenInclude"),	"",		Bool(sFirst <> "includefile" And sFirst <> "xincludefile" And sFirst <> "includebinary"))
	ZC_Nav_PopupItem(#MENU_ZCCopyName,		Language("MenuItem", "ZCCopyName"),		sWord,	bNone)
	ZC_Nav_PopupItem(#MENU_ZCSearchForum,	Language("MenuItem", "ZCSearchForum"),	sWord,	bNone)
EndProcedure

; the lines of a definition, for the Peek tip: a procedure / macro / structure / interface / enumeration to its end
; (16 lines at most), anything else its own line
Procedure.s sZC_Nav_PeekText(*Decl.ZC_NavRef)
	Protected Dim aLine.s(0), iLines.i, iLine.i, sFirst.s, sEnd.s, sOut.s, iMax.i = 16, iShown.i

	If bZC_Nav_SourceOpen(*Decl\Source)
		iLines = iZC_Nav_SplitLines(sZC_Nav_EditorText(*Decl\Source), aLine())
	Else
		iLines = iZC_Nav_SplitLines(sZC_Nav_FileText(*Decl\sFile), aLine())
	EndIf

	If *Decl\iLine >= iLines
		FreeArray(aLine())
		ProcedureReturn ""
	EndIf

	sFirst = LCase(StringField(Trim(ReplaceString(aLine(*Decl\iLine), #TAB$, " ")), 1, " "))
	sFirst = StringField(sFirst, 1, ".")	; Procedure.s -> procedure

	Select sFirst
		Case "procedure", "procedurec", "proceduredll", "procedurecdll"	: sEnd = "endprocedure"
		Case "macro"														: sEnd = "endmacro"
		Case "structure"													: sEnd = "endstructure"
		Case "interface"													: sEnd = "endinterface"
		Case "enumeration", "enumerationbinary"							: sEnd = "endenumeration"
		Case "declaremodule"												: sEnd = "enddeclaremodule"
	EndSelect

	sOut = GetFilePart(*Decl\sFile) + "   " + sZC_TrF("line %1", Str(*Decl\iLine + 1)) + "   " + sZC_Tr("(click here to go there, Esc to close)") + #LF$	; [ZC-Lang4] in the IDE's language

	For iLine = *Decl\iLine To iLines - 1
		sOut	+ ReplaceString(aLine(iLine), #TAB$, "    ") + #LF$
		iShown	+ 1

		If sEnd = "" Or LCase(StringField(Trim(ReplaceString(aLine(iLine), #TAB$, " ")), 1, " ")) = sEnd
			Break
		EndIf

		If iShown >= iMax
			sOut + "    ..." + #LF$
			Break
		EndIf

	Next

	FreeArray(aLine())
	ProcedureReturn RTrim(sOut, #LF$)
EndProcedure

; Peek Definition (Alt+F12): the definition in a tip under the word, without going there
Procedure ZC_NavPeek()
	Protected NewList Targets.ZC_JumpTarget()
	Protected stName.String, iKind.i, stDecl.ZC_NavRef, bLocal.b, bHasDecl.b, sText.s, iPos.i

	If bZC_Nav_Resolve(Targets(), @stName, @iKind, @stDecl, @bLocal, @bHasDecl) And bHasDecl
		sText = sZC_Nav_PeekText(@stDecl)

		If sText <> ""
			gstZCNavPeek\Source	= stDecl\Source
			gstZCNavPeek\sFile		= stDecl\sFile
			gstZCNavPeek\iLine		= stDecl\iLine
			gstZCNavPeek\iPos		= stDecl\iPos
			gstZCNavPeek\iLen		= stDecl\iLen
			iPos = SendEditorMessage(#SCI_WORDSTARTPOSITION, SendEditorMessage(#SCI_GETCURRENTPOS), 1)
			SendEditorMessage(#SCI_CALLTIPSHOW, iPos, ToUTF8(sText))
			gbZCNavPeekOn = #True		; the mouse moving away doesn't close it (ScintillaHighlighting.pb, #SCN_DWELLEND)
		EndIf

	ElseIf stName\s <> ""
		ChangeStatus(sZC_TrF("Peek Definition: where %1 is made wasn't found", stName\s), 3000)	; [ZC-Lang4] in the IDE's language
	EndIf

	FreeList(Targets())
EndProcedure

; Highlight All (Ctrl+Alt+H): every copy of the word in this file boxed (and marked on the minimap); again: cleared
Procedure ZC_NavHighlight()
	Protected sWord.s, iGadget.i, iLen.i, iFound.i, iCount.i, *pFind, iFindLen.i

	If *ActiveSource = 0 Or *ActiveSource = *ProjectInfo
		ProcedureReturn
	EndIf

	iGadget = *ActiveSource\EditorGadget

	; marked already: cleared (the menu item says "Clear Highlight" then)
	If gsZCNavHighlight <> "" And IsGadget(giZCNavHighlightGadget)
		ScintillaSendMessage(giZCNavHighlightGadget, #SCI_SETINDICATORCURRENT, #INDICATOR_ZCHighlight, 0)
		ScintillaSendMessage(giZCNavHighlightGadget, #SCI_INDICATORCLEARRANGE, 0, ScintillaSendMessage(giZCNavHighlightGadget, #SCI_GETLENGTH, 0, 0))

		If giZCNavHighlightGadget = iGadget
			gsZCNavHighlight		= ""
			giZCNavHighlightGadget	= 0
			giZCNavPopupPos			= -1

			CompilerIf #ZC_Minimap
				ZC_MapDraw()
			CompilerEndIf

			ChangeStatus(sZC_Tr("Highlight cleared"), 2000)	; [ZC-Lang4] in the IDE's language
			ProcedureReturn
		EndIf

	EndIf

	sWord = sZC_Nav_MenuWord()

	If sWord = ""
		ChangeStatus(sZC_Tr("Highlight All: put the cursor on a word first"), 3000)	; [ZC-Lang4] in the IDE's language
		ProcedureReturn
	EndIf

	SendEditorMessage(#SCI_INDICSETSTYLE,	#INDICATOR_ZCHighlight, #INDIC_STRAIGHTBOX)
	SendEditorMessage(#SCI_INDICSETFORE,	#INDICATOR_ZCHighlight, RGB(255, 140, 0))
	SendEditorMessage(2523,					#INDICATOR_ZCHighlight, 90)		; SCI_INDICSETALPHA: the fill, see-through
	SendEditorMessage(2510,					#INDICATOR_ZCHighlight, #True)	; SCI_INDICSETUNDER: under the text
	SendEditorMessage(#SCI_SETINDICATORCURRENT, #INDICATOR_ZCHighlight)
	SendEditorMessage(#SCI_INDICATORCLEARRANGE, 0, SendEditorMessage(#SCI_GETLENGTH))

	*pFind = UTF8(sWord)

	If *pFind
		iFindLen	= MemoryStringLength(*pFind, #PB_UTF8 | #PB_ByteLength)
		iLen		= SendEditorMessage(#SCI_GETLENGTH)
		SendEditorMessage(#SCI_SETSEARCHFLAGS, 2)	; SCFIND_WHOLEWORD	; capitals don't matter (PureBasic names don't)
		SendEditorMessage(#SCI_SETTARGETSTART, 0)
		SendEditorMessage(#SCI_SETTARGETEND, iLen)

		Repeat
			iFound = SendEditorMessage(#SCI_SEARCHINTARGET, iFindLen, *pFind)

			If iFound < 0
				Break
			EndIf

			SendEditorMessage(#SCI_INDICATORFILLRANGE, iFound, iFindLen)
			iCount + 1
			SendEditorMessage(#SCI_SETTARGETSTART, iFound + iFindLen)
			SendEditorMessage(#SCI_SETTARGETEND, iLen)
		Until iCount > 100000

		FreeMemory(*pFind)	; cleanup
	EndIf

	gsZCNavHighlight		= sWord
	giZCNavHighlightGadget	= iGadget

	CompilerIf #ZC_Minimap
		ZC_MapDraw()
	CompilerEndIf

	ChangeStatus(sZC_TrF("Highlight All: %1 x '%2' in this file  (Ctrl+Alt+H again, or the right-click menu, to clear)", Str(iCount), sWord), 5000)	; [ZC-Lang4] in the IDE's language
EndProcedure

; Find in Files with the word filled in
Procedure ZC_NavFindWord()
	Protected sWord.s = sZC_Nav_MenuWord()

	OpenGrepWindow()

	If sWord <> "" And IsGadget(#GADGET_Grep_FindWord)
		SetGadgetText(#GADGET_Grep_FindWord, sWord)
		SelectComboBoxText(#GADGET_Grep_FindWord)
	EndIf

EndProcedure

; [ZC-NavNoHelp] 25/11/2026 ZC_NavHelp() taken out with its right-click item - F1 gives Help for the word at the cursor

; the Structure Viewer at the word (it looks at the cursor's word itself)
Procedure ZC_NavStructure()
	sZC_Nav_MenuWord()

	If IsWindow(#WINDOW_StructureViewer)	; open already: it only picks the word when it opens, so closed first (its own way)
		StructureViewerWindowEvents(#PB_Event_CloseWindow)
	EndIf

	OpenStructureViewerWindow()
EndProcedure

; the debugger's Watchlist: the variable added (in the procedure the word is in)
Procedure ZC_NavAddWatch()
	Protected sWord.s = sZC_Nav_MenuWord(), *Debugger.DebuggerData, NewList stRange.ZC_NavRange(), *Range.ZC_NavRange
	Protected sProc.s, *Item.SourceItem, iIndex.i, iCombo.i

	If sWord = "" Or *ActiveSource = 0 Or *ActiveSource = *ProjectInfo
		FreeList(stRange())
		ProcedureReturn
	EndIf

	*Debugger = GetDebuggerForFile(*ActiveSource)

	If *Debugger = 0
		ChangeStatus(sZC_Tr("Add to Watchlist: only while the program is being debugged"), 3000)	; [ZC-Lang4] in the IDE's language
		FreeList(stRange())
		ProcedureReturn
	EndIf

	; the procedure the word is in (its name, as the Watchlist's list shows it: Name())
	UpdateCursorPosition()
	ZC_Nav_Ranges(@*ActiveSource\Parser, stRange())
	*Range = iZC_Nav_RangeAt(stRange(), *ActiveSource\CurrentLine - 1)

	If *Range
		*Item = *ActiveSource\Parser\SourceItemArray\Line[*Range\iFirst]\First

		While *Item

			If *Item\Type = #ITEM_Procedure
				sProc = LCase(*Item\Name$) + "()"
				Break
			EndIf

			*Item = *Item\Next
		Wend

	EndIf

	OpenWatchlistWindow(*Debugger)
	iCombo = *Debugger\Gadgets[#DEBUGGER_GADGET_WatchList_Procedure]
	SetGadgetState(iCombo, 0)		; (main), unless it is in a procedure

	If sProc <> ""

		For iIndex = 1 To CountGadgetItems(iCombo) - 1

			If LCase(GetGadgetItemText(iCombo, iIndex)) = sProc Or Right(LCase(GetGadgetItemText(iCombo, iIndex)), Len(sProc) + 2) = "::" + sProc
				SetGadgetState(iCombo, iIndex)
				Break
			EndIf

		Next

	EndIf

	SetGadgetText(*Debugger\Gadgets[#DEBUGGER_GADGET_WatchList_Variable], sWord)
	WatchList_AddItem(*Debugger)
	FreeList(stRange())
EndProcedure

; Show in Variable Panel: its row picked
Procedure ZC_NavShowVar()

	CompilerIf #ZC_VarPanel
		Protected sWord.s = sZC_Nav_MenuWord()

		If sWord <> ""
			UpdateCursorPosition()

			If iZC_VarPick(sWord, *ActiveSource\FileName$, *ActiveSource\CurrentLine) = #False
				ChangeStatus(sZC_TrF("Show in Variable Panel: %1 isn't in the panel (is the program paused?)", sWord), 3000)	; [ZC-Lang4] in the IDE's language
			EndIf

		EndIf
	CompilerEndIf

EndProcedure

; Open Included File (the IncludeFile line under the mouse)
Procedure ZC_NavOpenInclude()
	ZC_Nav_FromPopup()

	If *ActiveSource And *ActiveSource <> *ProjectInfo
		; the cursor into the IncludeFile word at the start of the line (OpenIncludeOnDoubleClick() starts from there)
		SendEditorMessage(#SCI_GOTOPOS, SendEditorMessage(#SCI_GETLINEINDENTPOSITION, SendEditorMessage(#SCI_LINEFROMPOSITION, SendEditorMessage(#SCI_GETCURRENTPOS))) + 1)
		OpenIncludeOnDoubleClick()
	EndIf

EndProcedure

; Copy Name: the word onto the clipboard, nothing selected
Procedure ZC_NavCopyName()
	Protected sWord.s = sZC_Nav_MenuWord()

	If sWord <> ""
		SetClipboardText(sWord)
		ChangeStatus(sZC_TrF("Copied: %1", sWord), 2000)	; [ZC-Lang4] in the IDE's language
	EndIf

EndProcedure

; Search the PureBasic Forum for the word (in the browser)
Procedure ZC_NavSearchForum()
	Protected sWord.s = RemoveString(sZC_Nav_MenuWord(), "#"), sUrl.s

	If sWord = ""
		ProcedureReturn
	EndIf

	sUrl = "https://www.purebasic.fr/english/search.php?keywords=" + URLEncoder(sWord) + "&terms=all&sf=all&sr=topics"

	CompilerIf #CompileWindows
		RunProgram(sUrl)
	CompilerElseIf #CompileMac
		RunProgram("open", sUrl, "")
	CompilerElse
		RunProgram("xdg-open", sUrl, "")
	CompilerEndIf

EndProcedure

; Flow Chart from here (the line under the mouse)
Procedure ZC_NavFlow()

	CompilerIf #ZC_FlowChart
		ZC_Nav_FromPopup()
		ZC_FlowChartOpen()
	CompilerEndIf

EndProcedure

; at shutdown
Procedure ZC_Nav_Free()
	FreeList(gstZCNavBack())	; cleanup
	FreeList(gstZCNavFwd())
	FreeList(gstZCNavRef())

	If giZCNavRefsFont And IsFont(giZCNavRefsFont)
		FreeFont(giZCNavRefsFont)
	EndIf

EndProcedure

; ----------------------------------------------------------------------------------------------------------------
; [ZC-Lens] added 25/11/2026 - how often each procedure is used, at the end of its Procedure line ("used 5 times",
; "not used"), in grey. Counted in every file the program is made of (the project, the open files, the includes -
; as Find All References); its own calls from inside itself count too. Worked out when the file is saved and when
; the Linter runs (Ctrl+Alt+L) - not while typing. Shift+F12 on the name lists them.
; ----------------------------------------------------------------------------------------------------------------
#ZC_Nav_SciEolSetText	= 2740	; [ZC-Lens] Scintilla 5's end-of-line notes (SCI_EOLANNOTATION...)
#ZC_Nav_SciEolSetStyle	= 2742
#ZC_Nav_SciEolClearAll	= 2744
#ZC_Nav_SciEolSetVisible	= 2745
#ZC_Nav_LensStyle		= 249	; [ZC-Lens] its text style (the Linter's are 250 - 254, the change bars' 247 - 248)
#ZC_Nav_LensGrey		= $8C8C8C

Declare ZC_Scope_Gather()		; [ZC-ScopeColour] below

Procedure ZC_Nav_Lens()
	Protected NewList Targets.ZC_JumpTarget(), NewMap iUses.i()
	Protected *Parser.ParserData, *Item.SourceItem, iLine.i, sText.s, iUsed.i, *pText

	If *ActiveSource = 0 Or *ActiveSource = *ProjectInfo Or *ActiveSource\IsCode = 0 Or *ActiveSource\IsForm
		FreeList(Targets()) : FreeMap(iUses())
		ProcedureReturn
	EndIf

	SortParserData(@*ActiveSource\Parser, *ActiveSource)

	If *ActiveSource\Parser\SourceItemArray = 0
		FreeList(Targets()) : FreeMap(iUses())
		ProcedureReturn
	EndIf

	ZC_Scope_Gather()		; [ZC-ScopeColour] the Globals gathered again too (on save, Ctrl+Alt+L)

	; every call (and @Name()) in every file of the program, counted by name
	ZC_BuildTargets(Targets())

	ForEach Targets()
		*Parser = iZC_TargetParser(@Targets())

		If *Parser And *Parser\SourceItemArray

			For iLine = 0 To *Parser\SourceItemCount - 1
				*Item = *Parser\SourceItemArray\Line[iLine]\First

				While *Item

					If *Item\Type = #ITEM_UnknownBraced And *Item\Position >= 0
						iUses(LCase(*Item\Name$)) + 1
					EndIf

					*Item = *Item\Next
				Wend

			Next

		EndIf

	Next

	; the notes: at the end of each Procedure line of this file
	SendEditorMessage(#ZC_Nav_SciEolClearAll)
	SendEditorMessage(#SCI_STYLESETFORE,	#ZC_Nav_LensStyle, #ZC_Nav_LensGrey)
	SendEditorMessage(#SCI_STYLESETBACK,	#ZC_Nav_LensStyle, Colors(#COLOR_GlobalBackground)\DisplayValue)
	SendEditorMessage(#SCI_STYLESETITALIC,	#ZC_Nav_LensStyle, #True)
	SendEditorMessage(#ZC_Nav_SciEolSetVisible, 1)		; EOLANNOTATION_STANDARD: plain text, no box
	*Parser = @*ActiveSource\Parser

	For iLine = 0 To *Parser\SourceItemCount - 1
		*Item = *Parser\SourceItemArray\Line[iLine]\First

		While *Item

			If *Item\Type = #ITEM_Procedure And *Item\Name$ <> ""
				iUsed = 0

				If FindMapElement(iUses(), LCase(*Item\Name$))
					iUsed = iUses()
				EndIf

				Select iUsed
					Case 0	: sText = "    " + sZC_Tr("not used")	; [ZC-Lang4] in the IDE's language
					Case 1	: sText = "    " + sZC_Tr("used once")	; [ZC-Lang4] in the IDE's language
					Default	: sText = "    " + sZC_TrF("used %1 times", Str(iUsed))	; [ZC-Lang4] in the IDE's language
				EndSelect

				*pText = UTF8(sText)

				If *pText
					SendEditorMessage(#ZC_Nav_SciEolSetText,	iLine, *pText)
					SendEditorMessage(#ZC_Nav_SciEolSetStyle,	iLine, #ZC_Nav_LensStyle)
					FreeMemory(*pText)	; cleanup
				EndIf

				Break		; one per line
			EndIf

			*Item = *Item\Next
		Wend

	Next

	FreeList(Targets())	; cleanup
	FreeMap(iUses())
EndProcedure

; ----------------------------------------------------------------------------------------------------------------
; [ZC-ScopeColour] added 25/11/2026 - global variables in their own colour (gold) wherever they are used, so a global
; stands out from the locals - in a procedure that makes its own variable of the same name, that one isn't coloured;
; one brought in with Shared is. Only the lines on screen are looked at, when the view or the text changes; the
; Globals (Global / Threaded, in every file of the program) are gathered on save, Ctrl+Alt+L and a change of file.
; ----------------------------------------------------------------------------------------------------------------
#ZC_Scope_Gold		= $50B4E6			; [ZC-ScopeColour] RGB(230, 180, 80) as Scintilla wants it ($BBGGRR)

Global NewMap gbZCScopeGlobal.b()		; [ZC-ScopeColour] the Globals' names (small letters, no $)
Global gsZCScopeFor.s					; [ZC-ScopeColour] what they were gathered for ([ZC-ScopeOnce] the program: sZC_Scope_Key())
Global gsZCScopeSeen.s					; [ZC-ScopeColour] what was coloured last (editor, lines on screen, text changes)

; [ZC-ScopeOnce] added 20/12/2026 - the Globals come from every file of the program (ZC_BuildTargets(): the open
; sources, the project's files and all they include) - the same set whichever file is in front. So they are only
; gathered again when that set may have changed (another project, files opened or closed) - and on save and
; Ctrl+Alt+L as before. Before, every change of file gathered them all again (3 s with a 117-file project).
Procedure.s sZC_Scope_Key()
	Protected sKey.s, iSum.i

	PushListPosition(FileList())

	ForEach FileList()
		iSum + @FileList()
	Next

	PopListPosition(FileList())

	sKey = ProjectFile$ + "|" + Str(ListSize(FileList())) + "|" + Str(iSum)	; the project (or none) and which files are open
	ProcedureReturn sKey
EndProcedure

; [ZC-ScopeColour] the Globals of every file of the program
Procedure ZC_Scope_Gather_Inner()	; [ZC-PanelTime] 20/12/2026 renamed: the timing wrapper ZC_Scope_Gather() follows
	Protected NewList Targets.ZC_JumpTarget(), *Parser.ParserData, *Item.SourceItem, iLine.i
	Protected qZCSg.q, qZCParse.q, qZCWalk.q, iZCItems.i	; [ZC-ScopeTime] added 21/12/2026: where its time goes (ZC_StartStop.log only)

	ClearMap(gbZCScopeGlobal())
	gsZCScopeSeen = ""

	If *ActiveSource = 0 Or *ActiveSource = *ProjectInfo Or *ActiveSource\IsCode = 0
		gsZCScopeFor = ""
		FreeList(Targets())
		ProcedureReturn
	EndIf

	gsZCScopeFor = sZC_Scope_Key()		; [ZC-ScopeOnce] 20/12/2026 the program, not the file (was Str(*ActiveSource) + *ActiveSource\FileName$)
	qZCSg = ElapsedMilliseconds()				; [ZC-ScopeTime]
	ZC_BuildTargets(Targets())
	ZC_PanelTime("  scope: build targets (" + Str(ListSize(Targets())) + ")", qZCSg)	; [ZC-ScopeTime]

	ForEach Targets()
		qZCSg = ElapsedMilliseconds()				; [ZC-ScopeTime]
		*Parser = iZC_TargetParser(@Targets())
		qZCParse + (ElapsedMilliseconds() - qZCSg)	; [ZC-ScopeTime]
		qZCSg = ElapsedMilliseconds()

		If *Parser And *Parser\SourceItemArray

			For iLine = 0 To *Parser\SourceItemCount - 1
				*Item = *Parser\SourceItemArray\Line[iLine]\First

				While *Item

					If bZC_Nav_IsVarItem(*Item) And (*Item\Scope = #SCOPE_GLOBAL Or *Item\Scope = #SCOPE_THREADED)
						gbZCScopeGlobal(sZC_Nav_Key(*Item\Name$)) = #True
					EndIf

					iZCItems + 1						; [ZC-ScopeTime]
					*Item = *Item\Next
				Wend

			Next

		EndIf

		qZCWalk + (ElapsedMilliseconds() - qZCSg)	; [ZC-ScopeTime]
	Next

	ZC_StartStopLog("  scope: parsers " + Str(qZCParse) + " ms, walk " + Str(qZCWalk) + " ms, " + Str(iZCItems) + " items")	; [ZC-ScopeTime]

	FreeList(Targets())	; cleanup
EndProcedure

; [ZC-PanelTime] added 20/12/2026 - a timing wrapper round the real one above (only logs while a project loads and 10 s after)
Procedure ZC_Scope_Gather()
	Protected qT.q = ElapsedMilliseconds()

	ZC_Scope_Gather_Inner()
	ZC_PanelTime("ZC_Scope_Gather", qT)
EndProcedure

; [ZC-ScopeColour] the lines on screen: the Globals coloured (SCN_UPDATEUI of the active editor)
Procedure ZC_Scope_Mark(iEditor.i)
	Protected NewList stRange.ZC_NavRange(), NewMap iOwn.i()
	Protected *Parser.ParserData, *Item.SourceItem, *Range.ZC_NavRange, iFirst.i, iLast.i, iLine.i, iLineStart.i
	Protected sKey.s, sSeen.s, iScan.i, bGlobal.b, iCount.i
	Protected iStart.i, iLen.i		; [ZC-LiveLen] the name's place and its length as it is in the editor now

	If gbZCShuttingDown		; [ZC-CloseCrash] added 23/12/2026 - closing: nothing to colour (the files are being freed)
		FreeList(stRange()) : FreeMap(iOwn())
		ProcedureReturn
	EndIf

	If *ActiveSource = 0 Or *ActiveSource = *ProjectInfo Or *ActiveSource\IsCode = 0 Or *ActiveSource\EditorGadget <> iEditor
		FreeList(stRange()) : FreeMap(iOwn())
		ProcedureReturn
	EndIf

	If giZCBulkLoad	; [ZC-ScopeLoad] added 19/12/2026 - not while a project loads its files: the Globals were gathered again for every file (~3 s each); the file in front gets them on its next update
		FreeList(stRange()) : FreeMap(iOwn())
		ProcedureReturn
	EndIf

	If gsZCScopeFor <> sZC_Scope_Key()		; [ZC-ScopeOnce] 20/12/2026 another program (or files opened / closed): its Globals first (was: any other file)
		ZC_Scope_Gather()
	EndIf

	*Parser = @*ActiveSource\Parser

	If *Parser\SourceItemArray = 0
		FreeList(stRange()) : FreeMap(iOwn())
		ProcedureReturn
	EndIf

	iFirst	= ScintillaSendMessage(iEditor, #SCI_DOCLINEFROMVISIBLE, ScintillaSendMessage(iEditor, #SCI_GETFIRSTVISIBLELINE))
	iLast	= ScintillaSendMessage(iEditor, #SCI_DOCLINEFROMVISIBLE, ScintillaSendMessage(iEditor, #SCI_GETFIRSTVISIBLELINE) + ScintillaSendMessage(iEditor, #SCI_LINESONSCREEN) + 1)

	If iLast >= *Parser\SourceItemCount
		iLast = *Parser\SourceItemCount - 1
	EndIf

	If FindMapElement(iZCEditCount(), Str(iEditor))
		iCount = iZCEditCount()
	EndIf

	; the same lines and no change since: nothing to do (colouring sends SCN_UPDATEUI again)
	sSeen = Str(iEditor) + ":" + Str(iFirst) + ":" + Str(iLast) + ":" + Str(iCount) + ":" + Str(MapSize(gbZCScopeGlobal()))

	If sSeen = gsZCScopeSeen Or iLast < iFirst
		FreeList(stRange()) : FreeMap(iOwn())
		ProcedureReturn
	EndIf

	gsZCScopeSeen = sSeen

	ScintillaSendMessage(iEditor, #SCI_INDICSETSTYLE,	#INDICATOR_ZCGlobal, 17)		; INDIC_TEXTFORE: the text in its colour
	ScintillaSendMessage(iEditor, #SCI_INDICSETFORE,	#INDICATOR_ZCGlobal, #ZC_Scope_Gold)
	ScintillaSendMessage(iEditor, #SCI_SETINDICATORCURRENT, #INDICATOR_ZCGlobal)
	iLineStart = ScintillaSendMessage(iEditor, #SCI_POSITIONFROMLINE, iFirst)
	ScintillaSendMessage(iEditor, #SCI_INDICATORCLEARRANGE, iLineStart, ScintillaSendMessage(iEditor, #SCI_GETLINEENDPOSITION, iLast) - iLineStart)

	If MapSize(gbZCScopeGlobal()) = 0
		FreeList(stRange()) : FreeMap(iOwn())
		ProcedureReturn
	EndIf

	ZC_Nav_Ranges(*Parser, stRange())

	For iLine = iFirst To iLast
		*Range = iZC_Nav_RangeAt(stRange(), iLine)

		; a procedure on screen: its own variables (Protected, Static ...: 1) and its Shared ones (2), once
		If *Range And FindMapElement(iOwn(), Str(*Range\iFirst) + ":") = 0
			iOwn(Str(*Range\iFirst) + ":") = 1

			For iScan = *Range\iFirst To *Range\iLast
				*Item = *Parser\SourceItemArray\Line[iScan]\First

				While *Item

					If bZC_Nav_IsVarItem(*Item)

						If *Item\Scope = #SCOPE_SHARED
							iOwn(Str(*Range\iFirst) + ":" + sZC_Nav_Key(*Item\Name$)) = 2
						ElseIf iZC_Nav_DeclScope(*Parser, iScan, *Item, #True) = 1
							iOwn(Str(*Range\iFirst) + ":" + sZC_Nav_Key(*Item\Name$)) = 1
						EndIf

					EndIf

					*Item = *Item\Next
				Wend

			Next

		EndIf

		iLineStart	= ScintillaSendMessage(iEditor, #SCI_POSITIONFROMLINE, iLine)
		*Item		= *Parser\SourceItemArray\Line[iLine]\First

		While *Item

			If bZC_Nav_IsVarItem(*Item) And *Item\Position >= 0 And *Item\Length > 0 And *Item\Type <> #ITEM_UnknownBraced
				sKey	= sZC_Nav_Key(*Item\Name$)
				bGlobal	= Bool(FindMapElement(gbZCScopeGlobal(), sKey) <> 0)

				If *Range And FindMapElement(iOwn(), Str(*Range\iFirst) + ":" + sKey)
					bGlobal = Bool(iOwn() = 2)		; its own one (not coloured), or Shared (coloured)
				EndIf

				If bGlobal
					; [ZC-LiveLen] changed 28/11/2026 - the length of the word in the editor now (was *Item\Length: the parser's
					; length is from its last scan of the line, so a name just made longer - a rename - was coloured short)
					iStart	= iLineStart + *Item\Position
					iLen	= ScintillaSendMessage(iEditor, #SCI_WORDENDPOSITION, iStart, 1) - iStart

					If iLen <= 0
						iLen = *Item\Length
					ElseIf ScintillaSendMessage(iEditor, #SCI_GETCHARAT, iStart + iLen) = '$'	; [ZC-LiveLen2] added 28/11/2026 - a string name's $ coloured too
						iLen + 1																	; (Scintilla doesn't count $ as part of a word)
					EndIf

					ScintillaSendMessage(iEditor, #SCI_INDICATORFILLRANGE, iStart, iLen)
				EndIf

			EndIf

			*Item = *Item\Next
		Wend

	Next

	FreeList(stRange())	; cleanup
	FreeMap(iOwn())
EndProcedure

DataSection
	ZCNavXmlStart:
	IncludeBinary #PB_Compiler_FilePath + "ZC_Navigate.xml"	; [ZC-Navigate]
	ZCNavXmlEnd:
EndDataSection
