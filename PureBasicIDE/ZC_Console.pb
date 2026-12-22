; --------------------------------------------------------------------------------------------
;  [ZC-Licence] Copyright (c) 2026 Zeb (github.com/sZebuddi). Written by Zeb & Claude.
;  Part of an unofficial modified PureBasic IDE. Licensed under the GNU GPL v3 -
;  see LICENSE in the project root. Not made or supported by Fantaisie Software.
;  [ZC-Credit] Extra term (GPL v3 s.7b): keep the Zeb & Claude credit - see ZC-NOTICE.txt.
; --------------------------------------------------------------------------------------------
;  [ZC-Console] New file - added by Zeb & Claude, 2026-11-24
;  Last updated : 11/12/2026 UK   (version 6 [ZC-LogSame] the same background as the other tabs; [ZC-ModernAll] flat buttons);  26/11/2026 14:20 UK   (version 5 [ZC-Lang5] its texts in the IDE's language);  24/11/2026 15:40 UK   (version 4 [ZC-ConFlicker] its panel in its own background colour);  24/11/2026 15:28 UK   (version 3 [ZC-LogTabs] in its own tab, the full width (no split));  24/11/2026 15:13 UK   (version 2 [ZC-ConKeys] Return / Tab / Shift+Tab and Ctrl+letters reach the shell - the IDE had them as shortcuts);  24/11/2026 14:15 UK   (version 1)
;
;  A real console in the log's place: the "Console" tab beside "Log" and "Linter" ([ZC-LogTabs] version 3: was
;  right of them on a split, #GADGET_ZCConsolePair - too narrow). The tabs are the log unit #ZC_LogUnit, so it goes
;  wherever the log goes.
;
;    - Windows: cmd or PowerShell (chosen above it, kept in the Preferences) through ConPTY
;      (CreatePseudoConsole, Windows 10 1809 or later): programs see a real console - colours, prompts,
;      progress bars, Ctrl+C and cmd's own line editing and history (Up / Down) all work
;    - Linux: your own shell ($SHELL, else /bin/bash) through forkpty(); the shell choice is hidden there
;    - what the shell sends is run through a small terminal emulator (the screen as a grid of cells:
;      cursor moves, erasing, colours) and shown in a read-only Scintilla: the lines that scroll off the top
;      stay above it (up to #ZC_Con_ScrollMax lines), the screen is the bottom part
;    - keys typed in it go to the shell; Ctrl+C copies when text is selected, else stops the program;
;      Ctrl+V pastes (to the shell); Page Up / Down and the mouse wheel scroll back
;    - "cd here": the shell goes to the active source's folder; Clear; Restart
;    - started the first time it is clicked or a key is pressed in it (no shell running until then)
;    - reading the shell's output is done by a thread (PostEvent to the main thread), so the IDE never waits
;    - stage 1: no full-screen programs (vim, htop ...) and no background colours yet
;
;  Built in when #ZC_Console = 1 (ZC_Features.pb; the Build Setup app's "Console" tick box).
; --------------------------------------------------------------------------------------------

CompilerIf Defined(SCI_SETLEXER, #PB_Constant) = #False
	#SCI_SETLEXER = 4001
CompilerEndIf

#ZC_Con_ScrollMax	= 5000		; lines kept above the screen
#ZC_Con_BufMax		= 16777216	; output waiting for the main thread is never allowed past 16 MB
#ZC_Con_StyleBold	= 17		; the default colour, bold (styles 1 - 16 are the 16 console colours)

Structure ZC_ConRun
	iLen.i		; bytes (UTF-8)
	iStyle.i
EndStructure

; the screen: one cell per character
Global giZCConCols.i		= 80
Global giZCConRows.i		= 25
Global Dim guZCConCell.u(80 * 25)	; its character
Global Dim gaZCConStyle.a(80 * 25)	; its style (0 = default, 1 - 16 = colours, 17 = bold)
Global giZCConRow.i, giZCConCol.i	; the cursor
Global giZCConSavedRow.i, giZCConSavedCol.i
Global gbZCConWrapNext.b			; the last column was written: the next character starts a new line
Global giZCConFg.i					; the colour being written (0 = default, 1 - 16)
Global gbZCConBold.b

; the escape-code reader (kept between output pieces)
Global giZCConState.i				; 0 text, 1 after ESC, 2 CSI, 3 OSC, 4 one charset char, 5 OSC's ESC
Global gsZCConParams.s				; a CSI's numbers
Global gbZCConPrivate.b				; a CSI with ? (private mode)
Global giZCConUtfLeft.i, giZCConUtfCode.i

; what is in the Scintilla: the lines above the screen, then the screen
Global giZCConScreenPos.i			; where the screen starts (bytes)
Global gsZCConPending.s				; lines that left the screen, not in the Scintilla yet
Global NewList gZCConPendRun.ZC_ConRun()
Global gsZCConBuild.s				; the screen's text being made
Global NewList gZCConBuildRun.ZC_ConRun()

; the shell
Global gbZCConRunning.b
Global giZCConSession.i				; + 1 each start: events from an older shell are ignored
Global giZCConMutex.i
Global *gZCConBuf, giZCConBufLen.i	; output from the reader thread, waiting for the main thread
Global gbZCConPosted.b				; an output event is on its way already
Global giZCConReader.i, giZCConWatcher.i
Global gsZCConShellName.s			; shown in the title

CompilerIf #CompileWindows

	Structure ZC_STARTUPINFOEX
		StartupInfo.STARTUPINFO
		iAttributeList.i
	EndStructure

	Prototype.l ZC_ProtoCreatePC(lSize.l, hInput.i, hOutput.i, lFlags.l, *phPC)
	Prototype.l ZC_ProtoResizePC(hPC.i, lSize.l)
	Prototype	ZC_ProtoClosePC(hPC.i)
	Prototype.l ZC_ProtoInitAttr(*pList, lCount.l, lFlags.l, *piSize)
	Prototype.l ZC_ProtoUpdateAttr(*pList, lFlags.l, iAttribute.i, iValue.i, iSize.i, *pPrev, *pRetSize)
	Prototype	ZC_ProtoDeleteAttr(*pList)

	#ZC_PROC_THREAD_ATTRIBUTE_PSEUDOCONSOLE	= $00020016
	#ZC_EXTENDED_STARTUPINFO_PRESENT		= $00080000

	Global giZCConKernel.i			; kernel32, for the ConPTY functions (Windows 10 1809+)
	Global gZCConCreatePC.ZC_ProtoCreatePC, gZCConResizePC.ZC_ProtoResizePC, gZCConClosePC.ZC_ProtoClosePC
	Global gZCConInitAttr.ZC_ProtoInitAttr, gZCConUpdateAttr.ZC_ProtoUpdateAttr, gZCConDeleteAttr.ZC_ProtoDeleteAttr
	Global giZCConPC.i, giZCConInWrite.i, giZCConOutRead.i, giZCConProcess.i, giZCConProcThread.i
	Global *gZCConAttr
	Global giZCConOldProc.i			; the view's own window procedure (it is subclassed for the keys)

CompilerElse

	Structure ZC_WinSize
		uRow.u
		uCol.u
		uXPixel.u
		uYPixel.u
	EndStructure

	ImportC "-lutil"
		ZC_forkpty.l(*plMaster, *pName, *pTermios, *pWinSize) As "forkpty"
	EndImport

	ImportC ""
		ZC_read.i(lFD.l, *pBuf, iCount.i) As "read"
		ZC_write.i(lFD.l, *pBuf, iCount.i) As "write"
		ZC_close.l(lFD.l) As "close"
		ZC_ioctl.l(lFD.l, iRequest.i, *pArg) As "ioctl"
		ZC_kill.l(lPid.l, lSignal.l) As "kill"
		ZC_waitpid.l(lPid.l, *plStatus, lOptions.l) As "waitpid"
		ZC_chdir.l(*pPath) As "chdir"
		ZC_setenv.l(*pName, *pValue, lOverwrite.l) As "setenv"
		ZC_execvp.l(*pFile, *pArgv) As "execvp"
		ZC_exit(lStatus.l) As "_exit"
		ZC_g_signal_connect_data.i(*pInstance, *pSignal, *pHandler, *pData, *pDestroy, lFlags.l) As "g_signal_connect_data"
		ZC_gdk_keyval_to_unicode.l(lKeyval.l) As "gdk_keyval_to_unicode"
	EndImport

	#ZC_TIOCSWINSZ = $5414

	Global glZCConFD.l = -1			; the pty's master side
	Global glZCConPid.l				; the shell's process

CompilerEndIf

; ---------------------------------------------------------------------------------------------
;  colours and font
; ---------------------------------------------------------------------------------------------

; the 16 console colours (Windows Terminal's "Campbell"), 1 based like the styles
Procedure.i iZC_Console_Palette(iIndex.i)

	Select iIndex
		Case 1	: ProcedureReturn RGB( 12,  12,  12)	; black
		Case 2	: ProcedureReturn RGB(197,  15,  31)	; red
		Case 3	: ProcedureReturn RGB( 19, 161,  14)	; green
		Case 4	: ProcedureReturn RGB(193, 156,   0)	; yellow
		Case 5	: ProcedureReturn RGB(  0,  55, 218)	; blue
		Case 6	: ProcedureReturn RGB(136,  23, 152)	; magenta
		Case 7	: ProcedureReturn RGB( 58, 150, 221)	; cyan
		Case 8	: ProcedureReturn RGB(204, 204, 204)	; white
		Case 9	: ProcedureReturn RGB(118, 118, 118)	; bright black (grey)
		Case 10	: ProcedureReturn RGB(231,  72,  86)	; bright red
		Case 11	: ProcedureReturn RGB( 22, 198,  12)	; bright green
		Case 12	: ProcedureReturn RGB(249, 241, 165)	; bright yellow
		Case 13	: ProcedureReturn RGB( 59, 120, 255)	; bright blue
		Case 14	: ProcedureReturn RGB(180,   0, 158)	; bright magenta
		Case 15	: ProcedureReturn RGB( 97, 214, 214)	; bright cyan
		Case 16	: ProcedureReturn RGB(242, 242, 242)	; bright white
	EndSelect

	ProcedureReturn RGB(204, 204, 204)
EndProcedure

; colours and font: the Tools panel's colours (when it uses its own), else the editor's; the editor's font (fixed width)
Procedure ZC_Console_Colours()
	Protected iView.i = #GADGET_ZCConsoleView
	Protected iBack.i, iFore.i, iStyle.i, *pFont

	If IsGadget(iView) = 0
		ProcedureReturn
	EndIf

	iBack	= iZC_LogBack()	; [ZC-LogSame] all the tabs of the log panel alike (were: the Tools panel's, else the editor's)
	iFore	= iZC_LogFore()

	If EditorFontName$ <> ""
		*pFont = UTF8(EditorFontName$)

		If *pFont
			ScintillaSendMessage(iView, #SCI_STYLESETFONT, #STYLE_DEFAULT, *pFont)
			FreeMemory(*pFont)	; cleanup
		EndIf

	EndIf

	If EditorFontSize > 0
		ScintillaSendMessage(iView, #SCI_STYLESETSIZE, #STYLE_DEFAULT, EditorFontSize)
	EndIf

	ScintillaSendMessage(iView, #SCI_STYLESETFORE,	#STYLE_DEFAULT,	iFore)
	ScintillaSendMessage(iView, #SCI_STYLESETBACK,	#STYLE_DEFAULT,	iBack)
	ScintillaSendMessage(iView, #SCI_STYLECLEARALL,	0,				0)

	For iStyle = 1 To 16
		ScintillaSendMessage(iView, #SCI_STYLESETFORE, iStyle, iZC_Console_Palette(iStyle))
	Next iStyle

	ScintillaSendMessage(iView, #SCI_STYLESETBOLD,		#ZC_Con_StyleBold,	#True)
	ScintillaSendMessage(iView, #SCI_SETSELBACK,		#True,				Colors(#COLOR_Selection)\DisplayValue)
	ScintillaSendMessage(iView, #SCI_SETCARETFORE,		iFore,				0)

	If IsGadget(#GADGET_ZCConsoleTitle)
		ToolsPanel_ApplyColors(#GADGET_ZCConsoleTitle)
		SetGadgetColor(#GADGET_ZCConsoleTitle, #PB_Gadget_BackColor, iBack)	; [ZC-LogSame]
		SetGadgetColor(#GADGET_ZCConsoleTitle, #PB_Gadget_FrontColor, iFore)
	EndIf

	If IsGadget(#GADGET_ZCConsole)	; [ZC-ConFlicker] its panel in the console's own background: a repaint shows dark, not white
		SetGadgetColor(#GADGET_ZCConsole, #PB_Gadget_BackColor, iBack)
	EndIf

EndProcedure

; ---------------------------------------------------------------------------------------------
;  the screen (a grid of cells) and the lines that leave it
; ---------------------------------------------------------------------------------------------

Procedure.i iZC_Console_Utf8Len(iChar.i)

	If iChar < $80
		ProcedureReturn 1
	ElseIf iChar < $800
		ProcedureReturn 2
	EndIf

	ProcedureReturn 3
EndProcedure

Procedure ZC_Console_AddRun(List stRuns.ZC_ConRun(), iLen.i, iStyle.i)

	If LastElement(stRuns())	; (two Ifs: the style is only looked at when there is an element)

		If stRuns()\iStyle = iStyle
			stRuns()\iLen + iLen
			ProcedureReturn
		EndIf

	EndIf

	AddElement(stRuns())
	stRuns()\iLen	= iLen
	stRuns()\iStyle	= iStyle

EndProcedure

; one screen row as text: to the pending lines (bPending) or the screen being made; its line feed too when bLF
Procedure ZC_Console_RowOut(iRow.i, bPending.b, bLF.b)
	Protected iCol.i, iEnd.i, iCell.i, iChar.i, sRow.s

	iCell = iRow * giZCConCols
	iEnd  = giZCConCols

	While iEnd > 0 And guZCConCell(iCell + iEnd - 1) = ' ' And gaZCConStyle(iCell + iEnd - 1) = 0	; trailing blanks left off
		iEnd - 1
	Wend

	If bPending = #False And iRow = giZCConRow And iEnd < giZCConCol	; the cursor's row: up to the cursor
		iEnd = giZCConCol
	EndIf

	sRow = Space(iEnd)

	For iCol = 0 To iEnd - 1
		iChar = guZCConCell(iCell + iCol)
		PokeU(@sRow + iCol * SizeOf(Character), iChar)

		If bPending
			ZC_Console_AddRun(gZCConPendRun(),	iZC_Console_Utf8Len(iChar), gaZCConStyle(iCell + iCol))
		Else
			ZC_Console_AddRun(gZCConBuildRun(),	iZC_Console_Utf8Len(iChar), gaZCConStyle(iCell + iCol))
		EndIf

	Next iCol

	If bLF
		sRow + #LF$
	EndIf

	If bPending
		gsZCConPending + sRow

		If bLF
			ZC_Console_AddRun(gZCConPendRun(), 1, 0)
		EndIf

	Else
		gsZCConBuild + sRow

		If bLF
			ZC_Console_AddRun(gZCConBuildRun(), 1, 0)
		EndIf

	EndIf

EndProcedure

Procedure ZC_Console_ClearCells(iFrom.i, iTo.i)	; cells iFrom to iTo - 1 blank
	Protected iCell.i

	If iFrom < 0
		iFrom = 0
	EndIf

	If iTo > giZCConCols * giZCConRows
		iTo = giZCConCols * giZCConRows
	EndIf

	For iCell = iFrom To iTo - 1
		guZCConCell(iCell)	= ' '
		gaZCConStyle(iCell)	= 0
	Next iCell

EndProcedure

; the top row leaves the screen (it goes above it), the rest move up, a blank row at the bottom
Procedure ZC_Console_ScrollUp()
	Protected iSize.i = giZCConCols * giZCConRows

	ZC_Console_RowOut(0, #True, #True)
	CopyMemory(@guZCConCell(giZCConCols),	@guZCConCell(0),	(iSize - giZCConCols) * SizeOf(Unicode))
	CopyMemory(@gaZCConStyle(giZCConCols),	@gaZCConStyle(0),	iSize - giZCConCols)
	ZC_Console_ClearCells(iSize - giZCConCols, iSize)
EndProcedure

Procedure ZC_Console_LineFeed()

	If giZCConRow >= giZCConRows - 1
		ZC_Console_ScrollUp()
	Else
		giZCConRow + 1
	EndIf

EndProcedure

Procedure ZC_Console_Put(iChar.i)
	Protected iStyle.i

	If gbZCConWrapNext	; the line was full: this one starts the next
		gbZCConWrapNext	= #False
		giZCConCol		= 0
		ZC_Console_LineFeed()
	EndIf

	iStyle = giZCConFg

	If gbZCConBold

		If iStyle >= 1 And iStyle <= 8
			iStyle + 8			; bold = the bright colour, as consoles do
		ElseIf iStyle = 0
			iStyle = #ZC_Con_StyleBold
		EndIf

	EndIf

	guZCConCell(giZCConRow * giZCConCols + giZCConCol)	= iChar
	gaZCConStyle(giZCConRow * giZCConCols + giZCConCol)	= iStyle

	If giZCConCol >= giZCConCols - 1
		gbZCConWrapNext = #True
	Else
		giZCConCol + 1
	EndIf

EndProcedure

Procedure ZC_Console_Reset()	; a blank screen, the cursor top left, the default colour
	ZC_Console_ClearCells(0, giZCConCols * giZCConRows)
	giZCConRow		= 0
	giZCConCol		= 0
	gbZCConWrapNext	= #False
	giZCConFg		= 0
	gbZCConBold		= #False
	giZCConState	= 0
	giZCConUtfLeft	= 0
EndProcedure

; ---------------------------------------------------------------------------------------------
;  the escape codes (the parts cmd, PowerShell and bash use for a line-by-line console)
; ---------------------------------------------------------------------------------------------

Procedure.i iZC_Console_Param(iIndex.i, iDefault.i)	; a CSI's number (1 based), its default when missing or 0
	Protected iValue.i = Val(StringField(gsZCConParams, iIndex, ";"))

	If iValue <= 0
		ProcedureReturn iDefault
	EndIf

	ProcedureReturn iValue
EndProcedure

Declare ZC_Console_Send(sText.s)

Procedure ZC_Console_SGR()	; ESC [ ... m: colours and bold
	Protected iIndex.i, iCount.i, iValue.i

	iCount = CountString(gsZCConParams, ";") + 1
	iIndex = 1

	While iIndex <= iCount
		iValue = Val(StringField(gsZCConParams, iIndex, ";"))

		Select iValue
			Case 0			: giZCConFg = 0 : gbZCConBold = #False
			Case 1			: gbZCConBold = #True
			Case 22			: gbZCConBold = #False
			Case 30 To 37	: giZCConFg = iValue - 29			; 1 - 8
			Case 39			: giZCConFg = 0
			Case 90 To 97	: giZCConFg = iValue - 81			; 9 - 16

			Case 38			; 38;5;n (256 colours: the first 16 kept) or 38;2;r;g;b (not shown yet)

				If Val(StringField(gsZCConParams, iIndex + 1, ";")) = 5
					iValue = Val(StringField(gsZCConParams, iIndex + 2, ";"))

					If iValue < 16
						giZCConFg = iValue + 1
					EndIf

					iIndex + 2
				ElseIf Val(StringField(gsZCConParams, iIndex + 1, ";")) = 2
					iIndex + 4
				EndIf

			Case 48			; background colours: not shown yet, their numbers skipped

				If Val(StringField(gsZCConParams, iIndex + 1, ";")) = 5
					iIndex + 2
				ElseIf Val(StringField(gsZCConParams, iIndex + 1, ";")) = 2
					iIndex + 4
				EndIf

		EndSelect

		iIndex + 1
	Wend

EndProcedure

Procedure ZC_Console_CSI(iFinal.i)	; ESC [ numbers final
	Protected iCount.i, iCell.i, iEnd.i, iMove.i

	If gbZCConPrivate	; ?25h / ?25l (cursor shown / hidden), ?1049h (other screen) ...: not needed for a line console
		ProcedureReturn
	EndIf

	gbZCConWrapNext = #False

	Select iFinal
		Case 'm'	: ZC_Console_SGR()
		Case 'H', 'f'	; row ; column
			giZCConRow = iZC_Console_Param(1, 1) - 1
			giZCConCol = iZC_Console_Param(2, 1) - 1

		Case 'A'	: giZCConRow - iZC_Console_Param(1, 1)
		Case 'B'	: giZCConRow + iZC_Console_Param(1, 1)
		Case 'C'	: giZCConCol + iZC_Console_Param(1, 1)
		Case 'D'	: giZCConCol - iZC_Console_Param(1, 1)
		Case 'E'	: giZCConRow + iZC_Console_Param(1, 1) : giZCConCol = 0
		Case 'F'	: giZCConRow - iZC_Console_Param(1, 1) : giZCConCol = 0
		Case 'G'	: giZCConCol = iZC_Console_Param(1, 1) - 1
		Case 'd'	: giZCConRow = iZC_Console_Param(1, 1) - 1

		Case 'J'	; erase in the screen
			iCell = giZCConRow * giZCConCols + giZCConCol

			Select Val(StringField(gsZCConParams, 1, ";"))
				Case 0	: ZC_Console_ClearCells(iCell, giZCConCols * giZCConRows)
				Case 1	: ZC_Console_ClearCells(0, iCell + 1)
				Case 2	: ZC_Console_ClearCells(0, giZCConCols * giZCConRows)

				Case 3	; the lines above the screen too (cls)
					ZC_Console_ClearCells(0, giZCConCols * giZCConRows)
					gsZCConPending = ""
					ClearList(gZCConPendRun())
					ScintillaSendMessage(#GADGET_ZCConsoleView, #SCI_SETREADONLY,		#False,	0)
					ScintillaSendMessage(#GADGET_ZCConsoleView, #SCI_DELETERANGE,		0,		giZCConScreenPos)
					ScintillaSendMessage(#GADGET_ZCConsoleView, #SCI_SETREADONLY,		#True,	0)
					giZCConScreenPos = 0
			EndSelect

		Case 'K'	; erase in the line
			iCell = giZCConRow * giZCConCols

			Select Val(StringField(gsZCConParams, 1, ";"))
				Case 0	: ZC_Console_ClearCells(iCell + giZCConCol,	iCell + giZCConCols)
				Case 1	: ZC_Console_ClearCells(iCell,				iCell + giZCConCol + 1)
				Case 2	: ZC_Console_ClearCells(iCell,				iCell + giZCConCols)
			EndSelect

		Case 'X'	; erase n characters
			iCell = giZCConRow * giZCConCols + giZCConCol
			iEnd  = giZCConRow * giZCConCols + giZCConCols
			iMove = iCell + iZC_Console_Param(1, 1)

			If iMove > iEnd
				iMove = iEnd
			EndIf

			ZC_Console_ClearCells(iCell, iMove)

		Case 'P'	; delete n characters (the rest of the line moves left)
			iCell  = giZCConRow * giZCConCols + giZCConCol
			iEnd   = giZCConRow * giZCConCols + giZCConCols
			iCount = iZC_Console_Param(1, 1)

			If iCell + iCount < iEnd
				CopyMemory(@guZCConCell(iCell + iCount),	@guZCConCell(iCell),	(iEnd - iCell - iCount) * SizeOf(Unicode))
				CopyMemory(@gaZCConStyle(iCell + iCount),	@gaZCConStyle(iCell),	iEnd - iCell - iCount)
				ZC_Console_ClearCells(iEnd - iCount, iEnd)
			Else
				ZC_Console_ClearCells(iCell, iEnd)
			EndIf

		Case '@'	; insert n blanks (the rest of the line moves right)
			iCell  = giZCConRow * giZCConCols + giZCConCol
			iEnd   = giZCConRow * giZCConCols + giZCConCols
			iCount = iZC_Console_Param(1, 1)

			If iCell + iCount < iEnd
				MoveMemory(@guZCConCell(iCell),		@guZCConCell(iCell + iCount),	(iEnd - iCell - iCount) * SizeOf(Unicode))
				MoveMemory(@gaZCConStyle(iCell),	@gaZCConStyle(iCell + iCount),	iEnd - iCell - iCount)
				ZC_Console_ClearCells(iCell, iCell + iCount)
			Else
				ZC_Console_ClearCells(iCell, iEnd)
			EndIf

		Case 'S'	; scroll up n lines
			For iCount = 1 To iZC_Console_Param(1, 1)
				ZC_Console_ScrollUp()
			Next iCount

		Case 's'	: giZCConSavedRow = giZCConRow : giZCConSavedCol = giZCConCol
		Case 'u'	: giZCConRow = giZCConSavedRow : giZCConCol = giZCConSavedCol

		Case 'n'	; 6n: where is the cursor? (some programs ask)

			If iZC_Console_Param(1, 0) = 6
				ZC_Console_Send(Chr(27) + "[" + Str(giZCConRow + 1) + ";" + Str(giZCConCol + 1) + "R")
			EndIf

	EndSelect

	; the cursor kept on the screen
	If giZCConRow < 0							: giZCConRow = 0							: EndIf
	If giZCConRow > giZCConRows - 1			: giZCConRow = giZCConRows - 1			: EndIf
	If giZCConCol < 0							: giZCConCol = 0							: EndIf
	If giZCConCol > giZCConCols - 1			: giZCConCol = giZCConCols - 1			: EndIf
EndProcedure

Procedure ZC_Console_Control(iChar.i)	; the control characters that are not part of an escape code

	Select iChar
		Case 13	: giZCConCol = 0 : gbZCConWrapNext = #False			; CR
		Case 10, 11, 12	: ZC_Console_LineFeed() : gbZCConWrapNext = #False	; LF (the shell sends CR LF)

		Case 8	; backspace
			gbZCConWrapNext = #False

			If giZCConCol > 0
				giZCConCol - 1
			EndIf

		Case 9	; tab: to the next 8th column
			giZCConCol = (giZCConCol / 8 + 1) * 8

			If giZCConCol > giZCConCols - 1
				giZCConCol = giZCConCols - 1
			EndIf

	EndSelect

EndProcedure

; a piece of the shell's output (UTF-8) through the emulator; an escape code or a character may be cut
; between two pieces, so the reader's state is kept between them
Procedure ZC_Console_Feed(*pData, iLen.i)
	Protected iPos.i, iByte.i

	For iPos = 0 To iLen - 1
		iByte = PeekA(*pData + iPos)

		Select giZCConState
			Case 0	; text

				If giZCConUtfLeft > 0 And iByte >= $80 And iByte < $C0	; the rest of a UTF-8 character
					giZCConUtfCode = (giZCConUtfCode << 6) | (iByte & $3F)
					giZCConUtfLeft - 1

					If giZCConUtfLeft = 0

						If giZCConUtfCode > $FFFF	; outside what one cell holds
							giZCConUtfCode = $FFFD
						EndIf

						ZC_Console_Put(giZCConUtfCode)
					EndIf

					Continue
				EndIf

				giZCConUtfLeft = 0

				If iByte = 27
					giZCConState = 1
				ElseIf iByte < 32
					ZC_Console_Control(iByte)
				ElseIf iByte < $80
					ZC_Console_Put(iByte)
				ElseIf iByte >= $F0
					giZCConUtfCode = iByte & $07 : giZCConUtfLeft = 3
				ElseIf iByte >= $E0
					giZCConUtfCode = iByte & $0F : giZCConUtfLeft = 2
				ElseIf iByte >= $C0
					giZCConUtfCode = iByte & $1F : giZCConUtfLeft = 1
				EndIf

			Case 1	; after ESC

				Select iByte
					Case '['
						giZCConState	= 2
						gsZCConParams	= ""
						gbZCConPrivate	= #False

					Case ']'		: giZCConState = 3								; OSC (window title ...): left out
					Case '(', ')'	: giZCConState = 4								; character set: one more character
					Case '7'		: giZCConSavedRow = giZCConRow : giZCConSavedCol = giZCConCol : giZCConState = 0
					Case '8'		: giZCConRow = giZCConSavedRow : giZCConCol = giZCConSavedCol : giZCConState = 0
					Case 'c'		: ZC_Console_Reset()
					Default			: giZCConState = 0
				EndSelect

			Case 2	; CSI

				If (iByte >= '0' And iByte <= '9') Or iByte = ';'
					gsZCConParams + Chr(iByte)
				ElseIf iByte >= $3C And iByte <= $3F	; ? > = <
					gbZCConPrivate = #True
				ElseIf iByte >= $40 And iByte <= $7E	; its last character
					ZC_Console_CSI(iByte)
					giZCConState = 0
				ElseIf iByte = 27						; broken off: a new escape code
					giZCConState = 1
				EndIf

			Case 3	; OSC: to BEL, or ESC \

				If iByte = 7
					giZCConState = 0
				ElseIf iByte = 27
					giZCConState = 5
				EndIf

			Case 4, 5
				giZCConState = 0
		EndSelect

	Next iPos

EndProcedure

; ---------------------------------------------------------------------------------------------
;  the Scintilla: lines that left the screen are added above it, the screen is drawn again
; ---------------------------------------------------------------------------------------------

; the screen's last row with something on it (at least the cursor's row)
Procedure.i iZC_Console_LastRow()
	Protected iRow.i, iCol.i, iCell.i

	For iRow = giZCConRows - 1 To giZCConRow + 1 Step -1
		iCell = iRow * giZCConCols

		For iCol = 0 To giZCConCols - 1

			If guZCConCell(iCell + iCol) <> ' ' Or gaZCConStyle(iCell + iCol) <> 0
				ProcedureReturn iRow
			EndIf

		Next iCol

	Next iRow

	ProcedureReturn giZCConRow
EndProcedure

Procedure ZC_Console_Render()
	Protected iView.i = #GADGET_ZCConsoleView
	Protected iRow.i, iLast.i, iLine.i, iPos.i, iTrim.i
	Protected bAtBottom.b, bSelected.b, *pText

	If IsGadget(iView) = 0
		ProcedureReturn
	EndIf

	; was the view at the bottom (then it follows the output), and is something selected (then the caret stays)
	bAtBottom = Bool(ScintillaSendMessage(iView, #SCI_GETFIRSTVISIBLELINE, 0, 0) + ScintillaSendMessage(iView, #SCI_LINESONSCREEN, 0, 0) >= ScintillaSendMessage(iView, #SCI_GETLINECOUNT, 0, 0) - 1)
	bSelected = Bool(ScintillaSendMessage(iView, #SCI_GETSELECTIONSTART, 0, 0) <> ScintillaSendMessage(iView, #SCI_GETSELECTIONEND, 0, 0))

	; the screen's text: down to the last row with something on it (or the cursor's row)
	iLast = iZC_Console_LastRow()

	gsZCConBuild = ""
	ClearList(gZCConBuildRun())

	For iRow = 0 To iLast
		ZC_Console_RowOut(iRow, #False, Bool(iRow < iLast))
	Next iRow

	ScintillaSendMessage(iView, #SCI_SETREADONLY, #False, 0)

	; the old screen out
	ScintillaSendMessage(iView, #SCI_DELETERANGE, giZCConScreenPos, ScintillaSendMessage(iView, #SCI_GETLENGTH, 0, 0) - giZCConScreenPos)

	; the lines that left the screen, in their place above it
	If gsZCConPending <> ""
		*pText = UTF8(gsZCConPending)

		If *pText
			ScintillaSendMessage(iView, #SCI_APPENDTEXT, MemorySize(*pText) - 1, *pText)
			FreeMemory(*pText)	; cleanup
		EndIf

		ScintillaSendMessage(iView, #SCI_STARTSTYLING, giZCConScreenPos, $FF)

		ForEach gZCConPendRun()
			ScintillaSendMessage(iView, #SCI_SETSTYLING, gZCConPendRun()\iLen, gZCConPendRun()\iStyle)
		Next

		giZCConScreenPos = ScintillaSendMessage(iView, #SCI_GETLENGTH, 0, 0)
		gsZCConPending = ""
		ClearList(gZCConPendRun())

		; no more than #ZC_Con_ScrollMax lines above the screen: the oldest go
		iLine = ScintillaSendMessage(iView, #SCI_LINEFROMPOSITION, giZCConScreenPos, 0)

		If iLine > #ZC_Con_ScrollMax
			iTrim = ScintillaSendMessage(iView, #SCI_POSITIONFROMLINE, iLine - #ZC_Con_ScrollMax, 0)
			ScintillaSendMessage(iView, #SCI_DELETERANGE, 0, iTrim)
			giZCConScreenPos - iTrim
		EndIf

	EndIf

	; the screen
	If gsZCConBuild <> ""
		*pText = UTF8(gsZCConBuild)

		If *pText
			ScintillaSendMessage(iView, #SCI_APPENDTEXT, MemorySize(*pText) - 1, *pText)
			FreeMemory(*pText)	; cleanup
		EndIf

		ScintillaSendMessage(iView, #SCI_STARTSTYLING, giZCConScreenPos, $FF)

		ForEach gZCConBuildRun()
			ScintillaSendMessage(iView, #SCI_SETSTYLING, gZCConBuildRun()\iLen, gZCConBuildRun()\iStyle)
		Next

	EndIf

	ScintillaSendMessage(iView, #SCI_SETREADONLY, #True, 0)

	; the caret where the console's cursor is (not while text is selected: copying it would be spoiled)
	If bSelected = #False
		iLine	= ScintillaSendMessage(iView, #SCI_LINEFROMPOSITION, giZCConScreenPos, 0) + giZCConRow
		iPos	= ScintillaSendMessage(iView, #SCI_FINDCOLUMN, iLine, giZCConCol)
		ScintillaSendMessage(iView, #SCI_SETEMPTYSELECTION, iPos, 0)

		If bAtBottom
			ScintillaSendMessage(iView, #SCI_SCROLLCARET, 0, 0)
		EndIf

	EndIf

EndProcedure

; a line of our own (not from the shell) under what is there, e.g. "cmd ended"
Procedure ZC_Console_Note(sText.s)
	Protected iRow.i, iLast.i = iZC_Console_LastRow()

	For iRow = 0 To iLast	; what is on the screen goes above it first, so the note comes after it
		ZC_Console_RowOut(iRow, #True, #True)
	Next iRow

	gsZCConPending + sText + #LF$
	ZC_Console_AddRun(gZCConPendRun(), StringByteLength(sText, #PB_UTF8) + 1, 7)	; cyan
	ZC_Console_Reset()
	ZC_Console_Render()
EndProcedure

; ---------------------------------------------------------------------------------------------
;  the shell: start, send to it, read from it (thread), stop
; ---------------------------------------------------------------------------------------------

Procedure ZC_Console_Send(sText.s)
	Protected *pText, iLen.i

	CompilerIf #CompileWindows
		Protected lWritten.l
	CompilerEndIf

	If gbZCConRunning = #False Or sText = ""
		ProcedureReturn
	EndIf

	*pText = UTF8(sText)

	If *pText
		iLen = MemorySize(*pText) - 1	; without its 0

		CompilerIf #CompileWindows
			WriteFile_(giZCConInWrite, *pText, iLen, @lWritten, 0)
		CompilerElse
			ZC_write(glZCConFD, *pText, iLen)
		CompilerEndIf

		FreeMemory(*pText)	; cleanup
	EndIf

EndProcedure

; the thread reading the shell's output: it goes to *gZCConBuf, the main thread is told with an event
Procedure ZC_Console_Reader(iSession.i)
	Protected *pBuf, iRead.i, bPost.b, iNewSize.i, *pNew

	CompilerIf #CompileWindows
		Protected lRead.l
	CompilerEndIf

	*pBuf = AllocateMemory(8192)

	If *pBuf

		Repeat

			CompilerIf #CompileWindows
				lRead = 0

				If ReadFile_(giZCConOutRead, *pBuf, 8192, @lRead, 0) = 0 Or lRead = 0
					Break	; the console was closed
				EndIf

				iRead = lRead
			CompilerElse
				iRead = ZC_read(glZCConFD, *pBuf, 8192)

				If iRead <= 0
					Break	; the shell ended (or the pty was closed)
				EndIf

			CompilerEndIf

			LockMutex(giZCConMutex)

			If giZCConBufLen + iRead <= #ZC_Con_BufMax	; (past 16 MB waiting: dropped rather than run out of memory)

				If *gZCConBuf = 0 Or giZCConBufLen + iRead > MemorySize(*gZCConBuf)
					iNewSize = (giZCConBufLen + iRead) * 2

					If *gZCConBuf
						*pNew = ReAllocateMemory(*gZCConBuf, iNewSize, #PB_Memory_NoClear)
					Else
						*pNew = AllocateMemory(iNewSize, #PB_Memory_NoClear)
					EndIf

					If *pNew
						*gZCConBuf = *pNew
					EndIf

				EndIf

				If *gZCConBuf And giZCConBufLen + iRead <= MemorySize(*gZCConBuf)
					CopyMemory(*pBuf, *gZCConBuf + giZCConBufLen, iRead)
					giZCConBufLen + iRead
				EndIf

			EndIf

			bPost			= Bool(gbZCConPosted = #False)
			gbZCConPosted	= #True
			UnlockMutex(giZCConMutex)

			If bPost
				PostEvent(#ZC_Event_Console, #WINDOW_Main, 0, iSession, 0)	; output (EventType = its shell)
			EndIf

		ForEver

		FreeMemory(*pBuf)	; cleanup
	EndIf

	PostEvent(#ZC_Event_Console, #WINDOW_Main, 0, iSession, 1)	; the shell's output ended
EndProcedure

CompilerIf #CompileWindows

	Procedure ZC_Console_Watcher(iSession.i)	; waits for the shell to end (ConPTY's pipe stays open after it)
		WaitForSingleObject_(giZCConProcess, #INFINITE)
		PostEvent(#ZC_Event_Console, #WINDOW_Main, 0, iSession, 1)
	EndProcedure

CompilerEndIf

; the folder to start in / go to: the active source's, else the IDE's own current folder
Procedure.s sZC_Console_Folder()
	Protected sFolder.s

	If *ActiveSource And *ActiveSource <> *ProjectInfo And *ActiveSource\FileName$ <> ""
		sFolder = GetPathPart(*ActiveSource\FileName$)
	EndIf

	If sFolder = "" Or FileSize(sFolder) <> -2
		sFolder = GetCurrentDirectory()
	EndIf

	ProcedureReturn sFolder
EndProcedure

Procedure ZC_Console_Stop()

	CompilerIf #CompileWindows = #False
		Protected lStatus.l
	CompilerEndIf

	If gbZCConRunning = #False
		ProcedureReturn
	EndIf

	gbZCConRunning = #False

	CompilerIf #CompileWindows

		If giZCConPC
			gZCConClosePC(giZCConPC)	; the console closed: the reader's ReadFile ends, the shell is told to close
			giZCConPC = 0
		EndIf

		If giZCConProcess And WaitForSingleObject_(giZCConProcess, 500) <> 0	; 0 = WAIT_OBJECT_0: it ended
			TerminateProcess_(giZCConProcess, 1)
		EndIf

		If giZCConWatcher And WaitThread(giZCConWatcher, 2000) = 0
			KillThread(giZCConWatcher)
		EndIf

		If giZCConReader And WaitThread(giZCConReader, 2000) = 0
			KillThread(giZCConReader)
		EndIf

		If giZCConInWrite		: CloseHandle_(giZCConInWrite)		: giZCConInWrite	= 0	: EndIf	; cleanup
		If giZCConOutRead		: CloseHandle_(giZCConOutRead)		: giZCConOutRead	= 0	: EndIf
		If giZCConProcess		: CloseHandle_(giZCConProcess)		: giZCConProcess	= 0	: EndIf
		If giZCConProcThread	: CloseHandle_(giZCConProcThread)	: giZCConProcThread	= 0	: EndIf

		If *gZCConAttr
			gZCConDeleteAttr(*gZCConAttr)
			FreeMemory(*gZCConAttr)	; cleanup
			*gZCConAttr = 0
		EndIf

	CompilerElse

		If glZCConPid > 0
			ZC_kill(glZCConPid, 9)
		EndIf

		If glZCConFD >= 0
			ZC_close(glZCConFD)	; the reader's read() ends
			glZCConFD = -1
		EndIf

		If glZCConPid > 0
			ZC_waitpid(glZCConPid, @lStatus, 0)	; no zombie left
			glZCConPid = 0
		EndIf

		If giZCConReader And WaitThread(giZCConReader, 2000) = 0
			KillThread(giZCConReader)
		EndIf

	CompilerEndIf

	giZCConReader	= 0
	giZCConWatcher	= 0

	LockMutex(giZCConMutex)
	giZCConBufLen = 0
	gbZCConPosted = #False
	UnlockMutex(giZCConMutex)
EndProcedure

Procedure.b bZC_Console_Start()
	Protected sFolder.s = sZC_Console_Folder()

	If gbZCConRunning
		ProcedureReturn #True
	EndIf

	giZCConSession + 1

	; a fresh view
	ZC_Console_Reset()
	gsZCConPending = ""
	ClearList(gZCConPendRun())
	ScintillaSendMessage(#GADGET_ZCConsoleView, #SCI_SETREADONLY,	#False,	0)
	ScintillaSendMessage(#GADGET_ZCConsoleView, #SCI_CLEARALL,		0,		0)
	ScintillaSendMessage(#GADGET_ZCConsoleView, #SCI_SETREADONLY,	#True,	0)
	giZCConScreenPos = 0

	CompilerIf #CompileWindows
		Protected hInRead.i, hOutWrite.i, iSize.i, sCmd.s, stStart.ZC_STARTUPINFOEX, stProcess.PROCESS_INFORMATION

		If giZCConKernel = 0	; the ConPTY functions, once
			giZCConKernel = OpenLibrary(#PB_Any, "kernel32.dll")

			If giZCConKernel
				gZCConCreatePC		= GetFunction(giZCConKernel, "CreatePseudoConsole")
				gZCConResizePC		= GetFunction(giZCConKernel, "ResizePseudoConsole")
				gZCConClosePC		= GetFunction(giZCConKernel, "ClosePseudoConsole")
				gZCConInitAttr		= GetFunction(giZCConKernel, "InitializeProcThreadAttributeList")
				gZCConUpdateAttr	= GetFunction(giZCConKernel, "UpdateProcThreadAttribute")
				gZCConDeleteAttr	= GetFunction(giZCConKernel, "DeleteProcThreadAttributeList")
			EndIf

		EndIf

		If gZCConCreatePC = 0 Or gZCConResizePC = 0 Or gZCConClosePC = 0 Or gZCConInitAttr = 0 Or gZCConUpdateAttr = 0 Or gZCConDeleteAttr = 0
			ZC_Console_Note("The console needs Windows 10 (version 1809) or later.")
			ProcedureReturn #False
		EndIf

		; two pipes: our keys in, its output out
		If CreatePipe_(@hInRead, @giZCConInWrite, 0, 0) = 0
			ProcedureReturn #False
		EndIf

		If CreatePipe_(@giZCConOutRead, @hOutWrite, 0, 0) = 0
			CloseHandle_(hInRead) : CloseHandle_(giZCConInWrite) : giZCConInWrite = 0	; cleanup
			ProcedureReturn #False
		EndIf

		If gZCConCreatePC((giZCConCols & $FFFF) | (giZCConRows << 16), hInRead, hOutWrite, 0, @giZCConPC) <> #S_OK
			CloseHandle_(hInRead) : CloseHandle_(hOutWrite)	; cleanup
			CloseHandle_(giZCConInWrite) : CloseHandle_(giZCConOutRead)
			giZCConInWrite = 0 : giZCConOutRead = 0 : giZCConPC = 0
			ZC_Console_Note("The console could not be made (CreatePseudoConsole failed).")
			ProcedureReturn #False
		EndIf

		CloseHandle_(hInRead)	; the console has its own copies now
		CloseHandle_(hOutWrite)

		; the shell gets the console through its start-up attributes
		gZCConInitAttr(0, 1, 0, @iSize)
		*gZCConAttr = AllocateMemory(iSize)

		If *gZCConAttr = 0 Or gZCConInitAttr(*gZCConAttr, 1, 0, @iSize) = 0 Or gZCConUpdateAttr(*gZCConAttr, 0, #ZC_PROC_THREAD_ATTRIBUTE_PSEUDOCONSOLE, giZCConPC, SizeOf(Integer), 0, 0) = 0
			gbZCConRunning = #True	; so ZC_Console_Stop() tidies up
			ZC_Console_Stop()
			ProcedureReturn #False
		EndIf

		stStart\StartupInfo\cb	= SizeOf(ZC_STARTUPINFOEX)
		stStart\iAttributeList	= *gZCConAttr

		If giZCConsoleShell = 1
			sCmd				= "powershell.exe -NoLogo"
			gsZCConShellName	= "PowerShell"
		Else
			sCmd				= "cmd.exe"
			gsZCConShellName	= "cmd"
		EndIf

		If CreateProcess_(0, @sCmd, 0, 0, #False, #ZC_EXTENDED_STARTUPINFO_PRESENT, 0, @sFolder, @stStart, @stProcess) = 0
			gbZCConRunning = #True	; so ZC_Console_Stop() tidies up
			ZC_Console_Stop()
			ZC_Console_Note("The console could not start " + sCmd + ".")
			ProcedureReturn #False
		EndIf

		giZCConProcess		= stProcess\hProcess
		giZCConProcThread	= stProcess\hThread
		gbZCConRunning		= #True
		giZCConReader		= CreateThread(@ZC_Console_Reader(),	giZCConSession)
		giZCConWatcher		= CreateThread(@ZC_Console_Watcher(),	giZCConSession)

	CompilerElse
		Protected sShell.s, *pShell, *pFolder, *pTerm, *pTermValue, WinSize.ZC_WinSize, lFD.l, lPid.l
		Protected Dim aArgv.i(1)

		sShell = GetEnvironmentVariable("SHELL")

		If sShell = ""
			sShell = "/bin/bash"
		EndIf

		gsZCConShellName = GetFilePart(sShell)

		; everything the new process needs is made before it is split off (it only calls C functions after)
		*pShell		= UTF8(sShell)
		*pFolder	= UTF8(sFolder)
		*pTerm		= UTF8("TERM")
		*pTermValue	= UTF8("xterm-256color")
		aArgv(0)	= *pShell
		aArgv(1)	= 0

		WinSize\uRow = giZCConRows
		WinSize\uCol = giZCConCols

		lPid = ZC_forkpty(@lFD, 0, 0, @WinSize)

		If lPid = 0	; the new process: become the shell
			ZC_chdir(*pFolder)
			ZC_setenv(*pTerm, *pTermValue, 1)
			ZC_execvp(*pShell, @aArgv())
			ZC_exit(127)	; (only if the shell could not be started)
		EndIf

		FreeMemory(*pShell)	; cleanup
		FreeMemory(*pFolder)
		FreeMemory(*pTerm)
		FreeMemory(*pTermValue)
		FreeArray(aArgv())

		If lPid < 0
			ZC_Console_Note("The console could not start " + sShell + " (forkpty failed).")
			ProcedureReturn #False
		EndIf

		glZCConFD		= lFD
		glZCConPid		= lPid
		gbZCConRunning	= #True
		giZCConReader	= CreateThread(@ZC_Console_Reader(), giZCConSession)
	CompilerEndIf

	SetGadgetText(#GADGET_ZCConsoleTitle, sZC_Tr("Console") + " v" + #ZC_Ver_Console$ + "  -  " + gsZCConShellName)	; [ZC-Lang5] in the IDE's language
	ProcedureReturn #True
EndProcedure

; ---------------------------------------------------------------------------------------------
;  size: the console gets as many columns and rows as fit the view
; ---------------------------------------------------------------------------------------------

Procedure ZC_Console_SetSize(iCols.i, iRows.i)
	Protected Dim uOld.u(0)
	Protected Dim aOld.a(0)
	Protected iRow.i, iCol.i, iOldCols.i, iOldRows.i, iShift.i

	If iCols = giZCConCols And iRows = giZCConRows
		FreeArray(uOld()) : FreeArray(aOld())	; cleanup
		ProcedureReturn
	EndIf

	CopyArray(guZCConCell(),	uOld())
	CopyArray(gaZCConStyle(),	aOld())
	iOldCols = giZCConCols
	iOldRows = giZCConRows

	; fewer rows: the top rows go above the screen, so the cursor's row stays on it
	If giZCConRow > iRows - 1
		iShift = giZCConRow - (iRows - 1)

		For iRow = 0 To iShift - 1
			ZC_Console_RowOut(iRow, #True, #True)
		Next iRow

	EndIf

	giZCConCols = iCols
	giZCConRows = iRows
	Dim guZCConCell.u(iCols * iRows)
	Dim gaZCConStyle.a(iCols * iRows)
	ZC_Console_ClearCells(0, iCols * iRows)

	For iRow = 0 To iRows - 1

		If iRow + iShift < iOldRows

			For iCol = 0 To iCols - 1

				If iCol < iOldCols
					guZCConCell(iRow * iCols + iCol)	= uOld((iRow + iShift) * iOldCols + iCol)
					gaZCConStyle(iRow * iCols + iCol)	= aOld((iRow + iShift) * iOldCols + iCol)
				EndIf

			Next iCol

		EndIf

	Next iRow

	giZCConRow - iShift

	If giZCConCol > iCols - 1
		giZCConCol = iCols - 1
	EndIf

	gbZCConWrapNext = #False
	FreeArray(uOld()) : FreeArray(aOld())	; cleanup

	If gbZCConRunning

		CompilerIf #CompileWindows
			gZCConResizePC(giZCConPC, (iCols & $FFFF) | (iRows << 16))
		CompilerElse
			Protected WinSize.ZC_WinSize
			WinSize\uRow = iRows
			WinSize\uCol = iCols
			ZC_ioctl(glZCConFD, #ZC_TIOCSWINSZ, @WinSize)
		CompilerEndIf

	EndIf

EndProcedure

; the panel's gadgets laid out, and the console's size worked out from the view (ZC_LogTabs_Layout() [ZC-LogTabs])
Procedure ZC_Console_Layout()
	Protected iWidth.i, iHeight.i, iRowH.i, iX.i, iButtonW.i, iCharW.i, iLineH.i, iCols.i, iRows.i, iScroll.i
	Protected lW.l, lH.l, *pTen

	If IsGadget(#GADGET_ZCConsole) = 0
		ProcedureReturn
	EndIf

	; [ZC-LogTabs] no split now: ZC_LogTabs_Layout() sizes the panel to the tab, this lays out what is in it

	iWidth	= GadgetWidth(#GADGET_ZCConsole)
	iHeight	= GadgetHeight(#GADGET_ZCConsole)

	GetRequiredSize(#GADGET_ZCConsoleRestart, @lW, @lH)
	iRowH		= lH
	iButtonW	= lW

	GetRequiredSize(#GADGET_ZCConsoleClear, @lW, @lH)

	If lW > iButtonW
		iButtonW = lW
	EndIf

	GetRequiredSize(#GADGET_ZCConsoleCd, @lW, @lH)

	If lW > iButtonW
		iButtonW = lW
	EndIf

	; title | shell | cd here | Clear | Restart
	iX = iWidth - iButtonW
	ResizeGadget(#GADGET_ZCConsoleRestart,	iX,	0,	iButtonW,	iRowH)
	iX - iButtonW - 2
	ResizeGadget(#GADGET_ZCConsoleClear,	iX,	0,	iButtonW,	iRowH)
	iX - iButtonW - 2
	ResizeGadget(#GADGET_ZCConsoleCd,		iX,	0,	iButtonW,	iRowH)

	CompilerIf #CompileWindows
		iX - DesktopScaledX(100) - 2
		ResizeGadget(#GADGET_ZCConsoleShell,	iX,	0,	DesktopScaledX(100),	iRowH)
	CompilerEndIf

	iX - DesktopScaledX(8)	; the title's width: what is left

	If iX < 0
		iX = 0
	EndIf

	ResizeGadget(#GADGET_ZCConsoleTitle,	DesktopScaledX(4),	(iRowH - GetRequiredHeight(#GADGET_ZCConsoleTitle)) / 2,	iX,	GetRequiredHeight(#GADGET_ZCConsoleTitle))
	ResizeGadget(#GADGET_ZCConsoleView,		0,					iRowH + 2,	iWidth,	iHeight - iRowH - 2)

	; how many characters fit (the editor font is fixed width)
	*pTen = UTF8("MMMMMMMMMM")	; 10 of them, for the rounding (Scintilla wants UTF-8)

	If *pTen
		iCharW = ScintillaSendMessage(#GADGET_ZCConsoleView, #SCI_TEXTWIDTH, #STYLE_DEFAULT, *pTen)
		FreeMemory(*pTen)	; cleanup
	EndIf

	iLineH	= ScintillaSendMessage(#GADGET_ZCConsoleView, #SCI_TEXTHEIGHT, 0, 0)

	CompilerIf #CompileWindows
		iScroll = GetSystemMetrics_(#SM_CXVSCROLL)
	CompilerElse
		iScroll = 16
	CompilerEndIf

	If iCharW > 0 And iLineH > 0
		iCols = (GadgetWidth(#GADGET_ZCConsoleView) - iScroll - 6) * 10 / iCharW
		iRows = (GadgetHeight(#GADGET_ZCConsoleView) - 4) / iLineH

		If iCols < 20 : iCols = 20 : EndIf
		If iRows < 3  : iRows = 3  : EndIf

		If iCols <> giZCConCols Or iRows <> giZCConRows
			ZC_Console_SetSize(iCols, iRows)

			If gbZCConRunning
				ZC_Console_Render()
			EndIf

		EndIf

	EndIf

EndProcedure

; ---------------------------------------------------------------------------------------------
;  events: output, the shell ended, start; the buttons; keys
; ---------------------------------------------------------------------------------------------

Procedure ZC_Console_Event()	; BindEvent(#ZC_Event_Console): EventType = the shell (session), EventData = 0 output / 1 ended / 2 start
	Protected *pTake, iTake.i

	Select EventData()
		Case 0	; output waiting

			If EventType() <> giZCConSession
				ProcedureReturn
			EndIf

			LockMutex(giZCConMutex)
			iTake = giZCConBufLen

			If iTake > 0 And *gZCConBuf
				*pTake = AllocateMemory(iTake, #PB_Memory_NoClear)

				If *pTake
					CopyMemory(*gZCConBuf, *pTake, iTake)
				EndIf

			EndIf

			giZCConBufLen = 0
			gbZCConPosted = #False
			UnlockMutex(giZCConMutex)

			If *pTake
				ZC_Console_Feed(*pTake, iTake)
				FreeMemory(*pTake)	; cleanup
				ZC_Console_Render()
			EndIf

		Case 1	; the shell ended

			If EventType() = giZCConSession And gbZCConRunning
				ZC_Console_Stop()
				ZC_Console_Note("[" + gsZCConShellName + " ended - click here or press a key to start it again]")
			EndIf

		Case 2	; start (clicked, or a key pressed, while no shell runs)
			bZC_Console_Start()
	EndSelect

EndProcedure

Procedure ZC_Console_Paste()
	Protected sText.s = GetClipboardText()

	If sText <> ""
		sText = ReplaceString(sText, #CRLF$, #CR$)
		sText = ReplaceString(sText, #LF$, #CR$)
		ZC_Console_Send(sText)
	EndIf

EndProcedure

Procedure ZC_Console_Copy()	; Ctrl+C: the selection copied, or (nothing selected) the running program stopped

	If ScintillaSendMessage(#GADGET_ZCConsoleView, #SCI_GETSELECTIONSTART, 0, 0) <> ScintillaSendMessage(#GADGET_ZCConsoleView, #SCI_GETSELECTIONEND, 0, 0)
		ScintillaSendMessage(#GADGET_ZCConsoleView, #SCI_COPY, 0, 0)
	Else
		ZC_Console_Send(Chr(3))
	EndIf

EndProcedure

; MainMenuEvent(): the IDE's Cut / Copy / Paste / Select All shortcuts, while the console has the keyboard,
; are for the console (#True: done here), not the editor
; [ZC-ConKeys] version 2: also Return / Tab / Shift+Tab (the IDE has them as shortcuts, so they never reached the
; console) and Ctrl + a letter (as its control character: Ctrl+L, Ctrl+R ...) - except Ctrl+S, which still saves.
; Only when the key is held down (Windows), so the same item picked from the menu with the mouse still works.
Procedure.b bZC_Console_MenuKey(iMenuItem.i)
	Protected iShortcut.i, iKey.i	; [ZC-ConKeys]

	If IsGadget(#GADGET_ZCConsoleView) = 0
		ProcedureReturn #False
	EndIf

	CompilerIf #CompileWindows

		If GetFocus_() <> GadgetID(#GADGET_ZCConsoleView)
			ProcedureReturn #False
		EndIf

	CompilerElse

		If GetActiveGadget() <> #GADGET_ZCConsoleView
			ProcedureReturn #False
		EndIf

	CompilerEndIf

	If gbZCConRunning = #False And (iMenuItem = #MENU_Scintilla_Enter Or iMenuItem = #MENU_Scintilla_Tab)	; [ZC-ConKeys] a key: start it
		bZC_Console_Start()
		ProcedureReturn #True
	EndIf

	Select iMenuItem
		Case #MENU_Copy, #MENU_Cut		: ZC_Console_Copy()
		Case #MENU_Paste				: ZC_Console_Paste()
		Case #MENU_SelectAll			: ScintillaSendMessage(#GADGET_ZCConsoleView, #SCI_SELECTALL, 0, 0)
		Case #MENU_Scintilla_Enter		: ZC_Console_Send(#CR$)					; [ZC-ConKeys]
		Case #MENU_Scintilla_Tab		: ZC_Console_Send(#TAB$)				; [ZC-ConKeys]
		Case #MENU_Scintilla_ShiftTab	: ZC_Console_Send(Chr(27) + "[Z")		; [ZC-ConKeys] back-tab

		Default	; [ZC-ConKeys] another IDE shortcut: Ctrl + a letter goes to the shell

			If iMenuItem < 0 Or iMenuItem > ArraySize(KeyboardShortcuts())
				ProcedureReturn #False
			EndIf

			iShortcut	= KeyboardShortcuts(iMenuItem)
			iKey		= iShortcut & $FFFF

			If (iShortcut & ~$FFFF) <> #PB_Shortcut_Control Or iKey < 'A' Or iKey > 'Z' Or iKey = 'S'
				ProcedureReturn #False	; F-keys, Alt, Shift, Ctrl+S ...: the IDE's
			EndIf

			CompilerIf #CompileWindows

				If (GetKeyState_(iKey) & $8000) = 0
					ProcedureReturn #False	; picked from the menu with the mouse: the IDE's
				EndIf

			CompilerEndIf

			ZC_Console_Send(Chr(iKey - 64))	; Ctrl+A = 1 ... Ctrl+Z = 26
	EndSelect

	ProcedureReturn #True
EndProcedure

Procedure.s sZC_Console_Modifier(iFinal.i, bCtrl.b, bShift.b)	; an arrow / Home / End key, with Ctrl / Shift as consoles send them

	If bCtrl Or bShift
		ProcedureReturn Chr(27) + "[1;" + Str(1 + Bool(bShift) + Bool(bCtrl) * 4) + Chr(iFinal)
	EndIf

	ProcedureReturn Chr(27) + "[" + Chr(iFinal)
EndProcedure

CompilerIf #CompileWindows

	Global giZCConHighSurrogate.i	; the first half of a character outside the BMP (an emoji ...)

	; the view's window procedure: keys go to the shell (it is read-only, nothing is typed into it)
	Procedure.i iZC_Console_ViewProc(hWnd.i, iMsg.i, iWParam.i, iLParam.i)
		Protected bCtrl.b, bShift.b, sKey.s

		Select iMsg
			Case #WM_LBUTTONDOWN

				If gbZCConRunning = #False
					PostEvent(#ZC_Event_Console, #WINDOW_Main, 0, 0, 2)	; start (not here, inside a window message)
				EndIf

			Case #WM_KEYDOWN

				If gbZCConRunning = #False
					PostEvent(#ZC_Event_Console, #WINDOW_Main, 0, 0, 2)
					ProcedureReturn 0
				EndIf

				bCtrl	= Bool(GetKeyState_(#VK_CONTROL) & $8000)
				bShift	= Bool(GetKeyState_(#VK_SHIFT) & $8000)

				Select iWParam
					Case #VK_UP		: sKey = sZC_Console_Modifier('A', bCtrl, bShift)
					Case #VK_DOWN	: sKey = sZC_Console_Modifier('B', bCtrl, bShift)
					Case #VK_RIGHT	: sKey = sZC_Console_Modifier('C', bCtrl, bShift)
					Case #VK_LEFT	: sKey = sZC_Console_Modifier('D', bCtrl, bShift)
					Case #VK_HOME	: If bCtrl = #False : sKey = sZC_Console_Modifier('H', #False, bShift) : EndIf	; Ctrl+Home / End: the view scrolls
					Case #VK_END	: If bCtrl = #False : sKey = sZC_Console_Modifier('F', #False, bShift) : EndIf
					Case #VK_DELETE	: sKey = Chr(27) + "[3~"
					Case #VK_INSERT	: sKey = Chr(27) + "[2~"
				EndSelect

				If sKey <> ""
					ZC_Console_Send(sKey)
					ProcedureReturn 0
				EndIf

				; Page Up / Down and the rest: the view's own (scrolling); the characters come as WM_CHAR

			Case #WM_CHAR

				If gbZCConRunning = #False
					ProcedureReturn 0
				EndIf

				Select iWParam
					Case 13	: ZC_Console_Send(#CR$)
					Case 8	: ZC_Console_Send(Chr(127))	; backspace, as consoles send it
					Case 3	: ZC_Console_Copy()
					Case 22	: ZC_Console_Paste()

					Case $D800 To $DBFF
						giZCConHighSurrogate = iWParam

					Case $DC00 To $DFFF

						If giZCConHighSurrogate
							ZC_Console_Send(Chr(giZCConHighSurrogate) + Chr(iWParam))
							giZCConHighSurrogate = 0
						EndIf

					Default
						ZC_Console_Send(Chr(iWParam))
				EndSelect

				ProcedureReturn 0
		EndSelect

		ProcedureReturn CallWindowProc_(giZCConOldProc, hWnd, iMsg, iWParam, iLParam)
	EndProcedure

CompilerElse

	; GTK: the view's key presses go to the shell (#True: done, Scintilla doesn't see it)
	ProcedureC.i iZC_Console_GtkKey(*pWidget, *pEvent, *pData)
		Protected lState.l, lKeyval.l, lChar.l, sKey.s, bCtrl.b, bShift.b

		CompilerIf #PB_Compiler_Processor = #PB_Processor_x64	; GdkEventKey: state and keyval
			lState	= PeekL(*pEvent + 24)
			lKeyval	= PeekL(*pEvent + 28)
		CompilerElse
			lState	= PeekL(*pEvent + 16)
			lKeyval	= PeekL(*pEvent + 20)
		CompilerEndIf

		If gbZCConRunning = #False
			PostEvent(#ZC_Event_Console, #WINDOW_Main, 0, 0, 2)
			ProcedureReturn #True
		EndIf

		bShift	= Bool(lState & 1)
		bCtrl	= Bool(lState & 4)

		Select lKeyval
			Case $FF0D, $FF8D	: sKey = #CR$						; Return, keypad Enter
			Case $FF08			: sKey = Chr(127)					; BackSpace
			Case $FF09			: sKey = #TAB$
			Case $FF1B			: sKey = Chr(27)					; Escape
			Case $FF52			: sKey = sZC_Console_Modifier('A', bCtrl, bShift)
			Case $FF54			: sKey = sZC_Console_Modifier('B', bCtrl, bShift)
			Case $FF53			: sKey = sZC_Console_Modifier('C', bCtrl, bShift)
			Case $FF51			: sKey = sZC_Console_Modifier('D', bCtrl, bShift)
			Case $FF50			: sKey = sZC_Console_Modifier('H', #False, bShift)
			Case $FF57			: sKey = sZC_Console_Modifier('F', #False, bShift)
			Case $FFFF			: sKey = Chr(27) + "[3~"			; Delete
			Case $FF55, $FF56	: ProcedureReturn #False			; Page Up / Down: the view scrolls

			Default
				lChar = ZC_gdk_keyval_to_unicode(lKeyval)

				If lChar = 0
					ProcedureReturn #False							; Shift, Ctrl ... on their own
				EndIf

				If bCtrl And bShift And (lChar = 'C' Or lChar = 'c')	; Ctrl+Shift+C / V: copy / paste, as Linux terminals do
					ScintillaSendMessage(#GADGET_ZCConsoleView, #SCI_COPY, 0, 0)
					ProcedureReturn #True
				ElseIf bCtrl And bShift And (lChar = 'V' Or lChar = 'v')
					ZC_Console_Paste()
					ProcedureReturn #True
				ElseIf bCtrl And ((lChar >= 'a' And lChar <= 'z') Or (lChar >= 'A' And lChar <= 'Z'))
					sKey = Chr(lChar & $1F)							; Ctrl+letter: its control character (Ctrl+C = 3 ...)
				Else
					sKey = Chr(lChar)
				EndIf

		EndSelect

		ZC_Console_Send(sKey)
		ProcedureReturn #True
	EndProcedure

	ProcedureC.i iZC_Console_GtkClick(*pWidget, *pEvent, *pData)

		If gbZCConRunning = #False
			PostEvent(#ZC_Event_Console, #WINDOW_Main, 0, 0, 2)
		EndIf

		ProcedureReturn #False	; the click is the view's too (focus, selecting)
	EndProcedure

CompilerEndIf

Procedure ZC_Console_ButtonEvent()	; the buttons and the shell box
	Protected sFolder.s

	Select EventGadget()
		Case #GADGET_ZCConsoleRestart
			ZC_Console_Stop()
			bZC_Console_Start()
			SetActiveGadget(#GADGET_ZCConsoleView)

		Case #GADGET_ZCConsoleClear

			If gbZCConRunning	; the shell clears its screen and what is above it (its cls sends ESC [ 3 J)

				CompilerIf #CompileWindows

					If giZCConsoleShell = 1
						ZC_Console_Send("Clear-Host" + #CR$)
					Else
						ZC_Console_Send("cls" + #CR$)
					EndIf

				CompilerElse
					ZC_Console_Send("clear" + #CR$)
				CompilerEndIf

			EndIf

			SetActiveGadget(#GADGET_ZCConsoleView)

		Case #GADGET_ZCConsoleCd

			If gbZCConRunning = #False
				bZC_Console_Start()	; it starts in the source's folder anyway
			Else
				sFolder = RTrim(sZC_Console_Folder(), #Separator)

				If Right(sFolder, 1) = ":"
					sFolder + #Separator	; a drive keeps its \
				EndIf

				CompilerIf #CompileWindows

					If giZCConsoleShell = 1
						ZC_Console_Send("Set-Location -LiteralPath '" + ReplaceString(sFolder, "'", "''") + "'" + #CR$)
					Else
						ZC_Console_Send("cd /d " + #DQUOTE$ + sFolder + #DQUOTE$ + #CR$)
					EndIf

				CompilerElse
					ZC_Console_Send("cd '" + ReplaceString(sFolder, "'", "'\''") + "'" + #CR$)
				CompilerEndIf

			EndIf

			SetActiveGadget(#GADGET_ZCConsoleView)

		Case #GADGET_ZCConsoleShell

			If EventType() = #PB_EventType_Change And GetGadgetState(#GADGET_ZCConsoleShell) <> giZCConsoleShell
				giZCConsoleShell = GetGadgetState(#GADGET_ZCConsoleShell)	; saved with the Preferences

				If gbZCConRunning	; the other shell straight away
					ZC_Console_Stop()
					bZC_Console_Start()
				EndIf

				SetActiveGadget(#GADGET_ZCConsoleView)
			EndIf

		; [ZC-LogTabs] the split (Case #GADGET_ZCConsolePair) went: the console has its own tab
	EndSelect

EndProcedure

; ---------------------------------------------------------------------------------------------
;  made once (CreateGUI), freed at shutdown
; ---------------------------------------------------------------------------------------------

; in its tab (CreateGUI) [ZC-LogTabs] (was: after the Linter notes / log, with the split that held both)
Procedure ZC_Console_Create()
	Protected iMargin.i, *pSignal

	giZCConMutex = CreateMutex()

	ContainerGadget(#GADGET_ZCConsole, 0, 0, 0, 0)
		TextGadget(#GADGET_ZCConsoleTitle, 0, 0, 0, 0, sZC_Tr("Console") + " v" + #ZC_Ver_Console$)	; [ZC-Lang5] in the IDE's language
		ComboBoxGadget(#GADGET_ZCConsoleShell, 0, 0, 0, 0)
		AddGadgetItem(#GADGET_ZCConsoleShell, -1, "cmd")
		AddGadgetItem(#GADGET_ZCConsoleShell, -1, "PowerShell")
		SetGadgetState(#GADGET_ZCConsoleShell, giZCConsoleShell)
		ButtonGadget(#GADGET_ZCConsoleCd,		0, 0, 0, 0, sZC_Tr("cd here"))	; [ZC-Lang5] in the IDE's language
		ButtonGadget(#GADGET_ZCConsoleClear,	0, 0, 0, 0, sZC_Tr("Clear"))	; [ZC-Lang5] in the IDE's language
		ButtonGadget(#GADGET_ZCConsoleRestart,	0, 0, 0, 0, sZC_Tr("Restart"))	; [ZC-Lang5] in the IDE's language
		ZC_FlatCtl_Add(#GADGET_ZCConsoleCd,		#ZC_FlatCtl_Push)	; [ZC-ModernAll]
		ZC_FlatCtl_Add(#GADGET_ZCConsoleClear,	#ZC_FlatCtl_Push)
		ZC_FlatCtl_Add(#GADGET_ZCConsoleRestart,	#ZC_FlatCtl_Push)
		ZC_FlatCtl_Add(#GADGET_ZCConsoleShell,	#ZC_FlatCtl_Combo)
		ScintillaGadget(#GADGET_ZCConsoleView,	0, 0, 1, 1, 0)
	CloseGadgetList()

	CompilerIf #CompileWindows = #False
		HideGadget(#GADGET_ZCConsoleShell, #True)	; Linux: your own shell ($SHELL)
	CompilerEndIf

	GadgetToolTip(#GADGET_ZCConsoleTitle,	sZC_Tr("Console") + " v" + #ZC_Ver_Console$ + " - " + sZC_Tr("click in it (or press a key) to start the shell; Ctrl+C copies the selection, or stops the running program"))	; [ZC-Lang5] in the IDE's language
	GadgetToolTip(#GADGET_ZCConsoleShell,	sZC_Tr("The shell to use (kept in the Preferences)"))	; [ZC-Lang5] in the IDE's language
	GadgetToolTip(#GADGET_ZCConsoleCd,		sZC_Tr("Go to the active source's folder"))	; [ZC-Lang5] in the IDE's language
	GadgetToolTip(#GADGET_ZCConsoleClear,	sZC_Tr("Clear the console"))	; [ZC-Lang5] in the IDE's language
	GadgetToolTip(#GADGET_ZCConsoleRestart,	sZC_Tr("Start the shell again"))	; [ZC-Lang5] in the IDE's language

	; the view: read-only, no margins, no wrapping, a block caret like a console
	ScintillaSendMessage(#GADGET_ZCConsoleView, #SCI_SETLEXER,			0,		0)	; the styles are set here, nothing restyles them
	ScintillaSendMessage(#GADGET_ZCConsoleView, #SCI_SETCODEPAGE,		65001,	0)	; UTF-8

	For iMargin = 0 To 4
		ScintillaSendMessage(#GADGET_ZCConsoleView, #SCI_SETMARGINWIDTHN, iMargin, 0)
	Next iMargin

	ScintillaSendMessage(#GADGET_ZCConsoleView, #SCI_SETWRAPMODE,		0,		0)
	ScintillaSendMessage(#GADGET_ZCConsoleView, #SCI_SETHSCROLLBAR,		#False,	0)
	ScintillaSendMessage(#GADGET_ZCConsoleView, #SCI_SETUNDOCOLLECTION,	#False,	0)
	ScintillaSendMessage(#GADGET_ZCConsoleView, #SCI_SETCARETSTYLE,		2,		0)	; CARETSTYLE_BLOCK
	ScintillaSendMessage(#GADGET_ZCConsoleView, #SCI_SETREADONLY,		#True,	0)
	ZC_Console_Colours()

	; [ZC-LogTabs] no split here now: the console is in its own tab (CreateGUI)

	; the keys
	CompilerIf #CompileWindows
		giZCConOldProc = SetWindowLongPtr_(GadgetID(#GADGET_ZCConsoleView), #GWLP_WNDPROC, @iZC_Console_ViewProc())
	CompilerElse
		*pSignal = UTF8("key-press-event")

		If *pSignal
			ZC_g_signal_connect_data(GadgetID(#GADGET_ZCConsoleView), *pSignal, @iZC_Console_GtkKey(), 0, 0, 0)
			FreeMemory(*pSignal)	; cleanup (GLib keeps its own copy of the name)
		EndIf

		*pSignal = UTF8("button-press-event")

		If *pSignal
			ZC_g_signal_connect_data(GadgetID(#GADGET_ZCConsoleView), *pSignal, @iZC_Console_GtkClick(), 0, 0, 0)
			FreeMemory(*pSignal)	; cleanup
		EndIf

	CompilerEndIf

	BindEvent(#ZC_Event_Console, @ZC_Console_Event(), #WINDOW_Main)
	BindGadgetEvent(#GADGET_ZCConsoleRestart,	@ZC_Console_ButtonEvent())
	BindGadgetEvent(#GADGET_ZCConsoleClear,		@ZC_Console_ButtonEvent())
	BindGadgetEvent(#GADGET_ZCConsoleCd,		@ZC_Console_ButtonEvent())
	BindGadgetEvent(#GADGET_ZCConsoleShell,		@ZC_Console_ButtonEvent())

	; until it is started
	gsZCConPending = "Console v" + #ZC_Ver_Console$ + "  -  click here or press a key to start the shell" + #LF$
	ZC_Console_AddRun(gZCConPendRun(), StringByteLength(gsZCConPending, #PB_UTF8), 7)
	ZC_Console_Render()
EndProcedure

Procedure ZC_Console_Free()	; at shutdown
	ZC_Console_Stop()

	CompilerIf #CompileWindows

		If giZCConOldProc And IsGadget(#GADGET_ZCConsoleView)
			SetWindowLongPtr_(GadgetID(#GADGET_ZCConsoleView), #GWLP_WNDPROC, giZCConOldProc)	; back as it was
			giZCConOldProc = 0
		EndIf

		If giZCConKernel
			CloseLibrary(giZCConKernel)	; cleanup
			giZCConKernel = 0
		EndIf

	CompilerEndIf

	If *gZCConBuf
		FreeMemory(*gZCConBuf)	; cleanup
		*gZCConBuf = 0
	EndIf

	If giZCConMutex
		FreeMutex(giZCConMutex)	; cleanup
		giZCConMutex = 0
	EndIf

	FreeList(gZCConPendRun())	; cleanup
	FreeList(gZCConBuildRun())
	FreeArray(guZCConCell())
	FreeArray(gaZCConStyle())
EndProcedure
