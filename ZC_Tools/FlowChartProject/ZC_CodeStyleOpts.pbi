; --------------------------------------------------------------------------------------------
;  [ZC-Licence] Copyright (c) 2026 Zeb (github.com/sZebuddi). Written by Zeb & Claude.
;  Part of an unofficial modified PureBasic IDE. Licensed under the GNU GPL v3 -
;  see LICENSE in the project root. Not made or supported by Fantaisie Software.
;  [ZC-Credit] Extra term (GPL v3 s.7b): keep the Zeb & Claude credit - see ZC-NOTICE.txt.
; --------------------------------------------------------------------------------------------
;  [ZC-Tools] New file - added by Zeb & Claude, 2026-11-10
;  Last updated : 10/11/2026 UK
;
;  The Code Styler's options (moved here from Common.pb, unchanged), so the IDE and the standalone
;  Code Styler tool (ZC_Tools\ZC_CodeStylerTool.pb) share one copy:
;      Common.pb                         - XIncludeFile of this file, where the block was
;      ZC_Tools\ZC_ToolShim.pbi          - XIncludeFile of this file
; --------------------------------------------------------------------------------------------

; [ZC-CodeStyle] added - Edit > Apply My Code Style options (ZC_CodeStyle.pb), saved in [CodeStyle]
#ZC_CS_Pairs = 15	; [ZC-StylerPairs] the kinds of block with blank line rules (Procedure, If, For ... see sZC_CS_Pair())
Structure ZC_CSOpts
	bNote.b			; a note in the status bar when an opened file isn't in the style
	bVars.b			; variables: the type letter + camelCase
	bUntyped.b		; a variable with no type counts as an integer
	bDollar.b		; name$ -> sName
	bPointers.b		; *Item -> *pItem
	sPfxPtr.s
	bStructs.b		; structured variables
	sPfxStruct.s
	bArrays.b
	sPfxArray.s
	bLists.b
	sPfxList.s
	bMaps.b
	sPfxMap.s
	bProcs.b		; procedures that return a value
	bTypeOnce.b		; .type only where it is declared
	bFixWrong.b		; a wrong prefix is swapped
	bKeepShort.b	; one-letter names are left alone
	bUnderscore.b	; my_count -> myCount
	bNewFile.b		; write Name_styled.pb instead of changing the file
	bSpaceOps.b		; [ZC-CodeStyle2] one space either side of = + - ...
	; [ZC-StylerPairs] blank lines round each kind of block (the table is in ZC_CodeStyle.pb, sZC_CS_Pair()),
	; replacing [ZC-CodeStyle2]'s bBlankProcs / bBlankBlocks
	bPairOn.b[#ZC_CS_Pairs]		; the rule is on
	iPairBefore.b[#ZC_CS_Pairs]	; blank lines before the block's first line (0 - 9)
	iPairAfter.b[#ZC_CS_Pairs]	; blank lines after its last line (0 - 9)
EndStructure

Global stZCCS.ZC_CSOpts	; [ZC-CodeStyle]
