; --------------------------------------------------------------------------------------------
;  [ZC-Licence] Copyright (c) 2026 Zeb (github.com/sZebuddi). Written by Zeb & Claude.
;  Part of an unofficial modified PureBasic IDE. Licensed under the GNU GPL v3 -
;  see LICENSE in the project root. Not made or supported by Fantaisie Software.
;  [ZC-Credit] Extra term (GPL v3 s.7b): keep the Zeb & Claude credit - see ZC-NOTICE.txt.
; --------------------------------------------------------------------------------------------
;  [ZC-Palette] New file - added by Zeb & Claude, 2026-11-16
;  Last updated : 09/12/2026 UK   (version 6 [ZC-PalFiles] + the open files and their procedures: picked = its tab / its line);  03/12/2026 10:30 UK   (version 5 [ZC-Toolchain] + Compiler > Advanced C Options);  26/11/2026 14:20 UK   (version 4 [ZC-Lang5] its texts in the IDE's language);  25/11/2026 09:14 UK   ([ZC-DlgLang] version 3 the window's texts in the IDE's language);  16/11/2026 23:20 UK   (version 2 [ZC-XmlPreview] + Tools > Dialog XML Preview);  15/11/2026 22:52 UK   (version 1)
;
;  The Command Palette (Edit > Command Palette..., Ctrl+Shift+P): type a few letters and every IDE
;  command that matches is listed, best first, with its shortcut. Enter (or a double-click) runs it.
;    - a match anywhere in the name comes first ("styl" -> Edit > Code Styler...)
;    - then all the typed words in any order ("view var" -> Tools > Variable Viewer)
;    - then the letters in order ("cdst" -> Code Styler)
;    - then rough spelling ("vaiable" -> Variable Viewer), when Fuzzy AutoComplete is built in
;  The commands are the IDE's own shortcut list (the same as Preferences > Shortcuts) plus our menu
;  items that have no shortcut. A command is run by posting its menu event to the main window, so it
;  goes exactly the way the menu would. The last search is kept for next time.
;  Window: ZC_Palette.xml (PB Dialog library, IncludeBinary + CatchXML).
;  Included by PureBasic.pb near the end; UserInterface.pb calls ZC_PaletteOpen() (declared in PureBasic.pb).
; --------------------------------------------------------------------------------------------

Structure ZC_PalCmd
	iItem.i		; the #MENU_... number
	sName.s		; "Edit > Code Styler..."
	sKey.s		; its shortcut as text: "Ctrl+Shift+Y"
	sLow.s		; sName in small letters, to search
	iScore.i	; how well it matches the search (smaller = better, -1 = not at all)
	iKind.i		; [ZC-PalFiles] 0 = a command, 1 = an open file, 2 = a procedure in an open file
	*Source		; [ZC-PalFiles] the open file (kinds 1 and 2)
	iLine.i		; [ZC-PalFiles] the procedure's line, 0 based (kind 2)
EndStructure

Global sZCPalLast.s		; the last search, shown again next time

; one command onto the list
Procedure ZC_Pal_Add(List stCmd.ZC_PalCmd(), iItem.i, sName.s, iShortcut.i)
	sName = Trim(RemoveString(sName, "&"))

	If sName <> "" And iItem <> #MENU_ZCPalette
		AddElement(stCmd())
		stCmd()\iItem	= iItem
		stCmd()\sName	= sName
		stCmd()\sLow	= LCase(sName)

		If iShortcut <> -1 And iShortcut <> 0
			stCmd()\sKey = GetShortcutText(iShortcut)
		EndIf

	EndIf

EndProcedure

; every command: the shortcut list, then our items without a shortcut
Procedure ZC_Pal_Fill(List stCmd.ZC_PalCmd())
	Protected iItem.i, sTitle.s, sMenuItem.s, lDefault.l

	Restore ShortcutItems

	For iItem = 0 To #MENU_LastShortcutItem
		Read.s sTitle
		Read.s sMenuItem
		Read.l lDefault

		If sTitle <> ""
			ZC_Pal_Add(stCmd(), iItem, Language("MenuTitle", sTitle) + " > " + Language("MenuItem", sMenuItem), KeyboardShortcuts(iItem))
		Else
			ZC_Pal_Add(stCmd(), iItem, Language("Shortcuts", sMenuItem), KeyboardShortcuts(iItem))
		EndIf

	Next

	CompilerIf #ZC_Translate
		ZC_Pal_Add(stCmd(), #MENU_ZCTranslate, Language("MenuTitle", "Tools") + " > " + Language("MenuItem", "ZCTranslate"), 0)
	CompilerEndIf

	CompilerIf #ZC_Toolchain And #CompileWindows	; [ZC-Toolchain] added 03/12/2026
		ZC_Pal_Add(stCmd(), #MENU_ZCToolchain, Language("MenuTitle", "Compiler") + " > " + Language("MenuItem", "ZCToolchain"), 0)
	CompilerEndIf

	CompilerIf #ZC_XmlPreview	; [ZC-XmlPreview] added
		ZC_Pal_Add(stCmd(), #MENU_ZCXmlPreview, Language("MenuTitle", "Tools") + " > " + Language("MenuItem", "ZCXmlPreview"), 0)
	CompilerEndIf

	ZC_Pal_Add(stCmd(), #MENU_ZCWelcome,	Language("MenuTitle", "Help") + " > " + Language("MenuItem", "ZCWelcome"),	0)	; [ZC-Welcome]
	ZC_Pal_Add(stCmd(), #MENU_ZCGuide,		Language("MenuTitle", "Help") + " > " + Language("MenuItem", "ZCGuide"),		0)
	ZC_Pal_Add(stCmd(), #MENU_ZCDarkGuide,	Language("MenuTitle", "Help") + " > " + Language("MenuItem", "ZCDarkGuide"),	0)
EndProcedure

; [ZC-PalFiles] added 09/12/2026 - the open files and the procedures in them
Procedure ZC_Pal_FillSources(List stCmd.ZC_PalCmd())
	Protected *Parser.ParserData, *Item.SourceItem, iLine.i, sFile.s, sFileTitle.s, sProcTitle.s

	sFileTitle = sZC_Tr("File") + ": "
	sProcTitle = sZC_Tr("Procedure") + ": "
	PushListPosition(FileList())	; the IDE's current file element left as it was

	ForEach FileList()

		If @FileList() = *ProjectInfo
			Continue
		EndIf

		If FileList()\FileName$ <> ""
			sFile = GetFilePart(FileList()\FileName$)
		Else
			sFile = "(" + sZC_Tr("New file") + ")"
		EndIf

		AddElement(stCmd())
		stCmd()\iKind	= 1
		stCmd()\Source	= @FileList()
		stCmd()\sName	= sFileTitle + sFile
		stCmd()\sKey	= GetPathPart(FileList()\FileName$)
		stCmd()\sLow	= LCase(stCmd()\sName)

		*Parser = @FileList()\Parser

		If *Parser\SourceItemArray = 0
			Continue
		EndIf

		For iLine = 0 To *Parser\SourceItemCount - 1
			*Item = *Parser\SourceItemArray\Line[iLine]\First

			While *Item

				If *Item\Type = #ITEM_Procedure And *Item\Name$ <> ""
					AddElement(stCmd())
					stCmd()\iKind	= 2
					stCmd()\Source	= @FileList()
					stCmd()\iLine	= iLine
					stCmd()\sName	= sProcTitle + *Item\Name$ + "()"
					stCmd()\sKey	= sFile
					stCmd()\sLow	= LCase(stCmd()\sName)
				EndIf

				*Item = *Item\Next
			Wend

		Next

	Next

	PopListPosition(FileList())
EndProcedure

; [ZC-PalFiles] a file or procedure picked: its tab shown (if it is still open), the procedure's line in view
Procedure ZC_Pal_GoSource(*Source, iLine.i)
	Protected bOpen.i

	PushListPosition(FileList())

	ForEach FileList()

		If @FileList() = *Source
			bOpen = #True
			Break
		EndIf

	Next

	PopListPosition(FileList())		; the current element as it was

	If bOpen = #False
		ProcedureReturn
	EndIf

	If *Source <> *ActiveSource
		ChangeCurrentElement(FileList(), *Source)	; still open (checked above): shown as a tab click would
		ChangeActiveSourcecode()
	EndIf

	If iLine >= 0
		ChangeActiveLine(iLine + 1, -4)
	EndIf

	SetActiveGadget(*ActiveSource\EditorGadget)
EndProcedure

; how well sLow (a command name, small letters) matches sFind (small letters): smaller = better, -1 = no match
Procedure.i iZC_Pal_Score(sLow.s, sFind.s)
	Protected iAt.i, iWords.i, iWord.i, iFound.i, iPos.i, iGaps.i, iLast.i, sWord.s, sChar.s, iBest.i, iDist.i

	If sFind = ""
		ProcedureReturn 0
	EndIf

	; 1. the whole search somewhere in the name: the earlier, the better
	iAt = FindString(sLow, sFind)

	If iAt
		ProcedureReturn iAt
	EndIf

	; 2. every word typed is in the name, in any order
	iWords = CountString(sFind, " ") + 1

	If iWords > 1
		iFound = 0

		For iWord = 1 To iWords
			sWord = StringField(sFind, iWord, " ")

			If sWord = "" Or FindString(sLow, sWord)
				iFound + 1
			EndIf

		Next

		If iFound = iWords
			ProcedureReturn 100
		EndIf

	EndIf

	; 3. the letters in order, with others in between: fewer gaps = better
	iLast = 0
	iGaps = 0

	For iPos = 1 To Len(sFind)
		sChar = Mid(sFind, iPos, 1)

		If sChar <> " "
			iAt = FindString(sLow, sChar, iLast + 1)

			If iAt = 0
				iGaps = -1
				Break
			EndIf

			If iLast And iAt > iLast + 1
				iGaps + 1
			EndIf

			iLast = iAt
		EndIf

	Next

	If iGaps >= 0
		ProcedureReturn 200 + iGaps
	EndIf

	; 4. rough spelling: the search close to the start of one of the name's words
	CompilerIf #ZC_Fuzzy
		If Len(sFind) >= #ZC_Fuzzy_MinLen And Len(sFind) <= #ZC_Fuzzy_MaxWord
			iBest	= 99
			iWords	= CountString(ReplaceString(sLow, ">", " "), " ") + 1

			For iWord = 1 To iWords
				sWord = Trim(StringField(ReplaceString(sLow, ">", " "), iWord, " "))

				If sWord <> ""
					iDist = iZC_Fuzzy_Distance(UCase(sFind), UCase(sWord), 2)

					If iDist < iBest
						iBest = iDist
					EndIf

				EndIf

			Next

			If iBest <= 2
				ProcedureReturn 400 + iBest * 10
			EndIf

		EndIf
	CompilerEndIf

	ProcedureReturn -1
EndProcedure

; the list gadget filled with the commands matching the search, best first
Procedure ZC_Pal_Show(List stCmd.ZC_PalCmd(), iList.i, sFind.s)
	sFind = LCase(Trim(sFind))

	ForEach stCmd()
		stCmd()\iScore = iZC_Pal_Score(stCmd()\sLow, sFind)
	Next

	; A-Z first, then by score: the list sort keeps the A-Z order within the same score
	SortStructuredList(stCmd(), #PB_Sort_Ascending | #PB_Sort_NoCase, OffsetOf(ZC_PalCmd\sName), #PB_String)
	SortStructuredList(stCmd(), #PB_Sort_Ascending, OffsetOf(ZC_PalCmd\iScore), #PB_Integer)

	ClearGadgetItems(iList)

	ForEach stCmd()

		If stCmd()\iScore >= 0
			AddGadgetItem(iList, -1, stCmd()\sName + #LF$ + stCmd()\sKey)
			SetGadgetItemData(iList, CountGadgetItems(iList) - 1, @stCmd())	; [ZC-PalFiles] the entry itself (was its iItem)
		EndIf

	Next

	If CountGadgetItems(iList) > 0
		SetGadgetState(iList, 0)
	EndIf

EndProcedure

; Edit > Command Palette... (Ctrl+Shift+P)
Procedure ZC_PaletteOpen()
	Protected NewList stCmd.ZC_PalCmd()
	Protected iXml.i, iDlg.i, iWin.i, iFind.i, iList.i, iEvent.i, bDone.b, iRun.i = -1, iState.i, iX.i, iY.i
	Protected *Pick.ZC_PalCmd, iPickKind.i, *PickSource, iPickLine.i = -1	; [ZC-PalFiles] what was picked, kept past FreeList()

	iXml = iZC_DlgLang_CatchXML(#PB_Any, ?ZCPalXmlStart, ?ZCPalXmlEnd - ?ZCPalXmlStart)	; [ZC-DlgLang] was CatchXML(): the texts in the IDE's language

	If iXml = 0 Or XMLStatus(iXml) <> #PB_XML_Success

		If iXml
			MessageRequester("Command Palette", "ZC_Palette.xml error: " + XMLError(iXml), #PB_MessageRequester_Error)
			FreeXML(iXml)
		EndIf

		FreeList(stCmd())
		ProcedureReturn
	EndIf

	iDlg = CreateDialog(#PB_Any)

	If iDlg = 0 Or OpenXMLDialog(iDlg, iXml, "palette", #PB_Ignore, #PB_Ignore, #PB_Ignore, #PB_Ignore, WindowID(#WINDOW_Main)) = 0

		If iDlg
			MessageRequester("Command Palette", "Dialog error: " + DialogError(iDlg), #PB_MessageRequester_Error)
			FreeDialog(iDlg)
		EndIf

		FreeXML(iXml)
		FreeList(stCmd())
		ProcedureReturn
	EndIf

	iWin	= DialogWindow(iDlg)
	iFind	= DialogGadget(iDlg, "StrFind")
	iList	= DialogGadget(iDlg, "LstCmds")
	SetWindowTitle(iWin, GetWindowTitle(iWin) + "  v" + #ZC_Ver_Palette$ + #ZC_BuildKind$)	; the version in the title bar

	; in the middle of the IDE, a third of the way down
	iX = WindowX(#WINDOW_Main) + (WindowWidth(#WINDOW_Main)  - WindowWidth(iWin)) / 2
	iY = WindowY(#WINDOW_Main) + (WindowHeight(#WINDOW_Main) - WindowHeight(iWin)) / 3
	ResizeWindow(iWin, iX, iY, #PB_Ignore, #PB_Ignore)

	SetGadgetItemAttribute(iList, 0, #PB_ListIcon_ColumnWidth, GadgetWidth(iList) - 190, 0)
	AddGadgetColumn(iList, 1, sZC_Tr("Shortcut") + " / " + sZC_Tr("File"), 160)	; [ZC-Lang5] in the IDE's language  [ZC-PalFiles] + File

	ZC_Pal_Fill(stCmd())
	ZC_Pal_FillSources(stCmd())	; [ZC-PalFiles] the open files and their procedures
	SetGadgetText(iFind, sZCPalLast)
	ZC_Pal_Show(stCmd(), iList, sZCPalLast)

	AddKeyboardShortcut(iWin, #PB_Shortcut_Escape,	1)
	AddKeyboardShortcut(iWin, #PB_Shortcut_Up,		2)
	AddKeyboardShortcut(iWin, #PB_Shortcut_Down,	3)
	AddKeyboardShortcut(iWin, #PB_Shortcut_Return,	4)
	SetActiveGadget(iFind)

	CompilerIf #CompileWindows
		SendMessage_(GadgetID(iFind), #EM_SETSEL, 0, -1)		; the last search selected: typing replaces it
	CompilerEndIf

	DisableWindow(#WINDOW_Main, #True)

	Repeat
		iEvent = WaitWindowEvent()

		If EventWindow() <> iWin
			DispatchEvent(iEvent)		; the rest of the IDE (debugger, timers) carries on as normal
			Continue
		EndIf

		Select iEvent

			Case #PB_Event_CloseWindow
				bDone = #True

			Case #PB_Event_Menu
				iState = GetGadgetState(iList)

				Select EventMenu()

					Case 1		; Esc
						bDone = #True

					Case 2		; Up
						If iState > 0
							SetGadgetState(iList, iState - 1)
						EndIf

					Case 3		; Down
						If iState < CountGadgetItems(iList) - 1
							SetGadgetState(iList, iState + 1)
						EndIf

					Case 4		; Enter
						If iState >= 0
							*Pick	= GetGadgetItemData(iList, iState)	; [ZC-PalFiles] the entry (was its iItem)
							bDone	= #True
						EndIf

				EndSelect

			Case #PB_Event_Gadget

				If EventGadget() = iFind And EventType() = #PB_EventType_Change
					ZC_Pal_Show(stCmd(), iList, GetGadgetText(iFind))
				ElseIf EventGadget() = iList And EventType() = #PB_EventType_LeftDoubleClick And GetGadgetState(iList) >= 0
					*Pick	= GetGadgetItemData(iList, GetGadgetState(iList))	; [ZC-PalFiles] the entry (was its iItem)
					bDone	= #True
				EndIf

		EndSelect

	Until bDone

	If *Pick	; [ZC-PalFiles] what it is, before the list is freed
		iPickKind = *Pick\iKind

		If iPickKind = 0
			iRun = *Pick\iItem
		Else
			*PickSource = *Pick\Source

			If iPickKind = 2
				iPickLine = *Pick\iLine
			EndIf

		EndIf

	EndIf

	sZCPalLast = GetGadgetText(iFind)

	DisableWindow(#WINDOW_Main, #False)
	FreeDialog(iDlg)
	FreeXML(iXml)
	FreeList(stCmd())
	SetActiveWindow(#WINDOW_Main)

	; run it the way its menu item would
	If iRun >= 0
		PostEvent(#PB_Event_Menu, #WINDOW_Main, iRun)
	ElseIf *PickSource			; [ZC-PalFiles] a file or procedure: its tab, its line
		ZC_Pal_GoSource(*PickSource, iPickLine)
	EndIf

EndProcedure

DataSection
	ZCPalXmlStart:
	IncludeBinary #PB_Compiler_FilePath + "ZC_Palette.xml"	; [ZC-Palette]
	ZCPalXmlEnd:
EndDataSection
