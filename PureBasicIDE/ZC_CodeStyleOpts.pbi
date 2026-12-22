; --------------------------------------------------------------------------------------------
;  [ZC-Licence] Copyright (c) 2026 Zeb (github.com/sZebuddi). Written by Zeb & Claude.
;  Part of an unofficial modified PureBasic IDE. Licensed under the GNU GPL v3 -
;  see LICENSE in the project root. Not made or supported by Fantaisie Software.
;  [ZC-Credit] Extra term (GPL v3 s.7b): keep the Zeb & Claude credit - see ZC-NOTICE.txt.
; --------------------------------------------------------------------------------------------
;  [ZC-Tools] New file - added by Zeb & Claude, 2026-11-10
;  Last updated : 25/11/2026 00:24 UK   ([ZC-Format] + iIndentMode, iIndentWidth, iTabWidth, bCommaSpace, bTidyParens, bTrimEnd, bAlignComments,
;                 bAlignCaseColon, iMaxBlank); 25/11/2026 00:04 UK   ([ZC-CSSplit] + bSplitColons, bSplitKeepCase, bSplitKeepShort); 22/11/2026 18:20 UK   ([ZC-CSPtrType] + bPtrType); 19/11/2026 08:00 UK   ([ZC-CSCase2] + bCaseOneTogether); 07:30 ([ZC-CSArgsNum] + bArgsNumRight); 07:00 ([ZC-CSCase] #ZC_CS_Pairs 16 + #ZC_CS_PairCase); 06:00 ([ZC-CSArgs] + bAlignArgs, iArgsWidth; [ZC-CSGlobalPfx] + bGlobalPfx, sPfxGlobal)
;  Earlier      : 13/11/2026 UK   ([ZC-AlignEq3] + bAlignPlus, [ZC-BlankGroups] + bBlankComments, bBlankGroups)
;
;  The Code Styler's options (moved here from Common.pb, unchanged), so the IDE and the standalone
;  Code Styler tool (ZC_Tools\ZC_CodeStylerTool.pb) share one copy:
;      Common.pb                         - XIncludeFile of this file, where the block was
;      ZC_Tools\ZC_ToolShim.pbi          - XIncludeFile of this file
; --------------------------------------------------------------------------------------------

; [ZC-CodeStyle] added - Edit > Apply My Code Style options (ZC_CodeStyle.pb), saved in [CodeStyle]
#ZC_CS_Pairs = 16	; [ZC-StylerPairs] the kinds of block with blank line rules (Procedure, If, For ... see sZC_CS_Pair()) [ZC-CSCase] 16 (was 15): + Case
#ZC_CS_PairCase = 15	; [ZC-CSCase] the Case / Default row of the table (its own rules, in ZC_CS_BlankLines())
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
	bPtrType.b		; [ZC-CSPtrType] a *pointer declared without a type gets .Integer there
	bFixWrong.b		; a wrong prefix is swapped
	bKeepShort.b	; one-letter names are left alone
	bUnderscore.b	; my_count -> myCount
	bNewFile.b		; write Name_styled.pb instead of changing the file
	bSpaceOps.b		; [ZC-CodeStyle2] one space either side of = + - ...
	bAlignEq.b		; [ZC-AlignEq] [ZC-AlignEq3] the first = of each line in a paragraph in one column
	bAlignPlus.b	; [ZC-AlignEq3] the + of lines next to each other that start with the same word in columns
	bBlankComments.b	; [ZC-BlankGroups] a blank line before and after comment lines
	bBlankGroups.b	; [ZC-BlankGroups] a blank line between groups of different statements
	bCaseOneTogether.b	; [ZC-CSCase2] one-line Cases (Case 1 : x = 2) stay together, with no blank lines between them
	bSplitColons.b		; [ZC-CSSplit] one statement per line: a line is split at its colons (outside strings and comments)
	bSplitKeepCase.b	; [ZC-CSSplit] ... but a Case / Default with one simple statement stays on its line (Case 1 : x = 2)
	bSplitKeepShort.b	; [ZC-CSSplit] ... and a short block on one line stays (If x : y = 1 : EndIf)
	iIndentMode.i		; [ZC-Format] after the Auto Indent: 0 = as the IDE does it, 1 = tabs, 2 = spaces (iIndentWidth each)
	iIndentWidth.i		; [ZC-Format] spaces per level (iIndentMode 2)
	iTabWidth.i			; [ZC-Format] the IDE's tab width (what one level of its Auto Indent is), set before applying
	bCommaSpace.b		; [ZC-Format] one space after a comma, none before
	bTidyParens.b		; [ZC-Format] no spaces just inside ( ) and [ ]
	bTrimEnd.b			; [ZC-Format] no spaces or tabs at the ends of lines
	bAlignComments.b	; [ZC-Format] the ; comments at the ends of the lines of a paragraph in one column
	bAlignCaseColon.b	; [ZC-Format] the : of one-line Cases next to each other in one column
	iMaxBlank.i			; [ZC-Format] no more than this many blank lines in a row (0 = any number)
	bAlignArgs.b	; [ZC-CSArgs] the arguments of adjacent calls of the same procedure in columns
	bArgsNumRight.b	; [ZC-CSArgsNum] a column of numbers is right-justified (spaces in front, so the commas line up)
	iArgsWidth.i	; [ZC-CSArgs] a run whose code would go past this screen column is left as it is (0 = no limit)
	bGlobalPfx.b	; [ZC-CSGlobalPfx] Global / Threaded names get sPfxGlobal before the type letter (giFolder)
	sPfxGlobal.s	; [ZC-CSGlobalPfx] "g"
	; [ZC-StylerPairs] blank lines round each kind of block (the table is in ZC_CodeStyle.pb, sZC_CS_Pair()),
	; replacing [ZC-CodeStyle2]'s bBlankProcs / bBlankBlocks
	bPairOn.b[#ZC_CS_Pairs]		; the rule is on
	iPairBefore.b[#ZC_CS_Pairs]	; blank lines before the block's first line (0 - 9)
	iPairAfter.b[#ZC_CS_Pairs]	; blank lines after its last line (0 - 9)
EndStructure

Global stZCCS.ZC_CSOpts	; [ZC-CodeStyle]
