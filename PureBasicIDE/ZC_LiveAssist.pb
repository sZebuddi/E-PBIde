; --------------------------------------------------------------------------------------------
;  [ZC-Licence] Copyright (c) 2026 Zeb (github.com/sZebuddi). Written by Zeb & Claude.
;  Part of an unofficial modified PureBasic IDE. Licensed under the GNU GPL v3 -
;  see LICENSE in the project root. Not made or supported by Fantaisie Software.
;  [ZC-Credit] Extra term (GPL v3 s.7b): keep the Zeb & Claude credit - see ZC-NOTICE.txt.
; --------------------------------------------------------------------------------------------
;  [ZC-LiveAssist] New file - added by Zeb & Claude, 2026-11-22
;  Last updated : 22/12/2026 UK   ([ZC-LiveStop] an include checked on its own: a grey "checked up to line N" note, its tip says what was not found);  22/12/2026 UK   ([ZC-LiveOpts] the tint and the pulse each have a tick box in Preferences > Editor);  22/12/2026 UK   ([ZC-LiveLoud] the error: wavy line 2.5 px and brighter, a red tint behind its line, 3 pulses when it is new);  22/12/2026 UK   ([ZC-LiveInclude] Live check: an include file checked on its own - "not found" errors (made elsewhere in the program) are not marked);  10/12/2026 UK   ([ZC-ChangeBars4] Change bars 4: none after a save);  26/11/2026 14:20 UK   (version 3 [ZC-Lang5] its texts in the IDE's language);  22/11/2026 21:20 UK   ([ZC-ChangeBars3] Change bars 3: a choice in Preferences - thin bars beside changed lines (new) or the tint);  22/11/2026 20:40 UK   ([ZC-ChangeBars2] Change bars 2: shown as a tint behind the changed text (indicators), not margin markers - those clashed with the breakpoint symbol, bookmarks and current line arrow);  22/11/2026 19:50 UK   ([ZC-StatusColour] Live check 2: its status bar message red for an error, green for no errors);  22/11/2026 14:32 UK   (version 1)
;
;  Three helpers while typing, each with its own switch in Preferences > Editor:
;
;  1. [ZC-LiveCheck] Live error check (giZCLiveCheck): a moment after typing stops (#ZC_Live_Delay ms,
;     #TIMER_ZCLiveCheck) the source is syntax-checked by the compiler (/CHECK) in a thread - the window
;     never waits. An error gets a red wavy underline (#INDICATOR_ZCLiveError); resting the mouse on it shows
;     the message (also in the status bar). The check runs on a copy in %TEMP% with IncludePath set to the
;     source's folder at the start of its first line, so relative includes are found and the line numbers stay.
;  2. [ZC-ParamHint] Parameter hints (giZCParamHint): typing "Name(" shows the command's / procedure's
;     parameters in a tip; the one the cursor is on is lit in gold, and the tip follows each comma.
;  3. [ZC-ChangeBars] Change marks (giZCChangeBars), one of two looks (giZCChangeMarkBars, Preferences > Editor):
;     [ZC-ChangeBars3] a thin bar beside each changed line, in a narrow margin of its own (orange = not saved, green =
;     changed since opened and saved) - each line is compared with the file as opened and as last saved; or the tint:
;     Scintilla's change history - the text changed since the file
;     was opened gets a soft tint behind it (orange = not saved yet, green = saved, blue = changed back), and a small
;     triangle under the place where text was deleted. [ZC-ChangeBars2] as indicators, not margin markers: the
;     markers Scintilla uses for it (21 - 24) are the IDE's breakpoint symbol, bookmark and current line arrow.
;
;  Called from ScintillaHighlighting.pb (editor set-up, loading, #SCN_MODIFIED / CHARADDED / UPDATEUI /
;  DWELLSTART / DWELLEND) and UserInterface.pb (the timer). Built in unless ZC_LiveCheck=0 / ZC_ParamHint=0 /
;  ZC_ChangeBars=0 is on the compile line (ZC_Features.pb). Versions: ZC_Version.pbi.
; --------------------------------------------------------------------------------------------

#ZC_Live_Delay			= 1200		; ms after the last key before the check
#ZC_Live_Colour			= $4040FF	; BGR: the error underline (red)  [ZC-LiveLoud] brighter (was $3C3CFF)
#ZC_Live_Stroke			= 250		; [ZC-LiveLoud] the wavy line's thickness in 1/100 px (Scintilla's default is 100)
#ZC_Live_TintSoft		= 45		; [ZC-LiveLoud] the line tint (0 - 255) once it has settled
#ZC_Live_TintStrong		= 150		; [ZC-LiveLoud] the line tint at the top of a pulse
#ZC_Live_PulseMs		= 170		; [ZC-LiveLoud] the time of each half pulse
#ZC_Live_Pulses			= 6			; [ZC-LiveLoud] half pulses (6 = 3 flashes, about 1 s)
#ZC_Live_TextRed		= $5050FF	; [ZC-StatusColour] BGR: the status bar message when there is an error (light red, reads on the dark bar)
#ZC_Live_TextGreen		= $60D060	; [ZC-StatusColour] BGR: "no errors" (green)
#ZC_Live_TextGrey		= $A8A8A8	; [ZC-LiveStop] BGR: "checked up to line ..." (calm grey)
#ZC_Hint_LitColour		= $00D7FF	; BGR: the parameter the cursor is on (gold)
#ZC_Bars_Modified		= $00A0FF	; BGR: changed, not saved (orange)
#ZC_Bars_Saved			= $50B450	; BGR: changed and saved (green)
#ZC_Bars_Reverted		= $FFA064	; BGR: changed back (blue)

; Scintilla 5.2+ messages (in case the resident doesn't have them)
#ZC_SCI_SetChangeHistory	= 2780	; SCI_SETCHANGEHISTORY
#ZC_ChangeHistoryOn			= 5		; SC_CHANGE_HISTORY_ENABLED | SC_CHANGE_HISTORY_INDICATORS  [ZC-ChangeBars2] was 3 (| _MARKERS):
								; the history markers 21 - 24 are the IDE's #MARKER_BreakpointSymbol, #MARKER_Marker, #MARKER_CurrentLineSymbol
; [ZC-ChangeBars2] the history's indicators (Scintilla's INDICATOR_HISTORY_...): an insertion and a deletion for each state
#ZC_IndHistRevertOrigin		= 36	; _REVERTED_TO_ORIGIN_INSERTION (+ 1 = its deletion)
#ZC_IndHistSaved			= 38	; _SAVED_INSERTION (+ 1 = _DELETION)
#ZC_IndHistModified			= 40	; _MODIFIED_INSERTION (+ 1 = _DELETION)
#ZC_IndHistRevertMod		= 42	; _REVERTED_TO_MODIFIED_INSERTION (+ 1 = _DELETION)
#ZC_IndHidden				= 5		; INDIC_HIDDEN [ZC-ChangeBars4]
#ZC_IndStraightBox			= 8		; INDIC_STRAIGHTBOX: a filled box (the tint)
#ZC_IndPoint				= 18	; INDIC_POINT: a small triangle under the place
#ZC_IndTintAlpha			= 40	; how strong the tint is (0 - 255)
#ZC_SCI_PositionRelative	= 2670	; SCI_POSITIONRELATIVE
; [ZC-ChangeBars3] the thin bars beside changed lines (Preferences: "as a thin bar ..."): a text margin of their own, each
; changed line's margin text a space in an orange / green style - no markers (Scintilla has no free marker numbers)
#ZC_BarsMargin				= 3		; margin 3: after the line numbers (0), the markers (1) and the folding (2), next to the code
#ZC_BarsWidth				= 4		; its width (pixels at 100%)
#ZC_SC_MarginText			= 4		; SC_MARGIN_TEXT
#ZC_BarsStyleModified		= 247	; the styles of the margin text (high, as the Linter's notes: the IDE's own are far below)
#ZC_BarsStyleSaved			= 248
#ZC_BarsDelay				= 300	; ms after the last change before the bars are drawn again

; ---------------------------------------------- 3. change bars ----------------------------------------------
CompilerIf #ZC_ChangeBars

	; [ZC-ChangeBars3] the lines of an editor (one map of line texts each): when it was opened and when it was last saved
	Structure stZCBarsLines
		Map iLines.i()			; line text (trailing blanks off) -> 1
	EndStructure

	Global NewMap gmZCBarsOpen.stZCBarsLines()		; editor gadget -> its lines when opened
	Global NewMap gmZCBarsSaved.stZCBarsLines()		; editor gadget -> its lines at the last save
	Global *gZCBarsSpace							; " " as UTF-8: the text of a bar (made once)

	; [ZC-ChangeBars3] one line of the text as it is compared: trailing CR / blanks off ("" = an empty line, never marked)
	Procedure.s sZC_Bars_Key(*pText, iStart.i, iEnd.i)
		Protected iByte.i

		While iEnd > iStart
			iByte = PeekA(*pText + iEnd - 1)

			If iByte = 13 Or iByte = 32 Or iByte = 9
				iEnd - 1
			Else
				Break
			EndIf

		Wend

		If iEnd <= iStart
			ProcedureReturn ""
		EndIf

		ProcedureReturn PeekS(*pText + iStart, iEnd - iStart, #PB_UTF8 | #PB_ByteLength)
	EndProcedure

	; [ZC-ChangeBars3] the active editor's lines into mLines()
	Procedure ZC_Bars_Snapshot(Map mLines.i())
		Protected *pText, iLen.i, iPos.i, iStart.i, sKey.s

		ClearMap(mLines())
		iLen	= SendEditorMessage(#SCI_GETLENGTH)
		*pText	= SendEditorMessage(#SCI_GETCHARACTERPOINTER)

		If *pText = 0
			ProcedureReturn
		EndIf

		While iPos <= iLen

			If iPos = iLen Or PeekA(*pText + iPos) = 10
				sKey = sZC_Bars_Key(*pText, iStart, iPos)

				If sKey <> ""
					mLines(sKey) = 1
				EndIf

				iStart = iPos + 1
			EndIf

			iPos + 1
		Wend

	EndProcedure

	; [ZC-ChangeBars3] #True when the active editor shows bars (on, and the bar look chosen)
	Procedure.b bZC_Bars_On()
		ProcedureReturn Bool(giZCChangeBars And giZCChangeMarkBars And *ActiveSource And *ActiveSource\IsCode)
	EndProcedure

	; [ZC-ChangeBars3] the bars of the active editor drawn again: a line not there when the file was opened is changed -
	; green when the last save has it, orange when not (a line put back as it was opened, but not saved yet, is orange)
	Procedure ZC_ChangeBars_Update()
		Protected *pText, iLen.i, iPos.i, iStart.i, iLine.i, sKey.s, bOpen.b, bSaved.b, iStyle.i, sGadget.s

		If bZC_Bars_On() = #False
			ProcedureReturn
		EndIf

		sGadget = Str(*ActiveSource\EditorGadget)

		If FindMapElement(gmZCBarsOpen(), sGadget) = 0		; opened before the bars were on: counted from now
			AddMapElement(gmZCBarsOpen(), sGadget)
			ZC_Bars_Snapshot(gmZCBarsOpen()\iLines())
		EndIf

		If FindMapElement(gmZCBarsSaved(), sGadget) = 0
			AddMapElement(gmZCBarsSaved(), sGadget)
			ZC_Bars_Snapshot(gmZCBarsSaved()\iLines())
		EndIf

		If *gZCBarsSpace = 0
			*gZCBarsSpace = UTF8(" ")
		EndIf

		; the colours again each time: the IDE resets the styles when the colours change in Preferences
		SendEditorMessage(#SCI_STYLESETBACK,		#ZC_BarsStyleModified,	#ZC_Bars_Modified)
		SendEditorMessage(#SCI_STYLESETBACK,		#ZC_BarsStyleSaved,		#ZC_Bars_Saved)
		SendEditorMessage(#SCI_SETMARGINWIDTHN,		#ZC_BarsMargin,			DesktopScaledX(#ZC_BarsWidth))
		SendEditorMessage(#SCI_MARGINTEXTCLEARALL)

		iLen	= SendEditorMessage(#SCI_GETLENGTH)
		*pText	= SendEditorMessage(#SCI_GETCHARACTERPOINTER)

		If *pText = 0 Or *gZCBarsSpace = 0
			ProcedureReturn
		EndIf

		FindMapElement(gmZCBarsOpen(), sGadget)
		FindMapElement(gmZCBarsSaved(), sGadget)

		While iPos <= iLen

			If iPos = iLen Or PeekA(*pText + iPos) = 10
				sKey = sZC_Bars_Key(*pText, iStart, iPos)

				If sKey <> ""
					bOpen	= Bool(FindMapElement(gmZCBarsOpen()\iLines(), sKey) <> 0)
					bSaved	= Bool(FindMapElement(gmZCBarsSaved()\iLines(), sKey) <> 0)
					iStyle	= 0

					If bOpen = #False And bSaved
						iStyle = #ZC_BarsStyleSaved			; changed since opened, and saved
					ElseIf bSaved = #False
						iStyle = #ZC_BarsStyleModified		; not saved yet
					EndIf

					If iStyle
						SendEditorMessage(#SCI_MARGINSETTEXT,	iLine, *gZCBarsSpace)
						SendEditorMessage(#SCI_MARGINSETSTYLE,	iLine, iStyle)
					EndIf

				EndIf

				iStart	= iPos + 1
				iLine	+ 1
			EndIf

			iPos + 1
		Wend

	EndProcedure

	; [ZC-ChangeBars3] the text changed: the bars again once the changes stop for a moment
	Procedure ZC_ChangeBars_Changed()
		If bZC_Bars_On()
			RemoveWindowTimer(#WINDOW_Main, #TIMER_ZCChangeBars)
			AddWindowTimer(#WINDOW_Main, #TIMER_ZCChangeBars, #ZC_BarsDelay)
		EndIf
	EndProcedure

	; [ZC-ChangeBars3] saved (or undone back to the saved text) [ZC-ChangeBars4] the bars go (was: green from here for what was orange)
	Procedure ZC_ChangeBars_SavePoint(iGadget.i)
		If bZC_Bars_On() And *ActiveSource\EditorGadget = iGadget

			If FindMapElement(gmZCBarsSaved(), Str(iGadget)) = 0
				AddMapElement(gmZCBarsSaved(), Str(iGadget))
			EndIf

			ZC_Bars_Snapshot(gmZCBarsSaved()\iLines())

			; [ZC-ChangeBars4] added 10/12/2026 - the saved text is also the new starting point: no bars after a save (they turned green)
			If FindMapElement(gmZCBarsOpen(), Str(iGadget)) = 0
				AddMapElement(gmZCBarsOpen(), Str(iGadget))
			EndIf

			ZC_Bars_Snapshot(gmZCBarsOpen()\iLines())
			ZC_ChangeBars_Update()
		EndIf
	EndProcedure

	; [ZC-ChangeBars3] at shutdown: the maps and the bar text
	Procedure ZC_ChangeBars_Free()
		FreeMap(gmZCBarsOpen())
		FreeMap(gmZCBarsSaved())

		If *gZCBarsSpace
			FreeMemory(*gZCBarsSpace)
			*gZCBarsSpace = 0
		EndIf

	EndProcedure

	; [ZC-ChangeBars2] one state's two indicators: a soft tint behind inserted text, a small triangle where text was deleted
	Procedure ZC_ChangeBars_Ind(iInd.i, lColour.l)
		SendEditorMessage(#SCI_INDICSETSTYLE,			iInd,		#ZC_IndStraightBox)
		SendEditorMessage(#SCI_INDICSETFORE,			iInd,		lColour)
		SendEditorMessage(#SCI_INDICSETALPHA,			iInd,		#ZC_IndTintAlpha)
		SendEditorMessage(#SCI_INDICSETOUTLINEALPHA,	iInd,		0)
		SendEditorMessage(#SCI_INDICSETUNDER,			iInd,		#True)		; under the text, so it stays easy to read
		SendEditorMessage(#SCI_INDICSETSTYLE,			iInd + 1,	#ZC_IndPoint)
		SendEditorMessage(#SCI_INDICSETFORE,			iInd + 1,	lColour)
	EndProcedure

	; [ZC-ChangeBars] the colours - called when an editor is set up  [ZC-ChangeBars2] on the history's indicators (was its
	; markers 21 - 24, which recoloured the IDE's breakpoint symbol, bookmark and current line arrow)
	Procedure ZC_ChangeBars_Setup()
		ZC_ChangeBars_Ind(#ZC_IndHistModified,		#ZC_Bars_Modified)
		SendEditorMessage(#SCI_INDICSETSTYLE, #ZC_IndHistSaved,		#ZC_IndHidden)	; [ZC-ChangeBars4] saved: not shown (was a green tint)
		SendEditorMessage(#SCI_INDICSETSTYLE, #ZC_IndHistSaved + 1,	#ZC_IndHidden)
		ZC_ChangeBars_Ind(#ZC_IndHistRevertOrigin,	#ZC_Bars_Reverted)
		ZC_ChangeBars_Ind(#ZC_IndHistRevertMod,		#ZC_Bars_Reverted)

		; [ZC-ChangeBars3] the bars' margin: text, no markers, no clicks; width 0 until there are bars to show
		SendEditorMessage(#SCI_SETMARGINTYPEN,		#ZC_BarsMargin,	#ZC_SC_MarginText)
		SendEditorMessage(#SCI_SETMARGINMASKN,		#ZC_BarsMargin,	0)
		SendEditorMessage(#SCI_SETMARGINSENSITIVEN,	#ZC_BarsMargin,	0)
		SendEditorMessage(#SCI_SETMARGINWIDTHN,		#ZC_BarsMargin,	0)
	EndProcedure

	; [ZC-ChangeBars] start counting changes from now - called when a file has been loaded (the undo buffer is empty then,
	; which Scintilla needs for the history to start)
	Procedure ZC_ChangeBars_Reset()
		SendEditorMessage(#ZC_SCI_SetChangeHistory, 0)

		If giZCChangeBars And giZCChangeMarkBars = #False		; [ZC-ChangeBars3] the tint: Scintilla's history
			SendEditorMessage(#ZC_SCI_SetChangeHistory, #ZC_ChangeHistoryOn)
		EndIf

		; [ZC-ChangeBars3] the bars: counted from the text as it is now (opened = saved = this); none to show yet
		SendEditorMessage(#SCI_MARGINTEXTCLEARALL)
		SendEditorMessage(#SCI_SETMARGINWIDTHN, #ZC_BarsMargin, 0)

		If giZCChangeBars And giZCChangeMarkBars And *ActiveSource
			If FindMapElement(gmZCBarsOpen(), Str(*ActiveSource\EditorGadget)) = 0
				AddMapElement(gmZCBarsOpen(), Str(*ActiveSource\EditorGadget))
			EndIf

			ZC_Bars_Snapshot(gmZCBarsOpen()\iLines())

			If FindMapElement(gmZCBarsSaved(), Str(*ActiveSource\EditorGadget)) = 0
				AddMapElement(gmZCBarsSaved(), Str(*ActiveSource\EditorGadget))
			EndIf

			ZC_Bars_Snapshot(gmZCBarsSaved()\iLines())
			SendEditorMessage(#SCI_SETMARGINWIDTHN, #ZC_BarsMargin, DesktopScaledX(#ZC_BarsWidth))
		EndIf

	EndProcedure

CompilerEndIf

; ---------------------------------------------- 1. live error check ----------------------------------------------
CompilerIf #ZC_LiveCheck

	Structure ZCLiveJob				; [ZC-LiveCheck] one check
		iGen.i						; giZCLiveGen when it started (changed = the text changed since: thrown away)
		*Source						; the source it was for
		sCompiler.s
		sArgs.s
		sDir.s						; working folder
		sTemp.s						; the copy that was checked
		sOutput.s					; what the compiler printed
		iExit.i
		bInclude.b					; [ZC-LiveInclude] the source is part of a program (not checked on its own: "not found" errors ignored)
	EndStructure

	Global giZCLiveGen.i			; [ZC-LiveCheck] + 1 at each change of the text
	Global gbZCLiveBound.b			; ZC_Live_Done() bound to #ZC_Event_LiveDone (once)
	Global giZCLiveLine.i = -1		; the line with the error (0 based, -1 = none)
	Global gsZCLiveMsg.s			; its message
	Global *gZCLiveSource			; the source the error is in
	Global giZCLivePulse.i			; [ZC-LiveLoud] half pulses still to go (0 = not pulsing)
	Global giZCLivePulseEd.i		; [ZC-LiveLoud] the editor gadget that pulses
	Global gbZCLiveNote.b			; [ZC-LiveStop] giZCLiveLine is where an include's check stopped (not an error)
	Global gsZCLiveNote.s			; [ZC-LiveStop] what wasn't found there (its tip)
	Global gsZCLiveNoteLast.s		; [ZC-LiveStop] the grey note last shown

	; [ZC-LiveCheck] the text changed: check again once typing stops
	Procedure ZC_Live_Changed()

		If giZCLiveCheck
			giZCLiveGen + 1	; a check still running is now out of date
			RemoveWindowTimer(#WINDOW_Main, #TIMER_ZCLiveCheck)
			AddWindowTimer(#WINDOW_Main, #TIMER_ZCLiveCheck, #ZC_Live_Delay)
		EndIf

	EndProcedure

	; [ZC-LiveInclude] added 22/12/2026 - is this source a part of a program, not one to check on its own? Its main file
	; option is set (Compiler Options), it is a .pbi, or it is in the project but no target compiles it
	Procedure.b bZC_Live_IsInclude(*Source.SourceFile)
		Protected bInclude.b = #False

		If *Source\UseMainFile
			bInclude = #True
		ElseIf LCase(GetExtensionPart(*Source\FileName$)) = "pbi"
			bInclude = #True
		ElseIf *Source\ProjectFile And *Source\FileName$ <> ""
			bInclude = #True
			PushListPosition(ProjectTargets())

			ForEach ProjectTargets()

				If ProjectTargets()\FileName$ <> "" And IsEqualFile(ProjectTargets()\FileName$, *Source\FileName$)
					bInclude = #False		; a target compiles this file: it is a main file
					Break
				EndIf

			Next

			PopListPosition(ProjectTargets())
		EndIf

		ProcedureReturn bInclude
	EndProcedure

	; [ZC-LiveInclude] a compiler message about something missing (made in another file of the program)
	Procedure.b bZC_Live_Missing(sMsg.s)
		Protected sLow.s = LCase(sMsg), bMissing.b = #False

		If FindString(sLow, "not found") Or FindString(sLow, "is not a function, array, list, map or macro")
			bMissing = #True
		EndIf

		ProcedureReturn bMissing
	EndProcedure

	; [ZC-LiveCheck] runs the compiler's syntax check - in its own thread
	Procedure ZC_Live_Thread(*Job.ZCLiveJob)
		Protected iProg.i

		iProg = RunProgram(*Job\sCompiler, *Job\sArgs, *Job\sDir, #PB_Program_Open | #PB_Program_Read | #PB_Program_Hide)

		If iProg

			While ProgramRunning(iProg)

				If AvailableProgramOutput(iProg)
					*Job\sOutput + ReadProgramString(iProg) + #LF$
				Else
					Delay(10)
				EndIf

			Wend

			While AvailableProgramOutput(iProg)
				*Job\sOutput + ReadProgramString(iProg) + #LF$
			Wend

			*Job\iExit = ProgramExitCode(iProg)
			CloseProgram(iProg)	; cleanup
		Else
			*Job\iExit = -1		; the compiler couldn't be started: no marks
		EndIf

		PostEvent(#ZC_Event_LiveDone, #WINDOW_Main, 0, 0, *Job)	; the main thread shows it (and frees the job)
	EndProcedure

	; [ZC-LiveLoud] added 22/12/2026 - the pulse of a new error's line tint: the eye sees a change far more than a thin line
	Procedure ZC_Live_PulseStop()

		If giZCLivePulse > 0
			RemoveWindowTimer(#WINDOW_Main, #TIMER_ZCLivePulse)
		EndIf

		If giZCLivePulseEd And IsGadget(giZCLivePulseEd)		; back to the soft tint
			ScintillaSendMessage(giZCLivePulseEd, #SCI_INDICSETALPHA, #INDICATOR_ZCLiveLine, #ZC_Live_TintSoft)
		EndIf

		giZCLivePulse	= 0
		giZCLivePulseEd	= 0
	EndProcedure

	Procedure ZC_Live_PulseStart()
		ZC_Live_PulseStop()

		If *ActiveSource
			giZCLivePulseEd	= *ActiveSource\EditorGadget
			giZCLivePulse	= #ZC_Live_Pulses
			ScintillaSendMessage(giZCLivePulseEd, #SCI_INDICSETALPHA, #INDICATOR_ZCLiveLine, #ZC_Live_TintStrong)
			AddWindowTimer(#WINDOW_Main, #TIMER_ZCLivePulse, #ZC_Live_PulseMs)
		EndIf

	EndProcedure

	; the timer (UserInterface.pb): strong and soft in turn, then it stays soft
	Procedure ZC_Live_Pulse()
		Protected lAlpha.l

		If giZCLivePulse <= 1 Or giZCLivePulseEd = 0 Or IsGadget(giZCLivePulseEd) = 0
			ZC_Live_PulseStop()
			ProcedureReturn
		EndIf

		giZCLivePulse - 1

		If giZCLivePulse % 2 = 0
			lAlpha = #ZC_Live_TintStrong
		Else
			lAlpha = #ZC_Live_TintSoft
		EndIf

		ScintillaSendMessage(giZCLivePulseEd, #SCI_INDICSETALPHA, #INDICATOR_ZCLiveLine, lAlpha)
	EndProcedure

	; [ZC-LiveCheck] #ZC_Event_LiveDone: mark the error (or clear the old mark)
	Procedure ZC_Live_Done()
		Protected *Job.ZCLiveJob = EventData(), iRe.i, iLine.i, iStart.i, iEnd.i, sMsg.s, sFile.s, sOld.s
		Protected iStop.i = -1, sStop.s, sNote.s, sNoteWas.s	; [ZC-LiveStop] where an include's check stopped, and why

		If *Job = 0
			ProcedureReturn
		EndIf

		If *Job\iGen = giZCLiveGen And *Job\Source = *ActiveSource And *ActiveSource And *Job\iExit >= 0	; still the text in the editor
			sOld = gsZCLiveMsg
			SendEditorMessage(#SCI_SETINDICATORCURRENT,	#INDICATOR_ZCLiveLine)		; [ZC-LiveLoud] the line tint off too
			SendEditorMessage(#SCI_INDICATORCLEARRANGE,	0, SendEditorMessage(#SCI_GETLENGTH))
			ZC_Live_PulseStop()														; [ZC-LiveLoud]
			SendEditorMessage(#SCI_SETINDICATORCURRENT,	#INDICATOR_ZCLiveError)
			SendEditorMessage(#SCI_INDICATORCLEARRANGE,	0, SendEditorMessage(#SCI_GETLENGTH))
			giZCLiveLine	= -1
			gsZCLiveMsg		= ""
			*gZCLiveSource	= 0
			gbZCLiveNote	= #False		; [ZC-LiveStop]
			gsZCLiveNote	= ""
			sNoteWas		= gsZCLiveNoteLast	; [ZC-LiveStop] the note said last time (said again only when it changes)
			gsZCLiveNoteLast	= ""

			If *Job\iExit <> 0
				iRe = CreateRegularExpression(#PB_Any, "Line (\d+)\s*-\s*(.+)")

				If iRe

					If ExamineRegularExpression(iRe, *Job\sOutput) And NextRegularExpressionMatch(iRe)
						iLine	= Val(RegularExpressionGroup(iRe, 1)) - 1
						sMsg	= Trim(RegularExpressionGroup(iRe, 2))
						sFile	= GetFilePart(*Job\sTemp)

						If LCase(Left(sMsg, Len(sFile) + 1)) = LCase(sFile + ":")	; "ZC_LiveCheck_3.pb: ..." = this source
							sMsg = Trim(Mid(sMsg, Len(sFile) + 2))
						ElseIf FindString(Left(sMsg, FindString(sMsg + ":", ":")), ".pb")	; "Other.pbi: ..." = an included file
							sMsg  = sZC_Tr("in an included file") + " - " + sMsg	; [ZC-Lang5] in the IDE's language
							iLine = -1
						EndIf

						; [ZC-LiveInclude] added 22/12/2026 - an include file checked on its own: what is missing is made elsewhere
						If *Job\bInclude And bZC_Live_Missing(sMsg)
							iStop	= iLine		; [ZC-LiveStop] kept for the grey note (-1 = in another included file)
							sStop	= sMsg
							sMsg	= ""
							iLine	= -1
						EndIf

						If iLine >= 0 And iLine < SendEditorMessage(#SCI_GETLINECOUNT)	; the wavy line under the code of that line
							iStart	= SendEditorMessage(#SCI_GETLINEINDENTPOSITION, iLine)
							iEnd	= SendEditorMessage(#SCI_GETLINEENDPOSITION, iLine)

							If iEnd <= iStart	; an empty line: under the whole line end
								iStart = SendEditorMessage(#SCI_POSITIONFROMLINE, iLine)
								iEnd   = iStart + 1
							EndIf

							SendEditorMessage(#SCI_INDICATORFILLRANGE, iStart, iEnd - iStart)
							giZCLiveLine	= iLine
							*gZCLiveSource	= *Job\Source

							; [ZC-LiveLoud] added 22/12/2026 - a red tint behind the whole line; a new error pulses a few times
							iStart	= SendEditorMessage(#SCI_POSITIONFROMLINE, iLine)
							iEnd	= SendEditorMessage(#SCI_GETLINEENDPOSITION, iLine)

							If iEnd <= iStart
								iEnd = iStart + 1
							EndIf

							If giZCLiveTint		; [ZC-LiveOpts] Preferences > Editor: "Red tint behind the error line"
								SendEditorMessage(#SCI_SETINDICATORCURRENT,	#INDICATOR_ZCLiveLine)
								SendEditorMessage(#SCI_INDICATORFILLRANGE,	iStart, iEnd - iStart)

								If sMsg <> sOld And giZCLivePulseOn	; [ZC-LiveOpts] "Pulse the tint when a new error appears"
									ZC_Live_PulseStart()
								EndIf

							EndIf

						EndIf

						gsZCLiveMsg = sMsg

						; [ZC-LiveStop] added 22/12/2026 - an include's check stopped at something made in another file: a grey note
						; (no red mark), and its line's tip says what wasn't found - so a quiet Live check doesn't look broken
						If sStop <> ""

							If iStop >= 0 And iStop < SendEditorMessage(#SCI_GETLINECOUNT)
								sNote			= sZC_TrF("Live check: checked up to line %1 - the rest uses things made in another file", Str(iStop + 1))
								giZCLiveLine	= iStop
								*gZCLiveSource	= *Job\Source
								gbZCLiveNote	= #True
								gsZCLiveNote	= sStop
							Else
								sNote = sZC_Tr("Live check: stopped in an included file - it uses things made in another file")
							EndIf

							If sNote <> sNoteWas
								giZCStatusColour = #ZC_Live_TextGrey
								ChangeStatus(sNote, 6000)
							EndIf

						EndIf

						gsZCLiveNoteLast = sNote

						If sStop <> ""
							; the note is said above
						ElseIf sMsg = "" And sOld <> ""		; [ZC-LiveInclude] the old error is gone
							giZCStatusColour = #ZC_Live_TextGreen
							ChangeStatus(sZC_Tr("Live check: no errors"), 2000)
						ElseIf sMsg <> sOld And sMsg <> ""	; the status bar only when it's news  [ZC-LiveInclude] And sMsg <> ""
							If iLine >= 0
								giZCStatusColour = #ZC_Live_TextRed		; [ZC-StatusColour] the message in red
								ChangeStatus(sZC_TrF("Live check: line %1", Str(iLine + 1)) + " - " + sMsg, 6000)	; [ZC-Lang5] in the IDE's language
							Else
								giZCStatusColour = #ZC_Live_TextRed		; [ZC-StatusColour]
								ChangeStatus(sZC_Tr("Live check:") + " " + sMsg, 6000)	; [ZC-Lang5] in the IDE's language
							EndIf
						EndIf

					EndIf

					FreeRegularExpression(iRe)	; cleanup
				EndIf

			ElseIf sOld <> ""
				giZCStatusColour = #ZC_Live_TextGreen		; [ZC-StatusColour] put right: in green
				ChangeStatus(sZC_Tr("Live check: no errors"), 2000)	; [ZC-Lang5] in the IDE's language
			EndIf

		EndIf

		DeleteFile(*Job\sTemp)	; cleanup
		FreeStructure(*Job)
	EndProcedure

	; [ZC-LiveCheck] the timer fired (typing stopped): copy the text and start a check
	Procedure ZC_Live_Start()
		Protected *Job.ZCLiveJob, *Text, iLen.i, iFile.i, sDir.s, sCompiler.s

		If giZCLiveCheck = 0 Or *ActiveSource = 0 Or *ActiveSource\IsCode = 0
			ProcedureReturn
		EndIf

		sCompiler = *CurrentCompiler\Executable$

		If FileSize(sCompiler) <= 0
			ProcedureReturn
		EndIf

		If gbZCLiveBound = #False
			BindEvent(#ZC_Event_LiveDone, @ZC_Live_Done(), #WINDOW_Main)
			gbZCLiveBound = #True
		EndIf

		*Job = AllocateStructure(ZCLiveJob)

		If *Job = 0
			ProcedureReturn
		EndIf

		*Job\iGen		= giZCLiveGen
		*Job\Source		= *ActiveSource
		*Job\bInclude	= bZC_Live_IsInclude(*ActiveSource)	; [ZC-LiveInclude]
		*Job\sCompiler	= sCompiler
		*Job\sTemp		= GetTemporaryDirectory() + "ZC_LiveCheck_" + Str(*ActiveSource\ID) + ".pb"
		sDir			= GetPathPart(*ActiveSource\FileName$)

		If sDir = ""
			sDir = GetTemporaryDirectory()
		EndIf

		*Job\sDir = sDir

		; the copy: IncludePath at the start of line 1 (same line numbers), then the editor's text (UTF-8)
		iLen	= SendEditorMessage(#SCI_GETLENGTH)
		*Text	= AllocateMemory(iLen + 1)
		iFile	= CreateFile(#PB_Any, *Job\sTemp)

		If *Text = 0 Or iFile = 0

			If *Text
				FreeMemory(*Text)
			EndIf

			If iFile
				CloseFile(iFile)
			EndIf

			FreeStructure(*Job)
			ProcedureReturn
		EndIf

		SendEditorMessage(#SCI_GETTEXT, iLen + 1, *Text)
		WriteStringFormat(iFile, #PB_UTF8)

		If *ActiveSource\FileName$ <> ""
			WriteString(iFile, "IncludePath " + #DQUOTE$ + sDir + #DQUOTE$ + " : ", #PB_UTF8)
		EndIf

		WriteData(iFile, *Text, iLen)
		CloseFile(iFile)	; cleanup
		FreeMemory(*Text)

		CompilerIf #CompileWindows
			*Job\sArgs = #DQUOTE$ + *Job\sTemp + #DQUOTE$ + " /CHECK"

			If *ActiveSource\EnableThread
				*Job\sArgs + " /THREAD"
			EndIf

		CompilerElse
			*Job\sArgs = #DQUOTE$ + *Job\sTemp + #DQUOTE$ + " --check"

			If *ActiveSource\EnableThread
				*Job\sArgs + " --thread"
			EndIf

		CompilerEndIf

		If CreateThread(@ZC_Live_Thread(), *Job) = 0
			DeleteFile(*Job\sTemp)
			FreeStructure(*Job)
		EndIf

	EndProcedure

	; [ZC-LiveCheck] the mouse rests on the error line: its message as a tip (#True = shown, the normal tip is skipped)
	Procedure.b bZC_Live_Hover(iPosition.i)

		If giZCLiveLine < 0 Or *gZCLiveSource <> *ActiveSource Or iPosition < 0
			ProcedureReturn #False
		EndIf

		If SendEditorMessage(#SCI_LINEFROMPOSITION, iPosition) <> giZCLiveLine
			ProcedureReturn #False
		EndIf

		If gbZCLiveNote		; [ZC-LiveStop] not an error: where the check stopped
			SendEditorMessage(#SCI_CALLTIPSHOW, iPosition, ToUTF8(sZC_Tr("Live check stopped here (made in another file):") + " " + gsZCLiveNote))
		Else
			SendEditorMessage(#SCI_CALLTIPSHOW, iPosition, ToUTF8("Error: " + gsZCLiveMsg))
		EndIf
		ProcedureReturn #True
	EndProcedure

	; [ZC-LiveCheck] the underline's look - called when an editor is set up
	Procedure ZC_Live_Setup()
		SendEditorMessage(#SCI_INDICSETSTYLE,	#INDICATOR_ZCLiveError, #INDIC_SQUIGGLE)
		SendEditorMessage(#SCI_INDICSETFORE,	#INDICATOR_ZCLiveError, #ZC_Live_Colour)
		SendEditorMessage(2751,					#INDICATOR_ZCLiveError, DesktopScaledX(#ZC_Live_Stroke))	; [ZC-LiveLoud] SCI_INDICSETSTROKEWIDTH: thicker
		SendEditorMessage(#SCI_INDICSETSTYLE,			#INDICATOR_ZCLiveLine, #INDIC_FULLBOX)			; [ZC-LiveLoud] the line tint
		SendEditorMessage(#SCI_INDICSETFORE,			#INDICATOR_ZCLiveLine, #ZC_Live_Colour)
		SendEditorMessage(#SCI_INDICSETALPHA,			#INDICATOR_ZCLiveLine, #ZC_Live_TintSoft)
		SendEditorMessage(#SCI_INDICSETOUTLINEALPHA,	#INDICATOR_ZCLiveLine, 0)
		SendEditorMessage(#SCI_INDICSETUNDER,			#INDICATOR_ZCLiveLine, #True)					; under the text: it stays easy to read
	EndProcedure

CompilerEndIf

; ---------------------------------------------- 2. parameter hints ----------------------------------------------
CompilerIf #ZC_ParamHint

	Global gbZCHintOn.b			; [ZC-ParamHint] our tip is showing
	Global gsZCHintName.s		; the command it is for, at giZCHintPos
	Global giZCHintPos.i
	Global gsZCHintText.s		; its text
	Global giZCHintParam.i = -1	; the parameter lit

	; [ZC-ParamHint] take our tip away (if it is ours)
	Procedure ZC_ParamHint_Cancel()

		If gbZCHintOn
			SendEditorMessage(#SCI_CALLTIPCANCEL)
			gbZCHintOn		= #False
			gsZCHintName	= ""
			giZCHintParam	= -1
		EndIf

	EndProcedure

	; [ZC-ParamHint] where parameter iParam (0 based) is in a help text like "OpenWindow(#Window, x, y [, Flags])":
	; its first character in *iStart, just after its last in *iEnd (characters, 0 based) - #False = no such parameter
	Procedure.b bZC_ParamHint_Span(sHelp.s, iParam.i, *iStart.Integer, *iEnd.Integer)
		Protected iPos.i, iDepth.i, iNow.i, iFrom.i, sChar.s, iLen.i = Len(sHelp)

		iPos = FindString(sHelp, "(")

		If iPos = 0
			ProcedureReturn #False
		EndIf

		iFrom = iPos + 1	; 1 based

		For iPos = iPos + 1 To iLen + 1
			sChar = Mid(sHelp, iPos, 1)

			If sChar = "("
				iDepth + 1
			ElseIf sChar = ")" And iDepth > 0
				iDepth - 1
			ElseIf (sChar = "," And iDepth = 0) Or (sChar = ")" And iDepth = 0) Or iPos > iLen

				If iNow = iParam	; trim spaces and the [ ] of optional parameters
					iLen = iPos

					While iFrom < iLen And FindString(" [", Mid(sHelp, iFrom, 1))
						iFrom + 1
					Wend

					While iLen > iFrom And FindString(" []", Mid(sHelp, iLen - 1, 1))
						iLen - 1
					Wend

					*iStart\i	= iFrom - 1
					*iEnd\i		= iLen - 1
					ProcedureReturn Bool(iLen > iFrom)
				EndIf

				If sChar = ")"
					Break
				EndIf

				iNow  + 1
				iFrom = iPos + 1
			EndIf

		Next

		ProcedureReturn #False
	EndProcedure

	; [ZC-ParamHint] show / move / take away the tip for the call the cursor is in (bTyped: just typed "(" or ",")
	Procedure ZC_ParamHint_Update(bTyped.b)
		Protected iCaret.i, iLine.i, iLineStart.i, iCol.i, sLine.s, iPos.i, sChar.s, bString.b, iTop.i, iNameEnd.i, iNameStart.i
		Protected sName.s, sHelp.s, iParam.i, iShowPos.i, iStart.Integer, iEnd.Integer
		Protected Dim iZCOpen.i(64)		; where each open ( is (1 based)
		Protected Dim iZCComma.i(64)	; commas counted inside it

		If giZCParamHint = 0 Or *ActiveSource = 0 Or *ActiveSource\IsCode = 0
			ZC_ParamHint_Cancel()
			FreeArray(iZCOpen())
			FreeArray(iZCComma())
			ProcedureReturn
		EndIf

		If bTyped = #False And gbZCHintOn = #False	; following the cursor only matters while our tip shows
			FreeArray(iZCOpen())
			FreeArray(iZCComma())
			ProcedureReturn
		EndIf

		iCaret		= SendEditorMessage(#SCI_GETCURRENTPOS)
		iLine		= SendEditorMessage(#SCI_LINEFROMPOSITION, iCaret)
		iLineStart	= SendEditorMessage(#SCI_POSITIONFROMLINE, iLine)
		iCol		= SendEditorMessage(#SCI_COUNTCHARACTERS, iLineStart, iCaret)
		sLine		= GetLine(iLine)

		For iPos = 1 To iCol	; the open brackets before the cursor (not in strings, stop at a comment)
			sChar = Mid(sLine, iPos, 1)

			If sChar = #DQUOTE$
				bString = 1 - bString
			ElseIf bString = #False

				Select sChar
					Case ";"
						iTop = 0
						Break

					Case "("

						If iTop < 64
							iTop + 1
							iZCOpen(iTop)	= iPos
							iZCComma(iTop)	= 0
						EndIf

					Case ")"

						If iTop > 0
							iTop - 1
						EndIf

					Case ","

						If iTop > 0
							iZCComma(iTop) + 1
						EndIf

				EndSelect

			EndIf

		Next

		If iTop = 0 Or bString	; not inside a call
			ZC_ParamHint_Cancel()
			FreeArray(iZCOpen())
			FreeArray(iZCComma())
			ProcedureReturn
		EndIf

		iNameEnd	= iZCOpen(iTop) - 1	; the name just before the (
		iNameStart	= iNameEnd

		While iNameStart >= 1 And FindString("abcdefghijklmnopqrstuvwxyz0123456789_$", LCase(Mid(sLine, iNameStart, 1)))
			iNameStart - 1
		Wend

		sName	= Mid(sLine, iNameStart + 1, iNameEnd - iNameStart)
		iParam	= iZCComma(iTop)
		FreeArray(iZCOpen())	; cleanup
		FreeArray(iZCComma())

		If sName = "" Or (Asc(sName) >= '0' And Asc(sName) <= '9')
			ZC_ParamHint_Cancel()
			ProcedureReturn
		EndIf

		iShowPos = SendEditorMessage(#ZC_SCI_PositionRelative, iLineStart, iNameStart)

		If gbZCHintOn And sName = gsZCHintName And iShowPos = giZCHintPos
			sHelp = gsZCHintText	; the same call: only the lit parameter may change
		Else
			sHelp = GenerateQuickHelpText(sLine, sName, iLine, iNameStart)

			If FindString(sHelp, "(") = 0	; not a command / procedure with parameters (If, While ...)
				ZC_ParamHint_Cancel()
				ProcedureReturn
			EndIf

			SendEditorMessage(#SCI_CALLTIPSHOW, iShowPos, ToUTF8(sHelp))
			SendEditorMessage(#SCI_CALLTIPSETFOREHLT, #ZC_Hint_LitColour)
			gbZCHintOn		= #True
			gsZCHintName	= sName
			giZCHintPos		= iShowPos
			gsZCHintText	= sHelp
			giZCHintParam	= -1
		EndIf

		If iParam <> giZCHintParam
			giZCHintParam = iParam

			If bZC_ParamHint_Span(sHelp, iParam, @iStart, @iEnd)	; Scintilla counts the tip in UTF-8 bytes
				SendEditorMessage(#SCI_CALLTIPSETHLT, StringByteLength(Left(sHelp, iStart\i), #PB_UTF8), StringByteLength(Left(sHelp, iEnd\i), #PB_UTF8))
			Else
				SendEditorMessage(#SCI_CALLTIPSETHLT, 0, 0)	; past the last parameter: nothing lit
			EndIf

		EndIf

	EndProcedure

	; [ZC-ParamHint] #True while our tip shows (the mouse leaving a word mustn't take it away)
	Procedure.b bZC_ParamHint_On()
		ProcedureReturn gbZCHintOn
	EndProcedure

CompilerEndIf
