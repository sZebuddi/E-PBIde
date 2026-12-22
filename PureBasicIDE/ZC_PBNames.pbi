; --------------------------------------------------------------------------------------------
;  [ZC-Licence] Copyright (c) 2026 Zeb (github.com/sZebuddi). Written by Zeb & Claude.
;  Part of an unofficial modified PureBasic IDE. Licensed under the GNU GPL v3 -
;  see LICENSE in the project root. Not made or supported by Fantaisie Software.
;  [ZC-Credit] Extra term (GPL v3 s.7b): keep the Zeb & Claude credit - see ZC-NOTICE.txt.
; --------------------------------------------------------------------------------------------
;  [ZC-PBNames] New file - added by Zeb & Claude, 2026-11-15
;  Last updated : 24/11/2026 16:34 UK   (version 3 [ZC-LintClash] PureBasic's own spelling of each name kept too, for the Linter's notes: sZC_PBN_Owned());  15/11/2026 11:30 UK   (version 2 - [ZC-PBNamesHdr] the file's header explains each section, with its
;                 count and examples, and how the file is read; the version line is found by its "; PureBasic " start)
;  Earlier      : 15/11/2026 11:00 UK   (version 1)
;
;  The names PureBasic already owns: its commands, constants, resident structures and
;  interfaces, and the Windows API names it knows - so the Code Styler never gives a variable
;  or procedure one of those names (and knows WindowID() is PB's, not a variable's).
;
;  Where the names come from:
;    - inside E-PBIde: the lists the IDE already holds (its commands, constants, structures and
;      interfaces from its compiler + its API list Compilers\APIFunctionListing.txt)
;    - a standalone tool: ZC_PBNames.txt next to its exe; when that isn't there, it starts the
;      compiler itself in standby mode (pbcompiler /STANDBY, PB_TOOL_Compiler) and asks the same
;    - Build Setup / Tools > Export PureBasic Names...: written to ZC_PBNames.txt (one section per
;      kind, the PureBasic version in its header) - so it can be kept up to date on GitHub
;
;  Included by ZC_CodeStyle.pb (E-PBIde and the tools) and ZC_BuildSetup.pb.
; --------------------------------------------------------------------------------------------

