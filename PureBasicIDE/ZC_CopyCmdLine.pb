; --------------------------------------------------------------------------------------------
;  [ZC-Licence] Copyright (c) 2026 Zeb (github.com/sZebuddi). Written by Zeb & Claude.
;  Part of an unofficial modified PureBasic IDE. Licensed under the GNU GPL v3 -
;  see LICENSE in the project root. Not made or supported by Fantaisie Software.
;  [ZC-Credit] Extra term (GPL v3 s.7b): keep the Zeb & Claude credit - see ZC-NOTICE.txt.
; --------------------------------------------------------------------------------------------
;  [ZC-CopyCmdLine] New file - added by Zeb & Claude, 2026-12-10
;  Last updated : 10/12/2026 UK   (version 1)
;
;  Compiler > Compiler Options > "Copy command line": the pbcompiler command line that makes the same
;  exe as the IDE, from the settings as they are in the window (saved or not), on the clipboard.
;    - The flags come from Compiler_BuildCommandFlags() and the constants from Compiler_SetConstants()
;      (CompilerInterface.pb), so they are the ones a real "Create Executable" uses.
;    - "Relative to source folder": %~dp0 paths, for a .cmd file kept in the source's folder.
;    - What pbcompiler has no switch for gets a REM line under the command.
;  Windows only for now. Included by PureBasic.pb after CompilerOptions.pb.
; --------------------------------------------------------------------------------------------

