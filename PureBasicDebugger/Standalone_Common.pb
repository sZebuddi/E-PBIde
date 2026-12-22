; --------------------------------------------------------------------------------------------
;  Copyright (c) Fantaisie Software. All rights reserved.
;  Dual licensed under the GPL and Fantaisie Software licenses.
;  See LICENSE and LICENSE-FANTAISIE in the project root for license information.
; --------------------------------------------------------------------------------------------
;  [ZC-Licence] MODIFIED FILE - changed by Zeb & Claude (unofficial dark-mode IDE fork, not by Fantaisie Software).
;  Based on fantaisie-software/purebasic, branch devel, commit edb9c0e of 2026-10-08. Last modified 2026-11-13 ([ZC-FlowBtn] the Flow Chart button).
;  Every change is marked [ZC-...]; see CHANGES-DarkMode.txt. Changes released under the GPL v3.
;  [ZC-Credit] Extra term for these changes (GPL v3 s.7b): keep the Zeb & Claude credit - see ZC-NOTICE.txt.
; --------------------------------------------------------------------------------------------

; GUI constants

#WINDOW_Main = 1
#WINDOW_Preferences = 2

#STATUSBAR = 0


Enumeration 1
  #GADGET_Run
  #GADGET_Stop
  #GADGET_Step
  #GADGET_StepCount
  #GADGET_StepOver
  #GADGET_StepOut
  #GADGET_Quit
  #GADGET_Log
  
  #GADGET_Debug
  #GADGET_Watchlist
  #GADGET_Variables
  #GADGET_Profiler
  #GADGET_History
  #GADGET_Memory
  #GADGET_Assembly
  #GADGET_Library
  #GADGET_Purifier
  
  #GADGET_Waiting
  
  #GADGET_BreakSet
  #GADGET_BreakClear
  #GADGET_DataBreak
  #GADGET_SelectSource
  
  #GADGET_Minimize
  #GADGET_Maximize
	#GADGET_ZCTrace			; [ZC-Trace] Trace on / off (toggle button)
	#GADGET_ZCTraceMs		; [ZC-Trace] its speed: milliseconds per line
	#GADGET_ZCFlow			; [ZC-FlowBtn] Flow Chart: opens the IDE's Flow Chart at the line the program is stopped at
EndEnumeration

; [ZC-Trace] the debugger steps by itself, one line every iZCTraceMs, with a box around the line
#ZC_TraceTimer		= 7771	; window timer of the trace
#ZC_TraceIndicator	= 8		; Scintilla indicator for the box (8 and up are free for programs)
Global bZCTrace.i			; tracing now
Global bZCTraceStarting.i	; started while the program was running: wait for it to stop first
Global hZCIdeWindow.i		; [ZC-FlowTron] the IDE's main window (from the command file), told the line it stops at
#ZC_FlowTronMagic = $5A43464C	; [ZC-FlowTron] "ZCFL": COPYDATASTRUCT\dwData, the same in the IDE
#ZC_FlowOpenMagic = $5A43464F	; [ZC-FlowBtn] "ZCFO": "open the Flow Chart at line<Tab>file", the same in the IDE
Global iZCLastLine.l = -1		; [ZC-FlowBtn] the last line the program stopped at (-1 = none yet)

Enumeration #DEBUGGER_MENU_LAST ; add after the debuggers own shortcuts
  #MENU_Stop
  #MENU_Run
  #MENU_Step
  #MENU_StepOver
  #MENU_StepOut
EndEnumeration

Enumeration
  #IMAGE_LinuxWindowIcon
EndEnumeration

; Constants for SourceLineAction()
;
Enumeration
  #ACTION_MarkCurrentLine
  #ACTION_MarkError
  #ACTION_MarkWarning
EndEnumeration

; Queued Actions for SourceLineAction() if sources are not received
; from the exe yet
;
Structure DelayedAction
  FileIndex.l
  Line.l
  Action.l
EndStructure

Global NewList DelayedActions.DelayedAction()

; representing the displeyed source files
;
Structure DisplayedSource
  FileName$
  IsLoaded.l
  IsRequested.l ; network mode
  Gadget.i      ; #PB_Any
EndStructure

Global NbSourceFiles, CurrentSource

; the index array is the same number as used in the LineNumbers values
Global Dim SourceFiles.DisplayedSource(1)  ; will be redimed when executing the exe

Global PreferenceFile$
Global StatusbarHeight
Global MainFileName$
Global CurrentDirectory$ ; also used by the shared debugger files (global in the IDE)

; globals of the IDE (Common.pb) used by the shared files, never set by the standalone debugger
Global TempPath$, CommandlineBuild, QuietBuild, ConstantListSize
Global IsHighlightingReady ; set by InitSyntaxHighlighting() (HighlightingEngine.pb)
Global Standalone_Quit ; quit flag for the main loop

Global NewList Watchlist.s()
Global NewList BreakpointStrings.s() ; breakpoints as they come from the options file
Global NewList Breakpoints.l()

; As the GUI debugger can have only one debugged file, the LinkedList RunningDebuggers()
; will of course have only one entry. this is a direct access to that to ease things up
; It cannot be named *Debugger, as that is locally used in the shared debugger functions
;
Global *DebuggerData.DebuggerData

; preferences, additional to the ones declared in DebuggerCommon.pb
Global CurrentLanguage$
Global EnableKeywordBolding, TabLength, WarningMode

Global ASMKeywordColor, BackgroundColor, BasicKeywordColor, CommentColor
Global ConstantColor, LabelColor, NormalTextColor, NumberColor, OperatorColor
Global PointerColor, PureKeywordColor, SeparatorColor, StringColor, StructureColor
Global LineNumberColor, LineNumberBackColor, CurrentLineColor, CursorColor
Global SelectionColor, SelectionFrontColor, CustomKeywordColor, DisplayFullPath
Global WhitespaceColor, ModuleColor, BadBraceColor

Global DebuggerWarningColor, DebuggerWarningSymbolColor
Global DebuggerLineColor, DebuggerErrorColor, DebuggerBreakPointColor
Global DebuggerLineSymbolColor, DebuggerErrorSymbolColor, DebuggerBreakpointSymbolColor
Global DebugOutUseFont, DebugOutFont$, DebugOutFontSize, DebugOutFontStyle, DebugOutFontID

Global EditorFontName$, EditorFontSize, EditorFontStyle, EditorBoldFontName$
Global Shortcut_Run, Shortcut_Stop, Shortcut_Step, Shortcut_StepOut, Shortcut_StepOver ; shortcuts as defined by the ide
Global LanguageFile$, CustomKeywordFile$
Global ShowWhitespace, ShowIndentGuides


Global IsMouseDwelling, MouseDwellPosition, IsVariableExpression
Global Standalone_Quit
Global PurifierSettings$

Global NewList CustomKeywordList.s()


; this is required for Language.pb of the ide
Procedure BuildShortcutNamesTable()
EndProcedure
