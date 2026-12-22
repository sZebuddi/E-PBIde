; --------------------------------------------------------------------------------------------
;  [ZC-Licence] Copyright (c) 2026 Zeb (github.com/sZebuddi). Written by Zeb & Claude.
;  Part of an unofficial modified PureBasic IDE. Licensed under the GNU GPL v3 -
;  see LICENSE in the project root. Not made or supported by Fantaisie Software.
;  [ZC-Credit] Extra term (GPL v3 s.7b): keep the Zeb & Claude credit - see ZC-NOTICE.txt.
; --------------------------------------------------------------------------------------------
;  [ZC-Tools] New file - added by Zeb & Claude, 2026-11-10
;  Last updated : 25/11/2026 09:16 UK   (version 4 - [ZC-DlgLang] iZC_DlgLang_CatchXML() stand-in);  13/11/2026 UK   (version 3 - [ZC-RetType] sZC_EditorNL(), as renamed in ZC_FileHeader.pb)  (v2: the b... procedures return .b)
;
;  The shared part of the standalone tools (Code Styler, Translate, Flow Chart). Each tool runs from
;  Tools > Configure Tools of ANY PureBasic IDE (the official one too) and uses the very same source
;  files as E-PBIde (..\PureBasicIDE\ZC_CodeStyle.pb, ZC_Translate.pb, ZC_FlowChart.pb), so there
;  is one copy of each to keep up to date.
;
;  Those files were written for the inside of the IDE: they read *ActiveSource, FileList(),
;  ProjectFiles(), call ChangeStatus(), ChangeActiveLine() ... This file gives them small stand-ins:
;   - the source is put into a hidden ScintillaGadget, so the code that reads and changes the
;     editor works unchanged; at the end the text goes back into %TEMPFILE and the IDE reloads it
;     ("Reload Source after the tool has finished: into the current source")
;   - the project (PB_TOOL_Project) is read from its .pbp, for ProjectFiles()
;   - a jump to a line goes to the IDE's own editor (Windows: messages to PB_TOOL_Scintilla,
;     with the light blue box round the line; elsewhere / another file: the IDE is run with
;     --line <n> <file>, which hands it to the IDE that is already open)
;   - the IDE's Edit > Auto Indent is redone here (ZC_Tool_Indent()), as a tool can't press it
;   - dark: when the IDE's preferences say "Enable Dark Mode appearance" (E-PBIde), DarkMode.pbi
;
;  Command line every tool takes (Tools > Configure Tools > Arguments):   "%TEMPFILE" "%FILE"
;  See ZC_Tools-README.txt for setting them up.
; --------------------------------------------------------------------------------------------