CompilerIf #CompileWindows And Not #SpiderBasic

	; one argument in quotes, safe for the compiler (and, in a .cmd file, for its %)
	Procedure.s sZC_CmdLine_Quote(sText.s, bBatch.i)
		Protected sResult.s

		sResult = ReplaceString(sText, Chr(34), "\" + Chr(34))

		If bBatch
			sResult = ReplaceString(sResult, "%", "%%")
		EndIf

		If Right(sResult, 1) = "\"		; a \ before the closing quote would take the quote with it
			sResult + "\"
		EndIf

		ProcedureReturn Chr(34) + sResult + Chr(34)
	EndProcedure

	; a file in quotes: its full path, or %~dp0 + the path from the source's folder
	Procedure.s sZC_CmdLine_File(sFile.s, sFolder.s, bRelative.i)
		Protected sShort.s

		If bRelative
			sShort = CreateRelativePath(sFolder, sFile)

			If Mid(sShort, 2, 1) <> ":" And Left(sShort, 2) <> "\\"		; else another drive / too far away: the full path
				ProcedureReturn Chr(34) + "%~dp0" + ReplaceString(sShort, "%", "%%") + Chr(34)
			EndIf

		EndIf

		ProcedureReturn sZC_CmdLine_Quote(sFile, bRelative)
	EndProcedure

	; the flags the IDE sends its compiler -> pbcompiler's switches (a few have another name there)
	Procedure.s sZC_CmdLine_Flags(*Target.CompileTarget)
		Protected sFlags.s, sFlag.s, sResult.s, iFlag.i, iFlagCount.i

		sFlags		= Compiler_BuildCommandFlags(*Target, #False, #True)
		iFlagCount	= CountString(sFlags, Chr(9)) + 1

		For iFlag = 1 To iFlagCount
			sFlag = StringField(sFlags, iFlag, Chr(9))

			Select sFlag

				Case "", "COMPILE", "PROGRESS", "WARNINGS", "DEBUGGER"		; the IDE's own talk with the compiler; an exe never has the debugger

				Case "XPSKIN"
					sResult + " /XP"

				Case "SHAREDUCRT"
					sResult + " /UCRT"

				Case "ONERROR"
					sResult + " /LINENUMBERING"

				Default
					sResult + " /" + sFlag

			EndSelect

		Next iFlag

		If *Target\ExecutableFormat = 2
			sResult + " /DLL"
		EndIf

		ProcedureReturn sResult
	EndProcedure

	; the whole text for one target. *Target\FileName$ is the source
	Procedure.s sZC_CmdLine_Build(*Target.CompileTarget, *Compiler.Compiler, bRelative.i)
		Protected sCmd.s, sRem.s, sFolder.s, sBase.s, sExe.s, sSub.s, iItem.i

		sFolder = GetPathPart(*Target\FileName$)

		If *Target\IsProject	; as in Compiler_BuildTarget()
			sBase	= GetPathPart(ProjectFile$)
			sExe	= *Target\OutputFile$
		Else
			sBase	= sFolder
			sExe	= *Target\ExecutableName$
		EndIf

		If sExe = ""
			sExe = sFolder + GetFilePart(*Target\FileName$, #PB_FileSystem_NoExtension)

			If *Target\ExecutableFormat = 2
				sExe + ".dll"
			Else
				sExe + ".exe"
			EndIf

		EndIf

		sCmd = sZC_CmdLine_File(*Compiler\Executable$, sFolder, bRelative) + " " + sZC_CmdLine_File(*Target\FileName$, sFolder, bRelative)
		sCmd + sZC_CmdLine_Flags(*Target)

		sSub	= RemoveString(*Target\SubSystem$, " ")		; several with commas between, as in StartCompiler()
		iItem	= 1

		While StringField(sSub, iItem, ",") <> ""
			sCmd + " /SUBSYSTEM " + sZC_CmdLine_Quote(StringField(sSub, iItem, ","), bRelative)
			iItem + 1
		Wend

		If *Target\UseIcon And *Target\IconName$ <> ""
			sCmd + " /ICON " + sZC_CmdLine_File(ResolveRelativePath(sBase, *Target\IconName$), sFolder, bRelative)
		EndIf

		For iItem = 0 To *Target\NbResourceFiles - 1
			sCmd + " /RESOURCE " + sZC_CmdLine_File(ResolveRelativePath(sBase, *Target\ResourceFiles$[iItem]), sFolder, bRelative)
		Next iItem

		If *Target\LinkerOptions$ <> ""
			sCmd + " /LINKER " + sZC_CmdLine_File(ResolveRelativePath(sBase, *Target\LinkerOptions$), sFolder, bRelative)
		EndIf

		; the constants, from the IDE's own code (it hands them to the list instead of the compiler)
		ClearList(gll_ZCCmdConst())
		giZCCmdLineTake = #True
		Compiler_SetConstants(*Target, #True)
		giZCCmdLineTake = #False

		ForEach gll_ZCCmdConst()
			sCmd + " /CONSTANT " + sZC_CmdLine_Quote(gll_ZCCmdConst(), bRelative)
		Next

		ClearList(gll_ZCCmdConst())

		sCmd + " /EXE " + sZC_CmdLine_File(ResolveRelativePath(sBase, sExe), sFolder, bRelative)

		; what can't be in the command line, and why
		If *Target\VersionInfo
			sRem + #CRLF$ + "REM " + Language("Compiler", "CmdLineRemVersion")
		EndIf

		If *Target\NbResourceFiles > 1
			sRem + #CRLF$ + "REM " + Language("Compiler", "CmdLineRemResource")
		EndIf

		If *Target\DarkModeApp
			sRem + #CRLF$ + "REM " + Language("Compiler", "CmdLineRemDark")
		EndIf

		If *Target\UseCompileCount Or *Target\UseBuildCount
			sRem + #CRLF$ + "REM " + Language("Compiler", "CmdLineRemCount")
		EndIf

		If *Target\EnabledTools$ <> ""
			sRem + #CRLF$ + "REM " + Language("Compiler", "CmdLineRemTools")
		EndIf

		ProcedureReturn sCmd + sRem
	EndProcedure

	; the "Copy command line" button
	Procedure ZC_CmdLine_Copy()
		Protected *Target.CompileTarget, *Compiler.Compiler, *Main.SourceFile
		Protected sStatus.s, sMainFile.s

		*Target = AllocateStructure(CompileTarget)		; a copy: the window's settings are not applied to the source

		If *Target = 0
			ProcedureReturn
		EndIf

		If Options_IsProjectMode

			If *Options_CurrentTarget
				CopyStructure(*Options_CurrentTarget, *Target, CompileTarget)
				GetTargetOptions(*Target)
				*Target\IsProject = #True

				If *Target\MainFile$ = ""
					*Target\FileName$ = ""
				EndIf

			EndIf

			If *Target\FileName$ = ""
				sStatus = Language("Compiler", "CmdLineNoTarget")
			EndIf

		Else
			CopyStructure(*ActiveSource, *Target, CompileTarget)
			GetTargetOptions(*Target)

			If *Target\FileName$ = ""
				sStatus = Language("Compiler", "CmdLineNoFile")

			ElseIf *Target\UseMainFile		; the main file is compiled, with its own settings (as in CreateExecutable())
				sMainFile	= ResolveRelativePath(GetPathPart(*Target\FileName$), *Target\MainFile$)
				PushListPosition(FileList())		; FindSourceFile() moves the list's current element
				*Main		= FindSourceFile(sMainFile)
				PopListPosition(FileList())

				If *Main
					CopyStructure(*Main, *Target, CompileTarget)
				Else
					sStatus = Language("Compiler", "CmdLineNoMain")
				EndIf

			EndIf

		EndIf

		If sStatus = ""

			If *Target\CustomCompiler		; as in Compiler_SetCompiler()
				*Compiler = FindCompiler(*Target\CompilerVersion$)
			Else
				*Compiler = @DefaultCompiler
			EndIf

			If *Compiler
				SetClipboardText(sZC_CmdLine_Build(*Target, *Compiler, giZCCmdLineRel))
				sStatus = Language("Compiler", "CmdLineCopied")

				If Options_IsProjectMode = 0

					If GetSourceModified(*ActiveSource)		; pbcompiler reads the file on the disk
						sStatus + "  -  " + Language("Compiler", "CmdLineUnsaved")
					EndIf

				EndIf

			Else
				sStatus = Language("Compiler", "CompilerNotFound") + ": " + *Target\CompilerVersion$
			EndIf

		EndIf

		SetGadgetText(#GADGET_Option_CmdLineStatus, sStatus)
		GadgetToolTip(#GADGET_Option_CmdLineStatus, sStatus)
		FreeStructure(*Target)
	EndProcedure

	; the window has just been made
	Procedure ZC_CmdLine_Init()
		SetGadgetState(#GADGET_Option_CmdLineRel, giZCCmdLineRel)
		GadgetToolTip(#GADGET_Option_CmdLineCopy, Language("Compiler", "CmdLineTip") + "  (v" + #ZC_Ver_CopyCmdLine$ + ")")
		GadgetToolTip(#GADGET_Option_CmdLineRel, Language("Compiler", "CmdLineRelTip"))
		ZC_FlatCtl_Add(#GADGET_Option_CmdLineCopy, #ZC_FlatCtl_Button)
		ZC_FlatCtl_Add(#GADGET_Option_CmdLineRel, #ZC_FlatCtl_Check)
	EndProcedure

CompilerEndIf
