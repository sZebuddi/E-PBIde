; --------------------------------------------------------------------------------------------
;  [ZC-Licence] Copyright (c) 2026 Zeb (github.com/sZebuddi). Written by Zeb & Claude.
;  Part of an unofficial modified PureBasic IDE. Licensed under the GNU GPL v3 -
;  see LICENSE in the project root. Not made or supported by Fantaisie Software.
;  [ZC-Credit] Extra term (GPL v3 s.7b): keep the Zeb & Claude credit - see ZC-NOTICE.txt.
; --------------------------------------------------------------------------------------------
;  [ZC-CSProject] New file - added by Zeb & Claude, 2026-11-14
;  Last updated : 10/12/2026 UK   ([ZC-CSProgress] the progress bar);  25/11/2026 09:14 UK   ([ZC-DlgLang] version 44 the window's texts in the IDE's language);  25/11/2026 00:40 UK   (Code Styler version 43 - [ZC-FormatNoNames] Format Code opens csprojectfmt: no names
;                 list, no Tick all / Untick all, no "Renamed names in it" column; the files list gets the room);
;                 22/11/2026 21:50 UK   (Code Styler version 40 - [ZC-CSPThread] the syntax check (before, the Syntax check button, after Apply)
;                 runs in its own thread: the window shows "checking ..." with Stop check and the IDE carries on (it waited, up to 5
;                 minutes); the check before runs once the window is open, Apply and the check after it while it is still open;
;                 [ZC-CSTiming3] Apply timed inside: .bak copies, the editor (copy, Scintilla, view), SaveSourceFile, HistoryEvent,
;                 closed files, the panels);  22/11/2026 22:40 UK   (Code Styler version 39 - [ZC-CSTiming] each stage timed: %TEMP%\ZC_CodeStyle_Timing.txt);  22/11/2026 19:20 UK   (Code Styler version 37 - [ZC-CSPtrDef] when the check before styling fails only because of
;                 Protected.i *p lines, it is run again on a copy with them fixed (ZC_StyleCheck_<name>.pb next to the main
;                 file, deleted straight after) - passed, styling goes ahead as after a good check);  22/11/2026 18:20 UK   (Code Styler version 37 - [ZC-CSPtrType] [ZC-CSPtrDef] the counts of pointers given .Integer and of Protected.i *p lines fixed in the info line);  20/11/2026 22:00 UK   (Code Styler version 33 - [ZC-CSIdeScope2] the IDE's parser data (every file
;                                  of the project) says the scope of every name, as in a single file). 15/11/2026 11:45 UK   (Code Styler version 14 - [ZC-CSPOpts] the syntax check compiles with the
;                                  target's own compiler options: threadsafe, the debugger, its constants, subsystem, console /
;                                  DLL format and the IDE's #PB_Editor_ counts (the IDE's own source failed: "History_MakeDiff()
;                                  must be compiled with threadsafe switch"). 10:00 (version 12 - [ZC-CSPWarn] Apply asks first when the syntax check
;                                  failed (or couldn't run) before styling: the check after can't tell you then whether
;                                  the styling broke anything. 14/11/2026 15:00 UK (version 9 - [ZC-CSPOnce] a file is read once only: the open
;                                  editor counts too, not just the path's text (the main file was read twice, so its
;                                  second copy lost a declaration's .type); the check's error shows the line with the
;                                  reason (after "in included file ..."). Version 8: the first)
;
;  Code Styler > "Whole project...": every file of the project (with the files they include, even
;  when those aren't in the project), or - with no project open - the source and its includes,
;  styled together:
;    - read as one program, in include order (open sources from the editor, the rest from disk), so
;      a Global or a procedure is renamed in every file that uses it (one source alone can't do
;      that safely); locals are renamed inside their procedure, the layout rules work per file
;    - PureBasic's own syntax check (pbcompiler /CHECK, --check elsewhere) on the main file - the
;      project's default target, or the source - before anything changes and again after Apply.
;      When it passed before and fails after, it offers to put every file back from its .bak copy
;    - one window: the files (tick boxes), every rename (tick boxes, with the file and line),
;      Show differences for the selected file, the check's output
;    - Apply writes each ticked file that changed, a "name.pb.bak" copy of it first; an open source
;      gets the new text in its editor (one Undo step) and is saved
;  A file left unticked isn't written, so a name it shares with ticked files is left as it is in
;  all of them (renaming it elsewhere only would break the program).
;
;  Included at the end of ZC_CodeStyle.pb, so E-PBIde and the standalone Code Styler tool both have
;  it (#ZC_Tool: the tool's own file is "open", the rest is read from disk, the compiler comes from
;  PB_TOOL_Compiler and the project's main file from its .pbp).
; --------------------------------------------------------------------------------------------

Structure ZC_CSPFile
	sPath.s					; full path ("" = the never saved source)
	*Source.SourceFile		; open in the editor (the tool: its own source), 0 = read from disk
	bBom.b					; the disk file starts with a UTF-8 BOM
	sNL.s					; its line end
	sOld.s					; the text as it was
	iFirst.i				; its first line in ZCCSLines()
	iLines.i				; how many lines
	bChanged.b				; the styled text differs
	bUse.b					; ticked: written by Apply
	bWritten.b				; Apply wrote it (for putting it back)
EndStructure

Global NewList ZCCSPFiles.ZC_CSPFile()		; [ZC-CSProject] in include order: ListIndex() = the iFile of their lines
Global NewMap ZCCSPSeen.i()					; LCase(path) of the files already in ZCCSPFiles()
Global sZCCSPMain.s							; the file the syntax check compiles
Global sZCCSPCheckOut.s						; the last check's output
Global sZCCSPCheckFirst.s					; its first error line
Global sZCCSPArgs.s							; [ZC-CSPOpts] the target's compiler options for the check (" /THREAD /CONSTANT ...")
Global giZCCSPFixedLines.i					; [ZC-CSPtrDef] Protected.i *p lines the last fixed-copy check fixed

; [ZC-CSPThread] the syntax check runs in its own thread, so the window and the IDE never wait for the compiler
CompilerIf Defined(ZC_Event_CSPCheckDone, #PB_Constant) = #False		; (the IDE has it in Common.pb; the standalone tool here)
	#ZC_Event_CSPCheckDone = #PB_Event_FirstCustomValue + 278
CompilerEndIf

Structure stZCCSPRun			; [ZC-CSPThread] one run of the compiler
	sOut.s					; what it printed (output and errors)
	iExit.i					; its exit code; -1 = couldn't be started, -3 = not run, -4 = stopped
EndStructure

Structure stZCCSPJob			; [ZC-CSPThread] one syntax check: made in the main thread, run in its own, freed by iZC_CSP_CheckWait()
	sCompiler.s
	sArgs.s					; the target's options (sZCCSPArgs)
	sDir.s					; working folder (the main file's)
	sMain.s					; the main file, as it is on the disk
	sFixed.s				; [ZC-CSPtrDef] its copy with the Protected.i *p lines fixed ("" = none): checked when the main one fails
	iWin.i					; the window the result is posted to
	bCancel.b				; set by the main thread: Stop check
	rMain.stZCCSPRun
	rFixed.stZCCSPRun
EndStructure

Global giZCCSPWin.i							; [ZC-CSPThread] the Whole project window (0 = not open)
Global giZCCSPTxtCheck.i					; [ZC-CSPThread] ... its check line
Global giZCCSPBtnCancel.i					; [ZC-CSPThread] ... its Cancel button (Stop check while a check runs)
Global Dim gaZCCSPBusy.i(7)					; [ZC-CSPThread] ... the gadgets turned off while a check runs

; --------------------------------------------------------------------------------------------
; Reading the files
; --------------------------------------------------------------------------------------------

; the file an IncludeFile / XIncludeFile / IncludePath statement names, "" = not one that can be followed here
; (only "name" and #PB_Compiler_FilePath + "name" - other constants are only known when compiling)
Procedure.s sZC_CSP_IncArg(sArgs.s, sDir.s, sIncDir.s)
	Protected sLow.s = LCase(Trim(sArgs)), sName.s

	If Left(sLow, 1) = #DQUOTE$
		sName = StringField(Trim(sArgs), 2, #DQUOTE$)

		If sName = ""
			ProcedureReturn ""
		EndIf

		If Mid(sName, 2, 1) = ":" Or Left(sName, 1) = "\" Or Left(sName, 1) = "/"
			ProcedureReturn sName									; a full path
		EndIf

		ProcedureReturn sIncDir + sName
	ElseIf Left(sLow, 21) = "#pb_compiler_filepath"
		sName = StringField(Trim(sArgs), 2, #DQUOTE$)

		If sName = "" And FindString(sLow, "+") = 0
			ProcedureReturn sDir									; IncludePath #PB_Compiler_FilePath
		EndIf

		If sName = ""
			ProcedureReturn ""
		EndIf

		ProcedureReturn sDir + sName
	EndIf

	ProcedureReturn ""
EndProcedure

; a path with its .. and . parts worked out and the folder separators as this OS has them
Procedure.s sZC_CSP_Clean(sPath.s)
	Protected iPos.i, sPart.s, sOut.s, iNth.i, iParts.i
	Protected NewList lPart.s()

	CompilerIf #PB_Compiler_OS = #PB_OS_Windows
		sPath = ReplaceString(sPath, "/", "\")
	CompilerEndIf

	iParts = CountString(sPath, #PS$) + 1

	For iNth = 1 To iParts
		sPart = StringField(sPath, iNth, #PS$)

		If sPart = ".."

			If ListSize(lPart()) > 1
				LastElement(lPart())
				DeleteElement(lPart())
			EndIf

		ElseIf sPart <> "." And (sPart <> "" Or iNth = 1)
			LastElement(lPart())
			AddElement(lPart())
			lPart() = sPart
		EndIf

	Next

	ForEach lPart()

		If ListIndex(lPart()) > 0
			sOut + #PS$
		EndIf

		sOut + lPart()
	Next

	FreeList(lPart())
	ProcedureReturn sOut
EndProcedure

; the open source with this file name, 0 = none
Procedure.i iZC_CSP_OpenSource(sPath.s)
	Protected *Keep, *Found

	If sPath = ""
		ProcedureReturn 0
	EndIf

	*Keep = @FileList()

	ForEach FileList()

		If FileList()\IsCode And FileList()\FileName$ <> "" And LCase(FileList()\FileName$) = LCase(sPath)
			*Found = @FileList()
			Break
		EndIf

	Next

	If *Keep
		ChangeCurrentElement(FileList(), *Keep)
	EndIf

	ProcedureReturn *Found
EndProcedure

; a text's lines into a list, in one pass (StringField() / Mid() per line measure the whole text every time)
Procedure ZC_CSP_Lines(sText.s, List lLines.s())
	Protected *pChar.Character = @sText, *pStart

	ClearList(lLines())

	If *pChar = 0
		ProcedureReturn
	EndIf

	*pStart = *pChar

	Repeat

		If *pChar\c = #LF Or *pChar\c = 0
			AddElement(lLines())

			If *pChar > *pStart
				lLines() = RTrim(PeekS(*pStart, (*pChar - *pStart) / SizeOf(Character)), #CR$)
			EndIf

			If *pChar\c = 0
				Break
			EndIf

			*pStart = *pChar + SizeOf(Character)
		EndIf

		*pChar + SizeOf(Character)
	ForEver

EndProcedure

; one file into ZCCSPFiles() (once), then the files it includes - in the order PureBasic reads them
Procedure ZC_CSP_AddFile(sPath.s, *Source.SourceFile = 0)
	Protected iFile.i, iFormat.i, sDir.s, sIncDir.s, sInc.s, sLine.s, sWord.s
	Protected NewList lInc.s()
	Protected NewList lLines.s()

	If sPath <> ""
		sPath = sZC_CSP_Clean(sPath)

		If FindMapElement(ZCCSPSeen(), LCase(sPath))
			FreeList(lInc())
			FreeList(lLines())
			ProcedureReturn
		EndIf

		ZCCSPSeen(LCase(sPath)) = 1
	EndIf

	If *Source = 0
		*Source = iZC_CSP_OpenSource(sPath)
	EndIf

	; [ZC-CSPOnce] the same open source under another spelling of its path: once only (read twice, the second copy
	; saw every name as declared already and took its .type off - that copy was the one written)
	If *Source

		ForEach ZCCSPFiles()

			If ZCCSPFiles()\Source = *Source
				FreeList(lInc())
				FreeList(lLines())
				ProcedureReturn
			EndIf

		Next

		If *Source\FileName$ <> ""
			sPath = sZC_CSP_Clean(*Source\FileName$)		; the editor's own spelling of it
			ZCCSPSeen(LCase(sPath)) = 1
		EndIf

	EndIf

	LastElement(ZCCSPFiles())
	AddElement(ZCCSPFiles())
	ZCCSPFiles()\sPath	= sPath
	ZCCSPFiles()\bUse	= #True

	If *Source												; open: the editor's text (unsaved changes too)
		ZCCSPFiles()\Source	= *Source
		ZCCSPFiles()\sOld	= sZC_CS_EditorText(*Source)
		ZCCSPFiles()\sNL	= sZC_EditorNL(*Source)
	Else
		iFile = ReadFile(#PB_Any, sPath, #PB_File_SharedRead)

		If iFile = 0
			DeleteElement(ZCCSPFiles())
			FreeList(lInc())
			FreeList(lLines())
			ProcedureReturn
		EndIf

		iFormat = ReadStringFormat(iFile)

		If iFormat = #PB_Unicode Or iFormat = #PB_UTF16BE Or iFormat = #PB_UTF32 Or iFormat = #PB_UTF32BE
			CloseFile(iFile)										; not a PureBasic source format: left out
			DeleteElement(ZCCSPFiles())
			FreeList(lInc())
			FreeList(lLines())
			ProcedureReturn
		EndIf

		ZCCSPFiles()\bBom	= Bool(iFormat = #PB_UTF8)
		ZCCSPFiles()\sOld	= ReadString(iFile, #PB_UTF8 | #PB_File_IgnoreEOL)
		CloseFile(iFile)

		If FindString(ZCCSPFiles()\sOld, #CRLF$)
			ZCCSPFiles()\sNL = #CRLF$
		Else
			ZCCSPFiles()\sNL = #LF$
		EndIf

	EndIf

	; the files it includes (followed after this one, like the compiler: depth first)
	If sPath <> ""
		sDir	= GetPathPart(sPath)
		sIncDir	= sDir
		ZC_CSP_Lines(ZCCSPFiles()\sOld, lLines())

		ForEach lLines()
			sLine = Trim(ReplaceString(lLines(), #TAB$, " "))

			If sLine = "" Or Left(sLine, 1) = ";"
				Continue
			EndIf

			sWord = LCase(StringField(sLine, 1, " "))

			Select sWord
				Case "includepath"
					sInc = sZC_CSP_IncArg(Mid(sLine, 12), sDir, sDir)

					If sInc <> ""
						sIncDir = sInc

						If Right(sIncDir, 1) <> "\" And Right(sIncDir, 1) <> "/"
							sIncDir + #PS$
						EndIf

					EndIf

				Case "includefile", "xincludefile"
					sInc = sZC_CSP_IncArg(Mid(sLine, Len(sWord) + 1), sDir, sIncDir)

					If sInc <> "" And FileSize(sInc) < 0 And sIncDir <> sDir
						sInc = sZC_CSP_IncArg(Mid(sLine, Len(sWord) + 1), sDir, sDir)
					EndIf

					If sInc <> "" And FileSize(sInc) >= 0
						AddElement(lInc())
						lInc() = sInc
					EndIf

			EndSelect

		Next

	EndIf

	FreeList(lLines())

	ForEach lInc()
		ZC_CSP_AddFile(lInc())
	Next

	FreeList(lInc())
EndProcedure

; the project's main file (its default target), "" = not known
; [ZC-CSPOpts] one compiler switch, Windows / elsewhere spelling (sValue "" = a switch on its own)
Procedure.s sZC_CSP_Switch(sWin.s, sValue.s = "")
	Protected sArg.s

	CompilerIf #PB_Compiler_OS = #PB_OS_Windows
		sArg = " /" + sWin
	CompilerElse
		sArg = " --" + LCase(sWin)
	CompilerEndIf

	If sValue <> ""

		If FindString(sValue, " ")

			If Right(sValue, 1) = "\"
				sValue + "\"					; "..\dir\" would end on \" (an escaped quote)
			EndIf

			sValue = #DQUOTE$ + sValue + #DQUOTE$
		EndIf

		sArg + " " + sValue
	EndIf

	ProcedureReturn sArg
EndProcedure

; [ZC-CSPOpts] a constant as the IDE gives it: "#Name = value" -> /CONSTANT Name=value ($NAME = that environment variable,
; the quotes round a string taken off - as Compiler_SetConstants() does)
Procedure.s sZC_CSP_ConstArg(sConst.s)
	Protected iEq.i, sName.s, sValue.s, iPos.i, iEnd.i, sVar.s

	iEq = FindString(sConst, "=")

	If iEq = 0
		ProcedureReturn ""
	EndIf

	sName	= Trim(RemoveString(Left(sConst, iEq - 1), "#"))
	sValue	= Trim(Trim(Mid(sConst, iEq + 1)), #DQUOTE$)
	iPos	= FindString(sValue, "$")

	While iPos
		iEnd = iPos + 1

		While iEnd <= Len(sValue) And FindString("abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789_", Mid(sValue, iEnd, 1))
			iEnd + 1
		Wend

		sVar	= GetEnvironmentVariable(Mid(sValue, iPos + 1, iEnd - iPos - 1))
		sValue	= Left(sValue, iPos - 1) + sVar + Mid(sValue, iEnd)
		iPos	= FindString(sValue, "$", iPos + Len(sVar))
	Wend

	If sName = ""
		ProcedureReturn ""
	EndIf

	ProcedureReturn sZC_CSP_Switch("CONSTANT", sName + "=" + sValue)
EndProcedure

; [ZC-CSPOpts] the subsystems ("a, b") as switches
Procedure.s sZC_CSP_SubArgs(sSub.s)
	Protected iField.i, sArgs.s, sName.s

	For iField = 1 To CountString(sSub, ",") + 1
		sName = Trim(StringField(sSub, iField, ","))

		If sName <> ""
			sArgs + sZC_CSP_Switch("SUBSYSTEM", sName)
		EndIf

	Next

	ProcedureReturn sArgs
EndProcedure

CompilerIf Defined(ZC_Tool, #PB_Constant)

	; [ZC-CSPOpts] the tool: a .pbp target's options (<options thread debug>, <format>, <subsystem>, <constants>, the counts)
	Procedure.s sZC_CSP_XmlTargetArgs(*Target)
		Protected *Opt, *Const, sArgs.s, sName.s

		*Opt = ChildXMLNode(*Target)

		While *Opt
			sName = LCase(GetXMLNodeName(*Opt))

			Select sName
				Case "options"

					If GetXMLAttribute(*Opt, "thread") = "1"	: sArgs + sZC_CSP_Switch("THREAD")		: EndIf
					If GetXMLAttribute(*Opt, "debug") = "1"		: sArgs + sZC_CSP_Switch("DEBUGGER")	: EndIf

				Case "format"

					CompilerIf #PB_Compiler_OS = #PB_OS_Windows
						Select LCase(GetXMLAttribute(*Opt, "exe"))
							Case "console"	: sArgs + sZC_CSP_Switch("CONSOLE")
							Case "dll"		: sArgs + sZC_CSP_Switch("DLL")
						EndSelect
					CompilerEndIf

				Case "subsystem"
					sArgs + sZC_CSP_SubArgs(GetXMLAttribute(*Opt, "value"))

				Case "execonstant"

					If GetXMLAttribute(*Opt, "enable") = "1"
						sArgs + sZC_CSP_Switch("CONSTANT", "PB_Editor_CreateExecutable=0")
					EndIf

				Case "compilecount", "buildcount"

					If GetXMLAttribute(*Opt, "enable") = "1"
						sArgs + sZC_CSP_Switch("CONSTANT", "PB_Editor_" + StringField("CompileCount,BuildCount", 1 + Bool(sName = "buildcount"), ",") + "=" + Str(Val(GetXMLAttribute(*Opt, "value"))))
					EndIf

				Case "constants"
					*Const = ChildXMLNode(*Opt)

					While *Const

						If LCase(GetXMLNodeName(*Const)) = "constant" And GetXMLAttribute(*Const, "enable") = "1"
							sArgs + sZC_CSP_ConstArg(GetXMLAttribute(*Const, "value"))
						EndIf

						*Const = NextXMLNode(*Const)
					Wend

			EndSelect

			*Opt = NextXMLNode(*Opt)
		Wend

		ProcedureReturn sArgs
	EndProcedure

	; [ZC-CSPOpts] the tool: a source's own options, from the IDE's block at its end ("; EnableThread", "; Constant = ...")
	Procedure.s sZC_CSP_FileArgs(sFile.s)
		Protected iFile.i, sLine.s, sArgs.s, bBlock.b, bDebug.b = #True

		iFile = ReadFile(#PB_Any, sFile, #PB_File_SharedRead)

		If iFile = 0
			ProcedureReturn ""
		EndIf

		ReadStringFormat(iFile)

		While Eof(iFile) = 0
			sLine = Trim(ReadString(iFile, #PB_UTF8))

			If Left(sLine, 16) = "; IDE Options = "
				bBlock = #True
				Continue
			EndIf

			If bBlock = #False Or Left(sLine, 2) <> "; "
				Continue
			EndIf

			sLine = Mid(sLine, 3)

			Select LCase(StringField(sLine, 1, " "))
				Case "enablethread"		: sArgs + sZC_CSP_Switch("THREAD")
				Case "disabledebugger"	: bDebug = #False
				Case "constant"			: sArgs + sZC_CSP_ConstArg(Trim(Mid(sLine, FindString(sLine, "=") + 1)))
				Case "subsystem"		: sArgs + sZC_CSP_SubArgs(Trim(Mid(sLine, FindString(sLine, "=") + 1)))
				Case "enablecompilecount"	: sArgs + sZC_CSP_Switch("CONSTANT", "PB_Editor_CompileCount=" + Str(Val(Mid(sLine, FindString(sLine, "=") + 1))))
				Case "enablebuildcount"		: sArgs + sZC_CSP_Switch("CONSTANT", "PB_Editor_BuildCount=" + Str(Val(Mid(sLine, FindString(sLine, "=") + 1))))
				Case "enableexeconstant"	: sArgs + sZC_CSP_Switch("CONSTANT", "PB_Editor_CreateExecutable=0")
				Case "executableformat"

					CompilerIf #PB_Compiler_OS = #PB_OS_Windows
						Select LCase(Trim(Mid(sLine, FindString(sLine, "=") + 1)))
							Case "console"		: sArgs + sZC_CSP_Switch("CONSOLE")
							Case "shared dll"	: sArgs + sZC_CSP_Switch("DLL")
						EndSelect
					CompilerEndIf

			EndSelect

		Wend

		CloseFile(iFile)

		If bBlock And bDebug
			sArgs + sZC_CSP_Switch("DEBUGGER")
		EndIf

		ProcedureReturn sArgs
	EndProcedure

CompilerElse

	; [ZC-CSPOpts] E-PBIde: a target's options as the IDE compiles it (Compiler_BuildCommandFlags(), Compiler_SetConstants())
	Procedure.s sZC_CSP_TargetArgs(*Target.CompileTarget)
		Protected sArgs.s, i.i

		If *Target = 0
			ProcedureReturn ""
		EndIf

		If *Target\EnableThread	: sArgs + sZC_CSP_Switch("THREAD")		: EndIf
		If *Target\Debugger		: sArgs + sZC_CSP_Switch("DEBUGGER")	: EndIf

		CompilerIf #CompileWindows
			Select *Target\ExecutableFormat
				Case 1	: sArgs + sZC_CSP_Switch("CONSOLE")
				Case 2	: sArgs + sZC_CSP_Switch("DLL")
			EndSelect
		CompilerEndIf

		sArgs + sZC_CSP_SubArgs(*Target\SubSystem$)

		If *Target\UseCreateExe		: sArgs + sZC_CSP_Switch("CONSTANT", "PB_Editor_CreateExecutable=0")						: EndIf
		If *Target\UseCompileCount	: sArgs + sZC_CSP_Switch("CONSTANT", "PB_Editor_CompileCount=" + Str(*Target\CompileCount))	: EndIf
		If *Target\UseBuildCount	: sArgs + sZC_CSP_Switch("CONSTANT", "PB_Editor_BuildCount=" + Str(*Target\BuildCount))		: EndIf

		For i = 0 To *Target\NbConstants - 1

			If *Target\ConstantEnabled[i]
				sArgs + sZC_CSP_ConstArg(*Target\Constant$[i])
			EndIf

		Next

		ProcedureReturn sArgs
	EndProcedure

CompilerEndIf

Procedure.s sZC_CSP_ProjectMain()
	; [ZC-Explicit] 19/12/2026 sZCToolProject is the tools' Global string (ZC_ToolShim.pbi) - the Protected copy of 18/12 hid it, removed

	CompilerIf Defined(ZC_Tool, #PB_Constant)
		Protected iXml.i, *Node, *Target, *Opt, sMain.s, sFirst.s

		If sZCToolProject = "" Or FileSize(sZCToolProject) < 0
			ProcedureReturn ""
		EndIf

		iXml = LoadXML(#PB_Any, sZCToolProject)

		If iXml = 0
			ProcedureReturn ""
		EndIf

		If XMLStatus(iXml) = #PB_XML_Success
			*Node = XMLNodeFromPath(MainXMLNode(iXml), "/project/targets")

			If *Node
				*Target = ChildXMLNode(*Node)

				While *Target

					If LCase(GetXMLNodeName(*Target)) = "target"
						*Opt = ChildXMLNode(*Target)

						While *Opt

							If LCase(GetXMLNodeName(*Opt)) = "inputfile"
								sMain = GetXMLAttribute(*Opt, "value")
								Break
							EndIf

							*Opt = NextXMLNode(*Opt)
						Wend

						If sFirst = ""
							sFirst		= sMain
							sZCCSPArgs	= sZC_CSP_XmlTargetArgs(*Target)		; [ZC-CSPOpts]
						EndIf

						If GetXMLAttribute(*Target, "default") = "1" And sMain <> ""
							sFirst		= sMain
							sZCCSPArgs	= sZC_CSP_XmlTargetArgs(*Target)		; [ZC-CSPOpts]
							Break
						EndIf

					EndIf

					*Target = NextXMLNode(*Target)
				Wend

			EndIf

		EndIf

		FreeXML(iXml)

		If sFirst <> "" And Mid(sFirst, 2, 1) <> ":" And Left(sFirst, 1) <> "/" And Left(sFirst, 1) <> "\"
			sFirst = GetPathPart(sZCToolProject) + sFirst
		EndIf

		ProcedureReturn sZC_CSP_Clean(sFirst)
	CompilerElse

		If *DefaultTarget
			sZCCSPArgs = sZC_CSP_TargetArgs(*DefaultTarget)		; [ZC-CSPOpts]
			ProcedureReturn *DefaultTarget\FileName$
		EndIf

		ProcedureReturn ""
	CompilerEndIf

EndProcedure

; every file: the project's (the main file first) with their includes, or the active source with its includes
Procedure ZC_CSP_Gather()
	Protected sExt.s

	ClearList(ZCCSPFiles())
	ClearMap(ZCCSPSeen())
	sZCCSPMain = ""
	sZCCSPArgs = ""				; [ZC-CSPOpts]

	If IsProject
		sZCCSPMain = sZC_CSP_ProjectMain()

		If sZCCSPMain <> "" And FileSize(sZCCSPMain) >= 0
			ZC_CSP_AddFile(sZCCSPMain)
		EndIf

		ForEach ProjectFiles()
			sExt = LCase(GetExtensionPart(ProjectFiles()\FileName$))

			If sExt = "pb" Or sExt = "pbi"
				ZC_CSP_AddFile(ProjectFiles()\FileName$)
			EndIf

		Next

	EndIf

	If ListSize(ZCCSPFiles()) = 0 And *ActiveSource And *ActiveSource <> *ProjectInfo
		ZC_CSP_AddFile(*ActiveSource\FileName$, *ActiveSource)
		sZCCSPMain = *ActiveSource\FileName$

		; [ZC-CSPOpts] the source's own compiler options
		CompilerIf Defined(ZC_Tool, #PB_Constant)
			sZCCSPArgs = sZC_CSP_FileArgs(sZCCSPMain)
		CompilerElse
			sZCCSPArgs = sZC_CSP_TargetArgs(*ActiveSource)
		CompilerEndIf

	EndIf

	If sZCCSPMain = "" And FirstElement(ZCCSPFiles())
		sZCCSPMain = ZCCSPFiles()\sPath
	EndIf

EndProcedure

; every file read as one program: the names worked out, each file rebuilt (ZCCSOut()). Returns the renames.
Procedure.i iZC_CSP_Analyse()
	Protected iChanges.i

	gbZCCSQuick = #False	; [ZC-CSProgress]
	ZC_CS_Clear()
	iZCCSFiles = ListSize(ZCCSPFiles())
	ReDim ZCCSNL(iZCCSFiles)
	ReDim ZCCSOut(iZCCSFiles)

	ForEach ZCCSPFiles()
		ZCCSPFiles()\iFirst				= ListSize(ZCCSLines())
		ZC_CS_AddLines(ZCCSPFiles()\sOld, ListIndex(ZCCSPFiles()))
		ZCCSPFiles()\iLines				= ListSize(ZCCSLines()) - ZCCSPFiles()\iFirst
		ZCCSNL(ListIndex(ZCCSPFiles()))	= ZCCSPFiles()\sNL
	Next

	ZC_CS_Pass1()

	; [ZC-CSIdeScope2] 2026-11-20 added - the IDE's parser says the scope of every name (Global / Protected / Static /
	; Shared ...) in every file of the project: an open file freshly parsed from its editor, the others scanned from
	; disk. The standalone tool has no parser: there the styler's own reading is used.
	CompilerIf Defined(ZC_Tool, #PB_Constant) = #False
		ClearMap(ZCCSIdeGlobal())
		ClearMap(ZCCSIdeScope())

		ForEach ZCCSPFiles()
			ZC_CS_Prog(45 + ListIndex(ZCCSPFiles()) * 15 / ListSize(ZCCSPFiles()))	; [ZC-CSProgress]

			If ZCCSPFiles()\Source
				FullSourceScan(ZCCSPFiles()\Source)
				ZC_CS_IdeReadParser(@ZCCSPFiles()\Source\Parser)
			ElseIf FileSize(ZCCSPFiles()\sPath) >= 0
				ZC_CS_IdeReadFile(ZCCSPFiles()\sPath)
			EndIf

		Next

	CompilerEndIf

	ZC_CS_MakeNames()						; ZCCSOther() stays empty: every file that could use a name is here

	ForEach ZCCSVars()

		If ZCCSVars()\sNew <> "" And ZCCSVars()\sWhy = ""
			iChanges + 1
		EndIf

	Next

	ForEach ZCCSProcs()

		If ZCCSProcs()\sNew <> "" And ZCCSProcs()\sWhy = ""
			iChanges + 1
		EndIf

	Next

	ProcedureReturn iChanges
EndProcedure

; rebuilds every file with the ticks as they are, then marks the ones that changed
Procedure ZC_CSP_Rebuild()

	sZC_CS_Rebuild(#LF$)					; each file gets its own line end (ZCCSNL())

	ForEach ZCCSPFiles()
		ZCCSPFiles()\bChanged = Bool(ZCCSOut(ListIndex(ZCCSPFiles())) <> ZCCSPFiles()\sOld)
	Next

EndProcedure

; "File.pb:12" for a line of ZCCSLines()
Procedure.s sZC_CSP_Where(iLine.i)
	Protected sName.s = "?"

	ForEach ZCCSPFiles()

		If iLine >= ZCCSPFiles()\iFirst And iLine < ZCCSPFiles()\iFirst + ZCCSPFiles()\iLines
			sName = GetFilePart(ZCCSPFiles()\sPath)

			If sName = ""
				sName = "(untitled)"
			EndIf

			ProcedureReturn sName + ":" + Str(iLine - ZCCSPFiles()\iFirst + 1)
		EndIf

	Next

	ProcedureReturn sName
EndProcedure

; is the name (sUse = "v:key" or "p:name") used in an unticked file? -> that file's name, else ""
Procedure.s sZC_CSP_UntickedUse(sUse.s)

	ForEach ZCCSPFiles()

		If ZCCSPFiles()\bUse = #False And FindMapElement(ZCCSUseIn(), sUse + "@" + Str(ListIndex(ZCCSPFiles())))
			ProcedureReturn GetFilePart(ZCCSPFiles()\sPath)
		EndIf

	Next

	ProcedureReturn ""
EndProcedure

; --------------------------------------------------------------------------------------------
; The window's lists
; --------------------------------------------------------------------------------------------

Procedure ZC_CSP_FillFiles(iList.i)
	Protected iRow.i, sState.s, sKey.s, iAt.i, iFile.i
	Protected Dim aNames.i(ListSize(ZCCSPFiles()))

	ClearGadgetItems(iList)

	; the renamed names used in each file, in one pass ("v:key@file" / "p:name@file")
	ForEach ZCCSUseIn()
		sKey	= MapKey(ZCCSUseIn())
		iAt		= FindString(sKey, "@", 3)

		While iAt And FindString(sKey, "@", iAt + 1)				; the last @ (a key has none of its own, but to be sure)
			iAt = FindString(sKey, "@", iAt + 1)
		Wend

		If iAt = 0
			Continue
		EndIf

		iFile	= Val(Mid(sKey, iAt + 1))
		sKey	= Left(sKey, iAt - 1)

		If iFile < 0 Or iFile > ArraySize(aNames())
			Continue
		EndIf

		If Left(sKey, 2) = "v:" And FindMapElement(ZCCSVars(), Mid(sKey, 3))

			If ZCCSVars()\sNew <> "" And ZCCSVars()\sWhy = "" And ZCCSVars()\bUse
				aNames(iFile) + 1
			EndIf

		ElseIf Left(sKey, 2) = "p:" And FindMapElement(ZCCSProcs(), Mid(sKey, 3))

			If ZCCSProcs()\sNew <> "" And ZCCSProcs()\sWhy = "" And ZCCSProcs()\bUse
				aNames(iFile) + 1
			EndIf

		EndIf

	Next

	ForEach ZCCSPFiles()
		iRow = ListIndex(ZCCSPFiles())

		If ZCCSPFiles()\bChanged
			sState = "changes"
		Else
			sState = "in your style already"
		EndIf

		If ZCCSPFiles()\Source
			sState + "  (open in the editor)"
		EndIf

		AddGadgetItem(iList, -1, GetFilePart(ZCCSPFiles()\sPath) + #LF$ + Str(aNames(iRow)) + #LF$ + Str(ZCCSPFiles()\iLines) + #LF$ + sState + #LF$ + GetPathPart(ZCCSPFiles()\sPath))

		If ZCCSPFiles()\bUse
			SetGadgetItemState(iList, iRow, #PB_ListIcon_Checked)
		EndIf

	Next

	FreeArray(aNames())
EndProcedure

; the renames (as ZC_CS_FillList(), with the file and line of each)
Procedure ZC_CSP_FillNames(iList.i)
	Protected sNew.s, sWhere.s, sWhy.s, iRow.i

	ClearList(ZCCSRows())

	ForEach ZCCSVars()

		If ZCCSVars()\sNew <> ""
			AddElement(ZCCSRows())
			ZCCSRows()\sKey		= MapKey(ZCCSVars())
			ZCCSRows()\iLine	= ZCCSVars()\iLine
		EndIf

	Next

	ForEach ZCCSProcs()

		If ZCCSProcs()\sNew <> ""
			AddElement(ZCCSRows())
			ZCCSRows()\sKey		= MapKey(ZCCSProcs())
			ZCCSRows()\bProc	= #True
			ZCCSRows()\iLine	= ZCCSProcs()\iLine
		EndIf

	Next

	SortStructuredList(ZCCSRows(), #PB_Sort_Ascending, OffsetOf(ZC_CSRow\iLine), TypeOf(ZC_CSRow\iLine))
	ClearGadgetItems(iList)

	ForEach ZCCSRows()
		iRow = ListIndex(ZCCSRows())

		If ZCCSRows()\bProc
			FindMapElement(ZCCSProcs(), ZCCSRows()\sKey)
			sNew	= ZCCSProcs()\sNew
			sWhy	= ZCCSProcs()\sWhy

			If sWhy <> ""
				sNew = "(" + sNew + ")"
			EndIf

			AddGadgetItem(iList, -1, ZCCSProcs()\sName + "()" + #LF$ + sNew + "()" + #LF$ + "Procedure ." + ZCCSProcs()\sRet + #LF$ + sZC_CSP_Where(ZCCSProcs()\iLine) + #LF$ + Str(ZCCSProcs()\iCount) + #LF$ + sWhy)

			If sWhy = "" And ZCCSProcs()\bUse
				SetGadgetItemState(iList, iRow, #PB_ListIcon_Checked)
			EndIf

		Else
			FindMapElement(ZCCSVars(), ZCCSRows()\sKey)
			sNew	= ZCCSVars()\sNew
			sWhy	= ZCCSVars()\sWhy

			If sWhy <> ""
				sNew = "(" + sNew + ")"
			EndIf

			If ZCCSVars()\sScope = ""

				If ZCCSVars()\bGlobal
					sWhere = "Global"
				Else
					sWhere = "main code"
				EndIf

			Else
				FindMapElement(ZCCSProcs(), ZCCSVars()\sScope)
				sWhere = ZCCSProcs()\sName + "()"
			EndIf

			AddGadgetItem(iList, -1, ZCCSVars()\sName + #LF$ + sNew + #LF$ + sZC_CS_KindName(@ZCCSVars()) + #LF$ + sWhere + "  -  " + sZC_CSP_Where(ZCCSVars()\iLine) + #LF$ + Str(ZCCSVars()\iCount) + #LF$ + sWhy)

			If sWhy = "" And ZCCSVars()\bUse
				SetGadgetItemState(iList, iRow, #PB_ListIcon_Checked)
			EndIf

		EndIf

	Next

EndProcedure

; the file tick boxes -> bUse; a name in an unticked file is then left as it is everywhere (the names list ticks follow)
Procedure ZC_CSP_ReadFileTicks(iFiles.i)

	ForEach ZCCSPFiles()
		ZCCSPFiles()\bUse = Bool(GetGadgetItemState(iFiles, ListIndex(ZCCSPFiles())) & #PB_ListIcon_Checked)
	Next

	ForEach ZCCSVars()

		If ZCCSVars()\sNew <> "" And sZC_CSP_UntickedUse("v:" + MapKey(ZCCSVars())) <> ""
			ZCCSVars()\bUse = #False
		EndIf

	Next

	ForEach ZCCSProcs()

		If ZCCSProcs()\sNew <> "" And sZC_CSP_UntickedUse("p:" + MapKey(ZCCSProcs())) <> ""
			ZCCSProcs()\bUse = #False
		EndIf

	Next

EndProcedure

; has a file tick box changed since the last read?
Procedure.b bZC_CSP_FileTicksChanged(iFiles.i)

	ForEach ZCCSPFiles()

		If Bool(GetGadgetItemState(iFiles, ListIndex(ZCCSPFiles())) & #PB_ListIcon_Checked) <> ZCCSPFiles()\bUse
			ProcedureReturn #True
		EndIf

	Next

	ProcedureReturn #False
EndProcedure

; --------------------------------------------------------------------------------------------
; PureBasic's syntax check
; --------------------------------------------------------------------------------------------

; the compiler's exe, "" = not known
Procedure.s sZC_CSP_Compiler()

	CompilerIf Defined(ZC_Tool, #PB_Constant)
		ProcedureReturn GetEnvironmentVariable("PB_TOOL_Compiler")
	CompilerElse

		If *CurrentCompiler And *CurrentCompiler\Executable$ <> ""
			ProcedureReturn *CurrentCompiler\Executable$
		EndIf

		ProcedureReturn DefaultCompiler\Executable$
	CompilerEndIf

EndProcedure

; [ZC-CSPtrDef] the main file with its "Protected.i *p, x" lines fixed (as the Styler will write them), next to it
; (so #PB_Compiler_FilePath and relative includes work as in the real one); how many lines were fixed, -1 = it
; couldn't be written, 0 = nothing to fix
Procedure.i iZC_CSP_WriteFixed(sMain.s, sCopy.s)
	Protected sText.s, sNL.s = #LF$, bFound.b, iFile.i, *pChar.Character, *pStart, sOne.s, sFixed.s, iFixed.i

	PushListPosition(ZCCSPFiles())

	ForEach ZCCSPFiles()

		If LCase(ZCCSPFiles()\sPath) = LCase(sMain)
			sText	= ZCCSPFiles()\sOld
			bFound	= #True

			If ZCCSPFiles()\sNL <> ""
				sNL = ZCCSPFiles()\sNL
			EndIf

			Break
		EndIf

	Next

	PopListPosition(ZCCSPFiles())

	If bFound = #False Or (FindString(sText, "*") = 0)
		ProcedureReturn 0
	EndIf

	iFile = CreateFile(#PB_Any, sCopy)

	If iFile = 0
		ProcedureReturn -1
	EndIf

	WriteStringFormat(iFile, #PB_UTF8)
	*pChar	= @sText
	*pStart	= *pChar

	Repeat

		If *pChar\c = #LF Or *pChar\c = 0
			sOne = RTrim(PeekS(*pStart, (*pChar - *pStart) / SizeOf(Character)), #CR$)

			If FindString(sOne, "*") And FindString(sOne, ".")
				sFixed = sZC_CS_FixPtrDefType(sOne)

				If sFixed <> sOne
					sOne	= sFixed
					iFixed	+ 1
				EndIf

			EndIf

			WriteString(iFile, sOne, #PB_UTF8)

			If *pChar\c = 0
				Break
			EndIf

			WriteString(iFile, sNL, #PB_UTF8)
			*pStart = *pChar + SizeOf(Character)
		EndIf

		*pChar + SizeOf(Character)
	ForEver

	CloseFile(iFile)		; cleanup

	If iFixed = 0
		DeleteFile(sCopy)
	EndIf

	ProcedureReturn iFixed
EndProcedure

; [ZC-CSPThread] one run of the compiler on sFile (in the check's thread - nothing of the IDE is touched here):
; its output and errors into *Run\sOut, its exit code into *Run\iExit (-1 = couldn't be started, -4 = stopped)
Procedure ZC_CSP_RunCheck(*Job.stZCCSPJob, sFile.s, *Run.stZCCSPRun)
	Protected iProg.i, sArgs.s, sLine.s, iStart.i

	CompilerIf #PB_Compiler_OS = #PB_OS_Windows
		sArgs = #DQUOTE$ + sFile + #DQUOTE$ + " /CHECK"
	CompilerElse
		sArgs = #DQUOTE$ + sFile + #DQUOTE$ + " --check"
	CompilerEndIf

	sArgs	+ *Job\sArgs						; [ZC-CSPOpts] the target's own options (threadsafe, constants ...)
	iProg	= RunProgram(*Job\sCompiler, sArgs, *Job\sDir, #PB_Program_Open | #PB_Program_Read | #PB_Program_Error | #PB_Program_Hide)

	If iProg = 0
		*Run\iExit	= -1
		*Run\sOut	= "The compiler couldn't be started: " + *Job\sCompiler + #LF$
		ProcedureReturn
	EndIf

	iStart = ElapsedMilliseconds()

	While ProgramRunning(iProg)

		If AvailableProgramOutput(iProg)
			sLine		= ReadProgramString(iProg)
			*Run\sOut	+ sLine + #LF$
		Else
			sLine = ReadProgramError(iProg)

			If sLine <> ""
				*Run\sOut + sLine + #LF$
			Else
				Delay(10)
			EndIf

		EndIf

		If *Job\bCancel									; Stop check was pressed
			KillProgram(iProg)
			*Run\iExit = -4
			Break
		EndIf

		If ElapsedMilliseconds() - iStart > 300000		; 5 minutes: something is wrong
			KillProgram(iProg)
			*Run\sOut + "(stopped after 5 minutes)" + #LF$
			Break
		EndIf

	Wend

	While AvailableProgramOutput(iProg)					; what is left
		*Run\sOut + ReadProgramString(iProg) + #LF$
	Wend

	Repeat
		sLine = ReadProgramError(iProg)

		If sLine <> ""
			*Run\sOut + sLine + #LF$
		EndIf

	Until sLine = ""

	If *Run\iExit <> -4
		*Run\iExit = ProgramExitCode(iProg)
	EndIf

	CloseProgram(iProg)		; cleanup
EndProcedure

; [ZC-CSPThread] the check's thread: the main file as it is, then (only when that fails) the copy with the
; Protected.i *p lines fixed; the result is posted to the window, which frees the job
Procedure ZC_CSP_CheckThread(*Job.stZCCSPJob)
	*Job\rFixed\iExit = -3								; not run

	ZC_CSP_RunCheck(*Job, *Job\sMain, @*Job\rMain)

	If *Job\sFixed <> "" And *Job\bCancel = #False And *Job\rMain\iExit <> 0 And *Job\rMain\iExit <> -1 And *Job\rMain\iExit <> -4
		ZC_CSP_RunCheck(*Job, *Job\sFixed, @*Job\rFixed)
	EndIf

	PostEvent(#ZC_Event_CSPCheckDone, *Job\iWin, 0, 0, *Job)
EndProcedure

; [ZC-CSPThread] the first line of sOut that looks like an error (moved here from iZC_CSP_Check())
Procedure.s sZC_CSP_FirstError(sOut.s)
	Protected iIdx.i, iCount.i = CountString(sOut, #LF$), sLine.s, sFirst.s

	For iIdx = 1 To iCount
		sLine = StringField(sOut, iIdx, #LF$)

		If FindString(LCase(sLine), "error") Or FindString(LCase(sLine), "line ")
			sFirst = Trim(sLine)

			; [ZC-CSPOnce] "Error: in included file '...'" - the reason is on the lines after it
			If FindString(LCase(sLine), "included file") Or Right(Trim(sLine), 1) = ":"
				sLine = Trim(StringField(sOut, iIdx + 1, #LF$))

				If sLine <> ""
					sFirst + #LF$ + sLine
				EndIf

				sLine = Trim(StringField(sOut, iIdx + 2, #LF$))

				If sLine <> "" And FindString(LCase(sFirst), "line ") = 0
					sFirst + #LF$ + sLine
				EndIf

			EndIf

			Break
		EndIf

	Next

	ProcedureReturn sFirst
EndProcedure

; [ZC-CSPThread] one run's result, as iZC_CSP_Check() gave it: 1 = passed, 0 = errors, -1 = couldn't run / stopped.
; The output goes to sZCCSPCheckOut, its first error line to sZCCSPCheckFirst.
Procedure.i iZC_CSP_RunResult(*Run.stZCCSPRun)
	sZCCSPCheckOut		= *Run\sOut
	sZCCSPCheckFirst	= ""

	If *Run\iExit = -4
		sZCCSPCheckOut = "Stopped (Stop check was pressed) - not checked." + #LF$ + sZCCSPCheckOut
		ProcedureReturn -1
	ElseIf *Run\iExit = -1
		ProcedureReturn -1
	EndIf

	sZCCSPCheckFirst = sZC_CSP_FirstError(sZCCSPCheckOut)

	If sZCCSPArgs <> ""						; [ZC-CSPOpts] shown under the output: which options the check used
		sZCCSPCheckOut + "(compiled with the target's options:" + sZCCSPArgs + ")" + #LF$
	EndIf

	If *Run\iExit = 0
		ProcedureReturn 1
	EndIf

	If sZCCSPCheckFirst = ""
		sZCCSPCheckFirst = "the compiler stopped with code " + Str(*Run\iExit)
	EndIf

	ProcedureReturn 0
EndProcedure

; [ZC-CSPThread] the window while a check runs: its buttons and lists off (Cancel becomes Stop check), sText shown
Procedure ZC_CSP_Busy(bBusy.b, sText.s = "")
	Protected iIdx.i

	For iIdx = 0 To ArraySize(gaZCCSPBusy())

		If gaZCCSPBusy(iIdx) And IsGadget(gaZCCSPBusy(iIdx))
			DisableGadget(gaZCCSPBusy(iIdx), bBusy)
		EndIf

	Next

	If IsGadget(giZCCSPBtnCancel) = 0
		ProcedureReturn
	EndIf

	If bBusy
		SetGadgetText(giZCCSPTxtCheck,	sText)
		SetGadgetText(giZCCSPBtnCancel,	"Stop check")
	Else
		SetGadgetText(giZCCSPBtnCancel,	"Cancel")
	EndIf

EndProcedure

; [ZC-CSPThread] the syntax check (was iZC_CSP_Check() / iZC_CSP_CheckFixed(), which made the IDE wait - up to 5 minutes):
; the compiler runs in its own thread while the window and the rest of the IDE carry on; Stop check (or Esc, or the
; window's close box) stops it. The Whole project window must be open (giZCCSPWin).
; bFixedToo [ZC-CSPtrDef]: when it fails only because of "Protected.i *p, x" lines (which the Styler fixes), it is
; run again on a copy with them fixed (ZC_StyleCheck_<name>.pb next to the main file, deleted straight after), so
; styling can go ahead; *sWhen gets a note added when the fixed copy is what passed.
; 1 = passed, 0 = errors, -1 = couldn't run / stopped. The output goes to sZCCSPCheckOut, its first error line to
; sZCCSPCheckFirst.
Procedure.i iZC_CSP_CheckWait(sMain.s, bFixedToo.b, *sWhen.String)
	Protected *Job.stZCCSPJob, sCompiler.s = sZC_CSP_Compiler(), sCopy.s, iFixed.i, iThread.i, iEvent.i
	Protected iResult.i, iFixedResult.i, sOut.s, sFirst.s

	sZCCSPCheckOut		= ""
	sZCCSPCheckFirst	= ""

	If sMain = "" Or FileSize(sMain) < 0
		sZCCSPCheckOut = "No main file on the disk to check (a never saved source can't be checked)."
		ProcedureReturn -1
	EndIf

	If sCompiler = "" Or FileSize(sCompiler) < 0
		sZCCSPCheckOut = "The compiler wasn't found (" + sCompiler + ")."
		ProcedureReturn -1
	EndIf

	*Job = AllocateStructure(stZCCSPJob)

	If *Job = 0
		sZCCSPCheckOut = "No memory for the check."
		ProcedureReturn -1
	EndIf

	*Job\sCompiler	= sCompiler
	*Job\sArgs		= sZCCSPArgs
	*Job\sDir		= GetPathPart(sMain)
	*Job\sMain		= sMain
	*Job\iWin		= giZCCSPWin

	; [ZC-CSPtrDef] the fixed copy is written here (it reads the files' list, which the thread must not touch)
	If bFixedToo
		sCopy	= GetPathPart(sMain) + "ZC_StyleCheck_" + GetFilePart(sMain)
		iFixed	= iZC_CSP_WriteFixed(sMain, sCopy)

		If iFixed > 0
			*Job\sFixed			= sCopy
			giZCCSPFixedLines	= iFixed
		EndIf

	EndIf

	ZC_CSP_Busy(#True, "Syntax check " + *sWhen\s + ": checking ...  (Stop check stops it)")

	CompilerIf #PB_Compiler_Thread
		iThread = CreateThread(@ZC_CSP_CheckThread(), *Job)
	CompilerEndIf

	If iThread = 0
		ZC_CSP_CheckThread(*Job)			; not thread-safe (the standalone tool) or no thread: here, the window waits
	EndIf

	; the window and the IDE carry on until the result comes in
	Repeat
		iEvent = WaitWindowEvent()

		If iEvent = #ZC_Event_CSPCheckDone And EventData() = *Job
			Break
		EndIf

		If EventWindow() <> giZCCSPWin
			DispatchEvent(iEvent)			; the Compare window and the rest of the IDE carry on as normal
			Continue
		EndIf

		Select iEvent
			Case #PB_Event_CloseWindow
				*Job\bCancel = #True

			Case #PB_Event_Menu

				If EventMenu() = 1			; Esc
					*Job\bCancel = #True
				EndIf

			Case #PB_Event_Gadget

				If EventGadget() = giZCCSPBtnCancel
					*Job\bCancel = #True
				EndIf

		EndSelect

		If *Job\bCancel
			SetGadgetText(giZCCSPTxtCheck, "Syntax check " + *sWhen\s + ": stopping ...")
		EndIf

	ForEver

	If iThread
		WaitThread(iThread)
	EndIf

	iResult = iZC_CSP_RunResult(@*Job\rMain)

	; [ZC-CSPtrDef] failed as it is: what the fixed copy said
	If iResult = 0 And *Job\rFixed\iExit <> -3
		sOut			= sZCCSPCheckOut
		sFirst			= sZCCSPCheckFirst
		iFixedResult	= iZC_CSP_RunResult(@*Job\rFixed)

		Select iFixedResult
			Case 1
				*sWhen\s		+ " (with the " + Str(giZCCSPFixedLines) + " Protected.i *p line(s) fixed as the Styler writes them)"
				sZCCSPCheckOut	= "Failed as it is on the disk:" + #LF$ + sOut + #LF$ + "Passed with the Protected.i *p line(s) fixed (the Styler fixes them):" + #LF$ + sZCCSPCheckOut
				iResult			= 1

			Case 0		; another error after them: that one is the one to look at
				*sWhen\s + " (even with the Protected.i *p line(s) fixed)"

			Default		; the copy couldn't be checked (or was stopped): the first result stands
				sZCCSPCheckOut		= sOut
				sZCCSPCheckFirst	= sFirst
		EndSelect

	EndIf

	If *Job\sFixed <> ""
		DeleteFile(*Job\sFixed)				; the copy goes again
	EndIf

	FreeStructure(*Job)						; cleanup
	ZC_CSP_Busy(#False)
	ProcedureReturn iResult
EndProcedure

; the check's result in words
Procedure.s sZC_CSP_CheckText(iResult.i, sWhen.s)

	Select iResult
		Case 1	: ProcedureReturn "Syntax check " + sWhen + ": passed  (" + GetFilePart(sZCCSPMain) + ")"
		Case 0	: ProcedureReturn "Syntax check " + sWhen + ": FAILED  -  " + sZCCSPCheckFirst
	EndSelect

	ProcedureReturn "Syntax check " + sWhen + ": couldn't be done  -  " + StringField(sZCCSPCheckOut, 1, #LF$)
EndProcedure

; --------------------------------------------------------------------------------------------
; Writing
; --------------------------------------------------------------------------------------------

; an open source's editor gets the text, as one Undo step, keeping the view where it was
Procedure ZC_CSP_EditorSet(*Source.SourceFile, sText.s)
	Protected iGadget.i = *Source\EditorGadget, iFirst.i, iPos.i, iLine.i, iFormat.i = #PB_UTF8, *pText
	Protected iT.i		; [ZC-CSTiming3]

	iFirst	= ScintillaSendMessage(iGadget, #SCI_GETFIRSTVISIBLELINE, 0, 0)
	iPos	= ScintillaSendMessage(iGadget, #SCI_GETCURRENTPOS, 0, 0)
	iLine	= ScintillaSendMessage(iGadget, #SCI_LINEFROMPOSITION, iPos, 0)

	If *Source\Parser\Encoding = 0
		iFormat = #PB_Ascii
	EndIf

	iT		= ElapsedMilliseconds()		; [ZC-CSTiming3]
	*pText	= AllocateMemory(StringByteLength(sText, iFormat) + 1)	; our own copy (see [ZC-StylerFix] in ZC_CodeStyle.pb)

	If *pText
		PokeS(*pText, sText, -1, iFormat)
		ZC_CS_TimeAdd("   project apply: editor - the text copied (PokeS)", iT)		; [ZC-CSTiming3]
		iT = ElapsedMilliseconds()
		ScintillaSendMessage(iGadget, #SCI_BEGINUNDOACTION, 0, 0)
		ScintillaSendMessage(iGadget, #SCI_SETTARGETSTART, 0, 0)
		ScintillaSendMessage(iGadget, #SCI_SETTARGETEND, ScintillaSendMessage(iGadget, #SCI_GETLENGTH, 0, 0), 0)
		ScintillaSendMessage(iGadget, #SCI_REPLACETARGET, -1, *pText)
		ScintillaSendMessage(iGadget, #SCI_ENDUNDOACTION, 0, 0)
		ZC_CS_TimeAdd("   project apply: editor - Scintilla replaces the text (+ the IDE's notifications)", iT)		; [ZC-CSTiming3]
		FreeMemory(*pText)
	EndIf

	iT = ElapsedMilliseconds()		; [ZC-CSTiming3]
	ScintillaSendMessage(iGadget, #SCI_GOTOLINE, iLine, 0)
	ScintillaSendMessage(iGadget, #SCI_SETFIRSTVISIBLELINE, iFirst, 0)
	ZC_CS_TimeAdd("   project apply: editor - the view put back", iT)		; [ZC-CSTiming3]
EndProcedure

; a disk file gets the text (UTF-8, with the BOM only when it had one)
Procedure.b bZC_CSP_WriteDisk(sPath.s, sText.s, bBom.b)
	Protected iFile.i = CreateFile(#PB_Any, sPath)

	If iFile = 0
		ProcedureReturn #False
	EndIf

	If bBom
		WriteStringFormat(iFile, #PB_UTF8)
	EndIf

	WriteString(iFile, sText, #PB_UTF8)
	CloseFile(iFile)
	ProcedureReturn #True
EndProcedure

; the current file of ZCCSPFiles() gets sText: in its editor (and saved) when it is open, else on the disk
Procedure.b bZC_CSP_Put(sText.s)
	Protected *Source.SourceFile = ZCCSPFiles()\Source
	Protected iT.i = ElapsedMilliseconds(), bOk.b		; [ZC-CSTiming3]

	If *Source = 0
		bOk = bZC_CSP_WriteDisk(ZCCSPFiles()\sPath, sText, ZCCSPFiles()\bBom)
		ZC_CS_TimeAdd("  project apply: a closed file written to the disk", iT)		; [ZC-CSTiming3]
		ProcedureReturn bOk
	EndIf

	ZC_CSP_EditorSet(*Source, sText)
	ZC_CS_TimeAdd("  project apply: an open file's editor gets the text (all of it)", iT)		; [ZC-CSTiming3]

	If ZCCSPFiles()\sPath = ""
		ProcedureReturn #True									; never saved: it stays in the editor only
	EndIf

	CompilerIf Defined(ZC_Tool, #PB_Constant)
		; the tool: the IDE gets its editor text back through %TEMPFILE; the disk copy (for the check) is written here
		iT	= ElapsedMilliseconds()		; [ZC-CSTiming3]
		bOk	= bZC_CSP_WriteDisk(ZCCSPFiles()\sPath, sText, Bool(*Source\Parser\Encoding <> 0))
		ZC_CS_TimeAdd("  project apply: the tool's disk copy written", iT)
		ProcedureReturn bOk
	CompilerElse
		Protected *Keep = *ActiveSource, *KeepElement = @FileList()

		ChangeCurrentElement(FileList(), *Source)				; saved as File > Save All does it
		*ActiveSource = *Source
		iT = ElapsedMilliseconds()		; [ZC-CSTiming3]
		SaveSourceFile(*Source\FileName$)
		ZC_CS_TimeAdd("  project apply: the IDE saves an open file (SaveSourceFile)", iT)
		iT = ElapsedMilliseconds()		; [ZC-CSTiming3]
		HistoryEvent(*Source, #HISTORY_Save)
		ZC_CS_TimeAdd("  project apply: the edit history notes the save (HistoryEvent)", iT)
		*ActiveSource = *Keep

		If *KeepElement
			ChangeCurrentElement(FileList(), *KeepElement)
		EndIf

		ProcedureReturn #True
	CompilerEndIf

EndProcedure

; every ticked file that changed: a .bak copy, then the new text. Returns how many were written.
Procedure.i iZC_CSP_Apply(*sErrors.String)
	Protected iWritten.i, sNew.s
	Protected iT.i		; [ZC-CSTiming3]

	ForEach ZCCSPFiles()
		ZCCSPFiles()\bWritten = #False
		ZC_CS_Prog(ListIndex(ZCCSPFiles()) * 99 / ListSize(ZCCSPFiles()))	; [ZC-CSProgress] writing the files

		If ZCCSPFiles()\bUse = #False Or ZCCSPFiles()\bChanged = #False
			Continue
		EndIf

		sNew = ZCCSOut(ListIndex(ZCCSPFiles()))

		If ZCCSPFiles()\sPath <> "" And FileSize(ZCCSPFiles()\sPath) >= 0
			iT = ElapsedMilliseconds()		; [ZC-CSTiming3]
			DeleteFile(ZCCSPFiles()\sPath + ".bak")

			If CopyFile(ZCCSPFiles()\sPath, ZCCSPFiles()\sPath + ".bak") = 0
				*sErrors\s + "No .bak copy could be made, so it was left as it is: " + ZCCSPFiles()\sPath + #LF$
				Continue
			EndIf

			ZC_CS_TimeAdd("  project apply: the .bak copies", iT)		; [ZC-CSTiming3]
		EndIf

		If bZC_CSP_Put(sNew)
			ZCCSPFiles()\bWritten = #True
			iWritten + 1
		Else
			*sErrors\s + "Could not write " + ZCCSPFiles()\sPath + #LF$
		EndIf

	Next

	ZC_CS_Prog(100)	; [ZC-CSProgress]
	ProcedureReturn iWritten
EndProcedure

; every file Apply wrote goes back: from its .bak copy, and an open one gets its old text in the editor (and is saved)
Procedure.i iZC_CSP_PutBack()
	Protected iBack.i

	ForEach ZCCSPFiles()

		If ZCCSPFiles()\bWritten = #False
			Continue
		EndIf

		If ZCCSPFiles()\Source
			bZC_CSP_Put(ZCCSPFiles()\sOld)
			iBack + 1
		ElseIf FileSize(ZCCSPFiles()\sPath + ".bak") >= 0
			DeleteFile(ZCCSPFiles()\sPath)

			If CopyFile(ZCCSPFiles()\sPath + ".bak", ZCCSPFiles()\sPath)
				iBack + 1
			EndIf

		EndIf

		ZCCSPFiles()\bWritten = #False
	Next

	ProcedureReturn iBack
EndProcedure

; Show differences: the selected file against its styled text
Procedure ZC_CSP_ShowDiff(iRow.i)
	Protected sTemp.s, sName.s

	If SelectElement(ZCCSPFiles(), iRow) = 0
		ProcedureReturn
	EndIf

	sName = GetFilePart(ZCCSPFiles()\sPath, #PB_FileSystem_NoExtension)

	If sName = ""
		sName = "untitled"
	EndIf

	sTemp = GetTemporaryDirectory() + sName + "_styled_preview.pb"

	If bZC_CSP_WriteDisk(sTemp, ZCCSOut(iRow), #True) = #False
		ProcedureReturn
	EndIf

	If ZCCSPFiles()\Source
		DiffSourceToFile(ZCCSPFiles()\Source, sTemp)
	Else

		CompilerIf Defined(ZC_Tool, #PB_Constant)
			LoadSourceFile(sTemp)								; the tool: the styled copy opens in the IDE
		CompilerElse
			DiffFileToFile(ZCCSPFiles()\sPath, sTemp)
		CompilerEndIf

	EndIf

EndProcedure

; --------------------------------------------------------------------------------------------
; The window
; --------------------------------------------------------------------------------------------

Procedure ZC_CodeStyleProject()
	Protected iXml.i, iDlg.i, iWin.i, iFiles.i, iNames.i, iEdit.i, iEvent.i, iGadget.i, bDone.b, bApply.b
	Protected iChanges.i, iRow.i, iX.i, iY.i, iBefore.i, iAfter.i, iWritten.i, sInfo.s, oErrors.String, iBack.i
	Protected iBtnAll.i, iBtnNone.i, iBtnDiff.i, iBtnCheck.i, iBtnOptions.i, iBtnApply.i, iBtnCancel.i, iChanged.i
	Protected sAsk.s		; [ZC-CSPWarn]
	Protected sWinName.s	; [ZC-FormatNoNames] csproject / csprojectfmt
	Protected iT.i			; [ZC-CSTiming]
	Protected oWhen.String		; [ZC-CSPtrDef] "before" (+ a note when the fixed copy passed)
	Protected oAfter.String		; [ZC-CSPThread] "after"
	Protected bChecked.b		; [ZC-CSPThread] the check before has run (it runs once the window is open)

	CompilerIf Defined(ZC_Tool, #PB_Constant) = #False
		SetCursor_(LoadCursor_(0, #IDC_WAIT))
	CompilerEndIf

	ZC_CS_TimeReset()		; [ZC-CSTiming]
	iT = ElapsedMilliseconds()
	ZC_CSP_Gather()
	ZC_CS_TimeAdd("project: the files gathered (read)", iT)

	If ListSize(ZCCSPFiles()) = 0
		MessageRequester("Code Styler", "There are no files to style.", #PB_MessageRequester_Info)
		ProcedureReturn
	EndIf

	; [ZC-CSPThread] the check before styling runs once the window is open (in its own thread, see below)
	iT			= ElapsedMilliseconds()		; [ZC-CSTiming]
	iChanges	= iZC_CSP_Analyse()
	ZC_CS_TimeAdd("project: analyse, every file", iT)
	iT = ElapsedMilliseconds()
	ZC_CSP_Rebuild()
	ZC_CS_TimeAdd("project: rebuild, every file", iT)

	iXml = iZC_DlgLang_CatchXML(#PB_Any, ?ZCCSXmlStart, ?ZCCSXmlEnd - ?ZCCSXmlStart)	; [ZC-DlgLang] was CatchXML(): the texts in the IDE's language

	If iXml = 0 Or XMLStatus(iXml) <> #PB_XML_Success

		If iXml
			FreeXML(iXml)
		EndIf

		ZC_CS_Clear()
		ClearList(ZCCSPFiles())
		ProcedureReturn
	EndIf

	iDlg = CreateDialog(#PB_Any)
	sWinName = "csproject"

	If gbZCCSFormatMode		; [ZC-FormatNoNames] Format Code: its window has no names list (nothing is renamed)
		sWinName = "csprojectfmt"
	EndIf

	If iDlg = 0 Or OpenXMLDialog(iDlg, iXml, sWinName, #PB_Ignore, #PB_Ignore, #PB_Ignore, #PB_Ignore, WindowID(#WINDOW_Main)) = 0

		If iDlg
			FreeDialog(iDlg)
		EndIf

		FreeXML(iXml)
		ZC_CS_Clear()
		ClearList(ZCCSPFiles())
		ProcedureReturn
	EndIf

	iWin		= DialogWindow(iDlg)
	SetWindowTitle(iWin, GetWindowTitle(iWin) + #ZC_CS_TitleTail$)	; [ZC-VerTitle]
	iFiles		= DialogGadget(iDlg, "LstFiles")
	iNames		= DialogGadget(iDlg, "LstNames")
	iEdit		= DialogGadget(iDlg, "EdtCheck")
	iBtnAll		= DialogGadget(iDlg, "BtnAll")
	iBtnNone	= DialogGadget(iDlg, "BtnNone")
	iBtnDiff	= DialogGadget(iDlg, "BtnDiff")
	iBtnCheck	= DialogGadget(iDlg, "BtnCheck")
	iBtnOptions	= DialogGadget(iDlg, "BtnOptions")
	iBtnApply	= DialogGadget(iDlg, "BtnApply")
	iBtnCancel	= DialogGadget(iDlg, "BtnCancel")
	ResizeWindow(iWin, #PB_Ignore, #PB_Ignore, WindowWidth(#WINDOW_Main) * 0.8, WindowHeight(#WINDOW_Main) * 0.8)
	iX			= WindowX(#WINDOW_Main) + (WindowWidth(#WINDOW_Main)  - WindowWidth(iWin))  / 2
	iY			= WindowY(#WINDOW_Main) + (WindowHeight(#WINDOW_Main) - WindowHeight(iWin)) / 2
	ResizeWindow(iWin, iX, iY, #PB_Ignore, #PB_Ignore)

	SetGadgetItemText(iFiles, -1, "File", 0)
	SetGadgetItemAttribute(iFiles, 0, #PB_ListIcon_ColumnWidth, 220, 0)
	AddGadgetColumn(iFiles, 1, "Renamed names in it",	130)
	AddGadgetColumn(iFiles, 2, "Lines",					60)
	AddGadgetColumn(iFiles, 3, "State",					230)
	AddGadgetColumn(iFiles, 4, "Folder",				400)

	If gbZCCSFormatMode		; [ZC-FormatNoNames] no names are renamed: that column is always 0, so it isn't shown
		SetGadgetItemText(iFiles, -1, "", 1)
		SetGadgetItemAttribute(iFiles, 0, #PB_ListIcon_ColumnWidth, 0, 1)
	EndIf


	SetGadgetItemText(iNames, -1, "Name now", 0)
	SetGadgetItemAttribute(iNames, 0, #PB_ListIcon_ColumnWidth, 180, 0)
	AddGadgetColumn(iNames, 1, "New name",	180)
	AddGadgetColumn(iNames, 2, "Kind",		110)
	AddGadgetColumn(iNames, 3, "Where",		250)
	AddGadgetColumn(iNames, 4, "Uses",		50)
	AddGadgetColumn(iNames, 5, "Left as it is because ...", 320)
	AddKeyboardShortcut(iWin, #PB_Shortcut_Escape, 1)

	; [ZC-CSPThread] what the check in its thread needs of the window
	giZCCSPWin			= iWin
	giZCCSPTxtCheck		= DialogGadget(iDlg, "TxtCheck")
	giZCCSPBtnCancel	= iBtnCancel
	gaZCCSPBusy(0)		= iFiles
	gaZCCSPBusy(1)		= iNames
	gaZCCSPBusy(2)		= iBtnAll
	gaZCCSPBusy(3)		= iBtnNone
	gaZCCSPBusy(4)		= iBtnDiff
	gaZCCSPBusy(5)		= iBtnCheck
	gaZCCSPBusy(6)		= iBtnOptions
	gaZCCSPBusy(7)		= iBtnApply

	DisableWindow(#WINDOW_Main, #True)

	Repeat
		ZC_CSP_FillFiles(iFiles)
		ZC_CSP_FillNames(iNames)
		iChanged = 0

		ForEach ZCCSPFiles()

			If ZCCSPFiles()\bChanged
				iChanged + 1
			EndIf

		Next

		If gbZCCSFormatMode		; [ZC-FormatNoNames] layout only
			sInfo = Str(ListSize(ZCCSPFiles())) + " file(s), " + Str(iChanged) + " of them to change;  layout only - " + Str(iZCCSLayoutLines) + " blank line change(s) + spacing and columns.  Nothing is renamed."
		Else
			sInfo = Str(ListSize(ZCCSPFiles())) + " file(s), " + Str(iChanged) + " of them to change;  " + Str(iChanges) + " name(s) to rename (in every file that uses them), " + Str(iZCCSTypeDrops) + " type suffix(es) to take off, " + Str(iZCCSPtrTypes) + " pointer(s) given .Integer, " + Str(iZCCSPtrFixes) + " Protected.i *p line(s) fixed, " + Str(iZCCSLayoutLines) + " blank line change(s) + spacing."
		EndIf	; [ZC-FormatNoNames]

		If sZCCSPMain <> ""
			sInfo + "  Main file: " + GetFilePart(sZCCSPMain)
		EndIf

		SetGadgetText(DialogGadget(iDlg, "TxtInfo"), sInfo)

		; [ZC-CSPThread] before anything changes (was before the window opened, and the IDE waited for it)
		If bChecked = #False
			bChecked	= #True
			oWhen\s		= "before"
			iT			= ElapsedMilliseconds()		; [ZC-CSTiming]
			iBefore		= iZC_CSP_CheckWait(sZCCSPMain, #True, @oWhen)		; [ZC-CSPtrDef] the fixed copy too
			ZC_CS_TimeAdd("project: syntax check before (the compiler, in its thread)", iT)
			ZC_CS_TimeReport("analysed and checked, the window open")
			SetGadgetText(giZCCSPTxtCheck, sZC_CSP_CheckText(iBefore, oWhen\s))		; [ZC-CSPtrDef] oWhen\s (was "before")
			SetGadgetText(iEdit, sZCCSPCheckOut)
		EndIf

		bDone = #False

		Repeat
			iEvent = WaitWindowEvent()

			If EventWindow() <> iWin
				DispatchEvent(iEvent)			; the Compare window and the rest of the IDE carry on as normal
				Continue
			EndIf

			Select iEvent
				Case #PB_Event_CloseWindow
					bDone = #True

				Case #PB_Event_Menu

					If EventMenu() = 1			; Esc
						bDone = #True
					EndIf

				Case #PB_Event_Gadget
					iGadget = EventGadget()

					Select iGadget
						Case iFiles				; a file ticked / unticked: the names it shares follow (rebuilt only when a tick changed)

							If bZC_CSP_FileTicksChanged(iFiles)
								ZC_CS_ReadTicks(iNames)
								ZC_CSP_ReadFileTicks(iFiles)
								ZC_CSP_Rebuild()
								bDone = 2
							EndIf

						Case iBtnAll, iBtnNone

							For iRow = 0 To CountGadgetItems(iNames) - 1

								If iGadget = iBtnAll And GetGadgetItemText(iNames, iRow, 5) = ""
									SetGadgetItemState(iNames, iRow, #PB_ListIcon_Checked)
								Else
									SetGadgetItemState(iNames, iRow, 0)
								EndIf

							Next

						Case iBtnDiff			; the selected file against its styled text
							ZC_CS_ReadTicks(iNames)
							ZC_CSP_ReadFileTicks(iFiles)
							ZC_CSP_Rebuild()
							iRow = GetGadgetState(iFiles)

							If iRow < 0
								iRow = 0
							EndIf

							ZC_CSP_ShowDiff(iRow)

						Case iBtnCheck			; the files as they are on the disk now
							oWhen\s	= "now"
							iBefore	= iZC_CSP_CheckWait(sZCCSPMain, #True, @oWhen)		; [ZC-CSPThread] in its thread (was iZC_CSP_CheckFixed())
							SetGadgetText(giZCCSPTxtCheck, sZC_CSP_CheckText(iBefore, oWhen\s))
							SetGadgetText(iEdit, sZCCSPCheckOut)

						Case iBtnOptions
							ZC_CS_ReadTicks(iNames)
							ZC_CodeStyleOptions(iWin)
							iChanges = iZC_CSP_Analyse()		; again, with the new options
							ZC_CSP_ReadFileTicks(iFiles)		; the unticked files still count
							ZC_CSP_Rebuild()
							bDone = 2

						Case iBtnApply

							; [ZC-CSPWarn] with no good check before, the check after proves nothing: ask first
							If iBefore <> 1

								sAsk = sZC_CSP_CheckText(iBefore, "before styling")											+ #LF$ + #LF$
								sAsk + "So the check after Apply can't tell you whether the styling broke anything"			+ #LF$
								sAsk + "(it would fail either way, and putting the files back wouldn't be offered)."		+ #LF$ + #LF$
								sAsk + "Fix that first and press Syntax check - or apply anyway?"

								If MessageRequester("Code Styler", sAsk, #PB_MessageRequester_YesNo | #PB_MessageRequester_Warning) <> #PB_MessageRequester_Yes
									Continue
								EndIf

							EndIf

							bApply	= #True
							bDone	= #True

						Case iBtnCancel
							bDone = #True
					EndSelect

			EndSelect

		Until bDone

	Until bDone <> 2

	; [ZC-CSPThread] Apply, then the check after it, while the window is still open: the compiler runs in its own
	; thread and the window shows "checking ..." with Stop check (the window was closed first, and the IDE waited)
	If bApply
		ZC_CS_ReadTicks(iNames)
		ZC_CSP_ReadFileTicks(iFiles)
		ZC_CSP_Rebuild()
		ZC_CSP_Busy(#True, "Apply: writing the files ...")
		DisableWindow(#WINDOW_Main, #False)		; as before: the files are written (and saved) with the IDE's window on

		iT			= ElapsedMilliseconds()		; [ZC-CSTiming]
		iWritten	= iZC_CSP_Apply(@oErrors)
		ZC_CS_TimeAdd("project: Apply (the files written)", iT)

		If iWritten > 0
			DisableWindow(#WINDOW_Main, #True)		; [ZC-CSPThread] nothing is edited while the check after runs
			oAfter\s	= "after"
			iT			= ElapsedMilliseconds()		; [ZC-CSTiming]
			iAfter		= iZC_CSP_CheckWait(sZCCSPMain, #False, @oAfter)
			ZC_CS_TimeAdd("project: syntax check after (the compiler, in its thread)", iT)
		EndIf

	EndIf

	DisableWindow(#WINDOW_Main, #False)
	FreeDialog(iDlg)
	FreeXML(iXml)
	giZCCSPWin			= 0		; [ZC-CSPThread] the window is gone
	giZCCSPTxtCheck		= 0
	giZCCSPBtnCancel	= 0

	For iRow = 0 To ArraySize(gaZCCSPBusy())
		gaZCCSPBusy(iRow) = 0
	Next

	SetActiveWindow(#WINDOW_Main)

	If bApply

		If oErrors\s <> ""
			MessageRequester("Code Styler", oErrors\s, #PB_MessageRequester_Warning)
		EndIf

		If iWritten > 0

			If iAfter = 0 And iBefore = 1

				If MessageRequester("Code Styler", "The syntax check passed before styling and FAILS now:" + #LF$ + #LF$ + sZCCSPCheckFirst + #LF$ + #LF$ + "Put the " + Str(iWritten) + " file(s) back as they were (from their .bak copies)?", #PB_MessageRequester_YesNo | #PB_MessageRequester_Warning) = #PB_MessageRequester_Yes
					iBack = iZC_CSP_PutBack()
					ChangeStatus("Code Styler: " + Str(iBack) + " file(s) put back as they were", 6000)
				Else
					ChangeStatus("Code Styler: " + Str(iWritten) + " file(s) styled - the syntax check fails: " + sZCCSPCheckFirst, 8000)
				EndIf

			ElseIf iAfter = 1
				ChangeStatus("Code Styler: " + Str(iWritten) + " file(s) styled (.bak copies made), syntax check passed", 6000)
			Else
				ChangeStatus("Code Styler: " + Str(iWritten) + " file(s) styled (.bak copies made). " + sZC_CSP_CheckText(iAfter, "after"), 8000)
			EndIf

			CompilerIf Defined(ZC_Tool, #PB_Constant) = #False

				If *ActiveSource And *ActiveSource <> *ProjectInfo
					iT = ElapsedMilliseconds()		; [ZC-CSTiming3]
					FullSourceScan(*ActiveSource)		; the panels and the Variable Viewer see the new names
					UpdateProcedureList()
					UpdateVariableViewer()
					ZC_CS_TimeAdd("project: the panels read the active file again", iT)
					SetActiveGadget(*ActiveSource\EditorGadget)
				EndIf

			CompilerEndIf

		Else
			ChangeStatus("Code Styler: nothing was written", 4000)
		EndIf

	EndIf

	If bApply		; [ZC-CSTiming] where the time went (the status bar keeps the result)
		ZC_CS_TimeReport("after Apply", #False)
	EndIf

	ZC_CS_Clear()
	ClearList(ZCCSPFiles())
	ClearMap(ZCCSPSeen())
	sZCCSPCheckOut = ""
EndProcedure

