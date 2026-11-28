; --------------------------------------------------------------------------------------------
;  [ZC-Licence] Copyright (c) 2026 Zeb (github.com/sZebuddi). Written by Zeb & Claude.
;  Part of an unofficial modified PureBasic IDE. Licensed under the GNU GPL v3 -
;  see LICENSE in the project root. Not made or supported by Fantaisie Software.
;  [ZC-Credit] Extra term (GPL v3 s.7b): keep the Zeb & Claude credit - see ZC-NOTICE.txt.
; --------------------------------------------------------------------------------------------
;  [ZC-FreeCheck] New file - added by Zeb & Claude, 2026-11-13
;  Last updated : 14/11/2026 11:00 UK   (version 8 - [ZC-VerTitle] its version in the title)
;                                  ([ZC-GIMapGuard] "If Not FindMapElement(m(), key)" counts as a made-once guard;
;                                  [ZC-GIIncPath] IncludePath "" resets the include folder;
;                                  [ZC-GISort] click a column title: sorted by it, again: the other way;
;                                  [ZC-GIFit] the count line has its own row (XML), the window 150 px wider)
;                                  (version 7 - [ZC-GIProgress] the window opens first, a progress bar while it
;                                  looks; a project's files' includes are looked at too; "y = a\b[i]\c" kept whole)
;                                  (version 6 - [ZC-GIFollow] follows a handle handed on (y = x), freed through
;                                  another path (same \field), returned by its procedure, kept in a Static; registry
;                                  keys: the right @ argument. v5: amber "lives until End"; v4: renamed from Free Check)
;
;  ZC_GarbageInspector - lists everything the source makes that has to be freed again (NewList, NewMap, Dim,
;  AllocateMemory, CreateImage, LoadFont, ReadFile, CreateRegularExpression, ... and the usual API
;  handles: brushes, DCs, hooks, handles, registry keys), and whether the source frees it anywhere.
;  It reads the text, it doesn't run anything: a free made some other way (a macro, a procedure that
;  frees what it is handed) shows as "not freed" - check those by eye.
;  [ZC-FreeCheck3] Put a comment with [Freed] on such a line (e.g. "; [Freed] by FreeAll()"): it shows green then.
;  [ZC-GIAmber] Amber = not freed, but it lives until End and doesn't pile up: a global / Static list, map or array,
;  a numbered object (#Image, 5 - made again it replaces the old one), anything made in the main code (not in a
;  procedure), or made inside an "If x = 0" / "If Not x" guard on the variable it is kept in (so made once).
;  Red is left for the real suspects: made in a procedure, kept in a variable with no guard, or not kept, and never freed.
;  [ZC-GIFollow] Also followed, in the same procedure: "y = x" (x handed on to y, and y is freed: green), a free through
;  another path to the same field (FreeMutex(*This\StackMutex) for WinPipe_Data()\StackMutex: green, "probably"),
;  ProcedureReturn x (handed to the caller: amber) and x in a Static (lives until End: amber).
;
;  Tools > Configure Tools > New:
;      Command line   : ZC_GarbageInspector.exe    (in the PureBasic folder's ZC_Tools)
;      Arguments      : "%TEMPFILE" "%FILE"
;      Name           : Garbage Inspector
;      Event to trigger the tool : Menu Or Shortcut
;      [ ] Wait until tool quits      (it stays open beside the editor)
;      Reload Source : off
;
;  Looks at the project's .pb / .pbi files when a project is open, else at the source and the files
;  it includes (XIncludeFile / IncludeFile, also through #PB_Compiler_FilePath and IncludePath).
;  Double-click a line: the IDE shows it. Refresh (F5): looks again (Windows: at the editor as it is now).
;  [ZC-GarbageInspector] Save log...: everything found (not only what the list shows) into a text file,
;  by default <source>_GarbageInspector.log beside the source.
; --------------------------------------------------------------------------------------------

XIncludeFile #PB_Compiler_FilePath + "ZC_ToolShim.pbi"

Runtime Enumeration 1		; after #WINDOW_Main (0)
	#WINDOW_FreeCheck
EndEnumeration

Runtime Enumeration 1
	#GadFCList
	#GadFCOnly
	#GadFCInfo
	#GadFCLog		; [ZC-GarbageInspector] Save log...
	#GadFCRefresh
	#GadFCClose
	#GadFCHideEnd	; [ZC-GIAmber] Hide what lives until End
	#GadFCProgress	; [ZC-GIProgress] how far the look has got
EndEnumeration

Enumeration 1				; menu events (keyboard shortcuts)
	#MenuFCClose
	#MenuFCRefresh
EndEnumeration

; how a rule finds what was made
Enumeration
	#ZC_FC_ById				; an object number as argument iIdArg (or #PB_Any: then the result is kept)
	#ZC_FC_ByResult			; the result is kept (AllocateMemory, the API handles)
	#ZC_FC_ByAt				; the handle comes back through an @variable argument (registry keys)
	#ZC_FC_NoArg			; one at a time, freed without an argument (OpenPreferences)
	#ZC_FC_Container		; NewList, NewMap, Dim
EndEnumeration

; what the line found is
Enumeration
	#ZC_FC_Freed
	#ZC_FC_NotFreed
	#ZC_FC_Local			; a local list / map / array: freed when the procedure ends
	#ZC_FC_NotKept			; #PB_Any or a handle, but the result isn't kept: it can't be freed
	#ZC_FC_UntilEnd			; [ZC-GIAmber] not freed, but made once / replaced: lives until End (amber)
EndEnumeration

Structure ZC_FCRule
	sCreate.s				; lower case, the "(" not included
	sFree.s					; lower case
	iMode.i
	iIdArg.i				; #ZC_FC_ById: which argument is the object number
	iFreeArg.i				; which argument of the free names it
	sNeeds.s				; lower case text the line must have too ("" = none)
EndStructure

Structure ZC_FCFound
	sFile.s
	iLine.i					; 1 based
	sCreate.s				; as it is in the source
	sWhat.s					; the variable / number / name it is kept in
	sState.s
	iState.i
EndStructure

Global Dim aZCFCRule.ZC_FCRule(64)
Global iZCFCRules.i
Global Dim iZCFCUniq.i(64)					; one rule for each free name (its index in aZCFCRule())
Global iZCFCUniqs.i
Global NewList stZCFCFound.ZC_FCFound()
Global NewList sZCFCFiles.s()				; the files looked at
Global NewMap sZCFCFree.s()					; "free:target" -> where it is freed ("file line")
Global NewMap iZCFCSeen.i()					; files already added (lower case)
Global iZCFCDialog.i, iZCFCXml.i, iZCFCWin.i
Global bZCFCMarked.b							; [ZC-FreeCheck3] the line being looked at has a [Freed] comment
Global Dim sZCFCIf.s(32)					; [ZC-GIAmber] the If conditions the line is inside (lower case, no spaces), 1 based
Global iZCFCIfs.i							; [ZC-GIAmber] how many of them
Global sZCFCLineIf.s						; [ZC-GIAmber] a one-line If ... : EndIf on the line being looked at: its condition
Global NewMap sZCFCAlias.s()				; [ZC-GIFollow] "proc:x" -> y, for "y = x" in that procedure (one file at a time)
Global NewMap iZCFCRet.i()					; [ZC-GIFollow] "proc:x" for "ProcedureReturn x"
Global NewMap iZCFCStatic.i()				; [ZC-GIFollow] "proc:x" for "Static x"
Global iZCFCHow.i							; [ZC-GIFollow] the state sZC_FC_Follow() found
Global bZCFCQuit.b							; [ZC-GIProgress] the window was closed while it was looking

#ZC_FC_RedText		= $5050EB				; RGB(235, 80, 80): not freed - readable light and dark
#ZC_FC_GreenText	= $4BB43C				; [ZC-FreeCheck2] RGB(60, 180, 75): freed, or local - nothing to do
#ZC_FC_AmberText	= $28A0E6				; [ZC-GIAmber] RGB(230, 160, 40): lives until End - readable light and dark
#ZC_GI_Version$		= "8"					; [ZC-VerTitle] Garbage Inspector's version (+ 1 each change), shown in its title
#ZC_FC_EventSort	= #PB_Event_FirstCustomValue	; [ZC-GISort] a column title was clicked (EventData() = the column)

Global iZCFCSortCol.i = -1					; [ZC-GISort] the column the list is sorted by (-1 = as it was found)
Global bZCFCSortDown.b						; [ZC-GISort] #True = the other way (Z..A, 9..1)

; --------------------------------------------------------------------------------------------
; The rules: what makes something, and what frees it
; --------------------------------------------------------------------------------------------

Procedure ZC_FC_AddRule(sCreate.s, sFree.s, iMode.i, iIdArg.i = 1, iFreeArg.i = 1, sNeeds.s = "")

	If iZCFCRules > ArraySize(aZCFCRule())
		ReDim aZCFCRule(iZCFCRules + 32)
	EndIf

	aZCFCRule(iZCFCRules)\sCreate	= LCase(sCreate)
	aZCFCRule(iZCFCRules)\sFree		= LCase(sFree)
	aZCFCRule(iZCFCRules)\iMode		= iMode
	aZCFCRule(iZCFCRules)\iIdArg	= iIdArg
	aZCFCRule(iZCFCRules)\iFreeArg	= iFreeArg
	aZCFCRule(iZCFCRules)\sNeeds	= LCase(sNeeds)
	iZCFCRules + 1
EndProcedure

Procedure ZC_FC_Rules()
	Protected iRule.i, iOther.i, bNew.b

	; PureBasic objects: a number or #PB_Any
	ZC_FC_AddRule("CreateImage",				"FreeImage",				#ZC_FC_ById)
	ZC_FC_AddRule("LoadImage",					"FreeImage",				#ZC_FC_ById)
	ZC_FC_AddRule("CatchImage",					"FreeImage",				#ZC_FC_ById)
	ZC_FC_AddRule("CopyImage",					"FreeImage",				#ZC_FC_ById,		2)
	ZC_FC_AddRule("GrabImage",					"FreeImage",				#ZC_FC_ById,		2)
	ZC_FC_AddRule("LoadFont",					"FreeFont",					#ZC_FC_ById)
	ZC_FC_AddRule("CreateFile",					"CloseFile",				#ZC_FC_ById)
	ZC_FC_AddRule("OpenFile",					"CloseFile",				#ZC_FC_ById)
	ZC_FC_AddRule("ReadFile",					"CloseFile",				#ZC_FC_ById)
	ZC_FC_AddRule("CreateRegularExpression",	"FreeRegularExpression",	#ZC_FC_ById)
	ZC_FC_AddRule("CreateJSON",					"FreeJSON",					#ZC_FC_ById)
	ZC_FC_AddRule("ParseJSON",					"FreeJSON",					#ZC_FC_ById)
	ZC_FC_AddRule("LoadJSON",					"FreeJSON",					#ZC_FC_ById)
	ZC_FC_AddRule("CatchJSON",					"FreeJSON",					#ZC_FC_ById)
	ZC_FC_AddRule("CreateXML",					"FreeXML",					#ZC_FC_ById)
	ZC_FC_AddRule("LoadXML",					"FreeXML",					#ZC_FC_ById)
	ZC_FC_AddRule("ParseXML",					"FreeXML",					#ZC_FC_ById)
	ZC_FC_AddRule("CatchXML",					"FreeXML",					#ZC_FC_ById)
	ZC_FC_AddRule("CreateDialog",				"FreeDialog",				#ZC_FC_ById)
	ZC_FC_AddRule("OpenDatabase",				"CloseDatabase",			#ZC_FC_ById)
	ZC_FC_AddRule("OpenLibrary",				"CloseLibrary",				#ZC_FC_ById)
	ZC_FC_AddRule("ExamineDirectory",			"FinishDirectory",			#ZC_FC_ById)
	ZC_FC_AddRule("CreatePack",					"ClosePack",				#ZC_FC_ById)
	ZC_FC_AddRule("OpenPack",					"ClosePack",				#ZC_FC_ById)
	ZC_FC_AddRule("CreateNetworkServer",		"CloseNetworkServer",		#ZC_FC_ById)
	ZC_FC_AddRule("CreateSprite",				"FreeSprite",				#ZC_FC_ById)
	ZC_FC_AddRule("LoadSprite",					"FreeSprite",				#ZC_FC_ById)
	ZC_FC_AddRule("CatchSprite",				"FreeSprite",				#ZC_FC_ById)
	ZC_FC_AddRule("CopySprite",					"FreeSprite",				#ZC_FC_ById,		2)
	ZC_FC_AddRule("LoadSound",					"FreeSound",				#ZC_FC_ById)
	ZC_FC_AddRule("CatchSound",					"FreeSound",				#ZC_FC_ById)
	ZC_FC_AddRule("LoadMovie",					"FreeMovie",				#ZC_FC_ById)

	; PureBasic: the result is the object
	ZC_FC_AddRule("AllocateMemory",				"FreeMemory",				#ZC_FC_ByResult)
	ZC_FC_AddRule("AllocateStructure",			"FreeStructure",			#ZC_FC_ByResult)
	ZC_FC_AddRule("CreateMutex",				"FreeMutex",				#ZC_FC_ByResult)
	ZC_FC_AddRule("CreateSemaphore",			"FreeSemaphore",			#ZC_FC_ByResult)
	ZC_FC_AddRule("OpenNetworkConnection",		"CloseNetworkConnection",	#ZC_FC_ByResult)
	ZC_FC_AddRule("RunProgram",					"CloseProgram",				#ZC_FC_ByResult,	1,	1,	"#PB_Program_Open")

	; PureBasic: one at a time
	ZC_FC_AddRule("OpenPreferences",			"ClosePreferences",			#ZC_FC_NoArg)
	ZC_FC_AddRule("CreatePreferences",			"ClosePreferences",			#ZC_FC_NoArg)
	ZC_FC_AddRule("OpenCryptRandom",			"CloseCryptRandom",			#ZC_FC_NoArg)

	; Windows API handles
	ZC_FC_AddRule("CreateSolidBrush_",			"DeleteObject_",			#ZC_FC_ByResult)
	ZC_FC_AddRule("CreatePatternBrush_",		"DeleteObject_",			#ZC_FC_ByResult)
	ZC_FC_AddRule("CreatePen_",					"DeleteObject_",			#ZC_FC_ByResult)
	ZC_FC_AddRule("CreateFont_",				"DeleteObject_",			#ZC_FC_ByResult)
	ZC_FC_AddRule("CreateFontIndirect_",		"DeleteObject_",			#ZC_FC_ByResult)
	ZC_FC_AddRule("CreateBitmap_",				"DeleteObject_",			#ZC_FC_ByResult)
	ZC_FC_AddRule("CreateCompatibleBitmap_",	"DeleteObject_",			#ZC_FC_ByResult)
	ZC_FC_AddRule("CreateDIBSection_",			"DeleteObject_",			#ZC_FC_ByResult)
	ZC_FC_AddRule("CreateRectRgn_",				"DeleteObject_",			#ZC_FC_ByResult)
	ZC_FC_AddRule("CreateCompatibleDC_",		"DeleteDC_",				#ZC_FC_ByResult)
	ZC_FC_AddRule("GetDC_",						"ReleaseDC_",				#ZC_FC_ByResult,	1,	2)
	ZC_FC_AddRule("GetWindowDC_",				"ReleaseDC_",				#ZC_FC_ByResult,	1,	2)
	ZC_FC_AddRule("SetWindowsHookEx_",			"UnhookWindowsHookEx_",		#ZC_FC_ByResult)
	ZC_FC_AddRule("OpenProcess_",				"CloseHandle_",				#ZC_FC_ByResult)
	ZC_FC_AddRule("OpenThread_",				"CloseHandle_",				#ZC_FC_ByResult)
	ZC_FC_AddRule("CreateEvent_",				"CloseHandle_",				#ZC_FC_ByResult)
	ZC_FC_AddRule("CreateMutex_",				"CloseHandle_",				#ZC_FC_ByResult)
	ZC_FC_AddRule("CreateFile_",				"CloseHandle_",				#ZC_FC_ByResult)
	ZC_FC_AddRule("CreateThread_",				"CloseHandle_",				#ZC_FC_ByResult)
	ZC_FC_AddRule("CreateFileMapping_",			"CloseHandle_",				#ZC_FC_ByResult)
	ZC_FC_AddRule("CreateToolhelp32Snapshot_",	"CloseHandle_",				#ZC_FC_ByResult)
	ZC_FC_AddRule("MapViewOfFile_",				"UnmapViewOfFile_",			#ZC_FC_ByResult)
	ZC_FC_AddRule("LoadLibrary_",				"FreeLibrary_",				#ZC_FC_ByResult)
	ZC_FC_AddRule("GlobalAlloc_",				"GlobalFree_",				#ZC_FC_ByResult)
	ZC_FC_AddRule("LocalAlloc_",				"LocalFree_",				#ZC_FC_ByResult)
	ZC_FC_AddRule("HeapAlloc_",					"HeapFree_",				#ZC_FC_ByResult,	1,	3)
	ZC_FC_AddRule("VirtualAlloc_",				"VirtualFree_",				#ZC_FC_ByResult)
	ZC_FC_AddRule("CoTaskMemAlloc_",			"CoTaskMemFree_",			#ZC_FC_ByResult)
	ZC_FC_AddRule("RegOpenKeyEx_",				"RegCloseKey_",				#ZC_FC_ByAt,		5)		; [ZC-GIFollow] the key is the 5th argument
	ZC_FC_AddRule("RegCreateKeyEx_",			"RegCloseKey_",				#ZC_FC_ByAt,		8)		; [ZC-GIFollow] the 8th (the last @ is the disposition)

	; lists, maps, arrays
	ZC_FC_AddRule("NewList",					"FreeList",					#ZC_FC_Container)
	ZC_FC_AddRule("NewMap",						"FreeMap",					#ZC_FC_Container)
	ZC_FC_AddRule("Dim",						"FreeArray",				#ZC_FC_Container)

	; each free name once, for ZC_FC_ScanFrees()
	For iRule = 0 To iZCFCRules - 1
		bNew = #True

		For iOther = 0 To iZCFCUniqs - 1

			If aZCFCRule(iZCFCUniq(iOther))\sFree = aZCFCRule(iRule)\sFree
				bNew = #False
				Break
			EndIf

		Next

		If bNew

			If iZCFCUniqs > ArraySize(iZCFCUniq())
				ReDim iZCFCUniq(iZCFCUniqs + 32)
			EndIf

			iZCFCUniq(iZCFCUniqs) = iRule
			iZCFCUniqs + 1
		EndIf

	Next

EndProcedure

; --------------------------------------------------------------------------------------------
; Reading the code
; --------------------------------------------------------------------------------------------

; a letter, digit or _ (a part of a name)
Procedure.b bZC_FC_NameChar(sChar.s)
	Protected iChar.i = Asc(sChar)

	ProcedureReturn Bool((iChar >= 'a' And iChar <= 'z') Or (iChar >= 'A' And iChar <= 'Z') Or (iChar >= '0' And iChar <= '9') Or iChar = '_')
EndProcedure

; the line without its comment, strings emptied ("" stays, so the arguments keep their places)
Procedure.s sZC_FC_Clean(sLine.s)
	Protected iPos.i, iLen.i = Len(sLine), sChar.s, sOut.s, bEscape.b

	iPos = 1

	While iPos <= iLen
		sChar = Mid(sLine, iPos, 1)

		Select sChar

			Case ";"
				Break

			Case #DQUOTE$
				bEscape = Bool(iPos > 1 And Mid(sLine, iPos - 1, 1) = "~")
				sOut + #DQUOTE$ + #DQUOTE$
				iPos + 1

				While iPos <= iLen

					If bEscape And Mid(sLine, iPos, 1) = "\"
						iPos + 2
						Continue
					EndIf

					If Mid(sLine, iPos, 1) = #DQUOTE$
						Break
					EndIf

					iPos + 1
				Wend

			Case "'"
				sOut + "0"
				iPos + 1

				While iPos <= iLen And Mid(sLine, iPos, 1) <> "'"
					iPos + 1
				Wend

			Default
				sOut + sChar

		EndSelect

		iPos + 1
	Wend

	ProcedureReturn sOut
EndProcedure

; where "name(" starts in sLow (lower case) from iFrom, as a whole name; 0 = not there
Procedure.i iZC_FC_FindCall(sLow.s, sName.s, iFrom.i)
	Protected iPos.i = iFrom

	Repeat
		iPos = FindString(sLow, sName + "(", iPos)

		If iPos = 0
			ProcedureReturn 0
		EndIf

		If iPos = 1 Or (bZC_FC_NameChar(Mid(sLow, iPos - 1, 1)) = #False And Mid(sLow, iPos - 1, 1) <> "\" And Mid(sLow, iPos - 1, 1) <> ".")
			ProcedureReturn iPos
		EndIf

		iPos + 1
	ForEver
EndProcedure

; the text between the "(" at iOpen and its ")" (to the line end when it isn't closed)
Procedure.s sZC_FC_Args(sCode.s, iOpen.i)
	Protected iPos.i, iDepth.i, sChar.s

	For iPos = iOpen + 1 To Len(sCode)
		sChar = Mid(sCode, iPos, 1)

		If sChar = "("
			iDepth + 1
		ElseIf sChar = ")"

			If iDepth = 0
				ProcedureReturn Mid(sCode, iOpen + 1, iPos - iOpen - 1)
			EndIf

			iDepth - 1
		EndIf

	Next

	ProcedureReturn Mid(sCode, iOpen + 1)
EndProcedure

; argument iNth (1 based) of an argument text, trimmed; "" = not there
Procedure.s sZC_FC_Arg(sArgs.s, iNth.i)
	Protected iPos.i, iDepth.i, iCount.i = 1, iStart.i = 1, sChar.s

	For iPos = 1 To Len(sArgs)
		sChar = Mid(sArgs, iPos, 1)

		If sChar = "("
			iDepth + 1
		ElseIf sChar = ")"
			iDepth - 1
		ElseIf sChar = "," And iDepth = 0

			If iCount = iNth
				ProcedureReturn Trim(Trim(Mid(sArgs, iStart, iPos - iStart)), #TAB$)
			EndIf

			iCount + 1
			iStart = iPos + 1
		EndIf

	Next

	If iCount = iNth
		ProcedureReturn Trim(Trim(Mid(sArgs, iStart)), #TAB$)
	EndIf

	ProcedureReturn ""
EndProcedure

; a name as the free will name it: lower case, no spaces, no "()" at the end, no .type
Procedure.s sZC_FC_Norm(sName.s)
	Protected iPos.i, iDot.i, iFrom.i

	sName = LCase(RemoveString(RemoveString(sName, " "), #TAB$))

	If Right(sName, 2) = "()"
		sName = Left(sName, Len(sName) - 2)
	EndIf

	; the .type: after the last "\" (a structure field keeps its path), and not inside ( )
	For iPos = Len(sName) To 1 Step -1

		If Mid(sName, iPos, 1) = "\"
			iFrom = iPos
			Break
		EndIf

	Next

	iDot = FindString(sName, ".", iFrom + 1)

	If iDot And FindString(Left(sName, iDot), "(") = 0
		iPos = FindString(sName, "(", iDot)

		If iPos
			sName = Left(sName, iDot - 1) + Mid(sName, iPos)
		Else
			sName = Left(sName, iDot - 1)
		EndIf

	EndIf

	ProcedureReturn sName
EndProcedure

; the variable the call at iPos is kept in (x = Call(...) in this statement); "" = none
Procedure.s sZC_FC_Assigned(sCode.s, iPos.i)
	Protected sBefore.s, iStart.i, iEnd.i, iDepth.i, sChar.s

	sBefore = Left(sCode, iPos - 1)

	; this statement only: from the last ":" that isn't part of "::"
	For iStart = Len(sBefore) To 1 Step -1

		If Mid(sBefore, iStart, 1) = ":"

			If Mid(sBefore, iStart - 1, 1) = ":" Or Mid(sBefore, iStart + 1, 1) = ":"
				iStart - 1
				Continue
			EndIf

			sBefore = Mid(sBefore, iStart + 1)
			Break
		EndIf

	Next

	sBefore = RTrim(RTrim(RTrim(sBefore), #TAB$))

	If Right(sBefore, 1) <> "=" Or FindString("<>!=", Mid(sBefore, Len(sBefore) - 1, 1))
		ProcedureReturn ""
	EndIf

	sBefore	= RTrim(RTrim(RTrim(Left(sBefore, Len(sBefore) - 1)), #TAB$))
	iEnd	= Len(sBefore)
	iStart	= iEnd

	; back over the name: letters, digits, _ * \ . $ and an index in ( )
	While iStart >= 1
		sChar = Mid(sBefore, iStart, 1)

		If sChar = ")" Or sChar = "]"					; [ZC-GIProgress] + "]": an array field a\b[i]\c
			iDepth + 1
		ElseIf sChar = "(" Or sChar = "["
			iDepth - 1

			If iDepth < 0
				Break
			EndIf

		ElseIf iDepth = 0 And bZC_FC_NameChar(sChar) = #False And FindString("*\.$", sChar) = 0
			Break
		EndIf

		iStart - 1
	Wend

	ProcedureReturn Mid(sBefore, iStart + 1, iEnd - iStart)
EndProcedure

; the first word of a statement, lower case
Procedure.s sZC_FC_FirstWord(sCode.s)
	Protected iPos.i

	sCode = LCase(Trim(Trim(sCode), #TAB$))

	For iPos = 1 To Len(sCode)

		If bZC_FC_NameChar(Mid(sCode, iPos, 1)) = #False
			ProcedureReturn Left(sCode, iPos - 1)
		EndIf

	Next

	ProcedureReturn sCode
EndProcedure

; [ZC-GIAmber] sName in sText as a whole name (not part of a longer name, a field "a\x" or "*x"); both lower case
Procedure.b bZC_FC_HasName(sText.s, sName.s)
	Protected iPos.i = 1, sBefore.s, sAfter.s

	If sName = ""
		ProcedureReturn #False
	EndIf

	Repeat
		iPos = FindString(sText, sName, iPos)

		If iPos = 0
			ProcedureReturn #False
		EndIf

		sBefore	= ""
		sAfter	= Mid(sText, iPos + Len(sName), 1)

		If iPos > 1
			sBefore = Mid(sText, iPos - 1, 1)
		EndIf

		If iPos = 1 Or (bZC_FC_NameChar(sBefore) = #False And sBefore <> "\" And sBefore <> "*")

			If sAfter = "" Or (bZC_FC_NameChar(sAfter) = #False And sAfter <> "\")
				ProcedureReturn #True
			EndIf

		EndIf

		iPos + 1
	ForEver

EndProcedure

; [ZC-GIAmber] the condition of an If / ElseIf statement: lower case, no spaces or tabs, up to a ":" that isn't "::"
Procedure.s sZC_FC_IfCond(sCode.s)
	Protected iPos.i, sLow.s

	sLow = LCase(Trim(Trim(sCode), #TAB$))
	iPos = FindString(sLow, "if")				; "if" or the "if" of "elseif": the word was checked by the caller
	sLow = Mid(sLow, iPos + 2)

	For iPos = 1 To Len(sLow)

		If Mid(sLow, iPos, 1) = ":" And Mid(sLow, iPos + 1, 1) <> ":" And Mid(sLow, iPos - 1, 1) <> ":"
			sLow = Left(sLow, iPos - 1)
			Break
		EndIf

	Next

	ProcedureReturn RemoveString(RemoveString(sLow, " "), #TAB$)
EndProcedure

; [ZC-GIAmber] the text sLeft ends with sName, or with "sName)" (IsImage(x), x\h ...): what the test just after it is about
Procedure.b bZC_FC_EndsWith(sLeft.s, sName.s)
	Protected iLen.i = Len(sName)

	If sLeft = sName
		ProcedureReturn #True
	EndIf

	If Len(sLeft) > iLen And Right(sLeft, iLen) = sName And bZC_FC_NameChar(Mid(sLeft, Len(sLeft) - iLen, 1)) = #False
		ProcedureReturn #True
	EndIf

	ProcedureReturn Bool(Right(sLeft, iLen + 1) = sName + ")")
EndProcedure

; [ZC-GIAmber] the condition (from sZC_FC_IfCond()) tests that sName is still 0: x = 0, x = #Null / #False, Not x, Not IsImage(x), IsImage(x) = 0
Procedure.b bZC_FC_ZeroTest(sCond.s, sName.s)
	Protected iPos.i, sBefore.s, sRest.s, iOpen.i, sMap.s		; [ZC-GIMapGuard] sMap

	sName = sZC_FC_Norm(sName)

	; [ZC-GIMapGuard] a map element, made once per key: If Not FindMapElement(m(), key) / If FindMapElement(m(), key) = 0
	iOpen = FindString(sName, "(")

	If iOpen > 1
		sMap = Left(sName, iOpen - 1) + "()"

		If FindString(sCond, "notfindmapelement(" + sMap)
			ProcedureReturn #True
		EndIf

		iPos = FindString(sCond, "findmapelement(" + sMap)

		If iPos And FindString(sCond, ")=0", iPos)
			ProcedureReturn #True
		EndIf

	EndIf

	If bZC_FC_HasName(sCond, sName) = #False
		ProcedureReturn #False
	EndIf

	; x = 0 / x = #Null / x = #False ("=0" that isn't "<=0", ">=0", "!=0", "=0.5" or "=05")
	iPos = 1

	Repeat
		iPos = FindString(sCond, "=", iPos)

		If iPos = 0
			Break
		EndIf

		sBefore	= ""
		sRest	= Mid(sCond, iPos + 1)

		If iPos > 1
			sBefore = Mid(sCond, iPos - 1, 1)
		EndIf

		If iPos > 1 And sBefore <> "<" And sBefore <> ">" And sBefore <> "!" And bZC_FC_EndsWith(Left(sCond, iPos - 1), sName)

			If Left(sRest, 5) = "#null" Or Left(sRest, 6) = "#false"
				ProcedureReturn #True
			EndIf

			If Left(sRest, 1) = "0" And bZC_FC_NameChar(Mid(sRest, 2, 1)) = #False And Mid(sRest, 2, 1) <> "."
				ProcedureReturn #True
			EndIf

		EndIf

		iPos + 1
	ForEver

	; Not x / Not IsImage(x) (spaces are gone: "not" as a word means nothing, or And / Or, just before it)
	iPos = 1

	Repeat
		iPos = FindString(sCond, "not", iPos)

		If iPos = 0
			Break
		EndIf

		sBefore = ""

		If iPos > 3
			sBefore = Mid(sCond, iPos - 3, 3)
		ElseIf iPos > 1
			sBefore = Left(sCond, iPos - 1)
		EndIf

		If sBefore = "" Or bZC_FC_NameChar(Right(sBefore, 1)) = #False Or sBefore = "and" Or Right(sBefore, 2) = "or"
			sRest = Mid(sCond, iPos + 3)

			If Left(sRest, Len(sName)) = sName And bZC_FC_NameChar(Mid(sRest, Len(sName) + 1, 1)) = #False And Mid(sRest, Len(sName) + 1, 1) <> "\"
				ProcedureReturn #True
			EndIf

			iOpen = FindString(sRest, "(")

			If iOpen And Mid(sRest, iOpen + 1, Len(sName) + 1) = sName + ")"
				ProcedureReturn #True
			EndIf

		EndIf

		iPos + 1
	ForEver

	ProcedureReturn #False
EndProcedure

; [ZC-GIAmber] the line is inside an If (or a one-line If) that tests the variable sName is still 0: so it is made once
Procedure.b bZC_FC_Guarded(sName.s)
	Protected iIf.i

	If sName = "" Or sName = "-"
		ProcedureReturn #False
	EndIf

	If sZCFCLineIf <> "" And bZC_FC_ZeroTest(sZCFCLineIf, sName)
		ProcedureReturn #True
	EndIf

	For iIf = 1 To iZCFCIfs

		If bZC_FC_ZeroTest(sZCFCIf(iIf), sName)
			ProcedureReturn #True
		EndIf

	Next

	ProcedureReturn #False
EndProcedure

; [ZC-GIAmber] why something not freed still lives until End (amber); "" = it doesn't: a real suspect (red)
Procedure.s sZC_FC_UntilEnd(iRule.i, sId.s, sTarget.s, bInProc.b)
	Protected sFirst.s = Left(sId, 1)

	If aZCFCRule(iRule)\iMode = #ZC_FC_ById And sId <> "" And LCase(sId) <> "#pb_any" And (sFirst = "#" Or (sFirst >= "0" And sFirst <= "9"))
		ProcedureReturn "lives until End (numbered: made again, it replaces the old one)"
	EndIf

	If bInProc = #False
		ProcedureReturn "lives until End (main code: made once)"
	EndIf

	If bZC_FC_Guarded(sTarget)
		ProcedureReturn "lives until End (made once: inside an If " + sZC_FC_Norm(sTarget) + " = 0 guard)"
	EndIf

	ProcedureReturn ""
EndProcedure

; the text in lines (LF only), into aLine(1..n); returns n
Procedure.i iZC_FC_Split(sText.s, Array aLine.s(1))
	Protected iCount.i, iStart.i = 1, iPos.i

	ReDim aLine(CountString(sText, #LF$) + 1)

	Repeat
		iPos = FindString(sText, #LF$, iStart)
		iCount + 1

		If iPos = 0
			aLine(iCount) = Mid(sText, iStart)
			Break
		EndIf

		aLine(iCount) = Mid(sText, iStart, iPos - iStart)
		iStart = iPos + 1
	ForEver

	ProcedureReturn iCount
EndProcedure

; --------------------------------------------------------------------------------------------
; The files
; --------------------------------------------------------------------------------------------

; the source the tool was started for, as it is in the editor now (Windows: read from the IDE's editor), else as it came in
Procedure.s sZC_FC_LiveText()
	Protected sText.s = sZC_Tool_SciText()

	CompilerIf #PB_Compiler_OS = #PB_OS_Windows
		Protected iLength.i, sLive.s

		If hZCToolSci And IsWindow_(hZCToolSci)
			iLength = SendMessage_(hZCToolSci, #WM_GETTEXTLENGTH, 0, 0)

			If iLength > 0
				sLive = Space(iLength + 1)
				SendMessage_(hZCToolSci, #WM_GETTEXT, iLength + 1, @sLive)
				sLive = PeekS(@sLive)

				If sLive <> ""
					sText = sLive
				EndIf

			EndIf

		EndIf

	CompilerEndIf

	ProcedureReturn sText
EndProcedure

Procedure.b bZC_FC_IsToolFile(sFile.s)
	ProcedureReturn Bool((sFile = "" And sZCToolFile = "") Or (sFile <> "" And bZC_Tool_SameFile(sFile, sZCToolFile)))
EndProcedure

Procedure.s sZC_FC_FileText(sFile.s)

	If bZC_FC_IsToolFile(sFile)
		ProcedureReturn sZC_FC_LiveText()
	EndIf

	ProcedureReturn sZC_Tool_ReadText(sFile)
EndProcedure

; an include line's file name: the "..." parts, #PB_Compiler_FilePath, #PS$ / #Separator joined; "" = can't tell
Procedure.s sZC_FC_IncludeName(sLine.s, sDir.s, sBase.s)
	Protected iPos.i, iEnd.i, sPart.s, sName.s, iCount.i, iField.i, sRest.s

	sLine = Trim(ReplaceString(sLine, #TAB$, " "))
	iPos = FindString(sLine, " ")

	If iPos = 0
		ProcedureReturn ""
	EndIf

	sRest = Mid(sLine, iPos + 1)
	iPos = 1

	; cut the comment off (a ; outside "...")
	While iPos <= Len(sRest)

		If Mid(sRest, iPos, 1) = #DQUOTE$
			iEnd = FindString(sRest, #DQUOTE$, iPos + 1)

			If iEnd = 0
				Break
			EndIf

			iPos = iEnd
		ElseIf Mid(sRest, iPos, 1) = ";"
			sRest = Left(sRest, iPos - 1)
			Break
		EndIf

		iPos + 1
	Wend

	iCount = CountString(sRest, "+") + 1

	For iField = 1 To iCount
		sPart = Trim(Trim(StringField(sRest, iField, "+")), #TAB$)

		If Left(sPart, 1) = #DQUOTE$ And Right(sPart, 1) = #DQUOTE$ And Len(sPart) >= 2
			sName + Mid(sPart, 2, Len(sPart) - 2)
		Else

			Select LCase(sPart)
				Case "#pb_compiler_filepath"	: sName + sDir
				Case "#ps$", "#ps", "#separator"	: sName + #PS$
				Default							: ProcedureReturn ""		; something only the compiler knows
			EndSelect

		EndIf

	Next

	If sName = ""
		ProcedureReturn ""
	EndIf

	CompilerIf #PB_Compiler_OS = #PB_OS_Windows
		sName = ReplaceString(sName, "/", "\")

		If Mid(sName, 2, 1) <> ":" And Left(sName, 2) <> "\\"
			sName = sBase + sName
		EndIf

	CompilerElse

		If Left(sName, 1) <> "/"
			sName = sBase + sName
		EndIf

	CompilerEndIf

	ProcedureReturn sName
EndProcedure

; a file and (no project) the files it includes
Procedure ZC_FC_AddFile(sFile.s, iDepth.i, bIncludes.b)
	Protected sKey.s = LCase(sFile), sText.s, sLine.s, sWord.s, sDir.s, sBase.s, sInc.s, iLine.i, iLines.i
	Protected Dim aLine.s(0)

	If iDepth > 32 Or FindMapElement(iZCFCSeen(), sKey)
		ProcedureReturn
	EndIf

	iZCFCSeen(sKey) = 1
	AddElement(sZCFCFiles())
	sZCFCFiles() = sFile

	If bIncludes = #False Or (sFile <> "" And FileSize(sFile) < 0 And bZC_FC_IsToolFile(sFile) = #False)
		ProcedureReturn
	EndIf

	sText	= ReplaceString(sZC_FC_FileText(sFile), #CRLF$, #LF$)
	sText	= ReplaceString(sText, #CR$, #LF$)
	iLines	= iZC_FC_Split(sText, aLine())

	If sFile = ""
		sDir = GetCurrentDirectory()
	Else
		sDir = GetPathPart(sFile)
	EndIf

	sBase = sDir

	For iLine = 1 To iLines
		sLine = aLine(iLine)
		sWord = sZC_FC_FirstWord(sLine)

		Select sWord

			Case "includepath"
				sInc = sZC_FC_IncludeName(sLine, sDir, sDir)

				If sInc <> ""

					If Right(sInc, 1) <> #PS$
						sInc + #PS$
					EndIf

					sBase = sInc
				ElseIf LCase(RemoveString(RemoveString(sZC_FC_Clean(sLine), " "), #TAB$)) = "includepath" + #DQUOTE$ + #DQUOTE$
					sBase = sDir					; [ZC-GIIncPath] IncludePath "" goes back to the source's own folder (was ignored:
				EndIf								; the includes after it were looked for in the last IncludePath and missed)

			Case "xincludefile", "includefile"
				sInc = sZC_FC_IncludeName(sLine, sDir, sBase)

				If sInc <> "" And FileSize(sInc) >= 0
					ZC_FC_AddFile(sInc, iDepth + 1, #True)
				EndIf

		EndSelect

	Next

	FreeArray(aLine())
EndProcedure

; --------------------------------------------------------------------------------------------
; Looking
; --------------------------------------------------------------------------------------------

Procedure.s sZC_FC_Where(sFile.s, iLine.i)

	If sFile = ""
		ProcedureReturn "line " + Str(iLine)
	EndIf

	ProcedureReturn GetFilePart(sFile) + " line " + Str(iLine)
EndProcedure

; every free in a file: sZCFCFree("free:target") = where
Procedure ZC_FC_ScanFrees(sFile.s, sText.s)
	Protected iLine.i, iLines.i, sCode.s, sLow.s, iUniq.i, iRule.i, iPos.i, sArgs.s, sTarget.s, sKey.s
	Protected Dim aLine.s(0)

	iLines = iZC_FC_Split(sText, aLine())

	For iLine = 1 To iLines
		sCode	= sZC_FC_Clean(aLine(iLine))
		sLow	= LCase(sCode)

		For iUniq = 0 To iZCFCUniqs - 1
			iRule	= iZCFCUniq(iUniq)
			iPos	= iZC_FC_FindCall(sLow, aZCFCRule(iRule)\sFree, 1)

			While iPos
				sArgs = sZC_FC_Args(sCode, iPos + Len(aZCFCRule(iRule)\sFree))

				If aZCFCRule(iRule)\iMode = #ZC_FC_NoArg
					sTarget = ""
				Else
					sTarget = sZC_FC_Norm(sZC_FC_Arg(sArgs, aZCFCRule(iRule)\iFreeArg))
				EndIf

				sKey = aZCFCRule(iRule)\sFree + ":" + sTarget

				If FindMapElement(sZCFCFree(), sKey) = 0
					sZCFCFree(sKey) = sZC_FC_Where(sFile, iLine)
				EndIf

				iPos = iZC_FC_FindCall(sLow, aZCFCRule(iRule)\sFree, iPos + 1)
			Wend

		Next

	Next

	FreeArray(aLine())
EndProcedure

Procedure ZC_FC_AddFound(sFile.s, iLine.i, sCreate.s, sWhat.s, iState.i, sState.s)

	; [ZC-FreeCheck3] "; [Freed] ..." on the line: freed some way Free Check can't follow (a macro, a property, another procedure)
	If bZCFCMarked And (iState = #ZC_FC_NotFreed Or iState = #ZC_FC_NotKept Or iState = #ZC_FC_UntilEnd)	; [ZC-GIAmber] + UntilEnd
		iState = #ZC_FC_Freed
		sState = "freed elsewhere (marked [Freed])"
	EndIf

	AddElement(stZCFCFound())
	stZCFCFound()\sFile		= sFile
	stZCFCFound()\iLine		= iLine
	stZCFCFound()\sCreate	= sCreate
	stZCFCFound()\sWhat		= sWhat
	stZCFCFound()\iState	= iState
	stZCFCFound()\sState	= sState
EndProcedure

; a list / map / array: NewList x(), Global NewMap x(), Protected Dim x(10) ...
Procedure ZC_FC_Container(sFile.s, iLine.i, sCode.s, iRule.i, bInProc.b)
	Protected sLow.s = LCase(sCode), sWord.s = aZCFCRule(iRule)\sCreate, iPos.i = 1, iEnd.i, sName.s, sScope.s
	Protected iStart.i, sKey.s, sShow.s

	Repeat
		iPos = FindString(sLow, sWord, iPos)

		If iPos = 0
			Break
		EndIf

		iEnd = iPos + Len(sWord)

		; a whole word, followed by a space or tab
		If (iPos > 1 And (bZC_FC_NameChar(Mid(sLow, iPos - 1, 1)) Or Mid(sLow, iPos - 1, 1) = "\" Or Mid(sLow, iPos - 1, 1) = ".")) Or (Mid(sLow, iEnd, 1) <> " " And Mid(sLow, iEnd, 1) <> #TAB$)
			iPos + 1
			Continue
		EndIf

		; the name, up to its "("
		iStart = iEnd

		While Mid(sLow, iStart, 1) = " " Or Mid(sLow, iStart, 1) = #TAB$
			iStart + 1
		Wend

		iEnd = FindString(sCode, "(", iStart)

		If iEnd = 0
			Break
		EndIf

		sName = Trim(Mid(sCode, iStart, iEnd - iStart))

		; the word before it in this statement: Global / Protected / Static / Shared / Define / Threaded
		sScope = Trim(Trim(Left(sLow, iPos - 1)), #TAB$)
		sScope = StringField(sScope, CountString(sScope, " ") + 1, " ")
		sScope = StringField(sScope, CountString(sScope, ":") + 1, ":")
		sShow  = aZCFCRule(iRule)\sCreate

		Select aZCFCRule(iRule)\sCreate
			Case "newlist"	: sShow = "NewList"
			Case "newmap"	: sShow = "NewMap"
			Case "dim"		: sShow = "Dim"
		EndSelect

		sKey = aZCFCRule(iRule)\sFree + ":" + sZC_FC_Norm(sName)

		If FindMapElement(sZCFCFree(), sKey)
			ZC_FC_AddFound(sFile, iLine, sShow, sName, #ZC_FC_Freed, "freed: " + sZCFCFree(sKey))
		ElseIf bInProc And sScope <> "global" And sScope <> "static" And sScope <> "threaded"
			ZC_FC_AddFound(sFile, iLine, sShow, sName, #ZC_FC_Local, "local: freed when the procedure ends")
		ElseIf sScope = "static"											; [ZC-GIAmber] was red: made again it replaces the old one
			ZC_FC_AddFound(sFile, iLine, sShow, sName, #ZC_FC_UntilEnd, "lives until End (Static)")
		ElseIf sScope = "threaded"
			ZC_FC_AddFound(sFile, iLine, sShow, sName, #ZC_FC_UntilEnd, "lives until its thread ends (Threaded)")
		Else
			ZC_FC_AddFound(sFile, iLine, sShow, sName, #ZC_FC_UntilEnd, "lives until End (global)")
		EndIf

		Break
	ForEver

EndProcedure

; [ZC-GIFollow] the statements of a cleaned line (split at ":" that isn't "::"), into the list
Procedure ZC_FC_Statements(sCode.s, List sStmt.s())
	Protected iPos.i, iStart.i = 1, iLen.i = Len(sCode)

	ClearList(sStmt())

	For iPos = 1 To iLen

		If Mid(sCode, iPos, 1) = ":"

			If Mid(sCode, iPos + 1, 1) = ":"
				iPos + 1							; "::" (a module name): skip both
				Continue
			EndIf

			AddElement(sStmt())
			sStmt() = Trim(Trim(Mid(sCode, iStart, iPos - iStart)), #TAB$)
			iStart = iPos + 1
		EndIf

	Next

	AddElement(sStmt())
	sStmt() = Trim(Trim(Mid(sCode, iStart)), #TAB$)
EndProcedure

; [ZC-GIFollow] a plain name or element: x, *p\h, a(i), *f\file[i]\img - nothing else (no maths, no strings, no calls with commas)
Procedure.b bZC_FC_PlainName(sText.s)
	Protected iPos.i, sChar.s

	If sText = ""
		ProcedureReturn #False
	EndIf

	For iPos = 1 To Len(sText)
		sChar = Mid(sText, iPos, 1)

		If bZC_FC_NameChar(sChar) = #False And FindString("*\.()[]$", sChar) = 0
			ProcedureReturn #False
		EndIf

	Next

	ProcedureReturn #True
EndProcedure

; [ZC-GIFollow] first look at a file: in each procedure, "y = x", "ProcedureReturn x" and "Static x" (numbered as ZC_FC_ScanCreates() does)
Procedure ZC_FC_PreScan(Array aLine.s(1), iLines.i)
	Protected iLine.i, sCode.s, sWord.s, iProcs.i, iProc.i, sP.s, iPos.i, sRhs.s, sLhs.s, sBefore.s, iNth.i, sPart.s
	Protected NewList sStmt.s()

	ClearMap(sZCFCAlias())
	ClearMap(iZCFCRet())
	ClearMap(iZCFCStatic())

	For iLine = 1 To iLines
		sCode = sZC_FC_Clean(aLine(iLine))
		ZC_FC_Statements(sCode, sStmt())

		ForEach sStmt()
			sWord	= sZC_FC_FirstWord(sStmt())
			sP		= Str(iProc) + ":"

			Select sWord

				Case "procedure", "procedurec", "proceduredll", "procedurecdll", "macro"
					iProcs + 1
					iProc = iProcs

				Case "endprocedure", "endmacro"
					iProc = 0

				Case "procedurereturn"
					sRhs = Trim(Trim(Mid(sStmt(), 16)), #TAB$)

					If bZC_FC_PlainName(RemoveString(RemoveString(sRhs, " "), #TAB$))
						iZCFCRet(sP + sZC_FC_Norm(sRhs)) = 1
					EndIf

				Case "static"
					iNth = 1
					sPart = sZC_FC_Arg(Mid(sStmt(), 7), iNth)

					While sPart <> ""

						If FindString(sPart, "=")
							sPart = Left(sPart, FindString(sPart, "=") - 1)
						EndIf

						iZCFCStatic(sP + sZC_FC_Norm(sPart)) = 1
						iNth + 1
						sPart = sZC_FC_Arg(Mid(sStmt(), 7), iNth)
					Wend

				Case "if", "elseif", "while", "until", "case", "for", "select", "foreach", "with"
					; a test, not "y = x"

				Default

					; y = x: the first "=" that isn't "<=", ">=" or "<>", and a plain name on its right
					iPos = FindString(sStmt(), "=")

					If iPos > 1
						sBefore	= Mid(sStmt(), iPos - 1, 1)
						sRhs	= Trim(Trim(Mid(sStmt(), iPos + 1)), #TAB$)

						If sBefore <> "<" And sBefore <> ">" And sBefore <> "!" And Left(sRhs, 1) <> ">" And bZC_FC_PlainName(sRhs)
							sLhs = sZC_FC_Assigned(sStmt(), iPos + 1)

							If sLhs <> "" And sZC_FC_Norm(sLhs) <> sZC_FC_Norm(sRhs) And FindMapElement(sZCFCAlias(), sP + sZC_FC_Norm(sRhs)) = 0
								sZCFCAlias(sP + sZC_FC_Norm(sRhs)) = sZC_FC_Norm(sLhs)
							EndIf

						EndIf

					EndIf

			EndSelect

		Next

	Next

	FreeList(sStmt())
EndProcedure

; [ZC-GIFollow] the free of a name through another path to the same last field: "" = none, else where
Procedure.s sZC_FC_SameField(sFree.s, sName.s)
	Protected iPos.i, sField.s, sStart.s = sFree + ":"

	For iPos = Len(sName) To 1 Step -1

		If Mid(sName, iPos, 1) = "\"
			sField = Mid(sName, iPos)
			Break
		EndIf

	Next

	If Len(sField) < 2
		ProcedureReturn ""
	EndIf

	ForEach sZCFCFree()

		If Left(MapKey(sZCFCFree()), Len(sStart)) = sStart And Right(MapKey(sZCFCFree()), Len(sField)) = sField
			ProcedureReturn sZCFCFree() + "  (same field " + sField + ")"
		EndIf

	Next

	ProcedureReturn ""
EndProcedure

; [ZC-GIFollow] not freed as it is: is it freed / kept some other way? Sets iZCFCHow (#ZC_FC_Freed / #ZC_FC_UntilEnd); "" = no
Procedure.s sZC_FC_Follow(sFree.s, sName.s, iProc.i)
	Protected sP.s = Str(iProc) + ":", sAlias.s, sWhere.s

	If sName = "" Or sName = "-"
		ProcedureReturn ""
	EndIf

	iZCFCHow = #ZC_FC_Freed

	; y = x: x was handed on, and y is freed
	If FindMapElement(sZCFCAlias(), sP + sName)
		sAlias = sZCFCAlias()

		If FindMapElement(sZCFCFree(), sFree + ":" + sAlias)
			ProcedureReturn "freed as " + sAlias + ": " + sZCFCFree()
		EndIf

		sWhere = sZC_FC_SameField(sFree, sAlias)

		If sWhere <> ""
			ProcedureReturn "probably freed as " + sAlias + ": " + sWhere
		EndIf

	EndIf

	sWhere = sZC_FC_SameField(sFree, sName)

	If sWhere <> ""
		ProcedureReturn "probably freed: " + sWhere
	EndIf

	iZCFCHow = #ZC_FC_UntilEnd

	If iProc And FindMapElement(iZCFCRet(), sP + sName)
		ProcedureReturn "handed to the caller (ProcedureReturn) - check where it is used"
	EndIf

	If iProc And FindMapElement(iZCFCStatic(), sP + sName)
		ProcedureReturn "lives until End (kept in a Static)"
	EndIf

	ProcedureReturn ""
EndProcedure

; what one file makes
Procedure ZC_FC_ScanCreates(sFile.s, sText.s)
	Protected iLine.i, iLines.i, sCode.s, sLow.s, iRule.i, iPos.i, sArgs.s, sTarget.s, sId.s, sKey.s, sWord.s
	Protected bInProc.b, sShow.s, iAt.i, sEnd.s		; [ZC-GIAmber] sEnd
	Protected iProcs.i, iProc.i, sKept2.s, sHow.s, sAt.s	; [ZC-GIFollow]
	Protected Dim aLine.s(0)

	iLines		= iZC_FC_Split(sText, aLine())
	iZCFCIfs	= 0									; [ZC-GIAmber]
	ZC_FC_PreScan(aLine(), iLines)					; [ZC-GIFollow]

	For iLine = 1 To iLines
		sCode	= sZC_FC_Clean(aLine(iLine))
		sLow	= LCase(sCode)
		sWord	= sZC_FC_FirstWord(sCode)
		bZCFCMarked	= Bool(FindString(LCase(Mid(aLine(iLine), Len(sCode) + 1)), "[freed]"))	; [ZC-FreeCheck3] in the comment

		sZCFCLineIf	= ""								; [ZC-GIAmber]

		Select sWord
			Case "procedure", "procedurec", "proceduredll", "procedurecdll", "macro"		; [ZC-GIAmber] + macro: it may be used in a procedure
				bInProc		= #True
				iZCFCIfs	= 0								; [ZC-GIAmber]
				iProcs		+ 1								; [ZC-GIFollow] numbered as ZC_FC_PreScan() does
				iProc		= iProcs
			Case "endprocedure", "endmacro"
				bInProc		= #False
				iZCFCIfs	= 0								; [ZC-GIAmber]
				iProc		= 0								; [ZC-GIFollow]

			; [ZC-GIAmber] the If blocks the line is inside, for the "If x = 0" guard
			Case "if"

				If bZC_FC_HasName(sLow, "endif")
					sZCFCLineIf = sZC_FC_IfCond(sCode)				; If ... : ... : EndIf on one line
				Else

					If iZCFCIfs >= ArraySize(sZCFCIf())
						ReDim sZCFCIf(iZCFCIfs + 32)
					EndIf

					iZCFCIfs + 1
					sZCFCIf(iZCFCIfs) = sZC_FC_IfCond(sCode)
				EndIf

			Case "elseif"

				If iZCFCIfs > 0
					sZCFCIf(iZCFCIfs) = sZC_FC_IfCond(sCode)
				EndIf

			Case "else"

				If iZCFCIfs > 0
					sZCFCIf(iZCFCIfs) = ""
				EndIf

			Case "endif"

				If iZCFCIfs > 0
					iZCFCIfs - 1
				EndIf

		EndSelect

		For iRule = 0 To iZCFCRules - 1

			If aZCFCRule(iRule)\iMode = #ZC_FC_Container

				If FindString(sLow, aZCFCRule(iRule)\sCreate)
					ZC_FC_Container(sFile, iLine, sCode, iRule, bInProc)
				EndIf

				Continue
			EndIf

			iPos = iZC_FC_FindCall(sLow, aZCFCRule(iRule)\sCreate, 1)

			While iPos

				If aZCFCRule(iRule)\sNeeds <> "" And FindString(sLow, aZCFCRule(iRule)\sNeeds) = 0
					Break
				EndIf

				sShow	= Mid(sCode, iPos, Len(aZCFCRule(iRule)\sCreate))
				sArgs	= sZC_FC_Args(sCode, iPos + Len(aZCFCRule(iRule)\sCreate))
				sTarget	= ""
				sId		= ""				; [ZC-GIAmber] only a #ZC_FC_ById rule sets it
				sKept2	= ""				; [ZC-GIFollow] CreateImage(iNr, ...) with r = in front: r too

				Select aZCFCRule(iRule)\iMode

					Case #ZC_FC_ById
						sId = sZC_FC_Arg(sArgs, aZCFCRule(iRule)\iIdArg)

						If LCase(sId) = "#pb_any"
							sTarget = sZC_FC_Assigned(sCode, iPos)
						Else
							sTarget = sId
							sKept2	= sZC_FC_Assigned(sCode, iPos)		; [ZC-GIFollow]
						EndIf

					Case #ZC_FC_ByResult
						sTarget = sZC_FC_Assigned(sCode, iPos)

					Case #ZC_FC_ByAt
						sAt = sZC_FC_Arg(sArgs, aZCFCRule(iRule)\iIdArg)		; [ZC-GIFollow] the argument the rule names

						If Left(sAt, 1) = "@"
							sTarget = Mid(sAt, 2)
						Else
							iAt = FindString(sArgs, "@")

							While iAt And FindString(sArgs, "@", iAt + 1)
								iAt = FindString(sArgs, "@", iAt + 1)
							Wend

							If iAt
								sTarget = StringField(StringField(Mid(sArgs, iAt + 1), 1, ","), 1, ")")
							EndIf

						EndIf

					Case #ZC_FC_NoArg
						sTarget = "-"

				EndSelect

				If sTarget = ""
					ZC_FC_AddFound(sFile, iLine, sShow, "", #ZC_FC_NotKept, "result not kept: it can't be freed")
				Else

					If aZCFCRule(iRule)\iMode = #ZC_FC_NoArg
						sKey = aZCFCRule(iRule)\sFree + ":"
					Else
						sKey = aZCFCRule(iRule)\sFree + ":" + sZC_FC_Norm(sTarget)
					EndIf

					If FindMapElement(sZCFCFree(), sKey)
						ZC_FC_AddFound(sFile, iLine, sShow, sTarget, #ZC_FC_Freed, "freed: " + sZCFCFree(sKey))
					ElseIf FindMapElement(sZCFCFree(), aZCFCRule(iRule)\sFree + ":#pb_all")
						ZC_FC_AddFound(sFile, iLine, sShow, sTarget, #ZC_FC_Freed, "freed: " + sZCFCFree() + " (#PB_All)")
					Else
						sHow = ""												; [ZC-GIFollow] handed on, another path, returned, Static

						If aZCFCRule(iRule)\iMode <> #ZC_FC_NoArg
							sHow = sZC_FC_Follow(aZCFCRule(iRule)\sFree, sZC_FC_Norm(sTarget), iProc)

							If sHow = "" And sKept2 <> ""
								sHow = sZC_FC_Follow(aZCFCRule(iRule)\sFree, sZC_FC_Norm(sKept2), iProc)
							EndIf

						EndIf

						sEnd = sZC_FC_UntilEnd(iRule, sId, sTarget, bInProc)		; [ZC-GIAmber]

						If sHow <> ""
							ZC_FC_AddFound(sFile, iLine, sShow, sTarget, iZCFCHow, sHow)
						ElseIf sEnd <> ""
							ZC_FC_AddFound(sFile, iLine, sShow, sTarget, #ZC_FC_UntilEnd, sEnd)
						Else
							ZC_FC_AddFound(sFile, iLine, sShow, sTarget, #ZC_FC_NotFreed, "NOT freed")
						EndIf

					EndIf

				EndIf

				iPos = iZC_FC_FindCall(sLow, aZCFCRule(iRule)\sCreate, iPos + 1)
			Wend

		Next

	Next

	FreeArray(aLine())
EndProcedure

; [ZC-GIProgress] show how far it has got (iStep of iSteps) and let the window paint; a close is noted in bZCFCQuit
Procedure ZC_FC_Progress(iStep.i, iSteps.i, sText.s)
	Protected iEvent.i

	If iSteps > 0
		SetGadgetState(#GadFCProgress, iStep * 100 / iSteps)
	EndIf

	SetGadgetText(#GadFCInfo, sText)

	Repeat
		iEvent = WindowEvent()

		If iEvent = #PB_Event_CloseWindow And EventWindow() = iZCFCWin
			bZCFCQuit = #True
		EndIf

	Until iEvent = 0

EndProcedure

; [ZC-GIFit] the count line must fit on one line: widen the window (kept centred and on the screen) when it doesn't
Procedure ZC_FC_FitInfo()
	Protected iNeed.i, iHave.i, iMore.i, iX.i, iDesk.i, iDeskW.i

	iNeed	= GadgetWidth(#GadFCInfo, #PB_Gadget_RequiredSize)
	iHave	= GadgetWidth(#GadFCInfo)
	iMore	= iNeed - iHave + 8								; a little room, so it doesn't wrap at the edge

	If iNeed <= 0 Or iMore <= 8
		ProcedureReturn
	EndIf

	iX		= WindowX(iZCFCWin) - iMore / 2
	iDesk	= ExamineDesktops()

	If iDesk
		iDeskW = DesktopUnscaledX(DesktopWidth(0))

		If iX + WindowWidth(iZCFCWin) + iMore > iDeskW
			iX = iDeskW - WindowWidth(iZCFCWin) - iMore
		EndIf

	EndIf

	If iX < 0
		iX = 0
	EndIf

	ResizeWindow(iZCFCWin, iX, #PB_Ignore, WindowWidth(iZCFCWin) + iMore, #PB_Ignore)	; the dialog lays itself out again
EndProcedure

; the files, then their frees, then what they make
Procedure ZC_FC_Scan()
	Protected sText.s, iStep.i, iSteps.i					; [ZC-GIProgress] iStep, iSteps
	Protected NewMap sTexts.s()

	ZC_FC_Progress(0, 0, "Finding the files ...")			; [ZC-GIProgress]
	ClearList(stZCFCFound())
	ClearList(sZCFCFiles())
	ClearMap(sZCFCFree())
	ClearMap(iZCFCSeen())

	If IsProject

		ForEach ProjectFiles()

			Select LCase(GetExtensionPart(ProjectFiles()\FileName$))
				Case "pb", "pbi"
					ZC_FC_AddFile(ProjectFiles()\FileName$, 0, #True)		; [ZC-GIProgress] their includes too (was #False)
			EndSelect

		Next

		If bZC_FC_IsToolFile(sZCToolFile) And FindMapElement(iZCFCSeen(), LCase(sZCToolFile)) = 0
			ZC_FC_AddFile(sZCToolFile, 0, #True)							; a file open beside the project
		EndIf

	Else
		ZC_FC_AddFile(sZCToolFile, 0, #True)
	EndIf

	iSteps = ListSize(sZCFCFiles()) * 2					; [ZC-GIProgress] each file twice: its frees, then what it makes

	ForEach sZCFCFiles()
		iStep + 1
		ZC_FC_Progress(iStep, iSteps, "Frees " + Str(ListIndex(sZCFCFiles()) + 1) + " / " + Str(ListSize(sZCFCFiles())) + ":  " + GetFilePart(sZCFCFiles()))

		If bZCFCQuit
			Break
		EndIf

		sText = ReplaceString(sZC_FC_FileText(sZCFCFiles()), #CRLF$, #LF$)
		sText = ReplaceString(sText, #CR$, #LF$)
		sTexts(LCase(sZCFCFiles())) = sText
		ZC_FC_ScanFrees(sZCFCFiles(), sText)
	Next

	ForEach sZCFCFiles()
		iStep + 1

		If bZCFCQuit
			Break
		EndIf

		ZC_FC_Progress(iStep, iSteps, "Made " + Str(ListIndex(sZCFCFiles()) + 1) + " / " + Str(ListSize(sZCFCFiles())) + ":  " + GetFilePart(sZCFCFiles()))
		ZC_FC_ScanCreates(sZCFCFiles(), sTexts(LCase(sZCFCFiles())))
	Next

	FreeMap(sTexts())
EndProcedure

; --------------------------------------------------------------------------------------------
; The window
; --------------------------------------------------------------------------------------------

Procedure ZC_FC_Fill()
	Protected bOnly.b = GetGadgetState(#GadFCOnly), iRow.i, iFreed.i, iBad.i, iLocal.i, sFile.s
	Protected bHideEnd.b = GetGadgetState(#GadFCHideEnd), iEnd.i		; [ZC-GIAmber]

	ClearGadgetItems(#GadFCList)

	ForEach stZCFCFound()

		Select stZCFCFound()\iState
			Case #ZC_FC_Freed		: iFreed + 1
			Case #ZC_FC_Local		: iLocal + 1
			Case #ZC_FC_UntilEnd	: iEnd + 1		; [ZC-GIAmber]
			Default					: iBad + 1
		EndSelect

		If bOnly And (stZCFCFound()\iState = #ZC_FC_Freed Or stZCFCFound()\iState = #ZC_FC_Local)
			Continue
		EndIf

		If bHideEnd And stZCFCFound()\iState = #ZC_FC_UntilEnd		; [ZC-GIAmber]
			Continue
		EndIf

		sFile = GetFilePart(stZCFCFound()\sFile)

		If sFile = ""
			sFile = "(this source)"
		EndIf

		AddGadgetItem(#GadFCList, -1, Str(stZCFCFound()\iLine) + #LF$ + sFile + #LF$ + stZCFCFound()\sCreate + #LF$ + stZCFCFound()\sWhat + #LF$ + stZCFCFound()\sState)
		SetGadgetItemData(#GadFCList, iRow, ListIndex(stZCFCFound()))

		If stZCFCFound()\iState = #ZC_FC_NotFreed Or stZCFCFound()\iState = #ZC_FC_NotKept
			SetGadgetItemColor(#GadFCList, iRow, #PB_Gadget_FrontColor, #ZC_FC_RedText, -1)
		ElseIf stZCFCFound()\iState = #ZC_FC_UntilEnd					; [ZC-GIAmber] lives until End: amber
			SetGadgetItemColor(#GadFCList, iRow, #PB_Gadget_FrontColor, #ZC_FC_AmberText, -1)
		Else												; [ZC-FreeCheck2] freed or local: green, nothing to do
			SetGadgetItemColor(#GadFCList, iRow, #PB_Gadget_FrontColor, #ZC_FC_GreenText, -1)
		EndIf

		iRow + 1
	Next

	SetGadgetText(#GadFCInfo, Str(ListSize(sZCFCFiles())) + " file(s):  " + Str(iBad) + " not freed,  " + Str(iEnd) + " live until End,  " + Str(iFreed) + " freed,  " + Str(iLocal) + " local")	; [ZC-GIAmber] + until End
	ZC_FC_FitInfo()			; [ZC-GIFit]
EndProcedure

; [ZC-GISort] sort what was found by the column iZCFCSortCol. The sort is stable, so the earlier passes stay the order
; inside equal values: by file and line first, then by the column itself
Procedure ZC_FC_Sort()
	Protected iDir.i

	If iZCFCSortCol < 0 Or ListSize(stZCFCFound()) = 0
		ProcedureReturn
	EndIf

	If bZCFCSortDown
		iDir = #PB_Sort_Descending | #PB_Sort_NoCase
	Else
		iDir = #PB_Sort_Ascending | #PB_Sort_NoCase
	EndIf

	Select iZCFCSortCol

		Case 0											; Line (equal lines: by file)
			SortStructuredList(stZCFCFound(), #PB_Sort_Ascending | #PB_Sort_NoCase,	OffsetOf(ZC_FCFound\sFile),	#PB_String)
			SortStructuredList(stZCFCFound(), iDir,										OffsetOf(ZC_FCFound\iLine),	#PB_Integer)

		Case 1											; File (then by line)
			SortStructuredList(stZCFCFound(), #PB_Sort_Ascending,						OffsetOf(ZC_FCFound\iLine),	#PB_Integer)
			SortStructuredList(stZCFCFound(), iDir,										OffsetOf(ZC_FCFound\sFile),	#PB_String)

		Default											; Made by, Kept in, State (then by file and line)
			SortStructuredList(stZCFCFound(), #PB_Sort_Ascending,						OffsetOf(ZC_FCFound\iLine),	#PB_Integer)
			SortStructuredList(stZCFCFound(), #PB_Sort_Ascending | #PB_Sort_NoCase,	OffsetOf(ZC_FCFound\sFile),	#PB_String)

			Select iZCFCSortCol
				Case 2	: SortStructuredList(stZCFCFound(), iDir,	OffsetOf(ZC_FCFound\sCreate),	#PB_String)
				Case 3	: SortStructuredList(stZCFCFound(), iDir,	OffsetOf(ZC_FCFound\sWhat),	#PB_String)
				Case 4	: SortStructuredList(stZCFCFound(), iDir,	OffsetOf(ZC_FCFound\sState),	#PB_String)
			EndSelect

	EndSelect

EndProcedure

; [ZC-GISort] the column titles, the sorted one with an arrow
Procedure ZC_FC_SortTitles()
	Protected iCol.i, sTitle.s

	For iCol = 0 To 4

		Select iCol
			Case 0	: sTitle = "Line"
			Case 1	: sTitle = "File"
			Case 2	: sTitle = "Made by"
			Case 3	: sTitle = "Kept in"
			Case 4	: sTitle = "State"
		EndSelect

		If iCol = iZCFCSortCol

			If bZCFCSortDown
				sTitle + " " + Chr($25BC)				; down arrow
			Else
				sTitle + " " + Chr($25B2)				; up arrow
			EndIf

		EndIf

		SetGadgetItemText(#GadFCList, -1, sTitle, iCol)
	Next

EndProcedure

CompilerIf #PB_Compiler_OS = #PB_OS_Windows

	; [ZC-GISort] a click on a column title of the list (LVN_COLUMNCLICK) becomes a #ZC_FC_EventSort event
	Procedure.i iZC_FC_Callback(hWnd.i, uMsg.i, wParam.i, lParam.i)
		Protected *stNotify.NMHDR, *stList.NMLISTVIEW

		If uMsg = #WM_NOTIFY And lParam
			*stNotify = lParam

			If *stNotify\hwndFrom = GadgetID(#GadFCList) And *stNotify\code = #LVN_COLUMNCLICK
				*stList = lParam
				PostEvent(#ZC_FC_EventSort, iZCFCWin, 0, 0, *stList\iSubItem)
			EndIf

		EndIf

		ProcedureReturn #PB_ProcessPureBasicEvents
	EndProcedure

CompilerEndIf

Procedure ZC_FC_Refresh()
	Protected iGad.i

	For iGad = #GadFCList To #GadFCHideEnd					; [ZC-GIProgress] nothing to click while it looks

		If iGad <> #GadFCInfo								; its text shows the progress: not greyed
			DisableGadget(iGad, #True)
		EndIf

	Next

	CompilerIf #PB_Compiler_OS = #PB_OS_Windows
		SetCursor_(LoadCursor_(0, #IDC_WAIT))
	CompilerEndIf

	ZC_FC_Scan()
	ZC_FC_Sort()											; [ZC-GISort] kept in the chosen order

	If bZCFCQuit											; [ZC-GIProgress] closed while looking: no list
		ProcedureReturn
	EndIf

	SetGadgetState(#GadFCProgress, 100)
	ZC_FC_Fill()

	For iGad = #GadFCList To #GadFCHideEnd					; [ZC-GIProgress]

		If iGad <> #GadFCInfo								; its text shows the progress: not greyed
			DisableGadget(iGad, #False)
		EndIf

	Next

	CompilerIf #PB_Compiler_OS = #PB_OS_Windows
		SetCursor_(LoadCursor_(0, #IDC_ARROW))
	CompilerEndIf

EndProcedure

; [ZC-GarbageInspector] sText and enough tabs after it to reach column iWidth (a multiple of 4: tab width 4)
Procedure.s sZC_FC_Pad(sText.s, iWidth.i)
	ProcedureReturn sText + LSet("", iWidth / 4 - Len(sText) / 4, #TAB$)
EndProcedure

; [ZC-GarbageInspector] everything found (not only what the list shows) into a text file, the columns lined up with tabs
Procedure ZC_FC_SaveLog()
	Protected sFile.s, sDefault.s, iFile.i, iFreed.i, iBad.i, iLocal.i, iEnd.i		; [ZC-GIAmber] iEnd
	Protected iWLine.i = 4, iWFile.i = 4, iWMade.i = 7, iWKept.i = 7		; the longest text of each column, the titles first
	Protected sShowFile.s

	If ListSize(stZCFCFound()) = 0
		MessageRequester("Garbage Inspector", "Nothing found to write.", #PB_MessageRequester_Info)
		ProcedureReturn
	EndIf

	If sZCToolFile <> ""
		sDefault = GetPathPart(sZCToolFile) + GetFilePart(sZCToolFile, #PB_FileSystem_NoExtension) + "_GarbageInspector.log"
	Else
		sDefault = GetCurrentDirectory() + "GarbageInspector.log"
	EndIf

	sFile = SaveFileRequester("Save the Garbage Inspector log", sDefault, "Log (*.log)|*.log|Text (*.txt)|*.txt|All files (*.*)|*.*", 0)

	If sFile = ""
		ProcedureReturn
	EndIf

	If GetExtensionPart(sFile) = ""
		sFile + ".log"
	EndIf

	ForEach stZCFCFound()
		sShowFile = GetFilePart(stZCFCFound()\sFile)

		If sShowFile = ""
			sShowFile = "(this source)"
		EndIf

		If Len(Str(stZCFCFound()\iLine)) > iWLine		: iWLine = Len(Str(stZCFCFound()\iLine))	: EndIf
		If Len(sShowFile) > iWFile						: iWFile = Len(sShowFile)					: EndIf
		If Len(stZCFCFound()\sCreate) > iWMade			: iWMade = Len(stZCFCFound()\sCreate)		: EndIf
		If Len(stZCFCFound()\sWhat) > iWKept			: iWKept = Len(stZCFCFound()\sWhat)			: EndIf

		Select stZCFCFound()\iState
			Case #ZC_FC_Freed		: iFreed + 1
			Case #ZC_FC_Local		: iLocal + 1
			Case #ZC_FC_UntilEnd	: iEnd + 1		; [ZC-GIAmber]
			Default					: iBad + 1
		EndSelect

	Next

	; to the next tab stop after the longest
	iWLine	= (iWLine / 4 + 1) * 4
	iWFile	= (iWFile / 4 + 1) * 4
	iWMade	= (iWMade / 4 + 1) * 4
	iWKept	= (iWKept / 4 + 1) * 4

	iFile = CreateFile(#PB_Any, sFile, #PB_UTF8)

	If iFile = 0
		MessageRequester("Garbage Inspector", "The log could not be written:" + #LF$ + sFile, #PB_MessageRequester_Error)
		ProcedureReturn
	EndIf

	WriteStringFormat(iFile, #PB_UTF8)
	WriteStringN(iFile, "Garbage Inspector log  -  " + FormatDate("%dd/%mm/%yyyy %hh:%ii:%ss", Date()))
	WriteStringN(iFile, Str(iBad) + " not freed,  " + Str(iEnd) + " live until End,  " + Str(iFreed) + " freed,  " + Str(iLocal) + " local")	; [ZC-GIAmber] + until End
	WriteStringN(iFile, "")
	WriteStringN(iFile, "Files looked at:")

	ForEach sZCFCFiles()

		If sZCFCFiles() = ""
			WriteStringN(iFile, #TAB$ + "(this source - not saved yet)")
		Else
			WriteStringN(iFile, #TAB$ + sZCFCFiles())
		EndIf

	Next

	WriteStringN(iFile, "")
	WriteStringN(iFile, sZC_FC_Pad("Line", iWLine) + sZC_FC_Pad("File", iWFile) + sZC_FC_Pad("Made by", iWMade) + sZC_FC_Pad("Kept in", iWKept) + "State")

	ForEach stZCFCFound()
		sShowFile = GetFilePart(stZCFCFound()\sFile)

		If sShowFile = ""
			sShowFile = "(this source)"
		EndIf

		WriteStringN(iFile, sZC_FC_Pad(Str(stZCFCFound()\iLine), iWLine) + sZC_FC_Pad(sShowFile, iWFile) + sZC_FC_Pad(stZCFCFound()\sCreate, iWMade) + sZC_FC_Pad(stZCFCFound()\sWhat, iWKept) + stZCFCFound()\sState)
	Next

	CloseFile(iFile)
	SetGadgetText(#GadFCInfo, "Log written: " + GetFilePart(sFile))
EndProcedure

Procedure ZC_FC_GoRow()
	Protected iRow.i = GetGadgetState(#GadFCList)

	If iRow >= 0 And SelectElement(stZCFCFound(), GetGadgetItemData(#GadFCList, iRow))
		ZC_Tool_Goto(stZCFCFound()\sFile, stZCFCFound()\iLine, -5, #True)
	EndIf

EndProcedure

Define iEvent.i, bQuit.b

If bZC_Tool_Start("Garbage Inspector")		; [ZC-GarbageInspector] was "Free Check"
	ZC_FC_Rules()									; [ZC-GIAmber] a CallDebugger left here is gone
	iZCFCXml = CatchXML(#PB_Any, ?ZCFCXml, ?ZCFCXmlEnd - ?ZCFCXml)

	If iZCFCXml And XMLStatus(iZCFCXml) = #PB_XML_Success
		iZCFCDialog = CreateDialog(#PB_Any)

		If iZCFCDialog And OpenXMLDialog(iZCFCDialog, iZCFCXml, "freecheck", #PB_Ignore, #PB_Ignore, #PB_Ignore, #PB_Ignore, WindowID(#WINDOW_Main))
			iZCFCWin = DialogWindow(iZCFCDialog)
			SetWindowTitle(iZCFCWin, "Garbage Inspector  v" + #ZC_GI_Version$ + "  -  " + GetFilePart(sZCToolFile))	; [ZC-VerTitle] + the version

			AddGadgetColumn(#GadFCList, 1, "File", 160)
			AddGadgetColumn(#GadFCList, 2, "Made by", 170)
			AddGadgetColumn(#GadFCList, 3, "Kept in", 200)
			AddGadgetColumn(#GadFCList, 4, "State", 380)		; [ZC-GarbageInspector] had no title
			SetGadgetItemAttribute(#GadFCList, 0, #PB_ListIcon_ColumnWidth, 60, 0)
			SetGadgetState(#GadFCOnly, #True)
			SetGadgetState(#GadFCHideEnd, #True)			; [ZC-GIAmber] the real suspects only, at first

			AddKeyboardShortcut(iZCFCWin, #PB_Shortcut_Escape, #MenuFCClose)
			AddKeyboardShortcut(iZCFCWin, #PB_Shortcut_F5, #MenuFCRefresh)

			CompilerIf #PB_Compiler_OS = #PB_OS_Windows		; its own button on the taskbar (its parent window is hidden), so it can't get lost
				SetWindowLongPtr_(WindowID(iZCFCWin), #GWL_EXSTYLE, GetWindowLongPtr_(WindowID(iZCFCWin), #GWL_EXSTYLE) | #WS_EX_APPWINDOW)
			CompilerEndIf

			HideWindow(iZCFCWin, #False)						; [ZC-GIProgress] shown first, then it looks (was after)
			CompilerIf #PB_Compiler_OS = #PB_OS_Windows
				SetWindowCallback(@iZC_FC_Callback(), iZCFCWin)	; [ZC-GISort] column title clicks
			CompilerEndIf

			ZC_FC_Refresh()
			bQuit = bZCFCQuit

			Repeat
				iEvent = WaitWindowEvent()

				If EventWindow() = iZCFCWin

					Select iEvent

						Case #ZC_FC_EventSort								; [ZC-GISort] the same column again: the other way

							If EventData() = iZCFCSortCol
								bZCFCSortDown = Bool(bZCFCSortDown = #False)
							Else
								iZCFCSortCol	= EventData()
								bZCFCSortDown	= #False
							EndIf

							ZC_FC_Sort()
							ZC_FC_SortTitles()
							ZC_FC_Fill()

						Case #PB_Event_CloseWindow
							bQuit = #True

						Case #PB_Event_Menu

							Select EventMenu()
								Case #MenuFCClose	: bQuit = #True
								Case #MenuFCRefresh	: ZC_FC_Refresh()	: bQuit = bZCFCQuit		; [ZC-GIProgress]
							EndSelect

						Case #PB_Event_Gadget

							Select EventGadget()

								Case #GadFCList

									If EventType() = #PB_EventType_LeftDoubleClick
										ZC_FC_GoRow()
									EndIf

								Case #GadFCOnly		: ZC_FC_Fill()
								Case #GadFCHideEnd	: ZC_FC_Fill()		; [ZC-GIAmber]
								Case #GadFCRefresh	: ZC_FC_Refresh()	: bQuit = bZCFCQuit		; [ZC-GIProgress]
								Case #GadFCLog		: ZC_FC_SaveLog()		; [ZC-GarbageInspector]
								Case #GadFCClose	: bQuit = #True

							EndSelect

					EndSelect

				EndIf

			Until bQuit

			CompilerIf #PB_Compiler_OS = #PB_OS_Windows
				SetWindowCallback(0, iZCFCWin)					; [ZC-GISort] the callback off again
			CompilerEndIf

		Else
			If iZCFCDialog
				MessageRequester("Garbage Inspector", "The window could not be opened:" + #LF$ + DialogError(iZCFCDialog), #PB_MessageRequester_Error)
			EndIf

		EndIf

		If iZCFCDialog
			FreeDialog(iZCFCDialog)
		EndIf

	Else
		MessageRequester("Garbage Inspector", "ZC_GarbageInspector.xml could not be read.", #PB_MessageRequester_Error)
	EndIf

	If iZCFCXml
		FreeXML(iZCFCXml)
	EndIf

	ZC_Tool_End()
EndIf

FreeArray(aZCFCRule())
FreeArray(iZCFCUniq())
FreeArray(sZCFCIf())		; [ZC-GIAmber]
FreeMap(sZCFCAlias())		; [ZC-GIFollow]
FreeMap(iZCFCRet())
FreeMap(iZCFCStatic())
FreeList(stZCFCFound())
FreeList(sZCFCFiles())
FreeMap(sZCFCFree())
FreeMap(iZCFCSeen())
End

DataSection
	ZCFCXml:
	IncludeBinary "ZC_GarbageInspector.xml"		; [ZC-GarbageInspector] was ZC_FreeCheck.xml
	ZCFCXmlEnd:
EndDataSection

; IDE Options = PureBasic 6.50 beta 6 (Windows - x64)
; CursorPosition = 1012
; FirstLine = 1008
; Folding = ------
; Optimizer
; EnableXP
; DPIAware
; DllProtection
; SharedUCRT
; Executable = C:\Users\Test\AppData\Roaming\PureBasic\PB_Tools\GarbageIdentifier\ZC_GarbageInspector.exe
; Compiler = PureBasic 6.50 beta 6 - C Backend (Windows - x64)