CompilerIf Defined(ZC_PBNames_Included, #PB_Constant) = #False
#ZC_PBNames_Included = #True

#ZC_Ver_PBNames$ = "3"					; [ZC-VerTitle] this file's version (+ 1 each change)

Global NewMap sZCPBNames.s()			; lower-case name -> its kind: "f" command, "c" constant (with its #), "s" structure,
										; "i" interface, "a" Windows API function (with its _)
Global NewMap sZCPBNamesCase.s()		; [ZC-LintClash] added 24/11/2026 - lower-case name -> PureBasic's own spelling (Line, MSG, #PB_Any)
Global sZCPBNamesFrom.s					; where they came from: the PureBasic version / the file
Global bZCPBNamesLoaded.b				; asked for once
Global iZCPBNProg.i						; the compiler started in standby mode (0 = E-PBIde's own compiler pipe)

; one name (the first kind given wins: a command stays a command)
Procedure ZC_PBN_Add(sName.s, sKind.s)
	Protected sKey.s = LCase(Trim(sName))

	If sKey <> "" And FindMapElement(sZCPBNames(), sKey) = 0
		sZCPBNames(sKey)		= sKind
		sZCPBNamesCase(sKey)	= Trim(sName)	; [ZC-LintClash] its own spelling
	EndIf

EndProcedure

; "" = not one of PureBasic's names, else what it is in words
Procedure.s sZC_PBN_Kind(sName.s)

	If FindMapElement(sZCPBNames(), LCase(sName)) = 0
		ProcedureReturn ""
	EndIf

	Select sZCPBNames()
		Case "f"	: ProcedureReturn "a PureBasic command"
		Case "c"	: ProcedureReturn "a PureBasic constant"
		Case "s"	: ProcedureReturn "a PureBasic structure"
		Case "i"	: ProcedureReturn "a PureBasic interface"
		Case "a"	: ProcedureReturn "a Windows API function"
	EndSelect

	ProcedureReturn "a PureBasic name"
EndProcedure

; [ZC-LintClash] added 24/11/2026 - "" = not one of PureBasic's names, else which one, in PureBasic's own spelling:
; "PureBasic's built-in Line()", "PureBasic's structure MSG", "PureBasic's constant #PB_Any" ... (for the Linter's notes)
Procedure.s sZC_PBN_Owned(sName.s)
	Protected sKey.s = LCase(sName), sSpelt.s

	If FindMapElement(sZCPBNames(), sKey) = 0
		ProcedureReturn ""
	EndIf

	sSpelt = sName

	If FindMapElement(sZCPBNamesCase(), sKey) And sZCPBNamesCase() <> ""
		sSpelt = sZCPBNamesCase()
	EndIf

	FindMapElement(sZCPBNames(), sKey)	; (the kind's element current again)

	Select sZCPBNames()
		Case "f"	: ProcedureReturn "PureBasic's built-in " + sSpelt + "()"
		Case "c"	: ProcedureReturn "PureBasic's constant " + sSpelt
		Case "s"	: ProcedureReturn "PureBasic's structure " + sSpelt
		Case "i"	: ProcedureReturn "PureBasic's interface " + sSpelt
		Case "a"	: ProcedureReturn "the Windows API function " + sSpelt + "()"
	EndSelect

	ProcedureReturn "PureBasic's name " + sSpelt
EndProcedure

; --------------------------------------------------------------------------------------------
; Talking to the compiler
; --------------------------------------------------------------------------------------------

; the next line from the compiler; Chr(1) = nothing came within iWait ms (or it stopped)
Procedure.s sZC_PBN_Read(iWait.i = 20000)
	Protected iStart.i = ElapsedMilliseconds()

	If iZCPBNProg = 0
		ProcedureReturn Chr(1)
	EndIf

	Repeat

		If AvailableProgramOutput(iZCPBNProg)
			ProcedureReturn ReadProgramString(iZCPBNProg, #PB_UTF8)
		EndIf

		If ProgramRunning(iZCPBNProg) = 0 Or ElapsedMilliseconds() - iStart > iWait
			ProcedureReturn Chr(1)
		EndIf

		Delay(2)
	ForEver

EndProcedure

Procedure ZC_PBN_Write(sText.s)

	If iZCPBNProg
		WriteProgramStringN(iZCPBNProg, sText, #PB_UTF8)
	EndIf

EndProcedure

; one list command: its count line, then its lines up to "OUTPUT<tab>COMPLETE". Returns how many it added.
Procedure.i iZC_PBN_AskList(sCommand.s, sKind.s)
	Protected sLine.s, iAdded.i, iSpace.i

	ZC_PBN_Write(sCommand)
	sLine = sZC_PBN_Read()						; the count (not trusted: it was wrong before 5.40)

	If sLine = Chr(1)
		ProcedureReturn 0
	EndIf

	Repeat
		sLine = sZC_PBN_Read()

		If sLine = Chr(1) Or sLine = "OUTPUT" + #TAB$ + "COMPLETE"
			Break
		EndIf

		If sLine = ""
			Continue
		EndIf

		Select sKind
			Case "f"							; "Name Prototype..."
				iSpace = FindString(sLine, " ")

				If iSpace
					sLine = Left(sLine, iSpace - 1)
				EndIf

			Case "c"							; "type<tab>Name<tab>value"
				sLine = "#" + StringField(sLine, 2, #TAB$)

				If sLine = "#"
					Continue
				EndIf

		EndSelect

		ZC_PBN_Add(sLine, sKind)
		iAdded + 1
	ForEver

	ProcedureReturn iAdded
EndProcedure

; all four lists from the compiler started in standby mode (iZCPBNProg)
Procedure.i iZC_PBN_AskAll()
	Protected iAdded.i

	iAdded + iZC_PBN_AskList("FUNCTIONLIST",	"f")
	iAdded + iZC_PBN_AskList("CONSTANTLIST",	"c")
	iAdded + iZC_PBN_AskList("STRUCTURELIST",	"s")
	iAdded + iZC_PBN_AskList("INTERFACELIST",	"i")
	ProcedureReturn iAdded
EndProcedure

; starts sCompiler in standby mode, asks for its lists, ends it. Returns how many names it gave.
Procedure.i iZC_PBN_FromCompiler(sCompiler.s)
	Protected sLine.s, iAdded.i, sArgs.s

	If sCompiler = "" Or FileSize(sCompiler) < 0
		ProcedureReturn 0
	EndIf

	CompilerIf #PB_Compiler_OS = #PB_OS_Windows
		sArgs = "/STANDBY"
	CompilerElse
		sArgs = "--standby"
	CompilerEndIf

	iZCPBNProg = RunProgram(sCompiler, sArgs, GetPathPart(sCompiler), #PB_Program_Open | #PB_Program_Read | #PB_Program_Write | #PB_Program_Hide)

	If iZCPBNProg = 0
		ProcedureReturn 0
	EndIf

	; "STARTING<tab>version<tab>PureBasic x.yy ..." then (after loading its libraries) "READY"
	Repeat
		sLine = sZC_PBN_Read(60000)

		If Left(sLine, 9) = "STARTING" + #TAB$
			sZCPBNamesFrom = StringField(sLine, 3, #TAB$)
		EndIf

	Until sLine = "READY" Or sLine = Chr(1)

	If sLine = "READY"
		iAdded = iZC_PBN_AskAll()
	EndIf

	ZC_PBN_Write("END")

	If WaitProgram(iZCPBNProg, 5000) = 0
		KillProgram(iZCPBNProg)
	EndIf

	CloseProgram(iZCPBNProg)
	iZCPBNProg = 0
	ProcedureReturn iAdded
EndProcedure

; the Windows API names PureBasic knows: Compilers\APIFunctionListing.txt (first line: how many, then "Name (...)")
Procedure.i iZC_PBN_FromApiFile(sFile.s)
	Protected iFile.i, sLine.s, iAdded.i, iSpace.i

	iFile = ReadFile(#PB_Any, sFile, #PB_File_SharedRead)

	If iFile = 0
		ProcedureReturn 0
	EndIf

	ReadString(iFile, #PB_Ascii)					; the count

	While Eof(iFile) = 0
		sLine	= Trim(ReadString(iFile, #PB_Ascii))
		iSpace	= FindString(sLine, " ")

		If iSpace
			sLine = Left(sLine, iSpace - 1)
		EndIf

		If sLine <> ""

			If Right(sLine, 1) <> "_"
				sLine + "_"								; used with its _ in PureBasic
			EndIf

			ZC_PBN_Add(sLine, "a")
			iAdded + 1
		EndIf

	Wend

	CloseFile(iFile)
	ProcedureReturn iAdded
EndProcedure

; the API list file of a PureBasic folder (or of the folder its compiler is in)
Procedure.s sZC_PBN_ApiFile(sPureBasicDir.s)
	Protected sFile.s

	If sPureBasicDir <> "" And Right(sPureBasicDir, 1) <> "\" And Right(sPureBasicDir, 1) <> "/"
		sPureBasicDir + #PS$
	EndIf

	sFile = sPureBasicDir + "Compilers" + #PS$ + "APIFunctionListing.txt"

	If FileSize(sFile) < 0
		sFile = sPureBasicDir + "compilers" + #PS$ + "APIFunctionListing.txt"
	EndIf

	If FileSize(sFile) < 0
		sFile = sPureBasicDir + "APIFunctionListing.txt"		; given the Compilers folder itself
	EndIf

	ProcedureReturn sFile
EndProcedure

; --------------------------------------------------------------------------------------------
; The file
; --------------------------------------------------------------------------------------------

; [ZC-PBNamesHdr] tabs that take a line of iLen characters on to column iCol (tab width 4, as the IDE)
Procedure.s sZC_PBN_Tabs(iLen.i, iCol.i)
	Protected sTabs.s

	Repeat
		sTabs	+ #TAB$
		iLen	= (iLen / 4 + 1) * 4
	Until iLen >= iCol

	ProcedureReturn sTabs
EndProcedure

; ZC_PBNames.txt: a header, then [functions] [constants] [structures] [interfaces] [api], one name a line, sorted
Procedure.b bZC_PBN_WriteFile(sFile.s)
	Protected iFile.i, iKind.i, sKind.s, sSection.s
	Protected NewList lNames.s()

	iFile = CreateFile(#PB_Any, sFile)

	If iFile = 0
		ProcedureReturn #False
	EndIf

	; [ZC-PBNamesHdr] how many of each kind, for the header
	Protected Dim aCount.i(5)

	ForEach sZCPBNames()
		iKind = FindString("fcsia", sZCPBNames())

		If iKind
			aCount(iKind) + 1
		EndIf

	Next

	WriteStringFormat(iFile, #PB_UTF8)
	WriteStringN(iFile, "; ZC_PBNames.txt - the names PureBasic owns (E-PBIde's Code Styler never gives one of them to a variable or procedure)", #PB_UTF8)
	WriteStringN(iFile, "; " + sZCPBNamesFrom, #PB_UTF8)
	WriteStringN(iFile, "; made " + FormatDate("%dd/%mm/%yyyy %hh:%ii", Date()) + " - " + Str(MapSize(sZCPBNames())) + " names. Made again by Build Setup ('Then write PureBasic's names for the tools') or E-PBIde's Tools > Export PureBasic Names...", #PB_UTF8)
	WriteStringN(iFile, ";", #PB_UTF8)
	WriteStringN(iFile, "; The sections - one name a line, in lower case (PureBasic doesn't care about case), sorted A-Z:", #PB_UTF8)
	WriteStringN(iFile, ";", #PB_UTF8)

	For iKind = 1 To 5
		sSection = ";   [" + StringField("functions,constants,structures,interfaces,api", iKind, ",") + "]"
		sSection + sZC_PBN_Tabs(Len(sSection), 20)
		sKind = Str(aCount(iKind))
		sSection + sKind + sZC_PBN_Tabs(Len(sKind) + 20, 28)

		Select iKind
			Case 1 : sSection + "PureBasic's commands, and those of any user libraries installed - e.g. openwindow, windowid, readfile"
			Case 2 : sSection + "every constant the compiler knows, with its # - PureBasic's (#pb_any, #white) and Windows' from the residents (#wm_paint, #mb_ok)"
			Case 3 : sSection + "the structures in the residents - e.g. point, rect, msg"
			Case 4 : sSection + "the interfaces in the residents (mostly COM) - e.g. iunknown, idispatch"
			Case 5 : sSection + "the Windows API functions PureBasic knows, with their _ - e.g. messagebox_, sendmessage_ (Compilers\APIFunctionListing.txt)"
		EndSelect

		WriteStringN(iFile, sSection, #PB_UTF8)
	Next

	WriteStringN(iFile, ";", #PB_UTF8)
	WriteStringN(iFile, "; Each name is in one section only (the first kind it was found as). Names only: no prototypes, no constant values.", #PB_UTF8)
	WriteStringN(iFile, "; Reading it: skip empty lines and lines starting with ; - a line [name] starts a section, every other line is one name.", #PB_UTF8)
	WriteStringN(iFile, "; Where it is read: next to the standalone tools' exes (<PureBasic>\ZC_Tools\ZC_PBNames.txt). Inside E-PBIde the IDE's", #PB_UTF8)
	WriteStringN(iFile, "; own lists are used, so this file is for the tools - and for keeping the names of each PureBasic version on GitHub.", #PB_UTF8)
	FreeArray(aCount())

	For iKind = 1 To 5
		sKind		= StringField("f,c,s,i,a", iKind, ",")
		sSection	= StringField("functions,constants,structures,interfaces,api", iKind, ",")
		ClearList(lNames())

		ForEach sZCPBNames()

			If sZCPBNames() = sKind
				AddElement(lNames())
				lNames() = MapKey(sZCPBNames())
			EndIf

		Next

		SortList(lNames(), #PB_Sort_Ascending | #PB_Sort_NoCase)
		WriteStringN(iFile, "", #PB_UTF8)
		WriteStringN(iFile, "[" + sSection + "]", #PB_UTF8)

		ForEach lNames()
			WriteStringN(iFile, lNames(), #PB_UTF8)
		Next

	Next

	CloseFile(iFile)
	FreeList(lNames())
	ProcedureReturn #True
EndProcedure

; reads ZC_PBNames.txt into sZCPBNames(). Returns how many names.
Procedure.i iZC_PBN_ReadFile(sFile.s)
	Protected iFile.i, sLine.s, sKind.s, iAdded.i

	iFile = ReadFile(#PB_Any, sFile, #PB_File_SharedRead)

	If iFile = 0
		ProcedureReturn 0
	EndIf

	ReadStringFormat(iFile)

	While Eof(iFile) = 0
		sLine = Trim(ReadString(iFile, #PB_UTF8))

		If sLine = ""
			Continue
		EndIf

		If Left(sLine, 1) = ";"

			If sZCPBNamesFrom = "" And iAdded = 0 And Left(sLine, 12) = "; PureBasic "		; [ZC-PBNamesHdr] the version line (the first line has "PureBasic" in it too)
				sZCPBNamesFrom = Trim(Mid(sLine, 2))
			EndIf

			Continue
		EndIf

		Select LCase(sLine)
			Case "[functions]"	: sKind = "f"	: Continue
			Case "[constants]"	: sKind = "c"	: Continue
			Case "[structures]"	: sKind = "s"	: Continue
			Case "[interfaces]"	: sKind = "i"	: Continue
			Case "[api]"		: sKind = "a"	: Continue
		EndSelect

		If sKind <> ""
			ZC_PBN_Add(sLine, sKind)
			iAdded + 1
		EndIf

	Wend

	CloseFile(iFile)
	ProcedureReturn iAdded
EndProcedure

; --------------------------------------------------------------------------------------------
; Getting them (once)
; --------------------------------------------------------------------------------------------

Procedure ZC_PBN_Load()

	If bZCPBNamesLoaded
		ProcedureReturn
	EndIf

	bZCPBNamesLoaded = #True

	CompilerIf Defined(ZC_Tool, #PB_Constant)
		; the tool: the file next to it, else the compiler that started it
		Protected sCompiler.s = GetEnvironmentVariable("PB_TOOL_Compiler")

		If iZC_PBN_ReadFile(GetPathPart(ProgramFilename()) + "ZC_PBNames.txt") = 0 And sCompiler <> ""
			iZC_PBN_FromCompiler(sCompiler)
			iZC_PBN_FromApiFile(sZC_PBN_ApiFile(GetPathPart(sCompiler)))
		EndIf

	CompilerElseIf Defined(PUREBASIC_IDE, #PB_Constant)
		; E-PBIde: the lists it already has (filled when its compiler started) - its compiler is never asked again
		Protected i.i

		sZCPBNamesFrom = DefaultCompiler\VersionString$

		For i = 0 To NbBasicFunctions - 1
			ZC_PBN_Add(BasicFunctions(i)\Name$, "f")
		Next

		For i = 0 To ConstantListSize - 1
			ZC_PBN_Add(ConstantList(i), "c")
		Next

		For i = 0 To StructureListSize - 1
			ZC_PBN_Add(StructureList(i), "s")
		Next

		For i = 0 To InterfaceListSize - 1
			ZC_PBN_Add(InterfaceList(i), "i")
		Next

		For i = 0 To NbAPIFunctions - 1
			ZC_PBN_Add(APIFunctions(i)\Name$ + "_", "a")
		Next

		If NbBasicFunctions = 0
			bZCPBNamesLoaded = #False		; its compiler hasn't started yet: asked again next time
		EndIf

	CompilerEndIf

EndProcedure

; frees the names (E-PBIde: ZC_FreeAll(); the tools: before End)
Procedure ZC_PBN_Free()
	FreeMap(sZCPBNames())
	FreeMap(sZCPBNamesCase())	; [ZC-LintClash]
EndProcedure

; Build Setup: asks sCompiler (and reads its API list), writes sFile. Returns how many names (0 = failed).
Procedure.i iZC_PBN_MakeFile(sCompiler.s, sFile.s)
	Protected iCount.i

	ClearMap(sZCPBNames())
	ClearMap(sZCPBNamesCase())	; [ZC-LintClash]
	sZCPBNamesFrom = ""

	If iZC_PBN_FromCompiler(sCompiler) = 0
		ProcedureReturn 0
	EndIf

	iZC_PBN_FromApiFile(sZC_PBN_ApiFile(GetPathPart(sCompiler)))
	iCount = MapSize(sZCPBNames())

	If bZC_PBN_WriteFile(sFile) = #False
		iCount = 0
	EndIf

	ClearMap(sZCPBNames())
	ClearMap(sZCPBNamesCase())	; [ZC-LintClash]
	ProcedureReturn iCount
EndProcedure

CompilerIf Defined(PUREBASIC_IDE, #PB_Constant) And Defined(ZC_Tool, #PB_Constant) = #False

	; Tools > Export PureBasic Names...: the IDE's lists into a ZC_PBNames.txt you choose
	Procedure ZC_PBN_Export()
		Protected sFile.s, sDir.s = PureBasicPath$ + "ZC_Tools" + #PS$

		If FileSize(sDir) <> -2
			sDir = PureBasicPath$
		EndIf

		sFile = SaveFileRequester("Export PureBasic Names  v" + #ZC_Ver_PBNames$, sDir + "ZC_PBNames.txt", "Text (*.txt)|*.txt|All files (*.*)|*.*", 0)

		If sFile = ""
			ProcedureReturn
		EndIf

		If GetExtensionPart(sFile) = "" And SelectedFilePattern() = 0
			sFile + ".txt"
		EndIf

		ZC_PBN_Load()

		If MapSize(sZCPBNames()) = 0
			MessageRequester("Export PureBasic Names", "No names yet - the compiler hasn't started. Try again in a moment.", #PB_MessageRequester_Warning)
		ElseIf bZC_PBN_WriteFile(sFile)
			MessageRequester("Export PureBasic Names", Str(MapSize(sZCPBNames())) + " names written to" + #NewLine + sFile, #PB_MessageRequester_Info)
		Else
			MessageRequester("Export PureBasic Names", "Couldn't write" + #NewLine + sFile, #PB_MessageRequester_Error)
		EndIf

	EndProcedure

CompilerEndIf

CompilerEndIf
