; --------------------------------------------------------------------------------------------
;  [ZC-Licence] Copyright (c) 2026 Zeb (github.com/sZebuddi). Written by Zeb & Claude.
;  Part of an unofficial modified PureBasic IDE. Licensed under the GNU GPL v3 -
;  see LICENSE in the project root. Not made or supported by Fantaisie Software.
;  [ZC-Credit] Extra term (GPL v3 s.7b): keep the Zeb & Claude credit - see ZC-NOTICE.txt.
; --------------------------------------------------------------------------------------------
;  [ZC-Tools] New file - added by Zeb & Claude, 2026-11-10
;  Last updated : 22/11/2026 18:20 UK   (version 4 - [ZC-CSPtrType] + PtrType);  13/11/2026 UK   (version 3 - [ZC-AlignEq3] [ZC-BlankGroups] + AlignPlus, BlankComments, BlankGroups)
;
;  The Code Styler's options for the standalone tools that include ..\PureBasicIDE\ZC_CodeStyle.pb
;  (ZC_CodeStylerTool.pb, and ZC_TranslateTool.pb for its tokenizer). Include it after ZC_ToolShim.pbi
;  and before ZC_CodeStyle.pb. They are read from ZC_CodeStyler.prefs (in the PureBasic config folder)
;  once the tool has saved them there, else from the IDE's preferences ([CodeStyle], E-PBIde), else
;  the defaults (ZC_CS_DefaultOpts()).
; --------------------------------------------------------------------------------------------

Declare ZC_CS_PairsPrefs(bSave.i)		; ZC_CodeStyle.pb: the blank line rules into / out of the open preferences

Procedure SavePreferences()					; the Code Styler's options, in their own file next to the IDE's
	If CreatePreferences(PureBasicConfigPath() + "ZC_CodeStyler.prefs")
		PreferenceGroup("CodeStyle")
		WritePreferenceLong  ("Note",			stZCCS\bNote)
		WritePreferenceLong  ("Vars",			stZCCS\bVars)
		WritePreferenceLong  ("Untyped",		stZCCS\bUntyped)
		WritePreferenceLong  ("Dollar",			stZCCS\bDollar)
		WritePreferenceLong  ("Pointers",		stZCCS\bPointers)
		WritePreferenceString("PrefixPtr",		stZCCS\sPfxPtr)
		WritePreferenceLong  ("Structs",		stZCCS\bStructs)
		WritePreferenceString("PrefixStruct",	stZCCS\sPfxStruct)
		WritePreferenceLong  ("Arrays",			stZCCS\bArrays)
		WritePreferenceString("PrefixArray",	stZCCS\sPfxArray)
		WritePreferenceLong  ("Lists",			stZCCS\bLists)
		WritePreferenceString("PrefixList",		stZCCS\sPfxList)
		WritePreferenceLong  ("Maps",			stZCCS\bMaps)
		WritePreferenceString("PrefixMap",		stZCCS\sPfxMap)
		WritePreferenceLong  ("Procs",			stZCCS\bProcs)
		WritePreferenceLong  ("TypeOnce",		stZCCS\bTypeOnce)
		WritePreferenceLong  ("PtrType",		stZCCS\bPtrType)		; [ZC-CSPtrType]
		WritePreferenceLong  ("FixWrong",		stZCCS\bFixWrong)
		WritePreferenceLong  ("KeepShort",		stZCCS\bKeepShort)
		WritePreferenceLong  ("Underscore",		stZCCS\bUnderscore)
		WritePreferenceLong  ("NewFile",		stZCCS\bNewFile)
		WritePreferenceLong  ("SpaceOps",		stZCCS\bSpaceOps)
		WritePreferenceLong  ("AlignEquals",	stZCCS\bAlignEq)		; [ZC-AlignEq]
		WritePreferenceLong  ("AlignPlus",		stZCCS\bAlignPlus)		; [ZC-AlignEq3]
		WritePreferenceLong  ("BlankComments",	stZCCS\bBlankComments)	; [ZC-BlankGroups]
		WritePreferenceLong  ("BlankGroups",	stZCCS\bBlankGroups)	; [ZC-BlankGroups]

		ZC_CS_PairsPrefs(1)				; the blank line rules, with the IDE's key names

		ClosePreferences()
	EndIf

