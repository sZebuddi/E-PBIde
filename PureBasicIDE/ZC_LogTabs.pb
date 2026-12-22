; --------------------------------------------------------------------------------------------
;  [ZC-Licence] Copyright (c) 2026 Zeb (github.com/sZebuddi). Written by Zeb & Claude.
;  Part of an unofficial modified PureBasic IDE. Licensed under the GNU GPL v3 -
;  see LICENSE in the project root. Not made or supported by Fantaisie Software.
;  [ZC-Credit] Extra term (GPL v3 s.7b): keep the Zeb & Claude credit - see ZC-NOTICE.txt.
; --------------------------------------------------------------------------------------------
;  [ZC-LogTabs] New file - added by Zeb & Claude, 2026-11-24
;  Last updated : 10/12/2026 UK   (version 10 [ZC-ModernLint] another tab in front: the Linter page is told);  10/12/2026 UK   (version 9 [ZC-ModernFind] the Find results tab laid out);  09/12/2026 UK   (version 8 [ZC-ModernTabs] another tab chosen: the folded log comes back);  26/11/2026 07:46 UK   (version 7 [ZC-Lang4] its texts in the IDE's language);  25/11/2026 11:30 UK   (version 6 [ZC-LogJump] ZC_LogTabs_Show(): Find All and debugger messages bring the Log tab forward);  24/11/2026 23:32 UK   (version 5 [ZC-Navigate] + the References tab laid out);  24/11/2026 17:21 UK   (version 4 [ZC-LintList] the Linter tab's filter, counts and list laid out too);  24/11/2026 15:47 UK   (version 3 [ZC-LogTabs3] laid out after PureBasic has the tabs' new size (one jump, e.g. the line-drag divider, showed it stale));  24/11/2026 15:32 UK   (version 2 [ZC-LogTabs2] what is in the tabs follows their size whatever resizes them - the log divider, a side zone ...);  24/11/2026 15:28 UK   (version 1)
;
;  The log's place as tabs: Log | Linter | Console (#GADGET_ZCLogTabs, which is #ZC_LogUnit - so the tabs go
;  wherever the log goes: the bottom, or a side zone). Each one has the full width (they were side by side on
;  splits before, far too narrow for the console).
;
;    - the tab shown last is kept in the Preferences (ZCLogTab)
;    - new lines in the log (compiling, running ...) bring the Log tab forward; only for the same source,
;      not when another source is shown (its log is just filled again)
;    - the Linter tab's title says how many notes the file has: "Linter (3)"
;    - the Linter tab only with the Linter built in (#ZC_Rules), the Console tab only with #ZC_Console
;    - its version is in the tabs' tooltip
;
;  Built in when the Linter or the console is (#ZC_LogTabs, PureBasic.pb).
; --------------------------------------------------------------------------------------------

Global giZCLogTabSource.i	; the source whose log was shown last (kept as a number only, to compare)
Global giZCLogTabLines.i	; and how many lines it had

CompilerIf #CompileWindows
	Global giZCLogTabsOldProc.i	; [ZC-LogTabs2] the tabs' own window procedure (subclassed for WM_SIZE)
	Global gbZCLogTabsPosted.b	; [ZC-LogTabs3] a layout event is on its way already
CompilerEndIf


Procedure ZC_LogTabs_Event()	; another tab clicked: kept for next time
	giZCLogTab = GetGadgetState(#GADGET_ZCLogTabs)
	ZC_LogFold_Open()			; [ZC-ModernTabs] folded (modern look): back to its height
	ZC_LintPage_Later()			; [ZC-ModernLint] the Linter tab in front: its page

	CompilerIf #ZC_Console

		If giZCLogTab = #ZC_LogTab_Console
			ZC_Console_Layout()	; (its size may have changed while it was hidden)
		EndIf

	CompilerEndIf

EndProcedure

CompilerIf #CompileWindows

	; [ZC-LogTabs2] added 24/11/2026 - the tabs resized by anything (the log divider dragged, a side zone, the log shown
	; again ...): what is in them follows straight away (before, only ResizeMainWindow() did it, so the console stayed short)
	Procedure.i iZC_LogTabs_Proc(hWnd.i, iMsg.i, iWParam.i, iLParam.i)
		Protected iResult.i = CallWindowProc_(giZCLogTabsOldProc, hWnd, iMsg, iWParam, iLParam)

		Select iMsg
			Case #WM_SIZE	; [ZC-LogTabs3] changed: laid out a moment later, from the main loop (here PureBasic still has
							; the old size, so #PB_Panel_ItemHeight gave the old height - the console stopped short)

				If gbZCLogTabsPosted = #False
					gbZCLogTabsPosted = #True
					PostEvent(#ZC_Event_LogTabs, #WINDOW_Main, 0)
				EndIf

			Case #WM_NCDESTROY	; the tabs are going: their own procedure back
				SetWindowLongPtr_(hWnd, #GWLP_WNDPROC, giZCLogTabsOldProc)
		EndSelect

		ProcedureReturn iResult
	EndProcedure

CompilerEndIf

CompilerIf #CompileWindows

	Procedure ZC_LogTabs_SizeEvent()	; [ZC-LogTabs3] BindEvent(#ZC_Event_LogTabs): the tabs were resized
		gbZCLogTabsPosted = #False
		ZC_LogTabs_Layout()
	EndProcedure

CompilerEndIf

; once, from CreateGUI(), after the tabs are made: the tab used last time, its event
Procedure ZC_LogTabs_Setup()
	GadgetToolTip(#GADGET_ZCLogTabs, sZC_Tr("Log") + " / " + sZC_Tr("Linter") + " / " + sZC_Tr("Console") + " / " + sZC_Tr("References") + "  (log tabs v" + #ZC_Ver_LogTabs$ + ")")	; [ZC-Lang4] in the IDE's language

	If giZCLogTab < 0 Or giZCLogTab >= CountGadgetItems(#GADGET_ZCLogTabs)	; a tab that isn't built in this time
		giZCLogTab = #ZC_LogTab_Log
	EndIf

	SetGadgetState(#GADGET_ZCLogTabs, giZCLogTab)
	BindGadgetEvent(#GADGET_ZCLogTabs, @ZC_LogTabs_Event(), #PB_EventType_Change)

	CompilerIf #CompileWindows	; [ZC-LogTabs2]
		BindEvent(#ZC_Event_LogTabs, @ZC_LogTabs_SizeEvent(), #WINDOW_Main)	; [ZC-LogTabs3]
		giZCLogTabsOldProc = SetWindowLongPtr_(GadgetID(#GADGET_ZCLogTabs), #GWLP_WNDPROC, @iZC_LogTabs_Proc())
	CompilerEndIf
EndProcedure

; after a resize (ResizeMainWindow): each tab's gadget fills the tabs' inside
Procedure ZC_LogTabs_Layout()
	Protected iWidth.i, iHeight.i

	If IsGadget(#GADGET_ZCLogTabs) = 0
		ProcedureReturn
	EndIf

	iWidth	= GetGadgetAttribute(#GADGET_ZCLogTabs, #PB_Panel_ItemWidth)
	iHeight	= GetGadgetAttribute(#GADGET_ZCLogTabs, #PB_Panel_ItemHeight)

	If iWidth <= 0 Or iHeight <= 0	; not placed yet (or out of the way: the window far too small)
		ProcedureReturn
	EndIf

	ResizeGadget(#GADGET_ErrorLog, 0, 0, iWidth, iHeight)

	CompilerIf #ZC_Rules
		ResizeGadget(#GADGET_ZCLintView, 0, 0, iWidth, iHeight)
		ZC_LintView_Layout()	; [ZC-LintList] its filter, counts and list
	CompilerEndIf

	CompilerIf #ZC_Console
		ResizeGadget(#GADGET_ZCConsole, 0, 0, iWidth, iHeight)
		ZC_Console_Layout()	; its buttons, its columns / rows
	CompilerEndIf

	CompilerIf #ZC_Navigate	; [ZC-Navigate] added 24/11/2026 - the References tab
		ResizeGadget(#GADGET_ZCRefsView, 0, 0, iWidth, iHeight)
		ZC_Nav_RefsLayout()
	CompilerEndIf

	ZC_FindPage_Layout(iWidth, iHeight)	; [ZC-ModernFind] added 10/12/2026 - the Find results page
EndProcedure

; ErrorLog_Refresh(): the log was filled again - more lines than before for the same source (compiling, running ...)
; bring the Log tab forward; another source shown only fills it with that source's lines, the tab stays
Procedure ZC_LogTabs_LogChanged()
	Protected iLines.i

	If IsGadget(#GADGET_ZCLogTabs) = 0
		ProcedureReturn
	EndIf

	iLines = CountGadgetItems(#GADGET_ErrorLog)

	If *ActiveSource = giZCLogTabSource And iLines > giZCLogTabLines And GetGadgetState(#GADGET_ZCLogTabs) <> #ZC_LogTab_Log
		SetGadgetState(#GADGET_ZCLogTabs, #ZC_LogTab_Log)
		giZCLogTab = #ZC_LogTab_Log
	EndIf

	giZCLogTabSource	= *ActiveSource
	giZCLogTabLines		= iLines
EndProcedure

; [ZC-LogJump] added 25/11/2026 - bring a tab forward (its results were just written there): Find All and the
; debugger's messages -> Log. Does nothing when it is shown already.
Procedure ZC_LogTabs_Show(iTab.i)

	If IsGadget(#GADGET_ZCLogTabs) = 0 Or iTab < 0 Or iTab >= CountGadgetItems(#GADGET_ZCLogTabs)
		ProcedureReturn
	EndIf

	If GetGadgetState(#GADGET_ZCLogTabs) <> iTab
		SetGadgetState(#GADGET_ZCLogTabs, iTab)
		giZCLogTab = iTab
		ZC_LintPage_Later()		; [ZC-ModernLint]
		ZC_LogTabs_Layout()		; the tab's contents at the tabs' size (it may have been resized while hidden)
	EndIf

EndProcedure

; ZC_LintView_Refresh(): the Linter tab's title, with how many notes there are
Procedure ZC_LogTabs_LinterCount(iCount.i)

	CompilerIf #ZC_Rules

		If IsGadget(#GADGET_ZCLogTabs) = 0
			ProcedureReturn
		EndIf

		If iCount > 0
			SetGadgetItemText(#GADGET_ZCLogTabs, #ZC_LogTab_Linter, sZC_Tr("Linter") + " (" + Str(iCount) + ")")	; [ZC-Lang4] in the IDE's language
		Else
			SetGadgetItemText(#GADGET_ZCLogTabs, #ZC_LogTab_Linter, sZC_Tr("Linter"))	; [ZC-Lang4] in the IDE's language
		EndIf

	CompilerEndIf

EndProcedure
