; --------------------------------------------------------------------------------------------
;  [ZC-Licence] Copyright (c) 2026 Zeb (github.com/sZebuddi). Written by Zeb & Claude.
;  Part of an unofficial modified PureBasic IDE. Licensed under the GNU GPL v3 -
;  see LICENSE in the project root. Not made or supported by Fantaisie Software.
;  [ZC-Credit] Extra term (GPL v3 s.7b): keep the Zeb & Claude credit - see ZC-NOTICE.txt.
; --------------------------------------------------------------------------------------------
;  [ZC-LintView] New file - added by Zeb & Claude, 2026-11-22
;  Last updated : 29/11/2026 00:55 UK   (version 18 [ZC-SpeedWorth] [Speed?] notes listed (teal) with the faster-way fix);  28/11/2026 20:50 UK   (version 17 [ZC-KeepDollar] a $ name clash offers sName$ - the $ kept, so it stays a string (sName alone would become an Integer));  28/11/2026 20:15 UK   (version 16 [ZC-ClashName] a name clash offers a new name in Zeb's naming - Rename serverID to iServerID, httpRequest$ to sHttpRequest (was the same name, no hint));  28/11/2026 19:25 UK   (version 15 [ZC-TabsAll] Fix: indent the whole file with tabs (the one note for many space-indented lines), one undo step);  28/11/2026 19:18 UK   (version 14 [ZC-DebugRisk] the Str() fix is for the [Risk] note now (rule 15 became a [Risk]));  28/11/2026 18:44 UK   (version 13 [ZC-QuickFix] a fix that changes one line shows it before and after first (bZC_LintFix_AskSetLine()); [ZC-DebugStr] Fix: Debug maths in brackets -> Str(); the fixes are also on the editor's light bulb (ZC_QuickFix.pb));  26/11/2026 15:44 UK   (version 12 [ZC-LintPreview] a [Speed] note: "Show the faster way..." (ZC_LintPreview.pb));  26/11/2026 14:46 UK   (version 11 [ZC-ConstRes] Fix: comment out a constant already defined in the residents);  26/11/2026 07:46 UK   (version 10 [ZC-Lang4] its texts in the IDE's language);  25/11/2026 07:40 UK   (version 9 [ZC-LintFix2] a rename fix looks for the name in the code only, not
;                 in a string or the comment on the line);  25/11/2026 01:30 UK   (version 8 [ZC-LintFix] quick fixes: right-click a note -> Fix it (rename to the prefix asked
;                 for, the return type, tabs for the indent, a CallDebugger commented out, EnableExplicit, the Garbage Cleaner for
;                 a leak, Rename for a clash) / Ignore on this line (; lint-ok) / Go to the line; the file is checked again after);
;                 24/11/2026 17:29 UK   (version 7 [ZC-LintColours] each tag its own colour (iZC_Rules_TagColour()): Clash orange, Advisory yellow,
;                 Style green (were all amber));  24/11/2026 17:21 UK   (version 6 [ZC-LintList] now a list (ListIconGadget) with columns Level | Line | Note: click a column's
;                 title to sort by it (again: the other way round) - it opens most serious first; a filter above it shows one tag
;                 only; a row clicked shows its whole note in the status bar (was a read-only Scintilla, in the file's line order));
;                 24/11/2026 16:56 UK   (version 5 [ZC-LintTags] the new tags: the first row counts each one - Leak, Risk, Clash, Advisory, Style, Speed;
;                 the second column sized for [Advisory], the widest);  24/11/2026 16:27 UK   (version 4 [ZC-LintCols] three lined-up columns: line | [Level] | note (tab stops));  24/11/2026 15:28 UK   (version 3 [ZC-LogTabs] in its own tab (no split with the log); the tab's title shows how many notes);  22/11/2026 22:55 UK   (version 2 [ZC-LintFont] its own font, chosen in Preferences > Tools panel > Options - else the editor's);  22/11/2026 22:30 UK   (version 1)
;
;  The Linter's notes in a read-only list, in the "Linter" tab beside the "Log" tab ([ZC-LogTabs] version 3:
;  was left of the log on a split, #GADGET_ZCLogPair - too narrow once the console came). The tab's title shows
;  how many notes there are, e.g. "Linter (3)".
;
;  [ZC-LintList] version 6 - a list, so the most important can be dealt with first:
;    - a row per note: Level | Line | Note, in the note's colour ([Leak] / [Risk] red, [Clash] / [Advisory] / [Style] amber,
;      [Speed] blue)  [ZC-LintColours] version 7: Clash orange, Advisory yellow, Style green
;    - click a column's title: sorted by it (Level = most serious first, then by line); click it again: the other way round
;    - above it: a filter (All, or one tag - each with how many) and the versions and how many of each tag
;    - click a row: its whole note in the status bar (long notes are cut off at the column's edge);
;      double-click: the editor goes to its line
;    - the rows are read from the active editor's Linter marks and notes (annotations), so they
;      follow the source tabs: after each save (SaveSourceFile) and when another source is shown
;
;  Built in with the Linter (#ZC_Rules); without it (and without the console) the log is alone, as before (#ZC_LogUnit).
; --------------------------------------------------------------------------------------------

CompilerIf Defined(SCI_ANNOTATIONGETTEXT, #PB_Constant) = #False
	#SCI_ANNOTATIONGETTEXT			= 2541
CompilerEndIf

; [ZC-LintList] version 6 - the list replaces the Scintilla view (its styles, tab stops and notification went)
; #GADGET_ZCLintView is now the tab's panel (a ContainerGadget, sized by ZC_LogTabs_Layout()); in it:
;   #GADGET_ZCLintFilter (the filter), #GADGET_ZCLintHead (the versions and counts), #GADGET_ZCLintList (the notes)

#ZC_LintView_ColLevel	= 0		; the columns
#ZC_LintView_ColLine	= 1
#ZC_LintView_ColNote	= 2

Structure ZC_LintViewRow
	iLine.i		; the editor line, 0 based
	iRank.i		; 1 = [Leak] ... 6 = [Speed]: the order of seriousness
	iLevel.i	; 3 = red, 2 = amber, 1 = blue (iZC_Rules_Level())
	sTag.s		; "Leak"
	sText.s		; the note without its tag
	qKey.q		; what it is sorted by (made for each sort)
EndStructure

Global NewList gstZCLintViewRow.ZC_LintViewRow()	; every note of the shown source, in the order shown
Global giZCLintViewGadget.i = -1		; the editor gadget the rows were read from (-1 = none)
Global giZCLintViewSource.i			; and its source (*ActiveSource, kept as a number only to compare)
Global giZCLintViewSortCol.i = #ZC_LintView_ColLevel	; the column sorted by
Global gbZCLintViewSortDown.b		; #True: the other way round
Global giZCLintViewFilter.i			; 0 = all, 1 - 6 = one tag (its rank)
Global giZCLintViewFont.i			; the list's font (#PB_Any), 0 = none loaded
Global Dim gsZCLintViewTag.s(6)		; the tags by rank, and how many of each (index 0: all)
Global Dim giZCLintViewCount.i(6)

; a tag's rank: 1 = [Leak] (most serious) ... 6 = [Speed]
Procedure.i iZC_LintView_Rank(sTag.s)

	Select sTag
		Case "Leak"		: ProcedureReturn 1
		Case "Risk"		: ProcedureReturn 2
		Case "Clash"	: ProcedureReturn 3
		Case "Advisory"	: ProcedureReturn 4
		Case "Style"	: ProcedureReturn 5
	EndSelect

	ProcedureReturn 6
EndProcedure

; [ZC-LintColours] iZC_LintView_Colour(iLevel) went: each tag has its own colour now (iZC_Rules_TagColour())

; colours and font: the Tools panel's colours (when it uses its own), else the editor's; its own font (Preferences), else the editor's
Procedure ZC_LintView_Colours()
	Protected iBack.i, iFore.i, sFont.s, iSize.i, iFlags.i, iNew.i

	If IsGadget(#GADGET_ZCLintList) = 0
		ProcedureReturn
	EndIf

	If ToolsPanelUseColors
		iBack = ToolsPanelBackColor
		iFore = ToolsPanelFrontColor
	Else
		iBack = Colors(#COLOR_GlobalBackground)\DisplayValue
		iFore = Colors(#COLOR_NormalText)\DisplayValue
	EndIf

	SetGadgetColor(#GADGET_ZCLintView,		#PB_Gadget_BackColor,	iBack)	; the panel behind (no flash when it is resized)
	SetGadgetColor(#GADGET_ZCLintHead,		#PB_Gadget_BackColor,	iBack)
	SetGadgetColor(#GADGET_ZCLintHead,		#PB_Gadget_FrontColor,	iFore)
	SetGadgetColor(#GADGET_ZCLintList,		#PB_Gadget_BackColor,	iBack)
	SetGadgetColor(#GADGET_ZCLintList,		#PB_Gadget_FrontColor,	iFore)

	; [ZC-LintFont] its own font (Preferences > Tools panel > Options), else the editor's
	If giZCLintFontUse And gsZCLintFont <> ""
		sFont	= gsZCLintFont
		iSize	= giZCLintFontSize
		iFlags	= giZCLintFontStyle
	Else
		sFont	= EditorFontName$
		iSize	= EditorFontSize
	EndIf

	If sFont <> "" And iSize > 0
		iNew = LoadFont(#PB_Any, sFont, iSize, iFlags)

		If iNew
			SetGadgetFont(#GADGET_ZCLintList, FontID(iNew))

			If giZCLintViewFont And IsFont(giZCLintViewFont)
				FreeFont(giZCLintViewFont)	; cleanup: the old one, now the list has the new one
			EndIf

			giZCLintViewFont = iNew
		EndIf

	EndIf

EndProcedure

; the column titles, the sorted one with its arrow
Procedure ZC_LintView_Titles()
	Protected iCol.i, sTitle.s, sArrow.s

	If gbZCLintViewSortDown
		sArrow = "  " + Chr($25BC)	; down
	Else
		sArrow = "  " + Chr($25B2)	; up
	EndIf

	For iCol = #ZC_LintView_ColLevel To #ZC_LintView_ColNote

		Select iCol
			Case #ZC_LintView_ColLevel	: sTitle = sZC_Tr("Level")	; [ZC-Lang4] in the IDE's language
			Case #ZC_LintView_ColLine	: sTitle = sZC_Tr("Line")	; [ZC-Lang4] in the IDE's language
			Default						: sTitle = sZC_Tr("Note")	; [ZC-Lang4] in the IDE's language
		EndSelect

		If iCol = giZCLintViewSortCol
			sTitle + sArrow
		EndIf

		SetGadgetItemText(#GADGET_ZCLintList, -1, sTitle, iCol)
	Next

EndProcedure

; the list not drawn while it is filled (Windows; GTK draws once anyway)
Procedure ZC_LintView_Redraw(bOn.b)

	CompilerIf #CompileWindows
		SendMessage_(GadgetID(#GADGET_ZCLintList), #WM_SETREDRAW, bOn, 0)

		If bOn
			InvalidateRect_(GadgetID(#GADGET_ZCLintList), 0, #True)
		EndIf

	CompilerEndIf

EndProcedure

; the rows sorted by the chosen column, then the ones the filter lets through put in the list
Procedure ZC_LintView_Fill()
	Protected iItem.i, iOrder.i, iRank.i

	If IsGadget(#GADGET_ZCLintList) = 0
		ProcedureReturn
	EndIf

	iOrder = #PB_Sort_Ascending

	If gbZCLintViewSortDown
		iOrder = #PB_Sort_Descending
	EndIf

	If giZCLintViewSortCol = #ZC_LintView_ColNote
		SortStructuredList(gstZCLintViewRow(), iOrder | #PB_Sort_NoCase, OffsetOf(ZC_LintViewRow\sText), #PB_String)
	Else

		ForEach gstZCLintViewRow()

			If giZCLintViewSortCol = #ZC_LintView_ColLevel	; most serious first, then by line
				gstZCLintViewRow()\qKey = gstZCLintViewRow()\iRank * 100000000 + gstZCLintViewRow()\iLine
			Else											; by line, then most serious first
				gstZCLintViewRow()\qKey = gstZCLintViewRow()\iLine * 10 + gstZCLintViewRow()\iRank
			EndIf

		Next

		SortStructuredList(gstZCLintViewRow(), iOrder, OffsetOf(ZC_LintViewRow\qKey), #PB_Quad)
	EndIf

	ZC_LintView_Titles()

	; the list filled again, without drawing every row as it goes in
	ZC_LintView_Redraw(#False)
	ClearGadgetItems(#GADGET_ZCLintList)

	ForEach gstZCLintViewRow()
		iRank = gstZCLintViewRow()\iRank

		If giZCLintViewFilter = 0 Or giZCLintViewFilter = iRank
			AddGadgetItem(#GADGET_ZCLintList, -1, "[" + sZC_Tr(gstZCLintViewRow()\sTag) + "]" + #LF$ + Str(gstZCLintViewRow()\iLine + 1) + #LF$ + gstZCLintViewRow()\sText)	; [ZC-Lang4] in the IDE's language
			iItem = CountGadgetItems(#GADGET_ZCLintList) - 1
			SetGadgetItemData(#GADGET_ZCLintList, iItem, gstZCLintViewRow()\iLine)			; what a double-click goes to
			SetGadgetItemColor(#GADGET_ZCLintList, iItem, #PB_Gadget_FrontColor, iZC_Rules_TagColour("[" + gstZCLintViewRow()\sTag + "]"), -1)	; every column
		EndIf

	Next

	ZC_LintView_Redraw(#True)
EndProcedure

; a column's title clicked: sorted by it (the same one again: the other way round)
Procedure ZC_LintView_ColumnClick()
	Protected iCol.i = GetGadgetAttribute(#GADGET_ZCLintList, #PB_ListIcon_ClickedColumn)

	If iCol = giZCLintViewSortCol
		gbZCLintViewSortDown = Bool(gbZCLintViewSortDown = #False)
	Else
		giZCLintViewSortCol		= iCol
		gbZCLintViewSortDown	= #False
	EndIf

	ZC_LintView_Fill()
EndProcedure

; a row clicked: its whole note in the status bar (a long one is cut off at the column's edge)
Procedure ZC_LintView_RowClick()
	Protected iItem.i = GetGadgetState(#GADGET_ZCLintList)

	If iItem >= 0
		ChangeStatus(sZC_Tr("Line") + " " + GetGadgetItemText(#GADGET_ZCLintList, iItem, #ZC_LintView_ColLine) + "  " + GetGadgetItemText(#GADGET_ZCLintList, iItem, #ZC_LintView_ColLevel) + "  " + GetGadgetItemText(#GADGET_ZCLintList, iItem, #ZC_LintView_ColNote), 10000)	; [ZC-Lang4] in the IDE's language
	EndIf

EndProcedure

; a row double-clicked: its line sent to the main loop (going to a line from inside a gadget's bound event can leave the
; editor without the focus)
Procedure ZC_LintView_DoubleClick()
	Protected iItem.i = GetGadgetState(#GADGET_ZCLintList)

	If iItem >= 0
		PostEvent(#ZC_Event_LintJump, #WINDOW_Main, 0, 0, GetGadgetItemData(#GADGET_ZCLintList, iItem))
	EndIf

EndProcedure

; the filter changed: only that tag (or all)
Procedure ZC_LintView_FilterChange()
	giZCLintViewFilter = GetGadgetState(#GADGET_ZCLintFilter)

	If giZCLintViewFilter < 0
		giZCLintViewFilter = 0
	EndIf

	ZC_LintView_Fill()
EndProcedure

; the filter's entries, each with how many ("Clash (14)"); the chosen one stays chosen
Procedure ZC_LintView_FilterItems()
	Protected iRank.i

	ClearGadgetItems(#GADGET_ZCLintFilter)
	AddGadgetItem(#GADGET_ZCLintFilter, -1, sZC_Tr("All") + " (" + Str(giZCLintViewCount(0)) + ")")	; [ZC-Lang4] in the IDE's language

	For iRank = 1 To 6
		AddGadgetItem(#GADGET_ZCLintFilter, -1, sZC_Tr(gsZCLintViewTag(iRank)) + " (" + Str(giZCLintViewCount(iRank)) + ")")	; [ZC-Lang4] in the IDE's language
	Next

	SetGadgetState(#GADGET_ZCLintFilter, giZCLintViewFilter)
EndProcedure

; the panel's gadgets laid out (ZC_LogTabs_Layout() sizes the panel to the tab first)
Procedure ZC_LintView_Layout()
	Protected iWidth.i, iHeight.i, iRowH.i, iFilterW.i, iNoteW.i
	Protected lW.l, lH.l

	If IsGadget(#GADGET_ZCLintList) = 0
		ProcedureReturn
	EndIf

	iWidth	= GadgetWidth(#GADGET_ZCLintView)
	iHeight	= GadgetHeight(#GADGET_ZCLintView)

	GetRequiredSize(#GADGET_ZCLintFilter, @lW, @lH)
	iRowH		= lH
	iFilterW	= DesktopScaledX(130)

	ResizeGadget(#GADGET_ZCLintFilter,	0,				0,			iFilterW,				iRowH)
	ResizeGadget(#GADGET_ZCLintHead,	iFilterW + 8,	3,			iWidth - iFilterW - 8,	iRowH - 3)
	ResizeGadget(#GADGET_ZCLintList,	0,				iRowH + 2,	iWidth,					iHeight - iRowH - 2)

	; the Note column takes what is left
	iNoteW = iWidth - GetGadgetItemAttribute(#GADGET_ZCLintList, 0, #PB_ListIcon_ColumnWidth, #ZC_LintView_ColLevel) - GetGadgetItemAttribute(#GADGET_ZCLintList, 0, #PB_ListIcon_ColumnWidth, #ZC_LintView_ColLine) - DesktopScaledX(24)

	If iNoteW < DesktopScaledX(200)
		iNoteW = DesktopScaledX(200)
	EndIf

	SetGadgetItemAttribute(#GADGET_ZCLintList, 0, #PB_ListIcon_ColumnWidth, iNoteW, #ZC_LintView_ColNote)
EndProcedure

; ----------------------------------------------------------------------------------------------------------------
; [ZC-LintFix] added 25/11/2026 - quick fixes: right-click a note -> Fix it / Ignore on this line / Go to its line
; ----------------------------------------------------------------------------------------------------------------
; The note's own words say what to do, so the fix is read from them:
;   [Style] ... -> consider prefixing -> sName    Rename Symbol with the new name filled in (every place it is used)
;   [Style] ... -> consider Procedure.s Name()    the return type put on the Procedure line
;   [Style] indented with spaces - use tabs       the line's indent turned into tabs (Preferences tab length)
;   [Clash] ... uses the same name as ...         Rename Symbol (you type the new name)
;   [Advisory] CallDebugger is still here         the line commented out (only when CallDebugger is alone on it)
;   [Advisory] no EnableExplicit in this file     EnableExplicit put in after the file's first comment lines
;   [Leak] ... no Free...                         the Garbage Cleaner opened (it writes the Free lines, after showing them)
; Every note can be silenced: "; lint-ok" added at the end of its line. After a fix the file is checked again.

#ZC_LintFix_None		= 0
#ZC_LintFix_Rename		= 1
#ZC_LintFix_RetType		= 2
#ZC_LintFix_Tabs		= 3
#ZC_LintFix_Debugger	= 4
#ZC_LintFix_Explicit	= 5
#ZC_LintFix_Cleaner		= 6
#ZC_LintFix_Speed		= 8		; [ZC-LintPreview] added 26/11/2026 - a [Speed] note: the faster way shown (ZC_LintPreview.pb)
#ZC_LintFix_ConstRes	= 7		; [ZC-ConstRes] added 26/11/2026 - the line of a constant PureBasic already has, commented out
#ZC_LintFix_TabsAll	= 10	; [ZC-TabsAll] added 28/11/2026 - every space-indented line of the file indented with tabs
#ZC_LintFix_DebugStr	= 9		; [ZC-DebugStr] added 28/11/2026 - Debug "x" + (a / b) -> Debug "x" + Str(a / b)

Global giZCLintFixMenu.i			; the right-click menu (#PB_Any, made once)
Global giZCLintFixRe.i				; finds the names in a note (#PB_Any, made once)
Global giZCLintFixLine.i = -1		; the note the menu is for: its line (0 based), -1 = none
Global giZCLintFixKind.i			; #ZC_LintFix_...
Global gsZCLintFixOld.s				; the name now (Rename), the type letter (RetType)
Global gsZCLintFixNew.s				; the new name offered (Rename)
Global gsZCLintFixNote.s			; [ZC-LintPreview] added 26/11/2026 - the note the menu is for (its English text)

; the name in a part of a note: "List Rep.s()" -> "Rep", "Procedure.s Name()" -> "Name", "the constant #Max" -> "#Max"
; (words after a . are types; the note's own words and PureBasic's keywords in it are passed over - the last one left)
Procedure.s sZC_LintFix_Name(sPart.s)
	Protected sName.s, sWord.s, iPos.i
	Protected sSkip.s = ",global,list,map,array,procedure,procedurec,proceduredll,procedurecdll,the,constant,parameter,newlist,newmap,dim,protected,static,shared,define,threaded,"

	If giZCLintFixRe = 0
		giZCLintFixRe = CreateRegularExpression(#PB_Any, "[*#]?[A-Za-z_][A-Za-z0-9_]*\$?")
	EndIf

	If giZCLintFixRe And ExamineRegularExpression(giZCLintFixRe, sPart)

		While NextRegularExpressionMatch(giZCLintFixRe)
			sWord	= RegularExpressionMatchString(giZCLintFixRe)
			iPos	= RegularExpressionMatchPosition(giZCLintFixRe)

			If iPos > 1 And Mid(sPart, iPos - 1, 1) = "."		; a type (.s, .Point)
				Continue
			EndIf

			If FindString(sSkip, "," + LCase(sWord) + ",")
				Continue
			EndIf

			sName = sWord
		Wend

	EndIf

	ProcedureReturn sName
EndProcedure

; [ZC-ClashName] added 28/11/2026 - a name for one that clashes with PureBasic's, in Zeb's naming: a $ name -> sName$,
; a pointer -> *pName, a constant -> #MyName, anything else -> iName (Rename Symbol still asks: it can be changed there)
; [ZC-KeepDollar] changed 28/11/2026 - a $ name keeps its $ (was sName): Rename Symbol writes the same name everywhere,
; so httpRequest$ -> sHttpRequest would leave the parameter untyped - an Integer - and the code broken. sHttpRequest$ is
; still a string everywhere; to make it sHttpRequest.s the declaration has to change by hand
Procedure.s sZC_LintFix_ClashName(sOld.s)
	Protected sBare.s

	Select Left(sOld, 1)
		Case "#"
			ProcedureReturn "#My" + UCase(Mid(sOld, 2, 1)) + Mid(sOld, 3)
		Case "*"
			sBare = Mid(sOld, 2)
			ProcedureReturn "*p" + UCase(Left(sBare, 1)) + Mid(sBare, 2)
	EndSelect

	If Right(sOld, 1) = "$"
		sBare = Left(sOld, Len(sOld) - 1)
		ProcedureReturn "s" + UCase(Left(sBare, 1)) + Mid(sBare, 2) + "$"	; [ZC-KeepDollar] the $ kept (was dropped)
	EndIf

	ProcedureReturn "i" + UCase(Left(sOld, 1)) + Mid(sOld, 2)
EndProcedure

; what the note can be fixed with: the kind (and the names) in the globals, the menu text back ("" = no fix)
Procedure.s sZC_LintFix_Work(sTag.s, sText.s)
	Protected iAt.i, sPart.s, sCode.s, sLow.s

	giZCLintFixKind	= #ZC_LintFix_None
	gsZCLintFixOld	= ""
	gsZCLintFixNew	= ""
	sTag			= LCase(sTag)

	Select sTag
		Case "style"

			If FindString(sText, "-> consider prefixing ->")
				iAt = FindString(sText, " is of type ")

				If iAt = 0
					iAt = FindString(sText, " returns type ")
				EndIf

				If iAt
					gsZCLintFixOld = sZC_LintFix_Name(Left(sText, iAt - 1))
					gsZCLintFixNew = sZC_LintFix_Name(Mid(sText, FindString(sText, "-> consider prefixing ->") + 24))
				EndIf

				CompilerIf #ZC_Navigate

					If gsZCLintFixOld <> "" And gsZCLintFixNew <> "" And gsZCLintFixOld <> gsZCLintFixNew
						giZCLintFixKind = #ZC_LintFix_Rename
						ProcedureReturn sZC_TrF("Rename %1 to %2 (everywhere it is used)...", gsZCLintFixOld, gsZCLintFixNew)	; [ZC-Lang4] in the IDE's language
					EndIf

				CompilerEndIf

			ElseIf FindString(sText, "-> consider Procedure.")
				gsZCLintFixOld = Mid(sText, FindString(sText, "-> consider Procedure.") + 22, 1)

				If gsZCLintFixOld <> "" And FindString("bacwuliqfds", LCase(gsZCLintFixOld))
					giZCLintFixKind = #ZC_LintFix_RetType
					ProcedureReturn sZC_TrF("Make it Procedure.%1", gsZCLintFixOld)	; [ZC-Lang4] in the IDE's language
				EndIf

			ElseIf FindString(sText, " lines are indented with spaces")	; [ZC-TabsAll] added 28/11/2026 - the one note for the file
				giZCLintFixKind = #ZC_LintFix_TabsAll
				ProcedureReturn sZC_Tr("Indent the whole file with tabs...")

			ElseIf FindString(sText, "indented with spaces")
				giZCLintFixKind = #ZC_LintFix_Tabs
				ProcedureReturn sZC_Tr("Indent this line with tabs")	; [ZC-Lang4] in the IDE's language
			EndIf

		Case "risk"		; [ZC-DebugRisk] added 28/11/2026 - rule 15 (was under "style"): a bracket joined to the text -> Str()
			sPart = "a bracket can't be joined to the text: "

			If FindString(sText, sPart) And FindString(sText, " -> consider Str(")
				iAt				= FindString(sText, sPart) + Len(sPart)
				gsZCLintFixOld	= Mid(sText, iAt, FindString(sText, " -> consider Str(") - iAt)

				If Left(gsZCLintFixOld, 1) = "(" And Right(gsZCLintFixOld, 1) = ")"
					giZCLintFixKind = #ZC_LintFix_DebugStr
					ProcedureReturn sZC_TrF("Make it Str%1", gsZCLintFixOld)
				EndIf

			EndIf

		Case "clash"
			iAt = FindString(sText, " uses the same name as ")

			If iAt
				gsZCLintFixOld = sZC_LintFix_Name(Left(sText, iAt - 1))
			EndIf

			CompilerIf #ZC_Navigate

				If gsZCLintFixOld <> ""
					gsZCLintFixNew	= sZC_LintFix_ClashName(gsZCLintFixOld)	; [ZC-ClashName] a new name offered (was the same name: no hint what to)
					giZCLintFixKind	= #ZC_LintFix_Rename
					ProcedureReturn sZC_TrF("Rename %1 to %2 (everywhere it is used)...", gsZCLintFixOld, gsZCLintFixNew)	; [ZC-ClashName] (was "Rename %1 (everywhere it is used)...")
				EndIf

			CompilerEndIf

		Case "advisory"

			If FindString(sText, "CallDebugger")
				sCode	= Trim(ReplaceString(GetLine(giZCLintFixLine), #TAB$, " "))
				sLow	= LCase(sCode)

				; only CallDebugger on the line (a comment after it is fine): commented out as a whole
				If Left(sLow, 12) = "calldebugger" And (Len(sLow) = 12 Or Left(Trim(Mid(sLow, 13)), 1) = ";" Or Trim(Mid(sLow, 13)) = "")
					giZCLintFixKind = #ZC_LintFix_Debugger
					ProcedureReturn sZC_Tr("Comment out the CallDebugger line")	; [ZC-Lang4] in the IDE's language
				EndIf

			ElseIf FindString(sText, "no EnableExplicit")
				giZCLintFixKind = #ZC_LintFix_Explicit
				ProcedureReturn sZC_Tr("Put EnableExplicit at the top of the file")	; [ZC-Lang4] in the IDE's language

			ElseIf FindString(sText, ": constant already defined in the residents")	; [ZC-ConstRes] added 26/11/2026
				giZCLintFixKind = #ZC_LintFix_ConstRes
				ProcedureReturn sZC_Tr("Comment out this line")
			EndIf

		Case "speed", "speed?"	; [ZC-LintPreview] added 26/11/2026  [ZC-SpeedWorth] + "speed?" (unsure it's worth it - the same fix)
			giZCLintFixKind = #ZC_LintFix_Speed
			ProcedureReturn sZC_Tr("Show the faster way...")

		Case "leak"

			CompilerIf #ZC_Cleanup
				giZCLintFixKind = #ZC_LintFix_Cleaner
				ProcedureReturn sZC_Tr("Open the Garbage Cleaner (writes the missing Free lines)...")	; [ZC-Lang4] in the IDE's language
			CompilerEndIf

	EndSelect

	ProcedureReturn ""
EndProcedure

; [ZC-LintFix2] added 25/11/2026 - the line with its strings and comment blanked out (spaces, so every place stays
; where it was) - a name is only looked for in the code
Procedure.s sZC_LintFix_Blank(sLine.s)
	Protected iPos.i, sChar.s, iQuote.i, sOut.s

	For iPos = 1 To Len(sLine)
		sChar = Mid(sLine, iPos, 1)

		If iQuote

			If (iQuote = 1 And sChar = #DQUOTE$) Or (iQuote = 2 And sChar = "'")
				iQuote = 0
			EndIf

			sChar = " "
		ElseIf sChar = #DQUOTE$
			iQuote = 1
		ElseIf sChar = "'"
			iQuote = 2
		ElseIf sChar = ";"
			sOut + Space(Len(sLine) - iPos + 1)
			Break
		EndIf

		sOut + sChar
	Next

	ProcedureReturn sOut
EndProcedure

; one line of the editor replaced (its line end kept), as one undo step
Procedure ZC_LintFix_SetLine(iLine.i, sNew.s)
	Protected iStart.i, iEnd.i, *pText

	iStart	= SendEditorMessage(#SCI_POSITIONFROMLINE, iLine)
	iEnd	= SendEditorMessage(#SCI_GETLINEENDPOSITION, iLine)

	If *ActiveSource\Parser\Encoding = 1
		*pText = UTF8(sNew)
	Else
		*pText = Ascii(sNew)
	EndIf

	If *pText
		SendEditorMessage(#SCI_BEGINUNDOACTION)
		SendEditorMessage(#SCI_SETTARGETRANGE, iStart, iEnd)
		SendEditorMessage(#SCI_REPLACETARGET, -1, *pText)
		SendEditorMessage(#SCI_ENDUNDOACTION)
		FreeMemory(*pText)	; cleanup
	EndIf

EndProcedure

; [ZC-QuickFix] added 28/11/2026 - a one-line fix shown before and after first (tabs shown as 4 spaces); #True = it was made
Procedure.b bZC_LintFix_AskSetLine(iLine.i, sNew.s)
	Protected sOld.s = GetLine(iLine), sAsk.s

	If sNew = sOld
		ProcedureReturn #False
	EndIf

	sAsk = sZC_TrF("Line %1 now:", Str(iLine + 1)) + #LF$ + "    " + Trim(ReplaceString(sOld, #TAB$, "    ")) + #LF$ + #LF$
	sAsk + sZC_Tr("After the fix:") + #LF$ + "    " + Trim(ReplaceString(sNew, #TAB$, "    ")) + #LF$ + #LF$
	sAsk + sZC_Tr("Make the change?  (Ctrl+Z takes it back)")

	If MessageRequester(sZC_Tr("Linter - Fix"), sAsk, #PB_MessageRequester_YesNo | #PB_MessageRequester_Info) <> #PB_MessageRequester_Yes
		ProcedureReturn #False
	EndIf

	ZC_LintFix_SetLine(iLine, sNew)
	ProcedureReturn #True
EndProcedure

; the indent of a line as tabs (spaces and tabs mixed counted to their columns; spaces left over stay)
Procedure.s sZC_LintFix_TabIndent(sLine.s)
	Protected iChar.i, iCol.i, iTab.i = TabLength, sChar.s

	If iTab < 1
		iTab = 4
	EndIf

	For iChar = 1 To Len(sLine)
		sChar = Mid(sLine, iChar, 1)

		If sChar = " "
			iCol + 1
		ElseIf sChar = #TAB$
			iCol = (iCol / iTab + 1) * iTab
		Else
			Break
		EndIf

	Next

	ProcedureReturn RSet("", iCol / iTab, #TAB$) + Space(iCol % iTab) + Mid(sLine, iChar)
EndProcedure

; [ZC-Lang4] added 26/11/2026 - the English tag of a row (the Level column shows it in the IDE's language,
; the quick fixes go by the English one): "[Leck]" -> "Leak"
Procedure.s sZC_LintView_EnglishTag(sShown.s)
	Protected iRank.i

	sShown = Trim(RemoveString(RemoveString(sShown, "["), "]"))

	For iRank = 1 To 6

		If sShown = sZC_Tr(gsZCLintViewTag(iRank)) Or sShown = gsZCLintViewTag(iRank)
			ProcedureReturn gsZCLintViewTag(iRank)
		EndIf

	Next

	ProcedureReturn sShown
EndProcedure

; a note right-clicked: the menu for it
Procedure ZC_LintFix_Menu()
	Protected iItem.i = GetGadgetState(#GADGET_ZCLintList), sFix.s

	If iItem < 0 Or *ActiveSource = 0 Or *ActiveSource <> giZCLintViewSource Or *ActiveSource\EditorGadget <> giZCLintViewGadget
		ProcedureReturn
	EndIf

	giZCLintFixLine	= GetGadgetItemData(#GADGET_ZCLintList, iItem)
	sFix			= sZC_LintFix_Work(sZC_LintView_EnglishTag(GetGadgetItemText(#GADGET_ZCLintList, iItem, #ZC_LintView_ColLevel)), GetGadgetItemText(#GADGET_ZCLintList, iItem, #ZC_LintView_ColNote))	; [ZC-Lang4] in the IDE's language
	gsZCLintFixNote	= GetGadgetItemText(#GADGET_ZCLintList, iItem, #ZC_LintView_ColNote)	; [ZC-LintPreview] added 26/11/2026

	If giZCLintFixMenu = 0		; made once, the first time it is needed
		giZCLintFixMenu = CreatePopupMenu(#PB_Any)

		If giZCLintFixMenu
			MenuItem(#MENU_ZCLintFix,		sZC_Tr("Fix"))	; [ZC-Lang4] in the IDE's language
			MenuItem(#MENU_ZCLintIgnore,	sZC_Tr("Ignore on this line") + "  (; lint-ok)")	; [ZC-Lang4] in the IDE's language
			MenuBar()
			MenuItem(#MENU_ZCLintGo,		sZC_Tr("Go to the line"))	; [ZC-Lang4] in the IDE's language
		EndIf

	EndIf

	If giZCLintFixMenu

		If sFix = ""
			SetMenuItemText(giZCLintFixMenu, #MENU_ZCLintFix, sZC_Tr("Fix  (none for this note)"))	; [ZC-Lang4] in the IDE's language
		ElseIf giZCLintFixKind = #ZC_LintFix_Speed	; [ZC-LintPreview] added 26/11/2026 - "Show the faster way..." on its own (no "Fix:")
			SetMenuItemText(giZCLintFixMenu, #MENU_ZCLintFix, sFix)
		Else
			SetMenuItemText(giZCLintFixMenu, #MENU_ZCLintFix, sZC_Tr("Fix") + ": " + sFix)	; [ZC-Lang4] in the IDE's language
		EndIf

		DisableMenuItem(giZCLintFixMenu, #MENU_ZCLintFix, Bool(sFix = ""))
		DisplayPopupMenu(giZCLintFixMenu, WindowID(#WINDOW_Main))	; its events come to the main window (MainMenuEvent)
	EndIf

EndProcedure

; a menu item chosen (MainMenuEvent): #MENU_ZCLintFix / #MENU_ZCLintIgnore / #MENU_ZCLintGo
Procedure ZC_LintFix_Do(iMenu.i)
	Protected iLine.i = giZCLintFixLine, sLine.s, iCol.i, iAt.i, iLines.i, iTop.i, sTop.s, bCheck.b

	giZCLintFixLine = -1		; used once

	If iLine < 0 Or *ActiveSource = 0 Or *ActiveSource <> giZCLintViewSource Or *ActiveSource\EditorGadget <> giZCLintViewGadget
		ProcedureReturn			; another source by now
	EndIf

	If iLine >= SendEditorMessage(#SCI_GETLINECOUNT)
		ProcedureReturn
	EndIf

	sLine = GetLine(iLine)

	Select iMenu
		Case #MENU_ZCLintGo
			ZC_LintView_Jump(iLine)

		Case #MENU_ZCLintIgnore
			bCheck = bZC_LintFix_AskSetLine(iLine, RTrim(sLine) + #TAB$ + "; lint-ok")	; [ZC-QuickFix] shown first (was ZC_LintFix_SetLine)

		Case #MENU_ZCLintFix

			Select giZCLintFixKind
				Case #ZC_LintFix_Rename

					CompilerIf #ZC_Navigate
						iCol = iZC_Rules_FindWord(sZC_LintFix_Blank(sLine), gsZCLintFixOld)	; [ZC-LintFix2] in the code, not in a string or the comment (was sLine)

						If iCol = 0
							ChangeStatus(sZC_TrF("Fix: %1 isn't on line %2 now - check the file again (Ctrl+Alt+L)", gsZCLintFixOld, Str(iLine + 1)), 5000)	; [ZC-Lang4] in the IDE's language
							ProcedureReturn
						EndIf

						; the cursor on the name, then Rename Symbol (it asks for the name and asks again before it changes anything)
						giZCNavPopupPos = -1
						SendEditorMessage(#SCI_GOTOPOS, SendEditorMessage(#SCI_POSITIONFROMLINE, iLine) + StringByteLength(Left(sLine, iCol - 1), #PB_UTF8) + Bool(Left(gsZCLintFixOld, 1) = "#" Or Left(gsZCLintFixOld, 1) = "*"))
						SetActiveGadget(*ActiveSource\EditorGadget)
						ZC_NavRename(gsZCLintFixNew)
						bCheck = #True
					CompilerEndIf

				Case #ZC_LintFix_RetType
					iAt = FindString(LCase(sLine), "procedure")

					If iAt And Trim(Left(sLine, iAt - 1)) = ""
						iCol = iAt + 9

						While Mid(sLine, iCol, 1) <> "" And FindString("abcdefghijklmnopqrstuvwxyz", LCase(Mid(sLine, iCol, 1)))	; ProcedureC, ProcedureDLL ...
							iCol + 1
						Wend

						If Mid(sLine, iCol, 1) = " " Or Mid(sLine, iCol, 1) = #TAB$
							bCheck = bZC_LintFix_AskSetLine(iLine, Left(sLine, iCol - 1) + "." + LCase(gsZCLintFixOld) + Mid(sLine, iCol))	; [ZC-QuickFix] shown first
						EndIf

					EndIf

				Case #ZC_LintFix_TabsAll	; [ZC-TabsAll] added 28/11/2026 - every space-indented line, asked first, one undo step
					iLines = SendEditorMessage(#SCI_GETLINECOUNT)
					iAt = 0

					For iTop = 0 To iLines - 1
						sTop = GetLine(iTop)

						If Left(sTop, 1) = " " And Trim(sTop) <> ""
							iAt + 1
						EndIf

					Next

					If iAt And MessageRequester(sZC_Tr("Linter - Fix"), sZC_TrF("%1 lines are indented with spaces.", Str(iAt)) + #LF$ + #LF$ + sZC_Tr("Indent them all with tabs (the tab length in the Preferences; spaces left over stay)?") + #LF$ + #LF$ + sZC_Tr("One Ctrl+Z takes it all back."), #PB_MessageRequester_YesNo | #PB_MessageRequester_Info) = #PB_MessageRequester_Yes
						SendEditorMessage(#SCI_BEGINUNDOACTION)		; all the lines in one undo step (the one-line changes inside nest in it)

						For iTop = 0 To iLines - 1
							sTop = GetLine(iTop)

							If Left(sTop, 1) = " " And Trim(sTop) <> ""
								ZC_LintFix_SetLine(iTop, sZC_LintFix_TabIndent(sTop))
							EndIf

						Next

						SendEditorMessage(#SCI_ENDUNDOACTION)
						ChangeStatus(sZC_TrF("Linter - Fix: %1 lines indented with tabs (Ctrl+Z takes it back)", Str(iAt)), 5000)
						bCheck = #True
					EndIf

				Case #ZC_LintFix_Tabs
					bCheck = bZC_LintFix_AskSetLine(iLine, sZC_LintFix_TabIndent(sLine))	; [ZC-QuickFix] shown first

				Case #ZC_LintFix_Debugger
					iAt = FindString(LCase(sLine), "calldebugger")

					If iAt
						bCheck = bZC_LintFix_AskSetLine(iLine, Left(sLine, iAt - 1) + ";" + Mid(sLine, iAt))	; [ZC-QuickFix] shown first
					EndIf

				Case #ZC_LintFix_DebugStr	; [ZC-DebugStr] added 28/11/2026 - "Str" put in front of the bracket (found in the code, not in a string)
					iAt = FindString(sZC_LintFix_Blank(sLine), gsZCLintFixOld)

					If iAt
						bCheck = bZC_LintFix_AskSetLine(iLine, Left(sLine, iAt - 1) + "Str" + Mid(sLine, iAt))
					Else
						ChangeStatus(sZC_TrF("Fix: %1 isn't on line %2 now - check the file again (Ctrl+Alt+L)", gsZCLintFixOld, Str(iLine + 1)), 5000)
					EndIf

				Case #ZC_LintFix_Speed		; [ZC-LintPreview] added 26/11/2026 - the window: the loop now / the faster way, Apply
					ZC_LintPreview_Open(iLine, gsZCLintFixNote)

				Case #ZC_LintFix_ConstRes	; [ZC-ConstRes] added 26/11/2026 - a ; in front of the code (its indent kept)
					iAt = 0

					While Mid(sLine, iAt + 1, 1) = " " Or Mid(sLine, iAt + 1, 1) = #TAB$
						iAt + 1
					Wend

					If Left(Trim(Trim(sLine), #TAB$), 1) <> ";" And Trim(Trim(sLine), #TAB$) <> ""
						bCheck = bZC_LintFix_AskSetLine(iLine, Left(sLine, iAt) + ";" + Mid(sLine, iAt + 1))	; [ZC-QuickFix] shown first
					EndIf

				Case #ZC_LintFix_Explicit

					If MessageRequester(sZC_Tr("Linter - Fix"), sZC_Tr("EnableExplicit goes in after the file's first comment lines.") + #LF$ + #LF$ + sZC_Tr("From then on every variable has to be declared (Define, Protected, Global ...): the compiler will show the ones that aren't.") + #LF$ + #LF$ + sZC_Tr("Put it in?"), #PB_MessageRequester_YesNo | #PB_MessageRequester_Info) = #PB_MessageRequester_Yes	; [ZC-Lang4] in the IDE's language
						iLines = SendEditorMessage(#SCI_GETLINECOUNT)

						; after the comment (and blank) lines at the top
						While iTop < iLines
							sTop = Trim(ReplaceString(GetLine(iTop), #TAB$, " "))

							If sTop <> "" And Left(sTop, 1) <> ";"
								Break
							EndIf

							iTop + 1
						Wend

						If iTop >= iLines		; nothing but comments: at the end
							iTop = iLines - 1
							ZC_LintFix_SetLine(iTop, GetLine(iTop) + sZC_EditorNL(*ActiveSource) + "EnableExplicit")
						Else
							ZC_LintFix_SetLine(iTop, "EnableExplicit" + sZC_EditorNL(*ActiveSource) + sZC_EditorNL(*ActiveSource) + GetLine(iTop))
						EndIf

						bCheck = #True
					EndIf

				Case #ZC_LintFix_Cleaner

					CompilerIf #ZC_Cleanup
						ZC_CleanupOpen()
					CompilerEndIf

			EndSelect

	EndSelect

	If bCheck			; the notes made again for the file as it is now
		ZC_Rules_RunNow()
	EndIf

EndProcedure

; once, from CreateGUI(), in its tab: the panel and what is in it
Procedure ZC_LintView_Create()
	ContainerGadget(#GADGET_ZCLintView, 0, 0, 1, 1)	; not size 0 (Linux: as small as possible)
	ComboBoxGadget(#GADGET_ZCLintFilter, 0, 0, 1, 1)
	TextGadget(#GADGET_ZCLintHead, 0, 0, 1, 1, "")
	ListIconGadget(#GADGET_ZCLintList, 0, 0, 1, 1, sZC_Tr("Level"), DesktopScaledX(90), #PB_ListIcon_FullRowSelect | #PB_ListIcon_AlwaysShowSelection)	; [ZC-Lang4] in the IDE's language
	AddGadgetColumn(#GADGET_ZCLintList, #ZC_LintView_ColLine, sZC_Tr("Line"), DesktopScaledX(60))	; [ZC-Lang4] in the IDE's language
	AddGadgetColumn(#GADGET_ZCLintList, #ZC_LintView_ColNote, sZC_Tr("Note"), DesktopScaledX(600))	; [ZC-Lang4] in the IDE's language
	CloseGadgetList()

	gsZCLintViewTag(0) = "All"
	gsZCLintViewTag(1) = "Leak"
	gsZCLintViewTag(2) = "Risk"
	gsZCLintViewTag(3) = "Clash"
	gsZCLintViewTag(4) = "Advisory"
	gsZCLintViewTag(5) = "Style"
	gsZCLintViewTag(6) = "Speed"

	GadgetToolTip(#GADGET_ZCLintFilter,	sZC_Tr("Show all the notes, or one kind only"))	; [ZC-Lang4] in the IDE's language
	GadgetToolTip(#GADGET_ZCLintList,	"Click a column's title to sort by it (again: the other way round) - click a row: its whole note in the status bar - double-click: go to its line - right-click: Fix it / Ignore on this line  (LintView v" + #ZC_Ver_LintView$ + ")")

	BindGadgetEvent(#GADGET_ZCLintList,		@ZC_LintView_ColumnClick(),	#PB_EventType_ColumnClick)
	BindGadgetEvent(#GADGET_ZCLintList,		@ZC_LintView_RowClick(),	#PB_EventType_Change)
	BindGadgetEvent(#GADGET_ZCLintList,		@ZC_LintView_DoubleClick(),	#PB_EventType_LeftDoubleClick)
	BindGadgetEvent(#GADGET_ZCLintList,		@ZC_LintFix_Menu(),			#PB_EventType_RightClick)	; [ZC-LintFix] Fix / Ignore / Go
	BindGadgetEvent(#GADGET_ZCLintFilter,	@ZC_LintView_FilterChange(),	#PB_EventType_Change)

	ZC_LintView_Colours()
	ZC_LintView_Refresh(#True)	; "no source" until one is open
EndProcedure

; the rows read from the active editor's Linter marks and notes
; bForce = #False: only when another source is shown (MainWindowEvents calls this for every event)
Procedure ZC_LintView_Refresh(bForce.b = #False)
	Protected iGadget.i = -1, iMask.i, iLine.i, iLen.i, *pBuf
	Protected sNotes.s, sNote.s, sHead.s, iIndex.i, iBracket.i, iRank.i, sCounts.s

	If IsGadget(#GADGET_ZCLintList) = 0
		ProcedureReturn
	EndIf

	If *ActiveSource And *ActiveSource <> *ProjectInfo And *ActiveSource\IsCode And *ActiveSource\IsForm = 0
		iGadget = *ActiveSource\EditorGadget
	EndIf

	If bForce = #False And iGadget = giZCLintViewGadget And *ActiveSource = giZCLintViewSource
		ProcedureReturn	; the same source, nothing to do
	EndIf

	giZCLintViewGadget	= iGadget
	giZCLintViewSource	= *ActiveSource
	ClearList(gstZCLintViewRow())

	For iRank = 0 To 6
		giZCLintViewCount(iRank) = 0
	Next

	If iGadget <> -1 And IsGadget(iGadget)
		iMask	= #ZC_Rules_MaskNotes	; [ZC-SpeedWorth] + the teal bulb (was the three markers)
		iLine	= ScintillaSendMessage(iGadget, #SCI_MARKERNEXT, 0, iMask)

		While iLine >= 0
			iLen = ScintillaSendMessage(iGadget, #SCI_ANNOTATIONGETTEXT, iLine, 0)

			; no note on the line: only the minimap's jump arrow (it shares marker 14), not ours
			If iLen > 0
				*pBuf = AllocateMemory(iLen + 1)

				If *pBuf
					ScintillaSendMessage(iGadget, #SCI_ANNOTATIONGETTEXT, iLine, *pBuf)
					sNotes = PeekS(*pBuf, iLen, #PB_UTF8 | #PB_ByteLength)
					FreeMemory(*pBuf)	; cleanup

					For iIndex = 1 To CountString(sNotes, #LF$) + 1
						sNote		= StringField(sNotes, iIndex, #LF$)
						iBracket	= FindString(sNote, "]")

						If Left(sNote, 1) <> "[" Or iBracket = 0	; every Linter note starts with its tag
							Continue
						EndIf

						AddElement(gstZCLintViewRow())
						gstZCLintViewRow()\iLine	= iLine
						gstZCLintViewRow()\sTag		= Mid(sNote, 2, iBracket - 2)
						gstZCLintViewRow()\sText	= Trim(Mid(sNote, iBracket + 1))
						gstZCLintViewRow()\iRank	= iZC_LintView_Rank(gstZCLintViewRow()\sTag)
						gstZCLintViewRow()\iLevel	= iZC_Rules_Level(sNote)
						giZCLintViewCount(gstZCLintViewRow()\iRank) + 1
						giZCLintViewCount(0) + 1
					Next

				EndIf

			EndIf

			iLine = ScintillaSendMessage(iGadget, #SCI_MARKERNEXT, iLine + 1, iMask)
		Wend

	EndIf

	; the line above the list: the versions and how many of each tag
	sHead = "Linter v" + #ZC_Ver_Rules$ + " (LintView v" + #ZC_Ver_LintView$ + "):  "

	If iGadget = -1
		sHead + sZC_Tr("no source file shown")	; [ZC-Lang4] in the IDE's language
	ElseIf giZCLintViewCount(0) = 0
		sHead + sZC_Tr("no notes for this file (they show when it is saved)")	; [ZC-Lang4] in the IDE's language
	Else

		For iRank = 1 To 6
			sCounts + Str(giZCLintViewCount(iRank)) + " " + sZC_Tr(gsZCLintViewTag(iRank)) + "   "	; [ZC-Lang4] in the IDE's language
		Next

		sHead + sCounts + "  " + sZC_Tr("(click a title to sort, double-click a row to go to its line)")	; [ZC-Lang4] in the IDE's language
	EndIf

	SetGadgetText(#GADGET_ZCLintHead, sHead)
	ZC_LogTabs_LinterCount(giZCLintViewCount(0))	; [ZC-LogTabs] the tab's title: "Linter (n)"
	ZC_LintView_FilterItems()
	ZC_LintView_Fill()
EndProcedure

; a row double-clicked: the editor goes to its line (iLine 0 based; sent through the main loop: #ZC_Event_LintJump)
Procedure ZC_LintView_Jump(iLine.i)

	If *ActiveSource = 0 Or *ActiveSource <> giZCLintViewSource Or *ActiveSource\EditorGadget <> giZCLintViewGadget
		ProcedureReturn	; another source by now
	EndIf

	If iLine >= 0
		ChangeActiveLine(iLine + 1, -5)		; 1 based, a few lines shown above it
		SetActiveGadget(*ActiveSource\EditorGadget)
	EndIf

EndProcedure

; [ZC-LogTabs] ZC_LintView_Layout() and ZC_LintView_SplitMoved() went: no split now, the notes have their own tab
; [ZC-LintList] ZC_LintView_Layout() is back: the filter, the counts and the list laid out in the panel

; at shutdown
Procedure ZC_LintView_Free()
	FreeList(gstZCLintViewRow())	; cleanup
	FreeArray(gsZCLintViewTag())
	FreeArray(giZCLintViewCount())

	If giZCLintFixRe And IsRegularExpression(giZCLintFixRe)		; [ZC-LintFix]
		FreeRegularExpression(giZCLintFixRe)
	EndIf

	If giZCLintFixMenu And IsMenu(giZCLintFixMenu)				; [ZC-LintFix]
		FreeMenu(giZCLintFixMenu)
	EndIf

	If giZCLintViewFont And IsFont(giZCLintViewFont)
		FreeFont(giZCLintViewFont)
	EndIf

EndProcedure