EndProcedure

; the Code Styler's options: its own file once saved there, else the IDE's (E-PBIde keeps them in [CodeStyle]), else the defaults
Procedure ZC_Tool_LoadStylerOpts(sIdePrefs.s)
	Protected sFile.s = PureBasicConfigPath() + "ZC_CodeStyler.prefs"

	If FileSize(sFile) < 0
		sFile = sIdePrefs
	EndIf

	If sFile = "" Or OpenPreferences(sFile) = 0
		ProcedureReturn #False
	EndIf

	PreferenceGroup("CodeStyle")
	stZCCS\bNote		= ReadPreferenceLong  ("Note",			stZCCS\bNote)
	stZCCS\bVars		= ReadPreferenceLong  ("Vars",			stZCCS\bVars)
	stZCCS\bUntyped		= ReadPreferenceLong  ("Untyped",		stZCCS\bUntyped)
	stZCCS\bDollar		= ReadPreferenceLong  ("Dollar",		stZCCS\bDollar)
	stZCCS\bPointers	= ReadPreferenceLong  ("Pointers",		stZCCS\bPointers)
	stZCCS\sPfxPtr		= ReadPreferenceString("PrefixPtr",		stZCCS\sPfxPtr)
	stZCCS\bStructs		= ReadPreferenceLong  ("Structs",		stZCCS\bStructs)
	stZCCS\sPfxStruct	= ReadPreferenceString("PrefixStruct",	stZCCS\sPfxStruct)
	stZCCS\bArrays		= ReadPreferenceLong  ("Arrays",		stZCCS\bArrays)
	stZCCS\sPfxArray	= ReadPreferenceString("PrefixArray",	stZCCS\sPfxArray)
	stZCCS\bLists		= ReadPreferenceLong  ("Lists",			stZCCS\bLists)
	stZCCS\sPfxList		= ReadPreferenceString("PrefixList",	stZCCS\sPfxList)
	stZCCS\bMaps		= ReadPreferenceLong  ("Maps",			stZCCS\bMaps)
	stZCCS\sPfxMap		= ReadPreferenceString("PrefixMap",		stZCCS\sPfxMap)
	stZCCS\bProcs		= ReadPreferenceLong  ("Procs",			stZCCS\bProcs)
	stZCCS\bTypeOnce	= ReadPreferenceLong  ("TypeOnce",		stZCCS\bTypeOnce)
	stZCCS\bPtrType		= ReadPreferenceLong  ("PtrType",		stZCCS\bPtrType)		; [ZC-CSPtrType]
	stZCCS\bFixWrong	= ReadPreferenceLong  ("FixWrong",		stZCCS\bFixWrong)
	stZCCS\bKeepShort	= ReadPreferenceLong  ("KeepShort",		stZCCS\bKeepShort)
	stZCCS\bUnderscore	= ReadPreferenceLong  ("Underscore",	stZCCS\bUnderscore)
	stZCCS\bNewFile		= ReadPreferenceLong  ("NewFile",		stZCCS\bNewFile)
	stZCCS\bSpaceOps	= ReadPreferenceLong  ("SpaceOps",		stZCCS\bSpaceOps)
	stZCCS\bAlignEq		= ReadPreferenceLong  ("AlignEquals",	stZCCS\bAlignEq)	; [ZC-AlignEq]
	stZCCS\bAlignPlus		= ReadPreferenceLong  ("AlignPlus",		stZCCS\bAlignPlus)		; [ZC-AlignEq3]
	stZCCS\bBlankComments	= ReadPreferenceLong  ("BlankComments",	stZCCS\bBlankComments)	; [ZC-BlankGroups]
	stZCCS\bBlankGroups	= ReadPreferenceLong  ("BlankGroups",	stZCCS\bBlankGroups)	; [ZC-BlankGroups]

	ZC_CS_PairsPrefs(0)				; the blank line rules, with the IDE's key names

	ClosePreferences()
	ProcedureReturn #True
EndProcedure
