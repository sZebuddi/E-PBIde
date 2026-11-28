;\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\
;\
;\	Module_ZCModuleTemplates.pbi									[ZC] new file
;\
;\	Engine that turns your module files into PureBasic IDE Templates entries:
;\	one folder per module holding XIncludeFile, UseModule and every public
;\	procedure, all a double-click away in the Templates panel.
;\
;\	Rewrite of "Pure Modules To Templates" (Zebuddi 9/2/2017).
;\	No GUI and no OS API calls, so the same code serves the standalone tool
;\	and E-PBIde (Windows and Linux).
;\
;\	Copyright (c) 2026 Zebuddi - GPL v3 - Written by Zeb & Claude
;\	[ZC-Credit] Extra term (GPL v3 s.7b): keep the Zeb & Claude credit - see ZC-NOTICE.txt.
;\	Last updated: 2026-11-14 09:55 UK ([ZC-ZCFree2] FreeAll(): the log mutex at the end; v7: lines split in one pass - reading was 100 s for 14536 files; version + slow files in the log; v6: one pass per folder, skip list, cancel, progress, timing log; v5: newest copy of each module only, as an option; v4: each entry knows its kind, module and file; v2: faster scan, identical copies once, thread-safe)
;\
;\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\

DeclareModule ZCModTpl

	; [ZC] One entry of the template tree - same fields as the IDE's own Template structure
	Structure TEMPLATEITEM
		sName.s
		bIsDirectory.b
		bIsExpanded.b
		iSublevel.i
		sComment.s
		sCode.s
		iKind.i												; [ZC] v4 - #Kind_... (what the entry is)
		sModule.s											; [ZC] v4 - its module's name
		sFile.s												; [ZC] v4 - and the file that module is in
	EndStructure

	Enumeration DetectMode
		#Detect_DeclareModule									; any .pb / .pbi file that contains a DeclareModule
		#Detect_FilePattern										; only files matching the pattern(s), e.g. Module_*.pbi
	EndEnumeration

	Enumeration Kind											; [ZC] v4 - TEMPLATEITEM\iKind
		#Kind_Root
		#Kind_Module										; a module's folder
		#Kind_Include										; its XIncludeFile entry
		#Kind_UseModule										; its UseModule entry
		#Kind_Procedure										; one of its procedures
	EndEnumeration

	Structure SETTINGS
		sFolders.s												; one or more folders, separated by ;
		sPattern.s												; one or more file patterns, separated by ;
		iDetect.i												; #Detect_DeclareModule or #Detect_FilePattern
		bRecursive.b											; also scan subfolders
		bParamNamesOnly.b										; #True: Mod::Foo(a, b)	#False: Mod::Foo(a.i, b.s = "x")
		sRootName.s												; top folder name in the Templates panel
		bNewestOnly.b											; [ZC] v5 - only the newest copy of each module (by file date), whatever the differences
		sSkipFolders.s											; [ZC] v6 - folder names never looked in, separated by ; (e.g. target; node_modules)
		sLogFile.s												; [ZC] v6 - timing log ("" = none)
		sLogTag.s												; [ZC] v6 - put on each log line, e.g. "start-up" or "preview"
		bCancel.b												; [ZC] v6 - set from another thread to stop the scan
		iFolders.i												; [ZC] v6 - progress: folders looked in so far
		iFiles.i												; [ZC] v6 - progress: matching files found so far
		iParsed.i												; [ZC] v6 - progress: files read so far
	EndStructure

	#Version$			= "7  (2026-11-11)"						; [ZC] v7 - the engine's version, shown in the timing log
	#DefaultRootName	= "Modules [ZC]"
	#LegacyRootName		= "Modules ---"							; root folder written by the 2017 tool
	#DefaultSkipFolders	= "target; node_modules; obj"			; [ZC] v6 - Rust / JS / C# build folders: huge, never PB modules

	Declare.i	iBuildTemplates(*stSettings.SETTINGS, List llItems.TEMPLATEITEM())
	Declare.i	iWriteTemplatesFile(sPrefsFile.s, sRootName.s, List llItems.TEMPLATEITEM(), bBackup.b = #True)
	Declare.i	iModuleCount()
	Declare.i	iProcedureCount()
	Declare.i	iDuplicateCount()									; [ZC] v2 - identical copies left out by the last build
	Declare.s	sLastError()
	Declare		FreeAll()											; [ZC-ZCFree2] at the end of the program: the log mutex

EndDeclareModule

Module ZCModTpl

	; [ZC] no EnableExplicit here: it would stay switched on for everything compiled after this file (the IDE isn't explicit)

	Structure MODINFO
		sFile.s
		sName.s
		sLabel.s
		sKey.s												; [ZC] v2 - name + all signatures: the same key = an identical copy
		qDate.q												; [ZC] v2 - file date, the newest copy is kept
		List llDeclares.s()										; signature, e.g. Foo(a.i, b.s = "x")
	EndStructure

	; [ZC] v2 - Threaded, not Global: each thread gets its own copy, so the IDE can scan in a thread
	;           while the options window previews in another
	Threaded gsError.s, giModuleCount.i, giProcCount.i, giDupCount.i
	Threaded giRegexModule.i, giRegexEndModule.i, giRegexDeclare.i

	#MaxFileSize = 8 * 1024 * 1024								; [ZC] v2 - bigger files are skipped (no module file is that size)
	#MaxLogSize  = 512 * 1024									; [ZC] v6 - the log starts again when it gets bigger

	Global giLogMutex.i = CreateMutex()							; [ZC] v6 - two scans (start-up + preview) may log at once

	;-- Text helpers

	Procedure.s sStripComment(sLine.s)
		; [ZC] cut a ; comment, ignoring ; inside "strings", ~"escaped strings" and 'c' characters
		Protected iPos.i, iLen.i = Len(sLine), sChar.s, sQuote.s

		For iPos = 1 To iLen
			sChar = Mid(sLine, iPos, 1)

			Select sQuote
				Case ""

					Select sChar
						Case ";"
							ProcedureReturn Left(sLine, iPos - 1)
						Case #DQUOTE$

							If iPos > 1 And Mid(sLine, iPos - 1, 1) = "~"
								sQuote = "~"
							Else
								sQuote = #DQUOTE$
							EndIf

						Case "'"
							sQuote = "'"
					EndSelect

				Case "~"

					If sChar = "\"
						iPos + 1										; skip the escaped character
					ElseIf sChar = #DQUOTE$
						sQuote = ""
					EndIf

				Default

					If sChar = sQuote
						sQuote = ""
					EndIf

			EndSelect

		Next

		ProcedureReturn sLine
	EndProcedure

	Procedure.i iSplitStatements(sLine.s, List llStatements.s())
		; [ZC] split "a : b" into statements, leaving Module::Name and strings alone
		Protected iPos.i, iStart.i = 1, iLen.i = Len(sLine), sChar.s, sQuote.s

		ClearList(llStatements())
		For iPos = 1 To iLen
			sChar = Mid(sLine, iPos, 1)

			If sQuote = ""

				Select sChar
					Case ":"

						If Mid(sLine, iPos + 1, 1) = ":"
							iPos + 1										; Module::Name - not a separator
						Else
							AddElement(llStatements())
							llStatements()	= Trim(Mid(sLine, iStart, iPos - iStart))
							iStart			= iPos + 1
						EndIf

					Case #DQUOTE$, "'"
						sQuote = sChar
				EndSelect

			ElseIf sChar = sQuote
				sQuote = ""
			EndIf

		Next
		AddElement(llStatements())
		llStatements() = Trim(Mid(sLine, iStart))

		ProcedureReturn ListSize(llStatements())
	EndProcedure

	Procedure.s sOneParamName(sParam.s)
		; [ZC] "List l.s()" -> "l()"   "*p.POINT" -> "*p"   "b.s = "x"" -> "b"
		Protected iPos.i, sChar.s, sName.s, sSuffix.s

		sParam = Trim(sParam)
		Select LCase(StringField(sParam, 1, " "))
			Case "list", "array", "map"
				sSuffix	= "()"
				sParam	= Trim(Mid(sParam, FindString(sParam, " ") + 1))
		EndSelect

		For iPos = 1 To Len(sParam)
			sChar = Mid(sParam, iPos, 1)

			If FindString("abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789_*$", sChar)
				sName + sChar
			Else
				Break
			EndIf

		Next

		If sName = ""
			ProcedureReturn ""
		EndIf
		ProcedureReturn sName + sSuffix
	EndProcedure

	Procedure.s sParamNames(sParams.s)
		; [ZC] whole parameter list -> names only, e.g. "a.i, *p.POINT, List l.s()" -> "a, *p, l()"
		Protected iPos.i, iStart.i = 1, iLen.i = Len(sParams), iDepth.i, sChar.s, sQuote.s, sName.s, sResult.s
		NewList llParams.s()

		For iPos = 1 To iLen
			sChar = Mid(sParams, iPos, 1)

			If sQuote = ""

				Select sChar
					Case #DQUOTE$, "'"
						sQuote = sChar
					Case "("
						iDepth + 1
					Case ")"
						iDepth - 1
					Case ","

						If iDepth = 0
							AddElement(llParams())
							llParams()	= Mid(sParams, iStart, iPos - iStart)
							iStart		= iPos + 1
						EndIf

				EndSelect

			ElseIf sChar = sQuote
				sQuote = ""
			EndIf

		Next
		AddElement(llParams())
		llParams() = Mid(sParams, iStart)

		ForEach llParams()
			sName = sOneParamName(llParams())

			If sName <> ""

				If sResult <> ""
					sResult + ", "
				EndIf
				sResult + sName

			EndIf

		Next

		FreeList(llParams())
		ProcedureReturn sResult
	EndProcedure

	Procedure.s sClean(sText.s)
		; [ZC] names and comments must stay on one line in Templates.prefs
		ProcedureReturn Trim(ReplaceString(ReplaceString(ReplaceString(sText, #CR$, ""), #LF$, " "), #TAB$, " "))
	EndProcedure

	Procedure.s sEscapeCode(sText.s)
		; [ZC] same escaping as the IDE's Template_Escape(): \ -> \\ and newline -> \n
		ProcedureReturn ReplaceString(ReplaceString(ReplaceString(sText, #CR$, ""), "\", "\\"), #LF$, "\n")
	EndProcedure

	Procedure.s sLineCommand(sLine.s)
		; [ZC] parse a Templates.prefs line exactly like the IDE does (text before the first :)
		Protected iSeparator.i = FindString(sLine, ":")

		If iSeparator = 0
			ProcedureReturn UCase(Trim(sLine))
		EndIf
		ProcedureReturn UCase(Trim(Left(sLine, iSeparator - 1)))
	EndProcedure

	Procedure.s sLineValue(sLine.s)
		Protected iSeparator.i = FindString(sLine, ":")

		If iSeparator = 0
			ProcedureReturn ""
		EndIf
		ProcedureReturn Trim(Mid(sLine, iSeparator + 1))
	EndProcedure

	;-- File helpers

	Procedure.i iReadLines(sFile.s, List llLines.s())
		; [ZC] returns the number of lines, or -1 if the file can't be opened
		Protected iFile.i, iFormat.i

		ClearList(llLines())
		iFile = ReadFile(#PB_Any, sFile, #PB_File_SharedRead)
		If iFile = 0
			gsError = "Cannot read file: " + sFile
			ProcedureReturn -1
		EndIf

		iFormat = ReadStringFormat(iFile)						; reads past a BOM if there is one
		If iFormat = #PB_Ascii
			iFormat = #PB_UTF8									; no BOM: the IDE writes UTF-8 without one
		EndIf

		While Not Eof(iFile)
			AddElement(llLines())
			llLines() = ReadString(iFile, iFormat)
		Wend
		CloseFile(iFile)

		ProcedureReturn ListSize(llLines())
	EndProcedure

	;-- [ZC] v6 - timing log

	Procedure WriteLog(*stSettings.SETTINGS, sText.s)
		Protected iFile.i

		If *stSettings\sLogFile = ""
			ProcedureReturn
		EndIf

		LockMutex(giLogMutex)
		iFile = OpenFile(#PB_Any, *stSettings\sLogFile, #PB_File_Append | #PB_File_SharedRead)
		If iFile
			WriteStringN(iFile, FormatDate("%yyyy-%mm-%dd %hh:%ii:%ss", Date()) + "  [" + *stSettings\sLogTag + "]  " + sText, #PB_UTF8)
			CloseFile(iFile)
		EndIf
		UnlockMutex(giLogMutex)
	EndProcedure

	;-- [ZC] v6 - file name patterns

	Procedure.b bWildMatch(sText.s, sPattern.s)
		; [ZC] * = any run of characters, ? = any one character, any case
		Protected iT.i = 1, iP.i = 1, iStar.i, iMark.i, iLenT.i = Len(sText), iLenP.i = Len(sPattern), sP.s

		sText		= LCase(sText)
		sPattern	= LCase(sPattern)

		While iT <= iLenT
			sP = Mid(sPattern, iP, 1)

			If iP <= iLenP And (sP = "?" Or sP = Mid(sText, iT, 1))
				iT + 1
				iP + 1
			ElseIf iP <= iLenP And sP = "*"
				iStar	= iP								; remember the star, try matching nothing first
				iMark	= iT
				iP + 1
			ElseIf iStar
				iP		= iStar + 1							; let the last star take one more character
				iMark + 1
				iT		= iMark
			Else
				ProcedureReturn #False
			EndIf

		Wend

		While iP <= iLenP And Mid(sPattern, iP, 1) = "*"
			iP + 1
		Wend
		ProcedureReturn Bool(iP > iLenP)
	EndProcedure

	Procedure.b bMatchesAny(sName.s, List llPatterns.s())

		ForEach llPatterns()

			If bWildMatch(sName, llPatterns())
				ProcedureReturn #True
			EndIf

		Next

		ProcedureReturn #False
	EndProcedure

	Procedure ScanFolder(sFolder.s, *stSettings.SETTINGS, List llPatterns.s(), List llFiles.s(), Map mSeen.i(), Map mSkip.i())
		; [ZC] v6 - each folder is read once (was once per pattern + once for subfolders), the patterns are
		;           matched here; links / junctions, cloud-only files and the skip list are left out; it stops
		;           when bCancel is set; a folder taking 1 s or more (with its subfolders) goes in the log
		Protected iDir.i, iAttributes.i, sName.s, sKey.s, qStart.q = ElapsedMilliseconds(), qTime.q
		NewList llSub.s()

		If *stSettings\bCancel
			FreeList(llSub())
			ProcedureReturn
		EndIf

		If Right(sFolder, 1) <> #PS$
			sFolder + #PS$
		EndIf
		*stSettings\iFolders + 1

		iDir = ExamineDirectory(#PB_Any, sFolder, "")
		If iDir

			While NextDirectoryEntry(iDir) And *stSettings\bCancel = #False
				sName = DirectoryEntryName(iDir)

				CompilerIf #PB_Compiler_OS = #PB_OS_Windows
					; reparse point (link / junction), offline, or cloud-only (would be downloaded if read)
					iAttributes = DirectoryEntryAttributes(iDir)
					If iAttributes & ($400 | $1000 | $400000)
						Continue
					EndIf
				CompilerEndIf

				If DirectoryEntryType(iDir) = #PB_DirectoryEntry_File

					; skip huge files and the compiler's /PREPROCESS output (*.pre.pb, a copy of the real source)
					If DirectoryEntrySize(iDir) <= #MaxFileSize And LCase(Right(sName, 7)) <> ".pre.pb" And bMatchesAny(sName, llPatterns())
						sKey = LCase(sFolder + sName)

						If FindMapElement(mSeen(), sKey) = 0
							mSeen(sKey) = 1
							LastElement(llFiles())
							AddElement(llFiles())
							llFiles() = sFolder + sName
							*stSettings\iFiles + 1
						EndIf

					EndIf

				ElseIf *stSettings\bRecursive And Left(sName, 1) <> "." And FindMapElement(mSkip(), LCase(sName)) = 0
					AddElement(llSub())								; hidden folders (.git, .vscode) and . / .. are left out
					llSub() = sFolder + sName
				EndIf

			Wend
			FinishDirectory(iDir)

		EndIf

		ForEach llSub()
			ScanFolder(llSub(), *stSettings, llPatterns(), llFiles(), mSeen(), mSkip())
		Next
		FreeList(llSub())

		qTime = ElapsedMilliseconds() - qStart
		If qTime >= 1000
			WriteLog(*stSettings, "slow folder: " + Str(qTime) + " ms (with its subfolders)  " + sFolder)
		EndIf
	EndProcedure

	Procedure.i iParseFile(sFile.s, List llModules.MODINFO())
		; [ZC] adds every DeclareModule block in the file; returns how many it found
		; [ZC] v2 - the whole file is read in one go and skipped at once when it has no DeclareModule;
		;           outside a DeclareModule block only lines that mention one are looked at closely
		Protected bInDeclare.b, sLine.s, sJoined.s, sText.s, iFound.i, iFile.i, iFormat.i
		Protected *pChar.Character, *pLine								; [ZC] v7 - walk the text once
		NewList llLines.s()
		NewList llStatements.s()

		iFile = ReadFile(#PB_Any, sFile, #PB_File_SharedRead)
		If iFile
			iFormat = ReadStringFormat(iFile)
			If iFormat = #PB_Ascii
				iFormat = #PB_UTF8
			EndIf
			sText = ReadString(iFile, iFormat | #PB_File_IgnoreEOL)	; the whole file as one string
			CloseFile(iFile)
		EndIf

		; [ZC] v7 - split into lines in one walk through the text. Mid() and FindString() from a start
		;           position measure the whole string on every call, so a big file with thousands of lines
		;           took seconds (14536 files: 100 s); this way the time only grows with the file's size
		If FindString(sText, "DeclareModule", 1, #PB_String_NoCase)
			*pChar	= @sText
			*pLine	= *pChar

			While *pChar\c

				If *pChar\c = #LF
					AddElement(llLines())
					llLines() = RemoveString(PeekS(*pLine, (*pChar - *pLine) / SizeOf(Character)), #CR$)
					*pLine = *pChar + SizeOf(Character)
				EndIf
				*pChar + SizeOf(Character)

			Wend

			If *pChar > *pLine													; the last line, with no line end after it
				AddElement(llLines())
				llLines() = RemoveString(PeekS(*pLine, (*pChar - *pLine) / SizeOf(Character)), #CR$)
			EndIf

		EndIf
		sText = ""

		If ListSize(llLines()) > 0

			ForEach llLines()

				If bInDeclare = #False And sJoined = "" And FindString(llLines(), "DeclareModule", 1, #PB_String_NoCase) = 0
					Continue												; [ZC] v2 - nothing for us on this line
				EndIf

				sLine = Trim(sStripComment(ReplaceString(llLines(), #TAB$, " ")))
				If sLine = ""
					Continue
				EndIf

				; [ZC] PB line continuation: a line ending in a comma carries on
				sJoined + sLine
				If Right(sLine, 1) = ","
					sJoined + " "
					Continue
				EndIf
				sLine	= sJoined
				sJoined	= ""

				iSplitStatements(sLine, llStatements())
				ForEach llStatements()

					If bInDeclare

						If MatchRegularExpression(giRegexEndModule, llStatements())
							bInDeclare = #False
						ElseIf ExamineRegularExpression(giRegexDeclare, llStatements()) And NextRegularExpressionMatch(giRegexDeclare)
							AddElement(llModules()\llDeclares())
							llModules()\llDeclares() = RegularExpressionGroup(giRegexDeclare, 1) + "(" + Trim(RegularExpressionGroup(giRegexDeclare, 2)) + ")"
						EndIf

					ElseIf ExamineRegularExpression(giRegexModule, llStatements()) And NextRegularExpressionMatch(giRegexModule)
						LastElement(llModules())
						AddElement(llModules())
						llModules()\sFile	= sFile
						llModules()\sName	= RegularExpressionGroup(giRegexModule, 1)
						bInDeclare			= #True
						iFound + 1
					EndIf

				Next
			Next

		EndIf

		FreeList(llLines())
		FreeList(llStatements())
		ProcedureReturn iFound
	EndProcedure

	Procedure AddItem(List llItems.TEMPLATEITEM(), sName.s, bIsDirectory.b, iSublevel.i, sComment.s = "", sCode.s = "")
		LastElement(llItems())
		AddElement(llItems())
		llItems()\sName			= sClean(sName)
		llItems()\bIsDirectory	= bIsDirectory
		llItems()\iSublevel		= iSublevel
		llItems()\sComment		= sClean(sComment)
		llItems()\sCode			= sCode
	EndProcedure

	;-- Public

	Procedure.i iModuleCount()
		ProcedureReturn giModuleCount
	EndProcedure

	Procedure.i iProcedureCount()
		ProcedureReturn giProcCount
	EndProcedure

	Procedure.s sLastError()
		ProcedureReturn gsError
	EndProcedure

	Procedure.i iDuplicateCount()
		ProcedureReturn giDupCount
	EndProcedure

	Procedure.s sParentFolder(sFile.s)
		; [ZC] v2 - "C:\Code\Old\Mod.pbi" -> "Old"
		Protected sPath.s = GetPathPart(sFile)

		If Right(sPath, 1) = #PS$
			sPath = Left(sPath, Len(sPath) - 1)
		EndIf
		ProcedureReturn GetFilePart(sPath)
	EndProcedure

	Procedure.i iBuildTemplates(*stSettings.SETTINGS, List llItems.TEMPLATEITEM())
		; [ZC] scan the folders and fill llItems() with the template tree
		;      returns the number of modules (0 = none found, -1 = error, see sLastError())
		Protected iIndex.i, iCount.i, iPos.i, sField.s, sRoot.s, sProc.s, sParams.s, sCode.s, bOk.b = #True
		Protected qStart.q = ElapsedMilliseconds(), qStep.q, qFile.q						; [ZC] v6 - timings for the log
		NewList llPatterns.s()
		NewList llFiles.s()
		NewList llModules.MODINFO()
		NewMap mSeen.i()
		NewMap mNameCount.i()
		NewMap mNewest.s()													; [ZC] v2 - key -> newest file
		NewMap mNewestDate.q()												; [ZC] v2 - key -> its date
		NewMap mSkip.i()													; [ZC] v6 - folder names never looked in

		ClearList(llItems())
		gsError			= ""
		giModuleCount	= 0
		giProcCount		= 0
		giDupCount		= 0

		If *stSettings = 0
			gsError	= "No settings given."
			bOk		= #False
		EndIf

		; [ZC] v6 - progress back to 0, the log started again when it has grown big, the skip list read
		If bOk
			*stSettings\iFolders	= 0
			*stSettings\iFiles	= 0
			*stSettings\iParsed	= 0

			If *stSettings\sLogFile <> "" And FileSize(*stSettings\sLogFile) > #MaxLogSize
				DeleteFile(*stSettings\sLogFile)
			EndIf
			WriteLog(*stSettings, "scan started (engine v" + #Version$ + "): " + *stSettings\sFolders + "   (subfolders: " + Str(*stSettings\bRecursive) + ", skip: " + *stSettings\sSkipFolders + ")")

			iCount = CountString(*stSettings\sSkipFolders, ";") + 1
			For iIndex = 1 To iCount
				sField = LCase(Trim(StringField(*stSettings\sSkipFolders, iIndex, ";")))

				If sField <> ""
					mSkip(sField) = 1
				EndIf

			Next
		EndIf

		; -- which files to look at
		If bOk

			If *stSettings\iDetect = #Detect_FilePattern
				iCount = CountString(*stSettings\sPattern, ";") + 1
				For iIndex = 1 To iCount
					sField = Trim(StringField(*stSettings\sPattern, iIndex, ";"))

					If sField <> ""
						AddElement(llPatterns())
						llPatterns() = sField
					EndIf

				Next
			Else
				AddElement(llPatterns()) : llPatterns() = "*.pbi"
				AddElement(llPatterns()) : llPatterns() = "*.pb"
			EndIf

			If ListSize(llPatterns()) = 0
				gsError	= "No file name pattern given."
				bOk		= #False
			EndIf

		EndIf

		; -- collect the files
		If bOk
			iCount = CountString(*stSettings\sFolders, ";") + 1
			For iIndex = 1 To iCount
				sField = Trim(StringField(*stSettings\sFolders, iIndex, ";"))

				If sField <> ""

					If FileSize(sField) = -2
						ScanFolder(sField, *stSettings, llPatterns(), llFiles(), mSeen(), mSkip())		; [ZC] v6
					Else
						gsError + "Folder not found: " + sField + #LF$
					EndIf

				EndIf

			Next

			WriteLog(*stSettings, "folders: " + Str(*stSettings\iFolders) + "   matching files: " + Str(ListSize(llFiles())) + "   " + Str(ElapsedMilliseconds() - qStart) + " ms")	; [ZC] v6

			If *stSettings\bCancel											; [ZC] v6
				gsError	= "Cancelled."
				bOk		= #False
			ElseIf ListSize(llFiles()) = 0
				gsError + "No matching files found."
				bOk = #False
			EndIf

		EndIf

		; -- read the modules
		If bOk
			qStep = ElapsedMilliseconds()									; [ZC] v6
			giRegexModule		= CreateRegularExpression(#PB_Any, "^DeclareModule\s+(\w+)", #PB_RegularExpression_NoCase)
			giRegexEndModule	= CreateRegularExpression(#PB_Any, "^EndDeclareModule\b", #PB_RegularExpression_NoCase)
			giRegexDeclare		= CreateRegularExpression(#PB_Any, "^Declare(?:C|DLL|CDLL)?(?:\.\w+)?\s+(\w+)\s*\((.*)\)$", #PB_RegularExpression_NoCase)

			If giRegexModule And giRegexEndModule And giRegexDeclare

				ForEach llFiles()
					If *stSettings\bCancel								; [ZC] v6
						gsError	= "Cancelled."
						bOk		= #False
						Break
					EndIf
					qFile = ElapsedMilliseconds()										; [ZC] v7 - log any file that takes 200 ms+
					iParseFile(llFiles(), llModules())
					*stSettings\iParsed + 1
					qFile = ElapsedMilliseconds() - qFile
					
					If qFile >= 200
						WriteLog(*stSettings, "slow file: " + Str(qFile) + " ms  " + llFiles())
					EndIf
					
				Next

			Else
				gsError	= "Regular expression error: " + RegularExpressionError()
				bOk		= #False
			EndIf

			If giRegexModule	: FreeRegularExpression(giRegexModule)		: giRegexModule		= 0 : EndIf
			If giRegexEndModule	: FreeRegularExpression(giRegexEndModule)	: giRegexEndModule	= 0 : EndIf
			If giRegexDeclare	: FreeRegularExpression(giRegexDeclare)		: giRegexDeclare	= 0 : EndIf
			WriteLog(*stSettings, "read " + Str(*stSettings\iParsed) + " files, " + Str(ListSize(llModules())) + " module blocks   " + Str(ElapsedMilliseconds() - qStep) + " ms")	; [ZC] v6
		EndIf

		; -- drop modules with no public procedures, then label them
		If bOk

			; [ZC] v2 - identical copies (same name and same procedures, e.g. the same file in several
			;           folders) are shown once: the newest file is kept
			ForEach llModules()

				If ListSize(llModules()\llDeclares()) = 0
					DeleteElement(llModules())
				Else
					llModules()\sKey	= LCase(llModules()\sName)
					llModules()\qDate	= GetFileDate(llModules()\sFile, #PB_Date_Modified)

					If *stSettings\bNewestOnly = #False							; [ZC] v5 - newest only: the name alone is the key
						
						ForEach llModules()\llDeclares()
							llModules()\sKey + #LF$ + llModules()\llDeclares()
						Next
						
					EndIf

					If FindMapElement(mNewest(), llModules()\sKey) = 0 Or llModules()\qDate > mNewestDate(llModules()\sKey)
						mNewest(llModules()\sKey)		= llModules()\sFile
						mNewestDate(llModules()\sKey)	= llModules()\qDate
					EndIf

				EndIf

			Next

			ForEach llModules()

				If mNewest(llModules()\sKey) <> llModules()\sFile
					DeleteElement(llModules())
					giDupCount + 1
				Else
					mNameCount(LCase(llModules()\sName)) + 1
				EndIf

			Next

			ForEach llModules()
				llModules()\sLabel = llModules()\sName + "  (" + Str(ListSize(llModules()\llDeclares())) + ")"

				; [ZC] different versions of one module - show which file is which: v2 - with its folder,
				;      as versions often share a file name
				If mNameCount(LCase(llModules()\sName)) > 1
					llModules()\sLabel + "  - " + sParentFolder(llModules()\sFile) + #PS$ + GetFilePart(llModules()\sFile)
				EndIf

			Next

			SortStructuredList(llModules(), #PB_Sort_Ascending | #PB_Sort_NoCase, OffsetOf(MODINFO\sLabel), TypeOf(MODINFO\sLabel))

			If ListSize(llModules()) = 0
				gsError + "No modules with public procedures found."
			EndIf

		EndIf

		; -- build the tree
		If bOk And ListSize(llModules()) > 0
			sRoot = sClean(*stSettings\sRootName)
			If sRoot = ""
				sRoot = #DefaultRootName
			EndIf

			AddItem(llItems(), sRoot, #True, 0)
			llItems()\bIsExpanded = #True
			llItems()\iKind = #Kind_Root									; [ZC] v4

			ForEach llModules()
				AddItem(llItems(), llModules()\sLabel, #True, 1)
				llItems()\iKind = #Kind_Module		: llItems()\sModule = llModules()\sName	: llItems()\sFile = llModules()\sFile	; [ZC] v4

				AddItem(llItems(), "XIncludeFile " + GetFilePart(llModules()\sFile), #False, 2,
						"Include " + llModules()\sFile,
						"XIncludeFile " + #DQUOTE$ + llModules()\sFile + #DQUOTE$)
				llItems()\iKind = #Kind_Include		: llItems()\sModule = llModules()\sName	: llItems()\sFile = llModules()\sFile	; [ZC] v4

				AddItem(llItems(), "UseModule " + llModules()\sName, #False, 2,
						"Use " + llModules()\sName + "'s procedures without the " + llModules()\sName + ":: prefix",
						"UseModule " + llModules()\sName)
				llItems()\iKind = #Kind_UseModule	: llItems()\sModule = llModules()\sName	: llItems()\sFile = llModules()\sFile	; [ZC] v4

				ForEach llModules()\llDeclares()
					iPos	= FindString(llModules()\llDeclares(), "(")
					sProc	= Left(llModules()\llDeclares(), iPos - 1)
					sParams	= Mid(llModules()\llDeclares(), iPos + 1, Len(llModules()\llDeclares()) - iPos - 1)

					If *stSettings\bParamNamesOnly
						sCode = llModules()\sName + "::" + sProc + "(" + sParamNames(sParams) + ")"
					Else
						sCode = llModules()\sName + "::" + llModules()\llDeclares()
					EndIf

					AddItem(llItems(), sProc + "()", #False, 2, llModules()\sName + "::" + llModules()\llDeclares(), sCode)
					llItems()\iKind = #Kind_Procedure	: llItems()\sModule = llModules()\sName	: llItems()\sFile = llModules()\sFile	; [ZC] v4
					giProcCount + 1
				Next

			Next

			giModuleCount = ListSize(llModules())
		EndIf

		; -- clean up
		FreeList(llPatterns())
		FreeList(llFiles())
		FreeList(llModules())
		FreeMap(mSeen())
		FreeMap(mNameCount())
		FreeMap(mNewest())
		FreeMap(mNewestDate())
		FreeMap(mSkip())

		; [ZC] v6 - the summary line
		If *stSettings
			
			If bOk
				WriteLog(*stSettings, "done: " + Str(giModuleCount) + " modules, " + Str(giProcCount) + " procedures, " + Str(giDupCount) + " copies left out   total " + Str(ElapsedMilliseconds() - qStart) + " ms")
			Else
				WriteLog(*stSettings, "stopped: " + ReplaceString(gsError, #LF$, " ") + "   total " + Str(ElapsedMilliseconds() - qStart) + " ms")
			EndIf
			
		EndIf

		If bOk = #False
			ProcedureReturn -1
		EndIf
		ProcedureReturn giModuleCount
	EndProcedure

	Procedure.i iWriteTemplatesFile(sPrefsFile.s, sRootName.s, List llItems.TEMPLATEITEM(), bBackup.b = #True)
		; [ZC] put llItems() into Templates.prefs, replacing any earlier block with the same root
		;      folder name (and the 2017 tool's "Modules ---" block). Your other templates stay as
		;      they are. Safe order: new file -> temp, backup old, then swap. Returns #True / #False.
		Protected iFile.i, iDepth.i, iSkipDepth.i = -1, iSublevel.i, sCommand.s, sValue.s, sRoot.s
		Protected sTemp.s = sPrefsFile + ".zctmp", sBackup.s = sPrefsFile + ".zcbak", bOk.b = #True, bExists.b
		NewList llOld.s()
		NewList llNew.s()

		gsError	= ""
		sRoot	= LCase(sClean(sRootName))
		If sRoot = ""
			sRoot = LCase(#DefaultRootName)
		EndIf
		bExists = Bool(FileSize(sPrefsFile) >= 0)

		; -- 1. read the current file and make sure it really is a templates file
		If bExists

			If iReadLines(sPrefsFile, llOld()) < 0
				bOk = #False
			ElseIf FirstElement(llOld()) And UCase(Trim(llOld())) <> "TEMPLATES:1.0"
				gsError	= "This is not a PureBasic templates file (first line is not TEMPLATES:1.0):" + #LF$ + sPrefsFile
				bOk		= #False
			EndIf

		EndIf

		; -- 2. copy it, leaving out our old block(s)
		If bOk

			ForEach llOld()
				sCommand = sLineCommand(llOld())

				If iSkipDepth >= 0										; inside a block being removed

					Select sCommand
						Case "DIRECTORY"
							iDepth + 1
						Case "CLOSEDIRECTORY"
							iDepth - 1
					EndSelect

					If iDepth <= iSkipDepth
						iSkipDepth = -1
					EndIf
					Continue
				EndIf

				Select sCommand
					Case "DIRECTORY"
						sValue = sLineValue(llOld())

						If iDepth = 0 And (LCase(sValue) = sRoot Or sValue = #LegacyRootName)
							iSkipDepth	= 0
							iDepth		= 1
							Continue
						EndIf
						iDepth + 1

					Case "CLOSEDIRECTORY"

						If iDepth > 0
							iDepth - 1
						EndIf

				EndSelect

				AddElement(llNew())
				llNew() = llOld()
			Next

			; trim trailing blank lines, then make sure the header is there
			While LastElement(llNew()) And Trim(llNew()) = ""
				DeleteElement(llNew())
			Wend

			If ListSize(llNew()) = 0
				AddElement(llNew()) : llNew() = "TEMPLATES:1.0"
			EndIf
			LastElement(llNew())
			AddElement(llNew()) : llNew() = ""

			; -- 3. append the new block (same layout the IDE's Template_Save() writes)
			iSublevel = 0
			ForEach llItems()

				While llItems()\iSublevel < iSublevel
					iSublevel - 1
					AddElement(llNew()) : llNew() = Space(iSublevel * 2) + "CloseDirectory"
				Wend

				If llItems()\bIsDirectory
					AddElement(llNew()) : llNew() = Space(iSublevel * 2) + "Directory: " + llItems()\sName

					If llItems()\bIsExpanded
						AddElement(llNew()) : llNew() = Space(iSublevel * 2) + "Expanded"
					EndIf
					iSublevel + 1

				Else
					AddElement(llNew()) : llNew() = Space(iSublevel * 2) + "Template: " + llItems()\sName

					If llItems()\sComment <> ""
						AddElement(llNew()) : llNew() = Space(iSublevel * 2 + 2) + "Comment: " + llItems()\sComment
					EndIf
					AddElement(llNew()) : llNew() = Space(iSublevel * 2 + 2) + "Code: " + sEscapeCode(llItems()\sCode)

				EndIf

			Next

			While iSublevel > 0
				iSublevel - 1
				AddElement(llNew()) : llNew() = Space(iSublevel * 2) + "CloseDirectory"
			Wend

		EndIf

		; -- 4. write the temp file (UTF-8, no BOM - the IDE checks the first line is exactly TEMPLATES:1.0)
		If bOk
			iFile = CreateFile(#PB_Any, sTemp)

			If iFile

				ForEach llNew()

					If WriteStringN(iFile, llNew(), #PB_UTF8) = 0
						bOk = #False
						Break
					EndIf

				Next
				CloseFile(iFile)

				If bOk = #False
					gsError = "Could not write the temporary file: " + sTemp
					DeleteFile(sTemp)
				EndIf

			Else
				gsError	= "Could not create the temporary file: " + sTemp
				bOk		= #False
			EndIf

		EndIf

		; -- 5. back up the old file
		If bOk And bExists And bBackup

			If CopyFile(sPrefsFile, sBackup) = 0
				gsError	= "Could not make the backup, so nothing was changed:" + #LF$ + sBackup
				bOk		= #False
				DeleteFile(sTemp)
			EndIf

		EndIf

		; -- 6. swap the new file in
		If bOk

			If bExists And DeleteFile(sPrefsFile) = 0
				gsError	= "Could not replace Templates.prefs (is it open somewhere?):" + #LF$ + sPrefsFile
				bOk		= #False
				DeleteFile(sTemp)
			ElseIf RenameFile(sTemp, sPrefsFile) = 0
				gsError	= "Could not rename the new file into place:" + #LF$ + sTemp
				bOk		= #False

				If bExists And bBackup
					CopyFile(sBackup, sPrefsFile)						; put the original back
				EndIf

			EndIf

		EndIf

		FreeList(llOld())
		FreeList(llNew())
		ProcedureReturn bOk
	EndProcedure

	; [ZC-ZCFree2] at the end of the program (no scan may be running any more): the log mutex
	Procedure FreeAll()

		If giLogMutex
			FreeMutex(giLogMutex)
			giLogMutex = 0
		EndIf

	EndProcedure

EndModule
