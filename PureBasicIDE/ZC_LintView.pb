; --------------------------------------------------------------------------------------------
;  [ZC-Licence] Copyright (c) 2026 Zeb (github.com/sZebuddi). Written by Zeb & Claude.
;  Part of an unofficial modified PureBasic IDE. Licensed under the GNU GPL v3 -
;  see LICENSE in the project root. Not made or supported by Fantaisie Software.
;  [ZC-Credit] Extra term (GPL v3 s.7b): keep the Zeb & Claude credit - see ZC-NOTICE.txt.
; --------------------------------------------------------------------------------------------
;  [ZC-LintView] New file - added by Zeb & Claude, 2026-11-22
;  Last updated : 18/12/2026 UK   (version 30 [ZC-TabStep] "Indent with tabs" goes by the file's own indent step - 2 spaces a level in the IDE's source became nothing (only each 4 spaces was a tab), so the fix did nothing and its note stayed; nothing to change: said on the status bar);  16/12/2026 UK   (version 29[ZC-LintUnusedProc] a procedure never called or used: Comment out / Remove fixes);  11/12/2026 UK   ([ZC-LogSame] the same background as the other tabs);  10/12/2026 UK   ([ZC-LintUnusedFix] a variable never used: delete or comment out its declaration);  10/12/2026 UK   ([ZC-PageKeys] the IDE's shortcuts work after a click in the page);  10/12/2026 UK   (version 26 [ZC-RiskFix] a fix for the [Risk] "used before any check" note);  10/12/2026 UK   (version 25 [ZC-LintTop] a note's line is brought to the top of the editor, so its note below shows);  10/12/2026 UK   (version 24 [ZC-ModernLint] in the modern look the notes are on a page (ZC_LintPage.pb) in the list's place);  09/12/2026 UK   (version 23 [ZC-LintStale] edited since the check: rows grey, header "notes from last save - save to refresh");  09/12/2026 UK   (version 22 [ZC-LintTipWrap2] the tooltips get a 400 px width (TTM_SETMAXTIPWIDTH) so they wrap);  09/12/2026 UK   (version 21 [ZC-LintHideStyle] filter entry "Hide Style", the filter kept in the Preferences; [ZC-LintTipWrap] tooltips about 60 characters a line);  09/12/2026 UK   ([ZC-ModernSpace] list rows 24 px in the modern look);  07/12/2026 UK   (version 20 [ZC-ExplicitDecl] the EnableExplicit fix declares what was used undeclared - Define in main code, Protected in its procedure - found by syntax checking a copy in a thread, then asks once (one undo step));  04/12/2026 11:50 UK   (version 19 [ZC-DollarToS] a $ name clash offers sName again (not sName$): Rename Symbol now
;                 makes it sName.s where it is declared, so it stays a string);  29/11/2026 00:55 UK   (version 18 [ZC-SpeedWorth] [Speed?] notes listed (teal) with the faster-way fix);  28/11/2026 20:50 UK   (version 17 [ZC-KeepDollar] a $ name clash offers sName$ - the $ kept, so it stays a string (sName alone would become an Integer));  28/11/2026 20:15 UK   (version 16 [ZC-ClashName] a name clash offers a new name in Zeb's naming - Rename serverID to iServerID, httpRequest$ to sHttpRequest (was the same name, no hint));  28/11/2026 19:25 UK   (version 15 [ZC-TabsAll] Fix: indent the whole file with tabs (the one note for many space-indented lines), one undo step);  28/11/2026 19:18 UK   (version 14 [ZC-DebugRisk] the Str() fix is for the [Risk] note now (rule 15 became a [Risk]));  28/11/2026 18:44 UK   (version 13 [ZC-QuickFix] a fix that changes one line shows it before and after first (bZC_LintFix_AskSetLine()); [ZC-DebugStr] Fix: Debug maths in brackets -> Str(); the fixes are also on the editor's light bulb (ZC_QuickFix.pb));  26/11/2026 15:44 UK   (version 12 [ZC-LintPreview] a [Speed] note: "Show the faster way..." (ZC_LintPreview.pb));  26/11/2026 14:46 UK   (version 11 [ZC-ConstRes] Fix: comment out a constant already defined in the residents);  26/11/2026 07:46 UK   (version 10 [ZC-Lang4] its texts in the IDE's language);  25/11/2026 07:40 UK   (version 9 [ZC-LintFix2] a rename fix looks for the name in the code only, not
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
; giZCLintViewFilter: 0 = all, 1 - 6 = one tag (its rank), 7 = all but Style - [ZC-LintHideStyle] now in Common.pb (kept in the Preferences)
#ZC_LintView_HideStyle = 7				; [ZC-LintHideStyle] the filter's "Hide Style" entry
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

	iBack	= iZC_LogBack()	; [ZC-LogSame] all the tabs of the log panel alike (were: the Tools panel's, else the editor's)
	iFore	= iZC_LogFore()

	SetGadgetColor(#GADGET_ZCLintView,		#PB_Gadget_BackColor,	iBack)	; the panel behind (no flash when it is resized)
	SetGadgetColor(#GADGET_ZCLintHead,		#PB_Gadget_BackColor,	iBack)
	SetGadgetColor(#GADGET_ZCLintHead,		#PB_Gadget_FrontColor,	iFore)
	SetGadgetColor(#GADGET_ZCLintList,		#PB_Gadget_BackColor,	iBack)
	SetGadgetColor(#GADGET_ZCLintList,		#PB_Gadget_FrontColor,	iFore)
	ZC_LintPage_Colours()	; [ZC-ModernLint] the page in the list's place (modern look), or back to the list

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
	Protected bStale.b		; [ZC-LintStale] the source was edited since its check: the rows grey

	If IsGadget(#GADGET_ZCLintList) = 0
		ProcedureReturn
	EndIf

	If bZC_LintPage_On()	; [ZC-ModernLint] the modern look: the page shows them, the (hidden) list isn't filled
		ZC_LintPage_New()
		ProcedureReturn
	EndIf

	If *ActiveSource
		bStale = Bool(FindMapElement(gmp_ZCLintStale(), Str(*ActiveSource)))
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

		If giZCLintViewFilter = 0 Or giZCLintViewFilter = iRank Or (giZCLintViewFilter = #ZC_LintView_HideStyle And gsZCLintViewTag(iRank) <> "Style")	; [ZC-LintHideStyle]
			AddGadgetItem(#GADGET_ZCLintList, -1, "[" + sZC_Tr(gstZCLintViewRow()\sTag) + "]" + #LF$ + Str(gstZCLintViewRow()\iLine + 1) + #LF$ + gstZCLintViewRow()\sText)	; [ZC-Lang4] in the IDE's language
			iItem = CountGadgetItems(#GADGET_ZCLintList) - 1
			SetGadgetItemData(#GADGET_ZCLintList, iItem, gstZCLintViewRow()\iLine)			; what a double-click goes to
			If bStale																												; [ZC-LintStale] from the last save: grey
				SetGadgetItemColor(#GADGET_ZCLintList, iItem, #PB_Gadget_FrontColor, $7A736F, -1)
			Else
				SetGadgetItemColor(#GADGET_ZCLintList, iItem, #PB_Gadget_FrontColor, iZC_Rules_TagColour("[" + gstZCLintViewRow()\sTag + "]"), -1)	; every column
			EndIf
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

	AddGadgetItem(#GADGET_ZCLintFilter, -1, sZC_Tr("Hide Style") + " (" + Str(giZCLintViewCount(0) - giZCLintViewCount(5)) + ")")	; [ZC-LintHideStyle] added 09/12/2026 - everything but [Style]

	If giZCLintViewFilter < 0 Or giZCLintViewFilter > #ZC_LintView_HideStyle	; [ZC-LintHideStyle] a stored value from elsewhere
		giZCLintViewFilter = 0
	EndIf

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
	ZC_LintPage_Layout(iWidth, iHeight)	; [ZC-ModernLint]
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
#ZC_LintFix_NullCheck	= 11	; [ZC-RiskFix] added 10/12/2026 - the code that uses a result put inside If ... EndIf
#ZC_LintFix_DebugStr	= 9		; [ZC-DebugStr] added 28/11/2026 - Debug "x" + (a / b) -> Debug "x" + Str(a / b)

Global giZCLintFixMenu.i			; the right-click menu (#PB_Any, made once)
Global giZCLintFixRe.i				; finds the names in a note (#PB_Any, made once)
Global giZCLintFixLine.i = -1		; the note the menu is for: its line (0 based), -1 = none
Global giZCLintFixKind.i			; #ZC_LintFix_...
Global gsZCLintFixOld.s				; the name now (Rename), the type letter (RetType)
#ZC_LintFix_Unused		= 12	; [ZC-LintUnusedFix] added 10/12/2026 - a variable never used: its declaration deleted, or commented out
#ZC_LintFix_UnusedProc	= 13	; [ZC-LintUnusedProc] added 16/12/2026 - a procedure never called or used: commented out, or removed

Global gsZCLintFix2.s				; [ZC-LintUnusedFix] the note's second fix for the menu ("" = it has only one)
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
		ProcedureReturn "s" + UCase(Left(sBare, 1)) + Mid(sBare, 2)		; [ZC-DollarToS] 04/12/2026 the $ dropped again - Rename Symbol adds .s where it is declared ([ZC-KeepDollar] had kept it)
	EndIf

	ProcedureReturn "i" + UCase(Left(sOld, 1)) + Mid(sOld, 2)
EndProcedure

; what the note can be fixed with: the kind (and the names) in the globals, the menu text back ("" = no fix)
; [ZC-RiskFix] added 10/12/2026 - the [Risk] "used before any check" fix: the lines that use what was made on line iMade as sName,
; to go inside If sName ... EndIf. Whole statements and whole blocks only, inside the block it was made in; #False = none found
Procedure.b bZC_LintFix_NullRange(iMade.i, sName.s, *From.Integer, *To.Integer)
	Protected iLine.i, iPart.i, iDepth.i, iStart.i = -1, sCode.s, sPart.s, sLow.s, sFirst.s, sNameLow.s = LCase(sName)
	Protected bUsed.b, bStop.b, bGoesOn.b

	*From\i	= -1
	*To\i	= -1

	For iLine = iMade + 1 To SendEditorMessage(#SCI_GETLINECOUNT) - 1
		sCode = ReplaceString(ReplaceString(sZC_Rules_Code(GetLine(iLine)), #TAB$, " "), "::", "..")

		If iDepth = 0 And bGoesOn = #False
			iStart	= iLine		; a statement (or a block) starts here
			bUsed	= #False
		EndIf

		For iPart = 1 To CountString(sCode, ":") + 1
			sPart	= Trim(RemoveString(RemoveString(StringField(sCode, iPart, ":"), #CR$), #LF$))
			sLow	= LCase(sPart)
			sFirst	= sZC_Rules_FirstWord(sPart)

			Select sFirst
				Case "if", "select", "for", "foreach", "while", "repeat", "with", "compilerif", "compilerselect"
					iDepth + 1

				Case "endif", "endselect", "next", "wend", "until", "forever", "endwith", "compilerendif", "compilerendselect"
					iDepth - 1

				Case "else", "elseif", "case", "default", "compilerelse", "compilerelseif", "compilercase", "compilerdefault", "procedurereturn", "break", "continue", "end"

					If iDepth = 0
						bStop = #True
					EndIf

				Case "procedure", "procedurec", "proceduredll", "procedurecdll", "endprocedure", "macro", "endmacro", "datasection"
					bStop = #True
			EndSelect

			If iDepth = 0 And Left(RemoveString(sLow, " "), Len(sNameLow) + 1) = sNameLow + "="
				bStop = #True		; made again
			EndIf

			If iDepth < 0 Or bStop
				bStop = #True
				Break
			EndIf

			If bZC_Rules_HasWord(sLow, sNameLow)
				bUsed = #True
			EndIf

		Next

		If bStop
			Break
		EndIf

		; the statement goes on on the next line
		sLow	= RTrim(RTrim(RTrim(LCase(sCode), #LF$), #CR$))
		bGoesOn	= Bool(sLow <> "" And (FindString(",+|", Right(sLow, 1)) Or Right(sLow, 4) = " and" Or Right(sLow, 3) = " or" Or Right(sLow, 4) = " xor"))

		If iDepth = 0 And bGoesOn = #False And bUsed

			If *From\i < 0
				*From\i = iStart
			EndIf

			*To\i = iLine
		EndIf

	Next

	ProcedureReturn Bool(*From\i >= 0 And *To\i >= *From\i)
EndProcedure

; [ZC-RiskFix] lines iFrom - iTo as they will be: inside If sName ... EndIf, one tab further in, a blank line before and after
Procedure.s sZC_LintFix_NullText(iFrom.i, iTo.i, sName.s, sEol.s)
	Protected iLine.i, sLine.s, sIndent.s, sOut.s

	sLine	= GetLine(iFrom)
	sIndent	= Left(sLine, Len(sLine) - Len(LTrim(LTrim(ReplaceString(sLine, #TAB$, " ")))))

	If iFrom > 0 And Trim(RemoveString(RemoveString(ReplaceString(GetLine(iFrom - 1), #TAB$, " "), #CR$), #LF$)) <> ""
		sOut = sEol
	EndIf

	sOut + sIndent + "If " + sName + sEol

	For iLine = iFrom To iTo
		sLine = RTrim(RTrim(GetLine(iLine), #LF$), #CR$)

		If Trim(ReplaceString(sLine, #TAB$, " ")) <> ""
			sOut + #TAB$ + sLine
		EndIf

		sOut + sEol
	Next

	sOut + sIndent + "EndIf"

	If iTo + 1 < SendEditorMessage(#SCI_GETLINECOUNT) And Trim(RemoveString(RemoveString(ReplaceString(GetLine(iTo + 1), #TAB$, " "), #CR$), #LF$)) <> ""
		sOut + sEol
	EndIf

	ProcedureReturn sOut
EndProcedure
; [ZC-LintUnusedFix] added 10/12/2026 - the line of a variable (or List / Array / Map) that is never used, without it.
; 0 = it can't be taken out safely, 1 = *New\s is the new line, 2 = the whole line goes. bComment: commented out, not deleted.
; Not safe: several statements on the line, a Global, or a value / size that calls something (that call would go too).
Procedure.i iZC_LintFix_Unused(sLine.s, sName.s, bGroup.b, bComment.b, *New.String)
	Protected Dim arr_iComma.i(100)
	Protected iPos.i, sChar.s, sCode.s, iQuote.i, iDepth.i, iCommas.i, iComment.i, iEnd.i, iIndent.i, iAt.i, iNext.i, iNames.i
	Protected sWord.s, bHasGroup.b, iSeg.i, iFrom.i, iTo.i, iFound.i = -1, iCalls.i, sNew.s, sOut.s
	Protected sId.s = "abcdefghijklmnopqrstuvwxyz0123456789_"

	If FindString(sLine, "~" + #DQUOTE$)		; an escaped string: its quotes aren't simple
		ProcedureReturn 0
	EndIf

	; the code only: strings as 0s, tabs as spaces (every place stays where it was), the commas between the names
	For iPos = 1 To Len(sLine)
		sChar = Mid(sLine, iPos, 1)

		If iQuote

			If (iQuote = 1 And sChar = #DQUOTE$) Or (iQuote = 2 And sChar = "'")
				iQuote = 0
			EndIf

			sChar = "0"
		Else

			Select sChar
				Case #DQUOTE$
					iQuote	= 1
					sChar	= "0"

				Case "'"
					iQuote	= 2
					sChar	= "0"

				Case ";"
					iComment = iPos
					Break

				Case ":"
					ProcedureReturn 0

				Case "(", "[", "{"
					iDepth + 1

				Case ")", "]", "}"
					iDepth - 1

				Case #TAB$
					sChar = " "

				Case ","

					If iDepth = 0
						iCommas + 1

						If iCommas > 100
							ProcedureReturn 0
						EndIf

						arr_iComma(iCommas) = iPos
					EndIf

			EndSelect

		EndIf

		sCode + sChar
	Next

	sCode	= LCase(RTrim(sCode))
	iEnd	= Len(sCode)

	If iQuote Or iDepth <> 0 Or iEnd = 0
		ProcedureReturn 0
	EndIf

	If FindString(",+-*/|&=<>%!~\", Right(sCode, 1)) Or Right(sCode, 3) = " or" Or Right(sCode, 4) = " and"	; goes on on the next line
		ProcedureReturn 0
	EndIf

	If iComment And FindString("{}", Mid(sLine + " ", iComment + 1, 1))		; a fold mark
		ProcedureReturn 0
	EndIf

	; the keyword: Protected / Static / Define (.type), and Dim / NewList / NewMap
	iAt = 1

	While Mid(sCode, iAt, 1) = " "
		iAt + 1
	Wend

	iIndent	= iAt
	iNext	= FindString(sCode, " ", iAt)

	If iNext = 0
		ProcedureReturn 0
	EndIf

	sWord = StringField(Mid(sCode, iAt, iNext - iAt), 1, ".")

	Select sWord
		Case "dim", "newlist", "newmap"
			bHasGroup = #True

		Case "protected", "static", "define"

		Default
			ProcedureReturn 0

	EndSelect

	iAt = iNext

	While Mid(sCode, iAt, 1) = " "
		iAt + 1
	Wend

	If bHasGroup = #False
		iNext = FindString(sCode, " ", iAt)

		If iNext

			Select Mid(sCode, iAt, iNext - iAt)
				Case "dim", "newlist", "newmap"
					bHasGroup	= #True
					iAt			= iNext

					While Mid(sCode, iAt, 1) = " "
						iAt + 1
					Wend

			EndSelect

		EndIf

	EndIf

	If Bool(bHasGroup) <> Bool(bGroup) Or (bHasGroup And iCommas)
		ProcedureReturn 0
	EndIf

	; which of the names it is
	iNames						= iAt
	arr_iComma(0)				= iNames - 1

	For iSeg = 0 To iCommas
		iFrom = arr_iComma(iSeg) + 1

		While Mid(sCode, iFrom, 1) = " "
			iFrom + 1
		Wend

		iAt = iFrom

		If Mid(sCode, iAt, 1) = "*"
			iAt + 1
		EndIf

		While iAt <= iEnd And FindString(sId, Mid(sCode, iAt, 1))
			iAt + 1
		Wend

		If Mid(sCode, iAt, 1) = "$"
			iAt + 1
		EndIf

		If RemoveString(Mid(sCode, iFrom, iAt - iFrom), "*") = LCase(RemoveString(sName, "*"))
			iFound = iSeg
			Break
		EndIf

	Next

	If iFound < 0
		ProcedureReturn 0
	EndIf

	iTo = iEnd

	If iFound < iCommas
		iTo = arr_iComma(iFound + 1) - 1
	EndIf

	; a name with a bracket after it is a call (a List / Array / Map has one of its own)
	For iPos = iFrom To iTo

		If Mid(sCode, iPos, 1) = "("
			iAt = iPos - 1

			While iAt > iFrom And Mid(sCode, iAt, 1) = " "
				iAt - 1
			Wend

			If iAt >= iFrom And FindString(sId + "$", Mid(sCode, iAt, 1))
				iCalls + 1
			EndIf

		EndIf

	Next

	If iCalls > Bool(bHasGroup)
		ProcedureReturn 0
	EndIf

	If iCommas = 0		; the only name: the whole line

		If bComment = #False
			ProcedureReturn 2
		EndIf

		*New\s = Left(sLine, iIndent - 1) + ";" + Mid(sLine, iIndent)
		ProcedureReturn 1
	EndIf

	; one of several names: it and its comma
	sOut = Trim(ReplaceString(Mid(sLine, iFrom, iTo - iFrom + 1), #TAB$, " "))

	If iFound = 0
		iAt = arr_iComma(1) + 1

		While Mid(sCode, iAt, 1) = " "
			iAt + 1
		Wend

		sNew = Left(sLine, iNames - 1) + Mid(sLine, iAt)
	Else
		sNew = Left(sLine, arr_iComma(iFound) - 1) + Mid(sLine, iTo + 1)
	EndIf

	If bComment		; kept in the line's comment

		If iComment
			iAt		= iComment - (Len(sLine) - Len(sNew))
			sNew	= Left(sNew, iAt - 1) + "; " + sOut + "  " + Mid(sNew, iAt)
		Else
			sNew + #TAB$ + "; " + sOut
		EndIf

	EndIf

	*New\s = sNew
	ProcedureReturn 1
EndProcedure

Procedure.s sZC_LintFix_Work(sTag.s, sText.s)
	Protected stNew.String	; [ZC-LintUnusedFix]
	Protected stFrom.Integer, stTo.Integer	; [ZC-RiskFix]
	Protected iAt.i, sPart.s, sCode.s, sLow.s

	giZCLintFixKind	= #ZC_LintFix_None
	gsZCLintFixOld	= ""
	gsZCLintFixNew	= ""
	gsZCLintFix2	= ""	; [ZC-LintUnusedFix]
	sTag			= LCase(sTag)

	Select sTag
		Case "style"

			; [ZC-LintUnusedFix] added 10/12/2026 - delete it, or comment it out (gsZCLintFixNew = "()": a List, Array or Map)
			If FindString(sText, " is declared but never used")
				sPart = Left(sText, FindString(sText, " is declared but never used") - 1)

				If Right(sPart, 2) = "()"
					gsZCLintFixNew	= "()"
					sPart			= Mid(sPart, FindString(sPart, " ") + 1)
				EndIf

				gsZCLintFixOld = RemoveString(sPart, "()")

				If iZC_LintFix_Unused(GetLine(giZCLintFixLine), gsZCLintFixOld, Bool(gsZCLintFixNew <> ""), #False, @stNew)
					giZCLintFixKind	= #ZC_LintFix_Unused
					gsZCLintFix2	= sZC_TrF("Comment out the declaration of %1", gsZCLintFixOld)
					ProcedureReturn sZC_TrF("Delete the declaration of %1", gsZCLintFixOld)
				EndIf

			; [ZC-LintUnusedProc] added 16/12/2026 - comment it out (shown first: easy to take back), or remove it
			ElseIf FindString(sText, "() is never called or used")
				gsZCLintFixOld = Trim(Left(sText, FindString(sText, "() is never called or used") - 1))

				If gsZCLintFixOld <> ""
					giZCLintFixKind	= #ZC_LintFix_UnusedProc
					gsZCLintFix2	= sZC_TrF("Remove procedure %1()", gsZCLintFixOld)
					ProcedureReturn sZC_TrF("Comment out procedure %1()", gsZCLintFixOld)
				EndIf

			ElseIf FindString(sText, "-> consider prefixing ->")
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

			ElseIf FindString(sText, " before any check - ") And FindString(sText, " = ")	; [ZC-RiskFix] added - it says "consider If x ... EndIf": offer it
				gsZCLintFixOld = Left(sText, FindString(sText, " = ") - 1)

				If bZC_LintFix_NullRange(giZCLintFixLine, gsZCLintFixOld, @stFrom, @stTo)
					giZCLintFixKind = #ZC_LintFix_NullCheck
					ProcedureReturn sZC_TrF("Put the lines that use it inside If %1 ... EndIf", gsZCLintFixOld)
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

; [ZC-LintUnusedFix] added 10/12/2026 - a variable never used: its declaration deleted or commented out, shown first;
; #True = it was done
Procedure.b bZC_LintFix_Unused(iLine.i, sName.s, bGroup.b, bComment.b)
	Protected stNew.String, sAsk.s, iFrom.i, iTo.i

	Select iZC_LintFix_Unused(GetLine(iLine), sName, bGroup, bComment, @stNew)
		Case 1
			ProcedureReturn bZC_LintFix_AskSetLine(iLine, stNew\s)

		Case 2			; the whole line
			sAsk = sZC_TrF("Delete line %1?", Str(iLine + 1)) + #LF$ + "    " + Trim(ReplaceString(GetLine(iLine), #TAB$, "    ")) + #LF$ + #LF$
			sAsk + sZC_Tr("Make the change?  (Ctrl+Z takes it back)")

			If MessageRequester(sZC_Tr("Linter - Fix"), sAsk, #PB_MessageRequester_YesNo | #PB_MessageRequester_Info) <> #PB_MessageRequester_Yes
				ProcedureReturn #False
			EndIf

			iFrom	= SendEditorMessage(#SCI_POSITIONFROMLINE, iLine)
			iTo		= SendEditorMessage(#SCI_POSITIONFROMLINE, iLine + 1)

			If iLine + 1 >= SendEditorMessage(#SCI_GETLINECOUNT)	; the last line: the line end before it
				iTo = SendEditorMessage(#SCI_GETLENGTH)

				If iLine > 0
					iFrom = SendEditorMessage(#SCI_GETLINEENDPOSITION, iLine - 1)
				EndIf

			EndIf

			SendEditorMessage(#SCI_BEGINUNDOACTION)
			SendEditorMessage(#SCI_DELETERANGE, iFrom, iTo - iFrom)
			SendEditorMessage(#SCI_ENDUNDOACTION)
			ProcedureReturn #True

		Default
			ChangeStatus(sZC_TrF("Fix: %1 isn't on line %2 now - check the file again (Ctrl+Alt+L)", sName, Str(iLine + 1)), 5000)
	EndSelect

	ProcedureReturn #False
EndProcedure

; [ZC-LintUnusedProc] added 16/12/2026 - a procedure never called or used, from its Procedure line (iLine, 0 based) to its
; EndProcedure, and its Declare lines: commented out (a ; at the start of each line), or with bRemove deleted - then the
; comment lines just above it go too (up to a blank line; ;- section lines and ;{ ;} folds stay). Asked first, one undo
; step. #True = it was done
Procedure.b bZC_LintFix_UnusedProc(iLine.i, sName.s, bRemove.b)
	Protected iReProc.i, iReAny.i, iReEnd.i, iReDecl.i, iLines.i, iRow.i, iFirst.i, iLast.i = -1, iTop.i, iCount.i
	Protected iFrom.i, iTo.i, *pSemi, sTop.s, sAsk.s, bResult.b
	Protected NewList ll_iRows.i()

	iLines = SendEditorMessage(#SCI_GETLINECOUNT)

	; a plain name only - it goes into the regular expressions as it is
	If sName = "" Or iLine < 0 Or iLine >= iLines
		ProcedureReturn #False
	EndIf

	For iRow = 1 To Len(sName)

		If FindString("abcdefghijklmnopqrstuvwxyz0123456789_", LCase(Mid(sName, iRow, 1))) = 0
			ProcedureReturn #False
		EndIf

	Next

	iReProc	= CreateRegularExpression(#PB_Any, "^\s*Procedure(CDLL|DLL|C)?(\.\w+)?\s+" + sName + "\s*\(", #PB_RegularExpression_NoCase)
	iReAny	= CreateRegularExpression(#PB_Any, "^\s*Procedure(CDLL|DLL|C)?\b", #PB_RegularExpression_NoCase)
	iReEnd	= CreateRegularExpression(#PB_Any, "^\s*EndProcedure\b", #PB_RegularExpression_NoCase)
	iReDecl	= CreateRegularExpression(#PB_Any, "^\s*Declare(CDLL|DLL|C)?(\.\w+)?\s+" + sName + "\s*\(", #PB_RegularExpression_NoCase)

	If iReProc And iReAny And iReEnd And iReDecl And MatchRegularExpression(iReProc, GetLine(iLine))

		; its EndProcedure - another Procedure first means the file isn't as the note found it
		For iRow = iLine + 1 To iLines - 1
			sTop = GetLine(iRow)

			If MatchRegularExpression(iReEnd, sTop)
				iLast = iRow
				Break
			ElseIf MatchRegularExpression(iReAny, sTop)
				Break
			EndIf

		Next

	EndIf

	If iLast >= 0
		iFirst = iLine

		If bRemove																; the comment lines just above it, to a blank line
			iTop = iLine - 1

			While iTop >= 0
				sTop = Trim(ReplaceString(GetLine(iTop), #TAB$, " "))

				If Left(sTop, 1) = ";" And Left(sTop, 2) <> ";-" And Left(sTop, 2) <> ";{" And Left(sTop, 2) <> ";}"
					iFirst	= iTop
					iTop	- 1
				Else
					Break
				EndIf

			Wend

		EndIf

		For iRow = 0 To iLines - 1

			If (iRow >= iFirst And iRow <= iLast) Or MatchRegularExpression(iReDecl, GetLine(iRow))
				AddElement(ll_iRows())
				ll_iRows() = iRow
			EndIf

		Next

		iCount = ListSize(ll_iRows())

		If bRemove
			sAsk = sZC_TrF("Remove procedure %1() - %2 lines, with its Declare lines and the comments just above it?", sName, Str(iCount))
		Else
			sAsk = sZC_TrF("Comment out procedure %1() - %2 lines, with its Declare lines?", sName, Str(iCount))
		EndIf

		sAsk + #LF$ + #LF$ + sZC_Tr("Make the change?  (Ctrl+Z takes it back)")

		If MessageRequester(sZC_Tr("Linter - Fix"), sAsk, #PB_MessageRequester_YesNo | #PB_MessageRequester_Info) = #PB_MessageRequester_Yes
			*pSemi = Ascii(";")															; the same byte in UTF-8

			If *pSemi
				SortList(ll_iRows(), #PB_Sort_Descending)								; from the bottom up: the rows above keep their numbers
				SendEditorMessage(#SCI_BEGINUNDOACTION)

				ForEach ll_iRows()
					iRow = ll_iRows()

					If bRemove
						iFrom	= SendEditorMessage(#SCI_POSITIONFROMLINE, iRow)
						iTo		= SendEditorMessage(#SCI_POSITIONFROMLINE, iRow + 1)

						If iRow + 1 >= SendEditorMessage(#SCI_GETLINECOUNT)				; the last line: the line end before it
							iTo = SendEditorMessage(#SCI_GETLENGTH)

							If iRow > 0
								iFrom = SendEditorMessage(#SCI_GETLINEENDPOSITION, iRow - 1)
							EndIf

						EndIf

						SendEditorMessage(#SCI_DELETERANGE, iFrom, iTo - iFrom)

						; the procedure's own block gone: no two blank lines left where it was
						If iRow = iFirst And iRow > 0 And iRow < SendEditorMessage(#SCI_GETLINECOUNT) - 1
							If Trim(ReplaceString(GetLine(iRow), #TAB$, " ")) = "" And Trim(ReplaceString(GetLine(iRow - 1), #TAB$, " ")) = ""
								iFrom	= SendEditorMessage(#SCI_POSITIONFROMLINE, iRow)
								iTo		= SendEditorMessage(#SCI_POSITIONFROMLINE, iRow + 1)
								SendEditorMessage(#SCI_DELETERANGE, iFrom, iTo - iFrom)
							EndIf
						EndIf

					Else
						SendEditorMessage(#SCI_INSERTTEXT, SendEditorMessage(#SCI_POSITIONFROMLINE, iRow), *pSemi)
					EndIf

				Next

				SendEditorMessage(#SCI_ENDUNDOACTION)
				FreeMemory(*pSemi)

				If bRemove
					ChangeStatus(sZC_TrF("Linter - Fix: %1() removed (Ctrl+Z takes it back)", sName), 5000)
				Else
					ChangeStatus(sZC_TrF("Linter - Fix: %1() commented out (Ctrl+Z takes it back)", sName), 5000)
				EndIf

				bResult = #True
			EndIf

		EndIf

	Else
		ChangeStatus(sZC_TrF("Fix: %1 isn't on line %2 now - check the file again (Ctrl+Alt+L)", sName + "()", Str(iLine + 1)), 5000)
	EndIf

	If iReProc	: FreeRegularExpression(iReProc)	: EndIf

	If iReAny	: FreeRegularExpression(iReAny)		: EndIf

	If iReEnd	: FreeRegularExpression(iReEnd)		: EndIf

	If iReDecl	: FreeRegularExpression(iReDecl)	: EndIf

	FreeList(ll_iRows())
	ProcedureReturn bResult
EndProcedure

; [ZC-TabStep] added 18/12/2026 - the file's own indent step: the greatest common divisor of its space-only indents
; (2 in the IDE's own source, which goes up 2 spaces a level). The tab length when it isn't a smaller step that divides
; it (1 space, 3 spaces, none found ...): then each tab length of spaces is a tab, as before
Procedure.i iZC_LintFix_SpaceStep()
	Protected iLines.i = SendEditorMessage(#SCI_GETLINECOUNT), iLine.i, iTab.i = TabLength, iStep.i, iSpaces.i, iRest.i, sLine.s

	If iTab < 1
		iTab = 4
	EndIf

	For iLine = 0 To iLines - 1
		sLine = GetLine(iLine)

		If Left(sLine, 1) = " " And Trim(Trim(sLine), #TAB$) <> ""
			iSpaces = Len(sLine) - Len(LTrim(sLine))

			If Mid(sLine, iSpaces + 1, 1) <> #TAB$	; spaces only (a tab after them: counted by columns, as before)

				While iSpaces		; Euclid: iStep = gcd(iStep, iSpaces)
					iRest	= iStep % iSpaces
					iStep	= iSpaces
					iSpaces	= iRest
				Wend

			EndIf

		EndIf

	Next

	If iStep >= 2 And iStep < iTab And iTab % iStep = 0
		ProcedureReturn iStep
	EndIf

	ProcedureReturn iTab
EndProcedure

; the indent of a line as tabs (spaces and tabs mixed counted to their columns; spaces left over stay)
; [ZC-TabStep] iStep: the file's indent step (iZC_LintFix_SpaceStep()) - a line indented with spaces only gets a tab for each
; step (2 spaces -> 1 tab in a file that goes up 2 a level; was: by the tab length only, so 2 spaces stayed and the note too)
Procedure.s sZC_LintFix_TabIndent(sLine.s, iStep.i = 0)
	Protected iChar.i, iCol.i, iTab.i = TabLength, sChar.s, iSpaces.i

	If iTab < 1
		iTab = 4
	EndIf

	iSpaces = Len(sLine) - Len(LTrim(sLine))

	If iStep >= 1 And iSpaces > 0 And Mid(sLine, iSpaces + 1, 1) <> #TAB$		; [ZC-TabStep] spaces only
		ProcedureReturn RSet("", iSpaces / iStep, #TAB$) + Space(iSpaces % iStep) + Mid(sLine, iSpaces + 1)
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
	Protected iItem.i = GetGadgetState(#GADGET_ZCLintList)

	If iItem >= 0	; [ZC-ModernLint] changed 10/12/2026 - the menu is in ZC_LintFix_MenuFor() now, the Linter page uses it too
		ZC_LintFix_MenuFor(GetGadgetItemData(#GADGET_ZCLintList, iItem), sZC_LintView_EnglishTag(GetGadgetItemText(#GADGET_ZCLintList, iItem, #ZC_LintView_ColLevel)), GetGadgetItemText(#GADGET_ZCLintList, iItem, #ZC_LintView_ColNote))	; [ZC-Lang4] in the IDE's language
	EndIf

EndProcedure

; [ZC-ModernLint] the menu for one note: its line (0 based), its tag (in English) and its text
Procedure ZC_LintFix_MenuFor(iLine.i, sTag.s, sNote.s)
	Protected sFix.s

	If iLine < 0 Or *ActiveSource = 0 Or *ActiveSource <> giZCLintViewSource Or *ActiveSource\EditorGadget <> giZCLintViewGadget
		ProcedureReturn
	EndIf

	giZCLintFixLine	= iLine
	sFix			= sZC_LintFix_Work(sTag, sNote)	; [ZC-ModernLint] (were read from the list's row)
	gsZCLintFixNote	= sNote	; [ZC-LintPreview] added 26/11/2026

	; [ZC-LintUnusedFix] changed 10/12/2026 - made again each time: some notes have a second fix (was made once)
	If giZCLintFixMenu And IsMenu(giZCLintFixMenu)
		FreeMenu(giZCLintFixMenu)	; cleanup
	EndIf

	giZCLintFixMenu = 0

	If giZCLintFixMenu = 0
		giZCLintFixMenu = CreatePopupMenu(#PB_Any)

		If giZCLintFixMenu
			MenuItem(#MENU_ZCLintFix,		sZC_Tr("Fix"))	; [ZC-Lang4] in the IDE's language

			If gsZCLintFix2 <> ""		; [ZC-LintUnusedFix]
				MenuItem(#MENU_ZCLintFix2, sZC_Tr("Fix") + ": " + gsZCLintFix2)
			EndIf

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
; [ZC-ExplicitDecl] added 07/12/2026 - Zeb & Claude ------------------------------------------------
; The EnableExplicit fix also declares what the file used without declaring, so it still compiles:
; a copy of the file (with EnableExplicit in) is syntax checked in a thread, again and again; each
; "not declared" the compiler names gets a Define (main code) or a Protected (in its procedure) in the
; copy, until it checks clean. Then the list is shown, and on Yes the whole change goes into the
; editor as one undo step.

#ZC_Event_ExplicitDone	= #PB_Event_FirstCustomValue + 311	; [ZC-ExplicitDecl] its thread finished (EventData() = its job)
#ZC_Explicit_MaxRuns	= 200								; [ZC-ExplicitDecl] at most this many checks

Structure stZCExplicitJob
	sCompiler.s			; pbcompiler
	sDir.s				; the source's folder (IncludePath for the copy)
	sTemp.s				; the copy
	sThread.s			; "1" = check with the thread-safe switch
	sNL.s				; the editor's line end
	sText.s				; the text: in = with EnableExplicit, out = with the declarations too
	iDefine.i			; the line of our Define (-1 = none yet)
	iTop.i				; the EnableExplicit line (0 based)
	sAdded.s			; what was added, one per line, for the question
	sStop.s				; why it stopped early ("" = it checks clean)
	iRuns.i
EndStructure

Global gbZCExplicitBound.b		; [ZC-ExplicitDecl] the event is bound
Global gbZCExplicitBusy.b		; [ZC-ExplicitDecl] a check is running

; [ZC-ExplicitDecl] a name with its type from its prefix (iCount -> iCount.i); a $ name stays as it is
Procedure.s sZC_ExplicitTyped(sName.s)
	Protected sFirst.s = Left(sName, 1), sSecond.s = Mid(sName, 2, 1)

	If Right(sName, 1) = "$" Or FindString(sName, ".")
		ProcedureReturn sName
	EndIf

	If Len(sName) > 1 And FindString("ibwlqfdsacu", sFirst, 1, #PB_String_CaseSensitive) And sSecond <> LCase(sSecond)
		ProcedureReturn sName + "." + sFirst
	EndIf

	ProcedureReturn sName
EndProcedure

; [ZC-ExplicitDecl] the first word of a line (a procedure line's ".type" taken off)
Procedure.s sZC_ExplicitWord(sLine.s)
	Protected sWord.s = LCase(StringField(Trim(ReplaceString(sLine, #TAB$, " ")), 1, " "))

	ProcedureReturn StringField(StringField(sWord, 1, "."), 1, "(")
EndProcedure

; [ZC-ExplicitDecl] syntax check the copy once: "" = clean, else the compiler's output
Procedure.s sZC_ExplicitCheck(*Job.stZCExplicitJob)
	Protected iFile.i, iProg.i, sArgs.s, sOut.s

	iFile = CreateFile(#PB_Any, *Job\sTemp)

	If iFile = 0
		ProcedureReturn "!" + sZC_Tr("The check copy couldn't be written")
	EndIf

	WriteStringFormat(iFile, #PB_UTF8)

	If *Job\sDir <> ""		; IncludePath at the start of line 1: relative includes work, line numbers stay the same
		WriteString(iFile, "IncludePath " + #DQUOTE$ + *Job\sDir + #DQUOTE$ + " : ", #PB_UTF8)
	EndIf

	WriteString(iFile, *Job\sText, #PB_UTF8)
	CloseFile(iFile)

	CompilerIf #CompileWindows
		sArgs = #DQUOTE$ + *Job\sTemp + #DQUOTE$ + " /CHECK"
		If *Job\sThread <> "" : sArgs + " /THREAD" : EndIf
	CompilerElse
		sArgs = #DQUOTE$ + *Job\sTemp + #DQUOTE$ + " --check"
		If *Job\sThread <> "" : sArgs + " --thread" : EndIf
	CompilerEndIf

	iProg = RunProgram(*Job\sCompiler, sArgs, GetPathPart(*Job\sTemp), #PB_Program_Open | #PB_Program_Read | #PB_Program_Hide)

	If iProg = 0
		ProcedureReturn "!" + sZC_Tr("The compiler couldn't be started")
	EndIf

	While ProgramRunning(iProg)

		If AvailableProgramOutput(iProg)
			sOut + ReadProgramString(iProg) + #LF$
		Else
			Delay(10)
		EndIf

	Wend

	While AvailableProgramOutput(iProg)
		sOut + ReadProgramString(iProg) + #LF$
	Wend

	If ProgramExitCode(iProg) = 0
		sOut = ""
	EndIf

	CloseProgram(iProg)		; cleanup
	ProcedureReturn sOut
EndProcedure

; [ZC-ExplicitDecl] the thread: check, declare what the compiler names, check again ...
Procedure ZC_ExplicitThread(*Job.stZCExplicitJob)
	Protected sOut.s, sMsg.s, sName.s, sDecl.s, sLast.s, sLines.s
	Protected iLine.i, iRe.i, iReName.i, iAt.i, iProc.i, iCount.i, iIndex.i
	Protected Dim arr_Line.s(0)

	iRe		= CreateRegularExpression(#PB_Any, "Line (\d+)\s*-\s*(.+)")
	iReName	= CreateRegularExpression(#PB_Any, "(?i)(?:not declared|have to be declared)\s*:\s*([A-Za-z_][A-Za-z0-9_]*\$?)")	; [ZC-ExplicitDecl] the compiler says "With 'EnableExplicit', variables have to be declared: x."

	If iRe = 0 Or iReName = 0
		*Job\sStop = sZC_Tr("The check couldn't be set up")

	Else

		While *Job\iRuns < #ZC_Explicit_MaxRuns
			*Job\iRuns + 1
			sOut = sZC_ExplicitCheck(*Job)

			If sOut = ""
				Break						; checks clean
			EndIf

			If Left(sOut, 1) = "!"
				*Job\sStop = Mid(sOut, 2)
				Break
			EndIf

			; the error, its line, and the name not declared
			sMsg	= Trim(StringField(Trim(sOut), 1, #LF$))
			iLine	= -1
			sName	= ""

			If ExamineRegularExpression(iRe, sOut) And NextRegularExpressionMatch(iRe)
				iLine	= Val(RegularExpressionGroup(iRe, 1)) - 1	; 0 based
				sMsg	= Trim(RegularExpressionGroup(iRe, 2))
			EndIf

			If FindString(sOut, "included file", 1, #PB_String_NoCase)
				iLine = -1				; not in this file: nothing here can fix it
			EndIf

			If ExamineRegularExpression(iReName, sMsg) And NextRegularExpressionMatch(iReName)
				sName = RegularExpressionGroup(iReName, 1)
			EndIf

			If iLine < 0 Or sName = "" Or sName = sLast
				*Job\sStop = sMsg		; another kind of error (or one we can't fix): stop here
				Break
			EndIf

			sLast	= sName
			iCount	= CountString(*Job\sText, *Job\sNL) + 1
			ReDim arr_Line(iCount - 1)

			For iIndex = 0 To iCount - 1
				arr_Line(iIndex) = StringField(*Job\sText, iIndex + 1, *Job\sNL)
			Next

			; in a procedure? look back from the line to a Procedure (an EndProcedure first = main code)
			iProc = -1

			For iAt = iLine To 0 Step -1

				Select sZC_ExplicitWord(arr_Line(iAt))

					Case "endprocedure"
						Break

					Case "procedure", "procedurec", "proceduredll", "procedurecdll"
						iProc = iAt
						Break

				EndSelect

			Next

			sDecl = sZC_ExplicitTyped(sName)

			If iProc >= 0				; a Protected straight after its Procedure line
				*Job\sAdded + "Protected " + sDecl + "    (" + Trim(ReplaceString(arr_Line(iProc), #TAB$, " ")) + ")" + #LF$
				arr_Line(iProc) + *Job\sNL + #TAB$ + "Protected " + sDecl + #TAB$ + "; [ZC-ExplicitDecl]"

				If *Job\iDefine > iProc
					*Job\iDefine + 1
				EndIf

			ElseIf *Job\iDefine < 0		; the first one in main code: a Define line after EnableExplicit
				arr_Line(*Job\iTop)	+ *Job\sNL + "Define " + sDecl + #TAB$ + "; [ZC-ExplicitDecl]"
				*Job\iDefine		= *Job\iTop + 1
				*Job\sAdded			+ "Define " + sDecl + #LF$

			Else						; more in main code: on the same Define line
				arr_Line(*Job\iDefine) = ReplaceString(arr_Line(*Job\iDefine), #TAB$ + "; [ZC-ExplicitDecl]", ", " + sDecl + #TAB$ + "; [ZC-ExplicitDecl]")
				*Job\sAdded + "Define " + sDecl + #LF$
			EndIf

			sLines = ""

			For iIndex = 0 To iCount - 1

				If iIndex > 0
					sLines + *Job\sNL
				EndIf

				sLines + arr_Line(iIndex)
			Next

			*Job\sText = sLines
		Wend

		If *Job\iRuns >= #ZC_Explicit_MaxRuns And sOut <> ""
			*Job\sStop = sZC_Tr("Stopped after") + " " + Str(#ZC_Explicit_MaxRuns) + " " + sZC_Tr("checks")
		EndIf

	EndIf

	If iRe : FreeRegularExpression(iRe) : EndIf				; cleanup
	If iReName : FreeRegularExpression(iReName) : EndIf
	FreeArray(arr_Line())
	DeleteFile(*Job\sTemp)

	PostEvent(#ZC_Event_ExplicitDone, #WINDOW_Main, 0, 0, *Job)	; the main thread asks (and frees the job)
EndProcedure

; [ZC-ExplicitDecl] the thread finished: show what it found, and put it in on Yes
Procedure ZC_ExplicitDone()
	Protected *Job.stZCExplicitJob = EventData(), *pText, sAsk.s

	gbZCExplicitBusy = #False

	If *Job = 0
		ProcedureReturn
	EndIf

	If *ActiveSource = 0 Or *ActiveSource = *ProjectInfo
		FreeStructure(*Job)		; cleanup
		ProcedureReturn
	EndIf

	sAsk = sZC_Tr("EnableExplicit goes in after the file's first comment lines.") + #LF$ + #LF$

	If *Job\sAdded <> ""
		sAsk + sZC_Tr("These are used without being declared, so they get declared too:") + #LF$ + #LF$ + *Job\sAdded + #LF$
	EndIf

	If *Job\sStop <> ""
		sAsk + sZC_Tr("The check stopped at an error it can't fix - after this, the compiler will show it:") + #LF$ + *Job\sStop + #LF$ + #LF$
	ElseIf *Job\sAdded = ""
		sAsk + sZC_Tr("Everything used is already declared.") + #LF$ + #LF$
	Else
		sAsk + sZC_Tr("With these, the file checks clean.") + #LF$ + #LF$
	EndIf

	sAsk + sZC_Tr("Put it in? (one undo step)")

	If MessageRequester(sZC_Tr("Linter - Fix"), sAsk, #PB_MessageRequester_YesNo | #PB_MessageRequester_Info) = #PB_MessageRequester_Yes

		If *ActiveSource\Parser\Encoding = 1
			*pText = UTF8(*Job\sText)
		Else
			*pText = Ascii(*Job\sText)
		EndIf

		If *pText
			SendEditorMessage(#SCI_BEGINUNDOACTION)
			SendEditorMessage(#SCI_SETTARGETRANGE, 0, SendEditorMessage(#SCI_GETLENGTH))
			SendEditorMessage(#SCI_REPLACETARGET, -1, *pText)
			SendEditorMessage(#SCI_ENDUNDOACTION)
			FreeMemory(*pText)	; cleanup
			ZC_Rules_RunNow()	; the notes made again for the file as it is now
		EndIf

	EndIf

	FreeStructure(*Job)			; cleanup
EndProcedure

; [ZC-ExplicitDecl] start it: EnableExplicit into a copy of the text at iTop, then the thread
Procedure ZC_ExplicitStart(iTop.i, bAtEnd.b)
	Protected *Job.stZCExplicitJob, sNL.s, iLines.i, iIndex.i, sText.s

	If gbZCExplicitBusy
		ProcedureReturn
	EndIf

	If FileSize(*CurrentCompiler\Executable$) <= 0
		MessageRequester(sZC_Tr("Linter - Fix"), sZC_Tr("No compiler found - EnableExplicit can't be checked."), #PB_MessageRequester_Warning)
		ProcedureReturn
	EndIf

	If gbZCExplicitBound = #False
		BindEvent(#ZC_Event_ExplicitDone, @ZC_ExplicitDone(), #WINDOW_Main)
		gbZCExplicitBound = #True
	EndIf

	*Job = AllocateStructure(stZCExplicitJob)

	If *Job = 0
		ProcedureReturn
	EndIf

	sNL		= sZC_EditorNL(*ActiveSource)
	iLines	= SendEditorMessage(#SCI_GETLINECOUNT)

	For iIndex = 0 To iLines - 1

		If iIndex > 0
			sText + sNL
		EndIf

		If iIndex = iTop And bAtEnd = #False
			sText + "EnableExplicit" + sNL + sNL
		EndIf

		sText + RemoveString(RemoveString(GetLine(iIndex), #CR$), #LF$)

		If iIndex = iTop And bAtEnd
			sText + sNL + "EnableExplicit"
		EndIf

	Next

	*Job\sCompiler	= *CurrentCompiler\Executable$
	*Job\sDir		= GetPathPart(*ActiveSource\FileName$)
	*Job\sTemp		= GetTemporaryDirectory() + "ZC_Explicit_" + Str(ElapsedMilliseconds()) + ".pb"
	*Job\sNL		= sNL
	*Job\sText		= sText
	*Job\iDefine	= -1

	If bAtEnd
		*Job\iTop = iTop + 1
	Else
		*Job\iTop = iTop
	EndIf

	If *ActiveSource\EnableThread
		*Job\sThread = "1"
	EndIf

	gbZCExplicitBusy = #True

	If CreateThread(@ZC_ExplicitThread(), *Job) = 0
		gbZCExplicitBusy = #False
		FreeStructure(*Job)		; cleanup
	EndIf

EndProcedure
; [ZC-ExplicitDecl] end -------------------------------------------------------------------------

; [ZC-RiskFix] the fix itself: shown first, then one undo step; #True = it was made
Procedure.b bZC_LintFix_NullCheck(iMade.i, sName.s)
	Protected iFrom.Integer, iTo.Integer, sNew.s, sAsk.s, sShow.s, iLine.i, iLines.i, iStart.i, iEnd.i, *pText

	If bZC_LintFix_NullRange(iMade, sName, @iFrom, @iTo) = #False
		ProcedureReturn #False
	EndIf

	sNew	= sZC_LintFix_NullText(iFrom\i, iTo\i, sName, sZC_EditorNL(*ActiveSource))
	sShow	= ReplaceString(RemoveString(sNew, #CR$), #TAB$, "    ")
	iLines	= CountString(sShow, #LF$) + 1
	sAsk	= sZC_TrF("Lines %1 to %2 after the fix:", Str(iFrom\i + 1), Str(iTo\i + 1)) + #LF$ + #LF$

	For iLine = 1 To iLines

		If iLine > 24
			sAsk + "    ..." + #LF$
			Break
		EndIf

		sAsk + StringField(sShow, iLine, #LF$) + #LF$
	Next

	sAsk + #LF$ + sZC_Tr("Make the change?  (Ctrl+Z takes it back)")

	If MessageRequester(sZC_Tr("Linter - Fix"), sAsk, #PB_MessageRequester_YesNo | #PB_MessageRequester_Info) <> #PB_MessageRequester_Yes
		ProcedureReturn #False
	EndIf

	iStart	= SendEditorMessage(#SCI_POSITIONFROMLINE, iFrom\i)
	iEnd	= SendEditorMessage(#SCI_GETLINEENDPOSITION, iTo\i)

	If *ActiveSource\Parser\Encoding = 1
		*pText = UTF8(sNew)
	Else
		*pText = Ascii(sNew)
	EndIf

	If *pText = 0
		ProcedureReturn #False
	EndIf

	SendEditorMessage(#SCI_BEGINUNDOACTION)
	SendEditorMessage(#SCI_SETTARGETRANGE, iStart, iEnd)
	SendEditorMessage(#SCI_REPLACETARGET, -1, *pText)
	SendEditorMessage(#SCI_ENDUNDOACTION)
	FreeMemory(*pText)	; cleanup
	ProcedureReturn #True
EndProcedure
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

		Case #MENU_ZCLintFix, #MENU_ZCLintFix2	; [ZC-LintUnusedFix] + the second fix

			Select giZCLintFixKind
				Case #ZC_LintFix_Unused		; [ZC-LintUnusedFix] added 10/12/2026
					bCheck = bZC_LintFix_Unused(iLine, gsZCLintFixOld, Bool(gsZCLintFixNew <> ""), Bool(iMenu = #MENU_ZCLintFix2))

				Case #ZC_LintFix_UnusedProc	; [ZC-LintUnusedProc] added 16/12/2026 - the first fix comments it out, the second removes it
					bCheck = bZC_LintFix_UnusedProc(iLine, gsZCLintFixOld, Bool(iMenu = #MENU_ZCLintFix2))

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
					iLines	= SendEditorMessage(#SCI_GETLINECOUNT)
					iAt		= 0
					iCol	= iZC_LintFix_SpaceStep()	; [ZC-TabStep] the file's indent step

					For iTop = 0 To iLines - 1
						sTop = GetLine(iTop)

						If Left(sTop, 1) = " " And Trim(sTop) <> "" And sZC_LintFix_TabIndent(sTop, iCol) <> sTop	; [ZC-TabStep] + only what the fix changes (was: every one, so a run that changed nothing still said done)
							iAt + 1
						EndIf

					Next

					If iAt = 0		; [ZC-TabStep] added - say so (it did nothing before, silently)
						ChangeStatus(sZC_Tr("Linter - Fix: the lines indented with spaces have less than one indent step of spaces - nothing to change"), 5000)
					ElseIf MessageRequester(sZC_Tr("Linter - Fix"), sZC_TrF("%1 lines are indented with spaces.", Str(iAt)) + #LF$ + #LF$ + sZC_Tr("Indent them all with tabs (the tab length in the Preferences; spaces left over stay)?") + #LF$ + #LF$ + sZC_Tr("One Ctrl+Z takes it all back."), #PB_MessageRequester_YesNo | #PB_MessageRequester_Info) = #PB_MessageRequester_Yes
						SendEditorMessage(#SCI_BEGINUNDOACTION)		; all the lines in one undo step (the one-line changes inside nest in it)

						For iTop = 0 To iLines - 1
							sTop = GetLine(iTop)

							If Left(sTop, 1) = " " And Trim(sTop) <> "" And sZC_LintFix_TabIndent(sTop, iCol) <> sTop
								ZC_LintFix_SetLine(iTop, sZC_LintFix_TabIndent(sTop, iCol))	; [ZC-TabStep] by the file's indent step
							EndIf

						Next

						SendEditorMessage(#SCI_ENDUNDOACTION)
						ChangeStatus(sZC_TrF("Linter - Fix: %1 lines indented with tabs (Ctrl+Z takes it back)", Str(iAt)), 5000)
						bCheck = #True
					EndIf

				Case #ZC_LintFix_Tabs
					bCheck = bZC_LintFix_AskSetLine(iLine, sZC_LintFix_TabIndent(sLine, iZC_LintFix_SpaceStep()))	; [ZC-QuickFix] shown first  [ZC-TabStep] by the file's indent step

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

				Case #ZC_LintFix_NullCheck	; [ZC-RiskFix] added 10/12/2026
					bCheck = bZC_LintFix_NullCheck(iLine, gsZCLintFixOld)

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

					; [ZC-ExplicitDecl] was: a Yes/No, then EnableExplicit put straight in (and the file then failed to
					; compile for every variable not declared). Now a check first declares those too, then it asks.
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
						ZC_ExplicitStart(iLines - 1, #True)		; [ZC-ExplicitDecl]
					Else
						ZC_ExplicitStart(iTop, #False)			; [ZC-ExplicitDecl]
					EndIf

				Case #ZC_LintFix_Cleaner

					CompilerIf #ZC_Cleanup
						ZC_CleanupOpen()
					CompilerEndIf

			EndSelect

	EndSelect

	If bCheck			; the notes made again for the file as it is now
		ZC_Rules_RunNow()
		SetActiveGadget(*ActiveSource\EditorGadget)	; [ZC-PageKeys] added - typing goes on in the editor (the Linter page kept the keyboard)
	EndIf

EndProcedure

; [ZC-LintTipWrap] added 09/12/2026 - a long tooltip broken into lines of about iWidth characters (at the spaces)
Procedure.s sZC_LintView_Wrap(sText.s, iWidth.i = 60)
	Protected sOut.s, sLine.s, sWord.s, iCount.i, iIdx.i

	iCount = CountString(sText, " ") + 1

	For iIdx = 1 To iCount
		sWord = StringField(sText, iIdx, " ")

		If sLine <> "" And Len(sLine) + 1 + Len(sWord) > iWidth
			sOut + sLine + #LF$
			sLine = sWord
		ElseIf sLine = ""
			sLine = sWord
		Else
			sLine + " " + sWord
		EndIf

	Next

	ProcedureReturn sOut + sLine
EndProcedure

CompilerIf #CompileWindows

	; [ZC-LintTipWrap2] added 09/12/2026 - Windows shows a tooltip on one line (cut off) until it is given a width:
	; each tooltip window of this thread is looked at, the one holding the gadget (lParam) gets 400 px, so it wraps
	Procedure.i iZC_LintView_TipEnum(hWnd.i, lParam.i)
		Protected sClass.s = Space(64), stTool.TOOLINFO, iIdx.i, iCount.i

		GetClassName_(hWnd, @sClass, 64)

		If sClass = "tooltips_class32"
			iCount = SendMessage_(hWnd, #TTM_GETTOOLCOUNT, 0, 0)

			For iIdx = 0 To iCount - 1
				stTool\cbSize = SizeOf(TOOLINFO)

				If SendMessage_(hWnd, #TTM_ENUMTOOLS, iIdx, @stTool) And (stTool\uId = lParam Or stTool\hwnd = lParam)
					SendMessage_(hWnd, #TTM_SETMAXTIPWIDTH, 0, DesktopScaledX(400))
				EndIf

			Next

		EndIf

		ProcedureReturn #True
	EndProcedure

CompilerEndIf

; once, from CreateGUI(), in its tab: the panel and what is in it
Procedure ZC_LintView_Create()
	ContainerGadget(#GADGET_ZCLintView, 0, 0, 1, 1)	; not size 0 (Linux: as small as possible)
	ComboBoxGadget(#GADGET_ZCLintFilter, 0, 0, 1, 1)
	TextGadget(#GADGET_ZCLintHead, 0, 0, 1, 1, "")
	ListIconGadget(#GADGET_ZCLintList, 0, 0, 1, 1, sZC_Tr("Level"), DesktopScaledX(90), #PB_ListIcon_FullRowSelect | #PB_ListIcon_AlwaysShowSelection)	; [ZC-Lang4] in the IDE's language
	AddGadgetColumn(#GADGET_ZCLintList, #ZC_LintView_ColLine, sZC_Tr("Line"), DesktopScaledX(60))	; [ZC-Lang4] in the IDE's language
	AddGadgetColumn(#GADGET_ZCLintList, #ZC_LintView_ColNote, sZC_Tr("Note"), DesktopScaledX(600))	; [ZC-Lang4] in the IDE's language
	ZC_ThemeRows(#GADGET_ZCLintList)	; [ZC-ModernSpace] rows 24 px in the modern look
	CloseGadgetList()

	gsZCLintViewTag(0) = "All"
	gsZCLintViewTag(1) = "Leak"
	gsZCLintViewTag(2) = "Risk"
	gsZCLintViewTag(3) = "Clash"
	gsZCLintViewTag(4) = "Advisory"
	gsZCLintViewTag(5) = "Style"
	gsZCLintViewTag(6) = "Speed"

	GadgetToolTip(#GADGET_ZCLintFilter,	sZC_LintView_Wrap(sZC_Tr("Show all the notes, or one kind only") + " - " + sZC_Tr("Hide Style") + ": " + sZC_Tr("everything but [Style]")))	; [ZC-Lang4] in the IDE's language [ZC-LintHideStyle] [ZC-LintTipWrap]
	GadgetToolTip(#GADGET_ZCLintList,	sZC_LintView_Wrap("Click a column's title to sort by it (again: the other way round) - click a row: its whole note in the status bar - double-click: go to its line - right-click: Fix it / Ignore on this line  (LintView v" + #ZC_Ver_LintView$ + ")"))	; [ZC-LintTipWrap] about 60 characters a line

	CompilerIf #CompileWindows	; [ZC-LintTipWrap2] the tooltips given a width, so their lines show
		EnumThreadWindows_(GetCurrentThreadId_(), @iZC_LintView_TipEnum(), GadgetID(#GADGET_ZCLintList))
		EnumThreadWindows_(GetCurrentThreadId_(), @iZC_LintView_TipEnum(), GadgetID(#GADGET_ZCLintFilter))
	CompilerEndIf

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

		If *ActiveSource And FindMapElement(gmp_ZCLintStale(), Str(*ActiveSource))	; [ZC-LintStale] edited since the check
			sHead = "Linter v" + #ZC_Ver_Rules$ + ": " + sZC_Tr("notes from last save - save to refresh") + "   " + sCounts
		Else
			sHead + sCounts + "  " + sZC_Tr("(click a title to sort, double-click a row to go to its line)")	; [ZC-Lang4] in the IDE's language
		EndIf

	EndIf

	SetGadgetText(#GADGET_ZCLintHead, sHead)
	ZC_LogTabs_LinterCount(giZCLintViewCount(0))	; [ZC-LogTabs] the tab's title: "Linter (n)"
	ZC_LintView_FilterItems()
	ZC_LintView_Fill()
EndProcedure

; a row double-clicked: the editor goes to its line (iLine 0 based; sent through the main loop: #ZC_Event_LintJump)
Procedure ZC_LintView_Jump(iLine.i)
	Protected iTop.i	; [ZC-LintTop]

	If *ActiveSource = 0 Or *ActiveSource <> giZCLintViewSource Or *ActiveSource\EditorGadget <> giZCLintViewGadget
		ProcedureReturn	; another source by now
	EndIf

	If iLine >= 0
		ChangeActiveLine(iLine + 1, -5)		; 1 based, a few lines shown above it

		; [ZC-LintTop] added 10/12/2026 - near the top: its notes are under it. (ChangeActiveLine() doesn't count the note lines
		; above it, so the line came in at the bottom.)
		iTop = SendEditorMessage(#SCI_VISIBLEFROMDOCLINE, iLine, 0) - 2

		If iTop < 0
			iTop = 0
		EndIf

		SendEditorMessage(#SCI_SETFIRSTVISIBLELINE, iTop, 0)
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
