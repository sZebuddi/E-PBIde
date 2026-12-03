; --------------------------------------------------------------------------------------------
;  [ZC-Licence] Copyright (c) 2026 Zeb (github.com/sZebuddi). Written by Zeb & Claude.
;  Part of an unofficial modified PureBasic IDE. Licensed under the GNU GPL v3 -
;  see LICENSE in the project root. Not made or supported by Fantaisie Software.
;  [ZC-Credit] Extra term (GPL v3 s.7b): keep the Zeb & Claude credit - see ZC-NOTICE.txt.
; --------------------------------------------------------------------------------------------
;  [ZC-Toolchain] New file - added by Zeb & Claude, 2026-12-03
;  Last updated : 03/12/2026 13:30 UK   (version 2.3 [ZC-TcWarnFit] the warning's text box is measured to fit its text);  03/12/2026 13:00 UK   (version 2.2 [ZC-TcWarnBox] the warning at the first open after each IDE start, in its own window, with "don't show this again");  03/12/2026 12:00 UK   (version 2.1 [ZC-TcWarn] the warning says who it is for);  03/12/2026 11:40 UK   (version 2 [ZC-TcInputs] each preset remembers its input files);  03/12/2026 10:30 UK   (version 1 - from ZC Studio Toolchain 2.9, its 12 tests passed)
;
;  Compiler > Advanced C Options: a front-end for the C tools - GCC, ar, polink, lld-link, pbcompilerc
;  and (optional) clang. A list of steps (a "preset") runs with your own flags:
;      tool  arguments      tool = gcc | ar | polink | lld | pbc | clang | "full\path\to.exe"
;      -tool arguments      a leading "-" ignores a non-zero exit code for that step
;      ; comment            clean / fetchc "dest.c" / echo text  are done by the IDE itself
;  Placeholders: %FILE% %PROJ% %SRC% %NAME% %ALLSRC% %OBJS% %DIR% %PBHOME%
;    - the steps run in a thread (the IDE never freezes), Stop kills the step that's running
;    - PureBasic's own gcc only compiles: gcc steps get -B"<gcc's folder>/" so it finds cc1 / as
;    - a program that can't start (a missing DLL...) gets a line in the output, no Windows error box
;    - built-in presets can't be changed; edited steps are saved when a run ends OK, or with Save
;    - the first open after each IDE start shows the warnings, until "don't show this again" is ticked; its settings: ZC_Toolchain.prefs beside the IDE's
;      preferences (the first open takes the standalone ZC Studio Toolchain's presets and tool paths)
;  Windows only. Its window is #PB_Any and gets its events by BindEvent(), so the IDE's event loop needs
;  nothing. Included by PureBasic.pb near the end; UserInterface.pb calls ZC_ToolchainOpen().
; --------------------------------------------------------------------------------------------

#ZC_Tc_Gcc			= 0
#ZC_Tc_Ar			= 1
#ZC_Tc_Polink		= 2
#ZC_Tc_Lld			= 3
#ZC_Tc_Pbc			= 4
#ZC_Tc_Clang		= 5
#ZC_Tc_ToolCount	= 6

#ZC_Tc_MenuRun		= 30101		; F5 in its window (its own menu event number)

Structure ZC_TcPreset
	sName.s
	sSteps.s
	bBuiltIn.b			; made by ZC_Tc_DefaultPresets(): never saved, never overwritten
	bUnsaved.b			; a new preset that has not run OK / been saved yet
	sInputs.s			; [ZC-TcInputs] v2 - its input files, "|" between them (built-ins too - saved by name)
EndStructure

; a snapshot of everything the thread needs - filled before it starts, the thread never touches gadgets
Structure ZC_TcJob
	sPresetName.s
	sSteps.s
	sWorkDir.s
	sCurFile.s
	sPbHome.s
	arr_ToolPath.s[#ZC_Tc_ToolCount]
	List ll_Inputs.s()
EndStructure

Global NewList gll_ZCTcPresets.ZC_TcPreset()
Global NewList gll_ZCTcLogQueue.s()
Global Dim garr_ZCTcKey.s(#ZC_Tc_ToolCount - 1)
Global Dim garr_ZCTcExe.s(#ZC_Tc_ToolCount - 1)
Global Dim garr_ZCTcLabel.s(#ZC_Tc_ToolCount - 1)
Global Dim garr_ZCTcStr.i(#ZC_Tc_ToolCount - 1)
Global Dim garr_ZCTcBtn.i(#ZC_Tc_ToolCount - 1)
Global gstZCTcJob.ZC_TcJob

Global giZCTcDlg.i, giZCTcXml.i, giZCTcWin.i, giZCTcFont.i
Global giZCTcThread.i, giZCTcLogMutex.i, giZCTcRunStart.i, giZCTcCurPreset.i = -1
Global gbZCTcLogPosted.b, gbZCTcStop.b, gbZCTcBusy.b
Global gsZCTcCurFile.s, gsZCTcPrefs.s

; [ZC-TcWarnBox] the warning window: shown at the first open after each IDE start, until "don't show this again" is ticked
#ZC_Tc_WarnVer = 2		; raise it whenever the warning text changes: everyone sees the new text once more
Global giZCTcWarnDlg.i, giZCTcWarnWin.i, giZCTcWarnChk.i, giZCTcWarnOk.i
Global gbZCTcWarnOff.b, gbZCTcWarnShown.b

; the window's gadgets, looked up once when it opens
Global giZCTcBtnDetect.i, giZCTcStrWork.i, giZCTcBtnWork.i, giZCTcBtnOpenWork.i
Global giZCTcLstInputs.i, giZCTcBtnAddIn.i, giZCTcBtnDelIn.i, giZCTcBtnClrIn.i
Global giZCTcCmbPreset.i, giZCTcBtnNew.i, giZCTcBtnSave.i, giZCTcBtnRevert.i, giZCTcBtnDel.i
Global giZCTcBtnRun.i, giZCTcBtnStop.i, giZCTcBtnClrOut.i
Global giZCTcSplit.i, giZCTcEdtSteps.i, giZCTcEdtOutput.i, giZCTcTxtStatus.i

garr_ZCTcKey(#ZC_Tc_Gcc)	= "gcc"		: garr_ZCTcExe(#ZC_Tc_Gcc)		= "gcc.exe"			: garr_ZCTcLabel(#ZC_Tc_Gcc)	= "GCC"
garr_ZCTcKey(#ZC_Tc_Ar)		= "ar"		: garr_ZCTcExe(#ZC_Tc_Ar)		= "ar.exe"			: garr_ZCTcLabel(#ZC_Tc_Ar)		= "ar"
garr_ZCTcKey(#ZC_Tc_Polink)	= "polink"	: garr_ZCTcExe(#ZC_Tc_Polink)	= "polink.exe"		: garr_ZCTcLabel(#ZC_Tc_Polink)	= "polink"
garr_ZCTcKey(#ZC_Tc_Lld)	= "lld"		: garr_ZCTcExe(#ZC_Tc_Lld)		= "lld-link.exe"	: garr_ZCTcLabel(#ZC_Tc_Lld)	= "lld-link"
garr_ZCTcKey(#ZC_Tc_Pbc)	= "pbc"		: garr_ZCTcExe(#ZC_Tc_Pbc)		= "pbcompilerc.exe"	: garr_ZCTcLabel(#ZC_Tc_Pbc)	= "pbcompilerc"
garr_ZCTcKey(#ZC_Tc_Clang)	= "clang"	: garr_ZCTcExe(#ZC_Tc_Clang)	= "clang.exe"		: garr_ZCTcLabel(#ZC_Tc_Clang)	= "clang"

Declare ZC_Tc_SavePrefs()

;- --- Output (thread safe) -----------------------------------------------------

; any thread: queue a line; the window shows it on #ZC_Event_TcLog (one event per batch, not per line)
Procedure ZC_Tc_Log(sText.s)
	Protected bPost.b

	LockMutex(giZCTcLogMutex)
	AddElement(gll_ZCTcLogQueue())
	gll_ZCTcLogQueue()	= sText
	bPost				= Bool(Not gbZCTcLogPosted)
	gbZCTcLogPosted		= #True
	UnlockMutex(giZCTcLogMutex)

	If bPost
		PostEvent(#ZC_Event_TcLog, giZCTcWin, 0)
	EndIf

EndProcedure

; main thread: the queued lines into the output
Procedure ZC_Tc_FlushLog()
	Protected NewList ll_Lines.s()

	LockMutex(giZCTcLogMutex)
	CopyList(gll_ZCTcLogQueue(), ll_Lines())
	ClearList(gll_ZCTcLogQueue())
	gbZCTcLogPosted = #False
	UnlockMutex(giZCTcLogMutex)

	If ListSize(ll_Lines()) And IsGadget(giZCTcEdtOutput)

		ForEach ll_Lines()
			AddGadgetItem(giZCTcEdtOutput, -1, ll_Lines())
		Next

		SendMessage_(GadgetID(giZCTcEdtOutput), #WM_VSCROLL, #SB_BOTTOM, 0)
	EndIf

	FreeList(ll_Lines())
EndProcedure

;- --- Tool detection (main thread) ---------------------------------------------

Procedure.s sZC_Tc_InPath(sFile.s)
	Protected sPath.s = GetEnvironmentVariable("PATH"), iCount.i = CountString(sPath, ";") + 1, iIndex.i, sDir.s

	For iIndex = 1 To iCount
		sDir = Trim(StringField(sPath, iIndex, ";"))

		If sDir

			If Right(sDir, 1) <> "\" : sDir + "\" : EndIf

			If FileSize(sDir + sFile) > 0
				ProcedureReturn sDir + sFile
			EndIf

		EndIf

	Next

	ProcedureReturn ""
EndProcedure

Procedure.s sZC_Tc_FindFile(sDir.s, sFile.s, iDepth.i = 0)
	Protected iDir.i, sName.s, sFound.s

	If iDepth > 6 Or sDir = ""	: ProcedureReturn ""	: EndIf
	If Right(sDir, 1) <> "\"	: sDir + "\"			: EndIf

	If FileSize(sDir + sFile) > 0
		ProcedureReturn sDir + sFile
	EndIf

	iDir = ExamineDirectory(#PB_Any, sDir, "*")

	If iDir

		While NextDirectoryEntry(iDir)
			sName = DirectoryEntryName(iDir)

			If DirectoryEntryType(iDir) = #PB_DirectoryEntry_Directory And sName <> "." And sName <> ".."
				sFound = sZC_Tc_FindFile(sDir + sName, sFile, iDepth + 1)
				If sFound : Break : EndIf
			EndIf

		Wend

		FinishDirectory(iDir)
	EndIf

	ProcedureReturn sFound
EndProcedure

; the PureBasic folder: the one this IDE runs from
Procedure.s sZC_Tc_PbHome()
	Protected sHome.s = PureBasicPath$

	If sHome <> "" And Right(sHome, 1) <> "\" : sHome + "\" : EndIf

	ProcedureReturn sHome
EndProcedure

Procedure ZC_Tc_AutoDetect(bForce.b = #False)
	Protected iTool.i, sCurrent.s, sFound.s, sLlvm.s = GetEnvironmentVariable("ProgramFiles") + "\LLVM\bin\"

	For iTool = 0 To #ZC_Tc_ToolCount - 1
		sCurrent = GetGadgetText(garr_ZCTcStr(iTool))

		If bForce Or sCurrent = "" Or FileSize(sCurrent) <= 0
			sFound = sZC_Tc_FindFile(sZC_Tc_PbHome() + "Compilers", garr_ZCTcExe(iTool))		; 1) PureBasic's own tools

			If sFound = "" And (iTool = #ZC_Tc_Lld Or iTool = #ZC_Tc_Clang) And FileSize(sLlvm + garr_ZCTcExe(iTool)) > 0
				sFound = sLlvm + garr_ZCTcExe(iTool)											; 2) the default LLVM install
			EndIf

			If sFound = ""
				sFound = sZC_Tc_InPath(garr_ZCTcExe(iTool))										; 3) anything on PATH
			EndIf

			If sFound
				SetGadgetText(garr_ZCTcStr(iTool), sFound)
			EndIf

		EndIf

	Next

EndProcedure

;- --- Placeholders (thread) ----------------------------------------------------

Procedure.s sZC_Tc_AllSources()
	Protected sList.s

	ForEach gstZCTcJob\ll_Inputs()
		sList + " " + #DQUOTE$ + gstZCTcJob\ll_Inputs() + #DQUOTE$
	Next

	ProcedureReturn Trim(sList)
EndProcedure

Procedure.s sZC_Tc_AllObjects()
	Protected iDir.i, sExt.s, sList.s

	iDir = ExamineDirectory(#PB_Any, gstZCTcJob\sWorkDir, "*.*")

	If iDir

		While NextDirectoryEntry(iDir)

			If DirectoryEntryType(iDir) = #PB_DirectoryEntry_File
				sExt = LCase(GetExtensionPart(DirectoryEntryName(iDir)))

				If sExt = "o" Or sExt = "obj"
					sList + " " + #DQUOTE$ + gstZCTcJob\sWorkDir + "\" + DirectoryEntryName(iDir) + #DQUOTE$
				EndIf

			EndIf

		Wend

		FinishDirectory(iDir)
	EndIf

	ProcedureReturn Trim(sList)
EndProcedure

Procedure.s sZC_Tc_Expand(sText.s, sSrc.s)
	Protected sProj.s = GetFilePart(gstZCTcJob\sCurFile, #PB_FileSystem_NoExtension)

	If sProj = "" : sProj = "output" : EndIf

	If FindString(sText, "%ALLSRC%")	: sText = ReplaceString(sText, "%ALLSRC%",	sZC_Tc_AllSources())	: EndIf
	If FindString(sText, "%OBJS%")		: sText = ReplaceString(sText, "%OBJS%",	sZC_Tc_AllObjects())	: EndIf

	sText = ReplaceString(sText, "%FILE%",		gstZCTcJob\sCurFile)
	sText = ReplaceString(sText, "%PROJ%",		sProj)
	sText = ReplaceString(sText, "%SRC%",		sSrc)
	sText = ReplaceString(sText, "%NAME%",		GetFilePart(sSrc, #PB_FileSystem_NoExtension))
	sText = ReplaceString(sText, "%DIR%",		gstZCTcJob\sWorkDir)
	sText = ReplaceString(sText, "%PBHOME%",	RTrim(gstZCTcJob\sPbHome, "\"))

	ProcedureReturn sText
EndProcedure

;- --- Running (thread) ---------------------------------------------------------

; the program's exit code, -1 = could not start, -2 = stopped
Procedure.i iZC_Tc_RunTool(sExe.s, sArgs.s)
	Protected iProg.i, sLine.s, iExit.i, iOldMode.i

	ZC_Tc_Log("> " + GetFilePart(sExe) + " " + sArgs)

	iOldMode	= SetErrorMode_(#SEM_FAILCRITICALERRORS)	; a missing DLL: no Windows error box (the program inherits this) - the output says it
	iProg		= RunProgram(sExe, sArgs, gstZCTcJob\sWorkDir, #PB_Program_Open | #PB_Program_Read | #PB_Program_Error | #PB_Program_Hide)
	SetErrorMode_(iOldMode)

	If iProg = 0
		ZC_Tc_Log("!! could not start: " + sExe)
		ProcedureReturn -1
	EndIf

	While ProgramRunning(iProg)

		If gbZCTcStop
			KillProgram(iProg)
			CloseProgram(iProg)
			ZC_Tc_Log("!! stopped")
			ProcedureReturn -2
		EndIf

		If AvailableProgramOutput(iProg)
			ZC_Tc_Log(ReadProgramString(iProg))
		Else
			sLine = ReadProgramError(iProg)

			If sLine
				ZC_Tc_Log(sLine)
			Else
				Delay(5)
			EndIf

		EndIf

	Wend

	While AvailableProgramOutput(iProg) : ZC_Tc_Log(ReadProgramString(iProg)) : Wend

	sLine = ReadProgramError(iProg)

	While sLine
		ZC_Tc_Log(sLine)
		sLine = ReadProgramError(iProg)
	Wend

	iExit = ProgramExitCode(iProg)
	CloseProgram(iProg)

	Select iExit & $FFFFFFFF													; Windows' own "could not start" codes, said in words

		Case $C0000135
			ZC_Tc_Log("!! " + GetFilePart(sExe) + " could not start: a DLL it needs is missing (put the DLL next to the exe)")

		Case $C0000139
			ZC_Tc_Log("!! " + GetFilePart(sExe) + " could not start: a function it needs is missing from one of its DLLs (a wrong DLL version)")

		Case $C000007B
			ZC_Tc_Log("!! " + GetFilePart(sExe) + " could not start: a 32-bit / 64-bit mix-up in it or one of its DLLs")

	EndSelect

	ProcedureReturn iExit
EndProcedure

Procedure ZC_Tc_Clean()
	Protected iDir.i, sExt.s, iCount.i

	iDir = ExamineDirectory(#PB_Any, gstZCTcJob\sWorkDir, "*.*")

	If iDir

		While NextDirectoryEntry(iDir)
			sExt = LCase(GetExtensionPart(DirectoryEntryName(iDir)))

			If DirectoryEntryType(iDir) = #PB_DirectoryEntry_File And (sExt = "o" Or sExt = "obj")
				If DeleteFile(gstZCTcJob\sWorkDir + "\" + DirectoryEntryName(iDir)) : iCount + 1 : EndIf
			EndIf

		Wend

		FinishDirectory(iDir)
	EndIf

	ZC_Tc_Log("> clean: removed " + Str(iCount) + " object file(s)")
EndProcedure

; copy the newest purebasic.c written since this run started
Procedure.i iZC_Tc_FetchC(sDest.s)
	Protected Dim arr_Dirs.s(3)
	Protected iIndex.i, sCand.s, sBest.s, iDate.i, iBestDate.i, iResult.i = 1

	sDest = Trim(sDest, #DQUOTE$)

	If sDest = ""
		sDest = gstZCTcJob\sWorkDir + "\" + sZC_Tc_Expand("%PROJ%", "") + ".c"
	EndIf

	arr_Dirs(0) = gstZCTcJob\sWorkDir + "\"
	arr_Dirs(1) = GetPathPart(gstZCTcJob\sCurFile)
	arr_Dirs(2) = GetPathPart(gstZCTcJob\arr_ToolPath[#ZC_Tc_Pbc])
	arr_Dirs(3) = GetTemporaryDirectory()

	For iIndex = 0 To 3
		sCand = arr_Dirs(iIndex) + "purebasic.c"

		If arr_Dirs(iIndex) And FileSize(sCand) > 0
			iDate = GetFileDate(sCand, #PB_Date_Modified)

			If iDate >= giZCTcRunStart - 5 And iDate > iBestDate
				sBest		= sCand
				iBestDate	= iDate
			EndIf

		EndIf

	Next

	If sBest = ""
		ZC_Tc_Log("!! fetchc: no fresh purebasic.c found (looked in the work, source, compiler and temp folders)")
	ElseIf CopyFile(sBest, sDest)
		ZC_Tc_Log("> fetchc: " + sBest + "  ->  " + sDest)
		iResult = 0
	Else
		ZC_Tc_Log("!! fetchc: copy failed to " + sDest)
	EndIf

	FreeArray(arr_Dirs())
	ProcedureReturn iResult
EndProcedure

Procedure.i iZC_Tc_RunLine(sLine.s)
	Protected sTool.s, sArgs.s, sExe.s, iPos.i, iTool.i, iExit.i, bIgnore.b

	sLine = Trim(sLine)

	If sLine = "" Or Left(sLine, 1) = ";"
		ProcedureReturn 0
	EndIf

	If Left(sLine, 1) = "-"
		bIgnore	= #True
		sLine	= Mid(sLine, 2)
	EndIf

	If Left(sLine, 1) = #DQUOTE$														; split into tool + arguments
		iPos = FindString(sLine, #DQUOTE$, 2)

		If iPos = 0 : iPos = Len(sLine) + 1 : EndIf

		sTool = Mid(sLine, 2, iPos - 2)
		sArgs = Trim(Mid(sLine, iPos + 1))
	Else
		iPos = FindString(sLine, " ")

		If iPos
			sTool = Left(sLine, iPos - 1)
			sArgs = Trim(Mid(sLine, iPos + 1))
		Else
			sTool = sLine
		EndIf

	EndIf

	If FindString(sArgs, "%FILE%") And gstZCTcJob\sCurFile = ""
		ZC_Tc_Log("!! this step needs %FILE% - save the source first")
		ProcedureReturn 1
	EndIf

	Select LCase(sTool)																	; the IDE's own steps

		Case "clean"
			ZC_Tc_Clean()
			ProcedureReturn 0

		Case "fetchc"
			iExit = iZC_Tc_FetchC(sZC_Tc_Expand(sArgs, ""))

		Case "echo"
			ZC_Tc_Log(sZC_Tc_Expand(sArgs, ""))
			ProcedureReturn 0

		Default
			sExe = sZC_Tc_Expand(sTool, "")												; placeholders in a program's own path too

			For iTool = 0 To #ZC_Tc_ToolCount - 1

				If LCase(sTool) = garr_ZCTcKey(iTool)
					sExe = gstZCTcJob\arr_ToolPath[iTool]

					If sExe = ""
						ZC_Tc_Log("!! no path set for " + garr_ZCTcLabel(iTool))
						ProcedureReturn 1
					EndIf

					; PureBasic's cut-down gcc keeps cc1.exe / as.exe next to gcc.exe, not in libexec\gcc\...:
					; -B tells it to look there (a "/" at the end - a "\" would escape the quote)
					If iTool = #ZC_Tc_Gcc And FindString(sArgs, "-B") = 0
						sArgs = "-B" + #DQUOTE$ + RTrim(GetPathPart(sExe), "\") + "/" + #DQUOTE$ + " " + sArgs
					EndIf

					Break
				EndIf

			Next

			If FindString(sArgs, "%SRC%") Or FindString(sArgs, "%NAME%")

				If ListSize(gstZCTcJob\ll_Inputs()) = 0
					ZC_Tc_Log("!! this step runs once per input file, but the input list is empty")
					ProcedureReturn 1
				EndIf

				ForEach gstZCTcJob\ll_Inputs()
					iExit = iZC_Tc_RunTool(sExe, sZC_Tc_Expand(sArgs, gstZCTcJob\ll_Inputs()))
					If iExit <> 0 Or gbZCTcStop : Break : EndIf
				Next

			Else
				iExit = iZC_Tc_RunTool(sExe, sZC_Tc_Expand(sArgs, ""))
			EndIf

	EndSelect

	If iExit <> 0 And bIgnore And Not gbZCTcStop
		ZC_Tc_Log("   (exit code " + Str(iExit) + " ignored)")
		iExit = 0
	EndIf

	ProcedureReturn iExit
EndProcedure

Procedure ZC_Tc_Thread(iUnused.i)
	Protected sSteps.s, iCount.i, iLine.i, iExit.i

	sSteps = ReplaceString(gstZCTcJob\sSteps, #CRLF$, #LF$)
	iCount = CountString(sSteps, #LF$) + 1

	If FileSize(gstZCTcJob\sWorkDir) <> -2
		CreateDirectory(gstZCTcJob\sWorkDir)
	EndIf

	ZC_Tc_Log("=== " + gstZCTcJob\sPresetName + " ===")

	For iLine = 1 To iCount

		If gbZCTcStop
			iExit = -2
			Break
		EndIf

		iExit = iZC_Tc_RunLine(StringField(sSteps, iLine, #LF$))

		If iExit <> 0
			ZC_Tc_Log("!! stopped at line " + Str(iLine) + " (exit code " + Str(iExit) + ")")
			Break
		EndIf

	Next

	If iExit = 0 : ZC_Tc_Log("=== done ===") : EndIf

	ZC_Tc_Log("")
	PostEvent(#ZC_Event_TcDone, giZCTcWin, 0, 0, iExit)
EndProcedure

;- --- Presets (main thread) ----------------------------------------------------

Procedure ZC_Tc_AddPreset(sName.s, sSteps.s, bBuiltIn.b = #False, bUnsaved.b = #False, sInputs.s = "")
	LastElement(gll_ZCTcPresets())
	AddElement(gll_ZCTcPresets())
	gll_ZCTcPresets()\sName		= sName
	gll_ZCTcPresets()\sSteps	= sSteps
	gll_ZCTcPresets()\bBuiltIn	= bBuiltIn
	gll_ZCTcPresets()\bUnsaved	= bUnsaved
	gll_ZCTcPresets()\sInputs	= sInputs		; [ZC-TcInputs]
EndProcedure

; [ZC-TcInputs] the input list as one string ("|" between the files), and back
Procedure.s sZC_Tc_InputsText()
	Protected iItem.i, sList.s

	For iItem = 0 To CountGadgetItems(giZCTcLstInputs) - 1

		If iItem : sList + "|" : EndIf

		sList + GetGadgetItemText(giZCTcLstInputs, iItem)
	Next

	ProcedureReturn sList
EndProcedure

Procedure ZC_Tc_SetInputs(sList.s)
	Protected iCount.i, iIndex.i, sFile.s

	ClearGadgetItems(giZCTcLstInputs)

	If sList = "" : ProcedureReturn : EndIf

	iCount = CountString(sList, "|") + 1

	For iIndex = 1 To iCount
		sFile = StringField(sList, iIndex, "|")
		If sFile : AddGadgetItem(giZCTcLstInputs, -1, sFile) : EndIf
	Next

EndProcedure

Procedure ZC_Tc_DefaultPresets()
	ZC_Tc_AddPreset("Check toolchain versions",
	                ~"-gcc --version\n" +
	                ~"-ar --version\n" +
	                ~"-lld --version\n" +
	                ~"-pbc /VERSION\n" +
	                ~"; polink prints its usage when run without arguments\n" +
	                ~"-polink", #True)

	ZC_Tc_AddPreset("C files -> objects (gcc)",
	                ~"; one gcc run per input file\n" +
	                ~"gcc -c \"%SRC%\" -O2 -Wall -o \"%DIR%\\%NAME%.o\"", #True)

	ZC_Tc_AddPreset("C files -> static lib (lld-link /lib)",
	                ~"clean\n" +
	                ~"gcc -c \"%SRC%\" -O2 -o \"%DIR%\\%NAME%.o\"\n" +
	                ~"lld /lib /out:\"%DIR%\\%PROJ%.lib\" %OBJS%\n" +
	                ~"; then in PB:  ImportC \"path\\to\\%PROJ%.lib\" ... EndImport", #True)

	ZC_Tc_AddPreset("C files -> static lib (ar)",
	                ~"clean\n" +
	                ~"gcc -c \"%SRC%\" -O2 -o \"%DIR%\\%NAME%.o\"\n" +
	                ~"ar rcs \"%DIR%\\%PROJ%.a\" %OBJS%", #True)

	ZC_Tc_AddPreset("C files -> DLL (lld-link)",
	                ~"; PureBasic's gcc only compiles - lld-link makes the DLL\n" +
	                ~"clean\n" +
	                ~"gcc -c \"%SRC%\" -O2 -o \"%DIR%\\%NAME%.o\"\n" +
	                ~"; /noentry: no DllMain. Name each function to export (or mark it __declspec(dllexport) in the C)\n" +
	                ~"lld /dll /noentry /out:\"%DIR%\\%PROJ%.dll\" /export:MyFunction %OBJS%", #True)

	ZC_Tc_AddPreset("PB source -> generated C -> custom gcc",
	                ~"; 1) let the C backend write its C code\n" +
	                ~"pbc \"%FILE%\" /COMMENTED /EXE \"%DIR%\\%PROJ%_pb.exe\"\n" +
	                ~"; 2) copy purebasic.c into the work folder\n" +
	                ~"fetchc \"%DIR%\\%PROJ%.c\"\n" +
	                ~"; 3) compile it with your own flags\n" +
	                ~"gcc -c \"%DIR%\\%PROJ%.c\" -O3 -march=native -o \"%DIR%\\%PROJ%.o\"\n" +
	                ~"; 4) link - needs PB's runtime libs, fill in the list for your program\n" +
	                ~"; polink /SUBSYSTEM:WINDOWS /OUT:\"%DIR%\\%PROJ%.exe\" \"%DIR%\\%PROJ%.o\" ...\n" +
	                ~"; lld /subsystem:windows /out:\"%DIR%\\%PROJ%.exe\" \"%DIR%\\%PROJ%.o\" ...", #True)

	ZC_Tc_AddPreset("Debug build (gcc: PDB names + DWARF)",
	                ~"; gcc -g writes gcc's own debug format (DWARF). lld-link /debug makes a PDB with every function's name\n" +
	                ~"; (call stacks / breakpoints in x64dbg, WinDbg, Visual Studio) and keeps the DWARF in the exe (gdb: source lines).\n" +
	                ~"; Warnings about .debug_ section names are normal. For source lines in the PDB: the clang preset.\n" +
	                ~"clean\n" +
	                ~"gcc -g -O0 -c \"%SRC%\" -o \"%DIR%\\%NAME%.o\"\n" +
	                ~"lld /debug /pdb:\"%DIR%\\%PROJ%.pdb\" /entry:start /subsystem:console /out:\"%DIR%\\%PROJ%.exe\" %OBJS% kernel32.lib /libpath:\"%PBHOME%\\PureLibraries\\Windows\\Libraries\"", #True)

	ZC_Tc_AddPreset("Debug build (clang: PDB with source lines)",
	                ~"; needs clang - the free LLVM for Windows (llvm.org): set its path in Tools (Auto-detect finds Program Files\\LLVM).\n" +
	                ~"; -gcodeview = Microsoft's debug format, so the PDB has every source line too.\n" +
	                ~"clean\n" +
	                ~"clang --target=x86_64-pc-windows-msvc -g -gcodeview -O0 -c \"%SRC%\" -o \"%DIR%\\%NAME%.obj\"\n" +
	                ~"lld /debug /pdb:\"%DIR%\\%PROJ%.pdb\" /entry:start /subsystem:console /out:\"%DIR%\\%PROJ%.exe\" %OBJS% kernel32.lib /libpath:\"%PBHOME%\\PureLibraries\\Windows\\Libraries\"", #True)

	ZC_Tc_AddPreset("Link objects -> exe (lld-link)",
	                ~"; no C library: the program starts at start() and ends with ExitProcess()\n" +
	                ~"; the Windows libs come from PureBasic's PureLibraries\\Windows\\Libraries\n" +
	                ~"lld /entry:start /subsystem:console /out:\"%DIR%\\%PROJ%.exe\" %OBJS% kernel32.lib /libpath:\"%PBHOME%\\PureLibraries\\Windows\\Libraries\"\n" +
	                ~"; polink /ENTRY:start /SUBSYSTEM:CONSOLE /OUT:\"%DIR%\\%PROJ%.exe\" %OBJS% kernel32.lib /LIBPATH:\"%PBHOME%\\PureLibraries\\Windows\\Libraries\"", #True)
EndProcedure

Procedure.i iZC_Tc_FindPreset(sName.s)

	ForEach gll_ZCTcPresets()

		If LCase(gll_ZCTcPresets()\sName) = LCase(sName)
			ProcedureReturn ListIndex(gll_ZCTcPresets())
		EndIf

	Next

	ProcedureReturn -1
EndProcedure

Procedure.s sZC_Tc_EditorSteps()
	ProcedureReturn ReplaceString(GetGadgetText(giZCTcEdtSteps), #CRLF$, #LF$)
EndProcedure

Procedure.b bZC_Tc_Modified()

	If giZCTcCurPreset >= 0 And SelectElement(gll_ZCTcPresets(), giZCTcCurPreset)
		ProcedureReturn Bool(sZC_Tc_EditorSteps() <> gll_ZCTcPresets()\sSteps)
	EndIf

	ProcedureReturn #False
EndProcedure

; Save / Revert / Delete and the status line follow the draft (only while no run is going)
Procedure ZC_Tc_UpdateState()
	Protected bModified.b, bBuiltIn.b, bUnsaved.b

	If gbZCTcBusy : ProcedureReturn : EndIf

	bModified = bZC_Tc_Modified()

	If giZCTcCurPreset >= 0 And SelectElement(gll_ZCTcPresets(), giZCTcCurPreset)
		bBuiltIn = gll_ZCTcPresets()\bBuiltIn
		bUnsaved = gll_ZCTcPresets()\bUnsaved
	EndIf

	DisableGadget(giZCTcBtnSave,	Bool(Not (bModified Or bUnsaved)))
	DisableGadget(giZCTcBtnRevert,	Bool(Not bModified))
	DisableGadget(giZCTcBtnDel,		bBuiltIn)

	If bModified And bBuiltIn
		SetGadgetText(giZCTcTxtStatus, "Steps changed - a built-in preset: a run that ends OK (or Save) asks a name for a new preset")
	ElseIf bModified Or bUnsaved
		SetGadgetText(giZCTcTxtStatus, "Steps changed - not saved yet: a run that ends OK saves them, or press Save")
	Else
		SetGadgetText(giZCTcTxtStatus, "Ready")
	EndIf

EndProcedure

Procedure ZC_Tc_ShowPreset(iIndex.i)

	If iIndex >= 0 And SelectElement(gll_ZCTcPresets(), iIndex)
		SetGadgetText(giZCTcEdtSteps, ReplaceString(gll_ZCTcPresets()\sSteps, #LF$, #CRLF$))
		ZC_Tc_SetInputs(gll_ZCTcPresets()\sInputs)										; [ZC-TcInputs] its own input files
		giZCTcCurPreset = iIndex
	EndIf

	ZC_Tc_UpdateState()
EndProcedure

Procedure ZC_Tc_FillPresets(iSelect.i)
	ClearGadgetItems(giZCTcCmbPreset)

	ForEach gll_ZCTcPresets()

		If gll_ZCTcPresets()\bBuiltIn
			AddGadgetItem(giZCTcCmbPreset, -1, gll_ZCTcPresets()\sName + "   (built-in)")
		Else
			AddGadgetItem(giZCTcCmbPreset, -1, gll_ZCTcPresets()\sName)
		EndIf

	Next

	SetGadgetState(giZCTcCmbPreset, iSelect)
	ZC_Tc_ShowPreset(iSelect)
EndProcedure

; keep the draft: in the preset itself, or - for a built-in - in a new preset. #False = cancelled.
Procedure.b bZC_Tc_Commit()
	Protected sName.s, sSteps.s = sZC_Tc_EditorSteps()

	If giZCTcCurPreset < 0 Or SelectElement(gll_ZCTcPresets(), giZCTcCurPreset) = 0
		ProcedureReturn #False
	EndIf

	If gll_ZCTcPresets()\bBuiltIn

		If sSteps = gll_ZCTcPresets()\sSteps
			ProcedureReturn #True
		EndIf

		sName = Trim(InputRequester("Advanced C Options", "Built-in presets stay as they are." + #LF$ + "Name for a new preset with these steps:", gll_ZCTcPresets()\sName + " (mine)"))

		If sName = ""
			ProcedureReturn #False
		EndIf

		If iZC_Tc_FindPreset(sName) >= 0
			MessageRequester("Advanced C Options", "There is already a preset called '" + sName + "'.", #PB_MessageRequester_Warning)
			ProcedureReturn #False
		EndIf

		ZC_Tc_AddPreset(sName, sSteps, #False, #False, sZC_Tc_InputsText())				; [ZC-TcInputs] + the files
		ZC_Tc_FillPresets(ListSize(gll_ZCTcPresets()) - 1)
	Else
		gll_ZCTcPresets()\sSteps	= sSteps
		gll_ZCTcPresets()\bUnsaved	= #False
		ZC_Tc_UpdateState()
	EndIf

	ZC_Tc_SavePrefs()
	ProcedureReturn #True
EndProcedure

; before leaving the preset showing (another preset, or closing): #False = stay
Procedure.b bZC_Tc_AskUnsaved()
	Protected sName.s

	If bZC_Tc_Modified() = #False
		ProcedureReturn #True
	EndIf

	If SelectElement(gll_ZCTcPresets(), giZCTcCurPreset)
		sName = gll_ZCTcPresets()\sName
	EndIf

	Select MessageRequester("Advanced C Options", "The steps of '" + sName + "' have changed." + #LF$ + "Save them?", #PB_MessageRequester_YesNoCancel | #PB_MessageRequester_Warning)

		Case #PB_MessageRequester_Yes
			ProcedureReturn bZC_Tc_Commit()

		Case #PB_MessageRequester_No
			ProcedureReturn #True

	EndSelect

	ProcedureReturn #False
EndProcedure

;- --- Preferences --------------------------------------------------------------

; the tool paths, the window, the user's own saved presets; returns gbZCTcWarnOff [ZC-TcWarnBox]
Procedure.b bZC_Tc_LoadPrefs()
	Protected iTool.i, iCount.i, iIndex.i, iSelect.i, iSplit.i, iW.i, iH.i, iBuilt.i
	Protected sFile.s = gsZCTcPrefs, sOld.s = GetUserDirectory(#PB_Directory_ProgramData) + "ZCStudio_Toolchain.prefs", sName.s, sSteps.s, sSelect.s, sInputs.s

	ClearList(gll_ZCTcPresets())
	ZC_Tc_DefaultPresets()

	If FileSize(sFile) < 0 And FileSize(sOld) > 0
		sFile = sOld															; first open: the standalone tool's presets and paths
	EndIf

	If OpenPreferences(sFile)
		PreferenceGroup("Tools")

		For iTool = 0 To #ZC_Tc_ToolCount - 1
			SetGadgetText(garr_ZCTcStr(iTool), ReadPreferenceString(garr_ZCTcKey(iTool), ""))
		Next

		PreferenceGroup("General")
		iCount	= ReadPreferenceInteger("Count",		0)
		sSelect	= ReadPreferenceString("PresetName",	"")
		iSplit	= ReadPreferenceInteger("Split",		0)
		iW		= ReadPreferenceInteger("Width",		0)
		iH		= ReadPreferenceInteger("Height",		0)
		gbZCTcWarnOff	= Bool(ReadPreferenceInteger("WarnOff", 0) >= #ZC_Tc_WarnVer And sFile = gsZCTcPrefs)	; [ZC-TcWarnBox] ticked for this warning text

		For iIndex = 0 To iCount - 1
			PreferenceGroup("Preset" + Str(iIndex))
			sName	= ReadPreferenceString("Name", "Preset")
			sSteps	= ReplaceString(ReadPreferenceString("Steps", ""), "|~|", #LF$)
			sInputs	= ReadPreferenceString("Inputs", "")									; [ZC-TcInputs]
			iBuilt	= iZC_Tc_FindPreset(sName)

			If iBuilt >= 0 And SelectElement(gll_ZCTcPresets(), iBuilt)

				If gll_ZCTcPresets()\bBuiltIn And sSteps <> gll_ZCTcPresets()\sSteps And iZC_Tc_FindPreset(sName + " (mine)") < 0
					ZC_Tc_AddPreset(sName + " (mine)", sSteps, #False, #False, sInputs)
				EndIf

			Else
				ZC_Tc_AddPreset(sName, sSteps, #False, #False, sInputs)
			EndIf

		Next

		; [ZC-TcInputs] the built-in presets' input files, by name
		PreferenceGroup("BuiltInInputs")

		ForEach gll_ZCTcPresets()

			If gll_ZCTcPresets()\bBuiltIn
				gll_ZCTcPresets()\sInputs = ReadPreferenceString(gll_ZCTcPresets()\sName, "")
			EndIf

		Next

		ClosePreferences()
	EndIf

	iSelect = iZC_Tc_FindPreset(sSelect)

	If iSelect < 0 : iSelect = 0 : EndIf

	ZC_Tc_FillPresets(iSelect)

	If iW > 0 And iH > 0
		ResizeWindow(giZCTcWin, #PB_Ignore, #PB_Ignore, iW, iH)
	EndIf

	If iSplit > 0
		SetGadgetState(giZCTcSplit, iSplit)
	EndIf

	ProcedureReturn gbZCTcWarnOff															; [ZC-TcWarnBox]
EndProcedure

Procedure ZC_Tc_SavePrefs()
	Protected iTool.i, iIndex.i, sSelect.s

	If IsWindow(giZCTcWin) = 0 : ProcedureReturn : EndIf

	If giZCTcCurPreset >= 0 And SelectElement(gll_ZCTcPresets(), giZCTcCurPreset)
		sSelect = gll_ZCTcPresets()\sName
	EndIf

	If CreatePreferences(gsZCTcPrefs)
		PreferenceGroup("Tools")

		For iTool = 0 To #ZC_Tc_ToolCount - 1
			WritePreferenceString(garr_ZCTcKey(iTool), GetGadgetText(garr_ZCTcStr(iTool)))
		Next

		PreferenceGroup("General")
		WritePreferenceInteger("Format",		2)
		WritePreferenceInteger("WarnOff",		#ZC_Tc_WarnVer * gbZCTcWarnOff)		; [ZC-TcWarnBox] was "Warned" = 1 (the first open only)
		WritePreferenceString("PresetName",		sSelect)
		WritePreferenceInteger("Split",			GetGadgetState(giZCTcSplit))
		WritePreferenceInteger("Width",			WindowWidth(giZCTcWin))
		WritePreferenceInteger("Height",		WindowHeight(giZCTcWin))

		ForEach gll_ZCTcPresets()

			If gll_ZCTcPresets()\bBuiltIn = #False And gll_ZCTcPresets()\bUnsaved = #False
				PreferenceGroup("Preset" + Str(iIndex))
				WritePreferenceString("Name",	gll_ZCTcPresets()\sName)
				WritePreferenceString("Steps",	ReplaceString(gll_ZCTcPresets()\sSteps, #LF$, "|~|"))
				WritePreferenceString("Inputs",	gll_ZCTcPresets()\sInputs)						; [ZC-TcInputs]
				iIndex + 1
			EndIf

		Next

		PreferenceGroup("General")
		WritePreferenceInteger("Count",			iIndex)

		PreferenceGroup("BuiltInInputs")												; [ZC-TcInputs] the built-ins' input files, by name

		ForEach gll_ZCTcPresets()

			If gll_ZCTcPresets()\bBuiltIn And gll_ZCTcPresets()\sInputs <> ""
				WritePreferenceString(gll_ZCTcPresets()\sName, gll_ZCTcPresets()\sInputs)
			EndIf

		Next

		ClosePreferences()
	EndIf

EndProcedure

;- --- Running (main thread) ----------------------------------------------------

Procedure.s sZC_Tc_WorkDir()
	ProcedureReturn RTrim(GetGadgetText(giZCTcStrWork), "\")
EndProcedure

Procedure ZC_Tc_SetBusy(bBusy.b)
	Protected iTool.i

	gbZCTcBusy = bBusy

	DisableGadget(giZCTcBtnRun,		bBusy)
	DisableGadget(giZCTcCmbPreset,	bBusy)
	DisableGadget(giZCTcBtnNew,		bBusy)
	DisableGadget(giZCTcBtnSave,	bBusy)
	DisableGadget(giZCTcBtnRevert,	bBusy)
	DisableGadget(giZCTcBtnDel,		bBusy)
	DisableGadget(giZCTcStrWork,	bBusy)
	DisableGadget(giZCTcBtnDetect,	bBusy)
	DisableGadget(giZCTcBtnStop,	Bool(Not bBusy))
	SendMessage_(GadgetID(giZCTcEdtSteps), #EM_SETREADONLY, bBusy, 0)			; read-only, not disabled: a disabled editor turns white

	For iTool = 0 To #ZC_Tc_ToolCount - 1
		DisableGadget(garr_ZCTcStr(iTool), bBusy)
		DisableGadget(garr_ZCTcBtn(iTool), bBusy)
	Next

	If bBusy
		SetGadgetText(giZCTcTxtStatus, "Running...  (Stop ends the step that is running)")
	Else
		ZC_Tc_UpdateState()
	EndIf

EndProcedure

Procedure ZC_Tc_Start()
	Protected iTool.i, iItem.i

	If IsThread(giZCTcThread) : ProcedureReturn : EndIf

	If sZC_Tc_WorkDir() = ""
		MessageRequester("Advanced C Options", "Choose a work folder first.", #PB_MessageRequester_Warning)
		ProcedureReturn
	EndIf

	gstZCTcJob\sPresetName = ""

	If giZCTcCurPreset >= 0 And SelectElement(gll_ZCTcPresets(), giZCTcCurPreset)
		gstZCTcJob\sPresetName = gll_ZCTcPresets()\sName
	EndIf

	gstZCTcJob\sSteps	= GetGadgetText(giZCTcEdtSteps)
	gstZCTcJob\sWorkDir	= sZC_Tc_WorkDir()
	gstZCTcJob\sCurFile	= gsZCTcCurFile
	gstZCTcJob\sPbHome	= sZC_Tc_PbHome()

	For iTool = 0 To #ZC_Tc_ToolCount - 1
		gstZCTcJob\arr_ToolPath[iTool] = GetGadgetText(garr_ZCTcStr(iTool))
	Next

	ClearList(gstZCTcJob\ll_Inputs())

	For iItem = 0 To CountGadgetItems(giZCTcLstInputs) - 1
		AddElement(gstZCTcJob\ll_Inputs())
		gstZCTcJob\ll_Inputs() = GetGadgetItemText(giZCTcLstInputs, iItem)
	Next

	gbZCTcStop		= #False
	giZCTcRunStart	= Date()
	ZC_Tc_SetBusy(#True)
	giZCTcThread	= CreateThread(@ZC_Tc_Thread(), 0)

	If giZCTcThread = 0
		ZC_Tc_Log("!! could not start the worker thread")
		ZC_Tc_SetBusy(#False)
	EndIf

EndProcedure

; the IDE's current source: the one the placeholders use (a saved file only), and the window title
Procedure ZC_Tc_TakeSource()
	Protected sFile.s

	If gbZCTcBusy : ProcedureReturn : EndIf

	If *ActiveSource And *ActiveSource <> *ProjectInfo
		sFile = *ActiveSource\FileName$
	EndIf

	If sFile <> gsZCTcCurFile Or GetGadgetText(giZCTcStrWork) = ""
		gsZCTcCurFile = sFile

		If gsZCTcCurFile
			SetGadgetText(giZCTcStrWork, GetPathPart(gsZCTcCurFile) + "build")
			SetWindowTitle(giZCTcWin, "Advanced C Options  v" + #ZC_Ver_Toolchain$ + #ZC_BuildKind$ + "  -  " + GetFilePart(gsZCTcCurFile))
		Else
			SetGadgetText(giZCTcStrWork, GetTemporaryDirectory() + "E-PBIde_Toolchain")
			SetWindowTitle(giZCTcWin, "Advanced C Options  v" + #ZC_Ver_Toolchain$ + #ZC_BuildKind$ + "  -  (no saved source)")
		EndIf

	EndIf

EndProcedure

;- --- Events (main thread) -----------------------------------------------------

Procedure ZC_Tc_OnToolBrowse()
	Protected iTool.i, sFile.s

	For iTool = 0 To #ZC_Tc_ToolCount - 1

		If EventGadget() = garr_ZCTcBtn(iTool)
			sFile = OpenFileRequester("Select " + garr_ZCTcExe(iTool), GetGadgetText(garr_ZCTcStr(iTool)), "Executable|*.exe|All files|*.*", 0)
			If sFile : SetGadgetText(garr_ZCTcStr(iTool), sFile) : EndIf
			Break
		EndIf

	Next

EndProcedure

Procedure ZC_Tc_OnDetect()
	ZC_Tc_AutoDetect(#True)
EndProcedure

Procedure ZC_Tc_OnWorkBrowse()
	Protected sDir.s = PathRequester("Work folder", GetGadgetText(giZCTcStrWork))

	If sDir : SetGadgetText(giZCTcStrWork, sDir) : EndIf

EndProcedure

Procedure ZC_Tc_OnWorkOpen()
	Protected sDir.s = sZC_Tc_WorkDir()

	If sDir = "" : ProcedureReturn : EndIf

	If FileSize(sDir) <> -2 : CreateDirectory(sDir) : EndIf

	RunProgram("explorer.exe", #DQUOTE$ + sDir + #DQUOTE$, "")
EndProcedure

; [ZC-TcInputs] the input list changed: it goes into the preset showing, and is saved at once
Procedure ZC_Tc_InputsChanged()

	If giZCTcCurPreset >= 0 And SelectElement(gll_ZCTcPresets(), giZCTcCurPreset)
		gll_ZCTcPresets()\sInputs = sZC_Tc_InputsText()

		If gll_ZCTcPresets()\bUnsaved = #False
			ZC_Tc_SavePrefs()
		EndIf

	EndIf

EndProcedure

Procedure ZC_Tc_OnInputAdd()
	Protected sFile.s = OpenFileRequester("Add input files", GetPathPart(gsZCTcCurFile), "C/C++ sources|*.c;*.cpp;*.cc|Objects|*.o;*.obj|All files|*.*", 0, #PB_Requester_MultiSelection)

	If sFile = "" : ProcedureReturn : EndIf

	While sFile
		AddGadgetItem(giZCTcLstInputs, -1, sFile)
		sFile = NextSelectedFilename()
	Wend

	ZC_Tc_InputsChanged()																; [ZC-TcInputs]
EndProcedure

Procedure ZC_Tc_OnInputDel()

	If GetGadgetState(giZCTcLstInputs) >= 0
		RemoveGadgetItem(giZCTcLstInputs, GetGadgetState(giZCTcLstInputs))
		ZC_Tc_InputsChanged()															; [ZC-TcInputs]
	EndIf

EndProcedure

Procedure ZC_Tc_OnInputClear()
	ClearGadgetItems(giZCTcLstInputs)
	ZC_Tc_InputsChanged()																; [ZC-TcInputs]
EndProcedure

Procedure ZC_Tc_OnPresetChange()
	Protected iNew.i

	If EventType() <> #PB_EventType_Change : ProcedureReturn : EndIf

	iNew = GetGadgetState(giZCTcCmbPreset)

	If iNew = giZCTcCurPreset : ProcedureReturn : EndIf

	If bZC_Tc_AskUnsaved()

		If iNew >= 0 And iNew < ListSize(gll_ZCTcPresets())
			SetGadgetState(giZCTcCmbPreset, iNew)
			ZC_Tc_ShowPreset(iNew)
		EndIf

	Else
		SetGadgetState(giZCTcCmbPreset, giZCTcCurPreset)							; Cancel: stay on the preset showing
	EndIf

EndProcedure

Procedure ZC_Tc_OnPresetNew()
	Protected sName.s

	If bZC_Tc_AskUnsaved() = #False : ProcedureReturn : EndIf

	sName = Trim(InputRequester("New preset", "Name for the new preset (it starts as a copy of the current steps;" + #LF$ + "it is saved once it has run OK, or with Save):", ""))

	If sName = "" : ProcedureReturn : EndIf

	If iZC_Tc_FindPreset(sName) >= 0
		MessageRequester("Advanced C Options", "There is already a preset called '" + sName + "'.", #PB_MessageRequester_Warning)
		ProcedureReturn
	EndIf

	ZC_Tc_AddPreset(sName, sZC_Tc_EditorSteps(), #False, #True, sZC_Tc_InputsText())	; [ZC-TcInputs] + the files
	ZC_Tc_FillPresets(ListSize(gll_ZCTcPresets()) - 1)
EndProcedure

Procedure ZC_Tc_OnPresetSave()
	bZC_Tc_Commit()
EndProcedure

Procedure ZC_Tc_OnPresetRevert()
	ZC_Tc_ShowPreset(giZCTcCurPreset)
EndProcedure

Procedure ZC_Tc_OnPresetDel()

	If giZCTcCurPreset >= 0 And SelectElement(gll_ZCTcPresets(), giZCTcCurPreset) And gll_ZCTcPresets()\bBuiltIn = #False

		If MessageRequester("Delete preset", "Delete '" + gll_ZCTcPresets()\sName + "'?", #PB_MessageRequester_YesNo) = #PB_MessageRequester_Yes
			DeleteElement(gll_ZCTcPresets())
			giZCTcCurPreset = -1
			ZC_Tc_FillPresets(0)
			ZC_Tc_SavePrefs()
		EndIf

	EndIf

EndProcedure

Procedure ZC_Tc_OnStepsChange()

	If EventType() = #PB_EventType_Change
		ZC_Tc_UpdateState()
	EndIf

EndProcedure

Procedure ZC_Tc_OnRun()
	ZC_Tc_Start()
EndProcedure

Procedure ZC_Tc_OnStop()
	gbZCTcStop = #True
	SetGadgetText(giZCTcTxtStatus, "Stopping...")
EndProcedure

Procedure ZC_Tc_OnOutputClear()
	ClearGadgetItems(giZCTcEdtOutput)
EndProcedure

Procedure ZC_Tc_OnMenu()

	If EventMenu() = #ZC_Tc_MenuRun
		ZC_Tc_Start()
	EndIf

EndProcedure

Procedure ZC_Tc_OnLog()
	ZC_Tc_FlushLog()
EndProcedure

Procedure ZC_Tc_OnDone()
	Protected iExit.i = EventData()

	ZC_Tc_FlushLog()

	If IsThread(giZCTcThread) : WaitThread(giZCTcThread) : EndIf

	giZCTcThread = 0
	ZC_Tc_SetBusy(#False)

	If iExit = 0

		If giZCTcCurPreset >= 0 And SelectElement(gll_ZCTcPresets(), giZCTcCurPreset)

			If bZC_Tc_Modified() Or gll_ZCTcPresets()\bUnsaved
				bZC_Tc_Commit()															; a run that ended OK keeps its steps
			EndIf

		EndIf

	ElseIf bZC_Tc_Modified()
		SetGadgetText(giZCTcTxtStatus, "Stopped (exit code " + Str(iExit) + ") - the changed steps are not saved")
	Else
		SetGadgetText(giZCTcTxtStatus, "Stopped (exit code " + Str(iExit) + ")")
	EndIf

EndProcedure

Procedure ZC_Tc_OnActivate()
	ZC_Tc_TakeSource()																	; the IDE's tab may have changed meanwhile
EndProcedure

Procedure ZC_Tc_OnClose()

	If giZCTcWarnDlg : ProcedureReturn : EndIf											; [ZC-TcWarnBox] the warning is open: OK it first

	If bZC_Tc_AskUnsaved() = #False : ProcedureReturn : EndIf

	If IsThread(giZCTcThread)															; a run still going: stop it, wait (up to 5 s)
		gbZCTcStop = #True

		If WaitThread(giZCTcThread, 5000) = 0
			KillThread(giZCTcThread)
		EndIf

		giZCTcThread	= 0
		gbZCTcBusy		= #False
	EndIf

	ZC_Tc_SavePrefs()

	UnbindEvent(#PB_Event_Menu,			@ZC_Tc_OnMenu(),		giZCTcWin)
	UnbindEvent(#ZC_Event_TcLog,		@ZC_Tc_OnLog(),			giZCTcWin)
	UnbindEvent(#ZC_Event_TcDone,		@ZC_Tc_OnDone(),		giZCTcWin)
	UnbindEvent(#PB_Event_ActivateWindow, @ZC_Tc_OnActivate(),	giZCTcWin)
	UnbindEvent(#PB_Event_CloseWindow,	@ZC_Tc_OnClose(),		giZCTcWin)

	FreeDialog(giZCTcDlg)
	FreeXML(giZCTcXml)
	giZCTcDlg	= 0
	giZCTcXml	= 0
	giZCTcWin	= 0

	If giZCTcFont : FreeFont(giZCTcFont) : giZCTcFont = 0 : EndIf

	ClearList(gll_ZCTcPresets())
	ClearList(gstZCTcJob\ll_Inputs())

	LockMutex(giZCTcLogMutex)
	ClearList(gll_ZCTcLogQueue())
	gbZCTcLogPosted = #False
	UnlockMutex(giZCTcLogMutex)
EndProcedure

; [ZC-TcWarnFit] the XML node whose name="..." is sName (searched from iNode down), 0 = none
Procedure.i iZC_Tc_XmlNodeByName(iNode.i, sName.s)
	Protected iChild.i, iFound.i

	If iNode = 0 : ProcedureReturn 0 : EndIf

	If XMLNodeType(iNode) = #PB_XML_Normal And GetXMLAttribute(iNode, "name") = sName
		ProcedureReturn iNode
	EndIf

	iChild = ChildXMLNode(iNode)

	While iChild
		iFound = iZC_Tc_XmlNodeByName(iChild, sName)

		If iFound : ProcedureReturn iFound : EndIf

		iChild = NextXMLNode(iChild)
	Wend

	ProcedureReturn 0
EndProcedure

; [ZC-TcWarnFit] how tall sText is when wrapped to iWidth, in the gadget font - both in dialog units (unscaled), 0 = could not measure
Procedure.i iZC_Tc_TextHeight(sText.s, iWidth.i)
	Protected iImg.i, iDC.i, iOldFont.i, iHeight.i, stRect.RECT

	iImg = CreateImage(#PB_Any, 8, 8)

	If iImg = 0 : ProcedureReturn 0 : EndIf

	iDC = StartDrawing(ImageOutput(iImg))

	If iDC
		iOldFont		= SelectObject_(iDC, GetGadgetFont(#PB_Default))				; the font a text gadget gets
		stRect\right		= DesktopScaledX(iWidth)
		DrawText_(iDC, sText, -1, @stRect, #DT_CALCRECT | #DT_WORDBREAK | #DT_NOPREFIX)
		iHeight			= DesktopUnscaledY(stRect\bottom)
		SelectObject_(iDC, iOldFont)
		StopDrawing()
	EndIf

	FreeImage(iImg)
	ProcedureReturn iHeight
EndProcedure

; [ZC-TcWarnBox] the warning window closes (OK, Enter, Esc or its close box): keep the tick, give the main window back
Procedure ZC_Tc_WarnClose()

	If giZCTcWarnDlg = 0 : ProcedureReturn : EndIf

	gbZCTcWarnOff = Bool(GetGadgetState(giZCTcWarnChk) = #PB_Checkbox_Checked)

	UnbindGadgetEvent(giZCTcWarnOk,		@ZC_Tc_WarnClose())
	UnbindEvent(#PB_Event_Menu,			@ZC_Tc_WarnClose(),	giZCTcWarnWin)
	UnbindEvent(#PB_Event_CloseWindow,	@ZC_Tc_WarnClose(),	giZCTcWarnWin)

	If IsWindow(giZCTcWin)
		DisableWindow(giZCTcWin, #False)
	EndIf

	FreeDialog(giZCTcWarnDlg)																; closes its window too
	giZCTcWarnDlg	= 0
	giZCTcWarnWin	= 0

	If IsWindow(giZCTcWin)
		SetActiveWindow(giZCTcWin)
		ZC_Tc_SavePrefs()																	; the tick is kept at once
	EndIf

EndProcedure

; [ZC-TcWarn] [ZC-TcWarnBox] the warnings: the first open after each IDE start, until "don't show this again" is ticked
Procedure ZC_Tc_Warn()
	Protected sText.s, iNode.i, iHeight.i

	If giZCTcWarnDlg Or gbZCTcWarnOff Or gbZCTcWarnShown : ProcedureReturn : EndIf

	sText = "This runs PureBasic's C tools (gcc, lld-link, polink, pbcompilerc) with your own steps and flags."	+ #LF$ + #LF$ +
	        "- It is not supported by Fantaisie Software, and PureBasic's generated C can change between versions."	+ #LF$ +
	        "- PureBasic's gcc only compiles: it has no linker, no C headers and no C library (lld-link / polink link)."	+ #LF$ +
	        "- -march=native builds may not run on older CPUs."														+ #LF$ +
	        "- A DLL may need gcc's runtime DLLs alongside it."														+ #LF$ +
	        "- Files in the work folder get overwritten, and a step can run any program."								+ #LF$ + #LF$ +
	        "For advanced users: we fix bugs in the tool, but can't help with your own C code or flags."				+ #LF$ +
	        "What you build with it, and what it does, is your responsibility."										+ #LF$ + #LF$ +
	        "The guide: Help > Help Files > E-PBIde_Advanced_C_Options_Guide."

	gbZCTcWarnShown	= #True																	; once per IDE start

	; [ZC-TcWarnFit] the text box as tall as its text needs (fonts and screen scaling differ): 640 wide, as in the XML
	iNode = iZC_Tc_XmlNodeByName(MainXMLNode(giZCTcXml), "warntext")

	If iNode
		iHeight = iZC_Tc_TextHeight(sText, 640)

		If iHeight < 100 : iHeight = 300 : EndIf											; could not measure: a safe size

		SetXMLAttribute(iNode, "height", Str(iHeight + 8))
	EndIf
	giZCTcWarnDlg	= CreateDialog(#PB_Any)

	If giZCTcWarnDlg = 0 Or OpenXMLDialog(giZCTcWarnDlg, giZCTcXml, "zctcwarn", #PB_Ignore, #PB_Ignore, #PB_Ignore, #PB_Ignore, WindowID(giZCTcWin)) = 0

		If giZCTcWarnDlg
			FreeDialog(giZCTcWarnDlg)
			giZCTcWarnDlg = 0
		EndIf

		MessageRequester("Advanced C Options - please read", sText, #PB_MessageRequester_Info)		; the XML failed: the plain box
		ProcedureReturn
	EndIf

	giZCTcWarnWin	= DialogWindow(giZCTcWarnDlg)
	giZCTcWarnChk	= DialogGadget(giZCTcWarnDlg, "warnoff")
	giZCTcWarnOk	= DialogGadget(giZCTcWarnDlg, "warnok")

	SetGadgetText(DialogGadget(giZCTcWarnDlg, "warntext"), sText)

	AddKeyboardShortcut(giZCTcWarnWin, #PB_Shortcut_Return,	1)
	AddKeyboardShortcut(giZCTcWarnWin, #PB_Shortcut_Escape,	2)

	BindGadgetEvent(giZCTcWarnOk,		@ZC_Tc_WarnClose())
	BindEvent(#PB_Event_Menu,			@ZC_Tc_WarnClose(),	giZCTcWarnWin)
	BindEvent(#PB_Event_CloseWindow,	@ZC_Tc_WarnClose(),	giZCTcWarnWin)

	DisableWindow(giZCTcWin, #True)															; read it first (the IDE itself stays free)
	SetActiveGadget(giZCTcWarnOk)
EndProcedure

;- --- Open ---------------------------------------------------------------------

; Compiler > Advanced C Options
Procedure ZC_ToolchainOpen()
	Protected iTool.i

	If giZCTcDlg And IsWindow(giZCTcWin)
		SetActiveWindow(giZCTcWin)															; already open
		ProcedureReturn
	EndIf

	If giZCTcLogMutex = 0
		giZCTcLogMutex = CreateMutex()														; kept for the IDE's life (the thread may still post)
	EndIf

	gsZCTcPrefs	= GetPathPart(PreferencesFile$) + "ZC_Toolchain.prefs"
	giZCTcXml	= iZC_DlgLang_CatchXML(#PB_Any, ?ZCTcXmlStart, ?ZCTcXmlEnd - ?ZCTcXmlStart)

	If giZCTcXml = 0 Or XMLStatus(giZCTcXml) <> #PB_XML_Success

		If giZCTcXml
			MessageRequester("Advanced C Options", "ZC_Toolchain.xml error: " + XMLError(giZCTcXml), #PB_MessageRequester_Error)
			FreeXML(giZCTcXml)
			giZCTcXml = 0
		EndIf

		ProcedureReturn
	EndIf

	giZCTcDlg = CreateDialog(#PB_Any)

	If giZCTcDlg = 0 Or OpenXMLDialog(giZCTcDlg, giZCTcXml, "zctoolchain", #PB_Ignore, #PB_Ignore, #PB_Ignore, #PB_Ignore, WindowID(#WINDOW_Main)) = 0

		If giZCTcDlg
			MessageRequester("Advanced C Options", "Dialog error: " + DialogError(giZCTcDlg), #PB_MessageRequester_Error)
			FreeDialog(giZCTcDlg)
			giZCTcDlg = 0
		EndIf

		FreeXML(giZCTcXml)
		giZCTcXml = 0
		ProcedureReturn
	EndIf

	giZCTcWin = DialogWindow(giZCTcDlg)

	For iTool = 0 To #ZC_Tc_ToolCount - 1
		garr_ZCTcStr(iTool) = DialogGadget(giZCTcDlg, "toolstr" + Str(iTool))
		garr_ZCTcBtn(iTool) = DialogGadget(giZCTcDlg, "toolbtn" + Str(iTool))
		BindGadgetEvent(garr_ZCTcBtn(iTool), @ZC_Tc_OnToolBrowse())
	Next

	giZCTcBtnDetect		= DialogGadget(giZCTcDlg, "detect")
	giZCTcStrWork		= DialogGadget(giZCTcDlg, "work")
	giZCTcBtnWork		= DialogGadget(giZCTcDlg, "workbtn")
	giZCTcBtnOpenWork	= DialogGadget(giZCTcDlg, "workopen")
	giZCTcLstInputs		= DialogGadget(giZCTcDlg, "inputs")
	giZCTcBtnAddIn		= DialogGadget(giZCTcDlg, "inadd")
	giZCTcBtnDelIn		= DialogGadget(giZCTcDlg, "indel")
	giZCTcBtnClrIn		= DialogGadget(giZCTcDlg, "inclr")
	giZCTcCmbPreset		= DialogGadget(giZCTcDlg, "preset")
	giZCTcBtnNew		= DialogGadget(giZCTcDlg, "presetnew")
	giZCTcBtnSave		= DialogGadget(giZCTcDlg, "presetsave")
	giZCTcBtnRevert		= DialogGadget(giZCTcDlg, "presetrevert")
	giZCTcBtnDel		= DialogGadget(giZCTcDlg, "presetdel")
	giZCTcBtnRun		= DialogGadget(giZCTcDlg, "run")
	giZCTcBtnStop		= DialogGadget(giZCTcDlg, "stop")
	giZCTcBtnClrOut		= DialogGadget(giZCTcDlg, "outclr")
	giZCTcSplit			= DialogGadget(giZCTcDlg, "split")
	giZCTcEdtSteps		= DialogGadget(giZCTcDlg, "steps")
	giZCTcEdtOutput		= DialogGadget(giZCTcDlg, "output")
	giZCTcTxtStatus		= DialogGadget(giZCTcDlg, "status")

	BindGadgetEvent(giZCTcBtnDetect,	@ZC_Tc_OnDetect())
	BindGadgetEvent(giZCTcBtnWork,		@ZC_Tc_OnWorkBrowse())
	BindGadgetEvent(giZCTcBtnOpenWork,	@ZC_Tc_OnWorkOpen())
	BindGadgetEvent(giZCTcBtnAddIn,		@ZC_Tc_OnInputAdd())
	BindGadgetEvent(giZCTcBtnDelIn,		@ZC_Tc_OnInputDel())
	BindGadgetEvent(giZCTcBtnClrIn,		@ZC_Tc_OnInputClear())
	BindGadgetEvent(giZCTcCmbPreset,	@ZC_Tc_OnPresetChange())
	BindGadgetEvent(giZCTcBtnNew,		@ZC_Tc_OnPresetNew())
	BindGadgetEvent(giZCTcBtnSave,		@ZC_Tc_OnPresetSave())
	BindGadgetEvent(giZCTcBtnRevert,	@ZC_Tc_OnPresetRevert())
	BindGadgetEvent(giZCTcBtnDel,		@ZC_Tc_OnPresetDel())
	BindGadgetEvent(giZCTcEdtSteps,		@ZC_Tc_OnStepsChange())
	BindGadgetEvent(giZCTcBtnRun,		@ZC_Tc_OnRun())
	BindGadgetEvent(giZCTcBtnStop,		@ZC_Tc_OnStop())
	BindGadgetEvent(giZCTcBtnClrOut,	@ZC_Tc_OnOutputClear())

	BindEvent(#PB_Event_Menu,			@ZC_Tc_OnMenu(),		giZCTcWin)
	BindEvent(#ZC_Event_TcLog,			@ZC_Tc_OnLog(),			giZCTcWin)
	BindEvent(#ZC_Event_TcDone,			@ZC_Tc_OnDone(),		giZCTcWin)
	BindEvent(#PB_Event_ActivateWindow,	@ZC_Tc_OnActivate(),	giZCTcWin)
	BindEvent(#PB_Event_CloseWindow,	@ZC_Tc_OnClose(),		giZCTcWin)

	AddKeyboardShortcut(giZCTcWin, #PB_Shortcut_F5, #ZC_Tc_MenuRun)

	giZCTcFont = LoadFont(#PB_Any, "Consolas", 9)

	If giZCTcFont
		SetGadgetFont(giZCTcEdtSteps,	FontID(giZCTcFont))
		SetGadgetFont(giZCTcEdtOutput,	FontID(giZCTcFont))
	EndIf

	; the splitter and both editors drawn off-screen and shown in one go: a drag never flashes white (Toolchain 2.8's cure)
	SetWindowLongPtr_(GadgetID(giZCTcSplit), #GWL_EXSTYLE, GetWindowLongPtr_(GadgetID(giZCTcSplit), #GWL_EXSTYLE) | #WS_EX_COMPOSITED)

	DisableGadget(giZCTcBtnStop, #True)
	SetGadgetState(giZCTcSplit, 170)

	gsZCTcCurFile = "-"																	; forces ZC_Tc_TakeSource() to fill in
	ZC_Tc_TakeSource()

	bZC_Tc_LoadPrefs()

	ZC_Tc_AutoDetect()

	If gsZCTcCurFile

		Select LCase(GetExtensionPart(gsZCTcCurFile))

			Case "c", "cpp", "cc", "o", "obj"

				If CountGadgetItems(giZCTcLstInputs) = 0											; [ZC-TcInputs] only when the preset has none
					AddGadgetItem(giZCTcLstInputs, -1, gsZCTcCurFile)							; a C file open in the IDE: it's the input
				EndIf

		EndSelect

	EndIf

	ZC_Tc_SavePrefs()

	ZC_Tc_Warn()																		; [ZC-TcWarnBox] last: the window is filled in behind it
EndProcedure

DataSection
	ZCTcXmlStart:
	IncludeBinary #PB_Compiler_FilePath + "ZC_Toolchain.xml"	; [ZC-Toolchain]
	ZCTcXmlEnd:
EndDataSection
