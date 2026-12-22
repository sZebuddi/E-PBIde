; --------------------------------------------------------------------------------------------
;  [ZC-Licence] Copyright (c) 2026 Zeb (github.com/sZebuddi). Written by Zeb & Claude.
;  Part of an unofficial modified PureBasic IDE. Licensed under the GNU GPL v3 -
;  see LICENSE in the project root. Not made or supported by Fantaisie Software.
;  [ZC-Credit] Extra term (GPL v3 s.7b): keep the Zeb & Claude credit - see ZC-NOTICE.txt.
; --------------------------------------------------------------------------------------------
;  [ZC-Tools] New file - added by Zeb & Claude, 2026-11-10
;  Last updated : 15/11/2026 11:30 UK   (version 3 - [ZC-PBNames] PureBasic's names: ZC_PBNames.txt next to the exe, else the
;                 compiler in standby mode - and freed before End); 14/11/2026 11:00 (version 2 - [ZC-VerTitle] its version in the title, "Code Styler  vN  (tool v2)"; version 1: 10/11/2026)
;
;  ZC_CodeStyler - E-PBIde's Code Styler (Edit > Code Styler) as a tool for any PureBasic IDE.
;  The same window and rules: it uses ..\PureBasicIDE\ZC_CodeStyle.pb itself, not a copy.
;
;  Tools > Configure Tools > New:
;      Command line   : ZC_CodeStyler.exe   (in the PureBasic folder's ZC_Tools, where the Build Setup app puts it)
;      Arguments      : "%TEMPFILE" "%FILE"
;      Name           : Code Styler         (and a shortcut, if you like - e.g. Ctrl+Shift+Y)
;      Event to trigger the tool : Menu Or Shortcut
;      [x] Wait until tool quits
;      Reload Source after the tool has finished : [x]  into the current source
;
;  [ZC-PBNames] PureBasic's own names (so none is given to a variable): ZC_PBNames.txt next to the exe (the Build
;  Setup app writes it, or E-PBIde's Tools > Export PureBasic Names...); without it the tool asks the compiler
;  that started it (PB_TOOL_Compiler, standby mode - a second or two longer).
;
;  Build: the Build Setup app ("Standalone tools"), or compile this file (Windows: with "Enable modern theme").
;  Differences from inside E-PBIde: "Show differences" opens the styled copy in the IDE instead of the
;  Compare window, and the options are kept in ZC_CodeStyler.prefs (first read from E-PBIde's, if there).
; --------------------------------------------------------------------------------------------

#ZC_ToolVersion$ = "3"		; [ZC-VerTitle] this tool's version (+ 1 each change), shown in the title after the component's own

XIncludeFile #PB_Compiler_FilePath + "ZC_ToolShim.pbi"
XIncludeFile #PB_Compiler_FilePath + "ZC_ToolStyler.pbi"
XIncludeFile #PB_Compiler_FilePath + "../PureBasicIDE/ZC_CodeStyle.pb"

If bZC_Tool_Start("Code Styler")
	ZC_CS_DefaultOpts(@stZCCS)				; the defaults, then the saved options over them
	ZC_Tool_LoadStylerOpts(sZCToolPrefs)
	ZC_CodeStyleApply()						; the window: the names, Options, Apply - Apply changes the hidden editor
	bZC_Tool_WriteBack()					; changed: into %TEMPFILE, the IDE reloads it
	ZC_Tool_End()
EndIf

ZC_PBN_Free()								; [ZC-PBNames] PureBasic's names (ZC_PBNames.pbi)

End

; IDE Options = PureBasic 6.50 beta 5 (Windows - x64)
; CursorPosition = 37
; Optimizer
; EnableXP
; DPIAware
; DllProtection
; SharedUCRT
; Executable = C:\Users\Test\AppData\Roaming\PureBasic\PB_Tools\cODEsTYLER\CodeStyler.exe
; Compiler = PureBasic 6.50 beta 5 - C Backend (Windows - x64)