CompilerIf Defined(ZC_Tool, #PB_Constant) = #False
	#ZC_Tool = 1			; the IDE never defines it: ZC_FlowChart.pb leaves its IDE side out when it is set
CompilerEndIf

; the IDE's CompilerFlags.pb names, used by ZC_Translate.pb
CompilerIf Defined(CompileWindows, #PB_Constant) = #False

	CompilerIf #PB_Compiler_OS = #PB_OS_Windows
		#CompileWindows	= 1
	CompilerElse
		#CompileWindows	= 0
	CompilerEndIf

	CompilerIf #PB_Compiler_OS = #PB_OS_MacOS
		#CompileMac		= 1
	CompilerElse
		#CompileMac		= 0
	CompilerEndIf

	CompilerIf #PB_Compiler_OS = #PB_OS_Linux
		#CompileLinux	= 1
	CompilerElse
		#CompileLinux	= 0
	CompilerEndIf

CompilerEndIf

XIncludeFile #PB_Compiler_FilePath + "../PureBasicConfigPath.pb"				; PureBasicConfigPath() - where ZC_Translate.prefs is kept
XIncludeFile #PB_Compiler_FilePath + "../PureBasicIDE/ZC_CodeStyleOpts.pbi"		; Structure ZC_CSOpts, Global stZCCS

CompilerIf #PB_Compiler_OS = #PB_OS_Windows
	XIncludeFile #PB_Compiler_FilePath + "../PureBasicIDE/Module_DarkMode.pbi"	; the IDE's own dark mode
	DisableExplicit		; the module has an EnableExplicit inside (the IDE code does not use it)
CompilerEndIf


; --------------------------------------------------------------------------------------------
; The IDE's names, in the small form these files need
; --------------------------------------------------------------------------------------------

Structure ZC_ToolParser
	Encoding.i					; 0 = ASCII, 1 = UTF-8 (the hidden editor is always UTF-8)
EndStructure

Structure SourceFile			; the few fields of the IDE's SourceFile the files read
	FileName$
	EditorGadget.i
	IsCode.i
	CurrentLine.i
	Parser.ZC_ToolParser
EndStructure

Structure ZC_ToolProjFile
	FileName$
EndStructure

Global NewList FileList.SourceFile()		; one element: the source the tool was started for
Global NewList ProjectFiles.ZC_ToolProjFile()
Global *ActiveSource.SourceFile
Global *ProjectInfo.SourceFile				; always 0 (no project tab here)
Global IsProject.i							; #True when the IDE has a project open (PB_TOOL_Project)
Global bZCBulkLoad.i, bZCStartup.i			; ZC_CodeStyleNote() looks at these (always 0 here)

#WINDOW_Main = 0							; a hidden window the size and place of the IDE's, the parent of the tool's windows

; what the tool was started with
Global sZCToolName.s						; "Code Styler", "Translate", "Flow Chart"
Global sZCToolTemp.s						; %TEMPFILE: the source as it is in the editor (may be unsaved), "" = none
Global sZCToolFile.s						; %FILE: its file name, "" = never saved
Global sZCToolIDE.s							; PB_TOOL_IDE: the IDE's exe, for --line jumps
Global sZCToolProject.s						; PB_TOOL_Project: the project file, "" = none
Global sZCToolPrefs.s						; PB_TOOL_Preferences: the IDE's preferences file
Global iZCToolLine.i						; PB_TOOL_Cursor: the editor's cursor line (1 based)
Global hZCToolSci.i							; PB_TOOL_Scintilla: the IDE's editor (Windows), 0 = not known
Global hZCToolMain.i						; PB_TOOL_MainWindow: the IDE's window (Windows), 0 = not known
Global iZCToolSci.i							; the hidden ScintillaGadget holding the source
Global sZCToolOriginal.s					; the source as it came in (to see if it changed)
Global bZCToolBom.i							; %TEMPFILE had a BOM
Global sZCToolPending.s						; LoadSourceFile() was asked for this file (opened by ChangeActiveLine() or at the end)
Global bZCToolBox.i							; the box is drawn in the IDE's editor

#ZC_Tool_BoxIndicator = 9					; same indicator as ZC_Translate.pb's box (#ZC_TR_Indicator)


; --------------------------------------------------------------------------------------------
; Little helpers
; --------------------------------------------------------------------------------------------

Procedure.s sZC_Tool_Quote(sText.s)
	ProcedureReturn #DQUOTE$ + sText + #DQUOTE$
EndProcedure

; the same file? (case and / \ don't matter)
Procedure.b bZC_Tool_SameFile(sA.s, sB.s)	; [ZC-Tools] .b - a yes/no answer (was .i)
	ProcedureReturn Bool(sA <> "" And LCase(ReplaceString(sA, "\", "/")) = LCase(ReplaceString(sB, "\", "/")))
EndProcedure

; a whole text file, in the format its BOM says (UTF-8 when it has none)
Procedure.s sZC_Tool_ReadText(sFile.s, *bBom.Integer = 0)
	Protected iFile.i, iFormat.i, sText.s

	iFile = ReadFile(#PB_Any, sFile, #PB_File_SharedRead)

	If iFile = 0
		ProcedureReturn ""
	EndIf

	iFormat = ReadStringFormat(iFile)

	If *bBom
		*bBom\i = Bool(Loc(iFile) > 0)
	EndIf

	If iFormat <> #PB_Ascii And iFormat <> #PB_Unicode
		iFormat = #PB_UTF8
	EndIf

	sText = ReadString(iFile, iFormat | #PB_File_IgnoreEOL)
	CloseFile(iFile)
	ProcedureReturn sText
EndProcedure

; the hidden editor's text
Procedure.s sZC_Tool_SciText()
	Protected iLength.i, *pBuffer, sText.s

	iLength		= ScintillaSendMessage(iZCToolSci, #SCI_GETLENGTH, 0, 0)
	*pBuffer	= AllocateMemory(iLength + 1)

	If *pBuffer
		ScintillaSendMessage(iZCToolSci, #SCI_GETTEXT, iLength + 1, *pBuffer)
		sText = PeekS(*pBuffer, iLength, #PB_UTF8 | #PB_ByteLength)
		FreeMemory(*pBuffer)
	EndIf

	ProcedureReturn sText
EndProcedure

; a text into the hidden editor (own buffer, freed straight after - see [ZC-StylerFix] in ZC_CodeStyle.pb)
Procedure ZC_Tool_SetSciText(sText.s)
	Protected *pText = AllocateMemory(StringByteLength(sText, #PB_UTF8) + 1)

	If *pText
		PokeS(*pText, sText, -1, #PB_UTF8)
		ScintillaSendMessage(iZCToolSci, #SCI_SETTEXT, 0, *pText)
		FreeMemory(*pText)
	EndIf

EndProcedure

; the project's files from its .pbp (XML: <file name="relative path">)
Procedure ZC_Tool_ReadProjectNode(*Node, sFolder.s)
	Protected *Child, sName.s

	While *Node

		If XMLNodeType(*Node) = #PB_XML_Normal

			If LCase(GetXMLNodeName(*Node)) = "file"
				sName = GetXMLAttribute(*Node, "name")

				If sName <> ""

					If Mid(sName, 2, 1) <> ":" And Left(sName, 1) <> "\" And Left(sName, 1) <> "/"
						sName = sFolder + sName
					EndIf

					AddElement(ProjectFiles())
					ProjectFiles()\FileName$ = sName
				EndIf

			EndIf

			*Child = ChildXMLNode(*Node)

			If *Child
				ZC_Tool_ReadProjectNode(*Child, sFolder)
			EndIf

		EndIf

		*Node = NextXMLNode(*Node)
	Wend

EndProcedure

Procedure ZC_Tool_ReadProject()
	Protected iXml.i

	ClearList(ProjectFiles())
	IsProject = #False

	If sZCToolProject = "" Or FileSize(sZCToolProject) < 0
		ProcedureReturn
	EndIf

	iXml = LoadXML(#PB_Any, sZCToolProject)

	If iXml

		If XMLStatus(iXml) = #PB_XML_Success
			ZC_Tool_ReadProjectNode(MainXMLNode(iXml), GetPathPart(sZCToolProject))
			IsProject = Bool(ListSize(ProjectFiles()) > 0)
		EndIf

		FreeXML(iXml)
	EndIf

EndProcedure

; dark mode when the IDE has it on (E-PBIde: Preferences > General > "Enable Dark Mode appearance")
Procedure ZC_Tool_Dark(sPrefs.s)
	CompilerIf #PB_Compiler_OS = #PB_OS_Windows
		Protected bDark.i

		If sPrefs <> "" And OpenPreferences(sPrefs)
			PreferenceGroup("Global")
			bDark = ReadPreferenceLong("DisplayDarkMode", 0)		; the official Windows IDE has no such key: light
			ClosePreferences()
		EndIf

		If bDark
			DarkMode::Enable()
		EndIf

	CompilerEndIf
EndProcedure


; --------------------------------------------------------------------------------------------
; The box round a line, and jumping to a line, in the IDE's editor
; --------------------------------------------------------------------------------------------

Procedure ZC_Tool_ClearBox()
	CompilerIf #PB_Compiler_OS = #PB_OS_Windows

		If bZCToolBox And hZCToolSci And IsWindow_(hZCToolSci)
			SendMessage_(hZCToolSci, #SCI_SETINDICATORCURRENT, #ZC_Tool_BoxIndicator, 0)
			SendMessage_(hZCToolSci, #SCI_INDICATORCLEARRANGE, 0, SendMessage_(hZCToolSci, #SCI_GETLENGTH, 0, 0))
		EndIf

		bZCToolBox = #False
	CompilerEndIf
EndProcedure

; show the line (1 based) of a file in the IDE, iTop lines from the top (a negative number, like ChangeActiveLine())
; bActivate = bring the IDE to the front
Procedure ZC_Tool_Goto(sFile.s, iLine.i, iTop.i = -5, bActivate.i = #False)
	Protected bOwn.i = Bool(sFile = "" Or bZC_Tool_SameFile(sFile, sZCToolFile))

	CompilerIf #PB_Compiler_OS = #PB_OS_Windows
		Protected iStart.i, iEnd.i, iFirst.i

		If bOwn And hZCToolSci And IsWindow_(hZCToolSci)		; the source the tool was started for: straight into its editor
			ZC_Tool_ClearBox()
			SendMessage_(hZCToolSci, #SCI_ENSUREVISIBLE, iLine - 1, 0)		; unfold it if it was folded
			iFirst = iLine - 1 + iTop

			If iFirst < 0
				iFirst = 0
			EndIf

			SendMessage_(hZCToolSci, #SCI_SETFIRSTVISIBLELINE, iFirst, 0)

			; the light blue box (as ZC_TR_MarkLine() draws it), not a selection, so a key pressed by mistake can't delete the line
			SendMessage_(hZCToolSci, #SCI_INDICSETSTYLE,	#ZC_Tool_BoxIndicator, 7)					; 7 = INDIC_ROUNDBOX
			SendMessage_(hZCToolSci, #SCI_INDICSETFORE,	#ZC_Tool_BoxIndicator, RGB(60, 200, 255))
			SendMessage_(hZCToolSci, 2523,					#ZC_Tool_BoxIndicator, 40)					; SCI_INDICSETALPHA
			SendMessage_(hZCToolSci, 2558,					#ZC_Tool_BoxIndicator, 255)					; SCI_INDICSETOUTLINEALPHA
			SendMessage_(hZCToolSci, #SCI_SETINDICATORCURRENT, #ZC_Tool_BoxIndicator, 0)
			iStart	= SendMessage_(hZCToolSci, #SCI_GETLINEINDENTPOSITION, iLine - 1, 0)
			iEnd	= SendMessage_(hZCToolSci, #SCI_GETLINEENDPOSITION, iLine - 1, 0)

			If iEnd <= iStart
				iStart = SendMessage_(hZCToolSci, #SCI_POSITIONFROMLINE, iLine - 1, 0)
			EndIf

			SendMessage_(hZCToolSci, #SCI_INDICATORFILLRANGE, iStart, iEnd - iStart)
			SendMessage_(hZCToolSci, #SCI_GOTOPOS, iStart, 0)
			bZCToolBox = #True

			If bActivate And hZCToolMain
				SetForegroundWindow_(hZCToolMain)
			EndIf

			ProcedureReturn
		EndIf

	CompilerEndIf

	; another file (or not Windows): the IDE opens it at the line (a second IDE hands it to the one already open)
	If sFile = ""
		sFile = sZCToolFile
	EndIf

	If sZCToolIDE <> "" And sFile <> ""
		RunProgram(sZCToolIDE, "--line " + Str(iLine) + " " + sZC_Tool_Quote(sFile), GetPathPart(sFile))
	EndIf

EndProcedure

; a file asked for by LoadSourceFile() that no ChangeActiveLine() opened: open it in the IDE now
Procedure ZC_Tool_OpenPending()

	If sZCToolPending <> "" And sZCToolIDE <> "" And bZC_Tool_SameFile(sZCToolPending, sZCToolFile) = #False
		RunProgram(sZCToolIDE, sZC_Tool_Quote(sZCToolPending), GetPathPart(sZCToolPending))
	EndIf

	sZCToolPending = ""
EndProcedure


; --------------------------------------------------------------------------------------------
; Auto Indent (what the IDE's Edit > Auto Indent does, with its default keyword rules)
; --------------------------------------------------------------------------------------------

; the change a keyword at the start of a statement makes: *iBefore to its own line, *iAfter to the lines after it
Procedure.b bZC_Tool_IndentWord(sWord.s, *iBefore.Integer, *iAfter.Integer)	; [ZC-Tools] .b - a yes/no answer (was .i)
	Protected iB.i, iA.i

	Select LCase(sWord)
		Case "if", "for", "foreach", "while", "repeat", "with", "procedure", "procedurec", "proceduredll", "procedurecdll",
		     "structure", "structureunion", "interface", "enumeration", "enumerationbinary", "datasection", "macro",
		     "module", "declaremodule", "import", "importc", "compilerif"
			iB = 0	: iA = 1
		Case "else", "elseif", "case", "default", "compilerelse", "compilerelseif", "compilercase", "compilerdefault"
			iB = -1	: iA = 1
		Case "endif", "next", "wend", "until", "forever", "endwith", "endprocedure", "endstructure", "endstructureunion",
		     "endinterface", "endenumeration", "enddatasection", "endmacro", "endmodule", "enddeclaremodule", "endimport",
		     "compilerendif"
			iB = -1	: iA = 0
		Case "select", "compilerselect"
			iB = 0	: iA = 2
		Case "endselect", "compilerendselect"
			iB = -2	: iA = 0
		Default
			ProcedureReturn #False
	EndSelect

	*iBefore\i	= iB
	*iAfter\i	= iA
	ProcedureReturn #True
EndProcedure

; the first word of every statement on a line (statements split by ":", strings and the comment skipped)
; -> the indent of this line (*iLineLevel) and the level after it (*iLevel); returns the last char of the code
Procedure.s sZC_Tool_IndentLine(sLine.s, *iLevel.Integer, *iLineLevel.Integer)
	Protected iPos.i = 1, iLen.i = Len(sLine), iC.i, bStart.i = #True, bFirst.i = #True, iWordStart.i
	Protected iBefore.i, iAfter.i, sWord.s, sLast.s

	*iLineLevel\i = *iLevel\i

	While iPos <= iLen
		iC = Asc(Mid(sLine, iPos, 1))

		If iC = ' ' Or iC = 9
			iPos + 1
			Continue
		EndIf

		If iC = ';'											; the comment: the rest of the line
			Break
		EndIf

		sLast = Chr(iC)

		If bStart And (iC = '_' Or (iC >= 'a' And iC <= 'z') Or (iC >= 'A' And iC <= 'Z'))
			iWordStart = iPos

			While iPos <= iLen
				iC = Asc(Mid(sLine, iPos, 1))
				If iC = '_' Or (iC >= 'a' And iC <= 'z') Or (iC >= 'A' And iC <= 'Z') Or (iC >= '0' And iC <= '9') : iPos + 1 : Else : Break : EndIf
			Wend

			sWord	= Mid(sLine, iWordStart, iPos - iWordStart)
			sLast	= Right(sWord, 1)
			bStart	= #False

			If bZC_Tool_IndentWord(sWord, @iBefore, @iAfter)

				If bFirst
					*iLineLevel\i = *iLevel\i + iBefore			; the first keyword moves its own line
				EndIf

				*iLevel\i + iBefore + iAfter
			EndIf

			bFirst = #False
			Continue
		EndIf

		bStart	= #False
		bFirst	= #False

		If iC = 34											; a string ("..." or ~"..." with \" inside)

			If iPos > 1 And Mid(sLine, iPos - 1, 1) = "~"
				iPos + 1

				While iPos <= iLen And Mid(sLine, iPos, 1) <> #DQUOTE$
					If Mid(sLine, iPos, 1) = "\" : iPos + 1 : EndIf
					iPos + 1
				Wend

			Else
				iPos = FindString(sLine, #DQUOTE$, iPos + 1)
				If iPos = 0 : iPos = iLen : EndIf
			EndIf

		ElseIf iC = 39										; 'c' (a character)
			iPos = FindString(sLine, "'", iPos + 1)
			If iPos = 0 : iPos = iLen : EndIf
		ElseIf iC = ':'

			If Mid(sLine, iPos + 1, 1) = ":"				; Module::Name
				iPos + 1
			ElseIf iPos = 1 Or Mid(sLine, iPos - 1, 1) <> ":"
				bStart = #True								; a new statement
			EndIf

		EndIf

		iPos + 1
	Wend

	If *iLevel\i < 0		: *iLevel\i = 0		: EndIf
	If *iLineLevel\i < 0	: *iLineLevel\i = 0	: EndIf
	ProcedureReturn sLast
EndProcedure

; spaces and tabs off both ends
Procedure.s sZC_Tool_TrimWS(sText.s)
	Protected iFirst.i = 1, iLast.i = Len(sText)

	While iFirst <= iLast And (Mid(sText, iFirst, 1) = " " Or Mid(sText, iFirst, 1) = #TAB$)
		iFirst + 1
	Wend

	While iLast >= iFirst And (Mid(sText, iLast, 1) = " " Or Mid(sText, iLast, 1) = #TAB$)
		iLast - 1
	Wend

	ProcedureReturn Mid(sText, iFirst, iLast - iFirst + 1)
EndProcedure

; re-indent a whole text: tabs, or spaces the width the file already uses
Procedure.s sZC_Tool_IndentText(sText.s, sNL.s)
	Protected NewList liLines.s()
	Protected iPos.i = 1, iEnd.i, iTabs.i, iSpaces.i, iWidth.i = 999, iCount.i, sLine.s, sLead.s, sTrim.s
	Protected iLevel.i, iLineLevel.i, sUnit.s, sOut.s, sLast.s, bGoesOn.i, iTail.i

	Repeat
		iEnd = FindString(sText, #LF$, iPos)
		AddElement(liLines())

		If iEnd
			liLines()	= RTrim(Mid(sText, iPos, iEnd - iPos), #CR$)
			iPos		= iEnd + 1
		Else
			liLines()	= RTrim(Mid(sText, iPos), #CR$)
		EndIf

	Until iEnd = 0

	; what the file indents with now
	ForEach liLines()
		sLine = liLines()

		If Left(sLine, 1) = #TAB$
			iTabs + 1
		ElseIf Left(sLine, 1) = " " And Trim(sLine) <> ""
			iSpaces + 1
			iCount = Len(sLine) - Len(LTrim(sLine, " "))
			If iCount < iWidth : iWidth = iCount : EndIf
		EndIf

	Next

	If iSpaces > iTabs
		If iWidth < 1 Or iWidth > 8 : iWidth = 2 : EndIf
		sUnit = Space(iWidth)
	Else
		sUnit = #TAB$
	EndIf

	ForEach liLines()
		sLine	= liLines()
		sTrim	= sZC_Tool_TrimWS(sLine)

		If bGoesOn													; the line before goes on onto this one: left as it is
			sLast = sZC_Tool_IndentLine(sLine, @iLevel, @iLineLevel)
		ElseIf sTrim = ""
			sLine = ""
			sLast = ""
		Else
			sLast	= sZC_Tool_IndentLine(sLine, @iLevel, @iLineLevel)
			sLead	= ""

			For iCount = 1 To iLineLevel
				sLead + sUnit
			Next

			sLine = sLead + sTrim
		EndIf

		; a line ending in , + - * / | & ( or And / Or goes on onto the next one
		bGoesOn = Bool(FindString(",+-*/|&(=", sLast) Or LCase(Right(RTrim(StringField(sTrim, 1, ";")), 4)) = " and" Or LCase(Right(RTrim(StringField(sTrim, 1, ";")), 3)) = " or")
		If sLast = "" : bGoesOn = #False : EndIf

		sOut + sLine
		iTail + 1

		If iTail < ListSize(liLines())
			sOut + sNL
		EndIf

	Next

	FreeList(liLines())
	ProcedureReturn sOut
EndProcedure

; Edit > Auto Indent on the hidden editor's text
Procedure ZC_Tool_Indent()
	Protected sNL.s = #CRLF$

	Select ScintillaSendMessage(iZCToolSci, #SCI_GETEOLMODE, 0, 0)
		Case 1 : sNL = #CR$
		Case 2 : sNL = #LF$
	EndSelect

	ZC_Tool_SetSciText(sZC_Tool_IndentText(sZC_Tool_SciText(), sNL))
EndProcedure


; --------------------------------------------------------------------------------------------
; Stand-ins for the IDE procedures the files call
; --------------------------------------------------------------------------------------------

Procedure ChangeStatus(Text$, Time = 0)		; the IDE's status bar: a message box here (not for "done", the IDE shows the result)
	If FindString(LCase(Text$), "done") = 0
		MessageRequester(sZCToolName, Text$, #PB_MessageRequester_Info)
	EndIf
EndProcedure

Procedure DispatchEvent(Event)				; the IDE's other windows: none here
EndProcedure

Procedure FullSourceScan(*Source)			; the IDE's panels: none here
EndProcedure

Procedure UpdateProcedureList()
EndProcedure

Procedure UpdateVariableViewer()
EndProcedure

Procedure SelectAll()						; Edit > Select All: ZC_Tool_Indent() does the whole text anyway
EndProcedure

Procedure AutoIndent()						; Edit > Auto Indent
	ZC_Tool_Indent()
EndProcedure

Procedure.s sZC_EditorNL(*Source.SourceFile)	; ZC_FileHeader.pb's: the editor's line end	; [ZC-RetType] renamed, the prefix now matches the return type (was ZC_EditorNL)
	Select ScintillaSendMessage(*Source\EditorGadget, #SCI_GETEOLMODE, 0, 0)
		Case 1 : ProcedureReturn #CR$
		Case 2 : ProcedureReturn #LF$
	EndSelect

	ProcedureReturn #CRLF$
EndProcedure


Procedure DiffSourceToFile(*Source, File$)	; the IDE's Compare window isn't here: the styled copy opens in the IDE instead
	If sZCToolIDE <> "" And FileSize(File$) >= 0
		RunProgram(sZCToolIDE, sZC_Tool_Quote(File$), GetPathPart(File$))
		MessageRequester(sZCToolName, "The styled copy is opened in the IDE as" + #LF$ + GetFilePart(File$) + #LF$ + #LF$ + "(compare it there, e.g. File > Compare Files, then come back here)", #PB_MessageRequester_Info)
	EndIf
EndProcedure

Procedure LoadSourceFile(File$)				; opened by ChangeActiveLine() (with the line) or at the end (ZC_Tool_OpenPending())
	sZCToolPending = File$
	ProcedureReturn 1
EndProcedure

Procedure FindSourceFile(FileName$)			; only the tool's own source is "open"
	ForEach FileList()
		If bZC_Tool_SameFile(FileList()\FileName$, FileName$)
			ProcedureReturn @FileList()
		EndIf
	Next

	ProcedureReturn 0
EndProcedure

Procedure ChangeActiveLine(Line, TopOffset)	; Line is 1 based, TopOffset as the IDE's (-5 = 5 lines above it)
	Protected sFile.s = sZCToolPending

	sZCToolPending = ""
	ZC_Tool_Goto(sFile, Line, TopOffset)
EndProcedure


; --------------------------------------------------------------------------------------------
; Start and end
; --------------------------------------------------------------------------------------------


; reads the command line and the IDE's PB_TOOL_ variables, opens the hidden window and editor with the source.
; #False = nothing to work on (a message has been shown)
Procedure.b bZC_Tool_Start(sName.s)	; [ZC-Tools] .b - a yes/no answer (was .i)
	Protected sText.s, iX.i = 100, iY.i = 100, iW.i = 1200, iH.i = 800, sCursor.s

	sZCToolName		= sName
	sZCToolTemp		= ProgramParameter(0)
	sZCToolFile		= ProgramParameter(1)
	sZCToolIDE		= GetEnvironmentVariable("PB_TOOL_IDE")
	sZCToolProject	= GetEnvironmentVariable("PB_TOOL_Project")
	sZCToolPrefs	= GetEnvironmentVariable("PB_TOOL_Preferences")
	sCursor			= GetEnvironmentVariable("PB_TOOL_Cursor")		; "line x column"
	iZCToolLine		= Val(StringField(sCursor, 1, "x"))

	If iZCToolLine < 1
		iZCToolLine = 1
	EndIf

	If sZCToolTemp = "" And sZCToolFile = ""
		MessageRequester(sZCToolName, "Run this from the IDE: Tools > Configure Tools > New, with" + #LF$ + #LF$ +
		                              "    Command line:  this program" + #LF$ +
		                              "    Arguments:     " + #DQUOTE$ + "%TEMPFILE" + #DQUOTE$ + " " + #DQUOTE$ + "%FILE" + #DQUOTE$ + #LF$ + #LF$ +
		                              "(ZC_Tools-README.txt says which options to tick)", #PB_MessageRequester_Info)
		ProcedureReturn #False
	EndIf

	If sZCToolTemp <> "" And FileSize(sZCToolTemp) >= 0
		sText = sZC_Tool_ReadText(sZCToolTemp, @bZCToolBom)
	Else
		sZCToolTemp	= ""
		sText		= sZC_Tool_ReadText(sZCToolFile, @bZCToolBom)
	EndIf

	sZCToolOriginal = sText

	CompilerIf #PB_Compiler_OS = #PB_OS_Windows
		Protected stRect.RECT

		hZCToolSci	= Val(GetEnvironmentVariable("PB_TOOL_Scintilla"))
		hZCToolMain	= Val(GetEnvironmentVariable("PB_TOOL_MainWindow"))

		If hZCToolMain And IsWindow_(hZCToolMain) And GetWindowRect_(hZCToolMain, @stRect)
			iX = DesktopUnscaledX(stRect\left)
			iY = DesktopUnscaledY(stRect\top)
			iW = DesktopUnscaledX(stRect\right - stRect\left)
			iH = DesktopUnscaledY(stRect\bottom - stRect\top)
		EndIf

	CompilerEndIf

	ZC_Tool_Dark(sZCToolPrefs)
	ZC_Tool_ReadProject()

	If OpenWindow(#WINDOW_Main, iX, iY, iW, iH, sZCToolName, #PB_Window_Invisible) = 0
		ProcedureReturn #False
	EndIf

	iZCToolSci = ScintillaGadget(#PB_Any, 0, 0, 10, 10, 0)
	ScintillaSendMessage(iZCToolSci, #SCI_SETCODEPAGE, #SC_CP_UTF8, 0)

	If FindString(sText, #CRLF$)
		ScintillaSendMessage(iZCToolSci, #SCI_SETEOLMODE, 0, 0)		; 0 = CRLF
	ElseIf FindString(sText, #LF$)
		ScintillaSendMessage(iZCToolSci, #SCI_SETEOLMODE, 2, 0)		; 2 = LF
	ElseIf FindString(sText, #CR$)
		ScintillaSendMessage(iZCToolSci, #SCI_SETEOLMODE, 1, 0)		; 1 = CR
	EndIf

	ZC_Tool_SetSciText(sText)
	ScintillaSendMessage(iZCToolSci, #SCI_EMPTYUNDOBUFFER, 0, 0)

	AddElement(FileList())
	FileList()\FileName$		= sZCToolFile
	FileList()\EditorGadget		= iZCToolSci
	FileList()\IsCode			= #True
	FileList()\CurrentLine		= iZCToolLine
	FileList()\Parser\Encoding	= 1
	*ActiveSource				= @FileList()
	ProcedureReturn #True
EndProcedure

; the source back for the IDE to reload, when it changed: into %TEMPFILE (or %FILE, with a .bak, when there was none)
; UTF-8, with a BOM when it had one or now has letters ASCII can't hold. Returns #True when it was written.
Procedure.b bZC_Tool_WriteBack()	; [ZC-Tools] .b - a yes/no answer (was .i)
	Protected sText.s = sZC_Tool_SciText(), sFile.s = sZCToolTemp, iFile.i, iC.i, iPos.i, bBom.i = bZCToolBom

	If sText = sZCToolOriginal
		ProcedureReturn #False
	EndIf

	If sFile = ""
		sFile = sZCToolFile

		If sFile = "" Or CopyFile(sFile, sFile + ".bak") = 0
			MessageRequester(sZCToolName, "Could not keep a copy of " + sFile + " - nothing was written.", #PB_MessageRequester_Error)
			ProcedureReturn #False
		EndIf

	EndIf

	If bBom = #False

		For iPos = 1 To Len(sText)
			iC = Asc(Mid(sText, iPos, 1))
			If iC > 127 : bBom = #True : Break : EndIf
		Next

	EndIf

	iFile = CreateFile(#PB_Any, sFile)

	If iFile = 0
		MessageRequester(sZCToolName, "Could not write " + sFile, #PB_MessageRequester_Error)
		ProcedureReturn #False
	EndIf

	If bBom
		WriteStringFormat(iFile, #PB_UTF8)
	EndIf

	WriteString(iFile, sText, #PB_UTF8)
	CloseFile(iFile)
	ProcedureReturn #True
EndProcedure

Procedure ZC_Tool_End()
	ZC_Tool_ClearBox()
	ZC_Tool_OpenPending()

	If IsGadget(iZCToolSci)
		FreeGadget(iZCToolSci)
	EndIf

	If IsWindow(#WINDOW_Main)
		CloseWindow(#WINDOW_Main)
	EndIf

	FreeList(FileList())
	FreeList(ProjectFiles())
EndProcedure

; [ZC-DlgLang] added 25/11/2026 - E-PBIde shows its dialog windows in the IDE's language (ZC_DialogLang.pb); the tools
; are English, so here it is plain CatchXML().
Procedure.i iZC_DlgLang_CatchXML(iXml.i, *pXml, iSize.i)
	ProcedureReturn CatchXML(iXml, *pXml, iSize)
EndProcedure

; IDE Options = PureBasic 6.50 beta 5 (Windows - x64)
; CursorPosition = 666
; FirstLine = 636
; Folding = -------
; EnableXP
; DPIAware