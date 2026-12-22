; --------------------------------------------------------------------------------------------
;  [ZC-Licence] Copyright (c) 2026 Zeb (github.com/sZebuddi). Written by Zeb & Claude.
;  Part of an unofficial modified PureBasic IDE. Licensed under the GNU GPL v3 -
;  see LICENSE in the project root. Not made or supported by Fantaisie Software.
;  [ZC-Credit] Extra term (GPL v3 s.7b): keep the Zeb & Claude credit - see ZC-NOTICE.txt.
; --------------------------------------------------------------------------------------------
;  [ZC-QuickFix] New file - added by Zeb & Claude, 28/11/2026
;  Last updated : 10/12/2026 UK   ([ZC-LintUnusedFix] a variable never used: delete or comment out its declaration);  10/12/2026 UK   (version 5 [ZC-NoLintStatus] ZC_QF_CaretHint() is no longer called);  29/11/2026 00:55 UK   (version 4 [ZC-SpeedWorth] the teal bulb ([Speed?]) gives the menu too);  28/11/2026 20:50 UK   (version 3 [ZC-FoldNotes] a fold line lists the notes inside its block too (Line n: ... -> go there, unfolded); the grey bulb on a fold line with notes only inside; the status bar says so);  28/11/2026 20:30 UK   (version 2 [ZC-BulbMargin] the bulbs have their own margin: a plain click there gives the menu, on a fold line too);  28/11/2026 18:44 UK   (version 1)
;
;  The light bulb, as in Visual Studio and VS Code: the Linter's quick fixes from the editor itself (they were only in the
;  Linter list's right-click menu).
;    - the cursor goes onto a line with a Linter note: the status bar shows a light bulb, how many notes and Ctrl+.
;    - Ctrl+. (Edit > Quick Fix): a menu at the cursor with a fix for each note on the line, Ignore on this line
;      (; lint-ok) and Check the file again
;    - a Linter arrow in the margin clicked: the same menu at the mouse (on a fold line - Procedure, If ... - Shift+click,
;      a plain click still folds)
;  The fixes are the Linter list's own (ZC_LintFix_Do() in ZC_LintView.pb). A fix that changes one line shows the line
;  before and after first (bZC_LintFix_AskSetLine()); Ctrl+Z takes it back in one step.
;  Built in with the Linter (#ZC_Rules). Its version: ZC_Version.pbi (#ZC_Ver_QuickFix$).
; --------------------------------------------------------------------------------------------

#ZC_QF_Max		= 10		; notes on one line in the menu (#MENU_ZCQuickFirst - #MENU_ZCQuickLast)

Global giZCQFMenu.i			; the light bulb menu (#PB_Any), made again each time
Global giZCQFLine.i = -1		; the line it is for (0 based), -1 = none
Global giZCQFCount.i			; the notes in it
Global Dim garr_ZCQFTag.s(#ZC_QF_Max - 1)		; each note's English tag ("Style")
Global Dim garr_ZCQFNote.s(#ZC_QF_Max - 1)		; each note's text (after its tag)
Global Dim garr_ZCQFLine.i(#ZC_QF_Max - 1)		; [ZC-FoldNotes] each note's line (another line: a note inside a fold - chosen, it is gone to)
Global giZCQFOwn.i				; [ZC-FoldNotes] how many of the notes are the line's own (the rest are inside its block)
Global giZCQFHintSource.i		; the status bar hint: the source and line last looked at (so it is shown once per line)
Global giZCQFHintLine.i = -1
Global gsZCQFBulb.s = Space(2)	; the light bulb (U+1F4A1, two UTF-16 halves - Chr() takes none of them)
PokeU(@gsZCQFBulb,		$D83D)
PokeU(@gsZCQFBulb + 2,	$DCA1)

; one line's Linter notes added to the arrays (a line with a Linter bulb and a note); the notes it added
; [ZC-FoldNotes] split out 28/11/2026 (was all of iZC_QF_ReadNotes()) - garr_ZCQFLine() keeps each note's line
Procedure.i iZC_QF_AddLine(iGadget.i, iLine.i)
	Protected iMask.i, iLen.i, *pBuf, sNotes.s, sNote.s, iIndex.i, iBracket.i, iAdded.i

	iMask = #ZC_Rules_MaskNotes		; [ZC-SpeedWorth] + the teal bulb (was the three markers)

	If ScintillaSendMessage(iGadget, #SCI_MARKERGET, iLine) & iMask = 0
		ProcedureReturn 0
	EndIf

	iLen = ScintillaSendMessage(iGadget, #SCI_ANNOTATIONGETTEXT, iLine, 0)

	If iLen <= 0
		ProcedureReturn 0	; only the minimap's jump arrow (it shares marker 14)
	EndIf

	*pBuf = AllocateMemory(iLen + 1)

	If *pBuf
		ScintillaSendMessage(iGadget, #SCI_ANNOTATIONGETTEXT, iLine, *pBuf)
		sNotes = PeekS(*pBuf, iLen, #PB_UTF8 | #PB_ByteLength)
		FreeMemory(*pBuf)	; cleanup

		For iIndex = 1 To CountString(sNotes, #LF$) + 1
			sNote		= StringField(sNotes, iIndex, #LF$)
			iBracket	= FindString(sNote, "]")

			If Left(sNote, 1) <> "[" Or iBracket = 0 Or giZCQFCount >= #ZC_QF_Max	; every Linter note starts with its tag
				Continue
			EndIf

			garr_ZCQFTag(giZCQFCount)	= Mid(sNote, 2, iBracket - 2)
			garr_ZCQFNote(giZCQFCount)	= Trim(Mid(sNote, iBracket + 1))
			garr_ZCQFLine(giZCQFCount)	= iLine
			giZCQFCount + 1
			iAdded + 1
		Next

	EndIf

	ProcedureReturn iAdded
EndProcedure

; the Linter notes on a line of the active editor read into the arrays; how many. giZCQFOwn = how many are the line's own.
; [ZC-FoldNotes] bInside: a fold line (Procedure, Macro, ;{ ...) adds the notes inside its block after its own (folded,
; they are hidden)
Procedure.i iZC_QF_ReadNotes(iLine.i, bInside.b = #False)
	Protected iGadget.i, iLast.i, iInner.i

	giZCQFCount	= 0
	giZCQFOwn	= 0

	If *ActiveSource = 0 Or *ActiveSource = *ProjectInfo Or *ActiveSource\IsCode = 0 Or iLine < 0
		ProcedureReturn 0
	EndIf

	iGadget		= *ActiveSource\EditorGadget
	giZCQFOwn	= iZC_QF_AddLine(iGadget, iLine)

	If bInside And ScintillaSendMessage(iGadget, #SCI_GETFOLDLEVEL, iLine) & #SC_FOLDLEVELHEADERFLAG
		iLast = ScintillaSendMessage(iGadget, #SCI_GETLASTCHILD, iLine, -1)

		For iInner = iLine + 1 To iLast

			If giZCQFCount >= #ZC_QF_Max
				Break
			EndIf

			iZC_QF_AddLine(iGadget, iInner)
		Next

	EndIf

	ProcedureReturn giZCQFCount
EndProcedure

; the menu for a line: a fix for each note, Ignore on this line, Check the file again. bAtCaret: at the cursor (Ctrl+.),
; else at the mouse (the margin)
Procedure ZC_QF_Open(iLine.i, bAtCaret.b)
	Protected iNote.i, sFix.s, sItem.s, iCaret.i

	If *ActiveSource = 0 Or *ActiveSource = *ProjectInfo Or *ActiveSource\IsCode = 0
		ProcedureReturn
	EndIf

	If iLine < 0
		iLine = SendEditorMessage(#SCI_LINEFROMPOSITION, SendEditorMessage(#SCI_GETCURRENTPOS))
	EndIf

	If iZC_QF_ReadNotes(iLine, #True) = 0	; [ZC-FoldNotes] + the notes inside a fold line's block
		ChangeStatus("Quick Fix v" + #ZC_Ver_QuickFix$ + ": " + sZC_TrF("no Linter notes on line %1 (Ctrl+Alt+L checks the file)", Str(iLine + 1)), 4000)
		ProcedureReturn
	EndIf

	ZC_LintView_Refresh()		; the Linter list on this source: ZC_LintFix_Do() checks it is
	giZCQFLine = iLine

	If giZCQFMenu And IsMenu(giZCQFMenu)
		FreeMenu(giZCQFMenu)	; cleanup - made again with this line's notes
	EndIf

	giZCQFMenu = CreatePopupMenu(#PB_Any)

	If giZCQFMenu = 0
		ProcedureReturn
	EndIf

	For iNote = 0 To giZCQFCount - 1

		If iNote >= giZCQFOwn	; [ZC-FoldNotes] a note inside the block: go to it (the IDE unfolds it)

			If iNote = giZCQFOwn And giZCQFOwn > 0
				MenuBar()
			EndIf

			MenuItem(#MENU_ZCQuickFirst + iNote, sZC_TrF("Line %1", Str(garr_ZCQFLine(iNote) + 1)) + ":  [" + sZC_Tr(garr_ZCQFTag(iNote)) + "]  " + Left(garr_ZCQFNote(iNote), 60) + "  -> " + sZC_Tr("go there"))
			Continue
		EndIf

		giZCLintFixLine	= iLine		; sZC_LintFix_Work() reads the line for some notes
		sFix			= sZC_LintFix_Work(garr_ZCQFTag(iNote), garr_ZCQFNote(iNote))

		If sFix = ""
			sItem = "[" + sZC_Tr(garr_ZCQFTag(iNote)) + "]  " + Left(garr_ZCQFNote(iNote), 70) + "  " + sZC_Tr("(no fix)")
		Else
			sItem = sFix
		EndIf

		MenuItem(#MENU_ZCQuickFirst + iNote, sItem)
		DisableMenuItem(giZCQFMenu, #MENU_ZCQuickFirst + iNote, Bool(sFix = ""))

		If gsZCLintFix2 <> ""		; [ZC-LintUnusedFix] added 10/12/2026 - the note's second fix
			MenuItem(#MENU_ZCQuick2First + iNote, gsZCLintFix2)
		EndIf

	Next

	giZCLintFixLine = -1			; set again when one is chosen
	MenuBar()
	MenuItem(#MENU_ZCQuickIgnore,	sZC_Tr("Ignore on this line") + "  (; lint-ok)")
	MenuItem(#MENU_ZCQuickCheck,	sZC_Tr("Check the file again") + "  (Ctrl+Alt+L)")

	If bAtCaret = #False
		DisplayPopupMenu(giZCQFMenu, WindowID(#WINDOW_Main))	; at the mouse; its events come to the main window (MainMenuEvent)
		ProcedureReturn
	EndIf

	; at the start of the line's text, just under it (screen position) - as the snippets menu does (ZC_Snippets.pb)
	iCaret = SendEditorMessage(#SCI_GETLINEINDENTPOSITION, iLine)

	CompilerIf #CompileWindows
		Protected ptAt.POINT

		ptAt\x = SendEditorMessage(#SCI_POINTXFROMPOSITION, 0, iCaret)
		ptAt\y = SendEditorMessage(#SCI_POINTYFROMPOSITION, 0, iCaret) + SendEditorMessage(#SCI_TEXTHEIGHT, iLine)
		ClientToScreen_(GadgetID(*ActiveSource\EditorGadget), @ptAt)
		TrackPopupMenu_(MenuID(giZCQFMenu), #TPM_LEFTALIGN | #TPM_TOPALIGN | #TPM_RIGHTBUTTON, ptAt\x, ptAt\y, 0, WindowID(#WINDOW_Main), 0)
	CompilerElse
		Protected iX.i, iY.i

		iX = GadgetX(*ActiveSource\EditorGadget, #PB_Gadget_ScreenCoordinate) + DesktopUnscaledX(SendEditorMessage(#SCI_POINTXFROMPOSITION, 0, iCaret))
		iY = GadgetY(*ActiveSource\EditorGadget, #PB_Gadget_ScreenCoordinate) + DesktopUnscaledY(SendEditorMessage(#SCI_POINTYFROMPOSITION, 0, iCaret) + SendEditorMessage(#SCI_TEXTHEIGHT, iLine))
		DisplayPopupMenu(giZCQFMenu, WindowID(#WINDOW_Main), iX, iY)
	CompilerEndIf

EndProcedure

; a menu item chosen (MainMenuEvent): #MENU_ZCQuickFirst - #MENU_ZCQuickLast, #MENU_ZCQuickIgnore, #MENU_ZCQuickCheck
Procedure ZC_QF_Do(iMenu.i)
	Protected iNote.i, iLine.i = giZCQFLine, iFix.i = #MENU_ZCLintFix

	giZCQFLine = -1		; used once

	If iLine < 0
		ProcedureReturn
	EndIf

	; [ZC-LintUnusedFix] added 10/12/2026 - a note's second fix
	If iMenu >= #MENU_ZCQuick2First And iMenu <= #MENU_ZCQuick2Last
		iMenu	= iMenu - #MENU_ZCQuick2First + #MENU_ZCQuickFirst
		iFix	= #MENU_ZCLintFix2
	EndIf

	Select iMenu
		Case #MENU_ZCQuickCheck
			ZC_Rules_RunNow()

		Case #MENU_ZCQuickIgnore
			giZCLintFixLine = iLine
			ZC_LintFix_Do(#MENU_ZCLintIgnore)

		Case #MENU_ZCQuickFirst To #MENU_ZCQuickLast
			iNote = iMenu - #MENU_ZCQuickFirst

			If iNote < giZCQFCount And garr_ZCQFLine(iNote) <> iLine	; [ZC-FoldNotes] a note inside the block: unfolded and gone to
				ChangeActiveLine(garr_ZCQFLine(iNote) + 1, -5)		; (1 based; it unfolds the block - SCI_ENSUREVISIBLE)
				ChangeStatus(gsZCQFBulb + "  " + sZC_Tr("Ctrl+. for this line's quick fixes"), 4000)
			ElseIf iNote < giZCQFCount
				giZCLintFixLine = iLine
				sZC_LintFix_Work(garr_ZCQFTag(iNote), garr_ZCQFNote(iNote))	; the kind and names set again for this note
				gsZCLintFixNote = garr_ZCQFNote(iNote)
				giZCLintFixLine = iLine
				ZC_LintFix_Do(iFix)	; [ZC-LintUnusedFix] (was #MENU_ZCLintFix)
			EndIf

	EndSelect

EndProcedure

; a margin click (SCN_MARGINCLICK, no Ctrl / Alt): on a line with a Linter note the menu comes (through the main loop, so
; the editor keeps the focus). A fold line folds on a plain click, so there it needs Shift. #True = taken
Procedure.b bZC_QF_MarginClick(iGadget.i, iLine.i, iModifiers.i)
	Protected iMask.i = #ZC_Rules_MaskNotes		; [ZC-SpeedWorth] + the teal bulb (was the three markers)

	If *ActiveSource = 0 Or *ActiveSource\IsCode = 0 Or iGadget <> *ActiveSource\EditorGadget
		ProcedureReturn #False	; the other view of a split: as before
	EndIf

	If ScintillaSendMessage(iGadget, #SCI_MARKERGET, iLine) & (1 << #ZC_Rules_MarkerInside)	; [ZC-FoldNotes] the grey bulb: notes inside
		; taken (below)
	ElseIf ScintillaSendMessage(iGadget, #SCI_MARKERGET, iLine) & iMask = 0 Or ScintillaSendMessage(iGadget, #SCI_ANNOTATIONGETTEXT, iLine, 0) <= 0
		ProcedureReturn #False
	EndIf

	If iModifiers & #SCI_SHIFT = 0 And ScintillaSendMessage(iGadget, #SCI_GETFOLDLEVEL, iLine) & #SC_FOLDLEVELHEADERFLAG
		ProcedureReturn #False	; a fold line: folds (Shift+click for the menu)
	EndIf

	PostEvent(#ZC_Event_QuickFix, #WINDOW_Main, 0, 0, iLine)
	ProcedureReturn #True
EndProcedure

; SCN_UPDATEUI: the cursor on another line - one with a Linter note gets the light bulb in the status bar (once per line)
Procedure ZC_QF_CaretHint(iGadget.i)
	Protected iLine.i, iCount.i, iMask.i

	If *ActiveSource = 0 Or iGadget <> *ActiveSource\EditorGadget
		ProcedureReturn
	EndIf

	iLine = ScintillaSendMessage(iGadget, #SCI_LINEFROMPOSITION, ScintillaSendMessage(iGadget, #SCI_GETCURRENTPOS))

	If iLine = giZCQFHintLine And *ActiveSource = giZCQFHintSource
		ProcedureReturn			; the same line: nothing to do (this runs on every scroll and key)
	EndIf

	giZCQFHintLine		= iLine
	giZCQFHintSource	= *ActiveSource
	iMask				= #ZC_Rules_MaskNotes | (1 << #ZC_Rules_MarkerInside)	; [ZC-FoldNotes] + the grey bulb  [ZC-SpeedWorth] + the teal one

	If ScintillaSendMessage(iGadget, #SCI_MARKERGET, iLine) & iMask = 0
		ProcedureReturn			; the usual case: one Scintilla call and out
	EndIf

	iCount = iZC_QF_ReadNotes(iLine, #True)

	If giZCQFOwn = 0 And iCount > 0	; [ZC-FoldNotes] only notes inside the block
		ChangeStatus(gsZCQFBulb + "  " + sZC_TrF("%1 Linter note(s) inside this block - Ctrl+. lists them", Str(iCount)), 4000)
		ProcedureReturn
	EndIf

	iCount = giZCQFOwn

	If iCount = 1
		ChangeStatus(gsZCQFBulb + "  " + sZC_Tr("1 Linter note on this line - Ctrl+. for the quick fixes"), 4000)
	ElseIf iCount > 1
		ChangeStatus(gsZCQFBulb + "  " + sZC_TrF("%1 Linter notes on this line - Ctrl+. for the quick fixes", Str(iCount)), 4000)
	EndIf

EndProcedure

; at shutdown
Procedure ZC_QF_Free()

	If giZCQFMenu And IsMenu(giZCQFMenu)
		FreeMenu(giZCQFMenu)	; cleanup
	EndIf

	giZCQFMenu = 0
	FreeArray(garr_ZCQFTag())	; cleanup
	FreeArray(garr_ZCQFNote())	; cleanup
	FreeArray(garr_ZCQFLine())	; cleanup [ZC-FoldNotes]
EndProcedure
