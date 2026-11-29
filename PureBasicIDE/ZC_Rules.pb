; --------------------------------------------------------------------------------------------
;  [ZC-Licence] Copyright (c) 2026 Zeb (github.com/sZebuddi). Written by Zeb & Claude.
;  Part of an unofficial modified PureBasic IDE. Licensed under the GNU GPL v3 -
;  see LICENSE in the project root. Not made or supported by Fantaisie Software.
;  [ZC-Credit] Extra term (GPL v3 s.7b): keep the Zeb & Claude credit - see ZC-NOTICE.txt.
; --------------------------------------------------------------------------------------------
;  [ZC-Rules] New file - added by Zeb & Claude, 2026-11-15
;  Last updated : 29/11/2026 11:45 UK   (version 28 [ZC-SpeedShort] a [Speed?] note short: the reason first, no long tail - it ran off the screen);  29/11/2026 00:55 UK   (version 28 [ZC-SpeedWorth] a [Speed] note only where it can matter: the loop's likely size decides - a fixed loop up to 1000 gets none, a loop over a string's length / a variable is [Speed?] "unsure" (teal bulb), files / lists / databases / folders / loops inside loops stay [Speed]; one note per name per loop, "(n places)"; marker 10 (taken from the issues: they have 5 - 9 now) is the teal bulb);  28/11/2026 20:50 UK   (version 27 [ZC-FoldNotes] a fold line (Procedure ...) with notes inside its block gets a grey bulb (folded, they are hidden));  28/11/2026 20:30 UK   (version 26 [ZC-BulbMargin] the bulbs in their own margin (2) beside the code - a fold box hid them on Procedure / If lines; margin 1 back to 15 pixels);  28/11/2026 20:05 UK   (version 25 [ZC-BulbSize] the light bulbs bigger, sized to the line: Small / Medium / Large in Preferences > Editor, the margin widened to fit);  28/11/2026 19:52 UK   (version 24 [ZC-Bulb] the margin marks are light bulbs in the level's colour (red / amber / blue) - were short arrows);  28/11/2026 19:38 UK   (version 23 [ZC-NoPeekS] rule 11 leaves PeekS() / PokeS() alone - one call for the whole string, nothing per character to save);  28/11/2026 19:25 UK   (version 22 [ZC-TabsAll] more than 5 lines indented with spaces: one note for the file, on the first of them ("168 lines are indented with spaces") - was a note on every line);  28/11/2026 19:18 UK   (version 21 [ZC-OwnFile] every file is checked in full except the IDE's own source (in a PureBasicIDE folder, or with the Fantaisie Software copyright at the top) - a file indented with spaces was taken for IDE source and only its [ZC-...] lines checked; [ZC-DebugRisk] rule 15 is a [Risk]: PureBasic won't compile a bracket joined to a string);  28/11/2026 18:44 UK   (version 20 [ZC-DebugStr] rule 15: Debug "text" + (a / b) -> consider Str(a / b), a [Style] note the light bulb can fix);  26/11/2026 18:39 UK   (version 19 [ZC-ContNames] lists / arrays / maps named by their kind - gll_ ll_ garr_ arr_ gmp_ mp_ (Zeb's naming), the type letter is for plain variables only; [ZC-BareName] a suggested name drops the old prefix (was gsGlsScan); [ZC-FreshStr] no [Speed] note for s + ... in a loop when s was set afresh with = earlier in that loop);  26/11/2026 15:44 UK   (version 18 [ZC-LintPreview] the Peek / Poke note names the pointer type that matches (PokeB -> *p.Byte\b, was always *p.Word\w));  26/11/2026 14:46 UK   (version 17 [ZC-ConstRes] a constant PureBasic already has: "[Advisory] #X: constant already defined in the residents" (was a [Clash]));  25/11/2026 08:35 UK   (version 16 [ZC-FastCode] sZC_Rules_Code() in one pass with pointers (was a new
;                 string per character); Ctrl+Alt+L timed in the debug log);  25/11/2026 07:46 UK   (version 15 [ZC-LintDim] unused code greyed out: a variable declared but never used
;                 (its name), a procedure never called or used (all of it, to its EndProcedure) - cleared with the notes);
;                 24/11/2026 17:29 UK   (version 14 [ZC-LintColours] each tag its own colour: [Leak] / [Risk] red, [Clash] orange, [Advisory] yellow,
;                 [Style] soft green, [Speed] blue (Clash / Advisory / Style were all amber) - the notes, the underlines; the arrows stay three);  24/11/2026 17:13 UK   (version 13 [ZC-LintFull] the type notes in full: "List Rep.s() is of type String -> consider prefixing ->
;                 List sRep.s()" (was "Rep is .s, so its name should be prefixed with s"); the type named, a List / Map / Array shown as one,
;                 a Global with its g; the procedure notes the same way; the [Style] names underlined too);  24/11/2026 16:56 UK   (version 12 [ZC-LintTags] new level tags: [Leak] / [Risk] red, [Clash] / [Advisory] / [Style] amber, [Speed] blue
;                 (was [Danger] / [Warning]); a clash "uses the same name as PureBasic's ...", a parameter shown in full (List Map.s());
;                 [ZC-LintUnder] the name or parameter a note is about is underlined in the editor, red or amber);  24/11/2026 16:34 UK   (version 11 [ZC-LintClash] a name clash says which PureBasic name and what differs: "the same as PureBasic's built-in Line() (only the $ differs)");  24/11/2026 16:06 UK   (version 10 [ZC-LintWord] the type notes say "should be prefixed with" (was "should start with"); [ZC-LintKey] Tools > Run Linter, Ctrl+Alt+L: ZC_Rules_RunNow());  22/11/2026 21:55 UK   (version 9 [ZC-LintWarn] CallDebugger (rule 9) is a [Warning], amber (was [Danger], red));  22/11/2026 21:45 UK   (version 8 [ZC-LintUnused] rule 14: a procedure never called or used - looked for in this file, the other open
;                 sources, the project's files (no project: the sources in its folder) and the included files (read from the disk, kept
;                 until they change));  22/11/2026 22:10 UK   (version 7 [ZC-LintPtrDef2] rule 13 only for untyped pointers - Protected.i *p.Integer is fine);  22/11/2026 19:50 UK   (version 6 [ZC-StatusColour] its status bar message in the colour of the most serious level found; [ZC-LintAsmData] rule 7: inline asm data (db dd dq rb align file ...) and labels after ProcedureReturn are not flagged - the code before reads them through their labels; a label a jump / Goto names makes what follows reachable);  22/11/2026 19:20 UK   (version 5 [ZC-LintPtrDef] rule 13: Protected.i *p - the keyword's type on a pointer, which PureBasic refuses);  22/11/2026 17:10 UK   (version 4 [ZC-Cleanup] what rule 3 finds unfreed is handed to the Garbage Cleaner - Tools > Garbage Cleaner - which writes the Free...() lines after showing them);  22/11/2026 13:15 UK   (version 3 [ZC-Lint] now a full linter: + EnableExplicit, unused variables, code
;                 that can never run, variable type prefixes, CallDebugger left in, speed hints in loops; three levels, each
;                 with its own colour: [Danger] red, [Style] amber, [Speed] blue; "; lint-ok" on a line or "; lint-off" in the file silences it);  17/11/2026 06:10 UK   (version 2 [ZC-Switches] the on/off switch is in Preferences > Editor; switched off, a save clears the old marks);  15/11/2026 22:20 UK   (version 1)
;
;  The Linter ([ZC-Lint] named so for users; was "Zeb's Rules checker"): each time a source is saved, its code is checked against Zeb's rules. Each
;  line that breaks one gets an orange arrow in the margin and a boxed note under it saying why.  [ZC-Bulb] a light bulb now (version 24)
;  The next save checks again, so a note goes once its line is put right.
;    1. a procedure's name prefix matches its return type (Procedure.s sName(), Procedure.b bName())
;    2. no variable, parameter, procedure or constant has the name of a PureBasic keyword, command,
;       constant, structure or interface (PureBasic names don't care about capitals)
;    3. what is made gets freed: AllocateMemory / AllocateStructure, images, fonts, files, mutexes,
;       semaphores, regular expressions, XML, JSON, NewList, NewMap and Dim - noted when this file
;       never frees it (freed in another file? the note can be ignored)
;    4. indenting is done with tabs, not spaces  [ZC-TabsAll] more than #ZC_Rules_SpaceMany lines: one note for the
;       whole file, on the first of them (the light bulb: "Indent the whole file with tabs")
;  [ZC-Lint] version 3: each note has a level, shown by the colour of its margin arrow and its note:
;  [ZC-LintTags] version 12: the tags say what kind of problem it is (was [Danger] for 2, 3, 5, 7, 13 and [Warning] for 9):
;    [Leak]		red		- made and never freed: 3 (the Garbage Cleaner, Tools > Garbage Cleaner, can write the Free...() lines)
;    [Risk]		red		- code that won't do what you think: 7, 13, 15  [ZC-DebugRisk] (15 was [Style])
;    [Clash]		orange	- a name PureBasic already uses: 2 (legal - it compiles - but easy to mix up)  [ZC-LintColours] (was amber)
;    [Advisory]	yellow	- worth a look, not a bug: 5, 9  [ZC-LintColours] (was amber)
;    [Style]		green	- house rules: 1, 4, 6, 8, 14  [ZC-LintColours] (was amber; the margin arrow of all three stays amber)
;    [Speed]		blue	- 10 - 12
;    [Speed?]	teal	- 10 - 12 when the loop's size can't be told (it may not be worth changing)  [ZC-SpeedWorth]
;  [ZC-LintUnder] the name, parameter or code a [Leak] / [Risk] / [Clash] / [Advisory] note is about is underlined
;  in the editor (a thick line, red or amber), so the eye goes straight to it
;  (red here is only the arrow and the note - the IDE's own red error line is a whole-line background)
;  [ZC-Lint] added (version 3):
;    5. a .pb file without EnableExplicit (a mistyped variable name silently makes a new variable)
;    6. a Protected / Static / Define variable that is never used again
;    7. code that can never run (right after ProcedureReturn, End, Goto, Break or Continue)
;       [ZC-LintAsmData] not inline asm data after it (!name: dd ..., db, dq, rb, align, file) or a bare !label: - and
;       after a label that a jump / Goto names, the code runs
;    8. a variable's name prefix matches its type (iCount.i, sName.s; globals start with g: giCount)
;    9. CallDebugger left in the code
;  inside a For / ForEach / While / Repeat loop:
;   10. DialogGadget() - looks the gadget up by name on every pass: look it up once before the loop
;   11. Peek... / Poke... - a function call on every pass: a typed pointer (*p.Word\w) is one instruction
;       [ZC-NoPeekS] not PeekS() / PokeS(): one call for the whole string (-1 = up to the null), nothing to save
;   12. building a string with + - every + copies the whole string again
;  [ZC-LintPtrDef] added (version 5):
;   13. "Protected.i *p, x" - the keyword's type goes to every name on the line, pointers too, and PureBasic stops
;       ("Native types can't be used with pointers"); the Code Styler fixes it (Protected *p, x.i)
;  [ZC-LintUnused] added (version 8):
;   14. a procedure that is never called or used (its address @Name() counts, so do threads / callbacks /
;       BindEvent()): not in this file, the other open sources, the project's files or the files this one includes.
;       Not noted: ProcedureDLL / ProcedureCDLL (exports), Runtime procedures, names declared in a DeclareModule.
;       With no project open, the .pb / .pbi / .pbf files in this file's folder are looked in too; a caller anywhere
;       else is only seen when its file is open - else "; lint-ok".
;  [ZC-DebugStr] added (version 20):
;   15. Debug "text" + (a / b) - maths in brackets joined to the text: Zeb's rule is Str(a / b) (not when the bracket
;       holds a string, a $ name, an s / gs name, a constant or an address)  [ZC-DebugRisk] a [Risk]: PureBasic refuses it
;       ("Parenthesis '(' are not allowed in string operations")
;  Silencing: "; lint-ok" in a line's comment skips that line's notes; "; lint-off" anywhere in a file skips the file.
;  Your own files (indented mostly with tabs) are checked line by line. In the IDE's original files
;  (indented with spaces) only the lines carrying a [ZC-...] mark are checked, so its stock code
;  isn't flagged.  [ZC-OwnFile] changed 28/11/2026: only a file in a PureBasicIDE folder or with the Fantaisie Software
;  copyright in its first lines can be "the IDE's" (and then only when it is indented mostly with spaces); every other
;  file - downloaded examples, forum code indented with spaces - is checked in full.
;  Called by SaveSourceFile() (SourceManagement.pb); declared in PureBasic.pb.
;  Built in unless the compile line has ZC_Rules=0 (ZC_Features.pb). Its version: ZC_Version.pbi.
; --------------------------------------------------------------------------------------------

#ZC_Rules_Marker		= 12		; margin marker 12 is free (issues use 5-10, inline ASM 11, the debugger 15+) [ZC-Lint] now the red arrow ([ZC-LintTags] [Leak] / [Risk], was [Danger])
#ZC_Rules_MarkerStyle	= 13		; [ZC-Lint] the [Style] arrow (13 and 14 are free too)
#ZC_Rules_MarkerSpeed	= 14		; [ZC-Lint] the [Speed] arrow
#ZC_Rules_Style			= 250		; the style of the notes under the lines (the IDE's own styles stay far below) [ZC-Lint] now the red notes ([ZC-LintTags] [Leak] / [Risk])
#ZC_Rules_StyleStyle	= 251		; [ZC-Lint] [Style] notes
#ZC_Rules_StyleSpeed	= 252		; [ZC-Lint] [Speed] notes
#ZC_Rules_Red			= $4646FF	; [ZC-Lint] BGR: [Leak] / [Risk] ([ZC-LintTags] was [Danger])
#ZC_Rules_Amber			= $00B0FF	; [ZC-Lint] BGR: [Style] (the old orange was $0090FF)
#ZC_Rules_Blue			= $FFA050	; [ZC-Lint] BGR: [Speed]
#ZC_Rules_MarkerMaybe	= 10		; [ZC-SpeedWorth] added 29/11/2026 - the teal bulb: [Speed?] (the issues now use 5 - 9, Common.pb)
#ZC_Rules_Teal			= $B0BE38	; [ZC-SpeedWorth] BGR: [Speed?] teal
#ZC_Rules_StyleMaybe	= 246		; [ZC-SpeedWorth] [Speed?] notes (247 - 248 change bars, 249 the lens, 250 - 254 the Linter)
#ZC_Rules_LoopSmall		= 1000		; [ZC-SpeedWorth] a For loop to a fixed number up to this: no [Speed] note (nothing to gain)
#ZC_Rules_MarkerInside	= 24		; [ZC-FoldNotes] added 28/11/2026 - a grey bulb: notes inside this fold's block (24 is free: 25 - 31 are the fold marks)
#ZC_Rules_Inside		= $C8C8C8	; [ZC-FoldNotes] its colour (grey)
#ZC_Rules_MaskNotes		= (1 << #ZC_Rules_Marker) | (1 << #ZC_Rules_MarkerStyle) | (1 << #ZC_Rules_MarkerSpeed) | (1 << #ZC_Rules_MarkerMaybe)	; [ZC-SpeedWorth] the bulbs of a line's own notes (the QuickFix, the list, the margin)
#ZC_Rules_MaxNotes		= 300		; most lines noted in one file
#ZC_Rules_MarkArrow		= 4			; Scintilla's SC_MARK_SHORTARROW
#ZC_Rules_SpaceMany		= 5			; [ZC-TabsAll] added 28/11/2026 - more space-indented lines than this: one note for the file
#ZC_Rules_Orange		= $0090FF	; BGR [ZC-Lint] no longer used (the three level colours below)
#ZC_Rules_TagOrange		= $288CFF	; [ZC-LintColours] BGR: [Clash] orange
#ZC_Rules_TagYellow		= $3CD2F0	; [ZC-LintColours] BGR: [Advisory] yellow
#ZC_Rules_TagGreen		= $78C86E	; [ZC-LintColours] BGR: [Style] soft green
#ZC_Rules_StyleAdvisory	= 253		; [ZC-LintColours] [Advisory] notes (251 is now [Clash], 250 [Leak] / [Risk], 252 [Speed])
#ZC_Rules_StyleGreen	= 254		; [ZC-LintColours] [Style] notes
#ZC_Rules_IndRed		= 10			; [ZC-LintUnder] the editor's red underline (indicators 0 - 7 are the IDE's, 36 + the change history)
#ZC_Rules_IndAmber		= 11			; [ZC-LintUnder] the amber underline [ZC-LintColours] now orange: [Clash]
#ZC_Rules_IndYellow		= 12			; [ZC-LintColours] [Advisory]
#ZC_Rules_IndGreen		= 13			; [ZC-LintColours] [Style]
#ZC_Rules_IndThick		= 14			; [ZC-LintUnder] Scintilla's INDIC_COMPOSITIONTHICK: a thick line under the text
#ZC_Rules_IndDim		= 16			; [ZC-LintDim] added 25/11/2026 - unused code greyed out (15 is the snippets' boxes)
#ZC_Rules_IndTextFore	= 17			; [ZC-LintDim] Scintilla's INDIC_TEXTFORE: the text drawn in the indicator's colour
#ZC_Rules_DimGrey		= $787878		; [ZC-LintDim] the grey it is drawn in

; [ZC-LintTags] a [Leak] note says the Garbage Cleaner can free it, when it is built in
CompilerIf Defined(ZC_Cleanup, #PB_Constant)

	CompilerIf #ZC_Cleanup
		#ZC_Rules_CleanTip$ = " - Tools > Garbage Cleaner (Ctrl+Alt+G) can free it"
	CompilerElse
		#ZC_Rules_CleanTip$ = ""
	CompilerEndIf

CompilerElse
	#ZC_Rules_CleanTip$ = ""
CompilerEndIf

; Scintilla's annotation messages (in case the resident doesn't have them)
CompilerIf Defined(SCI_ANNOTATIONSETTEXT, #PB_Constant) = #False
	#SCI_ANNOTATIONSETTEXT		= 2540
CompilerEndIf
CompilerIf Defined(SCI_ANNOTATIONSETSTYLE, #PB_Constant) = #False
	#SCI_ANNOTATIONSETSTYLE		= 2542
CompilerEndIf
CompilerIf Defined(SCI_ANNOTATIONSETSTYLES, #PB_Constant) = #False	; [ZC-Lint] a style for each character of a note
	#SCI_ANNOTATIONSETSTYLES	= 2544
CompilerEndIf
CompilerIf Defined(SCI_ANNOTATIONCLEARALL, #PB_Constant) = #False
	#SCI_ANNOTATIONCLEARALL		= 2547
CompilerEndIf
CompilerIf Defined(SCI_ANNOTATIONSETVISIBLE, #PB_Constant) = #False
	#SCI_ANNOTATIONSETVISIBLE	= 2548
CompilerEndIf

#ZC_Rules_Boxed = 2		; ANNOTATION_BOXED

; [ZC-Switches] Global iZCRules (1 = check on save) moved to Common.pb: Preferences.pb reads it before this file

Structure ZC_RulesVar	; [ZC-Lint] one declared variable
	sName.s		; as written ("*pData", "sNames")
	sType.s		; its type letter(s), "" = none given
	iLine.i		; 0 based
	sScope.s	; where its uses are counted: "p3:" (procedure 3) or "f:" (the whole file)
	sKeyword.s	; protected / static / define / global ...
	sKind.s		; [ZC-LintFull] "List", "Map", "Array" (made with NewList / NewMap / Dim), "" = a plain variable
EndStructure

Structure ZC_RulesMade
	iLine.i		; 0 based
	sFree.s		; what frees it: "FreeImage"
	sWhat.s		; what to find inside the brackets: "iImg", "#Img", "sNames()"
	sMade.s		; what made it, for the note
	iProc.i		; [ZC-Cleanup] the procedure it was made in (1 = the first in the file), 0 = outside any
EndStructure

; [ZC-Cleanup] what is made and never freed, handed to the Garbage Cleaner (ZC_Cleanup.pb), which writes the Free...() lines
Global NewList gstZCCleanMade.ZC_RulesMade()

Structure ZC_RulesSpeed	; [ZC-SpeedWorth] added 29/11/2026 - one [Speed] note waiting for its loop to end (the loop's size decides its level)
	iLine.i		; where it is shown (the first place)
	sKey.s		; the rule and the name: "add|stext" - the same key in the same loops = one note, "(n places)"
	sChain.s	; the loops it is in, outermost first: ",3,7"
	sHead.s		; the text before the places: "sText is built up with + in a loop"
	sTail.s		; and after: " - each + copies ..."
	iPlaces.i
EndStructure

Structure ZC_RulesUnder	; [ZC-LintUnder] one thing to underline in the editor
	iLine.i		; 0 based
	sWhat.s		; the text, as the note names it ("Msg", "List Map.s()", "#WHITE")
	iInd.i		; [ZC-LintColours] its underline: #ZC_Rules_IndRed / IndAmber (orange) / IndYellow / IndGreen (was bRed.b)
EndStructure
Global gbZCCleanGather.b		; [ZC-Cleanup] #True while the Garbage Cleaner runs the check: no "Saved - Linter" in the status bar

; a line without its comment, and with the inside of its strings taken out ("abc" -> "")
; [ZC-FastCode] changed 25/11/2026 - one pass with pointers: the characters kept are written back into a copy of the
; line, then it is cut there (was Mid() for each character and sOut + it - a new string for every character, on every
; line of the file, several times each Linter run)
Procedure.s sZC_Rules_Code(sLine.s)
	Protected sOut.s = sLine, *pRead.Character, *pWrite.Character, iChar.i, iQuote.i, bEscaped.b

	If sOut = ""
		ProcedureReturn ""
	EndIf

	*pRead	= @sOut
	*pWrite	= @sOut

	While *pRead\c
		iChar = *pRead\c

		If iQuote

			If bEscaped
				bEscaped = #False
			ElseIf iQuote = 2 And iChar = '\'
				bEscaped = #True									; ~"...\"..." escape strings
			ElseIf (iQuote = 3 And iChar = 39) Or (iQuote <> 3 And iChar = 34)
				*pWrite\c	= iChar									; the closing quote kept
				*pWrite		+ SizeOf(Character)
				iQuote		= 0
			EndIf

		ElseIf iChar = ';'
			Break
		ElseIf iChar = 34										; "

			If *pWrite > @sOut And PeekC(*pWrite - SizeOf(Character)) = '~'
				iQuote = 2
			Else
				iQuote = 1
			EndIf

			*pWrite\c	= iChar
			*pWrite		+ SizeOf(Character)
		ElseIf iChar = 39										; '
			*pWrite\c	= iChar
			*pWrite		+ SizeOf(Character)
			iQuote		= 3
		Else
			*pWrite\c	= iChar
			*pWrite		+ SizeOf(Character)
		EndIf

		*pRead + SizeOf(Character)
	Wend

	*pWrite\c = 0		; cut there
	ProcedureReturn PeekS(@sOut)
EndProcedure

; one note onto a line (several on one line go one under the other)
Procedure ZC_Rules_Note(Map sNote.s(), iLine.i, sText.s)
	Protected sKey.s = Str(iLine)

	If FindMapElement(sNote(), sKey)

		If FindString(sNote() + #LF$, sText + #LF$) = 0		; the same note once
			sNote() + #LF$ + sText
		EndIf

	Else
		sNote(sKey) = sText
	EndIf

EndProcedure

; [ZC-SpeedWorth] added 29/11/2026 - how big a loop is likely to be, from the line that opens it (sFirst: for / foreach /
; while / repeat). 0 = small (a For to a fixed number up to #ZC_Rules_LoopSmall: nothing to gain), 1 = can't tell (a string's
; length, a variable, a While / Repeat that reads nothing), 2 = big (a list, a file, a database, a folder). + 10 = a While /
; Repeat that a line inside it can still prove big (it reads a file ...). gsZCRulesLoopWhat: what decides its size
Global gsZCRulesLoopWhat.s
Global giZCRulesReBig.i		; the calls that walk through something big: Eof(), ReadString(), NextElement() ...

Procedure.i iZC_Rules_LoopClass(sStatement.s, sFirst.s)
	Protected sLow.s = LCase(sStatement), iAt.i, sTo.s, sToLow.s, iClass.i

	gsZCRulesLoopWhat = "the loop"

	Select sFirst
		Case "foreach"
			gsZCRulesLoopWhat = "the list"
			iClass = 2

		Case "for"
			iAt = FindString(sLow, " to ")

			If iAt = 0
				ProcedureReturn 1
			EndIf

			sTo = Trim(Mid(sStatement, iAt + 4))
			iAt = FindString(LCase(sTo), " step ")

			If iAt
				sTo = Trim(Left(sTo, iAt - 1))
			EndIf

			sToLow				= LCase(sTo)
			gsZCRulesLoopWhat	= sTo

			If sTo <> "" And (Str(Val(sTo)) = sTo Or (Left(sTo, 1) = "$" And Val(sTo) > 0))	; a fixed number (or $hex)

				If Val(sTo) <= #ZC_Rules_LoopSmall
					iClass = 0
				Else
					iClass = 2
				EndIf

			ElseIf FindString(sToLow, "listsize(") Or FindString(sToLow, "mapsize(") Or FindString(sToLow, "arraysize(") Or FindString(sToLow, "lof(") Or FindString(sToLow, "filesize(") Or FindString(sToLow, "countstring(")
				iClass = 2
			Else
				iClass = 1		; Len(sName), iCount, #MAX ... - can't tell
			EndIf

		Case "while"

			If giZCRulesReBig And MatchRegularExpression(giZCRulesReBig, sStatement)
				iClass = 2
			Else
				gsZCRulesLoopWhat	= "the loop (" + Trim(Mid(sStatement, FindString(sLow, "while") + 5)) + ")"
				iClass				= 11
			EndIf

		Default		; repeat
			iClass = 11
	EndSelect

	ProcedureReturn iClass
EndProcedure

; [ZC-SpeedWorth] added 29/11/2026 - a [Speed] note kept until its loops end; the same rule and name in the same loops
; again only counts a place
Procedure ZC_Rules_SpeedNote(List stSpeed.ZC_RulesSpeed(), iLine.i, sKey.s, sChain.s, sHead.s, sTail.s)

	ForEach stSpeed()

		If stSpeed()\sKey = sKey And stSpeed()\sChain = sChain

			If stSpeed()\iLine <> iLine
				stSpeed()\iPlaces + 1
			EndIf

			ProcedureReturn
		EndIf

	Next

	AddElement(stSpeed())
	stSpeed()\iLine		= iLine
	stSpeed()\sKey		= sKey
	stSpeed()\sChain	= sChain
	stSpeed()\sHead		= sHead
	stSpeed()\sTail		= sTail
	stSpeed()\iPlaces	= 1
EndProcedure

; [ZC-SpeedWorth] added 29/11/2026 - the loops are done: each kept note gets its level from the loops it is in (the
; biggest; two that can't be told inside each other count as big) - small: no note, can't tell: [Speed?], big: [Speed]
Procedure ZC_Rules_SpeedFlush(Map sNote.s(), List stSpeed.ZC_RulesSpeed(), Map iLoopClass.i(), Map sLoopWhat.s())
	Protected iIndex.i, sId.s, iClass.i, iEach.i, iBusy.i, sWhat.s, sPlaces.s

	ForEach stSpeed()
		iClass	= 0
		iBusy	= 0
		sWhat	= ""

		For iIndex = 2 To CountString(stSpeed()\sChain, ",") + 1
			sId = StringField(stSpeed()\sChain, iIndex, ",")

			If sId <> "" And FindMapElement(iLoopClass(), sId)
				iEach = iLoopClass() % 10

				If iEach > iClass
					iClass = iEach
				EndIf

				If iEach >= 1
					iBusy + 1
				EndIf

				If iEach = 1 And FindMapElement(sLoopWhat(), sId)
					sWhat = sLoopWhat()			; the innermost loop that can't be told
				EndIf

			EndIf

		Next

		If iBusy >= 2
			iClass = 2		; a loop inside a loop
		EndIf

		sPlaces = ""

		If stSpeed()\iPlaces > 1
			sPlaces = " (" + Str(stSpeed()\iPlaces) + " places)"
		EndIf

		Select iClass
			Case 1	: ZC_Rules_Note(sNote(), stSpeed()\iLine, "[Speed?] " + stSpeed()\sHead + sPlaces + " - only worth changing if " + sWhat + " can get big")	; [ZC-SpeedShort] the reason first, the long tail left to the light bulb (was + sTail + " - unsure: worth it only if ...")
			Case 2	: ZC_Rules_Note(sNote(), stSpeed()\iLine, "[Speed] " + stSpeed()\sHead + sPlaces + stSpeed()\sTail)
		EndSelect

	Next

	ClearList(stSpeed())
EndProcedure

; [ZC-LintUnder] added 24/11/2026 - something on a line to underline when its note is shown
Procedure ZC_Rules_Under(List stUnder.ZC_RulesUnder(), iLine.i, sWhat.s, iInd.i)	; [ZC-LintColours] iInd (was bRed)

	If Trim(sWhat) <> ""
		AddElement(stUnder())
		stUnder()\iLine	= iLine
		stUnder()\sWhat	= sWhat
		stUnder()\iInd		= iInd
	EndIf

EndProcedure

; [ZC-LintUnder] added 24/11/2026 - a parameter in full, as written in the list: "List Map.s()" for the name "Map"
; (sParams = what is between the procedure's brackets); not found: the name itself
Procedure.s sZC_Rules_ParamFull(sParams.s, sName.s)
	Protected iLen.i = Len(sParams), iPos.i, iDepth.i, sChar.s, sItem.s, sBare.s, iEnd.i

	For iPos = 1 To iLen + 1
		sChar = Mid(sParams, iPos, 1)

		If iPos > iLen Or (sChar = "," And iDepth = 0)
			sItem = Trim(Trim(sItem), #TAB$)

			If FindString(sItem, "=")	; a default value is not part of it
				sItem = Trim(Trim(Left(sItem, FindString(sItem, "=") - 1)), #TAB$)
			EndIf

			sBare = sItem

			Select LCase(StringField(ReplaceString(sBare, #TAB$, " "), 1, " "))
				Case "list", "map", "array"	: sBare = Trim(Mid(sBare, FindString(ReplaceString(sBare, #TAB$, " "), " ") + 1))
			EndSelect

			iEnd = 1

			While iEnd <= Len(sBare) And FindString("*_$abcdefghijklmnopqrstuvwxyz0123456789", LCase(Mid(sBare, iEnd, 1)))
				iEnd + 1
			Wend

			If LCase(Left(sBare, iEnd - 1)) = LCase(sName)
				ProcedureReturn sItem
			EndIf

			sItem = ""
		Else

			Select sChar
				Case "("	: iDepth + 1
				Case ")"	: iDepth - 1
			EndSelect

			sItem + sChar
		EndIf

	Next

	ProcedureReturn sName
EndProcedure

; [ZC-LintUnder] added 24/11/2026 - where sWhat stands on the line as a whole word (1 based, 0 = not there);
; capitals don't count, a tab counts as a space
Procedure.i iZC_Rules_FindWord(sLine.s, sWhat.s)
	Protected sLow.s, sFind.s, iPos.i, sBefore.s, sAfter.s, bOk.b
	Protected sWord.s = "_abcdefghijklmnopqrstuvwxyz0123456789"

	sLow	= LCase(ReplaceString(sLine, #TAB$, " "))
	sFind	= LCase(ReplaceString(sWhat, #TAB$, " "))

	If sFind = ""
		ProcedureReturn 0
	EndIf

	iPos = FindString(sLow, sFind)

	While iPos
		bOk		= #True
		sBefore	= Mid(sLow, iPos - 1, 1)
		sAfter	= Mid(sLow, iPos + Len(sFind), 1)

		If iPos > 1 And FindString(sWord, Left(sFind, 1)) And sBefore <> "" And FindString(sWord + "#*", sBefore)
			bOk = #False
		EndIf

		If FindString(sWord, Right(sFind, 1)) And sAfter <> "" And FindString(sWord, sAfter)
			bOk = #False
		EndIf

		If bOk
			ProcedureReturn iPos
		EndIf

		iPos = FindString(sLow, sFind, iPos + 1)
	Wend

	ProcedureReturn 0
EndProcedure

; [ZC-LintUnder] added 24/11/2026 - underlines one thing on its line in the editor (red or amber)
Procedure ZC_Rules_DrawUnder(iLine.i, sWhat.s, iInd.i)	; [ZC-LintColours] iInd (was bRed)
	Protected sLine.s = GetLine(iLine), iPos.i, iStart.i, iBytes.i

	; [ZC-LintDim] Chr(1) + a line number: every line from iLine to that one (a whole procedure never used)
	If Left(sWhat, 1) = Chr(1)
		iStart = SendEditorMessage(#SCI_POSITIONFROMLINE, iLine)
		SendEditorMessage(#SCI_SETINDICATORCURRENT, iInd)
		SendEditorMessage(#SCI_INDICATORFILLRANGE, iStart, SendEditorMessage(#SCI_GETLINEENDPOSITION, Val(Mid(sWhat, 2))) - iStart)
		ProcedureReturn
	EndIf

	iPos = iZC_Rules_FindWord(sLine, sWhat)

	If iPos = 0 And FindString(sWhat, "(")	; "sNames()" made as "NewList sNames.s()": look for the name alone
		sWhat	= Left(sWhat, FindString(sWhat, "(") - 1)
		iPos	= iZC_Rules_FindWord(sLine, sWhat)
	EndIf

	If iPos
		iStart	= SendEditorMessage(#SCI_POSITIONFROMLINE, iLine) + StringByteLength(Left(sLine, iPos - 1), #PB_UTF8)	; Scintilla counts UTF-8 bytes
		iBytes	= StringByteLength(Mid(sLine, iPos, Len(sWhat)), #PB_UTF8)

		SendEditorMessage(#SCI_SETINDICATORCURRENT, iInd)	; [ZC-LintColours] (was red or amber)

		SendEditorMessage(#SCI_INDICATORFILLRANGE, iStart, iBytes)
	EndIf

EndProcedure

; "" = fine, else what the name clashes with
; [ZC-LintClash] changed 24/11/2026 - says WHICH of PureBasic's names, in its own spelling, and what differs:
; "the same as PureBasic's built-in Line() (only the $ differs)" (was "a PureBasic command"); the notes read "... is " + this
; [ZC-LintTags] 24/11/2026 - now just "PureBasic's built-in Line() (only the $ differs)": the notes read "... uses the same name as " + this
Procedure.s sZC_Rules_Clash(sName.s, bConstant.b)
	Protected sKind.s, sBare.s, sDiffers.s

	sBare = RemoveString(RemoveString(sName, "*"), "$")

	If sBare = ""
		ProcedureReturn ""
	EndIf

	; [ZC-LintClash] what makes it differ from PureBasic's name, if anything
	If FindString(sName, "$") And FindString(sName, "*")
		sDiffers = " (only the * and $ differ)"
	ElseIf FindString(sName, "$")
		sDiffers = " (only the $ differs)"
	ElseIf FindString(sName, "*")
		sDiffers = " (only the * differs)"
	EndIf

	If bConstant = #False And IsBasicKeyword(sBare)
		ProcedureReturn "PureBasic's keyword " + sBare + sDiffers	; [ZC-LintTags] (the note says "uses the same name as" - was "the same as " here)
	EndIf

	CompilerIf Defined(ZC_PBNames_Included, #PB_Constant)
		ZC_PBN_Load()

		If bConstant
			sKind = sZC_PBN_Owned("#" + sBare)
		Else
			sKind = sZC_PBN_Owned(sBare)
		EndIf

	CompilerElse
		; without the Code Styler's name list: the commands the IDE knows
		If bConstant = #False And IsBasicFunction(UCase(sBare)) <> -1
			sKind = "PureBasic's built-in " + sBare + "()"
		EndIf
	CompilerEndIf

	If sKind <> ""
		sKind + sDiffers	; [ZC-LintTags] (was "the same as " + sKind + sDiffers)
	EndIf

	ProcedureReturn sKind
EndProcedure

; [ZC-LintFull] added 24/11/2026 - a type letter's full name: "s" -> "String" ("" when it isn't one)
Procedure.s sZC_Rules_TypeName(sType.s)

	Select LCase(sType)
		Case "b"	: ProcedureReturn "Byte"
		Case "a"	: ProcedureReturn "Ascii"
		Case "c"	: ProcedureReturn "Character"
		Case "w"	: ProcedureReturn "Word"
		Case "u"	: ProcedureReturn "Unicode"
		Case "l"	: ProcedureReturn "Long"
		Case "i"	: ProcedureReturn "Integer"
		Case "q"	: ProcedureReturn "Quad"
		Case "f"	: ProcedureReturn "Float"
		Case "d"	: ProcedureReturn "Double"
		Case "s"	: ProcedureReturn "String"
	EndSelect

	ProcedureReturn ""
EndProcedure

; [ZC-LintFull] added 24/11/2026 - a declared name as it would be written: "List Rep.s()", "Array Grid.i()", "UVal.s",
; "Global Count.i" (sType "" = no type shown: "Lab$", "List Lab$()")
Procedure.s sZC_Rules_VarShow(sName.s, sType.s, sKind.s, sKeyword.s)
	Protected sOut.s = sName

	If sType <> ""
		sOut + "." + sType
	EndIf

	If sKind <> ""
		sOut = sKind + " " + sOut + "()"
	EndIf

	If LCase(sKeyword) = "global"
		sOut = "Global " + sOut
	EndIf

	ProcedureReturn sOut
EndProcedure

; the [!] text when a procedure's name prefix doesn't match its return type ("" = fine)
; [ZC-LintFull] changed 24/11/2026 - written out in full: "Procedure.s Name() returns type String -> consider prefixing -> sName()"
; (was "it returns .s, so its name should be prefixed with s (e.g. sName)")
Procedure.s sZC_Rules_Prefix(sName.s, sType.s)
	Protected sFirst.s = Left(sName, 1), sSecond.s = Mid(sName, 2, 1), bPrefix.b

	sType	= LCase(sType)
	bPrefix	= Bool(FindString("bilwqfdacus", sFirst) And ((sSecond >= "A" And sSecond <= "Z") Or sSecond = "_"))

	If bPrefix

		If sType = "" And sFirst <> "i"		; [ZC-LintFull] the three notes written out in full
			ProcedureReturn "Procedure " + sName + "() has no return type, so it returns type Integer -> its name says " + sZC_Rules_TypeName(sFirst) + " -> consider Procedure." + sFirst + " " + sName + "()"
		ElseIf Len(sType) = 1 And sType <> sFirst And sZC_Rules_TypeName(sType) <> ""
			ProcedureReturn "Procedure." + sType + " " + sName + "() returns type " + sZC_Rules_TypeName(sType) + " but its name is prefixed with " + sFirst + " -> consider prefixing -> " + sType + Mid(sName, 2) + "()"
		EndIf

	ElseIf Len(sType) = 1 And sZC_Rules_TypeName(sType) <> ""
		ProcedureReturn "Procedure." + sType + " " + sName + "() returns type " + sZC_Rules_TypeName(sType) + " -> consider prefixing -> " + sType + UCase(Left(sName, 1)) + Mid(sName, 2) + "()"	; [ZC-LintFull] (was "it returns .s, so its name should be prefixed with s (e.g. sName)")
	EndIf

	ProcedureReturn ""
EndProcedure

; the names in "a.i, b.s = 1, NewList c.s(), Dim d(5)" (commas inside brackets don't split)
Procedure ZC_Rules_SplitNames(sText.s, List sOut.s())
	Protected iLen.i = Len(sText), iPos.i, iDepth.i, sChar.s, sItem.s, sWord.s, iEnd.i

	For iPos = 1 To iLen + 1
		sChar = Mid(sText, iPos, 1)

		If iPos > iLen Or (sChar = "," And iDepth = 0)
			sItem = Trim(ReplaceString(sItem, #TAB$, " "))

			If LCase(Left(sItem, 8)) = "newlist "
				sItem = Trim(Mid(sItem, 9))
			ElseIf LCase(Left(sItem, 7)) = "newmap "
				sItem = Trim(Mid(sItem, 8))
			ElseIf LCase(Left(sItem, 4)) = "dim "
				sItem = Trim(Mid(sItem, 5))
			EndIf

			iEnd = 1

			While iEnd <= Len(sItem) And FindString("*_$abcdefghijklmnopqrstuvwxyz0123456789", LCase(Mid(sItem, iEnd, 1)))
				iEnd + 1
			Wend

			sWord = Left(sItem, iEnd - 1)

			If sWord <> "" And sWord <> "*"
				AddElement(sOut())
				sOut() = sWord
			EndIf

			sItem = ""
		Else

			If sChar = "(" Or sChar = "["
				iDepth + 1
			ElseIf (sChar = ")" Or sChar = "]") And iDepth > 0
				iDepth - 1
			EndIf

			sItem + sChar
		EndIf

	Next

EndProcedure

; [ZC-Lint] the names and types in "a.i, b.s = 1, NewList c.s(), Dim d.l(5)" (commas inside brackets don't split)
Procedure ZC_Rules_SplitDecl(sText.s, List stOut.ZC_RulesVar())
	Protected iLen.i = Len(sText), iPos.i, iDepth.i, sChar.s, sItem.s, iEnd.i, iType.i
	Protected sKind.s	; [ZC-LintFull] List / Map / Array

	For iPos = 1 To iLen + 1
		sChar = Mid(sText, iPos, 1)

		If iPos > iLen Or (sChar = "," And iDepth = 0)
			sItem = Trim(ReplaceString(sItem, #TAB$, " "))
			sKind = ""	; [ZC-LintFull]

			If LCase(Left(sItem, 8)) = "newlist "
				sItem = Trim(Mid(sItem, 9))
				sKind = "List"
			ElseIf LCase(Left(sItem, 7)) = "newmap "
				sItem = Trim(Mid(sItem, 8))
				sKind = "Map"
			ElseIf LCase(Left(sItem, 4)) = "dim "
				sItem = Trim(Mid(sItem, 5))
				sKind = "Array"
			EndIf

			iEnd = 1

			While iEnd <= Len(sItem) And FindString("*_$abcdefghijklmnopqrstuvwxyz0123456789", LCase(Mid(sItem, iEnd, 1)))
				iEnd + 1
			Wend

			If iEnd > 1 And Left(sItem, iEnd - 1) <> "*"
				AddElement(stOut())
				stOut()\sName = Left(sItem, iEnd - 1)
				stOut()\sKind = sKind	; [ZC-LintFull]

				If Mid(sItem, iEnd, 1) = "."	; its type: .i / .s / .Point
					iType = iEnd + 1

					While iType <= Len(sItem) And FindString("_abcdefghijklmnopqrstuvwxyz0123456789", LCase(Mid(sItem, iType, 1)))
						iType + 1
					Wend

					stOut()\sType = LCase(Mid(sItem, iEnd + 1, iType - iEnd - 1))
				EndIf

			EndIf

			sItem = ""
		Else

			If sChar = "(" Or sChar = "["
				iDepth + 1
			ElseIf (sChar = ")" Or sChar = "]") And iDepth > 0
				iDepth - 1
			EndIf

			sItem + sChar
		EndIf

	Next

EndProcedure

; [ZC-BareName] added 26/11/2026 - a name without its prefix, for a suggested new name: "glsScan" -> "Scan", "ll_Files" -> "Files",
; "iIndex" -> "Index", "count" -> "Count" (a run of up to 4 small letters before a capital or _ is the prefix)
Procedure.s sZC_Rules_BareName(sName.s)
	Protected iPos.i = 1, sChar.s, sBare.s

	While iPos <= Len(sName)
		sChar = Mid(sName, iPos, 1)

		If sChar < "a" Or sChar > "z"
			Break
		EndIf

		iPos + 1
	Wend

	sBare = sName
	sChar = Mid(sName, iPos, 1)

	If iPos > 1 And iPos <= 5 And ((sChar >= "A" And sChar <= "Z") Or sChar = "_")
		sBare = LTrim(Mid(sName, iPos), "_")

		If sBare = ""
			sBare = sName
		EndIf

	EndIf

	ProcedureReturn UCase(Left(sBare, 1)) + Mid(sBare, 2)
EndProcedure

; [ZC-FreshStr] added 26/11/2026 - the name a statement sets afresh with = (small letters), "" if it doesn't
; ("If a = b", "s(1) = ...", "a\b = ..." aren't plain names; "s = s + ..." adds to itself, so it isn't afresh)
Procedure.s sZC_Rules_FreshName(sStatement.s)
	Protected sText.s = Trim(ReplaceString(sStatement, #TAB$, " ")), iEq.i, iPos.i, sName.s, sRight.s

	iEq = FindString(sText, "=")

	If iEq < 2
		ProcedureReturn ""
	EndIf

	sName = LCase(Trim(Left(sText, iEq - 1)))

	For iPos = 1 To Len(sName)

		If FindString("_$abcdefghijklmnopqrstuvwxyz0123456789", Mid(sName, iPos, 1)) = 0
			ProcedureReturn ""
		EndIf

	Next

	sRight = LCase(Trim(Mid(sText, iEq + 1)))

	If Left(sRight, Len(sName)) = sName And Left(Trim(Mid(sRight, Len(sName) + 1)), 1) = "+"
		ProcedureReturn ""
	EndIf

	ProcedureReturn sName
EndProcedure

; [ZC-DebugStr] added 28/11/2026 - rule 15: Debug "text" + (maths) - the first bracket joined with + to a line that has a
; string, holding + - * / % and no string of its own (no quote, no $, no s / gs name): "(a / b)" back, "" = none.
; sCode is the line with its strings emptied and its comment cut (sZC_Rules_Code()), so a place in it is a place in the line
Procedure.s sZC_Rules_DebugMaths(sCode.s)
	Protected iPos.i, iOpen.i, iDepth.i, iEnd.i, sInside.s, sBefore.s, sWord.s, iWord.i, sChar.s

	If FindString(sCode, #DQUOTE$) = 0
		ProcedureReturn ""		; no text on the line: nothing is joined to a string
	EndIf

	iPos = 1

	Repeat
		iOpen = FindString(sCode, "(", iPos)

		If iOpen = 0
			Break
		EndIf

		iPos	= iOpen + 1
		sBefore	= RTrim(RTrim(Left(sCode, iOpen - 1)), #TAB$)

		If Right(sBefore, 1) <> "+"
			Continue			; a function call or a bracket not joined with +
		EndIf

		; its closing bracket
		iDepth	= 0
		iEnd	= 0

		For iWord = iOpen To Len(sCode)
			sChar = Mid(sCode, iWord, 1)

			If sChar = "("
				iDepth + 1
			ElseIf sChar = ")"
				iDepth - 1

				If iDepth = 0
					iEnd = iWord
					Break
				EndIf

			EndIf

		Next

		If iEnd = 0
			Break
		EndIf

		sInside = Mid(sCode, iOpen + 1, iEnd - iOpen - 1)

		If FindString(sInside, #DQUOTE$) Or FindString(sInside, "$") Or FindString(sInside, "@") Or FindString(sInside, "#")
			Continue			; a string, an address or a constant (#PI ... or a string one) in it: left alone
		EndIf

		If FindString(sInside, "+") = 0 And FindString(sInside, "-") = 0 And FindString(sInside, "*") = 0 And FindString(sInside, "/") = 0 And FindString(sInside, "%") = 0
			Continue			; no maths
		EndIf

		; a name that looks like a string (sName, gsName) - it may be text joined with +
		For iWord = 1 To CountString(sInside, " ") + 1
			sWord = Trim(StringField(ReplaceString(ReplaceString(ReplaceString(ReplaceString(ReplaceString(ReplaceString(sInside, "(", " "), ")", " "), "+", " "), "-", " "), "*", " "), "/", " "), iWord, " "))

			If (Left(sWord, 1) = "s" And Len(sWord) > 1 And Mid(sWord, 2, 1) <> LCase(Mid(sWord, 2, 1))) Or (Left(sWord, 2) = "gs" And Len(sWord) > 2 And Mid(sWord, 3, 1) <> LCase(Mid(sWord, 3, 1)))
				ProcedureReturn ""
			EndIf

		Next

		ProcedureReturn Mid(sCode, iOpen, iEnd - iOpen + 1)
	ForEver

	ProcedureReturn ""
EndProcedure

; [ZC-Lint] the [Style] text when a variable's name prefix doesn't match its type ("" = fine or not checked)
; [ZC-LintFull] changed 24/11/2026 - + sKind; written out in full: "List Rep.s() is of type String -> consider prefixing -> List sRep.s()"
Procedure.s sZC_Rules_VarPrefix(sName.s, sType.s, sKeyword.s, sKind.s)
	Protected sWant.s, sNext.s, sShown.s, sOf.s

	If Left(sName, 1) = "*"
		ProcedureReturn ""	; pointers aren't checked
	EndIf

	; [ZC-ContNames] added 26/11/2026 - lists, arrays and maps are named by their kind, not by what they hold (Zeb's naming):
	; Global NewList gll_Files.s(), Dim garr_Grid.i(9), NewMap gmp_Paths.s()  -  local: ll_ / arr_ / mp_
	; ("is of type" and "-> consider prefixing ->" stay in the note: the Linter list's Rename fix reads them)

	If sKind <> ""

		Select sKind
			Case "List"		: sWant = "ll_"
			Case "Array"	: sWant = "arr_"
			Default			: sWant = "mp_"
		EndSelect

		If sKeyword = "global"
			sWant = "g" + sWant
		EndIf

		If LCase(Left(RemoveString(sName, "$"), Len(sWant))) = sWant And Len(RemoveString(sName, "$")) > Len(sWant)
			ProcedureReturn ""
		EndIf

		If Len(sType) = 1 And sZC_Rules_TypeName(sType) <> ""
			sOf = " of " + sZC_Rules_TypeName(sType)
		ElseIf sType <> ""
			sOf = " of " + sType				; a structure
		EndIf

		sShown = sZC_Rules_VarShow(sName, sType, sKind, sKeyword)
		ProcedureReturn "[Style] " + sShown + " is of type " + sKind + sOf + " -> lists, arrays and maps are named by their kind -> consider prefixing -> " + sZC_Rules_VarShow(sWant + sZC_Rules_BareName(RemoveString(sName, "$")), sType, sKind, sKeyword)
	EndIf

	If Len(sType) <> 1 Or FindString("bacwuliqfds", sType) = 0
		ProcedureReturn ""	; structures and untyped names aren't checked
	EndIf

	sShown	= sZC_Rules_VarShow(sName, sType, sKind, sKeyword)	; [ZC-LintFull] as written, before the $ goes
	sName	= RemoveString(sName, "$")
	sWant	= sType

	If sKeyword = "global"
		sWant = "g" + sType
	EndIf

	sNext = Mid(sName, Len(sWant) + 1, 1)

	If Left(sName, Len(sWant)) = sWant And ((sNext >= "A" And sNext <= "Z") Or (sNext >= "0" And sNext <= "9") Or sNext = "_")
		ProcedureReturn ""
	EndIf

	ProcedureReturn "[Style] " + sShown + " is of type " + sZC_Rules_TypeName(sType) + " -> consider prefixing -> " + sZC_Rules_VarShow(sWant + sZC_Rules_BareName(sName), sType, sKind, sKeyword)	; [ZC-LintFull] (was "Rep is .s, so its name should be prefixed with s (e.g. sRep)")  [ZC-BareName] the old prefix dropped (was UCase(Left(sName, 1)) + Mid(sName, 2): "glsScan" -> "gsGlsScan")
EndProcedure

; [ZC-Lint] the first word of a statement, in small letters ("" if none)
Procedure.s sZC_Rules_FirstWord(sStatement.s)
	Protected iEnd.i = 1

	sStatement = LCase(Trim(ReplaceString(sStatement, #TAB$, " ")))

	While iEnd <= Len(sStatement) And FindString("_abcdefghijklmnopqrstuvwxyz0123456789", Mid(sStatement, iEnd, 1))
		iEnd + 1
	Wend

	ProcedureReturn Left(sStatement, iEnd - 1)
EndProcedure

; what frees what sMade makes ("" = not one we look at)
Procedure.s sZC_Rules_Freer(sMade.s)

	Select LCase(sMade)
		Case "allocatememory"																: ProcedureReturn "FreeMemory"
		Case "allocatestructure"															: ProcedureReturn "FreeStructure"
		Case "createimage", "loadimage", "catchimage", "copyimage", "grabimage"			: ProcedureReturn "FreeImage"
		Case "loadfont"																		: ProcedureReturn "FreeFont"
		Case "createmutex"																	: ProcedureReturn "FreeMutex"
		Case "createsemaphore"																: ProcedureReturn "FreeSemaphore"
		Case "createregularexpression"														: ProcedureReturn "FreeRegularExpression"
		Case "createxml", "loadxml", "catchxml", "parsexml"									: ProcedureReturn "FreeXML"
		Case "createjson", "loadjson", "catchjson", "parsejson"								: ProcedureReturn "FreeJSON"
		Case "createfile", "openfile", "readfile"											: ProcedureReturn "CloseFile"
		Case "newlist"																		: ProcedureReturn "FreeList"
		Case "newmap"																		: ProcedureReturn "FreeMap"
		Case "dim"																			: ProcedureReturn "FreeArray"
	EndSelect

	ProcedureReturn ""
EndProcedure

; [ZC-Lint] the old arrows (all three levels) and notes go
Procedure ZC_Rules_ClearMarks()
	SendEditorMessage(#SCI_MARKERDELETEALL, #ZC_Rules_Marker)
	SendEditorMessage(#SCI_MARKERDELETEALL, #ZC_Rules_MarkerStyle)
	SendEditorMessage(#SCI_MARKERDELETEALL, #ZC_Rules_MarkerSpeed)
	SendEditorMessage(#SCI_MARKERDELETEALL, #ZC_Rules_MarkerInside)	; [ZC-FoldNotes]
	SendEditorMessage(#SCI_MARKERDELETEALL, #ZC_Rules_MarkerMaybe)	; [ZC-SpeedWorth]
	SendEditorMessage(#SCI_ANNOTATIONCLEARALL)
	SendEditorMessage(#SCI_SETINDICATORCURRENT,	#ZC_Rules_IndRed)		; [ZC-LintUnder] the underlines go too
	SendEditorMessage(#SCI_INDICATORCLEARRANGE,	0, SendEditorMessage(#SCI_GETLENGTH))
	SendEditorMessage(#SCI_SETINDICATORCURRENT,	#ZC_Rules_IndAmber)
	SendEditorMessage(#SCI_INDICATORCLEARRANGE,	0, SendEditorMessage(#SCI_GETLENGTH))
	SendEditorMessage(#SCI_SETINDICATORCURRENT,	#ZC_Rules_IndYellow)	; [ZC-LintColours]
	SendEditorMessage(#SCI_INDICATORCLEARRANGE,	0, SendEditorMessage(#SCI_GETLENGTH))
	SendEditorMessage(#SCI_SETINDICATORCURRENT,	#ZC_Rules_IndGreen)
	SendEditorMessage(#SCI_INDICATORCLEARRANGE,	0, SendEditorMessage(#SCI_GETLENGTH))
	SendEditorMessage(#SCI_SETINDICATORCURRENT,	#ZC_Rules_IndDim)		; [ZC-LintDim] the greying goes too
	SendEditorMessage(#SCI_INDICATORCLEARRANGE,	0, SendEditorMessage(#SCI_GETLENGTH))
EndProcedure

; [ZC-Lint] the level of one note: 3 = red, 2 = amber, 1 = [Speed] blue
; [ZC-LintTags] changed 24/11/2026 - 3 = [Leak] / [Risk], 2 = [Clash] / [Advisory] / [Style] (was [Danger] / [Style] / [Warning])
Procedure.i iZC_Rules_Level(sNoteLine.s)

	Select StringField(sNoteLine, 1, "]")
		Case "[Leak", "[Risk"						: ProcedureReturn 3
		Case "[Clash", "[Advisory", "[Style"		: ProcedureReturn 2
	EndSelect

	ProcedureReturn 1
EndProcedure

; [ZC-LintColours] added 24/11/2026 - a note's own colour by its tag (the list, the minimap's preview)
Procedure.i iZC_Rules_TagColour(sNoteLine.s)

	Select StringField(sNoteLine, 1, "]")
		Case "[Leak", "[Risk"	: ProcedureReturn #ZC_Rules_Red
		Case "[Clash"			: ProcedureReturn #ZC_Rules_TagOrange
		Case "[Advisory"		: ProcedureReturn #ZC_Rules_TagYellow
		Case "[Style"			: ProcedureReturn #ZC_Rules_TagGreen
		Case "[Speed?"			: ProcedureReturn #ZC_Rules_Teal		; [ZC-SpeedWorth]
	EndSelect

	ProcedureReturn #ZC_Rules_Blue
EndProcedure

; checks the active source; called after it is saved
; [ZC-LintUnused] rule 14: the text of the other files read from the disk (small letters), kept until the file changes
Global NewMap gmZCLintText.s()			; LCase(path) -> its text in small letters
Global NewMap gmZCLintDate.q()			; LCase(path) -> its date when it was read

; [ZC-LintUnused] sWord (small letters) as a whole name in sText (small letters) - not as #sWord (a constant), \sWord
; (a structure field) or *sWord (a pointer)
Procedure.b bZC_Rules_HasWord(sText.s, sWord.s)
	Protected iPos.i = 1, iLen.i = Len(sWord), sBefore.s, sAfter.s

	Repeat
		iPos = FindString(sText, sWord, iPos)

		If iPos = 0
			ProcedureReturn #False
		EndIf

		sBefore	= ""
		sAfter	= Mid(sText, iPos + iLen, 1)

		If iPos > 1
			sBefore = Mid(sText, iPos - 1, 1)
		EndIf

		If (sBefore = "" Or FindString("abcdefghijklmnopqrstuvwxyz0123456789_#\*", sBefore) = 0) And (sAfter = "" Or FindString("abcdefghijklmnopqrstuvwxyz0123456789_", sAfter) = 0)
			ProcedureReturn #True
		EndIf

		iPos + iLen
	ForEver

EndProcedure

; [ZC-LintUnused] a file's text from the disk in small letters ("" = it couldn't be read), kept until the file changes
Procedure.s sZC_Rules_DiskText(sPath.s)
	Protected sKey.s = LCase(sPath), qDate.q, iFile.i, iFormat.i

	If sPath = "" Or FileSize(sPath) < 0
		ProcedureReturn ""
	EndIf

	qDate = GetFileDate(sPath, #PB_Date_Modified)

	If FindMapElement(gmZCLintDate(), sKey) And gmZCLintDate() = qDate
		ProcedureReturn gmZCLintText(sKey)
	EndIf

	iFile = ReadFile(#PB_Any, sPath)

	If iFile = 0
		ProcedureReturn ""
	EndIf

	iFormat = ReadStringFormat(iFile)

	If iFormat = #PB_Ascii							; no BOM: a PureBasic source is read as UTF-8
		iFormat = #PB_UTF8
	EndIf

	gmZCLintText(sKey)	= LCase(ReadString(iFile, iFormat | #PB_File_IgnoreEOL))
	gmZCLintDate(sKey)	= qDate
	CloseFile(iFile)		; cleanup
	ProcedureReturn gmZCLintText(sKey)
EndProcedure

; [ZC-LintUnused] an open source's editor text in small letters
Procedure.s sZC_Rules_EditorText(*Source.SourceFile)
	Protected iLen.i, *pText, sText.s, iFormat.i = #PB_UTF8

	iLen = ScintillaSendMessage(*Source\EditorGadget, #SCI_GETLENGTH, 0, 0)

	If iLen <= 0
		ProcedureReturn ""
	EndIf

	*pText = AllocateMemory(iLen + 1)

	If *pText = 0
		ProcedureReturn ""
	EndIf

	If *Source\Parser\Encoding = 0
		iFormat = #PB_Ascii
	EndIf

	ScintillaSendMessage(*Source\EditorGadget, #SCI_GETTEXT, iLen + 1, *pText)
	sText = LCase(PeekS(*pText, -1, iFormat))
	FreeMemory(*pText)		; cleanup
	ProcedureReturn sText
EndProcedure

; [ZC-LintUnused] rule 14: each name of bUnused() (small letters) that shows in another file is taken off - the other open
; sources (their editors), the project's files - or with no project the sources in this file's folder - and the files
; this one includes (from the disk)
Procedure ZC_Rules_UsedElsewhere(Map bUnused.b(), List sIncludes.s())
	Protected NewMap bSeen.b(), sText.s, sPath.s, iDir.i, iCount.i, sExt.s

	bSeen(LCase(*ActiveSource\FileName$)) = #True

	; the other open sources
	PushListPosition(FileList())

	ForEach FileList()

		If MapSize(bUnused()) = 0
			Break
		EndIf

		If @FileList() = *ActiveSource Or FileList()\IsCode = 0 Or FileList()\EditorGadget = 0
			Continue
		EndIf

		If FileList()\FileName$ <> ""
			bSeen(LCase(FileList()\FileName$)) = #True
		EndIf

		sText = sZC_Rules_EditorText(@FileList())

		ForEach bUnused()

			If bZC_Rules_HasWord(sText, MapKey(bUnused()))
				DeleteMapElement(bUnused())
			EndIf

		Next

	Next

	PopListPosition(FileList())

	; the project's files (not open) and the files this one includes, from the disk
	If IsProject
		PushListPosition(ProjectFiles())

		ForEach ProjectFiles()
			AddElement(sIncludes())
			sIncludes() = ProjectFiles()\FileName$
		Next

		PopListPosition(ProjectFiles())

	ElseIf *ActiveSource\FileName$ <> ""		; no project: the sources in this file's folder too (a program's files usually sit together)
		iDir = ExamineDirectory(#PB_Any, GetPathPart(*ActiveSource\FileName$), "*.pb*")

		If iDir

			While NextDirectoryEntry(iDir) And iCount < 400		; (not a whole folder of unrelated files)

				If DirectoryEntryType(iDir) = #PB_DirectoryEntry_File
					sExt = LCase(GetExtensionPart(DirectoryEntryName(iDir)))

					If sExt = "pb" Or sExt = "pbi" Or sExt = "pbf"
						AddElement(sIncludes())
						sIncludes()	= GetPathPart(*ActiveSource\FileName$) + DirectoryEntryName(iDir)
						iCount		+ 1
					EndIf

				EndIf

			Wend

			FinishDirectory(iDir)		; cleanup
		EndIf

	EndIf

	ForEach sIncludes()

		If MapSize(bUnused()) = 0
			Break
		EndIf

		sPath = sIncludes()

		If sPath = "" Or FindMapElement(bSeen(), LCase(sPath))
			Continue
		EndIf

		bSeen(LCase(sPath))	= #True
		sText				= sZC_Rules_DiskText(sPath)

		ForEach bUnused()

			If bZC_Rules_HasWord(sText, MapKey(bUnused()))
				DeleteMapElement(bUnused())
			EndIf

		Next

	Next

	FreeMap(bSeen())		; cleanup
EndProcedure

Global gsZCRulesHow.s = "Saved"	; [ZC-LintKey] added 24/11/2026 - the status line's first word: "Saved" (on save) or "Checked" (Run Linter)

; [ZC-Bulb] added 28/11/2026 - the margin marks are light bulbs (were short arrows), each in its level's colour: a round
; glass with a light spot, on a grey screw base. An RGBA image marker sized to the margin and the line (the minimap's jump
; arrow is made the same way). iColour is BGR as Windows keeps it (Red() / Green() / Blue() read it the right way round)
CompilerIf Defined(SCI_RGBAIMAGESETWIDTH, #PB_Constant) = #False
	#SCI_RGBAIMAGESETWIDTH		= 2624
CompilerEndIf
CompilerIf Defined(SCI_RGBAIMAGESETHEIGHT, #PB_Constant) = #False
	#SCI_RGBAIMAGESETHEIGHT		= 2625
CompilerEndIf
CompilerIf Defined(SCI_MARKERDEFINERGBAIMAGE, #PB_Constant) = #False
	#SCI_MARKERDEFINERGBAIMAGE	= 2626
CompilerEndIf

; [ZC-BulbSize] added 28/11/2026 - the bulb's size in pixels for the editor's line height: Small 70 %, Medium 85 %,
; Large 100 % of the line (giZCBulbSize, Preferences > Editor)
Procedure.i iZC_Rules_BulbPixels()
	Protected iLineH.i = SendEditorMessage(#SCI_TEXTHEIGHT, 0, 0), iSize.i

	Select giZCBulbSize
		Case 0		: iSize = iLineH * 70 / 100
		Case 2		: iSize = iLineH
		Default		: iSize = iLineH * 85 / 100
	EndSelect

	If iSize < 9
		iSize = 9
	EndIf

	ProcedureReturn iSize
EndProcedure

; [ZC-BulbSize] added 28/11/2026 - the bulbs' margin width: the bulb and a little room
; [ZC-BulbMargin] changed 28/11/2026 - for the bulbs' own margin (was the symbol margin, never under 15)
Procedure.i iZC_Rules_MarginWidth()
	ProcedureReturn iZC_Rules_BulbPixels() + 4
EndProcedure

; [ZC-BulbMargin] added 28/11/2026 - the light bulbs get their own margin (2, unused by the IDE: it folds in margin 1),
; between the symbols and the code. In margin 1 a fold box (Procedure, If ...) was drawn over the bulb, so a fold line
; showed no bulb. Margin 1 keeps everything else (breakpoints, errors, bookmarks, the fold boxes) at the IDE's 15 pixels.
#ZC_Rules_BulbMargin	= 2
Procedure ZC_Rules_SetupMargin()
	Protected iMask.i = #ZC_Rules_MaskNotes | (1 << #ZC_Rules_MarkerInside)	; [ZC-FoldNotes] + the grey bulb  [ZC-SpeedWorth] + the teal one (#ZC_Rules_MaskNotes)

	SendEditorMessage(#SCI_SETMARGINTYPEN,		#ZC_Rules_BulbMargin,	#SC_MARGIN_SYMBOL)
	SendEditorMessage(#SCI_SETMARGINMASKN,		#ZC_Rules_BulbMargin,	iMask)
	SendEditorMessage(#SCI_SETMARGINSENSITIVEN,	#ZC_Rules_BulbMargin,	1)			; clicked: the light bulb menu
	SendEditorMessage(#SCI_SETMARGINMASKN,		1,						~iMask)		; not in margin 1 any more

	If SendEditorMessage(#SCI_GETMARGINWIDTHN, #ZC_Rules_BulbMargin, 0) <> iZC_Rules_MarginWidth()
		SendEditorMessage(#SCI_SETMARGINWIDTHN,	#ZC_Rules_BulbMargin,	iZC_Rules_MarginWidth())
	EndIf

EndProcedure

Procedure ZC_Rules_BulbDefine(iMarker.i, iColour.i)
	Protected iSize.i, *pPixels, iX.i, iY.i, iPos.i
	Protected fCx.f, fCy.f, fR.f, fDist.f, fAlpha.f, fSpot.f, fMix.f, iR.i, iG.i, iB.i, iA.i
	Protected fNeckTop.f, fNeckHalf.f

	; [ZC-BulbSize] changed 28/11/2026 - the size chosen in the Preferences, the margin widened to fit (was the margin's
	; 15 pixels less 2: too small); Scintilla puts the image in the middle of the margin and the line
	iSize = iZC_Rules_BulbPixels()

	ZC_Rules_SetupMargin()		; [ZC-BulbMargin] their own margin, as wide as the bulb (was margin 1 widened)

	fCx			= (iSize - 1) / 2.0
	fR			= iSize * 0.36				; the glass
	fCy			= fR + 0.5
	fNeckTop	= fCy + fR * 0.70			; the base starts under the glass
	fNeckHalf	= iSize * 0.18

	*pPixels = AllocateMemory(iSize * iSize * 4)	; all 0: see-through

	If *pPixels = 0
		ProcedureReturn
	EndIf

	For iY = 0 To iSize - 1

		For iX = 0 To iSize - 1
			iA		= 0
			fDist	= Sqr((iX - fCx) * (iX - fCx) + (iY - fCy) * (iY - fCy))
			fAlpha	= fR + 0.5 - fDist		; > 0 inside the glass, its edge smoothed over one pixel

			If fAlpha > 0
				If fAlpha > 1 : fAlpha = 1 : EndIf

				; the light spot, up and left: the colour mixed towards white
				fSpot	= Sqr((iX - (fCx - fR * 0.35)) * (iX - (fCx - fR * 0.35)) + (iY - (fCy - fR * 0.35)) * (iY - (fCy - fR * 0.35)))
				fMix	= 0

				If fSpot < fR * 0.40
					fMix = 0.55 * (1 - fSpot / (fR * 0.40))
				EndIf

				iR = Red(iColour)	+ (255 - Red(iColour))		* fMix
				iG = Green(iColour)	+ (255 - Green(iColour))	* fMix
				iB = Blue(iColour)	+ (255 - Blue(iColour))		* fMix
				iA = 255 * fAlpha
			ElseIf iY >= fNeckTop And Abs(iX - fCx) <= fNeckHalf
				; the screw base: grey, a darker line every other row
				If (iY - Int(fNeckTop)) % 2
					iR = 110 : iG = 110 : iB = 110
				Else
					iR = 185 : iG = 185 : iB = 185
				EndIf

				iA = 255
			EndIf

			If iA
				iPos = (iY * iSize + iX) * 4
				PokeA(*pPixels + iPos,		iR)		; R
				PokeA(*pPixels + iPos + 1,	iG)		; G
				PokeA(*pPixels + iPos + 2,	iB)		; B
				PokeA(*pPixels + iPos + 3,	iA)		; A
			EndIf

		Next

	Next

	SendEditorMessage(#SCI_RGBAIMAGESETWIDTH,		iSize,	0)
	SendEditorMessage(#SCI_RGBAIMAGESETHEIGHT,		iSize,	0)
	SendEditorMessage(#SCI_MARKERDEFINERGBAIMAGE,	iMarker, *pPixels)	; (Scintilla copies the pixels)
	FreeMemory(*pPixels)	; cleanup
EndProcedure

Procedure ZC_Rules_Check()
	Protected NewMap sNote.s()
	Protected NewList sName.s()
	Protected NewList stMade.ZC_RulesMade()
	Protected NewMap bFreed.b()				; every Free...() / CloseFile() call in the file: "freeimage(iimg)"
	Protected NewList iShown.i(), NewMap bInside.b(), iParent.i	; [ZC-FoldNotes] the lines whose notes are shown, the fold lines with notes inside
	Protected iSpaceLines.i, iSpaceFirst.i = -1	; [ZC-TabsAll] the lines indented with spaces: how many, the first
	Protected NewList iSpaceLine.i()			; [ZC-TabsAll] and which (a note each when there are only a few)
	Protected bIdeSource.b		; [ZC-OwnFile] the IDE's own source: in a PureBasicIDE folder or with the Fantaisie copyright at the top
	Protected iLines.i, iLine.i, iTabs.i, iSpaces.i, bOwn.b, sLine.s, sCode.s, sText.s, sKind.s, sWhat.s
	Protected iReProc.i, iReDecl.i, iReConst.i, iReNew.i, iReAssign.i, iReConstId.i, iReFree.i, iCount.i
	; [ZC-Lint] added
	Protected NewList stVar.ZC_RulesVar()	; declared variables (unused check, prefix check)
	Protected NewMap iUse.i()				; how often each name shows: "p3:icount" (in procedure 3), "f:icount" (anywhere)
	Protected iReWord.i, iRePeek.i, iReStrAdd.i, iProc.i, bInProc.b, iLoop.i, sExit.s, bExplicit.b, sFirst.s, sDefault.s
	Protected sDebugMaths.s					; [ZC-DebugStr] rule 15: the bracket found ("" = none)
	Protected sFresh.s = "|", sFreshName.s	; [ZC-FreshStr] names set afresh with = in the loop we're in: "|sfile|stext|"
	Protected sStatement.s, iIndex.i, iStatements.i, sKey.s, iRules.i, iLints.i, iSpeeds.i, bOff.b, sLow.s	; iRules / iLints / iSpeeds = red / amber / blue notes [ZC-LintTags]
	Protected iTop.i, iLevel.i, iStyle.i, iByte.i, iLen.i, *Styles
	Protected iMaybes.i, bMaybeOnly.b		; [ZC-SpeedWorth] the [Speed?] notes, a line with only those
	Protected iReAsmData.i, iReAsmLabel.i, iReAsmJump.i, iRePbJump.i, bAsmData.b, bAsmLabel.b	; [ZC-LintAsmData] rule 7 and inline assembly
	Protected NewMap bJumpTo.b()			; [ZC-LintAsmData] every label a jump / Goto has named so far (small letters)
	Protected NewList stPtrVar.ZC_RulesVar()	; [ZC-LintPtrDef2] rule 13: the names of a declaration with their types
	Protected iWhere.i						; [ZC-Cleanup] the procedure this line is in (0 = outside any)
	Protected NewList stProc.ZC_RulesVar()	; [ZC-LintUnused] rule 14: the procedures made in this file (on its checked lines)
	Protected NewMap iDeclared.i()			; [ZC-LintUnused] how often each name shows on a Declare line (they aren't uses)
	Protected NewMap bPublic.b()			; [ZC-LintUnused] names declared in a DeclareModule block (used from outside the module)
	Protected NewMap bUnused.b()			; [ZC-LintUnused] the procedures not used in this file (small letters)
	Protected iDimAt.i, iDimEnd.i			; [ZC-LintDim] an unused procedure's lines
	Protected NewList sIncludes.s()			; [ZC-LintUnused] the files this one includes (full paths)
	Protected iReDeclare.i, iReInclude.i, bInDeclMod.b, iUses.i, sInc.s		; [ZC-LintUnused]
	Protected NewList stUnder.ZC_RulesUnder()	; [ZC-LintUnder] what to underline in the editor
	Protected sFull.s							; [ZC-LintUnder] a parameter in full
	Protected NewList stSpeed.ZC_RulesSpeed()	; [ZC-SpeedWorth] the [Speed] notes waiting for their loops to end
	Protected NewMap iLoopClass.i()				; [ZC-SpeedWorth] each loop's likely size (iZC_Rules_LoopClass()), by its number
	Protected NewMap sLoopWhat.s()				; [ZC-SpeedWorth] and what decides it ("Len(sName)")
	Protected sLoopChain.s, sLineChain.s, iLoopId.i, sLoopLast.s	; [ZC-SpeedWorth] the loops we are in (",3,7"), the deepest on this line, the last number given

	ClearList(gstZCCleanMade())		; [ZC-Cleanup] a fresh list each check

	; [ZC-Switches] added - switched off: the marks and notes of an earlier check go
	If iZCRules = 0 And *ActiveSource And *ActiveSource\IsCode
		ZC_Rules_ClearMarks()	; [ZC-Lint] all three levels
	EndIf

	If iZCRules = 0 Or *ActiveSource = 0 Or *ActiveSource\IsCode = 0
		FreeMap(sNote())
		FreeList(sName())
		FreeList(stMade())
		FreeMap(bFreed())
		FreeList(stVar())	; [ZC-Lint]
		FreeMap(iUse())		; [ZC-Lint]
		FreeList(stPtrVar())	; [ZC-LintPtrDef2]
		FreeMap(bJumpTo())		; [ZC-LintAsmData]
		FreeList(stProc())		; [ZC-LintUnused]
		FreeList(stUnder())		; [ZC-LintUnder]
		FreeMap(iDeclared())
		FreeMap(bPublic())
		FreeMap(bUnused())
		FreeList(sIncludes())
		FreeList(iShown())		; [ZC-FoldNotes]
		FreeMap(bInside())
		FreeList(stSpeed())		; [ZC-SpeedWorth]
		FreeMap(iLoopClass())
		FreeMap(sLoopWhat())
		ProcedureReturn
	EndIf

	iLines = SendEditorMessage(#SCI_GETLINECOUNT)

	; whose file: indented mostly with tabs = yours (every line checked), else only the [ZC-...] lines
	For iLine = 0 To iLines - 1
		sLine = GetLine(iLine)

		If Left(sLine, 1) = #TAB$
			iTabs + 1
		ElseIf Left(sLine, 2) = "  "
			iSpaces + 1
		EndIf

		sLow = LCase(RemoveString(RemoveString(sLine, " "), #TAB$))	; [ZC-Lint]

		If iLine < 12 And FindString(sLow, "fantaisiesoftware")	; [ZC-OwnFile] "Copyright (c) Fantaisie Software" at the top
			bIdeSource = #True
		EndIf

		If FindString(sLow, ";lint-off")		; [ZC-Lint] the whole file silenced
			bOff = #True
		ElseIf Left(sLow, 14) = "enableexplicit"	; [ZC-Lint]
			bExplicit = #True
		EndIf

	Next

	; [ZC-OwnFile] changed 28/11/2026 - only the IDE's own source can be "not yours" (was any file indented mostly with spaces)
	If FindString(LCase(ReplaceString(*ActiveSource\FileName$, "\", "/")), "/purebasicide/")
		bIdeSource = #True
	EndIf

	bOwn = Bool(bIdeSource = #False Or iTabs >= iSpaces)

	If bOff	; [ZC-Lint] "; lint-off": no notes for this file (and the old ones go)
		ZC_Rules_ClearMarks()	; [ZC-Lint] all three levels
		FreeMap(sNote())
		FreeList(sName())
		FreeList(stMade())
		FreeMap(bFreed())
		FreeList(stVar())
		FreeMap(iUse())
		FreeList(stPtrVar())	; [ZC-LintPtrDef2]
		FreeMap(bJumpTo())		; [ZC-LintAsmData]
		FreeList(stProc())		; [ZC-LintUnused]
		FreeList(stUnder())		; [ZC-LintUnder]
		FreeMap(iDeclared())
		FreeMap(bPublic())
		FreeMap(bUnused())
		FreeList(sIncludes())
		FreeList(iShown())		; [ZC-FoldNotes]
		FreeMap(bInside())
		FreeList(stSpeed())		; [ZC-SpeedWorth]
		FreeMap(iLoopClass())
		FreeMap(sLoopWhat())
		ProcedureReturn
	EndIf

	; [ZC-Lint] 5. EnableExplicit (your own .pb files; an include gets it from the file that includes it)
	If bOwn And bExplicit = #False And LCase(GetExtensionPart(*ActiveSource\FileName$)) = "pb"
		ZC_Rules_Note(sNote(), 0, "[Advisory] no EnableExplicit in this file - a mistyped variable name would quietly make a new variable")
	EndIf

	iReProc		= CreateRegularExpression(#PB_Any, "^\s*Procedure(?:C|DLL|CDLL)?(?:\.(\w+))?\s+(\*?\w+\$?)\s*\((.*)\)", #PB_RegularExpression_NoCase)
	iReDecl		= CreateRegularExpression(#PB_Any, "^\s*(Protected|Global|Define|Static|Shared|Threaded)(?:\.(\w+))?\s+(.*)$", #PB_RegularExpression_NoCase)	; [ZC-Lint] + groups 1 (keyword) and 2 (default type)
	iReConst	= CreateRegularExpression(#PB_Any, "^\s*#(\w+\$?)\s*=", #PB_RegularExpression_NoCase)
	iReNew		= CreateRegularExpression(#PB_Any, "\b(NewList|NewMap|Dim)\s+(\*?\w+\$?)", #PB_RegularExpression_NoCase)
	iReAssign	= CreateRegularExpression(#PB_Any, "(\*?[A-Za-z_][\w\\]*\$?)(?:\.\w+)?\s*=\s*(Allocate(?:Memory|Structure)|(?:Create|Load|Catch|Copy|Grab)Image|LoadFont|Create(?:Mutex|Semaphore|RegularExpression|XML|JSON|File)|(?:Load|Catch|Parse)(?:XML|JSON)|OpenFile|ReadFile)\s*\(", #PB_RegularExpression_NoCase)
	iReConstId	= CreateRegularExpression(#PB_Any, "\b((?:Create|Load|Catch|Copy|Grab)Image|LoadFont|Create(?:XML|JSON|File|RegularExpression)|(?:Load|Catch|Parse)(?:XML|JSON)|OpenFile|ReadFile)\s*\(\s*(#\w+)", #PB_RegularExpression_NoCase)
	iReWord		= CreateRegularExpression(#PB_Any, "[a-z_][a-z0-9_]*")																				; [ZC-Lint] every name on a line (small letters)
	iRePeek		= CreateRegularExpression(#PB_Any, "\b(?:Peek|Poke)[ABCWULQIFD]\s*\(", #PB_RegularExpression_NoCase)									; [ZC-Lint]  [ZC-NoPeekS] no S (was [ABCWULQIFDS]): PeekS / PokeS work on a whole string in one call
	iReStrAdd	= CreateRegularExpression(#PB_Any, "^\s*(\w+\$?)\s*(?:\+|=\s*\1\s*\+)", #PB_RegularExpression_NoCase)								; [ZC-Lint] sText + ... / sText = sText + ...
	; [ZC-LintAsmData] inline assembly (! lines, the ASM backend) after ProcedureReturn: data / reserve / align / file lines and labels
	; are never meant to run (the code before reads them through their labels), so they are not flagged
	iReAsmData	= CreateRegularExpression(#PB_Any, "^\s*!\s*(\w+:)?\s*(db|dw|du|dd|dq|dt|rb|rw|rd|rq|align|file)\b|^\s*!\s*\w+:\s*$", #PB_RegularExpression_NoCase)
	iReAsmLabel	= CreateRegularExpression(#PB_Any, "^\s*!\s*(\w+):\s*$")																			; a bare asm label
	iReAsmJump	= CreateRegularExpression(#PB_Any, "^\s*!\s*(?:j[a-z]{1,4}|call|loop[a-z]*)\s+([A-Za-z_.][\w.]*)", #PB_RegularExpression_NoCase)	; jmp / jz / call ... label
	iRePbJump	= CreateRegularExpression(#PB_Any, "\b(?:goto|gosub)\s+(\w+)", #PB_RegularExpression_NoCase)									; Goto / Gosub Label
	iReDeclare	= CreateRegularExpression(#PB_Any, "^\s*Declare(?:C|DLL|CDLL)?(?:\.\w+)?\s+\*?(\w+)", #PB_RegularExpression_NoCase)							; [ZC-LintUnused] Declare.i Name(
	iReInclude	= CreateRegularExpression(#PB_Any, "^\s*X?IncludeFile\s+(#PB_Compiler_FilePath\s*\+\s*)?\x22([^\x22]+)\x22", #PB_RegularExpression_NoCase)	; [ZC-LintUnused] XIncludeFile "..."
	giZCRulesReBig	= CreateRegularExpression(#PB_Any, "\b(?:Eof|Read(?:String|Data|Character|Line)|Next(?:Element|MapElement|DatabaseRow|DirectoryEntry|PackEntry|RegularExpressionMatch|JSONMember|XMLNode|SelectedFileName)|ReceiveNetworkData)\s*\(", #PB_RegularExpression_NoCase)	; [ZC-SpeedWorth] walking through something big (a file, a list, a database ...)
	iReFree		= CreateRegularExpression(#PB_Any, "(free(?:memory|structure|image|font|mutex|semaphore|regularexpression|xml|json|list|map|array)|closefile)\(([^()]*(?:\(\))?)\)")

	If iReProc And iReDecl And iReConst And iReNew And iReAssign And iReConstId And iReFree And iReWord And iRePeek And iReStrAdd And iReAsmData And iReAsmLabel And iReAsmJump And iRePbJump And iReDeclare And iReInclude	; [ZC-Lint] + 3  [ZC-LintUnused] + 2

		For iLine = 0 To iLines - 1
			sLine	= GetLine(iLine)
			sCode	= sZC_Rules_Code(sLine)
			sText	= LCase(RemoveString(RemoveString(sCode, " "), #TAB$))		; the code in small letters, no spaces

			; the Free...() calls (from every line: something made on a checked line can be freed on any)
			If ExamineRegularExpression(iReFree, sText)

				While NextRegularExpressionMatch(iReFree)
					bFreed(RegularExpressionGroup(iReFree, 1) + "(" + RegularExpressionGroup(iReFree, 2) + ")") = #True
				Wend

			EndIf

			; [ZC-Lint] where we are: in a procedure? in a loop? (from every line, checked or not)
			sFirst = sZC_Rules_FirstWord(sCode)

			Select sFirst
				Case "procedure", "procedurec", "proceduredll", "procedurecdll"
					iProc   + 1
					bInProc = #True
					iLoop   = 0
					sLoopChain = ""	; [ZC-SpeedWorth]
				Case "endprocedure"
					bInProc = #False
					iLoop   = 0
					sLoopChain = ""	; [ZC-SpeedWorth]
			EndSelect

			; [ZC-LintUnused] 14. (from every line) DeclareModule blocks - their names are used from outside the module -,
			; Declare lines - not uses -, and the files included (looked in for uses too)
			Select sFirst
				Case "declaremodule"	: bInDeclMod = #True
				Case "enddeclaremodule"	: bInDeclMod = #False
			EndSelect

			If ExamineRegularExpression(iReDeclare, sCode) And NextRegularExpressionMatch(iReDeclare)

				If bInDeclMod
					bPublic(LCase(RegularExpressionGroup(iReDeclare, 1))) = #True
				Else
					iDeclared(LCase(RegularExpressionGroup(iReDeclare, 1))) + 1
				EndIf

			EndIf

			If ExamineRegularExpression(iReInclude, sLine) And NextRegularExpressionMatch(iReInclude)
				sInc = RegularExpressionGroup(iReInclude, 2)

				If Mid(sInc, 2, 1) <> ":" And Left(sInc, 1) <> "\" And Left(sInc, 1) <> "/"		; relative: to this file's folder
					sInc = GetPathPart(*ActiveSource\FileName$) + sInc
				EndIf

				AddElement(sIncludes())
				sIncludes() = sInc
			EndIf

			; [ZC-Cleanup] which procedure the line is in, kept with what it makes
			If bInProc
				iWhere = iProc
			Else
				iWhere = 0
			EndIf

			; [ZC-Lint] every name on the line counts as a use (the declarations are taken off later)
			If ExamineRegularExpression(iReWord, LCase(sCode))

				While NextRegularExpressionMatch(iReWord)
					iUse("f:" + RegularExpressionMatchString(iReWord)) + 1

					If bInProc
						iUse("p" + Str(iProc) + ":" + RegularExpressionMatchString(iReWord)) + 1
					EndIf

				Wend

			EndIf

			; [ZC-LintAsmData] the labels jumps go to (noted from every line, before this one is looked at)
			If ExamineRegularExpression(iReAsmJump, sCode) And NextRegularExpressionMatch(iReAsmJump)
				bJumpTo(LCase(RegularExpressionGroup(iReAsmJump, 1))) = #True
			EndIf

			If ExamineRegularExpression(iRePbJump, sCode)

				While NextRegularExpressionMatch(iRePbJump)
					bJumpTo(LCase(RegularExpressionGroup(iRePbJump, 1))) = #True
				Wend

			EndIf

			bAsmData	= #False
			bAsmLabel	= #False

			If sExit <> "" And MatchRegularExpression(iReAsmData, sCode)
				bAsmData = #True				; data / a label in the code section after the exit: never meant to run

				If ExamineRegularExpression(iReAsmLabel, sCode) And NextRegularExpressionMatch(iReAsmLabel)
					bAsmLabel = Bool(FindMapElement(bJumpTo(), LCase(RegularExpressionGroup(iReAsmLabel, 1))) <> 0)	; a jump goes there: what follows runs
				EndIf

			EndIf

			; [ZC-Lint] 7. code that can never run: the line after ProcedureReturn / End / Goto / Break / Continue
			If sExit <> "" And Trim(ReplaceString(sCode, #TAB$, " ")) <> ""

				Select sFirst
					Case "endif", "else", "elseif", "endselect", "case", "default", "endprocedure", "next", "wend", "until", "forever",
					     "compilerif", "compilerelse", "compilerelseif", "compilerendif", "compilerselect", "compilercase", "compilerdefault",
					     "compilerendselect", "endwith", "datasection", "enddatasection", "procedure", "procedurec", "proceduredll", "procedurecdll",
					     "macro", "endmacro", "declaremodule", "enddeclaremodule", "module", "endmodule", "structure", "endstructure",
					     "enumeration", "endenumeration", "import", "importc", "endimport", "declare", "declarec", "xincludefile", "includefile",
					     "includebinary", "interface", "endinterface", "prototype", "prototypec", "global", "define"
						; a block ends / something new starts: fine
					Default

						If bAsmData		; [ZC-LintAsmData] asm data / a label: fine there (never meant to run)
							; not flagged
						ElseIf Right(Trim(ReplaceString(sCode, #TAB$, " ")), 1) <> ":" And (bOwn Or FindString(sLine, "[ZC-"))	; not a label
							ZC_Rules_Note(sNote(), iLine, "[Risk] this can never run - it comes right after " + sExit)	; [ZC-LintTags] (was [Danger])
							ZC_Rules_Under(stUnder(), iLine, Trim(ReplaceString(sCode, #TAB$, " ")), #ZC_Rules_IndRed)				; [ZC-LintUnder]
						EndIf

				EndSelect

			EndIf

			If bAsmData And bAsmLabel = #False		; [ZC-LintAsmData] still after the exit: the next line is looked at the same way
				; (sExit kept)
			ElseIf Trim(ReplaceString(sCode, #TAB$, " ")) <> ""		; [ZC-LintAsmData] ElseIf (was If)

				Select sFirst
					Case "procedurereturn"	: sExit = "ProcedureReturn"
					Case "end"				: sExit = "End"
					Case "goto"				: sExit = "Goto"
					Case "break"			: sExit = "Break"
					Case "continue"			: sExit = "Continue"
					Default					: sExit = ""
				EndSelect

			EndIf

			; [ZC-SpeedWorth] a While / Repeat that reads a file (or walks a list ...) inside it is a big loop
			If sLoopChain <> "" And giZCRulesReBig And MatchRegularExpression(giZCRulesReBig, sCode)
				sLoopLast = StringField(sLoopChain, CountString(sLoopChain, ",") + 1, ",")

				If FindMapElement(iLoopClass(), sLoopLast) And iLoopClass() = 11
					iLoopClass() = 2
				EndIf

			EndIf

			sLineChain = sLoopChain		; [ZC-SpeedWorth] the loops this line is in (deeper if it opens one)

			; [ZC-Lint] loops opened / closed on this line (each statement between colons)
			sStatement	= ReplaceString(sCode, "::", "..")
			iStatements	= CountString(sStatement, ":") + 1

			For iIndex = 1 To iStatements

				Select sZC_Rules_FirstWord(StringField(sStatement, iIndex, ":"))
					Case "for", "foreach", "while", "repeat"
						iLoop + 1
						sFresh = "|"	; [ZC-FreshStr] a new loop: nothing set afresh in it yet
						; [ZC-SpeedWorth] the loop gets a number and its likely size
						iLoopId + 1
						iLoopClass(Str(iLoopId))	= iZC_Rules_LoopClass(Trim(StringField(sStatement, iIndex, ":")), sZC_Rules_FirstWord(StringField(sStatement, iIndex, ":")))
						sLoopWhat(Str(iLoopId))		= gsZCRulesLoopWhat
						sLoopChain + "," + Str(iLoopId)

						If Len(sLoopChain) > Len(sLineChain)
							sLineChain = sLoopChain
						EndIf

					Case "next", "wend", "until", "forever"

						If iLoop > 0
							iLoop - 1
						EndIf

						If sLoopChain <> ""		; [ZC-SpeedWorth] out of the innermost loop
							sLoopLast	= StringField(sLoopChain, CountString(sLoopChain, ",") + 1, ",")
							sLoopChain	= Left(sLoopChain, Len(sLoopChain) - Len(sLoopLast) - 1)
						EndIf

						sFresh = "|"	; [ZC-FreshStr] out of that loop: start again

				EndSelect

				; [ZC-FreshStr] added 26/11/2026 - "sFile = ..." in a loop: sFile starts again each pass, so a later sFile + ... isn't a build-up
				sFreshName = sZC_Rules_FreshName(StringField(sStatement, iIndex, ":"))

				If iLoop > 0 And sFreshName <> "" And FindString(sFresh, "|" + sFreshName + "|") = 0
					sFresh + sFreshName + "|"
				EndIf

			Next

			If bOwn = #False And FindString(sLine, "[ZC-") = 0
				Continue
			EndIf

			; [ZC-Lint] 9. CallDebugger left in  [ZC-LintWarn] a [Warning] now (was [Danger] - a leftover, not a bug)
			If sFirst = "calldebugger"
				ZC_Rules_Note(sNote(), iLine, "[Advisory] CallDebugger is still here - it stops the program every time it gets here")	; [ZC-LintTags] (was [Warning])
				ZC_Rules_Under(stUnder(), iLine, "CallDebugger", #ZC_Rules_IndYellow)																; [ZC-LintUnder]
			EndIf

			; [ZC-DebugStr] added 28/11/2026 - 15. Debug "text" + (a / b): Zeb's rule is Str(a / b)
			If sFirst = "debug"
				sDebugMaths = sZC_Rules_DebugMaths(sCode)

				If sDebugMaths <> ""
					ZC_Rules_Note(sNote(), iLine, "[Risk] PureBasic won't compile this - a bracket can't be joined to the text: " + sDebugMaths + " -> consider Str" + sDebugMaths)	; [ZC-DebugRisk] (was [Style] "Debug has maths in brackets joined to the text: ")
					ZC_Rules_Under(stUnder(), iLine, sDebugMaths, #ZC_Rules_IndRed)		; [ZC-DebugRisk]
				EndIf

			EndIf

			; [ZC-Lint] 10. - 12. speed hints inside a loop
			; [ZC-SpeedWorth] changed 29/11/2026 - kept until the loops end (ZC_Rules_SpeedNote): their size decides the level, or no note
			If sLineChain <> ""	; (was iLoop > 0 Or a loop opened on this line - a loop opened and used on one line still counts)

				If FindString(LCase(sCode), "dialoggadget(")
					ZC_Rules_SpeedNote(stSpeed(), iLine, "dialog", sLineChain, "DialogGadget() in a loop", " looks the gadget up by its name on every pass - look it up once before the loop")	; [ZC-SpeedWorth] (was ZC_Rules_Note "[Speed] ...")
				EndIf

				If ExamineRegularExpression(iRePeek, sCode) And NextRegularExpressionMatch(iRePeek)
					; [ZC-LintPreview] changed 26/11/2026 - the pointer type that matches the Peek / Poke (was always *p.Word\w)
					sText = Trim(RemoveString(RegularExpressionMatchString(iRePeek), "("))

					Select UCase(Right(sText, 1))
						Case "B"	: sKind = "*p.Byte\b"
						Case "A"	: sKind = "*p.Ascii\a"
						Case "C"	: sKind = "*p.Character\c"
						Case "W"	: sKind = "*p.Word\w"
						Case "U"	: sKind = "*p.Unicode\u"
						Case "L"	: sKind = "*p.Long\l"
						Case "Q"	: sKind = "*p.Quad\q"
						Case "I"	: sKind = "*p.Integer\i"
						Case "F"	: sKind = "*p.Float\f"
						Case "D"	: sKind = "*p.Double\d"
						Default		: sKind = "*p.Character\c"
					EndSelect

					ZC_Rules_SpeedNote(stSpeed(), iLine, "peek|" + LCase(sText), sLineChain, sText + "() in a loop", " is a function call on every pass - a typed pointer (" + sKind + " = ...) is a single instruction")	; [ZC-SpeedWorth] (was ZC_Rules_Note "[Speed] ...")
				EndIf

				If ExamineRegularExpression(iReStrAdd, sCode) And NextRegularExpressionMatch(iReStrAdd)
					sText = RegularExpressionGroup(iReStrAdd, 1)

					If FindString(sFresh, "|" + LCase(sText) + "|")
						; [ZC-FreshStr] set afresh earlier in this loop - not built up (no note)
					ElseIf Right(sText, 1) = "$" Or (Left(sText, 1) = "s" And Mid(sText, 2, 1) >= "A" And Mid(sText, 2, 1) <= "Z") Or (Left(sText, 2) = "gs" And Mid(sText, 3, 1) >= "A" And Mid(sText, 3, 1) <= "Z")	; [ZC-FreshStr] ElseIf (was If)
						ZC_Rules_SpeedNote(stSpeed(), iLine, "add|" + LCase(sText), sLineChain, sText + " is built up with + in a loop", " - each + copies the whole string again (for big loops collect the parts and join them once)")	; [ZC-SpeedWorth] (was ZC_Rules_Note "[Speed] ...")
					EndIf

				EndIf

			EndIf

			; [ZC-SpeedWorth] out of every loop: the kept notes get their level (small loops: none)
			If sLoopChain = "" And ListSize(stSpeed()) > 0
				ZC_Rules_SpeedFlush(sNote(), stSpeed(), iLoopClass(), sLoopWhat())
			EndIf

			; 4. tabs, not spaces
			If bOwn And Left(sLine, 1) = " " And Trim(sLine) <> ""
				; [ZC-TabsAll] counted - the notes are made after the last line (one for the file, or one each if only a few)
				AddElement(iSpaceLine())
				iSpaceLine() = iLine
				iSpaceLines + 1

				If iSpaceFirst < 0
					iSpaceFirst = iLine
				EndIf

			EndIf

			; 1. + 2. a procedure: its prefix, its name and its parameters
			If ExamineRegularExpression(iReProc, sCode) And NextRegularExpressionMatch(iReProc)
				sText = sZC_Rules_Prefix(RemoveString(RegularExpressionGroup(iReProc, 2), "*"), RegularExpressionGroup(iReProc, 1))

				If sText <> ""
					ZC_Rules_Note(sNote(), iLine, "[Style] " + sText)
					ZC_Rules_Under(stUnder(), iLine, RemoveString(RegularExpressionGroup(iReProc, 2), "*"), #ZC_Rules_IndGreen)	; [ZC-LintFull] underlined too
				EndIf

				; [ZC-LintUnused] 14. noted: is it used anywhere, once the file is read? (ProcedureDLL / ProcedureCDLL are exports: not noted)
				If sFirst = "procedure" Or sFirst = "procedurec"
					AddElement(stProc())
					stProc()\sName	= RemoveString(RemoveString(RegularExpressionGroup(iReProc, 2), "*"), "$")
					stProc()\iLine	= iLine
				EndIf

				sKind = sZC_Rules_Clash(RegularExpressionGroup(iReProc, 2), #False)

				If sKind <> ""
					ZC_Rules_Note(sNote(), iLine, "[Clash] the procedure " + RegularExpressionGroup(iReProc, 2) + "() uses the same name as " + sKind)	; [ZC-LintTags] (was "[Danger] the procedure name ... is ")
					ZC_Rules_Under(stUnder(), iLine, RegularExpressionGroup(iReProc, 2), #ZC_Rules_IndAmber)															; [ZC-LintUnder]
				EndIf

				ClearList(sName())
				ZC_Rules_SplitNames(ReplaceString(ReplaceString(ReplaceString(RegularExpressionGroup(iReProc, 3), "List ", "", #PB_String_NoCase), "Map ", "", #PB_String_NoCase), "Array ", "", #PB_String_NoCase), sName())

				ForEach sName()
					sKind = sZC_Rules_Clash(sName(), #False)

					If sKind <> ""
						sFull = sZC_Rules_ParamFull(RegularExpressionGroup(iReProc, 3), sName())							; [ZC-LintUnder] in full: List Map.s()
						ZC_Rules_Note(sNote(), iLine, "[Clash] the parameter " + sFull + " uses the same name as " + sKind)	; [ZC-LintTags] (was "[Danger] the parameter ... is ")
						ZC_Rules_Under(stUnder(), iLine, sFull, #ZC_Rules_IndAmber)														; [ZC-LintUnder]
					EndIf

				Next

			EndIf

			; 2. declared variables
			If ExamineRegularExpression(iReDecl, sCode) And NextRegularExpressionMatch(iReDecl)
				ClearList(sName())
				ZC_Rules_SplitNames(RegularExpressionGroup(iReDecl, 3), sName())	; [ZC-Lint] group 3 (was 1)

				ForEach sName()
					sKind = sZC_Rules_Clash(sName(), #False)

					If sKind <> ""
						ZC_Rules_Note(sNote(), iLine, "[Clash] " + sName() + " uses the same name as " + sKind)	; [ZC-LintTags] (was "[Danger] the name ... is ")
						ZC_Rules_Under(stUnder(), iLine, sName(), #ZC_Rules_IndAmber)										; [ZC-LintUnder]
					EndIf

				Next

			EndIf

			; [ZC-LintPtrDef] 13. "Protected.i *p, x": the keyword's type goes to the pointers too - PureBasic stops there
			If ExamineRegularExpression(iReDecl, sCode) And NextRegularExpressionMatch(iReDecl)
				sDefault = LCase(RegularExpressionGroup(iReDecl, 2))

				If sDefault <> "" And FindString("|b|a|c|w|u|l|i|q|f|d|s|", "|" + sDefault + "|") And LCase(RegularExpressionGroup(iReDecl, 1)) <> "shared"
					ClearList(stPtrVar())
					ZC_Rules_SplitDecl(RegularExpressionGroup(iReDecl, 3), stPtrVar())		; [ZC-LintPtrDef2] with their own types

					ForEach stPtrVar()

						If Left(stPtrVar()\sName, 1) = "*" And stPtrVar()\sType = ""		; [ZC-LintPtrDef2] *p.Integer has its own type: fine
							ZC_Rules_Under(stUnder(), iLine, RegularExpressionGroup(iReDecl, 1) + "." + RegularExpressionGroup(iReDecl, 2), #ZC_Rules_IndRed)	; [ZC-LintUnder]
							ZC_Rules_Note(sNote(), iLine, "[Risk] " + RegularExpressionGroup(iReDecl, 1) + "." + RegularExpressionGroup(iReDecl, 2) + " gives ." + RegularExpressionGroup(iReDecl, 2) + " to the pointers on this line too (" + stPtrVar()\sName + ") - PureBasic stops: " + #DQUOTE$ + "Native types can't be used with pointers" + #DQUOTE$ + ". Take the type off the keyword and put it on the other names (the Code Styler does it)")	; [ZC-LintTags] [Risk] (was [Danger])
							Break
						EndIf

					Next

				EndIf

			EndIf

			; [ZC-Lint] 6. + 8. the declared variables: their prefix now, whether they're used once the file is read
			If ExamineRegularExpression(iReDecl, sCode) And NextRegularExpressionMatch(iReDecl)
				sKey     = LCase(RegularExpressionGroup(iReDecl, 1))
				sDefault = LCase(RegularExpressionGroup(iReDecl, 2))
				iIndex   = ListSize(stVar())
				ZC_Rules_SplitDecl(RegularExpressionGroup(iReDecl, 3), stVar())

				If SelectElement(stVar(), iIndex)	; the ones just added

					Repeat

						If stVar()\sType = ""
							stVar()\sType = sDefault
						EndIf

						stVar()\iLine    = iLine
						stVar()\sKeyword = sKey

						If bInProc And (sKey = "protected" Or sKey = "static")
							stVar()\sScope = "p" + Str(iProc) + ":"
						ElseIf bInProc = #False And sKey = "define"
							stVar()\sScope = "f:"
						EndIf

						If sKey <> "shared"
							sText = sZC_Rules_VarPrefix(stVar()\sName, stVar()\sType, sKey, stVar()\sKind)	; [ZC-LintFull] + its kind

							If sText <> ""
								ZC_Rules_Note(sNote(), iLine, sText)
								ZC_Rules_Under(stUnder(), iLine, stVar()\sName, #ZC_Rules_IndGreen)						; [ZC-LintFull] underlined too
							EndIf

						EndIf

					Until NextElement(stVar()) = 0

				EndIf

			EndIf

			; 2. a constant made here
			If ExamineRegularExpression(iReConst, sCode) And NextRegularExpressionMatch(iReConst)
				sKind = sZC_Rules_Clash(RegularExpressionGroup(iReConst, 1), #True)

				; [ZC-ConstRes] changed 26/11/2026 - PureBasic already has it: the compiler only lets the line stay when the value is the
				; same (a different value stops it), so the line does nothing - an [Advisory], as the official IDE's "already defined"
				; (was "[Clash] the constant #X uses the same name as PureBasic's constant #X", underlined orange)
				If sKind <> ""
					ZC_Rules_Note(sNote(), iLine, "[Advisory] #" + RegularExpressionGroup(iReConst, 1) + ": constant already defined in the residents")
					ZC_Rules_Under(stUnder(), iLine, "#" + RegularExpressionGroup(iReConst, 1), #ZC_Rules_IndYellow)
				EndIf

			EndIf

			; 3. what is made here (checked once the whole file is read)
			If ExamineRegularExpression(iReNew, sCode)

				While NextRegularExpressionMatch(iReNew)

					If LCase(RegularExpressionGroup(iReNew, 1)) = "dim" And FindString(LCase(sCode), "static")
						Continue										; a Static array lives as long as the program: not freed
					EndIf

					AddElement(stMade())
					stMade()\iLine	= iLine
					stMade()\iProc	= iWhere		; [ZC-Cleanup]
					stMade()\sFree	= sZC_Rules_Freer(stMade()\sMade)
					stMade()\sWhat	= RegularExpressionGroup(iReNew, 2) + "()"
				Wend

			EndIf

			If ExamineRegularExpression(iReAssign, sCode)

				While NextRegularExpressionMatch(iReAssign)
					AddElement(stMade())
					stMade()\iLine	= iLine
					stMade()\iProc	= iWhere		; [ZC-Cleanup]
					stMade()\sFree	= sZC_Rules_Freer(stMade()\sMade)
					stMade()\sWhat	= RegularExpressionGroup(iReAssign, 1)
				Wend

			EndIf

			If ExamineRegularExpression(iReConstId, sCode)

				While NextRegularExpressionMatch(iReConstId)

					If LCase(RegularExpressionGroup(iReConstId, 2)) <> "#pb_any"
						AddElement(stMade())
						stMade()\iLine	= iLine
						stMade()\iProc	= iWhere		; [ZC-Cleanup]
						stMade()\sFree	= sZC_Rules_Freer(stMade()\sMade)
						stMade()\sWhat	= RegularExpressionGroup(iReConstId, 2)
					EndIf

				Wend

			EndIf

		Next

		; [ZC-SpeedWorth] a loop left open at the end of the file: its notes too
		If ListSize(stSpeed()) > 0
			ZC_Rules_SpeedFlush(sNote(), stSpeed(), iLoopClass(), sLoopWhat())
		EndIf

		; [ZC-Lint] 6. used again? (its own declaration is one of the counted uses)
		ForEach stVar()

			If stVar()\sScope <> ""
				sKey = stVar()\sScope + LCase(RemoveString(RemoveString(stVar()\sName, "*"), "$"))

				If FindMapElement(iUse(), sKey) = 0 Or iUse() <= 1
					ZC_Rules_Note(sNote(), stVar()\iLine, "[Style] " + sZC_Rules_VarShow(stVar()\sName, "", stVar()\sKind, "") + " is declared but never used")	; [ZC-LintFull] a list shown as one: List Lab$() (was the bare name)
					ZC_Rules_Under(stUnder(), stVar()\iLine, stVar()\sName, #ZC_Rules_IndGreen)																				; [ZC-LintFull]
					ZC_Rules_Under(stUnder(), stVar()\iLine, stVar()\sName, #ZC_Rules_IndDim)																				; [ZC-LintDim] greyed out too
				EndIf

			EndIf

		Next

		; [ZC-LintUnused] 14. a procedure never called or used: its own line and its Declare lines aren't uses (a call from
		; inside itself is counted as one); @Name() for a thread, a callback or BindEvent() is a use; a name only in a
		; DeclareModule block is used from outside the module, so it isn't noted
		ForEach stProc()
			sKey = LCase(stProc()\sName)

			If FindMapElement(bPublic(), sKey)
				Continue
			EndIf

			iUses = 0

			If FindMapElement(iUse(), "f:" + sKey)
				iUses = iUse()
			EndIf

			If FindMapElement(iDeclared(), sKey)
				iUses - iDeclared()
			EndIf

			If iUses <= 1
				bUnused(sKey) = #True
			EndIf

		Next

		; ... and not in the other open files, the project's files or the included ones either
		If MapSize(bUnused())
			ZC_Rules_UsedElsewhere(bUnused(), sIncludes())

			ForEach stProc()

				If FindMapElement(bUnused(), LCase(stProc()\sName))
					ZC_Rules_Under(stUnder(), stProc()\iLine, stProc()\sName, #ZC_Rules_IndGreen)	; [ZC-LintFull] underlined too

					; [ZC-LintDim] the whole procedure greyed out, to its EndProcedure
					iDimEnd = stProc()\iLine

					For iDimAt = stProc()\iLine + 1 To SendEditorMessage(#SCI_GETLINECOUNT) - 1

						If LCase(Left(Trim(ReplaceString(sZC_Rules_Code(GetLine(iDimAt)), #TAB$, " ")), 12)) = "endprocedure"
							iDimEnd = iDimAt
							Break
						EndIf

					Next

					ZC_Rules_Under(stUnder(), stProc()\iLine, Chr(1) + Str(iDimEnd), #ZC_Rules_IndDim)
					ZC_Rules_Note(sNote(), stProc()\iLine, "[Style] " + stProc()\sName + "() is never called or used - not in this file, the other open files, the project's (or this folder's) files or the files this one includes (; lint-ok on this line if another file uses it)")
				EndIf

			Next

		EndIf

		; 3. is each one freed somewhere in this file?  FreeImage(iImg) / FreeList(sNames())
		ForEach stMade()
			sWhat = LCase(stMade()\sFree + "(" + RemoveString(RemoveString(stMade()\sWhat, " "), #TAB$) + ")")

			If stMade()\sFree <> "" And FindMapElement(bFreed(), sWhat) = 0
				ZC_Rules_Note(sNote(), stMade()\iLine, "[Leak] " + stMade()\sMade + " " + stMade()\sWhat + " - no " + stMade()\sFree + "(" + stMade()\sWhat + ") in this file" + #ZC_Rules_CleanTip$)	; [ZC-LintTags] (was [Danger])
				ZC_Rules_Under(stUnder(), stMade()\iLine, stMade()\sWhat, #ZC_Rules_IndRed)																									; [ZC-LintUnder]

				If FindString(LCase(RemoveString(RemoveString(GetLine(stMade()\iLine), " "), #TAB$)), ";lint-ok") = 0	; [ZC-Cleanup] (a silenced line is not handed over)
					AddElement(gstZCCleanMade())
					CopyStructure(@stMade(), @gstZCCleanMade(), ZC_RulesMade)
				EndIf

			EndIf

		Next

	EndIf

	; free the regular expressions (each one that was made)
	If iReProc		: FreeRegularExpression(iReProc)	: EndIf
	If iReDecl		: FreeRegularExpression(iReDecl)	: EndIf
	If iReConst		: FreeRegularExpression(iReConst)	: EndIf
	If iReNew		: FreeRegularExpression(iReNew)		: EndIf
	If iReAssign	: FreeRegularExpression(iReAssign)	: EndIf
	If iReConstId	: FreeRegularExpression(iReConstId)	: EndIf
	If iReFree		: FreeRegularExpression(iReFree)	: EndIf
	If iReWord		: FreeRegularExpression(iReWord)	: EndIf	; [ZC-Lint]
	If iRePeek		: FreeRegularExpression(iRePeek)	: EndIf	; [ZC-Lint]
	If iReStrAdd	: FreeRegularExpression(iReStrAdd)	: EndIf	; [ZC-Lint]
	If iReAsmData	: FreeRegularExpression(iReAsmData)	: EndIf	; [ZC-LintAsmData]
	If iReAsmLabel	: FreeRegularExpression(iReAsmLabel)	: EndIf
	If iReAsmJump	: FreeRegularExpression(iReAsmJump)	: EndIf
	If iRePbJump	: FreeRegularExpression(iRePbJump)	: EndIf
	If iReDeclare	: FreeRegularExpression(iReDeclare)	: EndIf	; [ZC-LintUnused]
	If iReInclude	: FreeRegularExpression(iReInclude)	: EndIf
	If giZCRulesReBig	: FreeRegularExpression(giZCRulesReBig)	: giZCRulesReBig = 0	: EndIf	; [ZC-SpeedWorth]

	; show them: the old marks and notes go, the new ones go on
	ZC_Rules_ClearMarks()	; [ZC-Lint] all three levels
	ZC_Rules_BulbDefine(#ZC_Rules_Marker, #ZC_Rules_Red)		; [ZC-Bulb] a light bulb per level (was SCI_MARKERDEFINE ... #ZC_Rules_MarkArrow - the colours below stay for the minimap)
	SendEditorMessage(#SCI_MARKERSETFORE, #ZC_Rules_Marker,			#ZC_Rules_Red)
	SendEditorMessage(#SCI_MARKERSETBACK, #ZC_Rules_Marker,			#ZC_Rules_Red)
	ZC_Rules_BulbDefine(#ZC_Rules_MarkerStyle, #ZC_Rules_Amber)	; [ZC-Bulb]
	SendEditorMessage(#SCI_MARKERSETFORE, #ZC_Rules_MarkerStyle,	#ZC_Rules_Amber)
	SendEditorMessage(#SCI_MARKERSETBACK, #ZC_Rules_MarkerStyle,	#ZC_Rules_Amber)
	ZC_Rules_BulbDefine(#ZC_Rules_MarkerSpeed, #ZC_Rules_Blue)	; [ZC-Bulb]
	SendEditorMessage(#SCI_MARKERSETFORE, #ZC_Rules_MarkerSpeed,	#ZC_Rules_Blue)
	SendEditorMessage(#SCI_MARKERSETBACK, #ZC_Rules_MarkerSpeed,	#ZC_Rules_Blue)
	ZC_Rules_BulbDefine(#ZC_Rules_MarkerMaybe, #ZC_Rules_Teal)		; [ZC-SpeedWorth] [Speed?] - unsure it is worth it
	SendEditorMessage(#SCI_MARKERSETFORE, #ZC_Rules_MarkerMaybe,	#ZC_Rules_Teal)
	SendEditorMessage(#SCI_MARKERSETBACK, #ZC_Rules_MarkerMaybe,	#ZC_Rules_Teal)
	SendEditorMessage(#SCI_STYLESETFORE,  #ZC_Rules_StyleMaybe,		#ZC_Rules_Teal)		; [ZC-SpeedWorth]
	SendEditorMessage(#SCI_STYLESETBACK,  #ZC_Rules_StyleMaybe,		Colors(#COLOR_GlobalBackground)\DisplayValue)
	SendEditorMessage(#SCI_STYLESETITALIC, #ZC_Rules_StyleMaybe,	#True)
	SendEditorMessage(#SCI_STYLESETFORE,  #ZC_Rules_Style,			#ZC_Rules_Red)
	SendEditorMessage(#SCI_STYLESETFORE,  #ZC_Rules_StyleStyle,		#ZC_Rules_TagOrange)	; [ZC-LintColours] now [Clash] (was amber)
	SendEditorMessage(#SCI_STYLESETFORE,  #ZC_Rules_StyleAdvisory,	#ZC_Rules_TagYellow)	; [ZC-LintColours]
	SendEditorMessage(#SCI_STYLESETFORE,  #ZC_Rules_StyleGreen,		#ZC_Rules_TagGreen)
	SendEditorMessage(#SCI_STYLESETBACK,  #ZC_Rules_StyleAdvisory,	Colors(#COLOR_GlobalBackground)\DisplayValue)
	SendEditorMessage(#SCI_STYLESETBACK,  #ZC_Rules_StyleGreen,		Colors(#COLOR_GlobalBackground)\DisplayValue)
	SendEditorMessage(#SCI_STYLESETITALIC, #ZC_Rules_StyleAdvisory,	#True)
	SendEditorMessage(#SCI_STYLESETITALIC, #ZC_Rules_StyleGreen,	#True)
	SendEditorMessage(#SCI_STYLESETFORE,  #ZC_Rules_StyleSpeed,		#ZC_Rules_Blue)
	SendEditorMessage(#SCI_STYLESETBACK,  #ZC_Rules_Style,			Colors(#COLOR_GlobalBackground)\DisplayValue)
	SendEditorMessage(#SCI_STYLESETBACK,  #ZC_Rules_StyleStyle,		Colors(#COLOR_GlobalBackground)\DisplayValue)
	SendEditorMessage(#SCI_STYLESETBACK,  #ZC_Rules_StyleSpeed,		Colors(#COLOR_GlobalBackground)\DisplayValue)
	SendEditorMessage(#SCI_STYLESETITALIC, #ZC_Rules_Style,			#True)
	SendEditorMessage(#SCI_STYLESETITALIC, #ZC_Rules_StyleStyle,	#True)
	SendEditorMessage(#SCI_STYLESETITALIC, #ZC_Rules_StyleSpeed,	#True)
	SendEditorMessage(#SCI_ANNOTATIONSETVISIBLE, #ZC_Rules_Boxed)
	SendEditorMessage(#SCI_INDICSETSTYLE,	#ZC_Rules_IndRed,	#ZC_Rules_IndThick)		; [ZC-LintUnder] the two underlines
	SendEditorMessage(#SCI_INDICSETFORE,	#ZC_Rules_IndRed,	#ZC_Rules_Red)
	SendEditorMessage(#SCI_INDICSETSTYLE,	#ZC_Rules_IndAmber,	#ZC_Rules_IndThick)
	SendEditorMessage(#SCI_INDICSETFORE,	#ZC_Rules_IndAmber,	#ZC_Rules_TagOrange)	; [ZC-LintColours] (was amber)
	SendEditorMessage(#SCI_INDICSETSTYLE,	#ZC_Rules_IndYellow,	#ZC_Rules_IndThick)		; [ZC-LintColours]
	SendEditorMessage(#SCI_INDICSETFORE,	#ZC_Rules_IndYellow,	#ZC_Rules_TagYellow)
	SendEditorMessage(#SCI_INDICSETSTYLE,	#ZC_Rules_IndGreen,		#ZC_Rules_IndThick)
	SendEditorMessage(#SCI_INDICSETFORE,	#ZC_Rules_IndGreen,		#ZC_Rules_TagGreen)
	SendEditorMessage(#SCI_INDICSETSTYLE,	#ZC_Rules_IndDim,		#ZC_Rules_IndTextFore)	; [ZC-LintDim] unused code: its text grey
	SendEditorMessage(#SCI_INDICSETFORE,	#ZC_Rules_IndDim,		#ZC_Rules_DimGrey)

	; [ZC-TabsAll] added 28/11/2026 - 4. tabs, not spaces: a few lines get a note each, many get one note for the file
	If iSpaceLines > #ZC_Rules_SpaceMany
		ZC_Rules_Note(sNote(), iSpaceFirst, "[Style] " + Str(iSpaceLines) + " lines are indented with spaces - use tabs (this is the first of them)")
	Else

		ForEach iSpaceLine()
			ZC_Rules_Note(sNote(), iSpaceLine(), "[Style] indented with spaces - use tabs")
		Next

	EndIf

	FreeList(iSpaceLine())	; cleanup

	ForEach sNote()

		If iCount >= #ZC_Rules_MaxNotes
			Break
		EndIf

		iLine = Val(MapKey(sNote()))

		If FindString(LCase(RemoveString(GetLine(iLine), " ")), ";lint-ok")	; [ZC-Lint] this line is silenced
			Continue
		EndIf

		; [ZC-Lint] the most serious note on the line picks its arrow; each note line keeps its own colour
		iTop  = 0
		iByte = 0
		bMaybeOnly = #True		; [ZC-SpeedWorth] only [Speed?] notes on the line: the teal bulb
		*Styles = AllocateMemory(StringByteLength(sNote(), #PB_UTF8) + 1)

		For iIndex = 1 To CountString(sNote(), #LF$) + 1
			sText  = StringField(sNote(), iIndex, #LF$)
			iLevel = iZC_Rules_Level(sText)

			If iLevel > iTop
				iTop = iLevel
			EndIf

			Select iLevel
				Case 3	: iRules  + 1	: iStyle = #ZC_Rules_Style
				Case 2	: iLints  + 1	: iStyle = #ZC_Rules_StyleStyle
				Default	: iSpeeds + 1	: iStyle = #ZC_Rules_StyleSpeed
			EndSelect

			Select StringField(sText, 1, "]")	; [ZC-LintColours] the amber ones each in their own colour
				Case "[Advisory"	: iStyle = #ZC_Rules_StyleAdvisory
				Case "[Style"		: iStyle = #ZC_Rules_StyleGreen
				Case "[Speed?"		: iStyle = #ZC_Rules_StyleMaybe	: iMaybes + 1	: iSpeeds - 1	; [ZC-SpeedWorth] counted on their own
			EndSelect

			If StringField(sText, 1, "]") <> "[Speed?"	; [ZC-SpeedWorth]
				bMaybeOnly = #False
			EndIf

			If *Styles
				iLen = StringByteLength(sText, #PB_UTF8)

				If iIndex > 1	; the line feed between notes
					iLen + 1
				EndIf

				FillMemory(*Styles + iByte, iLen, iStyle, #PB_Ascii)
				iByte + iLen
			EndIf

		Next

		Select iTop
			Case 3	: SendEditorMessage(#SCI_MARKERADD, iLine, #ZC_Rules_Marker)
			Case 2	: SendEditorMessage(#SCI_MARKERADD, iLine, #ZC_Rules_MarkerStyle)
			Default

				If bMaybeOnly	; [ZC-SpeedWorth] the teal bulb
					SendEditorMessage(#SCI_MARKERADD, iLine, #ZC_Rules_MarkerMaybe)
				Else
					SendEditorMessage(#SCI_MARKERADD, iLine, #ZC_Rules_MarkerSpeed)
				EndIf

		EndSelect

		SendEditorMessage(#SCI_ANNOTATIONSETTEXT, iLine, ToUTF8(sNote()))	; [ZC-Lint] each note carries its own tag now (was "[Rules] " added here)

		If *Styles
			SendEditorMessage(#SCI_ANNOTATIONSETSTYLES, iLine, *Styles)
			FreeMemory(*Styles)	; cleanup
		Else
			SendEditorMessage(#SCI_ANNOTATIONSETSTYLE, iLine, #ZC_Rules_Style)
		EndIf

		ForEach stUnder()	; [ZC-LintUnder] what this line's notes are about

			If stUnder()\iLine = iLine
				ZC_Rules_DrawUnder(iLine, stUnder()\sWhat, stUnder()\iInd)
			EndIf

		Next

		AddElement(iShown())	; [ZC-FoldNotes] its fold lines get the grey bulb after this loop
		iShown() = iLine
		iCount + 1
	Next

	; [ZC-FoldNotes] added 28/11/2026 - a fold line (Procedure, Macro, ;{ ...) with notes in its block gets a grey bulb when it
	; has none of its own: folded, those notes are hidden. Ctrl+. or a click there lists them (ZC_QuickFix.pb)
	ForEach iShown()
		iParent = SendEditorMessage(#SCI_GETFOLDPARENT, iShown())

		While iParent >= 0 And iParent < iShown()
			bInside(Str(iParent)) = #True
			iParent = SendEditorMessage(#SCI_GETFOLDPARENT, iParent)
		Wend

	Next

	If MapSize(bInside())
		ZC_Rules_BulbDefine(#ZC_Rules_MarkerInside, #ZC_Rules_Inside)

		ForEach bInside()

			If FindMapElement(sNote(), MapKey(bInside())) = 0	; its own notes: its own bulb (the menu lists both)
				SendEditorMessage(#SCI_MARKERADD, Val(MapKey(bInside())), #ZC_Rules_MarkerInside)
			EndIf

		Next

	EndIf


	If iCount And gbZCCleanGather = #False	; [ZC-Lint] + how many of each kind  [ZC-Cleanup] not while the Garbage Cleaner reads the file

		If iRules				; [ZC-StatusColour] the message in the colour of the most serious level found
			giZCStatusColour = #ZC_Rules_Red
		ElseIf iLints
			giZCStatusColour = #ZC_Rules_Amber
		ElseIf iSpeeds = 0 And iMaybes	; [ZC-SpeedWorth] only unsure ones
			giZCStatusColour = #ZC_Rules_Teal
		Else
			giZCStatusColour = #ZC_Rules_Blue
		EndIf

		ChangeStatus(gsZCRulesHow + " - Linter v" + #ZC_Ver_Rules$ + ": " + Str(iCount) + " line(s) to look at - " + Str(iRules) + " Leak / Risk (red), " + Str(iLints) + " Clash / Advisory / Style (amber), " + Str(iSpeeds) + " Speed (blue), " + Str(iMaybes) + " Speed? (teal: unsure it's worth it)", 6000)	; [ZC-SpeedWorth] + Speed?	; [ZC-LintTags] (was Danger / Style / Warning)	; [ZC-Lint] named Linter (was "Rules check ")
	EndIf

	FreeMap(sNote())
	FreeList(sName())
	FreeList(stMade())
	FreeMap(bFreed())
	FreeList(stPtrVar())	; [ZC-LintPtrDef2]
	FreeMap(bJumpTo())		; [ZC-LintAsmData]
	FreeList(stVar())	; [ZC-Lint]
	FreeMap(iUse())		; [ZC-Lint]
	FreeList(stProc())		; [ZC-LintUnused]
	FreeList(stUnder())		; [ZC-LintUnder]
	FreeMap(iDeclared())
	FreeMap(bPublic())
	FreeMap(bUnused())
	FreeList(sIncludes())
	FreeList(iShown())		; [ZC-FoldNotes]
	FreeMap(bInside())
	FreeList(stSpeed())		; [ZC-SpeedWorth]
	FreeMap(iLoopClass())
	FreeMap(sLoopWhat())
EndProcedure

; [ZC-LintKey] added 24/11/2026 - Tools > Run Linter (Ctrl+Alt+L): the active source checked now, without saving it,
; and the Linter tab brought forward. It runs even when the on-save check is switched off in the Preferences (you
; asked for it); the switch is put back straight after.
Procedure ZC_Rules_RunNow()
	Protected iWasOn.i = iZCRules
	Protected qZCLintT.q		; [ZC-FastCode]

	If *ActiveSource = 0 Or *ActiveSource = *ProjectInfo Or *ActiveSource\IsCode = 0
		ProcedureReturn
	EndIf

	iZCRules	= 1
	gsZCRulesHow	= "Checked"
	qZCLintT	= ElapsedMilliseconds()		; [ZC-FastCode] timed (debug build: the log)
	ZC_Rules_Check()
	ZC_DebugTime("Linter", "ZC_Rules_Check " + GetFilePart(*ActiveSource\FileName$), qZCLintT, 0)
	gsZCRulesHow	= "Saved"
	iZCRules	= iWasOn
	ZC_LintView_Refresh(#True)

	CompilerIf #ZC_Navigate	; [ZC-Lens] added 25/11/2026 - the procedures' use counts brought up to date too
		ZC_Nav_Lens()
	CompilerEndIf

	CompilerIf #ZC_LogTabs

		If IsGadget(#GADGET_ZCLogTabs)
			SetGadgetState(#GADGET_ZCLogTabs, #ZC_LogTab_Linter)
			giZCLogTab = #ZC_LogTab_Linter
		EndIf

	CompilerEndIf

EndProcedure
