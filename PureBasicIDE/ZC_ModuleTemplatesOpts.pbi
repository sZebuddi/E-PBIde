; --------------------------------------------------------------------------------------------
;  [ZC-Licence] Copyright (c) 2026 Zeb (github.com/sZebuddi). Written by Zeb & Claude.
;  Part of an unofficial modified PureBasic IDE. Licensed under the GNU GPL v3 -
;  see LICENSE in the project root. Not made or supported by Fantaisie Software.
;  [ZC-Credit] Extra term (GPL v3 s.7b): keep the Zeb & Claude credit - see ZC-NOTICE.txt.
; --------------------------------------------------------------------------------------------
;  [ZC-ModTpl] New file - added by Zeb & Claude, 2026-11-11
;  Last updated : 11/11/2026 UK   (v4: + auto include, tree colours)
;
;  The module templates engine and its options, included early from Common.pb so that
;  Preferences.pb can read and save them (group [ModuleTemplates]). The options window and
;  the Templates panel code are in ZC_ModuleTemplates.pb (after Templates.pb).
;      Module_ZCModuleTemplates.pbi    - the engine, shared with the standalone ZCModuleTemplates.pb
; --------------------------------------------------------------------------------------------

XIncludeFile #PB_Compiler_FilePath + "Module_ZCModuleTemplates.pbi"	; [ZC-ModTpl]

; [ZC-ModTpl] added - saved in [ModuleTemplates]
Structure ZC_ModTplOpts
	bEnabled.b						; show your modules in the Templates panel
	stSettings.ZCModTpl::SETTINGS	; folders, how modules are found, root folder name ...
	bAddInclude.b					; [ZC-ModTpl] v4 - inserting a procedure adds a missing XIncludeFile
	bAddUse.b						; [ZC-ModTpl] v4 - ... and a missing UseModule
	bColours.b						; [ZC-ModTpl] v4 - colour the Templates tree
	iFolderColour.i					; [ZC-ModTpl] v4 - folder names
	iProcColour.i					; [ZC-ModTpl] v4 - module procedures
EndStructure

Global stZCModTpl.ZC_ModTplOpts	; [ZC-ModTpl]

CompilerIf #ZC_ModTemplates
	Declare ZC_ModTpl_Refresh()					; [ZC-ModTpl] in ZC_ModuleTemplates.pb - called by Templates.pb
	Declare ZC_ModTplOptions(iParentWin.i)		; [ZC-ModTpl] in ZC_ModuleTemplates.pb - called by Preferences.pb
	Declare ZC_ModTpl_ItemColour(iRow.i)		; [ZC-ModTpl] v4 - called by Template_FillTree()
	Declare ZC_ModTpl_EnsureIncludes()			; [ZC-ModTpl] v4 - called by Template_Insert()
CompilerEndIf
