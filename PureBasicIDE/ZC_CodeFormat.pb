; --------------------------------------------------------------------------------------------
;  [ZC-Licence] Copyright (c) 2026 Zeb (github.com/sZebuddi). Written by Zeb & Claude.
;  Part of an unofficial modified PureBasic IDE. Licensed under the GNU GPL v3 -
;  see LICENSE in the project root. Not made or supported by Fantaisie Software.
;  [ZC-Credit] Extra term (GPL v3 s.7b): keep the Zeb & Claude credit - see ZC-NOTICE.txt.
; --------------------------------------------------------------------------------------------
;  [ZC-Format] New file - added by Zeb & Claude, 2026-11-25
;  Last updated : 10/12/2026 UK   (version 3 - [ZC-ModernOpts] the options window is a page in the modern look: ZC_OptPage.pb);  25/11/2026 09:14 UK   ([ZC-DlgLang] version 2 the window's texts in the IDE's language);  25/11/2026 00:24 UK   (version 1)
;
;  Edit > Format Code... (Ctrl+Alt+F, also on the editor's right-click menu and in the Command Palette): someone else's
;  code laid out your way WITHOUT changing a single name - so a file or project stays the author's own, only easier on
;  the eye (Forge.pb: very compact, many statements to a line).
;
;  It is the Code Styler (ZC_CodeStyle.pb) run with a profile of its own:
;    - every renaming switch off, and gbZCCSFormatMode on (nothing renamed, no .types added or taken off, no pointer
;      lines changed - only the layout)
;    - its own options, kept in ZC_CodeFormat.prefs (the Code Styler's own are left as they are):
;        Indentation   as the IDE does it / tabs / spaces (n per level), after the IDE's Auto Indent
;        Statements    one per line (split at the colons), a Case with one simple statement kept, short If blocks kept
;        Spacing       around operators, after commas, inside brackets, at the line ends
;        Alignment     = columns, + columns, call arguments, end-of-line comments, one-line Cases' colons
;        Blank lines   round each kind of block, round comments, between groups, at most N in a row
;  The options window opens first; OK formats the file through the Code Styler's preview (Show differences, Apply - one
;  Undo step) and its "Whole project..." button does every file of the project.
;  Window: "csformat" in ZC_CodeStyle.xml.
; --------------------------------------------------------------------------------------------

#ZC_Ver_Format$ = "3"	; [ZC-ModernOpts] 3 the modern options window; [ZC-DlgLang] 2 the window texts in the IDE language; [ZC-Format] + 1 each change (in the window titles)

Global stZCFmt.ZC_CSOpts		; the Format Code profile
Global gbZCFmtLoaded.b			; read from ZC_CodeFormat.prefs yet?

; the profile's defaults: the Code Styler's layout defaults, the new options on, renaming all off
Procedure ZC_Fmt_Defaults(*O.ZC_CSOpts)
	ZC_CS_DefaultOpts(*O)
	*O\bSplitColons		= #True
	*O\bSplitKeepCase	= #True
	*O\bSplitKeepShort	= #False
	*O\bSpaceOps		= #True
	*O\bCommaSpace		= #True
	*O\bTidyParens		= #True
	*O\bTrimEnd			= #True
	*O\bAlignEq			= #True
	*O\bAlignPlus		= #True
	*O\bAlignArgs		= #True
	*O\bArgsNumRight	= #True
	*O\iArgsWidth		= 160
	*O\bAlignComments	= #True
	*O\bAlignCaseColon	= #True
	*O\bCaseOneTogether	= #True
	*O\iMaxBlank		= 2
	*O\iIndentMode		= 0
	*O\iIndentWidth		= 4
	*O\bNewFile			= #False
EndProcedure

; renaming off, whatever was saved (Format Code never renames)
Procedure ZC_Fmt_NoRenames(*O.ZC_CSOpts)
	*O\bVars		= #False
	*O\bUntyped		= #False
	*O\bDollar		= #False
	*O\bPointers	= #False
	*O\bStructs		= #False
	*O\bArrays		= #False
	*O\bLists		= #False
	*O\bMaps		= #False
	*O\bProcs		= #False
	*O\bTypeOnce	= #False
	*O\bPtrType		= #False
	*O\bFixWrong	= #False
	*O\bUnderscore	= #False
	*O\bGlobalPfx	= #False
	*O\bNote		= #False
EndProcedure

; ZC_CodeFormat.prefs: read (bSave = #False) or written
Procedure ZC_Fmt_Prefs(bSave.b)
	Protected sFile.s = sZC_SettingsPath() + "ZC_CodeFormat.prefs", iPair.i, sKey.s	; [ZC-Portable] beside the preferences (was PureBasicConfigPath())

	If bSave

		If CreatePreferences(sFile) = 0
			ProcedureReturn
		EndIf

		WritePreferenceLong("Version",			1)
		WritePreferenceLong("SplitColons",		stZCFmt\bSplitColons)
		WritePreferenceLong("SplitKeepCase",	stZCFmt\bSplitKeepCase)
		WritePreferenceLong("SplitKeepShort",	stZCFmt\bSplitKeepShort)
		WritePreferenceLong("SpaceOps",			stZCFmt\bSpaceOps)
		WritePreferenceLong("CommaSpace",		stZCFmt\bCommaSpace)
		WritePreferenceLong("TidyParens",		stZCFmt\bTidyParens)
		WritePreferenceLong("TrimEnd",			stZCFmt\bTrimEnd)
		WritePreferenceLong("AlignEq",			stZCFmt\bAlignEq)
		WritePreferenceLong("AlignPlus",		stZCFmt\bAlignPlus)
		WritePreferenceLong("AlignArgs",		stZCFmt\bAlignArgs)
		WritePreferenceLong("AlignArgsWidth",	stZCFmt\iArgsWidth)
		WritePreferenceLong("AlignArgsNum",		stZCFmt\bArgsNumRight)
		WritePreferenceLong("AlignComments",	stZCFmt\bAlignComments)
		WritePreferenceLong("AlignCaseColon",	stZCFmt\bAlignCaseColon)
		WritePreferenceLong("BlankComments",	stZCFmt\bBlankComments)
		WritePreferenceLong("BlankGroups",		stZCFmt\bBlankGroups)
		WritePreferenceLong("CaseOneTogether",	stZCFmt\bCaseOneTogether)
		WritePreferenceLong("MaxBlank",			stZCFmt\iMaxBlank)
		WritePreferenceLong("IndentMode",		stZCFmt\iIndentMode)
		WritePreferenceLong("IndentWidth",		stZCFmt\iIndentWidth)
		WritePreferenceLong("NewFile",			stZCFmt\bNewFile)

		For iPair = 0 To #ZC_CS_Pairs - 1
			sKey = sZC_CS_Pair(iPair, 0)
			WritePreferenceLong("Blank" + sKey + "On",		stZCFmt\bPairOn[iPair])
			WritePreferenceLong("Blank" + sKey + "Before",	stZCFmt\iPairBefore[iPair])
			WritePreferenceLong("Blank" + sKey + "After",	stZCFmt\iPairAfter[iPair])
		Next

		ClosePreferences()
		ProcedureReturn
	EndIf

	ZC_Fmt_Defaults(@stZCFmt)

	If OpenPreferences(sFile)
		stZCFmt\bSplitColons		= ReadPreferenceLong("SplitColons",		stZCFmt\bSplitColons)
		stZCFmt\bSplitKeepCase		= ReadPreferenceLong("SplitKeepCase",	stZCFmt\bSplitKeepCase)
		stZCFmt\bSplitKeepShort		= ReadPreferenceLong("SplitKeepShort",	stZCFmt\bSplitKeepShort)
		stZCFmt\bSpaceOps			= ReadPreferenceLong("SpaceOps",		stZCFmt\bSpaceOps)
		stZCFmt\bCommaSpace			= ReadPreferenceLong("CommaSpace",		stZCFmt\bCommaSpace)
		stZCFmt\bTidyParens			= ReadPreferenceLong("TidyParens",		stZCFmt\bTidyParens)
		stZCFmt\bTrimEnd			= ReadPreferenceLong("TrimEnd",			stZCFmt\bTrimEnd)
		stZCFmt\bAlignEq			= ReadPreferenceLong("AlignEq",			stZCFmt\bAlignEq)
		stZCFmt\bAlignPlus			= ReadPreferenceLong("AlignPlus",		stZCFmt\bAlignPlus)
		stZCFmt\bAlignArgs			= ReadPreferenceLong("AlignArgs",		stZCFmt\bAlignArgs)
		stZCFmt\iArgsWidth			= ReadPreferenceLong("AlignArgsWidth",	stZCFmt\iArgsWidth)
		stZCFmt\bArgsNumRight		= ReadPreferenceLong("AlignArgsNum",	stZCFmt\bArgsNumRight)
		stZCFmt\bAlignComments		= ReadPreferenceLong("AlignComments",	stZCFmt\bAlignComments)
		stZCFmt\bAlignCaseColon		= ReadPreferenceLong("AlignCaseColon",	stZCFmt\bAlignCaseColon)
		stZCFmt\bBlankComments		= ReadPreferenceLong("BlankComments",	stZCFmt\bBlankComments)
		stZCFmt\bBlankGroups		= ReadPreferenceLong("BlankGroups",		stZCFmt\bBlankGroups)
		stZCFmt\bCaseOneTogether	= ReadPreferenceLong("CaseOneTogether",	stZCFmt\bCaseOneTogether)
		stZCFmt\iMaxBlank			= ReadPreferenceLong("MaxBlank",		stZCFmt\iMaxBlank)
		stZCFmt\iIndentMode			= ReadPreferenceLong("IndentMode",		stZCFmt\iIndentMode)
		stZCFmt\iIndentWidth		= ReadPreferenceLong("IndentWidth",		stZCFmt\iIndentWidth)
		stZCFmt\bNewFile			= ReadPreferenceLong("NewFile",			stZCFmt\bNewFile)

		For iPair = 0 To #ZC_CS_Pairs - 1
			sKey = sZC_CS_Pair(iPair, 0)
			stZCFmt\bPairOn[iPair]		= ReadPreferenceLong("Blank" + sKey + "On",		stZCFmt\bPairOn[iPair])
			stZCFmt\iPairBefore[iPair]	= ReadPreferenceLong("Blank" + sKey + "Before",	stZCFmt\iPairBefore[iPair])
			stZCFmt\iPairAfter[iPair]	= ReadPreferenceLong("Blank" + sKey + "After",	stZCFmt\iPairAfter[iPair])
		Next

		ClosePreferences()
	EndIf

	ZC_Fmt_NoRenames(@stZCFmt)
	gbZCFmtLoaded = #True
EndProcedure

; a spin's number, kept between iMin and iMax
Procedure.i iZC_Fmt_Spin(iGadget.i, iMin.i, iMax.i)
	Protected iNum.i = Val(GetGadgetText(iGadget))

	If iNum < iMin : iNum = iMin : EndIf
	If iNum > iMax : iNum = iMax : EndIf

	ProcedureReturn iNum
EndProcedure

; the Format Code options window; #True = OK (the profile changed and was saved)
Procedure.b bZC_Fmt_Options(iParentWin.i)
	Protected iXml.i, iDlg.i, iWin.i, iEvent.i, bDone.b, bOk.b, iX.i, iY.i, stO.ZC_CSOpts, iPair.i, sP.s
	Protected iBtnOk.i, iBtnCancel.i, iBtnDefaults.i

	If gbZCFmtLoaded = #False
		ZC_Fmt_Prefs(#False)
	EndIf

	iXml = iZC_DlgLang_CatchXML(#PB_Any, ?ZCCSXmlStart, ?ZCCSXmlEnd - ?ZCCSXmlStart)	; [ZC-DlgLang] was CatchXML(): the texts in the IDE's language

	If iXml = 0 Or XMLStatus(iXml) <> #PB_XML_Success

		If iXml
			FreeXML(iXml)
		EndIf

		ProcedureReturn #False
	EndIf

	iDlg = CreateDialog(#PB_Any)

	If iDlg = 0 Or OpenXMLDialog(iDlg, iXml, "csformat", #PB_Ignore, #PB_Ignore, #PB_Ignore, #PB_Ignore, WindowID(iParentWin)) = 0

		If iDlg
			FreeDialog(iDlg)
		EndIf

		FreeXML(iXml)
		ProcedureReturn #False
	EndIf

	iWin			= DialogWindow(iDlg)
	iBtnOk			= DialogGadget(iDlg, "FBtnOk")
	iBtnCancel		= DialogGadget(iDlg, "FBtnCancel")
	iBtnDefaults	= DialogGadget(iDlg, "FBtnDefaults")
	SetWindowTitle(iWin, GetWindowTitle(iWin) + "  v" + #ZC_Ver_Format$ + "  (Code Styler v" + #ZC_Ver_CodeStyle$ + ")")
	iX = WindowX(iParentWin) + (WindowWidth(iParentWin)  - WindowWidth(iWin))  / 2
	iY = WindowY(iParentWin) + (WindowHeight(iParentWin) - WindowHeight(iWin)) / 2
	ResizeWindow(iWin, iX, iY, #PB_Ignore, #PB_Ignore)
	CopyStructure(@stZCFmt, @stO, ZC_CSOpts)
	AddKeyboardShortcut(iWin, #PB_Shortcut_Escape, 1)

	Repeat

		; the window filled from stO
		SetGadgetState(DialogGadget(iDlg, "OptIndIDE"),		Bool(stO\iIndentMode = 0))
		SetGadgetState(DialogGadget(iDlg, "OptIndTabs"),	Bool(stO\iIndentMode = 1))
		SetGadgetState(DialogGadget(iDlg, "OptIndSpaces"),	Bool(stO\iIndentMode = 2))
		SetGadgetText(DialogGadget(iDlg, "SpnIndWidth"),	Str(stO\iIndentWidth))
		SetGadgetState(DialogGadget(iDlg, "SpnIndWidth"),	stO\iIndentWidth)
		SetGadgetState(DialogGadget(iDlg, "FChkSplit"),		stO\bSplitColons)
		SetGadgetState(DialogGadget(iDlg, "FChkSplitCase"),	stO\bSplitKeepCase)
		SetGadgetState(DialogGadget(iDlg, "FChkSplitShort"),	stO\bSplitKeepShort)
		SetGadgetState(DialogGadget(iDlg, "FChkSpaceOps"),	stO\bSpaceOps)
		SetGadgetState(DialogGadget(iDlg, "FChkComma"),		stO\bCommaSpace)
		SetGadgetState(DialogGadget(iDlg, "FChkParens"),	stO\bTidyParens)
		SetGadgetState(DialogGadget(iDlg, "FChkTrimEnd"),	stO\bTrimEnd)
		SetGadgetState(DialogGadget(iDlg, "FChkNewFile"),	stO\bNewFile)
		SetGadgetState(DialogGadget(iDlg, "FChkAlignEq"),	stO\bAlignEq)
		SetGadgetState(DialogGadget(iDlg, "FChkAlignPlus"),	stO\bAlignPlus)
		SetGadgetState(DialogGadget(iDlg, "FChkAlignArgs"),	stO\bAlignArgs)
		SetGadgetText(DialogGadget(iDlg, "FSpnArgsWidth"),	Str(stO\iArgsWidth))
		SetGadgetState(DialogGadget(iDlg, "FSpnArgsWidth"),	stO\iArgsWidth)
		SetGadgetState(DialogGadget(iDlg, "FChkArgsNum"),	stO\bArgsNumRight)
		SetGadgetState(DialogGadget(iDlg, "FChkComments"),	stO\bAlignComments)
		SetGadgetState(DialogGadget(iDlg, "FChkCaseColon"),	stO\bAlignCaseColon)
		SetGadgetState(DialogGadget(iDlg, "FChkBlankComments"),	stO\bBlankComments)
		SetGadgetState(DialogGadget(iDlg, "FChkBlankGroups"),	stO\bBlankGroups)
		SetGadgetState(DialogGadget(iDlg, "FChkCaseOne"),	stO\bCaseOneTogether)
		SetGadgetState(DialogGadget(iDlg, "FChkMaxBlank"),	Bool(stO\iMaxBlank > 0))

		If stO\iMaxBlank > 0
			SetGadgetText(DialogGadget(iDlg, "FSpnMaxBlank"),	Str(stO\iMaxBlank))
			SetGadgetState(DialogGadget(iDlg, "FSpnMaxBlank"),	stO\iMaxBlank)
		Else
			SetGadgetText(DialogGadget(iDlg, "FSpnMaxBlank"),	"2")
			SetGadgetState(DialogGadget(iDlg, "FSpnMaxBlank"),	2)
		EndIf

		For iPair = 0 To #ZC_CS_Pairs - 1
			sP = Str(iPair)
			SetGadgetState(DialogGadget(iDlg, "FChkPair" + sP),	stO\bPairOn[iPair])
			SetGadgetState(DialogGadget(iDlg, "FSpnB" + sP),	stO\iPairBefore[iPair])
			SetGadgetText(DialogGadget(iDlg, "FSpnB" + sP),		Str(stO\iPairBefore[iPair]))
			SetGadgetState(DialogGadget(iDlg, "FSpnA" + sP),	stO\iPairAfter[iPair])
			SetGadgetText(DialogGadget(iDlg, "FSpnA" + sP),		Str(stO\iPairAfter[iPair]))
		Next

		RefreshDialog(iDlg)
		ZC_OptPage_Fill(iDlg, iXml, "csformat")	; [ZC-ModernOpts] the modern look's page over it
		DisableWindow(iParentWin, #True)
		bDone = #False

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

					Select EventGadget()
						Case iBtnOk
							bOk		= #True
							bDone	= #True

						Case iBtnCancel
							bDone = #True

						Case iBtnDefaults
							ZC_Fmt_Defaults(@stO)
							bDone = 2		; filled again
					EndSelect

			EndSelect

		Until bDone

	Until bDone <> 2

	If bOk

		If GetGadgetState(DialogGadget(iDlg, "OptIndTabs"))
			stZCFmt\iIndentMode = 1
		ElseIf GetGadgetState(DialogGadget(iDlg, "OptIndSpaces"))
			stZCFmt\iIndentMode = 2
		Else
			stZCFmt\iIndentMode = 0
		EndIf

		stZCFmt\iIndentWidth		= iZC_Fmt_Spin(DialogGadget(iDlg, "SpnIndWidth"), 1, 8)
		stZCFmt\bSplitColons		= GetGadgetState(DialogGadget(iDlg, "FChkSplit"))
		stZCFmt\bSplitKeepCase		= GetGadgetState(DialogGadget(iDlg, "FChkSplitCase"))
		stZCFmt\bSplitKeepShort		= GetGadgetState(DialogGadget(iDlg, "FChkSplitShort"))
		stZCFmt\bSpaceOps			= GetGadgetState(DialogGadget(iDlg, "FChkSpaceOps"))
		stZCFmt\bCommaSpace			= GetGadgetState(DialogGadget(iDlg, "FChkComma"))
		stZCFmt\bTidyParens			= GetGadgetState(DialogGadget(iDlg, "FChkParens"))
		stZCFmt\bTrimEnd			= GetGadgetState(DialogGadget(iDlg, "FChkTrimEnd"))
		stZCFmt\bNewFile			= GetGadgetState(DialogGadget(iDlg, "FChkNewFile"))
		stZCFmt\bAlignEq			= GetGadgetState(DialogGadget(iDlg, "FChkAlignEq"))
		stZCFmt\bAlignPlus			= GetGadgetState(DialogGadget(iDlg, "FChkAlignPlus"))
		stZCFmt\bAlignArgs			= GetGadgetState(DialogGadget(iDlg, "FChkAlignArgs"))
		stZCFmt\iArgsWidth			= iZC_Fmt_Spin(DialogGadget(iDlg, "FSpnArgsWidth"), 40, 999)
		stZCFmt\bArgsNumRight		= GetGadgetState(DialogGadget(iDlg, "FChkArgsNum"))
		stZCFmt\bAlignComments		= GetGadgetState(DialogGadget(iDlg, "FChkComments"))
		stZCFmt\bAlignCaseColon		= GetGadgetState(DialogGadget(iDlg, "FChkCaseColon"))
		stZCFmt\bBlankComments		= GetGadgetState(DialogGadget(iDlg, "FChkBlankComments"))
		stZCFmt\bBlankGroups		= GetGadgetState(DialogGadget(iDlg, "FChkBlankGroups"))
		stZCFmt\bCaseOneTogether	= GetGadgetState(DialogGadget(iDlg, "FChkCaseOne"))

		If GetGadgetState(DialogGadget(iDlg, "FChkMaxBlank"))
			stZCFmt\iMaxBlank = iZC_Fmt_Spin(DialogGadget(iDlg, "FSpnMaxBlank"), 1, 9)
		Else
			stZCFmt\iMaxBlank = 0
		EndIf

		For iPair = 0 To #ZC_CS_Pairs - 1
			sP = Str(iPair)
			stZCFmt\bPairOn[iPair]		= GetGadgetState(DialogGadget(iDlg, "FChkPair" + sP))
			stZCFmt\iPairBefore[iPair]	= iZC_Fmt_Spin(DialogGadget(iDlg, "FSpnB" + sP), 0, 9)
			stZCFmt\iPairAfter[iPair]	= iZC_Fmt_Spin(DialogGadget(iDlg, "FSpnA" + sP), 0, 9)
		Next

		ZC_Fmt_NoRenames(@stZCFmt)
		ZC_Fmt_Prefs(#True)
	EndIf

	DisableWindow(iParentWin, #False)
	ZC_OptPage_Close(iDlg)	; [ZC-ModernOpts]
	FreeDialog(iDlg)
	FreeXML(iXml)
	SetActiveWindow(iParentWin)
	ProcedureReturn bOk
EndProcedure

; the Code Styler made to use the Format Code profile (the IDE's tab width for the indents)
Procedure ZC_Fmt_UseProfile()
	CopyStructure(@stZCFmt, @stZCCS, ZC_CSOpts)
	ZC_Fmt_NoRenames(@stZCCS)
	stZCCS\iTabWidth = TabLength

	If stZCCS\iTabWidth < 1
		stZCCS\iTabWidth = 4
	EndIf

EndProcedure

; the Options button in the Code Styler's preview, while it formats (gfZCCSOptions): Format Code's options, then the
; profile used again
Procedure ZC_Fmt_OptionsHook(iParentWin.i)

	If bZC_Fmt_Options(iParentWin)
		ZC_Fmt_UseProfile()
	EndIf

EndProcedure

; Edit > Format Code... (Ctrl+Alt+F): the options, then the Code Styler's preview with the layout-only profile
Procedure ZC_CodeFormat()
	Protected stKeep.ZC_CSOpts

	If *ActiveSource = 0 Or *ActiveSource = *ProjectInfo Or *ActiveSource\IsCode = #False
		ProcedureReturn
	EndIf

	If bZC_Fmt_Options(#WINDOW_Main) = #False	; Cancel: nothing done
		ProcedureReturn
	EndIf

	CopyStructure(@stZCCS, @stKeep, ZC_CSOpts)	; the Code Styler's own options, back afterwards
	ZC_Fmt_UseProfile()
	gbZCCSFormatMode	= #True
	gfZCCSOptions		= @ZC_Fmt_OptionsHook()

	ZC_CodeStyleApply()

	gbZCCSFormatMode	= #False
	gfZCCSOptions		= 0
	CopyStructure(@stKeep, @stZCCS, ZC_CSOpts)
EndProcedure
