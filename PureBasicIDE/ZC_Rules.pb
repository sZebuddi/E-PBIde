; --------------------------------------------------------------------------------------------
;  [ZC-Licence] Copyright (c) 2026 Zeb (github.com/sZebuddi). Written by Zeb & Claude.
;  Part of an unofficial modified PureBasic IDE. Licensed under the GNU GPL v3 -
;  see LICENSE in the project root. Not made or supported by Fantaisie Software.
;  [ZC-Credit] Extra term (GPL v3 s.7b): keep the Zeb & Claude credit - see ZC-NOTICE.txt.
; --------------------------------------------------------------------------------------------
;  [ZC-Rules] New file - added by Zeb & Claude, 2026-11-15
;  Last updated : 23/12/2026 UK   (version 49 [ZC-LintFolder] a folder with many sources: dates from one listing, files read a little at a time, no more freeze on save);  23/12/2026 UK   (version 48 [ZC-LeakOwn] no [Leak] for what is kept or freed another way: a constant number, a field, a Global / Static, given to a gadget / thread / other procedure, ReAllocateMemory, a second name, #PB_All; [ZC-LintListLoop] 18. NewList in a loop; [ZC-LintParamLines] 17. parameters over several lines);  22/12/2026 UK   (version 47 [ZC-LintFred] no [Leak] for lists, maps and arrays (PureBasic frees them), for things made with a constant number (made again = the old one freed), or for ones made once in the main code - Fred on the forum);  18/12/2026 UK   (version 46 [ZC-LintUndecl] rule 17: "sKey.s = ..." with EnableExplicit on (also from the including file) and no declaration - PureBasic won't compile it; rule 5 not noted when the including file switches EnableExplicit on);  10/12/2026 UK   (version 45[ZC-GcPartly] what is freed but not always is handed to the Garbage Cleaner);  10/12/2026 UK   (version 44 [ZC-LintDollar] URL and url$ noted: two different variables);  10/12/2026 UK   (version 43 [ZC-Progress] the progress bar; [ZC-NoLintStatus] no counts on the status bar);  10/12/2026 UK   (version 42 [ZC-LintAudit] the faults the Everything test found: leaks behind "If x = 0 : ProcedureReturn : EndIf", one-line procedures, declarations over two lines, names used only in inline assembler / a macro, no clash with structures, loop sizes (constants, counting down), strings with no s prefix, safer suggested names);  10/12/2026 UK   (version 41 [ZC-LintSafeName] no new name suggested for one used in inline assembler (v_Name), and never one already in use there - Url.s beside sUrl -> sUrl2);  10/12/2026 UK   (version 40 [ZC-RiskWords] the unchecked-result note says "X() returns 0 when it fails" (was "it is 0 when X() fails"));  09/12/2026 UK   (version 39 [ZC-ModernStatus5] the status message counts Risk apart from Leak);  09/12/2026 UK   (version 38 [ZC-LeakScope] a NewList / NewMap / Dim in a procedure is local (no [Leak]); a Free only inside a narrower If / Select, or after an early ProcedureReturn, is a [Leak]; [ZC-RiskNull] a result that can be 0 used before any check is a [Risk]);  09/12/2026 UK   (version 37 [ZC-ModernStatus4] the short status message counts Clash, Advisory and Style apart);  09/12/2026 UK   (version 36 [ZC-LintStale] editing: the notes stay, grey, the edited line's own go; the next check makes them new);  09/12/2026 UK   (version 35 [ZC-LintStructCase] a container note keeps the structure as written ("URLListEntry"); [ZC-LintClashFirst] no [Style] prefix note for a name that has a [Clash] note on the same line);  09/12/2026 UK   (version 34 [ZC-LintContName] a container's suggested name drops an old ll_/arr_/mp_ and a type letter ("gll_UrlLinks", was "gll_SUrlLinks"); [ZC-LintOneLetter] one-letter For counters get no note, other one-letter names a "give it a real name" note);  09/12/2026 UK   ([ZC-ModernStatus2] modern look: short status message "Linter: 3 Leak · 6 Clash · 0 Speed");  08/12/2026 UK   ([ZC-LintTestFix] parameters get the prefix / camelCase check; no [Clash] with interface names; a procedure's own Protected list / map / array is no leak, a returned local is the caller's, a local is only freed in its own procedure; a For loop's size read past tabs before a comment)
;  Earlier      : 07/12/2026 UK   ([ZC-LintSize] notes under the lines 1 pt smaller than the code; [ZC-LeakFix] rule 3: what made each thing (CreateImage, AllocateMemory, NewList ...) was never filled in, so no Free was ever looked for - no [Leak] notes, and the Garbage Cleaner always found nothing);  05/12/2026 20:30 UK   ([ZC-Freeze] its checks note their step for the freeze recorder);  04/12/2026 12:30 UK   (version 29 [ZC-LintPause] also checks when typing pauses (Preferences: Off / 1 / 2 / 3 / 5 s) - [ZC-LintHold] the
;                 cursor's line keeps its notes until the cursor has been off it for a second -
;                 the file you are typing in, only after a change; the notes list keeps its place);  29/11/2026 11:45 UK   (version 28 [ZC-SpeedShort] a [Speed?] note short: the reason first, no long tail - it ran off the screen);  29/11/2026 00:55 UK   (version 28 [ZC-SpeedWorth] a [Speed] note only where it can matter: the loop's likely size decides - a fixed loop up to 1000 gets none, a loop over a string's length / a variable is [Speed?] "unsure" (teal bulb), files / lists / databases / folders / loops inside loops stay [Speed]; one note per name per loop, "(n places)"; marker 10 (taken from the issues: they have 5 - 9 now) is the teal bulb);  28/11/2026 20:50 UK   (version 27 [ZC-FoldNotes] a fold line (Procedure ...) with notes inside its block gets a grey bulb (folded, they are hidden));  28/11/2026 20:30 UK   (version 26 [ZC-BulbMargin] the bulbs in their own margin (2) beside the code - a fold box hid them on Procedure / If lines; margin 1 back to 15 pixels);  28/11/2026 20:05 UK   (version 25 [ZC-BulbSize] the light bulbs bigger, sized to the line: Small / Medium / Large in Preferences > Editor, the margin widened to fit);  28/11/2026 19:52 UK   (version 24 [ZC-Bulb] the margin marks are light bulbs in the level's colour (red / amber / blue) - were short arrows);  28/11/2026 19:38 UK   (version 23 [ZC-NoPeekS] rule 11 leaves PeekS() / PokeS() alone - one call for the whole string, nothing per character to save);  28/11/2026 19:25 UK   (version 22 [ZC-TabsAll] more than 5 lines indented with spaces: one note for the file, on the first of them ("168 lines are indented with spaces") - was a note on every line);  28/11/2026 19:18 UK   (version 21 [ZC-OwnFile] every file is checked in full except the IDE's own source (in a PureBasicIDE folder, or with the Fantaisie Software copyright at the top) - a file indented with spaces was taken for IDE source and only its [ZC-...] lines checked; [ZC-DebugRisk] rule 15 is a [Risk]: PureBasic won't compile a bracket joined to a string);  28/11/2026 18:44 UK   (version 20 [ZC-DebugStr] rule 15: Debug "text" + (a / b) -> consider Str(a / b), a [Style] note the light bulb can fix);  26/11/2026 18:39 UK   (version 19 [ZC-ContNames] lists / arrays / maps named by their kind - gll_ ll_ garr_ arr_ gmp_ mp_ (Zeb's naming), the type letter is for plain variables only; [ZC-BareName] a suggested name drops the old prefix (was gsGlsScan); [ZC-FreshStr] no [Speed] note for s + ... in a loop when s was set afresh with = earlier in that loop);  26/11/2026 15:44 UK   (version 18 [ZC-LintPreview] the Peek / Poke note names the pointer type that matches (PokeB -> *p.Byte\b, was always *p.Word\w));  26/11/2026 14:46 UK   (version 17 [ZC-ConstRes] a constant PureBasic already has: "[Advisory] #X: constant already defined in the residents" (was a [Clash]));  25/11/2026 08:35 UK   (version 16 [ZC-FastCode] sZC_Rules_Code() in one pass with pointers (was a new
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
;       semaphores, regular expressions, XML, JSON - made in a procedure, and noted when this file
;       never frees it. Not lists, maps and arrays: PureBasic frees them  [ZC-LintFred]. Nor what is kept after the
;       procedure or freed another way (bZC_Rules_OwnElse())  [ZC-LeakOwn]
;    4. indenting is done with tabs, not spaces  [ZC-TabsAll] more than #ZC_Rules_SpaceMany lines: one note for the
;       whole file, on the first of them (the light bulb: "Indent the whole file with tabs")
;  [ZC-Lint] version 3: each note has a level, shown by the colour of its margin arrow and its note:
;  [ZC-LintTags] version 12: the tags say what kind of problem it is (was [Danger] for 2, 3, 5, 7, 13 and [Warning] for 9):
;    [Leak]		red		- made and never freed: 3 (the Garbage Cleaner, Tools > Garbage Cleaner, can write the Free...() lines)
;    [Risk]		red		- code that won't do what you think: 7, 13, 15, 17 and 18  [ZC-DebugRisk] (15 was [Style])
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
;  [ZC-LintUndecl] added (version 46):
;   17. with EnableExplicit on - in this file, or from the file that includes it - "sKey.s = ..." before any Define /
;       Protected / Global / Static / Shared line for sKey: PureBasic stops ("variables have to be declared"). Checked on
;       every line (the IDE's own files too: it won't compile). A Global of that name in another file (the files Go to
;       Definition searches) is not noted. Not checked: an untyped first use (x = 1) - the compiler's syntax check finds it.
;  [ZC-LintListLoop] added (version 48):
;   18. NewList inside a loop, never cleared or freed there: made again, the list loses its old items in memory (NewMap and
;       Dim free theirs)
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
	sTypeAs.s	; [ZC-LintStructCase] added 09/12/2026 - the type as written ("URLListEntry"), for the note's suggestion
EndStructure

Structure ZC_RulesMade
	iLine.i		; 0 based
	sFree.s		; what frees it: "FreeImage"
	sWhat.s		; what to find inside the brackets: "iImg", "#Img", "sNames()"
	sMade.s		; what made it, for the note
	iProc.i		; [ZC-Cleanup] the procedure it was made in (1 = the first in the file), 0 = outside any
	bPartly.b	; [ZC-GcPartly] added 10/12/2026 - freed, but not always (the fields below say where not)
	bNarrow.b	; [ZC-GcPartly] a Free is only reached inside a narrower If / Select
	bInLoop.b	; [ZC-GcPartly] made in a loop, and still not freed when that comes round again
	sReturns.s	; [ZC-GcPartly] the ProcedureReturn lines that leave before it is freed "|12|30|" (0 based)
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

Global NewMap gmp_ZCRulesConst.s()	; [ZC-LintAudit] this file's constants that are plain numbers: "#max" = "5000"

; [ZC-LintAudit] a plain number's value as text ("10", "$FF", a #Constant of this file that is one), "" = not known
Procedure.s sZC_Rules_Number(sText.s)
	sText = Trim(sText)

	If Left(sText, 1) = "#"

		If FindMapElement(gmp_ZCRulesConst(), LCase(sText)) = 0
			ProcedureReturn ""
		EndIf

		sText = gmp_ZCRulesConst()
	EndIf

	If sText <> "" And (Str(Val(sText)) = sText Or (Left(sText, 1) = "$" And Val(sText) > 0))
		ProcedureReturn Str(Val(sText))
	EndIf

	ProcedureReturn ""
EndProcedure

; [ZC-LintAudit] the file's number constants, #Name = 5 and the ones an Enumeration counts
Procedure ZC_Rules_ConstRead()
	Protected iLine.i, iLines.i = SendEditorMessage(#SCI_GETLINECOUNT), sCode.s, sName.s, sValue.s, sWord.s, iEq.i, iNext.i, iStep.i, bEnum.b, bKnown.b

	ClearMap(gmp_ZCRulesConst())

	For iLine = 0 To iLines - 1
		sCode	= Trim(ReplaceString(sZC_Rules_Code(GetLine(iLine)), #TAB$, " "))
		sWord	= LCase(StringField(sCode, 1, " "))

		If sWord = "enumeration" Or sWord = "enumerationbinary"
			bEnum	= #True
			iStep	= 1
			iNext	= 0
			bKnown	= Bool(sWord = "enumeration")		; (a binary one's values aren't counted)
			sValue	= Trim(Mid(sCode, Len(sWord) + 1))

			If sValue <> ""								; Enumeration 10 Step 5 / Enumeration Name

				If FindString(LCase(sValue), "step ")
					iStep	= Val(Trim(Mid(sValue, FindString(LCase(sValue), "step ") + 5)))
					sValue	= Trim(Left(sValue, FindString(LCase(sValue), "step ") - 1))
				EndIf

				If sZC_Rules_Number(sValue) <> ""
					iNext = Val(sZC_Rules_Number(sValue))
				ElseIf sValue <> ""
					iNext = 0
				EndIf

			EndIf

		ElseIf sWord = "endenumeration"
			bEnum = #False
		ElseIf Left(sCode, 1) = "#"
			iEq		= FindString(sCode, "=")
			sName	= sCode
			sValue	= ""

			If iEq
				sName	= Trim(Left(sCode, iEq - 1))
				sValue	= sZC_Rules_Number(Mid(sCode, iEq + 1))

				If bEnum
					bKnown = Bool(sValue <> "")
					iNext = Val(sValue)
				EndIf

			ElseIf bEnum And bKnown
				sValue = Str(iNext)
			EndIf

			If bEnum
				iNext + iStep
			EndIf

			If sValue <> ""
				gmp_ZCRulesConst(LCase(sName)) = sValue
			EndIf

		EndIf

	Next

EndProcedure

Procedure.i iZC_Rules_LoopClass(sStatement.s, sFirst.s)
	Protected sLow.s, iAt.i, sTo.s, sToLow.s, iClass.i
	Protected sFrom.s, sStep.s, iStep.i		; [ZC-LintAudit]

	sStatement	= ReplaceString(sStatement, #TAB$, " ")	; [ZC-LintTestFix] tabs before a comment ("To 10<tab><tab>") hid the number (Trim takes spaces only)
	sLow		= LCase(sStatement)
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

			sTo		= Trim(Mid(sStatement, iAt + 4))
			sFrom	= Trim(Mid(Left(sStatement, iAt - 1), FindString(sStatement, "=") + 1))	; [ZC-LintAudit]
			iAt		= FindString(LCase(sTo), " step ")

			If iAt
				sStep	= Trim(Mid(sTo, iAt + 6))	; [ZC-LintAudit]
				sTo		= Trim(Left(sTo, iAt - 1))
			EndIf

			; [ZC-LintAudit] added 10/12/2026 - both ends known numbers: how many times it goes round (2000 To 1 Step -1 = 2000);
			; counting down from something else: that end decides its size
			iStep = 1

			If sZC_Rules_Number(sStep) <> ""
				iStep = Abs(Val(sZC_Rules_Number(sStep)))

				If iStep < 1
					iStep = 1
				EndIf

			EndIf

			If sZC_Rules_Number(sFrom) <> "" And sZC_Rules_Number(sTo) <> ""
				sTo = Str(Abs(Val(sZC_Rules_Number(sTo)) - Val(sZC_Rules_Number(sFrom))) / iStep + 1)
			ElseIf Left(sStep, 1) = "-"
				sTo = sFrom
			EndIf

			If sZC_Rules_Number(sTo) <> ""
				sTo = sZC_Rules_Number(sTo)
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

	; [ZC-LintTestFix] a variable named like an interface (iFont / IFont) is no clash: PureBasic keeps them apart
	; [ZC-LintAudit] nor one named like a structure (Size / SIZE)
	If bConstant = #False And (FindString(LCase(sKind), "interface") Or FindString(LCase(sKind), "structure"))
		sKind = ""
	EndIf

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

					stOut()\sTypeAs	= Mid(sItem, iEnd + 1, iType - iEnd - 1)	; [ZC-LintStructCase] as written
					stOut()\sType	= LCase(stOut()\sTypeAs)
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

; [ZC-LintAudit] added 10/12/2026 - the prefixes a name can have (nothing else in front of a capital or _ is taken for one)
#ZC_Rules_Prefixes$ = "|b|a|c|w|u|l|i|q|f|d|s|p|g|m|gb|ga|gc|gw|gu|gl|gi|gq|gf|gd|gs|gp|gm|st|gst|ll|gll|li|gli|gls|arr|garr|mp|gmp|str|sz|lst|ptr|"

; [ZC-LintAudit] my_count -> myCount, as the Code Styler writes it
Procedure.s sZC_Rules_JoinWords(sName.s)
	Protected sOut.s, iIndex.i, sWord.s

	For iIndex = 1 To CountString(sName, "_") + 1
		sWord = StringField(sName, iIndex, "_")

		If sOut <> ""
			sWord = UCase(Left(sWord, 1)) + Mid(sWord, 2)
		EndIf

		sOut + sWord
	Next

	If sOut = ""
		sOut = sName
	EndIf

	ProcedureReturn sOut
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

	; [ZC-LintAudit] changed - only a real prefix goes (was any 1 - 4 small letters: "my_count" -> "Count", "sizeMax" -> "Max")
	If iPos > 1 And FindString(#ZC_Rules_Prefixes$, "|" + Left(sName, iPos - 1) + "|") And ((sChar >= "A" And sChar <= "Z") Or sChar = "_")
		sBare = LTrim(Mid(sName, iPos), "_")

		If sBare = ""
			sBare = sName
		EndIf

	EndIf

	sBare = sZC_Rules_JoinWords(sBare)	; [ZC-LintAudit]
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
; [ZC-LintClashFirst] added 09/12/2026 - a name as a key: small letters, no * / $ / .type / ()
Procedure.s sZC_Rules_NameKey(sName.s)
	sName = RemoveString(RemoveString(sName, "*"), "$")
	sName = StringField(StringField(sName, 1, "."), 1, "(")
	ProcedureReturn LCase(Trim(sName))
EndProcedure

; [ZC-LintContName] added 09/12/2026 - a container's name without its old kind prefix (ll_ / gll_ / arr_ / mp_ ...) and
; without an element-type letter after it: "ll_sUrlLinks" -> "UrlLinks", "gsPaths" -> "Paths" (containers say their kind only)
Procedure.s sZC_Rules_ContBare(sName.s)
	Protected sBare.s = RemoveString(sName, "$"), iPos.i, sHead.s

	iPos = FindString(sBare, "_")

	If iPos > 1 And iPos <= 5															; an old kind prefix: small letters, then _
		sHead = Left(sBare, iPos - 1)

		If LCase(sHead) = sHead And FindString(#ZC_Rules_Prefixes$, "|" + sHead + "|")	; [ZC-LintAudit] a real prefix (b1_names kept only Names)
			sBare = LTrim(Mid(sBare, iPos + 1), "_")
		EndIf

	EndIf

	If Len(sBare) > 2 And Left(sBare, 1) = "g" And FindString("bilwqfdacus", Mid(sBare, 2, 1)) And Mid(sBare, 3, 1) >= "A" And Mid(sBare, 3, 1) <= "Z"
		sBare = Mid(sBare, 3)															; g + a type letter
	ElseIf Len(sBare) > 1 And FindString("bilwqfdacus", Left(sBare, 1)) And Mid(sBare, 2, 1) >= "A" And Mid(sBare, 2, 1) <= "Z"
		sBare = Mid(sBare, 2)															; a type letter
	EndIf

	If sBare = ""
		sBare = RemoveString(sName, "$")
	EndIf

	sBare = sZC_Rules_JoinWords(sBare)	; [ZC-LintAudit]
	ProcedureReturn UCase(Left(sBare, 1)) + Mid(sBare, 2)
EndProcedure

; [ZC-LintOneLetter] bCounter = #True: the name is a For loop's counter in this file (a one-letter one is fine)
; [ZC-LintStructCase] sTypeAs = the type as written: a structure is shown in its own case in the note ("URLListEntry", not "urllistentry")
Procedure.s sZC_Rules_VarPrefix(sName.s, sType.s, sKeyword.s, sKind.s, bCounter.b = #False, sTypeAs.s = "")
	Protected sWant.s, sNext.s, sShown.s, sOf.s

	If Len(sType) > 1 And sTypeAs <> "" And LCase(sTypeAs) = sType	; [ZC-LintStructCase] a structure: as written (one-letter types keep their small letter)
		sType = sTypeAs
	EndIf

	If Left(sName, 1) = "*"
		ProcedureReturn ""	; pointers aren't checked
	EndIf

	; [ZC-LintOneLetter] added 09/12/2026 - one-letter names: fine as a For counter, otherwise a real name is suggested
	; (no "consider prefixing" in the note: the Rename fix would read it, and iIndex may be in use already)
	If sKind = "" And Len(RemoveString(sName, "$")) = 1 And Len(sType) = 1 And FindString("bacwuliqfds", sType)

		If bCounter
			ProcedureReturn ""
		EndIf

		Select sType
			Case "s"		: sWant = sType + "Text"
			Case "f", "d"	: sWant = sType + "Value"
			Default			: sWant = sType + "Index"
		EndSelect

		If sKeyword = "global"
			sWant = "g" + sWant
		EndIf

		ProcedureReturn "[Style] " + sZC_Rules_VarShow(sName, sType, sKind, sKeyword) + " is a one-letter name -> it says little about what it holds -> give it a real name, e.g. " + sWant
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
		ProcedureReturn "[Style] " + sShown + " is of type " + sKind + sOf + " -> lists, arrays and maps are named by their kind -> consider prefixing -> " + sZC_Rules_VarShow(sWant + sZC_Rules_ContBare(sName), sType, sKind, sKeyword)	; [ZC-LintContName] (was sZC_Rules_BareName(): "ll_sUrlLinks" -> "gll_SUrlLinks")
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
		Case "newlist", "newmap", "dim"												: ProcedureReturn ""			; [ZC-LintFred] 22/12/2026 lists, maps and arrays: PureBasic frees them itself (at the end, or a Protected one when its procedure returns) - never a leak (Fred, forum). Were FreeList / FreeMap / FreeArray
		Case "receivehttpmemory"															: ProcedureReturn "FreeMemory"		; [ZC-RiskNull] added 09/12/2026
	EndSelect

	ProcedureReturn ""
EndProcedure

;- ----- [ZC-LeakScope] added 09/12/2026 - a Free that isn't always reached
Declare.b bZC_Rules_HasWord(sText.s, sWord.s)		; further down
Structure ZC_RulesBlock
	sKind.s		; "if" / "select" / "loop"
	bTests.b	; its If / ElseIf line names the thing made (If RegEx, If iImg = 0 ...)
	bFreed.b	; freed in the branch we are in
	bMissed.b	; an earlier branch of it had no Free
	bElse.b		; it has an Else / Default (so every way through has a branch)
	bBranch.b	; [Select] a Case has started
	iLine.i		; its line (0 based)
	sCond.s		; its line as written, for the note
EndStructure

; a Free met inside the blocks in stBlock(): "" = always reached, "#" = not decided yet, else the block it hides in
Procedure.s sZC_Rules_FreeBlock(List stBlock.ZC_RulesBlock())
	Protected sHide.s

	ForEach stBlock()

		If stBlock()\sKind <> "loop" And stBlock()\bTests = #False
			sHide = Chr(34) + stBlock()\sCond + Chr(34) + " (line " + Str(stBlock()\iLine + 1) + ")"
			Break
		EndIf

	Next

	ProcedureReturn sHide
EndProcedure

; what was made on line iFrom (in a procedure) as sName, freed with sFreeCall ("freeregularexpression(regex)"): ""
; = fine, else the end of a [Leak] note - the Free only inside a narrower If / Select, or a ProcedureReturn before it
; [ZC-GcPartly] *Made: the same facts for the Garbage Cleaner
Procedure.s sZC_Rules_FreeScope(iFrom.i, sName.s, sFreeCall.s, *Made.ZC_RulesMade)
	Protected NewList stBlock.ZC_RulesBlock()
	Protected iLine.i, iLines.i = SendEditorMessage(#SCI_GETLINECOUNT), iPart.i, iParts.i
	Protected sCode.s, sPart.s, sLow.s, sFirst.s, sNameLow.s = LCase(sName), sResult.s, sNarrow.s, sHide.s
	Protected bDone.b, bFreeHere.b, bPop.b, bAllFreed.b, bOk.b

	For iLine = iFrom + 1 To iLines - 1
		sCode	= sZC_Rules_Code(GetLine(iLine))
		iParts	= CountString(sCode, ":") + 1

		For iPart = 1 To iParts
			sPart		= Trim(ReplaceString(StringField(sCode, iPart, ":"), #TAB$, " "))
			sLow		= LCase(sPart)
			sFirst		= sZC_Rules_FirstWord(sPart)
			bFreeHere	= Bool(FindString(RemoveString(sLow, " "), sFreeCall))
			bPop		= #False

			Select sFirst

				Case "endprocedure", "procedure", "procedurec", "proceduredll", "procedurecdll"
					bDone = #True

				Case "if", "select"
					LastElement(stBlock())
					AddElement(stBlock())
					stBlock()\sKind		= sFirst
					stBlock()\bTests	= Bool(sFirst = "if" And bZC_Rules_HasWord(sLow, sNameLow))
					stBlock()\bBranch	= Bool(sFirst = "if")
					stBlock()\iLine		= iLine
					stBlock()\sCond		= sPart

				Case "while", "for", "foreach", "repeat"
					LastElement(stBlock())
					AddElement(stBlock())
					stBlock()\sKind = "loop"

				Case "elseif", "else", "case", "default"

					If LastElement(stBlock()) And stBlock()\sKind <> "loop"

						If stBlock()\bBranch And stBlock()\bFreed = #False
							stBlock()\bMissed = #True
						EndIf

						stBlock()\bFreed	= #False
						stBlock()\bBranch	= #True

						If sFirst = "elseif"
							stBlock()\bTests	= bZC_Rules_HasWord(sLow, sNameLow)
							stBlock()\iLine		= iLine
							stBlock()\sCond		= sPart
						ElseIf sFirst = "else" Or sFirst = "default"
							stBlock()\bElse		= #True
						EndIf

					EndIf

				Case "endif", "endselect", "wend", "next", "until", "forever"

					If LastElement(stBlock()) = 0
						bDone = #True		; out of the block it was made in
						*Made\bInLoop = Bool(sFirst <> "endif" And sFirst <> "endselect")	; [ZC-GcPartly]
					Else
						bAllFreed = Bool(stBlock()\sKind <> "loop" And stBlock()\bFreed And stBlock()\bMissed = #False And stBlock()\bElse)
						bAllFreed = bAllFreed | Bool(stBlock()\sKind <> "loop" And stBlock()\bFreed And stBlock()\bTests)	; [ZC-GcPartly] If IsImage(x) : FreeImage(x) : EndIf - as if freed here
						DeleteElement(stBlock())
						bFreeHere = bFreeHere | bAllFreed		; freed in every branch: as if freed here
					EndIf

				Case "procedurereturn"
					bOk = bZC_Rules_HasWord(sLow, sNameLow)		; returned: the caller frees it

					ForEach stBlock()

						If stBlock()\bFreed
							bOk = #True		; freed in this branch first
						EndIf

					Next

					If bOk = #False And LastElement(stBlock())

						Repeat

							If stBlock()\sKind <> "loop"
								bOk = stBlock()\bTests		; If RegEx = 0 : ProcedureReturn - it was never made
								Break
							EndIf

						Until PreviousElement(stBlock()) = 0

					EndIf

					If bOk = #False
						; [ZC-GcPartly] reads on (it stopped at the first one): the Garbage Cleaner wants every one
						If sResult = ""
							sResult = " - the ProcedureReturn on line " + Str(iLine + 1) + " leaves before " + sFreeCall + " -> free it before that ProcedureReturn"
						EndIf

						*Made\sReturns + Str(iLine) + "|"
					EndIf

			EndSelect

			If bFreeHere And bDone = #False
				sHide = sZC_Rules_FreeBlock(stBlock())

				If sHide = ""
					sNarrow	= ""			; always reached: fine (an earlier narrow one was an early clean-up)
					bDone	= #True
				Else

					If sNarrow = ""
						sNarrow = sHide
					EndIf

					If LastElement(stBlock())
						stBlock()\bFreed = #True
					EndIf

				EndIf

			EndIf

			If bDone
				Break
			EndIf

		Next

		If bDone
			Break
		EndIf

	Next

	*Made\bNarrow	= Bool(sNarrow <> "")	; [ZC-GcPartly]
	*Made\bPartly	= Bool(sResult <> "" Or sNarrow <> "")

	If sResult = "" And sNarrow <> ""
		sResult = " - " + sFreeCall + " is only reached inside " + sNarrow + " -> free it where it is always reached"
	EndIf

	FreeList(stBlock())
	ProcedureReturn sResult
EndProcedure

;- ----- [ZC-LeakOwn] added 23/12/2026 - who frees it? (made in a procedure, but still in use after it, or freed another way)
Structure ZC_RulesOwn
	Map iName.i()		; "3:pmem" = 1 a local of procedure 3 (Protected, Define, a parameter), 2 = Static / Shared there; "0:gifont" = 2 a Global
	Map iProcOf.i()		; the procedures of this file: "freejob" -> its number (1 = the first)
	Map sParams.s()		; "3" -> its parameters' names, small letters: "*pjob,iflag"
	Map iStart.i()		; "3" -> its line (0 based)
	bExplicit.b			; EnableExplicit is on: a name not declared here is a Global of another file
EndStructure

; a line's code in small letters, the lines it goes on with (it ends with a comma) joined to it; *iLine: the last one read
Procedure.s sZC_Rules_OwnLine(*iLine.Integer, iLast.i)
	Protected sOut.s = Trim(LCase(ReplaceString(sZC_Rules_Code(GetLine(*iLine\i)), #TAB$, " ")))

	While Right(sOut, 1) = "," And *iLine\i < iLast
		*iLine\i + 1
		sOut + " " + Trim(LCase(ReplaceString(sZC_Rules_Code(GetLine(*iLine\i)), #TAB$, " ")))
	Wend

	ProcedureReturn ReplaceString(sOut, "::", "..")		; (a : between statements only)
EndProcedure

; a name as the maps hold it: "*pMem" / "sName$" -> "pmem" / "sname"
Procedure.s sZC_Rules_OwnKey(sName.s)
	ProcedureReturn LCase(Trim(RemoveString(RemoveString(sName, "*"), "$")))
EndProcedure

; reads the file once: its procedures, their parameters, and where each name lives
Procedure ZC_Rules_OwnRead(*Own.ZC_RulesOwn)
	Protected NewList stDecl.ZC_RulesVar()
	Protected iLine.i, iLast.i = SendEditorMessage(#SCI_GETLINECOUNT) - 1, iProc.i, bInProc.b, iPart.i, iIndex.i, iOpen.i, iKind.i
	Protected sCode.s, sPart.s, sFirst.s, sName.s, sList.s, sScope.s

	While iLine <= iLast
		sCode	= sZC_Rules_OwnLine(@iLine, iLast)
		sFirst	= sZC_Rules_FirstWord(sCode)

		Select sFirst
			Case "procedure", "procedurec", "proceduredll", "procedurecdll"
				iProc	+ 1
				bInProc	= #True
				sPart	= StringField(sCode, 1, ":")
				iOpen	= FindString(sPart, "(")
				sName	= Trim(Left(sPart, iOpen - 1))
				sName	= StringField(sName, CountString(sName, " ") + 1, " ")
				sPart	= Mid(sPart, iOpen + 1)

				If Right(RTrim(sPart), 1) = ")"
					sPart = Left(RTrim(sPart), Len(RTrim(sPart)) - 1)
				EndIf

				sList = ""

				For iIndex = 1 To CountString(sPart, ",") + 1
					sScope	= Trim(StringField(StringField(StringField(StringField(sPart, iIndex, ","), 1, "="), 1, "("), 1, "."))
					sScope	= StringField(sScope, CountString(sScope, " ") + 1, " ")		; "map snote" -> "snote"
					sList	+ sScope + ","

					If sScope <> ""
						*Own\iName(Str(iProc) + ":" + sZC_Rules_OwnKey(sScope)) = 1
					EndIf

				Next

				*Own\iProcOf(sZC_Rules_OwnKey(sName))	= iProc
				*Own\sParams(Str(iProc))				= sList
				*Own\iStart(Str(iProc))					= iLine
		EndSelect

		For iPart = 1 To CountString(sCode, ":") + 1
			sPart	= Trim(StringField(sCode, iPart, ":"))
			sFirst	= sZC_Rules_FirstWord(sPart)

			Select sFirst
				Case "global", "threaded"		: iKind = 2 : sScope = "0:"
				Case "static", "shared"			: iKind = 2 : sScope = Str(iProc) + ":"
				Case "protected", "define"		: iKind = 1 : sScope = Str(iProc) + ":"
				Default							: iKind = 0
			EndSelect

			If iKind = 0 Or (bInProc = #False And sScope <> "0:")
				Continue
			EndIf

			ClearList(stDecl())
			ZC_Rules_SplitDecl(Mid(sPart, FindString(sPart + " ", " ") + 1), stDecl())

			ForEach stDecl()
				*Own\iName(sScope + sZC_Rules_OwnKey(stDecl()\sName)) = iKind
			Next

		Next

		If bInProc And bZC_Rules_HasWord(sCode, "endprocedure")
			bInProc = #False
		EndIf

		iLine + 1
	Wend

	FreeList(stDecl())
EndProcedure

; #True: sName, used in procedure iProc, lives on after it (a Global, Static or Shared)
Procedure.b bZC_Rules_OwnKept(*Own.ZC_RulesOwn, iProc.i, sName.s)
	Protected sKey.s = sZC_Rules_OwnKey(sName)

	If FindMapElement(*Own\iName(), Str(iProc) + ":" + sKey)
		ProcedureReturn Bool(*Own\iName() = 2)
	EndIf

	If FindMapElement(*Own\iName(), "0:" + sKey)
		ProcedureReturn #True
	EndIf

	ProcedureReturn *Own\bExplicit		; not declared in this file: with EnableExplicit it is another file's Global
EndProcedure

; the text up to the first comma that isn't inside brackets
Procedure.s sZC_Rules_OwnItem(sText.s)
	Protected iPos.i, iDepth.i

	For iPos = 1 To Len(sText)

		Select Mid(sText, iPos, 1)
			Case "("	: iDepth + 1
			Case ")"	: iDepth - 1
			Case ","

				If iDepth <= 0
					ProcedureReturn Left(sText, iPos - 1)
				EndIf

		EndSelect

	Next

	ProcedureReturn sText
EndProcedure

; what sName (small letters) made at line iFrom of procedure iProc needs no Free of its own there: it is kept by something
; that outlives the procedure (a global, a field, a list, a gadget, a thread ...), or freed another way (a second name for
; it, ReAllocateMemory(), a procedure it is given to). sFree: "freememory". iDepth: 0 = the name it was made with
Procedure.b bZC_Rules_OwnElse(*Own.ZC_RulesOwn, iFrom.i, iProc.i, sName.s, sFree.s, iDepth.i = 0)
	Protected iLine.i = iFrom, iLast.i = SendEditorMessage(#SCI_GETLINECOUNT) - 1, iPart.i, iPos.i, iStart.i, iEnd.i, iBack.i, iNest.i, iArg.i, iOther.i
	Protected sCode.s, sPart.s, sFirst.s, sTight.s, sCall.s, sBefore.s, sAfter.s, sLeft.s, sRight.s, sRest.s, sItem.s, bTest.b, bDecl.b, bWrapped.b
	Protected sKeepers.s	= "|createthread|postevent|setgadgetdata|setwindowdata|setgadgetitemdata|imagegadget|buttonimagegadget|setgadgetstate|"			+
							  "setgadgetattribute|setgadgetitemattribute|setgadgetitemimage|addgadgetitem|menuitem|toolbarimagebutton|addsystrayicon|"		+
							  "changesystrayicon|statusbarimage|setgadgetfont|sendmessage_|postmessage_|setprop_|setwindowlongptr_|setwindowlong_|setwindowsubclass_|callfunctionfast|"			+
							  "callcfunctionfast|callfunction|callcfunction|pokei|"

	If iDepth > 5
		ProcedureReturn #False
	EndIf

	If iDepth < 1 And bZC_Rules_OwnKept(*Own, iProc, sName)
		ProcedureReturn #True		; made into a Global / Static / Shared: lives as long as the program
	EndIf

	While iLine <= iLast
		sCode = sZC_Rules_OwnLine(@iLine, iLast)

		For iPart = 1 To CountString(sCode, ":") + 1
			sPart	= Trim(StringField(sCode, iPart, ":"))
			sFirst	= sZC_Rules_FirstWord(sPart)

			If sFirst = "endprocedure"
				ProcedureReturn #False
			EndIf

			If bZC_Rules_HasWord(sPart, sName) = #False Or (Left(sFirst, 9) = "procedure" And sFirst <> "procedurereturn")
				Continue
			EndIf

			If sFirst = "swap" Or (sFirst = "procedurereturn" And iDepth > 0)
				ProcedureReturn #True
			EndIf

			sTight = RemoveString(sPart, " ")

			; given to a call, by itself or as its ImageID() / FontID()
			iPos = FindString(sTight, sName)

			While iPos
				iStart	= iPos
				iEnd	= iPos + Len(sName)

				Repeat
					bWrapped	= #False
					sBefore		= ""
					sAfter		= Mid(sTight, iEnd, 1)

					If iStart > 1
						sBefore = Mid(sTight, iStart - 1, 1)
					EndIf

					If (sBefore <> "(" And sBefore <> ",") Or (sAfter <> ")" And sAfter <> ",")
						Break		; part of a sum, a field ...: not handed over
					EndIf

					; back to the call's bracket, counting the arguments before it
					iNest	= 0
					iArg	= 1

					For iBack = iStart - 1 To 1 Step -1

						Select Mid(sTight, iBack, 1)
							Case ")"	: iNest + 1
							Case ","

								If iNest = 0
									iArg + 1
								EndIf

							Case "("

								If iNest = 0
									Break
								EndIf

								iNest - 1
						EndSelect

					Next

					iOther = iBack		; the bracket (0 = none on this line)

					While iBack > 1 And FindString("abcdefghijklmnopqrstuvwxyz0123456789_", Mid(sTight, iBack - 1, 1))
						iBack - 1
					Wend

					sCall = ""

					If iOther > iBack
						sCall = Mid(sTight, iBack, iOther - iBack)
					EndIf

					If sCall = ""
						Break
					EndIf

					If (sCall = "imageid" Or sCall = "fontid") And sAfter = ")"
						iStart		= iBack
						iEnd		+ 1
						bWrapped	= #True
						Continue
					EndIf

					If sCall = sFree

						If iDepth > 0
							ProcedureReturn #True		; freed under this name
						EndIf

					ElseIf FindString(sKeepers, "|" + sCall + "|")
						ProcedureReturn #True
					ElseIf iBack > 1 And Mid(sTight, iBack - 1, 1) = "\"
						ProcedureReturn #True			; an object's method: can't be told, so nothing said
					ElseIf FindMapElement(*Own\iProcOf(), sCall)
						iOther	= *Own\iProcOf()
						sItem	= StringField(*Own\sParams(Str(iOther)), iArg, ",")

						If sItem <> "" And bZC_Rules_OwnElse(*Own, *Own\iStart(Str(iOther)), iOther, sItem, sFree, iDepth + 1)
							ProcedureReturn #True		; that procedure frees or keeps it
						EndIf

					ElseIf Right(sCall, 1) <> "_" And sZC_Rules_Clash(sCall, #False) = ""
						ProcedureReturn #True			; another file's procedure, a macro: can't be told, so nothing said
					EndIf

				Until bWrapped = #False

				iPos = FindString(sTight, sName, iPos + Len(sName))
			Wend

			; stored:  x = sName  /  x = ImageID(sName)  /  x = ReAllocateMemory(sName, ...)
			bTest	= #False
			bDecl	= #False

			Select sFirst
				Case "if", "elseif", "while", "until", "case", "select", "procedurereturn", "debug", "for", "foreach"
					bTest = #True
				Case "protected", "define", "global", "static", "threaded"
					bDecl	= #True
					sPart	= Mid(sPart, FindString(sPart + " ", " ") + 1)
			EndSelect

			If bTest
				Continue
			EndIf

			sRest = RemoveString(sPart, " ")

			Repeat
				sItem = sRest

				If bDecl
					sItem = sZC_Rules_OwnItem(sRest)
					sRest = Mid(sRest, Len(sItem) + 2)
				Else
					sRest = ""
				EndIf

				iPos = FindString(sItem, "=")

				If iPos < 2
					Continue
				EndIf

				sLeft	= Left(sItem, iPos - 1)
				sRight	= Mid(sItem, iPos + 1)

				If sRight <> "imageid(" + sName + ")" And sRight <> "fontid(" + sName + ")" And Left(sRight, Len(sName) + 18) <> "reallocatememory(" + sName + ","

					If Left(sRight, Len(sName)) <> sName
						Continue
					EndIf

					sAfter = Mid(sRight, Len(sName) + 1, 1)

					If sAfter <> "" And sAfter <> "+" And sAfter <> "-"
						Continue
					EndIf

				EndIf

				If FindString(sLeft, "\") Or FindString(sLeft, "(") Or FindString(sLeft, "..") Or sFirst = "global" Or sFirst = "static" Or sFirst = "threaded"
					ProcedureReturn #True		; into a field, a list, map or array, a module's or lasting variable
				EndIf

				sLeft = StringField(sLeft, 1, ".")

				If sLeft = sName
					Continue
				EndIf

				If bDecl = #False And bZC_Rules_OwnKept(*Own, iProc, sLeft)
					ProcedureReturn #True
				EndIf

				If bZC_Rules_OwnElse(*Own, iLine, iProc, sLeft, sFree, iDepth + 1)
					ProcedureReturn #True		; a second name for it: freed, returned or kept under that one
				EndIf

			Until sRest = ""

		Next

		iLine + 1
	Wend

	ProcedureReturn #False
EndProcedure

; what frees sMade, "" when a missing Free isn't a leak: made with a number or a constant (making that number again frees
; the old one), or into a structure's field, a list's, map's or module's variable (it lives on with that).
; sCode: the line; iAt, iLen: where "name = Maker(" is on it; sWhat: the name found there
Procedure.s sZC_Rules_OwnFreer(sMade.s, sWhat.s, sCode.s, iAt.i, iLen.i)
	Protected sFree.s = sZC_Rules_Freer(sMade), sId.s

	If FindString(sWhat, "\") Or (iAt > 1 And Mid(sCode, iAt - 1, 1) = "\") Or (iAt > 2 And Mid(sCode, iAt - 2, 2) = "::")
		ProcedureReturn ""
	EndIf

	Select LCase(sFree)
		Case "", "freememory", "freestructure", "freemutex", "freesemaphore"
			; these have no number
		Default
			sId = LCase(RemoveString(ReplaceString(StringField(StringField(Mid(sCode, iAt + iLen), 1, ","), 1, ")"), #TAB$, " "), " "))

			If sId <> "#pb_any" And sId <> "-1"
				sFree = ""
			EndIf

	EndSelect

	ProcedureReturn sFree
EndProcedure

; [ZC-RiskNull] added 09/12/2026 - what was made on line iFrom as sName (it can be 0 when it fails): the line it is first used
; on without a check, -1 = checked first (If / While / Select / ProcedureReturn), set again, or not used here
Procedure.i iZC_Rules_NullUse(iFrom.i, sName.s)
	Protected iLine.i, iLast.i = SendEditorMessage(#SCI_GETLINECOUNT) - 1, iPart.i, iParts.i
	Protected sCode.s, sPart.s, sLow.s, sFirst.s, sNameLow.s = LCase(sName)

	sLow = LCase(sZC_Rules_Code(GetLine(iFrom)))

	If bZC_Rules_HasWord(sLow, "if") Or bZC_Rules_HasWord(sLow, "while") Or bZC_Rules_HasWord(sLow, "until")
		ProcedureReturn -1		; checked on its own line
	EndIf

	If iLast > iFrom + 300
		iLast = iFrom + 300
	EndIf

	For iLine = iFrom + 1 To iLast
		sCode	= sZC_Rules_Code(GetLine(iLine))
		iParts	= CountString(sCode, ":") + 1

		For iPart = 1 To iParts
			sPart	= Trim(ReplaceString(StringField(sCode, iPart, ":"), #TAB$, " "))
			sLow	= LCase(sPart)
			sFirst	= sZC_Rules_FirstWord(sPart)

			Select sFirst
				Case "endprocedure", "procedure", "procedurec", "proceduredll", "procedurecdll"
					ProcedureReturn -1
			EndSelect

			If bZC_Rules_HasWord(sLow, sNameLow) = #False
				Continue
			EndIf

			Select sFirst
				Case "if", "elseif", "while", "until", "select", "case", "compilerif", "procedurereturn"
					ProcedureReturn -1
			EndSelect

			If Left(RemoveString(sLow, " "), Len(sNameLow) + 1) = sNameLow + "="
				ProcedureReturn -1		; set again
			EndIf

			ProcedureReturn iLine
		Next

	Next

	ProcedureReturn -1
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
Global *gZCLintPauseSource		; the source the last change was in
Global giZCLintGen.i			; [ZC-LintHold] + 1 at each change of the text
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

; [ZC-LintUnused] a file's text from the disk in small letters, kept until the file changes: gmZCLintText()'s current
; element afterwards. #False = no such file  [ZC-LintFolder] changed 23/12/2026 - its date from the folder's listing, no copies of the text
Procedure.b bZC_Rules_DiskText(sPath.s)
	Protected sKey.s = LCase(sPath), Stamp.ZC_DirFile

	If sPath = "" Or bZC_DirFile_Get(sPath, @Stamp) = #False
		ProcedureReturn #False
	EndIf

	If FindMapElement(gmZCLintDate(), sKey) = 0 Or gmZCLintDate() <> Stamp\qDate
		gmZCLintText(sKey)	= LCase(sZC_FileRead(sPath, @Stamp, #PB_UTF8))	; no BOM: a PureBasic source is read as UTF-8
		gmZCLintDate(sKey)	= Stamp\qDate
	EndIf

	ProcedureReturn Bool(FindMapElement(gmZCLintText(), sKey))
EndProcedure

;- ----- [ZC-LintFolder] added 23/12/2026 - a folder with many sources is read a little at a time
; A file on its own (no project): the Linter looks through the other sources in its folder and the one above. With 830 of
; them on a shared drive the IDE stood still for 5 to 10 seconds at each save. Files not read yet (more than a few) now go
; in a list, read in short steps by a timer while nothing is typed; until then the notes that need them aren't given (none
; is given wrongly), and when the list is done the file is checked again.
Structure ZC_RulesRead
	sFile.s
	sRootDir.s
	bText.b			; its text too, not only its Include lines
EndStructure

Global NewList gstZCLintRead.ZC_RulesRead()		; the files still to read
Global gbZCLintWait.b		; this check: something isn't read yet
Global gbZCLintNow.b		; #True = read everything at once (the Self-Test)
Global *gZCLintWaitSource, giZCLintWaitGen.i, giZCLintReadGen.i, gqZCLintTyped.q

#ZC_Rules_ReadNow	= 20	; so many unread files are read at once
#ZC_Rules_ReadSlice	= 40	; ms a step may take
#ZC_Rules_ReadEvery	= 100	; ms from step to step

; are the sources in sFolder read (and unchanged)? If not they are put in the list and #False comes back
Procedure.b bZC_Rules_FolderReady(sFolder.s, sRootDir.s, bText.b)
	Protected NewList sNew.s()
	Protected NewMap bListed.b()
	Protected iDir.i, iSeen.i, sPath.s, sKey.s, bRead.b, bReady.b = #True

	If gbZCLintNow = #False
		iDir = ExamineDirectory(#PB_Any, sFolder, "*.pb*")

		If iDir

			While NextDirectoryEntry(iDir) And iSeen <= #ZC_IncTrailMax
				sPath = sFolder + DirectoryEntryName(iDir)

				If DirectoryEntryType(iDir) <> #PB_DirectoryEntry_File Or iZC_IsCodeFile(sPath) = #False
					Continue
				EndIf

				iSeen + 1
				sKey	= sZC_FileKey(sPath)
				bRead	= Bool(FindMapElement(gstZCIncTrail(), sKey) And gstZCIncTrail()\qDate = DirectoryEntryDate(iDir, #PB_Date_Modified) And gstZCIncTrail()\qSize = DirectoryEntrySize(iDir))

				If bRead And bText
					bRead = Bool(FindMapElement(gmZCLintDate(), LCase(sPath)) And gmZCLintDate() = DirectoryEntryDate(iDir, #PB_Date_Modified))
				EndIf

				If bRead = #False
					AddElement(sNew())
					sNew() = sPath
				EndIf

			Wend

			FinishDirectory(iDir)		; cleanup
		EndIf

		If ListSize(sNew()) > #ZC_Rules_ReadNow
			bReady			= #False
			gbZCLintWait	= #True

			ForEach gstZCLintRead()
				bListed(gstZCLintRead()\sFile + "|" + Str(gstZCLintRead()\bText)) = #True
			Next

			LastElement(gstZCLintRead())

			ForEach sNew()

				If FindMapElement(bListed(), sNew() + "|" + Str(bText)) = 0
					AddElement(gstZCLintRead())
					gstZCLintRead()\sFile		= sNew()
					gstZCLintRead()\sRootDir	= sRootDir
					gstZCLintRead()\bText		= bText
				EndIf

			Next

			*gZCLintWaitSource	= *ActiveSource
			giZCLintWaitGen		= giZCLintGen
			RemoveWindowTimer(#WINDOW_Main, #TIMER_ZCLintRead)
			AddWindowTimer(#WINDOW_Main, #TIMER_ZCLintRead, #ZC_Rules_ReadEvery)
		EndIf

	EndIf

	ZC_DirFile_List(sFolder)
	FreeList(sNew())		; cleanup
	FreeMap(bListed())
	ProcedureReturn bReady
EndProcedure

; the timer: reads some of the files; after the last one the file that waited for them is checked again
Procedure ZC_Rules_ReadStep()
	Protected qEnd.q = ElapsedMilliseconds() + #ZC_Rules_ReadSlice, sFile.s

	If gbZCShuttingDown
		RemoveWindowTimer(#WINDOW_Main, #TIMER_ZCLintRead)
		ProcedureReturn
	EndIf

	If giZCLintReadGen <> giZCLintGen		; typing: wait until it stops
		giZCLintReadGen	= giZCLintGen
		gqZCLintTyped	= ElapsedMilliseconds()
	EndIf

	If gqZCLintTyped And ElapsedMilliseconds() - gqZCLintTyped < 700
		ProcedureReturn
	EndIf

	While FirstElement(gstZCLintRead()) And ElapsedMilliseconds() < qEnd
		sFile = gstZCLintRead()\sFile

		If FindMapElement(gstZCDirFile(), LCase(sFile))
			gstZCDirFile()\qWhen = ElapsedMilliseconds()		; as listed (if it changed since, the next check sees that)
		EndIf

		sZC_IncTrail_Kids(sFile, gstZCLintRead()\sRootDir)

		If gstZCLintRead()\bText
			bZC_Rules_DiskText(sFile)
		EndIf

		DeleteElement(gstZCLintRead())
	Wend

	If ListSize(gstZCLintRead()) = 0
		RemoveWindowTimer(#WINDOW_Main, #TIMER_ZCLintRead)
		ZC_FileRead_Free()

		If *gZCLintWaitSource And *gZCLintWaitSource = *ActiveSource And giZCLintWaitGen = giZCLintGen
			*gZCLintWaitSource	= 0
			*gZCLintPauseSource	= *ActiveSource
			ZC_Rules_PauseCheck(#True)
		EndIf

	EndIf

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
	Protected NewMap bSeen.b(), NewMap bListed.b(), sText.s, sPath.s, sFolder.s, iDir.i, iCount.i, sExt.s

	; [ZC-LintFolder] added 23/12/2026 - the folder's other files aren't all read yet: no note says "never used" until they are
	If IsProject = 0 And *ActiveSource\FileName$ <> ""
		sFolder = GetPathPart(*ActiveSource\FileName$)

		If bZC_Rules_FolderReady(sFolder, sFolder, #True) = #False
			ClearMap(bUnused())
			FreeMap(bSeen())		; cleanup
			FreeMap(bListed())
			ProcedureReturn
		EndIf

	EndIf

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
		ZC_Progress(sZC_Tr("Linter"), 85 + ListIndex(sIncludes()) * 15 / ListSize(sIncludes()), 100)	; [ZC-Progress] the other files: the last 15 %

		If sPath = "" Or FindMapElement(bSeen(), LCase(sPath))
			Continue
		EndIf

		bSeen(LCase(sPath))	= #True
		sFolder				= GetPathPart(sPath)

		If FindMapElement(bListed(), LCase(sFolder)) = 0		; [ZC-LintFolder] the dates of its folder's files in one go
			bListed(LCase(sFolder)) = #True
			ZC_DirFile_List(sFolder)
		EndIf

		If bZC_Rules_DiskText(sPath) = #False
			Continue
		EndIf

		ForEach bUnused()

			If FindString(gmZCLintText(), MapKey(bUnused())) And bZC_Rules_HasWord(gmZCLintText(), MapKey(bUnused()))	; (the first one without a copy of the text)
				DeleteMapElement(bUnused())
			EndIf

		Next

	Next

	FreeMap(bSeen())		; cleanup
	FreeMap(bListed())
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

;- ----- [ZC-LintSafeName] added 10/12/2026 - a suggested name must be safe to rename to
; The names used in the file, read once per check, the first time a name note is made:
;   "f:surl" = anywhere in the file, "3:surl" = in its 3rd procedure, "3!value" / "f!value" = in inline assembler (v_Value)
Global NewMap gmp_ZCRulesWord.b()
Global Dim garr_ZCRulesProc.i(0)	; each line's procedure (0 = none)
Global gbZCRulesWords.b				; #True: read for this check

Procedure ZC_Rules_WordsRead()
	Protected iLines.i = SendEditorMessage(#SCI_GETLINECOUNT), iLine.i, iProc.i, iCount.i, iStart.i, iLen.i
	Protected sLine.s, sCode.s, sWord.s, bAsm.b, *pChar.Character, *pStart

	ClearMap(gmp_ZCRulesWord())
	ReDim garr_ZCRulesProc.i(iLines)
	gbZCRulesWords = #True

	For iLine = 0 To iLines - 1
		sLine	= GetLine(iLine)
		bAsm	= Bool(Left(Trim(ReplaceString(sLine, #TAB$, " ")), 1) = "!")

		If bAsm
			sCode = LCase(sLine)
		Else
			sCode = LCase(sZC_Rules_Code(sLine))	; no strings, no comment

			Select sZC_Rules_FirstWord(sCode)
				Case "procedure", "procedurec", "proceduredll", "procedurecdll"
					iCount + 1
					iProc = iCount
			EndSelect

		EndIf

		garr_ZCRulesProc(iLine) = iProc

		If sCode <> ""
			*pChar = @sCode

			While *pChar\c

				If *pChar\c = '_' Or (*pChar\c >= 'a' And *pChar\c <= 'z')
					*pStart = *pChar

					While *pChar\c = '_' Or (*pChar\c >= 'a' And *pChar\c <= 'z') Or (*pChar\c >= '0' And *pChar\c <= '9')
						*pChar + SizeOf(Character)
					Wend

					sWord = PeekS(*pStart, (*pChar - *pStart) / SizeOf(Character))

					If bAsm

						If Mid(sWord, 2, 1) = "_" And Len(sWord) > 2	; v_Value, p_Buffer, a_Grid ...
							gmp_ZCRulesWord("f!" + Mid(sWord, 3))				= #True
							gmp_ZCRulesWord(Str(iProc) + "!" + Mid(sWord, 3))	= #True
						EndIf

					Else
						gmp_ZCRulesWord("f:" + sWord)				= #True
						gmp_ZCRulesWord(Str(iProc) + ":" + sWord)	= #True
					EndIf

				Else
					*pChar + SizeOf(Character)
				EndIf

			Wend

		EndIf

		If bAsm = #False And (sZC_Rules_FirstWord(sCode) = "endprocedure" Or bZC_Rules_HasWord(sCode, "endprocedure"))	; [ZC-LintAudit] + a procedure all on one line
			iProc = 0
		EndIf

	Next

EndProcedure

; a "consider prefixing" note made safe: "" when the name is used in inline assembler (the rename would miss it there);
; another name suggested when the first one is in use already. bLocal = the name belongs to the procedure iLine is in
Procedure.s sZC_Rules_SafeName(sNote.s, sName.s, iLine.i, bLocal.b)
	Protected sMark.s = " -> consider prefixing -> ", sScope.s = "f", sTail.s, sShown.s, sNew.s, sBare.s, sKey.s, sNext.s, iAt.i, iPos.i, iNumber.i

	iAt = FindString(sNote, sMark)

	If iAt = 0
		ProcedureReturn sNote
	EndIf

	If gbZCRulesWords = #False
		ZC_Rules_WordsRead()
	EndIf

	If bLocal And iLine <= ArraySize(garr_ZCRulesProc()) And garr_ZCRulesProc(iLine) > 0
		sScope = Str(garr_ZCRulesProc(iLine))
	EndIf

	If FindMapElement(gmp_ZCRulesWord(), sScope + "!" + sZC_Rules_NameKey(sName))
		ProcedureReturn ""
	EndIf

	; the new name: the last word of the note, up to its type or ()
	sTail	= Mid(sNote, iAt + Len(sMark))
	sShown	= StringField(sTail, CountString(sTail, " ") + 1, " ")
	sNew	= StringField(StringField(sShown, 1, "."), 1, "(")
	sBare	= RemoveString(sNew, "$")
	sKey	= sZC_Rules_NameKey(sNew)

	If sKey = "" Or sKey = sZC_Rules_NameKey(sName) Or FindMapElement(gmp_ZCRulesWord(), sScope + ":" + sKey) = 0
		ProcedureReturn sNote
	EndIf

	iNumber = 2

	While FindMapElement(gmp_ZCRulesWord(), sScope + ":" + sKey + Str(iNumber))
		iNumber + 1
	Wend

	sNext	= sBare + Str(iNumber) + Mid(sShown, Len(sBare) + 1)
	iPos	= Len(sTail) - Len(sShown)
	ProcedureReturn Left(sNote, iAt - 1) + " (" + sNew + " is already used here)" + sMark + Left(sTail, iPos) + sNext
EndProcedure

;- ----- [ZC-LintUndecl] added 18/12/2026 - 17. a typed first use with EnableExplicit on: "sKey.s = ..." declares nothing
; PureBasic then stops: "With 'EnableExplicit', variables have to be declared: sKey." - a type after the name is not a
; declaration. EnableExplicit often comes from the file that includes this one (PureBasicIncludes.pb and
; DebuggerIncludes.pb start with it), so that file is read too, down to its include line: its own Enable / DisableExplicit
; lines, and the last such line of each file it includes before this one (a file ending with DisableExplicit switches the
; check off for every file included after it).

Structure ZC_RulesSwitch
	qDate.q			; the file's date and size when it was read
	qSize.q
	iSwitch.i		; its last EnableExplicit (1) / DisableExplicit (0) line; -1 = none
EndStructure

Structure ZC_RulesInherit
	qWhen.q			; ElapsedMilliseconds() when it was worked out
	bExplicit.b		; included with EnableExplicit on
	sFrom.s			; the file that switched it on ("" = none)
EndStructure

Global NewMap gmp_ZCRulesSwitch.ZC_RulesSwitch()		; key = sZC_FileKey()
Global NewMap gmp_ZCRulesInherit.ZC_RulesInherit()	; key = sZC_FileKey()

#ZC_Rules_InheritKeep	= 30000		; ms an answer is kept (the Linter also runs when typing pauses)
#ZC_Rules_InheritDepth	= 3			; includers of includers looked at

; the last Enable / DisableExplicit line of a file on disk: 1 / 0, -1 = none (read again only when the file changes)
Procedure.i iZC_Rules_FileSwitch(sFile.s)
	Protected sKey.s = sZC_FileKey(sFile), qSize.q = FileSize(sFile), qDate.q, iFile.i, iFormat.i, iSwitch.i = -1, sLow.s

	If sKey = "" Or qSize < 0
		ProcedureReturn -1
	EndIf

	qDate = GetFileDate(sFile, #PB_Date_Modified)

	If FindMapElement(gmp_ZCRulesSwitch(), sKey) And gmp_ZCRulesSwitch()\qDate = qDate And gmp_ZCRulesSwitch()\qSize = qSize
		ProcedureReturn gmp_ZCRulesSwitch()\iSwitch
	EndIf

	iFile = ReadFile(#PB_Any, sFile)

	If iFile
		iFormat = ReadStringFormat(iFile)

		While Eof(iFile) = 0
			sLow = LCase(Trim(ReplaceString(ReadString(iFile, iFormat), #TAB$, " ")))

			If Left(sLow, 14) = "enableexplicit"
				iSwitch = 1
			ElseIf Left(sLow, 15) = "disableexplicit"
				iSwitch = 0
			EndIf

		Wend

		CloseFile(iFile)
	EndIf

	gmp_ZCRulesSwitch(sKey)\qDate	= qDate
	gmp_ZCRulesSwitch()\qSize		= qSize
	gmp_ZCRulesSwitch()\iSwitch		= iSwitch
	ProcedureReturn iSwitch
EndProcedure

; is sFile included with EnableExplicit on? Its includer is looked for in its folder and the one above (as Go to
; Definition does: sZC_IncTrail_Kids()); the first found is read down to its include line. *psFrom: the file that switched it on
Procedure.b bZC_Rules_ExplicitFrom(sFile.s, sRootDir.s, iDepth.i, *psFrom.String)
	Protected sTarget.s = sZC_FileKey(sFile), sDir.s, sUp.s, sFolder.s, sPath.s, sIncluder.s, sKids.s, sLine.s, sWord.s
	Protected sFound.s, sIncludePath.s, sIncDir.s, iFolder.i, iDir.i, iSeen.i, iKid.i, iFile.i, iFormat.i, iSwitch.i, bState.b

	*psFrom\s = ""

	If sTarget = "" Or iDepth > #ZC_Rules_InheritDepth
		ProcedureReturn #False
	EndIf

	sDir	= GetPathPart(sFile)
	sUp		= GetPathPart(Left(sDir, Len(sDir) - 1))

	For iFolder = 1 To 2

		If iFolder = 1
			sFolder = sDir
		Else
			sFolder = sUp
		EndIf

		If sIncluder <> "" Or sFolder = "" Or (iFolder = 2 And sZC_FileKey(sFolder) = sZC_FileKey(sDir))
			Continue
		EndIf

		If bZC_Rules_FolderReady(sFolder, sRootDir, Bool(iDepth = 0 And iFolder = 1 And IsProject = 0)) = #False	; [ZC-LintFolder] added 23/12/2026 - read a little at a time
			Continue
		EndIf

		iDir	= ExamineDirectory(#PB_Any, sFolder, "*.*")
		iSeen	= 0

		If iDir

			While sIncluder = "" And NextDirectoryEntry(iDir) And iSeen < #ZC_IncTrailMax

				If DirectoryEntryType(iDir) <> #PB_DirectoryEntry_File
					Continue
				EndIf

				sPath = sFolder + DirectoryEntryName(iDir)

				If iZC_IsCodeFile(sPath) = #False Or sZC_FileKey(sPath) = sTarget
					Continue
				EndIf

				iSeen + 1
				sKids = sZC_IncTrail_Kids(sPath, sRootDir)

				For iKid = 1 To CountString(sKids, #LF$)

					If sZC_FileKey(StringField(sKids, iKid, #LF$)) = sTarget
						sIncluder = sPath
						Break
					EndIf

				Next

			Wend

			FinishDirectory(iDir)
		EndIf

	Next

	If sIncluder = ""
		ProcedureReturn #False
	EndIf

	bState	= bZC_Rules_ExplicitFrom(sIncluder, sRootDir, iDepth + 1, *psFrom)	; what the includer starts with
	sIncDir	= GetPathPart(sIncluder)
	iFile	= ReadFile(#PB_Any, sIncluder)

	If iFile
		iFormat = ReadStringFormat(iFile)

		While Eof(iFile) = 0
			sLine = Trim(ReplaceString(ReadString(iFile, iFormat), #TAB$, " "))
			sWord = LCase(StringField(sLine, 1, " "))

			Select sWord
				Case "enableexplicit"
					bState		= #True
					*psFrom\s	= GetFilePart(sIncluder)

				Case "disableexplicit"
					bState		= #False
					*psFrom\s	= ""

				Case "includepath"
					sPath = sZC_IncludeExpr(Mid(sLine, Len(sWord) + 1), sIncluder)

					If sPath <> ""
						sIncludePath = ResolveRelativePath(sIncDir, sPath)
					EndIf

				Case "includefile", "xincludefile"
					sPath = sZC_IncludeExpr(Mid(sLine, Len(sWord) + 1), sIncluder)

					If sPath <> ""
						sFound = sZC_FindInclude(sPath, sIncludePath, sIncDir, sRootDir)

						If sFound <> ""

							If sZC_FileKey(sFound) = sTarget
								Break		; down to this file's include: what is switched on there is what it gets
							EndIf

							iSwitch = iZC_Rules_FileSwitch(sFound)

							If iSwitch = 1
								bState		= #True
								*psFrom\s	= GetFilePart(sFound)
							ElseIf iSwitch = 0
								bState		= #False
								*psFrom\s	= ""
							EndIf

						EndIf

					EndIf

			EndSelect

		Wend

		CloseFile(iFile)
	EndIf

	ProcedureReturn bState
EndProcedure

; the same, kept for #ZC_Rules_InheritKeep ms per file
Procedure.b bZC_Rules_InheritsExplicit(sFile.s, *psFrom.String)
	Protected sKey.s = sZC_FileKey(sFile), sRootDir.s, bExplicit.b

	*psFrom\s = ""

	If sKey = ""
		ProcedureReturn #False
	EndIf

	If FindMapElement(gmp_ZCRulesInherit(), sKey) And ElapsedMilliseconds() - gmp_ZCRulesInherit()\qWhen < #ZC_Rules_InheritKeep
		*psFrom\s = gmp_ZCRulesInherit()\sFrom
		ProcedureReturn gmp_ZCRulesInherit()\bExplicit
	EndIf

	If IsProject		; as ZC_BuildTargets() does
		sRootDir = GetPathPart(ProjectFile$)
	Else
		sRootDir = GetPathPart(sFile)
	EndIf

	bExplicit = bZC_Rules_ExplicitFrom(sFile, sRootDir, 0, *psFrom)

	If gbZCLintWait		; [ZC-LintFolder] not everything read yet: this answer isn't kept
		ProcedureReturn bExplicit
	EndIf

	gmp_ZCRulesInherit(sKey)\qWhen		= ElapsedMilliseconds()
	gmp_ZCRulesInherit()\bExplicit		= bExplicit
	gmp_ZCRulesInherit()\sFrom			= *psFrom\s
	ProcedureReturn bExplicit
EndProcedure

Procedure ZC_Rules_Check()
	Protected NewMap sNote.s()
	Protected NewList sName.s()
	Protected NewList stMade.ZC_RulesMade()
	Protected NewMap bFreed.b()				; every Free...() / CloseFile() call in the file: "freeimage(iimg)"
	Protected NewList stLoopList.ZC_RulesMade()	; [ZC-LintListLoop] rule 18: each NewList inside a loop
	Protected stOwn.ZC_RulesOwn				; [ZC-LeakOwn] the procedures, their parameters, where each name lives (PureBasic frees its maps)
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
	Protected sStatement.s, iIndex.i, iStatements.i, sKey.s, bOff.b, sLow.s	; iRules / iLints / iSpeeds = red / amber / blue notes [ZC-LintTags]
	Protected iTop.i, iLevel.i, iStyle.i, iByte.i, iLen.i, *Styles
	Protected bMaybeOnly.b		; [ZC-SpeedWorth] the [Speed?] notes, a line with only those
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
	Protected NewMap bReturned.b()				; [ZC-LintTestFix] names a procedure returns: "p3:pmem"
	Protected NewMap bLocal.b()					; [ZC-LintTestFix] each procedure's Protected names: "p3:pmem" (1 = a list / map / array)
	Protected sParams.s, sLocalKey.s			; [ZC-LintTestFix]
	Protected NewMap bForVar.b()				; [ZC-LintOneLetter] the names used as a For loop's counter in this file (small letters)
	Protected NewMap bClashed.b()				; [ZC-LintClashFirst] names with a [Clash] note: "12:mapname" (line:name, small letters)
	Protected sForLine.s, iForEnd.i				; [ZC-LintOneLetter]
	Protected sFreeCall.s, sScope.s				; [ZC-LeakScope] "freeimage(iimg)", the note's end
	Protected bNullCheck.b, iNullAt.i			; [ZC-RiskNull]
	Protected bProcEnds.b, sReturned.s, sDecl.s, sDeclKey.s, sTail.s, bMacro.b, sAsmName.s	; [ZC-LintAudit]

	ClearList(gstZCCleanMade())		; [ZC-Cleanup] a fresh list each check

	If *ActiveSource				; [ZC-LintStale] checked now: its notes in full colour again
		DeleteMapElement(gmp_ZCLintStale(), Str(*ActiveSource))
	EndIf

	gbZCLintWait	= #False			; [ZC-LintFolder] added 23/12/2026
	gbZCRulesWords = #False			; [ZC-LintSafeName] the file's names read again when needed
	giZCLintHeldLine = -1			; [ZC-LintHold] a full check shows every line (the pause check holds one back again after it)
	ZC_FreezeStep(#ZC_St_LintCheck)	; [ZC-Freeze] added 05/12/2026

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
		FreeMap(bReturned())	; [ZC-LintTestFix]
		FreeMap(bLocal())
		FreeMap(bForVar())	; [ZC-LintOneLetter]
		FreeMap(bClashed())	; [ZC-LintClashFirst]
		ProcedureReturn
	EndIf

	; [ZC-LintDollar] added 10/12/2026 - URL and url$ in one procedure: two different variables, easily taken for one
	Protected NewMap sPlain.s(), NewMap sDollar.s()	; "module|procedure|name" -> "line|name as written", the first one seen
	Protected bTwinOff.b, bTwinSkip.b, sTwinMod.s, sTwinKey.s, sTwin.s, sBefore.s, sAfter.s, iAt.i

	; [ZC-LintUndecl] 17. what is declared so far ("g:name" Global / Threaded, "m:name" main code, "p3:name" procedure 3),
	; the typed first uses not declared, the Globals of other files
	Protected NewMap bUdDecl.b(), NewMap bUdElse.b(), NewList stUdCand.ZC_RulesVar(), NewList stUdVar.ZC_RulesVar()
	Protected NewList stUdTarget.ZC_JumpTarget(), stUdFrom.String, *UdParser.ParserData, *UdItem.SourceItem
	Protected bUdExplicit.b, bUdInherit.b, sUdLine.s, sUdStat.s, sUdScope.s, sUdKey.s, sUdParams.s, sUdWhat.s, sUdHow.s
	Protected iUdIndex.i, iUdCount.i, iUdLine.i, iReUdTyped.i, iUdNext.i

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

		sForLine = LCase(Trim(ReplaceString(sLine, #TAB$, " ")))	; [ZC-LintOneLetter] "For i = 1 To 10": i is a counter

		If Left(sForLine, 4) = "for "
			sForLine	= LTrim(Mid(sForLine, 5))
			iForEnd		= FindString(sForLine, "=")

			If iForEnd > 1
				sForLine = Trim(Left(sForLine, iForEnd - 1))

				If FindString(sForLine, ".")
					sForLine = StringField(sForLine, 1, ".")
				EndIf

				bForVar(RemoveString(sForLine, "$")) = #True
			EndIf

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
		FreeMap(bReturned())	; [ZC-LintTestFix]
		FreeMap(bLocal())
		FreeMap(bForVar())	; [ZC-LintOneLetter]
		FreeMap(bClashed())	; [ZC-LintClashFirst]
		ProcedureReturn
	EndIf

	; [ZC-LintUndecl] no EnableExplicit line here: is it switched on by the file that includes this one?
	If bExplicit = #False And *ActiveSource\FileName$ <> ""
		bUdInherit = bZC_Rules_InheritsExplicit(*ActiveSource\FileName$, @stUdFrom)
	EndIf

	bUdExplicit	= bUdInherit
	iReUdTyped	= CreateRegularExpression(#PB_Any, "^\s*(\*?[A-Za-z_]\w*)\.([A-Za-z_]\w*)\s*=")	; [ZC-LintUndecl] sKey.s = ... / *p.Point = ...

	; [ZC-Lint] 5. EnableExplicit (your own .pb files; an include gets it from the file that includes it)
	If bOwn And bExplicit = #False And bUdInherit = #False And gbZCLintWait = #False And LCase(GetExtensionPart(*ActiveSource\FileName$)) = "pb"	; [ZC-LintUndecl] + not switched on by its includer
		ZC_Rules_Note(sNote(), 0, "[Advisory] no EnableExplicit in this file - a mistyped variable name would quietly make a new variable")
	EndIf

	iReProc		= CreateRegularExpression(#PB_Any, "^\s*Procedure(?:C|DLL|CDLL)?(?:\.(\w+))?\s+(\*?\w+\$?)\s*\((.*)\)", #PB_RegularExpression_NoCase)
	iReDecl		= CreateRegularExpression(#PB_Any, "^\s*(Protected|Global|Define|Static|Shared|Threaded)(?:\.(\w+))?\s+(.*)$", #PB_RegularExpression_NoCase)	; [ZC-Lint] + groups 1 (keyword) and 2 (default type)
	iReConst	= CreateRegularExpression(#PB_Any, "^\s*#(\w+\$?)\s*=", #PB_RegularExpression_NoCase)
	iReNew		= CreateRegularExpression(#PB_Any, "\b(NewList|NewMap|Dim)\s+(\*?\w+\$?)", #PB_RegularExpression_NoCase)
	; [ZC-RiskNull] + ReceiveHTTPMemory 09/12/2026
	iReAssign	= CreateRegularExpression(#PB_Any, "(\*?[A-Za-z_][\w\\]*\$?)(?:\.\w+)?\s*=\s*(Allocate(?:Memory|Structure)|ReceiveHTTPMemory|(?:Create|Load|Catch|Copy|Grab)Image|LoadFont|Create(?:Mutex|Semaphore|RegularExpression|XML|JSON|File)|(?:Load|Catch|Parse)(?:XML|JSON)|OpenFile|ReadFile)\s*\(", #PB_RegularExpression_NoCase)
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
	iReFree		= CreateRegularExpression(#PB_Any, "(free(?:memory|structure|image|font|mutex|semaphore|regularexpression|xml|json|list|map|array)|closefile|clearlist)\(([^()]*(?:\(\))?)\)")	; [ZC-LintListLoop] + clearlist

	If iReProc And iReDecl And iReConst And iReNew And iReAssign And iReConstId And iReFree And iReWord And iRePeek And iReStrAdd And iReAsmData And iReAsmLabel And iReAsmJump And iRePbJump And iReDeclare And iReInclude	; [ZC-Lint] + 3  [ZC-LintUnused] + 2

		ZC_Rules_ConstRead()	; [ZC-LintAudit] the constants' values, for the size of loops

		For iLine = 0 To iLines - 1

			If iLine & 63 = 0		; [ZC-Progress] added 10/12/2026 - the progress bar: the lines are the first 85 %
				ZC_Progress(sZC_Tr("Linter"), iLine * 85 / iLines, 100)
			EndIf

			sLine	= GetLine(iLine)
			sCode	= sZC_Rules_Code(sLine)

			If bProcEnds		; [ZC-LintAudit] the line before was a whole procedure: out of it now
				bProcEnds	= #False
				bInProc		= #False
				iLoop		= 0
				sLoopChain	= ""
			EndIf
			sText	= LCase(RemoveString(RemoveString(sCode, " "), #TAB$))		; the code in small letters, no spaces

			; the Free...() calls (from every line: something made on a checked line can be freed on any)
			If ExamineRegularExpression(iReFree, sText)

				While NextRegularExpressionMatch(iReFree)
					bFreed(RegularExpressionGroup(iReFree, 1) + "(" + RegularExpressionGroup(iReFree, 2) + ")") = #True

					If bInProc	; [ZC-LintTestFix] and in which procedure: a local is only freed by its own procedure
						bFreed("p" + Str(iProc) + ":" + RegularExpressionGroup(iReFree, 1) + "(" + RegularExpressionGroup(iReFree, 2) + ")") = #True
					EndIf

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

			; [ZC-LintAudit] added 10/12/2026 - Procedure X() : ... : EndProcedure on one line ends here
			If Left(sFirst, 9) = "procedure" And sFirst <> "procedurereturn" And bZC_Rules_HasWord(LCase(sCode), "endprocedure")
				bProcEnds = #True
			EndIf

			; [ZC-LintAudit] what this line's ProcedureReturn gives back ("If *p = 0 : ProcedureReturn : EndIf" returns nothing)
			sReturned = ""

			If FindString(LCase(sCode), "procedurereturn")

				For iIndex = 1 To CountString(sCode, ":") + 1
					sText = Trim(ReplaceString(StringField(sCode, iIndex, ":"), #TAB$, " "))

					If LCase(Left(sText, 15)) = "procedurereturn"
						sReturned + " " + LCase(ReplaceString(Mid(sText, 16), "*", " "))
					EndIf

				Next

			EndIf

			; [ZC-LintAudit] a declaration that goes on from the line above (it ended with a comma): read with its keyword
			sDecl = sCode

			If sDeclKey <> ""
				sDecl = sDeclKey + " " + Trim(ReplaceString(sCode, #TAB$, " "))
			EndIf

			sTail = Trim(ReplaceString(sDecl, #TAB$, " "))

			If Right(sTail, 1) = ","

				If sDeclKey = ""

					Select sFirst
						Case "protected", "global", "define", "static", "threaded"
							sDeclKey = StringField(sTail, 1, " ")
					EndSelect

				EndIf

			Else
				sDeclKey = ""
			EndIf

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

			If sFirst = "macro"		; [ZC-LintAudit]
				bMacro = #True
			EndIf

			; [ZC-LintDollar] the fields of a structure, the parameters of an import / a prototype ... aren't variables
			bTwinSkip = Bool(bMacro Or bTwinOff Or Left(Trim(ReplaceString(sCode, #TAB$, " ")), 1) = "!")

			Select sFirst
				Case "structure", "interface", "import", "importc"
					bTwinOff	= #True
					bTwinSkip	= #True
				Case "endstructure", "endinterface", "endimport"
					bTwinOff = #False
				Case "module", "declaremodule"
					sTwinMod	= LCase(Trim(ReplaceString(sCode, #TAB$, " ")))
					bTwinSkip	= #True
				Case "endmodule", "enddeclaremodule"
					sTwinMod = ""
				Case "declare", "declarec", "declaredll", "declarecdll", "prototype", "prototypec"
					bTwinSkip = #True
			EndSelect

			If sFirst = "structure" And bZC_Rules_HasWord(LCase(sCode), "endstructure")
				bTwinOff = #False
			EndIf

			If sTwinMod <> ""
				sTwinMod = StringField(sTwinMod, CountString(sTwinMod, " ") + 1, " ")		; its name
			EndIf

			; [ZC-Lint] every name on the line counts as a use (the declarations are taken off later)
			If ExamineRegularExpression(iReWord, LCase(sCode))

				While NextRegularExpressionMatch(iReWord)
					iUse("f:" + RegularExpressionMatchString(iReWord)) + 1

					; [ZC-LintDollar] not a field (\name), a constant (#NAME), a type (.name), part of a number ($FF, 1e5), 'a', a call or Module::
					If bTwinSkip = #False
						iAt		= RegularExpressionMatchPosition(iReWord)
						sBefore	= ""

						If iAt > 1
							sBefore = Mid(sCode, iAt - 1, 1)
						EndIf

						sTwin	= Mid(sCode, iAt, RegularExpressionMatchLength(iReWord))
						sAfter	= LTrim(ReplaceString(Mid(sCode, iAt + Len(sTwin), 40), #TAB$, " "))

						If Left(sAfter, 1) = "$"
							sAfter	= LTrim(Mid(sAfter, 2))
							sTwin	+ "$"
						EndIf

						If (sBefore = "" Or FindString("\#.$'0123456789", sBefore) = 0) And (iAt < 3 Or Mid(sCode, iAt - 2, 2) <> "::") And Left(sAfter, 1) <> "(" And Left(sAfter, 2) <> "::"
							sTwinKey = sTwinMod + "|" + Str(iProc * bInProc) + "|" + RegularExpressionMatchString(iReWord)

							If Right(sTwin, 1) = "$"

								If FindMapElement(sDollar(), sTwinKey) = 0
									sDollar(sTwinKey) = Str(iLine) + "|" + sTwin
								EndIf

							ElseIf FindMapElement(sPlain(), sTwinKey) = 0 And IsBasicKeyword(sTwin) = 0	; (Case$ beside the keyword Case is no look-alike)
								sPlain(sTwinKey) = Str(iLine) + "|" + sTwin
							EndIf

						EndIf

					EndIf

					; [ZC-LintAudit] used in inline assembler ("!MOV eax, [p.v_iCount]") or in a Macro's text: a use too
					If Left(Trim(ReplaceString(sCode, #TAB$, " ")), 1) = "!"
						sAsmName = RegularExpressionMatchString(iReWord)

						If Len(sAsmName) > 2 And Mid(sAsmName, 2, 1) = "_"
							iUse("f:" + Mid(sAsmName, 3)) + 1
							iUse("p" + Str(iProc) + ":" + Mid(sAsmName, 3)) + 1
						EndIf

					EndIf

					If bMacro
						iUse("m:" + RegularExpressionMatchString(iReWord)) + 1
					EndIf

					If bInProc
						iUse("p" + Str(iProc) + ":" + RegularExpressionMatchString(iReWord)) + 1

						If sReturned <> "" And bZC_Rules_HasWord(sReturned, RegularExpressionMatchString(iReWord))	; [ZC-LintTestFix] returned: the caller frees it (also "If x : ProcedureReturn *p") [ZC-LintAudit] what is after ProcedureReturn (was any name on its line)
							bReturned("p" + Str(iProc) + ":" + RegularExpressionMatchString(iReWord)) = #True
						EndIf

					EndIf

				Wend

			EndIf

			If sFirst = "endmacro" Or (bMacro And bZC_Rules_HasWord(LCase(sCode), "endmacro"))	; [ZC-LintAudit]
				bMacro = #False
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

			; [ZC-LintUndecl] 17. (from every line - the IDE's own lines too: what won't compile matters everywhere)
			; a procedure's parameters are declared in it
			sUdStat = ""

			If Left(sFirst, 9) = "procedure" And sFirst <> "procedurereturn"	; [ZC-LintParamLines] added 23/12/2026 - parameters over several lines: all of them (only the first line was read)
				iUdNext	= iLine
				sUdStat	= sZC_Rules_OwnLine(@iUdNext, iLines - 1)
			EndIf

			If sUdStat <> "" And ExamineRegularExpression(iReProc, sUdStat) And NextRegularExpressionMatch(iReProc)
				sUdParams = "," + ReplaceString(RegularExpressionGroup(iReProc, 3), #TAB$, " ")

				While FindString(sUdParams, ", ")
					sUdParams = ReplaceString(sUdParams, ", ", ",")
				Wend

				sUdParams = ReplaceString(sUdParams, ",list ", ",NewList ", #PB_String_NoCase)
				sUdParams = ReplaceString(sUdParams, ",map ", ",NewMap ", #PB_String_NoCase)
				sUdParams = ReplaceString(sUdParams, ",array ", ",Dim ", #PB_String_NoCase)
				ClearList(stUdVar())
				ZC_Rules_SplitDecl(Mid(sUdParams, 2), stUdVar())

				ForEach stUdVar()
					bUdDecl("p" + Str(iProc) + ":" + LCase(stUdVar()\sName)) = #True
				Next

			EndIf

			; each statement: Enable / DisableExplicit, a declaration, a typed first use
			If bTwinSkip = #False And iReUdTyped
				sUdLine		= ReplaceString(sCode, "::", "..")
				iUdCount	= CountString(sUdLine, ":") + 1

				If bInProc
					sUdScope = "p" + Str(iProc) + ":"
				Else
					sUdScope = "m:"
				EndIf

				For iUdIndex = 1 To iUdCount

					If iUdIndex = 1
						sUdStat = StringField(ReplaceString(sDecl, "::", ".."), 1, ":")	; with its keyword when it goes on from the line above
					Else
						sUdStat = StringField(sUdLine, iUdIndex, ":")
					EndIf

					Select sZC_Rules_FirstWord(sUdStat)
						Case "enableexplicit"	: bUdExplicit = #True
						Case "disableexplicit"	: bUdExplicit = #False
					EndSelect

					If ExamineRegularExpression(iReDecl, sUdStat) And NextRegularExpressionMatch(iReDecl)
						sUdKey = LCase(RegularExpressionGroup(iReDecl, 1))
						ClearList(stUdVar())
						ZC_Rules_SplitDecl(RegularExpressionGroup(iReDecl, 3), stUdVar())

						ForEach stUdVar()

							If sUdKey = "global" Or sUdKey = "threaded"
								bUdDecl("g:" + LCase(stUdVar()\sName)) = #True
							Else
								bUdDecl(sUdScope + LCase(stUdVar()\sName)) = #True
							EndIf

						Next

					ElseIf ExamineRegularExpression(iReNew, sUdStat)

						While NextRegularExpressionMatch(iReNew)
							bUdDecl(sUdScope + LCase(RegularExpressionGroup(iReNew, 2))) = #True
						Wend

					EndIf

					If ExamineRegularExpression(iReUdTyped, sUdStat) And NextRegularExpressionMatch(iReUdTyped)
						sUdKey = LCase(RegularExpressionGroup(iReUdTyped, 1))

						If FindMapElement(bUdDecl(), sUdScope + sUdKey) = 0 And FindMapElement(bUdDecl(), "g:" + sUdKey) = 0

							If bUdExplicit		; refused - looked for in the other files once the file is read
								AddElement(stUdCand())
								stUdCand()\sName	= RegularExpressionGroup(iReUdTyped, 1)
								stUdCand()\sTypeAs	= RegularExpressionGroup(iReUdTyped, 2)
								stUdCand()\iLine	= iLine
								stUdCand()\sScope	= sUdScope
							EndIf

							bUdDecl(sUdScope + sUdKey) = #True	; explicit off: this declares it; on: noted once
						EndIf

					EndIf

				Next

			EndIf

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
					ElseIf Right(sText, 1) = "$" Or (Left(sText, 1) = "s" And Mid(sText, 2, 1) >= "A" And Mid(sText, 2, 1) <= "Z") Or (Left(sText, 2) = "gs" And Mid(sText, 3, 1) >= "A" And Mid(sText, 3, 1) <= "Z") Or (bInProc And FindMapElement(iUse(), "s:" + Str(iProc) + ":" + LCase(sText))) Or FindMapElement(iUse(), "s:0:" + LCase(sText))	; [ZC-FreshStr] ElseIf (was If) [ZC-LintAudit] + any name declared as a string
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
				sText = sZC_Rules_SafeName(sText, RegularExpressionGroup(iReProc, 2), iLine, #False)	; [ZC-LintAudit] never a name already used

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
						bClashed(Str(iLine) + ":" + sZC_Rules_NameKey(sName())) = #True													; [ZC-LintClashFirst]
						ZC_Rules_Under(stUnder(), iLine, sFull, #ZC_Rules_IndAmber)														; [ZC-LintUnder]
					EndIf

				Next

				; [ZC-LintTestFix] 6. the parameters' prefixes and camelCase, as for variables (itotal.i / Text.s / List Names.s());
				; "List x" is read as "NewList x" so SplitDecl gives its kind. Pointers and untyped names aren't checked
				sParams = "," + ReplaceString(RegularExpressionGroup(iReProc, 3), #TAB$, " ")

				While FindString(sParams, ", ")
					sParams = ReplaceString(sParams, ", ", ",")
				Wend

				sParams = ReplaceString(sParams, ",list ", ",NewList ", #PB_String_NoCase)
				sParams = ReplaceString(sParams, ",map ", ",NewMap ", #PB_String_NoCase)
				sParams = ReplaceString(sParams, ",array ", ",Dim ", #PB_String_NoCase)
				ClearList(stPtrVar())
				ZC_Rules_SplitDecl(Mid(sParams, 2), stPtrVar())

				ForEach stPtrVar()

					If stPtrVar()\sType = "s" And stPtrVar()\sKind = ""		; [ZC-LintAudit] a string, whatever its name
						iUse("s:" + Str(iProc) + ":" + LCase(stPtrVar()\sName)) = 1
					EndIf

					sText = sZC_Rules_VarPrefix(stPtrVar()\sName, stPtrVar()\sType, "", stPtrVar()\sKind, #False, stPtrVar()\sTypeAs)	; [ZC-LintStructCase] + as written
					sText = sZC_Rules_SafeName(sText, stPtrVar()\sName, iLine, #True)	; [ZC-LintSafeName]

					If FindMapElement(bClashed(), Str(iLine) + ":" + sZC_Rules_NameKey(stPtrVar()\sName))		; [ZC-LintClashFirst] the [Clash] note says enough
						sText = ""
					EndIf

					If sText <> ""
						ZC_Rules_Note(sNote(), iLine, sText)
						ZC_Rules_Under(stUnder(), iLine, stPtrVar()\sName, #ZC_Rules_IndGreen)
					EndIf

				Next

			EndIf

			; 2. declared variables
			If ExamineRegularExpression(iReDecl, sDecl) And NextRegularExpressionMatch(iReDecl)
				ClearList(sName())
				ZC_Rules_SplitNames(RegularExpressionGroup(iReDecl, 3), sName())	; [ZC-Lint] group 3 (was 1)

				ForEach sName()
					sKind = sZC_Rules_Clash(sName(), #False)

					If sKind <> ""
						ZC_Rules_Note(sNote(), iLine, "[Clash] " + sName() + " uses the same name as " + sKind)	; [ZC-LintTags] (was "[Danger] the name ... is ")
						bClashed(Str(iLine) + ":" + sZC_Rules_NameKey(sName())) = #True							; [ZC-LintClashFirst]
						ZC_Rules_Under(stUnder(), iLine, sName(), #ZC_Rules_IndAmber)										; [ZC-LintUnder]
					EndIf

				Next

			EndIf

			; [ZC-LintPtrDef] 13. "Protected.i *p, x": the keyword's type goes to the pointers too - PureBasic stops there
			If ExamineRegularExpression(iReDecl, sDecl) And NextRegularExpressionMatch(iReDecl)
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
			If ExamineRegularExpression(iReDecl, sDecl) And NextRegularExpressionMatch(iReDecl)
				sKey     = LCase(RegularExpressionGroup(iReDecl, 1))
				sDefault = LCase(RegularExpressionGroup(iReDecl, 2))
				iIndex   = ListSize(stVar())
				ZC_Rules_SplitDecl(RegularExpressionGroup(iReDecl, 3), stVar())

				If SelectElement(stVar(), iIndex)	; the ones just added

					Repeat

						If stVar()\sType = ""
							stVar()\sType = sDefault
						EndIf

						If stVar()\sType = "s" And stVar()\sKind = ""		; [ZC-LintAudit] a string, whatever its name

							If bInProc And sKey <> "global"
								iUse("s:" + Str(iProc) + ":" + LCase(stVar()\sName)) = 1
							Else
								iUse("s:0:" + LCase(stVar()\sName)) = 1
							EndIf

						EndIf

						stVar()\iLine    = iLine
						stVar()\sKeyword = sKey

						If bInProc And (sKey = "protected" Or sKey = "static")
							stVar()\sScope = "p" + Str(iProc) + ":"
						ElseIf bInProc = #False And sKey = "define"
							stVar()\sScope = "f:"
						EndIf

						If sKey <> "shared"
							sText = sZC_Rules_VarPrefix(stVar()\sName, stVar()\sType, sKey, stVar()\sKind, Bool(FindMapElement(bForVar(), LCase(RemoveString(stVar()\sName, "$")))), stVar()\sTypeAs)	; [ZC-LintFull] + its kind [ZC-LintOneLetter] + a For counter? [ZC-LintStructCase] + as written
							sText = sZC_Rules_SafeName(sText, stVar()\sName, iLine, Bool(Left(stVar()\sScope, 1) = "p"))	; [ZC-LintSafeName]

							If FindMapElement(bClashed(), Str(iLine) + ":" + sZC_Rules_NameKey(stVar()\sName))	; [ZC-LintClashFirst] the [Clash] note says enough
								sText = ""
							EndIf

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

					; [ZC-LintListLoop] added 23/12/2026 - 18. noted once the file is read, if it is never cleared or freed there
					If iLoop > 0 And LCase(RegularExpressionGroup(iReNew, 1)) = "newlist" And sFirst <> "static" And FindString(StringField(Mid(sCode, RegularExpressionMatchPosition(iReNew) + RegularExpressionMatchLength(iReNew)), 1, " "), "\") = 0
						AddElement(stLoopList())
						stLoopList()\iLine	= iLine
						stLoopList()\iProc	= iWhere
						stLoopList()\sWhat	= RegularExpressionGroup(iReNew, 2) + "()"
					EndIf

					If LCase(RegularExpressionGroup(iReNew, 1)) = "dim" And FindString(LCase(sCode), "static")
						Continue										; a Static array lives as long as the program: not freed
					EndIf

					If bInProc And sFirst <> "global"					; [ZC-LeakScope] added 09/12/2026 - inside a procedure (not Global): local, PureBasic frees it at the end
						Continue
					EndIf


					AddElement(stMade())
					stMade()\iLine	= iLine
					stMade()\iProc	= iWhere		; [ZC-Cleanup]
					stMade()\sMade	= RegularExpressionGroup(iReNew, 1)			; [ZC-LeakFix] 07/12/2026 the maker was never filled in, so nothing was ever found unfreed
					stMade()\sFree	= sZC_Rules_Freer(stMade()\sMade)
					stMade()\sWhat	= RegularExpressionGroup(iReNew, 2) + "()"
				Wend

			EndIf

			If ExamineRegularExpression(iReAssign, sCode)

				While NextRegularExpressionMatch(iReAssign)

					If iWhere = 0		; [ZC-LintFred] 22/12/2026 made once in the main code (x = LoadFont(#PB_Any, ...) at the top): it lives as long as the program - not a leak
						Continue
					EndIf

					AddElement(stMade())
					stMade()\iLine	= iLine
					stMade()\iProc	= iWhere		; [ZC-Cleanup]
					stMade()\sMade	= RegularExpressionGroup(iReAssign, 2)		; [ZC-LeakFix] 07/12/2026 the maker was never filled in, so nothing was ever found unfreed
					stMade()\sWhat	= RegularExpressionGroup(iReAssign, 1)
					stMade()\sFree	= sZC_Rules_OwnFreer(stMade()\sMade, stMade()\sWhat, sCode, RegularExpressionMatchPosition(iReAssign), RegularExpressionMatchLength(iReAssign))	; [ZC-LeakOwn] 23/12/2026 "" for a constant number or a field (was sZC_Rules_Freer())
				Wend

			EndIf

			If ExamineRegularExpression(iReConstId, sCode)

				While NextRegularExpressionMatch(iReConstId)

					If #False			; [ZC-LintFred] 22/12/2026 a constant number (LoadFont(#FONT_Code, ...)) is never a leak: making it again frees the old one (was: <> "#pb_any")
						AddElement(stMade())
						stMade()\iLine	= iLine
						stMade()\iProc	= iWhere		; [ZC-Cleanup]
						stMade()\sMade	= RegularExpressionGroup(iReConstId, 1)		; [ZC-LeakFix] 07/12/2026 the maker was never filled in, so nothing was ever found unfreed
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

		; [ZC-LintUndecl] 17. not declared in this file: a Global / Threaded (or, for main code, any declaration) in another
		; of the files Go to Definition searches is fine. Only looked for when there is something to note (it is rare)
		If ListSize(stUdCand()) > 0
			ZC_BuildTargets(stUdTarget())

			ForEach stUdTarget()

				If stUdTarget()\iKind = #ZC_Jump_Active		; this file: read above, line by line
					Continue
				EndIf

				*UdParser = iZC_TargetParser(@stUdTarget())

				If *UdParser = 0 Or *UdParser\SourceItemArray = 0
					Continue
				EndIf

				For iUdLine = 0 To *UdParser\SourceItemCount - 1
					*UdItem = *UdParser\SourceItemArray\Line[iUdLine]\First

					While *UdItem

						Select *UdItem\Type
							Case #ITEM_Variable, #ITEM_Array, #ITEM_LinkedList, #ITEM_Map

								Select *UdItem\Scope
									Case #SCOPE_GLOBAL, #SCOPE_THREADED
										bUdElse("g:" + LCase(RemoveString(*UdItem\Name$, "*"))) = #True
									Case #SCOPE_UNKNOWN, #SCOPE_SHARED
										; a use, or Shared (a Global somewhere else)
									Default
										bUdElse("m:" + LCase(RemoveString(*UdItem\Name$, "*"))) = #True
								EndSelect

						EndSelect

						*UdItem = *UdItem\Next
					Wend

				Next

			Next

			ForEach stUdCand()
				sUdKey = LCase(RemoveString(stUdCand()\sName, "*"))

				If FindMapElement(bUdElse(), "g:" + sUdKey) Or (stUdCand()\sScope = "m:" And FindMapElement(bUdElse(), "m:" + sUdKey))
					Continue
				EndIf

				sUdWhat = stUdCand()\sName + "." + stUdCand()\sTypeAs

				If stUdCand()\sScope = "m:"
					sUdHow = "Define " + sUdWhat + " before it"
				Else
					sUdHow = "Protected " + sUdWhat + " at the top of the procedure, then " + stUdCand()\sName + " = ..."
				EndIf

				If stUdFrom\s <> ""
					sUdLine = " (" + stUdFrom\s + " switches it on for this file)"
				Else
					sUdLine = ""
				EndIf

				ZC_Rules_Note(sNote(), stUdCand()\iLine, "[Risk] PureBasic won't compile this - EnableExplicit is on" + sUdLine + " and " + sUdWhat + " = ... doesn't declare " + stUdCand()\sName + " (a type after the name isn't a declaration): " + #DQUOTE$ + "variables have to be declared" + #DQUOTE$ + " -> consider " + sUdHow)
				ZC_Rules_Under(stUnder(), stUdCand()\iLine, sUdWhat, #ZC_Rules_IndRed)
			Next

		EndIf

		; [ZC-LintDollar] 16. the same name with and without a $: noted once, on the one that comes second
		ForEach sDollar()

			If bOwn And FindMapElement(sPlain(), MapKey(sDollar()))
				sTwin	= StringField(sPlain(), 2, "|")
				iAt	= Val(sPlain())

				If Val(sDollar()) >= iAt
					iAt	= Val(sDollar())
					sTwin	= StringField(sDollar(), 2, "|")
				EndIf

				ZC_Rules_Note(sNote(), iAt, "[Risk] " + StringField(sPlain(), 2, "|") + " and " + StringField(sDollar(), 2, "|") + " are two different variables - in PureBasic the $ is part of the name, so each has its own value -> if they are meant to be one, write both the same way")
				ZC_Rules_Under(stUnder(), iAt, sTwin, #ZC_Rules_IndRed)
			EndIf

		Next

		; [ZC-Lint] 6. used again? (its own declaration is one of the counted uses)
		ForEach stVar()

			If stVar()\sScope <> ""
				sKey = stVar()\sScope + LCase(RemoveString(RemoveString(stVar()\sName, "*"), "$"))

				If (FindMapElement(iUse(), sKey) = 0 Or iUse() <= 1) And FindMapElement(iUse(), "m:" + StringField(sKey, 2, ":")) = 0	; [ZC-LintAudit] + not used by a Macro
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

						If FindString(LCase(sZC_Rules_Code(GetLine(stProc()\iLine))), "endprocedure")	; [ZC-LintAudit] all on one line
							Break
						EndIf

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
		; [ZC-LintTestFix] each procedure's own (Protected) names: 2 = a list / map / array (PureBasic frees those when it returns)
		ForEach stVar()

			If stVar()\sKeyword = "protected" And Left(stVar()\sScope, 1) = "p"
				sLocalKey = stVar()\sScope + LCase(RemoveString(RemoveString(stVar()\sName, "*"), "$"))

				If stVar()\sKind <> ""
					bLocal(sLocalKey) = 2
				Else
					bLocal(sLocalKey) = 1
				EndIf

			EndIf

		Next

		; [ZC-LintListLoop] added 23/12/2026 - 18. NewList again on a list with items in it: PureBasic makes a new one and the old
		; items are lost (measured on 6.50, ASM and C; NewMap and Dim free theirs)
		ForEach stLoopList()
			sWhat = LCase(stLoopList()\sWhat) + ")"

			If stLoopList()\iProc > 0
				sLocalKey = "p" + Str(stLoopList()\iProc) + ":"
			Else
				sLocalKey = ""
			EndIf

			If FindMapElement(bFreed(), sLocalKey + "clearlist(" + sWhat) = 0 And FindMapElement(bFreed(), sLocalKey + "freelist(" + sWhat) = 0
				ZC_Rules_Note(sNote(), stLoopList()\iLine, "[Risk] NewList " + stLoopList()\sWhat + " in a loop - each time round, the items it had stay in memory and are lost -> consider ClearList(" + stLoopList()\sWhat + ") at the end of the loop")
				ZC_Rules_Under(stUnder(), stLoopList()\iLine, stLoopList()\sWhat, #ZC_Rules_IndRed)
			EndIf

		Next

		; [ZC-LeakOwn] added 23/12/2026 - where the file's names live (only when something was made)
		If ListSize(stMade()) > 0
			stOwn\bExplicit = Bool(bExplicit Or bUdInherit)
			ZC_Rules_OwnRead(@stOwn)
		EndIf

		ForEach stMade()

			; [ZC-LeakOwn] kept by something that outlives the procedure, or freed another way: not a leak
			If stMade()\sFree <> "" And stMade()\iProc > 0

				If FindMapElement(bFreed(), LCase(stMade()\sFree) + "(#pb_all)") Or FindMapElement(bReturned(), "p" + Str(stMade()\iProc) + ":" + sZC_Rules_OwnKey(stMade()\sWhat)) Or bZC_Rules_OwnElse(@stOwn, stMade()\iLine, stMade()\iProc, LCase(stMade()\sWhat), LCase(stMade()\sFree))
					stMade()\sFree = ""
				EndIf

			EndIf

			sWhat	= LCase(stMade()\sFree + "(" + RemoveString(RemoveString(stMade()\sWhat, " "), #TAB$) + ")")
			sKind	= ""	; [ZC-LintTestFix] "" = in this file, else "in its procedure"

			; [ZC-LintTestFix] a procedure's own local: freed by PureBasic (list / map / array), by the caller (returned), or it must be
			; freed in its own procedure - a Free of the same name in another procedure doesn't count
			If stMade()\sFree <> "" And stMade()\iProc > 0
				sLocalKey = "p" + Str(stMade()\iProc) + ":" + LCase(RemoveString(RemoveString(RemoveString(RemoveString(stMade()\sWhat, "*"), "$"), "("), ")"))

				If FindMapElement(bLocal(), sLocalKey)

					If bLocal() = 2 Or FindMapElement(bReturned(), sLocalKey)
						Continue
					EndIf

					sKind = " in its procedure"
					sWhat = "p" + Str(stMade()\iProc) + ":" + sWhat
				EndIf

			EndIf

			If stMade()\sFree <> "" And FindMapElement(bFreed(), sWhat) = 0

				If sKind = ""	; [ZC-LintTestFix]
					sKind = " in this file"
				EndIf

				ZC_Rules_Note(sNote(), stMade()\iLine, "[Leak] " + stMade()\sMade + " " + stMade()\sWhat + " - no " + stMade()\sFree + "(" + stMade()\sWhat + ")" + sKind + #ZC_Rules_CleanTip$)	; [ZC-LintTags] (was [Danger])  [ZC-LintTestFix] + sKind (was " in this file")
				ZC_Rules_Under(stUnder(), stMade()\iLine, stMade()\sWhat, #ZC_Rules_IndRed)																									; [ZC-LintUnder]

				If FindString(LCase(RemoveString(RemoveString(GetLine(stMade()\iLine), " "), #TAB$)), ";lint-ok") = 0	; [ZC-Cleanup] (a silenced line is not handed over)
					AddElement(gstZCCleanMade())
					CopyStructure(@stMade(), @gstZCCleanMade(), ZC_RulesMade)
				EndIf

			ElseIf stMade()\sFree <> "" And stMade()\iProc > 0 And Left(stMade()\sWhat, 1) <> "#" And Right(stMade()\sWhat, 1) <> ")"
				; [ZC-LeakScope] added 09/12/2026 - freed in its own procedure: but always? (not only inside a narrower If, not after an early ProcedureReturn)
				sFreeCall = LCase(stMade()\sFree + "(" + RemoveString(RemoveString(stMade()\sWhat, " "), #TAB$) + ")")

				If FindMapElement(bFreed(), "p" + Str(stMade()\iProc) + ":" + sFreeCall) And FindMapElement(bReturned(), "p" + Str(stMade()\iProc) + ":" + LCase(RemoveString(RemoveString(stMade()\sWhat, "*"), "$"))) = 0
					stMade()\sReturns = "|"	; [ZC-GcPartly]
					sScope = sZC_Rules_FreeScope(stMade()\iLine, stMade()\sWhat, sFreeCall, @stMade())

					If sScope <> ""
						ZC_Rules_Note(sNote(), stMade()\iLine, "[Leak] " + stMade()\sMade + " " + stMade()\sWhat + ReplaceString(sScope, sFreeCall, stMade()\sFree + "(" + stMade()\sWhat + ")"))
						ZC_Rules_Under(stUnder(), stMade()\iLine, stMade()\sWhat, #ZC_Rules_IndRed)

						; [ZC-GcPartly] added - the Garbage Cleaner is told of it too (it said nothing was left unfreed)
						If FindString(LCase(RemoveString(RemoveString(GetLine(stMade()\iLine), " "), #TAB$)), ";lint-ok") = 0
							AddElement(gstZCCleanMade())
							CopyStructure(@stMade(), @gstZCCleanMade(), ZC_RulesMade)
						EndIf

					EndIf

				EndIf

			EndIf

			; [ZC-RiskNull] added 09/12/2026 - it can fail (0): used before any check?
			Select LCase(stMade()\sMade)
				Case "allocatememory", "allocatestructure", "receivehttpmemory", "readfile", "openfile", "createfile"
					bNullCheck = Bool(Left(stMade()\sWhat, 1) <> "#")
				Case "createimage", "loadimage", "catchimage", "copyimage", "grabimage", "loadfont"
					bNullCheck = Bool(Left(stMade()\sWhat, 1) <> "#" And FindString(LCase(GetLine(stMade()\iLine)), "#pb_any"))
				Default
					bNullCheck = #False
			EndSelect

			If bNullCheck
				iNullAt = iZC_Rules_NullUse(stMade()\iLine, stMade()\sWhat)

				If iNullAt >= 0
					ZC_Rules_Note(sNote(), stMade()\iLine, "[Risk] " + stMade()\sWhat + " = " + stMade()\sMade + "() is used on line " + Str(iNullAt + 1) + " before any check - " + stMade()\sMade + "() returns 0 when it fails -> consider If " + stMade()\sWhat + " ... EndIf")
					ZC_Rules_Under(stUnder(), stMade()\iLine, stMade()\sWhat, #ZC_Rules_IndRed)
				EndIf

			EndIf

		Next

	EndIf

	; free the regular expressions (each one that was made)
	If iReProc		: FreeRegularExpression(iReProc)	: EndIf
	If iReDecl		: FreeRegularExpression(iReDecl)	: EndIf
	If iReUdTyped	: FreeRegularExpression(iReUdTyped)	: EndIf	; [ZC-LintUndecl]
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

	; [ZC-LintSize] 07/12/2026 the notes under the lines one point smaller than the code (they are annotations:
	; their own lines, so the code keeps its spacing and its lined-up columns)
	If EditorFontSize > 6
		SendEditorMessage(#SCI_STYLESETSIZE, #ZC_Rules_StyleMaybe,		EditorFontSize - 1)	; [ZC-LintSize]
		SendEditorMessage(#SCI_STYLESETSIZE, #ZC_Rules_Style,			EditorFontSize - 1)	; [ZC-LintSize]
		SendEditorMessage(#SCI_STYLESETSIZE, #ZC_Rules_StyleStyle,		EditorFontSize - 1)	; [ZC-LintSize]
		SendEditorMessage(#SCI_STYLESETSIZE, #ZC_Rules_StyleSpeed,		EditorFontSize - 1)	; [ZC-LintSize]
		SendEditorMessage(#SCI_STYLESETSIZE, #ZC_Rules_StyleAdvisory,	EditorFontSize - 1)	; [ZC-LintSize]
		SendEditorMessage(#SCI_STYLESETSIZE, #ZC_Rules_StyleGreen,		EditorFontSize - 1)	; [ZC-LintSize]
	EndIf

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
				Case 3	: iStyle = #ZC_Rules_Style
				Case 2	: iStyle = #ZC_Rules_StyleStyle
				Default	: iStyle = #ZC_Rules_StyleSpeed
			EndSelect

			Select StringField(sText, 1, "]")	; [ZC-LintColours] the amber ones each in their own colour
				Case "[Advisory"	: iStyle = #ZC_Rules_StyleAdvisory	; [ZC-ModernStatus4] counted on their own for the status bar
				Case "[Style"		: iStyle = #ZC_Rules_StyleGreen		; [ZC-ModernStatus4]
				Case "[Speed?"		: iStyle = #ZC_Rules_StyleMaybe	; [ZC-SpeedWorth] counted on their own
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


	ZC_Progress_Done(sZC_Tr("Linter"))	; [ZC-Progress] [ZC-NoLintStatus] 10/12/2026 - the counts are on the Linter tab only (was a message in the status bar too)

	FreeMap(sNote())
	FreeList(sName())
	FreeList(stMade())
	FreeMap(bFreed())
	FreeMap(bReturned())	; [ZC-LintTestFix]
	FreeMap(bLocal())
	FreeMap(bForVar())	; [ZC-LintOneLetter]
	FreeMap(sPlain())		; [ZC-LintDollar]
	FreeMap(sDollar())
	FreeMap(bClashed())	; [ZC-LintClashFirst]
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

; [ZC-LintPause] added 04/12/2026 - the Linter also checks when typing pauses (Preferences > Editor: Off / 1 / 2 / 3 / 5 s).
; Each change of the text (ScintillaHighlighting.pb) starts the one-shot timer again, so it runs once, after the last key,
; and only for the file that was changed. Unlike Ctrl+Alt+L it doesn't bring the Linter tab forward, and the notes
; list keeps its place (the top row and the selected row).
; [ZC-LintHold] the whole file is checked, but the line the cursor is on keeps the notes it had: the new ones for it wait
; until the cursor has been off that line for a second (#TIMER_ZCLintLeave), so nothing moves under what you are typing.
; Saving and Ctrl+Alt+L still show everything at once.
Structure ZC_LintInd			; [ZC-LintHold] one underline / greying on the held line
	iInd.i						; the indicator
	iFrom.i						; bytes from the start of the line
	iLen.i
EndStructure

Structure ZC_LintLineState		; [ZC-LintHold] a line's notes: the text under it, its bulbs, its underlines
	*pText						; the note (UTF-8, 0 = none)
	iTextLen.i
	*pStyles					; a style for each byte of it (0 = one style for all)
	iStylesLen.i
	iStyle.i
	iMarkers.i					; the marker mask
	List stInd.ZC_LintInd()
EndStructure

; giZCLintHeldLine: in Common.pb (ScintillaHighlighting.pb reads it)
Global *gZCLintHeldSource		; [ZC-LintHold] its source
Global giZCLintHeldGen.i		; [ZC-LintHold] the text as it was when they were made
Global gstZCLintOld.ZC_LintLineState	; [ZC-LintHold] the held line's notes shown now
Global gstZCLintNew.ZC_LintLineState	; [ZC-LintHold] its new notes, waiting

Procedure ZC_Rules_StateFree(*St.ZC_LintLineState)
	If *St\pText	: FreeMemory(*St\pText)		: EndIf
	If *St\pStyles	: FreeMemory(*St\pStyles)	: EndIf
	*St\pText		= 0
	*St\pStyles		= 0
	*St\iTextLen	= 0
	*St\iStylesLen	= 0
	*St\iMarkers	= 0
	ClearList(*St\stInd())
EndProcedure

Procedure ZC_Rules_StateRead(iLine.i, *St.ZC_LintLineState)		; the active editor's line -> *St
	Protected iStart.i = SendEditorMessage(#SCI_POSITIONFROMLINE, iLine), iEnd.i = SendEditorMessage(#SCI_GETLINEENDPOSITION, iLine)
	Protected iPos.i, iTo.i, iInd.i, iIdx.i

	ZC_Rules_StateFree(*St)
	*St\iMarkers	= SendEditorMessage(#SCI_MARKERGET, iLine) & (#ZC_Rules_MaskNotes | (1 << #ZC_Rules_MarkerInside))
	*St\iTextLen	= SendEditorMessage(#SCI_ANNOTATIONGETTEXT, iLine, 0)

	If *St\iTextLen > 0
		*St\pText = AllocateMemory(*St\iTextLen + 1)

		If *St\pText
			SendEditorMessage(#SCI_ANNOTATIONGETTEXT, iLine, *St\pText)
			*St\pStyles = AllocateMemory(*St\iTextLen + 1)

			If *St\pStyles
				*St\iStylesLen = SendEditorMessage(2545, iLine, *St\pStyles)		; SCI_ANNOTATIONGETSTYLES
			EndIf

			*St\iStyle = SendEditorMessage(2543, iLine)							; SCI_ANNOTATIONGETSTYLE
		Else
			*St\iTextLen = 0
		EndIf

	EndIf

	For iIdx = 1 To 5		; the underlines and the greying on the line
		iInd	= Val(StringField(Str(#ZC_Rules_IndRed) + "," + Str(#ZC_Rules_IndAmber) + "," + Str(#ZC_Rules_IndYellow) + "," + Str(#ZC_Rules_IndGreen) + "," + Str(#ZC_Rules_IndDim), iIdx, ","))
		iPos	= iStart

		While iPos < iEnd
			iTo = SendEditorMessage(#SCI_INDICATOREND, iInd, iPos)
			If iTo <= iPos : Break : EndIf
			If iTo > iEnd : iTo = iEnd : EndIf

			If SendEditorMessage(#SCI_INDICATORVALUEAT, iInd, iPos)
				AddElement(*St\stInd())
				*St\stInd()\iInd	= iInd
				*St\stInd()\iFrom	= iPos - iStart
				*St\stInd()\iLen	= iTo - iPos
			EndIf

			iPos = iTo
		Wend

	Next

EndProcedure

Procedure ZC_Rules_StateWrite(iLine.i, *St.ZC_LintLineState)		; *St -> the active editor's line (what was there goes)
	Protected iStart.i = SendEditorMessage(#SCI_POSITIONFROMLINE, iLine), iEnd.i = SendEditorMessage(#SCI_GETLINEENDPOSITION, iLine)
	Protected iIdx.i, iInd.i, iMarker.i

	For iIdx = 1 To 5
		iInd = Val(StringField(Str(#ZC_Rules_IndRed) + "," + Str(#ZC_Rules_IndAmber) + "," + Str(#ZC_Rules_IndYellow) + "," + Str(#ZC_Rules_IndGreen) + "," + Str(#ZC_Rules_IndDim), iIdx, ","))
		SendEditorMessage(#SCI_SETINDICATORCURRENT,	iInd)
		SendEditorMessage(#SCI_INDICATORCLEARRANGE,	iStart, iEnd - iStart)
	Next

	For iMarker = 0 To 31

		If (#ZC_Rules_MaskNotes | (1 << #ZC_Rules_MarkerInside)) & (1 << iMarker)
			SendEditorMessage(#SCI_MARKERDELETE, iLine, iMarker)
			If *St\iMarkers & (1 << iMarker) : SendEditorMessage(#SCI_MARKERADD, iLine, iMarker) : EndIf
		EndIf

	Next

	If *St\pText And *St\iTextLen > 0
		SendEditorMessage(#SCI_ANNOTATIONSETTEXT, iLine, *St\pText)

		If *St\pStyles And *St\iStylesLen > 0
			SendEditorMessage(#SCI_ANNOTATIONSETSTYLES, iLine, *St\pStyles)
		Else
			SendEditorMessage(#SCI_ANNOTATIONSETSTYLE, iLine, *St\iStyle)
		EndIf

	Else
		SendEditorMessage(#SCI_ANNOTATIONSETTEXT, iLine, 0)
	EndIf

	ForEach *St\stInd()

		If *St\stInd()\iFrom + *St\stInd()\iLen <= iEnd - iStart
			SendEditorMessage(#SCI_SETINDICATORCURRENT,	*St\stInd()\iInd)
			SendEditorMessage(#SCI_INDICATORFILLRANGE,	iStart + *St\stInd()\iFrom, *St\stInd()\iLen)
		EndIf

	Next

EndProcedure

Procedure.b bZC_Rules_StateSame(*A.ZC_LintLineState, *B.ZC_LintLineState)

	If *A\iMarkers <> *B\iMarkers Or *A\iTextLen <> *B\iTextLen Or ListSize(*A\stInd()) <> ListSize(*B\stInd())
		ProcedureReturn #False
	EndIf

	If *A\iTextLen > 0 And CompareMemory(*A\pText, *B\pText, *A\iTextLen) = 0
		ProcedureReturn #False
	EndIf

	ProcedureReturn #True
EndProcedure

Procedure ZC_Rules_RefreshKeep()		; the notes list again, at the same place
	Protected iTop.i = -1, iSel.i = -1, iCount.i

	If IsGadget(#GADGET_ZCLintList)
		iSel = GetGadgetState(#GADGET_ZCLintList)

		CompilerIf #CompileWindows
			iTop = SendMessage_(GadgetID(#GADGET_ZCLintList), #LVM_GETTOPINDEX, 0, 0)
		CompilerEndIf

	EndIf

	ZC_FreezeStep(#ZC_St_LintRefresh)	; [ZC-Freeze] added 05/12/2026
	ZC_LintView_Refresh(#True)

	If IsGadget(#GADGET_ZCLintList)
		iCount = CountGadgetItems(#GADGET_ZCLintList)

		If iSel >= 0 And iSel < iCount
			SetGadgetState(#GADGET_ZCLintList, iSel)
		EndIf

		CompilerIf #CompileWindows

			If iTop > 0 And iCount > 0
				SendMessage_(GadgetID(#GADGET_ZCLintList), #LVM_ENSUREVISIBLE, iCount - 1, #False)		; to the bottom, then up to the old top row
				If iTop > iCount - 1 : iTop = iCount - 1 : EndIf
				SendMessage_(GadgetID(#GADGET_ZCLintList), #LVM_ENSUREVISIBLE, iTop, #False)
			EndIf

		CompilerEndIf

	EndIf

EndProcedure

Procedure ZC_Rules_Changed()

	giZCLintGen + 1		; [ZC-LintHold] notes held back for a line are out of date now

	If giZCLintPause < 1 Or giZCLintPause > 4
		ProcedureReturn
	EndIf

	*gZCLintPauseSource = *ActiveSource
	RemoveWindowTimer(#WINDOW_Main, #TIMER_ZCLintPause)
	AddWindowTimer(#WINDOW_Main, #TIMER_ZCLintPause, Val(StringField("1000,2000,3000,5000", giZCLintPause, ",")))
EndProcedure

Procedure ZC_Rules_PauseCheck(bForce.b = #False)	; [ZC-LintFolder] bForce: also with the check on a pause switched off
	Protected iWasOn.i = iZCRules, qTime.q, iHold.i

	If (giZCLintPause = 0 And bForce = #False) Or *ActiveSource = 0 Or *ActiveSource <> *gZCLintPauseSource Or *ActiveSource = *ProjectInfo Or *ActiveSource\IsCode = 0 Or *ActiveSource\IsForm
		ProcedureReturn		; switched off, or another file in front now (its own changes start the timer again)
	EndIf

	ZC_FreezeStep(#ZC_St_LintPause)		; [ZC-Freeze] added 05/12/2026
	iHold = SendEditorMessage(#SCI_LINEFROMPOSITION, SendEditorMessage(#SCI_GETCURRENTPOS))		; [ZC-LintHold] the cursor's line
	ZC_Rules_StateRead(iHold, @gstZCLintOld)

	iZCRules		= 1
	gsZCRulesHow	= "Checked"
	qTime			= ElapsedMilliseconds()
	ZC_Rules_Check()
	ZC_DebugTime("Linter", "ZC_Rules_Check (typing paused) " + GetFilePart(*ActiveSource\FileName$), qTime, 0)
	gsZCRulesHow	= "Saved"
	iZCRules		= iWasOn

	ZC_Rules_StateRead(iHold, @gstZCLintNew)		; [ZC-LintHold] its new notes kept back, the old ones put back

	If bZC_Rules_StateSame(@gstZCLintOld, @gstZCLintNew)
		giZCLintHeldLine = -1
	Else
		ZC_Rules_StateWrite(iHold, @gstZCLintOld)
		giZCLintHeldLine	= iHold
		*gZCLintHeldSource	= *ActiveSource
		giZCLintHeldGen		= giZCLintGen
	EndIf

	ZC_Rules_RefreshKeep()
EndProcedure

; [ZC-LintHold] the cursor moved (SCN_UPDATEUI): off the held line - its notes in a second, if it stays off
Procedure ZC_Rules_CaretMoved()

	If giZCLintHeldLine < 0 Or *ActiveSource <> *gZCLintHeldSource
		ProcedureReturn
	EndIf

	If SendEditorMessage(#SCI_LINEFROMPOSITION, SendEditorMessage(#SCI_GETCURRENTPOS)) <> giZCLintHeldLine
		RemoveWindowTimer(#WINDOW_Main, #TIMER_ZCLintLeave)
		AddWindowTimer(#WINDOW_Main, #TIMER_ZCLintLeave, 1000)
	Else
		RemoveWindowTimer(#WINDOW_Main, #TIMER_ZCLintLeave)		; back on it: they wait on
	EndIf

EndProcedure

; [ZC-LintHold] the timer: the cursor has been off the held line for a second - its new notes shown (if the text is as it was:
; if it changed, the next pause check makes them again anyway)
Procedure ZC_Rules_LeaveCheck()

	If giZCLintHeldLine < 0 Or *ActiveSource <> *gZCLintHeldSource
		ProcedureReturn
	EndIf

	If SendEditorMessage(#SCI_LINEFROMPOSITION, SendEditorMessage(#SCI_GETCURRENTPOS)) = giZCLintHeldLine
		ProcedureReturn		; back on it
	EndIf

	ZC_FreezeStep(#ZC_St_LintLeave)		; [ZC-Freeze] added 05/12/2026

	If giZCLintGen = giZCLintHeldGen And giZCLintHeldLine < SendEditorMessage(#SCI_GETLINECOUNT)
		ZC_Rules_StateWrite(giZCLintHeldLine, @gstZCLintNew)
		ZC_Rules_RefreshKeep()
	EndIf

	giZCLintHeldLine = -1
	ZC_Rules_StateFree(@gstZCLintOld)
	ZC_Rules_StateFree(@gstZCLintNew)
EndProcedure

;- ----- [ZC-LintStale] added 09/12/2026 - notes while editing: kept, grey, until the next save
; The first change after a check turns every note grey (#6F737A italic: the note styles recoloured, so it costs
; nothing per line); the changed line's own notes, arrow and underlines go. Scintilla moves the notes with their
; lines. The Linter list shows them grey under "notes from last save - save to refresh", read again a moment
; after lines are added or taken away (so a double-click goes to a note's line as it is now).
; ZC_Rules_Check() (save, Run Linter, typing paused) makes them new, in full colour.

#ZC_Rules_StaleGrey = $7A736F		; #6F737A

; every note style grey (ZC_Rules_Check() sets the real colours again)
Procedure ZC_Rules_StaleStyles()
	Protected iIdx.i, iStyle.i

	For iIdx = 1 To 6
		iStyle = Val(StringField(Str(#ZC_Rules_Style) + "," + Str(#ZC_Rules_StyleStyle) + "," + Str(#ZC_Rules_StyleAdvisory) + "," + Str(#ZC_Rules_StyleGreen) + "," + Str(#ZC_Rules_StyleSpeed) + "," + Str(#ZC_Rules_StyleMaybe), iIdx, ","))
		SendEditorMessage(#SCI_STYLESETFORE,	iStyle, #ZC_Rules_StaleGrey)
		SendEditorMessage(#SCI_STYLESETITALIC,	iStyle, #True)
	Next

EndProcedure

; ScintillaHighlighting.pb: text typed / deleted at iPos (iLinesAdded lines more, or fewer when below 0)
Procedure ZC_Rules_Edited(iPos.i, iLinesAdded.i)
	Protected iLine.i, bRefresh.b, stEmpty.ZC_LintLineState

	If *ActiveSource = 0 Or *ActiveSource\IsCode = 0 Or *ActiveSource = *ProjectInfo
		ProcedureReturn
	EndIf

	iLine = SendEditorMessage(#SCI_LINEFROMPOSITION, iPos)

	; the edited line: its own notes go (they may be wrong now)
	If SendEditorMessage(#SCI_ANNOTATIONGETTEXT, iLine, 0) > 0 Or SendEditorMessage(#SCI_MARKERGET, iLine) & #ZC_Rules_MaskNotes
		ZC_Rules_StateWrite(iLine, @stEmpty)	; an empty state: no note, no arrow, no underline
		bRefresh = #True

		If giZCLintHeldLine = iLine				; [ZC-LintHold] notes waiting for this line are out of date too
			giZCLintHeldLine = -1
		EndIf

	EndIf

	; the first change since the check: the rest grey
	If FindMapElement(gmp_ZCLintStale(), Str(*ActiveSource)) = 0
		gmp_ZCLintStale(Str(*ActiveSource)) = #True
		ZC_Rules_StaleStyles()
		bRefresh = #True
	EndIf

	If bRefresh Or iLinesAdded <> 0				; the list read again in a moment (not at every key)
		RemoveWindowTimer(#WINDOW_Main, #TIMER_ZCLintStale)
		AddWindowTimer(#WINDOW_Main, #TIMER_ZCLintStale, 300)
	EndIf

	ZC_Rules_StateFree(@stEmpty)
EndProcedure

; the timer (UserInterface.pb): the Linter list read again from the editor, where the notes are now
Procedure ZC_Rules_StaleTimer()

	If *ActiveSource And *ActiveSource\IsCode
		ZC_Rules_RefreshKeep()
	EndIf

EndProcedure
