; --------------------------------------------------------------------------------------------
;  [ZC-Licence] Copyright (c) 2026 Zeb (github.com/sZebuddi). Written by Zeb & Claude.
;  Part of an unofficial modified PureBasic IDE. Licensed under the GNU GPL v3 -
;  see LICENSE in the project root. Not made or supported by Fantaisie Software.
;  [ZC-Credit] Extra term (GPL v3 s.7b): keep the Zeb & Claude credit - see ZC-NOTICE.txt.
; --------------------------------------------------------------------------------------------
;  [ZC-Tools] New file - added by Zeb & Claude, 2026-11-10
;  Last updated : 14/11/2026 11:00 UK   (version 2 - [ZC-VerTitle] its version in the title, "Translate  vN  (tool v2)"; version 1: 10/11/2026)
;
;  ZC_Translate - E-PBIde's Tools > Translate Strings and Comments as a tool for any PureBasic IDE.
;  The same window: it uses ..\PureBasicIDE\ZC_Translate.pb (and ZC_CodeStyle.pb's tokenizer) itself.
;
;  Tools > Configure Tools > New:
;      Command line   : ZC_Translate.exe    (in the PureBasic folder's ZC_Tools)
;      Arguments      : "%TEMPFILE" "%FILE"
;      Name           : Translate Strings and Comments
;      Event to trigger the tool : Menu Or Shortcut
;      [x] Wait until tool quits
;      Reload Source after the tool has finished : [x]  into the current source
;
;  It reads the source (as it is in the editor), every file it includes, and the project's files.
;  Apply to files: the source you started it from comes back into the editor (Ctrl+Z / reload);
;  the other files are written on the disk, each with a Name.bak copy first - when one of them is
;  open in the IDE, the IDE sees the change and offers to reload it.
;  Double-click a line: the editor shows it with a box round it (Windows; elsewhere the IDE opens
;  the file at the line).
; --------------------------------------------------------------------------------------------

#ZC_ToolVersion$ = "2"		; [ZC-VerTitle] this tool's version (+ 1 each change), shown in the title after the component's own

XIncludeFile #PB_Compiler_FilePath + "ZC_ToolShim.pbi"
XIncludeFile #PB_Compiler_FilePath + "ZC_ToolStyler.pbi"
XIncludeFile #PB_Compiler_FilePath + "../PureBasicIDE/ZC_CodeStyle.pb"	; ZC_CS_Tokenize(), sZC_CS_EditorText()
XIncludeFile #PB_Compiler_FilePath + "../PureBasicIDE/ZC_Translate.pb"

If bZC_Tool_Start("Translate")
	ZC_TranslateTool()						; the window; Apply to files changes the hidden editor (this source) and writes the others
	bZC_Tool_WriteBack()					; changed: into %TEMPFILE, the IDE reloads it
	ZC_Tool_End()
EndIf

End

; IDE Options = PureBasic 6.50 beta 5 (Windows - x64)
; EnableXP
; DPIAware
; DllProtection
; SharedUCRT
; Executable = C:\Users\Test\AppData\Roaming\PureBasic\PB_Tools\CLCTranslate.exe
; Compiler = PureBasic 6.50 beta 5 - C Backend (Windows - x64)