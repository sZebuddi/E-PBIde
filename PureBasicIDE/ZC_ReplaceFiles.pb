; --------------------------------------------------------------------------------------------
;  [ZC-Licence] Copyright (c) 2026 Zeb (github.com/sZebuddi). Written by Zeb & Claude.
;  Part of an unofficial modified PureBasic IDE. Licensed under the GNU GPL v3 -
;  see LICENSE in the project root. Not made or supported by Fantaisie Software.
;  [ZC-Credit] Extra term (GPL v3 s.7b): keep the Zeb & Claude credit - see ZC-NOTICE.txt.
; --------------------------------------------------------------------------------------------
;  [ZC-ReplFiles] New file - added by Zeb & Claude, 2026-11-25
;  Last updated : 10/12/2026 UK   (version 5 [ZC-Progress] the progress bar);  25/11/2026 11:35 UK   (version 4 [ZC-Lang3] its messages in the IDE's language);  25/11/2026 08:22 UK   (version 2 [ZC-SBuild] a file on disk written back joined with PureBasic's
;                 StringBuilder (6.40 and later) - fast on big files);  25/11/2026 08:02 UK   (version 1)
;
;  Edit > Replace in Files (Ctrl+Shift+H): find and replace across many files, with a preview first.
;    - where: the program's files (the project, the open files and everything they include - as Find All
;      References), or a folder (its *.pb;*.pbi;*.pbf, its subfolders too if ticked)
;    - Match case, Whole words, Regular expression (\1 ... in the replacement for its groups)
;    - Find lists every line it would change - the line now and as it becomes - each ticked; untick the ones to
;      leave; double-click one to go to it
;    - Replace ticked: an open file is changed in its editor (one Undo step per file, not saved); a file on disk
;      is written back as it was (its encoding and line ends), a copy of it kept first as name.bak
;    - a line that changed since Find is left alone (and counted)
;  Window: ZC_ReplaceFiles.xml (PB Dialog library, IncludeBinary + CatchXML()).
;  Built in with code navigation (#ZC_ReplFiles: #ZC_Navigate) - uses its file list and Go.
; --------------------------------------------------------------------------------------------

#ZC_Repl_MaxHits = 5000		; at most this many lines listed

Structure ZC_ReplHit
	sFile.s			; the file
	iLine.i			; its line, 0 based
	sOld.s			; the line now
	sNew.s			; as it becomes
EndStructure

; the pattern for what is looked for: as typed (Regular expression), or the text with the regex characters escaped;
; whole words: \b round it
Procedure.s sZC_Repl_Pattern(sFind.s, bWord.b, bRegex.b)
	Protected sOut.s, iPos.i, sChar.s

	If bRegex
		sOut = sFind
	Else

		For iPos = 1 To Len(sFind)
			sChar = Mid(sFind, iPos, 1)

			If FindString("\^$.|?*+()[]{}", sChar)
				sOut + "\"
			EndIf

			sOut + sChar
		Next

	EndIf

	If bWord
		sOut = "\b(?:" + sOut + ")\b"
	EndIf

	ProcedureReturn sOut
EndProcedure

; the source open in the IDE for a file (0: not open). FileList()'s place is put back as it was.
Procedure.i iZC_Repl_OpenSource(sFile.s)
	Protected *Found.SourceFile, *Was

	*Was = @FileList()

	ForEach FileList()

		If @FileList() <> *ProjectInfo And FileList()\FileName$ <> "" And LCase(FileList()\FileName$) = LCase(sFile)
			*Found = @FileList()
			Break
		EndIf

	Next

	If *Was
		ChangeCurrentElement(FileList(), *Was)
	EndIf

	ProcedureReturn *Found
EndProcedure

; the files of a folder that match the patterns (*.pb;*.pbi), its subfolders too if asked
Procedure ZC_Repl_FolderFiles(sFolder.s, sPatterns.s, bSub.b, List sFiles.s(), iDepth.i = 0)
	Protected iDir.i, sName.s, iPat.i, sPat.s, sExt.s

	If Right(sFolder, 1) <> #PS$
		sFolder + #PS$
	EndIf

	iDir = ExamineDirectory(#PB_Any, sFolder, "*")

	If iDir = 0
		ProcedureReturn
	EndIf

	While NextDirectoryEntry(iDir)
		sName = DirectoryEntryName(iDir)

		If DirectoryEntryType(iDir) = #PB_DirectoryEntry_Directory

			If bSub And sName <> "." And sName <> ".." And iDepth < 20
				ZC_Repl_FolderFiles(sFolder + sName, sPatterns, bSub, sFiles(), iDepth + 1)
			EndIf

		Else

			For iPat = 1 To CountString(sPatterns, ";") + 1
				sPat = Trim(StringField(sPatterns, iPat, ";"))
				sExt = LCase(GetExtensionPart(sPat))

				If sPat = "*" Or sPat = "*.*" Or (sExt <> "" And LCase(GetExtensionPart(sName)) = sExt)
					AddElement(sFiles())
					sFiles() = sFolder + sName
					Break
				EndIf

			Next

		EndIf

	Wend

	FinishDirectory(iDir)
EndProcedure

; the lines of one file looked through: each one that would change added to stHit()
Procedure ZC_Repl_FindIn(sFile.s, *Source.SourceFile, iRe.i, sRepl.s, List stHit.ZC_ReplHit())
	Protected Dim aLine.s(0), iLines.i, iLine.i, sNew.s

	If *Source
		iLines = iZC_Nav_SplitLines(sZC_Nav_EditorText(*Source), aLine())
	Else
		iLines = iZC_Nav_SplitLines(sZC_Nav_FileText(sFile), aLine())
	EndIf

	For iLine = 0 To iLines - 1

		If ListSize(stHit()) >= #ZC_Repl_MaxHits
			Break
		EndIf

		If MatchRegularExpression(iRe, aLine(iLine))
			sNew = ReplaceRegularExpression(iRe, aLine(iLine), sRepl)

			If sNew <> aLine(iLine) And FindString(sNew, #LF$) = 0 And FindString(sNew, #CR$) = 0
				AddElement(stHit())
				stHit()\sFile	= sFile
				stHit()\iLine	= iLine
				stHit()\sOld	= aLine(iLine)
				stHit()\sNew	= sNew
			EndIf

		EndIf

	Next

	FreeArray(aLine())	; cleanup
EndProcedure

; one line of an open source replaced (only if it is still as it was at Find). #True = done
Procedure.b bZC_Repl_EditorLine(*Source.SourceFile, iLine.i, sOld.s, sNew.s)
	Protected iGadget.i = *Source\EditorGadget, iStart.i, iEnd.i, *pBuf, sNow.s, *pText, stRange.TextRange

	If iLine >= ScintillaSendMessage(iGadget, #SCI_GETLINECOUNT)
		ProcedureReturn #False
	EndIf

	iStart	= ScintillaSendMessage(iGadget, #SCI_POSITIONFROMLINE, iLine)
	iEnd	= ScintillaSendMessage(iGadget, #SCI_GETLINEENDPOSITION, iLine)
	*pBuf	= AllocateMemory(iEnd - iStart + 2)

	If *pBuf = 0
		ProcedureReturn #False
	EndIf

	stRange\chrg\cpMin	= iStart
	stRange\chrg\cpMax	= iEnd
	stRange\lpstrText	= *pBuf
	ScintillaSendMessage(iGadget, #SCI_GETTEXTRANGE, 0, @stRange)

	If *Source\Parser\Encoding = 1
		sNow	= PeekS(*pBuf, iEnd - iStart, #PB_UTF8 | #PB_ByteLength)
		*pText	= UTF8(sNew)
	Else
		sNow	= PeekS(*pBuf, iEnd - iStart, #PB_Ascii)
		*pText	= Ascii(sNew)
	EndIf

	FreeMemory(*pBuf)

	If *pText = 0
		ProcedureReturn #False
	EndIf

	If sNow <> sOld			; changed since Find: left alone
		FreeMemory(*pText)
		ProcedureReturn #False
	EndIf

	ScintillaSendMessage(iGadget, #SCI_SETTARGETRANGE, iStart, iEnd)
	ScintillaSendMessage(iGadget, #SCI_REPLACETARGET, -1, *pText)
	FreeMemory(*pText)	; cleanup
	ProcedureReturn #True
EndProcedure

; a file on disk: its ticked lines replaced, written back as it was (encoding, line ends), name.bak kept first.
; Returns how many lines were changed (-1: it couldn't be written)
Procedure.i iZC_Repl_DiskFile(sFile.s, List stHit.ZC_ReplHit(), *piSkipped.Integer)
	Protected iFile.i, iFormat.i, bBom.b, sText.s, sNL.s, Dim aLine.s(0), iLines.i, iDone.i, iLine.i, sOut.s

	iFile = ReadFile(#PB_Any, sFile)

	If iFile = 0
		FreeArray(aLine())
		ProcedureReturn -1
	EndIf

	iFormat = ReadStringFormat(iFile)

	If iFormat = #PB_Ascii		; no BOM: PureBasic sources are UTF-8
		iFormat = #PB_UTF8
	Else
		bBom = #True
	EndIf

	sText = ReadString(iFile, iFormat | #PB_File_IgnoreEOL)
	CloseFile(iFile)

	sNL = #LF$

	If FindString(sText, #CRLF$)
		sNL = #CRLF$
	EndIf

	iLines = iZC_Nav_SplitLines(sText, aLine())

	ForEach stHit()

		If stHit()\sFile = sFile

			If stHit()\iLine < iLines And aLine(stHit()\iLine) = stHit()\sOld
				aLine(stHit()\iLine) = stHit()\sNew
				iDone + 1
			Else
				*piSkipped\i + 1
			EndIf

		EndIf

	Next

	If iDone = 0
		FreeArray(aLine())
		ProcedureReturn 0
	EndIf

	; [ZC-SBuild] changed 25/11/2026 - the lines joined with PureBasic's StringBuilder (6.40 and later): each + on a big
	; string copies all of it again, so 40000 lines took ever longer; older compilers still join them the old way
	CompilerIf #PB_Compiler_Version >= 640
		Protected iSB.i = CreateStringBuilder(#PB_Any)

		If iSB

			For iLine = 0 To iLines - 1
				AppendStringBuilderString(iSB, aLine(iLine))

				If iLine < iLines - 1
					AppendStringBuilderString(iSB, sNL)
				EndIf

			Next

			sOut = GetStringBuilderString(iSB)
			FreeStringBuilder(iSB)	; cleanup
		EndIf

	CompilerElse

		For iLine = 0 To iLines - 1
			sOut + aLine(iLine)

			If iLine < iLines - 1
				sOut + sNL
			EndIf

		Next

	CompilerEndIf

	CopyFile(sFile, sFile + ".bak")		; the copy kept first
	iFile = CreateFile(#PB_Any, sFile)

	If iFile = 0
		FreeArray(aLine())
		ProcedureReturn -1
	EndIf

	If bBom
		WriteStringFormat(iFile, iFormat)
	EndIf

	WriteString(iFile, sOut, iFormat)
	CloseFile(iFile)
	FreeArray(aLine())	; cleanup
	ProcedureReturn iDone
EndProcedure

; the active editor's text from iStart to iEnd (bytes)
Procedure.s sZC_Repl_Range(iStart.i, iEnd.i)
	Protected stRange.TextRange, *pBuf, sText.s

	If iEnd <= iStart
		ProcedureReturn ""
	EndIf

	*pBuf = AllocateMemory(iEnd - iStart + 2)

	If *pBuf
		stRange\chrg\cpMin	= iStart
		stRange\chrg\cpMax	= iEnd
		stRange\lpstrText	= *pBuf
		SendEditorMessage(#SCI_GETTEXTRANGE, 0, @stRange)

		If *ActiveSource\Parser\Encoding = 1
			sText = PeekS(*pBuf, iEnd - iStart, #PB_UTF8 | #PB_ByteLength)
		Else
			sText = PeekS(*pBuf, iEnd - iStart, #PB_Ascii)
		EndIf

		FreeMemory(*pBuf)	; cleanup
	EndIf

	ProcedureReturn sText
EndProcedure

; Edit > Replace in Files (Ctrl+Shift+H)
Procedure ZC_ReplFiles()
	Protected NewList stHit.ZC_ReplHit(), NewList Targets.ZC_JumpTarget(), NewList sFiles.s(), NewMap bDone.b()
	Protected iXml.i, iDlg.i, iWin.i, iEvent.i, bDone.b, iRe.i, sPattern.s, sRepl.s, iRow.i, sStart.s, iSelA.i, iSelB.i
	Protected iFind.i, iRepl.i, iCase.i, iWord.i, iRegex.i, iBtnFind.i, iProgram.i, iFolder.i, iFolderStr.i
	Protected iBrowse.i, iExt.i, iSub.i, iList.i, iInfo.i, iAll.i, iNone.i, iApply.i, iClose.i
	Protected *Source.SourceFile, sFile.s, iFiles.i, iLines.i, iSkipped.Integer, iResult.i, sPath.s, sShown.s

	iXml = CatchXML(#PB_Any, ?ZCReplXmlStart, ?ZCReplXmlEnd - ?ZCReplXmlStart)

	If iXml = 0 Or XMLStatus(iXml) <> #PB_XML_Success

		If iXml
			FreeXML(iXml)
		EndIf

		FreeList(stHit()) : FreeList(Targets()) : FreeList(sFiles()) : FreeMap(bDone())
		ProcedureReturn
	EndIf

	iDlg = CreateDialog(#PB_Any)

	If iDlg = 0 Or OpenXMLDialog(iDlg, iXml, "replfiles", #PB_Ignore, #PB_Ignore, #PB_Ignore, #PB_Ignore, WindowID(#WINDOW_Main)) = 0

		If iDlg
			FreeDialog(iDlg)
		EndIf

		FreeXML(iXml)
		FreeList(stHit()) : FreeList(Targets()) : FreeList(sFiles()) : FreeMap(bDone())
		ProcedureReturn
	EndIf

	iWin		= DialogWindow(iDlg)
	iFind		= DialogGadget(iDlg, "StrFind")
	iRepl		= DialogGadget(iDlg, "StrRepl")
	iCase		= DialogGadget(iDlg, "ChkCase")
	iWord		= DialogGadget(iDlg, "ChkWord")
	iRegex		= DialogGadget(iDlg, "ChkRegex")
	iBtnFind	= DialogGadget(iDlg, "BtnFind")
	iProgram	= DialogGadget(iDlg, "OptProgram")
	iFolder		= DialogGadget(iDlg, "OptFolder")
	iFolderStr	= DialogGadget(iDlg, "StrFolder")
	iBrowse		= DialogGadget(iDlg, "BtnBrowse")
	iExt		= DialogGadget(iDlg, "StrExt")
	iSub		= DialogGadget(iDlg, "ChkSub")
	iList		= DialogGadget(iDlg, "LstHits")
	iInfo		= DialogGadget(iDlg, "TxtInfo")
	iAll		= DialogGadget(iDlg, "BtnAll")
	iNone		= DialogGadget(iDlg, "BtnNone")
	iApply		= DialogGadget(iDlg, "BtnApply")
	iClose		= DialogGadget(iDlg, "BtnClose")
	SetWindowTitle(iWin, GetWindowTitle(iWin) + "  v" + #ZC_Ver_ReplFiles$)

	SetGadgetItemText(iList, -1, sZC_Tr("File"), 0)	; [ZC-Lang3] in the IDE's language
	SetGadgetItemAttribute(iList, -1, #PB_ListIcon_ColumnWidth, DesktopScaledX(160), 0)
	AddGadgetColumn(iList, 1, sZC_Tr("Line"),		DesktopScaledX(55))	; [ZC-Lang3] in the IDE's language
	AddGadgetColumn(iList, 2, sZC_Tr("Now"),		DesktopScaledX(330))	; [ZC-Lang3] in the IDE's language
	AddGadgetColumn(iList, 3, sZC_Tr("Becomes"),	DesktopScaledX(330))	; [ZC-Lang3] in the IDE's language

	; what to look for to start with: the selection (one line), else the word at the cursor
	If *ActiveSource And *ActiveSource <> *ProjectInfo And *ActiveSource\IsCode
		iSelA = SendEditorMessage(#SCI_GETSELECTIONSTART)
		iSelB = SendEditorMessage(#SCI_GETSELECTIONEND)

		If iSelA <> iSelB And SendEditorMessage(#SCI_LINEFROMPOSITION, iSelA) = SendEditorMessage(#SCI_LINEFROMPOSITION, iSelB)
			sStart = sZC_Repl_Range(iSelA, iSelB)
		Else
			sStart = sZC_Nav_WordAt(SendEditorMessage(#SCI_GETCURRENTPOS))
		EndIf

		If *ActiveSource\FileName$ <> ""
			SetGadgetText(iFolderStr, GetPathPart(*ActiveSource\FileName$))
		EndIf

	EndIf

	SetGadgetText(iFind, sStart)
	SetGadgetState(iProgram, #True)
	SetGadgetState(iSub, #True)
	DisableGadget(iApply, #True)
	AddKeyboardShortcut(iWin, #PB_Shortcut_Escape, 1)
	AddKeyboardShortcut(iWin, #PB_Shortcut_Return, 2)
	RefreshDialog(iDlg)
	ResizeWindow(iWin, #PB_Ignore, #PB_Ignore, DesktopScaledX(980), DesktopScaledY(600))
	HideWindow(iWin, #False, #PB_Window_WindowCentered)
	SetActiveGadget(iFind)

	Repeat
		iEvent = WaitWindowEvent()

		If EventWindow() <> iWin
			DispatchEvent(iEvent)		; the rest of the IDE carries on as normal
			Continue
		EndIf

		Select iEvent
			Case #PB_Event_CloseWindow
				bDone = #True

			Case #PB_Event_Menu

				Select EventMenu()
					Case 1		; Esc
						bDone = #True
					Case 2		; Enter: Find
						PostEvent(#PB_Event_Gadget, iWin, iBtnFind)
				EndSelect

			Case #PB_Event_Gadget

				Select EventGadget()
					Case iClose
						bDone = #True

					Case iBrowse
						sPath = PathRequester(sZC_Tr("Replace in Files - the folder"), GetGadgetText(iFolderStr))	; [ZC-Lang3] in the IDE's language

						If sPath <> ""
							SetGadgetText(iFolderStr, sPath)
							SetGadgetState(iFolder, #True)
						EndIf

					Case iBtnFind
						ClearList(stHit())
						ClearGadgetItems(iList)
						DisableGadget(iApply, #True)

						If GetGadgetText(iFind) = ""
							SetGadgetText(iInfo, sZC_Tr("Type what to look for first."))	; [ZC-Lang3] in the IDE's language
							Continue
						EndIf

						sPattern = sZC_Repl_Pattern(GetGadgetText(iFind), GetGadgetState(iWord), GetGadgetState(iRegex))
						sRepl	 = GetGadgetText(iRepl)

						If GetGadgetState(iRegex) = #False
							sRepl = ReplaceString(sRepl, "\", "\\")		; plain text: a \ is a \
						EndIf

						If iRe
							FreeRegularExpression(iRe)
						EndIf

						If GetGadgetState(iCase)
							iRe = CreateRegularExpression(#PB_Any, sPattern)
						Else
							iRe = CreateRegularExpression(#PB_Any, sPattern, #PB_RegularExpression_NoCase)
						EndIf

						If iRe = 0
							SetGadgetText(iInfo, sZC_Tr("The regular expression isn't right:") + " " + RegularExpressionError())	; [ZC-Lang3] in the IDE's language
							Continue
						EndIf

						CompilerIf #CompileWindows
							SetCursor_(LoadCursor_(0, #IDC_WAIT))
						CompilerEndIf

						; the files: the program's, or the folder's
						ClearList(sFiles())
						ClearMap(bDone())

						If GetGadgetState(iProgram)
							ZC_BuildTargets(Targets())

							ForEach Targets()
								sFile = sZC_Nav_TargetFile(@Targets())

								If sFile <> "" And FindMapElement(bDone(), LCase(sFile)) = 0
									bDone(LCase(sFile)) = #True
									AddElement(sFiles())
									sFiles() = sFile
								EndIf

							Next

						Else
							ZC_Repl_FolderFiles(GetGadgetText(iFolderStr), GetGadgetText(iExt), GetGadgetState(iSub), sFiles())
						EndIf

						ForEach sFiles()
							ZC_Progress(sZC_Tr("Searching"), ListIndex(sFiles()), ListSize(sFiles()))	; [ZC-Progress]
							ZC_Repl_FindIn(sFiles(), iZC_Repl_OpenSource(sFiles()), iRe, sRepl, stHit())

							If ListSize(stHit()) >= #ZC_Repl_MaxHits
								Break
							EndIf

						Next

						ZC_Progress_Done(sZC_Tr("Searching"))	; [ZC-Progress]

						; shown, each ticked
						CompilerIf #CompileWindows
							SendMessage_(GadgetID(iList), #WM_SETREDRAW, #False, 0)	; drawn once, at the end
						CompilerEndIf

						ClearMap(bDone())
						iRow = 0

						ForEach stHit()
							AddGadgetItem(iList, -1, GetFilePart(stHit()\sFile) + #LF$ + Str(stHit()\iLine + 1) + #LF$ + Trim(Trim(stHit()\sOld), #TAB$) + #LF$ + Trim(Trim(stHit()\sNew), #TAB$))
							SetGadgetItemState(iList, iRow, #PB_ListIcon_Checked)
							bDone(LCase(stHit()\sFile)) = #True
							iRow + 1
						Next

						CompilerIf #CompileWindows
							SendMessage_(GadgetID(iList), #WM_SETREDRAW, #True, 0)
							InvalidateRect_(GadgetID(iList), 0, #True)
						CompilerEndIf


						CompilerIf #CompileWindows
							SetCursor_(LoadCursor_(0, #IDC_ARROW))
						CompilerEndIf

						sShown = sZC_TrF("%1 line(s) in %2 file(s), of %3 looked at.", Str(ListSize(stHit())), Str(MapSize(bDone())), Str(ListSize(sFiles())))	; [ZC-Lang3] in the IDE's language

						If ListSize(stHit()) >= #ZC_Repl_MaxHits
							sShown + "  " + sZC_TrF("(the first %1 only)", Str(#ZC_Repl_MaxHits))	; [ZC-Lang3] in the IDE's language
						EndIf

						SetGadgetText(iInfo, sShown)
						DisableGadget(iApply, Bool(ListSize(stHit()) = 0))

					Case iAll, iNone

						For iRow = 0 To CountGadgetItems(iList) - 1

							If EventGadget() = iAll
								SetGadgetItemState(iList, iRow, #PB_ListIcon_Checked)
							Else
								SetGadgetItemState(iList, iRow, 0)
							EndIf

						Next

					Case iList

						If EventType() = #PB_EventType_LeftDoubleClick
							iRow = GetGadgetState(iList)

							If iRow >= 0 And SelectElement(stHit(), iRow)
								bZC_Nav_Go(iZC_Repl_OpenSource(stHit()\sFile), stHit()\sFile, stHit()\iLine, 0, 0)
							EndIf

						EndIf

					Case iApply

						If MessageRequester(sZC_Tr("Replace in Files"), sZC_Tr("Replace the ticked lines?") + #LF$ + #LF$ + sZC_Tr("Open files are changed in their editors (Ctrl+Z there takes it back, they aren't saved).") + #LF$ + sZC_Tr("Files on disk are written, a copy of each kept first as name.bak."), #PB_MessageRequester_YesNo | #PB_MessageRequester_Warning) <> #PB_MessageRequester_Yes	; [ZC-Lang3] in the IDE's language
							Continue
						EndIf

						; the unticked ones out of the list
						For iRow = CountGadgetItems(iList) - 1 To 0 Step -1

							If GetGadgetItemState(iList, iRow) & #PB_ListIcon_Checked = 0 And SelectElement(stHit(), iRow)
								DeleteElement(stHit())
							EndIf

						Next

						iSkipped\i	= 0
						iLines		= 0
						iFiles		= 0
						ClearMap(bDone())

						ForEach stHit()
							sFile = stHit()\sFile

							If FindMapElement(bDone(), LCase(sFile))
								Continue
							EndIf

							bDone(LCase(sFile)) = #True
							ZC_Progress(sZC_Tr("Replacing"), ListIndex(stHit()), ListSize(stHit()))	; [ZC-Progress]
							*Source = iZC_Repl_OpenSource(sFile)

							If *Source		; open: in its editor, one Undo step
								PushListPosition(stHit())
								ScintillaSendMessage(*Source\EditorGadget, #SCI_BEGINUNDOACTION)
								iResult = 0

								ForEach stHit()

									If stHit()\sFile = sFile

										If bZC_Repl_EditorLine(*Source, stHit()\iLine, stHit()\sOld, stHit()\sNew)
											iResult + 1
										Else
											iSkipped\i + 1
										EndIf

									EndIf

								Next

								ScintillaSendMessage(*Source\EditorGadget, #SCI_ENDUNDOACTION)
								PopListPosition(stHit())
							Else
								PushListPosition(stHit())
								iResult = iZC_Repl_DiskFile(sFile, stHit(), @iSkipped)
								PopListPosition(stHit())
							EndIf

							If iResult > 0
								iLines + iResult
								iFiles + 1
							ElseIf iResult < 0
								MessageRequester(sZC_Tr("Replace in Files"), sZC_TrF("Couldn't write %1", sFile), #PB_MessageRequester_Error)	; [ZC-Lang3] in the IDE's language
							EndIf

						Next

						ClearList(stHit())
						ClearGadgetItems(iList)
						DisableGadget(iApply, #True)
						ZC_Progress_Done(sZC_Tr("Replacing"))	; [ZC-Progress]
						sShown = sZC_TrF("Replaced in %1 line(s), %2 file(s).", Str(iLines), Str(iFiles))	; [ZC-Lang3] in the IDE's language

						If iSkipped\i
							sShown + "  " + sZC_TrF("%1 line(s) left alone: changed since Find.", Str(iSkipped\i))	; [ZC-Lang3] in the IDE's language
						EndIf

						SetGadgetText(iInfo, sShown)
						ChangeStatus(sZC_Tr("Replace in Files") + ": " + sShown, 6000)	; [ZC-Lang3] in the IDE's language

				EndSelect

		EndSelect

	Until bDone

	If iRe
		FreeRegularExpression(iRe)
	EndIf

	FreeDialog(iDlg)
	FreeXML(iXml)
	FreeList(stHit())	; cleanup
	FreeList(Targets())
	FreeList(sFiles())
	FreeMap(bDone())
	SetActiveWindow(#WINDOW_Main)

	If *ActiveSource
		SetActiveGadget(*ActiveSource\EditorGadget)
	EndIf

EndProcedure

DataSection		; [ZC-ReplFiles] the Replace in Files window
	ZCReplXmlStart:
	IncludeBinary #PB_Compiler_FilePath + "ZC_ReplaceFiles.xml"
	ZCReplXmlEnd:
EndDataSection
